# Common Scenario — USER (Account 관리)

- 작성 : TASK-00000003 (2026-12-12)
- 관련 Use Case : [UC-USER.md](../../use-cases/UC-USER.md) (UC-USER-001, 002)
- 공통 전제 : 모든 Scenario는 [SCN-COM-AUTH-006](authentication.md#scn-com-auth-006-authentication-check-login-session-확인갱신) 인증 확인을 통과한 뒤 시작한다 (CR-01).

---

## SCN-COM-USER-001 Daily Calorie Goal Setting

| 항목 | 내용 |
|---|---|
| Related Use Case | UC-USER-001 Daily Calorie Goal Setting |
| Purpose | User가 자신의 Daily Calorie Goal을 정해 Daily Intake를 목표와 비교할 수 있게 한다 (WA-11). |
| Actors | User, System |
| Preconditions | User가 로그인 상태이다. Account에 Daily Calorie Goal이 있다 (가입 시 2,000 kcal, WA-11). |
| Trigger | User가 Daily Calorie Goal 변경을 요청한다. |

**Main Flow**
1. User가 Daily Calorie Goal 변경을 요청한다.
2. System이 현재 Daily Calorie Goal을 보여 준다.
3. User가 새 값(kcal) 또는 기본값(2,000 kcal) 복원을 제출한다.
4. System이 값이 숫자이고 허용 범위(TBD, TASK-00000004) 안인지 검증한다.
5. Server System이 새 Daily Calorie Goal을 저장한다.
6. System이 변경 완료를 알리고 Daily Intake 비교에 새 목표를 반영한다 ([SCN-COM-INTAKE-001](intake.md)).

**Alternative Flow**
- 3a. User가 취소하면 기존 값이 유지된다.

| Entity | Before State | Action | After State |
|---|---|---|---|
| Daily Calorie Goal | 기존 값 | 저장 | 새 값 |

**Business Rules**
- 단위는 kcal (CR-04). 기본값 2,000 kcal (WA-11).
- 목표 변경이 과거 날짜의 달성 판정에 적용되는지(날짜별 목표 이력)는 TBD (TASK-00000005).
- 같은 값 재저장은 결과가 같다 (멱등).

**Related Data** : Account, Daily Calorie Goal (이력 보관 여부 TBD)

**Related Scenarios** : [SCN-ERR-USER-001](../error/account.md) 잘못된 입력, [SCN-ERR-NETWORK-001](../error/network.md), [SCN-ERR-NETWORK-002](../error/network.md), [SCN-ERR-SYSTEM-002](../error/system.md)

---

## SCN-COM-USER-002 Account Deletion

| 항목 | 내용 |
|---|---|
| Related Use Case | UC-USER-002 Account Deletion |
| Purpose | User가 앱 안에서 Account와 모든 Meal Record·Meal Photo·Daily Calorie Goal을 삭제한다 (WA-13, RC-07, App Store 5.1.1(v)). |
| Actors | User, SNS Identity Provider (SNS Login Account인 경우), System |
| Preconditions | User가 로그인 상태이다. 기기가 Network에 연결되어 있다. |
| Trigger | User가 Account Deletion을 요청한다. |

**Main Flow**
1. User가 Account Deletion을 요청한다.
2. System이 삭제 대상(Account, 모든 Meal Record, Meal Photo, Daily Calorie Goal)과 복구할 수 없음을 안내한다.
3. User가 최종 확인한다. (오래된 로그인이면 재인증 요구 — 정책 TBD, TASK-00000006)
4. Server System이 삭제를 처리한다 ([SCN-BACKEND-USER-001](../backend/account.md)):
   1. 새 요청을 받지 않도록 Account를 삭제 처리 중으로 표시한다 (표시 방식은 설계 단계).
   2. Meal Record와 Meal Photo를 삭제한다 (WA-13, WA-16).
   3. SNS Login Account이면 SNS Identity Provider에 연결 해제를 요청한다 (Apple 로그인 Token 해지 등 범위 TBD).
   4. Account를 삭제하고 모든 Login Session을 무효로 한다.
5. System이 기기의 로그인 정보와 User 데이터를 지운다.
6. System이 삭제 완료를 안내하고 로그인 진입 상태로 돌아간다.

**Alternative Flow**
- 3a. User가 취소하면 데이터 변경이 없다.

| Entity | Before State | Action | After State |
|---|---|---|---|
| Account | 사용가능 | 삭제 | 없음 |
| Meal Record / Meal Photo | 저장됨 | 삭제 | 없음 |
| Login Session (모든 기기) | 유효 | 무효화 | 무효 |

**Business Rules**
- 삭제는 되돌릴 수 없다. 같은 SNS 계정·Email로 다시 가입하면 새 Account가 생긴다 (UC-USER-002).
- SNS 연결 해제가 실패해도 Account 삭제는 계속 진행한다 (UC-USER-002 E1). 데이터 삭제 일부 실패 시에도 Account는 삭제 상태로 전환해 로그인할 수 없게 하고, 남은 데이터(Meal Photo 파일 등)는 Server System이 재시도로 정리한다 (WA-30).
- 법적 보관 의무·Backup 데이터 삭제 시점은 TBD (TASK-00000006).

**Related Data** : Account, Login Method, Meal Record, Meal Photo, Daily Calorie Goal, Login Session, 약관 동의 기록

**Related Scenarios**
- Backend : [SCN-BACKEND-USER-001](../backend/account.md)
- Failure : [SCN-ERR-USER-002](../error/account.md) 데이터 삭제 부분 실패, SCN-ERR-USER-003 SNS 연결 해제 실패, SCN-ERR-USER-004 재인증 실패·중복 요청, [SCN-ERR-NETWORK-001](../error/network.md), [SCN-ERR-NETWORK-002](../error/network.md)

**Notes** : 4-1(삭제 처리 중 표시)은 UC-USER-002 E2의 "부분 삭제 상태" 처리를 위한 Scenario 단계이며, 상태 이름·저장 방식은 도메인 분석(TASK-00000005)에서 정한다.

---

## Failure Checklist (지침서 20절)

| 항목 | USER-001 | USER-002 |
|---|---|---|
| Network Failure | NETWORK-001 | NETWORK-001 (삭제 시작 안 됨) |
| Authentication Failure | AUTH-011 | AUTH-011, USER-004 (재인증) |
| Permission Denied | AUTHZ-001 (본인 Account만) | AUTHZ-001 |
| Invalid Input | USER-001 | N/A |
| Missing Input | USER-001 | N/A |
| Duplicate Request | 멱등 (같은 값) | USER-004 |
| Resource Not Found | AUTH-012 | AUTH-012 (이미 삭제됨) |
| State Conflict | N/A | USER-004 (삭제 처리 중) |
| Server Error | SYSTEM-001 | SYSTEM-001 |
| External API Failure | N/A | USER-003 |
| Timeout | NETWORK-002 | NETWORK-002 |
| Retry | User 수동 | Server 자동 재시도로 남은 데이터 정리 (WA-30, USER-002) |
| Partial Failure | N/A | USER-002 |
| Concurrent Request | 마지막 저장 값 적용 (TBD) | USER-004 |
