# Product Definition 작업 지시서

## 작업 목적

서비스 개발을 시작하기 전에 **무엇을 만들 것인지, 왜 만드는지, 누구를 위한 것인지, 어디까지 제공할 것인지**를 명확하게 정의한다.

이 단계에서는 구현 방법을 결정하지 않는다.

다음 단계의 기반이 되는 Product Definition을 작성하는 것이 목적이다.

제품 정의 단계(TASK-00000000)에서는 다음 질문에 명확하게 답할 수 있어야 한다.

```text
누가 사용하는가?
무엇을 해결하는가?
무엇을 제공하는가?
무엇은 제공하지 않는가?
```

기능 구현, API 설계, 화면 설계, 데이터베이스 설계, Architecture 설계보다 Product Definition을 먼저 수행한다.

---

# 1. 기존 자료 확인

작업을 시작하기 전에 프로젝트에 존재하는 관련 자료를 확인한다.

확인 대상:

* README
* 기존 서비스 설명
* 기획 문서
* 요구사항 문서
* 기존 코드
* 기존 화면 설명
* 업무 설명
* 사용자 역할 설명
* 외부 시스템 관련 문서
* 기존 용어 정의
* 프로젝트 관련 Markdown 문서

기존 자료에서 확인할 수 있는 내용은 최대한 재사용한다.

서로 다른 문서에서 내용이 충돌하면 임의로 하나를 선택하지 않는다.

다음 형식으로 표시한다.

```text
확인 필요:
- 문서 A에서는 ...
- 문서 B에서는 ...
- 어떤 정의를 사용할지 확인 필요
```

정보가 없는 경우 임의로 사실을 확정하지 않는다.

다음과 같이 표시한다.

```text
TBD
```

또는:

```text
확인 필요:
- 예상 사용자 수
```

---

# 2. 서비스 정의

다음 항목을 기준으로 서비스를 정의한다.

## Service Name

서비스의 공식 이름을 작성한다.

정해지지 않은 경우:

```text
TBD
```

---

## Service Purpose

서비스가 존재하는 이유를 작성한다.

단순 기능 목록을 작성하지 않는다.

예:

```text
여러 장소에 설치된 디지털 미디어 장비의 콘텐츠와 재생 일정을
원격에서 관리할 수 있도록 한다.
```

---

## Problem Statement

서비스가 해결하려는 실제 문제를 정의한다.

다음 관점에서 작성한다.

* 현재 어떤 문제가 존재하는가
* 사용자는 현재 어떻게 해결하고 있는가
* 기존 방식의 문제는 무엇인가
* 이 서비스가 어떤 부분을 개선하는가

---

## Target Users

서비스의 주요 사용자를 정의한다.

예:

```text
- 서비스 운영자
- 고객
- 현장 설치자
- 시스템 관리자
```

사용자 유형과 Actor는 동일하지 않을 수 있다.

이 단계에서는 비즈니스 관점의 사용자 유형을 정의한다.

구체적인 Actor와 Use Case는 Use Case 정의 단계(TASK-00000002)에서 정의한다.

---

## User Types

사용자 유형별 역할과 책임을 간단하게 정의한다.

예:

```text
Owner
서비스 또는 Device를 소유하고 관리하는 사용자.

Installer
현장에서 Device를 설치하고 최초 등록하는 사용자.

Administrator
서비스 전체를 운영하고 사용자 및 시스템 상태를 관리하는 사용자.
```

아직 권한 세부사항을 정의하지 않는다.

권한 정책은 별도 단계에서 정의한다.

---

# 3. 서비스 제공 가치

사용자가 이 서비스를 사용함으로써 얻는 핵심 가치를 정의한다.

기능 자체가 아니라 결과 중심으로 작성한다.

잘못된 예:

```text
- Playlist 관리 기능 제공
- Schedule 등록 기능 제공
```

권장 예:

```text
- 현장 방문 없이 여러 Device의 콘텐츠를 원격으로 관리할 수 있다.
- 원하는 시간과 조건에 따라 콘텐츠를 자동 재생할 수 있다.
- Device 운영 상태를 중앙에서 확인할 수 있다.
```

---

# 4. 핵심 기능

서비스가 제공해야 하는 상위 수준의 핵심 기능을 정의한다.

이 단계의 기능은 Product Capability 수준으로 작성한다.

예:

```text
- 사용자 인증
- Device 관리
- Content 관리
- Playlist 관리
- Schedule 관리
- Device 원격 제어
- Device 상태 확인
```

다음 수준의 상세 기능은 작성하지 않는다.

```text
X POST /api/device 호출
X Device 테이블 INSERT
X 등록 버튼 클릭
X MQTT topic 생성
```

상세 기능 정의는 기능 설계 단계(TASK-00000008)에서 수행한다.

---

# 5. 서비스 범위

서비스가 책임지는 범위를 명확하게 정의한다.

다음과 같이 작성한다.

```text
In Scope

- 사용자 계정 관리
- Device 등록 및 관리
- 콘텐츠 등록 및 배포
- Playlist 관리
- Schedule 관리
- Device 상태 확인
```

범위는 서비스의 책임 경계를 설명해야 한다.

---

# 6. 서비스 제외 범위

서비스에서 명시적으로 제공하지 않는 기능이나 책임을 정의한다.

```text
Out of Scope

- Device 하드웨어 제조
- 인터넷 회선 제공
- 외부 콘텐츠 제작
- 고객 네트워크 관리
```

Out of Scope는 반드시 작성한다.

명확한 제외 범위가 없으면 LLM이 이후 단계에서 서비스를 임의로 확장할 수 있다.

확정할 수 없는 경우:

```text
TBD
```

로 작성하고 확인 필요 사항에 포함한다.

---

# 7. 예상 사용 환경

서비스가 사용될 환경을 정의한다.

예:

```text
사용자 환경:
- Web Browser
- Android
- iOS

Device 환경:
- Linux 기반 Device
- Raspberry Pi
- Orange Pi

서버 환경:
- Linux Server
- Container 기반 배포
```

아직 확정되지 않은 기술은 임의로 선택하지 않는다.

예를 들어 사용자가 "Mobile Application"만 요구했다면 React Native, Flutter 등을 임의로 확정하지 않는다.

---

# 8. Client / Platform 범위

서비스가 제공될 Platform을 명확하게 구분한다.

다음 표를 사용한다.

| Platform           | 제공 여부          | 설명 |
| ------------------ | -------------- | -- |
| Web                | Yes / No / TBD |    |
| Mobile             | Yes / No / TBD |    |
| Desktop            | Yes / No / TBD |    |
| Device Application | Yes / No / TBD |    |
| Server API         | Yes / No / TBD |    |

Web과 Mobile이 동일한 기능을 제공하는지 여부까지 확정되어 있다면 기록한다.

상세 화면 또는 플랫폼별 기능 차이는 이후 단계에서 정의한다.

---

# 9. 외부 시스템 연동

서비스가 연동해야 하는 외부 시스템을 식별한다.

예:

```text
- ThingsBoard
- OAuth Provider
- Payment Provider
- Cloud Storage
- Notification Service
```

각 시스템에 대해서 최소한 다음을 작성한다.

```text
System:
Purpose:
Direction:
Required / Optional:
Status:
```

예:

```text
System:
ThingsBoard

Purpose:
Device 통신 및 상태 관리

Direction:
Bidirectional

Required / Optional:
Required

Status:
Confirmed
```

아직 확정되지 않은 API나 Protocol을 임의로 설계하지 않는다.

---

# 10. 예상 사용자 규모

현재 알고 있는 정보를 기준으로 예상 사용자 규모를 정의한다.

예:

```text
Initial Users:
100

Expected Users:
10,000

Concurrent Users:
TBD
```

정확한 수치를 알 수 없는 경우 임의로 추정하지 않고 `TBD`로 작성한다.

다만 사용자가 범위만 제공한 경우 그대로 기록할 수 있다.

예:

```text
예상 사용자:
수백 ~ 수천 명
```

---

# 11. 예상 트래픽

현재 예상할 수 있는 상위 수준의 트래픽 특성을 기록한다.

예:

```text
- 일반 사용자 API 요청
- Device Heartbeat
- Device 상태 업데이트
- 콘텐츠 다운로드
- 실시간 제어 메시지
```

가능한 경우 다음도 기록한다.

```text
Expected Request Rate:
Expected Concurrent Connections:
Expected Device Count:
Expected Data Transfer:
```

정보가 없으면 `TBD`로 처리한다.

이 단계에서 성능 Architecture를 임의로 설계하지 않는다.

---

# 12. 운영 환경

예상 운영 환경을 정의한다.

예:

```text
Development
Staging
Production
```

현재 확인된 사항만 작성한다.

필요하면 다음을 포함한다.

```text
Hosting:
Cloud / On-Premise / Hybrid / TBD

Region:
TBD

Availability Requirement:
TBD

Backup Requirement:
TBD
```

Server 제품, Cloud Vendor, DBMS 등 구체적인 Architecture 선택은 아직 결정되지 않았다면 확정하지 않는다.

Architecture는 시스템 아키텍처 설계 단계(TASK-00000007)에서 정의한다.

---

# 13. 비즈니스 제약사항

서비스에 영향을 주는 비기술적 제약사항을 정의한다.

예:

```text
- 개발 인원
- 개발 일정
- 운영 비용
- 라이선스 비용
- 개인정보 관련 요구사항
- 법적 요구사항
- 특정 외부 서비스 사용 의무
- 기존 시스템 호환성
- 특정 고객 요구사항
```

기술 제약사항과 비즈니스 제약사항을 가능하면 구분한다.

예:

```text
Business Constraints

- 초기 운영비는 월 XXX 이하
- 1차 버전은 XXX까지 출시

Technical Constraints

- 기존 ThingsBoard 시스템과 연동 필요
- 기존 Device Application과 호환 필요
```

---

# 14. Product Definition 문서 생성

다음 파일을 생성한다.

```text
PLAN/reference/product-definition.md
```

문서 구조는 다음을 기본으로 한다.

```text
# Product Definition

## 1. Product Overview

### Service Name
### Service Purpose
### Problem Statement

## 2. Target Users

### Target Users
### User Types

## 3. Value Proposition

## 4. Core Capabilities

## 5. Platforms

## 6. External Systems

## 7. Expected Scale

### Users
### Traffic
### Devices

## 8. Operating Environment

## 9. Business Constraints

## 10. Assumptions

## 11. TBD

## 12. Open Questions
```

---

# 15. Scope 문서 생성

다음 파일을 생성한다.

```text
PLAN/reference/scope.md
```

기본 구조:

```text
# Product Scope

## 1. Scope Overview

## 2. In Scope

## 3. Out of Scope

## 4. Platform Scope

### Web
### Mobile
### Desktop
### Device
### Server

## 5. External System Boundary

## 6. Responsibility Boundary

## 7. Future Scope

## 8. TBD

## 9. Open Questions
```

`Future Scope`는 현재 범위에 포함되지 않지만 향후 제공 가능성이 명확히 언급된 내용만 작성한다.

LLM이 임의로 미래 기능을 제안하여 추가하지 않는다.

---

# 16. Glossary 작성

서비스 내부에서 사용되는 주요 용어를 다음 파일에 **추가**한다.

```text
GLOSSARY.md
```

* 파일이 이미 있으면 기존 내용을 지우거나 덮어쓰지 않고, 새 용어만 추가한다.
* 파일이 없으면 새로 생성한다.

예:

```text
Device
Content
Playlist
Schedule
Owner
Installer
Administrator
```

용어 정의는 다음 형식을 사용한다.

```text
## Device

Definition:
서비스에 연결되어 콘텐츠를 재생하거나 명령을 수행하는 물리적 장치.

Notes:
서버 또는 사용자 Client를 의미하지 않는다.

Related Terms:
- Owner
- Content
- Schedule
```

필요한 경우 다음 항목을 사용할 수 있다.

```text
Term:
Definition:
Aliases:
Not Meaning:
Related Terms:
```

---

# 17. 용어 정의 규칙

같은 개념에 여러 단어를 사용하지 않는다.

예:

```text
Device
Terminal
Player
Client Device
```

가 같은 의미라면 하나를 공식 용어로 선택한다.

예:

```text
Official Term:
Device

Aliases:
Terminal
Player

Usage Rule:
모든 공식 문서에서는 Device를 사용한다.
```

반대로 동일한 단어가 서로 다른 의미로 사용되고 있다면 반드시 분리한다.

예:

```text
Client
```

가 사용자 Application과 고객을 동시에 의미한다면 사용하지 않거나 각각 명확한 이름으로 변경한다.

예:

```text
Client Application
Customer
```

---

# 18. Glossary 우선 적용 규칙

이후 작성되는 모든 문서에서는 `GLOSSARY.md`에 정의된 공식 용어를 우선 사용한다.

다음 문서에 동일하게 적용한다.

* Product Definition
* Requirements
* Use Cases
* Scenarios
* Feature Definition
* API Definition
* Screen Definition
* Architecture
* Test Cases

용어가 `GLOSSARY.md`와 충돌하는 경우 임의로 새로운 의미를 사용하지 않는다.

새로운 개념이 필요하면 먼저 Glossary에 추가한다.

---

# 19. Assumption 관리

명확한 근거 없이 필요한 전제를 사실처럼 작성하지 않는다.

필요한 경우 별도로 Assumption으로 관리한다.

예:

```text
Assumption:
모든 Device는 인터넷 연결이 가능하다고 가정한다.

Validation Required:
실제 현장 설치 환경에서 확인 필요.
```

Assumption과 확정 요구사항을 구분한다.

---

# 20. TBD 관리

확정되지 않은 사항은 숨기지 말고 명시적으로 관리한다.

예:

```text
## TBD

- 최대 Device 수
- 동시 사용자 수
- 지원 Mobile OS 최소 버전
- Production Hosting 환경
```

TBD는 이후 단계에서 임의로 결정하지 않도록 한다.

---

# 21. Open Questions

Product Definition을 완료하기 위해 추가 확인이 필요한 사항을 별도로 정리한다.

예:

```text
## Open Questions

1. 한 Owner가 여러 Device를 소유할 수 있는가?
2. 하나의 Device를 여러 Owner가 공유할 수 있는가?
3. Content 저장 용량 제한이 존재하는가?
4. Mobile과 Web은 동일한 기능을 제공하는가?
```

질문에 대한 답을 알 수 없는 경우 문서 작성을 중단하지 않는다.

가능한 범위까지 문서를 작성하고 해당 항목을 Open Questions로 남긴다.

---

# 22. 작성 금지 사항

제품 정의 단계에서는 다음 작업을 하지 않는다.

* API Endpoint 설계
* Database Schema 설계
* Table / Column 정의
* 화면 상세 설계
* Class 설계
* Module 설계
* Programming Language 결정
* Framework 결정
* Server 제품 결정
* Cloud Vendor 결정
* Architecture 결정
* CI/CD 설계
* 상세 권한 정책 설계
* 세부 기능 구현 방법 결정

사용자가 이미 확정한 내용은 기록할 수 있지만, LLM이 새로운 기술 결정을 임의로 추가해서는 안 된다.

---

# 23. 범위 확장 금지

LLM은 서비스 설명을 보고 "있으면 좋아 보이는 기능"을 임의로 추가하지 않는다.

예:

```text
사용자가 요구하지 않은 경우 임의 추가 금지:

- AI 추천
- 결제
- SNS 로그인
- Push Notification
- 통계 Dashboard
- Chat
- Multi Tenant
- Audit Log
```

필요성이 발견되더라도 Product Scope에 바로 포함하지 않는다.

다음처럼 보고한다.

```text
Potential Requirement:
- Audit Log가 필요할 가능성이 있음

Reason:
- Administrator가 Device 변경 이력을 확인해야 할 가능성이 있음

Status:
확인 필요
```

---

# 24. 문서 간 일관성 검증

세 문서를 작성한 후 다음을 검증한다.

## Product ↔ Scope

Product Definition의 핵심 기능이 Scope에 포함되어 있는지 확인한다.

## Scope ↔ Out of Scope

같은 기능이 In Scope와 Out of Scope에 동시에 존재하지 않는지 확인한다.

## Product ↔ Glossary

Product Definition에서 사용하는 주요 도메인 용어가 Glossary에 정의되어 있는지 확인한다.

## Terminology

같은 개념에 서로 다른 용어가 사용되지 않는지 확인한다.

## User Coverage

모든 주요 사용자 유형이 서비스에서 어떤 가치를 얻는지 확인한다.

## Boundary

서비스와 외부 시스템 사이의 책임이 가능한 범위에서 명확한지 확인한다.

---

# 25. Exit Criteria

다음 질문에 명확하게 답할 수 있어야 한다.

```text
누가 사용하는가?
무엇을 해결하는가?
무엇을 제공하는가?
무엇은 제공하지 않는가?
```

추가로 다음 사항을 확인한다.

* 서비스 목적이 한두 문장으로 설명 가능하다.
* 대상 사용자가 정의되어 있다.
* 주요 사용자 유형이 정의되어 있다.
* 핵심 제공 가치가 정의되어 있다.
* 핵심 기능이 상위 수준에서 정의되어 있다.
* In Scope가 정의되어 있다.
* Out of Scope가 정의되어 있다.
* 지원 Platform이 정의되어 있거나 TBD로 표시되어 있다.
* 외부 시스템 연동 여부가 정의되어 있다.
* 예상 사용자 규모가 정의되어 있거나 TBD이다.
* 예상 트래픽이 정의되어 있거나 TBD이다.
* 운영 환경이 정의되어 있거나 TBD이다.
* 비즈니스 제약사항이 기록되어 있다.
* 주요 서비스 용어가 Glossary에 정의되어 있다.
* 문서 간 용어가 일관된다.
* 미확정 사항이 TBD 또는 Open Questions로 분리되어 있다.

---

# 26. Deliverables

최종적으로 다음 파일을 생성한다.

```text
PLAN/reference/
    ├── product-definition.md
    └── scope.md
GLOSSARY.md            # 기존 내용에 추가 (덮어쓰지 않음)
```

각 파일의 역할은 다음과 같다.

```text
product-definition.md
서비스가 무엇이며 왜 존재하는지를 정의한다.

scope.md
서비스가 어디까지 책임지고 어디부터 책임지지 않는지를 정의한다.

GLOSSARY.md
프로젝트 전체에서 사용할 공식 도메인 용어와 의미를 정의한다.
```

---

# 27. 완료 조건

다음 조건을 모두 만족하면 제품 정의 단계를 완료한 것으로 판단한다.

* `PLAN/reference/product-definition.md`가 생성되어 있다.
* `PLAN/reference/scope.md`가 생성되어 있다.
* `GLOSSARY.md`가 생성되어 있다.
* 서비스 목적이 명확하다.
* 해결하려는 문제가 명확하다.
* 대상 사용자가 정의되어 있다.
* 사용자 유형이 정의되어 있다.
* 서비스 제공 가치가 정의되어 있다.
* 핵심 기능이 정의되어 있다.
* In Scope가 정의되어 있다.
* Out of Scope가 정의되어 있다.
* Platform 범위가 정의되어 있다.
* 외부 시스템 연동 여부가 정의되어 있다.
* 예상 규모와 운영 조건이 정의되어 있거나 TBD 처리되어 있다.
* 주요 도메인 용어가 Glossary에 정의되어 있다.
* 동일한 개념에 서로 다른 용어를 사용하지 않는다.
* 확정되지 않은 내용을 LLM이 임의로 결정하지 않았다.
* TBD와 Open Questions가 명시되어 있다.
* 이후 단계에서 사용할 수 있을 정도로 서비스의 경계가 명확하다.

---

# 28. 작업 결과 보고

작업 완료 후 다음 형식으로 결과를 보고한다.

```text
Product Definition 완료 (TASK-00000000)

생성/수정 파일:
- PLAN/reference/product-definition.md
- PLAN/reference/scope.md
- GLOSSARY.md

정의된 주요 사용자:
- ...
- ...

정의된 핵심 기능:
- ...
- ...

In Scope:
- ...

Out of Scope:
- ...

정의된 주요 용어:
- Device
- Content
- Playlist
- Schedule
- ...

TBD:
- ...
- ...

확인 필요 사항:
- ...
- ...

Product Definition Exit Criteria:
PASS / PARTIAL / FAIL
```

`PARTIAL` 또는 `FAIL`인 경우 충족되지 않은 Exit Criteria를 명확하게 기록한다.

---

# 핵심 작업 원칙

제품 정의 단계에서는 다음 순서를 따른다.

```text
Existing Information
        ↓
Problem
        ↓
Target User
        ↓
Value
        ↓
Core Capability
        ↓
Scope / Boundary
        ↓
Terminology
        ↓
TBD / Open Questions
        ↓
Validation
```

구현 방법에서 출발하지 않는다.

```text
Framework → API → DB → Feature
```

방식으로 서비스를 역으로 정의하지 않는다.

항상:

```text
Why → Who → What → Boundary
```

를 먼저 정의한다.

이 단계에서 결정된 Product Definition, Scope, Glossary를 이후 모든 개발 단계의 기준 문서로 사용한다.

특히 **`GLOSSARY.md`를 단순 용어 설명 파일이 아니라 “이후 모든 문서에서 사용하는 공식 용어 사전”으로 규정**하는 것이 중요합니다. 이렇게 해두면 Use Case 정의 단계에서도 `Owner`, `Customer`, `User`, `Client` 같은 용어가 뒤섞이는 문제를 상당히 줄일 수 있습니다.
