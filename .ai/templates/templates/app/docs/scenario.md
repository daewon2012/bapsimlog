# User / System Scenario Definition 작업 지시서

## 1. Objective

서비스에서 발생하는 사용자 및 시스템의 비즈니스 흐름을 시나리오 단위로 정의한다.

시나리오는 단순 화면 동작이 아니라 다음을 명확하게 설명해야 한다.

* 사용자가 무엇을 하려는가
* 어떤 시스템이 참여하는가
* 어떤 순서로 동작하는가
* 정상 처리 결과는 무엇인가
* 플랫폼별 UX 차이는 무엇인가
* 실패하거나 예외가 발생하면 어떻게 처리하는가

시나리오는 이후 단계의 다음 작업에 직접 사용할 수 있어야 한다.

* Use Case 검증
* 기능 정의
* API 설계
* UI/UX 설계
* Backend 기능 설계
* Device 기능 설계
* 권한 정책 설계
* 테스트 케이스 작성
* 통합 테스트 작성
* Acceptance Test 작성

---

# 2. Input Documents

작업을 시작하기 전에 다음 문서를 우선 확인한다.

```text
PLAN/reference/                # 초기 문서 분석 결과 (제품 목적, 범위, 기능 목록, 제약)
GLOSSARY.md                    # 공식 용어
```

Use Case 문서가 존재하면 반드시 함께 확인한다.

예:

```text
docs/use-cases/
```

추가로 다음 자료가 있다면 참고한다.

```text
requirements/
references/
research/
architecture/
```

기존 서비스나 경쟁 제품 조사 결과가 있는 경우 Scenario 작성 시 참고할 수 있지만, 조사 결과를 그대로 복사하지 않는다.

Scenario는 현재 정의된 서비스의 범위와 정책을 기준으로 작성한다.

---

# 3. General Rules

## 3.1 Scenario는 Use Case 기반으로 작성한다

각 Use Case에 대해 필요한 Scenario를 작성한다.

예:

```text
Use Case
    └─ Device Registration
            ├─ Common Scenario
            ├─ Web Scenario
            ├─ Mobile Scenario
            ├─ Device Scenario
            └─ Failure Scenario
```

모든 Use Case가 반드시 모든 플랫폼 Scenario를 가져야 하는 것은 아니다.

해당 플랫폼에서 기능을 제공하지 않는 경우 작성하지 않는다.

---

## 3.2 Business Flow와 UI Flow를 구분한다

Common Scenario에는 구체적인 UI 요소를 작성하지 않는다.

잘못된 예:

```text
사용자가 오른쪽 상단의 파란색 등록 버튼을 클릭한다.
```

Common Scenario의 올바른 예:

```text
사용자가 새로운 Device 등록을 요청한다.
```

플랫폼별 UI 동작은 Platform-Specific Scenario에서 정의한다.

---

## 3.3 구현 기술을 Scenario에 과도하게 포함하지 않는다

Scenario는 기본적으로 비즈니스 흐름을 정의한다.

다음과 같은 구현 상세는 필요한 경우에만 기술한다.

```text
REST API
WebSocket
MQTT
PostgreSQL
Redis
Kafka
React
Flutter
```

구현 기술이 시나리오 자체의 의미에 영향을 주지 않는다면 작성하지 않는다.

---

# 4. Scenario Classification

Scenario는 크게 다음 세 종류로 구분한다.

```text
Scenario
    ├─ Common Scenario
    ├─ Platform-Specific Scenario
    └─ Failure / Exception Scenario
```

---

# 5. Common Scenario

## 5.1 Definition

Common Scenario는 플랫폼과 관계없이 동일하게 적용되는 비즈니스 흐름이다.

Web, Mobile, Backend, Device 구현 방식과 관계없이 서비스 관점에서 동일한 행동을 설명한다.

예:

```text
로그인
Device 등록
Content 업로드
Playlist 생성
Schedule 등록
재생 요청
재생 중지
사용자 초대
권한 변경
```

---

## 5.2 Common Scenario에 포함할 내용

각 Scenario에는 다음 내용을 정의한다.

```text
Scenario ID
Scenario Name
Related Use Case
Purpose
Actors
Preconditions
Trigger
Main Flow
Postconditions
Related Business Rules
Related Data
Related Scenarios
Notes
```

---

## 5.3 Common Scenario 작성 형식

```markdown
# SCN-COM-001 Device Registration

## Related Use Case

UC-DEVICE-001 Device Registration

## Purpose

새로운 Device를 서비스에 등록한다.

## Actors

- Owner
- System
- Device

## Preconditions

- 사용자가 인증되어 있다.
- 사용자가 Device 등록 권한을 가지고 있다.
- Device가 등록 가능한 상태이다.

## Trigger

사용자가 새로운 Device 등록을 요청한다.

## Main Flow

1. 사용자가 Device 등록을 시작한다.
2. 시스템은 Device 식별 정보를 요청한다.
3. Device 식별 정보를 확인한다.
4. 시스템은 Device 등록 가능 여부를 검증한다.
5. Device와 Owner의 관계를 생성한다.
6. Device 초기 상태를 생성한다.
7. 등록 결과를 사용자에게 반환한다.

## Postconditions

- Device가 시스템에 등록되어 있다.
- Owner와 Device의 관계가 생성되어 있다.
- Device는 관리 가능한 상태가 된다.

## Business Rules

- 하나의 Device는 동시에 하나의 Owner에게만 소유될 수 있다.
- 이미 등록된 Device는 중복 등록할 수 없다.

## Related Data

- Device
- Owner
- Device Ownership

## Related Scenarios

- SCN-ERR-DEVICE-001 Duplicate Device
- SCN-ERR-AUTH-001 Authentication Failure
```

---

# 6. Platform-Specific Scenario

## 6.1 Definition

동일한 Common Scenario라도 플랫폼에 따라 사용자 경험과 입력 방법, 처리 방식이 달라질 수 있다.

주요 플랫폼 예:

```text
Web
Mobile
Device
Backend
Admin
Installer App
Desktop
```

실제 서비스에서 사용하는 플랫폼만 정의한다.

---

# 6.2 Platform Scenario는 Common Scenario를 변경하지 않는다

Platform Scenario는 Common Scenario의 비즈니스 의미를 변경하면 안 된다.

예:

Common:

```text
사용자가 Device 식별 정보를 입력한다.
```

Web:

```text
Device ID를 직접 입력한다.
```

Mobile:

```text
QR Code를 Scan하여 Device ID를 획득한다.
```

Device:

```text
Device가 Provisioning Code를 자동 전송한다.
```

세 방법은 모두 다음 비즈니스 행동을 수행한다.

```text
Device 식별
```

---

# 6.3 Platform Scenario에 포함할 내용

```text
Scenario ID
Common Scenario Reference
Platform
Actors
Entry Point
Platform Preconditions
Platform Flow
User Interaction
System Interaction
Navigation
Platform Validation
Platform Result
Platform Constraints
Failure Scenario References
```

---

# 6.4 Web Scenario 작성 예

```markdown
# SCN-WEB-DEVICE-001 Device Registration

## Common Scenario

SCN-COM-001 Device Registration

## Platform

Web

## Actors

- Owner
- Web Application

## Entry Point

Device Management > Add Device

## Preconditions

- 사용자가 로그인되어 있다.
- Device 등록 권한을 가지고 있다.

## Flow

1. 사용자가 Device Management 화면에 접근한다.
2. Add Device 기능을 실행한다.
3. Device ID를 입력한다.
4. Web Application은 입력값을 검증한다.
5. 등록 요청을 Backend에 전달한다.
6. Backend의 등록 결과를 수신한다.
7. 성공한 경우 Device Detail 화면을 표시한다.

## Validation

- Device ID 필수 입력
- Device ID 형식 검증
- 중복 Device 여부 확인

## Result

Device 등록 결과를 사용자에게 표시한다.
```

---

# 6.5 Mobile Scenario 작성 예

```markdown
# SCN-MOBILE-DEVICE-001 Device Registration

## Common Scenario

SCN-COM-001 Device Registration

## Platform

Mobile

## Flow

1. 사용자가 Add Device 기능을 실행한다.
2. Camera를 이용하여 Device QR Code를 Scan한다.
3. QR Code에서 Device ID를 추출한다.
4. Device 정보를 사용자에게 표시한다.
5. 사용자가 등록을 승인한다.
6. Mobile Application이 Backend에 등록을 요청한다.
7. 등록 결과를 표시한다.
```

---

# 6.6 Device Scenario 작성 예

```markdown
# SCN-DEVICE-DEVICE-001 Device Provisioning

## Common Scenario

SCN-COM-001 Device Registration

## Platform

Device

## Flow

1. Device가 최초 부팅된다.
2. Device는 Provisioning 상태인지 확인한다.
3. Provisioning Code를 생성 또는 획득한다.
4. Server에 Provisioning 정보를 전달한다.
5. 등록 완료 여부를 확인한다.
6. 등록 완료 후 정상 운영 모드로 전환한다.
```

---

# 7. Failure / Exception Scenario

## 7.1 Definition

정상 흐름뿐만 아니라 정상 흐름이 중단되거나 예상하지 못한 상황이 발생하는 경우를 반드시 정의한다.

모든 주요 Common Scenario에 대해 Failure Scenario 존재 여부를 검토한다.

---

# 7.2 반드시 검토할 Failure 유형

최소한 다음 항목을 검토한다.

```text
Network Failure
Authentication Failure
Authorization / Permission Denied
Invalid Input
Missing Input
Duplicate Request
Conflict
Resource Not Found
Server Error
External API Failure
Timeout
Retry
Partial Failure
Concurrent Request
State Conflict
Connection Lost
Dependency Failure
Rate Limit
Storage Failure
Cancelled Operation
```

Device가 포함되는 서비스에서는 추가로 검토한다.

```text
Device Offline
Device Not Responding
Device Authentication Failure
Firmware Error
Insufficient Storage
Download Failure
Hardware Failure
Power Loss
Network Disconnection
Command Timeout
```

---

# 7.3 Failure Scenario에 포함할 내용

```text
Scenario ID
Scenario Name
Related Common Scenario
Failure Type
Failure Point
Detection
Expected Behavior
User Notification
System Action
Retry Policy
Rollback / Compensation
Logging
Monitoring
Recovery Condition
Final State
```

---

# 7.4 Failure Scenario 예

```markdown
# SCN-ERR-DEVICE-001 Duplicate Device Registration

## Related Scenario

SCN-COM-001 Device Registration

## Failure Type

Duplicate Request

## Failure Point

Device 등록 검증 단계

## Condition

이미 다른 Owner에게 등록된 Device ID를 사용하여 등록을 요청한다.

## Detection

Backend가 Device Ownership 정보를 확인한다.

## Expected Behavior

등록 요청을 거부한다.

## User Notification

사용자에게 다음 정보를 제공한다.

- Device가 이미 등록되어 있음
- 필요한 경우 관리자 또는 기존 Owner에게 문의하도록 안내

## System Action

- 새로운 Ownership을 생성하지 않는다.
- 기존 Device 정보를 변경하지 않는다.

## Retry

동일한 Device ID로 즉시 재시도해도 결과는 동일하다.

## Logging

다음 정보를 기록한다.

- User ID
- Device ID
- Request Time
- Failure Reason

## Final State

기존 Device 등록 상태가 유지된다.
```

---

# 8. Retry Scenario

Retry는 단순히 "재시도한다"고 작성하지 않는다.

다음을 반드시 정의한다.

```text
누가 재시도하는가
언제 재시도하는가
몇 번 재시도하는가
재시도 간격
자동/수동 여부
재시도 가능한 오류
재시도하면 안 되는 오류
최종 실패 조건
```

예:

```text
Network Timeout
    → Device 자동 Retry
    → 최대 3회
    → 5초 / 15초 / 30초
    → 이후 Offline Queue에 저장
```

가능하면 Architecture 단계 이전에는 특정 수치를 강제하지 말고 정책 요구사항 중심으로 작성한다.

수치가 확정되지 않았다면 다음처럼 표시한다.

```text
Retry Count: TBD
Retry Interval: TBD
```

---

# 9. Partial Failure Scenario

여러 작업을 동시에 수행하는 기능은 Partial Failure를 반드시 검토한다.

예:

```text
10개 Device에 재생 요청
```

결과:

```text
Device A 성공
Device B 성공
Device C Offline
Device D Timeout
...
```

단순히 전체 성공 또는 전체 실패로 처리하지 않는다.

다음을 정의한다.

```text
개별 결과
전체 결과
재시도 대상
성공한 작업 Rollback 여부
사용자에게 표시할 결과
System State
```

예:

```text
Success       7
Failed        2
Offline       1
```

---

# 10. Idempotency / Duplicate Request

다음 기능은 중복 요청 가능성을 검토한다.

```text
Device Registration
Payment
Content Upload
Schedule Creation
Play Request
Delete Request
External API Request
```

중복 요청이 발생할 경우 다음을 정의한다.

```text
새로운 작업으로 처리
기존 결과 반환
중복 오류 반환
Idempotency Key 사용
현재 상태 확인 후 무시
```

---

# 11. State-Based Scenario

상태를 가지는 Entity는 Scenario에서 상태 변화를 명확하게 정의한다.

예:

```text
Device

Unregistered
    ↓
Provisioning
    ↓
Registered
    ↓
Online
    ↓
Offline
```

또는:

```text
Content

Uploading
Processing
Ready
Failed
Deleted
```

Scenario에는 필요한 경우 다음을 기록한다.

```text
Before State
Action
After State
```

---

# 12. Scenario Relationship

Scenario 간 관계를 명확하게 연결한다.

예:

```text
SCN-COM-001
Device Registration

    ├─ SCN-WEB-DEVICE-001
    ├─ SCN-MOBILE-DEVICE-001
    ├─ SCN-DEVICE-DEVICE-001
    ├─ SCN-ERR-DEVICE-001
    ├─ SCN-ERR-DEVICE-002
    └─ SCN-ERR-NETWORK-001
```

Scenario ID를 사용하여 상호 참조한다.

---

# 13. Scenario ID Convention

다음 형식을 기본으로 사용한다.

```text
SCN-{TYPE}-{DOMAIN}-{NUMBER}
```

TYPE:

```text
COM      Common
WEB      Web
MOBILE   Mobile
DEVICE   Device
BACKEND  Backend
ADMIN    Admin
ERR      Failure / Exception
```

예:

```text
SCN-COM-AUTH-001
SCN-COM-DEVICE-001
SCN-WEB-DEVICE-001
SCN-MOBILE-DEVICE-001
SCN-DEVICE-DEVICE-001
SCN-ERR-DEVICE-001
SCN-ERR-AUTH-001
SCN-ERR-NETWORK-001
```

번호는 Domain별로 관리한다.

---

# 14. Directory Structure

Scenario 문서는 다음 구조로 관리한다.

```text
docs/scenarios/
    README.md

    common/
        authentication.md
        device.md
        content.md
        playlist.md
        schedule.md
        playback.md

    web/
        authentication.md
        device.md
        content.md
        playlist.md
        schedule.md
        playback.md

    mobile/
        authentication.md
        device.md
        content.md
        playlist.md
        schedule.md
        playback.md

    device/
        provisioning.md
        content-sync.md
        playback.md
        telemetry.md

    backend/
        authentication.md
        device.md
        content.md
        scheduling.md

    error/
        authentication.md
        authorization.md
        network.md
        device.md
        content.md
        external-api.md
        system.md
```

서비스에 존재하지 않는 플랫폼 디렉터리는 생성하지 않아도 된다.

---

# 15. README.md

다음 파일을 반드시 작성한다.

```text
docs/scenarios/README.md
```

README에는 전체 Scenario Index를 작성한다.

예:

```markdown
# Scenario Index

## Authentication

| ID | Scenario | Type | Platform |
|---|---|---|---|
| SCN-COM-AUTH-001 | Login | Common | All |
| SCN-WEB-AUTH-001 | Web Login | Platform | Web |
| SCN-MOBILE-AUTH-001 | Mobile Login | Platform | Mobile |
| SCN-ERR-AUTH-001 | Invalid Credentials | Error | All |

## Device

| ID | Scenario | Type | Platform |
|---|---|---|---|
| SCN-COM-DEVICE-001 | Device Registration | Common | All |
| SCN-WEB-DEVICE-001 | Web Device Registration | Platform | Web |
| SCN-MOBILE-DEVICE-001 | QR Device Registration | Platform | Mobile |
```

---

# 16. Scenario 작성 절차

각 Use Case에 대해 다음 순서로 작업한다.

## Step 1. Use Case 확인

다음을 확인한다.

```text
Actor
Goal
Precondition
Trigger
Result
Business Rule
```

---

## Step 2. Common Scenario 작성

플랫폼 정보를 제거하고 순수 Business Flow를 작성한다.

---

## Step 3. 참여 플랫폼 식별

예:

```text
Web
Mobile
Backend
Device
```

각 플랫폼이 Common Flow 중 어떤 역할을 수행하는지 확인한다.

---

## Step 4. Platform-Specific Scenario 작성

Common Flow와 차이가 있는 부분만 구체화한다.

특히 다음을 확인한다.

```text
입력 방식
출력 방식
Navigation
Interaction
Device Capability
Offline Capability
Permission
Platform Constraint
```

---

## Step 5. Failure Point 분석

Main Flow 각 단계마다 다음 질문을 수행한다.

```text
이 단계가 실패할 수 있는가?

입력이 잘못되면?
Network가 끊기면?
사용자 인증이 만료되면?
권한이 없으면?
요청이 중복되면?
Server가 응답하지 않으면?
Device가 Offline이면?
외부 API가 실패하면?
일부 작업만 성공하면?
```

---

## Step 6. Failure Scenario 작성

실패 원인별로 Exception Scenario를 작성한다.

---

## Step 7. State 검증

Scenario 전후 Entity의 상태가 명확한지 확인한다.

---

## Step 8. Scenario 연결

관련된 Common / Platform / Failure Scenario를 상호 참조한다.

---

## Step 9. Scenario Index 갱신

`docs/scenarios/README.md`를 갱신한다.

---

# 17. Traceability

모든 Scenario는 최소한 하나의 Use Case와 연결되어야 한다.

권장 추적 구조:

```text
Requirement
    ↓
Use Case
    ↓
Scenario
    ↓
Feature
    ↓
API / UI / Module
    ↓
Test
```

예:

```text
UC-DEVICE-001
    ↓
SCN-COM-DEVICE-001
    ↓
FEAT-DEVICE-001
    ↓
API-DEVICE-001
    ↓
TEST-DEVICE-001
```

---

# 18. Ambiguous Requirement 처리

Scenario 작성 중 요구사항이 불명확한 경우 임의로 중요한 정책을 결정하지 않는다.

다음과 같이 기록한다.

```markdown
## Open Questions

- Device를 하나의 Owner만 소유할 수 있는가?
- Owner 변경 기능이 존재하는가?
- Offline Device에도 Play Request를 Queueing하는가?
```

결정되지 않은 값은 다음과 같이 표시한다.

```text
TBD
```

단, 합리적으로 추론 가능한 단순한 흐름은 작업을 중단하지 말고 Scenario 초안을 작성한다.

---

# 19. Do Not

다음 행동을 하지 않는다.

### UI만 나열하지 않는다.

잘못된 예:

```text
버튼 클릭
팝업 표시
확인 버튼
페이지 이동
```

비즈니스 목적과 System Behavior를 함께 정의한다.

---

### 정상 흐름만 작성하지 않는다.

반드시 Failure Scenario를 검토한다.

---

### Web / Mobile Scenario를 복사해서 만들지 않는다.

플랫폼에 따른 실제 차이가 없는 경우 별도 Scenario를 작성하지 않는다.

---

### Architecture를 임의로 결정하지 않는다.

Scenario 작성 단계에서 다음을 임의로 확정하지 않는다.

```text
Database 제품
Message Queue 제품
Programming Language
Framework
Cloud Provider
```

---

### 정의되지 않은 새로운 Business Rule을 임의로 추가하지 않는다.

필요한 경우 Open Question으로 기록한다.

---

# 20. Mandatory Failure Checklist

각 Common Scenario 작성 완료 후 다음 항목을 확인한다.

```text
[ ] Network Failure
[ ] Authentication Failure
[ ] Permission Denied
[ ] Invalid Input
[ ] Missing Input
[ ] Duplicate Request
[ ] Resource Not Found
[ ] State Conflict
[ ] Server Error
[ ] External API Failure
[ ] Timeout
[ ] Retry
[ ] Partial Failure
[ ] Concurrent Request
```

Device가 참여하는 경우:

```text
[ ] Device Offline
[ ] Device Timeout
[ ] Device Authentication Failure
[ ] Connection Lost
[ ] Storage Failure
[ ] Power Failure
```

해당하지 않는 항목은 다음과 같이 표시할 수 있다.

```text
N/A
```

---

# 21. Deliverables

최종적으로 다음 결과물을 작성한다.

```text
docs/scenarios/
    README.md

    common/
        *.md

    web/
        *.md

    mobile/
        *.md

    device/
        *.md

    backend/
        *.md

    error/
        *.md
```

필요한 플랫폼만 생성한다.

---

# 22. Completion Criteria

Scenario Definition 단계는 다음 조건을 모두 만족해야 완료된 것으로 판단한다.

```text
[ ] 모든 주요 Use Case에 Common Scenario가 존재한다.

[ ] Common Scenario에 플랫폼 종속적인 UI 표현이 포함되지 않았다.

[ ] 플랫폼별 사용자 경험이 다른 경우 Platform-Specific Scenario가 정의되었다.

[ ] 플랫폼 간 차이가 없는 기능을 불필요하게 중복 정의하지 않았다.

[ ] 주요 정상 흐름에 대해 Failure Scenario가 검토되었다.

[ ] Authentication Failure가 검토되었다.

[ ] Permission Denied가 검토되었다.

[ ] Invalid Input이 검토되었다.

[ ] Duplicate Request가 검토되었다.

[ ] Network Failure가 검토되었다.

[ ] Timeout과 Retry 정책이 검토되었다.

[ ] External Dependency Failure가 검토되었다.

[ ] 여러 대상에 작업하는 기능의 Partial Failure가 검토되었다.

[ ] 상태를 가지는 Entity의 Before/After State가 명확하다.

[ ] Scenario ID가 중복되지 않는다.

[ ] Common / Platform / Failure Scenario가 상호 연결되어 있다.

[ ] 모든 Scenario가 관련 Use Case를 참조한다.

[ ] 미결정 정책은 TBD 또는 Open Question으로 기록되어 있다.

[ ] docs/scenarios/README.md에 전체 Scenario Index가 존재한다.
```

---

# 23. Final Output Report

작업 완료 후 다음 형식으로 결과를 보고한다.

```markdown
# Scenario Definition Result

## Summary

Common Scenarios: 12
Web Scenarios: 8
Mobile Scenarios: 7
Device Scenarios: 5
Backend Scenarios: 4
Failure Scenarios: 31

## Scenario Coverage

Use Cases: 15
Scenario Defined: 15
Coverage: 100%

## Failure Coverage

Network Failure: Covered
Authentication Failure: Covered
Permission Failure: Covered
Invalid Input: Covered
Duplicate Request: Covered
Timeout: Covered
Retry: Covered
Partial Failure: Covered

## Open Questions

1. Offline Device에 Play Command를 Queueing할 것인지 결정 필요
2. Device Ownership Transfer 정책 결정 필요
3. Content Upload 최대 용량 결정 필요

## Created Files

docs/scenarios/README.md
docs/scenarios/common/device.md
docs/scenarios/common/content.md
docs/scenarios/web/device.md
docs/scenarios/mobile/device.md
docs/scenarios/device/provisioning.md
docs/scenarios/error/device.md
...
```

---

# 24. Core Principle

Scenario Definition의 핵심 원칙은 다음과 같다.

```text
Use Case
    = 사용자가 무엇을 할 수 있는가

Common Scenario
    = 그 기능의 비즈니스 흐름은 어떻게 동작하는가

Platform Scenario
    = 각 플랫폼에서는 그것을 어떻게 경험하는가

Failure Scenario
    = 정상적으로 처리되지 않을 때 시스템은 어떻게 동작하는가
```
