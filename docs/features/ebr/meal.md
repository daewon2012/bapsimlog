# EBR — meal (Meal Recording, BC-03)

- 작성 : TASK-00000008 (2026-12-12)
- 기준 : [aggregates.md](../../domain/aggregates.md) AG-06 ~ 09, [business-rules.md](../../domain/business-rules.md) BR-MEAL-001 ~ 026, 031, [state-transition.md](../../domain/state-transition.md) 4 ~ 7절, WA-08, WA-20, WA-21, WA-29, WA-36, WA-39, WA-42, WA-44, WA-46, WA-48, WA-50
- 위치 : backend `bapsimlog/domain/meal/`, mobile `lib/domain/meal/`
- Recognition Limit 규칙(BR-MEAL-027 ~ 030)은 `quota` Module EBR([quota.md](quota.md))에 둔다 (BC-04).

## EBR-MEAL-001 Meal Photo 규칙 · 상태

| 항목 | 내용 |
|---|---|
| Layer | EBR |
| Application / Module | backend / meal |
| Description | Meal Photo(AG-07)의 수용 조건과 `TEMPORARY → ATTACHED / DISCARD_PENDING → 제거` 상태 규칙. 이미지 Decode·재인코딩은 ABR Port(`ImageProcessorPort`)가 하고 EBR은 결과 속성(Photo Attributes)으로 판정한다. |
| Actor / Permission | User (본인), Server 내부(정리) |
| Input | Photo Attributes(형식, 크기 byte, 긴 변 px, Decode 성공 여부), 업로드 시각, 현재 시각 |
| Output | Meal Photo (`TEMPORARY` / `ATTACHED` / `DISCARD_PENDING`) |
| Failure / Exception | `UNSUPPORTED_PHOTO_FORMAT`(JPEG 아님), `PHOTO_TOO_LARGE`(5MB 초과), `INVALID_PHOTO_FILE`(Decode 실패·불완전), `MEAL_PHOTO_IMMUTABLE`(연결 후 변경), `MEAL_PHOTO_UNAVAILABLE`(정리 대상 사진 연결) |
| Dependencies | EBR-SHARED-001 |
| Rules | ① JPEG만, 5MB(5 × 1,048,576 byte) 이하, Decode 가능 (BR-MEAL-001 ~ 003, WA-36, AS-FEAT-010). ② 긴 변 1,600px 초과 시 Server가 축소한 값으로 저장 (SEC-FILE-002). ③ 연결은 `TEMPORARY`에서만, 최대 1개 Meal Record (BR-MEAL-018). ④ 연결 후 교체·제거 금지 (BR-MEAL-020). ⑤ 업로드 후 6시간 지난 `TEMPORARY`는 정리 대상 (data-architecture.md 4.2절, SEC-FILE-004). ⑥ 다시 촬영·Draft 폐기·Meal Record 삭제 실패 시 `DISCARD_PENDING`. |
| States | `TEMPORARY`, `ATTACHED`, `DISCARD_PENDING`, (제거) |
| Related Requirements | FR-MEAL-001, 002, 004, 015, 016, 019 |
| Related Use Cases | UC-MEAL-001, UC-MEAL-004 |
| Related Scenarios | SCN-ERR-MEAL-005, SCN-ERR-NETWORK-003 |
| Priority | Must |
| Acceptance Criteria | ① 5MB + 1 byte → `PHOTO_TOO_LARGE`. ② PNG → `UNSUPPORTED_PHOTO_FORMAT`. ③ `ATTACHED` 사진을 다른 Meal Record에 연결 → `MEAL_PHOTO_IMMUTABLE`. ④ 업로드 6시간 1초 후 `TEMPORARY` → 정리 대상 true. |

## EBR-MEAL-002 Food Item Value (이름 · 양 · 값 출처)

| 항목 | 내용 |
|---|---|
| Layer | EBR |
| Application / Module | backend / meal |
| Description | Food Item의 음식 이름(Food Name), 양(Food Quantity, g), Nutrition(EBR-SHARED-002), 값 출처(Value Source) Value Object와 입력 방식별 범위 규칙. |
| Actor / Permission | User, AI 결과(ACL 변환 후) |
| Input | 이름, 양(g, 선택), Calorie, Macro, Value Source(`AI_ESTIMATED` / `USER_ENTERED`), 입력 방식 |
| Output | Food Item Value |
| Failure / Exception | `INVALID_FOOD_NAME`, `INVALID_FOOD_QUANTITY`, `INVALID_CALORIE`, `INVALID_MACRO` |
| Dependencies | EBR-SHARED-002 |
| Rules | ① 이름 : 앞뒤 공백 제외 1 ~ 200자 (BR-MEAL-008). Direct Entry 입력은 1 ~ 50자 (WA-48). ② 양 : 0 g 초과 5,000 g 이하 (BR-MEAL-009, WA-36). AI 추정 Food Item은 필수, Direct Entry는 선택 (WA-46). ③ Calorie : Food Item당 0 ~ 5,000 kcal, Macro : 각 0 ~ 1,000 g (BR-MEAL-010, 011, WA-48로 OQ-DOMAIN-006 상한 적용). ④ AI 추정 값은 Macro 3개 모두 있어야 한다, Direct Entry Macro는 선택이며 비우면 "입력 없음" (BR-MEAL-011, WA-42). ⑤ 출처 : 사진 인식·Manual Entry·재계산 = `AI_ESTIMATED`, Direct Entry = `USER_ENTERED`, Food Item 단위 (BR-MEAL-007). |
| Related Requirements | FR-MEAL-005, 006, 009, 011, 014, 020 |
| Related Use Cases | UC-MEAL-001, UC-MEAL-003 |
| Related Scenarios | SCN-ERR-MEAL-004 |
| Priority | Must |
| Acceptance Criteria | ① 양 0 g → `INVALID_FOOD_QUANTITY`. ② Direct Entry 이름 51자 → `INVALID_FOOD_NAME`. ③ Direct Entry Calorie 5,001 → `INVALID_CALORIE`. ④ AI 추정 Food Item에 지방 없음 → 생성 불가(인식 실패 판정, EBR-MEAL-004). |

## EBR-MEAL-003 합계 · 재계산

| 항목 | 내용 |
|---|---|
| Layer | EBR |
| Application / Module | backend / meal |
| Description | Recognition Result·Meal Record의 합계 계산과 Food Item 수정 시 재계산 방식 판정 (비례 계산 / AI 재추정 필요). |
| Actor / Permission | 해당 없음 (계산) |
| Input | Food Item 목록, 수정 전·후 Food Item (이름, 양) |
| Output | 합계 Nutrition, 재계산 방식(`PROPORTIONAL` / `AI_REESTIMATE` / `NONE`), 비례 계산 결과 |
| Failure / Exception | `RECALCULATION_FAILED`(AI 재추정 실패 시 ABR이 사용, 수정 전 값 유지), `TOTAL_MISMATCH`(내부 결함) |
| Dependencies | EBR-SHARED-002, EBR-MEAL-002 |
| Rules | ① 총 Calorie = Σ Food Item Calorie, Macro 합은 EBR-SHARED-002 ③. AI가 준 합계는 쓰지 않는다 (BR-MEAL-006, NFR-INTEG-004). ② 이름 변경·텍스트 추가 → `AI_REESTIMATE` (BR-MEAL-024, AS-02). ③ **양만 변경하고 이전 양이 있으면 → `PROPORTIONAL`** : 새 값 = 이전 값 × 새 양 / 이전 양, 소수 1자리 반올림, 출처 `AI_ESTIMATED` 유지 (WA-61, 이전 AS-FEAT-002). Direct Entry 값(`USER_ENTERED`)은 비례 계산 후에도 `USER_ENTERED`. ④ 이전 양이 없는 Food Item(Direct Entry)의 양만 변경 → `AI_REESTIMATE`가 아니라 양만 기록하고 값은 유지 (AS-FEAT-002). ⑤ 변경 없음 → `NONE`. |
| Related Requirements | FR-MEAL-005, 009, 010, 018 |
| Related Use Cases | UC-MEAL-001 A2·A3, UC-MEAL-003 |
| Related Scenarios | SCN-COM-MEAL-002, SCN-COM-MEAL-005, SCN-ERR-MEAL-010 |
| Priority | Must |
| Acceptance Criteria | ① 200 g / 300 kcal → 400 g : 600 kcal, 방식 `PROPORTIONAL`. ② 이름 "라면" → "우동" : `AI_REESTIMATE`. ③ Food Item 3개 합계 = 각 Calorie 합. |

## EBR-MEAL-004 Recognition Result 정상성 · AI 결과 판정

| 항목 | 내용 |
|---|---|
| Layer | EBR |
| Application / Module | backend / meal |
| Description | ACL이 변환한 AI 응답이 Recognition Result가 될 수 있는지 판정하고, 결과 종류(정상 / 음식 없음 / 서비스 장애)를 정한다. |
| Actor / Permission | 해당 없음 |
| Input | AI 응답 변환 결과(Food Item 후보 목록) 또는 호출 실패 종류(오류 / 시간 초과) |
| Output | Recognition Result(Food Item 1개 이상 + 합계) 또는 판정 `FOOD_NOT_RECOGNIZED` / `AI_SERVICE_UNAVAILABLE` |
| Failure / Exception | `FOOD_NOT_RECOGNIZED`, `AI_SERVICE_UNAVAILABLE` |
| Dependencies | EBR-MEAL-002, 003 |
| Rules | ① Food Item 1개 이상, 각 Food Item에 이름·양·Calorie·Macro 3개, 음수 없음, EBR-MEAL-002 범위 안 → 정상 (BR-MEAL-005). 하나라도 어기면 음식 없음과 같은 인식 실패. ② Food Item 수 상한 20 (AS-FEAT-008) — 넘으면 앞 20개만 쓰지 않고 인식 실패로 본다 (AI 응답 불신, SEC-APP-008). ③ 오류·시간 초과(자동 재시도 후) → 서비스 장애, 결과 없음 (BR-MEAL-031). ④ 사용 수 반영 여부는 quota 규칙(EBR-QUOTA-001)이 결과 종류로 판단한다 : 정상·음식 없음 = 사용, 장애 = 미사용 (BR-MEAL-028). |
| Related Requirements | FR-MEAL-005, 007, 008 |
| Related Use Cases | UC-MEAL-001 E2, E3 |
| Related Scenarios | SCN-ERR-MEAL-001, SCN-ERR-MEAL-002, SCN-BACKEND-MEAL-001 |
| Priority | Must |
| Acceptance Criteria | ① Food Item 0개 → `FOOD_NOT_RECOGNIZED`. ② Calorie 음수 Food Item 포함 → `FOOD_NOT_RECOGNIZED`. ③ 시간 초과 → `AI_SERVICE_UNAVAILABLE`. |

## EBR-MEAL-005 Meal DateTime · Meal Date

| 항목 | 내용 |
|---|---|
| Layer | EBR |
| Application / Module | backend / meal |
| Description | 식사 일시 기본값, 허용 범위, 저장 기준(UTC + User Time Zone), Meal Date 계산. |
| Actor / Permission | User |
| Input | 시작 방식(카메라 / 앨범 / 사진 없음), 촬영 시각(카메라), 사진 메타데이터 촬영 일시(앨범), 등록 시각, User 입력 일시, User Time Zone, 현재 시각 |
| Output | Meal DateTime(UTC, Time Zone), Meal Date |
| Failure / Exception | `INVALID_MEAL_DATETIME`, `TIME_ZONE_REQUIRED` |
| Dependencies | EBR-SHARED-003 |
| Rules | ① 기본값 : 카메라 = 촬영 시각, 앨범 = 사진 촬영 일시(없으면 등록 시각), 사진 없음 = 시작 시각. 사진 흐름에서 Manual·Direct Entry로 넘어가도 사진 기준 유지 (BR-MEAL-013, WA-21, WA-29). ② 허용 범위 : 실제 있는 일시, 현재 시각 + 5분 이하, 2000-01-01 이후 (AS-FEAT-007, OQ-DOMAIN-011 / OQ-FEAT-002). ③ UTC + 기록 당시 Time Zone 함께 저장, Time Zone 없으면 저장 불가 (BR-MEAL-015, WA-22). ④ Meal Date = 저장된 Time Zone 기준 현지 날짜, 기기 시간대가 나중에 바뀌어도 그대로, 식사 일시 수정 시 그 시점 Time Zone으로 다시 저장 (BR-MEAL-016, WA-44). |
| Related Requirements | FR-MEAL-013, FR-MEAL-014 |
| Related Use Cases | UC-MEAL-001 A1, UC-MEAL-003 A1 |
| Related Scenarios | SCN-ERR-MEAL-004, SCN-ERR-INTAKE-002 |
| Priority | Must |
| Acceptance Criteria | ① 앨범 사진 메타데이터 없음 → 등록 시각. ② 현재 + 1시간 → `INVALID_MEAL_DATETIME`. ③ 23:30 KST 저장 후 기기 시간대 변경 → Meal Date 그대로. |

## EBR-MEAL-006 Meal Recording Draft Aggregate (식사 기록 진행)

| 항목 | 내용 |
|---|---|
| Layer | EBR |
| Application / Module | backend / meal |
| Description | 식사 기록 진행(AG-06)의 상태 전이, Meal Photo 1장, Food Item 편집, 저장·Direct Entry 저장 조건. Server에 보관한다 (ADR-008). |
| Actor / Permission | User (본인) |
| Input | Command별 값 (Meal Photo ID, Recognition Result, Food Item 편집, Meal DateTime, Direct Entry Food Item 목록, 현재 시각) |
| Output | Draft(상태, Entry Method, Food Item 목록, 합계, `savedMealRecordId`), 저장용 Meal Record 생성 값, Domain Event |
| Failure / Exception | `MULTIPLE_PHOTOS_NOT_ALLOWED`, `FOOD_ITEM_REQUIRED`, `RECOGNITION_RESULT_REQUIRED`, `DIRECT_ENTRY_NOT_AVAILABLE`, `MEAL_RECORD_ALREADY_SAVED`, `DRAFT_DISCARDED`, `RECOGNITION_LIMIT_EXCEEDED`·`AI_DAILY_CAP_REACHED`(한도 상태에서 AI 요청) |
| Dependencies | EBR-MEAL-001 ~ 005, EBR-SHARED-001 |
| Rules | ① 상태 : `RECOGNIZING`(인식·추정 대기 또는 진행, AS-FEAT-011), `RESULT_READY`, `RECOGNITION_FAILED`, `AI_UNAVAILABLE`, `LIMIT_REACHED`, `SAVED`, `DISCARDED` — 전이는 state-transition.md 4절 표 그대로. ② 시작 시 한도 도달이면 `LIMIT_REACHED`로 시작. ③ Meal Photo 최대 1장, 교체는 `RECOGNIZING`(인식 요청 전)·`RECOGNITION_FAILED`에서만, 이전 사진은 `DISCARD_PENDING` (BR-MEAL-004). ④ Food Item 편집은 `RESULT_READY`에서만, 마지막 Food Item 제외 불가, 최대 20개 (BR-MEAL-012, AS-FEAT-008). 재계산 실패 시 이전 값 유지 (BR-MEAL-024). ⑤ 저장은 `RESULT_READY`에서만, Food Item 1개 이상 (BR-MEAL-012). ⑥ Direct Entry 저장은 `AI_UNAVAILABLE`·`LIMIT_REACHED`에서만 — Server가 강제한다 (BR-MEAL-025, WA-50, AS-FEAT-016). AI를 쓰지 않고 사용 수를 바꾸지 않는다 (BR-MEAL-026). ⑦ `SAVED` 재저장은 기존 Meal Record ID를 돌려준다 (BR-MEAL-017). ⑧ 취소·이탈 → `DISCARDED`, 다시 열 수 없다. 생성 후 6시간 지난 미저장 Draft는 만료로 `DISCARDED` (BR-MEAL-019, AS-FEAT-010). ⑨ 이미 반영한 사용 수는 폐기해도 되돌리지 않는다. |
| States | `RECOGNIZING`, `RESULT_READY`, `RECOGNITION_FAILED`, `AI_UNAVAILABLE`, `LIMIT_REACHED`, `SAVED`, `DISCARDED` |
| Events | FoodRecognized(EV-11), FoodRecognitionFailed(EV-12), FoodRecognitionUnavailable(EV-13), MealRecordingDraftDiscarded(EV-19), MealRecordSaved(EV-16, 저장 시 Meal Record가 발생) |
| Related Requirements | FR-MEAL-005, 007 ~ 012, 015, 016, 020 |
| Related Use Cases | UC-MEAL-001 |
| Related Scenarios | SCN-COM-MEAL-001 ~ 003, 007, SCN-ERR-MEAL-007, SCN-ERR-MEAL-012, SCN-MOBILE-MEAL-003 |
| Priority | Must |
| Acceptance Criteria | ① `RESULT_READY`에서 Direct Entry 저장 → `DIRECT_ENTRY_NOT_AVAILABLE`. ② `RECOGNITION_FAILED`에서 일반 저장 → `RECOGNITION_RESULT_REQUIRED`. ③ `SAVED` 재저장 → 같은 Meal Record ID. ④ Food Item 1개에서 제외 → `FOOD_ITEM_REQUIRED`. ⑤ `DISCARDED` Draft에 Command → `DRAFT_DISCARDED`. |

## EBR-MEAL-007 Meal Record Aggregate

| 항목 | 내용 |
|---|---|
| Layer | EBR |
| Application / Module | backend / meal |
| Description | 저장된 Meal Record(AG-08)의 생성·수정·삭제 규칙과 version. |
| Actor / Permission | User (본인), Server 내부(Account Deletion) |
| Input | Draft 저장 값 / 수정 내용(Food Item 변경, Meal DateTime), 기준 version, 현재 시각 |
| Output | Meal Record(Food Item 목록, 합계, Meal DateTime, Meal Date, Entry Method, Meal Photo ID, version, sourceDraftId) |
| Failure / Exception | `MEAL_RECORD_CONFLICT`(version 불일치), `MEAL_RECORD_NOT_FOUND`(없음·삭제됨·다른 Account), `FOOD_ITEM_REQUIRED`, `MEAL_PHOTO_IMMUTABLE` |
| Dependencies | EBR-MEAL-002, 003, 005 |
| Rules | ① 생성 시 version 1, sourceDraftId는 최대 1개 Meal Record (BR-MEAL-017). ② 수정 대상은 Food Item(이름·양·추가·제외)과 식사 일시뿐, Meal Photo 변경 없음 (BR-MEAL-020, WA-20). ③ 수정은 기준 version = 현재 version일 때만, 반영 시 version + 1 (BR-MEAL-021). ④ 수정 후에도 Food Item 1개 이상, 최대 20개. ⑤ 삭제는 복구 불가, 이미 없으면 성공과 같은 결과 (BR-MEAL-022). 삭제 시 연결 Meal Photo도 삭제 대상 (BR-MEAL-023). ⑥ 합계·Meal Date는 Server가 다시 계산한다. |
| States | `SAVED` (단일 상태, 수정마다 version + 1) |
| Events | MealRecordSaved(EV-16), MealRecordCorrected(EV-17), MealRecordDeleted(EV-18), AccountDataPurged(EV-07) |
| Related Requirements | FR-MEAL-015, 017, 018, 019, FR-INTAKE-006 |
| Related Use Cases | UC-MEAL-001 ~ 004 |
| Related Scenarios | SCN-COM-MEAL-004 ~ 006, SCN-ERR-MEAL-008, SCN-ERR-MEAL-009 |
| Priority | Must |
| Acceptance Criteria | ① version 3 Record에 기준 version 2로 수정 → `MEAL_RECORD_CONFLICT`. ② 수정 성공 → version + 1, MealRecordCorrected. ③ 식사 일시를 전날로 수정 → Meal Date 변경. |

## EBR-MEAL-008 Meal Photo Cleanup Task

| 항목 | 내용 |
|---|---|
| Layer | EBR |
| Application / Module | backend / meal |
| Description | Meal Photo 파일 삭제 실패를 남기는 Cleanup Task(AG-09, 종류 `MEAL_PHOTO_REMOVAL`)의 재시도·상한 규칙. EBR-IDENTITY-010과 같은 상태 규칙을 쓰지만 Module별로 소유한다 (data-architecture.md 1.1절). |
| Actor / Permission | Server 내부 배경 처리, Operator(확인) |
| Input | Meal Photo ID, 시도 결과, 시도 수 상한(기본 10) |
| Output | Cleanup Task (`PENDING` / `NEEDS_OPERATOR` / `DONE`) |
| Failure / Exception | 상한 도달 → `NEEDS_OPERATOR` + Event (User 오류 아님) |
| Dependencies | EBR-MEAL-001 |
| Rules | ① Meal Record 삭제·Account Deletion·정리에서 파일 삭제 실패 시 생성 (BR-MEAL-023, BR-USER-009). ② 지수 대기 재시도, 10회 후 `NEEDS_OPERATOR` (CF-11). ③ 같은 대상의 새 실패는 새 Task. |
| States | `PENDING`, `NEEDS_OPERATOR`, `DONE` |
| Events | CleanupTaskExhausted(EV-20) |
| Related Requirements | FR-MEAL-019, FR-USER-006 |
| Related Use Cases | UC-MEAL-004, UC-USER-002 E2 |
| Related Scenarios | SCN-ERR-MEAL-013, SCN-ERR-USER-002 |
| Priority | Must |
| Acceptance Criteria | ① 10번째 실패 → `NEEDS_OPERATOR`. ② 성공 → `DONE`. |

## EBR-MEAL-009 Meal Record 수정 재추정 결과 (Correction Preview, WA-63)

| 항목 | 내용 |
|---|---|
| Layer | EBR |
| Application / Module | backend / meal |
| Description | 저장된 Meal Record 수정에서 AI 재추정이 필요한 변경이 있을 때, 저장 시점에 AI를 한 번 호출해 얻은 결과를 확인 화면에 보여 주고 User가 확정할 때까지 묶어 두는 규칙 (WA-63). |
| Actor / Permission | User (본인) |
| Input | Account ID, Meal Record ID, 기준 version, 변경 목록, 재추정 결과(Food Item Value 목록), 발급 시각, 현재 시각 |
| Output | Correction Preview(ID, 반영 후 Food Item 목록·합계, 기준 version, 변경 목록 지문, 만료 시각) |
| Failure / Exception | 없음·만료·사용됨·다른 Record·변경 목록 불일치 → `CORRECTION_PREVIEW_REQUIRED` |
| Dependencies | EBR-MEAL-002, 003, 004, 007 |
| Rules | ① AI 재추정이 필요한 변경(EBR-MEAL-003 ②)이 하나라도 있으면 수정 확정에 Correction Preview가 필요하다. 비례 계산·식사 일시만 바꾸는 수정은 필요 없다 (WA-61). ② AI 호출은 Preview를 만들 때 1회만(모든 AI 변경을 묶음, Recognition Limit 1회), 확정 때는 AI를 다시 부르지 않고 Preview 값을 그대로 쓴다 (WA-63). ③ 유효 10분, 1회 사용, 같은 Account·Meal Record·기준 version·변경 목록일 때만 사용. ④ 확정 시에도 Meal Record version 비교(EBR-MEAL-007 ③)를 다시 한다. ⑤ 확인 화면에서 취소하면 Meal Record는 바뀌지 않으며 이미 쓴 Recognition 1회는 되돌리지 않는다 (AI 호출은 실제로 일어남). ⑥ 만료 Preview는 정리 대상. |
| States | `ISSUED` → `USED` / 만료 |
| Events | 없음 |
| Related Requirements | FR-MEAL-018, FR-MEAL-012 |
| Related Use Cases | UC-MEAL-003 (재계산 결과 확인 후 저장) |
| Related Scenarios | SCN-COM-MEAL-005, SCN-ERR-MEAL-009, SCN-ERR-MEAL-010 |
| Priority | Must (WA-63) |
| Acceptance Criteria | ① 이름 2개 변경 → Preview 생성 시 AI 1회, 확정 시 AI 0회. ② Preview 후 다른 기기가 수정(version 증가) → 확정 시 `MEAL_RECORD_CONFLICT`. ③ 변경 목록을 바꿔 확정 → `CORRECTION_PREVIEW_REQUIRED`. ④ 10분 지난 Preview → `CORRECTION_PREVIEW_REQUIRED`. |

## EBR-MEAL-101 식사 입력 사전 검증 · 비례 미리보기 (mobile)

| 항목 | 내용 |
|---|---|
| Layer | EBR |
| Application / Module | mobile / meal |
| Description | Manual Entry 텍스트, Direct Entry 값, Food Item 수정 값, 식사 일시를 화면에서 미리 검증하고, 양만 바꿀 때 비례 계산 결과를 미리 보여 준다 (저장 값은 Server 계산). |
| Actor / Permission | User |
| Input | 입력 값, 이전 Food Item 값, 현재 시각 |
| Output | 필드별 검증 결과, 미리보기 Nutrition |
| Failure / Exception | `INVALID_FOOD_NAME`, `INVALID_FOOD_QUANTITY`, `INVALID_CALORIE`, `INVALID_MACRO`, `INVALID_MEAL_DATETIME`, Manual Entry 텍스트 1 ~ 200자 위반(`VALIDATION_FAILED`) |
| Dependencies | Dart 표준만 |
| Rules | EBR-MEAL-002 ① ~ ④, EBR-MEAL-003 ③, EBR-MEAL-005 ②와 같은 값. Manual Entry 텍스트 1 ~ 200자 (WA-36). 식사 시간대 표시 구간은 EBR-INTAKE-002 ④를 따른다. |
| Related Requirements | FR-MEAL-009, 011, 014, 020 |
| Related Use Cases | UC-MEAL-001, UC-MEAL-003 |
| Related Scenarios | SCN-ERR-MEAL-004 |
| Priority | Must |
| Acceptance Criteria | ① Manual Entry 201자 → 필드 오류. ② 양 200 → 300 g 미리보기 = 1.5배. |
