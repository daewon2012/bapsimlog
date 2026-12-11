# Functional Specification 작업 지시서

## 1. 목적

현재 프로젝트의 기능을 **Clean Architecture의 4개 계층(EBR → ABR → IA → FD)** 순서로 단계적으로 설계한다.

용어는 `GLOSSARY.md`를 따른다.

| 약어 | 명칭 | 한 줄 정의 |
|---|---|---|
| EBR | Enterprise Business Rule | 기술·Application과 무관하게 항상 성립하는 비즈니스 규칙과 개념 |
| ABR | Application Business Rule | 하나의 Use Case를 달성하기 위한 Application 처리 흐름 |
| IA | Interface Adapters | ABR과 외부 세계 사이의 데이터·호출 형식 변환 |
| FD | Frameworks & Drivers | UI, Web Server, Database, OS / Device, 외부 시스템 등 실제 외부 요소 |

이 단계의 목적은 단순한 기능 목록을 만드는 것이 아니라,

* 어떤 비즈니스 규칙이 시스템의 중심(EBR)인지
* 각 Use Case가 어떤 처리 흐름(ABR)으로 수행되는지
* 외부 입출력이 어떻게 변환(IA)되는지
* 어떤 외부 요소와 플랫폼(FD)이 필요한지
* 각 기능의 입력과 출력, Actor와 권한은 무엇인지
* 어떤 Requirement / Use Case / Scenario와 연결되는지
* 이후 개발 Task(EBR → ABR → IA → FD)로 어떻게 연결되는지

를 명확히 하는 것이다.

Functional Specification은 실제 개발 Task 생성의 직접적인 입력 문서로 사용한다.

---

## 2. 전체 개발 흐름에서의 위치

```text
Use Case
    ↓
Scenario
    ↓
Requirements
    ↓
Domain & Data Model           ← EBR의 기준
    ↓
Security & Compliance Design
    ↓
System Architecture Design    ← Technology Stack 확정
    ↓
Functional Specification      ← 현재 단계 (EBR → ABR → IA → FD)
    ↓
Security Architecture Design  ← 이 단계의 진입점(IA), 외부 연동(FD)에 보안 통제 설계
    ↓
Database Design               ← 이 단계의 Port, Gateway, 입력 형식을 기반으로 Table·Constraint·Index 설계
    ↓
배포 / 운영 / 테스트 / 개발 환경 설계
    ↓
개발 TASK 생성 → EBR → ABR → IA → FD 개발
```

이 단계에서는 **무엇을(What)** 제공하는지와 **어느 계층의 책임인지**를 정의한다.

Domain, Security, Architecture는 이미 확정된 상태이므로 **그 결정을 그대로 따르고**, 기능 설계 중 발견한 문제는 해당 문서를 임의로 바꾸지 않고 `open-questions.md`에 기록한다.

보안 아키텍처 설계(`{TEMPLATE}/docs/architecture-security.md`)와 Database 설계(`{TEMPLATE}/docs/database.md`)는 이 단계의 결과를 입력으로 사용한다. 따라서 Table·Column 구조를 이 단계에서 정하지 않고, Database 설계에 필요한 정보(Port Method, 목록 조건, 입력 형식, 오류 코드)를 빠짐없이 정의한다.

---

## 3. 작업 전 확인할 문서

작업 시작 전에 다음 문서를 확인한다.

```text
GLOSSARY.md
PLAN/reference/                   # 초기 문서 분석 결과
docs/use-cases/
docs/scenarios/
docs/requirements/
    functional-requirements.md
    non-functional-requirements.md
    requirements-traceability.md
docs/domain/                       # EBR 설계의 기준
docs/security/                     # 권한, 데이터 보호 정책
docs/architecture/                 # Application 구성, Technology Stack, 공통 기반 기능
```

존재하는 경우 다음도 확인한다.

```text
PLAN/reference/research/
AGENTS.md
TASKS.md
```

입력 문서에 없는 기능을 임의로 추가하지 않는다.
필요하다고 판단되는 기능은 `assumptions.md` 또는 `open-questions.md`에 기록한다.

---

## 4. Deliverables (결과물)

`docs/features/` 폴더 하위에 다음 결과물 문서를 작성한다.

```text
docs/features/
├── README.md                      # Application / Module 구성 및 전체 기능 Map
├── ebr/
│   └── {domain}.md                # 1단계: Domain별 EBR
├── abr/
│   └── {domain}.md                # 2단계: Domain별 ABR
├── ia/
│   └── {domain}.md                # 3단계: Domain별 IA
├── fd/
│   ├── backend.md                 # 4단계: Platform별 FD
│   ├── web.md
│   ├── mobile.md
│   └── desktop.md
├── platform-specific-features.md  # 플랫폼별 차이 정리
├── feature-traceability.md        # Requirement ↔ Feature 추적표
├── dependencies.md                # 계층 간 의존, Port 목록, 공통 기반 기능 사용
├── assumptions.md
└── open-questions.md
```

* `{domain}`은 Use Case의 DOMAIN과 동일한 이름을 소문자로 사용한다. (예: `ebr/device.md`)
* 프로젝트에 존재하지 않는 Platform 문서는 작성하지 않는다.

---

## 5. 4계층 구조와 의존성 규칙

### 5.1 계층 구조

```text
┌────────────────────────────────────────────────────────┐
│ FD  Frameworks & Drivers                               │
│     UI, Web Server, DB, OS / Device, 외부 시스템          │
│   ┌────────────────────────────────────────────────┐   │
│   │ IA  Interface Adapters                         │   │
│   │     Controller, Presenter, Gateway, Mapper     │   │
│   │   ┌────────────────────────────────────────┐   │   │
│   │   │ ABR  Application Business Rule         │   │   │
│   │   │      Use Case 처리 흐름, Port            │   │   │
│   │   │   ┌────────────────────────────────┐   │   │   │
│   │   │   │ EBR  Enterprise Business Rule  │   │   │   │
│   │   │   │      Entity, Value Object,     │   │   │   │
│   │   │   │      규칙, 상태 전이              │   │   │   │
│   │   │   └────────────────────────────────┘   │   │   │
│   │   └────────────────────────────────────────┘   │   │
│   └────────────────────────────────────────────────┘   │
└────────────────────────────────────────────────────────┘
```

| 계층 | 책임 | 변경 이유 | 검증 방법 |
|---|---|---|---|
| EBR | 비즈니스 개념, 규칙, 불변 조건 | 비즈니스 정책 변경 | Unit Test |
| ABR | Use Case 처리 흐름 조율, Port 정의 | 업무 절차 변경 | Unit Test (Port Mock) |
| IA | 외부 형식 ↔ 내부 형식 변환, 호출 연결 | API·화면·저장 형식 변경 | Unit / Contract Test |
| FD | 실제 외부 요소와의 연동 | 기술·플랫폼·외부 시스템 변경 | Integration / E2E Test |

### 5.2 의존성 규칙 (Dependency Rule)

의존성은 항상 **바깥에서 안쪽으로만** 향한다.

```text
FD  →  IA  →  ABR  →  EBR
```

* EBR은 다른 어떤 계층도 알지 못한다.
* ABR은 EBR만 사용하고, 외부 자원은 **Port(Interface)** 로만 요청한다.
* IA는 ABR을 호출(Inbound)하거나 ABR의 Port를 구현(Outbound)한다.
* FD는 IA를 통해서만 내부와 연결된다.
* 안쪽 계층의 기능 정의에 바깥 계층의 용어(Framework, SQL, HTTP, 화면 요소)를 사용하지 않는다.

---

## 6. 4단계 설계 절차 개요

설계는 반드시 **안쪽 계층부터 바깥 계층 순서**로 진행한다.
각 단계는 이전 단계의 결과물을 입력으로 사용하며, 단계별 완료 조건을 만족한 후 다음 단계로 넘어간다.

| 단계 | 계층 | 주요 입력 | 주요 결과물 | 결과 위치 |
|---|---|---|---|---|
| 0 | 준비 | Requirements, Use Case, Scenario | Application / Module / Domain 목록 | `README.md` |
| 1 | EBR | Requirements, Use Case | 비즈니스 규칙, 개념, 상태 | `ebr/` |
| 2 | ABR | 1단계 결과, Use Case Flow | Use Case 처리 흐름, Port 목록 | `abr/` |
| 3 | IA | 2단계 결과, Scenario | Controller / Presenter / Gateway 정의 | `ia/` |
| 4 | FD | 3단계 결과, Non-Functional Requirements, Architecture | 외부 요소, 사용 기술, 플랫폼 요구 | `fd/`, `platform-specific-features.md` |
| 5 | 마무리 | 1~4단계 결과 | 추적표, 의존 관계, 미결 사항 | 나머지 문서 |

바깥 계층 설계 중 안쪽 계층의 누락을 발견하면 해당 단계로 돌아가 보완한 뒤 진행한다.

---

## 7. 0단계: 준비

### 7.1 작업 내용

1. Requirements, Use Case, Scenario를 읽고 Actor, Domain, Platform 목록을 정리한다.
2. Application(독립 실행 단위)과 Module(Application 내부 기능 영역)을 식별한다.
3. `README.md`에 Application / Module 구성과 각 책임을 작성한다.

### 7.2 완료 조건

* [ ] 모든 Use Case의 DOMAIN이 하나 이상의 Module에 배정되어 있다.
* [ ] 대상 Platform 목록이 확정되어 있다.

---

## 8. 1단계: EBR 설계

### 8.1 정의

EBR은 **기술, 플랫폼, Application과 관계없이 항상 참인 비즈니스 개념과 규칙**이다.
Database, Network, UI, 심지어 Application이 바뀌어도 EBR은 변경되지 않아야 한다.

### 8.2 도출 대상

* Entity 및 Value Object 후보와 핵심 속성
* Business Rule, Validation Rule, 불변 조건(Invariant)
* 상태와 상태 전이 규칙
* 계산, 판정, 정책 (예: 신호 품질 등급 산정, 만료 판정)
* Domain Event 후보

### 8.3 도출 방법

* Requirement의 "~해야 한다 / ~할 수 없다" 문장에서 규칙을 추출한다.
* Use Case의 Precondition, Postcondition, Exception Flow에서 불변 조건과 상태를 추출한다.
* 명사(개념)는 Entity / Value Object 후보로, 동사 + 조건은 Rule로 정리한다.

### 8.4 작성 규칙

* 입력과 출력은 Domain 개념으로만 표현한다.
* 저장, 조회, 전송, 화면 표시 등 외부 I/O를 포함하지 않는다.
* Entity, Aggregate 경계, Value Object, 상태 전이는 `docs/domain/`의 정의를 따르고, 이름도 동일하게 사용한다.

### 8.5 완료 조건

* [ ] 모든 Functional Requirement의 비즈니스 규칙이 EBR에 반영되어 있다.
* [ ] EBR 정의에 기술·외부 I/O 용어가 없다.

---

## 9. 2단계: ABR 설계

### 9.1 정의

ABR은 **하나의 Use Case를 달성하기 위한 Application 처리 흐름**이다.
EBR을 조합하고, 필요한 외부 자원은 Port를 통해 요청한다.

### 9.2 도출 대상

* Use Case 단위 처리 흐름 (Command / Query)
* 권한 확인 시점, Transaction 경계
* EBR 적용 순서와 실패 처리
* Outbound Port (예: `DeviceRepository`, `WifiScanner`, `NotificationSender`)
* Domain Event 발행 시점

### 9.3 도출 방법

* Use Case 1개의 Main Flow를 ABR 1개로 정의하는 것을 원칙으로 한다.
* Alternative / Exception Flow는 ABR의 분기와 Failure로 반영한다.
* 흐름 중 외부 자원이 필요한 지점마다 Port를 정의한다.

### 9.4 작성 규칙

Port는 **역할 이름**으로 정의하고 구현 기술을 적지 않는다.

잘못된 예:

```text
MySQL에 Device를 INSERT 한다.
REST로 Push Server를 호출한다.
```

올바른 예:

```text
DeviceRepository Port를 통해 Device를 저장한다.
NotificationSender Port를 통해 등록 완료를 알린다.
```

Repository Port의 Method는 Database 설계의 Access Pattern 입력이 되므로 **조회 조건을 Method에 드러낸다.**

```text
DeviceRepository.findByPublicId(publicId)
DeviceRepository.findByTenant(tenantId, status, sort, page)
DeviceRepository.existsBySerialNumber(tenantId, serialNumber)
```

### 9.5 완료 조건

* [ ] 모든 Use Case가 하나 이상의 ABR과 연결되어 있다.
* [ ] ABR이 사용하는 모든 외부 자원이 Port로 정의되어 있다.
* [ ] ABR 정의에 SQL, HTTP Status, 화면 요소 등 구현 세부가 없다.

---

## 10. 3단계: IA 설계

### 10.1 정의

IA는 **ABR과 외부 세계 사이에서 데이터와 호출 형식을 변환**하는 계층이다.
비즈니스 판단을 하지 않고, 변환과 연결만 담당한다.

### 10.2 유형

| 방향 | 유형 | 역할 |
|---|---|---|
| Inbound | Controller | 외부 요청(API, UI Event, Scheduler, Message)을 ABR 입력으로 변환하여 호출 |
| Inbound | Presenter / ViewModel | ABR 출력을 화면·응답 형식으로 변환 |
| Outbound | Gateway | ABR의 Port를 구현하고 FD 호출 형식으로 변환 (Repository 구현 등) |
| 공통 | Mapper | DTO ↔ Domain 변환, 외부 오류 ↔ Business 오류 변환 |

### 10.3 도출 방법

* Scenario의 사용자 행동·화면·API 호출마다 Inbound IA(Controller, Presenter)를 정의한다.
* 2단계에서 정의한 Port마다 Outbound IA(Gateway)를 정의한다.
* 요청·응답 형식, 오류 변환 규칙을 정의한다.

### 10.4 작성 규칙

* Controller는 **호출하는 ABR**을, Gateway는 **구현하는 Port**를 반드시 명시한다.
* 비즈니스 규칙과 분기를 넣지 않는다.
* 형식(필드, 오류 코드)은 정의하되, 구체적인 Framework 사용 방식은 적지 않는다.
* Database 설계의 입력이 되도록 다음을 명시한다.
  * Controller의 입력 필드별 필수 여부, 길이, 형식, 허용 값
  * 목록 API·목록 화면의 필터 조건, 정렬 기준, Paging 방식(Offset / Cursor)
  * Gateway의 Data Mapping은 Domain 속성 기준으로 작성하고, 저장 형식(Table·Column)은 Database 설계에서 확정한다.

### 10.5 완료 조건

* [ ] 모든 Port에 대응하는 Gateway가 있다.
* [ ] Scenario의 모든 외부 입력에 대응하는 Controller가 있다.
* [ ] 모든 IA에 Data Mapping과 Error Mapping이 정의되어 있다.

---

## 11. 4단계: FD 설계

### 11.1 정의

FD는 **시스템이 사용하는 실제 외부 요소**이다.
UI, Web Server, Database, Message Broker, OS / Device API, 외부 서비스 등이 해당한다.

### 11.2 유형

| 유형 | 예 |
|---|---|
| UI | Web 화면, Mobile 화면, Desktop 창 |
| Web / Server | HTTP Server, Scheduler, CLI 실행 환경 |
| Persistence | Database, Cache, File System |
| Messaging | Message Broker, Push, Email |
| OS / Device | Wi-Fi Adapter, GPS, Bluetooth, 권한 시스템 |
| External System | 외부 API, 인증 Provider, 결제 |

### 11.3 도출 방법

* 3단계의 각 IA가 연결되는 외부 요소를 식별한다.
* 외부 요소에 요구되는 **능력(Capability)과 제약**을 정의한다. (예: "주변 AP의 SSID, BSSID, RSSI, Channel을 수집할 수 있어야 한다")
* Non-Functional Requirements(성능, 가용성, 호환성)를 FD 요구로 반영한다.
* Platform별로 지원 여부, 권한, API 제약이 다르면 Platform-Specific Feature로 분리한다.

### 11.4 작성 규칙

* **필요한 능력과 제약**을 정의하고, 사용할 기술은 `docs/architecture/`의 Technology Stack과 ADR에서 확정된 것을 기록한다.
* Architecture에서 정해지지 않은 기술이 필요하면 임의로 선택하지 않고 `open-questions.md`에 기록한다.
* Platform 차이는 원칙적으로 FD(필요 시 IA)에서만 발생해야 한다. EBR / ABR이 Platform에 따라 달라져야 한다면 `open-questions.md`에 기록한다.

### 11.5 완료 조건

* [ ] 모든 IA가 연결되는 FD가 정의되어 있다.
* [ ] Platform별 차이와 미지원 시 처리 방식이 `platform-specific-features.md`에 정리되어 있다.
* [ ] 모든 FD에 Architecture에서 확정된 사용 기술이 기록되어 있거나, 미정 항목이 `open-questions.md`에 기록되어 있다.

---

## 12. 계층 분류 판단 기준

기능의 계층이 애매하면 다음 순서로 판단한다.

```text
Q1. 실제 외부 요소(화면, Server, DB, OS, 외부 시스템) 자체인가?           → FD
Q2. 내부와 외부 사이의 형식 변환·호출 연결만 담당하는가?                   → IA
Q3. 여러 단계를 조율하여 하나의 Use Case를 완료하는가?                     → ABR
Q4. 기술·Application과 무관하게 항상 성립하는 규칙·개념·계산인가?           → EBR
```

하나의 기능이 여러 질문에 해당하면 **기능을 분리**한다.

| 기능 설명 | 계층 | 이유 |
|---|---|---|
| Device 이름은 1~50자여야 한다 | EBR | 기술 무관 규칙 |
| RSSI 값으로 신호 품질 등급을 산정한다 | EBR | 계산 규칙 |
| Device를 등록하고 등록 완료 Event를 발행한다 | ABR | Use Case 흐름 조율 |
| 스캔 결과를 분석하여 진단 결과를 생성한다 | ABR | EBR 조합 |
| 등록 요청 Body를 등록 Command로 변환한다 | IA (Controller) | 형식 변환 |
| `DeviceRepository` Port를 구현한다 | IA (Gateway) | Port 구현 |
| Device 정보를 영구 저장한다 | FD (Persistence) | 외부 요소 |
| Android에서 주변 AP 목록을 수집한다 | FD (OS / Device) | 외부 요소 |

---

## 13. 공통 기반 기능과의 구분

| 구분 | 정의 | 관리 문서 |
|---|---|---|
| EBR | 프로젝트 고유의 **비즈니스** 규칙과 개념 | `docs/features/ebr/` |
| 공통 기반 기능 | 여러 Module이 공통으로 사용하는 **기술적** 관심사 (Logging, Configuration, Exception Handling, 인증 기반 등) | `docs/architecture/` |

* Logging, Configuration, Common Response 등은 EBR로 정의하지 않는다.
* ABR / IA / FD가 공통 기반 기능을 필요로 하면 `Dependencies` 항목에 기록한다.
* Architecture에 정의되지 않은 공통 기반 기능이 필요하면 `dependencies.md`에 후보로 남기고 `open-questions.md`에 기록한다.

---

## 14. Feature ID 규칙

Feature ID는 다음 형식을 사용한다.

```text
{LAYER}-{DOMAIN}-{NUMBER}
```

| LAYER | 의미 |
|---|---|
| EBR | Enterprise Business Rule |
| ABR | Application Business Rule |
| IA | Interface Adapters |
| FD | Frameworks & Drivers |

예:

```text
EBR-DEVICE-001
ABR-DEVICE-001
IA-DEVICE-001
FD-DEVICE-001
```

* DOMAIN은 Use Case ID의 DOMAIN과 동일하게 사용한다.
* 번호는 LAYER + DOMAIN 조합별로 `001`부터 순차적으로 부여한다.
* Platform-Specific Feature는 상위 FD ID 뒤에 Platform을 붙인다.

```text
FD-SCAN-001-ANDROID
FD-SCAN-001-WINDOWS
```

---

## 15. Feature 작성 형식

### 15.1 공통 항목

모든 Feature는 다음 항목을 작성한다.

```markdown
## {FEATURE-ID} {Feature Name}

### Layer
EBR | ABR | IA | FD

### Application / Module
### Description
### Actor / Permission
### Input
### Output
### Failure / Exception
### Dependencies
### Related Requirements
### Related Use Cases
### Related Scenarios
### Priority
Must | Should | Could
### Acceptance Criteria
```

### 15.2 계층별 추가 항목

| 계층 | 추가 항목 |
|---|---|
| EBR | `Rules` (규칙·불변 조건), `States` (해당 시), `Events` (해당 시) |
| ABR | `Flow`, `EBR Used`, `Ports Required`, `Transaction Boundary`, `Events` |
| IA | `Direction` (Inbound / Outbound), `Type` (Controller / Presenter / Gateway / Mapper), `Calls ABR` 또는 `Implements Port`, `Data Mapping`, `Error Mapping` |
| FD | `Type`, `Connected IA`, `Required Capabilities`, `Constraints`, `Platforms`, `Technology` (Architecture에서 확정된 기술 + 근거 ADR) |

---

## 16. 작성 예제

### EBR-DEVICE-001 Device 등록 규칙

#### Layer
EBR

#### Description
Device 등록 시 반드시 만족해야 하는 규칙을 정의한다.

#### Rules
* Device Serial Number는 Tenant 내에서 유일해야 한다.
* Device 이름은 1~50자여야 한다.
* 신규 Device의 초기 상태는 `PENDING`이다.

#### Failure / Exception
* 이름 길이 위반 → `INVALID_DEVICE_NAME`

#### Related Requirements
FR-DEVICE-001

#### Acceptance Criteria
* 51자 이름으로 생성하면 `INVALID_DEVICE_NAME` 오류가 발생한다.

---

### ABR-DEVICE-001 Device 등록 처리

#### Layer
ABR

#### Actor / Permission
Tenant Admin / `device:create`

#### Flow
1. 요청자의 `device:create` 권한을 확인한다.
2. `DeviceRepository`로 Serial Number 중복 여부를 확인한다.
3. EBR-DEVICE-001 규칙으로 Device를 생성한다.
4. `DeviceRepository`로 Device를 저장한다.
5. `DeviceRegistered` Event를 발행한다.

#### EBR Used
EBR-DEVICE-001

#### Ports Required
`DeviceRepository`, `EventPublisher`

#### Transaction Boundary
2~4단계를 하나의 Transaction으로 처리한다.

#### Failure / Exception
* 권한 없음 → `FORBIDDEN`
* Serial Number 중복 → `DEVICE_ALREADY_EXISTS`

#### Related Use Cases
UC-DEVICE-001

---

### IA-DEVICE-001 Device 등록 Controller

#### Layer
IA

#### Direction / Type
Inbound / Controller

#### Calls ABR
ABR-DEVICE-001

#### Data Mapping
등록 요청(Serial Number, 이름) → 등록 Command, 등록된 Device → 등록 응답

#### Error Mapping
* `DEVICE_ALREADY_EXISTS` → 중복 오류 응답 (예: 409)
* `INVALID_DEVICE_NAME` → 입력 오류 응답 (예: 400)
* `FORBIDDEN` → 권한 오류 응답 (예: 403)

---

### IA-DEVICE-002 Device Gateway

#### Layer
IA

#### Direction / Type
Outbound / Gateway

#### Implements Port
`DeviceRepository`

#### Data Mapping
Device ↔ 저장 Record (Device의 모든 속성 저장, Table·Column은 Database 설계에서 확정)

---

### FD-DEVICE-001 Device 저장소

#### Layer
FD

#### Type
Persistence

#### Connected IA
IA-DEVICE-002

#### Required Capabilities
* Tenant + Serial Number 기준 유일성 보장
* Transaction 지원

#### Technology
`docs/architecture/technology-stack.md`에서 확정된 Database (근거 ADR 기재)

---

## 17. Platform-Specific Feature

`platform-specific-features.md`에 다음 형식으로 정리한다.

| 항목 | 설명 |
|---|---|
| Base Feature | 상위 FD Feature ID |
| Platform | Android / iOS / Windows / macOS / Linux / Web |
| 차이점 | 지원 여부, API 제약, 권한, UX 차이 |
| 미지원 시 처리 | 대체 기능, 비활성화, 안내 메시지 |

---

## 18. 의존 관계

`dependencies.md`에 다음을 작성한다.

1. **계층 의존 관계**: FD → IA → ABR → EBR 방향을 위반하는 의존이 없는지 표로 정리한다.
2. **Port 목록**: Port 이름, 정의한 ABR, 구현한 IA(Gateway), 연결된 FD
3. **기능 간 선후 관계**: 구현 순서에 영향을 주는 의존
4. **공통 기반 기능 사용**: 각 기능이 사용하는 공통 기반 기능, Architecture에 없는 후보
5. **미정 기술 항목**: Architecture에서 확정되지 않아 `open-questions.md`에 기록한 기술 목록

Port 목록 예:

| Port | 정의 (ABR) | 구현 (IA) | 외부 요소 (FD) |
|---|---|---|---|
| DeviceRepository | ABR-DEVICE-001 | IA-DEVICE-002 | FD-DEVICE-001 |
| WifiScanner | ABR-SCAN-001 | IA-SCAN-003 | FD-SCAN-001-ANDROID, FD-SCAN-001-WINDOWS |

구현되지 않은 Port 또는 사용되지 않는 Port가 없어야 한다.

---

## 19. Traceability

`feature-traceability.md`에 다음 형식으로 작성한다.

| Requirement | Use Case | Scenario | EBR | ABR | IA | FD |
|---|---|---|---|---|---|---|
| FR-DEVICE-001 | UC-DEVICE-001 | SCN-COM-001 | EBR-DEVICE-001 | ABR-DEVICE-001 | IA-DEVICE-001, IA-DEVICE-002 | FD-DEVICE-001 |

* 모든 Functional Requirement는 최소 1개의 Feature와 연결되어야 한다.
* 모든 ABR은 최소 1개의 Use Case와 연결되어야 한다.
* 어떤 Requirement와도 연결되지 않는 Feature는 삭제하거나 `assumptions.md`에 근거를 기록한다.

---

## 20. Assumptions / Open Questions

입력 문서만으로 결정할 수 없는 사항은 추측으로 확정하지 않는다.

```markdown
## OQ-FEAT-001

### Question
### Related Features
### Impact
### Status
Open | Answered | Closed
```

`assumptions.md`에는 가정한 내용, 근거, 영향받는 Feature를 기록한다.

---

## 21. 금지 사항

* 바깥 계층부터 설계하지 않는다. (FD·화면부터 정의하고 규칙을 끼워 맞추지 않는다.)
* EBR에 Framework, Database, Protocol, UI 용어를 사용하지 않는다.
* ABR에 SQL, HTTP Status, 화면 요소 등 구현 세부를 넣지 않는다.
* IA, FD에 비즈니스 규칙과 분기를 넣지 않는다.
* 하나의 Feature에 여러 계층의 책임을 섞지 않는다.
* 입력 문서에 근거가 없는 기능이나 기술을 임의로 확정하지 않는다.
* 소스 코드를 작성하지 않는다.

---

## 22. 완료 조건 및 검토 Checklist

다음을 모두 만족하면 작업을 완료한다.

* [ ] 0~4단계의 단계별 완료 조건을 모두 만족한다.
* [ ] `docs/features/` 하위에 Deliverables 문서가 모두 작성되어 있다.
* [ ] 모든 Feature가 EBR / ABR / IA / FD 중 하나로 분류되어 있다.
* [ ] 모든 Feature가 ID 규칙과 작성 형식을 따른다.
* [ ] 의존성 규칙(FD → IA → ABR → EBR)을 위반하는 의존이 없다.
* [ ] 모든 Port가 ABR 정의 → IA 구현 → FD 연결까지 이어져 있다.
* [ ] 모든 Functional Requirement가 최소 1개의 Feature와 연결되어 있다.
* [ ] 공통 기반 기능 사용과 미정 기술 항목이 `dependencies.md`에 정리되어 있다.
* [ ] 결정되지 않은 사항이 `open-questions.md`에 기록되어 있다.
