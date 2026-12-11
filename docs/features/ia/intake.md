# IA — intake

- 작성 : TASK-00000008 (2026-12-12)
- 입력 : [abr/intake.md](../abr/intake.md), [api-catalog.md](../api-catalog.md) 2.4절, application-architecture.md Module 간 조회 규칙
- 위치 : backend `bapsimlog/interface/intake/`, `bapsimlog/infrastructure/intake/`, mobile `lib/interface/intake/`
- 목록은 날짜 1개·월 1개 고정 범위다. Paging 없음, 정렬 식사 일시 오름차순 고정 (SEC-API-003).

## 1. backend

### IA-INTAKE-001 Daily Intake Controller

| 항목 | 내용 |
|---|---|
| Layer | IA |
| Application / Module | backend / intake |
| Direction / Type | Inbound / Controller (+ Mapper) |
| Calls ABR | ABR-INTAKE-001 |
| Endpoint | `GET /api/v1/daily-intakes/{date}` |
| Input | Path `date` 필수 `YYYY-MM-DD` (2000-01-01 이후, 형식 오류 → 422), Header `X-Time-Zone` 필수 |
| Output | 200 `{date, totalNutrition: NutritionDto, estimated, calorieGoalKcal, remainingKcal(초과 시 0), exceededKcal(미초과 시 0), mealRecordCount, mealRecords: [{mealRecordId, mealDateTime, mealTimeSlot, totalCalorieKcal, representativeFoodName, additionalFoodCount, mealPhotoId, entryMethod, estimated}]}` |
| Data Mapping | Path·Header → `GetDailyIntakeQuery(account_id, date, time_zone)`. Daily Intake → DTO. `representativeFoodName` = 첫 Food Item 이름, `additionalFoodCount` = 나머지 수 |
| Error Mapping | 미래 날짜 → 422 `VALIDATION_FAILED`(AS-FEAT-012), `TIME_ZONE_REQUIRED` 422, Database 장애 503 |
| Dependencies | CF-03, CF-04 |
| Related Requirements | FR-INTAKE-001 ~ 006, 013 |
| Related Use Cases / Scenarios | UC-INTAKE-001 / SCN-COM-INTAKE-001, SCN-MOBILE-INTAKE-001, SCN-ERR-INTAKE-001 |
| Priority | Must |
| Acceptance Criteria | ① 기록 없는 날 → 200, 0 kcal, 빈 목록. ② 다른 Account 기록은 포함되지 않는다. |

### IA-INTAKE-002 Monthly Eating Habit Controller

| 항목 | 내용 |
|---|---|
| Layer | IA |
| Application / Module | backend / intake |
| Direction / Type | Inbound / Controller (+ Mapper) |
| Calls ABR | ABR-INTAKE-002 |
| Endpoint | `GET /api/v1/monthly-eating-habits/{yearMonth}` |
| Input | Path `yearMonth` 필수 `YYYY-MM` (2000-01 이후), Header `X-Time-Zone` 필수 |
| Output | 200 `{yearMonth, periodEnd, noRecord, days: [{date, calorieKcal, calorieGoalKcal, achieved}], achievedDayCount, recordedDayCount, macroTotals: NutritionDto, macroRatio: {carbohydratePercent, proteinPercent, fatPercent} \| null, mealTimeSlotCounts: {BREAKFAST, LUNCH, DINNER, LATE_NIGHT}}` (`days`는 기록 있는 날짜만, 날짜 오름차순) |
| Data Mapping | Path·Header → `GetMonthlyEatingHabitQuery`. 비율은 소수 1자리 |
| Error Mapping | 미래 월 → 422 `VALIDATION_FAILED`, `TIME_ZONE_REQUIRED` 422 |
| Dependencies | CF-03, CF-04 |
| Related Requirements | FR-INTAKE-007 ~ 012 |
| Related Use Cases / Scenarios | UC-INTAKE-002 / SCN-COM-INTAKE-002, SCN-ERR-INTAKE-002 |
| Priority | Must |
| Acceptance Criteria | ① 기록 0건 월 → 200 `noRecord: true`, `macroRatio: null`. |

### IA-INTAKE-003 · 004 Read Gateway

- 공통 항목 : Layer = IA, Application / Module = backend / intake, Direction = Outbound, Type = Gateway (Read Model 조회), Dependencies = CF-06(읽기 Session), Priority = Must, FD = FD-INTAKE-001. 다른 Module의 Repository·Domain 객체를 쓰지 않고 공개 조회 Port 계약(application-architecture.md)만 쓴다. 쓰기 없음.

| ID | 이름 | Implements Port | Data Mapping | Error Mapping | Acceptance Criteria |
|---|---|---|---|---|---|
| IA-INTAKE-003 | Meal Intake Read Gateway | `MealIntakeReadPort` | meal 저장 데이터 → `MealIntakeSummary(mealRecordId, mealDate, mealDateTimeUtc, timeZone, totalNutrition, macroPartiallyMissing, estimated, representativeFoodName, foodItemCount, mealPhotoId, entryMethod)`. 조회 조건 : (Account ID, Meal Date) / (Account ID, Meal Date 범위), 정렬 식사 일시 오름차순 | Database 장애 → `SERVICE_TEMPORARILY_UNAVAILABLE` | 저장된 Meal Record만 (Draft 제외) |
| IA-INTAKE-004 | Goal History Read Gateway | `GoalHistoryReadPort` | profile 저장 데이터 → `goal_for_date` : 그 날짜 이하 마지막 변경 값(없으면 첫 값), `goal_changes` : (`effectiveFrom`, `goalKcal`) 목록 | 같음 | 생성일 이전 날짜 → 첫 값 |

## 2. mobile

- 공통 항목 : Layer = IA, Application / Module = mobile / intake, Dependencies = CF-03, CF-04, CF-10, Priority = Must.

| ID | 이름 | Direction / Type | Calls ABR / Implements Port | Data Mapping | Error Mapping | FD | Related (FR / UC / SCN) | Acceptance Criteria |
|---|---|---|---|---|---|---|---|---|
| IA-INTAKE-101 | 홈 Presenter | Inbound / Presenter | ABR-INTAKE-101 | 홈 State(날짜, 총 Calorie / Goal, 남은·초과 표시 종류, Macro 3종(없음 표시), 추정 표시, 목록 항목 : 시각 `HH:mm`·시간대 이름·대표 음식 + 외 N개·Calorie·썸네일 ID), 로딩·오류·빈 상태 | Network → 일시 오류 + 다시 시도 | FD-INTAKE-101 | FR-INTAKE-001 ~ 006 / UC-INTAKE-001 / SCN-MOBILE-INTAKE-001 | Macro None이 "0 g"으로 보이지 않는다 |
| IA-INTAKE-102 | 월간 Presenter | Inbound / Presenter | ABR-INTAKE-102 | 월간 State(달력 표시 날짜, 달성 날짜 표시, 달성 일수 / 기록 일수, Macro 비율 Chart 값, 시간대 Bar 값, 기록 없음) | 같음 | FD-INTAKE-102 | FR-INTAKE-007 ~ 012 / UC-INTAKE-002 / SCN-COM-INTAKE-002 | 미래 월로 이동 버튼 비활성 |
| IA-INTAKE-103 | Intake API Gateway | Outbound / Gateway | `IntakeApiPort` | api-catalog.md 35·36번 DTO ↔ 화면 Model. `mealDateTime`은 기기 시간대로 변환하지 않고 저장 Time Zone 기준 값을 받는다 | Problem Details → `ApplicationError` | FD-INTAKE-101 (dio) | FR-INTAKE-001, 007 | 계약 테스트 일치 |
| IA-INTAKE-104 | App Lifecycle Gateway | Outbound / Gateway | `AppLifecyclePort` | OS Lifecycle(Foreground 복귀)·시간대 변경·날짜 경계 Timer → `on_foreground` / `on_time_zone_changed` Stream | 없음 | FD-INTAKE-103 | FR-INTAKE-006 / UC-INTAKE-001 | 자정 경과 후 Foreground 복귀 → 새 날짜 조회 |
