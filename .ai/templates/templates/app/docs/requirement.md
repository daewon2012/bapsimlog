# Requirements Definition 작업 지시문

## 1. 목적

현재 프로젝트의 **요구사항(Requirements)을 명시적으로 정의하고 관리 가능한 형태로 문서화**한다.

이 단계의 목적은 기능을 구현하는 것이 아니라,

* 서비스가 반드시 제공해야 하는 기능
* 시스템이 만족해야 하는 품질 조건
* 사용자 및 외부 시스템이 기대하는 동작
* 기능 구현 시 반드시 지켜야 하는 제약사항
* 이후 기능 정의, Architecture, API 설계, 테스트의 기준

을 명확하게 만드는 것이다.

Requirements는 이후 다음 작업들의 **상위 기준 문서**로 사용한다.

```text
Product Definition
    ↓
Use Case
    ↓
Scenario
    ↓
Requirements
    ↓
Feature Definition
    ↓
Architecture
    ↓
Implementation
    ↓
Test
```

Requirements 단계에서는 **구현 방법을 결정하지 않는다.**

---

# 2. 작업 전 확인

작업을 시작하기 전에 프로젝트에 존재하는 다음 문서를 확인한다.

우선순위:

```text
PLAN/reference/                # 초기 문서 분석 결과 (제품 목적, 범위, 기능 목록, 제약)
GLOSSARY.md                    # 공식 용어

docs/use-cases/

docs/scenarios/
```

존재하는 경우 반드시 해당 문서의 내용을 근거로 Requirements를 작성한다.

기존 문서와 모순되는 요구사항을 임의로 생성하지 않는다.

정보가 부족한 경우 임의로 중요한 비즈니스 정책을 만들어내지 않는다.

불명확한 항목은 다음과 같이 표시한다.

```text
TBD
Assumption
Open Question
```

예:

```text
Open Question:
동일한 사용자가 등록할 수 있는 Device 최대 개수가 정의되지 않았다.
```

---

# 3. 요구사항 분류

Requirements는 크게 다음 두 종류로 나눈다.

```text
Functional Requirements
Non-Functional Requirements
```

각 요구사항은 반드시 **고유한 Requirement ID**를 가진다.

---

# 4. Functional Requirements

Functional Requirement는 시스템이 **무엇을 해야 하는가**를 정의한다.

구현 방법이나 UI 세부 구조가 아니라 시스템이 제공해야 하는 행동과 기능을 작성한다.

예:

```text
FR-001
사용자는 로그인할 수 있어야 한다.

FR-002
사용자는 자신이 소유한 Device 목록을 조회할 수 있어야 한다.

FR-003
사용자는 Device에 Content를 할당할 수 있어야 한다.

FR-004
사용자는 Device의 재생 Schedule을 등록할 수 있어야 한다.
```

---

# 5. Functional Requirement 작성 규칙

각 Requirement는 가능한 한 하나의 요구사항만 표현한다.

잘못된 예:

```text
FR-001
사용자는 로그인하고 Device를 등록하고 상태를 조회할 수 있어야 한다.
```

다음처럼 분리한다.

```text
FR-001
사용자는 로그인할 수 있어야 한다.

FR-002
사용자는 Device를 등록할 수 있어야 한다.

FR-003
사용자는 Device 상태를 조회할 수 있어야 한다.
```

---

# 6. Functional Requirement 상세 형식

중요한 Requirement는 단순 한 문장으로 끝내지 말고 다음 정보를 포함한다.

```markdown
## FR-XXX Requirement Name

### Requirement

시스템이 제공해야 하는 기능을 명확하게 작성한다.

### Actor

해당 기능을 사용하는 Actor

### Preconditions

요구사항이 실행되기 전에 만족해야 하는 조건

### Trigger

요구사항을 발생시키는 이벤트

### Expected Behavior

시스템이 수행해야 하는 행동

### Failure / Exception

실패 또는 예외 조건

### Related Use Cases

관련 Use Case ID

### Related Scenarios

관련 Scenario ID

### Priority

Must / Should / Could

### Acceptance Criteria

요구사항이 충족되었다고 판단할 수 있는 검증 가능한 조건
```

---

# 7. Functional Requirement 예제

```markdown
## FR-DEVICE-002 Device 목록 조회

### Requirement

로그인한 사용자는 자신에게 접근 권한이 있는 Device 목록을 조회할 수 있어야 한다.

### Actor

Owner

### Preconditions

- 사용자가 인증되어 있어야 한다.

### Trigger

사용자가 Device 목록 조회를 요청한다.

### Expected Behavior

시스템은 사용자가 접근할 수 있는 Device 목록을 반환한다.

### Failure / Exception

인증되지 않은 사용자의 요청은 거부해야 한다.

### Related Use Cases

UC-DEVICE-001

### Related Scenarios

SC-DEVICE-LIST-001

### Priority

Must

### Acceptance Criteria

- 인증된 사용자가 요청하면 접근 가능한 Device 목록이 반환된다.
- 다른 사용자의 Device는 반환되지 않는다.
- 인증되지 않은 요청은 거부된다.
```

---

# 8. Functional Requirement ID 규칙

프로젝트 규모에 따라 다음 두 방식 중 하나를 사용한다.

단순한 프로젝트:

```text
FR-001
FR-002
FR-003
```

규모가 큰 프로젝트에서는 Domain을 포함한다.

```text
FR-AUTH-001
FR-USER-001
FR-DEVICE-001
FR-CONTENT-001
FR-PLAYLIST-001
FR-SCHEDULE-001
FR-ADMIN-001
```

가능하면 프로젝트 전체에서 한 가지 방식을 일관되게 사용한다.

이미 Requirement ID 규칙이 존재하면 반드시 기존 규칙을 따른다.

---

# 9. Non-Functional Requirements

Non-Functional Requirement는 시스템이 **어떤 품질 수준과 제약조건을 만족해야 하는가**를 정의한다.

다음 범주를 반드시 검토한다.

```text
Performance
Security
Scalability
Availability
Reliability
Maintainability
Observability
Accessibility
Compatibility
Backup
Recovery
Data Integrity
Privacy
Auditability
Deployability
Operability
```

서비스 성격에 따라 필요한 범주는 추가할 수 있다.

---

# 10. Performance Requirements

검토 항목:

```text
API Response Time
UI Response Time
Concurrent Users
Throughput
Background Job 처리 시간
Device Command latency
File Upload / Download 성능
Database Query Performance
```

가능한 한 측정 가능한 값으로 정의한다.

좋은 예:

```text
NFR-PERF-001

정상 운영 조건에서 주요 조회 API의 응답시간 P95는
500ms 이하이어야 한다.
```

나쁜 예:

```text
API는 빨라야 한다.
```

---

# 11. Security Requirements

검토 항목:

```text
Authentication
Authorization
Role Based Access Control
API Authentication
Device Authentication
Password Policy
Token Management
Encryption
TLS
Secrets Management
Input Validation
Session Management
Audit Log
Rate Limiting
Brute Force Protection
Data Access Control
```

예:

```text
NFR-SEC-001

사용자 데이터를 반환하는 모든 API는
인증된 요청에 대해서만 접근 가능해야 한다.
```

예:

```text
NFR-SEC-002

사용자는 자신에게 권한이 부여되지 않은 Device의 데이터를
조회하거나 변경할 수 없어야 한다.
```

---

# 12. Scalability Requirements

검토 항목:

```text
사용자 증가
Device 증가
API Request 증가
Database 증가
Content 증가
Storage 증가
Background Worker 확장
Horizontal Scaling
```

예:

```text
NFR-SCALE-001

시스템은 Application Server를 수평 확장할 수 있는 구조를
지원해야 한다.
```

정확한 목표 수치가 Product Definition에 존재한다면 반드시 반영한다.

---

# 13. Availability Requirements

예:

```text
NFR-AVAIL-001

서비스의 월간 가용성 목표는 99.9% 이상이어야 한다.
```

가용성을 정의할 경우 다음도 검토한다.

```text
Planned Maintenance 포함 여부
Availability 측정 위치
Availability 계산 방법
서비스별 SLA/SLO
```

---

# 14. Reliability Requirements

검토 항목:

```text
재시도
중복 요청
Idempotency
Message Loss
Network Disconnect
Device Offline
Process Crash
Server Restart
Partial Failure
Data Corruption
```

예:

```text
NFR-REL-001

동일한 Schedule 생성 요청이 네트워크 재시도로 중복 전달되어도
동일한 Schedule이 중복 생성되어서는 안 된다.
```

---

# 15. Maintainability Requirements

검토 항목:

```text
Module Separation
Coding Standard
Dependency Management
Configuration Management
API Versioning
Database Migration
Test Coverage
Documentation
Logging Standard
```

단, Architecture 단계에서 결정해야 할 구체적인 Framework나 제품을
Requirements 단계에서 임의로 결정하지 않는다.

잘못된 예:

```text
NFR-MAIN-001
Backend는 반드시 FastAPI로 구현한다.
```

해당 기술이 확정된 Business / Technical Constraint가 아니라면
Architecture 단계에서 결정해야 한다.

---

# 16. Observability Requirements

검토 항목:

```text
Logging
Metrics
Tracing
Health Check
Alert
Audit Log
Device Status Monitoring
Error Tracking
```

예:

```text
NFR-OBS-001

Backend 서비스는 운영 상태를 확인할 수 있는
Health Check 기능을 제공해야 한다.
```

---

# 17. Accessibility Requirements

Web 또는 Mobile 사용자 인터페이스가 존재한다면 검토한다.

예:

```text
Keyboard Navigation
Screen Reader
Color Contrast
Text Scaling
Touch Target
```

필요한 경우 WCAG 등 관련 기준의 적용 여부를 별도로 명시한다.

---

# 18. Compatibility Requirements

검토 대상:

```text
Web Browser
Mobile OS
Desktop OS
Device OS
Display Resolution
Network Environment
API Version
External System
```

예:

```text
NFR-COMP-001

Web Application은 프로젝트에서 정의한 지원 Browser의
최신 주요 버전에서 정상적으로 동작해야 한다.
```

지원 Browser가 확정되지 않았다면 임의로 Chrome, Safari 등의 버전을 결정하지 말고 TBD로 남긴다.

---

# 19. Backup Requirements

반드시 다음을 검토한다.

```text
Backup 대상
Backup 주기
보관 기간
Backup 저장 위치
암호화
Backup Verification
```

예:

```text
NFR-BACKUP-001

운영 Database는 최소 하루 1회 Backup되어야 한다.
```

수치가 확정되지 않았다면 다음과 같이 기록한다.

```text
Backup Frequency: TBD
Retention Period: TBD
```

---

# 20. Recovery Requirements

다음을 검토한다.

```text
RPO
RTO
Disaster Recovery
Database Recovery
Service Recovery
Configuration Recovery
```

예:

```text
NFR-RECOVERY-001

Database 장애 발생 시 목표 복구 시간 RTO는
TBD로 정의한다.
```

비즈니스 근거 없이 RPO 또는 RTO를 임의로 결정하지 않는다.

---

# 21. Requirement는 검증 가능해야 한다

Requirement 작성 시 가장 중요한 원칙 중 하나이다.

다음과 같은 표현을 가능한 한 사용하지 않는다.

```text
빠르게
안정적으로
충분히
편리하게
효율적으로
적절하게
가능한 빨리
높은 성능으로
```

이러한 표현이 필요한 경우 반드시 측정 가능한 조건으로 변경한다.

예:

잘못된 Requirement:

```text
시스템은 많은 Device를 안정적으로 처리해야 한다.
```

좋은 Requirement:

```text
시스템은 동시에 10,000개의 Device 연결을 처리할 수 있어야 한다.
```

단, 10,000이라는 수치에 근거가 없는 경우 임의로 숫자를 생성하지 않는다.

다음과 같이 기록한다.

```text
Target Concurrent Devices: TBD
```

---

# 22. Requirement와 구현 방법을 구분한다

Requirement는 다음 질문에 답해야 한다.

```text
WHAT
무엇을 제공해야 하는가?

HOW WELL
어느 수준으로 제공해야 하는가?
```

Architecture는 다음 질문에 답한다.

```text
HOW
어떻게 구현할 것인가?
```

따라서 Requirements 단계에서 다음을 임의로 결정하지 않는다.

```text
Programming Language
Framework
Database Product
Cloud Provider
Container Platform
Message Broker
Cache Product
Web Server
CI/CD Product
Monitoring Product
```

예:

다음은 Requirement가 아니다.

```text
Redis를 사용한다.
PostgreSQL을 사용한다.
FastAPI를 사용한다.
Docker를 사용한다.
```

단, Product Definition 또는 Business Constraint에서 기술 사용이 이미 확정된 경우에는 다음처럼 Constraint로 기록할 수 있다.

```text
Technical Constraint:
기존 운영 환경과의 호환성을 위해 PostgreSQL을 사용해야 한다.
```

---

# 23. Requirement Source를 추적한다

가능한 경우 각 Requirement가 어디에서 발생했는지 추적할 수 있도록 한다.

Source 예:

```text
Product Definition
Use Case
Scenario
Business Rule
Security Policy
External System
Legal Requirement
Operational Requirement
```

예:

```markdown
### Source

- UC-DEVICE-001
- SC-DEVICE-REGISTER-001
```

---

# 24. Traceability를 유지한다

가능하면 다음 관계를 유지한다.

```text
Product Goal
    ↓
Use Case
    ↓
Scenario
    ↓
Requirement
    ↓
Feature
    ↓
API / Module
    ↓
Test
```

예:

```text
UC-DEVICE-001
    ↓
SC-DEVICE-REGISTER-001
    ↓
FR-DEVICE-001
    ↓
FEAT-DEVICE-REGISTER
    ↓
API-DEVICE-REGISTER
    ↓
TEST-DEVICE-REGISTER-001
```

Requirement ID는 이후 단계에서 변경하지 않는다.

내용이 변경되면 기존 ID를 유지하고 변경 이력을 관리한다.

---

# 25. 중복 Requirement 처리

기존 Requirement를 먼저 검색한다.

같은 의미의 Requirement가 존재하면 새로운 ID를 생성하지 않는다.

잘못된 예:

```text
FR-001
사용자는 Device 목록을 볼 수 있다.

FR-038
사용자는 자신이 등록한 Device를 조회할 수 있다.
```

두 Requirement가 사실상 동일하다면 하나로 통합한다.

---

# 26. 충돌 Requirement 확인

작성 과정에서 Requirement 간 충돌을 확인한다.

예:

```text
FR-AUTH-001
모든 사용자는 로그인 후 서비스를 이용한다.

FR-PUBLIC-001
로그인하지 않은 사용자도 Device 정보를 조회할 수 있다.
```

충돌 가능성이 있으면 임의로 한쪽을 삭제하지 말고 다음과 같이 보고한다.

```text
Requirement Conflict

FR-AUTH-001
FR-PUBLIC-001

Decision Required:
Public Device 조회 허용 여부
```

---

# 27. Requirement 우선순위

각 Requirement에는 필요하면 다음 우선순위를 적용한다.

```text
Must
Should
Could
Won't
```

기본적으로 MoSCoW 방식을 사용한다.

의미:

```text
Must
서비스 제공에 필수

Should
중요하지만 초기 출시에서 일부 조정 가능

Could
추가 가치가 있으나 선택적

Won't
현재 Scope에서는 구현하지 않음
```

---

# 28. Assumption 관리

확정되지 않은 조건을 Requirement처럼 작성하지 않는다.

예:

```text
Assumption-001

초기 서비스의 최대 등록 Device 수는
Tenant당 약 1,000대일 것으로 가정한다.

Status:
Needs Validation
```

Assumption은 반드시 향후 검증 대상임을 표시한다.

---

# 29. Open Questions 관리

요구사항 작성 중 결정이 필요한 사항을 별도로 관리한다.

예:

```markdown
## OQ-001

### Question

사용자 한 명이 등록할 수 있는 최대 Device 개수는?

### Related Requirements

FR-DEVICE-001
NFR-SCALE-001

### Status

Open
```

---

# 30. Requirement 작성 절차

다음 순서로 작업한다.

## Step 1. 기존 문서 분석

다음을 확인한다.

```text
Product Definition
Scope
Glossary
Use Cases
Scenarios
기존 Requirements
```

---

## Step 2. Actor 식별

예:

```text
Owner
Installer
Administrator
Device
External System
```

Glossary에 정의된 용어를 우선 사용한다.

---

## Step 3. Functional Requirement 후보 추출

각 Use Case와 Scenario에서 다음을 추출한다.

```text
사용자가 수행할 수 있어야 하는 행동
시스템이 자동으로 수행해야 하는 행동
외부 시스템과의 상호작용
입력
출력
상태 변경
권한
오류 처리
예외 처리
```

---

## Step 4. Functional Requirement 정규화

다음을 확인한다.

```text
중복 제거
Requirement 분리
ID 부여
Actor 확인
Precondition 확인
Failure Case 확인
Acceptance Criteria 작성
```

---

## Step 5. Non-Functional Requirement 분석

각 범주별로 누락된 요구사항을 검토한다.

```text
Performance
Security
Scalability
Availability
Reliability
Maintainability
Observability
Accessibility
Compatibility
Backup
Recovery
Data Integrity
Privacy
Auditability
Deployability
Operability
```

---

## Step 6. 측정 가능성 검증

각 Requirement에 대해 질문한다.

```text
이 Requirement가 구현되었는지 Test로 확인할 수 있는가?
```

확인할 수 없다면 Requirement를 수정한다.

---

## Step 7. Traceability 확인

각 FR에 가능한 경우 다음을 연결한다.

```text
Use Case
Scenario
Business Rule
```

---

## Step 8. 충돌 및 누락 분석

다음을 확인한다.

```text
누락된 User Flow
누락된 Error Flow
누락된 Permission
누락된 Security Requirement
누락된 Recovery Requirement
Requirement 간 충돌
정의되지 않은 용어
```

---

# 31. Deliverables

다음 파일을 생성 또는 수정한다.

```text
docs/requirements/
    functional-requirements.md
    non-functional-requirements.md
```

필요한 경우 다음 파일도 생성할 수 있다.

```text
docs/requirements/
    requirements-traceability.md
    assumptions.md
    open-questions.md
```

권장 구조:

```text
PLAN/reference/      # 초기 문서 분석 결과
GLOSSARY.md

docs/
├── use-cases/
│
├── scenarios/
│
└── requirements/
    ├── functional-requirements.md
    ├── non-functional-requirements.md
    ├── requirements-traceability.md
    ├── assumptions.md
    └── open-questions.md
```

---

# 32. functional-requirements.md 권장 구조

```markdown
# Functional Requirements

## 1. Overview

## 2. Requirement ID Convention

## 3. Authentication

### FR-AUTH-001
...

### FR-AUTH-002
...

## 4. User

### FR-USER-001
...

## 5. Device

### FR-DEVICE-001
...

## 6. Content

## 7. Playlist

## 8. Schedule

## 9. Administration

## 10. External Integration

## 11. Open Issues
```

Domain 구분은 실제 프로젝트의 Glossary와 기능 영역을 기준으로 결정한다.

---

# 33. non-functional-requirements.md 권장 구조

```markdown
# Non-Functional Requirements

## 1. Overview

## 2. Performance

### NFR-PERF-001
...

## 3. Security

### NFR-SEC-001
...

## 4. Scalability

### NFR-SCALE-001
...

## 5. Availability

### NFR-AVAIL-001
...

## 6. Reliability

### NFR-REL-001
...

## 7. Maintainability

### NFR-MAIN-001
...

## 8. Observability

### NFR-OBS-001
...

## 9. Accessibility

### NFR-ACCESS-001
...

## 10. Compatibility

### NFR-COMP-001
...

## 11. Backup

### NFR-BACKUP-001
...

## 12. Recovery

### NFR-RECOVERY-001
...

## 13. Data Integrity

## 14. Privacy

## 15. Auditability

## 16. Deployability

## 17. Operability

## 18. Open Issues
```

---

# 34. Requirement Table

각 문서 상단에는 전체 Requirement를 빠르게 확인할 수 있는 Summary Table을 작성한다.

Functional Requirements 예:

| ID            | Requirement                    | Domain | Priority | Source        | Status |
| ------------- | ------------------------------ | ------ | -------- | ------------- | ------ |
| FR-AUTH-001   | 사용자는 로그인할 수 있어야 한다.            | Auth   | Must     | UC-AUTH-001   | Draft  |
| FR-DEVICE-001 | 사용자는 자신의 Device를 조회할 수 있어야 한다. | Device | Must     | UC-DEVICE-001 | Draft  |

Non-Functional Requirements 예:

| ID            | Category     | Requirement | Target      | Priority | Status |
| ------------- | ------------ | ----------- | ----------- | -------- | ------ |
| NFR-PERF-001  | Performance  | 주요 API 응답시간 | P95 ≤ 500ms | Must     | Draft  |
| NFR-AVAIL-001 | Availability | 서비스 가용성     | ≥ 99.9%     | Must     | Draft  |

---

# 35. Requirement Status

다음 상태를 사용할 수 있다.

```text
Draft
Review
Approved
Implemented
Verified
Deprecated
```

Requirements Definition 단계에서 신규 Requirement의 기본 상태는 다음으로 한다.

```text
Draft
```

---

# 36. 완료 조건 Definition of Done

다음 조건을 모두 확인해야 Requirements Definition 작업을 완료할 수 있다.

```text
[ ] Product Definition을 검토했다.
[ ] Scope를 검토했다.
[ ] Glossary를 검토했다.
[ ] 모든 주요 Use Case를 검토했다.
[ ] 모든 주요 Scenario를 검토했다.

[ ] Functional Requirements가 작성되었다.
[ ] 각 Functional Requirement에 고유 ID가 있다.
[ ] 중복 Requirement가 제거되었다.
[ ] 주요 Requirement에 Acceptance Criteria가 있다.

[ ] Non-Functional Requirements가 작성되었다.
[ ] Performance 요구사항을 검토했다.
[ ] Security 요구사항을 검토했다.
[ ] Scalability 요구사항을 검토했다.
[ ] Availability 요구사항을 검토했다.
[ ] Reliability 요구사항을 검토했다.
[ ] Maintainability 요구사항을 검토했다.
[ ] Observability 요구사항을 검토했다.
[ ] Compatibility 요구사항을 검토했다.
[ ] Backup 요구사항을 검토했다.
[ ] Recovery 요구사항을 검토했다.

[ ] 측정 불가능한 표현을 검토했다.
[ ] 근거 없는 수치를 임의로 생성하지 않았다.
[ ] Requirement와 Architecture 결정을 혼합하지 않았다.
[ ] Requirement 간 충돌을 확인했다.
[ ] 미결정 사항을 Open Question으로 기록했다.
[ ] 가정을 Assumption으로 분리했다.
[ ] 가능한 Requirement에 Source가 연결되어 있다.
[ ] 이후 Feature Definition에서 사용할 수 있는 수준으로 정리되었다.
```

---

# 37. 금지 사항

Requirements 단계에서는 다음 행동을 하지 않는다.

```text
구현 코드 작성
Database Schema 설계
API Endpoint 상세 설계
Class 설계
Module 구조 설계
Framework 선정
Programming Language 선정
Server Product 선정
Cloud Provider 선정
CI/CD 구성
Docker 구성
Infrastructure 구현
UI Component 상세 설계
```

이러한 작업은 이후 Feature Definition 또는 Architecture 단계에서 수행한다.

단, 기존 상위 문서에서 이미 확정된 제약사항은 Requirement의 Constraint로 참조할 수 있다.

---

# 38. 중요한 작성 원칙

항상 다음 원칙을 따른다.

```text
Requirement는 구현보다 먼저 정의한다.

Requirement는 WHAT을 정의한다.
Architecture는 HOW를 정의한다.

한 Requirement에는 하나의 요구사항만 작성한다.

Requirement는 가능한 한 검증 가능해야 한다.

확정되지 않은 숫자를 임의로 만들지 않는다.

기존 Product / Use Case / Scenario와의 추적성을 유지한다.

중복 Requirement를 만들지 않는다.

불명확한 정책을 임의로 결정하지 않는다.

누락된 내용은 TBD 또는 Open Question으로 남긴다.
```

---

# 39. 작업 완료 보고

작업 완료 후 다음 형식으로 결과를 보고한다.

```text
Requirements Definition 완료

Functional Requirements
- 총 Requirement 수:
- Must:
- Should:
- Could:

Non-Functional Requirements
- Performance:
- Security:
- Scalability:
- Availability:
- Reliability:
- Maintainability:
- Observability:
- 기타:

발견된 문제
- Requirement 충돌:
- 누락 가능 Requirement:
- 정의되지 않은 용어:

Open Questions
- 총 개수:

Assumptions
- 총 개수:

생성/수정 파일
- docs/requirements/functional-requirements.md
- docs/requirements/non-functional-requirements.md
- ...
```

Requirement가 불완전한 상태라면 이를 숨기지 말고 명확하게 보고한다.