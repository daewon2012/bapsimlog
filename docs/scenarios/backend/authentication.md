# Backend Scenario — AUTH (Server System)

- 작성 : TASK-00000003 (2026-12-12)
- Server System 내부 처리 순서가 업무 의미를 가지는 흐름만 기록한다. 구현 기술(Token 형식, Library)은 Architecture·보안 정책 단계에서 정한다.

---

## SCN-BACKEND-AUTH-001 로그인 인증 결과 검증과 Account 식별·생성

| 항목 | 내용 |
|---|---|
| Common Scenario | [SCN-COM-AUTH-001](../common/authentication.md#scn-com-auth-001-sns-login) 5~8번, [SCN-COM-AUTH-003](../common/authentication.md#scn-com-auth-003-email-login) 2~4번 |
| Related Use Case | UC-AUTH-001, UC-AUTH-003 |
| Platform | Backend (Server System) |
| Actors | Server System, SNS Identity Provider |
| Entry Point | S1 App의 로그인 요청 (SNS 인증 결과 또는 Email·비밀번호) |

**Flow — SNS Login**
1. Server System이 S1 App이 보낸 SNS 인증 결과를 받는다.
2. 인증 결과가 해당 SNS Identity Provider가 발급했고, 밥심로그용으로 발급되었고, 만료되지 않았는지 검증한다 (필요 시 SNS Identity Provider에 확인 요청).
3. (SNS Identity Provider, SNS 계정 식별자)를 Account 식별 기준으로 사용한다. Email 주소는 식별 기준으로 쓰지 않는다 (WA-23).
4. 연결된 Account가 있으면 해당 Account로 Login Session을 발급한다.
5. 연결된 Account가 없으면 약관 동의가 포함된 가입 요청인지 확인한다. 동의가 없으면 동의가 필요하다는 결과를 반환한다.
6. 동의가 있으면 Account, Login Method 연결, 약관 동의 기록, 기본 Daily Calorie Goal(2,000 kcal, WA-11)을 **한 번에** 만든다 (일부만 만들어지지 않게 한다).
7. Login Session을 발급한다.

**Flow — Email Login**
1. Email 주소로 Email Login Account를 찾는다.
2. 비밀번호를 검증한다. Account가 없을 때도 응답 내용·시간으로 존재 여부가 드러나지 않게 처리한다.
3. Account가 `인증대기`이면 Email 인증 필요 결과를 반환한다 (비밀번호가 맞은 경우에만 알려 줄지는 TBD, TASK-00000006).
4. `사용가능`이면 Login Session을 발급한다.

**System Interaction**
```mermaid
sequenceDiagram
    participant APP as S1 App
    participant SRV as Server System
    participant IDP as SNS Identity Provider
    APP->>SRV: SNS 인증 결과
    SRV->>SRV: 발급자·대상·만료 검증
    opt 필요 시
        SRV->>IDP: 인증 결과 확인
        IDP-->>SRV: 확인 결과
    end
    SRV->>SRV: (Provider, 계정 식별자)로 Account 찾기
    alt Account 있음
        SRV-->>APP: Login Session
    else 없음 + 동의 없음
        SRV-->>APP: 약관 동의 필요
    else 없음 + 동의 있음
        SRV->>SRV: Account·Login Method·동의 기록·기본 목표 생성 (한 번에)
        SRV-->>APP: Login Session
    end
```

**Validation / Idempotency**
- 같은 SNS 계정으로 첫 로그인 요청이 동시에 두 번 오면 Account는 하나만 만들어져야 한다. 두 번째 요청은 이미 만들어진 Account로 로그인한다 (Concurrent Request).
- 같은 인증 결과의 재사용 허용 여부는 TBD (TASK-00000006).

**Result** : 유효한 Login Session 또는 명확한 실패 사유(인증 실패 / 동의 필요 / Email 인증 필요).

**Logging** : 로그인 성공·실패 시각, Login Method, 실패 사유 코드. 비밀번호·인증 Token 원문은 Log에 남기지 않는다 (AGENTS.md).

**Failure Scenario References** : [SCN-ERR-AUTH-002](../error/authentication.md), SCN-ERR-AUTH-003, SCN-ERR-AUTH-004, SCN-ERR-AUTH-007, SCN-ERR-AUTH-008, [SCN-ERR-SYSTEM-002](../error/system.md)
