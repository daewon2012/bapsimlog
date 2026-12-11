# 밥심로그 Business Rules (5단계)

- 작성 : TASK-00000005 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/domain.md` 10절
- ID : `BR-{DOMAIN}-{NNN}`. DOMAIN은 Use Case·FR의 DOMAIN(AUTH, USER, MEAL, INTAKE, OPS, COM)과 같다. 한 번 부여한 ID는 바꾸거나 재사용하지 않으며, 폐기하면 `Deprecated`로 표시한다.
- 오류 코드 : `UPPER_SNAKE_CASE`. Feature Failure, Database Constraint, API 오류 응답에서 그대로 쓴다. 전체 목록은 8절 "오류 코드 목록".
- 변경 가능성 `Volatile` : 기준값이 운영 중 바뀔 수 있다 → 설정값으로 관리하고 Database CHECK로 고정하지 않는다.
- 수치가 정해지지 않은 규칙은 규칙의 자리와 오류 코드만 정의하고 값은 `TBD`로 둔다 (근거 없는 수치를 만들지 않음). 결정 주체는 [open-questions.md](open-questions.md).
- 권한(누가 무엇을 할 수 있는가)의 세부는 보안 정책(TASK-00000006)에서 다룬다. 이 문서는 비즈니스 의미가 있는 본인 데이터 규칙(BR-AUTH-015, 016)만 기록한다.

## 0. 요약

| 분류 | AUTH | USER | MEAL | INTAKE | OPS | COM | 합계 |
|---|---|---|---|---|---|---|---|
| 불변 조건 | 4 | 2 | 7 | 1 | 1 | 1 | 16 |
| 검증 | 3 | 1 | 9 | 0 | 1 | 1 | 15 |
| 계산 | 0 | 0 | 3 | 5 | 0 | 0 | 8 |
| 판정 / 정책 | 7 | 6 | 9 | 4 | 1 | 0 | 27 |
| 상태 전이 조건 | 4 | 2 | 2 | 0 | 5 | 0 | 13 |
| 시간 규칙 | 3 | 0 | 1 | 1 | 0 | 0 | 5 |
| **합계** | **21** | **11** | **31** | **11** | **8** | **2** | **84** |

---

## 1. Authentication (AUTH)

### BR-AUTH-001 기기 OS별 Login Method

| 항목 | 내용 |
|---|---|
| 분류 | 판정 / 정책 |
| 규칙 | 제공하는 Login Method는 Android : Google·Kakao·Email, iOS : Google·Apple·Kakao·Email 이다. Android 요청의 Apple 로그인은 받지 않는다. |
| 적용 대상 | Login Method.provider |
| 위반 시 | `UNSUPPORTED_LOGIN_METHOD` |
| 변경 가능성 | Volatile (SNS 종류는 사용자 확인 대기 Q-02, Q-26) |
| 출처 | FR-AUTH-001, UC-AUTH-001, WA-02, WA-27 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| iOS, Apple | 허용 |
| Android, Kakao | 허용 |
| Android, Apple | 위반 |
| iOS, Naver (목록에 없음) | 위반 |

### BR-AUTH-002 SNS 인증 결과 검증

| 항목 | 내용 |
|---|---|
| 분류 | 검증 |
| 규칙 | SNS 인증 결과는 발급자가 해당 SNS Identity Provider이고, 대상이 밥심로그 App이며, 만료되지 않았고, 변조되지 않았을 때만 Account 식별에 쓴다. 같은 인증 결과 재사용 허용 여부는 TBD (TASK-00000006). |
| 적용 대상 | Login Method (SNS) 식별 |
| 위반 시 | `INVALID_SNS_CREDENTIAL` (Account·Login Session 생성·변경 없음) |
| 변경 가능성 | Stable |
| 출처 | FR-AUTH-002, UC-AUTH-001 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| 유효한 Google 인증 결과 | 허용 |
| 만료된 인증 결과 | 위반 |
| 다른 App용으로 발급된 인증 결과 | 위반 |
| 서명이 변조된 인증 결과 | 위반 |

### BR-AUTH-003 Login Method 하나에 Account 하나

| 항목 | 내용 |
|---|---|
| 분류 | 불변 조건 |
| 규칙 | 같은 Login Method(provider + 외부 식별자)는 최대 1개 Account에만 연결된다. 같은 SNS 계정의 첫 로그인 요청이 동시에 와도 Account는 1개만 생긴다. 이미 연결된 Account가 있으면 새로 만들지 않고 그 Account로 로그인한다. |
| 적용 대상 | Account.loginMethod |
| 위반 시 | `ACCOUNT_ALREADY_EXISTS` (내부 판정. SNS Login은 기존 Account로 로그인, Email Sign Up은 BR-AUTH-005) |
| 변경 가능성 | Stable |
| 출처 | FR-AUTH-003 AC-4, NFR-REL-003 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| 처음 쓰는 Kakao 계정 K1 | 새 Account 1개 |
| K1으로 두 번째 로그인 | 기존 Account로 로그인 (새 Account 없음) |
| K1 첫 로그인 요청 2건 동시 | Account 1개 (경계) |

### BR-AUTH-004 Login Method별 별도 Account

| 항목 | 내용 |
|---|---|
| 분류 | 불변 조건 |
| 규칙 | Account마다 Login Method는 정확히 1개이다. 같은 Email 주소라도 Login Method(Google / Apple / Kakao / Email)가 다르면 별도 Account이며 자동으로 연결하지 않는다. Account 연결 기능은 없다. |
| 적용 대상 | Account.loginMethod |
| 위반 시 | `ACCOUNT_LINKING_NOT_SUPPORTED` |
| 변경 가능성 | Stable (사용자 확인 대기 Q-22) |
| 출처 | FR-AUTH-004, UC-AUTH-001 E4, WA-23 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| a@x.com Email Account가 있는 상태에서 a@x.com Google 계정 첫 로그인 | 별도 Account 생성, 서로의 Meal Record 안 보임 |
| 기존 Account에 두 번째 Login Method 추가 요청 | 위반 |

### BR-AUTH-005 Email Login Account의 Email 유일성

| 항목 | 내용 |
|---|---|
| 분류 | 불변 조건 |
| 규칙 | Email Login Account 사이에서 Email 주소는 유일하다 (대소문자 구분 여부는 TASK-00000006). SNS Login Account의 Email은 비교 대상이 아니다. 같은 Email 가입 요청이 동시에 와도 Account는 1개만 생긴다. |
| 적용 대상 | Account.emailCredential.email |
| 위반 시 | `EMAIL_ALREADY_REGISTERED` |
| 변경 가능성 | Stable |
| 출처 | FR-AUTH-005 AC-3·4, FR-AUTH-004, NFR-REL-003 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| 새 Email b@x.com 가입 | 허용 |
| 이미 Email Account가 있는 a@x.com 가입 | 위반 |
| Google Account만 있는 c@x.com으로 Email 가입 | 허용 |
| 같은 Email 가입 2건 동시 | 1건만 허용 (경계) |

### BR-AUTH-006 Email 주소 형식

| 항목 | 내용 |
|---|---|
| 분류 | 검증 |
| 규칙 | Email 주소는 `로컬부@도메인` 형식이며 로컬부·도메인이 비어 있지 않고 도메인에 `.`이 1개 이상 있다. 최대 길이 등 세부 형식은 TASK-00000006에서 보완한다. |
| 적용 대상 | Email Address |
| 위반 시 | `INVALID_EMAIL_FORMAT` |
| 변경 가능성 | Stable |
| 출처 | FR-AUTH-005 AC-2, UC-AUTH-002 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| `user@example.com` | 허용 |
| `user@example` | 위반 |
| `@example.com` | 위반 |
| 빈 값 | 위반 |

### BR-AUTH-007 비밀번호 규칙

| 항목 | 내용 |
|---|---|
| 분류 | 검증 |
| 규칙 | Email Login 비밀번호는 비밀번호 규칙(최소·최대 길이, 문자 종류)을 만족해야 저장한다. 규칙 값은 TBD (TASK-00000006). 비밀번호는 되돌릴 수 없는 형태로만 보관한다 (NFR-SEC-004). |
| 적용 대상 | Password Credential |
| 위반 시 | `PASSWORD_POLICY_VIOLATION` |
| 변경 가능성 | Volatile |
| 출처 | FR-AUTH-005, FR-AUTH-011 AC-3 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| 규칙을 만족하는 비밀번호 | 허용 |
| 빈 값 | 위반 |
| 규칙 최소 길이 − 1자 | 위반 (경계, 값 TBD) |

### BR-AUTH-008 필수 동의 후 Account 생성

| 항목 | 내용 |
|---|---|
| 분류 | 판정 / 정책 |
| 규칙 | Account는 서비스 이용약관과 개인정보 처리 방침(외부 AI 전송 포함) 필수 동의가 모두 있을 때만 만든다. 동의 시각과 동의한 문서 버전을 Consent로 남긴다. 동의 항목 세부는 TBD (TASK-00000006). |
| 적용 대상 | Account.consents |
| 위반 시 | `CONSENT_REQUIRED` (Account·Login Session 생성 없음) |
| 변경 가능성 | Volatile (동의 문서 버전) |
| 출처 | FR-AUTH-003, FR-AUTH-005, NFR-PRIV-001, AS-04 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| 약관·처리 방침 모두 동의 | 허용 |
| 처리 방침 미동의 | 위반 |
| 동의 거부 | 위반 (가입 중단) |

### BR-AUTH-009 Email 인증 전 로그인 불가

| 항목 | 내용 |
|---|---|
| 분류 | 상태 전이 조건 |
| 규칙 | `PENDING_VERIFICATION` Account에는 Login Session을 발급하지 않는다. 인증 필요 안내와 인증 메일 재발송을 제공한다. |
| 적용 대상 | Account.status, Login Session 발급 |
| 위반 시 | `EMAIL_NOT_VERIFIED` |
| 변경 가능성 | Stable (자동 로그인 여부는 사용자 확인 대기 Q-18) |
| 출처 | FR-AUTH-006, FR-AUTH-009, WA-19 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| `ACTIVE` Email Account, 맞는 비밀번호 | 허용 |
| `PENDING_VERIFICATION` Account, 맞는 비밀번호 | 위반 |

### BR-AUTH-010 Email Link 유효성

| 항목 | 내용 |
|---|---|
| 분류 | 상태 전이 조건 |
| 규칙 | Email Link는 상태가 `ISSUED`이고, 만료 시각 전이며, 요청한 용도(`EMAIL_VERIFICATION` / `PASSWORD_RESET`)와 같을 때만 처리한다. 유효 기간과 이전 Link 유효 여부(재발송 시 `SUPERSEDED` 처리)는 TBD (TASK-00000006, NFR-SEC-012). |
| 적용 대상 | Email Link.status, expiresAt, purpose |
| 위반 시 | `EMAIL_LINK_INVALID` (Account·비밀번호 변경 없음, 재발송·재요청 안내) |
| 변경 가능성 | Volatile (기한) |
| 출처 | FR-AUTH-006 AC-3, FR-AUTH-011 AC-2, FR-AUTH-012 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| `ISSUED`, 만료 전, 용도 일치 | 허용 |
| `USED` Link 다시 열기 | 위반 |
| 만료 시각이 지난 Link | 위반 |
| 만료 시각과 같은 시각 | 위반 (경계 : 만료 시각부터 무효) |
| 변조된 Link (발급 기록 없음) | 위반 |

### BR-AUTH-011 메일 발송 요청 제한

| 항목 | 내용 |
|---|---|
| 분류 | 시간 규칙 |
| 규칙 | 같은 Email 주소의 인증 메일 재발송·비밀번호 재설정 메일 요청은 최소 간격과 기간당 최대 횟수 안에서만 발송한다. 값은 TBD (TASK-00000006, NFR-SEC-007). |
| 적용 대상 | Email Link 발급 |
| 위반 시 | `EMAIL_REQUEST_RATE_LIMITED` (메일 발송 없음) |
| 변경 가능성 | Volatile |
| 출처 | FR-AUTH-007, FR-AUTH-010 AC-3 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| 제한 안의 재발송 | 허용 |
| 최소 간격 안의 두 번째 요청 | 위반 (값 TBD) |

### BR-AUTH-012 Email Link 대상과 존재 비노출

| 항목 | 내용 |
|---|---|
| 분류 | 판정 / 정책 |
| 규칙 | 비밀번호 재설정 Link는 해당 Email의 Email Login Account가 있을 때만 발급한다. Account가 없거나 SNS Login Account만 있어도 응답은 발급한 경우와 같다. |
| 적용 대상 | Email Link (PASSWORD_RESET) |
| 위반 시 | 오류 없음 (메일 미발송, 정상 응답과 같은 응답) |
| 변경 가능성 | Stable |
| 출처 | FR-AUTH-010 AC-1·2, FR-AUTH-004 AC-2, NFR-SEC-005 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| 등록된 Email Account의 Email | Link 발급, "메일을 확인하세요" |
| 미등록 Email | 발급 없음, 같은 안내 |
| Google Account만 있는 Email | 발급 없음, 같은 안내 |

### BR-AUTH-013 로그인 실패 응답 구분 없음

| 항목 | 내용 |
|---|---|
| 분류 | 판정 / 정책 |
| 규칙 | Email Login 실패는 Email이 없는 경우와 비밀번호가 틀린 경우를 구분하지 않고 같은 오류로 응답한다. |
| 적용 대상 | Email Login |
| 위반 시 | `INVALID_CREDENTIALS` |
| 변경 가능성 | Stable |
| 출처 | FR-AUTH-008 AC-2, NFR-SEC-005 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| 맞는 Email·비밀번호 | 허용 |
| 없는 Email | 위반 (`INVALID_CREDENTIALS`) |
| 틀린 비밀번호 | 위반 (`INVALID_CREDENTIALS`, 같은 응답) |

### BR-AUTH-014 로그인 반복 실패 제한

| 항목 | 내용 |
|---|---|
| 분류 | 시간 규칙 |
| 규칙 | 같은 Email 주소로 연속 로그인 실패가 기준 횟수에 도달하면 대기 시간 동안 로그인을 받지 않는다. 횟수·대기 시간은 TBD (TASK-00000006, NFR-SEC-006). |
| 적용 대상 | Email Login |
| 위반 시 | `LOGIN_ATTEMPTS_EXCEEDED` |
| 변경 가능성 | Volatile |
| 출처 | FR-AUTH-008, NFR-SEC-006 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| 기준 횟수 − 1회 실패 후 시도 | 허용 (값 TBD) |
| 기준 횟수 실패 후 대기 시간 안 시도 | 위반 |

### BR-AUTH-015 유효한 Login Session 필수

| 항목 | 내용 |
|---|---|
| 분류 | 판정 / 정책 |
| 규칙 | USER·MEAL·INTAKE 기능의 모든 요청은 `ACTIVE` Login Session이 있을 때만 처리한다. 비로그인(Guest) 사용은 없다. 인증 없이 허용하는 요청은 로그인·가입·재설정·Email Link 처리·Health Check뿐이다 (AS-01). |
| 적용 대상 | 모든 User 요청 |
| 위반 시 | `AUTHENTICATION_REQUIRED` |
| 변경 가능성 | Stable |
| 출처 | FR-AUTH-014 AC-1·3, NFR-SEC-001, WA-05 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| `ACTIVE` Login Session으로 Meal Record 조회 | 허용 |
| Login Session 없이 Meal Record 조회 | 위반 |
| Login Session 없이 Email Link 처리 | 허용 (인증 예외) |

### BR-AUTH-016 본인 데이터만 접근

| 항목 | 내용 |
|---|---|
| 분류 | 불변 조건 |
| 규칙 | User는 자기 Account ID가 소유자인 데이터(Meal Record, Meal Photo, Meal Recording Draft, Daily Calorie Goal, Daily Recognition Usage)만 조회·변경할 수 있다. 다른 User의 데이터 요청은 대상이 없는 경우와 같은 응답으로 거부한다. |
| 적용 대상 | 모든 소유 데이터의 accountId |
| 위반 시 | 대상별 NOT_FOUND 코드와 같다 (예: `MEAL_RECORD_NOT_FOUND`) |
| 변경 가능성 | Stable |
| 출처 | FR-AUTH-014 AC-2, NFR-SEC-002, A-04 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| User A가 A의 Meal Record 조회 | 허용 |
| User A가 B의 Meal Record 조회·수정·삭제 | 위반 (`MEAL_RECORD_NOT_FOUND`, 없는 기록과 같은 응답) |

### BR-AUTH-017 Login Session 만료와 갱신

| 항목 | 내용 |
|---|---|
| 분류 | 상태 전이 조건 |
| 규칙 | Login Session은 `expiresAt` 전까지 `ACTIVE`이다. `expiresAt`이 지나도 `renewableUntil` 전이면 User 조작 없이 갱신해 `ACTIVE`로 되돌린다. `renewableUntil`이 지나면 갱신할 수 없고 다시 로그인해야 한다. 기간 값은 TBD (TASK-00000006, NFR-SEC-011). |
| 적용 대상 | Login Session.status, expiresAt, renewableUntil |
| 위반 시 | `SESSION_EXPIRED` |
| 변경 가능성 | Volatile |
| 출처 | FR-AUTH-015, UC-AUTH-010 A1·E1 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| expiresAt 전 요청 | 허용 |
| expiresAt 후, renewableUntil 전 갱신 | 허용 (갱신) |
| renewableUntil 후 갱신 | 위반 |

### BR-AUTH-018 Logout은 해당 Login Session만 종료

| 항목 | 내용 |
|---|---|
| 분류 | 판정 / 정책 |
| 규칙 | 한 Account는 여러 기기에서 동시에 `ACTIVE` Login Session을 가질 수 있다. Logout은 그 기기의 Login Session만 `REVOKED`로 바꾸고 다른 Login Session, Account, Meal Record는 바꾸지 않는다. 기기 수 상한은 TBD (정하지 않으면 제한 없음, TASK-00000006). |
| 적용 대상 | Login Session |
| 위반 시 | `SESSION_REVOKED` (무효화된 Login Session으로 보낸 요청) |
| 변경 가능성 | Stable (사용자 확인 대기 Q-27) |
| 출처 | FR-AUTH-013, FR-AUTH-017, WA-28 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| 기기 A Logout 후 기기 B 요청 | 허용 |
| 기기 A Logout 후 기기 A의 이전 Login Session 요청 | 위반 |

### BR-AUTH-019 삭제 중·삭제된 Account 요청 거부

| 항목 | 내용 |
|---|---|
| 분류 | 상태 전이 조건 |
| 규칙 | Account가 `DELETING`이거나 이미 제거되었으면 그 Account의 Login Session으로 보낸 모든 요청과 로그인 요청을 거부한다. Mobile App은 기기의 로그인 정보와 User 데이터를 지운다. |
| 적용 대상 | Account.status, Login Session |
| 위반 시 | `ACCOUNT_DELETED` |
| 변경 가능성 | Stable |
| 출처 | FR-AUTH-016, FR-USER-003 (삭제 중 다른 기능 거부), FR-USER-006 AC-1, AS-06 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| `ACTIVE` Account 요청 | 허용 |
| `DELETING` Account의 Meal Record 저장 요청 | 위반 |
| 제거된 Account의 기존 Login Session 요청 | 위반 |

### BR-AUTH-020 미인증 Account 정리

| 항목 | 내용 |
|---|---|
| 분류 | 시간 규칙 |
| 규칙 | `PENDING_VERIFICATION` Account가 생성 후 정리 기간 동안 인증되지 않으면 제거한다. 정리 기간은 TBD (OQ-DOMAIN-005). 결정 전에는 제거하지 않는다 (DA-09). |
| 적용 대상 | Account.status, createdAt |
| 위반 시 | 오류 없음 (정리 후 같은 Email로 다시 가입 가능) |
| 변경 가능성 | Volatile |
| 출처 | FR-AUTH-006 ("미인증 Account 정리 정책은 TBD (TASK-00000005)") |
| Status | Active |

| 입력 | 결과 |
|---|---|
| 생성 후 정리 기간 미만 | 유지 |
| 생성 후 정리 기간 경과, 미인증 | 제거 (값 TBD) |
| 정리 기간 경과 전에 인증 완료 | `ACTIVE`, 제거 대상 아님 |

### BR-AUTH-021 새 비밀번호 설정 후 이전 비밀번호 무효

| 항목 | 내용 |
|---|---|
| 분류 | 판정 / 정책 |
| 규칙 | 유효한 재설정 Link(BR-AUTH-010)로 새 비밀번호를 저장하면 이전 비밀번호로는 로그인할 수 없다. 저장한 Link는 `USED`가 된다. 기존 Login Session 무효화 여부는 TBD (TASK-00000006). |
| 적용 대상 | Account.emailCredential, Email Link |
| 위반 시 | `INVALID_CREDENTIALS` (이전 비밀번호로 로그인 시) |
| 변경 가능성 | Stable |
| 출처 | FR-AUTH-011 AC-1, UC-AUTH-004 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| 재설정 후 새 비밀번호로 로그인 | 허용 |
| 재설정 후 이전 비밀번호로 로그인 | 위반 |

---

## 2. User (USER)

### BR-USER-001 Daily Calorie Goal 허용 범위

| 항목 | 내용 |
|---|---|
| 분류 | 검증 |
| 규칙 | Daily Calorie Goal은 1,000 이상 5,000 이하의 정수(kcal)이다. 같은 값을 다시 저장하면 결과가 같다. |
| 적용 대상 | Calorie Goal Value |
| 위반 시 | `INVALID_CALORIE_GOAL` (기존 값 유지) |
| 변경 가능성 | Volatile (사용자 확인 대기 Q-30) |
| 출처 | FR-USER-001 AC-3·5, UC-USER-001, WA-31 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| 1,800 | 허용 |
| 1,000 / 5,000 | 허용 (경계) |
| 999 / 5,001 | 위반 (경계) |
| 1,800.5 | 위반 (소수) |
| "abc", 빈 값 | 위반 |

### BR-USER-002 Daily Calorie Goal 기본값

| 항목 | 내용 |
|---|---|
| 분류 | 판정 / 정책 |
| 규칙 | 새 Account의 Daily Calorie Goal은 2,000 kcal이다. 기본값 복원은 2,000 kcal로 변경하는 것과 같다. |
| 적용 대상 | Daily Calorie Goal.currentValue |
| 위반 시 | 오류 없음 |
| 변경 가능성 | Volatile (사용자 확인 대기 Q-11) |
| 출처 | FR-USER-002, FR-AUTH-003 AC-2, FR-INTAKE-005 AC-1, WA-11 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| Account 생성 | Goal 2,000 kcal |
| Goal 1,500에서 기본값 복원 | Goal 2,000 kcal |

### BR-USER-003 Daily Calorie Goal 적용 날짜

| 항목 | 내용 |
|---|---|
| 분류 | 판정 / 정책 |
| 규칙 | Daily Calorie Goal을 변경하면 변경한 날(변경 시점 User 시간대의 날짜)부터 새 값을 적용하고, 그 이전 날짜에는 그 날짜에 적용 중이던 값을 적용한다. 같은 날 여러 번 바꾸면 마지막 값이 그날부터 적용된다. Account 생성일 이전 날짜에는 첫 값을 적용한다. |
| 적용 대상 | Daily Calorie Goal.changeHistory (Goal Change) |
| 위반 시 | 오류 없음 (계산 규칙) |
| 변경 가능성 | Volatile (작업 가정 DA-01, OQ-DOMAIN-001) |
| 출처 | FR-USER-001 Basis, FR-INTAKE-002, FR-INTAKE-008 ("과거 날짜 Goal 적용 방식 TBD (TASK-00000005)") |
| Status | Active |

| 입력 | 결과 |
|---|---|
| 12-01 생성(2,000), 12-10에 1,800으로 변경 → 12-05 판정 | 2,000 적용 |
| 같은 이력 → 12-10, 12-11 판정 | 1,800 적용 (경계 : 변경한 날 포함) |
| 12-10에 1,800 → 같은 날 1,700 → 12-10 판정 | 1,700 적용 |

### BR-USER-004 Account Deletion 최종 확인

| 항목 | 내용 |
|---|---|
| 분류 | 상태 전이 조건 |
| 규칙 | Account Deletion은 삭제 대상(Account, 모든 Meal Record·Meal Photo, Daily Calorie Goal)과 복구 불가를 안내한 뒤 User가 최종 확인했을 때만 시작한다. 재인증 필요 여부는 TBD (TASK-00000006). 최종 확인 전에는 어떤 데이터도 삭제하지 않는다. |
| 적용 대상 | Account.status (`ACTIVE` → `DELETING`) |
| 위반 시 | `DELETION_NOT_CONFIRMED` |
| 변경 가능성 | Stable |
| 출처 | FR-USER-003 AC-2, UC-USER-002, WA-13 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| 안내 후 최종 확인 | 허용 (`DELETING`) |
| 최종 확인 없이 삭제 요청 | 위반 |
| 확인 취소 | 변경 없음 |

### BR-USER-005 Account Deletion 삭제 범위

| 항목 | 내용 |
|---|---|
| 분류 | 불변 조건 |
| 규칙 | Account Deletion이 완료되면 그 Account의 Meal Record(Food Item 포함), Meal Photo, Meal Recording Draft, Daily Calorie Goal, Daily Recognition Usage, Email Link, Account가 운영 저장소에 남지 않고, 모든 Login Session이 무효이다. 남는 것은 Account Deletion Record(BR-USER-010)뿐이다. Backup 안 데이터는 보관 기간 14일 만료 시 사라지고, Backup 복구 후에는 Account Deletion Record로 다시 삭제한다 (WA-40). |
| 적용 대상 | Account 소유 데이터 전체 |
| 위반 시 | `ACCOUNT_DELETION_INCOMPLETE` (남은 데이터 → Cleanup Task, BR-USER-009) |
| 변경 가능성 | Stable |
| 출처 | FR-USER-004 AC-1·2, NFR-PRIV-005, NFR-BACKUP-004, WA-13, WA-16, WA-40 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| Meal Record 10건·Meal Photo 8장 Account 삭제 완료 | 0건·0장, Account 없음, Deletion Record 1건 |
| 삭제 완료 후 기존 Login Session 요청 | `ACCOUNT_DELETED` |
| Meal Photo 1장 삭제 실패 | 위반 상태 → Cleanup Task로 정리 계속 |

### BR-USER-006 Account Deletion 단일 처리

| 항목 | 내용 |
|---|---|
| 분류 | 판정 / 정책 |
| 규칙 | 한 Account의 Account Deletion 처리는 하나뿐이다. `DELETING` 중 같은 Account의 삭제 요청(여러 번·여러 기기)은 새 처리를 만들지 않고 진행 중인 처리의 상태를 돌려준다. |
| 적용 대상 | Account.status |
| 위반 시 | 오류 없음 (진행 상태 응답 `ACCOUNT_DELETION_IN_PROGRESS`) |
| 변경 가능성 | Stable |
| 출처 | FR-USER-003 AC-3, NFR-REL-002 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| 첫 최종 확인 | 삭제 처리 1개 시작 |
| 두 기기에서 동시 최종 확인 | 삭제 처리 1개 (경계) |
| `DELETING` 중 재요청 | 진행 상태 응답 |

### BR-USER-007 삭제 처리 중 Account 복귀 금지

| 항목 | 내용 |
|---|---|
| 분류 | 상태 전이 조건 |
| 규칙 | `DELETING` Account는 `ACTIVE`·`PENDING_VERIFICATION`으로 돌아가지 않는다. 정리가 끝나면 제거된다. |
| 적용 대상 | Account.status |
| 위반 시 | `ACCOUNT_DELETION_IN_PROGRESS` |
| 변경 가능성 | Stable |
| 출처 | FR-USER-006 AC-3, WA-30 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| `DELETING` → 제거 | 허용 |
| `DELETING` → `ACTIVE` (삭제 취소 요청) | 위반 |

### BR-USER-008 SNS 연결 해제 실패는 삭제를 막지 않음

| 항목 | 내용 |
|---|---|
| 분류 | 판정 / 정책 |
| 규칙 | SNS Login Account를 삭제할 때 해당 SNS Identity Provider에 연결 해제를 요청한다. 연결 해제가 실패해도 Account Deletion은 계속 진행하고, 실패는 `SNS_UNLINK` Cleanup Task로 남긴다. SNS별 필수 해제 범위는 TBD (TASK-00000006). |
| 적용 대상 | Account (SNS), Cleanup Task |
| 위반 시 | 오류 없음 (Cleanup Task 생성) |
| 변경 가능성 | Stable |
| 출처 | FR-USER-005 AC-1·2, UC-USER-002 E1 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| Apple Account 삭제, 해제 성공 | Account 제거 |
| Apple Account 삭제, 해제 실패 | Account 제거 + `SNS_UNLINK` Cleanup Task |
| Email Account 삭제 | 연결 해제 대상 아님 |

### BR-USER-009 삭제 실패분 재시도와 Operator 확인

| 항목 | 내용 |
|---|---|
| 분류 | 판정 / 정책 |
| 규칙 | 삭제·정리가 실패한 대상은 Cleanup Task(`PENDING`)로 남기고 Server System이 Operator 조작 없이 재시도한다. 재시도 횟수 상한에 도달하면 `NEEDS_OPERATOR`로 바꿔 Operator가 확인할 수 있게 한다. Cleanup Task는 Server 재시작 후에도 남는다. 재시도 횟수·간격은 TBD (Architecture). |
| 적용 대상 | Cleanup Task |
| 위반 시 | `CLEANUP_RETRY_EXHAUSTED` (Operator 확인 대상) |
| 변경 가능성 | Volatile |
| 출처 | FR-USER-006 AC-2, FR-MEAL-016, FR-MEAL-019, NFR-REL-006, NFR-OPER-005, WA-30 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| 1회 실패 후 원인 제거 | 다음 재시도에서 `DONE` |
| 상한 − 1회 실패 | `PENDING` 유지 (값 TBD) |
| 상한 횟수 실패 | `NEEDS_OPERATOR` |

### BR-USER-010 삭제 기록 내용 제한

| 항목 | 내용 |
|---|---|
| 분류 | 불변 조건 |
| 규칙 | Account Deletion Record에는 Account ID와 삭제 일시만 둔다. Email, Login Method 식별자, 식사 데이터, 목표 값은 두지 않는다. |
| 적용 대상 | Account Deletion Record |
| 위반 시 | `PERSONAL_DATA_NOT_ALLOWED` |
| 변경 가능성 | Stable |
| 출처 | NFR-AUDIT-002, NFR-PRIV-005, WA-40 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| {accountId, deletedAt} | 허용 |
| {accountId, deletedAt, email} | 위반 |

### BR-USER-011 삭제 후 재가입은 새 Account

| 항목 | 내용 |
|---|---|
| 분류 | 판정 / 정책 |
| 규칙 | 삭제한 Account와 같은 SNS 계정·Email로 다시 가입하면 새 Account ID로 새 Account를 만들고, 이전 Account의 데이터와 연결하지 않는다. |
| 적용 대상 | Account 생성 |
| 위반 시 | 오류 없음 |
| 변경 가능성 | Stable |
| 출처 | FR-USER-004 AC-3 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| 삭제한 Kakao 계정으로 다시 로그인 | 동의 후 새 Account (이전 Meal Record 없음) |

---

## 3. Meal (MEAL)

### BR-MEAL-001 Meal Photo 형식

| 항목 | 내용 |
|---|---|
| 분류 | 검증 |
| 규칙 | Server System이 받는 Meal Photo는 JPEG이다. Mobile App은 촬영본과 앨범 사진(JPEG·PNG·HEIC)을 긴 변 1,600px JPEG로 바꿔 보낸다. |
| 적용 대상 | Meal Photo.attributes.format |
| 위반 시 | `UNSUPPORTED_PHOTO_FORMAT` (Food Recognition 호출 없음, 사용 수 변화 없음) |
| 변경 가능성 | Volatile (사용자 확인 대기 Q-35) |
| 출처 | FR-MEAL-004 AC-1, NFR-PERF-003, NFR-COMP-007, WA-36 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| JPEG | 허용 |
| GIF | 위반 |
| 확장자만 .jpg인 PNG 내용 | 위반 |

### BR-MEAL-002 Meal Photo 크기

| 항목 | 내용 |
|---|---|
| 분류 | 검증 |
| 규칙 | Meal Photo는 5MB 이하이다. (MB의 byte 환산 기준은 Architecture 단계에서 하나로 정한다.) |
| 적용 대상 | Meal Photo.attributes.size |
| 위반 시 | `PHOTO_TOO_LARGE` (Food Recognition 호출 없음, 사용 수 변화 없음) |
| 변경 가능성 | Volatile (WA-36) |
| 출처 | FR-MEAL-004 AC-1·2, NFR-PERF-003, WA-36 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| 1.2MB | 허용 |
| 정확히 5MB | 허용 (경계) |
| 5MB + 1 byte | 위반 (경계) |

### BR-MEAL-003 손상된 Meal Photo 거부

| 항목 | 내용 |
|---|---|
| 분류 | 검증 |
| 규칙 | 이미지로 읽을 수 없거나 업로드가 끝까지 완료되지 않은 파일은 Meal Photo로 받지 않고 남기지 않는다. |
| 적용 대상 | Meal Photo |
| 위반 시 | `INVALID_PHOTO_FILE` |
| 변경 가능성 | Stable |
| 출처 | FR-MEAL-004, NFR-REL-007 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| 정상 JPEG | 허용 |
| 중간에 끊긴 업로드 | 위반 (파일 남지 않음) |
| 0 byte 파일 | 위반 |

### BR-MEAL-004 식사 기록 진행당 Meal Photo 1장

| 항목 | 내용 |
|---|---|
| 분류 | 불변 조건 |
| 규칙 | 식사 기록 진행 하나는 Meal Photo를 최대 1장 사용한다. 다시 촬영하면 새 Meal Photo로 바꾸고 이전 Meal Photo는 정리 대상(`DISCARD_PENDING`)이 된다. Food Recognition 요청 전 다시 촬영은 Recognition Limit에 포함하지 않는다. |
| 적용 대상 | Meal Recording Draft.mealPhotoId |
| 위반 시 | `MULTIPLE_PHOTOS_NOT_ALLOWED` |
| 변경 가능성 | Stable |
| 출처 | FR-MEAL-001 AC-2, FR-MEAL-002 ("사진 한 장"), UC-MEAL-001 A7, DA-10 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| 사진 1장으로 기록 | 허용 |
| 다시 촬영 | 허용 (이전 사진 정리 대상) |
| 한 기록에 사진 2장 첨부 | 위반 |

### BR-MEAL-005 Recognition Result 정상성

| 항목 | 내용 |
|---|---|
| 분류 | 검증 |
| 규칙 | AI 응답은 Food Item이 1개 이상이고, 모든 Food Item에 이름·추정 양(g)·Calorie(kcal)·탄수화물·단백질·지방(g)이 모두 있으며, 수치가 음수가 아닐 때만 Recognition Result가 된다. 하나라도 어기면 인식 실패이다. |
| 적용 대상 | Recognition Result, Food Item Value |
| 위반 시 | `FOOD_NOT_RECOGNIZED` (Meal Record 없음, AI를 호출했으므로 사용 수 1 증가 — BR-MEAL-028) |
| 변경 가능성 | Stable |
| 출처 | FR-MEAL-005 AC-2·4, FR-MEAL-007, UC-MEAL-001 E2 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| 김밥 250g 450kcal 탄65 단12 지15, 라면 500g 500kcal 탄70 단10 지20 | 허용 (Food Item 2개) |
| Food Item 0개 (음식 없음) | 위반 |
| 지방 값 누락 | 위반 |
| Calorie −10 | 위반 |
| Calorie 0, Macro 0 (물) | 허용 (경계) |

### BR-MEAL-006 합계 계산

| 항목 | 내용 |
|---|---|
| 분류 | 계산 |
| 규칙 | Recognition Result·Meal Record의 총 Calorie = Σ Food Item Calorie, 총 탄수화물·단백질·지방 = 각 Σ Food Item 값. 합계는 Server System이 계산하고 AI가 준 합계는 쓰지 않는다. 단위는 kcal, g. Macro "입력 없음"인 Food Item의 합산은 BR-INTAKE-002와 같은 규칙을 따른다. |
| 적용 대상 | Recognition Result.total, Meal Record.total |
| 위반 시 | `TOTAL_MISMATCH` (내부 일관성 오류) |
| 변경 가능성 | Stable |
| 출처 | FR-MEAL-005 AC-3, FR-MEAL-009, 010, NFR-INTEG-004 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| 450 kcal + 500 kcal | 총 950 kcal |
| 탄 65 g + 70 g | 총 135 g |
| Food Item 1개 300 kcal | 총 300 kcal (경계) |

### BR-MEAL-007 값 출처 구분

| 항목 | 내용 |
|---|---|
| 분류 | 판정 / 정책 |
| 규칙 | Food Item 값은 출처를 가진다. AI가 추정한 값(사진 인식, Manual Entry, 재계산)은 `AI_ESTIMATED`, Direct Entry로 User가 입력한 값은 `USER_ENTERED`이다. `AI_ESTIMATED` 값과 그 값을 포함한 합계는 추정값임을 표시하고, `USER_ENTERED` 값은 직접 입력 값으로 표시한다. 출처는 Food Item 단위로 둔다 (DA-04). |
| 적용 대상 | Food Item.valueSource, Food Item Value.valueSource |
| 위반 시 | 오류 없음 (표시 규칙) |
| 변경 가능성 | Stable |
| 출처 | FR-MEAL-006, FR-MEAL-020 AC-6, CR-04, RC-09, AS-08 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| 사진 인식 Food Item | `AI_ESTIMATED`, 추정값 표시 |
| Direct Entry Food Item | `USER_ENTERED`, 직접 입력 표시 |

### BR-MEAL-008 음식 이름

| 항목 | 내용 |
|---|---|
| 분류 | 검증 |
| 규칙 | 음식 이름은 앞뒤 공백을 제외하고 1자 이상 200자 이하이다. Manual Entry·Direct Entry·Recognition Result 수정·Meal Record 수정에 같은 규칙을 적용하고 최종 검증은 Server System이 한다. |
| 적용 대상 | Food Name |
| 위반 시 | `INVALID_FOOD_NAME` (AI 호출 없음, 사용 수 변화 없음) |
| 변경 가능성 | Volatile (WA-36) |
| 출처 | FR-MEAL-014 AC-1·2, FR-MEAL-011, FR-MEAL-020, UC-MEAL-001 E6, WA-36 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| "김치찌개" | 허용 |
| 1자 "밥" / 200자 | 허용 (경계) |
| "" / "   " | 위반 |
| 201자 | 위반 (경계) |

### BR-MEAL-009 음식 양

| 항목 | 내용 |
|---|---|
| 분류 | 검증 |
| 규칙 | Food Item 양은 0 g 초과 5,000 g 이하이다. |
| 적용 대상 | Food Quantity |
| 위반 시 | `INVALID_FOOD_QUANTITY` (AI 호출 없음, 사용 수 변화 없음) |
| 변경 가능성 | Volatile (WA-36, 사용자 확인 대기 Q-35) |
| 출처 | FR-MEAL-014 AC-1, FR-MEAL-011, UC-MEAL-001 E6, WA-36 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| 250 g | 허용 |
| 0.1 g / 5,000 g | 허용 (경계) |
| 0 g / −50 g | 위반 |
| 5,000.1 g | 위반 (경계) |

### BR-MEAL-010 Calorie 값

| 항목 | 내용 |
|---|---|
| 분류 | 검증 |
| 규칙 | Food Item Calorie는 0 이상의 값(kcal)이다. Direct Entry에서는 필수 입력이다. 상한은 TBD (OQ-DOMAIN-006). |
| 적용 대상 | Calorie (Food Item.nutrition) |
| 위반 시 | `INVALID_CALORIE` |
| 변경 가능성 | Volatile |
| 출처 | FR-MEAL-020 AC-5, FR-MEAL-005 AC-4, WA-39 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| 450 kcal | 허용 |
| 0 kcal | 허용 (경계) |
| −1 kcal | 위반 |
| Direct Entry에서 빈 값 | 위반 |

### BR-MEAL-011 Macro 값과 입력 없음

| 항목 | 내용 |
|---|---|
| 분류 | 검증 |
| 규칙 | 탄수화물·단백질·지방은 각각 0 이상의 값(g)이다. AI 추정 Food Item은 세 값이 모두 있어야 한다 (BR-MEAL-005). Direct Entry에서는 각각 선택이며, 입력하지 않은 값은 0이 아니라 "입력 없음"으로 둔다. 상한은 TBD (OQ-DOMAIN-006). |
| 적용 대상 | Macro (Food Item.nutrition) |
| 위반 시 | `INVALID_MACRO` |
| 변경 가능성 | Stable |
| 출처 | FR-MEAL-020 AC-4, FR-MEAL-005, D-03, AS-08 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| Direct Entry 탄 60, 단 미입력, 지 10 | 허용 (단백질 "입력 없음") |
| Direct Entry 세 값 모두 미입력 | 허용 |
| 단백질 0 g | 허용 (경계, "입력 없음"과 다름) |
| 지방 −3 g | 위반 |

### BR-MEAL-012 Food Item 최소 1개

| 항목 | 내용 |
|---|---|
| 분류 | 불변 조건 |
| 규칙 | 저장하는 Meal Record와 저장 대상 Recognition Result에는 Food Item이 1개 이상 있어야 한다. 마지막 Food Item은 제외할 수 없다. |
| 적용 대상 | Meal Record.foodItems, Recognition Result |
| 위반 시 | `FOOD_ITEM_REQUIRED` |
| 변경 가능성 | Stable |
| 출처 | FR-MEAL-010 AC-3, FR-MEAL-020, AS-03 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| Food Item 2개 중 1개 제외 후 저장 | 허용 |
| Food Item 1개 남은 상태에서 제외 | 위반 (경계) |
| Direct Entry Food Item 0개 저장 | 위반 |

### BR-MEAL-013 식사 일시 기본값

| 항목 | 내용 |
|---|---|
| 분류 | 판정 / 정책 |
| 규칙 | 식사 일시 기본값은 카메라 촬영 = 촬영 시각, 앨범 사진 = 사진의 촬영 일시 메타데이터(없으면 등록 시각), 사진 없이 시작한 Manual Entry·Direct Entry = 입력 시작 시각이다. 사진 흐름에서 Manual Entry·Direct Entry로 넘어가도 사진 기준 기본값을 유지한다. User는 저장 전·후에 바꿀 수 있다. |
| 적용 대상 | Meal Recording Draft.mealDateTime |
| 위반 시 | 오류 없음 (기본값 규칙) |
| 변경 가능성 | Stable (사용자 확인 대기 Q-20, Q-28) |
| 출처 | FR-MEAL-013 AC-1 ~ 3, WA-21, WA-29, AS-05, AS-08 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| 12:30 촬영 | 12:30 |
| 어제 19:00 촬영 메타데이터가 있는 앨범 사진을 오늘 등록 | 어제 19:00 |
| 메타데이터 없는 앨범 사진 13:05 등록 | 13:05 |
| 사진 없이 Direct Entry 20:10 시작 | 20:10 |

### BR-MEAL-014 식사 일시 허용 범위

| 항목 | 내용 |
|---|---|
| 분류 | 검증 |
| 규칙 | 식사 일시는 실제로 있는 날짜·시각이어야 한다. 현재 시각보다 미래인 일시를 허용할지와 허용 범위는 TBD (OQ-007, OQ-DOMAIN-011)이며, 결정되면 이 Rule에 기준값을 추가한다. |
| 적용 대상 | Meal DateTime |
| 위반 시 | `INVALID_MEAL_DATETIME` |
| 변경 가능성 | Volatile |
| 출처 | FR-MEAL-013, FR-MEAL-014, UC-MEAL-003 E3 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| 오늘 12:30 | 허용 |
| 2월 30일 | 위반 |
| 내일 12:30 | TBD (OQ-DOMAIN-011) |

### BR-MEAL-015 식사 일시 저장 기준

| 항목 | 내용 |
|---|---|
| 분류 | 불변 조건 |
| 규칙 | 식사 일시는 UTC 시각과 기록(또는 식사 일시 변경) 당시 User 기기 시간대를 함께 가진다. 시간대가 없는 식사 일시는 저장하지 않는다. 기본 시간대는 Asia/Seoul이다. |
| 적용 대상 | Meal DateTime |
| 위반 시 | `TIME_ZONE_REQUIRED` |
| 변경 가능성 | Stable |
| 출처 | FR-MEAL-013, NFR-INTEG-003, WA-22 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| 2026-12-12T03:30Z + Asia/Seoul | 허용 |
| 2026-12-12T03:30Z, 시간대 없음 | 위반 |

### BR-MEAL-016 Meal Date 계산

| 항목 | 내용 |
|---|---|
| 분류 | 계산 |
| 규칙 | Meal Date = 식사 일시(UTC)를 **그 Meal Record에 저장된 시간대**로 바꾼 현지 날짜 (00:00 ~ 24:00). 기기 시간대가 나중에 바뀌어도 이미 저장된 Meal Record의 Meal Date는 바뀌지 않는다. 식사 일시를 수정하면 그 시점 시간대로 다시 저장한다 (BR-MEAL-015). |
| 적용 대상 | Meal Record.mealDate |
| 위반 시 | 오류 없음 (계산 규칙) |
| 변경 가능성 | Volatile (작업 가정 DA-02, OQ-DOMAIN-002) |
| 출처 | FR-MEAL-013 ("과거 기록 집계 기준은 TBD, TASK-00000005"), FR-INTAKE-001 AC-3, NFR-INTEG-003, WA-22 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| 2026-12-12T14:30Z, Asia/Seoul (23:30) | Meal Date 12-12 |
| 2026-12-12T15:30Z, Asia/Seoul (00:30) | Meal Date 12-13 (경계) |
| 서울에서 저장 후 기기 시간대를 UTC로 변경 | Meal Date 그대로 |

### BR-MEAL-017 식사 기록 진행당 Meal Record 1건

| 항목 | 내용 |
|---|---|
| 분류 | 불변 조건 |
| 규칙 | 하나의 식사 기록 진행에서 만들어지는 Meal Record는 최대 1건이다. 같은 진행의 저장 요청이 다시 오면(연속 누름, Timeout 후 재시도) 새로 만들지 않고 이미 만든 Meal Record를 돌려준다. 저장 재시도는 Food Recognition을 다시 요청하지 않는다. |
| 적용 대상 | Meal Record.sourceDraftId, Meal Recording Draft.savedMealRecordId |
| 위반 시 | 오류 없음 (기존 Meal Record 응답, `MEAL_RECORD_ALREADY_SAVED`) |
| 변경 가능성 | Stable |
| 출처 | FR-MEAL-015 AC-3·4, NFR-REL-001, UC-MEAL-001 E7 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| 첫 저장 요청 | Meal Record 1건 생성 |
| 같은 진행 저장 요청 2회 연속 | Meal Record 1건 (경계) |
| Timeout 후 재시도 | 기존 Meal Record 응답, 사용 수 변화 없음 |

### BR-MEAL-018 Meal Photo와 Meal Record 연결

| 항목 | 내용 |
|---|---|
| 분류 | 불변 조건 |
| 규칙 | Meal Record는 Meal Photo가 0장 또는 1장이고, Meal Photo는 최대 1개 Meal Record에 연결된다. Meal Photo가 있는 Meal Record를 저장하면 그 Meal Photo는 반드시 `ATTACHED`이다. 둘 중 하나만 저장된 상태를 남기지 않는다. |
| 적용 대상 | Meal Record.mealPhotoId, Meal Photo.status |
| 위반 시 | `MEAL_PHOTO_UNAVAILABLE` (저장 실패, Meal Record 없음) |
| 변경 가능성 | Stable |
| 출처 | FR-MEAL-015, FR-MEAL-011 AC-2·3, NFR-REL-004 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| 사진 인식 후 저장 | Meal Record 1 + Meal Photo `ATTACHED` |
| 사진 없이 Manual Entry 저장 | Meal Photo 없는 Meal Record |
| 이미 다른 Meal Record에 연결된 Meal Photo로 저장 | 위반 |
| 정리된(없는) Meal Photo로 저장 | 위반 |

### BR-MEAL-019 저장 전 취소·이탈 시 폐기

| 항목 | 내용 |
|---|---|
| 분류 | 시간 규칙 |
| 규칙 | 저장 전 취소·이탈·App 종료 시 식사 기록 진행은 `DISCARDED`가 되고 Meal Record를 만들지 않으며, 다시 실행해도 복원하지 않는다. 진행에 쓴 `TEMPORARY` Meal Photo는 정리 대상이 된다. 저장되지 않은 `TEMPORARY` Meal Photo는 업로드 후 정리 기준 시간이 지나면 정리한다 (기준 시간 TBD, Architecture). 이미 반영한 Recognition Limit 사용 수는 되돌리지 않는다. |
| 적용 대상 | Meal Recording Draft.status, Meal Photo.status |
| 위반 시 | `DRAFT_DISCARDED` (폐기된 진행으로 저장 요청 시) |
| 변경 가능성 | Volatile (정리 기준 시간) |
| 출처 | FR-MEAL-016 AC-1 ~ 3, UC-MEAL-001 A6, WA-24, WA-05 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| Recognition Result 확인 중 취소 | `DISCARDED`, Meal Record 없음, 사진 정리 대상 |
| 강제 종료 후 재실행 | 결과 복원 없음 |
| 취소 후 같은 진행으로 저장 요청 | 위반 |
| 업로드 후 정리 기준 시간 경과한 임시 사진 | 정리 (값 TBD) |

### BR-MEAL-020 저장된 Meal Record의 Meal Photo 변경 금지

| 항목 | 내용 |
|---|---|
| 분류 | 불변 조건 |
| 규칙 | Meal Record 수정으로 Meal Photo를 추가·교체·제거하지 않는다. 수정 대상은 Food Item(종류·양, 허용 시 추가·제외)과 식사 일시뿐이다. |
| 적용 대상 | Meal Record.mealPhotoId |
| 위반 시 | `MEAL_PHOTO_IMMUTABLE` |
| 변경 가능성 | Stable |
| 출처 | FR-MEAL-018 AC-3 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| 양 수정 | 허용 (사진 그대로) |
| 사진 교체 요청 | 위반 |

### BR-MEAL-021 동시 수정 충돌

| 항목 | 내용 |
|---|---|
| 분류 | 상태 전이 조건 |
| 규칙 | Meal Record 수정은 User가 수정을 시작할 때 본 version과 현재 version이 같을 때만 반영하고, 반영하면 version을 1 올린다. 다르면 반영하지 않는다. 수정 중 다른 기기에서 삭제되었으면 `MEAL_RECORD_NOT_FOUND`이다. |
| 적용 대상 | Meal Record.version |
| 위반 시 | `MEAL_RECORD_CONFLICT` (이번 수정 미저장, 최신 내용 안내) |
| 변경 가능성 | Stable |
| 출처 | FR-MEAL-018 AC-2, NFR-INTEG-002, WA-28 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| 기준 version 3, 현재 3 | 허용 (version 4) |
| 기기 A·B 모두 version 3에서 수정, A 먼저 저장 | A 허용, B 위반 (경계) |

### BR-MEAL-022 Meal Record 삭제 멱등

| 항목 | 내용 |
|---|---|
| 분류 | 판정 / 정책 |
| 규칙 | User가 확인한 Meal Record 삭제는 이미 삭제된 Meal Record에 다시 요청해도 삭제 성공과 같은 결과이다. 삭제된 Meal Record의 조회·수정 요청은 대상 없음이다. 삭제는 복구할 수 없다. |
| 적용 대상 | Meal Record |
| 위반 시 | `MEAL_RECORD_NOT_FOUND` (조회·수정 시. 삭제 요청은 성공 응답) |
| 변경 가능성 | Stable |
| 출처 | FR-MEAL-019 AC-2, FR-MEAL-017 AC-2, NFR-REL-002 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| 삭제 요청 | 삭제 |
| 같은 삭제 요청 2회 | 두 번째도 성공 응답 (경계) |
| 삭제된 기록 조회 | 위반 |

### BR-MEAL-023 Meal Record 삭제 시 Meal Photo 삭제

| 항목 | 내용 |
|---|---|
| 분류 | 판정 / 정책 |
| 규칙 | Meal Record를 삭제하면 연결된 Meal Photo도 삭제한다. Meal Photo 삭제만 실패하면 Meal Record 삭제는 완료로 보고, Meal Photo는 `DISCARD_PENDING` + `MEAL_PHOTO_REMOVAL` Cleanup Task로 정리한다. |
| 적용 대상 | Meal Photo.status, Cleanup Task |
| 위반 시 | 오류 없음 (Cleanup Task 생성) |
| 변경 가능성 | Stable |
| 출처 | FR-MEAL-019 AC-3, WA-16 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| 사진 있는 Meal Record 삭제 | Meal Record·Meal Photo 삭제 |
| 사진 삭제만 실패 | Meal Record 삭제 완료, 사진 정리 대상 |

### BR-MEAL-024 Food Item 재계산

| 항목 | 내용 |
|---|---|
| 분류 | 판정 / 정책 |
| 규칙 | Food Item 종류(이름)를 바꾸거나 Food Item을 텍스트로 추가하면 AI 텍스트 추정으로 Calorie·Macro를 다시 구한다 (사용 수 포함, AS-02). 양만 바꾸면 Calorie·Macro를 다시 구하며 방식(비례 계산 / AI 재추정)은 Architecture에서 정한다. 재계산 결과의 값 출처는 `AI_ESTIMATED`이다. 재계산이 실패하면(AI 오류, 한도 도달) 수정 전 값을 유지한다. |
| 적용 대상 | Food Item, Food Item Value, Recognition Result |
| 위반 시 | `RECALCULATION_FAILED` (수정 전 값 유지) |
| 변경 가능성 | Stable |
| 출처 | FR-MEAL-009 AC-1 ~ 3, FR-MEAL-010, FR-MEAL-018, UC-MEAL-001 A2·A3, WA-08 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| 양 200 g → 400 g | Calorie·Macro 재계산, 합계 갱신 |
| 종류 "라면" → "우동" | AI 추정 값으로 갱신, 사용 수 1 증가 |
| 종류 변경 중 AI 오류 | 위반 (이전 값 유지, 사용 수 변화 없음) |

### BR-MEAL-025 Direct Entry 제공 조건

| 항목 | 내용 |
|---|---|
| 분류 | 판정 / 정책 |
| 규칙 | Direct Entry는 (1) User의 Recognition Limit 도달, (2) 전체 하루 AI 호출 상한 도달, (3) AI Food Recognition Service 장애로 인식·추정이 실패했을 때 제공한다. 그 밖의 경우 제공 여부와 Server System이 이 조건을 강제할지는 TBD (OQ-DOMAIN-008). |
| 적용 대상 | Meal Recording Draft (`DIRECT_ENTRY` 전환) |
| 위반 시 | `DIRECT_ENTRY_NOT_AVAILABLE` (Server 강제 시) |
| 변경 가능성 | Volatile |
| 출처 | FR-MEAL-020, FR-MEAL-007, FR-MEAL-008, FR-MEAL-012 AC-5, UC-MEAL-001 A9, WA-39 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| 사용 수 = Limit 상태에서 기록 시작 | Direct Entry 제공 |
| AI 장애로 인식 실패 | Direct Entry 제공 |
| AI 정상, 한도 여유 | TBD (OQ-DOMAIN-008, 현재 화면 미노출) |

### BR-MEAL-026 Direct Entry는 AI를 쓰지 않음

| 항목 | 내용 |
|---|---|
| 분류 | 불변 조건 |
| 규칙 | Direct Entry 저장은 AI Food Recognition Service를 호출하지 않고, Recognition Limit·전체 하루 AI 호출 사용 수를 바꾸지 않는다. 저장·중복 방지·집계 규칙은 다른 Meal Record와 같다. |
| 적용 대상 | Meal Recording Draft (`DIRECT_ENTRY`), Daily Recognition Usage |
| 위반 시 | 오류 없음 |
| 변경 가능성 | Stable |
| 출처 | FR-MEAL-020 AC-2·3, WA-39 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| 사용 수 30/30에서 Direct Entry 저장 | 저장, 사용 수 30/30 그대로 |
| AI 장애 중 Direct Entry 저장 | 저장, AI 호출 0회 |

### BR-MEAL-027 Recognition Limit

| 항목 | 내용 |
|---|---|
| 분류 | 판정 / 정책 |
| 규칙 | AI를 호출하는 요청(Meal Photo 인식, Manual Entry 추정, Food Item 종류 변경·추가 재추정)은 그날 User 사용 수가 Recognition Limit 미만일 때만 AI를 호출한다. Recognition Limit 기본값은 30회이며 코드 변경 없이 바꿀 수 있다. 사용 수는 Recognition Limit을 넘지 않는다. 한도에 도달하면 다음 날 00:00 이후 가능함을 안내하고 Direct Entry를 제공한다. 기존 Meal Record 조회·삭제·식사 일시만 바꾸는 수정은 제한하지 않는다. |
| 적용 대상 | Daily Recognition Usage.usedCount, Recognition Limit |
| 위반 시 | `RECOGNITION_LIMIT_EXCEEDED` (AI 호출 없음, 데이터 변경 없음) |
| 변경 가능성 | Volatile (WA-14, 사용자 확인 대기 Q-17) |
| 출처 | FR-MEAL-012 AC-1·4·5, UC-MEAL-001 E5, NFR-OPER-002, WA-14 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| Limit 30, 사용 29 | 허용 (호출 후 30) |
| Limit 30, 사용 30 | 위반 (경계) |
| Limit 3으로 설정, 4번째 요청 | 위반 |
| 사용 30에서 식사 일시만 수정 | 허용 |

### BR-MEAL-028 사용 수 포함 기준

| 항목 | 내용 |
|---|---|
| 분류 | 판정 / 정책 |
| 규칙 | AI Food Recognition Service를 실제 호출했고 서비스 오류·시간 초과가 아닌 응답을 받은 요청만 사용 수를 1 늘린다 (인식 성공과 "음식 없음"·비정상 응답 포함). 늘리지 않는 경우 : 서비스 오류·시간 초과로 실패한 요청, 입력·사진 검증 거부, 한도 거부, 요청 전 다시 촬영, 저장·저장 재시도, Direct Entry. 이미 늘린 사용 수는 취소·폐기해도 되돌리지 않는다. 자동 재시도 끝에 성공한 한 요청은 1회로 센다. |
| 적용 대상 | Daily Recognition Usage.usedCount, Daily AI Call Usage.callCount |
| 위반 시 | 오류 없음 (계산 규칙) |
| 변경 가능성 | Stable (사용자 확인 대기 Q-24) |
| 출처 | FR-MEAL-012 AC-2, FR-MEAL-004 AC-2, FR-MEAL-007 AC-3, FR-MEAL-008 AC-2, FR-MEAL-011 AC-4, FR-MEAL-015 AC-4, FR-MEAL-016, WA-25, AS-02 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| 인식 성공 | +1 |
| 음식 없는 사진 (인식 실패) | +1 |
| AI 서비스 오류 | +0 |
| 5MB 초과 사진 거부 | +0 |
| 저장 재시도 | +0 |
| 결과 확인 후 취소 | 이미 반영된 +1 유지 |

### BR-MEAL-029 Recognition Limit 하루 경계

| 항목 | 내용 |
|---|---|
| 분류 | 계산 |
| 규칙 | 사용 수를 세는 하루는 **요청 시점** User 기기 시간대의 00:00 ~ 24:00이다. 날짜가 바뀌면 사용 수는 0부터 다시 센다. |
| 적용 대상 | Daily Recognition Usage.usageDate |
| 위반 시 | 오류 없음 (계산 규칙) |
| 변경 가능성 | Stable (DA-07) |
| 출처 | FR-MEAL-012 AC-3, WA-22 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| Asia/Seoul 23:59 요청 | 그날 사용 수 |
| Asia/Seoul 00:00 요청 | 다음 날 사용 수 0부터 (경계) |

### BR-MEAL-030 전체 하루 AI 호출 상한

| 항목 | 내용 |
|---|---|
| 분류 | 판정 / 정책 |
| 규칙 | 전체 하루 AI 호출 상한이 활성화되어 있으면, 그날 전체 사용 수(BR-MEAL-028 기준)가 상한 미만일 때만 AI를 호출한다. 기본은 비활성이며 상한 값과 활성 여부는 설정값이다. 도달 시 처리는 Recognition Limit 도달과 같다 (Direct Entry 제공). 하루의 기준 시간대는 TBD (OQ-DOMAIN-007). |
| 적용 대상 | Daily AI Call Usage.callCount, Daily AI Call Cap |
| 위반 시 | `AI_DAILY_CAP_REACHED` |
| 변경 가능성 | Volatile (WA-38) |
| 출처 | FR-MEAL-012, NFR-OPER-003, WA-38 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| 상한 비활성, 전체 10,000회 | 허용 |
| 상한 500 활성, 전체 499 | 허용 |
| 상한 500 활성, 전체 500 | 위반 (경계) |

### BR-MEAL-031 AI 서비스 장애 시 결과 없음

| 항목 | 내용 |
|---|---|
| 분류 | 상태 전이 조건 |
| 규칙 | AI Food Recognition Service가 오류를 반환하거나 호출 시간 한도를 넘으면(자동 재시도 후에도 실패) 그 요청은 Recognition Result 없이 일시적 실패로 끝나고 Meal Record를 만들지 않는다. User는 재시도 또는 Direct Entry를 할 수 있다. 재시도 횟수·시간 한도는 TBD (Architecture, NFR-REL-005, 008). |
| 적용 대상 | Meal Recording Draft.status (`AI_UNAVAILABLE`) |
| 위반 시 | `AI_SERVICE_UNAVAILABLE` |
| 변경 가능성 | Stable |
| 출처 | FR-MEAL-008 AC-1 ~ 3, UC-MEAL-001 E3, NFR-AVAIL-004 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| AI 정상 응답 | 결과 |
| AI 오류 응답 | 위반 (`AI_UNAVAILABLE`, 사용 수 변화 없음) |
| 시간 한도 초과 | 위반 |

---

## 4. Intake (INTAKE)

BC-05의 규칙은 상태를 바꾸지 않는 계산·판정이다. 계산 결과의 반올림·표현은 Screen 단계에서 정한다 (NFR-INTEG-004 TBD).

### BR-INTAKE-001 Daily Intake 계산

| 항목 | 내용 |
|---|---|
| 분류 | 계산 |
| 규칙 | 날짜 D의 Daily Intake = Meal Date가 D인 그 User의 모든 Meal Record에 대해 총 Calorie 합, 탄수화물·단백질·지방 합(BR-INTAKE-002), Meal Record 수. 저장되지 않은 식사 기록 진행은 포함하지 않는다. |
| 적용 대상 | Daily Intake |
| 위반 시 | 오류 없음 (계산 규칙) |
| 변경 가능성 | Stable |
| 출처 | FR-INTAKE-001 AC-1 ~ 3, FR-MEAL-015 AC-1, FR-MEAL-020 AC-1, UC-INTAKE-001 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| D에 500·600·700 kcal | 1,800 kcal, 3건 |
| D 23:30 기록 1건, D+1 00:30 기록 1건 | D에 1건, D+1에 1건 (경계, BR-MEAL-016) |
| Direct Entry 450 kcal 포함 | 다른 기록과 같이 합산 |

### BR-INTAKE-002 Macro 입력 없음 집계

| 항목 | 내용 |
|---|---|
| 분류 | 계산 |
| 규칙 | Macro 합계(Meal Record, Daily Intake, 월간)는 값이 있는 Food Item만 더하고 "입력 없음"은 0으로 보지 않고 제외한다. 합계 대상 중 "입력 없음"이 1개라도 있으면 그 합계에 "일부 Macro 입력 없음" 표시를 함께 둔다. 모든 대상이 "입력 없음"이면 합계도 "입력 없음"이다. |
| 적용 대상 | Nutrition 합계, Daily Intake, Monthly Eating Habit |
| 위반 시 | 오류 없음 (계산 규칙) |
| 변경 가능성 | Volatile (작업 가정 DA-03, OQ-DOMAIN-003) |
| 출처 | FR-MEAL-020 AC-4 ("집계 시 처리 규칙은 TASK-00000005"), FR-INTAKE-001 AC-2, FR-INTAKE-009, AS-08 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| 단백질 20 g + 30 g | 50 g |
| 단백질 20 g + 입력 없음 | 20 g, 일부 입력 없음 표시 |
| 단백질 입력 없음 + 입력 없음 | 입력 없음 |
| 단백질 0 g + 입력 없음 | 0 g, 일부 입력 없음 표시 (경계) |

### BR-INTAKE-003 Goal 대비 남은 양·초과량

| 항목 | 내용 |
|---|---|
| 분류 | 계산 |
| 규칙 | 날짜 D의 적용 Goal G(BR-INTAKE-004)와 섭취 I(총 Calorie)에 대해 I ≤ G이면 남은 Calorie = G − I, I > G이면 초과량 = I − G 이다. |
| 적용 대상 | Goal Comparison |
| 위반 시 | 오류 없음 (계산 규칙) |
| 변경 가능성 | Stable |
| 출처 | FR-INTAKE-002 AC-1·2, UC-INTAKE-001 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| G 2,000, I 1,800 | 남은 200 kcal |
| G 2,000, I 2,000 | 남은 0 kcal (경계) |
| G 2,000, I 2,300 | 초과 300 kcal |

### BR-INTAKE-004 날짜에 적용하는 Goal

| 항목 | 내용 |
|---|---|
| 분류 | 판정 / 정책 |
| 규칙 | Daily Intake 판정과 월간 목표 달성 판정에는 그 날짜에 적용되는 Daily Calorie Goal(BR-USER-003)을 쓴다. |
| 적용 대상 | Goal Comparison, Goal Achievement Day |
| 위반 시 | 오류 없음 |
| 변경 가능성 | Volatile (DA-01, OQ-DOMAIN-001) |
| 출처 | FR-INTAKE-002, FR-INTAKE-008, UC-USER-001 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| 12-10에 Goal 2,000 → 1,800 변경, 12-05 조회 | G = 2,000 |
| 같은 조건 12-10 조회 | G = 1,800 |

### BR-INTAKE-005 목표 달성일 판정

| 항목 | 내용 |
|---|---|
| 분류 | 판정 / 정책 |
| 규칙 | 날짜 D는 Meal Record가 1건 이상이고 Daily Intake 총 Calorie ≤ 적용 Goal이면 달성일, Meal Record가 1건 이상이고 Goal을 넘으면 미달성일이다. Meal Record가 없는 날은 판정에서 제외한다. 월간 달성 일수는 "달성일 수 / 기록한 날 수"로 함께 보여 준다. |
| 적용 대상 | Goal Achievement Day, Monthly Eating Habit |
| 위반 시 | 오류 없음 |
| 변경 가능성 | Volatile (WA-32, 사용자 확인 대기 Q-31) |
| 출처 | FR-INTAKE-008 AC-1·2, UC-INTAKE-002 A3, WA-32 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| G 2,000, I 2,000 | 달성 (경계) |
| G 2,000, I 2,001 | 미달성 (경계) |
| 기록 없음 | 제외 |
| G 2,000, 기록 1건 0 kcal (물) | 달성 |

### BR-INTAKE-006 월간 집계 기간

| 항목 | 내용 |
|---|---|
| 분류 | 시간 규칙 |
| 규칙 | 월 M의 집계 대상 날짜는 M의 1일 ~ 말일이다. 진행 중인 달(현재 User 기기 시간대 기준)은 1일 ~ 오늘까지만 집계·판정하고, 오늘 이후 날짜는 포함하지 않는다. 기록 없는 지난 날짜는 "기록 없음"이다. 월 소속은 Meal Date로 판단한다. |
| 적용 대상 | Year Month, Monthly Eating Habit |
| 위반 시 | 오류 없음 |
| 변경 가능성 | Stable |
| 출처 | FR-INTAKE-012 AC-1·2, UC-INTAKE-002 A1 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| 지난달 (11월) | 11-01 ~ 11-30 |
| 이번 달, 오늘 12-12 | 12-01 ~ 12-12 (12-13 이후 제외, 경계) |
| 12-31 23:30 Meal Date 기록 | 12월에 포함 |

### BR-INTAKE-007 Macro 비율

| 항목 | 내용 |
|---|---|
| 분류 | 계산 |
| 규칙 | 월간 Macro 비율은 Calorie 비중이다. 탄수화물 kcal = 탄수화물 g × 4, 단백질 kcal = 단백질 g × 4, 지방 kcal = 지방 g × 9, 각 비율 = 해당 kcal / 세 kcal 합. 세 kcal 합이 0이면 비율은 "없음"이다. Macro 합계는 BR-INTAKE-002를 따른다. |
| 적용 대상 | Macro Ratio |
| 위반 시 | 오류 없음 |
| 변경 가능성 | Volatile (WA-37, 사용자 확인 대기 Q-36) |
| 출처 | FR-INTAKE-009 AC-1 ~ 3, WA-37, D-03 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| 탄 100 g, 단 50 g, 지 20 g | 400 : 200 : 180 kcal → 약 51% : 26% : 23% |
| 탄 0, 단 0, 지 0 | 비율 없음 (경계) |
| 지방만 10 g | 0% : 0% : 100% |

### BR-INTAKE-008 식사 시간대 구간

| 항목 | 내용 |
|---|---|
| 분류 | 판정 / 정책 |
| 규칙 | Meal Record의 식사 시간대는 식사 일시를 그 Meal Record에 저장된 시간대의 현지 시각으로 보아 아침 05:00 ~ 10:00, 점심 10:00 ~ 15:00, 저녁 15:00 ~ 21:00, 야식 21:00 ~ 05:00 으로 정한다. 경계 시각은 뒤 구간에 포함한다. 식사 구분을 입력받지 않는다. |
| 적용 대상 | Meal Time Slot |
| 위반 시 | 오류 없음 |
| 변경 가능성 | Volatile (WA-37, 사용자 확인 대기 Q-36) |
| 출처 | FR-INTAKE-011 AC-1·2, WA-37, AS-09 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| 04:30 | 야식 |
| 05:00 | 아침 (경계) |
| 10:00 | 점심 (경계) |
| 21:00 | 야식 (경계) |

### BR-INTAKE-009 집계 일관성

| 항목 | 내용 |
|---|---|
| 분류 | 불변 조건 |
| 규칙 | Daily Intake 합계는 그 날짜 Meal Record 합과 같고, 월간 추이의 각 날짜 값은 같은 날짜의 Daily Intake와 같으며, 월간 Macro 합계·시간대 분포 합은 그 달 Meal Record 합·수와 같다. Meal Record 저장·수정·삭제(식사 일시 변경으로 날짜가 바뀌는 경우 포함) 직후 조회에 반영된다. |
| 적용 대상 | Daily Intake, Monthly Eating Habit |
| 위반 시 | `AGGREGATE_INCONSISTENT` (내부 일관성 오류) |
| 변경 가능성 | Stable |
| 출처 | FR-INTAKE-007 AC-1, FR-INTAKE-009 AC-1, FR-INTAKE-011 AC-1, FR-MEAL-013 AC-4, FR-MEAL-018 AC-1, FR-MEAL-019 AC-1, NFR-INTEG-001 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| 오늘 기록의 식사 일시를 어제로 수정 | 어제 Daily Intake에 포함, 오늘에서 빠짐 |
| 기록 삭제 | 해당 날짜 합계에서 빠짐 |
| 월간 12-05 값 ≠ 12-05 Daily Intake | 위반 |

### BR-INTAKE-010 기록 있는 날짜

| 항목 | 내용 |
|---|---|
| 분류 | 판정 / 정책 |
| 규칙 | 식사 기록 달력에서 "기록 있음" 날짜는 그 날짜를 Meal Date로 하는 Meal Record가 1건 이상인 날이다. |
| 적용 대상 | Monthly Eating Habit (달력) |
| 위반 시 | 오류 없음 |
| 변경 가능성 | Stable |
| 출처 | FR-INTAKE-010 AC-1·2, WA-07 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| 12-05 기록 2건 | 기록 있음 |
| 12-06 기록 0건 | 기록 없음 |
| 12-07 유일한 기록 삭제 후 | 기록 없음 (경계) |

### BR-INTAKE-011 기록 없는 날·달

| 항목 | 내용 |
|---|---|
| 분류 | 계산 |
| 규칙 | Meal Record가 없는 날의 Daily Intake는 0 kcal(Macro 합계 0 g, Meal Record 0건)이며 Goal과 함께 보여 준다. 집계 기간 안 Meal Record가 0건인 달은 "기록 없음"이며 오류가 아니다. |
| 적용 대상 | Daily Intake, Monthly Eating Habit |
| 위반 시 | 오류 없음 |
| 변경 가능성 | Stable |
| 출처 | FR-INTAKE-005 AC-1, FR-INTAKE-013 AC-1, UC-INTAKE-001 A4, UC-INTAKE-002 E1 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| 새 Account 오늘 | 0 kcal, Goal 2,000 kcal |
| 기록 없는 달 | 기록 없음 (오류 아님) |

---

## 5. Operations (OPS)

Actor는 Operator이다. 실제 Host 주소·계정은 쓰지 않고 Host 역할(Test / Stage / Pub Host)만 쓴다.

### BR-OPS-001 Release 버전 유일

| 항목 | 내용 |
|---|---|
| 분류 | 불변 조건 |
| 규칙 | Release 버전은 Release Package마다 유일하며, 이미 있는 버전으로 다시 만들지 않는다. 한 Release는 패키지 하나로 모든 환경에 설치하고 환경별로 다시 만들지 않는다. |
| 적용 대상 | Release Package.releaseVersion |
| 위반 시 | `RELEASE_VERSION_ALREADY_EXISTS` (기존 패키지 유지) |
| 변경 가능성 | Stable |
| 출처 | FR-OPS-001, FR-OPS-002, NFR-DEPLOY-004 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| 새 버전 1.2.0 | 허용 |
| 이미 있는 1.1.0 | 위반 |

### BR-OPS-002 무결성 일치

| 항목 | 내용 |
|---|---|
| 분류 | 검증 |
| 규칙 | Host에 복사한 Release Package의 무결성 값이 생성 시 값과 같을 때만 설치한다. |
| 적용 대상 | Release Package.integrityValue, Deployment Run |
| 위반 시 | `PACKAGE_INTEGRITY_MISMATCH` (설치 중단, 서비스 영향 없음) |
| 변경 가능성 | Stable |
| 출처 | FR-OPS-003 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| 값 일치 | 허용 |
| 복사 중 끊겨 값 불일치 | 위반 |

### BR-OPS-003 Test Host 확인 후 Pub·Stage 설치

| 항목 | 내용 |
|---|---|
| 분류 | 상태 전이 조건 |
| 규칙 | Pub Host·Stage Host에는 같은 Release 버전·같은 무결성 값의 Verification Record가 있는(`VERIFIED`) Release Package만 설치한다. |
| 적용 대상 | Deployment Run (hostRole `PUB`, `STAGE`), Release Package.status |
| 위반 시 | `VERIFICATION_RECORD_REQUIRED` (중단, 서비스 영향 없음) |
| 변경 가능성 | Stable |
| 출처 | FR-OPS-004, NFR-AUDIT-001 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| `VERIFIED` 1.2.0 → Pub | 허용 |
| `BUILT` 1.2.0 → Pub | 위반 |
| Verification Record 무결성 값 ≠ 패키지 값 | 위반 |
| `BUILT` 1.2.0 → Test | 허용 (Test는 조건 없음) |

### BR-OPS-004 같은 버전 운영 중이면 중단

| 항목 | 내용 |
|---|---|
| 분류 | 상태 전이 조건 |
| 규칙 | 대상 Host에서 같은 Release 버전이 이미 운영 중이면 배포하지 않는다. |
| 적용 대상 | Deployment Run (`DEPLOY`) |
| 위반 시 | `VERSION_ALREADY_DEPLOYED` |
| 변경 가능성 | Stable |
| 출처 | FR-OPS-004 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| Pub 운영 1.1.0, 배포 1.2.0 | 허용 |
| Pub 운영 1.2.0, 배포 1.2.0 | 위반 |

### BR-OPS-005 Host별 동시 실행 금지

| 항목 | 내용 |
|---|---|
| 분류 | 상태 전이 조건 |
| 규칙 | 같은 Host에는 `IN_PROGRESS` Deployment Run이 최대 1개이다. 나중에 시작한 배포·되돌리기는 중단한다. 다른 Host의 실행은 영향이 없다. |
| 적용 대상 | Deployment Run.status |
| 위반 시 | `DEPLOYMENT_IN_PROGRESS` |
| 변경 가능성 | Stable |
| 출처 | FR-OPS-007 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| Pub 실행 없음, 배포 시작 | 허용 |
| Pub 배포 진행 중, Pub 되돌리기 시작 | 위반 |
| Pub 배포 진행 중, Test 배포 시작 | 허용 |

### BR-OPS-006 되돌리기 대상 필요

| 항목 | 내용 |
|---|---|
| 분류 | 상태 전이 조건 |
| 규칙 | 되돌리기는 대상 Host에 직전 정상(`SUCCEEDED`) 버전 기록이 있을 때만 진행한다. |
| 적용 대상 | Deployment Run (`ROLLBACK`).previousVersion |
| 위반 시 | `NO_PREVIOUS_VERSION` |
| 변경 가능성 | Stable |
| 출처 | FR-OPS-006, NFR-RECOVERY-002 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| 1.1.0 → 1.2.0 배포 후 되돌리기 | 허용 (1.1.0) |
| 최초 배포만 있는 Host 되돌리기 | 위반 |

### BR-OPS-007 Verification Record 생성 조건

| 항목 | 내용 |
|---|---|
| 분류 | 판정 / 정책 |
| 규칙 | Verification Record는 Test Host에서 Service Health Verification의 모든 항목(Container·Health, 버전·배포 기록 일치, 대표 기능, 외부 연동, 최근 Log 오류)이 통과했을 때만 만든다. 다른 Host의 확인과 정기 점검은 결과만 보고하고 기록을 만들지 않는다. |
| 적용 대상 | Verification Record, Release Package.status (`BUILT` → `VERIFIED`) |
| 위반 시 | `VERIFICATION_FAILED` (기록 없음, 실패 항목 보고) |
| 변경 가능성 | Stable |
| 출처 | FR-OPS-008, NFR-AUDIT-001 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| Test Host 모든 항목 통과 | 기록 생성 |
| Test Host 외부 연동 1개 실패 | 위반 |
| Pub Host 모든 항목 통과 | 기록 없음 (결과만 보고) |

### BR-OPS-008 Database 비호환 되돌리기 중단

| 항목 | 내용 |
|---|---|
| 분류 | 상태 전이 조건 |
| 규칙 | 현재 버전의 Database 변경이 이전 버전과 호환되지 않으면 되돌리기를 중단한다. 조치 방식은 TBD (배포·운영 설계). |
| 적용 대상 | Deployment Run (`ROLLBACK`) |
| 위반 시 | `ROLLBACK_INCOMPATIBLE` |
| 변경 가능성 | Stable |
| 출처 | FR-OPS-006 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| Database 변경 없는 Release 되돌리기 | 허용 |
| 이전 버전이 읽을 수 없는 Database 변경이 있는 Release | 위반 |

---

## 6. Common (COM)

### BR-COM-001 최소 지원 App 버전

| 항목 | 내용 |
|---|---|
| 분류 | 검증 |
| 규칙 | Server System은 최소 지원 App 버전보다 낮은 Mobile App 버전의 요청을 처리하지 않고 업데이트를 안내한다. 최소 지원 버전은 설정값이며 강제 업데이트 정책은 TBD (배포·운영 설계). App Variant마다 최소 버전을 따로 둘 수 있다 (WA-15). |
| 적용 대상 | App Version |
| 위반 시 | `UNSUPPORTED_APP_VERSION` |
| 변경 가능성 | Volatile |
| 출처 | FR-COM-003, NFR-MAIN-005 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| 최소 1.2.0, 요청 1.3.0 | 허용 |
| 최소 1.2.0, 요청 1.2.0 | 허용 (경계) |
| 최소 1.2.0, 요청 1.1.9 | 위반 |

### BR-COM-002 실패한 Command는 상태를 바꾸지 않음

| 항목 | 내용 |
|---|---|
| 분류 | 불변 조건 |
| 규칙 | Command가 검증 위반·내부 오류·저장소 장애로 실패하면 그 Command가 바꾸려던 상태는 하나도 반영되지 않는다 (부분 반영 없음). 예외는 이미 외부 AI를 호출해 반영한 사용 수(BR-MEAL-028)와 Cleanup Task로 넘긴 정리 대상이다. |
| 적용 대상 | 모든 Aggregate |
| 위반 시 | `SERVICE_TEMPORARILY_UNAVAILABLE` (일시적 오류 안내) |
| 변경 가능성 | Stable |
| 출처 | FR-COM-002, NFR-REL-004, FR-USER-001 (저장 실패 시 기존 값 유지), FR-MEAL-018 |
| Status | Active |

| 입력 | 결과 |
|---|---|
| Goal 변경 중 저장소 장애 | 기존 Goal 유지 |
| Meal Record 저장 중 Meal Photo 연결 실패 | Meal Record 없음 |

---

## 7. 판정 위치 요약 (Command → Rule)

| Command | Aggregate | 적용 Rule |
|---|---|---|
| SNS Login / 첫 등록 | Account | BR-AUTH-001 ~ 004, 008, 019 |
| Email Sign Up | Account | BR-AUTH-005 ~ 008, 011 |
| Email 인증 | Account, Email Link | BR-AUTH-010 |
| Email Login | Account, Login Session | BR-AUTH-009, 013, 014, 019 |
| 비밀번호 재설정 요청 / 새 비밀번호 설정 | Email Link, Account | BR-AUTH-007, 010 ~ 012, 021 |
| Login Session 갱신 / Logout | Login Session | BR-AUTH-017, 018 |
| Daily Calorie Goal 변경 / 기본값 복원 | Daily Calorie Goal | BR-USER-001 ~ 003 |
| Account Deletion 시작 / 완료 | Account, (각 Context) | BR-USER-004 ~ 011 |
| Meal Photo 등록 | Meal Photo, Meal Recording Draft | BR-MEAL-001 ~ 004, 013 |
| Food Recognition / Manual Entry 추정 | Meal Recording Draft, Daily Recognition Usage | BR-MEAL-005 ~ 009, 027 ~ 031 |
| Recognition Result 수정 | Meal Recording Draft | BR-MEAL-008, 009, 012, 024, 027 |
| Direct Entry 저장 | Meal Recording Draft, Meal Record | BR-MEAL-007, 008, 010 ~ 012, 025, 026 |
| Meal Record 저장 | Meal Record, Meal Photo | BR-MEAL-006, 012, 014 ~ 018 |
| 식사 기록 취소 | Meal Recording Draft, Meal Photo | BR-MEAL-019 |
| Meal Record 수정 | Meal Record | BR-MEAL-008, 009, 012, 014, 015, 020, 021, 024 |
| Meal Record 삭제 | Meal Record, Meal Photo | BR-MEAL-022, 023 |
| Daily Intake / Monthly Eating Habit 계산 | (계산) | BR-INTAKE-001 ~ 011 |
| Release Package 생성 / 배포 / 되돌리기 / 확인 | Release Package, Deployment Run, Verification Record | BR-OPS-001 ~ 008 |

---

## 8. 오류 코드 목록

Business Rule 위반 시 오류 코드 58개와 상태 전이 전용 오류 코드 2개, 합계 60개다. 같은 코드를 여러 Rule이 쓰면 Rule을 모두 적었다. "내부 일관성 오류"는 User 입력이 아니라 시스템 결함을 뜻한다.

| 오류 코드 | Rule / 출처 | 의미 |
|---|---|---|
| `UNSUPPORTED_LOGIN_METHOD` | BR-AUTH-001 | 기기 OS별 Login Method 위반 |
| `INVALID_SNS_CREDENTIAL` | BR-AUTH-002 | SNS 인증 결과 검증 위반 |
| `ACCOUNT_ALREADY_EXISTS` | BR-AUTH-003 | Login Method 하나에 Account 하나 위반 |
| `ACCOUNT_LINKING_NOT_SUPPORTED` | BR-AUTH-004 | Login Method별 별도 Account 위반 |
| `EMAIL_ALREADY_REGISTERED` | BR-AUTH-005 | Email Login Account의 Email 유일성 위반 |
| `INVALID_EMAIL_FORMAT` | BR-AUTH-006 | Email 주소 형식 위반 |
| `PASSWORD_POLICY_VIOLATION` | BR-AUTH-007 | 비밀번호 규칙 위반 |
| `CONSENT_REQUIRED` | BR-AUTH-008 | 필수 동의 후 Account 생성 위반 |
| `EMAIL_NOT_VERIFIED` | BR-AUTH-009 | Email 인증 전 로그인 불가 위반 |
| `EMAIL_LINK_INVALID` | BR-AUTH-010 | Email Link 유효성 위반 |
| `EMAIL_REQUEST_RATE_LIMITED` | BR-AUTH-011 | 메일 발송 요청 제한 위반 |
| `INVALID_CREDENTIALS` | BR-AUTH-013, BR-AUTH-021 | 로그인 실패 응답 구분 없음 위반 |
| `LOGIN_ATTEMPTS_EXCEEDED` | BR-AUTH-014 | 로그인 반복 실패 제한 위반 |
| `AUTHENTICATION_REQUIRED` | BR-AUTH-015 | 유효한 Login Session 필수 위반 |
| `MEAL_RECORD_NOT_FOUND` | BR-AUTH-016, BR-MEAL-022 | 본인 데이터만 접근 위반 |
| `SESSION_EXPIRED` | BR-AUTH-017 | Login Session 만료와 갱신 위반 |
| `SESSION_REVOKED` | BR-AUTH-018 | Logout은 해당 Login Session만 종료 위반 |
| `ACCOUNT_DELETED` | BR-AUTH-019 | 삭제 중·삭제된 Account 요청 거부 위반 |
| `INVALID_CALORIE_GOAL` | BR-USER-001 | Daily Calorie Goal 허용 범위 위반 |
| `DELETION_NOT_CONFIRMED` | BR-USER-004 | Account Deletion 최종 확인 위반 |
| `ACCOUNT_DELETION_INCOMPLETE` | BR-USER-005 | Account Deletion 삭제 범위 위반 |
| `ACCOUNT_DELETION_IN_PROGRESS` | BR-USER-006, BR-USER-007 | Account Deletion 단일 처리 위반 |
| `CLEANUP_RETRY_EXHAUSTED` | BR-USER-009 | 삭제 실패분 재시도와 Operator 확인 위반 |
| `PERSONAL_DATA_NOT_ALLOWED` | BR-USER-010 | 삭제 기록 내용 제한 위반 |
| `UNSUPPORTED_PHOTO_FORMAT` | BR-MEAL-001 | Meal Photo 형식 위반 |
| `PHOTO_TOO_LARGE` | BR-MEAL-002 | Meal Photo 크기 위반 |
| `INVALID_PHOTO_FILE` | BR-MEAL-003 | 손상된 Meal Photo 거부 위반 |
| `MULTIPLE_PHOTOS_NOT_ALLOWED` | BR-MEAL-004 | 식사 기록 진행당 Meal Photo 1장 위반 |
| `FOOD_NOT_RECOGNIZED` | BR-MEAL-005 | Recognition Result 정상성 위반 |
| `TOTAL_MISMATCH` | BR-MEAL-006 | 합계 계산 위반 |
| `INVALID_FOOD_NAME` | BR-MEAL-008 | 음식 이름 위반 |
| `INVALID_FOOD_QUANTITY` | BR-MEAL-009 | 음식 양 위반 |
| `INVALID_CALORIE` | BR-MEAL-010 | Calorie 값 위반 |
| `INVALID_MACRO` | BR-MEAL-011 | Macro 값과 입력 없음 위반 |
| `FOOD_ITEM_REQUIRED` | BR-MEAL-012 | Food Item 최소 1개 위반 |
| `INVALID_MEAL_DATETIME` | BR-MEAL-014 | 식사 일시 허용 범위 위반 |
| `TIME_ZONE_REQUIRED` | BR-MEAL-015 | 식사 일시 저장 기준 위반 |
| `MEAL_RECORD_ALREADY_SAVED` | BR-MEAL-017 | 식사 기록 진행당 Meal Record 1건 위반 |
| `MEAL_PHOTO_UNAVAILABLE` | BR-MEAL-018 | Meal Photo와 Meal Record 연결 위반 |
| `DRAFT_DISCARDED` | BR-MEAL-019 | 저장 전 취소·이탈 시 폐기 위반 |
| `MEAL_PHOTO_IMMUTABLE` | BR-MEAL-020 | 저장된 Meal Record의 Meal Photo 변경 금지 위반 |
| `MEAL_RECORD_CONFLICT` | BR-MEAL-021 | 동시 수정 충돌 위반 |
| `RECALCULATION_FAILED` | BR-MEAL-024 | Food Item 재계산 위반 |
| `DIRECT_ENTRY_NOT_AVAILABLE` | BR-MEAL-025 | Direct Entry 제공 조건 위반 |
| `RECOGNITION_LIMIT_EXCEEDED` | BR-MEAL-027 | Recognition Limit 위반 |
| `AI_DAILY_CAP_REACHED` | BR-MEAL-030 | 전체 하루 AI 호출 상한 위반 |
| `AI_SERVICE_UNAVAILABLE` | BR-MEAL-031 | AI 서비스 장애 시 결과 없음 위반 |
| `AGGREGATE_INCONSISTENT` | BR-INTAKE-009 | 집계 일관성 위반 |
| `RELEASE_VERSION_ALREADY_EXISTS` | BR-OPS-001 | Release 버전 유일 위반 |
| `PACKAGE_INTEGRITY_MISMATCH` | BR-OPS-002 | 무결성 일치 위반 |
| `VERIFICATION_RECORD_REQUIRED` | BR-OPS-003 | Test Host 확인 후 Pub·Stage 설치 위반 |
| `VERSION_ALREADY_DEPLOYED` | BR-OPS-004 | 같은 버전 운영 중이면 중단 위반 |
| `DEPLOYMENT_IN_PROGRESS` | BR-OPS-005 | Host별 동시 실행 금지 위반 |
| `NO_PREVIOUS_VERSION` | BR-OPS-006 | 되돌리기 대상 필요 위반 |
| `VERIFICATION_FAILED` | BR-OPS-007 | Verification Record 생성 조건 위반 |
| `ROLLBACK_INCOMPATIBLE` | BR-OPS-008 | Database 비호환 되돌리기 중단 위반 |
| `UNSUPPORTED_APP_VERSION` | BR-COM-001 | 최소 지원 App 버전 위반 |
| `SERVICE_TEMPORARILY_UNAVAILABLE` | BR-COM-002 | 실패한 Command는 상태를 바꾸지 않음 위반 |
| `RECOGNITION_RESULT_REQUIRED` | [state-transition.md](state-transition.md) 4절 | Recognition Result가 없는 식사 기록 진행을 (Direct Entry가 아닌 방식으로) 저장하려 함 |
| `DEPLOYMENT_ALREADY_ENDED` | [state-transition.md](state-transition.md) 8절 | 이미 끝난 Deployment Run을 다시 진행·취소하려 함 |
