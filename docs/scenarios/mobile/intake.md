# Mobile Scenario — INTAKE (Android / iOS)

- 작성 : TASK-00000003 (2026-12-12)
- Daily Intake·Monthly Eating Habit의 조회 흐름은 Android·iOS가 같다 (CR-07). 이 문서는 App Lifecycle(Foreground 복귀)과 기기 시간대에 따른 차이만 기록한다.

---

## SCN-MOBILE-INTAKE-001 Foreground 복귀 시 날짜 경계·현황 갱신

| 항목 | 내용 |
|---|---|
| Common Scenario | [SCN-COM-INTAKE-001](../common/intake.md#scn-com-intake-001-daily-intake-확인-홈) Daily Intake 확인 |
| Related Use Case | UC-INTAKE-001 (Trigger: App을 열 때 홈) |
| Platform | Mobile (Android, iOS) |
| Actors | User, OS, S1 App, Server System |
| Entry Point | S1 App이 Background에서 Foreground로 돌아옴, 홈 재진입 |
| Platform Preconditions | 로그인 상태 ([SCN-MOBILE-AUTH-003](authentication.md#scn-mobile-auth-003-app-실행foreground-복귀-시-login-session-확인)) |

**Platform Flow**
1. S1 App이 Foreground로 돌아온다.
2. S1 App이 기기의 현재 날짜와 시간대를 확인한다 (WA-22).
3. 홈에 표시하던 날짜가 "오늘"이었고 그사이 날짜가 바뀌었으면(00:00 경과) 새 오늘 날짜로 Daily Intake를 다시 요청한다.
4. 날짜가 같아도 마지막 조회 후 일정 시간이 지났으면 다시 요청한다 (다른 기기 변경 반영, 기준 시간 TBD).
5. 기기 시간대가 바뀌었으면 새 시간대 기준 날짜로 다시 요청하고, 이후 저장하는 Meal Record에 새 시간대를 함께 보낸다 (WA-22, [SCN-ERR-INTAKE-002](../error/intake.md)).

**Platform 차이** : Android·iOS 모두 Foreground 복귀 이벤트로 같은 흐름을 수행한다. 차이는 OS가 Background에서 Process를 종료한 경우 Cold Start([SCN-MOBILE-AUTH-003](authentication.md#scn-mobile-auth-003-app-실행foreground-복귀-시-login-session-확인))부터 시작한다는 점뿐이다.

**Platform Result** : 홈에 현재 날짜·시간대 기준의 Daily Intake가 표시된다.

**Platform Constraints** : Push 알림·Background 주기 갱신은 사용하지 않는다 (OUT-10).

**Failure Scenario References** : [SCN-ERR-NETWORK-001](../error/network.md), [SCN-ERR-INTAKE-001](../error/intake.md), [SCN-ERR-INTAKE-002](../error/intake.md)
