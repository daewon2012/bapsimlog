<#
.SYNOPSIS
    AI 템플릿 저장소에서 선택한 템플릿만 Sparse checkout으로 받아 프로젝트의 .ai/templates/ 에 복사하고
    프로젝트 루트 구조를 만든다. (Git Submodule을 사용하지 않는다)

.DESCRIPTION
    동작 순서:
      0. 새 프로젝트면 이름을 입력받아 <현재 위치>\<이름> 폴더를 만든다. (이름은 항상 입력받는다)
         -Template 이 없으면 templates/ 폴더 목록(AGENTS.md가 있는 폴더)을 메뉴로 보여 주고 고르게 한다.
      1. 템플릿 저장소를 임시 폴더에 Clone 한다. (--sparse --filter=blob:none --depth 1, 루트 파일만 Checkout)
      2. Checkout 없이 Git tree에서 templates/ 아래 폴더 목록을 구한다.
      3. 선택한 템플릿이 저장소에 있는지 확인한다.
         (AGENTS.md가 있는 폴더만 템플릿이다. 그 밖의 폴더(Tools/, src/ 등)는 모든 프로젝트 공통 폴더다)
      4. Sparse checkout으로 common/, templates/<공통 폴더>/, templates/<선택>/ 만 받는다.
      5. .git 과 Secret·생성물을 제외하고 프로젝트의 .ai/templates/ 로 복사한 뒤 임시 폴더를 지운다.
         → 선택하지 않은 템플릿은 프로젝트에 남지 않는다. .ai/templates/ 는 일반 파일로 Commit 한다.
      6. 템플릿 파일을 프로젝트 루트로 복사하고, 이어서 공통 폴더(templates/Tools → Tools/ 등)를 복사한다.
         같은 경로의 파일이 둘 다 있으면 템플릿 파일이 우선한다.

    실행 결과 (프로젝트 루트 기준):

      <project>/
      ├── src/            ← 소스 코드 ({TEMPLATE}/src 골격을 복사)
      ├── TASKS/          ← TASK 수행 결과
      ├── docs/           ← 프로젝트 산출 문서
      ├── PLAN/           ← 요구사항·Resource 입력 ({TEMPLATE}/PLAN 복사)
      ├── Tools/          ← 개발 PC 도구 (templates/Tools 공통 폴더 복사, Secret 제외)
      ├── TASKS.md        ← 프로젝트 작업 목록 ({TEMPLATE}/TASKS.md 복사)
      ├── GLOSSARY.md
      ├── PROJECT.md      ← 프로젝트 정보·선택한 템플릿·경로 규칙 (생성)
      ├── AGENTS.md       ← AI 진입점 ({TEMPLATE}/AGENTS.md 복사)
      ├── CLAUDE.md
      ├── GEMINI.md
      └── .ai/templates/  ← 템플릿 복사본 (읽기 전용, .git 없음)
          ├── README.md, init-project.ps1, .source.json
          ├── common/
          └── templates/
              ├── Tools/, src/        ← 공통 폴더 (프로젝트 루트로 복사하는 원본)
              └── <Template>/         ← 선택한 템플릿만 있다

    - 이미 있는 파일은 덮어쓰지 않는다. (-UpdateEntryFiles 사용 시 AGENTS/CLAUDE/GEMINI.md만 갱신)
    - 복사한 Markdown의 {TEMPLATE} 표기는 .ai/templates/templates/<Template> 경로로 바꾼다.
    - Commit은 하지 않는다. 결과를 확인한 뒤 직접 Commit 한다.

.PARAMETER Template
    사용할 템플릿 이름 (templates/ 아래 폴더 이름. 예: app, game, install).
    생략하면 .ai/templates/.source.json 의 값을 쓰고, 그것도 없으면 templates/ 폴더 목록을 메뉴로 보여 주고 고르게 한다.

.PARAMETER ProjectDir
    -Update 전용. 갱신할 프로젝트 루트 (생략하면 현재 폴더. update-projects.ps1 이 사용한다).
    새 프로젝트를 만들 때는 쓰지 않는다. 항상 <현재 위치>\<입력한 이름> 에 만든다.

.PARAMETER Branch
    템플릿 저장소 Branch (생략하면 .source.json 의 값, 없으면 기본 Branch)

.PARAMETER Update
    .ai/templates/ 를 템플릿 저장소의 최신 내용으로 교체한다. (-Template 으로 다른 템플릿으로 바꿀 수도 있다)
    프로젝트 루트 파일은 건드리지 않는다. 진입 파일도 갱신하려면 -UpdateEntryFiles 를 함께 쓴다.

.PARAMETER UpdateEntryFiles
    AGENTS.md, CLAUDE.md, GEMINI.md를 템플릿 기준으로 다시 복사한다.
    (TASKS.md, PLAN/, GLOSSARY.md, src/, docs/, TASKS/, PROJECT.md는 절대 덮어쓰지 않는다)

.NOTES
    템플릿 저장소는 이 스크립트가 들어 있는 저장소(origin URL, 없으면 그 폴더)를 쓴다.
    프로젝트의 .ai/templates/ 복사본에서 실행하면 .source.json 에 기록된 저장소를 쓴다.
    install-command.ps1 로 등록하면 어느 폴더에서나 New-AIProject (별칭 ai-init) 로 실행할 수 있다.

.EXAMPLE
    # 프로젝트를 만들 상위 폴더에서 실행 → 이름 입력 → 템플릿 메뉴 선택 → <현재 위치>\<이름> 에 생성
    cd D:\Projects
    New-AIProject

.EXAMPLE
    # 템플릿을 지정해서 생성 (이름은 항상 입력받는다)
    New-AIProject -Template app

.EXAMPLE
    # 초기화한 프로젝트에서 템플릿 최신화 + 진입 파일 갱신
    .\.ai\templates\init-project.ps1 -Update -UpdateEntryFiles
#>
[CmdletBinding()]
param(
    [string]$Template,
    [string]$ProjectDir,
    [string]$Branch,
    [switch]$Update,
    [switch]$UpdateEntryFiles
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$TemplatesPath   = '.ai/templates'
$SourceFileName  = '.source.json'                     # 받아 온 저장소·템플릿·Commit 기록
$TemplateMarker  = 'AGENTS.md'                        # templates/ 아래에서 이 파일이 있는 폴더만 템플릿이다
$Placeholder     = '{TEMPLATE}'
$NameMarker      = '<선택한 Template>'
$Utf8NoBom       = New-Object System.Text.UTF8Encoding $false
$ExcludeNames    = @('.env')                          # Secret 파일은 복사하지 않는다
$ExcludePatterns = @('*.bak', '*.pyc')
$ExcludeDirs     = @('__pycache__', '.git')
$SkipRefreshDirs = @('src')                           # -Update 때 갱신하지 않는 공통 폴더 (프로젝트 데이터가 섞인다)

function Write-Step([string]$msg) { Write-Host "==> $msg" -ForegroundColor Cyan }
function Write-Info([string]$msg) { Write-Host "    $msg" }
function Write-Skip([string]$msg) { Write-Host "    skip  $msg" -ForegroundColor DarkGray }
function Write-Done([string]$msg) { Write-Host "    copy  $msg" -ForegroundColor Green }

function Invoke-Git {
    param([string[]]$GitArgs, [switch]$AllowFail)
    # Windows PowerShell 5.1은 Native 명령의 stderr를 오류로 취급하므로 이 함수 안에서만 완화한다.
    $ErrorActionPreference = 'Continue'
    $out = & git @GitArgs 2>&1 | ForEach-Object { "$_" }
    if ($LASTEXITCODE -ne 0 -and -not $AllowFail) {
        throw "git $($GitArgs -join ' ') 실패:`n$($out -join "`n")"
    }
    if ($LASTEXITCODE -ne 0) { return $null }
    return ($out -join "`n").Trim()
}

function Test-SamePath([string]$a, [string]$b) {
    return ($a.TrimEnd('\', '/') -replace '\\', '/') -eq ($b.TrimEnd('\', '/') -replace '\\', '/')
}

function Test-Excluded([System.IO.FileInfo]$file, [string]$relPath) {
    if ($ExcludeNames -contains $file.Name) { return $true }
    foreach ($p in $ExcludePatterns) { if ($file.Name -like $p) { return $true } }
    foreach ($d in ($relPath -split '[\\/]')) { if ($ExcludeDirs -contains $d) { return $true } }
    return $false
}

# 복사한 Markdown의 {TEMPLATE} 표기를 실제 경로로 바꾼다.
# 정의·규칙 줄("`{TEMPLATE}` = ...", "`{TEMPLATE}/`로 시작...")은 템플릿 안 지침서가
# 계속 {TEMPLATE} 표기를 쓰므로 그대로 둔다.
function Convert-TemplateText([string]$text, [string]$templateName, [string]$templateRel) {
    $lines = $text -split "(?<=`n)"
    $sb = New-Object System.Text.StringBuilder
    foreach ($line in $lines) {
        $l = $line.Replace($NameMarker, $templateName)
        if ($l -notmatch '`\{TEMPLATE\}(` =|/`로 시작)') { $l = $l.Replace($Placeholder, $templateRel) }
        [void]$sb.Append($l)
    }
    return $sb.ToString()
}

function Copy-TemplateFile {
    param([string]$Source, [string]$Dest, [string]$Display, [bool]$Overwrite = $false)
    if ((Test-Path -LiteralPath $Dest) -and -not $Overwrite) { Write-Skip "$Display (이미 있음)"; return }
    $dir = Split-Path -Parent $Dest
    if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }
    if ($Source -like '*.md') {
        $text = [System.IO.File]::ReadAllText($Source, $Utf8NoBom)
        $text = Convert-TemplateText $text $script:TemplateName $script:TemplateRel
        [System.IO.File]::WriteAllText($Dest, $text, $Utf8NoBom)
    } else {
        Copy-Item -LiteralPath $Source -Destination $Dest -Force
    }
    Write-Done $Display
}

function Copy-TemplateDir([string]$SourceDir, [string]$DestDir, [string]$Display) {
    if (-not (Test-Path -LiteralPath $SourceDir)) { Write-Skip "$Display (템플릿에 없음)"; return }
    $root = (Resolve-Path -LiteralPath $SourceDir).ProviderPath.TrimEnd('\', '/')
    Get-ChildItem -LiteralPath $root -Recurse -File -Force | ForEach-Object {
        $rel = $_.FullName.Substring($root.Length).TrimStart('\', '/')
        if (Test-Excluded $_ $rel) { return }
        $relDisplay = $rel -replace '\\', '/'
        if ($Display) { $relDisplay = "$Display/$relDisplay" }
        Copy-TemplateFile -Source $_.FullName -Dest (Join-Path $DestDir $rel) -Display $relDisplay
    }
}

function Ensure-Dir([string]$path, [string]$display) {
    if (-not (Test-Path -LiteralPath $path)) { New-Item -ItemType Directory -Force -Path $path | Out-Null }
    if (-not (Get-ChildItem -LiteralPath $path -Force | Select-Object -First 1)) {
        [System.IO.File]::WriteAllText((Join-Path $path '.gitkeep'), '', $Utf8NoBom)
        Write-Done "$display/.gitkeep"
    } else { Write-Skip "$display/ (이미 있음)" }
}

function Read-TextOrNull([string]$path) {
    # 텍스트 파일이면 줄바꿈을 LF로 맞춘 내용을, 바이너리(NUL 포함)면 $null을 돌려준다.
    $bytes = [System.IO.File]::ReadAllBytes($path)
    if ([Array]::IndexOf($bytes, [byte]0) -ge 0) { return $null }
    return $Utf8NoBom.GetString($bytes).TrimStart([char]0xFEFF).Replace("`r`n", "`n")
}

function Test-SameContent([string]$projectFile, [string]$templateFile) {
    # 템플릿 파일을 init이 복사했을 때의 내용(Markdown은 {TEMPLATE} 변환 후)과 프로젝트 파일이 같은가.
    # 다른 PC에서 Clone하면 core.autocrlf 때문에 CRLF가 될 수 있으므로 줄바꿈 차이는 무시한다.
    $p = Read-TextOrNull $projectFile
    $t = Read-TextOrNull $templateFile
    if ($null -eq $p -or $null -eq $t) {
        return (Get-FileHash -LiteralPath $projectFile).Hash -eq (Get-FileHash -LiteralPath $templateFile).Hash
    }
    if ($templateFile -like '*.md') { $t = Convert-TemplateText $t $script:TemplateName $script:TemplateRel }
    return ($p -ceq $t)
}

# 프로젝트 파일 = 이전 템플릿 + 프로젝트 수정. 이전 템플릿을 기준으로 새 템플릿과 3-way 병합한다.
# 충돌 없이 합쳐지면 프로젝트 파일에 쓰고 $true, 충돌·바이너리면 아무것도 바꾸지 않고 $false.
function Merge-ProjectFile([string]$projFile, [string]$oldFile, [string]$newFile) {
    $p = Read-TextOrNull $projFile
    $o = Read-TextOrNull $oldFile
    $n = Read-TextOrNull $newFile
    if ($null -eq $p -or $null -eq $o -or $null -eq $n) { return $false }
    if ($newFile -like '*.md') {
        $o = Convert-TemplateText $o $script:TemplateName $script:TemplateRel
        $n = Convert-TemplateText $n $script:TemplateName $script:TemplateRel
    }
    $work = Join-Path ([System.IO.Path]::GetTempPath()) ('ai-merge-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
    New-Item -ItemType Directory -Path $work | Out-Null
    try {
        $cur = Join-Path $work 'project'; $base = Join-Path $work 'base'; $theirs = Join-Path $work 'template'
        [System.IO.File]::WriteAllText($cur, $p, $Utf8NoBom)
        [System.IO.File]::WriteAllText($base, $o, $Utf8NoBom)
        [System.IO.File]::WriteAllText($theirs, $n, $Utf8NoBom)
        Invoke-Git @('merge-file', '-q', $cur, $base, $theirs) -AllowFail | Out-Null
        if ($LASTEXITCODE -ne 0) { return $false }
        $merged = [System.IO.File]::ReadAllText($cur, $Utf8NoBom)
        # 프로젝트 파일의 줄바꿈·BOM을 유지한다.
        $orig = [System.IO.File]::ReadAllBytes($projFile)
        $hasBom = $orig.Length -ge 3 -and $orig[0] -eq 0xEF -and $orig[1] -eq 0xBB -and $orig[2] -eq 0xBF
        if ($Utf8NoBom.GetString($orig).Contains("`r`n")) { $merged = $merged.Replace("`n", "`r`n") }
        [System.IO.File]::WriteAllText($projFile, $merged, (New-Object System.Text.UTF8Encoding $hasBom))
        return $true
    } finally {
        Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue
    }
}

# -Update 때 프로젝트 루트의 공통 폴더(Tools/ 등) 파일을 새 템플릿으로 갱신한다.
# 프로젝트가 고치지 않은 파일(이전 템플릿과 같은 파일)은 새 템플릿으로 바꾸고, 고친 파일은 3-way 병합한다.
# 병합이 충돌하면 프로젝트 파일을 그대로 두고 알려 준다.
# src/ 는 프로젝트 데이터(예: ssh_config의 서버 별칭)가 섞이므로 갱신하지 않는다.
function Update-SharedFiles([string]$oldRoot, [string]$newRoot) {
    $newTemplates = Join-Path $newRoot 'templates'
    $shared = @(Get-ChildItem -LiteralPath $newTemplates -Directory | Where-Object {
        -not (Test-Path -LiteralPath (Join-Path $_.FullName $TemplateMarker)) -and $SkipRefreshDirs -notcontains $_.Name })
    if ($shared.Count -eq 0) { return }
    Write-Step "공통 폴더 갱신 ($(($shared | ForEach-Object { "$($_.Name)/" }) -join ', '), 프로젝트가 고친 파일은 병합)"
    foreach ($dir in $shared) {
        $root = $dir.FullName.TrimEnd('\', '/')
        Get-ChildItem -LiteralPath $root -Recurse -File -Force | ForEach-Object {
            $rel = $_.FullName.Substring($root.Length).TrimStart('\', '/')
            if (Test-Excluded $_ $rel) { return }
            $display = "$($dir.Name)/" + ($rel -replace '\\', '/')
            $projFile = Join-Path (Join-Path $ProjectDir $dir.Name) $rel
            if (-not (Test-Path -LiteralPath $projFile)) { return }               # 없는 파일은 뒤의 복사 단계에서 만든다
            if (Test-SameContent $projFile $_.FullName) { return }                # 이미 최신
            $oldFile = Join-Path (Join-Path (Join-Path $oldRoot 'templates') $dir.Name) $rel
            $hasOld = Test-Path -LiteralPath $oldFile
            if ($hasOld) {
                $oldText = Read-TextOrNull $oldFile; $newText = Read-TextOrNull $_.FullName
                if ($null -ne $oldText -and $oldText -ceq $newText) { return }      # 템플릿에서 바뀌지 않은 파일: 프로젝트 수정 유지
            }
            if ($hasOld -and (Test-SameContent $projFile $oldFile)) {
                Copy-TemplateFile -Source $_.FullName -Dest $projFile -Display $display -Overwrite $true
            } elseif ($hasOld -and (Merge-ProjectFile $projFile $oldFile $_.FullName)) {
                Write-Host "    merge $display (프로젝트에서 고친 부분을 유지하고 템플릿 변경을 합쳤다)" -ForegroundColor Green
            } else {
                Write-Host "    keep  $display (프로젝트에서 고친 부분이 템플릿 변경과 겹쳐 유지한다. 필요하면 upload-projects.ps1 로 템플릿에 반영하고, 템플릿 버전으로 바꾸려면 이 파일을 지우고 다시 실행한다)" -ForegroundColor Yellow
            }
        }
    }
}

function Select-Template([string[]]$names) {
    Write-Step '템플릿 선택'
    for ($i = 0; $i -lt $names.Count; $i++) { Write-Info ("{0,2}) {1}" -f ($i + 1), $names[$i]) }
    while ($true) {
        $answer = (Read-Host "    번호 또는 이름 (1-$($names.Count))").Trim()
        if (-not $answer) { throw '템플릿을 선택하지 않았다.' }
        $n = 0
        if ([int]::TryParse($answer, [ref]$n) -and $n -ge 1 -and $n -le $names.Count) { return $names[$n - 1] }
        if ($names -contains $answer) { return $answer }
        Write-Host "    '$answer' 은(는) 목록에 없다." -ForegroundColor Yellow
    }
}

function Read-ProjectName {
    # 새 프로젝트 이름은 항상 입력받는다. 폴더 이름으로 쓸 수 없는 이름이면 다시 묻는다.
    $invalid = [System.IO.Path]::GetInvalidFileNameChars()
    while ($true) {
        $answer = Read-Host '    프로젝트 이름'
        if ($null -eq $answer) { throw '프로젝트 이름을 입력하지 않았다.' }
        $answer = $answer.Trim()
        if (-not $answer) { Write-Host '    이름을 입력한다. (취소: Ctrl+C)' -ForegroundColor Yellow; continue }
        if ($answer -eq '.' -or $answer -eq '..' -or $answer.IndexOfAny($invalid) -ge 0) {
            Write-Host "    '$answer' 은(는) 폴더 이름으로 쓸 수 없다." -ForegroundColor Yellow; continue
        }
        return $answer
    }
}

# templates/ 아래에서 템플릿 표식(AGENTS.md)이 있는 폴더 이름 목록
function Get-LocalTemplates([string]$root) {
    $dir = Join-Path $root 'templates'
    if (-not (Test-Path -LiteralPath $dir)) { return @() }
    return @(Get-ChildItem -LiteralPath $dir -Directory | Sort-Object Name |
        Where-Object { Test-Path -LiteralPath (Join-Path $_.FullName $TemplateMarker) } | ForEach-Object { $_.Name })
}

function Remove-Dir([string]$path) {
    if (-not (Test-Path -LiteralPath $path)) { return }
    # .git/objects 의 읽기 전용 파일까지 지운다.
    Get-ChildItem -LiteralPath $path -Recurse -Force -File | ForEach-Object { $_.Attributes = 'Normal' }
    Remove-Item -LiteralPath $path -Recurse -Force
}

# ---------------------------------------------------------------- 1. 프로젝트 루트
if (-not (Get-Command git -ErrorAction SilentlyContinue)) { throw 'git이 설치되어 있지 않다.' }

$scriptDir = $PSScriptRoot
$scriptParent = Split-Path -Parent $scriptDir
$inProjectCopy = (Split-Path -Leaf $scriptDir) -eq 'templates' -and (Split-Path -Leaf $scriptParent) -eq '.ai'
$ProjectName = $null

if ($inProjectCopy) {
    # 프로젝트의 .ai/templates/ 복사본에서 실행: 그 프로젝트가 대상이다.
    if ($ProjectDir) { throw '-ProjectDir 는 템플릿 저장소의 init-project.ps1 에서만 쓴다.' }
    $ProjectDir = Split-Path -Parent $scriptParent
} elseif ($Update) {
    # 템플릿 저장소에서 기존 프로젝트를 갱신: -ProjectDir, 없으면 현재 폴더
    if (-not $ProjectDir) { $ProjectDir = (Get-Location).ProviderPath }
    if (-not (Test-Path -LiteralPath $ProjectDir)) { throw "프로젝트 폴더가 없다: $ProjectDir" }
} else {
    # 새 프로젝트: 이름을 입력받아 <현재 위치>\<이름> 에 만든다.
    if ($ProjectDir) { throw '-ProjectDir 는 -Update 와 함께만 쓴다. 새 프로젝트는 현재 위치 아래에 입력한 이름으로 만든다.' }
    $here = (Get-Location).ProviderPath
    Write-Step "새 프로젝트 (위치: $here)"
    $ProjectName = Read-ProjectName
    $ProjectDir = Join-Path $here $ProjectName
    if (Test-Path -LiteralPath $ProjectDir -PathType Leaf) { throw "같은 이름의 파일이 있다: $ProjectDir" }
    if (Test-Path -LiteralPath $ProjectDir) { Write-Info "이미 있는 폴더를 사용한다: $ProjectDir (기존 파일은 덮어쓰지 않는다)" }
}

$tplRoot    = Join-Path $ProjectDir $TemplatesPath
$sourceFile = Join-Path $tplRoot $SourceFileName
$source     = $null
if (Test-Path -LiteralPath $sourceFile) {
    $source = [System.IO.File]::ReadAllText($sourceFile, $Utf8NoBom) | ConvertFrom-Json
}
$hasTemplates = (Test-Path -LiteralPath (Join-Path $tplRoot 'templates'))

# 템플릿 저장소에서 받아야 하면 Clone 전에 templates/ 폴더 목록 메뉴로 템플릿을 고른다.
if (-not ($hasTemplates -and -not $Update)) {
    if (-not $Template -and $source) { $Template = $source.template }
    if (-not $Template) {
        $localTemplates = Get-LocalTemplates $scriptDir
        if ($localTemplates.Count -eq 0) { throw "$scriptDir/templates 아래에 템플릿($TemplateMarker 가 있는 폴더)이 없다." }
        $Template = Select-Template $localTemplates
    }
}

if (-not (Test-Path -LiteralPath $ProjectDir)) { New-Item -ItemType Directory -Force -Path $ProjectDir | Out-Null }
$ProjectDir = (Resolve-Path -LiteralPath $ProjectDir).ProviderPath
$tplRoot    = Join-Path $ProjectDir $TemplatesPath
$sourceFile = Join-Path $tplRoot $SourceFileName
Write-Step "프로젝트 루트: $ProjectDir"

$gitTop = Invoke-Git @('-C', $ProjectDir, 'rev-parse', '--show-toplevel') -AllowFail
# 새 프로젝트는 상위 폴더가 Git 저장소여도 자기 저장소를 갖는다.
if ($gitTop -and $ProjectName) { $gitTop = if (Test-SamePath (Resolve-Path -LiteralPath $gitTop).ProviderPath $ProjectDir) { $gitTop } else { $null } }
if (-not $gitTop) {
    Write-Info 'Git 저장소가 아니므로 git init을 실행한다.'
    Invoke-Git @('-C', $ProjectDir, 'init') | Out-Null
}

if ($hasTemplates -and -not $Update) {
    # ------------------------------------------------------------ 2a. 이미 받아 둔 템플릿 사용
    $installed = @(Get-ChildItem -LiteralPath (Join-Path $tplRoot 'templates') -Directory |
        Where-Object { Test-Path -LiteralPath (Join-Path $_.FullName $TemplateMarker) } | ForEach-Object { $_.Name })
    if (-not $Template) {
        if ($source) { $Template = $source.template }
        elseif ($installed.Count -eq 1) { $Template = $installed[0] }
        else { throw "$TemplatesPath 에 템플릿이 여러 개 있다. -Template 을 지정한다. ($($installed -join ', '))" }
    }
    if ($installed -notcontains $Template) {
        throw "$TemplatesPath 에는 '$($installed -join ', ')' 템플릿만 있다. 다른 템플릿으로 바꾸려면 -Update -Template $Template 로 실행한다."
    }
    Write-Step "기존 템플릿 사용: $TemplatesPath/templates/$Template (최신화는 -Update)"
} else {
    # ------------------------------------------------------------ 2b. Sparse checkout으로 받아 복사
    # 템플릿 저장소: .source.json 에 기록된 저장소, 없으면 이 스크립트가 들어 있는 저장소(origin URL 또는 그 폴더)
    $RepoUrl = $null
    if ($source -and $source.repo) { $RepoUrl = $source.repo }
    if (-not $Branch -and $source -and $source.branch) { $Branch = $source.branch }
    if (-not $RepoUrl) {
        $scriptTop = Invoke-Git @('-C', $scriptDir, 'rev-parse', '--show-toplevel') -AllowFail
        if ($scriptTop -and (Test-SamePath (Resolve-Path -LiteralPath $scriptTop).ProviderPath $scriptDir)) {
            $RepoUrl = Invoke-Git @('-C', $scriptDir, 'remote', 'get-url', 'origin') -AllowFail
            if (-not $RepoUrl) { $RepoUrl = $scriptDir }   # origin이 없으면 이 저장소 자체를 사용
        }
    }
    if (-not $RepoUrl) { throw '템플릿 저장소를 알 수 없다. 템플릿 저장소 Clone 안의 init-project.ps1 (또는 New-AIProject) 로 실행한다.' }
    if (Test-Path -LiteralPath $RepoUrl) { $RepoUrl = (Resolve-Path -LiteralPath $RepoUrl).ProviderPath }

    $tmp = Join-Path ([System.IO.Path]::GetTempPath()) ('ai-template-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
    $oldCopy = $null
    try {
        Write-Step "템플릿 저장소 받기 (Sparse): $RepoUrl"
        $cloneArgs = @('clone', '--sparse', '--filter=blob:none', '--depth', '1')
        if ($Branch) { $cloneArgs += @('-b', $Branch) }
        $cloneArgs += @('--', $RepoUrl, $tmp)
        Invoke-Git $cloneArgs | Out-Null

        # 템플릿 목록: Checkout 없이 Git tree에서 읽는다.
        # AGENTS.md가 있는 폴더는 템플릿, 없는 폴더(Tools/, src/ 등)는 공통 폴더다.
        $dirs  = @((Invoke-Git @('-C', $tmp, 'ls-tree', '-d', '--name-only', 'HEAD', 'templates/')) -split "`n" |
            ForEach-Object { ($_ -replace '^templates/', '').Trim() } | Where-Object { $_ })
        $files = @((Invoke-Git @('-C', $tmp, 'ls-tree', '--name-only', '-r', 'HEAD', 'templates/')) -split "`n")
        $available = @($dirs | Where-Object { $files -contains "templates/$_/$TemplateMarker" })
        $sharedDirs = @($dirs | Where-Object { $available -notcontains $_ })
        if ($available.Count -eq 0) { throw "템플릿 저장소의 templates/ 아래에 템플릿($TemplateMarker 가 있는 폴더)이 없다." }

        if ($available -notcontains $Template) { throw "템플릿 저장소($RepoUrl)에 템플릿 '$Template' 이 없다. 사용 가능: $($available -join ', ') (로컬에서 추가하고 아직 Push하지 않은 템플릿이면 먼저 Push한다)" }

        $sparse = @('common') + @($sharedDirs | ForEach-Object { "templates/$_" }) + @("templates/$Template")
        Write-Step "Sparse checkout: $(($sparse | ForEach-Object { "$_/" }) -join ', ')"
        Invoke-Git (@('-C', $tmp, 'sparse-checkout', 'set', '--cone') + $sparse) | Out-Null

        if ($source -and $source.template -and $source.template -ne $Template) {
            Write-Host "    주의: 템플릿을 '$($source.template)' → '$Template' 로 바꾼다." -ForegroundColor Yellow
            if (-not $UpdateEntryFiles) {
                Write-Host '          루트 AGENTS.md 등은 이전 템플릿 경로를 가리킨다. -UpdateEntryFiles 를 함께 쓰고 PROJECT.md를 수정한다.' -ForegroundColor Yellow
            }
        }

        $commit = Invoke-Git @('-C', $tmp, 'rev-parse', 'HEAD')
        $branchName = Invoke-Git @('-C', $tmp, 'rev-parse', '--abbrev-ref', 'HEAD') -AllowFail

        Write-Step "$TemplatesPath 에 복사 (.git 제외)"
        if (Test-Path -LiteralPath $tplRoot) {
            Write-Info "기존 $TemplatesPath 를 교체한다."
            # 이전 복사본은 공통 폴더 갱신(프로젝트가 수정했는지 판단)에 쓰고 마지막에 지운다.
            $oldCopy = Join-Path (Split-Path -Parent $tplRoot) ('.templates-old-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
            Rename-Item -LiteralPath $tplRoot -NewName (Split-Path -Leaf $oldCopy)
        }
        New-Item -ItemType Directory -Force -Path $tplRoot | Out-Null
        Get-ChildItem -LiteralPath $tmp -Force | Where-Object { $_.Name -ne '.git' } | ForEach-Object {
            Copy-Item -LiteralPath $_.FullName -Destination $tplRoot -Recurse -Force
        }
        # 템플릿 저장소에 실수로 들어간 Secret·생성물이 프로젝트로 퍼지지 않게 한 번 더 걸러 낸다.
        $tplRootFull = (Resolve-Path -LiteralPath $tplRoot).ProviderPath.TrimEnd('\', '/')
        Get-ChildItem -LiteralPath $tplRootFull -Recurse -File -Force | Where-Object {
            Test-Excluded $_ $_.FullName.Substring($tplRootFull.Length).TrimStart('\', '/')
        } | ForEach-Object {
            Write-Host "    제외  $($_.FullName.Substring($tplRootFull.Length).TrimStart('\', '/') -replace '\\', '/')" -ForegroundColor Yellow
            Remove-Item -LiteralPath $_.FullName -Force
        }
        Get-ChildItem -LiteralPath $tplRootFull -Recurse -Directory -Force |
            Where-Object { $ExcludeDirs -contains $_.Name } | ForEach-Object { Remove-Dir $_.FullName }

        $newBranch = if ($Branch) { $Branch } elseif ($branchName -and $branchName -ne 'HEAD') { $branchName } else { '' }
        # 같은 템플릿 Commit을 다시 받으면 날짜를 유지한다. (내용이 같으면 .source.json 도 바뀌지 않게)
        $date = Get-Date -Format 'yyyy-MM-dd'
        if ($source -and $source.commit -eq $commit -and $source.template -eq $Template -and $source.date) { $date = $source.date }   # $source = 이전 .source.json
        $source = [ordered]@{ repo = $RepoUrl; branch = $newBranch; template = $Template; commit = $commit; date = $date }
        # ConvertTo-Json 은 PowerShell 5.1과 7의 출력 형식이 달라 직접 쓴다.
        $jsonLines = @($source.Keys | ForEach-Object { '  "{0}": "{1}"' -f $_, ($source[$_] -replace '\\', '\\' -replace '"', '\"') })
        [System.IO.File]::WriteAllText($sourceFile, "{`n" + ($jsonLines -join ",`n") + "`n}`n", $Utf8NoBom)
        $source = [pscustomobject]$source
        Write-Done "$TemplatesPath (templates/$Template, commit $($commit.Substring(0, 7)))"

        if ($oldCopy) {
            $script:TemplateName = $Template
            $script:TemplateRel  = "$TemplatesPath/templates/$Template"
            Update-SharedFiles $oldCopy $tplRoot
        }
    } finally {
        Remove-Dir $tmp
        if ($oldCopy) { Remove-Dir $oldCopy }
    }
}

$script:TemplateName = $Template
$script:TemplateRel  = "$TemplatesPath/templates/$Template"
$tplDir = Join-Path (Join-Path $tplRoot 'templates') $Template
if (-not (Test-Path -LiteralPath $tplDir)) { throw "템플릿 폴더가 없다: $tplDir" }
$tplUrl    = if ($source) { $source.repo } else { '' }
$tplCommit = if ($source -and $source.commit) { $source.commit.Substring(0, [Math]::Min(7, $source.commit.Length)) } else { '' }

# ---------------------------------------------------------------- 3. 파일 복사
Write-Step 'AI 진입 파일'
foreach ($f in @('AGENTS.md', 'CLAUDE.md', 'GEMINI.md')) {
    $src = Join-Path $tplDir $f
    if (Test-Path -LiteralPath $src) {
        Copy-TemplateFile -Source $src -Dest (Join-Path $ProjectDir $f) -Display $f -Overwrite:([bool]$UpdateEntryFiles)
    }
}

Write-Step '프로젝트 작업 파일 (기존 파일은 유지)'
foreach ($f in @('TASKS.md', 'GLOSSARY.md')) {
    $src = Join-Path $tplDir $f
    if (Test-Path -LiteralPath $src) { Copy-TemplateFile -Source $src -Dest (Join-Path $ProjectDir $f) -Display $f }
}
Copy-TemplateDir (Join-Path $tplDir 'PLAN')  (Join-Path $ProjectDir 'PLAN')  'PLAN'
Copy-TemplateDir (Join-Path $tplDir 'Tools') (Join-Path $ProjectDir 'Tools') 'Tools'
Copy-TemplateDir (Join-Path $tplDir 'src')   (Join-Path $ProjectDir 'src')   'src'

# templates/ 아래 공통 폴더(AGENTS.md가 없는 폴더)를 같은 이름으로 프로젝트 루트에 복사한다.
# 템플릿을 먼저 복사했으므로 같은 경로는 템플릿 파일이 남는다.
Write-Step '공통 폴더 (templates/<공통 폴더> → 프로젝트 루트, 기존 파일은 유지)'
Get-ChildItem -LiteralPath (Join-Path $tplRoot 'templates') -Directory |
    Where-Object { -not (Test-Path -LiteralPath (Join-Path $_.FullName $TemplateMarker)) } | ForEach-Object {
        Copy-TemplateDir $_.FullName (Join-Path $ProjectDir $_.Name) $_.Name
    }

Write-Step '프로젝트 폴더 (템플릿에 없어도 만든다)'
foreach ($d in @('src', 'docs', 'PLAN', 'TASKS')) {
    Ensure-Dir (Join-Path $ProjectDir $d) $d
}

# ---------------------------------------------------------------- 4. PROJECT.md
Write-Step 'PROJECT.md'
$projectMd = Join-Path $ProjectDir 'PROJECT.md'
if (Test-Path -LiteralPath $projectMd) {
    Write-Skip 'PROJECT.md (이미 있음)'
} else {
    $guideDir = if (Test-Path -LiteralPath (Join-Path $tplDir 'SOP')) { 'SOP' } else { 'docs' }
    $name = if ($ProjectName) { $ProjectName } else { Split-Path -Leaf $ProjectDir }
    $today = Get-Date -Format 'yyyy-MM-dd'
    $content = @"
# $name

## 프로젝트 정보
| 항목 | 값 |
|---|---|
| 프로젝트 이름 | $name |
| 사용 템플릿 | ``$Template`` |
| 템플릿 위치 (``{TEMPLATE}``) | ``$($script:TemplateRel)`` |
| 템플릿 저장소 | ``$tplUrl`` |
| 초기화 시점 템플릿 Commit | ``$tplCommit`` |
| 초기화 일자 | $today |

## 프로젝트 개요
- (프로젝트 목적, 범위를 작성한다. 상세 요구사항은 ``PLAN/Require.md``에 작성한다.)

## 폴더 구조와 경로 규칙
문서에 적힌 경로는 ``{TEMPLATE}/``로 시작하는 경우만 템플릿 폴더(``$($script:TemplateRel)``) 기준이고, 그 밖의 모든 경로는 프로젝트 루트 기준이다.

| 위치 | 용도 | 비고 |
|---|---|---|
| ``AGENTS.md`` | AI 진입점 (CLAUDE.md, GEMINI.md는 AGENTS.md를 참조) | 템플릿에서 복사 |
| ``TASKS.md`` | 프로젝트 작업 목록. 프로젝트 수행 시 이 파일만 사용한다. | 템플릿에서 복사 |
| ``TASKS/{TASK 이름}/`` | TASK 수행 결과 (계획, report.md, open-request.md, 기타 파일) | |
| ``docs/`` | 프로젝트에서 생성하는 모든 문서 | |
| ``src/`` | 소스 코드, 테스트(``src/tests/``), 설정·env 파일 | 초기 골격은 템플릿에서 복사 |
| ``PLAN/`` | 요구사항·Resource 입력, ``PLAN/reference/`` 정리 결과 | 템플릿에서 복사 |
| ``GLOSSARY.md`` | 프로젝트 용어집 | 템플릿에서 복사 |
| ``Tools/`` | 개발 PC 설정 도구 (``.env``는 복사하지 않음) | 공통 폴더(``templates/Tools``)에서 복사 |
| ``$($script:TemplateRel)/$guideDir/``, ``$($script:TemplateRel)/TEST.md`` | 작업 지침서 | 템플릿 복사본, 읽기 전용 |
| ``$TemplatesPath/common/`` | 공통 규칙 | 템플릿 복사본, 읽기 전용 |
| ``$TemplatesPath/$SourceFileName`` | 받아 온 템플릿 저장소·Branch·Commit 기록 | 스크립트가 관리 |

## 템플릿 갱신
``$TemplatesPath/``는 Submodule이 아니라 선택한 템플릿만 들어 있는 복사본이며, 프로젝트 저장소에 일반 파일로 Commit 한다.
``````powershell
.\$($TemplatesPath -replace '/', '\')\init-project.ps1 -Update                     # 템플릿 최신화 ($TemplatesPath/ 만 교체)
.\$($TemplatesPath -replace '/', '\')\init-project.ps1 -Update -UpdateEntryFiles   # + AGENTS/CLAUDE/GEMINI.md 갱신
``````
- 변경 내용은 ``git diff $TemplatesPath``로 확인한 뒤 Commit 한다.
"@
    [System.IO.File]::WriteAllText($projectMd, $content.Replace("`r`n", "`n"), $Utf8NoBom)
    Write-Done 'PROJECT.md'
}

# ---------------------------------------------------------------- 5. .gitignore
Write-Step '.gitignore'
$gitignore = Join-Path $ProjectDir '.gitignore'
$wanted = @('# AI template: Secret / 생성물', 'Tools/setup-ssh/.env', 'src/env.*.local', '*.bak', '__pycache__/',
            'src/config/*.key', 'src/config/*.key.pub', 'src/config/*.key.old-*',
            'src/config/ssh_config.backup-*', 'src/config/.make-ssh-*/')
$existing = @()
if (Test-Path -LiteralPath $gitignore) { $existing = [System.IO.File]::ReadAllLines($gitignore, $Utf8NoBom) }
$missing = @($wanted | Where-Object { $existing -notcontains $_ })
if ($missing.Count -gt 0 -and ($missing | Where-Object { $_ -notlike '#*' })) {
    $prefix = ''
    if ($existing.Count -gt 0 -and $existing[-1] -ne '') { $prefix = "`n" }
    [System.IO.File]::AppendAllText($gitignore, $prefix + ($missing -join "`n") + "`n", $Utf8NoBom)
    Write-Done ".gitignore (+$($missing.Count) 줄)"
} else { Write-Skip '.gitignore (변경 없음)' }

# ---------------------------------------------------------------- 6. 결과
Write-Step '완료'
Write-Info "템플릿: $Template ($($script:TemplateRel), commit $tplCommit)"
Write-Info '다음 단계:'
Write-Info '  1. PLAN/Require.md, PLAN/Resource.md, PROJECT.md의 프로젝트 개요를 작성한다.'
Write-Info '  2. Tools/setup-ssh/env.example 을 참고해 Tools/setup-ssh/.env 를 만든다. (Commit 금지)'
Write-Info "  3. git status 로 결과를 확인하고 Commit 한다. ($TemplatesPath/ 포함)"
