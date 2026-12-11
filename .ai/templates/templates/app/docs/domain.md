# Domain Analysis & Modeling 작업 지시서

## 1. 목적

현재 프로젝트의 **비즈니스 핵심(Domain)을 분석**하고, 이를 기술과 무관한 **도메인 모델**로 정의한다.

비즈니스 핵심은 두 측면에서 분석한다.

| 측면 | 질문 | 결과 |
|---|---|---|
| 데이터 (개념) | 비즈니스는 **무엇을** 다루는가? 그것은 어떤 속성과 관계를 가지며, 언제 생기고 사라지는가? | Entity, Value Object, 관계, 생명주기 |
| 기능 (행위) | 비즈니스는 **무엇을 하는가?** 어떤 규칙에 따라 판단하고, 무엇이 상태를 바꾸며, 어떤 사건이 일어나는가? | Business Rule, 상태 전이, Domain Event, Aggregate |

이 단계의 결과는 이후 모든 설계와 개발의 **비즈니스 기준**이 된다.

* API, 화면, Database, Framework 같은 기술은 다루지 않는다.
* 입력 문서에 근거가 없는 비즈니스 규칙을 만들지 않는다.

용어는 `GLOSSARY.md`를 따른다.

---

## 2. 전체 흐름에서의 위치

```text
Use Case → Scenario → Requirements
    ↓
Domain Analysis & Modeling      ← 현재 단계
    ↓
Security & Compliance           ← 데이터 분류, 보호 대상
    ↓
System Architecture             ← Bounded Context → Application / Module 구성
    ↓
Functional Specification        ← EBR 설계의 기준
    ↓
Database Design                 ← Table, Constraint의 기준
    ↓
EBR 개발                        ← Entity, VO, Rule 구현의 기준
```

| 이후 단계 | 이 단계 결과를 사용하는 방식 |
|---|---|
| `{TEMPLATE}/docs/security.md` | 데이터 분류, 보호 대상, 감사 대상 식별 |
| `{TEMPLATE}/docs/architecture.md` | Subdomain, Bounded Context를 Application / Module 구성에 반영 |
| `{TEMPLATE}/docs/features.md` | EBR 기능의 Rules, States, Events |
| `{TEMPLATE}/docs/database.md` | Aggregate → Table, Business Rule → Constraint, 오류 코드 |
| `{TEMPLATE}/docs/dev-ebr.md` | Entity, Value Object, Aggregate, Rule 구현 |
| `{TEMPLATE}/TEST.md` | Business Rule의 정상·위반 예시 → EBR 테스트 |

---

## 3. 작업 전 확인할 문서

```text
GLOSSARY.md
PLAN/reference/              # 초기 분석 자료
docs/use-cases/               # Actor, Goal, Main / Alternative / Exception Flow, Pre/Postcondition
docs/scenarios/               # 업무 흐름, 예외 상황
docs/requirements/
    functional-requirements.md
    non-functional-requirements.md   # 데이터량, 보존 기간 등
    requirements-traceability.md
```

부족한 내용은 `PLAN/`의 원본 문서를 확인한다.

---

## 4. Deliverables (결과물)

`docs/domain/` 폴더 하위에 다음 문서를 작성한다.

```text
docs/domain/
├── README.md               # 분석 개요, Domain 목록, 문서 안내
├── subdomains.md           # 1단계: 비즈니스 핵심 식별 (Core / Supporting / Generic)
├── bounded-contexts.md     # 2단계: Context 경계, Context 간 관계
├── domain-model.md         # 3단계: Entity, 속성, 관계, 생명주기, 전체 모델 다이어그램
├── value-objects.md        # 3단계: Value Object
├── business-rules.md       # 5단계: Business Rule
├── state-transition.md     # 6단계: 상태와 상태 전이
├── domain-events.md        # 4단계: Domain Event
├── aggregates.md           # 7단계: Aggregate 경계
├── domain-traceability.md  # Requirement / Use Case ↔ Rule ↔ Aggregate
├── assumptions.md
└── open-questions.md
```

비즈니스 용어는 `GLOSSARY.md`에 **추가**한다. 기존 내용을 지우거나 덮어쓰지 않는다.

---

## 5. 핵심 원칙

| 원칙 | 설명 |
|---|---|
| 비즈니스 언어 | 사용자와 업무 담당자가 쓰는 말로 정의한다. 기술 용어(Table, API, Class)를 쓰지 않는다. |
| 근거 기반 | 모든 개념과 규칙은 입력 문서(Use Case, Requirement 등)의 근거를 가진다. |
| 규칙의 명시화 | 문서 곳곳에 흩어진 조건을 **Business Rule로 분리**하고 ID를 부여한다. |
| 검증 가능 | 모든 규칙은 정상 예와 위반 예로 판정할 수 있게 작성한다. |
| 단일 출처 | 같은 규칙을 여러 곳에 다르게 쓰지 않는다. 다른 문서는 Rule ID로 참조한다. |
| 핵심 집중 | Core Subdomain은 깊게, Generic Subdomain은 필요한 만큼만 모델링한다. |

---

## 6. 1단계: 비즈니스 핵심 식별 (Subdomain)

### 6.1 분류

입력 문서의 기능 영역을 Subdomain으로 나누고 다음 기준으로 분류한다.

| 분류 | 정의 | 판단 기준 | 모델링 수준 |
|---|---|---|---|
| **Core** | 이 제품의 존재 이유, 경쟁력의 원천 | 경쟁 제품과 차별화되는가? 규칙이 복잡하고 자주 바뀌는가? | 가장 깊게. 모든 규칙과 상태를 명시 |
| **Supporting** | Core를 돕는 이 제품 고유의 업무 | 필요하지만 차별화 요소는 아닌가? | 필요한 규칙 중심 |
| **Generic** | 어느 제품에나 있는 일반 업무 | 인증, 결제, 알림처럼 표준 해법이 있는가? | 최소한. 외부 솔루션 후보로 표시 |

### 6.2 작성 형식

```markdown
## {Subdomain 이름}

### 분류
Core | Supporting | Generic

### 설명
### 근거
(차별화 요소, 복잡도, 관련 Requirement / Use Case)

### 포함 Use Case
### 비고
(Generic인 경우 외부 솔루션 사용 가능성 → Architecture 검토 대상)
```

* Core Subdomain은 보통 1~3개다. 대부분이 Core로 분류되면 기준을 다시 검토한다.
* Generic으로 분류한 영역의 외부 솔루션 사용 여부는 결정하지 않고 Architecture 검토 대상으로 넘긴다.

---

## 7. 2단계: Bounded Context와 용어

### 7.1 Bounded Context

같은 단어가 영역에 따라 다른 의미를 가지면 그 영역을 **다른 Context**로 나눈다.

```text
예: "Device"
  - 측정(Scan) Context: 신호를 수집하는 장비 (Adapter, 지원 Band)
  - 관리(Inventory) Context: 등록·소유 대상 (Serial Number, 소유 Tenant)
```

* Context마다 포함하는 개념, 책임, 관련 Subdomain을 정의한다.
* Context 사이의 관계(어느 쪽이 데이터를 제공하고 어느 쪽이 사용하는지)를 정리한다.
* Context 경계는 Architecture 단계에서 Application / Module 구성의 입력이 된다.

### 7.2 용어 정의 (Ubiquitous Language)

* 분석에서 사용하는 모든 비즈니스 용어를 `GLOSSARY.md`에 추가한다.
* 같은 개념을 여러 이름으로 부르지 않는다. (예: `User` / `Member` / `Account` 혼용 금지) 대표 이름 하나를 정하고 나머지는 동의어로 기록한다.
* Context마다 의미가 다른 용어는 Context를 함께 표시한다.

```text
Device (Inventory) : Tenant가 등록하여 소유·관리하는 측정 장비
Device (Scan)      : 신호 수집에 사용되는 무선 Adapter
```

---

## 8. 3단계: 데이터(개념) 분석

### 8.1 개념 추출

Use Case, Scenario, Requirement에서 **명사**를 추출하여 비즈니스 개념 후보를 만든다.
화면 이름, 버튼, 기술 용어는 제외한다.

### 8.2 Entity와 Value Object 판단

| 질문 | Entity | Value Object |
|---|---|---|
| 같은 값을 가져도 서로 다른 것으로 구분해야 하는가? | 예 (식별자로 구분) | 아니오 (값이 같으면 같음) |
| 시간이 지나며 상태가 바뀌는가? | 예 | 아니오 (바꾸려면 새 값으로 교체) |
| 독립적으로 추적·조회되는가? | 예 | 아니오 (소유자에 속함) |

예: `Device`, `ScanSession`은 Entity / `SignalStrength`, `Channel`, `MacAddress`, `Period`는 Value Object

### 8.3 속성 정의

각 Entity / Value Object의 속성을 다음 형식으로 정의한다.

| 속성 | 의미 | 값의 종류 | 필수 | 범위 / 형식 | 단위 | 변경 가능 | 출처 |
|---|---|---|---|---|---|---|---|
| `serialNumber` | 제조 Serial Number | 문자열 | Y | 1~32자, 영문 대문자·숫자·`-` | | N | FR-DEVICE-001 |
| `rssi` | 수신 신호 세기 | 정수 | Y | -120 ~ 0 | dBm | N | FR-SCAN-003 |

* 값의 종류는 비즈니스 수준(문자열, 정수, 소수, 날짜, 시각, 참/거짓, 코드)으로만 적는다. DB 타입을 적지 않는다.
* 범위·형식은 Business Rule로도 등록하고 Rule ID를 연결한다.
* 원시 값보다 의미 있는 Value Object가 적합하면 Value Object로 정의한다.

### 8.4 관계

* 개념 사이의 관계와 다중성(1:1, 1:N, N:M), 필수 여부를 정의한다.
* 관계의 의미를 동사로 적는다. (예: Tenant **owns** Device, ScanSession **contains** ScanResult)

### 8.5 생명주기

각 Entity에 대해 다음을 정의한다.

* 언제, 누가(Actor), 어떤 Use Case로 생성되는가
* 어떤 상태를 거치는가 (6단계로 연결)
* 언제 삭제·종료되는가, 삭제 후 데이터를 보존해야 하는가 (보존 기간은 Requirement 근거)

### 8.6 전체 모델 다이어그램

`domain-model.md`에 Mermaid `classDiagram`으로 작성한다.

```mermaid
classDiagram
    class Tenant
    class Device {
        serialNumber
        name
        status
    }
    class ScanSession {
        period
    }
    class ScanResult {
        ssid
        bssid
        rssi
        channel
    }
    Tenant "1" --> "0..*" Device : owns
    Device "1" --> "0..*" ScanSession : measured by
    ScanSession "1" *-- "1..*" ScanResult : contains
```

---

## 9. 4단계: 행위(기능) 분석

### 9.1 행위 추출

Use Case의 Main / Alternative / Exception Flow에서 **동사**를 추출하여 다음으로 분류한다.

| 분류 | 정의 | 예 | 정리 위치 |
|---|---|---|---|
| Command | 비즈니스 상태를 바꾸는 행위 | Device를 등록한다, Scan을 종료한다 | Aggregate의 행위 (7단계) |
| 계산 / 판정 | 상태를 바꾸지 않고 값을 산출·판단 | 신호 품질 등급을 산정한다, 채널 간섭을 판정한다 | Business Rule (5단계) |
| 조회 | 정보를 보여 주는 행위 | Device 목록을 본다 | Domain 모델 대상 아님 (기능 설계에서 다룸) |

* Command마다 수행하는 Actor, 사전 조건, 결과(상태 변화, 발생 Event)를 정리한다.
* 계산·판정 중 비즈니스 경쟁력과 관련된 것(주로 Core Subdomain)은 공식과 기준값을 빠짐없이 정의한다.

### 9.2 Domain Event

비즈니스적으로 의미 있는 사건을 **과거형**으로 정의하고 `domain-events.md`에 작성한다.

```markdown
## DeviceRegistered

### 의미
Tenant에 새 Device가 등록되었다.

### 발생 조건
Device 등록 Command가 성공했을 때 (BR-DEVICE-001 ~ 003 만족)

### 포함 정보
Device 식별자, Tenant 식별자, 등록 시각

### 관심 대상
알림, 감사 기록 (관련 Use Case)

### 출처
UC-DEVICE-001
```

* 모든 Command가 Event를 만드는 것은 아니다. 다른 영역이나 Actor가 **반응해야 하는 사건**만 정의한다.
* Event 전달 방식(동기 / 비동기, Message Broker 등)은 정의하지 않는다. (Architecture 결정)

---

## 10. 5단계: Business Rule 정의

### 10.1 Rule 분류

| 분류 | 설명 | 예 |
|---|---|---|
| 불변 조건 (Invariant) | 항상 참이어야 하는 조건 | Serial Number는 Tenant 내에서 유일하다 |
| 검증 (Validation) | 값이 허용되는 범위·형식 | Device 이름은 1~50자다 |
| 계산 (Calculation) | 값을 산출하는 공식 | 평균 RSSI = 측정값 합 / 측정 횟수 |
| 판정 / 정책 (Policy) | 조건에 따른 판단 | RSSI ≥ -60이면 품질 `GOOD` |
| 상태 전이 조건 | 상태를 바꿀 수 있는 조건 | Scan 중인 Device는 `RETIRED`로 바꿀 수 없다 |
| 시간 규칙 | 기간, 만료, 주기 | 종료 후 1년이 지난 Scan Session은 파기한다 |

권한(누가 무엇을 할 수 있는가)은 Security 단계에서 다룬다. 이 단계에서는 비즈니스상 의미가 있는 경우에만 규칙으로 기록하고 Security 문서와 연결한다.

### 10.2 Rule ID 규칙

```text
BR-{DOMAIN}-{NUMBER}
예: BR-DEVICE-001, BR-SCAN-003
```

* DOMAIN은 Use Case ID의 DOMAIN과 동일하게 사용한다.
* Rule ID는 이후 Feature(EBR Rules), Database(Constraint 출처), 테스트 이름에서 그대로 참조된다. 한 번 부여한 ID는 바꾸지 않는다. 폐기된 Rule은 삭제하지 않고 `Deprecated`로 표시한다.

### 10.3 작성 형식

```markdown
## BR-DEVICE-002 Device 이름 길이

### 분류
검증

### 규칙
Device 이름은 공백을 제외하고 1자 이상 50자 이하이다.

### 적용 대상
Device.name

### 위반 시
INVALID_DEVICE_NAME

### 예시
| 입력 | 결과 |
|---|---|
| "Office AP" | 허용 |
| "" | 위반 |
| 51자 문자열 | 위반 |

### 변경 가능성
Stable | Volatile (운영 중 값이 바뀔 수 있음)

### 출처
FR-DEVICE-001, UC-DEVICE-001

### Status
Active | Deprecated
```

### 10.4 작성 규칙

* 하나의 Rule에는 하나의 규칙만 쓴다.
* "적절한", "충분한", "빠르게" 같은 모호한 표현을 쓰지 않는다. 수치와 조건으로 쓴다. 수치를 알 수 없으면 `open-questions.md`에 기록한다.
* **위반 시 오류 코드**를 `UPPER_SNAKE_CASE`로 정의한다. 이 코드는 Feature의 Failure, Database Constraint의 오류 코드, API 오류 응답까지 그대로 사용된다.
* **예시**에 정상과 위반, 경계값을 포함한다. 이 예시는 EBR 테스트 케이스가 된다.
* **변경 가능성**이 `Volatile`인 규칙(기준값이 운영 중 바뀔 수 있는 규칙)은 이후 설정값으로 관리될 수 있도록 표시한다. Database 설계에서는 이런 규칙을 CHECK로 고정하지 않는다.

---

## 11. 6단계: 상태 전이

상태를 가지는 Entity마다 `state-transition.md`에 정의한다.

### 11.1 작성 내용

* 상태 목록과 각 상태의 의미
* 초기 상태, 종료 상태
* 전이: 현재 상태 → 다음 상태, 전이를 일으키는 Command, 조건(Rule ID), 발생 Event
* **허용되지 않는 전이**와 그 경우의 오류 코드

### 11.2 작성 형식

| 현재 상태 | Command | 조건 | 다음 상태 | Event |
|---|---|---|---|---|
| (없음) | 등록 | BR-DEVICE-001~002 | `PENDING` | DeviceRegistered |
| `PENDING` | 활성화 | 연결 확인 완료 | `ACTIVE` | DeviceActivated |
| `ACTIVE` | 폐기 | BR-DEVICE-005 (Scan 중 아님) | `RETIRED` | DeviceRetired |

허용되지 않는 전이: `RETIRED` → 모든 상태 (`DEVICE_ALREADY_RETIRED`)

```mermaid
stateDiagram-v2
    [*] --> PENDING : 등록
    PENDING --> ACTIVE : 활성화
    ACTIVE --> RETIRED : 폐기 [Scan 중 아님]
    PENDING --> RETIRED : 폐기
    RETIRED --> [*]
```

---

## 12. 7단계: Aggregate 설계

### 12.1 Aggregate 경계 규칙

Aggregate는 **하나의 변경 단위에서 불변 조건이 항상 지켜져야 하는 범위**다.

* 함께 지켜야 하는 불변 조건(Invariant)이 있는 개념끼리 하나의 Aggregate로 묶는다.
* Aggregate는 작게 유지한다. 단지 관계가 있다는 이유로 묶지 않는다.
* 하나의 Aggregate에는 하나의 Root Entity가 있고, 외부는 Root를 통해서만 내부를 변경한다.
* 다른 Aggregate는 **식별자로만 참조**한다.
* 하나의 Command는 원칙적으로 하나의 Aggregate만 변경한다. 여러 Aggregate가 함께 바뀌어야 하면 Domain Event로 연결하고, 즉시 일관성이 꼭 필요한 이유가 있으면 `open-questions.md`에 기록한다.

### 12.2 작성 형식

```markdown
## Device Aggregate

### Root
Device

### 포함 개념
Device (Entity), DeviceName, SerialNumber (Value Object)

### 보장하는 불변 조건
BR-DEVICE-001, BR-DEVICE-002, BR-DEVICE-003

### Command
등록, 이름 변경, 활성화, 폐기

### 발생 Event
DeviceRegistered, DeviceActivated, DeviceRetired

### 참조하는 다른 Aggregate (식별자)
Tenant

### 동시 수정 가능성
있음 (여러 관리자가 같은 Device를 수정할 수 있음) → 동시성 제어 필요
```

* 동시 수정 가능성은 Database 설계의 동시성 제어(`version`) 입력이 된다.

### 12.3 Value Object 작성 형식

`value-objects.md`에 다음 형식으로 작성한다.

```markdown
## SignalStrength

### 의미
수신 신호 세기

### 구성 값
rssi (정수, dBm)

### 규칙
BR-SCAN-003 (-120 ~ 0)

### 행위
품질 등급 산정 (BR-SCAN-004)

### 사용처
ScanResult
```

---

## 13. Traceability

`domain-traceability.md`에 다음 형식으로 작성한다.

| Requirement | Use Case | Business Rule | Aggregate | Entity / VO | Event |
|---|---|---|---|---|---|
| FR-DEVICE-001 | UC-DEVICE-001 | BR-DEVICE-001, BR-DEVICE-002 | Device | Device, DeviceName | DeviceRegistered |

* 모든 Functional Requirement의 비즈니스 조건이 하나 이상의 Rule 또는 개념에 반영되어야 한다.
* 모든 Rule은 하나 이상의 Aggregate / Entity / VO에 적용되어야 한다.
* 어떤 Requirement와도 연결되지 않는 Rule은 근거를 `assumptions.md`에 기록하거나 삭제한다.

---

## 14. Assumptions / Open Questions

입력 문서만으로 결정할 수 없는 사항은 추측으로 확정하지 않는다.

```markdown
## OQ-DOMAIN-001

### Question
### Related Rules / Concepts
### Impact
### Status
Open | Answered | Closed

답변 :
```

`assumptions.md`에는 가정한 내용, 근거, 영향받는 Rule / 개념을 기록한다.

---

## 15. 작성 절차

1. 입력 문서를 읽고 Actor, 기능 영역, 명사·동사 후보를 정리한다.
2. **1단계** Subdomain을 식별하고 Core / Supporting / Generic으로 분류한다.
3. **2단계** Bounded Context를 나누고 `GLOSSARY.md`에 용어를 추가한다.
4. **3단계** Entity, Value Object, 속성, 관계, 생명주기를 정의하고 모델 다이어그램을 그린다.
5. **4단계** Command, 계산·판정을 분류하고 Domain Event를 정의한다.
6. **5단계** Business Rule을 분류·ID 부여·작성한다.
7. **6단계** 상태 전이를 정의한다.
8. **7단계** Aggregate 경계를 정하고 Value Object를 정리한다.
9. Traceability를 작성하여 누락을 검토하고, Assumptions / Open Questions를 정리한다.

Core Subdomain부터 분석하고, Generic Subdomain은 마지막에 필요한 만큼만 정의한다.

---

## 16. 금지 사항

* Table, Column, API, 화면, Class 등 기술 용어로 모델을 정의하지 않는다.
* 입력 문서에 근거가 없는 비즈니스 규칙이나 수치를 추측하여 확정하지 않는다.
* 하나의 개념을 여러 이름으로 부르거나, 여러 개념을 하나의 이름으로 부르지 않는다.
* 모호한 표현("적절한", "충분한")으로 규칙을 쓰지 않는다.
* 단지 관계가 있다는 이유로 큰 Aggregate를 만들지 않는다.
* 한 번 부여한 Rule ID를 바꾸거나 재사용하지 않는다.
* `GLOSSARY.md`의 기존 내용을 지우거나 덮어쓰지 않는다.

---

## 17. 완료 조건 Checklist

* [ ] `docs/domain/` 하위에 Deliverables 문서가 모두 작성되어 있다.
* [ ] Subdomain이 Core / Supporting / Generic으로 분류되어 있고 근거가 있다.
* [ ] 모든 비즈니스 용어가 `GLOSSARY.md`에 정의되어 있고, 동의어가 정리되어 있다.
* [ ] 모든 Entity / Value Object에 속성, 관계, 생명주기가 정의되어 있다.
* [ ] 모든 Business Rule에 ID, 분류, 위반 시 오류 코드, 정상·위반·경계 예시, 출처가 있다.
* [ ] 상태를 가지는 모든 Entity에 상태 전이와 허용되지 않는 전이가 정의되어 있다.
* [ ] 모든 Aggregate에 Root, 불변 조건, Command, Event, 동시 수정 가능성이 정의되어 있다.
* [ ] 모든 Functional Requirement가 Traceability에 연결되어 있다.
* [ ] 결정되지 않은 사항이 `open-questions.md`에 기록되어 있다.
