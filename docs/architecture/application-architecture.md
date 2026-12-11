# 밥심로그 Application Architecture (3단계)

- 작성 : TASK-00000007 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/architecture.md` 8절
- 다이어그램 : [02-containers](diagrams/02-containers.mmd), [03-context-map](diagrams/03-context-map.mmd), [04-components-backend](diagrams/04-components-backend.mmd), [04-components-mobile](diagrams/04-components-mobile.mmd)
- 관련 ADR : ADR-001, ADR-008, ADR-009, ADR-013, ADR-015, ADR-016

---

## 1. Application 구성

| Application | 책임 | Platform | 포함 Context | 실행 단위 | 근거 |
|---|---|---|---|---|---|
| **backend** (Server System) | REST API 제공, 인증·Login Session, Food Recognition 중계(AI Adapter), Meal Record·Meal Photo 저장, 집계 계산, Web 안내 페이지·Web 계정 삭제 요청 페이지, 배경 처리(정리·Account Deletion·만료 처리) | Server (Linux Container) | BC-01 Identity & Account, BC-02 User Profile, BC-03 Meal Recording, BC-04 Recognition Quota, BC-05 Intake Analysis | 같은 Image로 두 Process : `api`(HTTP 요청 처리), `worker`(배경 처리) | FD-01 ~ 07, QA-008, QA-009, ADR-001, ADR-013 |
| **mobile** (S1 App) | 촬영·앨범 선택·Meal Photo 변환, Recognition Result 확인·수정 UI, Daily Intake·Monthly Eating Habit 화면, SNS·Email 로그인 UI, Login Session 기기 보관·자동 갱신 | Android 16 (API 36), iOS 15+ | 독립 Context 없음 — backend Context의 Client. 화면 기능 Module은 backend Module과 같은 이름 사용 | Flutter App 1개 (App Variant S1) | FD-09, QA-021, D-02 |

- BC-06 Release Operations는 실행 Application이 아니라 **배포 Script**(`src/deploy/`, TASK-00000011)와 Host의 배포 기록 파일로 구현한다. User 데이터와 무관하고 Actor가 Operator뿐이기 때문이다 ([bounded-contexts.md](../domain/bounded-contexts.md) BC-06).
- Web 안내 페이지·Web 계정 삭제 요청 페이지는 backend의 Inbound Adapter(Server 렌더링 HTML)다. 별도 Web Application을 두지 않는다 (ADR-016, OUT-01).
- S2·S3 App은 같은 backend API를 쓸 수 있도록 API에 App Variant 분기를 두지 않는다 (WA-15, NFR-MAIN-002).

---

## 2. Module 구성

### 2.1 backend Module

Bounded Context 1개 = backend Module 1개. Module 이름은 기능 설계(`docs/features/`)의 `{domain}` 이름으로 그대로 쓴다.

| Module (`{domain}`) | Bounded Context | 주요 Aggregate | 외부 Adapter |
|---|---|---|---|
| `identity` | BC-01 Identity & Account | AG-01 Account, AG-02 Login Session, AG-03 Email Link, AG-04 Account Deletion Record, AG-09 Cleanup Task(SNS 연결 해제) | SNS ID Token 검증·연결 해제, 메일 발송, 비밀번호 Hash |
| `profile` | BC-02 User Profile | AG-05 Daily Calorie Goal | 없음 |
| `meal` | BC-03 Meal Recording | AG-06 Meal Recording Draft, AG-07 Meal Photo, AG-08 Meal Record, AG-09 Cleanup Task(Meal Photo) | AI Food Recognition (ACL), Meal Photo 저장소, 이미지 처리 |
| `quota` | BC-04 Recognition Quota | AG-10 Daily Recognition Usage, AG-11 Daily AI Call Usage | 없음 |
| `intake` | BC-05 Intake Analysis | 없음 (계산 전용) | 조회 전용 Read Model |
| `shared_kernel` | Shared Kernel | Account ID, Nutrition(Calorie·Macro), User Time Zone | - |
| `platform` (공통 기반) | 기술 공통 (Context 아님) | - | Configuration, Logging, Error, Clock, ID, Transaction, Audit, Background Job ([common-foundation.md](common-foundation.md)) |

### 2.2 Module 의존 방향

```mermaid
flowchart TB
    meal[meal] -->|QuotaPort - 허용 확인·사용 반영| quota[quota]
    intake[intake] -->|조회 전용 Read Port| mealr[(meal 데이터)]
    intake -->|조회 전용 Read Port| profr[(profile 데이터)]
    identity[identity] -.->|Domain Event 발행만| bus{{Event Dispatcher}}
    bus -.->|AccountRegistered·AccountDeletionRequested| profile[profile]
    bus -.->|AccountDeletionRequested| meal
    bus -.->|AccountDeletionRequested| quota
    sk[[shared_kernel]]
    meal --> sk
    profile --> sk
    intake --> sk
    quota --> sk
    identity --> sk
```

| 규칙 | 내용 |
|---|---|
| R-MOD-01 | 허용되는 직접 의존은 `meal → quota`(Port 경유), `intake → meal·profile`(조회 전용 Port 경유), 모든 Module → `shared_kernel`, 모든 Module → `platform`의 추상화 뿐이다. |
| R-MOD-02 | `identity`는 다른 Module에 의존하지 않는다. 다른 Module은 `identity`의 Domain Event를 구독하거나 요청자 Context(Account ID)만 받는다 (OHS, bounded-contexts.md 3절). |
| R-MOD-03 | Module 간 순환 의존을 금지한다. 다른 Module의 EBR·Persistence Model을 직접 import하지 않는다. 연결은 Composition Root(FD)에서 한다. |
| R-MOD-04 | Module 간 호출은 같은 Process 안의 함수 호출이다 (Network 호출 없음). |
| R-MOD-05 | 의존 규칙은 import-linter Contract로 자동 검사하고 `test:regression`에 포함한다 (QA-022, dev.md 4.3절). |

### 2.3 mobile 기능 Module

mobile은 backend Module 이름을 화면 기능 단위로 그대로 쓴다 : `identity`(로그인·가입·Logout·Account Deletion), `profile`(목표 설정), `meal`(촬영·인식·기록·상세·수정·삭제), `intake`(홈·월간), 그리고 `platform`(API Client, Session 보관, 오류 표시, 지역화). `quota`는 mobile에서 별도 화면이 없고 `meal` 응답의 남은 횟수·한도 도달 상태로만 표시한다.

---

## 3. 내부 구조 (Clean Architecture)

의존성은 항상 FD → IA → ABR → EBR 방향이다 (dev.md 4절).

### 3.1 backend

| 계층 | 위치하는 것 | 사용 가능한 기술 |
|---|---|---|
| EBR | Aggregate·Entity·Value Object·Domain Service·Domain Event·Domain Error (예 : `MealRecord`, `RecognitionResult`, `Nutrition`, `DailyRecognitionUsage`) | Python 표준 Library만 (dataclass, enum, decimal, datetime, uuid) |
| ABR | Use Case(Command·Query Handler), Input/Output Model, Outbound Port(Repository, `FoodRecognitionPort`, `MealPhotoStoragePort`, `QuotaPort`, `SnsTokenVerifierPort`, `MailSenderPort`, `PasswordHasherPort`), 공통 Port(`Clock`, `IdGenerator`, `UnitOfWork`, `AuditRecorder`, `JobQueue`), Application Error | 표준 Library + `platform`의 추상화 |
| IA | Inbound : FastAPI Router 함수(Controller), Request/Response DTO(Pydantic), Presenter, Error Mapping(Problem Details), Web 안내 페이지 View Model / Outbound : Gateway(SQLAlchemy Repository 구현, AI Adapter·SNS 검증·SMTP·파일 저장소 Gateway), 외부 응답 → 도메인 변환(ACL) | FastAPI(Router·의존성 선언), Pydantic, SQLAlchemy Core/ORM 사용 코드 — 변환·검증 목적 |
| FD | FastAPI App 생성·Middleware(Correlation ID, 출처 Rate Limit, 보안 Header, App 버전 확인), Uvicorn, Database Engine·Session·Table 정의(Persistence Model), Alembic Migration, Anthropic SDK Client, httpx Client, SMTP Client, Pillow 이미지 처리, 파일 System 접근, Jinja2 Template, 설정 Loader, Logger 구성, Worker Scheduler, Composition Root | 모든 Library |

Framework 관례에 따른 대응 : FastAPI Router는 Controller 역할이므로 IA에 둔다. Router 등록·App 조립은 FD(`main/`)에서 한다. ORM Table 정의(Persistence Model)는 FD에 두고 IA Gateway가 사용한다 ([repository-architecture.md](repository-architecture.md) 3절).

### 3.2 mobile

| 계층 | 위치하는 것 | 사용 가능한 기술 |
|---|---|---|
| EBR | 화면에서 쓰는 도메인 값(Nutrition, Meal Date, Meal Time Slot 표시 규칙, 입력 범위 검증 규칙 — Server 검증의 사전 확인용) | Dart 표준만 |
| ABR | Client Use Case(로그인 흐름, 식사 기록 진행 흐름, Session 갱신 정책, 재시도 1회 규칙), Port(`AuthApiPort`, `MealApiPort`, `SessionStorePort`, `PhotoSourcePort`, `ImageConverterPort`, `SnsSignInPort`, `Clock`) | Dart 표준 |
| IA | Inbound : 화면 Controller/Presenter (Riverpod `Notifier`가 ABR 결과를 View State로 변환) / Outbound : API Gateway(DTO ↔ 도메인 변환, 오류 코드 → Application Error), DTO(freezed·json_serializable) | Riverpod(Notifier 기반 Class만), freezed, json_serializable |
| FD | Flutter Widget·Screen, GoRouter, Dio HTTP Client·Interceptor(Credential 첨부, 갱신 단일화, 타임아웃), flutter_secure_storage, camera·image_picker, flutter_image_compress, SNS SDK, app_links, 지역화 리소스(ARB), Composition Root(Provider 구성) | 모든 Package |

IA가 Riverpod `Notifier`를 기반 Class로 쓰는 것은 Flutter 관례에 따른 예외로 기록한다 (ADR-004). Widget은 Notifier의 View State만 읽고 ABR을 직접 호출하지 않는다.

### 3.3 공유 코드

| 대상 | 방식 | 근거 |
|---|---|---|
| backend ↔ mobile 사이 도메인 코드 | 공유하지 않는다 (언어가 다름 : Python / Dart). 공유하는 것은 **API 계약**뿐이다 | ADR-002, ADR-004 |
| API 계약 | backend가 생성한 OpenAPI 문서를 `src/shared/api-contract/openapi.json`에 Commit하고, mobile DTO와 계약 테스트의 기준으로 쓴다 | NFR-MAIN-005, ADR-015 |
| backend Module 사이 | `shared_kernel`(Account ID, Nutrition, User Time Zone)과 `platform` 추상화만 공유 | bounded-contexts.md Shared Kernel |

---

## 4. 통신 방식

| 연동 | 방식 | 동기 / 비동기 | 데이터 형식 | 인증 | 시간 한도·오류·재시도 | 근거 |
|---|---|---|---|---|---|---|
| mobile → backend (일반 API) | REST over HTTPS, `/api/v1` | 동기 | JSON (UTF-8) | `Authorization: Bearer <사용 Credential>` (인증 전 허용 요청 제외) | 연결 10초·응답 15초. 자동 재시도 없음(변경 요청). Credential 만료 시 갱신 1회 후 원요청 1회 재전송 (SEC-SESS-003 ⑤) | QA-002, SEC-API-001 |
| mobile → backend (Meal Photo 업로드) | REST, `multipart/form-data` | 동기 | JPEG 1장 ≤ 5MB + JSON 필드 | Bearer | 응답 30초. 실패 시 User가 재전송 (확정한 사진은 App 실행 중 유지, NFR-REL-007) | NFR-PERF-003, SEC-FILE-001 |
| mobile → backend (Food Recognition·Manual Entry) | REST | 동기 (Server가 AI 응답까지 대기) | JSON | Bearer + `Idempotency-Key` | App 응답 대기 40초. Server 최대 30초 후 실패 응답 | QA-001, ADR-009 |
| mobile → backend (저장·수정·삭제) | REST | 동기 | JSON | Bearer. 저장은 Draft ID로 멱등, 수정·삭제는 `version` 필드로 충돌 판정 | 15초 | QA-007, QA-011 |
| Browser → backend (Web 안내 페이지) | HTTPS, Server 렌더링 HTML Form | 동기 | HTML | Email Link 1회용 값 + CSRF Token | - | FR-AUTH-012, SEC-APP-003, 004 |
| backend → AI Food Recognition Service | HTTPS API (Vendor SDK, FD) | 동기 | Vendor 형식 → ACL에서 Recognition Result로 변환 | Server API Key (SI-03) | 시도당 20초, 전체 마감 30초, 재시도 가능 오류만 최대 1회 (남은 시간 8초 이상일 때, 1초 대기) | NFR-REL-005, 008, QA-001 |
| backend → SNS Identity Provider | HTTPS (JWKS 조회, 연결 해제 API) | 동기 | JSON / JWT | Server Credential (SI-05 ~ 07, 필요 시) | 5초, JWKS는 Cache (Key ID 없을 때만 재조회) | SEC-AUTHN-003 |
| backend → Email 시스템 | SMTP Submission + STARTTLS/TLS | 동기 (요청 처리 중 Commit 후 발송) | MIME 메일 | SMTP Credential (SI-04) | 10초, 실패 시 User에게 재발송 안내 | SEC-AUTHN-012, 020 |
| backend Module 사이 | 같은 Process 함수 호출 (Port) | 동기 | Python 객체 (EBR / Output Model) | 요청자 Context 전달 | 같은 Transaction 또는 같은 요청 | R-MOD-04 |
| backend 내부 Domain Event | Process 내 Event Dispatcher. 같은 Transaction이 필요한 반응은 동기 Handler, 시간이 걸리거나 외부를 부르는 반응은 **Background Job Table(Outbox)** 에 같은 Transaction으로 기록 후 worker가 처리 | 동기 / 비동기 | Event 객체 → Job Payload(JSON, 개인 데이터 최소) | - | worker 재시도 (지수 대기, 상한 후 Cleanup Task `EXHAUSTED`) | aggregates.md, NFR-REL-006, ADR-013 |
| backend(api·worker) → Postgres | TCP (Container Network) | 동기 | SQL | Database Credential (SI-01) | Pool 대기 5초, Query 10초 (statement_timeout) | SEC-AUTHN-018 |
| backend → Meal Photo 저장소 | 파일 System (Volume Mount) | 동기 | JPEG 파일 | Container 파일 권한 | 임시 파일 기록 후 원자적 Rename | ADR-007 |

### 4.1 API 규칙

| 항목 | 규칙 |
|---|---|
| 형식 | REST, JSON. Resource 이름은 GLOSSARY 영문 용어의 kebab-case 복수형 (예 : `/api/v1/meal-records`, `/api/v1/meal-photos`, `/api/v1/meal-recording-drafts`) |
| Versioning | URL Major Version (`/api/v1`). 호환을 깨는 변경만 Major를 올리고, 이전 Major는 최소 지원 App 버전이 넘어갈 때까지 유지 |
| App 버전 | 모든 요청에 `X-App-Version`(Semantic Version)과 `X-App-Platform`(android / ios). Server 설정 `MIN_SUPPORTED_APP_VERSION`보다 낮으면 `426 Upgrade Required` + 코드 `APP_UPDATE_REQUIRED` (FR-COM-003, SEC-API-006) |
| 시간대 | 날짜 판단이 필요한 요청에 `X-Time-Zone`(IANA 이름, 예 : Asia/Seoul). Server가 유효성 검증 (WA-22) |
| 멱등 | Food Recognition·Manual Entry 요청 : `Idempotency-Key`(UUID, App 생성). Meal Record 저장 : Draft ID. 삭제·목표 저장 : 본래 멱등 (NFR-REL-002) |
| 동시 수정 | Meal Record 수정·삭제 요청에 `version` 포함, 불일치 시 `409` + `MEAL_RECORD_VERSION_CONFLICT` (QA-011) |
| 오류 응답 | RFC 9457 Problem Details 형식 + 확장 필드 (아래). 내부 정보(Stack, 경로, SQL, Secret) 미포함 (SEC-APP-007) |
| 목록·기간 | 날짜 하나 또는 한 달 단위만 조회 가능 (SEC-API-003 ③) |
| 캐시 | 개인 데이터 응답·Credential 응답에 `Cache-Control: no-store` |

공통 오류 응답 (상세 : [common-foundation.md](common-foundation.md) 3절) :

```json
{
  "type": "about:blank",
  "title": "요청을 처리할 수 없습니다",
  "status": 409,
  "code": "MEAL_RECORD_VERSION_CONFLICT",
  "errorId": "01JX...",
  "fieldErrors": [{"field": "foodItems[0].quantity", "code": "OUT_OF_RANGE"}]
}
```

---

## 5. 도메인이 넘긴 결정 (OQ-DOMAIN-010, Draft 보관 위치)

| 항목 | 결정 | ADR |
|---|---|---|
| 식사 기록 진행(AG-06 Draft) 보관 위치 | **Server(Postgres)**. App은 Draft ID만 메모리에 둔다. App 종료 시 App 쪽 정보는 사라지고(WA-24), Server Draft는 만료 정리 대상이 된다 | ADR-008 |
| Meal Record 저장 + Meal Photo 연결 원자성 | Meal Photo 파일은 업로드 때 이미 최종 위치에 저장(상태 `TEMPORARY`)하고, 저장 요청은 **한 Database Transaction**에서 Meal Record 생성 + Meal Photo 상태 `TEMPORARY → ATTACHED` 조건부 변경 + Draft `SAVED`를 수행한다. 파일 이동이 없으므로 파일·Database 사이 2단계 Commit이 필요 없다 | ADR-008 |
| 동시 요청에서 Recognition Limit 보장 | AI 호출 **전** 짧은 Transaction에서 조건부 UPDATE로 1회를 **예약**하고, 호출 **후** 결과에 따라 **확정(사용 수 +1) 또는 반환**한다. 예약은 만료 시각을 가지며 worker가 회수한다 | ADR-009 |
