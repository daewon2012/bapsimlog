#Requires -Version 7.0
<#
.SYNOPSIS
    S1 App Android App Bundle(AAB) 릴리즈 Build와 결과물 검사 (docs/deploy/client-distribution.md).
.DESCRIPTION
    .\src\deploy\mobile\build-android.ps1 -Env env.test|env.pub -BuildName 1.0.0 -BuildNumber 3 [-DryRun]
    1. env 파일의 공개 값(APP_ENV, PUBLIC_BASE_URL, SNS 공개 Client ID)만 --dart-define 으로 넣는다 (CTRL-SECRET-004)
    2. flutter build appbundle --release --obfuscate --split-debug-info
    3. AAB 압축 해제 후 Secret 의심 문자열·평문 통신 허용 검사 (CTRL-CLIENT-004, 005)
    4. 결과물 경로와 SHA-256 출력. 업로드는 Play Console 내부 테스트 트랙에서 수동 (client-distribution.md 3절)
    서명 Key(key.properties, *.jks)는 src/mobile/android/ 에 두고 Git에서 제외한다 (SI-14).
    종료 코드: 0 성공 / 1 사전 확인 실패 / 2 Build·검사 실패 / 5 환경 선택 오류 / 9 사용법 오류
#>
[CmdletBinding()]
param(
    [string]$Env, [string]$BuildName, [int]$BuildNumber = 0, [switch]$DryRun, [switch]$Help,
    [Parameter(ValueFromRemainingArguments = $true)][string[]]$Rest
)
$ErrorActionPreference = 'Stop'
function Show-Usage {
    @'
사용법: build-android.ps1 -Env <env.test|env.pub> -BuildName <x.y.z> -BuildNumber <n> [-DryRun]
  -Env          연결할 Server 환경의 env 파일 (공개 값만 읽음)
  -BuildName    App 버전 (Semantic Version). MIN_SUPPORTED_APP_VERSION 과 비교되는 값
  -BuildNumber  Store 업로드마다 증가하는 정수 (같은 번호 재업로드 불가)
  -DryRun, --dry-run  명령만 출력
종료 코드: 0 성공 / 1 사전 확인 실패 / 2 Build·검사 실패 / 5 환경 선택 오류 / 9 사용법 오류
예시: .\src\deploy\mobile\build-android.ps1 -Env env.test -BuildName 1.0.0 -BuildNumber 1 -DryRun
'@ | Write-Host
}
$restArgs = @($Rest | Where-Object { $_ })
if ($Help -or $restArgs -contains '--help' -or $restArgs -contains '-h') { Show-Usage; exit 0 }
if ($restArgs -contains '--dry-run') { $DryRun = $true; $restArgs = @($restArgs | Where-Object { $_ -ne '--dry-run' }) }
if ($restArgs.Count -gt 0) { Show-Usage; Write-Host "ERROR(9): 알 수 없는 인자: $restArgs"; exit 9 }
function Exit-Build([int]$Code, [string]$Message) { Write-Host "ERROR($Code): $Message" -ForegroundColor Red; exit $Code }

$srcDir = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$mobileDir = Join-Path $srcDir 'mobile'
if (-not $Env) { Show-Usage; Exit-Build 5 '-Env 가 필요하다 (env.test 또는 env.pub). 기본값은 없다.' }
if ($BuildName -notmatch '^[0-9]+\.[0-9]+\.[0-9]+$' -or $BuildNumber -lt 1) { Show-Usage; Exit-Build 9 '-BuildName x.y.z, -BuildNumber 1 이상이 필요하다.' }
$envPath = if (Test-Path -LiteralPath $Env -PathType Leaf) { $Env } else { Join-Path $srcDir $Env }
if (-not (Test-Path -LiteralPath $envPath -PathType Leaf) -or (Split-Path -Leaf $envPath) -like '*.local') { Exit-Build 5 "env 파일 오류: $Env" }
$kv = @{}
foreach ($line in Get-Content -LiteralPath $envPath) { if ($line -match '^\s*([A-Za-z_][A-Za-z0-9_]*)=(.*)$') { $kv[$Matches[1]] = $Matches[2].Trim() } }
if (-not $kv['DEPLOY_ENV']) { Exit-Build 5 "$Env 는 배포 대상 env 파일이 아니다." }
# 공개 값만 (Secret Key는 env.*.local 에만 있으므로 여기서 읽지 않는다)
$publicKeys = 'APP_ENV', 'PUBLIC_BASE_URL', 'SNS_GOOGLE_CLIENT_IDS', 'SNS_APPLE_SERVICE_ID', 'SNS_KAKAO_APP_KEY_PUBLIC'
$defines = foreach ($k in $publicKeys) { if ($kv.ContainsKey($k) -and $kv[$k]) { "--dart-define=$k=$($kv[$k])" } }
if (-not $DryRun -and -not $kv['PUBLIC_BASE_URL']) { Exit-Build 1 "$Env 에 PUBLIC_BASE_URL 이 없다 (App이 연결할 Server 주소)." }
if (-not $DryRun -and -not (Test-Path -LiteralPath (Join-Path $mobileDir 'pubspec.yaml'))) { Exit-Build 1 'src/mobile/pubspec.yaml 이 없다 (mobile 개발 TASK).' }
if (-not $DryRun -and -not (Get-Command flutter -ErrorAction SilentlyContinue)) { Exit-Build 1 'flutter 가 없다 (개발 환경 TASK).' }

$debugInfo = Join-Path $srcDir ".build/mobile/android-$BuildName+$BuildNumber/symbols"
$flutterArgs = @('build', 'appbundle', '--release', '--obfuscate', "--split-debug-info=$debugInfo",
    "--build-name=$BuildName", "--build-number=$BuildNumber") + @($defines)
Write-Host "대상 Server 환경 : $($kv['DEPLOY_ENV']), App $BuildName+$BuildNumber"
if ($DryRun) { Write-Host "[dry-run] (cd src/mobile) flutter $($flutterArgs -join ' ')"; Write-Host '[dry-run] AAB 압축 해제 → Secret·평문 허용 검사 → SHA-256 출력'; exit 0 }

Push-Location -LiteralPath $mobileDir
try { & flutter @flutterArgs; if ($LASTEXITCODE -ne 0) { Exit-Build 2 'flutter build 실패' } } finally { Pop-Location }
$aab = Join-Path $mobileDir 'build/app/outputs/bundle/release/app-release.aab'
if (-not (Test-Path -LiteralPath $aab)) { Exit-Build 2 "AAB 없음: $aab" }
$scan = Join-Path $srcDir ".build/mobile/android-scan"
if (Test-Path -LiteralPath $scan) { Remove-Item -LiteralPath $scan -Recurse -Force }
Expand-Archive -LiteralPath $aab -DestinationPath $scan
$patterns = '-----BEGIN [A-Z ]*PRIVATE KEY-----', 'sk-ant-[A-Za-z0-9_-]{10,}', 'AKIA[0-9A-Z]{16}', 'usesCleartextTraffic="true"'
$hits = Get-ChildItem -LiteralPath $scan -Recurse -File | Select-String -Pattern $patterns -List -ErrorAction SilentlyContinue
if ($hits) { $hits | ForEach-Object { Write-Host "검사 실패: $($_.Path) ($($_.Pattern))" }; Exit-Build 2 'AAB에 Secret 의심 문자열 또는 평문 허용 설정이 있다.' }
Write-Host "AAB : $aab"
Write-Host "SHA-256 : $((Get-FileHash -Algorithm SHA256 -LiteralPath $aab).Hash.ToLowerInvariant())"
Write-Host '다음 : Play Console > 내부 테스트 > 새 버전 만들기 에 업로드 (client-distribution.md 3절)'
