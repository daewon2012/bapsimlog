# 3단계 : Zone 설계

- 작성 : TASK-00000009 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/architecture-security.md` 8절
- 참조 (재정의하지 않음) : Zone 정책·노출 정책·Network Exposure Matrix·TLS 정책은 [network-security.md](../../security/network-security.md) (SEC-NET-001 ~ 010), Zone 개요는 [security-overview.md](../security-overview.md) 1절, Container·Network 구성은 [deployment-architecture.md](../deployment-architecture.md) 3절 (ADR-011, ADR-014)
- 다이어그램 : [diagrams/02-security-zones.mmd](diagrams/02-security-zones.mmd)
- Zone 구성 변경 : **없음.** `docs/architecture/diagrams/07-security-boundary.mmd`의 Zone 이름·구성 요소 배치를 그대로 쓰고 경계 통제·Port·CTRL만 더한다.
- Host는 역할 이름(Test Host, Stage Host, Pub Host)으로만 쓴다. 주소·계정은 쓰지 않는다. Port 번호는 env 설정값으로 바꿀 수 있으며 아래 값은 기본값이다.

## 1. Zone 배치

| Zone | 실제 배치 | 실행 단위 / 저장소 | Docker Network | Host Port 게시 |
|---|---|---|---|---|
| Z-PUB | User 기기, 인터넷 | `mobile`, Browser | - | - |
| Z-EDGE | 환경별 Host 1대 | `edge` (Caddy 2.11.9) | `front` | **유일한 게시 서비스** : Pub 443·80, Test·Stage `EDGE_HTTP_PORT`(기본 80, 내부망) |
| Z-APP | 같은 Host | `api` (Listen 8000), `worker` (Listen 없음), `migrate` (1회 실행) | `front` + `back` | 없음 |
| Z-DATA | 같은 Host | `db` (Listen 5432), `meal-photos` Volume, `pgdata` Volume | `back` (`internal: true`) | 없음 |
| Z-EXT | 외부 | AI Food Recognition Service, SNS Identity Provider, Email 시스템, ACME 인증 기관 | - | - |
| Z-MGMT | 개발 PC | Operator 배포·운영 Script | - | Host SSH로만 접속 |
| Z-BACKUP | Host 밖 (위치 TBD, WA-56) | 암호화 Backup | - | Host → 쓰기만 |

- `edge-data` Volume(TLS 인증서·Key)은 `edge`만 Mount한다. `meal-photos`는 `api`·`worker`만 Mount한다 (`edge`는 Mount하지 않으므로 사진 파일을 직접 제공할 수 없다, CTRL-AUTHZ-005).
- `front` Network는 고정 Subnet(설정값 `FRONT_SUBNET`, Compose `ipam`)을 써서 `api`가 출처 Header를 신뢰할 대상(= `edge`)을 정확히 지정한다 (CTRL-NET-009).

## 2. 경계별 통제

| 경계 | 위치 | 수행 통제 | CTRL |
|---|---|---|---|
| Z-PUB → Z-EDGE (TB-01, TB-05) | `edge` | TLS 1.2 / 1.3 종료(Pub), HSTS(Pub), HTTP는 `/web/*`·`/.well-known/*`만 HTTPS 전환·`/api/*`는 거부, 공개 경로 허용 목록, 요청 크기 상한(업로드 6MB, 기타 64KB), 요청 Header·Body 시간 상한, `Server` Header 제거, `X-Request-Id`·출처 IP 설정, 공통 보안 Header, Access Log에서 Query·Authorization 제외 | CTRL-NET-005, 007, 008, 009, CTRL-APP-019, CTRL-LOG-004 |
| Z-EDGE → Z-APP (TB-02) | `api` (FD Middleware → IA) | 출처 정보는 `FRONT_SUBNET`의 `edge`가 보낸 값만 신뢰, App 버전 확인, 출처 단위 Rate Limit, 인증 의존성(Default Deny), 입력 형식 검증 | CTRL-NET-009, CTRL-APP-017, 008, CTRL-AUTH-001, CTRL-APP-001 |
| Z-APP → Z-DATA (TB-03) | `back` Network, `db` | `edge` 미연결, `back`은 외부 통신 불가, Database 계정 비밀번호 인증(scram-sha-256), Application 계정 DML만, Repository 소유 조건 | CTRL-NET-002, CTRL-AUTH-022, CTRL-AUTHZ-002 |
| Z-APP → Z-EXT (TB-04) | `api`, `worker` (IA Gateway) | 설정된 대상만 호출, TLS 인증서·Host 이름 검증, Timeout, 서비스별 Credential, 응답 검증 | CTRL-NET-010, CTRL-AUTH-023, CTRL-APP-010 |
| Z-MGMT → Host (TB-06) | Host 방화벽, `sshd` | Pub은 허용 출처만, Key 인증, Root 직접 로그인 금지, 접속 시도 제한, Docker API 원격 비공개 | CTRL-NET-003, 004, CTRL-AUTH-025 |
| Host → Z-BACKUP (TB-07) | 운영 Backup Script | 생성 시 공개 Key 암호화, 저장소 Credential, 전송 암호화 | CTRL-DATA-007, 008 |
| 환경 경계 (TB-10) | env 파일, 배포 Script | 환경별 Secret, `APP_ENV=pub`에서 평문·Fake 금지 | CTRL-SECRET-001, CTRL-NET-006, CTRL-APP-020 |

## 3. Port와 방화벽 규칙

Host 방화벽 제품·규칙 작성은 배포 설계(TASK-00000011)에서 한다. 아래는 허용 규칙의 기준이다 (Default Deny, SEC-NET-009).

| 규칙 ID | From (Zone / 구성 요소) | To (Zone / 구성 요소) | Protocol | Port | 허용 | 근거 정책 |
|---|---|---|---|---|---|---|
| FW-001 | Z-PUB (인터넷) | Pub Host `edge` | HTTPS (TCP) | 443 | 허용 | SEC-NET-002, 005 |
| FW-002 | Z-PUB (인터넷) | Pub Host `edge` | HTTP (TCP) — HTTPS 전환·ACME HTTP-01 전용 | 80 | 허용 | SEC-NET-002, SEC-SECRET-009 |
| FW-003 | 내부망 | Test·Stage Host `edge` | HTTP 또는 HTTPS (EXC-SEC-001) | `EDGE_HTTP_PORT` (기본 80) | 허용 (내부망 출처만) | SEC-NET-006 |
| FW-004 | Z-MGMT (허용 출처 목록) | Pub Host `sshd` | SSH | `HOST_SSH_PORT` (env.pub) | 허용 (허용 출처만, 방식 OQ-SECARCH-001) | SEC-NET-004, SEC-AUTHN-017 |
| FW-005 | 내부망 (Z-MGMT) | Test·Stage Host `sshd` | SSH | `HOST_SSH_PORT` (env.test / env.stage) | 허용 (내부망만) | SEC-NET-004 ③ |
| FW-006 | `edge` (`front`) | `api` (`front`) | HTTP | 8000 | 허용 (Container Network 내부) | SEC-NET-001 |
| FW-007 | `api`, `worker`, `migrate` (`back`) | `db` (`back`) | PostgreSQL | 5432 | 허용 (Container Network 내부) | SEC-NET-001, 003 |
| FW-008 | `api`, `worker` (`front`) | Z-EXT (AI, SNS, Email) | HTTPS 443 / SMTP Submission(STARTTLS 587 또는 TLS 465) | 설정값 | 허용 (Outbound) | SEC-NET-007, SEC-AUTHN-019 |
| FW-009 | `edge` (`front`) | ACME 인증 기관 | HTTPS | 443 | 허용 (Outbound, Pub) | SEC-SECRET-009 |
| FW-010 | Host OS | OS·Docker 갱신 출처, 시각 동기화(NTP) | HTTPS / NTP | 443 / 123 | 허용 (Outbound) | SEC-OPS-005 |
| FW-011 | Host 운영 Script | Z-BACKUP | 저장소 방식 (TLS 또는 SSH) | 설정값 | 허용 (Outbound, 위치 확정 후) | SEC-BACKUP-002 |
| FW-012 | `edge` | `db` | - | - | **거부** (`edge`는 `back`에 없음) | SEC-NET-001 ③ |
| FW-013 | `db` | 외부 전체 | - | - | **거부** (`back` internal) | SEC-NET-007 |
| FW-014 | 모든 출처 | Host `api` 8000, `db` 5432, Docker API | - | - | **거부** (Host 게시 없음, Docker API 원격 비활성) | SEC-NET-003, 004 ⑤ |
| FW-999 | 모든 출처 | 모든 대상 | - | - | **거부** | Default Deny (SEC-NET-001, 009) |

- Docker가 게시한 Port는 Host 방화벽 규칙을 우회할 수 있으므로, Compose에서 `edge` 외 서비스에 `ports`를 두지 않는 것이 1차 통제다 (CTRL-NET-001). 배포 설계는 방화벽 규칙과 함께 "게시 Port 점검"을 배포 후 확인 항목으로 둔다.
- Outbound 허용 목록(Domain 단위)은 Should (SEC-NET-007)이다. 1차는 Application이 설정된 대상만 호출하는 것(CTRL-NET-010)으로 하고, Host 수준 Egress 제한 도입은 배포 설계에서 판단한다.

## 4. Edge 설정 기준 (Caddyfile 입력)

| 항목 | 값 | CTRL |
|---|---|---|
| TLS | Pub `EDGE_TLS_MODE=acme`, 프로토콜 `tls1.2` ~ `tls1.3`, Caddy 기본 Cipher Suite(약한 Cipher 없음) | CTRL-NET-005 |
| HSTS | Pub : `Strict-Transport-Security: max-age=31536000` (includeSubDomains는 Domain 확정 후 판단) | CTRL-NET-005 |
| 평문 HTTP | Pub : `/web/*`, `/.well-known/*` → 308 HTTPS, `/api/*`·`/health` → 400 응답 (전환하지 않음, Credential 평문 재전송 방지) | CTRL-NET-005 |
| 전달 경로 허용 목록 | `/api/v1/*`, `/health`, `/web/*`, `/.well-known/assetlinks.json`, `/.well-known/apple-app-site-association` → `api:8000`. 그 밖은 404 (`/docs`, `/redoc`, `/openapi.json` 포함) | CTRL-NET-007 |
| 요청 크기 | `POST /api/v1/meal-recording-drafts`, `PUT /api/v1/meal-recording-drafts/*/meal-photo` 6MB, 그 밖 64KB | CTRL-NET-008 |
| 시간 상한 | Header 읽기 10초, Body 읽기 60초(업로드) / 10초, `api` 응답 대기 45초 (AI 30초 + 여유) | CTRL-NET-008 |
| 출처·요청 ID | `X-Forwarded-For`를 Client 값과 합치지 않고 연결 IP로 **덮어씀**, `X-Request-Id` 없으면 생성 | CTRL-NET-009 |
| 응답 Header | `-Server`, 공통 보안 Header (CTRL-APP-019 표) | CTRL-APP-019 |
| Access Log | JSON, Method·Path(Query 제외)·Status·응답 시간·요청 ID. Authorization·Cookie·Query 미기록 | CTRL-LOG-004 |

## 5. Container 실행 기준 (Compose 입력)

| 항목 | `edge` | `api` / `worker` / `migrate` | `db` |
|---|---|---|---|
| 실행 사용자 | 비 Root (Caddy Image 기본 사용자 + 낮은 Port 바인딩 Capability `NET_BIND_SERVICE`만) | 비 Root 고정 UID (Image에 생성) | Postgres Image 기본 `postgres` 사용자 (초기화 시 Root 단계 예외 — 공식 Image 동작, 근거 기록) |
| `cap_drop` | `ALL` (+ `NET_BIND_SERVICE`) | `ALL` | 기본값 유지 (공식 Image 초기화 요구) — 예외 |
| `read_only` | true + `tmpfs` (`/tmp`) | true + `tmpfs` (`/tmp`), 쓰기는 `meal-photos` Volume만 | false (데이터 디렉터리) |
| `security_opt` | `no-new-privileges:true` | `no-new-privileges:true` | `no-new-privileges:true` |
| 금지 | `privileged`, Docker Socket Mount, `network_mode: host` — 모든 서비스 (SEC-OPS-006, SEC-NET-001 ④) | | |

- 예외(`db`의 `cap_drop`·`read_only`)는 공식 Postgres Image 초기화 동작 때문이며, `db`는 `back`(internal)에만 있고 Port를 게시하지 않아 영향이 제한된다. 배포 설계에서 적용 가능 범위를 다시 확인한다 (CTRL-NET-011).
