# EBR — profile (User Profile, BC-02)

- 작성 : TASK-00000008 (2026-12-12)
- 기준 : [aggregates.md](../../domain/aggregates.md) AG-05, [business-rules.md](../../domain/business-rules.md) BR-USER-001 ~ 003, WA-11, WA-31, WA-43
- 위치 : backend `bapsimlog/domain/profile/`, mobile `lib/domain/profile/`

## EBR-PROFILE-001 Daily Calorie Goal Aggregate

| 항목 | 내용 |
|---|---|
| Layer | EBR |
| Application / Module | backend / profile |
| Description | Account별 Daily Calorie Goal(AG-05)과 적용 날짜 이력(Goal Change). 날짜 D에 적용되는 Goal을 판정한다. |
| Actor / Permission | User (본인), Server 내부(생성·삭제) |
| Input | Account ID, Goal 값(kcal 정수), 변경 시점 현지 날짜(EBR-SHARED-003), 조회 날짜 |
| Output | 현재 Goal, 날짜 D의 적용 Goal, Goal Change 이력 |
| Failure / Exception | 범위 밖 → `INVALID_CALORIE_GOAL` |
| Dependencies | EBR-SHARED-001, 003 |
| Rules | ① 1,000 이상 5,000 이하 정수 (BR-USER-001, WA-31). ② 새 Account 기본값 2,000 (BR-USER-002, WA-11). 기본값 복원 = 2,000으로 변경. ③ 변경은 변경한 현지 날짜부터 적용, 이전 날짜는 당시 값 유지, 같은 날 여러 번 변경하면 마지막 값, Account 생성일 이전 날짜는 첫 값 (BR-USER-003, WA-43). ④ 이력은 날짜 중복 없이 1개 이상. ⑤ 같은 값 재저장은 결과가 같다(멱등, 이력 추가 없음). |
| Events | DailyCalorieGoalChanged(EV-10), AccountDataPurged(EV-07, 삭제 시) |
| Related Requirements | FR-USER-001, FR-USER-002, FR-INTAKE-002, FR-INTAKE-008 |
| Related Use Cases | UC-USER-001, UC-INTAKE-001, UC-INTAKE-002 |
| Related Scenarios | SCN-COM-USER-001, SCN-ERR-USER-001 |
| Priority | Must |
| Acceptance Criteria | ① 999 → `INVALID_CALORIE_GOAL`. ② 12/10에 1,800으로 변경 → 12/09 적용값 2,000, 12/10 적용값 1,800. ③ 같은 날 1,800 → 1,700 변경 → 그날 1,700, 이력 1건. ④ 같은 값 재저장 → Event 없음. |

## EBR-PROFILE-101 Goal 입력 사전 검증 (mobile)

| 항목 | 내용 |
|---|---|
| Layer | EBR |
| Application / Module | mobile / profile |
| Description | Goal 입력 화면에서 범위(1,000 ~ 5,000 정수)를 미리 확인한다. 최종 판정은 Server. |
| Actor / Permission | User |
| Input | 입력 문자열 |
| Output | 정수 Goal 또는 필드 오류 |
| Failure / Exception | `INVALID_CALORIE_GOAL` |
| Dependencies | Dart 표준만 |
| Rules | EBR-PROFILE-001 ①과 같은 값. 숫자가 아니면 같은 오류. |
| Related Requirements | FR-USER-001 |
| Related Use Cases | UC-USER-001 |
| Related Scenarios | SCN-ERR-USER-001 |
| Priority | Must |
| Acceptance Criteria | ① "5001" → 오류. ② "1500" → 1500. ③ "abc" → 오류. |
