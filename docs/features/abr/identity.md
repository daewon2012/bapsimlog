# ABR — identity

- 작성 : TASK-00000008 (2026-12-12)
- 입력 : [ebr/identity.md](../ebr/identity.md), [UC-AUTH.md](../../use-cases/UC-AUTH.md), [UC-USER.md](../../use-cases/UC-USER.md) UC-USER-002, [authentication.md](../../security/authentication.md), [common-foundation.md](../../architecture/common-foundation.md)
- 위치 : backend `bapsimlog/application/identity/`, mobile `lib/application/identity/`
- 공통 Port(CF) : `UnitOfWork`(CF-06), `Clock`·`IdGenerator`(CF-07), `EventPublisher`·`JobQueue`(CF-11), `AuditRecorder`(CF-09), `AppLogger`(CF-02), `RateLimitPort`(CF-12), `ExternalCallRecorder`(CF-08), `RequesterContext`(CF-04). 아래 "Ports Required"에는 Module Port만 적고 공통 Port는 Dependencies에 적는다.
- Module Port 정의(Method·조회 조건)는 4절 표에 모았다. Database 설계의 Access Pattern 입력이다.

## 1. backend Use Case

### ABR-IDENTITY-001 SNS Login (LoginWithSns)

| 항목 | 내용 |
|---|---|
| Layer | ABR |
| Application / Module | backend / identity |
| Description | SNS 인증 결과로 기존 Account에 로그인하거나, 처음 쓰는 SNS 계정이면 SNS 가입 Ticket을 발급한다. |
| Actor / Permission | User (인증 전 허용 요청, SEC-AUTHN-001) |
| Input | provider, SNS 인증 결과(ID Token), nonce, 기기 OS |
| Output | (기존 Account) Login Session Credential 쌍 + 만료 시각 / (신규) SNS 가입 Ticket + 만료 시각 + 필요한 동의 문서 목록 |
| Flow | 1. EBR-IDENTITY-001로 OS별 provider 허용 확인. 2. `SnsTokenVerifierPort`로 서명 검증 + 내용 추출. 3. EBR-IDENTITY-002로 발급자·대상·만료·nonce 판정. 4. `UsedSnsCredentialRepository.markUsed`로 재사용 확인(이미 사용 → 실패). 5. `AccountRepository.findByLoginMethod(provider, subject)`. 6-a. 있음 : Account `ACTIVE` 확인(EBR-IDENTITY-005) → `CredentialGeneratorPort`로 Credential 생성 → Login Session 발급(EBR-IDENTITY-006) → 저장 → Audit(로그인 성공). 6-b. 없음 : SNS 가입 Ticket 생성(EBR-IDENTITY-011) → 저장 → `ConsentDocumentCatalogPort`의 필수 문서와 함께 반환. |
| EBR Used | EBR-IDENTITY-001, 002, 005, 006, 011 |
| Ports Required | `SnsTokenVerifierPort`, `UsedSnsCredentialRepository`, `AccountRepository`, `LoginSessionRepository`, `SnsRegistrationTicketRepository`, `CredentialGeneratorPort`, `ConsentDocumentCatalogPort` |
| Transaction Boundary | 2·3단계(외부 호출)는 UoW 밖. 4 ~ 6단계를 UoW 1개. |
| Events | 없음 (Audit만 : 로그인 성공·실패, AUDIT-AUTH-001·002) |
| Failure / Exception | `UNSUPPORTED_LOGIN_METHOD`, `INVALID_SNS_CREDENTIAL`(검증 실패·재사용), `SNS_PROVIDER_UNAVAILABLE`(Key 조회 실패), `ACCOUNT_DELETED`(DELETING Account, 외부 응답은 `AUTHENTICATION_REQUIRED`) |
| Dependencies | CF-04, CF-06, CF-07, CF-08, CF-09 |
| Related Requirements | FR-AUTH-001 ~ 004, FR-AUTH-017 |
| Related Use Cases | UC-AUTH-001 |
| Related Scenarios | SCN-COM-AUTH-001, SCN-BACKEND-AUTH-001, SCN-ERR-AUTH-002, SCN-ERR-AUTH-003 |
| Priority | Must |
| Acceptance Criteria | ① 등록된 Google 계정 → Login Session 발급, Account 수 변화 없음. ② 처음 쓰는 Kakao 계정 → Ticket만 발급, Account 생성 없음. ③ 같은 ID Token 2회 → 두 번째 `INVALID_SNS_CREDENTIAL`. ④ Android + Apple → `UNSUPPORTED_LOGIN_METHOD`. |

### ABR-IDENTITY-002 SNS 가입 완료 (RegisterSnsAccount)

| 항목 | 내용 |
|---|---|
| Layer | ABR |
| Application / Module | backend / identity |
| Description | SNS 가입 Ticket과 동의로 `ACTIVE` Account를 만들고 로그인시킨다. |
| Actor / Permission | User (인증 전 허용) |
| Input | SNS 가입 Ticket, 동의 목록(문서 종류·버전), 만 14세 이상 확인 |
| Output | Login Session Credential 쌍, Account ID |
| Flow | 1. `SnsRegistrationTicketRepository.consume(ticketHash, now)` (1회). 2. EBR-IDENTITY-004로 동의·연령 판정. 3. `AccountRepository.findByLoginMethod` 재확인 — 이미 있으면(동시 가입) 그 Account로 로그인 (BR-AUTH-003, NFR-REL-003). 4. Account 생성(`ACTIVE`, Consent) → AccountRegistered 발행 (동기 Handler ABR-PROFILE-004가 같은 UoW에서 기본 Goal 생성). 5. Login Session 발급·저장. 6. Audit(Account 생성). |
| EBR Used | EBR-IDENTITY-004, 005, 006, 011 |
| Ports Required | `SnsRegistrationTicketRepository`, `AccountRepository`, `LoginSessionRepository`, `CredentialGeneratorPort`, `ConsentDocumentCatalogPort` |
| Transaction Boundary | 1 ~ 6단계 UoW 1개 (Account 등록 예외, data-architecture.md 4.1절). 저장소 유일 제약 충돌 시 Rollback 후 3단계 결과로 수렴. |
| Events | AccountRegistered |
| Failure / Exception | `INVALID_SNS_CREDENTIAL`(Ticket 만료·사용됨), `CONSENT_REQUIRED` |
| Dependencies | CF-04, CF-06, CF-07, CF-09, CF-11 |
| Related Requirements | FR-AUTH-003, FR-AUTH-004 |
| Related Use Cases | UC-AUTH-001 A1 |
| Related Scenarios | SCN-COM-AUTH-001, SCN-ERR-AUTH-004 |
| Priority | Must |
| Acceptance Criteria | ① 유효 Ticket + 필수 동의 → Account `ACTIVE`, 기본 Goal 2,000, Login Session 발급. ② 동의 누락 → `CONSENT_REQUIRED`, Ticket은 소비되지 않음(동의 확인을 1단계 앞에서 다시 할 수 있도록 Ticket 소비는 판정 통과 후 Commit). ③ 같은 Ticket 동시 2요청 → Account 1개. |

### ABR-IDENTITY-003 Email Sign Up (SignUpWithEmail)

| 항목 | 내용 |
|---|---|
| Layer | ABR |
| Application / Module | backend / identity |
| Description | Email·비밀번호·동의로 `PENDING_VERIFICATION` Account를 만들고 인증 메일을 보낸다. 이미 가입된 Email이면 새 Account를 만들지 않고 같은 응답 + 안내 메일 (SEC-AUTHN-008 ④, WA-52). |
| Actor / Permission | User (인증 전 허용) |
| Input | Email, 비밀번호, 동의 목록, 만 14세 이상 확인 |
| Output | 접수 결과(존재 여부와 무관하게 같음) |
| Flow | 1. EBR-IDENTITY-003으로 Email·비밀번호 판정 (`PasswordDenyListPort.contains` 결과 포함). 2. EBR-IDENTITY-004 동의 판정. 3. `RateLimitPort`로 같은 Email 발송 제한 판정(EBR-IDENTITY-008). 4. `AccountRepository.findEmailAccountByNormalizedEmail`. 5-a. 없음 : `PasswordHasherPort.hash` → Account 생성(`PENDING_VERIFICATION`) → Email Link 발급(`EMAIL_VERIFICATION`, 이전 `ISSUED`는 `SUPERSEDED`) → 저장 → 발송 횟수 기록. 5-b. 있음(`PENDING_VERIFICATION`이면 인증 메일 재발송과 같게, `ACTIVE`면 안내 메일 대상). 6. Commit 후 `MailSenderPort`로 인증 메일 또는 "이미 가입" 안내 메일 발송. |
| EBR Used | EBR-IDENTITY-003, 004, 005, 007, 008 |
| Ports Required | `AccountRepository`, `EmailLinkRepository`, `PasswordHasherPort`, `PasswordDenyListPort`, `CredentialGeneratorPort`, `MailSenderPort` |
| Transaction Boundary | 3 ~ 5단계 UoW 1개 (AccountRegistered → 기본 Goal 생성 같은 UoW). 6단계 메일 발송은 Commit 후 (application-architecture.md 4절). |
| Events | AccountRegistered, EmailVerificationRequested |
| Failure / Exception | `INVALID_EMAIL_FORMAT`, `PASSWORD_POLICY_VIOLATION`, `CONSENT_REQUIRED`, `EMAIL_REQUEST_RATE_LIMITED`, `MAIL_SEND_FAILED`(발송 실패 — Account는 남고 재발송 안내) |
| Dependencies | CF-02, CF-06, CF-07, CF-09, CF-11, CF-12 |
| Related Requirements | FR-AUTH-004 ~ 006 |
| Related Use Cases | UC-AUTH-002 |
| Related Scenarios | SCN-COM-AUTH-002, SCN-ERR-AUTH-005, SCN-ERR-AUTH-006, SCN-ERR-AUTH-010 |
| Priority | Must |
| Acceptance Criteria | ① 새 Email → `PENDING_VERIFICATION` Account 1개 + 인증 메일. ② 이미 `ACTIVE` Email → 응답 동일, Account 수 변화 없음, 안내 메일. ③ 대소문자만 다른 Email → 기존 Account로 취급. ④ 메일 발송 실패 → `MAIL_SEND_FAILED`, Account 유지. |

### ABR-IDENTITY-004 Email 인증 메일 재발송 (ResendVerificationMail)

| 항목 | 내용 |
|---|---|
| Layer | ABR |
| Application / Module | backend / identity |
| Description | 미인증 Account의 인증 메일을 다시 보낸다. 응답은 Account 존재와 무관하게 같다. |
| Actor / Permission | User (인증 전 허용) |
| Input | Email |
| Output | 접수 결과 |
| Flow | 1. Email 판정. 2. `RateLimitPort` 발송 제한. 3. Email Login Account 조회 — `PENDING_VERIFICATION`일 때만 새 Link 발급(이전 Link `SUPERSEDED`). 4. Commit 후 발송. |
| EBR Used | EBR-IDENTITY-003, 005, 007, 008 |
| Ports Required | `AccountRepository`, `EmailLinkRepository`, `CredentialGeneratorPort`, `MailSenderPort` |
| Transaction Boundary | 2 ~ 3단계 UoW 1개, 발송은 Commit 후 |
| Events | EmailVerificationRequested |
| Failure / Exception | `INVALID_EMAIL_FORMAT`, `EMAIL_REQUEST_RATE_LIMITED`, `MAIL_SEND_FAILED` |
| Dependencies | CF-06, CF-12 |
| Related Requirements | FR-AUTH-007 |
| Related Use Cases | UC-AUTH-002 A1 |
| Related Scenarios | SCN-ERR-AUTH-014 |
| Priority | Must |
| Acceptance Criteria | ① 재발송 후 이전 Link → 무효. ② 없는 Email → 같은 응답, 발송 없음, 횟수는 계산. ③ 60초 안 재요청 → `EMAIL_REQUEST_RATE_LIMITED`. |

### ABR-IDENTITY-005 Email 인증 완료 (VerifyEmail)

| 항목 | 내용 |
|---|---|
| Layer | ABR |
| Application / Module | backend / identity |
| Description | Email 인증 Link로 Account를 `ACTIVE`로 바꾼다. App과 Web 안내 페이지가 같은 Use Case를 쓴다 (WA-41). 로그인시키지 않는다 (SEC-AUTHN-011). |
| Actor / Permission | Link 소지자 (인증 전 허용) |
| Input | Link 값 |
| Output | 완료 여부, 대상 Email(마스킹은 IA) |
| Flow | 1. `CredentialGeneratorPort.hashOf(link)`. 2. `EmailLinkRepository.findByLinkHash`. 3. EBR-IDENTITY-007 유효성 + 대상 Account `PENDING_VERIFICATION` 확인. 4. `EmailLinkRepository.markUsedIfIssued`(조건부, 동시 1회). 5. Account `ACTIVE`. |
| EBR Used | EBR-IDENTITY-005, 007 |
| Ports Required | `EmailLinkRepository`, `AccountRepository`, `CredentialGeneratorPort` |
| Transaction Boundary | 2 ~ 5단계 UoW 1개 |
| Events | EmailVerified |
| Failure / Exception | `EMAIL_LINK_INVALID` |
| Dependencies | CF-06, CF-07 |
| Related Requirements | FR-AUTH-006, FR-AUTH-012 |
| Related Use Cases | UC-AUTH-002 |
| Related Scenarios | SCN-COM-AUTH-002, SCN-MOBILE-AUTH-002, SCN-ERR-AUTH-009 |
| Priority | Must |
| Acceptance Criteria | ① 유효 Link → Account `ACTIVE`, Login Session 발급 없음. ② 같은 Link 동시 2회 → 1회만 성공. ③ 만료 Link → `EMAIL_LINK_INVALID`. |

### ABR-IDENTITY-006 Email Login (LoginWithEmail)

| 항목 | 내용 |
|---|---|
| Layer | ABR |
| Application / Module | backend / identity |
| Description | Email·비밀번호로 Login Session을 발급한다. |
| Actor / Permission | User (인증 전 허용) |
| Input | Email, 비밀번호 |
| Output | Login Session Credential 쌍 |
| Flow | 1. Email 정규화. 2. `RateLimitPort`로 잠금 확인(EBR-IDENTITY-008). 3. Account 조회 — 없으면 같은 비용의 가짜 Hash 검증 후 실패 (SEC-AUTHN-008 ⑤). 4. `PasswordHasherPort.verify`. 실패 → 실패 수 +1, Audit, `INVALID_CREDENTIALS`. 5. 성공 : `PENDING_VERIFICATION` → `EMAIL_NOT_VERIFIED` (비밀번호가 맞을 때만, SEC-AUTHN-008 ②), `DELETING` → 실패. 6. 실패 수 0, 필요 시 재Hash 저장, Login Session 발급, Audit. |
| EBR Used | EBR-IDENTITY-003, 005, 006, 008 |
| Ports Required | `AccountRepository`, `LoginSessionRepository`, `PasswordHasherPort`, `CredentialGeneratorPort` |
| Transaction Boundary | 6단계 UoW 1개. 실패 수 기록은 독립 기록 (CF-09 9절과 같은 방식). |
| Events | 없음 (Audit : AUDIT-AUTH-001·003) |
| Failure / Exception | `INVALID_CREDENTIALS`, `LOGIN_ATTEMPTS_EXCEEDED`, `EMAIL_NOT_VERIFIED` |
| Dependencies | CF-06, CF-09, CF-12 |
| Related Requirements | FR-AUTH-008, FR-AUTH-009, FR-AUTH-017 |
| Related Use Cases | UC-AUTH-003 |
| Related Scenarios | SCN-COM-AUTH-003, SCN-ERR-AUTH-007, SCN-ERR-AUTH-008 |
| Priority | Must |
| Acceptance Criteria | ① 없는 Email과 틀린 비밀번호의 응답 코드가 같다. ② 미인증 + 틀린 비밀번호 → `INVALID_CREDENTIALS`. ③ 미인증 + 맞는 비밀번호 → `EMAIL_NOT_VERIFIED`. ④ 6번째 시도 → `LOGIN_ATTEMPTS_EXCEEDED`. |

### ABR-IDENTITY-007 비밀번호 재설정 요청 (RequestPasswordReset)

| 항목 | 내용 |
|---|---|
| Layer | ABR |
| Application / Module | backend / identity |
| Description | Email Login Account가 있으면 재설정 Link를 발급해 보낸다. 응답은 항상 같다 (BR-AUTH-012). |
| Actor / Permission | User (인증 전 허용) |
| Input | Email |
| Output | 접수 결과 |
| Flow | 1. Email 판정. 2. `RateLimitPort`. 3. `ACTIVE` Email Login Account 있으면 `PASSWORD_RESET` Link 발급(이전 `ISSUED` 대체). 4. Commit 후 발송. |
| EBR Used | EBR-IDENTITY-003, 007, 008 |
| Ports Required | `AccountRepository`, `EmailLinkRepository`, `CredentialGeneratorPort`, `MailSenderPort` |
| Transaction Boundary | 2 ~ 3단계 UoW 1개 |
| Events | PasswordResetRequested |
| Failure / Exception | `INVALID_EMAIL_FORMAT`, `EMAIL_REQUEST_RATE_LIMITED`, `MAIL_SEND_FAILED` |
| Dependencies | CF-06, CF-12 |
| Related Requirements | FR-AUTH-010 |
| Related Use Cases | UC-AUTH-004 |
| Related Scenarios | SCN-COM-AUTH-004, SCN-ERR-AUTH-013 |
| Priority | Must |
| Acceptance Criteria | ① SNS Account만 있는 Email → 같은 응답, 발송 없음. ② 있는 Email → Link 1시간 유효. |

### ABR-IDENTITY-008 새 비밀번호 설정 (ResetPassword)

| 항목 | 내용 |
|---|---|
| Layer | ABR |
| Application / Module | backend / identity |
| Description | 재설정 Link로 새 비밀번호를 저장하고 모든 Login Session을 무효화한다. App·Web 안내 페이지 공용. |
| Actor / Permission | Link 소지자 (인증 전 허용) |
| Input | Link 값, 새 비밀번호 |
| Output | 완료 |
| Flow | 1. Link 조회·유효성(EBR-IDENTITY-007), 대상 `ACTIVE` Email Login Account. 2. EBR-IDENTITY-003 비밀번호 판정. 3. Hash → Account 비밀번호 교체(PasswordChanged). 4. Link `USED`, 같은 Account의 다른 `PASSWORD_RESET` Link `SUPERSEDED`. 5. `LoginSessionRepository.revokeAllByAccount(PASSWORD_RESET)`. 6. 로그인 실패 수 0. 7. Audit. 8. Commit 후 비밀번호 변경 알림 메일 (Should, AS-FEAT-017). |
| EBR Used | EBR-IDENTITY-003, 005, 006, 007 |
| Ports Required | `EmailLinkRepository`, `AccountRepository`, `LoginSessionRepository`, `PasswordHasherPort`, `PasswordDenyListPort`, `CredentialGeneratorPort`, `MailSenderPort` |
| Transaction Boundary | 1 ~ 7단계 UoW 1개 |
| Events | PasswordChanged |
| Failure / Exception | `EMAIL_LINK_INVALID`, `PASSWORD_POLICY_VIOLATION` |
| Dependencies | CF-06, CF-09, CF-12 |
| Related Requirements | FR-AUTH-011, FR-AUTH-012 |
| Related Use Cases | UC-AUTH-004 |
| Related Scenarios | SCN-COM-AUTH-004, SCN-ERR-AUTH-009 |
| Priority | Must |
| Acceptance Criteria | ① 저장 후 이전 비밀번호 로그인 실패. ② 다른 기기 Login Session 요청 → 인증 필요. ③ 규칙 위반 → Link는 `ISSUED` 유지. |

### ABR-IDENTITY-009 Email Link 확인 (InspectEmailLink)

| 항목 | 내용 |
|---|---|
| Layer | ABR |
| Application / Module | backend / identity |
| Description | Link를 연 화면이 용도와 유효 여부, 대상 Email(마스킹)을 보여 줄 수 있게 조회한다. 상태를 바꾸지 않는다 (SEC-AUTHN-010 ⑧). |
| Actor / Permission | Link 소지자 (인증 전 허용) |
| Input | Link 값 |
| Output | 유효 여부, 용도, 대상 Email(IA가 마스킹) |
| Flow | 1. Hash 조회. 2. EBR-IDENTITY-007 판정. 3. 무효면 사유를 구분하지 않고 "무효". |
| EBR Used | EBR-IDENTITY-007 |
| Ports Required | `EmailLinkRepository`, `AccountRepository`, `CredentialGeneratorPort` |
| Transaction Boundary | 읽기 전용 |
| Events | 없음 |
| Failure / Exception | `EMAIL_LINK_INVALID` |
| Dependencies | CF-06 |
| Related Requirements | FR-AUTH-012 |
| Related Use Cases | UC-AUTH-002, UC-AUTH-004 |
| Related Scenarios | SCN-MOBILE-AUTH-002, SCN-ERR-AUTH-009 |
| Priority | Must |
| Acceptance Criteria | ① 확인 후 상태 `ISSUED` 그대로. ② 만료·대체 Link 응답이 같다. |

### ABR-IDENTITY-010 요청 인증 (AuthenticateRequest)

| 항목 | 내용 |
|---|---|
| Layer | ABR |
| Application / Module | backend / identity |
| Description | CF-04 `SessionAuthenticator` Port의 구현 Use Case. 사용 Credential로 Login Session과 Account 상태를 확인해 `RequesterContext`를 만든다. 모든 인증 필요 요청이 거친다. |
| Actor / Permission | User |
| Input | 사용 Credential |
| Output | `RequesterContext(accountId, sessionId, accountStatus, consentRenewalRequired)` |
| Flow | 1. Hash. 2. `LoginSessionRepository.findByAccessCredentialHash`(Account 상태·동의 버전 함께 조회). 3. 없음·`REVOKED`·Account `DELETING`/없음 → 인증 필요. 4. `expiresAt` 경과 → `SESSION_EXPIRED`. 5. EBR-IDENTITY-013으로 재동의 필요 여부 판정(`ConsentDocumentCatalogPort`) → 필요하고 요청 기능 분류가 `NORMAL`이면 `CONSENT_RENEWAL_REQUIRED` (WA-64). 6. Context 반환. |
| EBR Used | EBR-IDENTITY-005, 006, 013 |
| Ports Required | `LoginSessionRepository`, `CredentialGeneratorPort` |
| Transaction Boundary | 읽기 전용 (요청마다 1회, QA-002 고려 단일 조회) |
| Events | 없음 |
| Failure / Exception | `SESSION_EXPIRED`, `AUTHENTICATION_REQUIRED`(없음·무효·삭제 — 구분하지 않음, SEC-API-001, SEC-SESS-007), `CONSENT_RENEWAL_REQUIRED`(재동의 전 `NORMAL` 기능) |
| Dependencies | CF-04 (Port 정의), CF-06 |
| Related Requirements | FR-AUTH-014 ~ 017 |
| Related Use Cases | UC-AUTH-010 |
| Related Scenarios | SCN-COM-AUTH-006, SCN-ERR-AUTH-011, SCN-ERR-AUTH-012, SCN-ERR-AUTHZ-001 |
| Priority | Must |
| Acceptance Criteria | ① 유효 Credential → Context. ② Logout된 Session → `AUTHENTICATION_REQUIRED`. ③ `DELETING` Account → `AUTHENTICATION_REQUIRED`. ④ 만료 → `SESSION_EXPIRED`. ⑤ 재동의 필요 Account의 식사 기록 요청 → `CONSENT_RENEWAL_REQUIRED`, Logout 요청 → 허용. |

### ABR-IDENTITY-011 Login Session 갱신 (RefreshLoginSession)

| 항목 | 내용 |
|---|---|
| Layer | ABR |
| Application / Module | backend / identity |
| Description | 갱신 Credential로 새 Credential 쌍을 발급한다 (Rotation, 재사용 감지). |
| Actor / Permission | User (갱신 Credential 소지, 인증 전 허용 목록) |
| Input | 갱신 Credential |
| Output | 새 사용·갱신 Credential, 만료 시각 |
| Flow | 1. Hash. 2. `LoginSessionRepository.findByRefreshCredentialHashForUpdate`(현재 값 또는 직전 교체 값). 3. 직전 값과 일치(재사용) → Session `REVOKED(REFRESH_REUSE_DETECTED)` + Audit → 실패. 4. EBR-IDENTITY-006 갱신 판정(기한, Account `ACTIVE`). 5. 새 Credential 생성·저장. |
| EBR Used | EBR-IDENTITY-005, 006 |
| Ports Required | `LoginSessionRepository`, `CredentialGeneratorPort` |
| Transaction Boundary | 2 ~ 5단계 UoW 1개 (행 잠금, data-architecture.md 5절) |
| Events | 없음 (Audit : AUDIT-AUTH-006 재사용 감지) |
| Failure / Exception | `AUTHENTICATION_REQUIRED` (기한 경과·무효·재사용·Account 비활성) |
| Dependencies | CF-06, CF-09 |
| Related Requirements | FR-AUTH-015, FR-AUTH-016 |
| Related Use Cases | UC-AUTH-010 A1, E1 |
| Related Scenarios | SCN-COM-AUTH-006, SCN-ERR-AUTH-011 |
| Priority | Must |
| Acceptance Criteria | ① 갱신 후 이전 갱신 Credential 재사용 → 실패 + Session `REVOKED`. ② 동시 2요청 → 하나만 성공. ③ 30일 경과 → 실패. |

### ABR-IDENTITY-012 Logout

| 항목 | 내용 |
|---|---|
| Layer | ABR |
| Application / Module | backend / identity |
| Description | 현재 기기 Login Session만 무효화한다. 이미 무효여도 성공 (멱등). |
| Actor / Permission | User (현재 Session) |
| Input | `RequesterContext.sessionId` |
| Output | 완료 |
| Flow | 1. `LoginSessionRepository.findById`. 2. `REVOKED(LOGOUT)` 저장. |
| EBR Used | EBR-IDENTITY-006 |
| Ports Required | `LoginSessionRepository` |
| Transaction Boundary | UoW 1개 |
| Events | 없음 |
| Failure / Exception | (인증 단계 실패만) |
| Dependencies | CF-04, CF-06 |
| Related Requirements | FR-AUTH-013, FR-AUTH-017 |
| Related Use Cases | UC-AUTH-005 |
| Related Scenarios | SCN-COM-AUTH-005 |
| Priority | Must |
| Acceptance Criteria | ① Logout 후 같은 Account 다른 기기 Session 유지. ② 두 번 호출 → 두 번 모두 성공. |

### ABR-IDENTITY-013 내 Account 조회 (GetMyAccount)

| 항목 | 내용 |
|---|---|
| Layer | ABR |
| Application / Module | backend / identity |
| Description | App 시작·Foreground 복귀 때 Login Session 유효성과 Account 요약(Login Method, 마스킹 대상 Email)을 확인한다 (Read Own Status). |
| Actor / Permission | User (본인) |
| Input | `RequesterContext` |
| Output | Account ID, Login Method provider, Email(Email Account만, IA가 마스킹), 상태, 재동의 필요 여부 + 재동의할 문서 목록 (WA-64) |
| Flow | 1. `AccountRepository.findById(requester.accountId)`. 2. EBR-IDENTITY-013 재동의 판정(`ConsentDocumentCatalogPort`). 3. 요약 반환. |
| EBR Used | EBR-IDENTITY-005, 013 |
| Ports Required | `AccountRepository` |
| Transaction Boundary | 읽기 전용 |
| Events | 없음 |
| Failure / Exception | `AUTHENTICATION_REQUIRED` |
| Dependencies | CF-04 |
| Related Requirements | FR-AUTH-015, FR-AUTH-016 |
| Related Use Cases | UC-AUTH-010 |
| Related Scenarios | SCN-MOBILE-AUTH-003 |
| Priority | Must |
| Acceptance Criteria | ① 응답에 다른 Account 정보 없음. ② Email 원문 대신 마스킹 값. |

### ABR-IDENTITY-014 재인증 (Reauthenticate)

| 항목 | 내용 |
|---|---|
| Layer | ABR |
| Application / Module | backend / identity |
| Description | Account Deletion 직전 본인 확인. 성공 시 5분 유효 1회용 재인증 결과를 발급한다. |
| Actor / Permission | User (본인, 현재 Session) |
| Input | Email Account : 현재 비밀번호 / SNS Account : provider, SNS 인증 결과, nonce |
| Output | 재인증 결과 값, 만료 시각 |
| Flow | 1. Account 조회. 2-a. Email : `RateLimitPort` 잠금 확인 → `PasswordHasherPort.verify` (실패 수 계산, EBR-IDENTITY-008 ④). 2-b. SNS : `SnsTokenVerifierPort` + EBR-IDENTITY-002 + subject가 Account Login Method와 같은지. 3. 재인증 결과 생성(EBR-IDENTITY-009) → 저장. |
| EBR Used | EBR-IDENTITY-002, 003, 008, 009 |
| Ports Required | `AccountRepository`, `PasswordHasherPort`, `SnsTokenVerifierPort`, `UsedSnsCredentialRepository`, `ReauthenticationGrantRepository`, `CredentialGeneratorPort` |
| Transaction Boundary | SNS 검증은 UoW 밖, 3단계 UoW 1개 |
| Events | 없음 (Audit : 재인증 실패) |
| Failure / Exception | `INVALID_CREDENTIALS`, `LOGIN_ATTEMPTS_EXCEEDED`, `INVALID_SNS_CREDENTIAL`, `SNS_PROVIDER_UNAVAILABLE` |
| Dependencies | CF-04, CF-06, CF-09, CF-12 |
| Related Requirements | FR-USER-003 |
| Related Use Cases | UC-USER-002 A2 |
| Related Scenarios | SCN-ERR-USER-004 |
| Priority | Must |
| Acceptance Criteria | ① 맞는 비밀번호 → 5분 유효 값. ② 다른 SNS 계정 → `INVALID_SNS_CREDENTIAL`. |

### ABR-IDENTITY-015 Account Deletion 확정 (ConfirmAccountDeletion)

| 항목 | 내용 |
|---|---|
| Layer | ABR |
| Application / Module | backend / identity |
| Description | 최종 확인 + 재인증 결과로 Account를 `DELETING`으로 바꾸고 삭제 처리를 시작한다. 이후 데이터 삭제는 배경 처리 (WA-30). |
| Actor / Permission | User (본인, 재인증) |
| Input | `RequesterContext`, 재인증 결과 값, 최종 확인(true), (SNS) 연결 해제용 값(Apple Authorization Code / Google Token, 선택) |
| Output | 접수 결과(삭제 진행 중) |
| Flow | 1. 최종 확인 true 확인 (BR-USER-004). 2. `ReauthenticationGrantRepository.consume(hash, sessionId, now)`. 3. Account `ACTIVE → DELETING` (이미 `DELETING`이면 진행 중 응답). 4. `LoginSessionRepository.revokeAllByAccount(ACCOUNT_DELETED)`. 5. Account Deletion Record 생성. 6. Audit. 7. AccountDeletionRequested 발행 → Background Job(profile·meal·quota Purge, SNS 연결 해제 재시도용) 기록. 8. Commit 후 SNS Account면 `SnsAccountUnlinkPort.unlink`를 1회 시도 (요청의 연결 해제용 값 사용, 보관하지 않음). 실패 → `SNS_UNLINK` Cleanup Task 기록 (BR-USER-008, SEC-PRIV-007). |
| EBR Used | EBR-IDENTITY-005, 006, 009, 010 |
| Ports Required | `ReauthenticationGrantRepository`, `AccountRepository`, `LoginSessionRepository`, `AccountDeletionRecordRepository`, `CredentialGeneratorPort`, `SnsAccountUnlinkPort`, `IdentityCleanupTaskRepository` |
| Transaction Boundary | 2 ~ 7단계 UoW 1개 (Account Deletion 확정 예외, data-architecture.md 4.1절). 8단계는 UoW 밖 (실패해도 1 ~ 7 유지). |
| Events | AccountDeletionRequested |
| Failure / Exception | `DELETION_NOT_CONFIRMED`, `REAUTHENTICATION_REQUIRED`, `ACCOUNT_DELETION_IN_PROGRESS`(정보 응답) |
| Dependencies | CF-04, CF-06, CF-08, CF-09, CF-11 |
| Related Requirements | FR-USER-003 ~ 006, FR-AUTH-016 |
| Related Use Cases | UC-USER-002 |
| Related Scenarios | SCN-COM-USER-002, SCN-BACKEND-USER-001, SCN-ERR-USER-003, SCN-ERR-USER-004 |
| Priority | Must |
| Acceptance Criteria | ① 확정 직후 같은 Account의 모든 Session 요청 → 인증 필요. ② 재인증 없이 → `REAUTHENTICATION_REQUIRED`, 변경 없음. ③ SNS 연결 해제 실패해도 Account `DELETING` 유지 + Cleanup Task. ④ 두 기기 동시 확정 → 처리 1개. |

### ABR-IDENTITY-016 Account Deletion 완료 (CompleteAccountDeletion)

| 항목 | 내용 |
|---|---|
| Layer | ABR |
| Application / Module | backend / identity |
| Description | 각 Context의 AccountDataPurged를 받아 모든 Context 삭제가 끝나면 Account·Login Session·Email Link·재인증 결과를 제거한다 (worker). identity는 다른 Module을 호출하지 않고 Event만 받는다 (R-MOD-02). |
| Actor / Permission | Server 내부 배경 처리 |
| Input | AccountDataPurged(Account ID, Context 이름), 필수 Context 목록(설정 : profile, meal, quota) |
| Output | Account 제거 여부 |
| Flow | 1. Account(`DELETING`) 조회, 없으면 끝(멱등). 2. 완료 Context 기록. 3. 필수 Context가 모두 완료면 Email Link·Login Session·재인증 결과·Ticket 삭제 → Account 제거 → AccountDeleted → Audit(완료). |
| EBR Used | EBR-IDENTITY-005, 010 |
| Ports Required | `AccountRepository`, `LoginSessionRepository`, `EmailLinkRepository`, `ReauthenticationGrantRepository` |
| Transaction Boundary | Job 1건 = UoW 1개, 멱등 |
| Events | AccountDeleted |
| Failure / Exception | 처리 실패 → Job 재시도, 상한 후 Cleanup Task + Audit (`CLEANUP_RETRY_EXHAUSTED`, 내부) |
| Dependencies | CF-06, CF-09, CF-11 |
| Related Requirements | FR-USER-004, FR-USER-006 |
| Related Use Cases | UC-USER-002 |
| Related Scenarios | SCN-BACKEND-USER-001, SCN-ERR-USER-002 |
| Priority | Must |
| Acceptance Criteria | ① profile·meal 완료, quota 미완료 → Account 유지. ② 세 Context 완료 → Account 제거, Account Deletion Record만 남음. ③ 같은 Event 2회 → 결과 같음. |

### ABR-IDENTITY-017 SNS 연결 해제 재시도 (RetrySnsUnlink)

| 항목 | 내용 |
|---|---|
| Layer | ABR |
| Application / Module | backend / identity |
| Description | `SNS_UNLINK` Cleanup Task를 재시도한다. User 값 없이 재시도 가능한 provider(Kakao : Server 관리 Key)만 자동 재시도하고, User 값이 필요한 provider(Apple·Google)는 바로 `NEEDS_OPERATOR`로 둔다 (OQ-FEAT-010). |
| Actor / Permission | Server 내부 배경 처리 |
| Input | Cleanup Task ID |
| Output | Task 상태 |
| Flow | 1. Task 조회. 2. 재시도 가능 provider면 `SnsAccountUnlinkPort.unlink` → 성공 `DONE`, 실패 시도 수 +1 (상한 → `NEEDS_OPERATOR` + CleanupTaskExhausted + Audit). |
| EBR Used | EBR-IDENTITY-010 |
| Ports Required | `IdentityCleanupTaskRepository`, `SnsAccountUnlinkPort` |
| Transaction Boundary | 외부 호출은 UoW 밖, 결과 반영 UoW 1개 |
| Events | CleanupTaskExhausted |
| Failure / Exception | 외부 실패는 Task 상태로만 반영 |
| Dependencies | CF-08, CF-09, CF-11 |
| Related Requirements | FR-USER-005, FR-USER-006 |
| Related Use Cases | UC-USER-002 E1 |
| Related Scenarios | SCN-ERR-USER-003 |
| Priority | Must |
| Acceptance Criteria | ① Kakao 실패 10회 → `NEEDS_OPERATOR`. ② 성공 → `DONE`. |

### ABR-IDENTITY-018 미인증 Account 정리 (ExpireUnverifiedAccounts)

| 항목 | 내용 |
|---|---|
| Layer | ABR |
| Application / Module | backend / identity |
| Description | 생성 후 7일 지난 `PENDING_VERIFICATION` Account를 제거한다 (주기 1시간, WA-47). Account Deletion Record는 남기지 않는다 (SEC-AUTHN-015). |
| Actor / Permission | Server 내부 배경 처리 |
| Input | 현재 시각, 처리 건수 상한 |
| Output | 제거 건수 |
| Flow | 1. `AccountRepository.findPendingVerificationCreatedBefore(now − 7일, limit)`. 2. Account별 Email Link 삭제 → Account 제거 → UnverifiedAccountExpired → AccountDeletionRequested와 같은 Purge Job은 만들지 않음(데이터 없음), 기본 Goal 삭제는 profile이 UnverifiedAccountExpired 구독으로 처리 (ABR-PROFILE-005). 3. Audit. |
| EBR Used | EBR-IDENTITY-005 |
| Ports Required | `AccountRepository`, `EmailLinkRepository` |
| Transaction Boundary | Account 1건 = UoW 1개 |
| Events | UnverifiedAccountExpired |
| Failure / Exception | 실패 건은 다음 주기에 다시 처리 |
| Dependencies | CF-06, CF-09, CF-11 |
| Related Requirements | FR-AUTH-006, FR-AUTH-009 |
| Related Use Cases | UC-AUTH-002 |
| Related Scenarios | SCN-COM-AUTH-002 |
| Priority | Must |
| Acceptance Criteria | ① 7일 1초 지난 미인증 Account 제거. ② `ACTIVE` Account는 제외. |

### ABR-IDENTITY-019 만료 인증 기록 정리 (PurgeExpiredCredentials)

| 항목 | 내용 |
|---|---|
| Layer | ABR |
| Application / Module | backend / identity |
| Description | 끝난 지 30일 지난 Login Session, 7일 지난 Email Link, 만료된 SNS 가입 Ticket·재인증 결과·사용한 SNS 인증 결과 기록을 지운다 (주기 1시간). |
| Actor / Permission | Server 내부 배경 처리 |
| Input | 현재 시각 |
| Output | 삭제 건수 |
| Flow | Repository별 `deleteEndedBefore` / `deleteCreatedBefore` / `deleteExpiredBefore` 호출 (건수 상한 반복). |
| EBR Used | EBR-IDENTITY-006, 007, 009, 011 |
| Ports Required | `LoginSessionRepository`, `EmailLinkRepository`, `SnsRegistrationTicketRepository`, `UsedSnsCredentialRepository`, `ReauthenticationGrantRepository` |
| Transaction Boundary | Repository 묶음별 UoW |
| Events | 없음 |
| Failure / Exception | 다음 주기 재처리 |
| Dependencies | CF-06, CF-11 |
| Related Requirements | FR-AUTH-015 (보관 기한, SEC-SESS-006) |
| Related Use Cases | UC-AUTH-010 |
| Related Scenarios | SCN-COM-AUTH-006 |
| Priority | Must |
| Acceptance Criteria | ① 종료 31일 Session 삭제, 29일 유지. ② 만료 Ticket 삭제. |

### ABR-IDENTITY-020 Web 계정 삭제 요청 (RequestAccountDeletionOnWeb)

| 항목 | 내용 |
|---|---|
| Layer | ABR |
| Application / Module | backend / identity |
| Description | App 밖 계정 삭제 경로 중 Email Login Account 부분 (WA-57, WA-62, Google Play 정책). Email·비밀번호로 로그인(본인 확인) 후 최종 확인으로 ABR-IDENTITY-015와 같은 확정 처리를 한다. SNS Account 경로는 ABR-IDENTITY-022 ~ 024 (WA-62). |
| Actor / Permission | User (Web, Email·비밀번호로 본인 확인) |
| Input | Email, 비밀번호, 최종 확인 |
| Output | 접수 결과 |
| Flow | 1. ABR-IDENTITY-006 2 ~ 4단계와 같은 확인(잠금·실패 수 포함, Login Session 발급 없음). 2. 최종 확인. 3. ABR-IDENTITY-015 3 ~ 7단계 수행(재인증 결과 대신 1단계 확인 결과 사용). |
| EBR Used | EBR-IDENTITY-003, 005, 006, 008, 010 |
| Ports Required | `AccountRepository`, `PasswordHasherPort`, `LoginSessionRepository`, `AccountDeletionRecordRepository` |
| Transaction Boundary | 3단계 UoW 1개 |
| Events | AccountDeletionRequested |
| Failure / Exception | `INVALID_CREDENTIALS`, `LOGIN_ATTEMPTS_EXCEEDED`, `EMAIL_NOT_VERIFIED`, `DELETION_NOT_CONFIRMED` |
| Dependencies | CF-06, CF-09, CF-11, CF-12 |
| Related Requirements | FR-USER-003, FR-USER-004 (RG-01, WA-57, WA-62) |
| Related Use Cases | UC-USER-002 |
| Related Scenarios | SCN-COM-USER-002 |
| Priority | Must (WA-62, 기능 21-11) |
| Acceptance Criteria | ① 맞는 Email·비밀번호 + 확인 → `DELETING`. ② 틀린 비밀번호 → 응답 구분 없음. |

### ABR-IDENTITY-021 동의 문서 조회 (GetConsentDocuments)

| 항목 | 내용 |
|---|---|
| Layer | ABR |
| Application / Module | backend / identity |
| Description | 가입 화면이 보여 줄 필수 동의 문서(종류, 현재 버전, 문서 위치)를 돌려준다. 문서 버전은 설정값 (AS-FEAT-014). |
| Actor / Permission | User (인증 전 허용) |
| Input | 없음 |
| Output | 문서 목록 |
| Flow | `ConsentDocumentCatalogPort.currentRequiredDocuments()` |
| EBR Used | EBR-IDENTITY-004 |
| Ports Required | `ConsentDocumentCatalogPort` |
| Transaction Boundary | 없음 |
| Events | 없음 |
| Failure / Exception | 없음 |
| Dependencies | CF-01 |
| Related Requirements | FR-AUTH-003, FR-AUTH-005 |
| Related Use Cases | UC-AUTH-001 A1, UC-AUTH-002 |
| Related Scenarios | SCN-ERR-AUTH-004 |
| Priority | Must |
| Acceptance Criteria | ① 설정한 버전이 그대로 반환된다. |

### ABR-IDENTITY-022 Web SNS 본인 확인 시작 (StartWebSnsVerification, WA-62)

| 항목 | 내용 |
|---|---|
| Layer | ABR |
| Application / Module | backend / identity |
| Description | Web 계정 삭제 페이지에서 SNS Account 사용자가 provider를 고르면, Web SNS 확인 State를 만들고 provider 로그인 화면 주소를 돌려준다. |
| Actor / Permission | User (Web, 비로그인) |
| Input | provider(`GOOGLE` / `KAKAO` / `APPLE`), Browser 결합 값 |
| Output | provider 인가 주소(state·nonce 포함), State 만료 시각 |
| Flow | 1. provider 허용 확인 (Web은 3개 모두). 2. `CredentialGeneratorPort`로 State 값·nonce 생성. 3. Web SNS 확인 State 저장(EBR-IDENTITY-012 ②). 4. `SnsAuthorizationCodePort.authorization_url(provider, state, nonce, redirect)` 반환. |
| EBR Used | EBR-IDENTITY-012 |
| Ports Required | `WebSnsVerificationRepository`, `CredentialGeneratorPort`, `SnsAuthorizationCodePort` |
| Transaction Boundary | 3단계 UoW 1개 |
| Events | 없음 |
| Failure / Exception | `UNSUPPORTED_LOGIN_METHOD`(알 수 없는 provider), `SERVICE_TEMPORARILY_UNAVAILABLE` |
| Dependencies | CF-01, CF-06, CF-07, CF-12 |
| Related Requirements | FR-USER-003 (WA-62) |
| Related Use Cases | UC-USER-002 (App 밖 경로) |
| Related Scenarios | SCN-COM-USER-002 (Web 변형) |
| Priority | Must |
| Acceptance Criteria | ① 시작마다 새 State, 이전 State는 영향 없음. ② 인가 주소에 state·nonce가 포함된다. |

### ABR-IDENTITY-023 Web SNS 본인 확인 완료 (CompleteWebSnsVerification, WA-62)

| 항목 | 내용 |
|---|---|
| Layer | ABR |
| Application / Module | backend / identity |
| Description | provider가 돌려준 인가 결과(code, state)로 ID Token을 받아 본인을 확인하고, 같은 SNS Login Method의 `ACTIVE` Account가 있으면 Web 삭제 확인 결과를 발급한다. |
| Actor / Permission | User (Web, SNS 인가 결과 소지) |
| Input | provider, code, state, Browser 결합 값 |
| Output | 대상 Account 요약(Login Method, 가입일 — 삭제 확인 화면용) + Web 삭제 확인 결과(값, 만료 5분) / "연결된 Account 없음" / 진행 중 |
| Flow | 1. State 조회·사용 처리(1회, Browser 결합 확인). 2. `SnsAuthorizationCodePort.exchange(provider, code)` → ID Token + 연결 해제용 값 (Transaction 밖). 3. `SnsTokenVerifierPort.verify` + EBR-IDENTITY-002(nonce = State의 nonce, audience = Web Client ID). 4. `UsedSnsCredentialRepository.mark_used`. 5. `AccountRepository.find_by_login_method(provider, subject)`. 6. `ACTIVE` → Web 삭제 확인 결과 생성(연결 해제용 값 암호화, EBR-IDENTITY-012 ④⑤) → 저장. `DELETING` → 진행 중 결과. 없음 → 연결 없음 결과(연결 해제용 값 즉시 폐기). 7. Audit(재인증 성공·실패, AUDIT-AUTH-012). |
| EBR Used | EBR-IDENTITY-002, 005, 012 |
| Ports Required | `WebSnsVerificationRepository`, `SnsAuthorizationCodePort`, `SnsTokenVerifierPort`, `UsedSnsCredentialRepository`, `AccountRepository`, `CredentialGeneratorPort` |
| Transaction Boundary | 1단계 UoW, 2·3단계 외부 호출은 Transaction 밖, 4 ~ 6단계 UoW 1개 |
| Events | 없음 |
| Failure / Exception | `WEB_VERIFICATION_INVALID`(State), `INVALID_SNS_CREDENTIAL`, `SNS_PROVIDER_UNAVAILABLE`, User가 provider 화면에서 취소 → 취소 안내 |
| Dependencies | CF-06, CF-07, CF-08, CF-09, CF-12 |
| Related Requirements | FR-USER-003, FR-USER-005 (WA-62) |
| Related Use Cases | UC-USER-002 (App 밖 경로) |
| Related Scenarios | SCN-COM-USER-002 (Web 변형), SCN-ERR-USER-004 |
| Priority | Must |
| Acceptance Criteria | ① 다른 Browser의 Callback → `WEB_VERIFICATION_INVALID`. ② Kakao로 가입한 Account → 확인 결과 발급, Account 상태 변화 없음. ③ 같은 code 재사용 → 거부. ④ 연결 없음일 때 연결 해제용 값이 저장되지 않는다. |

### ABR-IDENTITY-024 Web SNS Account 삭제 요청 접수 (RequestSnsAccountDeletionOnWeb, WA-62)

| 항목 | 내용 |
|---|---|
| Layer | ABR |
| Application / Module | backend / identity |
| Description | Web 삭제 확인 화면에서 최종 확인을 받으면 삭제 요청을 접수하고 App 삭제와 같은 확정 처리(`DELETING` → 배경 삭제)를 한다. 이후 처리는 Server가 한다 (WA-62). |
| Actor / Permission | User (Web, Web 삭제 확인 결과 소지) |
| Input | Web 삭제 확인 결과 값, Browser 결합 값, 최종 확인 |
| Output | 접수 결과(진행 중) |
| Flow | 1. 최종 확인 판정. 2. Web 삭제 확인 결과 소비(1회, 5분, Browser 결합). 3. ABR-IDENTITY-015 3 ~ 7단계 수행(Account `DELETING`, 모든 Session `REVOKED(ACCOUNT_DELETED)`, Deletion Record, AccountDeletionConfirmed, Audit). 4. Commit 후 보관해 둔 연결 해제용 값으로 `SnsAccountUnlinkPort.unlink` 시도 → 실패 시 Cleanup Task (ABR-IDENTITY-015와 같음). 5. 연결 해제용 값 삭제. |
| EBR Used | EBR-IDENTITY-005, 006, 010, 012 |
| Ports Required | `ReauthenticationGrantRepository`(Web 확인 결과 보관), `AccountRepository`, `LoginSessionRepository`, `AccountDeletionRecordRepository`, `SnsAccountUnlinkPort`, `IdentityCleanupTaskRepository` |
| Transaction Boundary | 2 ~ 3단계 UoW 1개, 4단계 Commit 후 |
| Events | AccountDeletionRequested, AccountDeletionConfirmed |
| Failure / Exception | `DELETION_NOT_CONFIRMED`, `REAUTHENTICATION_REQUIRED`(확인 결과 없음·만료·사용됨), 이미 `DELETING` → 진행 중 결과 |
| Dependencies | CF-06, CF-08, CF-09, CF-11 |
| Related Requirements | FR-USER-003 ~ 006 (WA-62) |
| Related Use Cases | UC-USER-002 (App 밖 경로) |
| Related Scenarios | SCN-COM-USER-002 (Web 변형), SCN-ERR-USER-003, 004 |
| Priority | Must |
| Acceptance Criteria | ① 확인 후 → `DELETING`, 기존 App Session 무효. ② 5분 지난 확인 결과 → `REAUTHENTICATION_REQUIRED`, 상태 변화 없음. ③ 연결 해제 실패 → 삭제는 진행, Cleanup Task 생성. |

### ABR-IDENTITY-025 약관·처리방침 재동의 (RenewConsent, WA-64)

| 항목 | 내용 |
|---|---|
| Layer | ABR |
| Application / Module | backend / identity |
| Description | 재동의가 필요한 Account가 바뀐 필수 문서에 다시 동의하면 Consent 이력을 추가하고 기능 제한을 푼다 (WA-64, SEC-PRIV-003 ④). |
| Actor / Permission | User (로그인, 재동의 필요 상태에서도 허용되는 `ESSENTIAL` 기능) |
| Input | `RequesterContext`, 동의 항목(문서 종류, 버전, 동의 여부) |
| Output | 재동의 필요 여부(false), 동의한 문서·버전 |
| Flow | 1. Account 조회(행 잠금). 2. `ConsentDocumentCatalogPort.current_required_documents`. 3. EBR-IDENTITY-013 ③ 판정. 4. Consent 이력 추가 → 저장. 5. Audit(AUDIT-USER-005). |
| EBR Used | EBR-IDENTITY-004, 013 |
| Ports Required | `AccountRepository`, `ConsentDocumentCatalogPort` |
| Transaction Boundary | 1 ~ 5단계 UoW 1개 |
| Events | 없음 (Audit만) |
| Failure / Exception | `CONSENT_REQUIRED`(누락·버전 불일치), 재동의 불필요 상태 → 성공과 같은 결과(멱등) |
| Dependencies | CF-04, CF-06, CF-09 |
| Related Requirements | FR-AUTH-003, FR-AUTH-005 (WA-64) |
| Related Use Cases | UC-AUTH-010 (App 시작 시 확인) |
| Related Scenarios | SCN-MOBILE-AUTH-003 (재동의 변형) |
| Priority | Must |
| Acceptance Criteria | ① 바뀐 처리방침 현재 버전 동의 → 재동의 불필요, 이후 식사 기록 요청 허용. ② 이전 버전으로 동의 → `CONSENT_REQUIRED`. ③ 이전 동의 기록이 남는다. |

## 2. mobile Client Use Case

mobile ABR은 화면 흐름을 조율하고 Port(`AuthApiPort`, `SnsSignInPort`, `SessionStorePort`(CF-04), `Clock`)로 외부를 부른다. 위치 `lib/application/identity/`.

- 공통 항목 : Layer = ABR, Application / Module = mobile / identity, Actor / Permission = User, Transaction Boundary = 없음 (Server가 결정), Events = 없음, Dependencies = CF-03(오류 코드 → `ApplicationError`), CF-04(Session 보관·갱신), CF-10(문구). Input / Output은 각 Flow의 화면 입력과 Port 결과다.

| ID | Use Case | Flow 요약 | EBR Used | Ports Required | Failure / Exception 처리 | Related Requirements | Related Use Cases / Scenarios | Priority | Acceptance Criteria |
|---|---|---|---|---|---|---|---|---|---|
| ABR-IDENTITY-101 | SNS Login 흐름 | 1. OS별 버튼(EBR-IDENTITY-101). 2. nonce 생성 → `SnsSignInPort.signIn(provider, nonce)`. 3. `AuthApiPort.loginWithSns`. 4-a. 로그인 → `SessionStorePort.save`. 4-b. 가입 필요 → 동의 화면 → `AuthApiPort.registerSns(ticket, consents)` → 저장 | EBR-IDENTITY-101 | `SnsSignInPort`, `AuthApiPort`, `SessionStorePort` | 취소 → 로그인 화면 유지(SCN-ERR-AUTH-001), `SNS_PROVIDER_UNAVAILABLE` → 재시도 안내, `INVALID_SNS_CREDENTIAL`(Ticket 만료) → SNS 로그인부터 다시 | FR-AUTH-001 ~ 004 | UC-AUTH-001 / SCN-MOBILE-AUTH-001, SCN-ERR-AUTH-001 ~ 004 | Must | ① 동의 거부 시 Account 생성 요청을 보내지 않는다. ② 성공 시 Credential이 보안 저장소에만 저장된다. |
| ABR-IDENTITY-102 | Email Sign Up 흐름 (재발송 포함) | 입력 사전 검증 → `AuthApiPort.signUpWithEmail` → "인증 메일 확인" 안내(존재 여부 무관) → 재발송 `resendVerificationMail` | EBR-IDENTITY-101 | `AuthApiPort` | 필드 오류 표시, `EMAIL_REQUEST_RATE_LIMITED` → 대기 안내, `MAIL_SEND_FAILED` → 재발송 안내 | FR-AUTH-005 ~ 007 | UC-AUTH-002 / SCN-COM-AUTH-002, SCN-ERR-AUTH-005, 006, 014 | Must | ① 이미 가입된 Email도 같은 안내 화면. |
| ABR-IDENTITY-103 | Email Login 흐름 | `AuthApiPort.loginWithEmail` → 저장 → 홈 | EBR-IDENTITY-101 | `AuthApiPort`, `SessionStorePort` | `INVALID_CREDENTIALS` → 일반 실패 문구, `EMAIL_NOT_VERIFIED` → 인증 안내 + 재발송, `LOGIN_ATTEMPTS_EXCEEDED` → 대기 안내 | FR-AUTH-008, 009 | UC-AUTH-003 / SCN-COM-AUTH-003, SCN-ERR-AUTH-007, 008 | Must | ① 실패 사유를 구분해 보여 주지 않는다(미인증 제외). |
| ABR-IDENTITY-104 | 비밀번호 재설정 흐름 | 요청 `requestPasswordReset` → Link 열림(ABR-IDENTITY-105) → 새 비밀번호 `resetPassword` → 로그인 화면 (자동 로그인 없음) | EBR-IDENTITY-101 | `AuthApiPort` | `EMAIL_LINK_INVALID` → "유효하지 않은 Link, 다시 요청" | FR-AUTH-010, 011 | UC-AUTH-004 / SCN-COM-AUTH-004, SCN-ERR-AUTH-009, 013 | Must | ① 재설정 후 기기 Session이 있으면 지우고 로그인 화면. |
| ABR-IDENTITY-105 | Email Link 처리 | Deep Link 수신 → `inspectEmailLink` → 인증 Link : `verifyEmail` → 완료 안내 / 재설정 Link : 새 비밀번호 화면. 현재 로그인 상태를 바꾸지 않는다 (SEC-AUTHN-011) | - | `AuthApiPort` | `EMAIL_LINK_INVALID` → 무효 안내 | FR-AUTH-006, 012 | UC-AUTH-002, 004 / SCN-MOBILE-AUTH-002 | Must | ① 다른 Account로 로그인된 상태에서 인증 Link → 대상만 인증, 현재 로그인 유지. |
| ABR-IDENTITY-106 | App 시작·Foreground Session 확인 | 1. App 호환 확인(CF-12 `app-compatibility`). 2. `SessionStorePort.load` 없으면 로그인 화면. 3. `AuthApiPort.getMyAccount` (만료 시 CF-04 Interceptor가 1회 갱신). 4. 실패 → 기기 정보 삭제 → 로그인 화면 | EBR-INTAKE-101(날짜 갱신 연계) | `AuthApiPort`, `SessionStorePort`, `Clock` | `UNSUPPORTED_APP_VERSION` → 업데이트 화면, `AUTHENTICATION_REQUIRED` → 로그인 화면 | FR-AUTH-014 ~ 017, FR-COM-003 | UC-AUTH-010 / SCN-MOBILE-AUTH-003, SCN-ERR-AUTH-012, SCN-ERR-SYSTEM-004 | Must | ① 삭제된 Account Session → 기기 정보 삭제 후 로그인 화면, 삭제 사실 문구 없음. |
| ABR-IDENTITY-107 | Logout | `AuthApiPort.logout` (실패해도) → `SessionStorePort.clear` → 로그인 화면 (SEC-SESS-004 ①) | - | `AuthApiPort`, `SessionStorePort` | Network 실패 → 기기 정보만 삭제 | FR-AUTH-013 | UC-AUTH-005 / SCN-COM-AUTH-005 | Must | ① Network 단절에서도 기기 Credential이 지워진다. |
| ABR-IDENTITY-108 | Account Deletion 흐름 | 삭제 대상·복구 불가 안내 → 재인증(비밀번호 또는 `SnsSignInPort`) → `reauthenticate` → 최종 확인 → `confirmAccountDeletion` → `SessionStorePort.clear` + 기기 User 데이터 삭제 → 완료 안내 → 로그인 화면 | - | `AuthApiPort`, `SnsSignInPort`, `SessionStorePort` | `REAUTHENTICATION_REQUIRED` → 재인증 다시, 취소 → 변경 없음, Network 실패 → 삭제 시작 안 됨 안내 | FR-USER-003 ~ 005 | UC-USER-002 / SCN-COM-USER-002, SCN-ERR-USER-004 | Must | ① 최종 확인 전 취소 시 Server 요청 없음. ② 완료 후 기기에 Credential 없음. |
| ABR-IDENTITY-109 | 약관·처리방침 재동의 흐름 (WA-64) | App 시작·Foreground(ABR-IDENTITY-106)에서 `get_my_account` 결과 `consentRenewalRequired` 또는 아무 요청의 `CONSENT_RENEWAL_REQUIRED` → 재동의 화면(바뀐 문서 보기 `get_consent_documents`) → 동의 `renew_consent` → 원래 화면 / 거부 → Logout 또는 Account Deletion 선택만 제공 | - | `AuthApiPort` | `CONSENT_REQUIRED` → 동의 다시, Network 실패 → 재시도 (제한 상태 유지) | FR-AUTH-003 (WA-64) | UC-AUTH-010 / SCN-MOBILE-AUTH-003 | Must | ① 재동의 전에는 홈·식사 기록 화면으로 갈 수 없다. ② 거부해도 Account Deletion은 할 수 있다. |

## 3. Port 정의 (identity Module)

| Port | Method (조회 조건 포함) | 정의 ABR | 비고 |
|---|---|---|---|
| `AccountRepository` | `find_by_id(account_id)`, `find_by_login_method(provider, subject)`, `find_email_account_by_normalized_email(normalized_email)`, `find_pending_verification_created_before(cutoff, limit)`, `add(account)`, `save(account)`, `remove(account_id)` | 001 ~ 008, 013 ~ 016, 018, 020 | Login Method·정규화 Email 유일 (Database 제약 후보) |
| `LoginSessionRepository` | `find_by_access_credential_hash(hash)` (Account 상태 포함), `find_by_refresh_credential_hash_for_update(hash)` (현재·직전 값), `find_by_id(session_id)`, `add(session)`, `save(session)`, `revoke_all_by_account(account_id, reason, now)`, `delete_by_account(account_id)`, `delete_ended_before(cutoff, limit)` | 001, 002, 006, 008, 010 ~ 012, 015, 016, 019 | |
| `EmailLinkRepository` | `find_by_link_hash(hash)`, `supersede_issued(account_id, purpose, now)`, `mark_used_if_issued(link_id, now) -> bool`, `add(link)`, `delete_by_account(account_id)`, `delete_created_before(cutoff, limit)` | 003 ~ 005, 007 ~ 009, 016, 018, 019 | 조건부 변경 (동시 1회) |
| `AccountDeletionRecordRepository` | `add(record)`, `exists_by_account_id(account_id)` | 015, 020 | Backup 복구 후 재삭제 입력 (WA-40) |
| `ReauthenticationGrantRepository` | `add(grant)`, `consume(grant_hash, session_id, now) -> Grant \| None`, `consume_web(grant_hash, browser_binding_hash, now) -> Grant \| None` (Web 삭제 확인 결과, 암호화된 연결 해제용 값 포함), `delete_by_account(account_id)`, `delete_expired_before(cutoff)` | 014 ~ 016, 019, 023, 024 | Web 확인 결과도 같은 저장소 (session 대신 Browser 결합) |
| `WebSnsVerificationRepository` | `add(state)`, `consume(state_hash, browser_binding_hash, now) -> State \| None`, `delete_expired_before(cutoff)` | 022, 023, 019 | EBR-IDENTITY-012 |
| `SnsAuthorizationCodePort` | `authorization_url(provider, state, nonce, redirect_uri) -> URL`, `exchange(provider, code, redirect_uri) -> (id_token, unlink_value \| None)` | 022, 023 | 외부 (Web 로그인) |
| `SnsRegistrationTicketRepository` | `add(ticket)`, `consume(ticket_hash, now) -> Ticket \| None`, `delete_expired_before(cutoff)` | 001, 002, 019 | AS-FEAT-004 |
| `UsedSnsCredentialRepository` | `mark_used(provider, credential_id, expires_at) -> bool` (이미 있으면 false), `delete_expired_before(cutoff)` | 001, 014, 019 | SEC-AUTHN-003 재사용 금지 |
| `IdentityCleanupTaskRepository` | `add(task)`, `find_by_id(task_id)`, `save(task)`, `find_needs_operator(limit)` | 015, 017 | |
| `SnsTokenVerifierPort` | `verify(provider, id_token) -> SnsClaims` (서명·형식 검증, 내용 판정은 EBR) | 001, 014 | 외부 |
| `SnsAccountUnlinkPort` | `unlink(provider, subject, unlink_value \| None) -> UnlinkResult`, `is_retryable_without_user_value(provider) -> bool` | 015, 017 | 외부 |
| `MailSenderPort` | `send_verification_mail(to, link)`, `send_password_reset_mail(to, link)`, `send_already_registered_notice(to)`, `send_password_changed_notice(to)` | 003, 004, 007, 008 | 외부, 본문은 Gateway Template |
| `PasswordHasherPort` | `hash(password)`, `verify(password, hash) -> bool`, `needs_rehash(hash) -> bool`, `dummy_verify()` | 003, 006, 008, 014, 020 | |
| `PasswordDenyListPort` | `contains(password) -> bool` | 003, 008 | SEC-AUTHN-006 ⑤ (Should) |
| `CredentialGeneratorPort` | `new_secret() -> (value, hash)`, `hash_of(value) -> hash` | 001 ~ 011, 014, 015 | Keyed Hash (SI-08, SI-09) |
| `ConsentDocumentCatalogPort` | `current_required_documents() -> [ConsentDocument(type, version, reconsentFromVersion)]` | 001, 002, 010, 013, 021, 025 | 설정값 |
| `AuthApiPort` (mobile) | `login_with_sns`, `register_sns`, `sign_up_with_email`, `resend_verification_mail`, `verify_email`, `login_with_email`, `request_password_reset`, `reset_password`, `inspect_email_link`, `get_consent_documents`, `get_my_account`, `renew_consent`, `logout`, `reauthenticate`, `confirm_account_deletion` | 101 ~ 109 | |
| `SnsSignInPort` (mobile) | `sign_in(provider, nonce) -> SnsSignInResult(id_token, unlink_value?)`, `sign_out(provider)` | 101, 108 | |
