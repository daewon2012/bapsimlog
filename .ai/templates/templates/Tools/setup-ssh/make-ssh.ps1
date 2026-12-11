[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidateNotNullOrEmpty()]
    [string]$EnvFile,
    # Project SSH config only; the local ~/.ssh (config, keys, known_hosts) is never read or changed.
    [string]$SshConfig = (Join-Path $PSScriptRoot '..\..\src\config\ssh_config'),
    [switch]$DryRun,
    [switch]$Help
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

# Same server key as Tools/setup-ssh/setup_ssh.py so both tools and other projects share one login key.
$DefaultServerKey = '~/.ssh/shared_login_ed25519'

function Read-SshSettings {
    param([string]$Path)
    $settings = @{}
    foreach ($line in [IO.File]::ReadAllLines((Resolve-Path -LiteralPath $Path).Path)) {
        if ($line -match '^\s*(#.*)?$') { continue }
        if ($line -notmatch '^\s*([^:=]+?)\s*[:=]\s*(.*?)\s*$') { throw 'Invalid env line; use KEY=value or key: value.' }
        $key = $matches[1].Trim().ToLowerInvariant()
        $value = $matches[2].Trim()
        if ($value.Length -ge 2 -and (($value.StartsWith('"') -and $value.EndsWith('"')) -or ($value.StartsWith("'") -and $value.EndsWith("'")))) {
            $value = $value.Substring(1, $value.Length - 2)
        }
        $key = switch ($key) {
            'ssh_host' { 'address' }
            'ssh_user' { 'id' }
            'ssh name' { 'ssh_name' }
            'ssh_port' { 'port' }
            default { $key }
        }
        if ($key -notin @('address', 'id', 'ssh_name', 'port', 'server_key')) { throw 'Unknown env setting.' }
        if ($settings.ContainsKey($key)) { throw 'Duplicate env setting.' }
        $settings[$key] = $value
    }
    foreach ($key in @('address', 'id', 'ssh_name')) {
        if (-not $settings.ContainsKey($key) -or [string]::IsNullOrWhiteSpace($settings[$key])) { throw "Missing env setting: $key" }
    }
    if ($settings['address'] -notmatch '^[a-zA-Z0-9][a-zA-Z0-9.:-]*$') { throw 'Invalid address.' }
    if ($settings['id'] -notmatch '^[a-zA-Z_][a-zA-Z0-9_.-]*[$]?$') { throw 'Invalid id.' }
    if ($settings['ssh_name'] -notmatch '^[a-zA-Z0-9][a-zA-Z0-9_.-]{0,63}$') { throw 'Invalid ssh_name.' }
    if (-not $settings.ContainsKey('port')) { $settings['port'] = '22' }
    $portNumber = 0
    if (-not [int]::TryParse($settings['port'], [ref]$portNumber) -or $portNumber -lt 1 -or $portNumber -gt 65535) { throw 'Invalid port.' }
    if (-not $settings.ContainsKey('server_key') -or [string]::IsNullOrWhiteSpace($settings['server_key'])) { $settings['server_key'] = $DefaultServerKey }
    # Embedded unquoted-safe in the remote shell script, so only plain path characters are allowed.
    if ($settings['server_key'] -notmatch '^(~/|/)[a-zA-Z0-9_.][a-zA-Z0-9_./-]*$' -or $settings['server_key'] -match '(^|/)\.\.(/|$)') { throw 'Invalid server_key.' }
    return $settings
}

function Invoke-SshNative {
    param([string]$Command, [string[]]$Arguments)
    & $Command @Arguments
    if ($LASTEXITCODE -ne 0) { throw "$Command failed (exit $LASTEXITCODE)." }
}

function Protect-SshPath {
    param([string]$Path, [switch]$Directory)
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent().User
    if ($Directory) {
        $acl = New-Object Security.AccessControl.DirectorySecurity
        $rule = New-Object Security.AccessControl.FileSystemAccessRule($identity, 'FullControl', 'ContainerInherit,ObjectInherit', 'None', 'Allow')
    } else {
        $acl = New-Object Security.AccessControl.FileSecurity
        $rule = New-Object Security.AccessControl.FileSystemAccessRule($identity, 'FullControl', 'Allow')
    }
    $acl.SetOwner($identity)
    $acl.SetAccessRuleProtection($true, $false)
    $acl.AddAccessRule($rule)
    Set-Acl -LiteralPath $Path -AclObject $acl
}

function Remove-SshKnownHost {
    param([string]$Path, [string]$Address, [string]$Port)
    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) { return }
    # OpenSSH also matches hashed host fields; substring deletion cannot do this.
    $targets = @($Address, "[${Address}]:$Port")
    foreach ($target in $targets) {
        Invoke-SshNative 'ssh-keygen.exe' @('-R', $target, '-f', $Path) | Out-Null
    }
}

function Find-SshHostBlock {
    # Returns @(start, end) line indexes of the alias's Host block (end exclusive), or $null.
    param([string[]]$Lines, [string]$Alias)
    for ($i = 0; $i -lt $Lines.Count; $i++) {
        if ($Lines[$i] -match '^\s*Host\s+(.+)$' -and ((($matches[1] -split '#', 2)[0].Trim() -split '\s+') -contains $Alias)) {
            $end = $i + 1
            while ($end -lt $Lines.Count -and $Lines[$end] -notmatch '^\s*(Host|Match)\s') { $end++ }
            return @($i, $end)
        }
    }
    return $null
}

function Set-SshHostBlock {
    # Existing alias: keep its other lines and replace only the key/known_hosts lines. New alias: append a block.
    param([string]$Existing, [hashtable]$Settings, [string]$IdentityPath, [string]$KnownHostsPath)
    $alias = $Settings['ssh_name']
    $managed = @("    IdentityFile `"$IdentityPath`"", "    UserKnownHostsFile `"$KnownHostsPath`"", '    IdentitiesOnly yes')
    $lines = [Collections.Generic.List[string]]::new()
    foreach ($line in ($Existing -split '\r?\n')) { $lines.Add($line) }
    while ($lines.Count -gt 0 -and $lines[$lines.Count - 1].Trim() -eq '') { $lines.RemoveAt($lines.Count - 1) }
    $range = Find-SshHostBlock -Lines $lines.ToArray() -Alias $alias
    if ($null -eq $range) {
        if ($lines.Count -gt 0) { $lines.Add('') }
        $lines.AddRange([string[]](@("Host $alias", "    HostName $($Settings['address'])", "    User $($Settings['id'])", "    Port $($Settings['port'])") + $managed))
        return ($lines -join "`n") + "`n"
    }
    $start = $range[0]; $end = $range[1]
    $body = [Collections.Generic.List[string]]::new()
    for ($i = $start + 1; $i -lt $end; $i++) {
        if ($lines[$i] -notmatch '^\s*(IdentityFile|UserKnownHostsFile|IdentitiesOnly)\b') { $body.Add($lines[$i]) }
    }
    while ($body.Count -gt 0 -and $body[$body.Count - 1].Trim() -eq '') { $body.RemoveAt($body.Count - 1) }
    $body.AddRange([string[]]$managed)
    if ($end -lt $lines.Count) { $body.Add('') }
    $lines.RemoveRange($start + 1, $end - $start - 1)
    $lines.InsertRange($start + 1, $body)
    return ($lines -join "`n") + "`n"
}

function Assert-SshAliasEndpoint {
    # An existing alias must already point at the same server as the env file.
    param([string]$ConfigPath, [hashtable]$Settings)
    $resolved = @{}
    foreach ($line in @(Invoke-SshNative 'ssh.exe' @('-G', '-F', $ConfigPath, $Settings['ssh_name']))) {
        $pair = $line -split ' ', 2
        if (-not $resolved.ContainsKey($pair[0])) { $resolved[$pair[0]] = $pair[1] }
    }
    if ($resolved['hostname'] -ne $Settings['address'] -or $resolved['user'] -ne $Settings['id'] -or $resolved['port'] -ne $Settings['port']) {
        throw 'Existing SSH alias points to a different endpoint; config was not changed.'
    }
    # "PubkeyAuthentication no" marks a password-only host by policy; ssh -G may print no or false.
    if ($resolved['pubkeyauthentication'] -in @('no', 'false')) {
        throw 'Existing SSH alias has PubkeyAuthentication no; key login is disabled for this host, nothing changed.'
    }
}

function Invoke-MakeSsh {
    param([string]$SettingsPath, [string]$ConfigFile, [switch]$Preview)
    $settings = Read-SshSettings $SettingsPath
    $alias = $settings['ssh_name']
    $configPath = [IO.Path]::GetFullPath($ConfigFile)
    if ($configPath -match '[\r\n"%]') { throw 'Unsupported SSH config path.' }
    # Key and known_hosts live next to the project SSH config, named like Tools/setup-ssh/setup_ssh.py does.
    $directoryPath = Split-Path -Parent $configPath
    $privatePath = Join-Path $directoryPath "$alias.key"
    $knownHostsPath = Join-Path $directoryPath 'known_hosts'
    $knownHostsOption = 'UserKnownHostsFile="' + $knownHostsPath.Replace('\', '/') + '"'
    $existing = ''
    $aliasExists = $false
    if (Test-Path -LiteralPath $configPath) {
        $existing = [IO.File]::ReadAllText($configPath)
        $aliasExists = $null -ne (Find-SshHostBlock -Lines @($existing -split '\r?\n') -Alias $alias)
        if ($aliasExists) { Assert-SshAliasEndpoint -ConfigPath $configPath -Settings $settings }
    }
    foreach ($path in @($privatePath, "$privatePath.pub")) {
        if (Test-Path -LiteralPath $path) { throw 'Target key already exists; nothing was overwritten.' }
    }
    $serverKey = $settings['server_key']
    if ($Preview) {
        $action = if ($aliasExists) { 'update key lines of the existing alias' } else { 'append the alias' }
        Write-Output "Validated. Config: $configPath ($action). Key: $privatePath. Known hosts: $knownHostsPath. Server key: $serverKey."
        Write-Output 'Plan: remove matching known_hosts entries, connect, reuse server key (create only if missing), authorize, download, restrict ACL, register alias, test alias.'
        return
    }
    foreach ($command in @('ssh.exe', 'scp.exe', 'ssh-keygen.exe')) { $null = Get-Command $command -ErrorAction Stop }
    if ($env:OS -ne 'Windows_NT') { throw 'This tool requires Windows.' }
    $null = New-Item -ItemType Directory -Path $directoryPath -Force
    $stage = Join-Path $directoryPath ('.make-ssh-' + [guid]::NewGuid().ToString('N'))
    $null = New-Item -ItemType Directory -Path $stage
    Protect-SshPath $stage -Directory
    # "~/x" becomes "$HOME/x" in the remote script and "x" (home-relative) for scp.
    $remoteKey = if ($serverKey.StartsWith('~/')) { $serverKey.Substring(2) } else { $serverKey }
    $remoteKeyShell = if ($serverKey.StartsWith('~/')) { '$HOME/' + $remoteKey } else { $serverKey }
    $destination = $settings['id'] + '@' + $settings['address']
    # -F none and no public key auth keep the local ~/.ssh config and keys out of the password login.
    $options = @('-F', 'none', '-o', 'StrictHostKeyChecking=ask', '-o', 'ConnectTimeout=15', '-o', $knownHostsOption,
        '-o', 'PubkeyAuthentication=no', '-o', 'IdentitiesOnly=yes')
    $connection = @('-p', $settings['port']) + $options + @($destination)
    try {
        Remove-SshKnownHost -Path $knownHostsPath -Address $settings['address'] -Port $settings['port']
        # The key pair stays on the server so other projects fetch the same key; it is created only if missing.
        # The .pub is rebuilt from the private key so a stale or missing .pub cannot mislead.
        $script = @'
set -eu
umask 077
mkdir -p "$HOME/.ssh"
chmod 700 "$HOME/.ssh"
key="__SERVER_KEY__"
if [ -f "$key" ]; then
  echo 'Using existing server key.' >&2
else
  mkdir -p "$(dirname "$key")"
  ssh-keygen -q -t ed25519 -N '' -C shared-login -f "$key" </dev/null
  echo 'Created server key.' >&2
fi
chmod 600 "$key"
ssh-keygen -y -f "$key" > "$key.pub"
chmod 644 "$key.pub"
auth="$HOME/.ssh/authorized_keys"
touch "$auth"
chmod 600 "$auth"
public=$(cat "$key.pub")
if ! grep -qxF "$public" "$auth"; then
  if [ -s "$auth" ] && [ -n "$(tail -c 1 "$auth")" ]; then printf '\n' >> "$auth"; fi
  printf '%s\n' "$public" >> "$auth"
fi
'@
        $script = $script.Replace('__SERVER_KEY__', $remoteKeyShell).Replace("`r", '')
        $encoded = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($script))
        Invoke-SshNative 'ssh.exe' ($connection + @("printf '%s' '$encoded' | base64 -d | sh"))
        $scpHost = $settings['address']
        if ($scpHost.Contains(':')) { $scpHost = '[' + $scpHost + ']' }
        $source = $settings['id'] + '@' + $scpHost + ':' + $remoteKey
        Invoke-SshNative 'scp.exe' (@('-P', $settings['port']) + $options + @($source, (Join-Path $stage 'id')))
        Invoke-SshNative 'scp.exe' (@('-P', $settings['port']) + $options + @("$source.pub", (Join-Path $stage 'id.pub')))
        $stagedKey = Join-Path $stage 'id'
        Protect-SshPath $stagedKey
        $derived = @(Invoke-SshNative 'ssh-keygen.exe' @('-y', '-f', $stagedKey)) -join "`n"
        $public = [IO.File]::ReadAllText((Join-Path $stage 'id.pub')).Trim()
        if (($derived.Trim() -split '\s+')[1] -ne ($public -split '\s+')[1]) { throw 'Downloaded key pair does not match.' }
        Move-Item -LiteralPath $stagedKey -Destination $privatePath
        Move-Item -LiteralPath (Join-Path $stage 'id.pub') -Destination "$privatePath.pub"
        $updated = Set-SshHostBlock -Existing $existing -Settings $settings -IdentityPath $privatePath.Replace('\', '/') -KnownHostsPath $knownHostsPath.Replace('\', '/')
        if (Test-Path -LiteralPath $configPath) {
            Copy-Item -LiteralPath $configPath -Destination ($configPath + '.backup-' + [guid]::NewGuid().ToString('N'))
        }
        [IO.File]::WriteAllText($configPath, $updated, (New-Object Text.UTF8Encoding($false)))
        Protect-SshPath $configPath
        Invoke-SshNative 'ssh.exe' @('-F', $configPath, '-o', 'BatchMode=yes', '-o', 'PreferredAuthentications=publickey', '-o', 'StrictHostKeyChecking=yes', '-o', 'ConnectTimeout=15', $alias, 'true')
        Write-Output 'SSH alias key authentication succeeded.'
    } finally {
        if (Test-Path -LiteralPath $stage) {
            foreach ($file in @('id', 'id.pub')) {
                $path = Join-Path $stage $file
                if (Test-Path -LiteralPath $path) { Remove-Item -LiteralPath $path -Force }
            }
            Remove-Item -LiteralPath $stage
        }
    }
}

if ($MyInvocation.InvocationName -ne '.') {
    if ($Help) {
        Write-Output 'make-ssh.ps1 -EnvFile path [-SshConfig path (default src/config/ssh_config)] [-DryRun] [-Help]'
        Write-Output "Env file: address, id, ssh_name, optional port (22) and server_key ($DefaultServerKey; reused if present, created only if missing)."
        Write-Output 'Requires Windows OpenSSH Client and a POSIX server with ssh-keygen, base64 and sh. Initial authentication is interactive.'
    } else {
        Invoke-MakeSsh -SettingsPath $EnvFile -ConfigFile $SshConfig -Preview:$DryRun
    }
}
