# EBR — intake (Intake Analysis, BC-05)

- 작성 : TASK-00000008 (2026-12-12)
- 기준 : [business-rules.md](../../domain/business-rules.md) BR-INTAKE-001 ~ 011, WA-07, WA-32, WA-37, WA-42 ~ 45
- BC-05는 Aggregate가 없는 계산 전용 Context다. 결과는 저장하지 않고 조회 시 계산한다 (NFR-INTEG-001, ADR-001 Cache 없음).
- 위치 : backend `bapsimlog/domain/intake/`, mobile `lib/domain/intake/`

## EBR-INTAKE-001 Daily Intake 계산

| 항목 | 내용 |
|---|---|
| Layer | EBR |
| Application / Module | backend / intake |
| Description | 날짜 D의 Daily Intake(총 Calorie·Macro 합, Meal Record 수)와 적용 Goal 대비 남은 양·초과량을 계산한다. |
| Actor / Permission | User (본인 데이터) |
| Input | 날짜 D, Meal Date가 D인 Meal Record 요약 목록(합계 Nutrition, Value Source 포함 여부, 식사 일시), D의 적용 Goal |
| Output | Daily Intake(총 Calorie, Macro 합, `macroPartiallyMissing`, 추정값 포함 여부, Meal Record 수), 남은 Calorie 또는 초과량, Meal Record 식사 일시 순 정렬 |
| Failure / Exception | `AGGREGATE_INCONSISTENT` (내부 결함 검사용) |
| Dependencies | EBR-SHARED-002, EBR-PROFILE-001(적용 Goal 판정 결과를 입력으로 받음) |
| Rules | ① 대상은 저장된 Meal Record만 (BR-INTAKE-001). ② Macro 합은 EBR-SHARED-002 ③ (BR-INTAKE-002). ③ I ≤ G → 남은 Calorie G − I, I > G → 초과량 I − G (BR-INTAKE-003). ④ 적용 Goal은 그 날짜의 Goal (BR-INTAKE-004, WA-43). ⑤ 기록 없는 날 → 0 kcal, Macro 0 g, 0건 (BR-INTAKE-011). ⑥ 목록은 식사 일시 오름차순 (FR-INTAKE-003). ⑦ 합계 = 그 날짜 Meal Record 합 (BR-INTAKE-009). |
| Related Requirements | FR-INTAKE-001 ~ 005 |
| Related Use Cases | UC-INTAKE-001 |
| Related Scenarios | SCN-COM-INTAKE-001 |
| Priority | Must |
| Acceptance Criteria | ① 2건(500, 700 kcal), Goal 2,000 → 1,200 kcal, 남은 800. ② 2,300 kcal → 초과 300. ③ 기록 없음 → 0 kcal, 남은 2,000. |

## EBR-INTAKE-002 Monthly Eating Habit 계산

| 항목 | 내용 |
|---|---|
| Layer | EBR |
| Application / Module | backend / intake |
| Description | 월 M의 날짜별 Daily Intake 추이, 목표 달성 일수, Macro 균형(비율), 식사 기록 달력(기록 있는 날짜), 식사 시간대 분포를 계산한다 (WA-07). |
| Actor / Permission | User (본인 데이터) |
| Input | 월 M, 오늘 현지 날짜(User Time Zone), M의 Meal Record 요약 목록(Meal Date, 합계, 식사 일시·저장 Time Zone), 날짜별 적용 Goal |
| Output | 날짜별 (Calorie, 적용 Goal, 달성 판정), 달성 일수 / 기록한 날 수, Macro 합·비율, 기록 있는 날짜 목록, 시간대별 Meal Record 수, 기록 없음 여부 |
| Failure / Exception | 조회 가능한 달 밖(미래 달) → `VALIDATION_FAILED` (IA 입력 검증), `AGGREGATE_INCONSISTENT`(내부) |
| Dependencies | EBR-INTAKE-001, EBR-SHARED-002, 003 |
| Rules | ① 집계 기간 : M의 1일 ~ 말일, 진행 중인 달은 오늘까지 (BR-INTAKE-006). ② 달성일 = 기록 1건 이상 + 총 Calorie ≤ 적용 Goal, 기록 없는 날 제외, "달성일 수 / 기록한 날 수" (BR-INTAKE-005, WA-32). ③ Macro 비율 = Calorie 비중 (탄수화물·단백질 4, 지방 9 kcal/g), 세 kcal 합 0이면 "없음" (BR-INTAKE-007, WA-37). ④ 식사 시간대 : 저장 Time Zone 현지 시각 기준 아침 05:00 ~ 10:00, 점심 10:00 ~ 15:00, 저녁 15:00 ~ 21:00, 야식 21:00 ~ 05:00, 경계는 뒤 구간 (BR-INTAKE-008). ⑤ 기록 있는 날짜 = Meal Record 1건 이상 (BR-INTAKE-010). ⑥ 0건인 달은 "기록 없음"(오류 아님) (BR-INTAKE-011). ⑦ 날짜별 값 = 같은 날 Daily Intake (BR-INTAKE-009). |
| Related Requirements | FR-INTAKE-007 ~ 013 |
| Related Use Cases | UC-INTAKE-002 |
| Related Scenarios | SCN-COM-INTAKE-002 |
| Priority | Must |
| Acceptance Criteria | ① 10:00 식사 → 점심. ② 기록 3일 중 2일 Goal 이하 → 2 / 3. ③ 탄 100 g, 단 50 g, 지 20 g → 400 : 200 : 180 kcal 비율. ④ 진행 중인 달 내일 날짜는 결과에 없음. |

## EBR-INTAKE-101 홈 표시 · 날짜 경계 판정 (mobile)

| 항목 | 내용 |
|---|---|
| Layer | EBR |
| Application / Module | mobile / intake |
| Description | 홈 화면이 보여 줄 "오늘" 날짜와, Foreground 복귀·시간대 변경 시 날짜가 바뀌었는지 판정한다. 합계·달성 판정은 Server 값을 쓴다. |
| Actor / Permission | User |
| Input | 마지막 표시 날짜, 현재 기기 시각·시간대 |
| Output | 갱신 필요 여부, 새 날짜 |
| Failure / Exception | 없음 |
| Dependencies | Dart 표준만 |
| Rules | ① 현지 날짜가 마지막 표시 날짜와 다르거나 시간대가 바뀌면 갱신 필요 (FR-INTAKE-006, WA-22). ② 미래 날짜로 이동하지 않는다 (AS-FEAT-012). |
| Related Requirements | FR-INTAKE-004, FR-INTAKE-006 |
| Related Use Cases | UC-INTAKE-001 |
| Related Scenarios | SCN-MOBILE-INTAKE-001, SCN-ERR-INTAKE-002 |
| Priority | Must |
| Acceptance Criteria | ① 23:59 표시 후 00:01 복귀 → 갱신 필요, 새 날짜. ② 시간대 Asia/Seoul → Asia/Tokyo → 갱신 필요. |
