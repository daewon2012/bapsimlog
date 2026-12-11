# ABR — meal

- 작성 : TASK-00000008 (2026-12-12)
- 입력 : [ebr/meal.md](../ebr/meal.md), [UC-MEAL.md](../../use-cases/UC-MEAL.md), [data-architecture.md](../../architecture/data-architecture.md) 4.2 ~ 4.4절, ADR-008, ADR-009, diagrams 05-sequence-uc-meal-001 / 003
- 위치 : backend `bapsimlog/application/meal/`, mobile `lib/application/meal/`
- 공통 Port : `UnitOfWork`, `Clock`, `IdGenerator`, `EventPublisher`, `JobQueue`, `AuditRecorder`, `AppLogger`, `ExternalCallRecorder`, `RequesterContext`
- 모든 조회·변경은 `RequesterContext.account_id`로 범위를 정하고, 다른 Account 대상은 "없음"과 같은 결과다 (SEC-AUTHZ-002, 003).
- AI 호출 Use Case 공통 순서 (ADR-009) : ① Draft·입력 확인 → ② `QuotaPort.reserve` (Tx-A) → ③ `FoodRecognitionPort` 호출 (Transaction 밖, 최대 30초) → ④ 결과 반영 + `QuotaPort.settle` (Tx-B, 같은 UoW). 같은 `Idempotency-Key` 재요청은 ②에서 이전 결과를 확인하고 AI를 다시 부르지 않는다 (AS-FEAT-015).

## 1. backend Use Case

### ABR-MEAL-001 식사 기록 시작 (StartMealRecording)

| 항목 | 내용 |
|---|---|
| Layer | ABR |
| Application / Module | backend / meal |
| Description | Meal Photo(선택)를 받아 검증·메타데이터 제거·저장하고 Draft를 만든다. 한도 도달이면 `LIMIT_REACHED` Draft로 시작한다. 사진 없이 시작(Manual Entry·Direct Entry)도 같은 Use Case다. |
| Actor / Permission | User / Meal Photo Upload, Draft Create Own |
| Input | `RequesterContext`, 사진 Byte(선택), 사진 출처(`CAMERA` / `ALBUM`), 촬영 시각(카메라, 선택), User Time Zone |
| Output | Draft(ID, 상태, Meal Photo ID, 기본 식사 일시, 한도 상태) |
| Flow | 1. 사진 있으면 `ImageProcessorPort.inspect_and_normalize(bytes)` → Photo Attributes + 정규화 JPEG + 메타데이터 촬영 일시. 2. EBR-MEAL-001 판정. 3. `MealPhotoStoragePort.store(jpeg)` → 저장 Key (임시 이름 → Rename). 4. `QuotaPort.status` → 한도 도달 여부. 5. EBR-MEAL-005 기본 식사 일시. 6. Meal Photo(`TEMPORARY`) + Draft(`RECOGNIZING` 또는 `LIMIT_REACHED`) 생성 → 저장. |
| EBR Used | EBR-MEAL-001, 005, 006 |
| Ports Required | `ImageProcessorPort`, `MealPhotoStoragePort`, `MealPhotoRepository`, `MealRecordingDraftRepository`, `QuotaPort` |
| Transaction Boundary | 1·3단계는 UoW 밖 (파일). 4 ~ 6단계 UoW 1개 (Tx-1). Tx-1 실패 시 파일은 고아 파일 점검이 정리 (data-architecture.md 4.2절). |
| Events | RecognitionLimitReached (quota가 발행, 한도 도달 시작) |
| Failure / Exception | `UNSUPPORTED_PHOTO_FORMAT`, `PHOTO_TOO_LARGE`, `INVALID_PHOTO_FILE`, `TIME_ZONE_REQUIRED`, `SERVICE_TEMPORARILY_UNAVAILABLE`(저장소 장애) |
| Dependencies | CF-04, CF-06, CF-07 |
| Related Requirements | FR-MEAL-001 ~ 004, 013, FR-MEAL-012 AC(한도 시작) |
| Related Use Cases | UC-MEAL-001 (Main 1 ~ 5, A1, A5) |
| Related Scenarios | SCN-COM-MEAL-001, SCN-MOBILE-MEAL-001, 002, SCN-ERR-MEAL-005, SCN-ERR-NETWORK-003 |
| Priority | Must |
| Acceptance Criteria | ① 정상 JPEG → Draft `RECOGNIZING`, Meal Photo `TEMPORARY`, 저장 파일에 EXIF 없음. ② 손상 파일 → `INVALID_PHOTO_FILE`, 파일·Draft 없음. ③ 사용 30/30 → Draft `LIMIT_REACHED`. ④ 앨범 사진 EXIF 촬영 일시 → 기본 식사 일시. |

### ABR-MEAL-002 Meal Photo 교체 (ReplaceMealPhoto)

| 항목 | 내용 |
|---|---|
| Layer | ABR |
| Application / Module | backend / meal |
| Description | 다시 촬영 : Draft의 Meal Photo를 새 사진으로 바꾸고 이전 사진을 정리 대상으로 둔다 (BR-MEAL-004). Recognition Limit에 포함하지 않는다. |
| Actor / Permission | User / Draft Update Own |
| Input | `RequesterContext`, Draft ID, 사진 Byte, 출처, 촬영 시각 |
| Output | Draft |
| Flow | ABR-MEAL-001 1 ~ 3단계 → Draft 조회(본인, 행 잠금) → EBR-MEAL-006 ③ 교체 가능 상태 확인 → 새 Meal Photo `TEMPORARY`, 이전 `DISCARD_PENDING` + 정리 Job → 저장 |
| EBR Used | EBR-MEAL-001, 005, 006 |
| Ports Required | `ImageProcessorPort`, `MealPhotoStoragePort`, `MealPhotoRepository`, `MealRecordingDraftRepository` |
| Transaction Boundary | Draft·Meal Photo 변경 UoW 1개 |
| Events | 없음 |
| Failure / Exception | `RESOURCE_NOT_FOUND`(없음·다른 Account), `MULTIPLE_PHOTOS_NOT_ALLOWED`(교체 불가 상태), `DRAFT_DISCARDED`, 사진 검증 오류 |
| Dependencies | CF-04, CF-06, CF-11 |
| Related Requirements | FR-MEAL-001, FR-MEAL-007 |
| Related Use Cases | UC-MEAL-001 A7, E2 |
| Related Scenarios | SCN-ERR-MEAL-001 |
| Priority | Must |
| Acceptance Criteria | ① `RECOGNITION_FAILED`에서 교체 → 새 사진 연결, 이전 사진 `DISCARD_PENDING`, 사용 수 변화 없음. ② `RESULT_READY`에서 교체 → `MULTIPLE_PHOTOS_NOT_ALLOWED`. |

### ABR-MEAL-003 Food Recognition (RecognizeFood)

| 항목 | 내용 |
|---|---|
| Layer | ABR |
| Application / Module | backend / meal |
| Description | Draft의 Meal Photo로 AI Food Recognition을 요청하고 Recognition Result를 Draft에 반영한다. |
| Actor / Permission | User / Food Recognition Request (한도 안) |
| Input | `RequesterContext`, Draft ID, Idempotency Key, User Time Zone |
| Output | Draft(상태, Recognition Result, 합계, 남은 횟수) |
| Flow | 1. Draft 조회(본인), 상태 `RECOGNIZING`·`AI_UNAVAILABLE`(재시도)·`RECOGNITION_FAILED`(교체 후)이고 Meal Photo 있음 확인. 2. `QuotaPort.reserve(PHOTO_RECOGNITION)` — 거부 시 Draft `LIMIT_REACHED` 저장 후 거부 응답(Direct Entry 가능). 이전 결과 있음 → 현재 Draft 반환. 3. `MealPhotoStoragePort.read` → `FoodRecognitionPort.recognize_photo(jpeg)` (재시도·시간 한도는 Gateway, NFR-REL-005, 008). 4. EBR-MEAL-004 판정 → Draft `RESULT_READY` / `RECOGNITION_FAILED` / `AI_UNAVAILABLE`. 5. `QuotaPort.settle(outcome)`. 6. `ExternalCallRecorder` 기록. |
| EBR Used | EBR-MEAL-002, 003, 004, 006 |
| Ports Required | `MealRecordingDraftRepository`, `MealPhotoStoragePort`, `FoodRecognitionPort`, `QuotaPort` |
| Transaction Boundary | 2단계 Tx-A(quota), 3단계 Transaction 밖, 4·5단계 UoW 1개(Tx-B) |
| Events | FoodRecognized / FoodRecognitionFailed / FoodRecognitionUnavailable |
| Failure / Exception | `RESOURCE_NOT_FOUND`, `DRAFT_DISCARDED`, `RECOGNITION_RESULT_REQUIRED`(사진 없는 Draft), `RECOGNITION_LIMIT_EXCEEDED`, `AI_DAILY_CAP_REACHED`, `FOOD_NOT_RECOGNIZED`, `AI_SERVICE_UNAVAILABLE`, `TIME_ZONE_REQUIRED` |
| Dependencies | CF-04, CF-06, CF-08 |
| Related Requirements | FR-MEAL-005 ~ 008, 012 |
| Related Use Cases | UC-MEAL-001 (Main 6 ~ 9, E2, E3, E5) |
| Related Scenarios | SCN-COM-MEAL-001, SCN-BACKEND-MEAL-001, SCN-ERR-MEAL-001 ~ 003 |
| Priority | Must |
| Acceptance Criteria | ① 정상 → `RESULT_READY`, 합계 = Food Item 합, 사용 +1. ② AI 시간 초과 → `AI_SERVICE_UNAVAILABLE`, 사용 변화 없음. ③ 음식 없음 → `FOOD_NOT_RECOGNIZED`, 사용 +1. ④ 같은 Key 재요청 → AI 호출 1회. ⑤ p95 ≤ 15초 (WA-33). |

### ABR-MEAL-004 Manual Entry 추정 (EstimateByManualEntry)

| 항목 | 내용 |
|---|---|
| Layer | ABR |
| Application / Module | backend / meal |
| Description | 음식 이름·양 텍스트로 AI 추정을 요청해 Recognition Result를 만든다. 사진 흐름(인식 실패 후)이면 Meal Photo를 유지한다. |
| Actor / Permission | User / Manual Entry Request (한도 안) |
| Input | `RequesterContext`, Draft ID, 텍스트(1 ~ 200자), Idempotency Key, User Time Zone |
| Output | Draft |
| Flow | ABR-MEAL-003과 같은 순서. 1단계 허용 상태 : `RECOGNIZING`(사진 없음 또는 인식 요청 전), `RECOGNITION_FAILED`, `AI_UNAVAILABLE`. 3단계 `FoodRecognitionPort.estimate_text(text)`. Entry Method `MANUAL_ENTRY`. |
| EBR Used | EBR-MEAL-002, 003, 004, 006 |
| Ports Required | `MealRecordingDraftRepository`, `FoodRecognitionPort`, `QuotaPort` |
| Transaction Boundary | ABR-MEAL-003과 같음 |
| Events | FoodRecognized / FoodRecognitionFailed / FoodRecognitionUnavailable |
| Failure / Exception | ABR-MEAL-003과 같음 + `VALIDATION_FAILED`(텍스트 길이) |
| Dependencies | CF-04, CF-06, CF-08 |
| Related Requirements | FR-MEAL-007, 008, 011, 012 |
| Related Use Cases | UC-MEAL-001 A4, A5 |
| Related Scenarios | SCN-COM-MEAL-003 |
| Priority | Must |
| Acceptance Criteria | ① 인식 실패 Draft에서 Manual Entry 성공 → `RESULT_READY`, Meal Photo 유지. ② 사진 없는 Draft → Meal Photo 없음. ③ 201자 → 거부, 사용 변화 없음. |

### ABR-MEAL-005 Draft Food Item 수정 (EditDraftFoodItem)

| 항목 | 내용 |
|---|---|
| Layer | ABR |
| Application / Module | backend / meal |
| Description | 저장 전 Recognition Result의 Food Item 이름·양을 수정하고 재계산한다. 이름 변경은 AI 재추정(한도 포함), 양만 변경은 비례 계산(AI 미호출) (EBR-MEAL-003). |
| Actor / Permission | User / Draft Update Own |
| Input | `RequesterContext`, Draft ID, Food Item ID, 이름(선택), 양(선택), Idempotency Key(AI 필요 시), User Time Zone |
| Output | Draft |
| Flow | 1. Draft 조회 `RESULT_READY`. 2. EBR-MEAL-003 재계산 방식. 3-a. `PROPORTIONAL` → 값 갱신 → 저장. 3-b. `AI_REESTIMATE` → ABR-MEAL-003 ② ~ ⑤ 순서로 `FoodRecognitionPort.estimate_text("이름 양")` → 성공 시 해당 Food Item만 교체, 실패·한도 시 이전 값 유지. |
| EBR Used | EBR-MEAL-002, 003, 004, 006 |
| Ports Required | `MealRecordingDraftRepository`, `FoodRecognitionPort`, `QuotaPort` |
| Transaction Boundary | 비례 : UoW 1개. AI : ABR-MEAL-003과 같음 |
| Events | FoodRecognized (AI 재추정 시) |
| Failure / Exception | `RESOURCE_NOT_FOUND`, `MEAL_RECORD_ALREADY_SAVED`, `DRAFT_DISCARDED`, `INVALID_FOOD_NAME`, `INVALID_FOOD_QUANTITY`, `RECALCULATION_FAILED`(원인 : `AI_SERVICE_UNAVAILABLE` / `RECOGNITION_LIMIT_EXCEEDED` / `AI_DAILY_CAP_REACHED` / `FOOD_NOT_RECOGNIZED`) |
| Dependencies | CF-04, CF-06, CF-08 |
| Related Requirements | FR-MEAL-009, 012, 014 |
| Related Use Cases | UC-MEAL-001 A2 |
| Related Scenarios | SCN-COM-MEAL-002, SCN-ERR-MEAL-004, SCN-ERR-MEAL-010 |
| Priority | Must |
| Acceptance Criteria | ① 양 200 → 400 g → Calorie 2배, 사용 변화 없음. ② 이름 변경 + AI 오류 → `RECALCULATION_FAILED`, 이전 값 유지, 사용 변화 없음. ③ 이름 변경 성공 → 사용 +1. |

### ABR-MEAL-006 Draft Food Item 추가 (AddDraftFoodItem)

| 항목 | 내용 |
|---|---|
| Layer | ABR |
| Application / Module | backend / meal |
| Description | 인식되지 않은 Food Item을 텍스트로 추가한다 (AI 추정, 한도 포함, AS-02). |
| Actor / Permission | User / Draft Update Own |
| Input | `RequesterContext`, Draft ID, 텍스트(1 ~ 200자), Idempotency Key, User Time Zone |
| Output | Draft |
| Flow | ABR-MEAL-005 3-b와 같고, 결과 Food Item(들)을 추가 (최대 20개 확인) |
| EBR Used | EBR-MEAL-002, 003, 004, 006 |
| Ports Required | `MealRecordingDraftRepository`, `FoodRecognitionPort`, `QuotaPort` |
| Transaction Boundary | ABR-MEAL-003과 같음 |
| Events | FoodRecognized |
| Failure / Exception | ABR-MEAL-005와 같음 + `VALIDATION_FAILED`(20개 초과) |
| Dependencies | CF-04, CF-06, CF-08 |
| Related Requirements | FR-MEAL-010, 012 |
| Related Use Cases | UC-MEAL-001 A3 |
| Related Scenarios | SCN-COM-MEAL-002 |
| Priority | Should |
| Acceptance Criteria | ① 추가 후 합계 갱신. ② AI 실패 → Food Item 수 변화 없음. |

### ABR-MEAL-007 Draft Food Item 제외 (RemoveDraftFoodItem)

| 항목 | 내용 |
|---|---|
| Layer | ABR |
| Application / Module | backend / meal |
| Description | 잘못 인식된 Food Item을 제외하고 합계를 다시 계산한다. 마지막 1개는 제외할 수 없다. |
| Actor / Permission | User / Draft Update Own |
| Input | `RequesterContext`, Draft ID, Food Item ID |
| Output | Draft |
| Flow | Draft 조회 `RESULT_READY` → EBR-MEAL-006 ④ → 저장 |
| EBR Used | EBR-MEAL-003, 006 |
| Ports Required | `MealRecordingDraftRepository` |
| Transaction Boundary | UoW 1개 |
| Events | 없음 |
| Failure / Exception | `RESOURCE_NOT_FOUND`, `FOOD_ITEM_REQUIRED`, `MEAL_RECORD_ALREADY_SAVED`, `DRAFT_DISCARDED` |
| Dependencies | CF-04, CF-06 |
| Related Requirements | FR-MEAL-010 |
| Related Use Cases | UC-MEAL-001 A3 |
| Related Scenarios | SCN-COM-MEAL-002 |
| Priority | Should |
| Acceptance Criteria | ① 3개 중 1개 제외 → 합계 = 2개 합. ② 1개 남은 상태 제외 → `FOOD_ITEM_REQUIRED`. |

### ABR-MEAL-008 Meal Record 저장 (SaveMealRecord)

| 항목 | 내용 |
|---|---|
| Layer | ABR |
| Application / Module | backend / meal |
| Description | `RESULT_READY` Draft를 Meal Record로 저장한다. Meal Record 생성 + Meal Photo `ATTACHED` + Draft `SAVED`를 한 Transaction으로 (ADR-008). 같은 Draft 재요청은 기존 Meal Record를 돌려준다. |
| Actor / Permission | User / Meal Record Create Own |
| Input | `RequesterContext`, Draft ID, 식사 일시(선택, 없으면 Draft 기본값), User Time Zone |
| Output | Meal Record (생성 여부 포함) |
| Flow | 1. Draft 조회(본인, 행 잠금). 2. `SAVED`면 `savedMealRecordId`의 Meal Record 반환 (BR-MEAL-017). 3. EBR-MEAL-006 ⑤, EBR-MEAL-005 판정. 4. Meal Record 생성(version 1, sourceDraftId). 5. Meal Photo 있으면 `MealPhotoRepository.attach_if_temporary(photo_id, record_id)` — 0행이면 `MEAL_PHOTO_UNAVAILABLE` Rollback. 6. Draft `SAVED`. 7. MealRecordSaved. |
| EBR Used | EBR-MEAL-001, 005, 006, 007 |
| Ports Required | `MealRecordingDraftRepository`, `MealRecordRepository`, `MealPhotoRepository` |
| Transaction Boundary | 1 ~ 7단계 UoW 1개 (예외 목록, data-architecture.md 4.1절). sourceDraftId 유일 제약 충돌 → Rollback 후 기존 Meal Record 반환. |
| Events | MealRecordSaved |
| Failure / Exception | `RESOURCE_NOT_FOUND`, `RECOGNITION_RESULT_REQUIRED`, `FOOD_ITEM_REQUIRED`, `INVALID_MEAL_DATETIME`, `TIME_ZONE_REQUIRED`, `MEAL_PHOTO_UNAVAILABLE`, `DRAFT_DISCARDED`, `SERVICE_TEMPORARILY_UNAVAILABLE` |
| Dependencies | CF-04, CF-06, CF-11 |
| Related Requirements | FR-MEAL-013 ~ 015, FR-INTAKE-006 |
| Related Use Cases | UC-MEAL-001 (Main 10 ~ 12, E7) |
| Related Scenarios | SCN-COM-MEAL-001, SCN-ERR-MEAL-006, SCN-ERR-MEAL-007, SCN-ERR-NETWORK-002 |
| Priority | Must |
| Acceptance Criteria | ① 저장 → Meal Record 1건, 사진 `ATTACHED`, Draft `SAVED`. ② 연속 2회 → 같은 Meal Record ID, 1건. ③ 저장 실패 → 아무것도 남지 않음 (NFR-REL-004). ④ 재시도는 AI를 부르지 않는다. |

### ABR-MEAL-009 Direct Entry 저장 (SaveDirectEntry)

| 항목 | 내용 |
|---|---|
| Layer | ABR |
| Application / Module | backend / meal |
| Description | 한도 도달·AI 장애 Draft에서 User가 직접 입력한 Food Item으로 Meal Record를 저장한다. AI·사용 수 미사용 (BR-MEAL-026). |
| Actor / Permission | User / Direct Entry Create Own |
| Input | `RequesterContext`, Draft ID, Food Item 목록(이름 1 ~ 50자, Calorie 필수, Macro 선택, 양 선택), 식사 일시(선택), User Time Zone |
| Output | Meal Record |
| Flow | ABR-MEAL-008과 같고 3단계 판정은 EBR-MEAL-006 ⑥ (Draft `AI_UNAVAILABLE`·`LIMIT_REACHED`), Food Item 값 출처 `USER_ENTERED`, Entry Method `DIRECT_ENTRY` |
| EBR Used | EBR-MEAL-002, 003, 005, 006, 007 |
| Ports Required | `MealRecordingDraftRepository`, `MealRecordRepository`, `MealPhotoRepository` |
| Transaction Boundary | ABR-MEAL-008과 같음 |
| Events | MealRecordSaved |
| Failure / Exception | `DIRECT_ENTRY_NOT_AVAILABLE`, `INVALID_FOOD_NAME`, `INVALID_CALORIE`, `INVALID_MACRO`, `INVALID_FOOD_QUANTITY`, `FOOD_ITEM_REQUIRED`, ABR-MEAL-008 오류 |
| Dependencies | CF-04, CF-06 |
| Related Requirements | FR-MEAL-020, FR-MEAL-014 |
| Related Use Cases | UC-MEAL-001 A9 |
| Related Scenarios | SCN-COM-MEAL-007 |
| Priority | Must |
| Acceptance Criteria | ① `LIMIT_REACHED` Draft + 유효 입력 → Meal Record, 사용 수 변화 없음, 값 출처 `USER_ENTERED`. ② `RESULT_READY` Draft → `DIRECT_ENTRY_NOT_AVAILABLE`. ③ Macro 비움 → "입력 없음", 합계 미입력 표시. |

### ABR-MEAL-010 식사 기록 취소 (DiscardMealRecordingDraft)

| 항목 | 내용 |
|---|---|
| Layer | ABR |
| Application / Module | backend / meal |
| Description | 저장 전 취소·이탈 시 Draft를 `DISCARDED`로 두고 임시 Meal Photo를 정리 대상으로 둔다. 이미 `DISCARDED`·없음이면 성공 (멱등). App 종료로 요청을 못 보내면 6시간 만료 정리가 처리한다 (ABR-MEAL-016). |
| Actor / Permission | User / Draft Delete Own |
| Input | `RequesterContext`, Draft ID |
| Output | 완료 |
| Flow | Draft 조회 → `SAVED`면 변화 없음(성공) → `DISCARDED` + Meal Photo `DISCARD_PENDING` + 정리 Job |
| EBR Used | EBR-MEAL-001, 006 |
| Ports Required | `MealRecordingDraftRepository`, `MealPhotoRepository` |
| Transaction Boundary | UoW 1개 |
| Events | MealRecordingDraftDiscarded |
| Failure / Exception | 없음 (없음·다른 Account도 성공과 같은 응답) |
| Dependencies | CF-04, CF-06, CF-11 |
| Related Requirements | FR-MEAL-016 |
| Related Use Cases | UC-MEAL-001 A6 |
| Related Scenarios | SCN-ERR-MEAL-012, SCN-MOBILE-MEAL-003 |
| Priority | Must |
| Acceptance Criteria | ① 취소 후 Meal Record 없음, 사진 `DISCARD_PENDING`. ② 사용 수는 되돌리지 않는다. |

### ABR-MEAL-011 Draft 조회 (GetMealRecordingDraft)

| 항목 | 내용 |
|---|---|
| Layer | ABR |
| Application / Module | backend / meal |
| Description | 응답 시간 초과로 결과를 모를 때 App이 Draft 상태·결과를 다시 확인한다 (SCN-ERR-NETWORK-002). |
| Actor / Permission | User / Draft Read Own |
| Input | `RequesterContext`, Draft ID, User Time Zone |
| Output | Draft(상태, Food Item, 합계, `savedMealRecordId`, 남은 횟수) |
| Flow | Draft 조회 → `QuotaPort.status` |
| EBR Used | EBR-MEAL-006 |
| Ports Required | `MealRecordingDraftRepository`, `QuotaPort` |
| Transaction Boundary | 읽기 전용 |
| Events | 없음 |
| Failure / Exception | `RESOURCE_NOT_FOUND`, `DRAFT_DISCARDED` |
| Dependencies | CF-04 |
| Related Requirements | FR-COM-001, FR-MEAL-015 |
| Related Use Cases | UC-MEAL-001 E4, E7 |
| Related Scenarios | SCN-ERR-NETWORK-002 |
| Priority | Must |
| Acceptance Criteria | ① 저장 응답 유실 후 조회 → `SAVED` + Meal Record ID. |

### ABR-MEAL-012 Meal Record 상세 조회 (GetMealRecord)

| 항목 | 내용 |
|---|---|
| Layer | ABR |
| Application / Module | backend / meal |
| Description | 본인 Meal Record의 Food Item·값·합계·식사 일시·Meal Photo 참조·version을 조회한다. |
| Actor / Permission | User / Meal Record Read Own |
| Input | `RequesterContext`, Meal Record ID |
| Output | Meal Record 상세 |
| Flow | `MealRecordRepository.find_by_id_and_account(record_id, account_id)` |
| EBR Used | EBR-MEAL-007 |
| Ports Required | `MealRecordRepository` |
| Transaction Boundary | 읽기 전용 |
| Events | 없음 |
| Failure / Exception | `MEAL_RECORD_NOT_FOUND` (없음·삭제·다른 Account 구분 없음) |
| Dependencies | CF-04 |
| Related Requirements | FR-MEAL-017, FR-MEAL-006 |
| Related Use Cases | UC-MEAL-002 |
| Related Scenarios | SCN-COM-MEAL-004, SCN-ERR-MEAL-008, SCN-ERR-AUTHZ-001 |
| Priority | Must |
| Acceptance Criteria | ① 다른 Account ID → `MEAL_RECORD_NOT_FOUND`. ② 값 출처가 Food Item별로 포함된다. |

### ABR-MEAL-013 Meal Photo 제공 (GetMealPhotoContent)

| 항목 | 내용 |
|---|---|
| Layer | ABR |
| Application / Module | backend / meal |
| Description | 소유 확인 후 Meal Photo JPEG를 제공한다 (서명 URL 없음, SEC-AUTHZ-004). Draft의 `TEMPORARY` 사진과 Meal Record의 `ATTACHED` 사진 모두 본인 것만. |
| Actor / Permission | User / Meal Photo Read Own |
| Input | `RequesterContext`, Meal Photo ID |
| Output | JPEG Stream |
| Flow | 1. `MealPhotoRepository.find_by_id_and_account`. 2. `DISCARD_PENDING`·없음 → 없음. 3. `MealPhotoStoragePort.open(storage_key)` |
| EBR Used | EBR-MEAL-001 |
| Ports Required | `MealPhotoRepository`, `MealPhotoStoragePort` |
| Transaction Boundary | 읽기 전용 |
| Events | 없음 |
| Failure / Exception | `RESOURCE_NOT_FOUND`, 파일 없음 → `RESOURCE_NOT_FOUND` + ERROR Log (SCN-ERR-MEAL-011 부분 실패 : App은 사진 없이 나머지 표시) |
| Dependencies | CF-04, CF-02 |
| Related Requirements | FR-MEAL-017 |
| Related Use Cases | UC-MEAL-002, UC-INTAKE-001 |
| Related Scenarios | SCN-ERR-MEAL-011 |
| Priority | Must |
| Acceptance Criteria | ① 다른 Account 사진 → `RESOURCE_NOT_FOUND`. ② 응답 Byte에 EXIF 없음. |

### ABR-MEAL-014 Meal Record 수정 (CorrectMealRecord)

| 항목 | 내용 |
|---|---|
| Layer | ABR |
| Application / Module | backend / meal |
| Description | 저장된 Meal Record의 Food Item(이름·양·추가·제외)과 식사 일시를 한 요청으로 확정한다. 이 Use Case는 AI를 부르지 않는다. AI 재추정이 필요한 변경은 ABR-MEAL-019가 저장 시점에 한 번 만든 Correction Preview(확인 화면에 표시된 값)를 그대로 반영한다 (WA-63). 양만 바꾼 Food Item은 비례 계산한다 (WA-61). 실패하면 아무것도 바꾸지 않는다. |
| Actor / Permission | User / Meal Record Update Own |
| Input | `RequesterContext`, Meal Record ID, 기준 version, 변경 목록(UPDATE : Food Item ID + 이름/양, ADD : 텍스트, REMOVE : Food Item ID), 식사 일시(선택), Correction Preview ID(AI 변경이 있을 때 필수), User Time Zone |
| Output | 수정된 Meal Record(version + 1) |
| Flow | 1. Meal Record 조회(본인), version 확인 (빠른 실패). 2. EBR-MEAL-003으로 변경별 방식 판정. 3. AI 필요 항목 있으면 `MealRecordCorrectionPreviewRepository.consume(preview_id, account_id, record_id, base_version, changes_fingerprint)` → 없음·불일치 → `CORRECTION_PREVIEW_REQUIRED` (EBR-MEAL-009). 4. EBR-MEAL-007 변경 적용(Preview 값 + 비례 계산, 합계·Meal Date 재계산). 5. `MealRecordRepository.update_if_version(record, expected_version)` — 0행 → `MEAL_RECORD_CONFLICT`(Preview 사용 취소 = Rollback). 6. MealRecordCorrected. |
| EBR Used | EBR-MEAL-002, 003, 005, 007, 009 |
| Ports Required | `MealRecordRepository`, `MealRecordCorrectionPreviewRepository` |
| Transaction Boundary | 1 ~ 6단계 UoW 1개 (외부 호출 없음) |
| Events | MealRecordCorrected |
| Failure / Exception | `MEAL_RECORD_NOT_FOUND`, `MEAL_RECORD_CONFLICT`, `FOOD_ITEM_REQUIRED`, `INVALID_FOOD_NAME`, `INVALID_FOOD_QUANTITY`, `INVALID_MEAL_DATETIME`, `TIME_ZONE_REQUIRED`, `CORRECTION_PREVIEW_REQUIRED` |
| Dependencies | CF-04, CF-06 |
| Related Requirements | FR-MEAL-009, 010, 012 ~ 014, 018, FR-INTAKE-006 |
| Related Use Cases | UC-MEAL-003 |
| Related Scenarios | SCN-COM-MEAL-005, SCN-ERR-MEAL-009, SCN-ERR-MEAL-010 |
| Priority | Must |
| Acceptance Criteria | ① 식사 일시만 변경 → 사용 수 변화 없음, version + 1, Meal Date 재계산. ② 양만 변경 → 비례 계산, AI 0회 (WA-61). ③ 이름 변경 + Preview ID → AI 0회, Preview 값 반영. ④ 이름 변경인데 Preview ID 없음 → `CORRECTION_PREVIEW_REQUIRED`. ⑤ version 불일치 → `MEAL_RECORD_CONFLICT`, 변화 없음, Preview 미사용. ⑥ Meal Photo 필드는 받지 않는다. |

### ABR-MEAL-015 Meal Record 삭제 (DeleteMealRecord)

| 항목 | 내용 |
|---|---|
| Layer | ABR |
| Application / Module | backend / meal |
| Description | 본인 Meal Record를 삭제하고 Meal Photo 파일 삭제 Job을 등록한다. 이미 없으면 성공 (BR-MEAL-022). |
| Actor / Permission | User / Meal Record Delete Own |
| Input | `RequesterContext`, Meal Record ID, 기준 version |
| Output | 완료 |
| Flow | 1. 조회 — 없음 → 성공. 2. version 불일치 → `MEAL_RECORD_CONFLICT` (SCN-ERR-MEAL-009). 3. 삭제 + Meal Photo `DISCARD_PENDING` + 파일 삭제 Job (같은 Transaction). 4. MealRecordDeleted. |
| EBR Used | EBR-MEAL-007, 001 |
| Ports Required | `MealRecordRepository`, `MealPhotoRepository` |
| Transaction Boundary | UoW 1개 (예외 목록, data-architecture.md 4.1절). 파일 삭제는 Commit 후 worker |
| Events | MealRecordDeleted |
| Failure / Exception | `MEAL_RECORD_CONFLICT` |
| Dependencies | CF-04, CF-06, CF-11 |
| Related Requirements | FR-MEAL-019, FR-INTAKE-006 |
| Related Use Cases | UC-MEAL-004 |
| Related Scenarios | SCN-COM-MEAL-006, SCN-ERR-MEAL-008, SCN-ERR-MEAL-013 |
| Priority | Must |
| Acceptance Criteria | ① 삭제 후 조회 → `MEAL_RECORD_NOT_FOUND`. ② 두 번 삭제 → 두 번 모두 성공. ③ 다른 Account Record 삭제 → 성공 응답이지만 대상 Record 그대로 (존재 비노출). |

### ABR-MEAL-016 Meal 정리 (CleanupMealPhotosAndDrafts)

| 항목 | 내용 |
|---|---|
| Layer | ABR |
| Application / Module | backend / meal |
| Description | 주기 작업(15분)과 Job : 만료 Draft(6시간) `DISCARDED`, 6시간 지난 `TEMPORARY` 사진과 `DISCARD_PENDING` 사진 파일 삭제, 실패 시 재시도·상한 후 Cleanup Task. 만료 Correction Preview(10분) 삭제 (EBR-MEAL-009 ⑥). |
| Actor / Permission | Server 내부 |
| Input | 현재 시각, 건수 상한 / Meal Photo ID(Job) |
| Output | 처리 건수 |
| Flow | 1. `MealRecordingDraftRepository.find_expired_unsaved(cutoff, limit)` → `DISCARDED`. 2. `MealPhotoRepository.claim_for_cleanup(cutoff, limit)` (`TEMPORARY` 기준 시간 경과 + `DISCARD_PENDING`, 저장 Transaction과 경쟁 시 하나만). 3. `MealPhotoStoragePort.delete(key)` → 성공 시 행 제거, 실패 시 Job 재시도, 상한 → `MealCleanupTaskRepository.add` + CleanupTaskExhausted + Audit. |
| EBR Used | EBR-MEAL-001, 006, 008 |
| Ports Required | `MealRecordingDraftRepository`, `MealPhotoRepository`, `MealPhotoStoragePort`, `MealCleanupTaskRepository` |
| Transaction Boundary | 묶음별 UoW, 파일 삭제는 UoW 밖 |
| Events | MealRecordingDraftDiscarded, CleanupTaskExhausted |
| Failure / Exception | 다음 주기·Job 재시도 |
| Dependencies | CF-06, CF-09, CF-11 |
| Related Requirements | FR-MEAL-016, FR-MEAL-019 |
| Related Use Cases | UC-MEAL-001 A6, UC-MEAL-004 |
| Related Scenarios | SCN-ERR-MEAL-012, SCN-ERR-MEAL-013 |
| Priority | Must |
| Acceptance Criteria | ① 6시간 15분 안에 미저장 사진 파일 삭제. ② 저장과 정리가 겹치면 둘 중 하나만 성공. ③ 10회 실패 → Cleanup Task `NEEDS_OPERATOR`. |

### ABR-MEAL-017 고아 파일 점검 (CheckOrphanPhotoFiles)

| 항목 | 내용 |
|---|---|
| Layer | ABR |
| Application / Module | backend / meal |
| Description | 하루 1회 저장소의 파일 Key 목록과 Meal Photo 기록을 비교해 기록 없는 파일(업로드 중단, Tx-1 실패)과 남은 임시 파일을 지운다 (NFR-REL-007). |
| Actor / Permission | Server 내부 |
| Input | 현재 시각 (생성 후 24시간 지난 파일만 대상) |
| Output | 삭제 건수, 기록은 있는데 파일 없는 건수(Health 상세 보고) |
| Flow | `MealPhotoStoragePort.list_keys(older_than)` → `MealPhotoRepository.exists_by_storage_keys(keys)` → 없는 Key 삭제 |
| EBR Used | EBR-MEAL-001 |
| Ports Required | `MealPhotoStoragePort`, `MealPhotoRepository` |
| Transaction Boundary | 읽기 + 파일 삭제 (UoW 없음) |
| Events | 없음 |
| Failure / Exception | WARNING Log, 다음 날 재시도 |
| Dependencies | CF-02, CF-08, CF-11 |
| Related Requirements | FR-MEAL-004, FR-MEAL-016 |
| Related Use Cases | UC-MEAL-001 E4 |
| Related Scenarios | SCN-ERR-NETWORK-003 |
| Priority | Should |
| Acceptance Criteria | ① 기록 없는 25시간 된 파일 삭제. ② 기록 있는 파일은 유지. |

### ABR-MEAL-018 meal 데이터 삭제 (PurgeMealData)

| 항목 | 내용 |
|---|---|
| Layer | ABR |
| Application / Module | backend / meal |
| Description | AccountDeletionRequested Job. 그 Account의 Meal Record·Food Item·Draft·Meal Photo 기록을 삭제하고 사진 파일 삭제를 정리 Job·Cleanup Task로 넘긴 뒤 AccountDataPurged(meal)를 발행한다. |
| Actor / Permission | Server 내부 |
| Input | Account ID |
| Output | 완료 |
| Flow | 1. Meal Photo 저장 Key 목록 확보. 2. Meal Record·Draft·Correction Preview 삭제, Meal Photo `DISCARD_PENDING`. 3. 파일 삭제(실패는 Cleanup Task). 4. 남은 것 없으면 Meal Photo 행 삭제 → AccountDataPurged. 파일 정리 미완료면 Cleanup Task 완료 후 발행 (WA-30). |
| EBR Used | EBR-MEAL-001, 007, 008 |
| Ports Required | `MealRecordRepository`, `MealRecordingDraftRepository`, `MealRecordCorrectionPreviewRepository`, `MealPhotoRepository`, `MealPhotoStoragePort`, `MealCleanupTaskRepository` |
| Transaction Boundary | 묶음별 UoW, 멱등 |
| Events | AccountDataPurged |
| Failure / Exception | Job 재시도 |
| Dependencies | CF-06, CF-11 |
| Related Requirements | FR-USER-004, FR-USER-006 |
| Related Use Cases | UC-USER-002 |
| Related Scenarios | SCN-BACKEND-USER-001, SCN-ERR-USER-002 |
| Priority | Must |
| Acceptance Criteria | ① 완료 후 해당 Account의 Meal 데이터·파일 없음. ② 파일 삭제 실패 → AccountDataPurged 미발행, Cleanup Task 존재. |

### ABR-MEAL-019 Meal Record 수정 재추정 (PrepareMealRecordCorrection, WA-63)

| 항목 | 내용 |
|---|---|
| Layer | ABR |
| Application / Module | backend / meal |
| Description | 저장된 Meal Record 수정에서 User가 저장을 누를 때, AI 재추정이 필요한 변경을 모아 AI를 한 번 호출하고 그 결과를 확인 화면용 Correction Preview로 돌려준다. Meal Record는 바꾸지 않는다 (WA-63). |
| Actor / Permission | User / Meal Record Update Own |
| Input | `RequesterContext`, Meal Record ID, 기준 version, 변경 목록, Idempotency Key, User Time Zone |
| Output | Correction Preview(ID, 만료 시각, 반영 후 Food Item 목록·합계, 추정 표시), 남은 Recognition 횟수 |
| Flow | 1. Meal Record 조회(본인), version 확인. 2. EBR-MEAL-003으로 AI 필요 항목 추출 — 없으면 `VALIDATION_FAILED`(Preview 불필요, App은 ABR-MEAL-014로 바로 확정). 3. `QuotaPort.reserve(REESTIMATE)` (같은 Key 재요청 → 이전 Preview 반환). 4. `FoodRecognitionPort.estimate_text_batch(items)` (Transaction 밖). 5. EBR-MEAL-004 판정 → 실패 시 settle 후 `RECALCULATION_FAILED`(원인). 6. 비례 계산 항목과 함께 반영 후 값 계산 → Correction Preview 저장(EBR-MEAL-009) + `QuotaPort.settle`. |
| EBR Used | EBR-MEAL-002, 003, 004, 007, 009 |
| Ports Required | `MealRecordRepository`, `MealRecordCorrectionPreviewRepository`, `FoodRecognitionPort`, `QuotaPort` |
| Transaction Boundary | Tx-A 예약 → AI 호출(Transaction 밖) → Tx-B Preview 저장 + 확정 (ADR-009) |
| Events | RecognitionLimitReached(quota, 도달 시) |
| Failure / Exception | `MEAL_RECORD_NOT_FOUND`, `MEAL_RECORD_CONFLICT`, `INVALID_FOOD_NAME`, `INVALID_FOOD_QUANTITY`, `RECALCULATION_FAILED`(원인 : `AI_SERVICE_UNAVAILABLE` / `RECOGNITION_LIMIT_EXCEEDED` / `AI_DAILY_CAP_REACHED` / `FOOD_NOT_RECOGNIZED`), `TIME_ZONE_REQUIRED` |
| Dependencies | CF-04, CF-06, CF-08, CF-12 |
| Related Requirements | FR-MEAL-018, FR-MEAL-012, FR-MEAL-006 |
| Related Use Cases | UC-MEAL-003 (재계산 결과 확인) |
| Related Scenarios | SCN-COM-MEAL-005, SCN-ERR-MEAL-009, SCN-ERR-MEAL-010 |
| Priority | Must |
| Acceptance Criteria | ① 이름 2개·양 1개 변경 → AI 1회(이름 2개 묶음), 양은 비례, Meal Record version 그대로. ② 같은 Idempotency Key 재요청 → AI 0회, 같은 Preview. ③ 한도 도달 → `RECALCULATION_FAILED`(cause `RECOGNITION_LIMIT_EXCEEDED`). |

## 2. mobile Client Use Case

- 공통 항목 : Layer = ABR, Application / Module = mobile / meal, Actor = User, Transaction Boundary·Events 없음, Dependencies = CF-03, CF-04, CF-10. 사진·결과는 App 메모리에만 두고 기기에 저장하지 않는다 (WA-24, SEC-DEVICE-003).

| ID | Use Case | Flow 요약 | EBR Used | Ports Required | Failure / Exception 처리 | Related Requirements | Related Use Cases / Scenarios | Priority | Acceptance Criteria |
|---|---|---|---|---|---|---|---|---|---|
| ABR-MEAL-101 | Meal Photo 확보·변환 | 카메라 / 앨범 선택 → 권한 확인 → 사용 확정 → `ImageConverterPort.to_jpeg(long_edge=1600)` → 5MB 확인 | EBR-MEAL-101 | `PhotoSourcePort`, `ImageConverterPort`, `Clock` | 권한 거부 → 이유·설정 이동 안내 + Manual Entry 제공 (FR-MEAL-003), 변환 실패 → 다른 사진 안내 | FR-MEAL-001 ~ 004 | UC-MEAL-001 / SCN-MOBILE-MEAL-001, 002, SCN-ERR-AUTHZ-002, 003 | Must | ① 다시 촬영(요청 전)은 Server 요청이 없다. ② HEIC → JPEG 긴 변 1,600px. |
| ABR-MEAL-102 | 식사 기록 진행 | `start_draft` → `recognize`(Idempotency Key 생성) → 결과 표시(추정 표시) → Food Item 수정·추가·제외 → `save` → 홈 갱신 신호. 화면 이탈·취소 → `discard` (실패 무시). 응답 시간 초과 → `get_draft`로 결과 확인 | EBR-MEAL-101, EBR-SHARED-101 | `MealApiPort` | `FOOD_NOT_RECOGNIZED` → 다시 촬영 / Manual Entry, `AI_SERVICE_UNAVAILABLE` → 재시도 / Manual / Direct Entry, `RECOGNITION_LIMIT_EXCEEDED`·`AI_DAILY_CAP_REACHED` → Direct Entry 안내(다음 가능 시각), `RECALCULATION_FAILED` → 이전 값 유지 안내, 저장 실패 → 저장 재시도(인식 재요청 없음) | FR-MEAL-005 ~ 010, 012, 013, 015, 016 | UC-MEAL-001 / SCN-COM-MEAL-001, 002, SCN-MOBILE-MEAL-003, SCN-ERR-MEAL-001 ~ 003, 006, 007, 010, 012, SCN-ERR-NETWORK-002 | Must | ① 대기 중 진행 표시 (NFR-PERF-004). ② 저장 재시도는 같은 Draft ID. ③ App 종료 후 재실행 시 진행 복원 없음. |
| ABR-MEAL-103 | Manual Entry · Direct Entry 흐름 | Manual : 텍스트 입력 → `manual_entry` → 결과 확인 → 저장. Direct : 한도·장애 응답 후 Food Item별 이름·Calorie(필수)·Macro·양(선택) 입력 → `direct_entry` | EBR-MEAL-101 | `MealApiPort` | 입력 오류 필드 표시, `DIRECT_ENTRY_NOT_AVAILABLE` → 일반 흐름 안내 | FR-MEAL-011, 014, 020 | UC-MEAL-001 A4, A5, A9 / SCN-COM-MEAL-003, 007, SCN-ERR-MEAL-004 | Must | ① Direct Entry 결과는 "직접 입력" 표시. ② Direct Entry 버튼은 한도·장애 상태에서만 보인다. |
| ABR-MEAL-104 | Meal Record 상세 조회 | `get_meal_record` + `get_meal_photo` | EBR-SHARED-101 | `MealApiPort` | `MEAL_RECORD_NOT_FOUND` → 없음 안내 후 홈, 사진 실패 → 사진 영역만 오류 | FR-MEAL-017 | UC-MEAL-002 / SCN-COM-MEAL-004, SCN-ERR-MEAL-008, 011 | Must | ① 사진 실패에도 값은 표시. |
| ABR-MEAL-105 | Meal Record 수정 | 상세 version 보관 → 수정(양 변경은 기기 비례 미리보기, WA-61) → 저장 누름 → AI 필요 변경 있으면 `prepare_correction(version, changes)` → **확인 화면**(재추정 결과·합계·추정 표시) → 확정 `correct_meal_record(version, changes, preview_id)` / 취소 → 변경 없음 (WA-63). AI 필요 변경 없으면 확인 화면(기기 계산 값) → `correct_meal_record` → 홈 갱신 | EBR-MEAL-101 | `MealApiPort` | `MEAL_RECORD_CONFLICT` → 최신 값 다시 불러오기 안내, `RECALCULATION_FAILED` → 재시도·취소, `CORRECTION_PREVIEW_REQUIRED`(만료) → 다시 저장 누름 안내, 취소 → 확정 요청 없음 | FR-MEAL-009, 010, 013, 014, 018 | UC-MEAL-003 / SCN-COM-MEAL-005, SCN-ERR-MEAL-009, 010 | Must | ① 충돌 시 입력 값이 저장되지 않는다. |
| ABR-MEAL-106 | Meal Record 삭제 | 확인 Dialog → `delete_meal_record(version)` → 홈 갱신 | - | `MealApiPort` | `MEAL_RECORD_CONFLICT` → 다시 불러오기 안내 | FR-MEAL-019 | UC-MEAL-004 / SCN-COM-MEAL-006 | Must | ① 확인 전 요청 없음. |

## 3. Port 정의

| Port | Method (조회 조건 포함) | 정의 ABR |
|---|---|---|
| `MealRecordingDraftRepository` | `find_by_id_and_account(draft_id, account_id)`, `find_by_id_and_account_for_update(draft_id, account_id)`, `add(draft)`, `save(draft)`, `find_expired_unsaved(cutoff, limit)`, `delete_by_account(account_id)` | 001 ~ 011, 016, 018 |
| `MealRecordRepository` | `find_by_id_and_account(record_id, account_id)`, `find_by_source_draft(draft_id)`, `add(record)`, `update_if_version(record, expected_version) -> bool`, `delete_if_version(record_id, account_id, expected_version) -> bool`, `delete_by_account(account_id)` | 008, 009, 012, 014, 015, 018, 019 |
| `MealPhotoRepository` | `find_by_id_and_account(photo_id, account_id)`, `add(photo)`, `attach_if_temporary(photo_id, record_id) -> bool`, `mark_discard_pending(photo_id)`, `claim_for_cleanup(cutoff, limit)`, `remove(photo_id)`, `list_storage_keys_by_account(account_id)`, `exists_by_storage_keys(keys)` | 001, 002, 008 ~ 010, 013, 015 ~ 018 |
| `MealCleanupTaskRepository` | `add(task)`, `find_by_id(task_id)`, `save(task)`, `count_pending_by_account(account_id)` | 016, 018 |
| `MealPhotoStoragePort` | `store(jpeg) -> storage_key`, `open(storage_key) -> Stream`, `read(storage_key) -> bytes`, `delete(storage_key)`, `list_keys(older_than)` | 001 ~ 003, 013, 016 ~ 018 |
| `ImageProcessorPort` | `inspect_and_normalize(bytes) -> (PhotoAttributes, jpeg, taken_at \| None)` | 001, 002 |
| `FoodRecognitionPort` | `recognize_photo(jpeg) -> RecognitionOutcome`, `estimate_text(text) -> RecognitionOutcome`, `estimate_text_batch(items) -> RecognitionOutcome` | 003 ~ 006, 019 |
| `QuotaPort` | `status(account_id, time_zone)`, `reserve(account_id, time_zone, idempotency_key, kind)`, `settle(reservation_id, outcome)` | 001, 003 ~ 006, 011, 019 |
| `MealRecordCorrectionPreviewRepository` | `add(preview)`, `find_by_idempotency_key(account_id, key)`, `consume(preview_id, account_id, record_id, base_version, changes_fingerprint) -> Preview \| None`, `delete_expired_before(cutoff, limit)`, `delete_by_account(account_id)` | 014, 016, 018, 019 |
| `MealApiPort` (mobile) | `start_draft(photo?, source, captured_at?)`, `get_draft`, `replace_photo`, `recognize`, `manual_entry`, `edit_food_item`, `add_food_item`, `remove_food_item`, `save`, `direct_entry`, `discard`, `get_meal_record`, `prepare_correction`, `correct_meal_record`, `delete_meal_record`, `get_meal_photo`, `get_recognition_usage` | 101 ~ 106 |
| `PhotoSourcePort` (mobile) | `capture() -> Photo`, `pick_from_album() -> Photo`, `permission_status(kind)`, `open_settings()` | 101 |
| `ImageConverterPort` (mobile) | `to_jpeg(photo, long_edge, quality) -> bytes` | 101 |
