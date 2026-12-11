<#
.SYNOPSIS
    최신(또는 지정한 버전의) 템플릿을 여러 개발 프로젝트에 한 번에 반영한다.

.DESCRIPTION
    프로젝트마다 이 템플릿 저장소의 init-project.ps1 -Update 를 실행하고, 바뀐 내용을 Commit 한다.

      1. 프로젝트에 Commit 하지 않은 변경이 있으면 건너뛴다. (템플릿 갱신과 섞이지 않게)
      2. init-project.ps1 -Update -UpdateEntryFiles [-Branch <Version>] 실행
         → .ai/templates/ 교체 + AGENTS.md, CLAUDE.md, GEMINI.md 갱신
      3. 바뀐 것이 있으면 "템플릿 갱신: <버전>" 으로 Commit 한다. (-Push 를 주면 Push 까지)

    템플릿은 각 프로젝트의 .ai/templates/.source.json 에 기록된 저장소(Git 서버)에서 받는다.
    그래서 템플릿 저장소에서 Push하지 않은 변경은 반영되지 않는다.

    -Version 으로 태그를 주면 그 버전에 고정된다. (.source.json 의 branch 에 태그가 기록되고,
    이후 -Version 없이 실행하면 같은 태그를 유지한다. 다른 버전으로 옮기려면 -Version 을 다시 준다)

    프로젝트가 AGENTS.md 등 진입 파일을 직접 고쳤다면 갱신 때 덮어써진다. 먼저
    upload-projects.ps1 -Info 로 확인하고 필요한 변경을 템플릿에 반영한다. (또는 -SkipEntryFiles)

.PARAMETER ProjectDir
    프로젝트 폴더 또는 프로젝트들이 들어 있는 상위 폴더. 여러 개를 줄 수 있다.
    상위 폴더를 주면 3단계 아래까지 .ai/templates/.source.json 이 있는 폴더를 찾는다.
    목록 파일을 쓰려면: -ProjectDir (Get-Content .\projects.txt)

.PARAMETER List
    갱신하지 않고 프로젝트별 템플릿 버전과 최신 여부만 보여 준다.

.PARAMETER Version
    반영할 템플릿 태그 또는 Branch (예: v1.3). 생략하면 프로젝트에 기록된 Branch(또는 태그)의 최신.

.PARAMETER SkipEntryFiles
    AGENTS.md, CLAUDE.md, GEMINI.md 는 갱신하지 않는다.

.PARAMETER Push
    Commit 후 프로젝트 저장소에 Push 한다.

.EXAMPLE
    .\update-projects.ps1 -ProjectDir D:\Projects -List
    .\update-projects.ps1 -ProjectDir D:\Projects -Version v1.3
    .\update-projects.ps1 -ProjectDir D:\Projects\a, D:\Projects\b -Version v1.3 -Push
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true, Position = 0)][string[]]$ProjectDir,
    [switch]$List,
    [string]$Version,
    [switch]$SkipEntryFiles,
    [switch]$Push
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$TemplatesPath  = '.ai/templates'
$SourceFileName = '.source.json'
$Utf8NoBom      = New-Object System.Text.UTF8Encoding $false
$script:GitExit = 0

function Write-Step([string]$msg) { Write-Host "==> $msg" -ForegroundColor Cyan }
function Write-Info([string]$msg) { Write-Host "    $msg" }
function Write-Warn([string]$msg) { Write-Host "    주의: $msg" -ForegroundColor Yellow }

function Invoke-Git {
    param([string[]]$GitArgs, [switch]$AllowFail)
    # Windows PowerShell 5.1은 Native 명령의 stderr를 오류로 취급하므로 이 함수 안에서만 완화한다.
    $ErrorActionPreference = 'Continue'
    $out = & git @GitArgs 2>&1 | ForEach-Object { "$_" }
    $script:GitExit = $LASTEXITCODE
    if ($LASTEXITCODE -ne 0 -and -not $AllowFail) {
        throw "git $($GitArgs -join ' ') 실패:`n$($out -join "`n")"
    }
    return ($out -join "`n").Trim()
}

function Read-Source([string]$proj) {
    $f = Join-Path $proj "$TemplatesPath/$SourceFileName"
    return [System.IO.File]::ReadAllText($f, $Utf8NoBom) | ConvertFrom-Json
}

function Find-Projects([string[]]$paths) {
    $found = New-Object System.Collections.ArrayList
    foreach ($p in $paths) {
        if (-not $p) { continue }
        if (-not (Test-Path -LiteralPath $p)) { Write-Warn "폴더가 없다: $p"; continue }
        $full = (Resolve-Path -LiteralPath $p).ProviderPath.TrimEnd('\', '/')
        if (Test-Path -LiteralPath (Join-Path $full "$TemplatesPath/$SourceFileName")) {
            if ($found -notcontains $full) { [void]$found.Add($full) }
            continue
        }
        Get-ChildItem -LiteralPath $full -Directory -Recurse -Depth 3 -Force -ErrorAction SilentlyContinue |
            Where-Object { $_.Name -ne '.git' -and (Test-Path -LiteralPath (Join-Path $_.FullName "$TemplatesPath/$SourceFileName")) } |
            ForEach-Object { if ($found -notcontains $_.FullName) { [void]$found.Add($_.FullName) } }
    }
    return ,$found
}

# 저장소의 ref(Branch·태그·HEAD)가 가리키는 최신 Commit. 태그는 가리키는 Commit(^{})을 쓴다.
$script:RemoteCache = @{}
function Get-RemoteCommit([string]$repo, [string]$ref) {
    $key = "$repo|$ref"
    if ($script:RemoteCache.ContainsKey($key)) { return $script:RemoteCache[$key] }
    $out = Invoke-Git @('ls-remote', $repo, $ref, "$ref^{}") -AllowFail
    $hash = $null
    if ($script:GitExit -eq 0 -and $out) {
        $lines = @($out -split "`n" | Where-Object { $_ -match '^[0-9a-f]{40}\s' })
        $peeled = @($lines | Where-Object { $_ -match '\^\{\}$' })
        $pick = if ($peeled.Count -gt 0) { $peeled[0] } elseif ($lines.Count -gt 0) { $lines[0] } else { $null }
        if ($pick) { $hash = ($pick -split '\s+')[0] }
    }
    $script:RemoteCache[$key] = $hash
    return $hash
}

function Get-TagName([string]$commit) {
    if (-not $commit) { return '' }
    $t = Invoke-Git @('-C', $TplRepo, 'describe', '--tags', '--exact-match', $commit) -AllowFail
    if ($script:GitExit -eq 0) { return $t } else { return '' }
}

function Format-Version($source) {
    $short = if ($source.commit) { $source.commit.Substring(0, 7) } else { '?' }
    $tag = Get-TagName $source.commit
    if ($tag) { return "$tag ($short)" } else { return $short }
}

# ================================================================ 실행
if (-not (Get-Command git -ErrorAction SilentlyContinue)) { throw 'git이 설치되어 있지 않다.' }
$TplRepo = $PSScriptRoot
$InitScript = Join-Path $TplRepo 'init-project.ps1'
$top = Invoke-Git @('-C', $TplRepo, 'rev-parse', '--show-toplevel') -AllowFail
if ($script:GitExit -ne 0 -or ((Resolve-Path -LiteralPath $top).ProviderPath.TrimEnd('\', '/') -ne $TplRepo.TrimEnd('\', '/'))) {
    throw "이 스크립트는 템플릿 저장소 Clone의 루트에서 실행한다. (프로젝트의 $TemplatesPath 안에 있는 복사본은 쓰지 않는다)"
}
Invoke-Git @('-C', $TplRepo, 'fetch', '--tags', '--quiet', 'origin') -AllowFail | Out-Null   # 태그 이름 표시용

# "a,b" 처럼 한 문자열로 들어온 목록도 받는다. (pwsh -File 로 실행하면 배열이 한 문자열로 전달된다)
$ProjectDir = @($ProjectDir | ForEach-Object { $_ -split ',' } | ForEach-Object { $_.Trim().Trim('"', "'") } | Where-Object { $_ })
$projects = Find-Projects $ProjectDir
if ($projects.Count -eq 0) { throw "프로젝트를 찾지 못했다. ($TemplatesPath/$SourceFileName 이 있는 폴더)" }
Write-Step "대상 프로젝트 $($projects.Count)개$(if ($Version) { ", 버전 $Version" })"

$rows = New-Object System.Collections.ArrayList

foreach ($proj in $projects) {
    $name = Split-Path -Leaf $proj
    $row = [pscustomobject]@{ 프로젝트 = $name; 템플릿 = ''; 현재 = ''; 대상 = ''; 결과 = ''; 경로 = $proj }
    try {
        $source = Read-Source $proj
        $ref = if ($Version) { $Version } elseif ($source.branch) { $source.branch } else { 'HEAD' }
        $row.템플릿 = $source.template
        $row.현재 = Format-Version $source
        $latest = Get-RemoteCommit $source.repo $ref
        $row.대상 = if ($latest) { "$ref ($($latest.Substring(0, 7)))" } else { "$ref (확인 불가)" }
        $dirty = Invoke-Git @('-C', $proj, 'status', '--porcelain')

        if ($List) {
            $state = if (-not $latest) { '확인 불가' } elseif ($latest -eq $source.commit) { '최신' } else { '갱신 필요' }
            if ($dirty) { $state += ', 작업 중 변경 있음' }
            $row.결과 = $state
            continue
        }

        if ($dirty) { $row.결과 = '건너뜀: Commit 하지 않은 변경이 있다'; continue }
        if (-not $latest) { $row.결과 = "건너뜀: 템플릿 저장소에서 '$ref' 를 찾지 못했다"; continue }

        Write-Step "$name 갱신"
        $initArgs = @{ ProjectDir = $proj; Update = $true }
        if (-not $SkipEntryFiles) { $initArgs.UpdateEntryFiles = $true }
        if ($Version) { $initArgs.Branch = $Version }
        # init 출력(Write-Host)은 숨기고, 공통 폴더에서 병합·유지한 파일만 결과에 남긴다.
        $log = @(& $InitScript @initArgs 6>&1 | ForEach-Object { "$_" })
        $kept   = @($log | Where-Object { $_ -match '^\s*keep\s+(\S+)' } | ForEach-Object { ($_ -split '\s+', 4)[2] })
        $merged = @($log | Where-Object { $_ -match '^\s*merge\s+(\S+)' } | ForEach-Object { ($_ -split '\s+', 4)[2] })
        $extra = ''
        if ($merged.Count -gt 0) { $extra += "; 병합: $($merged -join ', ')" }
        if ($kept.Count -gt 0)   { $extra += "; 충돌로 유지(확인 필요): $($kept -join ', ')" }

        $changed = Invoke-Git @('-C', $proj, 'status', '--porcelain')
        $after = Read-Source $proj
        $label = if ($Version) { "$Version ($($after.commit.Substring(0, 7)))" } else { Format-Version $after }
        if (-not $changed) { $row.결과 = "변경 없음 (이미 최신)$extra"; continue }

        Invoke-Git @('-C', $proj, 'add', '-A') | Out-Null
        Invoke-Git @('-C', $proj, 'commit', '-q', '-m', "템플릿 갱신: $label") | Out-Null
        $files = @($changed -split "`n").Count
        $row.결과 = "Commit: 템플릿 갱신 $label (파일 $files 개)$extra"

        if ($Push) {
            Invoke-Git @('-C', $proj, 'push', '-q') -AllowFail | Out-Null
            $row.결과 += $(if ($script:GitExit -eq 0) { ', Push 완료' } else { ', Push 실패 (직접 git push)' })
        }
    } catch {
        $row.결과 = "실패: $($_.Exception.Message -replace "`r?`n", ' ')"
    } finally {
        [void]$rows.Add($row)
    }
}

Write-Step $(if ($List) { '프로젝트별 템플릿 버전' } else { '결과' })
$rows | Select-Object 프로젝트, 템플릿, 현재, 대상, 결과 | Format-Table -AutoSize -Wrap | Out-String -Width 4096 | Write-Host
if (-not $List) {
    Write-Info "결과는 각 프로젝트에서 git show --stat 으로 확인한다.$(if (-not $Push) { ' Push 는 -Push 를 주거나 직접 한다.' })"
}
if (@($rows | Where-Object { $_.결과 -like '실패*' }).Count -gt 0) { exit 1 }
exit 0
