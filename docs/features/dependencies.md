# Dependencies

- 작성 : TASK-00000008 (2026-12-12)
- 내용 : 계층 의존 규칙, Port 목록(ABR → IA → FD), 기능 선후 관계, 공통 기반 기능(CF) 사용, 미정 기술
- 기준 : [application-architecture.md](../architecture/application-architecture.md), [common-foundation.md](../architecture/common-foundation.md), dev.md 4.3절(계층 의존성 검사)

## 1. 계층 의존

```mermaid
flowchart LR
    subgraph FD[FD : FastAPI · PostgreSQL · 파일 Volume · Pillow · AI · SMTP · SNS · Flutter Plugin]
    end
    subgraph IA[IA : Controller · Presenter · Gateway · Mapper]
    end
    subgraph ABR[ABR : Use Case · Port 정의]
    end
    subgraph EBR[EBR : Entity · Value Object · Domain 규칙]
    end
    FD --> IA --> ABR --> EBR
    IA -. Port 구현 .-> ABR
```

| 규칙 | 검사 방법 |
|---|---|
| 의존은 안쪽으로만 (FD → IA → ABR → EBR). EBR은 Framework·Database·HTTP를 import하지 않는다 | backend import-linter Contract, mobile Lint 규칙 (ADR-018) |
| ABR은 Port(추상)에만 의존, 구현 선택은 Composition Root(CF-01) | Test에서 Fake 주입 가능 여부 |
| Module 간 호출 : 다른 Module의 Domain·Repository import 금지. 공개 Port(QuotaPort, Read Port) 또는 Domain Event만 | import-linter Module Contract |
| identity는 다른 Module에 의존하지 않는다. 다른 Module은 identity의 Event(`AccountRegistered`, `AccountDeletionConfirmed`, `UnverifiedAccountExpired`)와 `RequesterContext`만 쓴다 | 같음 |
| intake는 meal·profile 데이터를 읽기 전용 Port로만 읽는다 (쓰기 없음) | 같음 |

### 1.1 Module 의존

```mermaid
flowchart TD
    SK[shared_kernel 20-01]
    ID[identity 21-xx]
    PR[profile 22-xx]
    QU[quota 24-xx]
    ME[meal 23-xx]
    IN[intake 25-xx]
    ID --> SK
    PR --> SK
    QU --> SK
    ME --> SK
    IN --> SK
    ID -. AccountRegistered / AccountDeletionConfirmed .-> PR
    ID -. AccountDeletionConfirmed .-> ME
    ID -. AccountDeletionConfirmed .-> QU
    PR -. AccountDataPurged .-> ID
    ME -. AccountDataPurged .-> ID
    QU -. AccountDataPurged .-> ID
    ME -->|QuotaPort| QU
    IN -->|MealIntakeReadPort| ME
    IN -->|GoalHistoryReadPort| PR
```

## 2. Port 목록 (ABR → IA → FD)

모든 Port에 IA 구현이 있고, 구현 없는 Port·쓰이지 않는 Port는 없다.

| Module | Port | 정의 ABR | 구현 IA | FD |
|---|---|---|---|---|
| identity | `AccountRepository` | ABR-IDENTITY 3절 | IA-IDENTITY-008 | FD-IDENTITY-005 |
| identity | `LoginSessionRepository` | 같음 | IA-IDENTITY-009 | FD-IDENTITY-005 |
| identity | `EmailLinkRepository` | 같음 | IA-IDENTITY-010 | FD-IDENTITY-005 |
| identity | `AccountDeletionRecordRepository` | 같음 | IA-IDENTITY-011 | FD-IDENTITY-005 |
| identity | `ReauthenticationGrantRepository` | 같음 | IA-IDENTITY-012 | FD-IDENTITY-005 |
| identity | `IdentityCleanupTaskRepository` | 같음 | IA-IDENTITY-013 | FD-IDENTITY-005 |
| identity | `SnsAccountUnlinkPort` | 같음 | IA-IDENTITY-014 | FD-IDENTITY-001 |
| identity | `SnsRegistrationTicketRepository`, `UsedSnsCredentialRepository` | 같음 | IA-IDENTITY-015 | FD-IDENTITY-005 |
| identity | `SnsTokenVerifierPort` | 같음 | IA-IDENTITY-016 | FD-IDENTITY-001 |
| identity | `PasswordHasherPort`, `PasswordDenyListPort` | 같음 | IA-IDENTITY-017 | FD-IDENTITY-004 |
| identity | `CredentialGeneratorPort` | 같음 | IA-IDENTITY-018 | CF-01 비밀 Key |
| identity | `MailSenderPort` | 같음 | IA-IDENTITY-019 | FD-IDENTITY-002 |
| identity | `ConsentDocumentCatalogPort` | 같음 | IA-IDENTITY-020 | FD-IDENTITY-003 (CF-01 설정) |
| identity | `WebSnsVerificationRepository` | 같음 (WA-62) | IA-IDENTITY-022 | FD-IDENTITY-005 |
| identity | `SnsAuthorizationCodePort` | 같음 (WA-62) | IA-IDENTITY-023 | FD-IDENTITY-006 |
| identity (mobile) | `AuthApiPort` | ABR-IDENTITY-101 ~ 108 | IA-IDENTITY-105 | FD-IDENTITY-101 |
| identity (mobile) | `SnsSignInPort` | ABR-IDENTITY-101, 108 | IA-IDENTITY-106 | FD-IDENTITY-102 |
| profile | `DailyCalorieGoalRepository` | ABR-PROFILE 3절 | IA-PROFILE-003 | FD-PROFILE-001 |
| profile (mobile) | `ProfileApiPort` | ABR-PROFILE-101 | IA-PROFILE-102 | FD-PROFILE-101 |
| meal | `MealRecordingDraftRepository` | ABR-MEAL 3절 | IA-MEAL-005 | FD-MEAL-001 |
| meal | `MealRecordRepository` | 같음 | IA-MEAL-006 | FD-MEAL-001 |
| meal | `MealPhotoRepository` | 같음 | IA-MEAL-007 | FD-MEAL-001 |
| meal | `MealPhotoStoragePort` | 같음 | IA-MEAL-008 | FD-MEAL-002 |
| meal | `ImageProcessorPort` | 같음 | IA-MEAL-009 | FD-MEAL-003 |
| meal | `FoodRecognitionPort` | 같음 | IA-MEAL-010 | FD-MEAL-004 |
| meal | `MealCleanupTaskRepository` | 같음 | IA-MEAL-011 | FD-MEAL-001 |
| meal | `MealRecordCorrectionPreviewRepository` | 같음 (WA-63) | IA-MEAL-013 | FD-MEAL-001 |
| meal → quota | `QuotaPort` | ABR-MEAL 3절 | IA-QUOTA-001 | (quota Repository 경유) |
| meal (mobile) | `MealApiPort` | ABR-MEAL-101 ~ 106 | IA-MEAL-104 | FD-MEAL-104 |
| meal (mobile) | `PhotoSourcePort` | ABR-MEAL-101 | IA-MEAL-105 | FD-MEAL-101, 102 |
| meal (mobile) | `ImageConverterPort` | ABR-MEAL-101 | IA-MEAL-106 | FD-MEAL-103 |
| quota | `RecognitionUsageRepository` | ABR-QUOTA Port 절 | IA-QUOTA-004 | FD-QUOTA-001 |
| quota | `AiCallUsageRepository` | 같음 | IA-QUOTA-005 | FD-QUOTA-001 |
| intake | `MealIntakeReadPort` | ABR-INTAKE Port 절 | IA-INTAKE-003 | FD-INTAKE-001 |
| intake | `GoalHistoryReadPort` | 같음 | IA-INTAKE-004 | FD-INTAKE-001 |
| intake (mobile) | `IntakeApiPort` | ABR-INTAKE-101, 102 | IA-INTAKE-103 | FD-INTAKE-101 |
| intake (mobile) | `AppLifecyclePort` | ABR-INTAKE-101 | IA-INTAKE-104 | FD-INTAKE-103 |
| ops | `PackageStore`, `ImageBuilder`, `AppDistribution` | ABR-OPS Port 절 | IA-OPS-001 | FD-OPS-001, 003 |
| ops | `HostAccess`, `DeploymentLog` | 같음 | IA-OPS-002 | FD-OPS-002 |
| 공통 (CF) | `UnitOfWork`, `Clock`, `IdGenerator`, `EventPublisher`, `JobQueue`, `AuditRecorder`, `AppLogger`, `RateLimitPort`, `ExternalCallRecorder`, `RequesterContext`, mobile `SessionStorePort` | common-foundation.md | CF 구현 (10-xx) | 2절 FD 공통 표 |

## 3. 기능 선후 관계

```mermaid
flowchart LR
    CF[10-01 ~ 10-10 공통 기반] --> SK[20-01]
    SK --> I1[21-01 ~ 21-07, 21-10]
    I1 --> P1[22-01, 22-02]
    I1 --> I8[21-08, 21-09]
    P1 --> Q1[24-01 ~ 24-04]
    Q1 --> M1[23-01 ~ 23-05]
    M1 --> M6[23-06 ~ 23-08]
    M6 --> M9[23-09]
    M1 --> N1[25-01]
    P1 --> N1
    N1 --> N2[25-02]
    M9 --> I8
    CF --> O[80-01 ~ 80-05]
```

| 기능 | 먼저 필요한 기능 | 이유 |
|---|---|---|
| 20-01 | 10-01, 10-05 | 설정·Clock |
| 21-01 ~ 21-07 | 10-03, 10-04, 10-05, 10-07, 10-10, 20-01 | 오류 형식·인증 기반·Audit·Rate Limit |
| 22-01 | 21-06 | 인증된 요청 |
| 22-02 | 21-01, 21-02 (`AccountRegistered`) | 기본 Goal 생성 |
| 24-01 ~ 24-03 | 21-06, 20-01 | 사용자·현지 날짜 |
| 23-01 ~ 23-05 | 24-01, 24-03 | QuotaPort |
| 23-06 ~ 23-08 | 23-04 | 저장된 Meal Record |
| 25-01, 25-02 | 22-01, 23-04 | Goal·Meal Record 읽기 Port |
| 21-08 | 22-02, 23-09, 24-04 | 모든 Module의 데이터 삭제 Handler |
| 21-11 | 21-08 | 같은 확정 처리 재사용 |
| 21-12 | 21-06, 21-10 | 인증 Adapter·동의 문서 설정 |
| 21-09, 23-09, 24-04 | 10-09 | Background Job |
| mobile Feature(101번대) | 같은 기능 번호의 backend IA | API가 먼저 |
| 80-xx | 10-01, 10-06 | 설정·Health Check |

## 4. 공통 기반 기능(CF) 사용

### 4.1 기능 × CF

| 기능 | CF-01 설정 | CF-02 Log | CF-03 오류 | CF-04 인증 | CF-05 입력 | CF-06 Tx | CF-07 Clock/ID | CF-08 관측 | CF-09 Audit | CF-10 문구 | CF-11 Job | CF-12 제한·버전 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 21-01 ~ 21-05 | ● | ● | ● | 허용 목록 | ● | ● | ● | SNS·메일 | ● | ● | 메일 발송 후 | ● |
| 21-06, 21-07 | ● | ● | ● | ● | ● | ● | ● | | ● | ● | | ● |
| 21-08, 21-09 | ● | ● | ● | ● | ● | ● | ● | SNS | ● | ● | ● | ● |
| 21-10 | ● | | ● | 허용 목록 | | | | | | ● | | |
| 22-01, 22-02 | | ● | ● | ● | ● | ● | ● | | | ● | ● | ● |
| 23-01 ~ 23-08 | ● | ● | ● | ● | ● | ● | ● | AI | 거부 시 | ● | ● | ● |
| 23-09 | ● | ● | | | | ● | ● | ● | ● | | ● | |
| 24-xx | ● | ● | ● | ● | | ● | ● | | ● | ● | ● | |
| 25-xx | | ● | ● | ● | ● | ● | ● | | | ● | | ● |

### 4.2 설정 키 (기능이 요구하는 것, 이름은 common-foundation.md 기준 + 추가 후보)

| 키 | 기본값 | 사용 기능 | 비밀 | 비고 |
|---|---|---|---|---|
| `RECOGNITION_DAILY_LIMIT` | 30 | 24-01, 24-03 | No | 기존 |
| `AI_DAILY_CALL_CAP` | 0(비활성) | 24-02 | No | 기존 |
| `AI_PROVIDER`, `AI_MODEL`, `AI_TIMEOUT_SECONDS`, `AI_DEADLINE_SECONDS`, `AI_API_KEY` | fake / 설정 / 15 / 30 / - | 23-02, 23-03, 23-07 | Key만 Yes | 기존 |
| `SESSION_HASH_KEY`, `LINK_HASH_KEY` | - | 21-01 ~ 21-09 | Yes | 기존 (Ticket·재인증 결과 Hash도 사용) |
| `SNS_*` (Client ID, Kakao Admin Key, Apple Key) | - | 21-01, 21-08 | Key만 Yes | 기존 |
| `SMTP_*`, `MAIL_FROM`, `PUBLIC_BASE_URL` | - | 21-02, 21-04, 21-05 | 비밀번호만 Yes | 기존 |
| `MEAL_PHOTO_DIR` | - | 23-01, 23-06, 23-09 | No | 기존 |
| `MIN_SUPPORTED_APP_VERSION` | - | 10-10 | No | 기존 |
| `CONSENT_DOCUMENT_VERSIONS` | 설정 (문서별 현재 버전 + 재동의 기준 버전) | 21-01, 21-02, 21-10, 21-12 | No | **추가 후보** (AS-FEAT-014, WA-64) |
| `SNS_WEB_*` (Google Web Client ID·Secret, Kakao REST Key, Apple Services ID 재사용), `WEB_SNS_REDIRECT_BASE`=`PUBLIC_BASE_URL` | - | 21-11 | Secret만 Yes | **추가 후보** (WA-62) |
| `UNLINK_VALUE_ENCRYPTION_KEY` | - | 21-11 | Yes | **추가 후보** (Web 삭제 확인 결과의 연결 해제용 값 5분 암호화, AS-FEAT-021) |
| `APP_LINK_ANDROID_FINGERPRINTS`, `APP_LINK_IOS_APP_IDS` | - | 21-05 | No | **추가 후보** (`.well-known` 파일 생성) |
| `DRAFT_TTL_HOURS` | 6 | 23-01, 23-09 | No | **추가 후보** (AS-FEAT-010, 상수로 둘지 TASK-00000010에서 결정) |

### 4.3 Audit 이벤트 (audit-policy.md → 기능)

| Audit 이벤트 | 기록 ABR |
|---|---|
| AUDIT-AUTH-001, 002 로그인 성공·실패 | ABR-IDENTITY-001, 002, 006 |
| AUDIT-AUTH-003 로그인 대기 시작 | ABR-IDENTITY-006, 014 |
| AUDIT-AUTH-004 Logout | ABR-IDENTITY-012 |
| AUDIT-AUTH-005 Session 일괄 무효화 | ABR-IDENTITY-008, 015 |
| AUDIT-AUTH-006 갱신 Credential 재사용 감지 | ABR-IDENTITY-011 |
| AUDIT-AUTH-007 Account 생성 | ABR-IDENTITY-002, 003 |
| AUDIT-AUTH-008 메일 발송 요청 | ABR-IDENTITY-003, 004, 007 |
| AUDIT-AUTH-009, 010, 011 Email 인증·재설정·Link 거부 | ABR-IDENTITY-005, 008, 009 |
| AUDIT-AUTH-012 재인증 | ABR-IDENTITY-014, 020, 023 (Web 본인 확인) |
| AUDIT-AUTH-013 미인증 Account 자동 삭제 | ABR-IDENTITY-018 |
| AUDIT-AUTHZ-001 다른 Account 접근 거부 | ABR-MEAL-002, 005 ~ 015 (없음 판정 시), ABR-PROFILE·INTAKE는 조회 범위로 차단되어 해당 없음 |
| AUDIT-AUTHZ-002 비활성 Account 요청 거부 | ABR-IDENTITY-010 |
| AUDIT-USER-001 ~ 004 Account Deletion 시작·단계·상한·SNS 해제 | ABR-IDENTITY-015, 016, 017, 020, 024, ABR-MEAL-016 |
| AUDIT-USER-005 재동의 | ABR-IDENTITY-025 (WA-64) |
| AUDIT-SEC-001 한도 도달 | ABR-QUOTA-001 |
| AUDIT-SEC-002 Rate Limit 초과 | CF-12 |
| AUDIT-SEC-003 비정상 파일 거부 | ABR-MEAL-001, 002 |
| AUDIT-OPS-001 ~ 007 | Operator CLI·운영 절차 (TASK-00000011, 12) |

### 4.4 Background Job · 주기 작업

| 이름 | 종류 | 주기 / 계기 | Handler (IA) | ABR |
|---|---|---|---|---|
| `identity.account_deletion.complete` | Job | `AccountDeletionConfirmed`, `AccountDataPurged` | IA-IDENTITY-007 | ABR-IDENTITY-016 |
| `identity.sns_unlink.retry` | Job | Cleanup Task 생성, 지수 대기, 10회 | IA-IDENTITY-007 | ABR-IDENTITY-017 |
| `identity.unverified_account.expire` | 주기 | 1시간 | IA-IDENTITY-007 | ABR-IDENTITY-018 |
| `identity.credential.purge` | 주기 | 1시간 (만료 Web SNS 확인 State·Web 삭제 확인 결과 포함) | IA-IDENTITY-007 | ABR-IDENTITY-019 |
| `profile.account_data.purge` | Job | `AccountDeletionConfirmed`, `UnverifiedAccountExpired` | IA-PROFILE-002 | ABR-PROFILE-005 |
| `meal.cleanup` | 주기 | 15분 (만료 Correction Preview 포함) | IA-MEAL-004 | ABR-MEAL-016 |
| `meal.photo.remove` | Job | 파일 삭제 실패, 지수 대기, 10회 | IA-MEAL-004 | ABR-MEAL-016 |
| `meal.orphan_file.check` | 주기 | 1일 (Should) | IA-MEAL-004 | ABR-MEAL-017 |
| `meal.account_data.purge` | Job | `AccountDeletionConfirmed` | IA-MEAL-004 | ABR-MEAL-018 |
| `quota.reservation.reclaim` | 주기 | 1분 | IA-QUOTA-003 | ABR-QUOTA-004 |
| `quota.account_data.purge` | Job | `AccountDeletionConfirmed` | IA-QUOTA-003 | ABR-QUOTA-005 |
| Audit 1년 경과 정리, Account Deletion Record 1년 정리 | 주기 | 1일 | CF-09 | - |

- Job 이름은 설계 단계 이름이다. 코드의 실제 이름은 개발 TASK에서 이 이름을 그대로 쓰는 것을 원칙으로 한다.
- 인증·재설정 메일은 Job이 아니라 요청 안에서 Commit 후 바로 보낸다 (ABR-IDENTITY-003, 004, 007 Flow). 실패하면 `MAIL_SEND_FAILED`(503)로 알리고 User가 재발송한다 (AS-FEAT-020).

## 5. 미정 기술

| 항목 | 영향 Feature | 처리 |
|---|---|---|
| AI 기본 제공자·모델 확정 (ADR-010 Proposed) | FD-MEAL-004 | Architecture Q-54 (사용자 확인 대기). Fake Gateway로 개발 진행 가능 |
| 메일 발송 제공자 | FD-IDENTITY-002 | Architecture Q-55 |
| mobile 기기 IANA 시간대 조회 방법 (Flutter SDK는 IANA 이름을 직접 주지 않음) | FD-INTAKE-103, CF-04 `X-Time-Zone` | OQ-FEAT-004 |
| iOS Build·TestFlight 업로드 환경 (macOS) | FD-OPS-003-IOS | WA-65로 결정 (사용자가 Mac 준비, Agent는 절차 문서·Script만) → TASK-00000011 |
| Platform Idempotency 저장 필요 여부 | IA-QUOTA-004 | OQ-FEAT-006 → TASK-00000010 |
| API 계약 내보내기·mobile App Shell 공통 기능 | 10-11, 10-12 (후보) | OQ-FEAT-007 → TASK-00000015 |
