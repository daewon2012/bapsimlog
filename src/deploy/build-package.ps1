#Requires -Version 7.0
<#
.SYNOPSIS
    Release 패키지를 한 번 Build한다 (docs/deploy/artifacts.md, deploy.md 11.5절).

.DESCRIPTION
    .\src\deploy\build-package.ps1 -Release <APP_VERSION> -Env env.test,env.pub [-DryRun] [-RollbackIncompatible]

    처리 순서
      1. -Release 형식, 도구(docker, git, tar, uv, Image 점검 도구), 형상 관리 상태(Commit 안 된 변경 없음),
         같은 Release 패키지 존재 여부(RELEASE_VERSION_ALREADY_EXISTS), deploy.conf 외부 Image Digest 확인
      2. -Env 각 파일의 배포 대상 영역만 읽어 IMAGE_PLATFORM 수집 (env.test와 env.pub가 다르면 중단)
      3. 회귀 테스트(src/tests/suites/run.ps1 regression) 통과 확인
      4. Platform마다 : backend를 src/.build/{os}-{arch}/backend/에 Build → Dockerfile이 결과물을 복사해 Image Build
         → 외부 Image(caddy, postgres)를 Digest로 Pull·Tag → Image 취약점 점검(High·Critical, vuln-waivers 예외)
         → images/*.tar 저장, images.list(ref, Image ID, Digest), compose·edge 설정, VERSION, LICENSE·NOTICE
         → Compose 설정 검증, Caddy 설정 검증, Secret 파일 검사 → tar.gz
      5. src/dist/{APP_VERSION}/sha256sums.txt 작성

    패키지에 env 파일과 Secret을 넣지 않는다 (허용 목록 방식). 같은 Release를 다시 만들지 않는다.

    종료 코드: 0 성공 / 1 사전 확인 실패 (RELEASE_VERSION_ALREADY_EXISTS 포함) / 2 Build 실패 / 5 환경 선택 오류 / 9 사용법 오류

.PARAMETER Release
    배포 버전 (APP_VERSION, Semantic Version). 예: 1.4.2, 1.5.0-rc.1

.PARAMETER Env
    이 패키지를 설치할 env 파일 목록 (src/ 기준). 예: env.test,env.pub

.PARAMETER DryRun
    실제 변경 없이 실행할 명령을 출력한다. (--dry-run 도 허용)

.PARAMETER RollbackIncompatible
    이 Release가 직전 Release와 호환되지 않는 Database 변경을 포함하면 지정한다 (VERSION에 RollbackCompatible=no).
    rollback.sh가 이 버전에서 되돌리기를 거부한다 (ROLLBACK_INCOMPATIBLE).

.EXAMPLE
    .\src\deploy\build-package.ps1 -Release 1.4.2 -Env env.test,env.pub

.EXAMPLE
    .\src\deploy\build-package.ps1 -Release 1.4.2 -Env env.test,env.pub -DryRun
#>
[CmdletBinding()]
param(
    [string]$Release,
    [string[]]$Env,
    [switch]$DryRun,
    [switch]$RollbackIncompatible,
    [switch]$Help,
    [Parameter(ValueFromRemainingArguments = $true)]
    [string[]]$Rest
)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

$EXIT_OK = 0; $EXIT_PRECHECK = 1; $EXIT_BUILD = 2; $EXIT_ENV = 5; $EXIT_USAGE = 9

function Show-Usage {
    @'
사용법: build-package.ps1 -Release <APP_VERSION> -Env <env 파일 목록> [-DryRun] [-RollbackIncompatible]
        (Git Bash) pwsh -File src/deploy/build-package.ps1 -Release 1.4.2 -Env env.test,env.pub --dry-run

하는 일:
  1. 버전 형식, 도구, Commit 안 된 변경, 같은 Release 존재, 외부 Image Digest 확인
  2. -Env 파일의 배포 대상 영역에서 IMAGE_PLATFORM 수집 (env.test = env.pub 이어야 함, env.sandbox 거부)
  3. 회귀 테스트(src/tests/suites/run.ps1 regression) 통과
  4. Platform마다 backend Build → Image Build → 외부 Image Digest Pull → 취약점 점검 → docker save
     → compose·edge·VERSION·images.list → Compose·Caddy 설정 검증 → Secret 검사 → tar.gz
  5. src/dist/<APP_VERSION>/sha256sums.txt

옵션:
  -Release <버전>          필수. 예: 1.4.2
  -Env <파일,...>          필수. 예: env.test,env.pub (src/ 기준)
  -DryRun, --dry-run       실제 변경 없이 명령만 출력
  -RollbackIncompatible    직전 Release와 호환되지 않는 Database 변경 포함 (rollback 거부 표시)
  -Help, --help            도움말

결과:
  src/dist/<APP_VERSION>/sha256sums.txt
  src/dist/<APP_VERSION>/bapsimlog-<APP_VERSION>.<os>-<arch>.tar.gz

종료 코드: 0 성공 / 1 사전 확인 실패 / 2 Build 실패 / 5 환경 선택 오류 / 9 사용법 오류

예시:
  .\src\deploy\build-package.ps1 -Release 1.4.2 -Env env.test,env.pub
  .\src\deploy\build-package.ps1 -Release 1.4.2 -Env env.test,env.pub -DryRun
'@ | Write-Host
}

# --help / --dry-run 형식도 받는다 (다른 배포 Script와 같은 사용법)
$restArgs = @($Rest | Where-Object { $_ })
if ($Help -or $Release -in @('--help', '-h') -or $restArgs -contains '--help' -or $restArgs -contains '-h') { Show-Usage; exit $EXIT_OK }
if ($restArgs -contains '--dry-run') { $DryRun = $true; $restArgs = @($restArgs | Where-Object { $_ -ne '--dry-run' }) }
if ($restArgs.Count -gt 0) { Show-Usage; Write-Host "ERROR($EXIT_USAGE): 알 수 없는 인자: $($restArgs -join ' ')" -ForegroundColor Red; exit $EXIT_USAGE }

$script:DeployDir = $PSScriptRoot
$script:SrcDir = Split-Path -Parent $DeployDir
$script:RepoDir = Split-Path -Parent $SrcDir

function Write-Step([string]$Message) { Write-Host ''; Write-Host "[$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')] ==== $Message" -ForegroundColor Cyan }
function Write-BuildLog([string]$Message) { Write-Host "[$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')] $Message" }
function Write-Warn([string]$Message) { Write-Host "[$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')] WARN: $Message" -ForegroundColor Yellow }
function Exit-Build([int]$Code, [string]$Message) {
    Write-Host "[$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')] ERROR($Code): $Message" -ForegroundColor Red
    exit $Code
}

# 외부 명령 실행. 인자는 배열로 전달한다 (문자열 결합 금지). DryRun이면 출력만 한다.
function Invoke-Tool {
    param([int]$FailCode, [string]$Exe, [string[]]$Arguments, [string]$WorkDir)
    $shown = ($Arguments | ForEach-Object { if ($_ -match '\s') { "`"$_`"" } else { $_ } }) -join ' '
    if ($DryRun) { Write-Host "[dry-run] $Exe $shown"; return }
    Write-BuildLog "> $Exe $shown"
    if ($WorkDir) { Push-Location -LiteralPath $WorkDir }
    try { & $Exe @Arguments; $code = $LASTEXITCODE } finally { if ($WorkDir) { Pop-Location } }
    if ($code -ne 0) { Exit-Build $FailCode "명령 실패 (종료 코드 $code): $Exe $shown" }
}

# KEY=value 파일 읽기 (실행하지 않음). 값은 출력하지 않는다.
function Read-KeyValueFile([string]$Path) {
    $map = [ordered]@{}
    foreach ($line in Get-Content -LiteralPath $Path) {
        if ($line -match '^\s*#' -or $line -notmatch '^\s*([A-Za-z_][A-Za-z0-9_]*)=(.*)$') { continue }
        $value = $Matches[2].TrimEnd("`r")
        if ($value -match '^"(.*)"$' -or $value -match "^'(.*)'$") { $value = $Matches[1] }
        $map[$Matches[1]] = $value
    }
    return $map
}

function Test-Tool([string]$Name) { return [bool](Get-Command $Name -ErrorAction SilentlyContinue) }

# ------------------------------------------------------------------ 0. 인자
if (-not $Release) { Show-Usage; Exit-Build $EXIT_USAGE '-Release 가 필요하다 (예: -Release 1.4.2)' }
if ($Release -notmatch '^[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z.]+)?$') { Exit-Build $EXIT_USAGE "버전 형식이 틀리다: '$Release' (Semantic Version)" }
$envList = @($Env | ForEach-Object { $_ -split ',' } | ForEach-Object { $_.Trim() } | Where-Object { $_ })
if ($envList.Count -eq 0) { Show-Usage; Exit-Build $EXIT_ENV '-Env 가 필요하다 (예: -Env env.test,env.pub). 기본값은 없다.' }

$confPath = Join-Path $DeployDir 'deploy.conf'
if (-not (Test-Path -LiteralPath $confPath)) { Exit-Build $EXIT_PRECHECK "deploy.conf가 없다: $confPath" }
$conf = Read-KeyValueFile $confPath
$appName = $conf['APP_NAME']; $backendImage = $conf['BACKEND_IMAGE']
$distDir = Join-Path $SrcDir "dist/$Release"

Write-Step "Release 패키지 Build : $appName $Release"
Write-BuildLog "Env      : $($envList -join ', ')"
if ($DryRun) { Write-BuildLog '모드     : DRY-RUN (Build·파일 생성 없음)' }

# ------------------------------------------------------------------ 1. 사전 확인
Write-Step '1. 사전 확인'
$problems = [System.Collections.Generic.List[string]]::new()
foreach ($tool in @('docker', 'git', 'tar', 'uv', $conf['IMAGE_SCAN_TOOL'])) {
    if (-not $tool) { $problems.Add('deploy.conf IMAGE_SCAN_TOOL 이 비어 있다'); continue }
    if (-not (Test-Tool $tool)) { $problems.Add("도구 없음: $tool") } else { Write-BuildLog "도구 OK: $tool" }
}
foreach ($key in @('EDGE', 'DB')) {
    $digest = $conf["${key}_IMAGE_DIGEST"]
    if ($digest -notmatch '^sha256:[0-9a-f]{64}$') { $problems.Add("deploy.conf ${key}_IMAGE_DIGEST 가 비어 있거나 형식 오류 (CTRL-SUPPLY-002)") }
}
if (-not (Test-Path -LiteralPath (Join-Path $SrcDir 'backend/Dockerfile'))) { $problems.Add('src/backend/Dockerfile 이 없다 (backend 개발 TASK에서 작성)') }
if (Test-Tool 'git') {
    $dirty = & git -C $RepoDir status --porcelain 2>$null
    if ($LASTEXITCODE -ne 0) { $problems.Add('git 상태를 확인할 수 없다') }
    elseif ($dirty) { $problems.Add("Commit 되지 않은 변경이 있다 ($(@($dirty).Count)개). Commit 후 Build 한다.") }
    $revision = (& git -C $RepoDir rev-parse HEAD 2>$null); if ($LASTEXITCODE -ne 0 -or -not $revision) { $problems.Add('Commit이 없다 (git rev-parse HEAD 실패)'); $revision = 'unknown' }
    $branch = (& git -C $RepoDir rev-parse --abbrev-ref HEAD 2>$null); if (-not $branch) { $branch = 'unknown' }
} else { $revision = 'unknown'; $branch = 'unknown' }
if (Test-Path -LiteralPath $distDir) { Exit-Build $EXIT_PRECHECK "RELEASE_VERSION_ALREADY_EXISTS: $distDir 이(가) 이미 있다. 새 버전 번호를 쓴다 (기존 패키지 보존)." }

if ($problems.Count -gt 0) {
    $problems | ForEach-Object { if ($DryRun) { Write-Warn "[dry-run] $_" } else { Write-Host "  - $_" -ForegroundColor Red } }
    if (-not $DryRun) { Exit-Build $EXIT_PRECHECK "사전 확인 실패 $($problems.Count)건" }
} else { Write-BuildLog '사전 확인 OK' }

# ------------------------------------------------------------------ 2. env 파일 (배포 대상 영역만)
Write-Step '2. env 파일 배포 대상 영역 확인'
$platformByEnv = [ordered]@{}
foreach ($name in $envList) {
    $path = if (Test-Path -LiteralPath $name -PathType Leaf) { $name } else { Join-Path $SrcDir $name }
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { Exit-Build $EXIT_ENV "env 파일이 없다: $name" }
    $leaf = Split-Path -Leaf $path
    if ($leaf -like '*.local' -or $leaf -in @('env.sandbox', 'env.example')) { Exit-Build $EXIT_ENV "$leaf 는 배포 대상이 아니다." }
    $kv = Read-KeyValueFile $path
    $deployEnv = $kv['DEPLOY_ENV']; $platform = $kv['IMAGE_PLATFORM']
    if (-not $deployEnv) { Exit-Build $EXIT_ENV "$leaf 에 배포 대상 영역(DEPLOY_ENV)이 없다." }
    if ($leaf -ne "env.$deployEnv") { Exit-Build $EXIT_ENV "파일 이름($leaf)과 DEPLOY_ENV($deployEnv)가 다르다." }
    if ($platform -notmatch '^[a-z0-9]+/[a-z0-9]+$') { Exit-Build $EXIT_ENV "$leaf 의 IMAGE_PLATFORM 이 비어 있거나 형식 오류 (예: linux/amd64)" }
    $platformByEnv[$deployEnv] = $platform
    Write-BuildLog "$leaf : DEPLOY_ENV=$deployEnv IMAGE_PLATFORM=$platform"
}
if ($platformByEnv.Contains('test') -and $platformByEnv.Contains('pub') -and $platformByEnv['test'] -ne $platformByEnv['pub']) {
    Exit-Build $EXIT_ENV "env.test($($platformByEnv['test']))와 env.pub($($platformByEnv['pub']))의 IMAGE_PLATFORM 이 다르다."
}
$platforms = @($platformByEnv.Values | Select-Object -Unique)
Write-BuildLog "Build 대상 Platform: $($platforms -join ', ') (같은 Platform은 한 번만)"

# ------------------------------------------------------------------ 3. 회귀 테스트
Write-Step '3. 회귀 테스트 (env.sandbox, test:regression)'
$suiteRunner = Join-Path $SrcDir 'tests/suites/run.ps1'
if (Test-Path -LiteralPath $suiteRunner) { Invoke-Tool $EXIT_BUILD 'pwsh' @('-NoProfile', '-File', $suiteRunner, 'regression') }
elseif ($DryRun) { Write-Warn "[dry-run] 회귀 테스트 실행기가 없다: src/tests/suites/run.ps1 (실제 실행이면 중단)" }
else { Exit-Build $EXIT_PRECHECK '회귀 테스트 실행기가 없다: src/tests/suites/run.ps1 (테스트 설계·개발 환경 TASK)' }

# ------------------------------------------------------------------ 4. Platform별 Build
$buildUser = [Environment]::UserName
$buildDate = (Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ')
$packages = [System.Collections.Generic.List[string]]::new()
$edgeRef = $conf['EDGE_IMAGE']; $dbRef = $conf['DB_IMAGE']
$waivers = Join-Path $DeployDir 'vuln-waivers'

foreach ($platform in $platforms) {
    $os, $arch = $platform -split '/'
    $tag = "$os-$arch"
    $pkgDirName = "$appName-$Release.$tag"
    $buildOut = Join-Path $SrcDir ".build/$tag/backend"
    $stage = Join-Path $SrcDir ".build/package/$pkgDirName"
    $backendRef = "${backendImage}:$Release"
    Write-Step "4. Platform $platform"

    # 4-1. backend 실행 파일 Build (Compile 없는 Stack : wheel + Lock 파일)
    Invoke-Tool $EXIT_BUILD 'uv' @('build', '--wheel', '--out-dir', $buildOut) (Join-Path $SrcDir 'backend')

    # 4-2. Image Build : Dockerfile은 src/.build/{os}-{arch}/backend/ 결과물을 복사한다
    Invoke-Tool $EXIT_BUILD 'docker' @('build', '--platform', $platform, '--file', (Join-Path $SrcDir 'backend/Dockerfile'),
        '--build-arg', "BUILD_DIR=.build/$tag/backend", '--tag', $backendRef,
        '--label', "org.opencontainers.image.version=$Release", '--label', "org.opencontainers.image.revision=$revision",
        '--pull', $SrcDir)

    # 4-3. 외부 Image : Digest로 Pull 후 Tag
    foreach ($pair in @(@($edgeRef, $conf['EDGE_IMAGE_DIGEST']), @($dbRef, $conf['DB_IMAGE_DIGEST']))) {
        $ref = $pair[0]; $digest = $pair[1]
        $repo = ($ref -split ':')[0]
        Invoke-Tool $EXIT_BUILD 'docker' @('pull', '--platform', $platform, "$repo@$digest")
        Invoke-Tool $EXIT_BUILD 'docker' @('tag', "$repo@$digest", $ref)
    }

    # 4-4. 취약점 점검 (High·Critical, 수정판 있는 것 = 중단)
    foreach ($ref in @($backendRef, $edgeRef, $dbRef)) {
        Invoke-Tool $EXIT_BUILD $conf['IMAGE_SCAN_TOOL'] @('image', '--severity', 'HIGH,CRITICAL', '--ignore-unfixed', '--exit-code', '1', '--ignorefile', $waivers, $ref)
    }

    # 4-5. 패키지 디렉터리 구성 (허용 목록)
    if ($DryRun) { Write-Host "[dry-run] 패키지 디렉터리 구성: $stage" }
    else {
        if (Test-Path -LiteralPath $stage) { Remove-Item -LiteralPath $stage -Recurse -Force }
        New-Item -ItemType Directory -Force -Path (Join-Path $stage 'images') | Out-Null
    }
    $imageLines = [System.Collections.Generic.List[string]]::new()
    $imageLines.Add("# ref`timage id`tsource digest")
    foreach ($item in @(@('backend', $backendRef, ''), @('edge', $edgeRef, $conf['EDGE_IMAGE_DIGEST']), @('db', $dbRef, $conf['DB_IMAGE_DIGEST']))) {
        Invoke-Tool $EXIT_BUILD 'docker' @('save', '--platform', $platform, '--output', (Join-Path $stage "images/$($item[0]).tar"), $item[1])
        $id = if ($DryRun) { '<image-id>' } else { (& docker image inspect --format '{{.Id}}' $item[1]).Trim() }
        $imageLines.Add("$($item[1])`t$id`t$($item[2])")
    }
    $versionLines = @(
        "Release=$Release", "Revision=$revision", "Branch=$branch", "BuildUser=$buildUser", "BuildDate=$buildDate",
        "Platform=$platform", "RollbackCompatible=$(if ($RollbackIncompatible) { 'no' } else { 'yes' })"
    )
    if ($DryRun) {
        Write-Host "[dry-run] images.list:"; $imageLines | ForEach-Object { Write-Host "  $_" }
        Write-Host "[dry-run] VERSION:"; $versionLines | ForEach-Object { Write-Host "  $_" }
    } else {
        [IO.File]::WriteAllText((Join-Path $stage 'images.list'), (($imageLines -join "`n") + "`n"))
        [IO.File]::WriteAllText((Join-Path $stage 'VERSION'), (($versionLines -join "`n") + "`n"))
    }
    foreach ($rel in ($conf['PACKAGE_FILES'] -split '\s+' | Where-Object { $_ })) {
        $from = Join-Path $SrcDir $rel
        $to = Join-Path $stage ($rel -replace '^deploy/', '')
        if (-not (Test-Path -LiteralPath $from)) { Exit-Build $EXIT_BUILD "패키지 파일 없음: src/$rel" }
        if ($DryRun) { Write-Host "[dry-run] copy src/$rel -> $($rel -replace '^deploy/', '')" }
        else { New-Item -ItemType Directory -Force -Path (Split-Path -Parent $to) | Out-Null; Copy-Item -LiteralPath $from -Destination $to }
    }
    foreach ($rel in ($conf['PACKAGE_OPTIONAL_FILES'] -split '\s+' | Where-Object { $_ })) {
        $from = Join-Path $RepoDir $rel
        if (Test-Path -LiteralPath $from) { if ($DryRun) { Write-Host "[dry-run] copy $rel" } else { Copy-Item -LiteralPath $from -Destination (Join-Path $stage $rel) } }
        else { Write-Warn "$rel 파일이 없어 패키지에 넣지 않는다 (OQ-DEPLOY-006)" }
    }

    # 4-6. 설정 검증 : Compose(v2, 가짜 값) / Caddy (모든 TLS 모드)
    $check = Join-Path $SrcDir ".build/compose-check/$tag"
    if (-not $DryRun) {
        if (Test-Path -LiteralPath $check) { Remove-Item -LiteralPath $check -Recurse -Force }
        New-Item -ItemType Directory -Force -Path (Join-Path $check 'secrets') | Out-Null
        Copy-Item -LiteralPath (Join-Path $stage 'compose.yaml') -Destination $check
        Copy-Item -LiteralPath (Join-Path $stage 'compose.migrate.yaml') -Destination $check
        "APP_VERSION=$Release`nBACKEND_IMAGE=$backendImage`nEDGE_IMAGE=$edgeRef`nDB_IMAGE=$dbRef`nAPP_UID=$($conf['APP_UID'])`nEDGE_UID=$($conf['EDGE_UID'])`nEDGE_TLS_MODE=off`nDB_NAME=check`nDB_MIGRATION_USER=check`n" |
            Set-Content -LiteralPath (Join-Path $check '.env') -NoNewline
        foreach ($s in 'api', 'worker', 'db', 'migrate') { Set-Content -LiteralPath (Join-Path $check "secrets/$s.secrets.env") -Value '' }
    }
    Invoke-Tool $EXIT_BUILD 'docker' @('compose', '-p', $appName, '-f', 'compose.yaml', '-f', 'compose.migrate.yaml', 'config', '--quiet') $check
    foreach ($mode in 'off', 'internal', 'acme') {
        Invoke-Tool $EXIT_BUILD 'docker' @('run', '--rm', '--platform', $platform, '-e', 'EDGE_SITE_ADDRESS=build-check.invalid',
            '-v', "$(Join-Path $stage 'edge'):/etc/caddy:ro", $edgeRef, 'caddy', 'validate', '--config', "/etc/caddy/Caddyfile.$mode", '--adapter', 'caddyfile')
    }

    # 4-7. Secret 검사 : env 파일·Key 파일이 없어야 한다 (CTRL-SECRET-003)
    if (-not $DryRun) {
        $leaked = @(Get-ChildItem -LiteralPath $stage -Recurse -Force -File | Where-Object { $_.Name -like 'env.*' -or $_.Name -like '.env*' -or $_.Name -like '*.local' -or $_.Name -like '*.key' -or $_.Name -like '*.p8' })
        if ($leaked.Count -gt 0) { Exit-Build $EXIT_BUILD "패키지에 Secret 의심 파일: $($leaked.Name -join ', ')" }
    }
    Invoke-Tool $EXIT_BUILD 'pwsh' @('-NoProfile', '-File', (Join-Path $RepoDir 'Tools/check-secrets.ps1'), '-Path', $stage)

    # 4-8. tar.gz
    $pkgFile = "$pkgDirName.tar.gz"
    if (-not $DryRun) { New-Item -ItemType Directory -Force -Path $distDir | Out-Null }
    Invoke-Tool $EXIT_BUILD 'tar' @('-czf', (Join-Path $distDir $pkgFile), '-C', (Split-Path -Parent $stage), $pkgDirName)
    $packages.Add($pkgFile)
}

# ------------------------------------------------------------------ 5. sha256sums.txt
Write-Step '5. sha256sums.txt'
if ($DryRun) {
    $packages | ForEach-Object { Write-Host "[dry-run] sha256  $_ -> src/dist/$Release/sha256sums.txt" }
} else {
    $lines = foreach ($p in $packages) { "$((Get-FileHash -Algorithm SHA256 -LiteralPath (Join-Path $distDir $p)).Hash.ToLowerInvariant())  $p" }
    [IO.File]::WriteAllText((Join-Path $distDir 'sha256sums.txt'), (($lines -join "`n") + "`n"))
    Get-Content -LiteralPath (Join-Path $distDir 'sha256sums.txt') | ForEach-Object { Write-BuildLog $_ }
}
Write-Step "완료 : src/dist/$Release/ ($($packages -join ', '))"
Write-BuildLog "다음 : ./src/deploy/release.sh --env env.test $Release (Git Bash)"
exit $EXIT_OK
