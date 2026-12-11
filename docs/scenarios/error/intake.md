# Failure Scenario — INTAKE (하루·한 달 현황)

- 작성 : TASK-00000003 (2026-12-12)
- 조회 실패(Network·Server 오류)는 [SCN-ERR-NETWORK-001](network.md), [SCN-ERR-SYSTEM-001](system.md)을 따른다. 이 문서는 현황에만 해당하는 예외를 다룬다.

---

## SCN-ERR-INTAKE-001 오래된 현황 표시

| 항목 | 내용 |
|---|---|
| Related Scenario / Use Case | SCN-COM-INTAKE-001·002, SCN-MOBILE-INTAKE-001 / UC-INTAKE-001, UC-INTAKE-002 |
| Failure Type | State Conflict, Concurrent Request |
| Condition | 다른 기기에서 Meal Record를 저장·수정·삭제했거나 Daily Calorie Goal을 바꾼 뒤, 이 기기가 이전에 불러온 현황을 계속 표시 (여러 기기 동시 로그인 허용, WA-28) |
| Detection | 해당 시점에는 감지하지 않는다. 다음 조회·Foreground 복귀 시 갱신 |
| Expected Behavior | 이 기기에서 변경한 경우 즉시 다시 조회한다 (SCN-COM-MEAL-001 10번 등). 다른 기기 변경은 다음 조회 시 반영 |
| User Notification | 없음. 수동 새로 고침 제공 여부는 Screen 단계 |
| Final State | 다음 조회 후 최신 현황 |

## SCN-ERR-INTAKE-002 기기 시간대 변경 (해외 이동 등)

| 항목 | 내용 |
|---|---|
| Related Scenario / Use Case | SCN-COM-INTAKE-001, SCN-MOBILE-INTAKE-001, SCN-COM-MEAL-001 9번 / CR-05 |
| Failure Type | State Conflict |
| Condition | User가 다른 시간대로 이동해 기기 시간대가 바뀜 |
| Detection | S1 App이 Foreground 복귀·요청 시 기기 시간대 확인 |
| Expected Behavior | 하루 경계는 User 기기 시간대 00:00 기준 (WA-22). 새로 저장하는 Meal Record는 UTC 일시와 새 시간대를 함께 저장한다. 이미 저장된 Meal Record를 어느 시간대 기준 날짜로 집계할지(저장 당시 시간대 / 현재 시간대)는 TBD (TASK-00000005) |
| User Notification | 없음 (식사 일시는 해당 기록의 시간대 기준 표시 — 확정은 Screen 단계) |
| Recognition Limit | "오늘" 기준이 바뀌어 하루 횟수 계산이 바뀔 수 있음 (계산 기준 TBD, WA-14·WA-22) |
| Final State | 데이터 변경 없음 (집계 기준만 영향) |
