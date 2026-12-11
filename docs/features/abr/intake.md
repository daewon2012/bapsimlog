# ABR — intake

- 작성 : TASK-00000008 (2026-12-12)
- 입력 : [ebr/intake.md](../ebr/intake.md), [UC-INTAKE.md](../../use-cases/UC-INTAKE.md), diagrams 05-sequence-uc-intake-001 / 002
- 위치 : backend `bapsimlog/application/intake/`, mobile `lib/application/intake/`
- intake는 저장 데이터가 없다. meal·profile 데이터는 **조회 전용 Read Port**(`MealIntakeReadPort`, `GoalHistoryReadPort`)로만 읽는다 (R-MOD-01).

### ABR-INTAKE-001 Daily Intake 조회 (GetDailyIntake)

| 항목 | 내용 |
|---|---|
| Layer | ABR |
| Application / Module | backend / intake |
| Description | 선택한 날짜의 Daily Intake, Goal 대비 남은 양·초과량, Meal Record 목록(식사 일시 순)을 계산해 돌려준다. |
| Actor / Permission | User / Daily Intake Read Own |
| Input | `RequesterContext`, 날짜 D, User Time Zone |
| Output | 날짜, 총 Calorie, Macro 합, `macroPartiallyMissing`, 추정값 포함 여부, 적용 Goal, 남은 Calorie / 초과량, Meal Record 요약 목록(ID, 식사 일시, 식사 시간대, 총 Calorie, 대표 음식 이름, Meal Photo ID, Entry Method) |
| Flow | 1. D가 오늘(현지) 이후면 거부 (AS-FEAT-012). 2. `MealIntakeReadPort.list_by_meal_date(account_id, D)`. 3. `GoalHistoryReadPort.goal_for_date(account_id, D)`. 4. EBR-INTAKE-001 계산. |
| EBR Used | EBR-INTAKE-001, EBR-INTAKE-002 ④(시간대 표시), EBR-SHARED-002, 003 |
| Ports Required | `MealIntakeReadPort`, `GoalHistoryReadPort` |
| Transaction Boundary | 읽기 전용 (한 Snapshot, READ COMMITTED에서 두 조회 — 같은 요청 내 일관성은 BR-INTAKE-009 기준 충족) |
| Events | 없음 |
| Failure / Exception | `VALIDATION_FAILED`(미래 날짜·형식), `TIME_ZONE_REQUIRED`, `AUTHENTICATION_REQUIRED` |
| Dependencies | CF-04 |
| Related Requirements | FR-INTAKE-001 ~ 006 |
| Related Use Cases | UC-INTAKE-001 |
| Related Scenarios | SCN-COM-INTAKE-001, SCN-ERR-INTAKE-001 |
| Priority | Must |
| Acceptance Criteria | ① 저장 직후 조회에 새 Meal Record 반영. ② 기록 없는 날 → 0 kcal, 빈 목록. ③ 다른 Account 기록 미포함. ④ p95 ≤ 1초 (WA-33, NFR-PERF-002). |

### ABR-INTAKE-002 Monthly Eating Habit 조회 (GetMonthlyEatingHabit)

| 항목 | 내용 |
|---|---|
| Layer | ABR |
| Application / Module | backend / intake |
| Description | 선택한 달의 날짜별 추이, 달성 일수, Macro 균형, 기록 있는 날짜, 식사 시간대 분포를 계산한다. |
| Actor / Permission | User / Monthly Eating Habit Read Own |
| Input | `RequesterContext`, 월(YYYY-MM), User Time Zone |
| Output | EBR-INTAKE-002 Output 전체 + 기록 없음 여부 |
| Flow | 1. 월이 이번 달(현지) 이후면 거부. 2. 집계 기간(진행 중인 달은 오늘까지). 3. `MealIntakeReadPort.list_by_meal_date_range(account_id, from, to)`. 4. `GoalHistoryReadPort.goal_changes(account_id, to)`. 5. EBR-INTAKE-002 계산. |
| EBR Used | EBR-INTAKE-001, 002 |
| Ports Required | `MealIntakeReadPort`, `GoalHistoryReadPort` |
| Transaction Boundary | 읽기 전용 |
| Events | 없음 |
| Failure / Exception | `VALIDATION_FAILED`(미래 달·형식), `TIME_ZONE_REQUIRED` |
| Dependencies | CF-04 |
| Related Requirements | FR-INTAKE-007 ~ 013 |
| Related Use Cases | UC-INTAKE-002 |
| Related Scenarios | SCN-COM-INTAKE-002, SCN-ERR-INTAKE-001 |
| Priority | Must |
| Acceptance Criteria | ① 날짜별 값 = 같은 날 Daily Intake. ② 0건 달 → 기록 없음, 오류 아님. ③ 기간은 한 달로 고정 (SEC-API-003 ③). |

## mobile Client Use Case

- 공통 항목 : Layer = ABR, Application / Module = mobile / intake, Actor = User, Transaction Boundary·Events 없음, Dependencies = CF-03, CF-04, CF-10.

| ID | Use Case | Flow 요약 | EBR Used | Ports Required | Failure / Exception 처리 | Related Requirements | Related Use Cases / Scenarios | Priority | Acceptance Criteria |
|---|---|---|---|---|---|---|---|---|---|
| ABR-INTAKE-101 | 홈 Daily Intake 조회·갱신 | 오늘(또는 선택 날짜) 조회 → 식사 기록 저장·수정·삭제, Goal 변경, 날짜 경계, 시간대 변경, Foreground 복귀 신호 시 다시 조회 | EBR-INTAKE-101, EBR-SHARED-101 | `IntakeApiPort.get_daily_intake`, `AppLifecyclePort`, `Clock` | Network 실패 → 마지막 값 + "최신이 아닐 수 있음" 안내와 재시도 (SCN-ERR-INTAKE-001), 기록 없음 → 기록 시작 안내 | FR-INTAKE-001 ~ 006 | UC-INTAKE-001 / SCN-COM-INTAKE-001, SCN-MOBILE-INTAKE-001, SCN-ERR-INTAKE-002 | Must | ① 자정 넘어 복귀 → 새 날짜로 조회. ② 미래 날짜 선택 불가. |
| ABR-INTAKE-102 | Monthly Eating Habit 조회 | 이번 달 조회 → 달 변경 → 달력 날짜 선택 시 ABR-INTAKE-101로 그 날짜 표시 | EBR-SHARED-101 | `IntakeApiPort.get_monthly_eating_habit` | 기록 없음 → 안내, Network 실패 → 재시도 | FR-INTAKE-007 ~ 013 | UC-INTAKE-002 / SCN-COM-INTAKE-002 | Must | ① 다음 달로 이동 불가. ② 날짜 선택 → 그 날 Daily Intake 화면. |

## Port 정의

| Port | Method | 정의 ABR | 구현 |
|---|---|---|---|
| `MealIntakeReadPort` | `list_by_meal_date(account_id, meal_date)`, `list_by_meal_date_range(account_id, from_date, to_date)` → Meal Record 요약(합계 Nutrition, Macro 미입력 여부, 값 출처 요약, 식사 일시 UTC, 저장 Time Zone, Meal Date, 대표 음식 이름, Meal Photo ID, Entry Method) | 001, 002 | IA-INTAKE-003 |
| `GoalHistoryReadPort` | `goal_for_date(account_id, date)`, `goal_changes(account_id, until_date)` | 001, 002 | IA-INTAKE-004 |
| `IntakeApiPort` (mobile) | `get_daily_intake(date)`, `get_monthly_eating_habit(year_month)` | 101, 102 | IA-INTAKE-103 |
| `AppLifecyclePort` (mobile) | `on_foreground()`, `on_time_zone_changed()` Stream | 101 | FD-INTAKE-103 |
