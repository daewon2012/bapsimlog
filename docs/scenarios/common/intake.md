# Common Scenario — INTAKE (하루·한 달 현황)

- 작성 : TASK-00000003 (2026-12-12)
- 관련 Use Case : [UC-INTAKE.md](../../use-cases/UC-INTAKE.md) (UC-INTAKE-001, 002)
- 공통 전제 : [SCN-COM-AUTH-006](authentication.md) 인증 확인 통과 (CR-01). 조회 Scenario는 데이터를 바꾸지 않는다.
- 하루 경계 : User 기기 시간대 기준 00:00 ~ 24:00. Server System은 UTC와 User 시간대(기본 Asia/Seoul)를 함께 저장해 집계한다 (WA-22).
- 집계 시점(조회 시 계산 / 사전 집계)은 Architecture 단계에서 정한다 (overview.md 1.2).

---

## SCN-COM-INTAKE-001 Daily Intake 확인 (홈)

| 항목 | 내용 |
|---|---|
| Related Use Case | UC-INTAKE-001 Daily Intake Review |
| Purpose | User가 하루 동안 먹은 Calorie·Macro를 Daily Calorie Goal과 비교해 남은 양·초과량을 파악한다 (SRC-01, RC-05, D-03, WA-11). |
| Actors | User, System |
| Preconditions | User가 로그인 상태이다. |
| Trigger | App 시작(홈 진입), 식사 기록 저장·수정·삭제 후 복귀, 또는 User의 특정 날짜 요청. |

**Main Flow**
1. User가 오늘(또는 선택한 날짜)의 Daily Intake를 요청한다.
2. Server System이 해당 날짜(User 시간대 기준, WA-22)의 User Meal Record를 모아 총 Calorie와 Macro 합계를 구한다.
3. System이 Daily Calorie Goal 대비 섭취량과 남은 Calorie(또는 초과량)를 보여 준다.
4. System이 Macro(탄수화물·단백질·지방) 합계를 보여 준다.
5. System이 해당 날짜의 Meal Record 목록을 식사 일시 순으로 보여 준다 (Meal Photo 미리보기, Calorie).
6. User가 Meal Record 선택([SCN-COM-MEAL-004](meal.md)), 식사 기록 시작([SCN-COM-MEAL-001](meal.md)), 다른 날짜 선택으로 이어 갈 수 있다.

**Alternative Flow**
- 1a. 다른 날짜: 이전·다음 날짜 또는 달력([SCN-COM-INTAKE-002](#scn-com-intake-002-monthly-eating-habit-확인))에서 선택한 날짜로 2번을 수행한다. 미래 날짜 선택 허용은 Screen 단계에서 결정.
- 2a. 기록이 없는 날: Daily Intake 0 kcal과 Daily Calorie Goal을 보여 주고 첫 식사 기록을 안내한다.
- 3a. 목표 초과: 초과량을 표시한다 (표현 방식은 Screen 단계).

| Entity | Before State | Action | After State |
|---|---|---|---|
| Meal Record, Daily Calorie Goal | 변경 없음 | 조회·집계 | 변경 없음 |

**Business Rules**
- Daily Intake = 해당 날짜 Meal Record 총 Calorie 합계 (GLOSSARY). Macro도 같은 방식으로 합산 (D-03).
- 값은 추정값임을 표시한다 (CR-04).

**Related Data** : Meal Record, Daily Calorie Goal, User 시간대

**Related Scenarios**
- Platform : [SCN-MOBILE-INTAKE-001](../mobile/intake.md) Foreground 복귀 시 날짜 경계·현황 갱신
- Failure : [SCN-ERR-NETWORK-001](../error/network.md), [SCN-ERR-SYSTEM-001](../error/system.md), [SCN-ERR-MEAL-011](../error/meal.md) 미리보기 일부 실패, [SCN-ERR-INTAKE-001](../error/intake.md) 오래된 현황, SCN-ERR-INTAKE-002 시간대 변경

---

## SCN-COM-INTAKE-002 Monthly Eating Habit 확인

| 항목 | 내용 |
|---|---|
| Related Use Case | UC-INTAKE-002 Monthly Eating Habit Review |
| Purpose | User가 한 달 Meal Record를 모아 식생활 습관(얼마나·언제·어떤 균형으로 먹는지)을 돌아본다 (SRC-05, WA-07). |
| Actors | User, System |
| Preconditions | User가 로그인 상태이다. |
| Trigger | User가 Monthly Eating Habit을 요청한다. |

**Main Flow**
1. User가 이번 달(또는 선택한 달)의 Monthly Eating Habit을 요청한다.
2. Server System이 해당 월의 User Meal Record와 날짜별 Daily Intake를 모은다.
3. System이 다음을 보여 준다 (WA-07):
   - 날짜별 Daily Intake 추이
   - Daily Calorie Goal 달성 일수 (판정 기준 TBD, TASK-00000004)
   - 월간 Macro 균형 (D-03)
   - 식사 기록 달력 (Meal Record가 있는 날짜 표시)
   - 식사 시간대 분포 (식사 일시 기준)
4. User가 달력에서 날짜를 선택하면 해당 날짜의 Daily Intake로 이동한다 ([SCN-COM-INTAKE-001](#scn-com-intake-001-daily-intake-확인-홈) 1a).

**Alternative Flow**
- 1a. 이전·다음 달 선택 시 2번을 선택한 달로 수행한다.
- 2a. 진행 중인 달은 오늘까지의 기록만 집계한다. 기록 없는 지난 날짜는 "기록 없음"으로 표시하고 달성 일수 판정에서 제외한다 (판정 규칙 확정은 TASK-00000004, UC-INTAKE-002 A3).
- 2b. 해당 월 Meal Record가 없으면 기록이 없음을 알리고 식사 기록을 안내한다 (UC-INTAKE-002 E1).

| Entity | Before State | Action | After State |
|---|---|---|---|
| Meal Record, Daily Calorie Goal | 변경 없음 | 조회·집계 | 변경 없음 |

**Business Rules**
- 과거 날짜의 달성 판정에 쓰는 Daily Calorie Goal(당시 값 / 현재 값)은 TBD (TASK-00000005, UC-USER-001).
- WA-07은 Q-07 답변 전 작업 가정이다.

**Related Scenarios** : [SCN-ERR-NETWORK-001](../error/network.md), [SCN-ERR-SYSTEM-001](../error/system.md), [SCN-ERR-INTAKE-001](../error/intake.md), SCN-ERR-INTAKE-002

---

## Failure Checklist (지침서 20절)

| 항목 | INTAKE-001 | INTAKE-002 |
|---|---|---|
| Network Failure | NETWORK-001 | NETWORK-001 |
| Authentication Failure | AUTH-011 | AUTH-011 |
| Permission Denied | AUTHZ-001 | AUTHZ-001 |
| Invalid Input | 잘못된 날짜 요청 → 오늘로 표시 (Screen 단계 확정) | 잘못된 월 → 이번 달 (Screen 단계 확정) |
| Missing Input | N/A (기본: 오늘) | N/A (기본: 이번 달) |
| Duplicate Request | N/A (조회) | N/A (조회) |
| Resource Not Found | 2a (기록 없음) | 2b (기록 없음) |
| State Conflict | INTAKE-001 (오래된 현황) | INTAKE-001 |
| Server Error | SYSTEM-001 | SYSTEM-001 |
| External API Failure | N/A | N/A |
| Timeout | NETWORK-002 | NETWORK-002 |
| Retry | User 수동 | User 수동 |
| Partial Failure | MEAL-011 (미리보기 일부 실패) | N/A |
| Concurrent Request | INTAKE-001 | INTAKE-001 |
