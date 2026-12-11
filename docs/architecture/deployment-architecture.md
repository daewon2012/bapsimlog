# 밥심로그 Deployment Architecture (8단계)

- 작성 : TASK-00000007 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/architecture.md` 13.1절
- 다이어그램 : [diagrams/06-deployment.mmd](diagrams/06-deployment.mmd)
- 상세 절차·Script·디렉터리·방화벽 규칙은 배포 설계(TASK-00000011, `docs/deploy/`)와 운영 설계(TASK-00000012)에서 정한다. Host는 역할 이름으로만 적는다.
- 관련 ADR : ADR-011, ADR-013, ADR-014

## 1. 환경

| 환경 | 위치 | env 파일 | 사용 주체 | 목적 | 구성 차이 |
|---|---|---|---|---|---|
| dev | 개발 PC (Windows, Docker 29.8.1 / Compose v2 5.5.1) | - | Operator·Agent | 코드 작성, Image Build, Release Package 생성 | - |
| sandbox | 개발 PC (Docker) | `env.sandbox` | Agent 전용 | 회귀 테스트(Regression), Integration·E2E | Compose Override `compose.sandbox.yaml`로 `mailpit` 추가, AI는 Fake Adapter 기본(`AI_PROVIDER=fake`), `edge` TLS off, Test 데이터만. 배포 대상 아님 |
| test | Test Host (Ubuntu 24.04, Docker 29.4.2 / Compose 1.29.2, 내부망) | `env.test` + `env.test.local` | Operator·Agent | Release Package 실제 설치·배포 후 점검 (Verification Record) | `EDGE_TLS_MODE=off`(EXC-SEC-001), 실제 외부 AI·SNS·메일 (Test 계정), Test 데이터만 |
| stage | Stage Host (Test Host와 같은 구성) | `env.stage` (+ `env.stage.local` 확정 시) | Operator (Agent 사용 안 함) | 릴리즈 후 장기 안정성 테스트 | test와 같음 |
| pub | Pub Host (가정 : Ubuntu 24.04, Docker, 외부 HTTPS 경로 — WA-17) | `env.pub` + `env.pub.local` | Operator (Agent 사용 안 함) | 운영 | `EDGE_TLS_MODE=acme`(공인 인증서), Domain(WA-56), 실제 User 데이터, Backup |

모든 배포 환경은 **같은 Release Package**와 같은 Compose 정의를 쓰고 env 파일만 다르다 (NFR-DEPLOY-004, NFR-MAIN-003).

릴리즈 순서 : Build(개발 PC, 1회) → test 설치·확인(Verification Record) → pub 설치 → 필요 시 stage 설치 (AGENTS.md, deploy.md 9.5절).

## 2. 실행 단위

| 실행 단위 | Application | 형태 | Image | 대상 OS·CPU |
|---|---|---|---|---|
| `edge` | (진입점) | Container | `caddy:2.11.9-alpine` + 설정 파일 | linux/amd64 (가정, `IMAGE_PLATFORM`, Q-53) |
| `api` | backend | Container (Uvicorn, Worker Process 2개 기본 — 설정값) | `bapsimlog-backend:{APP_VERSION}` (Python 3.14.11 slim 기반, 비 Root) | linux/amd64 |
| `worker` | backend | Container (같은 Image, 명령만 다름 : `python -m bapsimlog.main.worker`) | 같은 Image | linux/amd64 |
| `db` | Database | Container | `postgres:18.7-trixie` | linux/amd64 |
| `migrate` | backend (Schema 변경) | 1회 실행 Container (`docker-compose run --rm migrate`) — 같은 Image, Alembic, Migration 계정 | 같은 Image | 운영 Runbook에서만 실행 (TASK-00000012) |
| S1 App | mobile | Android App Bundle / iOS IPA | - | Android 16 (API 36) / iOS 15+, 배포는 Play 내부 테스트 트랙·TestFlight (WA-10) |

## 3. Topology

```mermaid
flowchart TB
    subgraph host["Test / Stage / Pub Host (환경별 1대, Docker Compose)"]
        subgraph front["Network front (bridge, Outbound 가능)"]
            edge["edge : Caddy<br/>게시 Port : HTTPS 443 · HTTP 80"]
            api["api : backend<br/>내부 8000"]
            worker["worker : backend<br/>Listen 없음"]
        end
        subgraph back["Network back (internal)"]
            db[("db : Postgres<br/>내부 5432")]
        end
        vphoto[("Volume meal-photos")]
        vpg[("Volume pgdata")]
        vedge[("Volume edge-data<br/>인증서")]
    end
    internet([User 기기 / Browser]) -->|HTTPS| edge
    edge -->|HTTP 8000| api
    api --> db
    worker --> db
    api --- vphoto
    worker --- vphoto
    db --- vpg
    edge --- vedge
    api -->|HTTPS Outbound| ext[[AI · SNS · Email]]
    worker -->|HTTPS Outbound| ext
```

| 항목 | 결정 |
|---|---|
| 게시 Port | `edge`만 Host에 게시 : Pub 443(HTTPS)·80(HTTPS 전환·ACME), Test·Stage는 `EDGE_HTTP_PORT`(기본 80) 내부망. 번호는 env 값으로 바꿀 수 있다 (SEC-NET-009) |
| 내부 Port | `api` 8000, `db` 5432 — 게시하지 않음 |
| 영속 데이터 | `pgdata`, `meal-photos`, `edge-data`는 Host 디렉터리(`{DEPLOY_DIR}/data/...`)에 Bind Mount — 재배포·Image 교체에도 유지 (NFR-DEPLOY-006). 정확한 경로·권한은 TASK-00000011 |
| Network | `front`(edge·api·worker), `back`(api·worker·db, `internal: true`) ([security-overview.md](security-overview.md) 1절) |
| 자원 | 초기 규모(WA-34)에서 2 vCPU / 4GB RAM / 데이터 Disk 100GB 이상을 권장 시작값으로 둔다 — Host 사양 확인은 배포 설계 |

## 4. 배포 방식

| 단계 | 방식 | 근거 |
|---|---|---|
| Build | 개발 PC에서 `src/deploy/build-package.ps1 -Release $release -Env env.test,env.pub` 1회 : 회귀 테스트 통과 확인 → backend Image Build(`IMAGE_PLATFORM` 대상 Cross Build) → `caddy`, `postgres` Image Pull·고정 → 모든 Image를 `images/*.tar`로 저장 → `compose.yaml`, Edge 설정, `VERSION`과 함께 `tar.gz` + `sha256sums.txt` | TC-06, deploy.md 11.5절, SEC-OPS-004 |
| 전달 | scp로 Host `{DEPLOY_DIR}/releases/`에 복사 → SHA-256 확인 | TC-06 |
| 기동 | ssh로 Host Script 실행 : `docker load` → `.env`·서비스별 Secret 파일 생성 → `docker-compose -f compose.yaml up -d` (v1, v2 모두 지원하는 Wrapper : `docker compose` 있으면 사용, 없으면 `docker-compose`) → Health Check 확인 → current/previous 버전 기록 | WA-04, QA-016, QA-017 |
| Host 요구 | Host에서 Build 0회, Registry 접근 불필요 (Image는 패키지 안). Outbound는 외부 AI·SNS·메일·ACME·OS 갱신만 | NFR-DEPLOY-003 |
| Database Migration | 배포 Script에 포함하지 않는다. 운영 설계의 Schema 변경 Runbook에서 `migrate` 실행 (TASK-00000011 범위 밖). Migration은 **확장 → 전환 → 축소**(Expand / Contract)로 써서 직전 Release가 새 Schema에서도 동작하게 한다 (되돌리기 가능, NFR-MAIN-004) | TASKS.md TASK-00000011 |

### 4.1 Compose v1 호환 규칙 (WA-04, QA-017)

| 규칙 | 이유 |
|---|---|
| 파일 이름 `compose.yaml`이지만 Script는 항상 `-f compose.yaml`로 지정 | 1.29.2 기본 파일 이름 탐색 차이 회피 |
| 최상위 `version` Key를 쓰지 않는 Compose Specification 문법 중 1.29.2가 지원하는 항목만 사용 : `services`, `networks`(`internal`), `volumes`, `env_file`, `healthcheck`, `depends_on`(`condition: service_healthy`), `restart`, `logging`, `user`, `read_only`, `tmpfs`, `cap_drop`, `security_opt` | 1.27 이상은 Compose Specification 지원 |
| 쓰지 않음 : `include`, `develop`, `configs`·`secrets`의 v2 전용 기능, `profiles`(sandbox는 Override 파일로 대체), `deploy.resources`(v1 비Swarm 무시) | v2 전용 또는 동작 차이 |
| 개발 PC v2와 Host v1에서 같은 파일로 `config` 검증·기동을 확인하는 것을 배포 설계의 Script 검증 항목으로 둔다 | QA-017 |

## 5. 확장 / 복구

| 항목 | 결정 |
|---|---|
| 수평 확장 | 하지 않는다 (WA-34). `api`는 Container 1개 안에서 Uvicorn Worker 수로 조정. 규모 증가 시 Host 사양 상향(수직) → 이후 필요하면 ADR |
| 재시작 정책 | 모든 서비스 `restart: unless-stopped` + Docker 서비스 부팅 시 자동 시작 → Host 재부팅 후 자동 기동 (NFR-AVAIL-003, QA-013) |
| 기동 순서 | `db` healthcheck 통과 후 `api`·`worker` 기동 (`depends_on: condition: service_healthy`). `api`는 Database 연결 실패 시 재시도 후 비정상 종료 → 재시작 정책으로 회복 |
| 배포 중단 | Container 교체 동안 수 초 ~ 수십 초 중단 (≤ 5분, QA-015). 중단 중 S1 App은 공통 연결 오류 안내 (FR-COM-001) |
| 되돌리기 | Host에 직전 Release Package·Image 보관 → 이전 버전으로 `up -d` (NFR-RECOVERY-002). Schema는 Expand / Contract로 호환 유지 |
| 장애 복구 | Database 손상 시 Backup 복원(RTO 4시간), 복원 후 Account Deletion Record 기준 재삭제 — 운영 설계 |

## 6. 장애 대응 (외부 연동)

| 외부 연동 | Timeout | 재시도 | 차단·격리 |
|---|---|---|---|
| AI Food Recognition Service | 시도당 20초, 전체 30초 | 재시도 가능 오류(시간 초과, 5xx, 429)만 1회, 남은 시간 ≥ 8초일 때, 1초 대기. 음식 없음·입력 오류·한도 초과는 재시도 안 함 (NFR-REL-005) | 단순 Circuit Breaker : 최근 1분 연속 실패 5회 → 30초 동안 호출하지 않고 즉시 `FOOD_RECOGNITION_UNAVAILABLE`(+ Direct Entry 안내, WA-39). Recognition Limit 차감 없음 |
| SNS JWKS 조회 | 5초 | 1회 | Cache된 Key로 검증 지속. 새 Key ID일 때만 조회 |
| SNS 연결 해제 | 5초 | worker Job 재시도 (상한 후 Cleanup Task) | Account Deletion 완료를 막지 않음 (WA-30) |
| 메일 발송 (SMTP) | 연결·전송 10초 | 요청 중 재시도 없음, User 재발송 | 실패 시 `MAIL_SEND_FAILED` |
| Database | 연결 대기 5초, Query 10초 | 없음 (요청 실패 응답) | Health Check 비정상 → 운영 점검 |

외부 장애가 조회·삭제·기존 Login Session 기능에 영향을 주지 않도록, 외부 호출은 해당 기능의 Use Case에서만 일어나고 공통 경로(인증·조회)에는 외부 호출이 없다 (QA-014).
