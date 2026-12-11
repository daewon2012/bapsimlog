# IA — meal

- 작성 : TASK-00000008 (2026-12-12)
- 입력 : [abr/meal.md](../abr/meal.md), [api-catalog.md](../api-catalog.md) 2.3절, ADR-008, ADR-009, ADR-010(AI Adapter), [api-security.md](../../security/api-security.md), [data-architecture.md](../../architecture/data-architecture.md) 4.2 ~ 4.4절
- 위치 : backend `bapsimlog/interface/meal/`, `bapsimlog/infrastructure/meal/` (AI ACL 포함), mobile `lib/interface/meal/`
- 공통 처리는 [identity.md](identity.md) 머리말과 같다. 모든 Draft·Meal Record·Meal Photo 조회는 `RequesterContext.account_id` 범위로 하며, 다른 Account 대상은 "없음"과 같은 응답이다 (SEC-AUTHZ-003).
- 공통 응답 DTO(`MealRecordingDraftDto`, `MealRecordDto`, `FoodItemDto`, `NutritionDto`, `RecognitionUsageDto`)는 api-catalog.md 3절을 따른다.

## 1. backend Inbound

### IA-MEAL-001 Meal Recording Draft Controller

| 항목 | 내용 |
|---|---|
| Layer | IA |
| Application / Module | backend / meal |
| Direction / Type | Inbound / Controller |
| Description | 식사 기록 시작부터 저장·취소까지 Draft API 11개를 ABR 입력으로 바꾼다. 응답 변환은 IA-MEAL-012가 한다. |
| Actor / Permission | 인증된 User / Meal Photo Upload, Draft Create·Read·Update·Delete Own, Meal Record Create Own |
| Calls ABR | ABR-MEAL-001 ~ 011 |
| Endpoint | api-catalog.md 19 ~ 29번 |
| Input | **시작 (multipart)** : `photo` 선택, 파일 1개, `image/jpeg`, 6MB 이하(Edge) · `photoSource` 사진 있으면 필수 `CAMERA` / `ALBUM` · `capturedAt` 선택 RFC 3339 (카메라 촬영 시각) · 사진 없는 시작은 `photo`·`photoSource` 생략 (Manual Entry 또는 한도·장애 시 Direct Entry 진행, 판정은 ABR). **사진 교체 (multipart)** : `photo` 필수, `photoSource`, `capturedAt`. **recognition** : Body 없음, `Idempotency-Key` 필수. **manual-entry** : `text` 필수 1 ~ 200자(앞뒤 공백 제거 후), `Idempotency-Key` 필수. **food-items 추가** : `text` 필수 1 ~ 200자, `Idempotency-Key` 필수. **food-items 수정 (PATCH)** : `foodName` 선택 1 ~ 200자, `quantityGrams` 선택 Number(소수 1자리), 둘 중 1개 이상, `Idempotency-Key`(AI 재추정이 필요할 수 있으므로 필수). **save** : `mealDateTime` 선택 RFC 3339(Offset 필수). **direct-entry** : `foodItems` 필수 1 ~ 20개 `{foodName 1 ~ 50자, calorieKcal 필수 Number, carbohydrateGrams·proteinGrams·fatGrams 선택 Number 또는 null, quantityGrams 선택}`, `mealDateTime` 선택. Path `draftId`·`foodItemId` UUID. 모든 요청 `X-Time-Zone` 필수(취소 제외) |
| Output | 시작 201, 교체·조회·recognition·manual-entry·food-items 200 : `MealRecordingDraftDto`. save·direct-entry : 201 `MealRecordDto` (이미 저장된 Draft 재요청은 200 + 같은 Meal Record). 취소 204 |
| Data Mapping | multipart → `StartMealRecordingCommand(account_id, photo_bytes, source, captured_at, time_zone)`. recognition → `RecognizeFoodCommand(draft_id, idempotency_key, time_zone)`. PATCH Body → `EditDraftFoodItemCommand(food_item_id, name?, quantity?)`. direct-entry → `SaveDirectEntryCommand(items[], meal_date_time?)`. 숫자는 Decimal로 변환(소수 2자리 이상 입력은 Schema 거부). 사진 Byte는 메모리 상한(6MB)까지만 읽는다 |
| Error Mapping | api-catalog.md 4.4절 그대로. 요점 : `UNSUPPORTED_PHOTO_FORMAT` 415, `PHOTO_TOO_LARGE` 413, `INVALID_PHOTO_FILE` 422, `MULTIPLE_PHOTOS_NOT_ALLOWED` 409, `FOOD_NOT_RECOGNIZED` 422, `AI_SERVICE_UNAVAILABLE` 503, `RECOGNITION_LIMIT_EXCEEDED` / `AI_DAILY_CAP_REACHED` 429(`details.directEntryAvailable`), `RECALCULATION_FAILED` 원인별, `RECOGNITION_RESULT_REQUIRED`·`DIRECT_ENTRY_NOT_AVAILABLE`·`MEAL_RECORD_ALREADY_SAVED`·`DRAFT_DISCARDED`·`MEAL_PHOTO_UNAVAILABLE` 409, `RESOURCE_NOT_FOUND` 404. 오류 응답에도 `details.draftStatus`를 넣어 App이 다음 화면을 고른다 |
| Dependencies | CF-03, CF-04, CF-05(파일 크기·형식 1차), CF-12, IA-MEAL-012 |
| Related Requirements | FR-MEAL-001 ~ 016, FR-MEAL-020 |
| Related Use Cases / Scenarios | UC-MEAL-001 / SCN-COM-MEAL-001 ~ 004, SCN-BACKEND-MEAL-001, SCN-MOBILE-MEAL-001 ~ 003, SCN-ERR-MEAL-001 ~ 010, SCN-ERR-NETWORK-003 |
| Priority | Must (food-items 추가·제외는 Should) |
| Acceptance Criteria | ① 7MB 업로드 → 413(Edge 또는 App 서버), 파일 저장 없음. ② `Idempotency-Key` 없이 recognition → 422 `VALIDATION_FAILED`. ③ 같은 Key 재요청 → 같은 결과, AI 호출 1회. ④ direct-entry Body에 `valueSource`·`total` 포함 → 422(알 수 없는 필드). |

### IA-MEAL-002 Meal Record Controller

| 항목 | 내용 |
|---|---|
| Layer | IA |
| Application / Module | backend / meal |
| Direction / Type | Inbound / Controller |
| Calls ABR | ABR-MEAL-012, 014, 015, 019 |
| Endpoint | `GET`·`PATCH`·`DELETE /api/v1/meal-records/{mealRecordId}`, `POST /api/v1/meal-records/{mealRecordId}/correction-previews` (WA-63) |
| Input | Path `mealRecordId` UUID. **PATCH** : `version` 필수 정수 ≥ 1 · `changes` 0 ~ 20개 배열 `{type: UPDATE / ADD / REMOVE, foodItemId(UPDATE·REMOVE 필수), foodName(UPDATE 선택·ADD 필수 1 ~ 200자), quantityGrams(UPDATE 선택), text(ADD 필수 1 ~ 200자)}` · `mealDateTime` 선택 · `changes`·`mealDateTime` 중 1개 이상 · `correctionPreviewId` UUID (AI 재추정 변경이 있으면 필수) · `X-Time-Zone` 필수. **correction-previews** : `version`, `changes`(PATCH와 같은 형식, AI 재추정 변경 1개 이상) · `Idempotency-Key` 필수 · `X-Time-Zone` 필수. **DELETE** : Query `version` 필수 정수 ≥ 1 |
| Output | GET·PATCH 200 `MealRecordDto` (PATCH 후 version + 1), correction-previews 201 `CorrectionPreviewDto{correctionPreviewId, expiresAt, baseVersion, foodItems[], total, estimated, recognitionUsage}` (같은 Key 재요청은 200 + 같은 값), DELETE 204 (이미 없음도 204) |
| Data Mapping | Body → `CorrectMealRecordCommand(record_id, expected_version, changes[], meal_date_time?, correction_preview_id?, time_zone)`, `PrepareMealRecordCorrectionCommand(record_id, expected_version, changes[], idempotency_key, time_zone)`. 변경 목록 지문은 Mapper가 정규화(순서·공백)한 값으로 만든다. Meal Record → `MealRecordDto` (Meal Photo는 ID만, 내용은 IA-MEAL-003) |
| Error Mapping | `MEAL_RECORD_NOT_FOUND` 404, `MEAL_RECORD_CONFLICT` 409, `FOOD_ITEM_REQUIRED` 422, `INVALID_FOOD_NAME`·`INVALID_FOOD_QUANTITY`·`INVALID_MEAL_DATETIME` 422 + `fieldErrors`(`changes[i].foodName` 형식 경로), `RECALCULATION_FAILED` 원인별 (correction-previews, 변경 없음), `CORRECTION_PREVIEW_REQUIRED` 409 (PATCH) |
| Dependencies | CF-03, CF-04, CF-05 |
| Related Requirements | FR-MEAL-017 ~ 019, FR-MEAL-006 |
| Related Use Cases / Scenarios | UC-MEAL-002 ~ 004 / SCN-COM-MEAL-005 ~ 007, SCN-ERR-MEAL-011 ~ 013, SCN-ERR-AUTHZ-001 ~ 003 |
| Priority | Must |
| Acceptance Criteria | ① 다른 Account의 ID → 404 (403 아님). ② 이전 version으로 PATCH → 409, 값 변화 없음. ③ AI 재추정 실패 → Preview 없음, Meal Record 변화 없음. ④ PATCH는 AI를 호출하지 않는다 (WA-63). |

### IA-MEAL-003 Meal Photo Content Controller

| 항목 | 내용 |
|---|---|
| Layer | IA |
| Application / Module | backend / meal |
| Direction / Type | Inbound / Controller |
| Calls ABR | ABR-MEAL-013 |
| Endpoint | `GET /api/v1/meal-photos/{mealPhotoId}/content` |
| Input | Path `mealPhotoId` UUID, `Authorization` 필수 (공개 URL 없음, SEC-FILE-003) |
| Output | 200 `image/jpeg` Stream, `Cache-Control: private, no-store`, `Content-Disposition: inline`, `X-Content-Type-Options: nosniff` |
| Data Mapping | Meal Photo → 저장 Key → `MealPhotoStoragePort.open` Stream. 파일 이름·저장 경로는 응답하지 않는다 |
| Error Mapping | 없음·다른 Account·파일 없음 → 404 `RESOURCE_NOT_FOUND` |
| Dependencies | CF-03, CF-04 |
| Related Requirements / UC / SCN | FR-MEAL-017 / UC-MEAL-002 / SCN-COM-MEAL-005, SCN-ERR-MEAL-011 |
| Priority / Acceptance Criteria | Must / ① 저장소 경로 추측 요청(`../`)이 처리되지 않는다 (ID만 받음). |

### IA-MEAL-004 meal Job Handler

| 항목 | 내용 |
|---|---|
| Layer | IA |
| Application / Module | backend / meal |
| Direction / Type | Inbound / Controller (주기 작업·Job·Event 구독) |
| Calls ABR | ABR-MEAL-016 (주기 `meal.cleanup`, 15분 : 6시간 지난 `TEMPORARY` 사진·만료 Draft·`DISCARD_PENDING` 사진 / Job `meal.photo.remove` 재시도), ABR-MEAL-017 (주기 `meal.orphan_file.check`, 1일, Should), ABR-MEAL-018 (Job `meal.account_data.purge`, `AccountDeletionConfirmed` 구독) |
| Input | `limit`(기본 500), `mealPhotoId` / `cleanupTaskId` / `accountId` |
| Output / Data Mapping | Payload → Command, 처리 건수 → 운영 Log·Health 상세 |
| Error Mapping | 파일 삭제 실패 → Cleanup Task 재시도, 10회 → `NEEDS_OPERATOR` |
| Dependencies / Priority | CF-02, CF-08, CF-11 / Must |
| Acceptance Criteria | ① 같은 사진 정리 Job 2회 → 오류 없이 1회 효과. |

## 2. backend Outbound

- 공통 항목 : Layer = IA, Application / Module = backend / meal, Direction = Outbound, Dependencies = CF-06, CF-08, Priority = Must (017용 `list_keys`는 Should). Repository 공통 Error Mapping : Database 장애 → `SERVICE_TEMPORARILY_UNAVAILABLE`.

| ID | 이름 | Type | Implements Port | Data Mapping (Domain 속성) | Error Mapping | FD | Acceptance Criteria |
|---|---|---|---|---|---|---|---|
| IA-MEAL-005 | Meal Recording Draft Gateway | Gateway | `MealRecordingDraftRepository` | `draftId`, `accountId`, `status`, `entryMethod`, `mealPhotoId`, `defaultMealDateTime`, `timeZone`, `recognitionResult`(Food Item 목록 : `foodItemId`, 이름, 양, Calorie, Macro 3, `valueSource`), `failureKind`, `savedMealRecordId`, `expiresAt`, `createdAt`, `updatedAt`, `version`(낙관적 잠금). 조회 조건 : (ID, Account ID), 만료 + 미저장 | 동시 변경 충돌 → 행 잠금으로 직렬화 | FD-MEAL-001 | 다른 Account ID로 조회 → None |
| IA-MEAL-006 | Meal Record Gateway | Gateway | `MealRecordRepository` | `mealRecordId`, `accountId`, `sourceDraftId`(유일), `entryMethod`, `mealPhotoId`, `mealDateTimeUtc`, `timeZone`, `mealDate`, Food Item 목록(위와 같음 + 순서), `total`(합계 저장 — 조회 성능, 저장 시 EBR 계산 값), `version`, `createdAt`, `updatedAt`. `update_if_version` / `delete_if_version`은 조건부 변경 행 수 | `sourceDraftId` 유일 위반 → 기존 Meal Record 반환(`MEAL_RECORD_ALREADY_SAVED` 경로) | FD-MEAL-001 | version 불일치 → false |
| IA-MEAL-007 | Meal Photo Gateway | Gateway | `MealPhotoRepository` | `mealPhotoId`, `accountId`, `storageKey`, `status`(`TEMPORARY` / `ATTACHED` / `DISCARD_PENDING`), `mealRecordId`, `byteSize`, `width`, `height`, `uploadedAt`. `attach_if_temporary` 조건부 변경, `claim_for_cleanup`은 잠금 건너뛰기 조회 | - | FD-MEAL-001 | 동시 2개 저장 → 1건만 연결 |
| IA-MEAL-008 | Meal Photo Storage Gateway | Gateway | `MealPhotoStoragePort` | JPEG Byte ↔ 저장 Key(서버 생성 UUID 이름, 사용자 입력 이름 미사용). 임시 이름 기록 → fsync → Rename. 경로 = 설정 Root + Key | 디스크 가득·권한 오류 → `SERVICE_TEMPORARILY_UNAVAILABLE`, 없음 → `None`/파일 없음 결과 | FD-MEAL-002 | Key에 `/`·`..`가 들어갈 수 없다 |
| IA-MEAL-009 | Image Processor Gateway | Gateway | `ImageProcessorPort` | Byte → 형식 판별(Magic Byte), Decode, 방향 보정, 긴 변 1,600px 축소, EXIF 등 메타데이터 제거 후 JPEG 재인코딩, `PhotoAttributes(format, byteSize, width, height, decodable)`, EXIF 촬영 일시(있으면, 제거 전 추출) | Decode 실패 → `decodable=false`(판정은 EBR), 처리 시간 상한 초과(Decompression Bomb) → `decodable=false` | FD-MEAL-003 | 재인코딩 결과에 GPS 정보가 없다 |
| IA-MEAL-010 | Food Recognition Gateway + ACL | Gateway + Mapper | `FoodRecognitionPort` | 요청 : 사진(base64) 또는 텍스트 + 고정 System Prompt(한국어 음식, JSON Schema 출력 지시) + User 입력은 데이터 구역에만. 응답 JSON → Schema 검증 → `RecognitionOutcome(SUCCESS(items[name, quantityGrams, calorieKcal, carbohydrateGrams, proteinGrams, fatGrams]) / FOOD_NOT_FOUND / SERVICE_ERROR / TIMEOUT)`. 개인 정보(Account ID·Email)는 보내지 않는다. 구현 2개 : Anthropic Gateway, Fake Gateway(테스트·개발) | 시도당 Timeout 15초, 5xx·연결 오류만 자동 재시도 1회 (전체 30초 이내) 후 `SERVICE_ERROR` / `TIMEOUT`. 429(Provider) → `SERVICE_ERROR`. Schema 불일치 → `FOOD_NOT_FOUND`(EBR-MEAL-004 ①) | FD-MEAL-004 | Prompt Injection 문구가 든 텍스트도 출력 Schema 밖 값은 버려진다 |
| IA-MEAL-011 | Meal Cleanup Task Gateway | Gateway | `MealCleanupTaskRepository` | `taskId`, `kind`(`MEAL_PHOTO_REMOVAL`), `accountId`, `storageKey`, `status`, `attempts`, `nextAttemptAt`, `lastErrorCode` | - | FD-MEAL-001 | Account 데이터 삭제 후에도 Task가 남는다 |
| IA-MEAL-013 | Correction Preview Gateway | Gateway | `MealRecordCorrectionPreviewRepository` | `correctionPreviewId`, `accountId`, `mealRecordId`, `baseVersion`, `changesFingerprint`, `idempotencyKey`, 반영 후 Food Item 목록·합계, `status`(`ISSUED` / `USED`), `expiresAt`, `createdAt`. `consume`은 조건부 변경(미사용·기한 전·조건 일치) | - | FD-MEAL-001 | 동시 2회 consume → 1건만 성공 |
| IA-MEAL-012 | Draft · Meal Record Presenter / Mapper | Presenter + Mapper | (IA-MEAL-001·002가 사용) | Draft·Meal Record·`QuotaStatus` → api-catalog.md 3절 DTO. Decimal → JSON Number 소수 1자리, Macro None → `null`, `estimated` = Food Item 하나라도 `AI_ESTIMATED`, `directEntryAvailable` = Draft 상태 판정 결과, 시각은 UTC `Z` + `timeZone` 별도 | Domain 오류 → Problem Details(`code`, `details`) | - | 합계 필드는 항상 Server 계산 값 |

## 3. mobile

- 공통 항목 : Layer = IA, Application / Module = mobile / meal, Dependencies = CF-03, CF-04, CF-10, Priority = Must. 사진·Recognition Result는 메모리에만 두고 기기에 파일로 남기지 않는다 (SEC-DEVICE-002, 변환용 임시 파일은 업로드 후 삭제). 외부 AI로 보내는 값은 사진·텍스트뿐이다 (SEC-DATA-005).

| ID | 이름 | Direction / Type | Calls ABR / Implements Port | Data Mapping | Error Mapping | FD | Related (FR / UC / SCN) | Acceptance Criteria |
|---|---|---|---|---|---|---|---|---|
| IA-MEAL-101 | 촬영 · 사진 선택 Presenter | Inbound / Presenter | ABR-MEAL-101 | 화면 State(촬영 미리보기, 다시 촬영 / 사용, 권한 거부 안내 + 설정 이동, 5MB 초과 안내) | 권한 거부 → 안내 State, 변환 실패 → 다시 선택 | FD-MEAL-101, 102 | FR-MEAL-001 ~ 004 / UC-MEAL-001 / SCN-MOBILE-MEAL-001, SCN-ERR-MEAL-001 | 권한 영구 거부 시 설정 이동 버튼 |
| IA-MEAL-102 | 식사 기록 진행 Presenter | Inbound / Presenter | ABR-MEAL-102, 103 | 진행 State(`draftStatus` → 화면 : 인식 중 / 결과 / 실패 / 장애 / 한도), Food Item 편집 행(이름, 양, Calorie, Macro, 추정 표시), 합계, 남은 횟수, 식사 일시 선택기, Direct Entry 입력 행 | `details.draftStatus`·`directEntryAvailable`로 다음 화면 결정, `fieldErrors` → 행·필드 표시 | FD-MEAL-104 | FR-MEAL-005 ~ 016, 020 / UC-MEAL-001 / SCN-COM-MEAL-001 ~ 004, SCN-MOBILE-MEAL-002, 003 | 인식 중 화면 이탈 → 취소 확인 Dialog |
| IA-MEAL-103 | 상세 · 수정 · 삭제 Presenter | Inbound / Presenter | ABR-MEAL-104, 105, 106 | 상세 State(사진, Food Item, 합계, 추정 표시, 식사 일시·시간대), 수정 State(변경 목록 `changes[]` 누적, 양 변경 비례 미리보기 — 표시용, 저장 값은 Server), **수정 확인 화면 State**(재추정 결과 Food Item·합계·추정 표시, Preview 만료 시각, 확정 / 취소, WA-63), 삭제 확인 | `MEAL_RECORD_CONFLICT` → 다시 불러오기, `MEAL_RECORD_NOT_FOUND` → 홈 | FD-MEAL-104 | FR-MEAL-017 ~ 019 / UC-MEAL-002 ~ 004 / SCN-COM-MEAL-005 ~ 007 | 사진 로드 실패해도 나머지 표시 |
| IA-MEAL-104 | Meal API Gateway | Outbound / Gateway | `MealApiPort` | Port Method ↔ api-catalog.md 19 ~ 34번, 39번(`prepare_correction`). multipart 생성, `Idempotency-Key` 생성·재전송 시 같은 값 재사용, `X-Time-Zone` 첨부. 사진 응답 → 메모리 Image | Problem Details → `ApplicationError`(`details` 포함), 업로드 Timeout 60초 / 인식 Timeout 45초 / 그 밖 15초 → `NetworkError` | FD-MEAL-104 (dio) | FR-MEAL 전체 | 인식 요청 Timeout 후 재시도 → 같은 Key |
| IA-MEAL-105 | Photo Source Gateway | Outbound / Gateway | `PhotoSourcePort` | OS 카메라·앨범 결과 → `Photo(bytes 또는 임시 경로, source, capturedAt)`, 권한 상태 → `GRANTED` / `DENIED` / `PERMANENTLY_DENIED` / `LIMITED` | 사용자 취소 → `null` | FD-MEAL-101, 102 (-ANDROID / -IOS) | FR-MEAL-001 ~ 003 | iOS 제한 접근(LIMITED)에서도 선택 가능 |
| IA-MEAL-106 | Image Converter Gateway | Outbound / Gateway | `ImageConverterPort` | HEIC·PNG 등 → JPEG(긴 변 1,600px, 품질 85), EXIF 방향 반영 | 변환 실패 → `ImageConversionFailed` | FD-MEAL-103 (-ANDROID / -IOS) | FR-MEAL-004 | 결과가 5MB 이하 |
