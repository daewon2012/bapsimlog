# EBR — identity (Identity & Account, BC-01)

- 작성 : TASK-00000008 (2026-12-12)
- 기준 : [aggregates.md](../../domain/aggregates.md) AG-01 ~ 04, AG-09, [business-rules.md](../../domain/business-rules.md) BR-AUTH-*, BR-USER-004 ~ 011, [state-transition.md](../../domain/state-transition.md) 1 ~ 3절, [authentication.md](../../security/authentication.md) SEC-AUTHN-*, SEC-SESS-*
- 수치는 WA-51(보안 제안값 채택)에 따라 `docs/security/` 값을 쓰고, 운영 중 바뀔 수 있는 값은 설정값으로 주입받는다 (EBR은 값을 인자로 받음).
- 위치 : backend `bapsimlog/domain/identity/`, mobile `lib/domain/identity/` (101번대)

## EBR-IDENTITY-001 Login Method 규칙

| 항목 | 내용 |
|---|---|
| Layer | EBR |
| Application / Module | backend / identity |
| Description | Login Method(provider + 외부 식별자) Value Object와 기기 OS별 허용 provider 판정. |
| Actor / Permission | User (로그인 전) |
| Input | provider(`GOOGLE`/`APPLE`/`KAKAO`/`EMAIL`), 기기 OS(`ANDROID`/`IOS`), 외부 식별자 |
| Output | Login Method |
| Failure / Exception | OS에서 허용하지 않는 provider → `UNSUPPORTED_LOGIN_METHOD` |
| Dependencies | 없음 |
| Rules | ① Android : Google·Kakao·Email, iOS : Google·Apple·Kakao·Email (BR-AUTH-001, WA-27). ② Account마다 Login Method는 정확히 1개 (BR-AUTH-004). ③ 같은 Login Method는 최대 1개 Account에 연결 (BR-AUTH-003) — 유일성은 ABR이 Repository 조회 + 저장소 유일 제약으로 보장한다. ④ SNS Account 식별은 provider별 고유 식별자로만 하고 SNS가 준 Email을 쓰지 않는다 (SEC-AUTHN-004, WA-23). |
| Related Requirements | FR-AUTH-001, FR-AUTH-004 |
| Related Use Cases | UC-AUTH-001 |
| Related Scenarios | SCN-COM-AUTH-001, SCN-MOBILE-AUTH-001 |
| Priority | Must |
| Acceptance Criteria | ① (ANDROID, APPLE) → `UNSUPPORTED_LOGIN_METHOD`. ② (IOS, APPLE) 허용. ③ provider 목록 밖 값 → `UNSUPPORTED_LOGIN_METHOD`. |

## EBR-IDENTITY-002 SNS 인증 결과 판정

| 항목 | 내용 |
|---|---|
| Layer | EBR |
| Application / Module | backend / identity |
| Description | 서명 검증을 통과한 SNS 인증 결과의 내용(발급자, 대상, 만료, 1회용 값)이 밥심로그용으로 유효한지 판정한다. 서명·Key 처리는 IA Gateway(IA-IDENTITY-016) 소관이다. |
| Actor / Permission | User (로그인 전) |
| Input | SNS 인증 결과 내용(issuer, audience, subject, expiresAt, nonce), 기대값(provider별 issuer·허용 audience 목록, 요청 nonce), 현재 시각 |
| Output | 검증된 SNS Identity (provider, subject) |
| Failure / Exception | 위반 → `INVALID_SNS_CREDENTIAL` (Account·Login Session 변경 없음) |
| Dependencies | EBR-IDENTITY-001 |
| Rules | ① issuer = provider 발급자, audience ∈ 밥심로그 Client ID 목록, expiresAt > now, nonce 일치(provider 지원 시) (BR-AUTH-002, SEC-AUTHN-003 ① ~ ⑤). ② 같은 인증 결과의 재사용 금지 — "이미 사용" 여부는 ABR이 사용 기록 Port로 확인한다. |
| Related Requirements | FR-AUTH-002 |
| Related Use Cases | UC-AUTH-001, UC-USER-002 (재인증) |
| Related Scenarios | SCN-BACKEND-AUTH-001, SCN-ERR-AUTH-003 |
| Priority | Must |
| Acceptance Criteria | ① 만료된 결과 → `INVALID_SNS_CREDENTIAL`. ② 다른 App audience → 위반. ③ nonce 불일치 → 위반. ④ 모두 맞으면 (provider, subject) 반환. |

## EBR-IDENTITY-003 Email Address · 비밀번호 규칙

| 항목 | 내용 |
|---|---|
| Layer | EBR |
| Application / Module | backend / identity |
| Description | Email Address Value Object(정규화·형식)와 비밀번호 규칙 판정. 비밀번호 Hash는 ABR Port(`PasswordHasherPort`)가 한다. |
| Actor / Permission | User |
| Input | Email 문자열, 비밀번호 문자열, 거부 목록 포함 여부(ABR이 Port로 확인해 전달) |
| Output | Email Address(표시값, 비교용 정규화 값), 비밀번호 규칙 통과 여부 |
| Failure / Exception | `INVALID_EMAIL_FORMAT`, `PASSWORD_POLICY_VIOLATION` |
| Dependencies | 없음 |
| Rules | ① Email : 앞뒤 공백 제거, 비교는 소문자 정규화 값, 최대 254자, `로컬부@도메인`(도메인에 `.` 1개 이상), 제어 문자 금지 (BR-AUTH-006, SEC-AUTHN-005). ② Email Login Account 사이 Email 유일 (BR-AUTH-005) — 유일성 확인은 ABR. ③ 비밀번호 8 ~ 64자, 문자 종류 강제 없음, 공백·Unicode 허용, Email과 같으면 거부, 거부 목록 포함 시 거부 (BR-AUTH-007, SEC-AUTHN-006, WA-51). ④ 비밀번호 원문은 EBR 객체에 보관하지 않는다 (판정 후 버림). |
| Related Requirements | FR-AUTH-005, FR-AUTH-008, FR-AUTH-011 |
| Related Use Cases | UC-AUTH-002, UC-AUTH-003, UC-AUTH-004 |
| Related Scenarios | SCN-ERR-AUTH-006 |
| Priority | Must |
| Acceptance Criteria | ① " User@Example.com " → 정규화 값 "user@example.com". ② 7자 비밀번호 → `PASSWORD_POLICY_VIOLATION`. ③ 255자 Email → `INVALID_EMAIL_FORMAT`. ④ Email과 같은 비밀번호 → 위반. |

## EBR-IDENTITY-004 Consent · 가입 조건

| 항목 | 내용 |
|---|---|
| Layer | EBR |
| Application / Module | backend / identity |
| Description | 가입 시 필수 동의(서비스 이용약관, 개인정보 처리방침(외부 AI 전송·국외 이전 포함)) 와 만 14세 이상 확인을 판정하고 Consent Value Object를 만든다. |
| Actor / Permission | User (가입 전) |
| Input | 동의 항목별 (문서 종류, 문서 버전, 동의 여부), 만 14세 이상 확인 여부, 현재 필수 문서 버전 목록, 현재 시각 |
| Output | Consent 목록 (문서 종류, 버전, 동의 시각) |
| Failure / Exception | 필수 동의 누락·버전 불일치·만 14세 확인 없음 → `CONSENT_REQUIRED` |
| Dependencies | 없음 |
| Rules | ① 필수 문서 모두 현재 버전으로 동의해야 Account를 만든다 (BR-AUTH-008, SEC-PRIV-003). ② 만 14세 이상 확인이 true여야 한다 (WA-53, RG-02). ③ 동의 시각·문서 버전을 남긴다. ④ 선택 동의 항목은 현재 없다. |
| Related Requirements | FR-AUTH-003, FR-AUTH-005 |
| Related Use Cases | UC-AUTH-001 A1, UC-AUTH-002 |
| Related Scenarios | SCN-ERR-AUTH-004 |
| Priority | Must |
| Acceptance Criteria | ① 개인정보 처리방침 미동의 → `CONSENT_REQUIRED`. ② 이전 버전 문서 동의 → `CONSENT_REQUIRED`. ③ 만 14세 확인 false → `CONSENT_REQUIRED`. |

## EBR-IDENTITY-005 Account Aggregate (상태 전이)

| 항목 | 내용 |
|---|---|
| Layer | EBR |
| Application / Module | backend / identity |
| Description | Account(AG-01)의 생성·인증·비밀번호 변경·삭제 확정·제거 상태 전이와 Event. |
| Actor / Permission | User, Server 내부 배경 처리 |
| Input | Command별 값 (Login Method, Email Address, Password Hash, Consent, 현재 시각) |
| Output | Account (상태 `PENDING_VERIFICATION` / `ACTIVE` / `DELETING`), Domain Event |
| Failure / Exception | `EMAIL_NOT_VERIFIED`(인증 전 로그인), `ACCOUNT_DELETED`(삭제 중·삭제 Account 요청), `ACCOUNT_DELETION_IN_PROGRESS`(삭제 취소·복귀 시도), `CONSENT_REQUIRED` |
| Dependencies | EBR-IDENTITY-001, 003, 004, EBR-SHARED-001 |
| Rules | ① Email Sign Up → `PENDING_VERIFICATION`, SNS 첫 가입 → `ACTIVE` (state-transition 1절). ② `PENDING_VERIFICATION`은 Login Session을 받을 수 없다 (BR-AUTH-009). ③ Email 인증 → `ACTIVE`. ④ 새 비밀번호 설정은 `ACTIVE` Email Login Account에서만, 이전 Hash 교체 (BR-AUTH-021). ⑤ 삭제 확정 `ACTIVE → DELETING`, 이미 `DELETING`이면 상태 변화 없이 진행 중 응답 (BR-USER-006). `DELETING`은 되돌릴 수 없다 (BR-USER-007). ⑥ `DELETING` Account의 로그인·요청은 거부 (BR-AUTH-019). ⑦ 미인증 정리 : 생성 후 7일 경과 `PENDING_VERIFICATION`만 제거 대상 (BR-AUTH-020, WA-47). ⑧ 제거 조건 : 모든 Context 데이터 삭제 완료 (BR-USER-005). ⑨ 재가입은 새 Account ID (BR-USER-011). |
| States | `PENDING_VERIFICATION`, `ACTIVE`, `DELETING`, (제거) |
| Events | AccountRegistered(EV-01), EmailVerified(EV-03), PasswordChanged(EV-05), AccountDeletionRequested(EV-06), AccountDeleted(EV-08), UnverifiedAccountExpired(EV-09) |
| Related Requirements | FR-AUTH-003, 006, 009, 016, FR-USER-003, 004, 006 |
| Related Use Cases | UC-AUTH-001 ~ 004, UC-AUTH-010, UC-USER-002 |
| Related Scenarios | SCN-COM-AUTH-002, SCN-ERR-AUTH-008, SCN-ERR-AUTH-012, SCN-BACKEND-USER-001 |
| Priority | Must |
| Acceptance Criteria | ① `PENDING_VERIFICATION`에 Login Session 발급 판정 → `EMAIL_NOT_VERIFIED`. ② `DELETING`에서 삭제 확정 재요청 → 상태 그대로 + Event 없음. ③ `DELETING → ACTIVE` 시도 → `ACCOUNT_DELETION_IN_PROGRESS`. ④ 생성 7일 + 1초 경과 미인증 Account → 정리 대상 true. |

## EBR-IDENTITY-006 Login Session Aggregate

| 항목 | 내용 |
|---|---|
| Layer | EBR |
| Application / Module | backend / identity |
| Description | 기기별 Login Session(AG-02)의 발급·만료·갱신(Rotation)·무효화 규칙. Credential 값 생성과 Hash는 ABR Port(`CredentialGeneratorPort`)가 하고 EBR은 Hash 값만 가진다. |
| Actor / Permission | User |
| Input | Account ID, 사용 Credential Hash, 갱신 Credential Hash, 현재 시각, 기간 설정값(사용 1시간, 갱신 가능 30일) |
| Output | Login Session (`ACTIVE` / `EXPIRED` / `REVOKED`, revokedReason) |
| Failure / Exception | `SESSION_EXPIRED`(사용 Credential 만료), `AUTHENTICATION_REQUIRED`(갱신 기한 경과), `SESSION_REVOKED`(무효 Session — 외부 응답은 `AUTHENTICATION_REQUIRED`, SEC-API-001) |
| Dependencies | EBR-SHARED-001 |
| Rules | ① 발급은 Account `ACTIVE`일 때만 (SEC-SESS-001). ② `expiresAt` = 발급·갱신 + 1시간, `renewableUntil` = 마지막 로그인·갱신 + 30일, 절대 최대 기간 없음 (SEC-SESS-002, WA-51). ③ 갱신은 `renewableUntil` 전 + 상태 `ACTIVE`/`EXPIRED` + Account `ACTIVE`일 때만, 갱신마다 두 Credential을 새로 만든다 (BR-AUTH-017, SEC-SESS-003 ②⑥). ④ 이미 교체된 갱신 Credential이 오면 그 Session을 `REVOKED(REFRESH_REUSE_DETECTED)` (SEC-SESS-003 ③). ⑤ Logout은 그 Session만 `REVOKED(LOGOUT)` (BR-AUTH-018). ⑥ 비밀번호 재설정 → 같은 Account 모든 Session `REVOKED(PASSWORD_RESET)`, Account Deletion → `REVOKED(ACCOUNT_DELETED)` (SEC-SESS-004). ⑦ 기기 수 상한 없음 (SEC-SESS-005). ⑧ 끝난 Session은 종료 후 30일 뒤 정리 대상 (SEC-SESS-006). |
| States | `ACTIVE`, `EXPIRED`, `REVOKED` |
| Events | 없음 (Audit 대상 사건은 ABR이 기록) |
| Related Requirements | FR-AUTH-013 ~ 017 |
| Related Use Cases | UC-AUTH-005, UC-AUTH-010 |
| Related Scenarios | SCN-COM-AUTH-006, SCN-ERR-AUTH-011 |
| Priority | Must |
| Acceptance Criteria | ① 발급 1시간 1초 후 인증 → `SESSION_EXPIRED`. ② 30일 1초 후 갱신 → `AUTHENTICATION_REQUIRED`. ③ 사용한 갱신 Credential 재제시 → `REVOKED` + 재사용 감지. ④ Logout 후 다른 Session은 `ACTIVE` 유지. |

## EBR-IDENTITY-007 Email Link Aggregate

| 항목 | 내용 |
|---|---|
| Layer | EBR |
| Application / Module | backend / identity |
| Description | Email 인증·비밀번호 재설정 Link(AG-03)의 발급·사용·만료·대체 규칙. |
| Actor / Permission | Link 소지자 |
| Input | Account ID, 용도(`EMAIL_VERIFICATION` / `PASSWORD_RESET`), Link 값 Hash, 현재 시각 |
| Output | Email Link (`ISSUED` / `USED` / `EXPIRED` / `SUPERSEDED`) |
| Failure / Exception | `EMAIL_LINK_INVALID` (만료·사용됨·대체됨·용도 불일치·대상 Account 상태 불일치를 구분하지 않음, SEC-AUTHN-010 ⑦) |
| Dependencies | EBR-SHARED-001 |
| Rules | ① 유효 기간 : 인증 24시간, 재설정 1시간 (SEC-AUTHN-010 ②, WA-51). ② `ISSUED` + 기한 전 + 용도 일치 + 대상 Account 상태 일치(인증 : `PENDING_VERIFICATION`, 재설정 : `ACTIVE` Email Login)일 때만 처리 (BR-AUTH-010). ③ 처리 성공 시 `USED`, 1회만. ④ 같은 Account·같은 용도의 새 Link 발급 시 이전 `ISSUED`는 `SUPERSEDED` (SEC-AUTHN-010 ⑤). ⑤ 재설정 Link는 화면 표시(확인)만으로 `USED`가 되지 않는다 (⑧). ⑥ 재설정 Link는 Email Login Account가 있을 때만 발급, 없어도 응답은 같다 (BR-AUTH-012). ⑦ Link 기록은 7일 후 정리 대상 (data-architecture.md 8절). |
| States | `ISSUED`, `USED`, `EXPIRED`, `SUPERSEDED` |
| Events | EmailVerificationRequested(EV-02), PasswordResetRequested(EV-04) |
| Related Requirements | FR-AUTH-006, 007, 010, 011, 012 |
| Related Use Cases | UC-AUTH-002, UC-AUTH-004 |
| Related Scenarios | SCN-ERR-AUTH-009, SCN-MOBILE-AUTH-002 |
| Priority | Must |
| Acceptance Criteria | ① 재설정 Link 1시간 1초 후 사용 → `EMAIL_LINK_INVALID`. ② 재발송 후 이전 Link 사용 → `EMAIL_LINK_INVALID`. ③ `USED` Link 재사용 → `EMAIL_LINK_INVALID`. ④ 확인(Inspect)만 하면 상태 `ISSUED` 유지. |

## EBR-IDENTITY-008 시도 제한 판정 (메일 발송 · 로그인 실패)

| 항목 | 내용 |
|---|---|
| Layer | EBR |
| Application / Module | backend / identity |
| Description | Email(정규화 값) 단위 메일 발송 제한과 로그인 반복 실패 잠금 판정. 카운터 저장은 CF-12 `RateLimitPort`(Database 기반)가 한다. |
| Actor / Permission | User (로그인 전) |
| Input | 같은 Email·같은 용도의 최근 발송 시각 목록 / 연속 실패 수와 마지막 실패 시각, 현재 시각, 설정값 |
| Output | 허용 여부, 다시 시도 가능 시각 |
| Failure / Exception | `EMAIL_REQUEST_RATE_LIMITED`, `LOGIN_ATTEMPTS_EXCEEDED` |
| Dependencies | 없음 |
| Rules | ① 메일 : 같은 Email·용도로 최소 간격 60초, 1시간 5회, 24시간 10회 (BR-AUTH-011, SEC-AUTHN-012, WA-51). 존재하지 않는 Email도 같은 계산. ② 로그인 : 연속 5회 실패 시 15분 동안 거부, 대기 중 올바른 비밀번호도 실패, 성공·비밀번호 재설정 시 0으로 (BR-AUTH-014, SEC-AUTHN-009). ③ Email Login 실패 응답은 원인을 구분하지 않는다 (BR-AUTH-013). ④ Account Deletion 재인증 실패도 ②와 같은 기준으로 센다 (SEC-AUTHN-014). |
| Related Requirements | FR-AUTH-007, FR-AUTH-008, FR-AUTH-010 |
| Related Use Cases | UC-AUTH-002 A1, UC-AUTH-003, UC-AUTH-004 |
| Related Scenarios | SCN-ERR-AUTH-007, SCN-ERR-AUTH-014 |
| Priority | Must |
| Acceptance Criteria | ① 5회 실패 후 6번째 시도(올바른 비밀번호) → `LOGIN_ATTEMPTS_EXCEEDED`. ② 15분 1초 후 → 허용. ③ 재발송 59초 후 → `EMAIL_REQUEST_RATE_LIMITED`. ④ 1시간 6번째 → 거부. |

## EBR-IDENTITY-009 재인증 결과 (Reauthentication Grant)

| 항목 | 내용 |
|---|---|
| Layer | EBR |
| Application / Module | backend / identity |
| Description | Account Deletion 직전 재인증 성공 결과의 유효성 규칙 (GLOSSARY "재인증"). |
| Actor / Permission | User (로그인 상태) |
| Input | Account ID, Login Session ID, 발급 시각, 현재 시각, (SNS 재인증 시) 검증된 SNS Identity |
| Output | 재인증 결과 (1회용, 만료 시각) |
| Failure / Exception | 만료·사용됨·다른 Session → `REAUTHENTICATION_REQUIRED`, SNS 재인증 subject가 Account Login Method와 다름 → `INVALID_SNS_CREDENTIAL` |
| Dependencies | EBR-IDENTITY-001, 002, 006 |
| Rules | ① 유효 5분, 발급한 Login Session의 Account Deletion 1회에만 사용 (SEC-AUTHN-014, WA-51). ② Email Account는 현재 비밀번호, SNS Account는 같은 provider·subject 재인증 (SEC-AUTHN-014). ③ 사용 후 재사용 불가. |
| Related Requirements | FR-USER-003 |
| Related Use Cases | UC-USER-002 A2 |
| Related Scenarios | SCN-ERR-USER-004 |
| Priority | Must |
| Acceptance Criteria | ① 5분 1초 후 사용 → `REAUTHENTICATION_REQUIRED`. ② 다른 Session에서 사용 → 거부. ③ 다른 Google 계정으로 재인증 → `INVALID_SNS_CREDENTIAL`. |

## EBR-IDENTITY-010 Account Deletion Record · Identity Cleanup Task

| 항목 | 내용 |
|---|---|
| Layer | EBR |
| Application / Module | backend / identity |
| Description | Account Deletion Record(AG-04) 내용 제한과 SNS 연결 해제 실패를 남기는 Cleanup Task(AG-09, 종류 `SNS_UNLINK`)의 재시도 상태 규칙. |
| Actor / Permission | Server 내부 배경 처리, Operator(확인) |
| Input | Account ID, 삭제 일시 / 대상 ID, 작업 종류, 시도 결과, 시도 수 상한(기본 10) |
| Output | Account Deletion Record, Cleanup Task (`PENDING` / `NEEDS_OPERATOR` / `DONE`) |
| Failure / Exception | 개인 데이터 포함 시도 → `PERSONAL_DATA_NOT_ALLOWED`(내부 결함), 상한 도달 → 상태 `NEEDS_OPERATOR` + Event (User 오류 아님) |
| Dependencies | EBR-SHARED-001 |
| Rules | ① Record는 Account ID·삭제 일시만 (BR-USER-010), Account당 1건, 1년 보관 (WA-51). ② SNS 연결 해제 실패는 삭제를 막지 않고 Cleanup Task로 남긴다 (BR-USER-008). ③ 재시도 지수 대기, 10회 상한 후 `NEEDS_OPERATOR` (BR-USER-009, CF-11). ④ `DONE`은 다시 바뀌지 않는다. |
| States | Cleanup Task : `PENDING`, `NEEDS_OPERATOR`, `DONE` |
| Events | CleanupTaskExhausted(EV-20) |
| Related Requirements | FR-USER-005, FR-USER-006 |
| Related Use Cases | UC-USER-002 E1, E2 |
| Related Scenarios | SCN-ERR-USER-002, SCN-ERR-USER-003 |
| Priority | Must |
| Acceptance Criteria | ① Record 생성에 Email을 넘기면 거부. ② 10번째 실패 → `NEEDS_OPERATOR` + CleanupTaskExhausted. ③ `DONE` 후 결과 반영 시도 → 변화 없음. |

## EBR-IDENTITY-011 SNS 가입 Ticket

| 항목 | 내용 |
|---|---|
| Layer | EBR |
| Application / Module | backend / identity |
| Description | 처음 쓰는 SNS 계정이 약관 동의 후 가입을 마칠 때까지, 검증된 SNS Identity를 묶어 두는 1회용 값 규칙. SNS 인증 결과는 재사용할 수 없으므로(SEC-AUTHN-003) 동의 화면 뒤 가입 요청에 이 값을 쓴다 (AS-FEAT-004). |
| Actor / Permission | User (로그인 전) |
| Input | 검증된 SNS Identity(provider, subject), 기기 OS, 발급 시각, 현재 시각 |
| Output | SNS 가입 Ticket (값은 Hash로만 보관, 만료 시각) |
| Failure / Exception | 만료·사용됨·없음 → `INVALID_SNS_CREDENTIAL` (SNS 로그인부터 다시) |
| Dependencies | EBR-IDENTITY-001, 002 |
| Rules | ① 유효 10분, 1회 사용 (AS-FEAT-004). ② Ticket으로 만드는 Account의 Login Method는 Ticket의 (provider, subject)만 쓴다 (Client 값 불신, SEC-AUTHZ-006). ③ 만료 Ticket은 정리 대상. |
| Related Requirements | FR-AUTH-002, FR-AUTH-003 |
| Related Use Cases | UC-AUTH-001 A1 |
| Related Scenarios | SCN-COM-AUTH-001, SCN-ERR-AUTH-004 |
| Priority | Must |
| Acceptance Criteria | ① 10분 1초 후 사용 → `INVALID_SNS_CREDENTIAL`. ② 같은 Ticket 두 번째 사용 → 거부. |

## EBR-IDENTITY-012 Web SNS 본인 확인 · Web 삭제 확인 결과 (WA-62)

| 항목 | 내용 |
|---|---|
| Layer | EBR |
| Application / Module | backend / identity |
| Description | App 밖(Web)에서 SNS Account 사용자가 그 SNS 로그인으로 본인을 확인하고 Account Deletion을 요청하는 흐름의 규칙. 본인 확인 시작 기록(Web SNS 확인 State)과 확인 성공 후 삭제 확정에 쓰는 1회용 Web 삭제 확인 결과로 이루어진다 (WA-62, SEC-PRIV-007 ④). |
| Actor / Permission | User (App 밖, 로그인 상태 없음) |
| Input | provider, State 값 Hash, nonce, Browser 결합 값 Hash, 발급 시각, 현재 시각, 검증된 SNS Identity(provider, subject), 연결 해제용 값(선택) |
| Output | Web SNS 확인 State(유효 10분) / Web 삭제 확인 결과(대상 Account ID, 유효 5분, 연결 해제용 값은 암호화 보관) |
| Failure / Exception | State 없음·만료·사용됨·Browser 결합 불일치 → `WEB_VERIFICATION_INVALID` (Web 안내 페이지 전용 결과, 처음부터 다시). SNS 판정 실패 → `INVALID_SNS_CREDENTIAL`. 확인 결과 없음·만료·사용됨 → `REAUTHENTICATION_REQUIRED` |
| Dependencies | EBR-IDENTITY-001, 002, 005, 009, 010 |
| Rules | ① Web SNS 확인은 provider별 Web Login(Authorization Code) 결과의 ID Token으로만 하고, 판정은 EBR-IDENTITY-002와 같다 (발급자·대상(Web Client ID 포함)·만료·nonce). ② State는 유효 10분·1회 사용이며 시작한 Browser에만 결합된다 (CSRF·Login CSRF 방지, SEC-APP-004). ③ (provider, subject)로 찾은 Account가 `ACTIVE`이고 Login Method가 같을 때만 Web 삭제 확인 결과를 만든다. 없으면 "연결된 Account 없음" 결과(본인 확인을 마친 사용자이므로 존재 비노출 대상 아님). Android에서 Apple 금지 규칙(EBR-IDENTITY-001 ①)은 App 기준이므로 Web에는 적용하지 않는다 — Account의 Login Method와 같기만 하면 된다. ④ Web 삭제 확인 결과는 유효 5분, 1회 사용, 같은 Browser에서만 쓴다. ⑤ 연결 해제용 값(provider Token 등)은 확인 결과와 함께 암호화해 최대 5분만 보관하고, 사용·만료 즉시 지운다 (SEC-PRIV-007 "장기 저장 금지", AS-FEAT-021). ⑥ 삭제 확정 이후 처리는 App 삭제와 같다 (EBR-IDENTITY-005 ⑤, 010). ⑦ 이미 `DELETING`이면 진행 중 결과. |
| States | State : `ISSUED` → `USED` / 만료. 확인 결과 : `ISSUED` → `USED` / 만료 |
| Events | 없음 (삭제 확정 시 AccountDeletionConfirmed는 ABR이 발행) |
| Related Requirements | FR-USER-003, FR-USER-005 |
| Related Use Cases | UC-USER-002 (App 밖 경로) |
| Related Scenarios | SCN-COM-USER-002 (Web 변형) |
| Priority | Must (WA-62) |
| Acceptance Criteria | ① 다른 Browser에서 Callback → 거부. ② 10분 지난 State → 거부. ③ 같은 Google 계정으로 가입한 `ACTIVE` Account → 확인 결과 발급. ④ 확인 결과 5분 1초 후 삭제 확정 → `REAUTHENTICATION_REQUIRED`. ⑤ 사용 후 연결 해제용 값이 남아 있지 않다. |

## EBR-IDENTITY-013 약관·처리방침 재동의 판정 (WA-64)

| 항목 | 내용 |
|---|---|
| Layer | EBR |
| Application / Module | backend / identity |
| Description | 필수 동의 문서(서비스 이용약관, 개인정보 처리방침)가 중요하게 바뀌었을 때, Account가 다시 동의해야 하는지와 동의 전 허용되는 기능 범위를 판정한다 (WA-64, SEC-PRIV-003 ④, RG-05). |
| Actor / Permission | User (로그인 후) |
| Input | Account의 Consent 목록(문서 종류, 동의 버전), 현재 필수 문서 목록(문서 종류, 현재 버전, 재동의 기준 버전), 요청 기능 분류(`ESSENTIAL` / `NORMAL`), 재동의 입력(문서 종류, 버전, 동의 여부) |
| Output | 재동의 필요 여부 + 필요한 문서 목록, 요청 허용 여부, 갱신된 Consent 목록 |
| Failure / Exception | 재동의 필요 상태에서 `NORMAL` 기능 요청 → `CONSENT_RENEWAL_REQUIRED`. 재동의 입력 누락·버전 불일치 → `CONSENT_REQUIRED` |
| Dependencies | EBR-IDENTITY-004 |
| Rules | ① 문서마다 "재동의 기준 버전"을 둔다. Account의 동의 버전이 기준 버전보다 낮으면 재동의 필요 (중요 변경만 기준 버전을 올림, 경미한 변경은 현재 버전만 올림). ② 재동의 필요 상태에서는 `ESSENTIAL` 기능만 허용한다 : 동의 문서 조회, 재동의, 내 Account 조회, Login Session 갱신, Logout, 재인증·Account Deletion (동의하지 않고 떠날 권리, SEC-PRIV-007). 그 밖(식사 기록·조회·Goal 등) 모두 거부. ③ 재동의는 필요한 문서 모두를 현재 버전으로 동의해야 성립하고, 문서 종류·버전·동의 시각을 이력으로 추가한다(이전 동의 기록 유지). ④ 재동의를 거부하면 상태는 그대로이며 Logout 또는 Account Deletion만 가능하다. ⑤ 만 14세 확인은 다시 받지 않는다. |
| Related Requirements | FR-AUTH-003, FR-AUTH-005 (동의 유지), FR-AUTH-014 |
| Related Use Cases | UC-AUTH-010 (App 시작 시 확인) |
| Related Scenarios | SCN-MOBILE-AUTH-003 (App 시작 변형) |
| Priority | Must (WA-64) |
| Acceptance Criteria | ① 처리방침 기준 버전 2, Account 동의 버전 1 → 재동의 필요, 식사 기록 요청 거부. ② 같은 상태에서 Account Deletion 요청 → 허용. ③ 경미한 변경(현재 버전 3, 기준 버전 2, 동의 버전 2) → 재동의 불필요. ④ 재동의 후 이전 버전 동의 기록이 남아 있다. |

## EBR-IDENTITY-101 인증 입력 사전 검증 · OS별 Login Method 노출 (mobile)

| 항목 | 내용 |
|---|---|
| Layer | EBR |
| Application / Module | mobile / identity |
| Description | 화면에서 Server 요청 전에 Email 형식·비밀번호 길이·비밀번호 확인 일치를 알려 주고, 기기 OS별로 보여 줄 SNS 버튼을 정한다. 최종 판정은 Server (CF-05). |
| Actor / Permission | User |
| Input | Email, 비밀번호, 비밀번호 확인, 기기 OS |
| Output | 필드별 검증 결과, 노출할 Login Method 목록 |
| Failure / Exception | 필드 오류 (`INVALID_EMAIL_FORMAT`, `PASSWORD_POLICY_VIOLATION`, 확인 불일치) |
| Dependencies | Dart 표준만 |
| Rules | EBR-IDENTITY-001 ①, EBR-IDENTITY-003 ①③(거부 목록 제외)과 같은 값. Android는 Apple 버튼을 보이지 않는다 (WA-27). |
| Related Requirements | FR-AUTH-001, FR-AUTH-005 |
| Related Use Cases | UC-AUTH-001, UC-AUTH-002 |
| Related Scenarios | SCN-MOBILE-AUTH-001, SCN-ERR-AUTH-006 |
| Priority | Must |
| Acceptance Criteria | ① Android → [Google, Kakao, Email]. ② iOS → [Google, Apple, Kakao, Email]. ③ 65자 비밀번호 → 필드 오류. |
