# 4단계 : 신원·접근 설계 (Identity & Access)

- 작성 : TASK-00000009 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/architecture-security.md` 9절
- 참조 (재정의하지 않음) : 인증 주체별 정책·Session 정책은 [authentication.md](../../security/authentication.md) (SEC-AUTHN-001 ~ 020, SEC-SESS-001 ~ 008), 권한 모델·Permission Matrix는 [authorization.md](../../security/authorization.md) (SEC-AUTHZ-001 ~ 008). 수치(비밀번호 8 ~ 64자, 5회 실패 15분, 사용 1시간·갱신 30일 등)는 WA-51로 확정된 정책 값을 그대로 쓴다.
- 기반 구조 : CF-04 ([common-foundation.md](../common-foundation.md) 4절), ADR-005, ADR-006
- 다이어그램 : [04-identity-access.mmd](diagrams/04-identity-access.mmd), [05-sequence-authn-user-sns.mmd](diagrams/05-sequence-authn-user-sns.mmd), [05-sequence-authn-user-email.mmd](diagrams/05-sequence-authn-user-email.mmd), [05-sequence-authn-session-refresh.mmd](diagrams/05-sequence-authn-session-refresh.mmd), [05-sequence-authn-operator.mmd](diagrams/05-sequence-authn-operator.mmd), [06-sequence-authz-meal-record.mmd](diagrams/06-sequence-authz-meal-record.mmd), [06-sequence-authz-food-recognition.mmd](diagrams/06-sequence-authz-food-recognition.mmd), [06-sequence-authz-account-deletion.mmd](diagrams/06-sequence-authz-account-deletion.mmd)

## 1. 인증 주체와 구현

| 주체 (SA) | Credential | 검증 위치 (Application / 계층 / 구성 요소) | 저장 | CTRL |
|---|---|---|---|---|
| User — SNS (SA-02) | OIDC ID Token + App이 만든 nonce | backend / IA `SnsTokenVerifierGateway`(IA-IDENTITY-016) 서명 → EBR-IDENTITY-002 내용 판정 → ABR-IDENTITY-001 재사용 확인 | 사용 기록 (provider, credentialId, 만료 시각)만 | CTRL-AUTH-008, 009 |
| User — Email (SA-02) | 정규화 Email + 비밀번호 | backend / ABR-IDENTITY-006 + FD Argon2id (FD-IDENTITY-004) | Argon2id Hash | CTRL-AUTH-010 ~ 014 |
| User — Login Session (SA-02) | 사용 Credential(Bearer) / 갱신 Credential(Body) | backend / IA 인증 의존성 → ABR-IDENTITY-010 `SessionAuthenticator` → IA-IDENTITY-009 | HMAC-SHA256(SI-08) 값 | CTRL-AUTH-002 ~ 007 |
| Email Link 소지자 (SA-01) | Link 값 (Query) + Web Form Token | backend / ABR-IDENTITY-005, 008, 009 + IA-IDENTITY-006 | HMAC-SHA256(SI-09) 값 | CTRL-AUTH-015, 016, CTRL-APP-006 |
| 재인증 (Account Deletion) | 비밀번호 또는 같은 SNS 계정 ID Token → 재인증 결과(Grant) | backend / ABR-IDENTITY-014, EBR-IDENTITY-009, IA-IDENTITY-012 | Grant Hash, Session에 묶임 | CTRL-AUTH-019 |
| Operator (SA-03) | 개인 Host SSH Credential (Key 권장) | Host `sshd` (API 권한 없음) | 개발 PC 보호 경로 / `env.<환경>.local` | CTRL-AUTH-025, CTRL-NET-004 |
| Server 내부 (SA-05, 06) | Database 계정 비밀번호 (Application / Migration 분리) | `db` (scram-sha-256) | `env.<환경>.local` → 서비스별 Secret 파일 | CTRL-AUTH-022 |
| Server → 외부 (SA-07 ~ 09) | API Key·Server Credential (SI-03 ~ 07) | IA Gateway (IA-MEAL-010, IA-IDENTITY-014, 016, 019) | `env.<환경>.local` | CTRL-AUTH-023 |

## 2. Credential 형식과 수명 (구현 결정)

| Credential | 형식 | 저장 (Server) | 수명 | 1회성·폐기 |
|---|---|---|---|---|
| 사용 Credential | 32 Byte 난수 → base64url 43자 (`secrets.token_urlsafe(32)`), 불투명 | HMAC-SHA256(Key SI-08), `accessCredentialHash` | 1시간 (`expiresAt`) | Logout·재설정·삭제·갱신 재사용 감지 시 Session `REVOKED` |
| 갱신 Credential | 같은 형식 | HMAC-SHA256(SI-08), 직전 값 Hash(`previousRefreshCredentialHash`)도 보관 | 마지막 갱신 후 30일 (`renewableUntil`, Sliding) | 갱신마다 교체(Rotation). 직전 값 재제시 = 재사용 감지 |
| Email Link 값 | 32 Byte 난수 → base64url 43자 | HMAC-SHA256(SI-09) | 인증 24시간 / 재설정 1시간 | 조건부 UPDATE로 1회, 재발송 시 이전 `SUPERSEDED` |
| SNS 가입 Ticket | 32 Byte 난수 | Hash | 10분 (AS-FEAT-004) | 1회 |
| 재인증 결과 (Grant) | 32 Byte 난수 | Hash + `sessionId` | 5분 | 같은 Session의 Account Deletion 1회 |
| Web Form Token (CSRF) | 32 Byte 난수, Hidden Field | Hash + 용도 + 대상(Link Hash 또는 Form 종류) | 30분 | 제출 1회 |
| SNS ID Token 사용 기록 | `credentialId` = `jti`(있으면) 또는 Token SHA-256 | (provider, credentialId) 유일 | Token `exp`까지 | 두 번째 사용 거부 |

- Hash Key 교체 (SEC-SECRET-006 ②) : `SESSION_HASH_KEY`와 선택 값 `SESSION_HASH_KEY_PREVIOUS`를 둔다. 조회는 현재 Key → 이전 Key 순으로 시도하고, 갱신·새 발급은 현재 Key로만 Hash한다. 병행 기간(기본 30일 = 갱신 기한) 후 이전 Key를 제거한다. 유출 대응(SEC-SECRET-007 ②)은 이전 Key 없이 교체해 모든 Session을 즉시 무효로 한다 (CTRL-SECRET-006, 007).
- `LINK_HASH_KEY`(SI-09) 교체는 진행 중 Link·Email 단위 제한 카운터가 무효가 되는 것을 허용한다 (secrets-management.md SI-09).
- Credential에는 Account ID 외 개인정보가 없다 (불투명 값이므로 내용 자체가 없음, SEC-SESS-001 ④).

## 3. 인증 흐름 구현

### 3.1 SNS Login (CTRL-AUTH-008, 009)

| 단계 | 위치 | 내용 |
|---|---|---|
| 1 | mobile ABR-IDENTITY-101 / FD-IDENTITY-102 | 요청마다 nonce(16 Byte 이상 난수, base64url)를 만들어 SDK에 전달. Apple은 SHA-256(nonce)를 전달 (SDK 규격). Scope는 식별에 필요한 최소(OpenID)만 요청 (CTRL-DATA-011) |
| 2 | IA-IDENTITY-001 | `provider`, `idToken`(≤ 8,192자), `nonce`(22 ~ 128자) 형식 검증, `X-App-Platform`으로 OS별 provider 허용 (WA-27 : Android에서 APPLE 거부) |
| 3 | IA-IDENTITY-016 | JWKS(Process Memory Cache, 최대 24시간, 모르는 `kid`면 최소 5분 간격으로 재조회)로 서명 검증. 허용 알고리즘 `RS256`만 (`none`·HS 계열 거부). Timeout 5초 |
| 4 | EBR-IDENTITY-002 | `iss` = provider 발급자, `aud` ∈ 설정된 Client ID 목록(`SNS_*_CLIENT_IDS`), `exp` > 현재(허용 오차 60초), `nonce` 일치(Apple은 SHA-256 값 비교) |
| 5 | ABR-IDENTITY-001 + IA-IDENTITY-015 | (provider, credentialId) 사용 기록을 유일 제약으로 기록 → 이미 있으면 `INVALID_SNS_CREDENTIAL` (Replay 거부) |
| 6 | ABR-IDENTITY-001 | (provider, `sub`)로만 Account 조회. Token의 Email·이름은 읽지 않고 저장하지 않는다 (SEC-AUTHN-004, SEC-DATA-005 ④) |
| 7 | ABR-IDENTITY-001 / 002 | 있으면 `ACTIVE` 확인 후 Login Session 발급. 없으면 SNS 가입 Ticket 발급 → 동의 화면 → ABR-IDENTITY-002에서 동의·만 14세 확인 후 Account 생성 + Session 발급 (같은 Transaction) |
| 8 | ABR | AUDIT-AUTH-001 / 002 / 007 |

- nonce 발급 방식 : ADR-006 본문은 "Server가 만든 nonce"로 적었으나 기능 설계(ABR-IDENTITY-101, IA-IDENTITY-001)는 App이 만든 nonce를 요청과 함께 보내고 Server가 Token의 nonce와 대조한다. 이 설계는 **Token 재사용을 사용 기록(5단계)으로 막으므로** SEC-AUTHN-003 ⑤(요청에 묶인 1회용 값 일치)와 "재사용 금지"를 함께 만족한다. 기능 설계 방식을 채택하고 ADR 문구 정리를 [open-questions.md](open-questions.md) OQ-SECARCH-006에 남긴다.

### 3.2 Email Login·가입·재설정 (CTRL-AUTH-010 ~ 018)

| 항목 | 구현 |
|---|---|
| Email 정규화 | 앞뒤 공백 제거 → Unicode NFC → 소문자(`casefold`) 비교용 값. 254자 이하, BR-AUTH-006 형식. 정규화 값에 유일 제약 (EBR-IDENTITY-003, IA-IDENTITY-008) |
| 비밀번호 규칙 | NFC 정규화 후 Code Point 수 8 ~ 64, Email(정규화)과 같은 값 거부, 거부 목록(배포 파일, 소문자 정규화 집합) 거부. App 검사는 편의용 (EBR-IDENTITY-003, 101) |
| 비밀번호 Hash | Argon2id (argon2-cffi), 기본 Parameter = RFC 9106 Low Memory 권장값 : `time_cost=3`, `memory_cost=65536 KiB`, `parallelism=4`, Salt 16 Byte, Hash 32 Byte. 하한 = OWASP 최소(`m=19 MiB, t=2, p=1`) 미만으로 내리지 않는다. Host 검증 시간 목표 ≤ 500ms(개발 TASK에서 측정해 설정값 `PASSWORD_HASH_*` 조정). 로그인 성공 시 `needs_rehash`면 재Hash. Hash 계산은 Thread Pool에서 하고 Process당 동시 4건 Semaphore로 메모리 상한(2 Worker × 4 × 64MiB) |
| 존재 비노출 | 없는 Email도 `dummy_verify`(고정 Hash 검증)로 같은 비용. 실패 응답 `INVALID_CREDENTIALS` 하나. `EMAIL_NOT_VERIFIED`는 비밀번호가 맞을 때만. 가입·재설정 요청은 Account 유무와 관계없이 같은 202 응답 (이미 가입 Email에는 안내 메일, WA-52) |
| 실패 제한 | Email 단위 : Keyed Hash(SI-09)를 Key로 Database 카운터, 연속 5회 → 15분 대기, 성공·재설정 시 0. 출처 단위 : 로그인 실패 시간당 100회 초과 출처는 남은 창 동안 429 (설정값). 없는 Email도 같은 계산. 재인증·Web 삭제 요청 Form 실패도 같은 Email 카운터 (CTRL-AUTH-014) |
| 메일 제한 | Email·용도 단위 60초·5회/시간·10회/일, 출처 단위 발송 요청 20회/시간 (설정값). 없는 Email도 같은 계산 (CTRL-AUTH-017) |
| 재설정 후 | 모든 Login Session `REVOKED(PASSWORD_RESET)`, 다른 재설정 Link `SUPERSEDED`, 실패 카운터 0, 비밀번호 변경 알림 메일, 자동 로그인 없음 (CTRL-AUTH-018) |

### 3.3 요청 인증과 Login Session 갱신 (CTRL-AUTH-001 ~ 007)

1. IA 인증 의존성이 `Authorization: Bearer` 값만 꺼낸다 (Query·Cookie에서 찾지 않음).
2. ABR-IDENTITY-010이 HMAC 값으로 Session을 조회하고 **Session 상태·만료·Account 상태(`ACTIVE`)를 한 번에** 확인한다.
3. 결과 : 정상 → `RequesterContext(account_id, session_id, account_status)` / 사용 Credential 만료 → 401 `SESSION_EXPIRED` / 그 밖(없음·`REVOKED`·`DELETING`·삭제됨) → 401 `AUTHENTICATION_REQUIRED` (사유 구분 없음, 삭제 사실 비노출). `DELETING` Account 요청은 AUDIT-AUTHZ-002.
4. 갱신(ABR-IDENTITY-011) : 갱신 Credential Hash로 Session 행을 `FOR UPDATE` 잠금 → 현재 값과 일치하고 `renewableUntil` 전이고 Account `ACTIVE`이면 새 사용·갱신 Credential 발급(이전 갱신 Hash를 `previous`로 이동). **직전 값과 일치하면 재사용 감지** → Session `REVOKED(REFRESH_REUSE)` + AUDIT-AUTH-006 + 401.
5. mobile Dio Interceptor는 `SESSION_EXPIRED`일 때 갱신을 하나로 묶어 1회만 보내고 원요청을 1회 재전송한다. 실패하면 기기 정보를 지우고 로그인 화면으로 간다 (CTRL-CLIENT-003, 002).

### 3.4 Email Link와 Web 안내 페이지 (CTRL-AUTH-015, 016, CTRL-APP-006)

- `GET /web/email-verification?token=`, `GET /web/password-reset?token=`은 상태를 바꾸지 않는다. Link 확인(ABR-IDENTITY-009) 후 대상 Email(Mask)과 Form을 보여 주고 Form Token을 발급한다.
- `POST`는 Link 값 + Form Token + Origin 확인(아래) 후 ABR-IDENTITY-005 / 008 실행. Link 사용은 `ISSUED → USED` 조건부 UPDATE 결과 행 수로 1회만 성공한다.
- 무효 Link 응답은 사유와 관계없이 `EMAIL_LINK_INVALID` 하나 (AUDIT-AUTH-011에는 사유 기록).
- Link 처리는 Login Session을 만들거나 바꾸지 않는다. App에서 열어도 현재 로그인 Account는 그대로다 (SEC-AUTHN-011).

### 3.5 Account Deletion 재인증 (CTRL-AUTH-019)

- `POST /api/v1/accounts/me/reauthentications` : Email Account는 현재 비밀번호(CTRL-AUTH-012 검증 + CTRL-AUTH-014 카운터), SNS Account는 3.1절 검증 + `sub`가 Account의 Login Method와 같아야 한다.
- 성공 시 Grant(5분, Session에 묶임)를 발급하고, `POST /accounts/me/deletion`이 Grant를 조건부 소비한다. 다른 Session·만료·재사용 → 401 `REAUTHENTICATION_REQUIRED`.
- Apple authorization code(`snsUnlinkValue`)는 삭제 요청 처리 중에만 메모리·Job 인자로 쓰고 Database에 저장하지 않는다 (ASSUMPTION-SEC-015, CTRL-AUTHZ-008).

## 4. 인가 검사 위치

| 검사 | 위치 (계층) | 구성 요소 | 근거 정책 | CTRL |
|---|---|---|---|---|
| 인증 여부 확인 (Default Deny) | IA (+ FD 조립) | FastAPI App Factory가 모든 `/api/v1` Router에 인증 의존성을 기본 적용, 인증 전 허용 Router만 명시 목록 | SEC-AUTHN-001, SEC-AUTHZ-001, SEC-API-001 | CTRL-AUTH-001 |
| App 버전 확인 | FD | Middleware (`X-App-Version`) | SEC-API-006 | CTRL-APP-017 |
| 출처 단위 요청 제한 | FD | Rate Limit Middleware | SEC-APP-006 | CTRL-APP-008 |
| Session·Account 상태 확인 | ABR | ABR-IDENTITY-010 `SessionAuthenticator` | SEC-SESS-002, 004, 007, SEC-AUTHZ-005 | CTRL-AUTH-003, CTRL-AUTHZ-004 |
| 요청자 정보 추출 | IA | 인증 의존성 → `RequesterContext` (Account ID는 Session에서만) | SEC-AUTHZ-002 ② | CTRL-AUTHZ-001 |
| 기능 권한 확인 | ABR | 모든 Use Case 입력에 `RequesterContext` 필수. User Role은 하나(`ACTIVE` User)이므로 Permission 분기 없음, 운영 기능은 API에 없음 | SEC-AUTHZ-001, SEC-AUTHN-002 | CTRL-AUTHZ-001, CTRL-AUTH-021 |
| 소유권 확인 | ABR + IA Gateway 조회 조건 | Repository Port Method가 `account_id`를 필수 인자로 받고 `WHERE account_id = :requester` 조건을 항상 붙임. 하위 Resource는 상위 소유 확인 후 | SEC-AUTHZ-002, SEC-API-002 | CTRL-AUTHZ-002 |
| 다른 Account = 없음 | ABR | 조회 결과 없음 → 같은 404 코드. 감사 판정용 존재 확인(`exists_for_other_account(id)`, Boolean만)은 응답에 영향을 주지 않음 | SEC-AUTHZ-003 | CTRL-AUTHZ-003 |
| 비용 기능 한도 | ABR + IA Gateway | QuotaPort 예약(조건부 UPDATE) | SEC-AUTHZ-008 | CTRL-AUTHZ-006 |
| Meal Photo 제공 | ABR + IA Controller | ABR-MEAL-013 소유·상태 확인 후 IA-MEAL-003 Stream | SEC-AUTHZ-004 | CTRL-AUTHZ-005 |
| Server 계산 값 | IA DTO + EBR | `extra="forbid"`, Server 계산 | SEC-AUTHZ-006, SEC-APP-005 | CTRL-APP-003 |

- **Client 검사로 대신하지 않는다** : mobile의 화면 숨김·입력 사전 검증(EBR-*-101)은 편의용이며 모든 판정은 backend에서 다시 한다.
- Fail Securely : 인가 단계의 예외(Database 오류 등)는 데이터 없이 5xx/503으로 끝난다 (CTRL-APP-009).

## 5. Account 격리 (Tenant 대체)

Tenant가 없으므로 격리 단위는 Account다 ([data-architecture.md](../data-architecture.md) 3절).

| 항목 | 결정 (Database 설계 TASK-00000010 입력) |
|---|---|
| 소유 Column | User 데이터 Table은 모두 `account_id`(NOT NULL)를 가진다. 하위 Table(Food Item 등)도 조회 조건 단순화를 위해 `account_id`를 중복 보관하거나 상위 Join으로 확인한다 (Database 설계 선택) |
| Index | (`account_id`, 조회 Key) 복합 Index — 소유 조건이 성능 문제로 빠지지 않게 |
| 식별자 | UUIDv7 (순차 번호 없음). 추측 방지가 아니라 소유 확인으로 보장 |
| 집계 | intake Read Model은 `account_id` + 날짜·월 범위로만 조회 (임의 기간 없음) |
| Row Level Security | 사용하지 않는다. 단일 Application 계정 + Repository 조건 강제 + 회귀 테스트(TEST-SEC-025)로 보장 (단순성). Operator 직접 접근 위험은 CTRL-AUTHZ-007로 다룬다 |

## 6. 관리자·운영 접근

| 항목 | 구현 |
|---|---|
| 접근 수단 | 개발 PC → Host SSH (개인 Credential, Pub은 Key 인증·허용 출처) → 운영 Script. 관리자 Web·App 관리자 기능 없음 (WA-06) |
| 권한 분리 | Host 계정 : Operator 개인 계정 + `sudo`(필요 시), Docker 그룹은 Operator만. Database : Operator 조회는 운영 Script가 Migration 계정이 아닌 **읽기 전용 운영 조회 계정**(SI-02와 별도 Secret, Database 설계에서 정의)으로 수행 |
| 개인 데이터 조회 | `ops data-access` 형태 Script만 사용 : 목적·대상 Account ID 인자가 필수이고 AUDIT-OPS-006을 자동 기록. 결과에 Email은 Mask (CTRL-AUTHZ-007) |
| 긴급 무효화 | `ops revoke-sessions --account <id>` / `--all` Script : Session `REVOKED(OPERATOR_EMERGENCY)` + AUDIT-AUTH-005 (CTRL-AUTH-005, CTRL-LOG-008) |
| 기록 | 모든 운영 Script가 운영 기록(AUDIT-OPS-001 ~ 007)을 남긴다 (CTRL-LOG-005) |
| Operator 추가 시 | 개인별 Host 계정·Key·Database 조회 계정 분리, 권한 회수 절차 (SEC-AUTHZ-007 ⑥) |
