# 배포 변수 정의

- 작성 : TASK-00000011 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/deploy.md` 6절
- Runbook과 Script는 실제 값 대신 아래 변수만 사용한다. 실제 Host 주소·계정·Key 파일은 `src/config/ssh_config`(Git 관리 밖의 Key와 함께 개발 PC에만)에 있고, 이 문서와 env 파일에는 **SSH 별칭**만 쓴다.

## 1. 변수 표

| 변수 | 의미 | 예 | 값의 위치 | 민감 여부 |
|---|---|---|---|---|
| `ENV_FILE` | 배포 대상 환경을 정하는 env 파일 (2절) | `env.test` | 배포 명령의 `--env` 옵션 (Script는 `src/` 기준으로 찾는다) | N |
| `DEPLOY_ENV` | 배포 환경 이름 | `test` / `stage` / `pub` | 선택한 env 파일 [배포 대상] 영역 | N |
| `DEPLOY_HOST` | 배포 대상 Host의 SSH 별칭 | `bapsimlog-test` (예시) | 선택한 env 파일 (별칭만. 실제 주소·계정은 `src/config/ssh_config`) | N (별칭만) |
| `DEPLOY_DIR` | Host의 배포 디렉터리 | `/opt/bapsimlog` | 선택한 env 파일 | N |
| `IMAGE_PLATFORM` | 대상 CPU Architecture | `linux/amd64` (WA-58) | 선택한 env 파일. `env.test` = `env.pub` 필수 | N |
| `HOST_SSH_PORT` | Host SSH Port (방화벽 규칙 확인용) | `22` | 선택한 env 파일 (접속은 `ssh_config` 값 사용) | N |
| `APP_NAME` | Compose Project 이름, 패키지 이름 접두사 | `bapsimlog` | `src/deploy/deploy.conf` | N |
| `APP_VERSION` | 배포할 버전 Tag (Semantic Version) | `1.4.2`, `1.5.0-rc.1` | 배포 명령 인자, `build-package.ps1 -Release` | N |
| `BACKEND_IMAGE` | backend Image 이름 | `bapsimlog-backend` | `deploy.conf` | N |
| `EDGE_IMAGE`, `DB_IMAGE` | 외부 Image Tag | `caddy:2.11.9-alpine`, `postgres:18.7-trixie` | `deploy.conf` | N |
| `EDGE_IMAGE_DIGEST`, `DB_IMAGE_DIGEST` | 외부 Image Digest 고정값 | `sha256:…` | `deploy.conf` (Image 갱신 시 Operator 기록) | N |
| `KEEP_RELEASES` | Host·개발 PC 보관 Release 수 | `3` | `deploy.conf` | N |
| `HEALTH_TIMEOUT_SECONDS` | 교체 후 Health 대기 상한 | `180` | `deploy.conf` | N |
| `MIN_FREE_DISK_MB` | Host Disk 최소 여유 | `5120` | `deploy.conf` | N |
| `APP_UID`, `EDGE_UID` | api·worker / edge Container 실행 UID (data 디렉터리 소유자) | `10001`, `10002` | `deploy.conf` | N |
| `RUN_ID` | 배포 실행 식별자 (잠금·기록) | `20261212T010203Z-1234` | Script가 생성 | N |
| Secret (`DB_PASSWORD` 등) | 서비스별 Secret | - (값을 적지 않는다) | `src/env.<환경>.local` → Host `{DEPLOY_DIR}/secrets/<service>.secrets.env` (configuration.md 4절) | **Y** |

- Application 설정 Key(`APP_ENV`, `EDGE_TLS_MODE`, `EDGE_SITE_ADDRESS`, `PUBLIC_BASE_URL`, `DB_NAME` 등)는 [configuration.md](configuration.md) 2절에 정의한다.
- Runbook의 명령에 나오는 `"$ENV_FILE"`, `"$APP_VERSION"`은 Runbook Step 0에서 Shell 변수로 정한다 (release-runbook.md Step 0).

## 2. 배포 대상 환경 선택 (`--env`)

모든 배포 Script는 `--env <env 파일>`을 **필수**로 받는다. 지정한 파일에 따라 대상 Host와 경로가 정해진다.

```mermaid
flowchart TB
    CMD["release.sh --env env.pub 1.4.2"] --> READ["env.pub [배포 대상] 영역 읽기<br/>DEPLOY_ENV · DEPLOY_HOST · DEPLOY_DIR · IMAGE_PLATFORM"]
    READ --> CHK{"검사"}
    CHK -->|"--env 없음 · 파일 없음 · env.sandbox · *.local · 필수 값 빈 칸"| STOP["중단 (종료 코드 5)"]
    CHK -->|"pub · stage"| CONF["환경 이름 직접 입력<br/>또는 --yes --confirm-env pub"]
    CHK -->|test| GO["대상 출력 후 진행"]
    CONF --> GO
    GO --> USE["패키지 Platform · 전달 위치 · 교체 위치 · 기록 위치 결정"]
```

| 지정한 env 파일 | 배포 대상 | `DEPLOY_HOST` | `DEPLOY_DIR` | 사용자 |
|---|---|---|---|---|
| `env.test` | 배포 테스트 서버 (Test Host) | Test Host SSH 별칭 | `/opt/bapsimlog` (기본) | Agent·사용자 |
| `env.stage` | 테스트 서버 (Stage Host) | Stage Host SSH 별칭 | `/opt/bapsimlog` (기본) | 사용자 |
| `env.pub` | 운영 서버 (Pub Host) | Pub Host SSH 별칭 | `/opt/bapsimlog` (기본) | 사용자 |

규칙 (Script가 강제한다, `src/deploy/lib/common.sh`):

- `--env` 생략, 파일 없음, `env.sandbox`·`env.example`·`*.local` 지정, `DEPLOY_ENV`·`DEPLOY_HOST`·`DEPLOY_DIR`·`IMAGE_PLATFORM` 빈 값, 파일 이름과 `DEPLOY_ENV` 불일치 → 즉시 중단 (종료 코드 5). 기본 환경은 없다.
- `env.test`와 `env.pub`의 `IMAGE_PLATFORM`이 다르면 중단한다.
- Script는 시작할 때 선택된 env 파일, `DEPLOY_ENV`, `DEPLOY_HOST`, `DEPLOY_DIR`, `IMAGE_PLATFORM`, 버전을 출력한다.
- `pub`·`stage`는 확인 지점에서 환경 이름을 직접 입력해야 진행한다. 비대화형 실행은 `--yes --confirm-env pub`(또는 `stage`)가 필요하다 (CTRL-SECRET-011).
- `current-version`, `previous-version`, `logs/`, `verified/`는 `DEPLOY_DIR` 아래에 있으므로 환경별로 분리된다. Rollback도 같은 `--env`로 실행한다.
- Agent는 `env.test`까지만 배포한다. `env.stage`, `env.pub`는 사용자가 배포한다.
- 운영 Script(`src/script/operation/`, TASK-00000012)도 같은 `--env` 규칙과 `lib/common.sh`를 사용한다.
