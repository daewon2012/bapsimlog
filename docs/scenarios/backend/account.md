# Backend Scenario — USER (Server System)

- 작성 : TASK-00000003 (2026-12-12)

---

## SCN-BACKEND-USER-001 Account Deletion 처리

| 항목 | 내용 |
|---|---|
| Common Scenario | [SCN-COM-USER-002](../common/account.md#scn-com-user-002-account-deletion) 4번 |
| Related Use Case | UC-USER-002 Account Deletion |
| Platform | Backend (Server System) |
| Actors | Server System, SNS Identity Provider, Operator (실패 확인) |
| Entry Point | S1 App의 Account Deletion 최종 확인 요청 |

**Flow**
1. Login Session과 (정책 시) 재인증 결과를 확인한다 (TBD, TASK-00000006).
2. Account가 이미 삭제 처리 중이면 진행 상태를 반환한다 (중복 요청).
3. Account를 삭제 처리 중으로 표시한다. 이후 해당 Account의 다른 요청(식사 기록 등)은 받지 않는다.
4. User의 모든 Meal Record와 Meal Photo를 삭제한다 (WA-13, WA-16).
5. SNS Login Account이면 SNS Identity Provider에 연결 해제(Apple 로그인 Token 해지 등)를 요청한다 (범위 TBD). 실패하면 기록하고 계속 진행한다 (UC-USER-002 E1).
6. Account, Login Method, Daily Calorie Goal, Recognition Limit 사용 기록, 모든 Login Session을 삭제·무효로 한다.
7. 삭제 완료를 반환한다.

```mermaid
flowchart TB
    S["삭제 요청"] --> D{"이미 삭제 처리 중?"}
    D -->|예| P["진행 상태 반환"]
    D -->|아니오| M["삭제 처리 중 표시<br/>새 요청 차단"]
    M --> R["Meal Record·Meal Photo 삭제"]
    R -->|일부 실패| E2["실패 대상 기록<br/>Server 재시도 정리 (WA-30)"]
    E2 --> U
    R --> U["SNS 연결 해제 요청"]
    U -->|실패| E3["기록 후 계속<br/>SCN-ERR-USER-003"]
    U --> A["Account·Login Session 삭제"]
    E3 --> A
    A --> F["삭제 완료"]
```

**Partial Failure** : Meal Photo 일부 삭제 실패 등이 있어도 Account는 삭제 상태로 전환해 로그인할 수 없게 하고, 남은 데이터는 Server System이 재시도로 정리한다 (WA-30, [SCN-ERR-USER-002](../error/account.md)).

**Idempotency** : 같은 Account의 삭제 요청은 몇 번 와도 하나의 삭제 처리로 수렴한다.

**Logging** : 삭제 요청·완료 시각, 단계별 결과, 실패 대상 수. 삭제 후에도 남기는 최소 기록(감사 목적)의 범위와 보관 기간은 TBD (TASK-00000006). 개인 식사 데이터는 Log에 남기지 않는다.

**Failure Scenario References** : [SCN-ERR-USER-002](../error/account.md), SCN-ERR-USER-003, SCN-ERR-USER-004, [SCN-ERR-SYSTEM-002](../error/system.md)
