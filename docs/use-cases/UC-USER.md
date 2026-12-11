# USER Use Cases

- 작성 : TASK-00000002 (2026-12-12)
- 공통 규칙·Actor 정의 : [overview.md](overview.md)
- 근거 : WA-11 (Daily Calorie Goal), WA-13 (앱 내 계정 삭제), RC-05, RC-07

## Use Case 목록
| Use Case ID | Use Case Name | Actor | Goal |
|-------------|---------------|-------|------|
| UC-USER-001 | Daily Calorie Goal Setting | User | 자신의 하루 목표 Calorie를 정한다. |
| UC-USER-002 | Account Deletion | User | Account와 모든 식사 데이터를 삭제한다. |

## 상세 Use Cases

### UC-USER-001 Daily Calorie Goal Setting

**Use Case ID:** UC-USER-001
**Use Case Name:** Daily Calorie Goal Setting

**Actor:** User

**Goal:** User가 자신에게 맞는 Daily Calorie Goal을 정해 Daily Intake를 목표와 비교할 수 있게 한다 (WA-11).

**Preconditions:**
- User가 로그인 상태이다 (UC-AUTH-010).
- Account에는 Daily Calorie Goal이 있다 (가입 시 기본값 2,000 kcal, WA-11).

**Trigger:** User가 Daily Calorie Goal 변경을 요청한다.

**Main Flow:**
1. User가 Daily Calorie Goal 변경을 요청한다.
2. System이 현재 Daily Calorie Goal을 보여 준다.
3. User가 새 값(kcal)을 입력한다.
4. System이 값이 허용 범위(TBD, 요구사항 정의 단계)인지 검증한다.
5. Server System이 새 Daily Calorie Goal을 저장한다.
6. System이 변경 완료를 안내하고 Daily Intake에 새 목표를 반영한다 (UC-INTAKE-001).

**Alternative Flow:**
- A1. 기본값으로 되돌리기
  - 3a. User가 기본값(2,000 kcal)을 선택한다. Main Flow 5번으로 진행한다.
- A2. 변경 취소
  - 3a. User가 취소한다. 기존 값이 유지된다.

**Exception Flow:**
- E1. 잘못된 입력 (숫자 아님, 허용 범위 밖)
  - 4a. 검증에 실패한다.
  - 4b. System이 허용 범위를 안내하고 다시 입력받는다. 데이터 변경 없음.
- E2. 저장 실패 / Network 단절
  - 5a. System이 실패를 안내하고 재시도를 제공한다 (CR-03). 기존 값 유지.

**Postconditions:**
- Success: Account의 Daily Calorie Goal이 새 값이다.
- Failure: 기존 Daily Calorie Goal이 유지된다.

**확인 필요:**
- 목표 변경이 과거 날짜의 목표 달성 판정(UC-INTAKE-002 달성 일수)에도 적용되는지(날짜별 목표 이력 보관 여부)는 TBD. 도메인 분석(TASK-00000005)에서 결정한다.

**Related Requirements:** TBD — 근거: WA-11, RC-05, G-02
**Related APIs:** TBD - 기능 설계 단계(TASK-00000008)의 IA 설계에서 정의
**Related Screens:** TBD - Screen Definition 단계에서 정의

---

### UC-USER-002 Account Deletion

**Use Case ID:** UC-USER-002
**Use Case Name:** Account Deletion

**Actor:** User
**Secondary Actor:** SNS Identity Provider (SNS Login 연결 해제가 필요한 경우)

**Goal:** User가 더 이상 서비스를 사용하지 않을 때, 앱 안에서 Account와 자신의 Meal Record·Meal Photo를 모두 삭제한다 (WA-13, RC-07).

**Preconditions:**
- User가 로그인 상태이다 (UC-AUTH-010).
- 기기가 Network에 연결되어 있다.

**Trigger:** User가 계정 삭제를 요청한다.

**Main Flow:**
1. User가 계정 삭제를 요청한다.
2. System이 삭제되는 데이터(Account, 모든 Meal Record, Meal Photo, Daily Calorie Goal)와 복구할 수 없음을 안내한다.
3. User가 삭제를 최종 확인한다.
4. Server System이 User의 Meal Record와 Meal Photo를 삭제한다 (WA-13, WA-16).
5. Server System이 연결된 SNS Login의 연결 해제를 SNS Identity Provider에 요청한다 (Apple 로그인 Token 해지 등 필요 범위는 TBD, 보안 정책).
6. Server System이 Account를 삭제하고 모든 로그인 상태를 무효로 한다.
7. System이 기기의 로그인 정보와 User 데이터를 지운다.
8. System이 삭제 완료를 안내하고 로그인 화면을 보여 준다.

**Alternative Flow:**
- A1. 확인 단계에서 취소
  - 3a. User가 취소한다. 데이터 변경 없음.
- A2. 재인증 요구 (정책 TBD, 보안 정책)
  - 3a. 로그인한 지 오래되었으면 System이 다시 인증(UC-AUTH-001 / 003)을 요청한 후 Main Flow 4번으로 진행한다.

**Exception Flow:**
- E1. SNS Identity Provider 연결 해제 실패
  - 5a. 연결 해제 요청이 실패한다.
  - 5b. Server System은 Account 삭제를 계속 진행하고, 연결 해제를 다시 시도하거나 Operator가 확인할 수 있도록 기록한다 (처리 방식 TBD).
- E2. 저장소 삭제 실패
  - 4a. 일부 데이터 삭제에 실패한다.
  - 4b. System이 삭제가 완료되지 않았음을 안내하고 재시도를 제공한다. 부분 삭제 상태의 처리(재시도·Operator 확인)는 TBD.
- E3. Network 단절 — CR-03. 삭제는 시작되지 않는다.

**Postconditions:**
- Success: Account, Meal Record, Meal Photo, Daily Calorie Goal이 Server System에 남아 있지 않다. 같은 SNS 계정·Email로 다시 가입하면 새 Account가 만들어진다.
- Failure: Account와 데이터가 유지되거나(E3, A1), 삭제 재시도가 필요한 상태로 남는다(E2).

**확인 필요:**
- 삭제 데이터의 법적 보관 의무·Backup 데이터 삭제 시점은 보안 정책(TASK-00000006)에서 확인한다.
- WA-13의 근거 질문 Q-16은 아직 답변 대기 중이다.

**Related Requirements:** TBD — 근거: WA-13, RC-07, S-15
**Related APIs:** TBD - 기능 설계 단계(TASK-00000008)의 IA 설계에서 정의
**Related Screens:** TBD - Screen Definition 단계에서 정의
