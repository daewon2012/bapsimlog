# 밥심로그 공통 기반 기능 (Common Foundation, 6단계)

- 작성 : TASK-00000007 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/architecture.md` 11절, `.ai/templates/templates/app/docs/dev.md` 7절
- 이 문서의 기반 기능은 **공통 기능 TASK(Major 10 ~ 19)** 에서 Domain TASK보다 먼저 구현한다 (TASK-00000015가 TASK 생성). 기능 설계·개발 TASK는 여기 정의된 것을 쓰고 계층별로 새로 만들지 않는다.
- 위치 표기 : backend `src/backend/bapsimlog/...`, mobile `src/mobile/lib/...` ([repository-architecture.md](repository-architecture.md)).

## 0. 요약

| # | 기반 기능 | backend 추상화 (계층) | backend 구현 (계층) | mobile 추상화 / 구현 | 공통 기능 TASK 후보 |
|---|---|---|---|---|---|
| CF-01 | Configuration | `Settings` 읽기 전용 값 객체를 Use Case 생성 시 주입 (ABR은 필요한 값만 인자로 받음) | pydantic-settings Loader (FD `infrastructure/config`) | Build 시 `--dart-define` 값 (FD) | 10-01 |
| CF-02 | Logging | ABR `AppLogger` Port (이벤트 이름 + 허용 필드만) | structlog JSON + Masking Processor (FD) | ABR `AppLogger` / Debug 빌드 Console만 (FD) | 10-02 |
| CF-03 | Error Handling | EBR `DomainError`, ABR `ApplicationError`(코드 체계) | IA Error Mapper → Problem Details, FD 전역 Exception Handler | IA API 오류 코드 → `ApplicationError`, FD 공통 오류 표시 | 10-03 |
| CF-04 | 인증 / 인가 기반 | ABR `RequesterContext`(Account ID, Session ID), `SessionAuthenticator` Port | IA 인증 의존성(Bearer 추출), FD Session Gateway(Keyed Hash 조회) | ABR `SessionStorePort`, FD secure storage + Dio Interceptor(갱신 단일화) | 10-04 |
| CF-05 | Validation | EBR 불변 조건(값 범위), IA 입력 형식 검증(Pydantic DTO) | FastAPI 422 → 공통 오류 형식 변환 | IA 입력 사전 검증(EBR 규칙 재사용) | 10-03 |
| CF-06 | Transaction | ABR `UnitOfWork` Port | FD SQLAlchemy AsyncSession UoW | - (Server 소관) | 10-05 |
| CF-07 | Clock / ID | ABR `Clock`, `IdGenerator` Port | FD `SystemClock`(UTC), `Uuid7Generator` | ABR `Clock` / FD | 10-05 |
| CF-08 | Observability | ABR `ExternalCallRecorder` Port (외부 호출 결과 기록) | FD Correlation ID Middleware, 요청 Log, 외부 호출 Log, Health Check | FD 요청마다 `X-Request-Id` 생성 | 10-06 |
| CF-09 | Audit | ABR `AuditRecorder` Port | IA Audit Gateway → `platform.audit` Table (FD) | - | 10-07 |
| CF-10 | 국제화 | - (Server 메시지는 코드로 반환) | Web 안내 페이지 Template 문자열 리소스 (FD) | ARB 리소스 + gen-l10n (FD), 오류 코드 → 문구 매핑 (IA) | 10-08 |
| CF-11 | Background Job / Domain Event | ABR `EventPublisher`, `JobQueue` Port | FD Event Dispatcher, Job Table Gateway, worker Scheduler | - | 10-09 |
| CF-12 | Rate Limit·App 버전 확인 | ABR `RateLimitPort`(Account·Email 단위 제한), 설정 `MIN_SUPPORTED_APP_VERSION` | FD Middleware(출처 단위 제한, 버전 확인), IA Gateway(Database 기반 카운터) | FD 426 응답 → 업데이트 안내 화면 | 10-10 |

---

## 1. Configuration (CF-01)

| 항목 | 정의 |
|---|---|
| 원천 | `src/env.*` 파일 (AGENTS.md "실행에 필요한 정보"). env.sandbox(Agent 회귀 테스트), env.test / env.stage / env.pub(배포), env.test.local / env.pub.local(Secret만, git 제외) |
| 전달 | 배포 Script가 선택한 env 파일의 [Application] 영역을 Host `.env`(일반 설정)로, local 파일의 Secret을 **서비스별 Secret env 파일**(`api`·`worker`용, `db`용 분리)로 만들어 Compose `env_file`로 주입한다 (SEC-SECRET-002 ③). Secret File Mount 방식 채택 여부는 TASK-00000009 |
| 로딩 | backend 기동 시 pydantic-settings가 환경 변수를 읽어 형 변환·필수 값 검증. 하나라도 없거나 형식이 틀리면 **기동 실패**(Fail Fast)하고, 오류 메시지에 값은 출력하지 않는다 |
| 사용 | Composition Root가 필요한 값만 Use Case·Gateway 생성자에 넘긴다. ABR·EBR은 환경 변수를 직접 읽지 않는다 |
| 운영 중 변경 | Recognition Limit, Daily AI Call Cap, `MIN_SUPPORTED_APP_VERSION`, AI 모델 ID는 env 값 변경 + 재기동으로 반영 (NFR-OPER-002, SEC-OPS-007 변경 기록) |
| mobile | API 기본 주소, 환경 이름, SNS Client ID(공개 값)만 `--dart-define`으로 Build 시 주입. Secret은 넣지 않는다 (SEC-SECRET-004) |

backend [Application] Key 후보 (env.example에 Key와 설명 추가는 공통 기능 TASK에서 수행) :

| Key | 설명 | Secret |
|---|---|---|
| `APP_ENV` | sandbox / test / stage / pub | No |
| `PUBLIC_BASE_URL` | Email Link·Web 안내 페이지에 쓰는 외부 주소 (WA-56) | No |
| `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER`, `DB_MIGRATION_USER` | Database 접속 (Host는 Compose 서비스 이름) | No |
| `DB_PASSWORD`, `DB_MIGRATION_PASSWORD` | SI-01, SI-02 | **Yes** (local) |
| `MEAL_PHOTO_DIR` | Meal Photo Volume 경로 | No |
| `AI_PROVIDER`, `AI_MODEL`, `AI_TIMEOUT_SECONDS`, `AI_DEADLINE_SECONDS` | AI Adapter 선택·모델·시간 한도 | No |
| `AI_API_KEY` | SI-03 | **Yes** |
| `RECOGNITION_DAILY_LIMIT`, `AI_DAILY_CALL_CAP` | 30 / 0(비활성) (WA-14, WA-38) | No |
| `SMTP_HOST`, `SMTP_PORT`, `SMTP_USER`, `MAIL_FROM` | 메일 발송 | No |
| `SMTP_PASSWORD` | SI-04 | **Yes** |
| `SNS_GOOGLE_CLIENT_IDS`, `SNS_APPLE_SERVICE_ID`, `SNS_KAKAO_APP_KEY_PUBLIC` | ID Token Audience 검증 값 | No |
| `SNS_APPLE_PRIVATE_KEY_PATH`, `SNS_KAKAO_ADMIN_KEY` | SI-05 ~ 07 (필요 시) | **Yes** |
| `SESSION_HASH_KEY`, `LINK_HASH_KEY` | SI-08, SI-09 | **Yes** |
| `MIN_SUPPORTED_APP_VERSION` | 최소 지원 App 버전 | No |
| `LOG_LEVEL` | INFO 기본 | No |
| `EDGE_SITE_ADDRESS`, `EDGE_TLS_MODE` | Caddy 사이트 주소, `acme`(Pub) / `off`(Test·Stage 내부망 예외 EXC-SEC-001) / `internal` | No |

## 2. Logging (CF-02)

| 항목 | 정의 |
|---|---|
| 형식 | 한 줄 JSON (stdout). 공통 필드 : `ts`(UTC ISO-8601), `level`, `event`(snake_case 이벤트 이름), `service`(api / worker), `version`(Release), `request_id`, `account_ref`(내부 Account ID만, 필요한 경우) |
| Level | ERROR : 처리 실패(5xx, Job 상한 도달) / WARNING : 외부 호출 실패·재시도, 한도 도달, 보안 거부 / INFO : 요청 1건 요약, 외부 호출 결과, 배경 작업 결과 / DEBUG : sandbox에서만 |
| 금지 항목 | Meal Photo 내용, Food Item 이름·양, Manual Entry 텍스트, Email 원문, 비밀번호, Credential·Link 값, Authorization Header, AI 응답 원문, Secret (NFR-PRIV-002, SEC-DATA-004, SEC-SECRET-008) |
| Masking | structlog Processor가 금지 Key 목록(예 : `password`, `token`, `authorization`, `email`, `api_key`)을 `***`로 바꾸고, Email이 필요한 진단은 Keyed Hash 값만 쓴다. ABR `AppLogger` Port는 허용된 필드만 받는 Method로 설계해 실수로 개인 데이터를 넘기지 않게 한다 |
| 보관 | Docker `json-file` 회전 (예 : 50MB × 10개). 보관 기간·수집은 운영 설계 (NFR-OBS-005) |
| Edge Log | Caddy Access Log는 Method, Path(Query 제외), Status, 응답 시간, 요청 ID만. Authorization Header·Query String 미기록 |

## 3. Error Handling (CF-03)

### 3.1 오류 분류

| 분류 | 정의 위치 | 예 | HTTP |
|---|---|---|---|
| Domain Error | EBR | `INVALID_FOOD_QUANTITY`, `MEAL_RECORD_REQUIRES_FOOD_ITEM`, `INVALID_MEAL_DATETIME` | 422 |
| Application Error — 입력 형식 | IA (DTO 검증) | `VALIDATION_FAILED` (+ `fieldErrors`) | 400 / 422 |
| Application Error — 인증 | ABR | `AUTHENTICATION_REQUIRED`, `SESSION_EXPIRED`, `REAUTHENTICATION_REQUIRED` | 401 |
| Application Error — 권한·대상 없음 | ABR | `RESOURCE_NOT_FOUND` (다른 Account 대상도 같은 코드, SEC-AUTHZ-003) | 404 |
| Application Error — 충돌·중복 | ABR | `MEAL_RECORD_VERSION_CONFLICT`, `DRAFT_EXPIRED`, `DRAFT_ALREADY_SAVED` | 409 |
| Application Error — 한도 | ABR | `RECOGNITION_LIMIT_REACHED`, `RATE_LIMITED`, `MAIL_SEND_LIMITED` | 429 |
| Application Error — 외부 장애 | ABR (IA Gateway가 외부 오류를 변환) | `FOOD_RECOGNITION_UNAVAILABLE`, `FOOD_NOT_RECOGNIZED`, `SNS_PROVIDER_UNAVAILABLE`, `MAIL_SEND_FAILED` | 503 / 422 |
| Application Error — 호환 | FD Middleware | `APP_UPDATE_REQUIRED` | 426 |
| System Error | FD 전역 Handler | `INTERNAL_ERROR` (내부 정보 없음) | 500 |

- 오류 코드 이름은 기능 설계(`docs/features/`)의 Failure 항목과 같게 쓴다. 위 목록은 공통 코드와 예시이며 기능별 코드는 TASK-00000008에서 확정한다.
- 모든 오류 응답은 `errorId`(UUIDv7)를 가지며 같은 값이 ERROR / WARNING Log에 남는다 (NFR-OBS-002, QA-018).

### 3.2 공통 오류 응답 형식

RFC 9457 Problem Details (`Content-Type: application/problem+json`) + 확장 필드 :

| 필드 | 필수 | 설명 |
|---|---|---|
| `type` | Y | `about:blank` 고정 (문서 URL 미사용) |
| `title` | Y | 일반 문구 (한국어). 내부 정보 금지 |
| `status` | Y | HTTP Status |
| `code` | Y | 오류 코드 (App 분기 기준) |
| `errorId` | Y | Log 연결용 식별자 |
| `fieldErrors` | N | `[{field, code}]` — 값 자체는 반환하지 않음 |
| `retryAfterSeconds` | N | 429·503에서 재시도 가능 시간 |
| `details` | N | 코드별 허용된 추가 정보 (예 : `RECOGNITION_LIMIT_REACHED`의 `limit`, `resetsAt`, `directEntryAvailable`) |

Web 안내 페이지는 같은 분류를 쓰되 HTML 오류 화면으로 보여 준다.

## 4. 인증 / 인가 기반 (CF-04)

| 항목 | 정의 |
|---|---|
| 인증 방식 | 자체 인증 (SNS OIDC ID Token 검증 + Email·비밀번호). 외부 Identity Platform 미사용 (ADR-006) |
| Credential | 사용 Credential(1시간)·갱신 Credential(30일, 1회용 Rotation) 모두 256bit 불투명 값. Server는 Keyed Hash만 저장 (ADR-005, SEC-SESS-001 ~ 006) |
| 전달 | `Authorization: Bearer <사용 Credential>`. URL·Cookie 미사용 (SEC-SESS-008) |
| 요청자 정보 | IA 인증 의존성이 Bearer 값을 꺼내 ABR `SessionAuthenticator`에 넘기고, 결과로 `RequesterContext(account_id, session_id, account_status)`를 받아 Use Case 입력에 넣는다. Use Case는 `RequesterContext.account_id`로만 데이터 범위를 정한다 (SEC-AUTHZ-002) |
| 상태 확인 | 매 요청 Session 조회 시 Account 상태(`ACTIVE`)와 Session 상태를 함께 확인 → 삭제·Logout 즉시 반영 (QA-004) |
| 인증 전 허용 요청 | Router 단위 **허용 목록**으로 관리 (SEC-AUTHN-001 닫힌 목록). 목록 밖 Router는 기본 인증 필요 (Default Deny, SEC-AUTHZ-001) |
| 재인증 | Account Deletion 전 재인증 결과를 5분 유효 1회용 값으로 발급 (SEC-AUTHN-014) |
| Operator | API 권한 없음. Host SSH + Script로만 운영 (SEC-AUTHN-002, SEC-AUTHZ-007) |
| mobile | `SessionStorePort`(flutter_secure_storage 구현). Dio Interceptor가 401 `SESSION_EXPIRED` 수신 시 **갱신 요청을 하나로 묶어** 1회 수행하고 원요청을 1회 재전송, 실패 시 기기 정보 삭제 후 로그인 화면 (SEC-SESS-003 ④⑤, SEC-DEVICE-002) |

## 5. Validation (CF-05)

| 위치 | 역할 |
|---|---|
| FD (Edge) | 요청 크기 상한 : Meal Photo 업로드 6MB(5MB + 여유), 그 밖의 API 64KB (SEC-API-003, SEC-NET-008) |
| IA | 형식 검증 : 필수 여부, 타입, 길이, 열거값, 날짜 형식, IANA 시간대 이름, 업로드 Content-Type·크기. Pydantic DTO에 `extra="forbid"` → 정의되지 않은 필드(예 : Calorie 합계) 거부 (SEC-APP-005 Mass Assignment) |
| EBR | 업무 규칙 : 값 범위(WA-31, WA-36, WA-48), 합계 계산, 상태 전이. Server 계산 값(합계, Meal Date)은 Client 값을 받지 않는다 (NFR-INTEG-004) |
| FD (이미지) | 파일 서명 + 실제 Decode 성공, 해상도 상한, 재인코딩 (SEC-FILE-001, 002) |
| mobile | 같은 범위 규칙을 EBR에 두어 입력 화면에서 미리 알려 준다 (최종 판정은 Server) |

## 6. Transaction (CF-06)

- ABR `UnitOfWork` Port : `async with uow:` 블록 안의 Repository 변경을 한 번에 Commit, 예외 시 Rollback. Repository는 UoW에서 얻는다.
- Command Use Case 1개 = UoW 1개. 여러 Aggregate를 한 UoW에 넣는 것은 [data-architecture.md](data-architecture.md) 4.1절 예외 목록만 허용한다.
- 외부 호출(AI, SNS, SMTP)은 UoW 밖에서 한다 (긴 Transaction 금지, ADR-009).
- Domain Event는 UoW Commit 직전에 Dispatcher로 넘겨, 동기 Handler는 같은 Transaction에서 실행하고 비동기 Handler는 Background Job으로 기록한다 (CF-11).
- 격리 수준 : READ COMMITTED (Postgres 기본) + 조건부 UPDATE·Unique 제약·행 잠금으로 불변 조건을 지킨다.

## 7. Clock / ID (CF-07)

- EBR은 현재 시각·식별자를 Method 인자로 받는다 (dev.md 6.4절).
- ABR `Clock.now() -> datetime(UTC)`, `IdGenerator.new_id() -> UUID(v7)`. FD는 `SystemClock`, `Uuid7Generator`. Test는 `src/tests/fakes/`의 `FixedClock`, `SequenceIdGenerator`.
- 현지 날짜 계산(User Time Zone)은 EBR Value Object가 `zoneinfo`(표준 Library)로 한다.

## 8. Observability (CF-08)

| 항목 | 정의 |
|---|---|
| Correlation ID | Edge가 `X-Request-Id`를 만들거나(없을 때) 전달 → api Middleware가 structlog Context에 넣음 → 응답 Header로 반환. Background Job은 Job ID를 Correlation ID로 사용 |
| 요청 Log | 요청 1건당 1줄 : Route 이름, Status, 처리 시간(ms), 오류 코드, Account 내부 ID |
| 외부 호출 기록 | `ExternalCallRecorder` : 대상(ai / sns_google / sns_apple / sns_kakao / mail), 작업 종류, 결과(success / food_not_found / error / timeout / rejected), 응답 시간, 외부 오류 코드, 재시도 번호. AI는 모델 ID와 Token 사용량(비용 확인, NFR-OPER-003)도 기록 (NFR-OBS-003) |
| Health Check | `GET /health` (공개, Edge 통과) : `{"status":"ok"}`만. 상세 Health(버전, Database 연결, Meal Photo Volume 사용률, worker 마지막 실행 시각, `EXHAUSTED` Cleanup 수)는 Container 내부 명령(`python -m bapsimlog.main.health --detail`)으로만 조회 (SEC-API-007, NFR-OBS-001, 004) |
| Metric | 별도 Metric 저장소 없이 Log에서 산출 (요청 처리 시간 P95, AI 응답 시간 분포, 오류율). 상세는 [observability-architecture.md](observability-architecture.md) |

## 9. Audit (CF-09)

- 대상 : 로그인 성공·실패, Login Session 무효화(사유 포함), 갱신 Credential 재사용 감지, Account 생성·Account Deletion 확정·완료, 다른 Account 접근 거부, 비밀번호 재설정, Cleanup Task 상한 도달 (SEC-AUDIT-001). Operator 운영 작업(배포·되돌리기·Database 직접 작업)은 Host의 운영 기록 파일 (SEC-AUDIT-007, 배포·운영 설계).
- 저장 : `platform.audit` Table — Application Log와 별도, 추가만(Application 계정 INSERT·SELECT 권한), 1년 보관 후 worker가 정리 (SEC-AUDIT-003, 004, 006).
- 내용 : 시각, 이벤트 종류, Account 내부 ID, 결과, 출처 정보(신뢰 가능한 Edge 전달 값), 요청 ID. Email 원문·Credential·식사 데이터 금지 (SEC-AUDIT-005).
- 기록 시점 : 보안 이벤트는 해당 UoW와 같은 Transaction에 기록한다. 로그인 실패처럼 Transaction이 없는 경우 독립 기록하며, 기록 실패가 User 요청을 막지 않는다 (Account Deletion 기록은 예외 — 처리와 함께).

## 10. 국제화 (CF-10)

- 1차 언어 한국어, 국내 출시 (WA-12). 표시 문자열은 mobile ARB 리소스(`lib/l10n/app_ko.arb`)로 분리하고 Code에 하드코딩하지 않는다 (NFR-L10N-002).
- Server는 문구가 아닌 **오류 코드**를 반환하고, App이 코드 → 문구를 매핑한다. `title`은 진단용 일반 문구다.
- 단위 kcal·g, 날짜 형식은 `intl`의 ko_KR. Web 안내 페이지 문구는 Server Template 리소스 (한국어).
- 다국어 확장 시 ARB 파일 추가만으로 가능하게 한다.

## 11. Background Job / Domain Event (CF-11)

| 항목 | 정의 |
|---|---|
| Domain Event 발행 | EBR Aggregate가 Event를 쌓고, ABR Use Case가 UoW Commit 시 `EventPublisher`로 넘긴다 |
| 동기 Handler | 같은 Transaction이 필요한 반응 (예 : AccountRegistered → 기본 Daily Calorie Goal 생성). Composition Root에서 등록 |
| 비동기 Handler | `platform.background_job` Table(Outbox)에 같은 Transaction으로 Job 기록 → worker가 `FOR UPDATE SKIP LOCKED`로 가져가 실행 |
| 재시도 | 지수 대기(30초 → 최대 6시간), 기본 10회 상한 후 `EXHAUSTED` + Cleanup Task 기록 + Audit (NFR-REL-006, NFR-OPER-005) |
| 멱등 | 모든 Job Handler는 같은 Job을 다시 실행해도 결과가 같아야 한다 |
| 주기 작업 | worker Scheduler(asyncio Loop)가 실행 : 임시 Meal Photo·만료 Draft 정리(15분), 만료 Recognition 예약 회수(1분), Job 처리(5초 Polling), 만료 Login Session·Email Link 정리(1시간), 미인증 Account 7일 경과 삭제(1시간, WA-47), Audit 1년 경과 정리·고아 파일 점검(하루 1회) |
| 단일 실행 | worker Container는 1개만 실행한다. 여러 개가 되더라도 SKIP LOCKED로 중복 처리하지 않는다 |

## 12. Rate Limit·App 버전 확인 (CF-12)

- Account·Email 단위 제한(로그인 실패 5회 → 15분 잠금, 메일 재발송 60초·1시간 5회·하루 10회, WA-51)은 ABR 규칙 + Database 카운터로 구현한다 (여러 api Worker Process에서 정확해야 하므로).
- 출처(IP) 단위 제한은 FD Middleware(Process Memory Token Bucket)로 1차 방어한다. 출처 정보는 Edge가 설정한 값만 신뢰한다 (SEC-NET-008 ⑧). 값과 최종 구현 위치는 TASK-00000009 (SEC-APP-006).
- App 버전 확인 Middleware : `X-App-Version` < `MIN_SUPPORTED_APP_VERSION` 이면 426 (인증 전 허용 요청 중 "최소 App 버전 확인"은 통과).
