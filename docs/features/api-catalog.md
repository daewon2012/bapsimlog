# 밥심로그 API Catalog (IA 단계 결과)

- 작성 : TASK-00000008 (2026-12-12)
- 기준 : [application-architecture.md](../architecture/application-architecture.md) 4.1절 API 규칙, [common-foundation.md](../architecture/common-foundation.md) 3절 오류 형식, ADR-015, [api-security.md](../security/api-security.md)
- 이 문서는 IA Controller(ia/*.md)의 Endpoint를 한곳에 모은 목록이다. 필드별 형식·Data Mapping·Error Mapping은 각 IA Feature에 있다.
- 코드 단계에서 backend(FastAPI)가 이 정의대로 OpenAPI 문서를 생성해 `src/shared/api-contract/openapi.json`에 Commit하고, mobile DTO와 계약 테스트의 기준으로 쓴다 (NFR-MAIN-005). **이 TASK에서는 계약 파일을 만들지 않는다.**
- API는 App Variant와 무관하다 (WA-15). App Variant 값을 받지 않는다.

## 1. 공통 규칙

| 항목 | 규칙 |
|---|---|
| Base | `/api/v1` (Web 안내 페이지 `/web`, App Link 연결 파일 `/.well-known`, Health `/health`는 예외) |
| 형식 | JSON(UTF-8), 필드 이름 lowerCamelCase, 시각 RFC 3339 (UTC `Z` 또는 Offset 포함), 날짜 `YYYY-MM-DD`, 월 `YYYY-MM`, 식별자 UUID 문자열 |
| 수치 | Calorie·Macro·양은 소수 1자리 Number, Goal은 정수 (AS-FEAT-006) |
| 알 수 없는 필드 | 거부 (`extra="forbid"`, SEC-APP-005). 합계·Meal Date·값 출처 등 Server 계산 값은 받지 않는다 |
| 요청 크기 | Meal Photo 업로드 6MB(Edge), 그 밖 64KB (CF-05) |
| 배열 상한 | Food Item 20개 (AS-FEAT-008), 동의 항목 5개 |
| 목록·Paging | 목록 API는 날짜 1개(`daily-intakes`) 또는 월 1개(`monthly-eating-habits`) 고정 범위만 있고 Paging을 두지 않는다 (SEC-API-003 ③). 정렬은 식사 일시 오름차순 고정 |
| 동시 수정 | Meal Record 수정·삭제는 `version` (Body / Query) 비교, 불일치 → 409 `MEAL_RECORD_CONFLICT` |
| 캐시 | 인증·개인 데이터 응답 `Cache-Control: no-store` |
| 오류 응답 | RFC 9457 Problem Details + `code`, `errorId`, `fieldErrors`, `retryAfterSeconds`, `details` (common-foundation.md 3.2절) |

### 1.1 공통 Header

| Header | 방향 | 필수 | 형식 | 대상 | 근거 |
|---|---|---|---|---|---|
| `Authorization` | 요청 | 인증 필요 API | `Bearer <사용 Credential>` (43자 base64url) | 2절 "인증 = Bearer" | CF-04, SEC-SESS-008 |
| `X-App-Version` | 요청 | 모든 `/api/v1` | Semantic Version (예 : 1.0.0) | 전체 | CF-12, FR-COM-003 |
| `X-App-Platform` | 요청 | 모든 `/api/v1` | `android` / `ios` | 전체 (Login Method 판정에도 사용) | CF-12, BR-AUTH-001 |
| `X-Time-Zone` | 요청 | 2절 "TZ" 표시 API | IANA 이름 1 ~ 64자 (예 : Asia/Seoul) | 날짜 판단 API | WA-22, AS-FEAT-005 |
| `Idempotency-Key` | 요청 | 2절 "IK" 표시 API | UUID | AI 호출 가능 API | ADR-009, SEC-API-004 |
| `X-Request-Id` | 요청 / 응답 | 선택 | UUID | 전체 | CF-08 |
| `Retry-After` | 응답 | 429·503 | 초 | 한도·장애 | CF-03 |

## 2. Endpoint 목록

인증 : `없음` = 인증 전 허용 요청 (SEC-AUTHN-001 닫힌 목록), `Bearer` = Login Session 필요. 인증 전 허용 목록은 이 표의 `없음` 행이 전부다 (Default Deny, SEC-AUTHZ-001).

### 2.1 identity (기능 21-xx)

| # | Method | Path | 인증 | TZ | IK | 성공 | Controller | ABR | 기능 |
|---|---|---|---|---|---|---|---|---|---|
| 1 | POST | `/api/v1/auth/sns-logins` | 없음 | | | 200 | IA-IDENTITY-001 | ABR-IDENTITY-001 | 21-01 |
| 2 | POST | `/api/v1/auth/sns-registrations` | 없음 | TZ | | 201 | IA-IDENTITY-001 | ABR-IDENTITY-002 | 21-01 |
| 3 | POST | `/api/v1/auth/email-sign-ups` | 없음 | TZ | | 202 | IA-IDENTITY-002 | ABR-IDENTITY-003 | 21-02 |
| 4 | POST | `/api/v1/auth/email-verification-mails` | 없음 | | | 202 | IA-IDENTITY-002 | ABR-IDENTITY-004 | 21-02 |
| 5 | POST | `/api/v1/auth/email-verifications` | 없음 | | | 200 | IA-IDENTITY-002 | ABR-IDENTITY-005 | 21-02, 21-05 |
| 6 | POST | `/api/v1/auth/email-logins` | 없음 | | | 200 | IA-IDENTITY-002 | ABR-IDENTITY-006 | 21-03 |
| 7 | POST | `/api/v1/auth/password-reset-mails` | 없음 | | | 202 | IA-IDENTITY-002 | ABR-IDENTITY-007 | 21-04 |
| 8 | POST | `/api/v1/auth/password-resets` | 없음 | | | 204 | IA-IDENTITY-002 | ABR-IDENTITY-008 | 21-04 |
| 9 | POST | `/api/v1/auth/email-link-inspections` | 없음 | | | 200 | IA-IDENTITY-002 | ABR-IDENTITY-009 | 21-05 |
| 10 | GET | `/api/v1/consent-documents` | 없음 | | | 200 | IA-IDENTITY-005 | ABR-IDENTITY-021 | 21-10 |
| 11 | POST | `/api/v1/login-sessions/refresh` | 없음 (갱신 Credential은 Body) | | | 200 | IA-IDENTITY-003 | ABR-IDENTITY-011 | 21-06 |
| 12 | DELETE | `/api/v1/login-sessions/current` | Bearer | | | 204 | IA-IDENTITY-003 | ABR-IDENTITY-012 | 21-07 |
| 13 | GET | `/api/v1/accounts/me` | Bearer | | | 200 | IA-IDENTITY-004 | ABR-IDENTITY-013 | 21-06 |
| 14 | POST | `/api/v1/accounts/me/reauthentications` | Bearer | | | 200 | IA-IDENTITY-004 | ABR-IDENTITY-014 | 21-08 |
| 15 | POST | `/api/v1/accounts/me/deletion` | Bearer | | | 202 | IA-IDENTITY-004 | ABR-IDENTITY-015 | 21-08 |
| 40 | POST | `/api/v1/accounts/me/consents` (재동의, WA-64) | Bearer | | | 200 | IA-IDENTITY-004 | ABR-IDENTITY-025 | 21-12 |

- 2·3번의 `X-Time-Zone`은 기본 Goal 생성 날짜 판정용이다 (값이 없으면 Asia/Seoul로 보지 않고 거부, AS-FEAT-005).

### 2.2 profile (기능 22-xx)

| # | Method | Path | 인증 | TZ | IK | 성공 | Controller | ABR | 기능 |
|---|---|---|---|---|---|---|---|---|---|
| 16 | GET | `/api/v1/daily-calorie-goals/current` | Bearer | TZ | | 200 | IA-PROFILE-001 | ABR-PROFILE-001 | 22-01 |
| 17 | PUT | `/api/v1/daily-calorie-goals/current` | Bearer | TZ | | 200 | IA-PROFILE-001 | ABR-PROFILE-002 | 22-01 |
| 18 | POST | `/api/v1/daily-calorie-goals/current/reset` | Bearer | TZ | | 200 | IA-PROFILE-001 | ABR-PROFILE-003 | 22-01 |

### 2.3 meal (기능 23-xx)

| # | Method | Path | 인증 | TZ | IK | 성공 | Controller | ABR | 기능 |
|---|---|---|---|---|---|---|---|---|---|
| 19 | POST | `/api/v1/meal-recording-drafts` (multipart) | Bearer | TZ | | 201 | IA-MEAL-001 | ABR-MEAL-001 | 23-01 |
| 20 | GET | `/api/v1/meal-recording-drafts/{draftId}` | Bearer | TZ | | 200 | IA-MEAL-001 | ABR-MEAL-011 | 23-01 |
| 21 | PUT | `/api/v1/meal-recording-drafts/{draftId}/meal-photo` (multipart) | Bearer | TZ | | 200 | IA-MEAL-001 | ABR-MEAL-002 | 23-01 |
| 22 | POST | `/api/v1/meal-recording-drafts/{draftId}/recognition` | Bearer | TZ | IK | 200 | IA-MEAL-001 | ABR-MEAL-003 | 23-02 |
| 23 | POST | `/api/v1/meal-recording-drafts/{draftId}/manual-entry` | Bearer | TZ | IK | 200 | IA-MEAL-001 | ABR-MEAL-004 | 23-02 |
| 24 | POST | `/api/v1/meal-recording-drafts/{draftId}/food-items` | Bearer | TZ | IK | 200 | IA-MEAL-001 | ABR-MEAL-006 | 23-03 |
| 25 | PATCH | `/api/v1/meal-recording-drafts/{draftId}/food-items/{foodItemId}` | Bearer | TZ | IK | 200 | IA-MEAL-001 | ABR-MEAL-005 | 23-03 |
| 26 | DELETE | `/api/v1/meal-recording-drafts/{draftId}/food-items/{foodItemId}` | Bearer | TZ | | 200 | IA-MEAL-001 | ABR-MEAL-007 | 23-03 |
| 27 | POST | `/api/v1/meal-recording-drafts/{draftId}/save` | Bearer | TZ | | 201 / 200(이미 저장) | IA-MEAL-001 | ABR-MEAL-008 | 23-04 |
| 28 | POST | `/api/v1/meal-recording-drafts/{draftId}/direct-entry` | Bearer | TZ | | 201 / 200 | IA-MEAL-001 | ABR-MEAL-009 | 23-04 |
| 29 | DELETE | `/api/v1/meal-recording-drafts/{draftId}` | Bearer | | | 204 | IA-MEAL-001 | ABR-MEAL-010 | 23-05 |
| 30 | GET | `/api/v1/meal-records/{mealRecordId}` | Bearer | | | 200 | IA-MEAL-002 | ABR-MEAL-012 | 23-06 |
| 31 | PATCH | `/api/v1/meal-records/{mealRecordId}` (AI 변경은 `correctionPreviewId` 필요, AI 호출 없음) | Bearer | TZ | | 200 | IA-MEAL-002 | ABR-MEAL-014 | 23-07 |
| 32 | DELETE | `/api/v1/meal-records/{mealRecordId}?version={n}` | Bearer | | | 204 | IA-MEAL-002 | ABR-MEAL-015 | 23-08 |
| 39 | POST | `/api/v1/meal-records/{mealRecordId}/correction-previews` (수정 재추정, WA-63) | Bearer | TZ | IK | 201 / 200(같은 Key) | IA-MEAL-002 | ABR-MEAL-019 | 23-07 |
| 33 | GET | `/api/v1/meal-photos/{mealPhotoId}/content` | Bearer | | | 200 (image/jpeg) | IA-MEAL-003 | ABR-MEAL-013 | 23-06 |

### 2.4 quota · intake (기능 24-xx, 25-xx)

| # | Method | Path | 인증 | TZ | IK | 성공 | Controller | ABR | 기능 |
|---|---|---|---|---|---|---|---|---|---|
| 34 | GET | `/api/v1/recognition-usages/today` | Bearer | TZ | | 200 | IA-QUOTA-002 | ABR-QUOTA-003 | 24-03 |
| 35 | GET | `/api/v1/daily-intakes/{date}` | Bearer | TZ | | 200 | IA-INTAKE-001 | ABR-INTAKE-001 | 25-01 |
| 36 | GET | `/api/v1/monthly-eating-habits/{yearMonth}` | Bearer | TZ | | 200 | IA-INTAKE-002 | ABR-INTAKE-002 | 25-02 |

### 2.5 공통 기반 (기능 10-xx, Domain 아님)

| # | Method | Path | 인증 | 성공 | 담당 | 기능 |
|---|---|---|---|---|---|---|
| 37 | GET | `/api/v1/app-compatibility` | 없음 | 200 `{minSupportedVersion, platform}` | CF-12 | 10-10 |
| 38 | GET | `/health` | 없음 | 200 `{"status":"ok"}` | CF-08 | 10-06 |

### 2.6 Web 안내 페이지 (Server 렌더링 HTML, 기능 21-05 / 21-10 / 21-11)

| # | Method | Path | 인증 | 내용 | Controller | ABR |
|---|---|---|---|---|---|---|
| W1 | GET | `/web/email-verification?token=` | Link 소지 | 대상 Email(마스킹) + "인증 완료" 버튼 (GET은 상태를 바꾸지 않음 — 메일 보안 검사기의 Link 선조회 대비) + App 설치 안내 | IA-IDENTITY-006 | ABR-IDENTITY-009 |
| W2 | POST | `/web/email-verification` | Link + CSRF | 인증 완료 결과 | IA-IDENTITY-006 | ABR-IDENTITY-005 |
| W3 | GET | `/web/password-reset?token=` | Link 소지 | 새 비밀번호 Form | IA-IDENTITY-006 | ABR-IDENTITY-009 |
| W4 | POST | `/web/password-reset` | Link + CSRF | 재설정 결과 | IA-IDENTITY-006 | ABR-IDENTITY-008 |
| W5 | GET | `/web/account-deletion` | 없음 | Web 계정 삭제 페이지 : Email Login Account 로그인 Form + SNS Account 선택 버튼(Google·Kakao·Apple → W8) (WA-62) | IA-IDENTITY-006 | - |
| W6 | POST | `/web/account-deletion` | Email·비밀번호 + CSRF | 삭제 접수 결과 | IA-IDENTITY-006 | ABR-IDENTITY-020 |
| W7 | GET | `/web/legal/{documentType}` | 없음 | 이용약관·개인정보 처리방침 현재 버전 | IA-IDENTITY-006 | ABR-IDENTITY-021 |
| W8 | GET | `/web/account-deletion/sns/{provider}` | 없음 (Browser 결합 Cookie 발급) | SNS Account 본인 확인 시작 → provider 로그인으로 302 (WA-62) | IA-IDENTITY-021 | ABR-IDENTITY-022 |
| W9 | GET | `/web/account-deletion/sns/{provider}/callback?code=&state=` | State + Cookie | Google·Kakao Callback → 삭제 확인 화면 | IA-IDENTITY-021 | ABR-IDENTITY-023 |
| W10 | POST | `/web/account-deletion/sns/apple/callback` (`form_post`) | State + Cookie | Apple Callback → 삭제 확인 화면 | IA-IDENTITY-021 | ABR-IDENTITY-023 |
| W11 | POST | `/web/account-deletion/sns/confirm` | Web 삭제 확인 결과 + Cookie + CSRF | 최종 확인 → 삭제 요청 접수 결과 | IA-IDENTITY-021 | ABR-IDENTITY-024 |
| - | GET | `/.well-known/assetlinks.json`, `/.well-known/apple-app-site-association` | 없음 | App Links / Universal Links 연결 파일 (정적, 설정값) | FD-IDENTITY-003 | - |

- Email Link URL은 W1 / W3 주소 하나다. App이 설치된 기기에서는 OS가 App으로 열고(App Links / Universal Links), 없으면 Browser가 Web 안내 페이지를 연다 (FR-AUTH-012, WA-26, WA-41).
- Link 값은 Query로만 전달되므로 Edge Access Log에서 Query를 기록하지 않고(CF-02), 페이지는 `Referrer-Policy: no-referrer`를 쓴다 (SEC-AUTHN-010 ⑨).

| 구분 | 수 |
|---|---|
| REST (Domain) | 38 |
| REST (공통 기반) | 2 |
| Web 안내 페이지 | 11 |
| App Link 연결 파일 | 2 |

### 2.7 재동의 전 허용 범위 (WA-64)

재동의가 필요한 Account(EBR-IDENTITY-013)는 `ESSENTIAL` 요청만 처리하고, 그 밖의 인증 필요 요청은 403 `CONSENT_RENEWAL_REQUIRED`(`details.documents`)로 거부한다.

| 분류 | Endpoint 번호 |
|---|---|
| `ESSENTIAL` (재동의 전 허용) | 10 동의 문서, 11 갱신, 12 Logout, 13 내 Account, 14 재인증, 15 Account Deletion, 40 재동의, 37 App 호환, 인증 전 허용 요청 전체 |
| `NORMAL` (재동의 후) | 16 ~ 36, 39 |

## 3. 응답 모델 (공통 DTO)

| DTO | 필드 | 사용 Endpoint |
|---|---|---|
| `LoginSessionResponse` | `accountId`, `accessCredential`, `accessExpiresAt`, `refreshCredential`, `refreshExpiresAt` | 1, 2, 6, 11 |
| `NutritionDto` | `calorieKcal`, `carbohydrateGrams`(null = 입력 없음), `proteinGrams`, `fatGrams`, `macroPartiallyMissing` | 19 ~ 36 |
| `FoodItemDto` | `foodItemId`, `foodName`, `quantityGrams`(null 가능), `nutrition`(NutritionDto, `macroPartiallyMissing` 제외), `valueSource`(`AI_ESTIMATED` / `USER_ENTERED`) | 19 ~ 31 |
| `RecognitionUsageDto` | `limit`, `used`, `remaining`, `resetsAt`, `limitReached`, `dailyCapReached` | 19 ~ 28, 34 |
| `MealRecordingDraftDto` | `draftId`, `status`, `entryMethod`, `mealPhotoId`, `defaultMealDateTime`, `foodItems[]`, `total`, `estimated`, `directEntryAvailable`, `savedMealRecordId`, `recognitionUsage` | 19 ~ 26 |
| `CorrectionPreviewDto` | `correctionPreviewId`, `expiresAt`, `baseVersion`, `foodItems[]`, `total`, `estimated`, `recognitionUsage` | 39 |
| `MealRecordDto` | `mealRecordId`, `version`, `mealDateTime`, `timeZone`, `mealDate`, `mealTimeSlot`(`BREAKFAST` / `LUNCH` / `DINNER` / `LATE_NIGHT`), `entryMethod`(`PHOTO` / `MANUAL_ENTRY` / `DIRECT_ENTRY`), `mealPhotoId`, `foodItems[]`, `total`, `estimated`, `createdAt`, `updatedAt` | 27, 28, 30, 31 |

## 4. 오류 코드 확정표 (common-foundation.md 3.1절 → TASK-00000008 확정)

**기준** : 새 코드 3개(`CONSENT_RENEWAL_REQUIRED`, `CORRECTION_PREVIEW_REQUIRED`, `WEB_VERIFICATION_INVALID`, WA-63·64·62 반영)는 business-rules.md 8절에 아직 없어 이 표가 기준이다 (OQ-FEAT-005와 함께 동기화). 오류 코드는 [business-rules.md](../domain/business-rules.md) 8절 도메인 코드를 그대로 쓴다. common-foundation.md 3.1절의 예시 코드 중 도메인 코드와 이름이 다른 것은 아래 "대체" 열로 통일한다 (AS-FEAT-009, OQ-FEAT-005). 응답 `code` 값이 App 분기 기준이다.

### 4.1 공통 (CF)

| code | HTTP | 의미 | 출처 |
|---|---|---|---|
| `VALIDATION_FAILED` | 400 (본문 해석 불가·Content-Type) / 422 (필드 형식) + `fieldErrors` | 입력 형식 오류 | CF-03, CF-05 |
| `AUTHENTICATION_REQUIRED` | 401 | 인증 필요 (Credential 없음·무효·Logout·Account 삭제 중·삭제됨 — 구분 안 함) | BR-AUTH-015, 018, 019, SEC-API-001 |
| `SESSION_EXPIRED` | 401 | 사용 Credential 만료 → App이 1회 갱신 | BR-AUTH-017 |
| `REAUTHENTICATION_REQUIRED` | 401 | 재인증 결과 없음·만료·사용됨 | SEC-AUTHN-014 |
| `RESOURCE_NOT_FOUND` | 404 | Draft·Meal Photo·Food Item 없음 (다른 Account 대상 포함) | SEC-AUTHZ-003 |
| `RATE_LIMITED` | 429 | 출처 단위 요청 제한 (Edge·Middleware) | CF-12 |
| `UNSUPPORTED_APP_VERSION` | 426 | 최소 지원 App 버전 미만 | BR-COM-001 (common-foundation `APP_UPDATE_REQUIRED` 대체) |
| `CONSENT_RENEWAL_REQUIRED` | 403 + `details.documents` | 재동의 전 `NORMAL` 기능 요청 (WA-64, EBR-IDENTITY-013) — 새 코드 | 2.7절 |
| `TIME_ZONE_REQUIRED` | 422 | `X-Time-Zone` 없음·무효 | BR-MEAL-015 |
| `SERVICE_TEMPORARILY_UNAVAILABLE` | 503 | Database·저장소 장애, 변경 없음 | BR-COM-002 |
| `INTERNAL_ERROR` | 500 | 그 밖의 내부 오류 (내부 정보 없음) | CF-03 |

### 4.2 identity

| code | HTTP | 사용 Endpoint | 출처 |
|---|---|---|---|
| `UNSUPPORTED_LOGIN_METHOD` | 422 | 1, 14 | BR-AUTH-001 |
| `INVALID_SNS_CREDENTIAL` | 401 | 1, 2, 14 | BR-AUTH-002, EBR-IDENTITY-011 |
| `SNS_PROVIDER_UNAVAILABLE` | 503 | 1, 14 | CF-03 (Application) |
| `CONSENT_REQUIRED` | 422 | 2, 3 | BR-AUTH-008, WA-53 |
| `INVALID_EMAIL_FORMAT` | 422 | 3, 4, 6, 7, W6 | BR-AUTH-006 |
| `PASSWORD_POLICY_VIOLATION` | 422 | 3, 8, W4 | BR-AUTH-007 |
| `EMAIL_REQUEST_RATE_LIMITED` | 429 + `retryAfterSeconds` | 3, 4, 7 | BR-AUTH-011 (common-foundation `MAIL_SEND_LIMITED` 대체) |
| `MAIL_SEND_FAILED` | 503 | 3, 4, 7 | CF-03 (Application) |
| `EMAIL_LINK_INVALID` | 422 | 5, 8, 9, W2, W4 | BR-AUTH-010 |
| `INVALID_CREDENTIALS` | 401 | 6, 14, W6 | BR-AUTH-013 |
| `LOGIN_ATTEMPTS_EXCEEDED` | 429 + `retryAfterSeconds` | 6, 14, W6 | BR-AUTH-014 |
| `EMAIL_NOT_VERIFIED` | 403 | 6, W6 | BR-AUTH-009 |
| `DELETION_NOT_CONFIRMED` | 422 | 15, W6, W11 | BR-USER-004 |
| `WEB_VERIFICATION_INVALID` | Web 페이지 결과 (HTTP 200 안내 HTML) | W9 ~ W11 | EBR-IDENTITY-012 (WA-62) — 새 코드, REST 응답 없음 |
| `CONSENT_REQUIRED` (재동의) | 422 | 40 | EBR-IDENTITY-013 |
| `ACCOUNT_DELETION_IN_PROGRESS` | 202 (오류 아님, 상태 응답) | 15 | BR-USER-006 |
| 외부 비노출 : `ACCOUNT_ALREADY_EXISTS`, `ACCOUNT_LINKING_NOT_SUPPORTED`, `EMAIL_ALREADY_REGISTERED`, `SESSION_REVOKED`, `ACCOUNT_DELETED`, `ACCOUNT_DELETION_INCOMPLETE`, `CLEANUP_RETRY_EXHAUSTED`, `PERSONAL_DATA_NOT_ALLOWED` | - | 내부 판정·Audit·Log에서만 사용. 응답은 수렴(기존 Account로 로그인) 또는 `AUTHENTICATION_REQUIRED`·같은 접수 응답 | SEC-AUTHN-008, SEC-SESS-007 |

### 4.3 profile

| code | HTTP | 사용 Endpoint | 출처 |
|---|---|---|---|
| `INVALID_CALORIE_GOAL` | 422 | 17 | BR-USER-001 |

### 4.4 meal · quota

| code | HTTP | `details` | 사용 Endpoint | 출처 / 대체 |
|---|---|---|---|---|
| `UNSUPPORTED_PHOTO_FORMAT` | 415 | - | 19, 21 | BR-MEAL-001 |
| `PHOTO_TOO_LARGE` | 413 | `maxBytes` | 19, 21 | BR-MEAL-002 |
| `INVALID_PHOTO_FILE` | 422 | - | 19, 21 | BR-MEAL-003 |
| `MULTIPLE_PHOTOS_NOT_ALLOWED` | 409 | - | 21 | BR-MEAL-004 |
| `FOOD_NOT_RECOGNIZED` | 422 | `draftStatus`, `recognitionUsage` | 22, 23 | BR-MEAL-005 |
| `AI_SERVICE_UNAVAILABLE` | 503 + `retryAfterSeconds` | `draftStatus`, `directEntryAvailable` | 22, 23 | BR-MEAL-031 (common-foundation `FOOD_RECOGNITION_UNAVAILABLE` 대체) |
| `RECOGNITION_LIMIT_EXCEEDED` | 429 | `limit`, `used`, `resetsAt`, `directEntryAvailable` | 22, 23 | BR-MEAL-027 (common-foundation `RECOGNITION_LIMIT_REACHED` 대체) |
| `AI_DAILY_CAP_REACHED` | 429 | `resetsAt`, `directEntryAvailable` | 22, 23 | BR-MEAL-030 |
| `RECALCULATION_FAILED` | 503 (원인 AI 장애) / 429 (원인 한도) / 422 (원인 음식 없음) | `cause`(위 코드 중 하나), `recognitionUsage` | 24, 25, 39 | BR-MEAL-024 |
| `INVALID_FOOD_NAME` | 422 + `fieldErrors` | - | 24, 25, 28, 31 | BR-MEAL-008 |
| `INVALID_FOOD_QUANTITY` | 422 + `fieldErrors` | - | 25, 28, 31 | BR-MEAL-009 |
| `INVALID_CALORIE` | 422 + `fieldErrors` | - | 28 | BR-MEAL-010 |
| `INVALID_MACRO` | 422 + `fieldErrors` | - | 28 | BR-MEAL-011 |
| `FOOD_ITEM_REQUIRED` | 422 | - | 26, 27, 28, 31 | BR-MEAL-012 (common-foundation `MEAL_RECORD_REQUIRES_FOOD_ITEM` 대체) |
| `INVALID_MEAL_DATETIME` | 422 + `fieldErrors` | - | 27, 28, 31 | BR-MEAL-014 |
| `RECOGNITION_RESULT_REQUIRED` | 409 | `draftStatus` | 22, 27 | state-transition 4절 |
| `DIRECT_ENTRY_NOT_AVAILABLE` | 409 | `draftStatus` | 28 | BR-MEAL-025 |
| `MEAL_RECORD_ALREADY_SAVED` | 409 | `savedMealRecordId` | 21 ~ 26 | BR-MEAL-017 (common-foundation `DRAFT_ALREADY_SAVED` 대체) |
| `DRAFT_DISCARDED` | 409 | - | 20 ~ 28 | BR-MEAL-019 (common-foundation `DRAFT_EXPIRED` 대체 — 만료도 `DISCARDED`) |
| `MEAL_PHOTO_UNAVAILABLE` | 409 | - | 27, 28 | BR-MEAL-018 |
| `MEAL_RECORD_NOT_FOUND` | 404 | - | 30, 31 | BR-AUTH-016, BR-MEAL-022 |
| `CORRECTION_PREVIEW_REQUIRED` | 409 | - | 31 | EBR-MEAL-009 (WA-63) — 새 코드 |
| `MEAL_RECORD_CONFLICT` | 409 | `currentVersion`은 주지 않음 (다시 조회) | 31, 32 | BR-MEAL-021 (common-foundation `MEAL_RECORD_VERSION_CONFLICT` 대체) |
| 외부 비노출 : `TOTAL_MISMATCH`, `MEAL_PHOTO_IMMUTABLE`, `AGGREGATE_INCONSISTENT` | 500 `INTERNAL_ERROR` | - | - | 내부 결함 검사 (API에 Meal Photo 변경 필드가 없어 `MEAL_PHOTO_IMMUTABLE`은 도달 불가) |

### 4.5 ops (Script 종료 코드·메시지로 사용, HTTP 아님)

`RELEASE_VERSION_ALREADY_EXISTS`, `PACKAGE_INTEGRITY_MISMATCH`, `VERIFICATION_RECORD_REQUIRED`, `VERSION_ALREADY_DEPLOYED`, `DEPLOYMENT_IN_PROGRESS`, `NO_PREVIOUS_VERSION`, `VERIFICATION_FAILED`, `ROLLBACK_INCOMPATIBLE`, `DEPLOYMENT_ALREADY_ENDED` — 종료 코드 번호는 TASK-00000011.

### 4.6 mobile 처리 요약 (오류 코드 → 화면 동작, CF-10 문구 Key 대상)

| code | 화면 동작 |
|---|---|
| `SESSION_EXPIRED` | Interceptor가 갱신 1회 + 원요청 1회 재전송 (화면 노출 없음) |
| `AUTHENTICATION_REQUIRED` | 기기 Credential·User 데이터 삭제 → 로그인 화면 |
| `UNSUPPORTED_APP_VERSION` | 업데이트 안내 화면 (스토어 이동) |
| `RECOGNITION_LIMIT_EXCEEDED`, `AI_DAILY_CAP_REACHED` | 다음 가능 시각 + Direct Entry 진입 |
| `AI_SERVICE_UNAVAILABLE` | 재시도 / Manual Entry / Direct Entry |
| `FOOD_NOT_RECOGNIZED` | 다시 촬영 / Manual Entry |
| `MEAL_RECORD_CONFLICT` | 최신 값 다시 불러오기 |
| `CONSENT_RENEWAL_REQUIRED` | 재동의 화면 (거부 시 Logout / Account Deletion만) |
| `CORRECTION_PREVIEW_REQUIRED` | 수정 확인 화면 만료 안내 → 저장 다시 |
| `VALIDATION_FAILED`, `INVALID_*`, `FOOD_ITEM_REQUIRED` | `fieldErrors` 필드 표시 |
| `RATE_LIMITED`, `*_RATE_LIMITED`, `LOGIN_ATTEMPTS_EXCEEDED` | `retryAfterSeconds` 후 다시 시도 안내 |
| `SERVICE_TEMPORARILY_UNAVAILABLE`, `INTERNAL_ERROR`, Network 오류 | 일시 오류 + 수동 재시도 (FR-COM-001, 002) |
