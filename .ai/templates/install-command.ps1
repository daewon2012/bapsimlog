<#
.SYNOPSIS
    init-project.ps1 을 어느 폴더에서나 쓸 수 있도록 PowerShell 명령(New-AIProject, 별칭 ai-init)으로 등록한다.

.DESCRIPTION
    현재 사용자의 PowerShell 프로필(모든 Host 공통 profile.ps1)에 아래 블록을 추가한다.
    Windows에서는 PowerShell 7(Documents\PowerShell)과 Windows PowerShell 5.1(Documents\WindowsPowerShell)
    두 프로필 모두에 등록한다. 다시 실행하면 블록을 새로 고친다(템플릿 저장소 폴더를 옮긴 경우 등).

        # >>> ai-templates >>>
        function New-AIProject { & '<이 저장소>\init-project.ps1' @args }
        Set-Alias -Name ai-init -Value New-AIProject
        # <<< ai-templates <<<

    Windows에서는 cmd·다른 터미널·-NoProfile 창에서도 쓰도록 %LOCALAPPDATA%\ai-templates\bin 에
    New-AIProject.cmd, ai-init.cmd 를 만들고 그 폴더를 사용자 PATH(레지스트리 HKCU\Environment)에 영구 등록한다.
    창을 닫거나 재부팅해도 유지된다. (PowerShell 창에서는 프로필 함수가 우선한다)

    지금 창에는 바로 반영한다. 등록 전에 열려 있던 다른 창은 새로 열어야 한다.

.PARAMETER Uninstall
    프로필에서 등록 블록을 지우고, 사용자 PATH 등록과 %LOCALAPPDATA%\ai-templates\bin 폴더도 지운다.

.EXAMPLE
    .\install-command.ps1
    cd D:\Projects
    New-AIProject          # 이름 입력 → 템플릿 메뉴 → D:\Projects\<이름> 에 생성

.EXAMPLE
    .\install-command.ps1 -Uninstall
#>
[CmdletBinding()]
param([switch]$Uninstall)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$CommandName = 'New-AIProject'
$AliasName   = 'ai-init'
$BeginMark   = '# >>> ai-templates >>>'
$EndMark     = '# <<< ai-templates <<<'
$InitScript  = Join-Path $PSScriptRoot 'init-project.ps1'
# Windows PowerShell 5.1은 BOM 없는 UTF-8 프로필을 ANSI로 읽으므로 BOM을 붙여 쓴다.
$Utf8Bom     = New-Object System.Text.UTF8Encoding $true

if (-not (Test-Path -LiteralPath $InitScript)) { throw "init-project.ps1 이 없다: $InitScript" }
$parent = Split-Path -Parent $PSScriptRoot
if ((Split-Path -Leaf $PSScriptRoot) -eq 'templates' -and (Split-Path -Leaf $parent) -eq '.ai') {
    throw '프로젝트의 .ai/templates 복사본이 아니라 템플릿 저장소 Clone 에서 실행한다.'
}

# 등록할 프로필 목록
$isWin = [System.Environment]::OSVersion.Platform -eq [System.PlatformID]::Win32NT
if ($isWin) {
    $docs = [Environment]::GetFolderPath('MyDocuments')
    $profiles = @((Join-Path $docs 'PowerShell\profile.ps1'), (Join-Path $docs 'WindowsPowerShell\profile.ps1'))
} else {
    $profiles = @($PROFILE.CurrentUserAllHosts)
}

# ------------------------------------------------------------ 사용자 PATH (Windows 전용)
# 프로필은 PowerShell에서만 읽으므로, cmd·다른 터미널·-NoProfile 창에서도 쓰도록
# %LOCALAPPDATA%\ai-templates\bin 에 .cmd 실행 파일을 만들고 그 폴더를 사용자 PATH(레지스트리)에 등록한다.
$BinDir = if ($isWin) { Join-Path ([Environment]::GetFolderPath('LocalApplicationData')) 'ai-templates\bin' } else { $null }

function Get-UserPath {
    # %USERPROFILE% 같은 변수를 풀지 않은 원래 값(REG_EXPAND_SZ)을 읽어야 다시 쓸 때 망가지지 않는다.
    $key = [Microsoft.Win32.Registry]::CurrentUser.OpenSubKey('Environment')
    try { return [string]$key.GetValue('Path', '', [Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames) }
    finally { $key.Close() }
}

function Set-UserPath([string]$value) {
    $key = [Microsoft.Win32.Registry]::CurrentUser.CreateSubKey('Environment')
    try {
        if ($value) { $key.SetValue('Path', $value, [Microsoft.Win32.RegistryValueKind]::ExpandString) }
        else { $key.DeleteValue('Path', $false) }
    } finally { $key.Close() }
    # 탐색기 등 실행 중인 프로그램에 환경 변수 변경을 알린다. (이후 새로 연 터미널에 반영된다)
    if (-not ('AITemplates.NativeMethods' -as [type])) {
        Add-Type -Namespace AITemplates -Name NativeMethods -MemberDefinition @'
[System.Runtime.InteropServices.DllImport("user32.dll", SetLastError = true, CharSet = System.Runtime.InteropServices.CharSet.Unicode)]
public static extern System.IntPtr SendMessageTimeout(System.IntPtr hWnd, uint Msg, System.UIntPtr wParam, string lParam, uint fuFlags, uint uTimeout, out System.UIntPtr lpdwResult);
'@
    }
    $result = [UIntPtr]::Zero
    [AITemplates.NativeMethods]::SendMessageTimeout([IntPtr]0xffff, 0x1A, [UIntPtr]::Zero, 'Environment', 2, 5000, [ref]$result) | Out-Null
}

function Test-SamePath([string]$a, [string]$b) {
    $x = [Environment]::ExpandEnvironmentVariables($a).TrimEnd('\')
    $y = [Environment]::ExpandEnvironmentVariables($b).TrimEnd('\')
    return [string]::Equals($x, $y, [StringComparison]::OrdinalIgnoreCase)
}

function Update-PathRegistration {
    $entries = @((Get-UserPath) -split ';' | Where-Object { $_ })
    $others = @($entries | Where-Object { -not (Test-SamePath $_ $BinDir) })

    if ($Uninstall) {
        if ($others.Count -ne $entries.Count) {
            Set-UserPath ($others -join ';')
            Write-Host "    제거  사용자 PATH: $BinDir" -ForegroundColor Green
        } else {
            Write-Host "    skip  사용자 PATH (등록되어 있지 않음)" -ForegroundColor DarkGray
        }
        if (Test-Path -LiteralPath $BinDir) { Remove-Item -LiteralPath $BinDir -Recurse -Force }
        $env:Path = (@($env:Path -split ';' | Where-Object { $_ -and -not (Test-SamePath $_ $BinDir) }) -join ';')
        return
    }

    # .cmd 실행 파일: PowerShell 7(pwsh)이 있으면 그것으로, 없으면 Windows PowerShell 5.1로 실행한다.
    New-Item -ItemType Directory -Force -Path $BinDir | Out-Null
    $cmd = @(
        '@echo off',
        "rem install-command.ps1 이 만든 파일. 템플릿 저장소: $PSScriptRoot",
        'setlocal',
        "set `"AI_INIT_SCRIPT=$InitScript`"",
        'where pwsh >nul 2>nul',
        'if errorlevel 1 (',
        '    powershell -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%AI_INIT_SCRIPT%" %*',
        ') else (',
        '    pwsh -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%AI_INIT_SCRIPT%" %*',
        ')',
        'exit /b %ERRORLEVEL%'
    ) -join "`r`n"
    # cmd.exe는 .cmd 파일을 OEM 코드 페이지로 읽으므로 기본 ANSI 인코딩으로 쓴다. (경로의 한글 보존)
    $ansi = [System.Text.Encoding]::GetEncoding([Globalization.CultureInfo]::CurrentCulture.TextInfo.OEMCodePage)
    foreach ($name in @($CommandName, $AliasName)) {
        [System.IO.File]::WriteAllText((Join-Path $BinDir "$name.cmd"), $cmd + "`r`n", $ansi)
    }
    Write-Host "    생성  $BinDir\{$CommandName,$AliasName}.cmd" -ForegroundColor Green

    if ($others.Count -eq $entries.Count) {
        Set-UserPath ((@($others) + $BinDir) -join ';')
        Write-Host "    등록  사용자 PATH: $BinDir" -ForegroundColor Green
    } else {
        Write-Host "    skip  사용자 PATH (이미 등록됨): $BinDir" -ForegroundColor DarkGray
    }
    # 지금 창에도 바로 반영한다.
    if (-not (@($env:Path -split ';') | Where-Object { $_ -and (Test-SamePath $_ $BinDir) })) {
        $env:Path = ($env:Path.TrimEnd(';') + ';' + $BinDir)
    }
}

$escaped = $InitScript.Replace("'", "''")
$block = @(
    $BeginMark,
    "# 템플릿 저장소: $PSScriptRoot  (install-command.ps1 이 관리한다. 지우려면 install-command.ps1 -Uninstall)",
    "function $CommandName { & '$escaped' @args }",
    "Set-Alias -Name $AliasName -Value $CommandName",
    $EndMark
) -join "`r`n"

function Remove-Block([string]$text) {
    $pattern = '(?s)\r?\n?' + [regex]::Escape($BeginMark) + '.*?' + [regex]::Escape($EndMark) + '\r?\n?'
    return [regex]::Replace($text, $pattern, "`r`n").Trim("`r", "`n")
}

foreach ($path in $profiles) {
    $text = ''
    if (Test-Path -LiteralPath $path) { $text = [System.IO.File]::ReadAllText($path) }
    $rest = Remove-Block $text

    if ($Uninstall) {
        if ($rest -eq $text.Trim("`r", "`n")) { Write-Host "    skip  $path (등록되어 있지 않음)" -ForegroundColor DarkGray; continue }
        $out = if ($rest) { $rest + "`r`n" } else { '' }
        [System.IO.File]::WriteAllText($path, $out, $Utf8Bom)
        Write-Host "    제거  $path" -ForegroundColor Green
        continue
    }

    $dir = Split-Path -Parent $path
    if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }
    $out = if ($rest) { $rest + "`r`n`r`n" + $block + "`r`n" } else { $block + "`r`n" }
    [System.IO.File]::WriteAllText($path, $out, $Utf8Bom)
    Write-Host "    등록  $path" -ForegroundColor Green
}

if ($isWin) { Update-PathRegistration }

if ($Uninstall) {
    Remove-Item -Path "Function:\$CommandName" -ErrorAction SilentlyContinue
    Remove-Item -Path "Alias:\$AliasName" -ErrorAction SilentlyContinue
    Write-Host "==> $CommandName / $AliasName 등록을 지웠다. 열려 있는 다른 창에는 창을 닫을 때까지 남아 있다." -ForegroundColor Cyan
    return
}

$policy = Get-ExecutionPolicy
if ($policy -in @('Restricted', 'AllSigned')) {
    Write-Host "    주의: 실행 정책이 $policy 라서 프로필과 스크립트가 실행되지 않는다. 아래 명령을 한 번 실행한다." -ForegroundColor Yellow
    Write-Host '          Set-ExecutionPolicy -Scope CurrentUser RemoteSigned' -ForegroundColor Yellow
}

# 지금 창에서도 바로 쓰도록 함수와 별칭을 정의한다. (스크립트로 실행해도 Global 범위에 남는다)
Set-Item -Path "Function:\Global:$CommandName" -Value ([scriptblock]::Create("& '$escaped' @args"))
Set-Alias -Name $AliasName -Value $CommandName -Scope Global

Write-Host "==> 등록 완료: $CommandName (별칭 $AliasName) → $InitScript" -ForegroundColor Cyan
if ($isWin) { Write-Host '    PowerShell 프로필과 사용자 PATH에 등록했다. 창을 닫거나 재부팅해도 유지된다.' }
Write-Host '    지금 창에서 바로 쓸 수 있다. 등록 전에 열려 있던 다른 창은 새로 연다.'
Write-Host '    사용: 프로젝트를 만들 상위 폴더로 이동한 뒤 New-AIProject (또는 ai-init) 실행'
