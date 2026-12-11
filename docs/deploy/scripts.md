# 배포 Script

- 작성 : TASK-00000011 (2026-12-12)
- 지침서 : deploy.md 11절
- 위치 : `src/deploy/` (repository-architecture.md 2절). 개발 PC Script는 **Git Bash**(`*.sh`)로 통일하고, 패키지 Build만 PowerShell 7(`build-package.ps1`)이다. Host 측 작업은 `remote/host-deploy.sh`를 ssh 표준 입력으로 보내 실행하므로 Host에 미리 설치할 Script가 없다.
- 모든 Script는 저장소 루트에서 실행한다 (예 : `./src/deploy/release.sh …`). 경로는 Script 위치 기준으로 계산하므로 다른 디렉터리에서도 동작한다.

## 1. 목록

| Script | 실행 위치 | 역할 | 서비스 영향 |
|---|---|---|---|
| `deploy.conf` | - | 환경 공통 값 (`APP_NAME`, Image, Digest, 패키지 파일 허용 목록, 보관 수, Health 시간, 서비스별 Secret Key 목록, UID) | - |
| `lib/common.sh` | 개발 PC (source) | `--env` 해석·검사, 대상 출력, 환경 확인, 확인 지점, ssh/scp, 패키지 확인, `.env`·Secret 생성, 잠금, 승격 확인 | - |
| `remote/host-deploy.sh` | Host (ssh로 전달) | check, init, lock, install, put-env/secret, activate, wait-health, verify, commit, revert, rollback, restore-config, record-verified, cleanup, history | 일부 |
| `build-package.ps1` | 개발 PC (PowerShell 7) | Release 패키지와 `sha256sums.txt` 생성 ([artifacts.md](artifacts.md) 3절) | 없음 |
| `preflight.sh` | 개발 PC | 도구, SSH 설정·접속, Host Docker·Compose·Disk, (선택) 패키지, `--init` 디렉터리 생성 | 없음 |
| `transfer.sh` | 개발 PC | 패키지를 Host로 전달하고 무결성 확인 | 없음 |
| `release.sh` | 개발 PC | preflight → 패키지 확인 → 승격 확인 → 전달 → 적재 → 설정 전달 → 확인 지점 → 교체 → Health → 확인 → 기록 → 정리 (`--config-only`) | **있음** |
| `rollback.sh` | 개발 PC | previous-version으로 되돌리기 (`--config` : 직전 설정으로) | **있음** |
| `verify.sh` | 개발 PC | 배포 후 확인, (Test Host) Verification Record | 없음 |
| `status.sh` | 개발 PC | 현재·이전 버전, 잠금, Container 상태, 배포 기록 | 없음 |
| `cleanup.sh` | 개발 PC | Host `releases/`·backend Image, 개발 PC `src/dist/`(`--local`) 정리 | 없음 |
| `compose.yaml`, `compose.migrate.yaml`, `edge/*` | Host (패키지 안) | Compose 정의, Caddy 설정 ([configuration.md](configuration.md)) | - |
| `vuln-waivers` | 개발 PC | Image 취약점 예외 목록 (Trivy ignorefile) | - |
| `mobile/build-android.ps1` | 개발 PC (PowerShell 7) | AAB Build·검사 ([client-distribution.md](client-distribution.md)) | 없음 |
| `mobile/build-ios.sh` | 사용자 Mac | IPA Build·검사 | 없음 |

## 2. 공통 요구 사항 구현

| 요구 사항 | 구현 |
|---|---|
| 즉시 중단 | Bash `set -Eeuo pipefail`, PowerShell `$ErrorActionPreference='Stop'` + 외부 명령 종료 코드 검사. 실패 시 0이 아닌 종료 코드 |
| 환경 선택 | `--env` 필수·기본값 없음, `env.sandbox`·`env.example`·`*.local` 거부, 빈 값 거부, 파일 이름 = `DEPLOY_ENV`, `env.test`·`env.pub` Platform 일치 ([variables.md](variables.md) 2절) |
| 운영 환경 확인 | `pub`·`stage`는 환경 이름 직접 입력, 비대화형은 `--yes --confirm-env <이름>` 필수 |
| 사전 확인 | 개발 PC 도구, SSH 설정, 접속(`BatchMode`, `StrictHostKeyChecking=yes`), Host 도구·Disk, Secret 필수 Key |
| 승격 확인 | `env.pub`·`env.stage` → Test Host `verified/<ver>`의 SHA-256 = 패키지 SHA-256 |
| Dry-run | `--dry-run` : Host에 접속하지 않고 실행할 ssh·scp 명령을 출력한다. 로컬 읽기 검사(env, 패키지 SHA-256, Secret Key 존재·재사용 Hash 비교)는 수행한다. Secret 값은 출력하지 않는다 |
| 확인 지점 | 서비스 영향 단계 직전 `[y/N]`, `--yes`로 자동 승인 |
| 같은 결과 | 전달 : Host에 같은 SHA-256 파일이 있으면 생략. 적재 : `.extracted` 표시가 있으면 압축 해제 생략, `docker load`는 같은 Image면 변화 없음. 같은 버전 재배포는 `VERSION_ALREADY_DEPLOYED`로 아무것도 바꾸지 않음 |
| 동시 실행 방지 | Host `{DEPLOY_DIR}/.deploy.lock` (mkdir 원자적 생성, `RUN_ID` 소유자 확인, 종료 시 자동 해제) |
| 기록 | 콘솔에 시각·단계·결과, Host `logs/deploy-history.tsv`, `logs/config-changes.log` (Key 이름만) |
| Secret 보호 | 값은 ssh 표준 입력으로만 전달 (명령 인자·출력·Log 없음), Host 파일 600 / 디렉터리 700, 환경 간 재사용 Hash 검사 |
| 도움말 | 모든 Script `--help` (PowerShell은 `-Help`도) |
| Compose v1/v2 | Host에서 `docker compose` 있으면 사용, 없으면 `docker-compose`. 항상 `-p bapsimlog -f compose.yaml` |

## 3. 종료 코드 (모든 배포 Script 공통)

| 코드 | 의미 | 대표 메시지 | 서비스 영향 |
|---|---|---|---|
| 0 | 성공 | `완료 : …` | - |
| 1 | 사전 확인 실패 | `HOST_UNREACHABLE`, 도구 없음, Disk 부족, Secret 필수 Key 없음·재사용, `RELEASE_VERSION_ALREADY_EXISTS`(Build) | 없음 |
| 2 | 패키지 확인 실패 / Build 실패(build-package) | `PACKAGE_INTEGRITY_MISMATCH`, 패키지 없음, Image Platform·ID 불일치 | 없음 |
| 3 | 전달 실패 | scp 실패, 전달 후 SHA-256 불일치 | 없음 |
| 4 | 확인 실패 | `VERIFICATION_FAILED`, Health 시간 초과 — release는 자동 Rollback 수행 후 반환 | 있었음 (복구 시도) |
| 5 | 환경 선택 오류 | `--env` 누락·파일 없음·배포 대상 영역 없음, 환경 이름 확인 불일치 | 없음 |
| 6 | 승격 확인 실패 | `VERIFICATION_RECORD_REQUIRED` (기록 없음·SHA-256 불일치) | 없음 |
| 7 | 상태 충돌 | `DEPLOYMENT_IN_PROGRESS`, `VERSION_ALREADY_DEPLOYED`, `NO_PREVIOUS_VERSION`, `ROLLBACK_INCOMPATIBLE` | 없음 |
| 8 | 확인 지점 중단 | Operator가 `N` 입력, 비대화형인데 `--yes` 없음 | 없음 |
| 9 | 사용법 오류 | 알 수 없는 옵션, 버전 형식 오류 | 없음 |

api-catalog.md 4.5절 ops 오류 코드 ↔ 종료 코드 : `RELEASE_VERSION_ALREADY_EXISTS` 1, `PACKAGE_INTEGRITY_MISMATCH` 2(로컬)·3(전달 후), `VERIFICATION_RECORD_REQUIRED` 6, `VERSION_ALREADY_DEPLOYED`·`DEPLOYMENT_IN_PROGRESS`·`NO_PREVIOUS_VERSION`·`ROLLBACK_INCOMPATIBLE` 7, `VERIFICATION_FAILED` 4, `DEPLOYMENT_ALREADY_ENDED` — 해당 없음 (끝난 실행은 기록만 남고 다시 바뀌지 않는다).

## 4. Script별 사용법

### build-package.ps1

- 사용법: `.\src\deploy\build-package.ps1 -Release <APP_VERSION> -Env <env 파일,...> [-DryRun] [-RollbackIncompatible]` (Git Bash : `pwsh -File src/deploy/build-package.ps1 -Release 1.4.2 -Env env.test,env.pub --dry-run`)
- 하는 일: [artifacts.md](artifacts.md) 3절 1 ~ 5
- 사전 조건: Commit 완료, 도구(docker, git, tar, uv, trivy), `deploy.conf` Digest, `src/backend/Dockerfile`, 회귀 테스트 실행기
- 종료 코드: 0 / 1 / 2 / 5 / 9
- 예시: `.\src\deploy\build-package.ps1 -Release 1.4.2 -Env env.test,env.pub`

### preflight.sh

- 사용법: `preflight.sh --env <env 파일> [<APP_VERSION>] [--init] [--dry-run] [--yes] [--confirm-env <이름>]`
- 하는 일: 개발 PC 도구 → SSH 설정 → 접속 → (`--init`) 디렉터리 생성 → Host 점검 → (버전) 패키지 확인
- 사전 조건: SSH 별칭 등록 (first-time-setup.md Step 1)
- 종료 코드: 0 / 1 / 2 / 5 / 9
- 예시: `./src/deploy/preflight.sh --env env.test --init`

### transfer.sh

- 사용법: `transfer.sh --env <env 파일> <APP_VERSION> [--dry-run]`
- 하는 일: 로컬 패키지 확인 → `releases/<ver>/`로 scp → Host `sha256sum -c`
- 종료 코드: 0 / 1 / 2 / 3 / 5 / 9
- 예시: `./src/deploy/transfer.sh --env env.test 1.4.2`

### release

- 사용법: `release.sh --env <env 파일> <APP_VERSION> [--dry-run] [--yes] [--confirm-env <환경 이름>] [--no-auto-rollback] [--skip-cleanup]` / `release.sh --env <env 파일> --config-only [...]`
- 하는 일: 대상 출력·환경 확인 → 패키지 확인 → (pub·stage) 승격 확인 → Secret 확인 → Host 사전 점검 → 잠금 → 상태(같은 버전 거부) → 전달 → 적재·Platform·Image ID → `.env`·Secret 전달 → **확인 지점** → 교체 → Health → 확인(V-01·03·04·06·07) → 기록 → 정리. 실패 시 자동 Rollback
- 사전 조건: [first-time-setup.md](first-time-setup.md), 패키지 Build, (pub·stage) Verification Record
- 종료 코드: 0 성공 / 1 사전 확인 실패 / 2 패키지 확인 실패 / 3 전달 실패 / 4 확인 실패(Rollback 수행됨) / 5 환경 선택 오류(`--env` 누락·파일 없음·배포 대상 영역 없음) / 6 승격 확인 실패(Test Host 확인 기록 없음·패키지 SHA-256 불일치) / 7 상태 충돌 / 8 확인 지점 중단 / 9 사용법 오류
- 예시: `./src/deploy/release.sh --env env.test 1.4.2`, `./src/deploy/release.sh --env env.pub 1.4.2 --yes --confirm-env pub`

### rollback.sh

- 사용법: `rollback.sh --env <env 파일> [--config] [--dry-run] [--yes] [--confirm-env <환경 이름>]`
- 하는 일: 잠금 → `rollback-check`(previous-version, Host 보관, RollbackCompatible) → 확인 지점 → 교체 → Health → 확인 → 기록. `--config`는 `.env.prev`·`*.prev`로 설정 되돌리기
- 종료 코드: 0 / 1 / 4 / 5 / 7 / 8 / 9
- 예시: `./src/deploy/rollback.sh --env env.test`

### verify.sh

- 사용법: `verify.sh --env <env 파일> <APP_VERSION> [--record] [--manual-smoke-ok] [--dry-run]`
- 하는 일: Host 자동 확인 → 대표 기능(`src/tests/smoke/deploy-smoke.sh` 또는 수동) → (`--record`, env.test) Verification Record
- 종료 코드: 0 / 1 / 4 / 5 / 7 / 9
- 예시: `./src/deploy/verify.sh --env env.test 1.4.2 --record --manual-smoke-ok`

### status.sh

- 사용법: `status.sh --env <env 파일> [--history <n>] [--dry-run]`
- 종료 코드: 0 / 1 / 5 / 9
- 예시: `./src/deploy/status.sh --env env.pub --history 20`

### cleanup.sh

- 사용법: `cleanup.sh --env <env 파일> [--keep <n>] [--local] [--dry-run] [--yes] [--confirm-env <이름>]`
- 종료 코드: 0 / 1 / 5 / 7 / 8 / 9
- 예시: `./src/deploy/cleanup.sh --env env.test --local --keep 5`

### remote/host-deploy.sh (직접 실행하지 않음)

- 사용법: `host-deploy.sh --dir <DEPLOY_DIR> --app <APP_NAME> [--run-id <ID>] [--dry-run] <subcommand> [args]` — `bash host-deploy.sh --help`로 subcommand 목록 확인
- 직접 실행하는 경우는 troubleshooting.md "잠금이 남아 있음"의 `force-unlock`뿐이다.

## 5. 이 단계의 Script 검증 (TASK-00000011)

| 검증 | 방법 | 결과 |
|---|---|---|
| 문법 (Bash) | `bash -n` 모든 `*.sh` | 통과 |
| 문법 (PowerShell) | `[System.Management.Automation.Language.Parser]::ParseFile`, PSScriptAnalyzer 1.24.0 (Warning 이상, `PSAvoidUsingWriteHost` 제외 — 콘솔 출력 Script) | 오류 0 |
| ShellCheck | 개발 PC에 미설치 (OQ-SECARCH-004 / OQ-DEPLOY-003) | 미실행 — 개발 환경 TASK에서 설치 후 실행 |
| `--help` | 모든 Script | 종료 코드 0 |
| `--dry-run` | Scratchpad의 가짜 env·Secret·패키지(실제 Host·Secret 아님)로 release·rollback·verify·status·cleanup·preflight·transfer·build-package·mobile | 종료 코드 0, 거부 사례(5·9·1) 확인 |
| Host Script 단위 동작 | 개발 PC 임시 디렉터리를 `--dir`로 init·lock·receive-check·put-env·rollback-check·record-verified·get-verified | 기대 종료 코드 (0, 2, 7) |
| Compose 문법 (v2) | `docker compose -f compose.yaml -f compose.migrate.yaml config --quiet` (가짜 `.env`) | 통과 |
| 실제 배포 | **하지 않음** — 배포 TASK(Major 80)에서 `env.test`로 수행 | - |

상세 출력은 `TASKS/TASK-00000011/report.md`.
