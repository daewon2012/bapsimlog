# 7단계 : 진입점 통제

- 작성 : TASK-00000009 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/architecture-security.md` 12절
- 참조 (재정의하지 않음) : 입력 검증·Injection·XSS·CSRF·Rate Limit·Upload·오류 처리 정책은 [application-security.md](../../security/application-security.md), [api-security.md](../../security/api-security.md). 진입점 목록은 [api-catalog.md](../../features/api-catalog.md) 2절(REST 38, Web 7, 연결 파일 2)과 IA Job Handler·Operator CLI.
- 공통으로 모든 HTTP 진입점에 적용되는 통제 : CTRL-NET-005(TLS), CTRL-NET-007(경로 허용 목록), CTRL-NET-008(크기·시간), CTRL-NET-009(출처 정보), CTRL-APP-001(형식 검증·`extra="forbid"`), CTRL-APP-009(오류 비노출), CTRL-APP-019(보안 Header), CTRL-LOG-004(Log Masking). 아래 표는 진입점별로 **추가**되는 값만 쓴다.

## 1. 계층별 통제 배치 (Clean Architecture)

| 계층 | 담당 통제 | CTRL |
|---|---|---|
| EBR | 값 범위·상태 전이·업무 불변 조건 (Goal 1,000 ~ 5,000, 양 0 초과 5,000g, Direct Entry 범위, Email·비밀번호 규칙, Link·Session 상태 전이, 시도 제한 판정, AI 결과 범위 판정) | CTRL-APP-002, CTRL-AUTH-010, 011, 014, 015, CTRL-APP-010 |
| ABR | `RequesterContext` 기반 소유 확인, Account 상태, Recognition Limit 예약, 재인증 Grant 소비, Audit 이벤트 발생, 존재 비노출 판정 | CTRL-AUTHZ-001 ~ 006, CTRL-AUTH-019, CTRL-LOG-001 |
| IA | Pydantic DTO 형식 검증(`extra="forbid"`), 요청자 정보 추출, Problem Details 오류 Mapping(값 미포함), Repository 조회 조건(`account_id`), 외부 응답 Schema 검증(ACL), Web Template 자동 Escape·Form Token | CTRL-APP-001, 003, 005, 006, 009, 010, CTRL-AUTHZ-002 |
| FD | TLS(`edge`), 인증 의존성 조립, Rate Limit·App 버전 Middleware, 보안 Header, Secret 로딩(`SecretStr`), Argon2id·HMAC, Pillow 재인코딩, 파일 저장 경로 고정 | CTRL-NET-*, CTRL-AUTH-001, 012, CTRL-APP-008, 012, 013, 017, 019, CTRL-SECRET-005 |

## 2. Rate Limit 기본값 (SEC-APP-006 TBD 결정)

모든 값은 설정값(`RATE_LIMIT_*`, `env.<환경>`)이며 코드 변경 없이 조정한다 (SEC-OPS-007). "출처" = `edge`가 설정한 연결 IP (CTRL-NET-009).

| RL | 대상 | 기준 | 기본값 | 구현 위치 | 초과 응답 | Audit |
|---|---|---|---|---|---|---|
| RL-01 | 모든 `/api/v1` | 출처 | 300회/분 | FD Middleware (Process Memory Token Bucket) | 429 `RATE_LIMITED` | AUDIT-SEC-002 (Key·창당 1회) |
| RL-02 | 인증 전 허용 API (1 ~ 11, 37) | 출처 | 30회/분 | FD Middleware | 429 `RATE_LIMITED` | 같음 |
| RL-03 | Account 생성 (2 sns-registrations, 3 email-sign-ups) | 출처 | 10회/시간 | ABR + Database 카운터 | 429 `RATE_LIMITED` | 같음 |
| RL-04 | Email Login·재인증(PASSWORD)·Web 삭제 요청 실패 | 정규화 Email Keyed Hash / 출처 | 연속 5회 → 15분 (SEC-AUTHN-009) / 실패 100회/시간 | ABR-IDENTITY-006, 014, 020 + Database 카운터 | 429 `LOGIN_ATTEMPTS_EXCEEDED` + `retryAfterSeconds` | AUDIT-AUTH-003 |
| RL-05 | 메일 발송 (3, 4, 7) | Email·용도 / 출처 | 60초 간격, 5회/시간, 10회/일 (SEC-AUTHN-012) / 20회/시간 | ABR-IDENTITY-003, 004, 007 + Database 카운터 | 429 `EMAIL_REQUEST_RATE_LIMITED` (없는 Email도 같은 응답) | AUDIT-AUTH-008 (DENIED) |
| RL-06 | Login Session 갱신 (11) | Session (갱신 Credential Hash) / 출처 | 6회/분 / RL-02 | ABR-IDENTITY-011 / FD | 429 `RATE_LIMITED` | AUDIT-SEC-002 |
| RL-07 | Food Recognition·Manual Entry·AI 재추정 (22 ~ 25, 31) | Account 하루 / 전체 하루 / Account 짧은 시간 | 30회 (WA-14) / Daily AI Call Cap (WA-38, 기본 비활성) / 5회/분 | ABR-QUOTA-001 (QuotaPort 예약) / FD Middleware(짧은 시간) | 429 `RECOGNITION_LIMIT_EXCEEDED` / `AI_DAILY_CAP_REACHED` / `RATE_LIMITED` | AUDIT-SEC-001 |
| RL-08 | Meal Photo 업로드 (19, 21) | Account | 20회/10분, 진행 중(`TEMPORARY`) 사진 5장 상한 | ABR-MEAL-001, 002 + Database 조회 | 429 `RATE_LIMITED` | AUDIT-SEC-002 |
| RL-09 | 그 밖의 인증된 요청 | Account | 120회/분 | FD Middleware (Session의 Account 기준) | 429 `RATE_LIMITED` | AUDIT-SEC-002 |
| RL-10 | Web 안내 페이지 (W1 ~ W7) | 출처 | 30회/분 | FD Middleware | 429 HTML 안내 | AUDIT-SEC-002 |
| RL-11 | 재인증 (14) | Account | 5회/10분 (+ RL-04 Email 카운터) | ABR-IDENTITY-014 | 429 `LOGIN_ATTEMPTS_EXCEEDED` | AUDIT-AUTH-012 |

- Process Memory 방식(RL-01, 02, 06의 출처, 07의 짧은 시간, 09, 10)은 `api` Worker Process마다 따로 센다 : 실제 허용량은 최대 "값 × Worker 수(기본 2)"다. 이는 1차 방어로 수용하고, 정확해야 하는 Account·Email 단위 제한(RL-03, 04, 05, 07 하루, 08, 11)은 Database 카운터로 한다 (CF-12).
- Edge(Caddy) 단 Rate Limit은 두지 않는다 (ADR-011 유지). 요청 폭주가 관측되면 Edge Rate Limit 또는 외부 보호 서비스를 새 ADR로 검토한다 (THR-028 잔여 위험).
- 초과 Audit은 같은 Key·같은 창에서 첫 1건만 기록해 Audit 폭주를 막는다.

## 3. 진입점별 통제 — REST API (backend `api`)

열 : 인증(Default Deny = Bearer) / Permission(소유 범위) / 입력 검증(IA 형식 + EBR 규칙) / Rate Limit(2절 RL) / CSRF / 출력 / 감사 / 관련 위협 / 추가 CTRL. 모든 Bearer API의 Permission은 "`ACTIVE` User, `RequesterContext.account_id` 소유 범위"다 (User Role 1개).

| # | 진입점 (IA Feature) | 인증 | Permission | 입력 검증 | Rate Limit | CSRF | 출력 | 감사 | 관련 위협 | 추가 CTRL |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | `POST /auth/sns-logins` (IA-IDENTITY-001) | 없음 | - | provider 열거값·OS 허용, idToken ≤ 8,192자, nonce 22 ~ 128자 | RL-01, 02 | 불필요 (Cookie 없음) | JSON, `no-store` | AUDIT-AUTH-001, 002 | THR-003, 004 | CTRL-AUTH-008, 002, 007 |
| 2 | `POST /auth/sns-registrations` (IA-IDENTITY-001) | 없음 (Ticket) | Ticket 대상 SNS 계정 | ticket 43자, consents 1 ~ 5, 만 14세 확인, `X-Time-Zone` IANA | RL-02, 03 | 불필요 | JSON, `no-store` | AUDIT-AUTH-007 | THR-004, 013 | CTRL-AUTH-009, CTRL-DATA-011 |
| 3 | `POST /auth/email-sign-ups` (IA-IDENTITY-002) | 없음 | - | Email ≤ 254, 비밀번호 1 ~ 256(규칙은 EBR), consents, 14세, TZ | RL-02, 03, 05 | 불필요 | 202 동일 응답 | AUDIT-AUTH-007, 008 | THR-002, 009 | CTRL-AUTH-010, 011, 013, 017 |
| 4 | `POST /auth/email-verification-mails` (IA-IDENTITY-002) | 없음 | - | Email | RL-02, 05 | 불필요 | 202 동일 응답 | AUDIT-AUTH-008 | THR-002, 009 | CTRL-AUTH-013, 017 |
| 5 | `POST /auth/email-verifications` (IA-IDENTITY-002) | 없음 (Link) | Link 대상 Account | linkValue 43자 | RL-02 | 불필요 | JSON | AUDIT-AUTH-009, 011 | THR-008 | CTRL-AUTH-015, 016 |
| 6 | `POST /auth/email-logins` (IA-IDENTITY-002) | 없음 | - | Email, 비밀번호 | RL-02, 04 | 불필요 | JSON, `no-store` | AUDIT-AUTH-001 ~ 003 | THR-001, 002 | CTRL-AUTH-012, 013, 014, 020 |
| 7 | `POST /auth/password-reset-mails` (IA-IDENTITY-002) | 없음 | - | Email | RL-02, 05 | 불필요 | 202 동일 응답 | AUDIT-AUTH-008 | THR-002, 009 | CTRL-AUTH-013, 017 |
| 8 | `POST /auth/password-resets` (IA-IDENTITY-002) | 없음 (Link) | Link 대상 Account | linkValue, newPassword | RL-02 | 불필요 | 204 | AUDIT-AUTH-010, 005 | THR-008 | CTRL-AUTH-011, 015, 018 |
| 9 | `POST /auth/email-link-inspections` (IA-IDENTITY-002) | 없음 (Link) | - | linkValue | RL-02 | 불필요 | Mask Email만 | AUDIT-AUTH-011 | THR-008 | CTRL-AUTH-015, 016 |
| 10 | `GET /consent-documents` (IA-IDENTITY-005) | 없음 | - | 없음 | RL-02 | - | JSON (공개 값) | - | - | CTRL-DATA-012 |
| 11 | `POST /login-sessions/refresh` (IA-IDENTITY-003) | 없음 (갱신 Credential, Body) | 해당 Session | refreshCredential 43자 | RL-02, 06 | 불필요 | JSON, `no-store` | AUDIT-AUTH-006 | THR-006, 042 | CTRL-AUTH-004, 007 |
| 12 | `DELETE /login-sessions/current` (IA-IDENTITY-003) | Bearer | 현재 Session | 없음 | RL-01, 09 | 불필요 | 204 | AUDIT-AUTH-004 | THR-005 | CTRL-AUTH-005 |
| 13 | `GET /accounts/me` (IA-IDENTITY-004) | Bearer | 본인 | 없음 | RL-01, 09 | - | JSON, `no-store` | - | THR-005 | CTRL-AUTH-003 |
| 14 | `POST /accounts/me/reauthentications` (IA-IDENTITY-004) | Bearer | 본인 | method 열거값, password 또는 provider·idToken·nonce | RL-01, 04, 11 | 불필요 | JSON(Grant), `no-store` | AUDIT-AUTH-012 | THR-036, 004 | CTRL-AUTH-019, 008 |
| 15 | `POST /accounts/me/deletion` (IA-IDENTITY-004) | Bearer + 재인증 Grant | 본인 | grant 43자, confirmed=true, snsUnlinkValue ≤ 4,096 | RL-01, 09 | 불필요 | 202, 멱등 | AUDIT-USER-001, AUDIT-AUTH-005 | THR-036, 035 | CTRL-AUTH-019, CTRL-DATA-005, CTRL-AUTHZ-008 |
| 16 | `GET /daily-calorie-goals/current` (IA-PROFILE-001) | Bearer | 본인 | TZ | RL-01, 09 | - | JSON, `no-store` | - | THR-011 | CTRL-AUTHZ-002 |
| 17 | `PUT /daily-calorie-goals/current` (IA-PROFILE-001) | Bearer | 본인 | 정수 1,000 ~ 5,000 (EBR-PROFILE-001), TZ | RL-01, 09 | 불필요 | JSON | - (Audit 대상 아님, SEC-AUDIT-001) | THR-012 | CTRL-APP-002, 003 |
| 18 | `POST /daily-calorie-goals/current/reset` (IA-PROFILE-001) | Bearer | 본인 | TZ | RL-01, 09 | 불필요 | JSON | - | - | CTRL-AUTHZ-002 |
| 19 | `POST /meal-recording-drafts` multipart (IA-MEAL-001) | Bearer | 본인 | `image/jpeg` Part 1개 ≤ 5MB, 파일 서명·Decode·픽셀 상한, 파일 이름 무시, capturedAt 형식, TZ | RL-01, 08, Edge 6MB | 불필요 | JSON | AUDIT-SEC-003 (거부 시) | THR-017, 018 | CTRL-APP-012, 013, 014, CTRL-AUTHZ-002 |
| 20 | `GET /meal-recording-drafts/{draftId}` (IA-MEAL-001) | Bearer | Draft 소유 | UUID | RL-01, 09 | - | JSON, `no-store` | AUDIT-AUTHZ-001 (다른 Account) | THR-011 | CTRL-AUTHZ-002, 003 |
| 21 | `PUT /meal-recording-drafts/{draftId}/meal-photo` (IA-MEAL-001) | Bearer | Draft 소유 | 19와 같음 | RL-01, 08 | 불필요 | JSON | AUDIT-SEC-003, AUTHZ-001 | THR-011, 017 | CTRL-APP-012, 013, CTRL-AUTHZ-003 |
| 22 | `POST .../{draftId}/recognition` (IA-MEAL-001) | Bearer | Draft 소유 + Recognition Limit | `Idempotency-Key` UUID, TZ | RL-01, 07 | 불필요 | JSON (AI 값은 Text) | AUDIT-SEC-001, AUTHZ-001 | THR-013, 019, 020, 043 | CTRL-AUTHZ-006, CTRL-APP-010, 016, CTRL-DATA-003 |
| 23 | `POST .../{draftId}/manual-entry` (IA-MEAL-001) | Bearer | Draft 소유 + Limit | 텍스트 1 ~ 200자(제어 문자 거부), IK | RL-01, 07 | 불필요 | JSON | AUDIT-SEC-001 | THR-013, 019 | CTRL-AUTHZ-006, CTRL-APP-010, 016 |
| 24 | `POST .../{draftId}/food-items` (IA-MEAL-001) | Bearer | Draft 소유 (+ Limit, 재추정 시) | 음식 이름 1 ~ 50, 양, Food Item ≤ 20, IK | RL-01, 07 | 불필요 | JSON | AUDIT-AUTHZ-001 | THR-012, 013 | CTRL-APP-002, 003, 016 |
| 25 | `PATCH .../food-items/{foodItemId}` (IA-MEAL-001) | Bearer | 상위 Draft 소유 | 24와 같음 | RL-01, 07 | 불필요 | JSON | AUDIT-AUTHZ-001 | THR-011, 012 | CTRL-AUTHZ-002, CTRL-APP-003 |
| 26 | `DELETE .../food-items/{foodItemId}` (IA-MEAL-001) | Bearer | 상위 Draft 소유 | UUID | RL-01, 09 | 불필요 | JSON | AUDIT-AUTHZ-001 | THR-011 | CTRL-AUTHZ-002 |
| 27 | `POST .../{draftId}/save` (IA-MEAL-001) | Bearer | Draft 소유 | 식사 일시 RFC 3339 (미래 허용 오차 EBR-MEAL-005), TZ | RL-01, 09 | 불필요 | JSON (201 / 200 멱등) | - | THR-012 | CTRL-APP-002, 016 |
| 28 | `POST .../{draftId}/direct-entry` (IA-MEAL-001) | Bearer | Draft 소유 + 제공 조건 | 음식 이름 1 ~ 50, Calorie 0 ~ 5,000, Macro 0 ~ 1,000, 양(선택) | RL-01, 09 | 불필요 | JSON | - | THR-012 | CTRL-APP-002, 003, 016 |
| 29 | `DELETE /meal-recording-drafts/{draftId}` (IA-MEAL-001) | Bearer | Draft 소유 | UUID | RL-01, 09 | 불필요 | 204 멱등 | AUDIT-AUTHZ-001 | THR-011 | CTRL-AUTHZ-002, CTRL-APP-015 |
| 30 | `GET /meal-records/{mealRecordId}` (IA-MEAL-002) | Bearer | Meal Record 소유 | UUID | RL-01, 09 | - | JSON, `no-store` | AUDIT-AUTHZ-001 | THR-011 | CTRL-AUTHZ-002, 003 |
| 31 | `PATCH /meal-records/{mealRecordId}` (IA-MEAL-002) | Bearer | 소유 (+ Limit, 재추정 시) | version, Food Item, 식사 일시, IK, TZ | RL-01, 07 | 불필요 | JSON | AUDIT-AUTHZ-001, SEC-001 | THR-011, 012, 013 | CTRL-AUTHZ-002, 006, CTRL-APP-003, 010 |
| 32 | `DELETE /meal-records/{mealRecordId}?version=` (IA-MEAL-002) | Bearer | 소유 | UUID, version 정수 | RL-01, 09 | 불필요 | 204 멱등 | AUDIT-AUTHZ-001 | THR-011 | CTRL-AUTHZ-002, CTRL-APP-016 |
| 33 | `GET /meal-photos/{mealPhotoId}/content` (IA-MEAL-003) | Bearer | 사진 소유 (Meal Record·Draft 경유) | UUID만 (경로 문자 불가) | RL-01, 09 | - | `image/jpeg` Stream, nosniff, `private, no-store` | AUDIT-AUTHZ-001 | THR-011, 030 | CTRL-AUTHZ-005, CTRL-APP-011 |
| 34 | `GET /recognition-usages/today` (IA-QUOTA-002) | Bearer | 본인 | TZ | RL-01, 09 | - | JSON | - | - | CTRL-AUTHZ-002 |
| 35 | `GET /daily-intakes/{date}` (IA-INTAKE-001) | Bearer | 본인 | 날짜 형식, 미래 날짜 거부, TZ | RL-01, 09 | - | JSON, `no-store` | - | THR-049 | CTRL-AUTHZ-002 |
| 36 | `GET /monthly-eating-habits/{yearMonth}` (IA-INTAKE-002) | Bearer | 본인 | `YYYY-MM`, 한 달 고정 범위 | RL-01, 09 | - | JSON, `no-store` | - | THR-049 | CTRL-AUTHZ-002, CTRL-APP-001 |
| 37 | `GET /app-compatibility` (CF-12) | 없음 | - | `X-App-Platform` | RL-01, 02 | - | JSON (공개 값) | - | THR-050 | CTRL-APP-017 |
| 38 | `GET /health` (CF-08) | 없음 | - | 없음 | RL-01 | - | `{"status":"ok"}`만 | - | THR-039 | CTRL-APP-018 |

## 4. 진입점별 통제 — Web 안내 페이지·연결 파일 (backend `api`, IA-IDENTITY-006 / FD-IDENTITY-003)

| # | 진입점 | 인증 | 입력 검증 | Rate Limit | CSRF | 출력 Encoding | 감사 | 관련 위협 | 추가 CTRL |
|---|---|---|---|---|---|---|---|---|---|
| W1 | `GET /web/email-verification?token=` | Link 소지 | token 43자 base64url | RL-10 | GET은 상태 변경 없음 + Form Token 발급 | Jinja2 자동 Escape, Mask Email만 | AUDIT-AUTH-011 (무효) | THR-008, 015 | CTRL-AUTH-015, CTRL-APP-005, 019 |
| W2 | `POST /web/email-verification` | Link + Form Token | token, formToken | RL-10 | **필요** : Form Token 1회 + Origin 확인 | 자동 Escape | AUDIT-AUTH-009, 011 | THR-008, 016 | CTRL-APP-006 |
| W3 | `GET /web/password-reset?token=` | Link 소지 | token | RL-10 | Form Token 발급 | 자동 Escape | AUDIT-AUTH-011 | THR-008 | CTRL-AUTH-015, CTRL-APP-005 |
| W4 | `POST /web/password-reset` | Link + Form Token | token, newPassword, formToken | RL-10 | **필요** | 자동 Escape | AUDIT-AUTH-010 | THR-016 | CTRL-APP-006, CTRL-AUTH-011, 018 |
| W5 | `GET /web/account-deletion` | 없음 | 없음 | RL-10 | Form Token 발급 | 자동 Escape | - | - | CTRL-APP-005 |
| W6 | `POST /web/account-deletion` | Email·비밀번호 (Email Account) / SNS 본인 확인 후 삭제 요청 (SNS Account, 기능 21-11 — WA-62) + Form Token | Email, 비밀번호, confirmed | RL-10, 04 | **필요** | 자동 Escape | AUDIT-USER-001, AUTH-002 | THR-038, 016 | CTRL-DATA-006, CTRL-AUTH-014, CTRL-APP-006 |
| W7 | `GET /web/legal/{documentType}` | 없음 | documentType 열거값 | RL-10 | - | 자동 Escape (문서는 설정 파일 원본) | - | THR-015 | CTRL-DATA-012 |
| - | `GET /.well-known/assetlinks.json`, `/.well-known/apple-app-site-association` | 없음 | 없음 | RL-01 | - | `application/json` 고정, 설정값으로 생성 (User 입력 없음) | - | THR-041 | CTRL-NET-013 |

- Web Form CSRF 구현 (CTRL-APP-006) : Cookie를 쓰지 않고, GET에서 발급한 Form Token(Hidden Field, Server에 Hash 저장, 30분, 1회, 용도·대상 Link에 묶임)을 POST에서 소비한다. 추가로 `Origin` Header가 있으면 `PUBLIC_BASE_URL`의 Origin과 같아야 하며, `Sec-Fetch-Site`가 있으면 `same-origin`이어야 한다. (`Referrer-Policy: no-referrer`라 Referer는 쓰지 않는다.)

## 5. 진입점별 통제 — 비 HTTP 진입점

| 진입점 | 입력 출처 | 인증·권한 | 입력 검증 | 감사 | CTRL |
|---|---|---|---|---|---|
| identity Job Handler (IA-IDENTITY-007) | `platform.background_job` (같은 Transaction에서 기록된 Job) | 내부 (Database Credential) — Job 인자는 Server가 만든 값만 | Job Payload Schema 검증, 멱등 | AUDIT-USER-002 ~ 004, AUDIT-AUTH-013 | CTRL-DATA-005, CTRL-AUTHZ-008, CTRL-AUTH-020 |
| profile·meal·quota Job Handler (IA-PROFILE-002, IA-MEAL-004, IA-QUOTA-003) | 같음 | 같음 | 같음, 파일 경로는 저장 Key로만 (CTRL-APP-011) | AUDIT-USER-002, 003 | CTRL-DATA-004, 005, CTRL-APP-015 |
| AI 응답 (IA-MEAL-010) | 외부 (Z-EXT) | Server API Key | JSON Schema + 값 범위 (신뢰하지 않음) | 외부 호출 기록 (`external_call`) | CTRL-APP-010 |
| SNS JWKS·연결 해제 응답 (IA-IDENTITY-014, 016) | 외부 | TLS 검증 | 형식 검증 (Key 형식, 결과 코드) | `external_call`, AUDIT-USER-004 | CTRL-AUTH-023, CTRL-APP-010 ⑥ |
| SMTP 응답 (IA-IDENTITY-019) | 외부 | TLS 검증 | 결과 코드만 사용 | `external_call` | CTRL-AUTH-023 |
| Email Link Deep Link (mobile IA-IDENTITY-103, FD-IDENTITY-103) | OS (App Links / Universal Links) | 검증된 Domain의 정해진 경로만 | 경로 허용 목록, token 형식, 그 밖 무시 | - | CTRL-CLIENT-006 |
| 사진 선택·촬영 (mobile IA-MEAL-105, 106) | OS | 권한 최소화 | 변환·크기 확인, 메타데이터 제거 | - | CTRL-CLIENT-005, 007 |
| Operator CLI (IA-OPS-001, 002) | Operator | Host SSH 개인 Credential, `--env` 확인 | 인자를 배열로 전달(Shell 문자열 결합 금지), 버전 형식 | AUDIT-OPS-001 ~ 007 | CTRL-SUPPLY-003 ~ 005, CTRL-LOG-005, CTRL-APP-004 |
| 운영 Database 조회 Script | Operator | 운영 조회 계정, 목적·대상 인자 필수 | 대상 Account ID UUID 형식 | AUDIT-OPS-006 | CTRL-AUTHZ-007 |

## 6. 진입점 완전성 확인

| 목록 (api-catalog.md) | 수 | 이 문서 |
|---|---|---|
| REST (Domain 36 + 공통 2) | 38 | 3절 # 1 ~ 38 |
| Web 안내 페이지 | 7 | 4절 W1 ~ W7 |
| App Link 연결 파일 | 2 | 4절 마지막 행 |
| Job Handler (dependencies.md 4.4절) | 4 IA (identity, profile, meal, quota) | 5절 |
| Operator CLI | IA-OPS-001, 002 | 5절 |
| Webhook | 0 (SEC-API-008 N/A) — 허용 목록에 Webhook Router 없음 (CTRL-AUTH-001) | - |
