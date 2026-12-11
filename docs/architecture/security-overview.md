# 밥심로그 Security Architecture 개요 (7단계)

- 작성 : TASK-00000007 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/architecture.md` 12절
- 상위 정책 : `docs/security/` (SEC-*). 상세 통제(CTRL), 위협별 진입점 통제, 보안 다이어그램은 보안 Architecture 설계(TASK-00000009, `docs/architecture/security/`)에서 작성한다.
- 다이어그램 : [diagrams/07-security-boundary.mmd](diagrams/07-security-boundary.mmd)
- Zone 이름은 [network-security.md](../security/network-security.md) 3절을 그대로 쓴다.

## 1. 신뢰 경계와 Zone

| Zone | 구성 요소 (02 Containers 이름) | 외부 진입 | 근거 |
|---|---|---|---|
| Z-PUB | `mobile`(S1 App, User 기기), Browser | - | TB-01, TB-05 |
| Z-EDGE | `edge` (Caddy) | Z-PUB의 HTTPS(Pub) / 내부망 HTTP 또는 HTTPS(Test·Stage, EXC-SEC-001) — **Host가 게시하는 유일한 서비스 Port** | SEC-NET-002, 008, 009 |
| Z-APP | `api`, `worker` | Z-EDGE → `api`만 (`worker`는 Listen Port 없음) | SEC-NET-001 |
| Z-DATA | `db` (Postgres), `meal-photos` Volume | Z-APP에서만 (`db`는 외부 Network 없는 Internal Network) | SEC-NET-003 |
| Z-EXT | AI Food Recognition Service, SNS Identity Provider, Email 시스템 | Z-APP → 외부 Outbound HTTPS/SMTP-TLS만 | TB-04, SEC-NET-007 |
| Z-MGMT | 개발 PC (Operator) | SSH / scp — Pub은 허용 출처만 | TB-06, SEC-NET-004 |
| Z-BACKUP | Backup 저장소 (위치 TBD) | Host → 쓰기 | TB-07 |

Container Network 구성 (ADR-014) :

| Network | 연결 Container | 성격 |
|---|---|---|
| `front` | `edge`, `api`, `worker` | Bridge. Outbound 가능 (외부 AI·SNS·메일). `edge`만 Host Port 게시 |
| `back` | `api`, `worker`, `db` | `internal: true` — 외부 통신 불가. `edge`는 연결하지 않음 (Z-EDGE → Z-DATA 직접 경로 없음) |

Host Network 모드, Privileged, Docker Socket Mount는 쓰지 않는다 (SEC-OPS-006).

## 2. 인증 방식

| 대상 | 방식 | ADR |
|---|---|---|
| User (SNS) | S1 App이 각 SNS SDK로 ID Token(nonce 포함)을 받아 Server에 전달 → Server가 JWKS 서명·`iss`·`aud`·`exp`·`nonce` 검증 후 Login Method(외부 식별자)로 Account 식별 | ADR-006 |
| User (Email) | Email(정규화) + 비밀번호(Argon2id Hash 비교). Email 소유는 1회용 Email Link로 확인 | ADR-006 |
| Login Session | 기기별, 불투명 256bit 사용 Credential(1시간) + 갱신 Credential(30일, Rotation·재사용 감지). Server는 Keyed Hash 저장, 매 요청 조회 → 즉시 무효화 가능 | ADR-005 |
| Web 안내 페이지 | Email Link 1회용 값(Hash 저장) + Form CSRF Token(Double Submit 대신 Server 저장 1회용 값) | SEC-AUTHN-011, SEC-APP-004 |
| Server 내부 (api·worker → db) | Database 계정·비밀번호 (Application / Migration 계정 분리) | SEC-AUTHN-018 |
| Server → 외부 | 제공자별 API Key·Credential (Server에만, SI-03 ~ 07) | SEC-AUTHN-019 |
| Operator | Host SSH (개인 Credential), API 권한 없음 | SEC-AUTHN-017, SEC-AUTHZ-007 |

## 3. Secret 저장·주입

| 단계 | 방식 |
|---|---|
| 원본 | 개발 PC의 `src/env.test.local`, `src/env.pub.local` (Stage 확정 시 `env.stage.local`), git 제외. 환경마다 다른 값 (SEC-SECRET-002, 003) |
| 전달 | 배포 Script가 SSH로 Host `{DEPLOY_DIR}`의 서비스별 Secret 파일로 기록, 권한 600 (Operator 계정만) |
| 주입 | Compose `env_file`로 **필요한 Container에만** : `api`·`worker` ← Application Secret(SI-01, 03 ~ 09), `db` ← Database 초기 계정 Secret, `edge` ← 없음(인증서는 Caddy가 자체 발급·보관). Secret File Mount 전환 여부는 TASK-00000009 |
| 금지 | Release Package·Image·Compose 파일·S1 App에 Secret 없음 (SEC-SECRET-001, 004). Log·Health 출력에 환경 변수 미포함 |
| 교체 | 값 변경 → 재기동 (SI-03 무중단 교체는 도입하지 않음 : 재기동 중단 수 초, QA-015 범위 안). SI-08 교체 시 모든 Login Session 무효 (재로그인) |

## 4. 외부 노출 지점

| 지점 | 노출 | 통제 개요 |
|---|---|---|
| `edge` HTTPS (Pub : 443, HTTP 80은 HTTPS 전환·ACME 인증용) | 인터넷 | TLS 1.2+ (Caddy 기본 1.2/1.3), 공인 인증서 자동 갱신, HSTS, 요청 크기 상한, 보안 Header, 공개 경로만 전달(`/api/v1/*`, `/health`, Web 안내 페이지 경로, App Link 연결 파일 `/.well-known/*`), Server 버전 Header 제거 |
| `edge` (Test·Stage) | 내부망 | EXC-SEC-001 조건에서 HTTP 허용(`EDGE_TLS_MODE=off`), 조건이 깨지면 `internal` 또는 `acme` |
| SSH | Pub : 허용 출처만 / Test·Stage : 내부망 | Docker 관리 Interface 원격 비공개 (SEC-NET-004) |
| `db`, `api` 직접 Port | **게시하지 않음** | Container Network 내부 전용 |

## 5. 주요 보안 정책과 담당 구성 요소 (개략)

| SEC 정책 | 담당 구성 요소 (계층) | 관련 ADR |
|---|---|---|
| SEC-AUTHN-001, SEC-AUTHZ-001 (Default Deny) | backend IA 인증 의존성 + 인증 전 허용 Router 목록 | ADR-005 |
| SEC-AUTHN-003, 004 (SNS 검증) | backend identity IA `SnsTokenVerifierGateway` (Provider별) | ADR-006 |
| SEC-AUTHN-006 ~ 009, 012 (비밀번호·실패·메일 제한) | identity ABR 규칙 + Database 카운터, FD Argon2id | ADR-006 |
| SEC-SESS-001 ~ 008 | identity ABR Session Use Case, FD Session Gateway, mobile FD secure storage·Interceptor | ADR-005 |
| SEC-AUTHZ-002 ~ 004 (소유 확인, 존재 비노출, Meal Photo) | 모든 Repository Port가 Account ID 필수, Meal Photo는 api Stream 제공 | ADR-007 |
| SEC-AUTHZ-008 (비용 한도) | quota Module 예약·확정 | ADR-009 |
| SEC-NET-001 ~ 009 | Compose Network·Port 구성, `edge` | ADR-011, ADR-014 |
| SEC-APP-001 ~ 007 | IA DTO(`extra=forbid`), SQLAlchemy Parameter Binding, Jinja2 자동 Escape, Problem Details Mapper | ADR-002, ADR-016 |
| SEC-APP-008 (AI 응답 불신) | meal IA AI Adapter : 고정 지시와 User 데이터 분리, 구조화 출력 Schema 검증, 값 범위 검증 후 Recognition Result 변환 (ACL) | ADR-010 |
| SEC-FILE-001 ~ 004 | meal FD 이미지 처리(Pillow 재인코딩), 파일 Volume, worker 정리 | ADR-007, ADR-008 |
| SEC-SECRET-001 ~ 011 | env 파일 체계, 배포 Script, Compose `env_file` | ADR-014 |
| SEC-DATA-004, 005 | `platform` Logger Masking, AI Adapter 전송 최소화 | ADR-010, ADR-017 |
| SEC-DATA-003 ② (Disk 암호화) | Pub Host 환경 확인 후 배포 설계(TASK-00000011)에서 결정, 불가 시 위험 수용 (RISK-SEC-007) | - |
| SEC-AUDIT-001 ~ 006 | `platform.audit` Table, `AuditRecorder` Port | ADR-017 |
| SEC-API-006 (App 버전) | FD Middleware + `MIN_SUPPORTED_APP_VERSION` | ADR-015 |
| SEC-API-009 (App 무결성 확인) | **초기 미도입** (Could). Recognition Limit·Rate Limit을 1차 통제로 하고, AI 비용 남용 징후(Daily AI Call Cap 도달 반복) 시 Play Integrity / App Attest를 새 ADR로 도입 (OQ-SEC-008 Closed) | - |
| SEC-DEVICE-004 (사진 권한) | image_picker의 OS 사진 선택기(Android Photo Picker, iOS PHPicker) 사용, 전체 사진 권한 미요청, 위치 권한 미요청 | ADR-004 |
| SEC-OPS-004 ~ 006 | Release Package SHA-256, Image 취약점 점검(build-package), 비 Root Container·`cap_drop`·읽기 전용 파일 System | ADR-014 |
