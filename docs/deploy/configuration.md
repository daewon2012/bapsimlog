# 배포 설정 (Compose, env 파일, Secret 주입, 인증서)

- 작성 : TASK-00000011 (2026-12-12)
- 지침서 : deploy.md 7.3절
- 입력 : [deployment-architecture.md](../architecture/deployment-architecture.md) 3·4절, [secret-controls.md](../architecture/security/secret-controls.md), [zone-design.md](../architecture/security/zone-design.md) 4·5절, [data-protection-design.md](../architecture/security/data-protection-design.md), [common-foundation.md](../architecture/common-foundation.md) 1절
- 파일 : `src/deploy/compose.yaml`, `src/deploy/compose.migrate.yaml`, `src/deploy/edge/`, `src/deploy/deploy.conf`, `src/env.*`

## 1. Compose 구성 (`src/deploy/compose.yaml`)

| 서비스 | Image | Network | 게시 Port | Volume (Bind Mount) | 실행 사용자 / 제한 | Health Check | 의존 |
|---|---|---|---|---|---|---|---|
| `edge` | `${EDGE_IMAGE}` (Caddy) | front | `${EDGE_HTTP_BIND}:${EDGE_HTTP_PORT}→8080`, `${EDGE_HTTPS_BIND}:${EDGE_HTTPS_PORT}→8443` | `./edge:/etc/caddy:ro`, `./data/edge-data:/data`, `./data/edge-config:/config` | `EDGE_UID`, `read_only`, `cap_drop: ALL`, `no-new-privileges` | Caddy Admin(`127.0.0.1:2019`) 응답 | api healthy |
| `api` | `${BACKEND_IMAGE}:${APP_VERSION}` | front, back | 없음 | `./data/meal-photos` | `APP_UID`, `read_only`+`tmpfs /tmp`, `cap_drop: ALL`, `no-new-privileges` | `GET http://127.0.0.1:8000/health` | db healthy |
| `worker` | 같은 Image, `python -m bapsimlog.main.worker` | front, back | 없음 | `./data/meal-photos` | api와 같음 | `python -m bapsimlog.main.health --worker` (Heartbeat) | db healthy |
| `db` | `${DB_IMAGE}` (Postgres 18.7) | back | 없음 | `./data/pgdata:/var/lib/postgresql` | Image 기본(초기화 후 `postgres`), `no-new-privileges` (cap_drop·read_only 예외, CTRL-NET-011) | `pg_isready` | - |
| `migrate` | 같은 backend Image | back | 없음 | - | api와 같음 | - | db healthy — **`compose.migrate.yaml`에만 있고 배포 Script는 실행하지 않는다** (운영 Runbook) |

공통 :

- `restart: unless-stopped` + Docker 서비스 부팅 시 자동 시작 → Host 재부팅 후 자동 기동 (NFR-AVAIL-003).
- Log : `json-file` Driver, `max-size 10m`, `max-file 5` (Container당 최대 50MB, ADR-017).
- Network : `front`(bridge, Subnet `FRONT_SUBNET` 고정), `back`(`internal: true`). `edge`는 `back`에 없다 (FW-012).
- Image Tag는 변수(`APP_VERSION`)로만 바꾼다. `latest`를 쓰지 않는다.
- **Compose v1 1.29.2 호환** (WA-04) : 최상위 `version`·`name`, `profiles`, `include`, v2 전용 `configs`·`secrets`, `deploy.resources`를 쓰지 않는다. Script는 항상 `-p bapsimlog -f compose.yaml`로 실행하고, `docker compose`가 있으면 쓰고 없으면 `docker-compose`를 쓴다 (`host-deploy.sh` `compose_cmd`). 1회 실행 서비스(`migrate`)는 `profiles` 대신 별도 파일로 분리했다.
- `edge`는 비 Root·추가 Capability 없이 Container 내부 8080/8443에서 Listen하고 Host 80/443이 연결된다 (`no-new-privileges`는 File Capability를 막으므로 낮은 Port 바인딩 대신 Port 변환을 쓴다). HTTP→HTTPS 전환 주소에 내부 Port가 나오지 않도록 Caddy 자동 전환을 끄고 직접 308 전환한다.
- 검증 : 개발 PC v2 `docker compose … config --quiet`(build-package.ps1 4-6), Host v1/v2 `config -q`(`host-deploy.sh` 교체 직전). 개발 PC에서 v2 5.7.0으로 검증 통과 (TASK-00000011 report.md). Host v1 검증은 첫 배포 TASK에서 확인한다 (QA-017).

## 2. env 파일 (`src/`)

| 파일 | [배포 대상] 영역 | [Application] 영역 | Git | 사용 |
|---|---|---|---|---|
| `env.example` | Key와 설명 | Key와 설명 | 포함 | 형식 기준 |
| `env.sandbox` | 없음 (배포 대상 아님 → `--env`로 거부) | 개발 PC 값 | 포함 | Agent 회귀 테스트 |
| `env.test` / `env.stage` / `env.pub` | `DEPLOY_ENV`, `DEPLOY_HOST`, `DEPLOY_DIR`, `IMAGE_PLATFORM`, `HOST_SSH_PORT` | 환경별 값 | 포함 | 배포 Script `--env` |
| `env.test.local` / `env.stage.local` / `env.pub.local` | - | - ([Secret] 영역만) | **제외** | 배포 Script가 Secret 파일 생성에 사용 |

이 TASK에서 추가한 Key (Application 영역, 배포·Edge 관련. backend 설정 Key 전체는 공통 기능 TASK에서 추가한다 — common-foundation.md 1절) :

| Key | test / stage | pub | 설명 |
|---|---|---|---|
| `APP_ENV` | `test` / `stage` | `pub` | 실행 환경 이름 (Pub 금지 조합 검사, CTRL-APP-020) |
| `PUBLIC_BASE_URL` | 사용자 기입 | 사용자 기입 (WA-56) | Email Link·Web 안내·App 연결 주소 |
| `EDGE_TLS_MODE` | `off` | `acme` | Caddyfile 선택 (`Caddyfile.<값>`) |
| `EDGE_SITE_ADDRESS` | 비움 (off) | 사용자 기입 (Domain) | Caddy 사이트 주소 |
| `EDGE_HTTP_PORT` / `EDGE_HTTPS_PORT` | `80` / `443` | `80` / `443` | Host 게시 Port |
| `EDGE_HTTP_BIND` / `EDGE_HTTPS_BIND` | `0.0.0.0` / `127.0.0.1` | `0.0.0.0` / `0.0.0.0` | 게시 주소 (TLS off 환경은 HTTPS 외부 미노출) |
| `FRONT_SUBNET` | `172.30.0.0/24` | 같음 | api가 신뢰할 edge 출처 (CTRL-NET-009) |
| `API_WORKERS` | `2` | `2` | Uvicorn Worker 수 |
| `DB_NAME`, `DB_USER`, `DB_MIGRATION_USER` | `bapsimlog`, `app_rw`, `migration_owner` | 같음 | Database·계정 이름 — 데이터베이스 설계 역할 이름 (WA-74, OQ-DEPLOY-005) |
| `DB_OPS_READONLY_ROLE` | `ops_readonly` | 같음 | 운영 조회 계정 Role (SI-17, Migration `0007` 조건). sandbox에는 없음 (WA-74, TASK-00000012) |

- [운영] 영역 Key(`OPS_*`, TASK-00000012)는 운영 Script 전용이다. `release.sh`는 Host `.env`에 넣지 않고, 운영 Script가 Host `{DEPLOY_DIR}/ops.env`로 보낸다 ([docs/operation/variables.md](../operation/variables.md)).

### 2.1 Host `.env` 만드는 방식

`release.sh`(`render_app_env`)가 선택한 env 파일에서 **[배포 대상] 영역 Key를 뺀** `KEY=value` 줄과 Script가 정하는 값(`COMPOSE_PROJECT_NAME`, `APP_NAME`, `APP_VERSION`, `BACKEND_IMAGE`, `EDGE_IMAGE`, `DB_IMAGE`, `APP_UID`, `EDGE_UID`)을 합쳐 ssh **표준 입력**으로 Host `{DEPLOY_DIR}/.env.next`에 쓴다. Container 교체 단계에서 `.env`를 `.env.prev`로 보관하고 `.env.next`를 `.env`로 바꾼다. 바뀐 Key 이름은 `logs/config-changes.log`에 남는다 (값 없음).

## 3. 설정 변경 시 재배포 필요 여부

| 변경 | 방법 | 서비스 영향 |
|---|---|---|
| Application 설정 값 (Recognition Limit, AI Cap, `MIN_SUPPORTED_APP_VERSION`, `AI_MODEL` 등) | `src/env.<환경>` 수정 → `release.sh --env <파일> --config-only` (패키지 Build 불필요) | 재기동 수십 초 |
| Secret 교체 | `src/env.<환경>.local` 수정 → `release.sh --env <파일> --config-only` (`--secrets-only`와 같음). 교체 절차는 운영 설계 | 재기동 수십 초 |
| Compose·Caddyfile 변경 | 패키지에 포함 → **새 버전** Build·배포 | 배포와 같음 |
| [배포 대상] 영역 (Host 별칭·경로) | env 파일 수정 후 다음 Script 실행부터 적용. `DEPLOY_DIR` 변경은 새 Host 최초 준비와 같다 | - |
| backend 코드 | 새 버전 Build·배포 | 배포와 같음 |

## 4. Secret 주입 (`secret-controls.md` 2절 구현)

```mermaid
flowchart TB
    subgraph PC["개발 PC (Z-MGMT)"]
        L["src/env.ENV.local<br/>(Git 제외)"]
        C["deploy.conf SECRETS_API / WORKER / DB / MIGRATE<br/>(Key 이름만)"]
        R["release.sh render_secret_file<br/>값은 인자·출력에 없음"]
        L --> R
        C --> R
    end
    subgraph H["Host DEPLOY_DIR/secrets (700)"]
        A["api.secrets.env (600)"]
        W["worker.secrets.env (600)"]
        D["db.secrets.env (600)"]
        M["migrate.secrets.env (600)"]
    end
    R -->|"ssh 표준 입력"| A
    R -->|"ssh 표준 입력"| W
    R -->|"ssh 표준 입력"| D
    R -->|"ssh 표준 입력"| M
    A -->|env_file| api[api]
    W -->|env_file| worker[worker]
    D -->|env_file| db[(db)]
    M -->|env_file| migrate[migrate]
```

| Host 파일 | 들어가는 Key (원본 `env.<환경>.local` Key) | Container |
|---|---|---|
| `secrets/api.secrets.env` | `DB_PASSWORD`, `AI_API_KEY`, `SMTP_PASSWORD`, `SNS_KAKAO_ADMIN_KEY`, `SNS_GOOGLE_SERVER_CREDENTIAL`, `SESSION_HASH_KEY`, `SESSION_HASH_KEY_PREVIOUS`, `LINK_HASH_KEY`, `SNS_APPLE_PRIVATE_KEY_B64`(← `SNS_APPLE_PRIVATE_KEY_FILE` 파일) | api |
| `secrets/worker.secrets.env` | api에서 `AI_API_KEY`, `SMTP_PASSWORD` 제외 | worker |
| `secrets/db.secrets.env` | `POSTGRES_PASSWORD`(← `DB_MIGRATION_PASSWORD`), `DB_APP_PASSWORD`(← `DB_PASSWORD`, 초기화 Script용 — OQ-DEPLOY-005) | db |
| `secrets/migrate.secrets.env` | `DB_MIGRATION_PASSWORD` | migrate (운영 Runbook) |

- 필수 Key(`SECRETS_REQUIRED` : `DB_PASSWORD`, `DB_MIGRATION_PASSWORD`, `SESSION_HASH_KEY`, `LINK_HASH_KEY`)가 비어 있으면 `release.sh`는 Host에 접속하기 전에 중단한다 (종료 코드 1). 그 밖의 Key는 값이 있을 때만 넣고, 필요한 값이 빠지면 backend가 기동 시 Fail Fast 한다 (CF-01).
- 환경 간 재사용 검사 : `release.sh`가 대상 `.local`과 다른 환경 `.local`의 같은 Key 값을 **SHA-256 Hash로만** 비교해 같으면 중단한다 (SEC-SECRET-003, TEST-SEC-039). `SSH_*` Key는 비교하지 않는다.
- 값은 명령 인자·콘솔·Log·`--dry-run` 출력에 나오지 않는다. 표준 입력 → Host `*.next`(600) → 교체 시 이전 파일은 `*.prev`로 보관 (자동 Rollback 때 복원).
- **SI-06 Apple Key 파일** : secret-controls.md는 Read-only File Mount를 정했지만, 비 Root Container(`APP_UID`)가 배포 계정 소유 600 파일을 읽을 수 없고 Host에서 소유자를 바꾸려면 sudo가 필요하다. 그래서 파일 내용을 Base64로 `SNS_APPLE_PRIVATE_KEY_B64` 환경 변수에 넣는다 (다른 Secret과 같은 보호 수준). backend는 이 값을 Decode해 Memory에서 사용한다 — backend 설정 Loader가 따라야 한다 (OQ-DEPLOY-011).
- SI-11 Backup 공개 Key, SI-12 Backup 저장소 Credential, SI-17 운영 조회 계정은 운영 Script(TASK-00000012)가 쓴다. 배포 Script는 다루지 않는다.

## 5. 인증서 (TLS)

| 환경 | `EDGE_TLS_MODE` | 인증서 | 저장 | 갱신 |
|---|---|---|---|---|
| pub | `acme` | 공인 인증서 (Caddy ACME 자동 발급, HTTP-01/TLS-ALPN) | `data/edge-data` (edge만 Mount, 700) | Caddy 자동 갱신 (SEC-SECRET-009) |
| test / stage | `off` | 없음 (내부망 HTTP, EXC-SEC-001) | - | - |
| test / stage (선택) | `internal` | Caddy 내부 CA | `data/edge-data` | 자동 |

- `acme` 조건 : `EDGE_SITE_ADDRESS`가 Pub Domain이고 DNS가 Pub Host를 가리키며 80/443이 인터넷에서 열려 있어야 한다. 발급 전에는 `/health` 확인이 실패한다 ([troubleshooting.md](troubleshooting.md#인증서-발급-실패)).
- 인증서 파일은 Git·패키지·개발 PC에 두지 않는다. Image 교체·재배포에도 `data/edge-data`는 유지된다.
- TLS 1.2 / 1.3만, HSTS `max-age=31536000`(Pub), 평문 HTTP는 `/web/*`·`/.well-known/*`만 308 전환하고 나머지는 400 (zone-design.md 4절).
