# Local Server (개발 PC)

- 작성 : TASK-00000014 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/dev-setup.md` 7.3절
- 입력 : [technology-stack.md](../architecture/technology-stack.md) 1·3절, [test-environment.md](../test/test-environment.md) 2·3·4절, [docs/deploy/configuration.md](../deploy/configuration.md) 1절, `src/deploy/deploy.conf`, ADR-003, ADR-012, WA-04
- Cache·Message Broker·Object Storage는 사용하지 않는다 (ADR-001, ADR-007, ADR-013). Meal Photo는 파일 Volume(개발 PC는 임시 디렉터리)이다.

## 1. Server 목록

| Server | 용도 | 버전 (Image) | 실행 방식 | Data | 초기 데이터 | 접속 정보 (env.sandbox Key, 값은 기록하지 않음) |
|---|---|---|---|---|---|---|
| PostgreSQL (dev) | 개발 (uvicorn·worker를 개발 PC에서 직접 실행할 때) | `postgres:18.7-trixie` — `deploy.conf`의 `DB_IMAGE_DIGEST`와 같은 Digest | Compose Project `bapsimlog-dev` (`src/deploy/compose.dev.yaml`) | Named Volume `bapsimlog-dev-pgdata` (영속) | 기동 시 Role 생성(`migration_owner`, `app_rw`, `ops_readonly` — 배포 `db` 초기화와 같은 Script) → `migrate upgrade head` → (선택) dev Seed | `DB_NAME`, `DB_USER`, `DB_MIGRATION_USER` (기존) + `DEV_DB_PORT`(추가). 비밀번호는 3절 |
| PostgreSQL (sandbox) | 회귀·E2E | 같은 Image | sandbox Compose (`compose.yaml` + `compose.sandbox.yaml`, 82-01-04) | 실행마다 새 Volume, Host 게시 없음 | E2E 시작 시 `migrate upgrade head`, API로 Seed | Runner가 실행마다 만든 임시 Secret (test-environment.md 2.1) |
| PostgreSQL (fd Integration) | `fd`·`migration` 테스트 | 같은 Image | testcontainers (Session당 1개, 임의 Port) | Container 수명 | test-environment.md 3절 | testcontainers가 생성 |
| Mailpit (dev) | Email Link 흐름 수동 확인 | `axllent/mailpit:v1.35.0` | Compose Project `bapsimlog-dev` | 메모리 (재기동 시 삭제) | 없음 | `SMTP_HOST`·`SMTP_PORT`(공통 기능 10-01이 Key 확정) + `DEV_MAILPIT_SMTP_PORT`, `DEV_MAILPIT_UI_PORT`(추가) |
| Mailpit (sandbox) | E2E 메일 수신·Link 추출 | 같은 Image | sandbox Compose | 메모리 | 없음 | test-environment.md 2.3 |
| fake-sns | SNS JWKS·Token 교환·연결 해제 Fake | 자체 (`src/tests/fakes/servers/fake_sns/`, Python 표준 Library) | sandbox Compose 서비스 / FD Integration은 Process. dev Compose에는 82-01-04 이후 추가 | 메모리 | 실행 시 생성한 RSA Key | `SNS_*_JWKS_URL` 등 (test-environment.md 2.2) |
| Reverse Proxy (Caddy) | sandbox에서 운영과 같은 경로 검증 | `caddy:2.11.9-alpine` (Digest 고정) | sandbox Compose만 (dev는 uvicorn 직접 접속) | 없음 (`EDGE_TLS_MODE=off`) | - | `EDGE_*` (기존) |
| 관측 도구 | 사용 안 함 (Log는 Container stdout JSON) | - | - | - | - | - |

- 모든 Server는 Container로 실행한다. 직접 설치(Windows용 PostgreSQL 등)는 하지 않는다 — 운영과 같은 Image를 쓰기 위해서다.
- dev Compose도 Compose v1 1.29.2가 지원하는 문법만 쓴다 (WA-04, 같은 검사 도구로 검사). `profiles`를 쓰지 않는다.

## 2. Port 할당

모든 게시 Port는 `127.0.0.1`에만 Bind 한다 (외부 노출 없음).

| Server | Port | 용도 | 충돌 시 대체 Port | 정의 위치 |
|---|---|---|---|---|
| backend api (uvicorn 직접 실행) | 8000 | dev | 18000 (`--port`) | `dev.ps1 start` 인자 |
| PostgreSQL (dev) | 15432 | dev | 25432 | env.sandbox `DEV_DB_PORT` |
| Mailpit SMTP (dev) | 11025 | dev | 21025 | env.sandbox `DEV_MAILPIT_SMTP_PORT` |
| Mailpit UI·API (dev) | 18025 | dev | 28025 | env.sandbox `DEV_MAILPIT_UI_PORT` |
| edge HTTP (sandbox) | 8080 | sandbox (E2E, Emulator `adb reverse`) | 18080 | env.sandbox `EDGE_HTTP_PORT` (기존) |
| edge HTTPS (sandbox) | 8443 | sandbox (TLS off, 사용 안 함) | 18443 | env.sandbox `EDGE_HTTPS_PORT` (기존) |
| Mailpit UI·API (sandbox) | 8025 | sandbox | 18026 | compose.sandbox.yaml (82-01-04) |
| fake-sns Harness (sandbox) | 8090 | sandbox | 18090 | compose.sandbox.yaml (82-01-04) |
| PostgreSQL (sandbox) | 게시 없음 | sandbox (`back` internal Network) | - | compose.yaml |
| PostgreSQL (testcontainers) | 임의 (Docker 할당) | fd Integration | - | testcontainers |
| Android Emulator Console / adb | 5554–5585 / 5037 | Emulator | Android 도구 자동 | Android SDK |

- dev(15432)와 sandbox(게시 없음)·testcontainers(임의)는 Port·Project·Volume이 모두 다르다. **테스트는 dev Database에 접속하지 않는다** — Runner는 `DEV_*` Key를 읽지 않는다.
- 점검 TASK는 위 Port의 사용 여부를 읽기 전용으로 확인한다 ([check-plan.md](check-plan.md) C-30).

## 3. dev Local Server 명령

`src/script/dev/services.ps1` (PowerShell 7) — 작성 : setup-tasks.md `05010201`. `dev.ps1 services:<동작>`으로도 호출한다.

| 명령 | 동작 | 데이터 영향 |
|---|---|---|
| `services.ps1 up` | ① `src/.dev/dev.secrets.env` 없으면 무작위 비밀번호(32 Byte, Base64URL) 생성 — 값은 출력하지 않음 ② `docker compose -p bapsimlog-dev -f src/deploy/compose.dev.yaml --env-file src/env.sandbox --env-file src/.dev/dev.secrets.env up -d --wait` ③ `migrate upgrade head` (backend가 생긴 뒤) | 없음 (기존 Volume 유지) |
| `services.ps1 down` | `docker compose -p bapsimlog-dev ... down` (Volume 유지) | 없음 |
| `services.ps1 reset` | 확인 질문(`[y/N]`, `-Yes`로 생략) → `down -v` → `up` → Migration → (선택) `-Seed` | **dev Database 전체 삭제 후 재생성** |
| `services.ps1 status` | `docker compose -p bapsimlog-dev ps`, Port 응답 확인(`pg_isready`, Mailpit `/api/v1/info`) | 없음 |
| `services.ps1 seed` | dev Seed (Account 2개, 7일 Meal Record — 공통 기능·Domain TASK가 Seed 내용을 추가) | dev 데이터 추가 |

| 항목 | 규칙 |
|---|---|
| dev 비밀번호 | `src/.dev/dev.secrets.env`(Git 제외, `.gitignore`에 `src/.dev/` 추가)에 Script가 생성. 실제 서비스에 통하지 않는 Local 전용 값이며 env 파일에 두지 않는다 (sandbox Runner 임시 Secret과 같은 원칙, test-environment.md 2.1). `reset` 시 다시 생성 |
| Meal Photo 저장 | dev : `src/.dev/meal-photos/` (Git 제외). sandbox : Compose Volume |
| Data 초기화 | `reset` 한 명령. 테스트·Runner는 dev Project를 건드리지 않는다 |
| 중지 순서 | 개발 종료 시 `down` (선택). Docker Desktop 종료 시 자동 중지, 재기동은 `up` |

```mermaid
sequenceDiagram
    participant U as 개발자 / Agent
    participant S as services.ps1
    participant D as Docker (bapsimlog-dev)
    participant B as backend (uv run)
    U->>S: up
    S->>S: dev.secrets.env 없으면 생성 (값 미출력)
    S->>D: compose up -d --wait (db, mailpit)
    D-->>S: healthy
    S->>B: migrate upgrade head (migration_owner)
    B-->>S: head
    U->>B: dev.ps1 start (uvicorn 127.0.0.1:8000, app_rw)
    U->>S: reset -Yes
    S->>D: down -v → up
```
