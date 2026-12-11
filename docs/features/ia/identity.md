# IA — identity

- 작성 : TASK-00000008 (2026-12-12)
- 입력 : [abr/identity.md](../abr/identity.md), [api-catalog.md](../api-catalog.md), [authentication.md](../../security/authentication.md), [api-security.md](../../security/api-security.md), [common-foundation.md](../../architecture/common-foundation.md)
- 위치 : backend `bapsimlog/interface/identity/` (Controller·Schema·Job Handler), `bapsimlog/infrastructure/identity/` (Gateway). mobile `lib/interface/identity/` (Presenter·Gateway)
- IA는 형식 변환과 연결만 한다. 비즈니스 판단(상태·기한·한도)은 ABR / EBR에 있다.
- 공통 처리(모든 Controller) : 인증 Middleware(CF-04)가 `RequesterContext`를 만든다. 요청 Schema 검증 실패 → `VALIDATION_FAILED`(CF-05), Application 오류 → Problem Details(CF-03). 응답 `Cache-Control: no-store`. 비밀번호·Credential·ID Token·Link 값은 Log·Audit에 남기지 않는다 (CF-02 Mask 대상).
- Gateway의 Data Mapping은 Domain 속성 기준이다. Table·Column·Index는 Database 설계(TASK-00000010)에서 확정한다.

## 1. backend Inbound

### IA-IDENTITY-001 SNS Login Controller

| 항목 | 내용 |
|---|---|
| Layer | IA |
| Application / Module | backend / identity |
| Direction / Type | Inbound / Controller (+ Mapper) |
| Description | SNS Login·SNS 가입 완료 API 요청을 ABR 입력으로 바꾸고 결과를 응답 DTO로 바꾼다. |
| Actor / Permission | User (인증 전 허용 요청) |
| Calls ABR | ABR-IDENTITY-001, ABR-IDENTITY-002 |
| Endpoint | `POST /api/v1/auth/sns-logins`, `POST /api/v1/auth/sns-registrations` |
| Input | **sns-logins** : `provider` 필수, `GOOGLE` / `KAKAO` / `APPLE` · `idToken` 필수, 1 ~ 8,192자 문자열 · `nonce` 필수, 22 ~ 128자 base64url. Header `X-App-Platform`(기기 OS). **sns-registrations** : `registrationTicket` 필수, 43자 base64url · `consents` 필수, 1 ~ 5개 배열 `{documentType: TERMS_OF_SERVICE / PRIVACY_POLICY, version: 1 ~ 20자, agreed: true}` · `ageConfirmed` 필수 boolean(만 14세 이상) · Header `X-Time-Zone` 필수 |
| Output | sns-logins 200 : `{result: "LOGGED_IN", session: LoginSessionResponse}` 또는 `{result: "REGISTRATION_REQUIRED", registrationTicket, ticketExpiresAt, consentDocuments[]}`. sns-registrations 201 : `LoginSessionResponse` |
| Data Mapping | Body + `X-App-Platform` → `LoginWithSnsCommand(provider, id_token, nonce, device_os)`. Body + `X-Time-Zone` → `RegisterSnsAccountCommand(ticket, consents, age_confirmed, time_zone)`. 결과 Login Session → `LoginSessionResponse`(Credential 원문은 응답에만, 저장은 Hash). `agreed: false`는 Schema에서 받지만 판정은 EBR-IDENTITY-004 |
| Error Mapping | `UNSUPPORTED_LOGIN_METHOD` → 422, `INVALID_SNS_CREDENTIAL`(검증 실패·재사용·Ticket 무효) → 401, `SNS_PROVIDER_UNAVAILABLE` → 503 + `Retry-After`, `CONSENT_REQUIRED`(동의·나이) → 422, `ACCOUNT_DELETED` → 401 `AUTHENTICATION_REQUIRED`, `ACCOUNT_ALREADY_EXISTS`(Ticket 처리 중 경합) → 기존 Account 로그인 결과로 수렴(200, 비노출) |
| Dependencies | CF-03, CF-04(인증 전 허용 목록), CF-05, CF-12(출처 단위 제한) |
| Related Requirements | FR-AUTH-001 ~ 004 |
| Related Use Cases / Scenarios | UC-AUTH-001 / SCN-COM-AUTH-001, SCN-BACKEND-AUTH-001, SCN-ERR-AUTH-002, 003 |
| Priority | Must |
| Acceptance Criteria | ① 알 수 없는 필드 포함 → 422 `VALIDATION_FAILED`. ② 응답 Body에 SNS Email·subject가 없다. ③ 오류 응답에 ID Token 값이 없다. |

### IA-IDENTITY-002 Email Auth Controller

| 항목 | 내용 |
|---|---|
| Layer | IA |
| Application / Module | backend / identity |
| Direction / Type | Inbound / Controller (+ Mapper) |
| Description | Email Sign Up·인증 메일 재발송·Email 인증·Email Login·비밀번호 재설정 요청·새 비밀번호 설정·Email Link 확인 API. |
| Actor / Permission | User (인증 전 허용 요청) |
| Calls ABR | ABR-IDENTITY-003 ~ 009 |
| Endpoint | api-catalog.md 2.1절 3 ~ 9번 |
| Input | `email` : 필수, 1 ~ 254자 문자열 (정규화·형식 판정은 EBR-IDENTITY-003) · `password` / `newPassword` : 필수, 1 ~ 256자 문자열 (길이 8 ~ 64 판정은 EBR, Schema 상한은 처리 비용 방어용) · `consents`, `ageConfirmed` : sign-up 필수 (IA-IDENTITY-001과 같음) · `linkValue` : 필수, 43자 base64url · `X-Time-Zone` : sign-up 필수 |
| Output | sign-ups / verification-mails / password-reset-mails : 202 `{accepted: true}` (존재 여부와 무관하게 같은 응답) · email-verifications : 200 `{result: "VERIFIED"}` · email-logins : 200 `LoginSessionResponse` · password-resets : 204 · email-link-inspections : 200 `{purpose: EMAIL_VERIFICATION / PASSWORD_RESET, maskedEmail}` |
| Data Mapping | Body → `SignUpWithEmailCommand(email, password, consents, age_confirmed, time_zone)`, `ResendVerificationMailCommand(email)`, `VerifyEmailCommand(link_value)`, `LoginWithEmailCommand(email, password, device_os)`, `RequestPasswordResetCommand(email)`, `ResetPasswordCommand(link_value, new_password)`, `InspectEmailLinkCommand(link_value)`. `maskedEmail` = 로컬부 앞 2자 + `***` + `@도메인` (Mapper) |
| Error Mapping | `INVALID_EMAIL_FORMAT` 422, `PASSWORD_POLICY_VIOLATION` 422, `CONSENT_REQUIRED` 422, `EMAIL_REQUEST_RATE_LIMITED` 429 + `retryAfterSeconds`, `MAIL_SEND_FAILED` 503, `EMAIL_LINK_INVALID` 422, `INVALID_CREDENTIALS` 401, `EMAIL_NOT_VERIFIED` 403, `LOGIN_ATTEMPTS_EXCEEDED` 429 + `retryAfterSeconds`, `ACCOUNT_DELETED` → 401 `INVALID_CREDENTIALS`(Email Login은 원인 구분 안 함), `EMAIL_ALREADY_REGISTERED` → 202 (비노출) |
| Dependencies | CF-03, CF-04, CF-05, CF-12 |
| Related Requirements | FR-AUTH-005 ~ 012 |
| Related Use Cases / Scenarios | UC-AUTH-002 ~ 004 / SCN-COM-AUTH-002 ~ 004, SCN-ERR-AUTH-005 ~ 009, 013, 014 |
| Priority | Must |
| Acceptance Criteria | ① 가입된 Email·새 Email sign-up 응답의 상태 코드·Body가 같다. ② 없는 Email·틀린 비밀번호 로그인 응답이 같다. ③ password-resets 성공 응답에 Login Session이 없다. |

### IA-IDENTITY-003 Login Session Controller · Session Authenticator Adapter

| 항목 | 내용 |
|---|---|
| Layer | IA |
| Application / Module | backend / identity |
| Direction / Type | Inbound / Controller + CF-04 `SessionAuthenticator` 구현(Adapter) |
| Description | 갱신·Logout API와, 인증 Middleware(CF-04)가 부르는 요청 인증 Adapter. |
| Actor / Permission | 갱신 : User (갱신 Credential 소지) / Logout : 인증된 User / Authenticator : 모든 인증 필요 요청 |
| Calls ABR | ABR-IDENTITY-010(Authenticator), 011, 012 |
| Endpoint | `POST /api/v1/login-sessions/refresh`, `DELETE /api/v1/login-sessions/current` |
| Input | refresh : `refreshCredential` 필수, 43자 base64url. Authenticator : `Authorization: Bearer <43자>` (다른 형식 → 인증 실패) |
| Output | refresh 200 `LoginSessionResponse`, Logout 204. Authenticator → `RequesterContext(account_id, session_id, login_method)` |
| Data Mapping | Header 값 → `AuthenticateRequestQuery(access_credential)` → `RequesterContext`. Body → `RefreshLoginSessionCommand(refresh_credential)`. Logout → `LogoutCommand(session_id from RequesterContext)` |
| Error Mapping | `SESSION_EXPIRED` 401, `SESSION_REVOKED`·`ACCOUNT_DELETED`·Credential 없음·형식 오류 → 401 `AUTHENTICATION_REQUIRED`, 갱신 기한 경과·재사용 감지 → 401 `AUTHENTICATION_REQUIRED`, `CONSENT_RENEWAL_REQUIRED` → 403 + `details.documents` (WA-64) |
| 기능 분류 (WA-64) | 각 Route에 기능 분류를 붙여 Authenticator에 넘긴다. `ESSENTIAL` = api-catalog.md 10 ~ 15번, 40번(재동의), 그 밖 인증 필요 API = `NORMAL`. 분류 표는 api-catalog.md 2.7절 |
| Dependencies | CF-03, CF-04, CF-12 |
| Related Requirements | FR-AUTH-013 ~ 017 |
| Related Use Cases / Scenarios | UC-AUTH-005, UC-AUTH-010 / SCN-COM-AUTH-005, 006, SCN-ERR-AUTH-011, 012 |
| Priority | Must |
| Acceptance Criteria | ① 만료 사용 Credential → 401 `SESSION_EXPIRED`, 무효 Session → 401 `AUTHENTICATION_REQUIRED` (두 응답 외 구분 정보 없음). ② Logout 후 같은 Credential → 401. |

### IA-IDENTITY-004 Account Controller

| 항목 | 내용 |
|---|---|
| Layer | IA |
| Application / Module | backend / identity |
| Direction / Type | Inbound / Controller (+ Mapper) |
| Description | 내 Account 조회, Account Deletion 재인증·확정 API. |
| Actor / Permission | 인증된 User / Account Read Own, Account Delete Own |
| Calls ABR | ABR-IDENTITY-013, 014, 015, 025 |
| Endpoint | `GET /api/v1/accounts/me`, `POST /api/v1/accounts/me/reauthentications`, `POST /api/v1/accounts/me/deletion`, `POST /api/v1/accounts/me/consents` (WA-64) |
| Input | reauthentications : `method` 필수 `PASSWORD` / `SNS` · `password` (PASSWORD일 때 필수, 1 ~ 256자) · `provider`, `idToken`, `nonce` (SNS일 때 필수, IA-IDENTITY-001 형식). deletion : `reauthenticationGrant` 필수 43자 · `confirmed` 필수 `true` · `snsUnlinkValue` 선택 1 ~ 4,096자 (SNS 재인증에서 받은 연결 해제용 값, 장기 저장 금지 SEC-PRIV-007). consents : `consents` 필수 1 ~ 5개 `{documentType, version 1 ~ 20자, agreed: true}` |
| Output | me 200 `{accountId, loginMethod: EMAIL / GOOGLE / KAKAO / APPLE, maskedEmail(Email Account만), status: ACTIVE, createdAt}` · reauthentications 200 `{reauthenticationGrant, expiresAt}` · deletion 202 `{status: "DELETING"}` (이미 진행 중도 202 같은 Body) · me 응답에 `consentRenewalRequired` boolean, `pendingConsentDocuments[]`(documentType, version, title, url) 추가 · consents 200 `{consentRenewalRequired: false}` |
| Data Mapping | `RequesterContext` + Body → `ReauthenticateCommand`, `ConfirmAccountDeletionCommand(grant, confirmed, sns_unlink_value)`. Account → `MyAccountResponse` (SNS subject·Hash·동의 기록은 응답하지 않음) |
| Error Mapping | `REAUTHENTICATION_REQUIRED` 401, `INVALID_CREDENTIALS` 401, `LOGIN_ATTEMPTS_EXCEEDED` 429, `INVALID_SNS_CREDENTIAL` 401, `SNS_PROVIDER_UNAVAILABLE` 503, `DELETION_NOT_CONFIRMED` 422, `ACCOUNT_DELETION_IN_PROGRESS` → 202, `CONSENT_REQUIRED` 422(consents) |
| Dependencies | CF-03, CF-04, CF-05, CF-09 |
| Related Requirements | FR-AUTH-014, FR-USER-003 ~ 005, FR-AUTH-003(재동의, WA-64) |
| Related Use Cases / Scenarios | UC-USER-002, UC-AUTH-010 / SCN-COM-USER-002, SCN-ERR-USER-004 |
| Priority | Must |
| Acceptance Criteria | ① 다른 Session에서 받은 재인증 결과로 deletion → 401 `REAUTHENTICATION_REQUIRED`. ② `snsUnlinkValue`가 Log·Database에 남지 않는다. |

### IA-IDENTITY-005 Consent Document Controller

| 항목 | 내용 |
|---|---|
| Layer | IA |
| Application / Module | backend / identity |
| Direction / Type | Inbound / Controller |
| Calls ABR | ABR-IDENTITY-021 |
| Endpoint | `GET /api/v1/consent-documents` (인증 전 허용) |
| Input | 없음 (Query 없음, 목록 전체 = 필수 문서 2개, Paging 없음) |
| Output | 200 `{documents: [{documentType, version, title, url}]}` (`url` = `/web/legal/{documentType}` 절대 주소) |
| Data Mapping | `ConsentDocument` → DTO, 정렬 `TERMS_OF_SERVICE`, `PRIVACY_POLICY` 순 고정 |
| Error Mapping | 설정 누락 → 500 `INTERNAL_ERROR` (기동 시 CF-01 검증으로 예방) |
| Dependencies | CF-01, CF-03 |
| Related Requirements / UC | FR-AUTH-003, 005 / UC-AUTH-001, 002 |
| Priority / Acceptance Criteria | Must / ① 설정 버전이 바뀌면 응답 `version`이 바뀐다. |

### IA-IDENTITY-006 Web 안내 페이지 Controller / ViewModel

| 항목 | 내용 |
|---|---|
| Layer | IA |
| Application / Module | backend / identity |
| Direction / Type | Inbound / Controller + Presenter(ViewModel → Server 렌더링 HTML) |
| Description | App이 없는 기기에서 Email Link를 처리하고, Web 계정 삭제 요청과 약관 문서를 보여 준다 (FR-AUTH-012, WA-26, WA-41). |
| Actor / Permission | Link 소지자 / 비로그인 User |
| Calls ABR | ABR-IDENTITY-009(GET 확인), 005(인증 완료), 008(새 비밀번호), 020(Email Account Web 삭제 요청), 021(약관). SNS Account Web 삭제는 IA-IDENTITY-021 |
| Endpoint | api-catalog.md 2.6절 W1 ~ W7 (W5 페이지는 Email 로그인 Form과 SNS 선택 버튼(Google·Kakao·Apple)을 함께 보여 준다, WA-62) |
| Input | `token` Query 43자(GET), Form `linkValue` 43자 + `csrfToken`(POST), `newPassword`·`newPasswordConfirm` 1 ~ 256자, Web 삭제 Form `email` 1 ~ 254자·`password`·`confirmed`, `documentType` Path `terms-of-service` / `privacy-policy` |
| Output | HTML (한국어, CF-10). 결과 화면 : 완료 / Link 무효 / 다시 요청 안내 / App 열기 안내. GET은 상태를 바꾸지 않는다 |
| Data Mapping | Form → ABR Command (IA-IDENTITY-002와 같은 Command). ABR 결과 → `WebPageViewModel(title, messageKey, actionLink)`. Email은 마스킹 표시 |
| Error Mapping | `EMAIL_LINK_INVALID` → 무효 안내 페이지(200), `PASSWORD_POLICY_VIOLATION` → Form 재표시 + 필드 문구, CSRF 불일치 → 400 안내, `INVALID_CREDENTIALS`·`EMAIL_NOT_VERIFIED`·`LOGIN_ATTEMPTS_EXCEEDED` → 같은 일반 실패 문구, 그 밖 → 일시 오류 페이지 |
| Dependencies | CF-03, CF-05, CF-10, CF-12, FD-IDENTITY-003 |
| Related Requirements | FR-AUTH-006, 011, 012, FR-USER-003(Web 요청, Should), FR-AUTH-003 |
| Related Use Cases / Scenarios | UC-AUTH-002, 004, UC-USER-002 / SCN-COM-AUTH-002, 004, SCN-ERR-AUTH-009, 013 |
| Priority | Must (W5·W6 포함, WA-62) |
| Acceptance Criteria | ① GET W1만 호출되면 Email 인증 상태가 그대로다. ② 응답 Header `Referrer-Policy: no-referrer`, `Cache-Control: no-store`, `Content-Security-Policy`(외부 Script 없음). ③ 페이지에 Link 값이 Hidden Form 외 위치에 없다. |

### IA-IDENTITY-007 identity Job Handler

| 항목 | 내용 |
|---|---|
| Layer | IA |
| Application / Module | backend / identity |
| Direction / Type | Inbound / Controller (Background Job·주기 작업 → ABR) |
| Calls ABR | ABR-IDENTITY-016(`identity.account_deletion.complete`), 017(`identity.sns_unlink.retry`), 018(주기 `identity.unverified_account.expire`, 1시간), 019(주기 `identity.credential.purge`, 1시간) |
| Input | Job Payload : `accountId` UUID 또는 `cleanupTaskId` UUID. 주기 작업 : 처리 상한 `limit`(설정값, 기본 500) |
| Output | Job 결과 `SUCCEEDED` / `RETRY`(지수 대기) / `FAILED` |
| Data Mapping | Payload → Command. 다른 Module의 `AccountDataPurged` 수신 → ABR-IDENTITY-016 재평가 |
| Error Mapping | 일시 오류(`SERVICE_TEMPORARILY_UNAVAILABLE`, SNS 장애) → `RETRY`, 10회 상한 도달 → `FAILED` + `CLEANUP_RETRY_EXHAUSTED` Audit / 운영 Log |
| Dependencies | CF-02, CF-09, CF-11 |
| Related Requirements / UC | FR-AUTH-006(미인증 정리), FR-USER-004 ~ 006 / UC-USER-002, UC-AUTH-002 |
| Priority / Acceptance Criteria | Must / ① 같은 Job 2회 실행해도 결과가 같다(멱등). |

### IA-IDENTITY-021 Web SNS 본인 확인 · 삭제 요청 Controller (WA-62)

| 항목 | 내용 |
|---|---|
| Layer | IA |
| Application / Module | backend / identity |
| Direction / Type | Inbound / Controller + Presenter(ViewModel → Server 렌더링 HTML) |
| Description | Web 계정 삭제 페이지에서 SNS Account 사용자의 provider 로그인 시작·Callback·최종 확인을 처리한다. |
| Actor / Permission | User (Web, 비로그인 → SNS 본인 확인) |
| Calls ABR | ABR-IDENTITY-022, 023, 024 |
| Endpoint | api-catalog.md 2.6절 W8 ~ W11 |
| Input | W8 Path `provider` = `google` / `kakao` / `apple`. W9·W10 Callback : `code` 1 ~ 2,048자, `state` 43자, `error`(provider 취소) 선택 — Google·Kakao는 Query(GET), Apple은 `form_post`(POST). W11 Form : `deletionConfirmation` 43자(Web 삭제 확인 결과) + `confirmed=true` + `csrfToken`. Browser 결합 값은 `__Host-` 접두 Cookie(Secure, HttpOnly, SameSite=Lax, 10분)로만 받는다 |
| Output | W8 302 → provider 인가 주소. W9·W10 → 삭제 확인 HTML(대상 Login Method·가입일, 삭제 대상·복구 불가 안내, 최종 확인 Form) / 연결 없음 / 진행 중 / 다시 시도 페이지. W11 → 접수 완료 HTML |
| Data Mapping | Path·Query·Form → `StartWebSnsVerificationCommand(provider, browser_binding)`, `CompleteWebSnsVerificationCommand(provider, code, state, browser_binding)`, `RequestSnsAccountDeletionOnWebCommand(confirmation, browser_binding, confirmed)`. 결과 → `WebPageViewModel`. Callback 주소는 설정 `PUBLIC_BASE_URL` 기준 고정 값(요청 Header로 만들지 않음, SEC-APP-009) |
| Error Mapping | `WEB_VERIFICATION_INVALID`·provider `error` → "다시 시도" 페이지(200), `INVALID_SNS_CREDENTIAL` → 같은 페이지, `SNS_PROVIDER_UNAVAILABLE` → 일시 오류 페이지(503), `REAUTHENTICATION_REQUIRED` → "확인 시간이 지났습니다, 처음부터" 페이지, `DELETION_NOT_CONFIRMED` → Form 재표시, CSRF 불일치 → 400 안내 |
| Dependencies | CF-03, CF-05, CF-10, CF-12, FD-IDENTITY-003, FD-IDENTITY-006 |
| Related Requirements | FR-USER-003 ~ 005 (WA-62) |
| Related Use Cases / Scenarios | UC-USER-002 (App 밖 경로) / SCN-COM-USER-002 (Web 변형) |
| Priority | Must |
| Acceptance Criteria | ① 응답 Header `Referrer-Policy: no-referrer`, `Cache-Control: no-store`, CSP. ② code·state·연결 해제용 값이 Log·HTML에 남지 않는다. ③ W8을 다른 사이트에서 유도해도 Cookie 없는 Callback은 거부된다. |

## 2. backend Outbound (Gateway)

- 공통 항목 : Layer = IA, Application / Module = backend / identity, Direction = Outbound, Type = Gateway, Dependencies = CF-06(UoW Session 공유), CF-08(외부 호출 기록), Priority = Must(017의 Deny List 부분은 Should). Repository Gateway의 공통 Error Mapping : Database 연결·Timeout → `SERVICE_TEMPORARILY_UNAVAILABLE`, 유일 제약 위반 → ABR이 정한 Domain 오류(아래 표).

| ID | 이름 | Implements Port | Data Mapping (Domain 속성) | Error Mapping | FD | Acceptance Criteria |
|---|---|---|---|---|---|---|
| IA-IDENTITY-008 | Account Gateway | `AccountRepository` | Account : `accountId`, `status`(`PENDING_VERIFICATION` / `ACTIVE` / `DELETING`), `loginMethod`(type, provider, subject), `email`(원문, 정규화 값 — Email Account만), `passwordHash`, `emailVerifiedAt`, `consents[]`(documentType, version, agreedAt), `ageConfirmedAt`, `createdAt`, `deletionRequestedAt`. 조회 조건 : ID / (provider, subject) / 정규화 Email / 상태 + 생성 시각 | (provider, subject) 또는 정규화 Email 유일 위반 → `ACCOUNT_ALREADY_EXISTS` | FD-IDENTITY-005 | 정규화 Email 대소문자만 다른 2건 저장 시도 → 두 번째 실패 |
| IA-IDENTITY-009 | Login Session Gateway | `LoginSessionRepository` | `sessionId`, `accountId`, `accessCredentialHash`, `expiresAt`, `refreshCredentialHash`, `previousRefreshCredentialHash`, `renewableUntil`, `status`, `revokedReason`, `deviceOs`, `createdAt`, `lastRenewedAt`, `endedAt`. 인증 조회는 Account 상태를 함께 읽는다 | - | FD-IDENTITY-005 | 갱신 조회가 행 잠금으로 동시 갱신 1건만 성공 |
| IA-IDENTITY-010 | Email Link Gateway | `EmailLinkRepository` | `linkId`, `accountId`, `purpose`, `linkHash`, `status`(`ISSUED` / `USED` / `SUPERSEDED`), `expiresAt`, `createdAt`, `usedAt`. `mark_used_if_issued`는 조건부 변경 결과 행 수로 bool | - | FD-IDENTITY-005 | 동시 2회 사용 → 1건만 true |
| IA-IDENTITY-011 | Account Deletion Record Gateway | `AccountDeletionRecordRepository` | `accountId`, `deletedAt`(이 2개만, BR-USER-010) | 중복 → 무시(멱등) | FD-IDENTITY-005 | 1년 경과 정리는 CF 보관 작업 (dependencies.md 4.4절) |
| IA-IDENTITY-012 | Reauthentication Grant Gateway | `ReauthenticationGrantRepository` | `grantHash`, `accountId`, `sessionId`(App) 또는 `browserBindingHash`(Web, WA-62), `encryptedUnlinkValue`(Web만, 최대 5분, CF-01 암호 Key), `expiresAt`, `usedAt`. `consume`·`consume_web`은 조건(미사용·기한 전·같은 Session / 같은 Browser) 변경, 사용 시 `encryptedUnlinkValue` 비움 | - | FD-IDENTITY-005 | 2회 consume → 두 번째 None |
| IA-IDENTITY-013 | Identity Cleanup Task Gateway | `IdentityCleanupTaskRepository` | `taskId`, `kind`(`SNS_UNLINK`), `accountRef`(provider, subject — 연결 해제에 필요한 최소 값), `status`(`PENDING` / `DONE` / `NEEDS_OPERATOR`), `attempts`, `nextAttemptAt`, `lastErrorCode` | - | FD-IDENTITY-005 | Account 제거 후에도 Task가 남는다 |
| IA-IDENTITY-014 | SNS Account Unlink Gateway (ACL) | `SnsAccountUnlinkPort` | provider별 해제 API 형식 ↔ `UnlinkResult(DONE / RETRYABLE / PERMANENT_FAILURE)`. Kakao : Admin Key로 subject 해제(재시도 가능). Apple : `snsUnlinkValue`(authorization code) → Token 교환 → revoke. Google : 받은 값이 있으면 revoke(권장, SEC-PRIV-007). Timeout 10초 | HTTP 5xx·Timeout → `RETRYABLE`, 4xx(무효 값) → `PERMANENT_FAILURE` (Domain 오류로 올리지 않음, 삭제를 막지 않음) | FD-IDENTITY-001 | Fake Gateway로 3종 결과 재현 |
| IA-IDENTITY-015 | SNS Registration Ticket · Used SNS Credential Gateway | `SnsRegistrationTicketRepository`, `UsedSnsCredentialRepository` | Ticket : `ticketHash`, `provider`, `subject`, `expiresAt`, `usedAt`. 사용 기록 : (`provider`, `credentialId`(jti 또는 Token Hash)), `expiresAt` | 사용 기록 유일 위반 → `mark_used` false | FD-IDENTITY-005 | 같은 Token 동시 2회 → 1건만 true |
| IA-IDENTITY-016 | SNS Token Verifier Gateway (ACL) | `SnsTokenVerifierPort` | ID Token → `SnsClaims(issuer, audience, subject, expiresAt, nonce, credentialId)`. 공개 Key(JWKS) 조회·Cache(설정 기간), 서명 알고리즘 허용 목록. Kakao는 OIDC ID Token 사용 | 서명·형식 오류 → `INVALID_SNS_CREDENTIAL`, Key 조회 실패·Timeout(5초) → `SNS_PROVIDER_UNAVAILABLE` | FD-IDENTITY-001 | 만료 Key·다른 audience Token → 내용 판정은 EBR에서 실패 |
| IA-IDENTITY-017 | Password Hasher · Deny List Gateway | `PasswordHasherPort`, `PasswordDenyListPort` | 비밀번호 → Hash 문자열(알고리즘·Parameter 포함 형식). `dummy_verify`는 고정 Hash로 같은 비용 계산. Deny List는 배포 파일(정규화 소문자 집합) 조회 | Hash 형식 오류 → `INTERNAL_ERROR` | FD-IDENTITY-004 | Parameter 변경 후 `needs_rehash` true |
| IA-IDENTITY-018 | Credential Generator Gateway | `CredentialGeneratorPort` | 32 Byte 난수 → base64url 43자 값, Hash = 비밀 Key 기반 Keyed Hash (SI-08, SI-09). Key는 설정(CF-01 비밀 값) | Key 없음 → 기동 실패(CF-01) | FD-IDENTITY-005 (CF-01) | 같은 값 → 같은 Hash, Key 다르면 다른 Hash |
| IA-IDENTITY-019 | Mail Sender Gateway | `MailSenderPort` | 용도별 메일 Template(제목·본문, 한국어) + Link URL(`{공개 Base URL}/web/email-verification?token=…`). 발신자·SMTP 설정은 CF-01 | SMTP 연결·인증 실패·Timeout(10초) → `MAIL_SEND_FAILED` | FD-IDENTITY-002 | Link 값이 Log에 남지 않는다 |
| IA-IDENTITY-022 | Web SNS Verification State Gateway | `WebSnsVerificationRepository` | `stateHash`, `provider`, `nonce`, `browserBindingHash`, `expiresAt`(10분), `usedAt`. `consume`은 조건부 변경 | - | FD-IDENTITY-005 | 동시 2회 Callback → 1건만 성공 |
| IA-IDENTITY-023 | SNS Authorization Code Gateway (ACL) | `SnsAuthorizationCodePort` | provider별 Web 인가 주소 생성(scope `openid`만, state·nonce, 고정 redirect URI, Apple `response_mode=form_post`) · code → Token 교환(Client Secret / Apple Client Secret JWT) → `(id_token, unlink_value)`. unlink_value : Google access token, Kakao access token, Apple refresh token. Timeout 10초 | 교환 4xx → `INVALID_SNS_CREDENTIAL`, 5xx·Timeout → `SNS_PROVIDER_UNAVAILABLE` | FD-IDENTITY-006 | Fake Gateway로 성공·취소·장애 재현 |
| IA-IDENTITY-020 | Consent Document Catalog Gateway | `ConsentDocumentCatalogPort` | 설정값(CF-01) `consent.documents[]` → `ConsentDocument(documentType, version, reconsentFromVersion, title)` (AS-FEAT-014, WA-64 : 중요 변경 시 운영자가 `reconsentFromVersion`을 새 버전으로 올림) | 설정 누락 → 기동 실패 | FD-IDENTITY-003 | 설정 파일 변경 + 재시작으로 버전이 바뀐다 |

## 3. mobile

- 공통 항목 : Layer = IA, Application / Module = mobile / identity, Dependencies = CF-03(Problem Details → `ApplicationError`), CF-04(dio Interceptor·Session 보관), CF-10(오류 코드 → 문구 Key), Priority = Must. Presenter는 Riverpod Notifier가 ABR 결과를 화면 State로 바꾸고, 화면 입력을 ABR 호출로 바꾼다.

| ID | 이름 | Direction / Type | Calls ABR / Implements Port | Data Mapping | Error Mapping | FD | Related (FR / UC / SCN) | Acceptance Criteria |
|---|---|---|---|---|---|---|---|---|
| IA-IDENTITY-101 | 로그인 Presenter | Inbound / Presenter | ABR-IDENTITY-101, 103 | 로그인 화면 State(OS별 버튼 목록, 입력 Email, 진행 중, 오류 문구 Key, 가입 동의 단계). 동의 화면 입력 → consents 배열 | `ApplicationError.code` → 문구 Key (api-catalog.md 4.6절), SNS 취소 → 오류 없음 | FD-IDENTITY-101 | FR-AUTH-001 ~ 004, 008, 009 / UC-AUTH-001, 003 / SCN-MOBILE-AUTH-001 | Android에서 Apple 버튼이 없다 |
| IA-IDENTITY-102 | 가입 · 비밀번호 재설정 Presenter | Inbound / Presenter | ABR-IDENTITY-102, 104 | 가입 Form State(Email, 비밀번호, 확인, 동의, 14세), 재발송 대기 초(`retryAfterSeconds`), 새 비밀번호 Form | `fieldErrors` → 필드별 문구, 429 → 남은 초 표시 | FD-IDENTITY-101 | FR-AUTH-005 ~ 007, 010, 011 / UC-AUTH-002, 004 | 이미 가입된 Email도 같은 완료 화면 |
| IA-IDENTITY-103 | Email Link Presenter | Inbound / Controller(Deep Link) + Presenter | ABR-IDENTITY-105 | Deep Link URI(`/web/email-verification?token=`, `/web/password-reset?token=`) → `linkValue` 추출 → ABR. 결과 → 완료·무효·새 비밀번호 화면 Route | 형식 불일치 URI → 무효 안내 | FD-IDENTITY-103 | FR-AUTH-006, 012 / UC-AUTH-002, 004 / SCN-MOBILE-AUTH-002 | Link 값이 화면 Route 기록(History)·Log에 남지 않는다 |
| IA-IDENTITY-104 | Account · Session Presenter | Inbound / Presenter | ABR-IDENTITY-106, 107, 108 | 시작 State(확인 중 / 로그인 필요 / 업데이트 필요 / 진입), 설정 화면 Account 정보, 삭제 단계 State(안내 → 재인증 → 최종 확인 → 완료) | `AUTHENTICATION_REQUIRED` → 로그인 Route, `UNSUPPORTED_APP_VERSION` → 업데이트 Route | FD-IDENTITY-101 | FR-AUTH-013 ~ 017, FR-USER-003 ~ 005 / UC-AUTH-005, 010, UC-USER-002 | 삭제 완료 후 뒤로 가기로 이전 화면이 열리지 않는다 |
| IA-IDENTITY-107 | 재동의 Presenter (WA-64) | Inbound / Presenter | ABR-IDENTITY-109 | 재동의 화면 State(바뀐 문서 목록·보기 Link, 문서별 동의 Check, 거부 시 Logout / Account Deletion 선택). `CONSENT_RENEWAL_REQUIRED` 응답은 CF-04 Interceptor가 재동의 Route로 보낸다 | `CONSENT_REQUIRED` → 동의 다시 | FD-IDENTITY-101 | FR-AUTH-003 / UC-AUTH-010 / SCN-MOBILE-AUTH-003 | 재동의 Route에서 뒤로 가기로 홈에 갈 수 없다 |
| IA-IDENTITY-105 | Auth API Gateway | Outbound / Gateway (+ DTO Mapper) | `AuthApiPort` | Port Method ↔ api-catalog.md 2.1절 1 ~ 15번, 40번 요청·응답 DTO. 공통 Header(`X-App-Version`, `X-App-Platform`, `X-Time-Zone`)는 CF-04 Interceptor가 붙인다. `LoginSessionResponse` → `SessionStorePort` 저장 형식 | HTTP 오류 → Problem Details `code` → `ApplicationError`, Network·Timeout(15초) → `NetworkError` | FD-IDENTITY-101 (dio, CF-04) | 전체 identity API | 계약 테스트 : DTO가 `openapi.json`과 일치 |
| IA-IDENTITY-106 | SNS Sign-In Gateway | Outbound / Gateway | `SnsSignInPort` | provider SDK 결과 → `SnsSignInResult(idToken, unlinkValue?)` (Apple : authorization code를 `unlinkValue`로), nonce 전달(Apple은 SHA-256 값 전달), `sign_out` → SDK Session 정리 | 사용자 취소 → `SignInCancelled`, SDK 오류·Network → `SnsSignInFailed` | FD-IDENTITY-102 (-ANDROID / -IOS) | FR-AUTH-001, 002, FR-USER-003 / UC-AUTH-001, UC-USER-002 | 취소 시 서버 호출이 없다 |
