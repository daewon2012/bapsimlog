# INTAKE Use Cases

- 작성 : TASK-00000002 (2026-12-12)
- 공통 규칙·Actor 정의 : [overview.md](overview.md)
- 근거 : SRC-01, SRC-05, CAP-05, CAP-06, F-10, F-11, D-03, WA-07, WA-11, RC-05, RC-06
- 하루(날짜) 경계는 CR-05(잠정, Q-21 → WA-22)를 따른다.

## Use Case 목록
| Use Case ID | Use Case Name | Actor | Goal |
|-------------|---------------|-------|------|
| UC-INTAKE-001 | Daily Intake Review | User | 하루 동안 먹은 Calorie·Macro를 Daily Calorie Goal과 비교해 확인한다. |
| UC-INTAKE-002 | Monthly Eating Habit Review | User | 한 달 동안의 식생활 습관을 확인한다. |

```mermaid
flowchart LR
    MR["Meal Record<br/>(UC-MEAL-001 ~ 004)"] --> DI["Daily Intake<br/>날짜별 Calorie·Macro 합계"]
    GOAL["Daily Calorie Goal<br/>(UC-USER-001, WA-11)"] --> DI
    DI --> MEH["Monthly Eating Habit<br/>(WA-07)"]
    MR --> MEH
```

## 상세 Use Cases

### UC-INTAKE-001 Daily Intake Review

**Use Case ID:** UC-INTAKE-001
**Use Case Name:** Daily Intake Review

**Actor:** User

**Goal:** User가 하루 동안 얼마나 먹었는지 Calorie와 Macro로 파악하고, Daily Calorie Goal 대비 남은 양을 알아 식사량을 관리한다 (SRC-01, RC-05).

**Preconditions:**
- User가 로그인 상태이다 (UC-AUTH-010).

**Trigger:** User가 App을 열거나(홈), 기록 저장 후 결과 화면으로 돌아오거나, 특정 날짜의 Daily Intake를 요청한다.

**Main Flow:**
1. User가 오늘의 Daily Intake를 요청한다 (App 시작 시 홈).
2. Server System이 오늘 날짜의 User Meal Record를 모아 Daily Intake(총 Calorie, Macro 합계)를 계산한다.
3. System이 Daily Calorie Goal 대비 Daily Intake(섭취량·남은 Calorie 또는 초과량)를 보여 준다 (WA-11).
4. System이 Macro(탄수화물·단백질·지방) 합계를 보여 준다 (D-03).
5. System이 오늘의 Meal Record 목록을 식사 일시 순으로 보여 준다 (Meal Photo 미리보기, Calorie).
6. User가 현황을 확인한다.

**Alternative Flow:**
- A1. 다른 날짜 확인
  - 1a. User가 이전·다음 날짜 또는 특정 날짜를 선택한다(UC-INTAKE-002 달력에서 선택 포함).
  - 1b. Main Flow 2번을 선택한 날짜로 수행한다. 미래 날짜 선택 허용 여부는 Screen 단계에서 결정.
- A2. Meal Record 선택
  - 6a. User가 목록의 Meal Record를 선택한다. UC-MEAL-002로 진행한다.
- A3. 식사 기록 시작
  - 6a. User가 촬영을 시작한다. UC-MEAL-001로 진행한다 (S1 Camera-first: 홈의 핵심 동작).
- A4. 기록이 없는 날
  - 2a. 해당 날짜에 Meal Record가 없다.
  - 2b. System이 Daily Intake 0 kcal과 Daily Calorie Goal을 보여 주고, 첫 식사 촬영(UC-MEAL-001)을 안내한다.
- A5. 목표 초과
  - 3a. Daily Intake가 Daily Calorie Goal을 넘었다.
  - 3b. System이 초과량을 표시한다 (표현 방식은 Screen 단계).

**Exception Flow:**
- E1. Network 단절 / Server System 오류
  - 2a. System이 현황을 불러오지 못했음을 안내하고 재시도를 제공한다 (CR-03). 데이터 변경 없음.

**Postconditions:**
- Success: 선택한 날짜의 Daily Intake, Daily Calorie Goal 대비 결과, Macro, Meal Record 목록이 표시된다. 데이터 변경 없음.
- Failure: 데이터 변경 없음.

**Related Requirements:** TBD — 근거: SRC-01, F-10, D-03, WA-11, RC-05
**Related APIs:** TBD - 기능 설계 단계(TASK-00000008)의 IA 설계에서 정의
**Related Screens:** TBD - Screen Definition 단계에서 정의

---

### UC-INTAKE-002 Monthly Eating Habit Review

**Use Case ID:** UC-INTAKE-002
**Use Case Name:** Monthly Eating Habit Review

**Actor:** User

**Goal:** User가 한 달 동안의 식사 기록을 모아 자신의 식생활 습관(얼마나·언제·어떤 균형으로 먹는지)을 확인하고 돌아본다 (SRC-05).

**Preconditions:**
- User가 로그인 상태이다 (UC-AUTH-010).

**Trigger:** User가 한 달 식생활 습관 확인을 요청한다.

**Main Flow:**
1. User가 이번 달 Monthly Eating Habit을 요청한다.
2. Server System이 해당 월의 User Meal Record와 날짜별 Daily Intake를 모은다.
3. System이 다음 내용을 보여 준다 (WA-07):
   - 날짜별 Daily Intake 추이
   - Daily Calorie Goal 달성 일수 (판정 기준 TBD: 목표 이하 / 목표 ±범위)
   - 월간 Macro 균형 (탄수화물·단백질·지방 비율, D-03)
   - 식사 기록 달력 (Meal Record가 있는 날짜 표시)
   - 식사 시간대 분포 (식사 일시 기준)
4. User가 내용을 확인한다.

**Alternative Flow:**
- A1. 다른 달 확인
  - 1a. User가 이전·다음 달을 선택한다. Main Flow 2번을 선택한 달로 수행한다.
- A2. 달력에서 날짜 선택
  - 4a. User가 달력의 날짜를 선택한다.
  - 4b. System이 해당 날짜의 Daily Intake와 Meal Record 목록을 보여 준다 (UC-INTAKE-001 A1).
- A3. 진행 중인 달
  - 2a. 이번 달은 오늘까지의 기록만 집계한다. 기록이 없는 지난 날짜는 "기록 없음"으로 표시하고 달성 일수 판정에서 제외한다 (판정 규칙 확정은 요구사항 정의 단계).

**Exception Flow:**
- E1. 해당 월에 Meal Record가 없음
  - 2a. System이 기록이 없음을 안내하고 식사 기록(UC-MEAL-001)을 안내한다. 데이터 변경 없음.
- E2. Network 단절 / Server System 오류
  - 2a. System이 불러오지 못했음을 안내하고 재시도를 제공한다 (CR-03).

**Postconditions:**
- Success: 선택한 월의 Monthly Eating Habit이 표시된다. 데이터 변경 없음.
- Failure: 데이터 변경 없음.

**확인 필요:**
- WA-07은 Q-07 답변 전 작업 가정이다. 답변이 다르면 Main Flow 3번을 수정한다.
- Daily Calorie Goal 변경 이력 반영 방식 (UC-USER-001 확인 필요 항목).

**Related Requirements:** TBD — 근거: SRC-05, F-11, D-03, WA-07, RC-06
**Related APIs:** TBD - 기능 설계 단계(TASK-00000008)의 IA 설계에서 정의
**Related Screens:** TBD - Screen Definition 단계에서 정의
