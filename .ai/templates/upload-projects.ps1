<#
.SYNOPSIS
    개발 프로젝트에서 바뀐 템플릿 파일을 템플릿 저장소(이 스크립트가 있는 Clone)로 가져온다.

.DESCRIPTION
    프로젝트가 받아 간 템플릿 Commit(.ai/templates/.source.json 의 commit)을 기준(base)으로
    3-way 비교한다. 그래서 프로젝트가 바꾼 부분만 가져오고, 그 사이 템플릿 저장소에서 바뀐 내용은 되돌리지 않는다.

    비교 대상:
      | 구분         | 프로젝트 파일                     | 템플릿 저장소 파일                 |
      |--------------|-----------------------------------|------------------------------------|
      | 템플릿 복사본 | .ai/templates/**                  | 같은 경로                          |
      | 진입 파일     | AGENTS.md, CLAUDE.md, GEMINI.md   | templates/<Template>/<파일>        |
      | 공통 폴더     | Tools/** (기준 Commit에 있던 파일) | templates/Tools/**                 |

    가져오지 않는 것 (프로젝트 데이터):
      - src/, PLAN/, docs/, TASKS/, TASKS.md, GLOSSARY.md, PROJECT.md
        (공통 폴더 src/ 도 제외한다. src/config/ssh_config 에는 프로젝트 서버 별칭이 등록되기 때문이다)
      - .env, *.local, *.key, *.bak, __pycache__ 등 Secret·생성물
      - 공통 폴더에 프로젝트가 새로 만든 파일 (목록만 보여 준다. 필요하면 직접 복사한다)

    Markdown은 init-project.ps1 이 {TEMPLATE} 를 실제 경로로 바꿔 복사했으므로 거꾸로 되돌려 비교한다.
    되돌린 결과를 다시 변환했을 때 프로젝트 파일과 같지 않으면 '수동 반영'으로 표시하고 가져오지 않는다.

    결과 상태:
      변경 없음  프로젝트가 바꾸지 않았다
      수정/추가  가져온다 (템플릿 쪽은 그사이 바뀌지 않았다)
      병합       양쪽이 모두 바꿨고 자동으로 합쳐진다
      충돌       양쪽이 같은 곳을 바꿨다. 충돌 표시(<<<<<<<)를 넣어 가져오므로 정리해야 한다
      반영됨     템플릿에 이미 같은 내용이 있다
      수동 반영  자동으로 가져올 수 없다 (-Info 의 diff 를 보고 직접 반영한다)
      새 파일    공통 폴더에 프로젝트가 새로 만든 파일. 가져오지 않는다

    템플릿 저장소에 파일을 쓰기만 하고 Commit 하지 않는다. git diff 로 확인한 뒤 직접 Commit 한다.

.PARAMETER ProjectDir
    개발 프로젝트 폴더 경로. 여러 개를 줄 수 있다. (순서대로 가져온다)

.PARAMETER Info
    가져오지 않고 변경된 부분(목록과 diff)만 보여 준다.

.EXAMPLE
    # 변경된 부분 확인
    .\upload-projects.ps1 -ProjectDir D:\Projects\my-project -Info

.EXAMPLE
    # 템플릿 저장소로 가져오기
    .\upload-projects.ps1 -ProjectDir D:\Projects\my-project
    git diff
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true, Position = 0)][string[]]$ProjectDir,
    [switch]$Info
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$TemplatesPath   = '.ai/templates'
$SourceFileName  = '.source.json'
$TemplateMarker  = 'AGENTS.md'
$Placeholder     = '{TEMPLATE}'
$NameMarker      = '<선택한 Template>'
$EntryFiles      = @('AGENTS.md', 'CLAUDE.md', 'GEMINI.md')
$SkipSharedDirs  = @('src')                      # 공통 폴더지만 프로젝트 데이터가 섞이는 폴더
$ExcludeNames    = @('.env', $SourceFileName)
$ExcludePatterns = @('*.bak', '*.pyc', '*.key', '*.key.pub', '*.key.old-*', '*.local', 'ssh_config.backup-*')
$ExcludeDirs     = @('__pycache__', '.git')
$ApplyStates     = @('수정', '추가', '병합', '충돌')
$Utf8NoBom       = New-Object System.Text.UTF8Encoding $false
$script:GitExit  = 0
$script:TempDirs = New-Object System.Collections.ArrayList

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
    return ($out -join "`n")
}

function New-TempDir {
    $d = Join-Path ([System.IO.Path]::GetTempPath()) ('ai-upload-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
    New-Item -ItemType Directory -Path $d | Out-Null
    [void]$script:TempDirs.Add($d)
    return $d
}

function Test-Excluded([string]$relPath) {
    $name = Split-Path -Leaf $relPath
    if ($ExcludeNames -contains $name) { return $true }
    foreach ($p in $ExcludePatterns) { if ($name -like $p) { return $true } }
    foreach ($d in ($relPath -split '[\\/]')) { if ($ExcludeDirs -contains $d) { return $true } }
    return $false
}

function Read-TextOrNull([string]$path) {
    # 텍스트 파일이면 줄바꿈을 LF로 맞춘 내용을, 바이너리(NUL 포함)면 $null을 돌려준다.
    $bytes = [System.IO.File]::ReadAllBytes($path)
    if ([Array]::IndexOf($bytes, [byte]0) -ge 0) { return $null }
    return $Utf8NoBom.GetString($bytes).TrimStart([char]0xFEFF).Replace("`r`n", "`n")
}

# 줄바꿈(CRLF/LF) 차이는 같은 것으로 본다. 다른 PC에서 Clone하면 core.autocrlf 때문에 CRLF가 될 수 있다.
function Test-SameFile([string]$a, [string]$b) {
    $ta = Read-TextOrNull $a
    $tb = Read-TextOrNull $b
    if ($null -eq $ta -or $null -eq $tb) { return (Get-FileHash -LiteralPath $a).Hash -eq (Get-FileHash -LiteralPath $b).Hash }
    return $ta -ceq $tb
}

# 프로젝트 파일을 템플릿 저장소 파일과 같은 줄바꿈으로 맞춘 임시 파일을 만든다. (병합·복사용)
function New-NormalizedCopy([string]$source, [string]$styleFile, [string]$work) {
    $text = Read-TextOrNull $source
    if ($null -eq $text) { return $source }
    $useCrlf = $false
    $styleBytes = $null
    if ($styleFile -and (Test-Path -LiteralPath $styleFile)) {
        $styleBytes = [System.IO.File]::ReadAllBytes($styleFile)
        $useCrlf = $Utf8NoBom.GetString($styleBytes).Contains("`r`n")
    } elseif ($source -like '*.ps1' -or $source -like '*.cmd' -or $source -like '*.bat') {
        $useCrlf = $true                                     # .gitattributes 규칙과 같게
    }
    # BOM: 템플릿 파일을 따르고, 새 파일이면 프로젝트 파일을 따른다. (PowerShell 5.1은 한글 .ps1에 BOM이 필요하다)
    $bomSource = if ($styleBytes) { $styleBytes } else { [System.IO.File]::ReadAllBytes($source) }
    $hasBom = $bomSource.Length -ge 3 -and $bomSource[0] -eq 0xEF -and $bomSource[1] -eq 0xBB -and $bomSource[2] -eq 0xBF
    if ($useCrlf) { $text = $text.Replace("`n", "`r`n") }
    $out = Join-Path $work ([guid]::NewGuid().ToString('N') + '-' + (Split-Path -Leaf $source))
    [System.IO.File]::WriteAllText($out, $text, (New-Object System.Text.UTF8Encoding $hasBom))
    return $out
}

function Get-RelPath([string]$root, [string]$full) {
    return ($full.Substring($root.TrimEnd('\', '/').Length).TrimStart('\', '/') -replace '\\', '/')
}

# ------------------------------------------------ {TEMPLATE} 변환 (init-project.ps1 의 Convert-TemplateText 와 같은 규칙)
function Test-DefinitionLine([string]$line) { return $line -match '`\{TEMPLATE\}(` =|/`로 시작)' }

function ConvertTo-ProjectText([string]$text, [string]$name) {
    $rel = "$TemplatesPath/templates/$name"
    $sb = New-Object System.Text.StringBuilder
    foreach ($line in ($text -split "(?<=`n)")) {
        $l = $line.Replace($NameMarker, $name)
        if (-not (Test-DefinitionLine $l)) { $l = $l.Replace($Placeholder, $rel) }
        [void]$sb.Append($l)
    }
    return $sb.ToString()
}

function ConvertTo-TemplateText([string]$text, [string]$name) {
    $rel = "$TemplatesPath/templates/$name"
    $sb = New-Object System.Text.StringBuilder
    foreach ($line in ($text -split "(?<=`n)")) {
        if (Test-DefinitionLine $line) { $l = $line.Replace($rel, "$TemplatesPath/templates/$NameMarker") }
        else { $l = $line.Replace($rel, $Placeholder) }
        [void]$sb.Append($l)
    }
    return $sb.ToString()
}

# ------------------------------------------------ 기준 Commit의 템플릿 파일을 임시 폴더에 펼친다
$script:BaseCache = @{}
function Get-BaseTree([string]$commit) {
    if ($script:BaseCache.ContainsKey($commit)) { return $script:BaseCache[$commit] }
    Invoke-Git @('-C', $TplRepo, 'cat-file', '-e', "$commit^{commit}") -AllowFail | Out-Null
    if ($script:GitExit -ne 0) {
        Write-Info "기준 Commit $($commit.Substring(0, 7)) 이 로컬에 없어 fetch 한다."
        Invoke-Git @('-C', $TplRepo, 'fetch', '--tags', 'origin') -AllowFail | Out-Null
        Invoke-Git @('-C', $TplRepo, 'cat-file', '-e', "$commit^{commit}") -AllowFail | Out-Null
        if ($script:GitExit -ne 0) {
            throw "템플릿 저장소에 기준 Commit $commit 이 없다. 프로젝트가 다른 템플릿 저장소에서 받았거나 그 Commit이 Push되지 않았다."
        }
    }
    $dir  = New-TempDir
    $tree = Join-Path $dir 'tree'
    New-Item -ItemType Directory -Path $tree | Out-Null
    if (Get-Command tar -ErrorAction SilentlyContinue) {
        $archive = Join-Path $dir 'base.tar'
        Invoke-Git @('-C', $TplRepo, 'archive', '--format=tar', '-o', $archive, $commit) | Out-Null
        & tar -xf $archive -C $tree
        if ($LASTEXITCODE -ne 0) { throw "기준 Commit 압축 해제 실패: $archive" }
    } else {
        $archive = Join-Path $dir 'base.zip'
        Invoke-Git @('-C', $TplRepo, 'archive', '--format=zip', '-o', $archive, $commit) | Out-Null
        Expand-Archive -LiteralPath $archive -DestinationPath $tree
    }
    Remove-Item -LiteralPath $archive -Force
    $script:BaseCache[$commit] = $tree
    return $tree
}

# ------------------------------------------------ 파일 하나 판정
function Resolve-Item($it, [string]$baseDir, [string]$name, [string]$work) {
    $base    = Join-Path $baseDir $it.TplRel
    $ours    = Join-Path $TplRepo $it.TplRel
    $hasBase = Test-Path -LiteralPath $base -PathType Leaf
    $hasOurs = Test-Path -LiteralPath $ours -PathType Leaf
    $theirs  = $it.ProjFile
    $r = [pscustomobject]@{ State = ''; Kind = $it.Kind; TplRel = $it.TplRel; ProjRel = $it.ProjRel
                            Base = $(if ($hasBase) { $base } else { $null }); Theirs = $theirs; Merged = $null; Note = '' }

    if ($it.Transform) {
        $pText = Read-TextOrNull $theirs
        if ($hasBase) {
            $expected = ConvertTo-ProjectText (Read-TextOrNull $base) $name
            if ($expected -ceq $pText) { $r.State = '변경 없음'; return $r }
        }
        $tText = ConvertTo-TemplateText $pText $name
        if ((ConvertTo-ProjectText $tText $name) -cne $pText) {
            $r.State = '수동 반영'; $r.Note = '{TEMPLATE} 경로를 자동으로 되돌릴 수 없다'; return $r
        }
        $theirs = Join-Path $work ([guid]::NewGuid().ToString('N') + '-' + (Split-Path -Leaf $it.TplRel))
        [System.IO.File]::WriteAllText($theirs, $tText, $Utf8NoBom)
        $r.Theirs = $theirs
    } elseif ($hasBase -and (Test-SameFile $base $theirs)) {
        $r.State = '변경 없음'; return $r
    } else {
        $theirs = New-NormalizedCopy $theirs $(if ($hasOurs) { $ours } elseif ($hasBase) { $base } else { $null }) $work
        $r.Theirs = $theirs
    }

    if (-not $hasBase) {
        if (-not $hasOurs)                  { $r.State = '추가' }
        elseif (Test-SameFile $ours $theirs) { $r.State = '반영됨' }
        else { $r.State = '수동 반영'; $r.Note = '양쪽에서 각각 새로 만든 파일' }
        return $r
    }
    if (-not $hasOurs)                   { $r.State = '수동 반영'; $r.Note = '템플릿 저장소에서 삭제된 파일'; return $r }
    if (Test-SameFile $ours $base)       { $r.State = '수정'; return $r }
    if (Test-SameFile $ours $theirs)     { $r.State = '반영됨'; return $r }

    # 양쪽이 모두 바꿨다: git merge-file 로 3-way 병합을 미리 해 본다.
    $merged = Join-Path $work ([guid]::NewGuid().ToString('N') + '-' + (Split-Path -Leaf $it.TplRel))
    Copy-Item -LiteralPath $ours -Destination $merged
    Invoke-Git @('merge-file', '-L', '템플릿', '-L', '기준', '-L', '프로젝트', $merged, $base, $theirs) -AllowFail | Out-Null
    if ($script:GitExit -lt 0) { $r.State = '수동 반영'; $r.Note = '병합 실패'; return $r }
    $r.Merged = $merged
    if ($script:GitExit -eq 0) { $r.State = '병합' } else { $r.State = '충돌'; $r.Note = "충돌 $($script:GitExit)곳" }
    return $r
}

function Show-Diff($r, [string]$work) {
    $from = if ($r.Base) { $r.Base } else { $empty = Join-Path $work 'empty'; if (-not (Test-Path $empty)) { New-Item -ItemType File -Path $empty | Out-Null }; $empty }
    $to   = $r.Theirs
    Write-Host ''
    Write-Host "--- [$($r.State)] $($r.TplRel)   ← 프로젝트: $($r.ProjRel)" -ForegroundColor Cyan
    if ($r.Note) { Write-Host "    $($r.Note)" -ForegroundColor Yellow }
    $out = Invoke-Git @('-c', 'core.autocrlf=false', 'diff', '--no-index', '--no-color', '--', $from, $to) -AllowFail
    foreach ($line in ($out -split "`n")) {
        if ($line -match '^(diff --git|index |--- |\+\+\+ |warning: )') { continue }
        $color = if ($line.StartsWith('+')) { 'Green' } elseif ($line.StartsWith('-')) { 'Red' } elseif ($line.StartsWith('@@')) { 'Cyan' } else { 'Gray' }
        Write-Host $line -ForegroundColor $color
    }
}

# ================================================================ 실행
if (-not (Get-Command git -ErrorAction SilentlyContinue)) { throw 'git이 설치되어 있지 않다.' }
$TplRepo = $PSScriptRoot
$top = Invoke-Git @('-C', $TplRepo, 'rev-parse', '--show-toplevel') -AllowFail
if ($script:GitExit -ne 0 -or ((Resolve-Path -LiteralPath $top.Trim()).ProviderPath.TrimEnd('\', '/') -ne $TplRepo.TrimEnd('\', '/'))) {
    throw "이 스크립트는 템플릿 저장소 Clone의 루트에서 실행한다. (프로젝트의 $TemplatesPath 안에 있는 복사본은 쓰지 않는다)"
}
$tplOrigin = (Invoke-Git @('-C', $TplRepo, 'remote', 'get-url', 'origin') -AllowFail).Trim()
if ($script:GitExit -ne 0) { $tplOrigin = '' }
$tplDirty = (Invoke-Git @('-C', $TplRepo, 'status', '--porcelain')).Trim()

Write-Step "템플릿 저장소: $TplRepo"
if ($tplDirty -and -not $Info) { Write-Warn '템플릿 저장소에 Commit 하지 않은 변경이 있다. 가져온 변경과 섞이므로 git diff 로 구분해서 확인한다.' }

# "a,b" 처럼 한 문자열로 들어온 목록도 받는다. (pwsh -File 로 실행하면 배열이 한 문자열로 전달된다)
$ProjectDir = @($ProjectDir | ForEach-Object { $_ -split ',' } | ForEach-Object { $_.Trim().Trim('"', "'") } | Where-Object { $_ })
$allResults = New-Object System.Collections.ArrayList
$needManual = $false

try {
    foreach ($p in $ProjectDir) {
        if (-not (Test-Path -LiteralPath $p)) { Write-Warn "프로젝트 폴더가 없다: $p"; $needManual = $true; continue }
        $proj = (Resolve-Path -LiteralPath $p).ProviderPath.TrimEnd('\', '/')
        $sourceFile = Join-Path $proj "$TemplatesPath/$SourceFileName"
        Write-Step "프로젝트: $proj"
        if (-not (Test-Path -LiteralPath $sourceFile)) { Write-Warn "$TemplatesPath/$SourceFileName 이 없다. init-project.ps1 로 만든 프로젝트가 아니다."; $needManual = $true; continue }
        $source = [System.IO.File]::ReadAllText($sourceFile, $Utf8NoBom) | ConvertFrom-Json
        $name   = $source.template
        $commit = $source.commit
        Write-Info "템플릿: $name, 기준 Commit: $($commit.Substring(0, 7))$(if ($source.branch) { " ($($source.branch))" })"

        $repoNorm = ($source.repo -replace '\\', '/').TrimEnd('/')
        if ($repoNorm -ne ($TplRepo -replace '\\', '/').TrimEnd('/') -and $repoNorm -ne ($tplOrigin -replace '\\', '/').TrimEnd('/')) {
            Write-Warn "프로젝트가 받아 온 저장소($($source.repo))가 이 템플릿 저장소와 다르다. 기준 Commit이 있으면 계속한다."
        }

        $baseDir = Get-BaseTree $commit
        $work    = New-TempDir

        # ---- 비교할 파일 목록
        $items = New-Object System.Collections.ArrayList
        $copyRoot = Join-Path $proj $TemplatesPath
        Get-ChildItem -LiteralPath $copyRoot -Recurse -File -Force | ForEach-Object {
            $rel = Get-RelPath $copyRoot $_.FullName
            if (-not (Test-Excluded $rel)) {
                [void]$items.Add([pscustomobject]@{ Kind = '템플릿 복사본'; TplRel = $rel; ProjFile = $_.FullName; ProjRel = "$TemplatesPath/$rel"; Transform = $false })
            }
        }
        foreach ($f in $EntryFiles) {
            $pf = Join-Path $proj $f
            if (Test-Path -LiteralPath $pf -PathType Leaf) {
                [void]$items.Add([pscustomobject]@{ Kind = '진입 파일'; TplRel = "templates/$name/$f"; ProjFile = $pf; ProjRel = $f; Transform = ($f -like '*.md') })
            }
        }
        $newFiles = New-Object System.Collections.ArrayList
        $baseTemplates = Join-Path $baseDir 'templates'
        if (Test-Path -LiteralPath $baseTemplates) {
            Get-ChildItem -LiteralPath $baseTemplates -Directory | Where-Object {
                -not (Test-Path -LiteralPath (Join-Path $_.FullName $TemplateMarker)) -and $SkipSharedDirs -notcontains $_.Name
            } | ForEach-Object {
                $shared = $_.Name
                $baseShared = $_.FullName
                $projShared = Join-Path $proj $shared
                $baseRels = @{}
                Get-ChildItem -LiteralPath $baseShared -Recurse -File -Force | ForEach-Object {
                    $rel = Get-RelPath $baseShared $_.FullName
                    $baseRels[$rel] = $true
                    $pf = Join-Path $projShared $rel
                    if (-not (Test-Excluded $rel) -and (Test-Path -LiteralPath $pf -PathType Leaf)) {
                        [void]$items.Add([pscustomobject]@{ Kind = '공통 폴더'; TplRel = "templates/$shared/$rel"; ProjFile = $pf; ProjRel = "$shared/$rel"; Transform = ($rel -like '*.md') })
                    }
                }
                if (Test-Path -LiteralPath $projShared) {
                    Get-ChildItem -LiteralPath $projShared -Recurse -File -Force | ForEach-Object {
                        $rel = Get-RelPath $projShared $_.FullName
                        if (-not $baseRels.ContainsKey($rel) -and -not (Test-Excluded $rel)) {
                            [void]$newFiles.Add([pscustomobject]@{ State = '새 파일'; Kind = '공통 폴더'; TplRel = "templates/$shared/$rel"; ProjRel = "$shared/$rel"
                                                                   Base = $null; Theirs = $_.FullName; Merged = $null; Note = '가져오지 않음. 필요하면 직접 복사한다' })
                        }
                    }
                }
            }
        }

        # ---- 판정
        $results = New-Object System.Collections.ArrayList
        foreach ($it in $items) {
            $r = Resolve-Item $it $baseDir $name $work
            if ($r.State -ne '변경 없음') { [void]$results.Add($r) }
        }
        foreach ($n in $newFiles) { [void]$results.Add($n) }

        if ($results.Count -eq 0) { Write-Info '템플릿으로 가져올 변경이 없다.'; continue }

        $results | Select-Object @{ n = '상태'; e = { $_.State } }, @{ n = '구분'; e = { $_.Kind } },
                                 @{ n = '템플릿 경로'; e = { $_.TplRel } }, @{ n = '프로젝트 파일'; e = { $_.ProjRel } },
                                 @{ n = '비고'; e = { $_.Note } } |
            Format-Table -AutoSize | Out-String -Width 4096 | Write-Host

        if ($Info) {
            foreach ($r in $results) { if ($r.State -ne '반영됨') { Show-Diff $r $work } }
        } else {
            foreach ($r in $results) {
                if ($ApplyStates -notcontains $r.State) {
                    if ($r.State -eq '수동 반영') { $needManual = $true }
                    continue
                }
                $dest = Join-Path $TplRepo $r.TplRel
                $destDir = Split-Path -Parent $dest
                if (-not (Test-Path -LiteralPath $destDir)) { New-Item -ItemType Directory -Force -Path $destDir | Out-Null }
                $src = if ($r.Merged) { $r.Merged } else { $r.Theirs }
                Copy-Item -LiteralPath $src -Destination $dest -Force
                Write-Host ("    {0,-4}  {1}" -f $r.State, $r.TplRel) -ForegroundColor $(if ($r.State -eq '충돌') { 'Yellow' } else { 'Green' })
                if ($r.State -eq '충돌') { $needManual = $true }
            }
        }
        foreach ($r in $results) { [void]$allResults.Add($r) }
    }
} finally {
    foreach ($d in $script:TempDirs) {
        if (Test-Path -LiteralPath $d) { Remove-Item -LiteralPath $d -Recurse -Force -ErrorAction SilentlyContinue }
    }
}

# ---------------------------------------------------------------- 정리
Write-Step '완료'
if ($Info) {
    Write-Info '확인만 했다. 가져오려면 -Info 없이 다시 실행한다.'
    exit 0
}
$applied = @($allResults | Where-Object { $ApplyStates -contains $_.State }).Count
Write-Info "템플릿 저장소에 반영한 파일: $applied 개"
if ($needManual) { Write-Warn "'충돌'은 <<<<<<< 표시를 정리하고, '수동 반영'은 -Info 의 diff 를 보고 직접 반영한다." }
Write-Info '다음 단계:'
Write-Info "  1. git -C `"$TplRepo`" diff 로 확인한다."
Write-Info '  2. CHANGELOG.md 의 [Unreleased] 에 변경 내용을 적는다.'
Write-Info '  3. Commit → Push. 배포할 때 태그를 붙이고 update-projects.ps1 로 프로젝트에 반영한다.'
if ($needManual) { exit 1 }
exit 0
