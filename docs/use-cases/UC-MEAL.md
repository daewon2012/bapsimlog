# MEAL Use Cases

- 작성 : TASK-00000002 (2026-12-12)
- 공통 규칙·Actor 정의 : [overview.md](overview.md)
- 근거 : SRC-01, SRC-04, CAP-02 ~ CAP-04, F-04 ~ F-09, D-03, WA-08, WA-09, WA-14, WA-16, RC-01 ~ RC-04, RC-09, RC-10, RC-12
- Food Recognition은 Server System을 거쳐 외부 AI Food Recognition Service로 수행한다 (A-05, WA-09). Mobile App은 AI Food Recognition Service를 직접 호출하지 않는다.

## Use Case 목록
| Use Case ID | Use Case Name | Actor | Goal |
|-------------|---------------|-------|------|
| UC-MEAL-001 | Meal Recording | User | 먹은 식사를 Meal Photo(또는 Manual Entry)로 Calorie·Macro와 함께 기록한다. |
| UC-MEAL-002 | Meal Record Detail View | User | 저장된 Meal Record의 사진·Food Item·Calorie·Macro를 확인한다. |
| UC-MEAL-003 | Meal Record Correction | User | 저장된 Meal Record의 Food Item·양·식사 일시를 바로잡는다. |
| UC-MEAL-004 | Meal Record Deletion | User | 잘못 기록한 Meal Record를 없앤다. |

```mermaid
stateDiagram-v2
    [*] --> 촬영됨: Meal Photo 촬영 (UC-MEAL-001)
    촬영됨 --> 인식중: Food Recognition 요청
    인식중 --> 결과확인: Recognition Result 수신
    인식중 --> 인식실패: 음식 아님 / AI 오류
    인식실패 --> 인식중: 재촬영
    인식실패 --> 결과확인: Manual Entry (WA-08)
    결과확인 --> 결과확인: Food Item 수정 → 재계산 (WA-08)
    결과확인 --> 저장됨: User 저장 확인
    결과확인 --> [*]: 취소 (기록 없음)
    저장됨 --> 저장됨: UC-MEAL-003 Correction
    저장됨 --> [*]: UC-MEAL-004 Deletion
```

## 상세 Use Cases

### UC-MEAL-001 Meal Recording

**Use Case ID:** UC-MEAL-001
**Use Case Name:** Meal Recording

**Actor:** User
**Secondary Actor:** AI Food Recognition Service

**Goal:** User가 식사 때 Meal Photo를 찍는 것만으로 먹은 Food Item과 Calorie·Macro를 Meal Record로 남겨 Daily Intake에 반영한다 (SRC-01, SRC-04, D-03).

**Preconditions:**
- User가 로그인 상태이다 (UC-AUTH-010).
- 기기가 Network에 연결되어 있다 (WA-05, CR-03).
- User의 오늘 Food Recognition 요청 수가 하루 횟수 제한(기본 30회, WA-14) 미만이다.

**Trigger:** User가 식사 기록(촬영)을 시작한다. S1 Style에서는 홈의 촬영 동작으로 시작한다.

**Main Flow:**
1. User가 식사 기록을 시작한다.
2. System이 카메라를 연다.
3. User가 Meal을 촬영한다.
4. System이 Meal Photo를 확인용으로 보여 주고, User가 사용을 확정한다.
5. System이 Meal Photo를 Server System으로 보낸다.
6. Server System이 하루 횟수 제한을 확인하고 AI Food Recognition Service에 Food Recognition을 요청한다.
7. AI Food Recognition Service가 Food Item 목록(여러 개 가능, RC-02), 추정 양, Calorie, Macro를 반환한다.
8. Server System이 Recognition Result를 정리해 반환한다 (Food Item별 값과 합계).
9. System이 Recognition Result를 보여 준다. 값이 추정값임을 함께 표시한다 (RC-09, CR-04).
10. User가 Recognition Result를 확인하고 저장한다.
11. Server System이 Meal Photo, 식사 일시(촬영 시각 기준), Recognition Result, 총 Calorie·Macro로 Meal Record를 저장한다 (WA-16).
12. System이 저장 완료를 알리고 해당 날짜의 Daily Intake에 반영된 결과를 보여 준다 (UC-INTAKE-001).

**Alternative Flow:**
- A1. 저장된 사진(앨범)에서 선택 — 확인 필요: Q-20 → 작업 가정 WA-21 적용 (RC-01, F-05 미확정)
  - 2a. User가 촬영 대신 기기에 저장된 사진을 선택한다.
  - 2b. 식사 일시의 기준(사진 촬영 시각 / User 지정)은 TBD (Q-20 → WA-21). Main Flow 4번으로 진행한다.
- A2. Recognition Result 수정 (WA-08, RC-03)
  - 10a. User가 Food Item의 종류 또는 양을 수정한다.
  - 10b. Server System이 수정된 Food Item의 Calorie·Macro를 다시 계산한다 (종류 변경 시 AI Food Recognition Service 텍스트 추정 사용, WA-08·WA-09. 양만 바뀌면 비례 계산 여부는 설계 단계에서 결정).
  - 10c. System이 갱신된 Recognition Result를 보여 준다. Main Flow 10번으로 돌아간다.
- A3. Food Item 추가·삭제
  - 10a. User가 인식되지 않은 Food Item을 Manual Entry로 추가하거나, 잘못 인식된 Food Item을 제외한다.
  - 10b. Server System이 합계를 다시 계산한다. Main Flow 10번으로 돌아간다.
  - 확인 필요: WA-08은 "종류·양 수정"만 명시한다. 추가·삭제 포함 여부는 Q-19에서 함께 확인한다.
- A4. 인식 실패 후 Manual Entry (WA-08, RC-04)
  - E2 또는 E3에서 User가 텍스트 입력을 선택한다.
  - 음식 이름·양을 입력하면 Server System이 AI Food Recognition Service에 텍스트 기반 추정을 요청하고 Main Flow 8번으로 진행한다. 이때 Meal Photo는 Meal Record에 함께 저장한다.
- A5. 사진 없이 Manual Entry (GLOSSARY "User가 원할 때")
  - 1a. User가 촬영하지 않고 텍스트 입력을 선택한다.
  - 1b. 음식 이름·양을 입력하고 Main Flow 6번(텍스트 추정)으로 진행한다. Meal Record에는 Meal Photo가 없다.
- A6. 저장 전 취소
  - 4a~10a. User가 기록을 취소한다. Meal Record는 만들어지지 않는다. 이미 보낸 Meal Photo의 처리(즉시 삭제)는 설계 단계에서 확정한다.
- A7. 다시 촬영
  - 4a. User가 다시 촬영을 선택한다. Main Flow 2번으로 돌아간다 (Food Recognition 요청 전이므로 횟수에 포함하지 않는다).
- A8. Alternative Flow - Android / iOS
  - 2a. 카메라 권한을 처음 요청할 때 OS별 권한 요청 방식을 따른다 (iOS: 사용 목적 문구 필요). 업무 흐름은 같다 (CR-07).
- A9. Direct Entry — AI 없이 직접 입력 (WA-39, FR-MEAL-020)
  - E3 또는 E5에서 User가 직접 입력을 선택한다.
  - User가 Food Item별 음식 이름·Calorie(kcal, 필수)와 Macro(g, 선택)를 입력한다. System이 입력을 검증한다 (E6).
  - AI Food Recognition Service를 호출하지 않으며 Recognition Limit에 포함하지 않는다 (WA-39).
  - 사진 흐름에서 진입했으면 확정한 Meal Photo를 Meal Record에 함께 저장한다 (AS-08). 입력하지 않은 Macro는 "입력 없음"으로 둔다.
  - Main Flow 10번(저장)으로 진행한다. 저장된 값은 추정값이 아니라 User 입력값으로 구분해 표시한다 (CR-04 예외).

**Exception Flow:**
- E1. 카메라 권한 거부 (권한 부족)
  - 2a. User가 카메라 권한을 허용하지 않았다.
  - 2b. System이 권한이 필요한 이유와 설정 이동 방법을 안내하고, Manual Entry(A5)를 제공한다. 데이터 변경 없음.
- E2. 음식이 아닌 사진 / 인식 실패 (RC-04)
  - 7a. AI Food Recognition Service가 음식을 찾지 못했다.
  - 7b. System이 인식하지 못했음을 안내하고 다시 촬영(Main Flow 2번) 또는 Manual Entry(A4)를 제공한다. Meal Record는 만들지 않는다. 이 요청은 AI를 호출했으므로 횟수에 포함한다 (WA-25).
- E3. AI Food Recognition Service 오류·응답 지연 (외부 시스템 오류)
  - 6a~7a. 오류가 발생하거나 응답 시간 기준(TBD, RC-10)을 넘는다.
  - 7b. System이 일시적 오류를 안내하고 재시도, Manual Entry(A4) 또는 Direct Entry(A9)를 제공한다. Meal Record는 만들지 않는다.
- E4. Meal Photo 전송 실패 / Network 단절 (통신 오류)
  - 5a. System이 전송 실패를 안내하고 재시도를 제공한다 (CR-03). Offline 보관은 하지 않는다 (WA-05).
- E5. 하루 Food Recognition 횟수 초과 (WA-14)
  - 6a. User의 오늘 요청 수가 제한에 도달했다.
  - 6b. System이 오늘 더 이상 AI 인식을 할 수 없음을 안내하고 Direct Entry(A9)를 제공한다. Manual Entry도 AI를 호출하므로 같은 제한을 적용한다 (WA-25). AI 인식은 다음 날 가능.
- E6. 잘못된 입력 (Manual Entry·수정 시 빈 음식 이름, 0 이하 또는 비정상적인 양. Direct Entry 시 Calorie 누락·비정상 값)
  - System이 잘못된 항목을 표시하고 다시 입력받는다. 데이터 변경 없음.
- E7. Meal Record 저장 실패 (저장 실패)
  - 11a. Server System이 저장하지 못했다.
  - 11b. System이 실패를 안내하고 저장 재시도를 제공한다. 재시도 시 Food Recognition을 다시 요청하지 않는다. Meal Record는 만들어지지 않는다.

**Postconditions:**
- Success: User의 Meal Record(Meal Photo, 식사 일시, Food Item 목록, 총 Calorie·Macro)가 저장되어 있고, 해당 날짜 Daily Intake와 해당 월 Monthly Eating Habit에 반영된다. Food Recognition 요청 수가 증가한다.
- Failure: Meal Record가 만들어지지 않는다. 기존 Meal Record는 변경되지 않는다.

**TBD:**
- 인식 응답 시간 기준 (RC-10), 외부 AI 전송에 대한 개인정보 동의 (RC-12, 보안 정책 TASK-00000006)
- Meal Photo 크기·형식 제한 (설계 단계)
- 식사 구분(아침·점심·저녁·간식) 입력 여부는 원문·WA에 정의가 없다. 식사 시간대는 식사 일시로 판단한다 (WA-07).

**Related Requirements:** TBD — 근거: SRC-01, SRC-04, F-04 ~ F-08, D-03, WA-08, WA-09, WA-14, WA-16, RC-01 ~ RC-04, RC-09, RC-10, RC-12
**Related APIs:** TBD - 기능 설계 단계(TASK-00000008)의 IA 설계에서 정의
**Related Screens:** TBD - Screen Definition 단계에서 정의

```mermaid
sequenceDiagram
    actor U as User
    participant APP as S1 App
    participant SRV as Server System
    participant AI as AI Food Recognition Service
    U->>APP: 식사 기록 시작, Meal 촬영
    APP->>SRV: Meal Photo 전송
    SRV->>SRV: 인증·하루 횟수 제한 확인 (UC-AUTH-010, WA-14)
    SRV->>AI: Food Recognition 요청
    AI-->>SRV: Food Item·양·Calorie·Macro
    SRV-->>APP: Recognition Result (추정값)
    opt Food Item 수정 (WA-08)
        U->>APP: 종류·양 수정
        APP->>SRV: 재계산 요청
        SRV-->>APP: 갱신된 Recognition Result
    end
    U->>APP: 저장
    APP->>SRV: Meal Record 저장 요청
    SRV-->>APP: 저장 완료
    APP-->>U: Daily Intake 반영 결과
```

---

### UC-MEAL-002 Meal Record Detail View

**Use Case ID:** UC-MEAL-002
**Use Case Name:** Meal Record Detail View

**Actor:** User

**Goal:** User가 이전에 기록한 식사의 Meal Photo, Food Item, Calorie·Macro, 식사 일시를 다시 확인한다.

**Preconditions:**
- User가 로그인 상태이다 (UC-AUTH-010).
- 확인할 Meal Record가 있다.

**Trigger:** User가 Daily Intake(UC-INTAKE-001) 또는 Monthly Eating Habit 달력(UC-INTAKE-002)에서 Meal Record 하나를 선택한다.

**Main Flow:**
1. User가 Meal Record 하나를 선택한다.
2. Server System이 해당 Meal Record가 User 본인 것인지 확인하고 내용을 반환한다 (CR-02).
3. System이 Meal Photo, 식사 일시, Food Item별 양·Calorie·Macro, 합계를 보여 준다. 추정값임을 표시한다 (CR-04).
4. User가 내용을 확인한다.

**Alternative Flow:**
- A1. 수정으로 이동
  - 4a. User가 수정을 선택한다. UC-MEAL-003으로 진행한다.
- A2. 삭제로 이동
  - 4a. User가 삭제를 선택한다. UC-MEAL-004로 진행한다.
- A3. Meal Photo가 없는 Meal Record (UC-MEAL-001 A5)
  - 3a. System이 사진 없이 Food Item과 값만 보여 준다.

**Exception Flow:**
- E1. 대상 없음 (이미 삭제된 Meal Record)
  - 2a. Meal Record가 없다.
  - 2b. System이 기록을 찾을 수 없다고 안내하고 이전 화면 목록을 새로 고친다.
- E2. 다른 User의 Meal Record 요청 (권한 부족)
  - 2a. Server System이 요청을 거부하고 E1과 같은 안내를 보여 준다 (UC-AUTH-010 E2).
- E3. Meal Photo를 불러오지 못함
  - 3a. System이 사진 자리에 불러오기 실패를 표시하고 나머지 값은 보여 준다. 재시도 가능.
- E4. Network 단절 — CR-03.

**Postconditions:**
- Success: Meal Record 내용이 표시된다. 데이터 변경 없음.
- Failure: 데이터 변경 없음.

**Related Requirements:** TBD — 근거: SRC-01, F-09(조회)
**Related APIs:** TBD - 기능 설계 단계(TASK-00000008)의 IA 설계에서 정의
**Related Screens:** TBD - Screen Definition 단계에서 정의

---

### UC-MEAL-003 Meal Record Correction

**Use Case ID:** UC-MEAL-003
**Use Case Name:** Meal Record Correction

**Actor:** User
**Secondary Actor:** AI Food Recognition Service (Food Item 종류 변경 시 재추정)

**Goal:** 저장 후 잘못된 점을 발견한 User가 Meal Record의 Food Item·양·식사 일시를 바로잡아 Daily Intake를 정확하게 유지한다.

> 잠정 Use Case: WA-08은 Recognition Result 수정을 허용하지만, 저장된 Meal Record의 수정 허용은 명시하지 않는다. 확인 필요: Q-19 → 작업 가정 WA-20 적용

**Preconditions:**
- User가 로그인 상태이다 (UC-AUTH-010).
- 수정할 Meal Record가 있고 User 본인 것이다 (CR-02).

**Trigger:** User가 Meal Record 상세(UC-MEAL-002)에서 수정을 선택한다.

**Main Flow:**
1. User가 수정을 선택한다.
2. System이 현재 Food Item 목록, 양, 식사 일시를 수정 가능한 상태로 보여 준다.
3. User가 Food Item의 종류 또는 양을 수정한다.
4. Server System이 수정된 Food Item의 Calorie·Macro를 다시 계산한다 (UC-MEAL-001 A2와 같은 방식).
5. System이 갱신된 값과 합계를 보여 준다.
6. User가 저장한다.
7. Server System이 Meal Record를 갱신한다.
8. System이 갱신 완료를 알리고 Daily Intake·Monthly Eating Habit에 반영한다.

**Alternative Flow:**
- A1. 식사 일시 수정 — 확인 필요: Q-20 → 작업 가정 WA-21 적용
  - 3a. User가 식사 일시를 바꾼다(다른 날짜로 바꾸면 두 날짜의 Daily Intake가 모두 바뀐다).
  - 3b. Main Flow 6번으로 진행한다.
- A2. 수정 취소
  - 6a. User가 취소한다. Meal Record는 변경되지 않는다.

**Exception Flow:**
- E1. 재계산 실패 (AI Food Recognition Service 오류, 하루 횟수 초과 WA-14)
  - 4a. System이 재계산하지 못했음을 안내하고 재시도 또는 취소를 제공한다. Meal Record는 변경되지 않는다.
- E2. 상태 충돌 (수정 중 다른 기기에서 해당 Meal Record가 삭제·수정됨)
  - 7a. Server System이 변경 충돌을 감지한다.
  - 7b. System이 최신 내용을 다시 불러오도록 안내한다. 이번 수정은 저장되지 않는다.
- E3. 잘못된 입력 — UC-MEAL-001 E6과 같다.
- E4. 저장 실패 / Network 단절 — 재시도 제공 (CR-03). 기존 값 유지.

**Postconditions:**
- Success: Meal Record가 수정된 Food Item·값·일시로 갱신되어 있다. Meal Photo는 바뀌지 않는다.
- Failure: Meal Record는 수정 전 상태를 유지한다.

**Related Requirements:** TBD — 근거: WA-08, RC-03 (확인 필요: Q-19 → 작업 가정 WA-20 적용)
**Related APIs:** TBD - 기능 설계 단계(TASK-00000008)의 IA 설계에서 정의
**Related Screens:** TBD - Screen Definition 단계에서 정의

---

### UC-MEAL-004 Meal Record Deletion

**Use Case ID:** UC-MEAL-004
**Use Case Name:** Meal Record Deletion

**Actor:** User

**Goal:** 잘못 기록했거나 중복으로 기록한 식사를 없애 Daily Intake가 실제 섭취와 맞게 한다.

> 잠정 Use Case: F-09의 삭제는 추론 항목이다 (actors-and-capabilities.md). 확인 필요: Q-19 → 작업 가정 WA-20 적용

**Preconditions:**
- User가 로그인 상태이다 (UC-AUTH-010).
- 삭제할 Meal Record가 있고 User 본인 것이다 (CR-02).

**Trigger:** User가 Meal Record 상세(UC-MEAL-002)에서 삭제를 선택한다.

**Main Flow:**
1. User가 삭제를 선택한다.
2. System이 삭제하면 복구할 수 없음을 안내하고 확인을 요청한다.
3. User가 확인한다.
4. Server System이 Meal Record와 연결된 Meal Photo를 삭제한다 (WA-16).
5. System이 삭제 완료를 알리고 Daily Intake·Monthly Eating Habit에서 해당 값을 뺀 결과를 보여 준다.

**Alternative Flow:**
- A1. 확인 단계에서 취소
  - 3a. User가 취소한다. 데이터 변경 없음.

**Exception Flow:**
- E1. 대상 없음 (이미 삭제됨)
  - 4a. Server System이 Meal Record를 찾지 못한다.
  - 4b. System은 이미 삭제된 것으로 보고 목록을 새로 고친다.
- E2. 삭제 실패 / Network 단절
  - 4a. System이 실패를 안내하고 재시도를 제공한다 (CR-03). Meal Record는 유지된다.

**Postconditions:**
- Success: Meal Record와 Meal Photo가 남아 있지 않고 Daily Intake 합계에서 빠져 있다.
- Failure: Meal Record가 유지된다.

**Related Requirements:** TBD — 근거: F-09(삭제, 추론), WA-16 (확인 필요: Q-19 → 작업 가정 WA-20 적용)
**Related APIs:** TBD - 기능 설계 단계(TASK-00000008)의 IA 설계에서 정의
**Related Screens:** TBD - Screen Definition 단계에서 정의
