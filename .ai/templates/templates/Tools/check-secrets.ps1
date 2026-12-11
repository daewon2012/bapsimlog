<#
.SYNOPSIS
    Commit 전에 Secret·백업·생성물 파일이 있는지 검사한다.

.DESCRIPTION
    아래 두 명령을 실행해 결과를 보여 준다. 결과가 없어야 한다.

      # 결과가 없어야 한다: Secret, 백업, 생성물
      Get-ChildItem -Recurse -Force -Include .env,*.bak,*.pyc,*.key | Select-Object FullName
      Get-ChildItem -Recurse -Force -Directory -Filter __pycache__ | Select-Object FullName

    찾은 항목이 있으면 종료 코드 1, 없으면 0을 돌려준다.
    프로젝트에서는 Tools/setup-ssh/.env 처럼 .gitignore로 제외한 파일도 함께 나온다. 그 파일이
    Commit 대상이 아닌지는 git check-ignore -v <경로> 로 확인한다.

.PARAMETER Path
    검사할 폴더 (기본: 현재 폴더)

.EXAMPLE
    # 템플릿 저장소 루트에서
    .\templates\Tools\check-secrets.ps1

.EXAMPLE
    # 프로젝트 루트에서
    .\Tools\check-secrets.ps1
#>
[CmdletBinding()]
param(
    [string]$Path = (Get-Location).ProviderPath
)

$ErrorActionPreference = 'Stop'
Push-Location -LiteralPath $Path
try {
    # 결과가 없어야 한다: Secret, 백업, 생성물
    $files = @(Get-ChildItem -Recurse -Force -Include .env,*.bak,*.pyc,*.key | Select-Object FullName)
    $dirs  = @(Get-ChildItem -Recurse -Force -Directory -Filter __pycache__ | Select-Object FullName)
} finally {
    Pop-Location
}

$found = @($files) + @($dirs)
if ($found.Count -eq 0) {
    Write-Host "OK: Secret·백업·생성물이 없다. ($Path)" -ForegroundColor Green
    exit 0
}

Write-Host "확인 필요: $($found.Count)개 ($Path)" -ForegroundColor Yellow
$found | Format-Table -AutoSize | Out-String -Width 4096 | Write-Host
exit 1
