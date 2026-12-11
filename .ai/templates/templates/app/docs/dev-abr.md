# ABR (Application Business Rule) 개발 작업 지침서

> 이 문서를 읽기 전에 공통 규칙인 `{TEMPLATE}/docs/dev.md`를 먼저 읽는다.

## 1. 목적

`docs/features/abr/`에 설계된 **ABR 기능을 코드로 구현**한다.

ABR은 하나의 Use Case를 달성하기 위한 Application 처리 흐름이다.
EBR을 조합하여 Use Case를 수행하고, 외부 자원은 **Port(Interface)** 를 통해서만 요청한다.

ABR 코드는 API, 화면, Database, 외부 시스템이 무엇인지 몰라도 동작하고 테스트될 수 있어야 한다.

---

## 2. 선행 조건과 추가 확인 문서

선행 조건: 사용하는 EBR이 구현되어 있고 `test:ebr`이 통과한다.

`{TEMPLATE}/docs/dev.md` 3절의 공통 문서에 더해 다음을 확인한다.

```text
docs/use-cases/     # Main / Alternative / Exception Flow
docs/security/      # 권한 정책
docs/architecture/security/
    identity-access-design.md   # ABR에서 수행하는 권한·소유권·Tenant 확인 위치
    monitoring-design.md        # ABR에서 발생시키는 감사 Event
```

---

## 3. 구현 대상

| 구현 요소 | 설명 | 설계 출처 |
|---|---|---|
| Use Case (Interactor) | ABR Feature 1개를 구현하는 처리 단위 | `features/abr/` Flow |
| Input Model | Use Case 입력 (Command / Query) | `features/abr/` Input |
| Output Model | Use Case 결과 (Result) | `features/abr/` Output |
| Inbound Port | 외부(IA)가 호출하는 Use Case Interface | `features/abr/` |
| Outbound Port | Use Case가 요구하는 외부 자원 Interface | `features/abr/` Ports Required |
| Application Error | Use Case 수준 오류 (권한 없음, 대상 없음, 중복 등) | `features/abr/` Failure |

---

## 4. 코드 위치

`{TEMPLATE}/docs/dev.md` 5절의 `src/{application}/application/{domain}/` 아래에 다음과 같이 둔다.

```text
application/{domain}/
├── use-cases/          # Interactor
├── models/             # Input / Output Model
├── ports/
│   ├── inbound/        # Use Case Interface
│   └── outbound/       # Repository, Gateway, Publisher 등 Interface
└── errors/
```

* **Outbound Port Interface는 ABR 계층에 둔다.** 구현체는 IA 계층에 둔다. (의존성 역전)
* Use Case 1개 = 파일(또는 Class) 1개를 원칙으로 한다.

---

## 5. 의존성 규칙

| 허용 | 금지 |
|---|---|
| EBR | Web / UI Framework, HTTP 요청·응답 타입 |
| ABR 계층의 Port Interface | Database, ORM, SQL |
| 공통 기반 기능의 **추상화** (Logger Interface 등) | 외부 SDK, OS / Device API |
| 언어 표준 Library | IA, FD 계층의 코드 (Port 구현체 포함) |
| | DI Container, Framework Annotation |

---

## 6. 구현 규칙

### 6.1 Use Case 처리 흐름

`docs/features/abr/`의 Flow를 다음 순서를 기준으로 구현한다.

```text
1. 입력 Model 검증 (필수값, 형식 – 비즈니스 규칙은 EBR에 위임)
2. 권한 확인
3. Outbound Port로 필요한 Aggregate 조회
4. EBR의 Method 호출로 비즈니스 규칙 적용
5. Outbound Port로 변경 저장
6. Domain Event 발행
7. Output Model 반환
```

* 비즈니스 규칙 판단은 EBR에 위임한다. ABR에 `if (name.length > 50)` 같은 규칙을 작성하지 않는다.
* Alternative / Exception Flow는 설계에 정의된 Application Error로 반환한다.

### 6.2 Port 정의

* Port 이름과 Method는 **역할과 비즈니스 용어**로 정의한다. (`DeviceRepository.findBySerialNumber`, `WifiScanner.scan`)
* Port Method의 입출력은 EBR 타입 또는 ABR Model만 사용한다.
* Port는 Use Case가 실제로 필요로 하는 Method만 정의한다. 범용 CRUD Interface를 미리 만들지 않는다.
* Port를 정의하면 `src/tests/fakes/`에 Fake 구현을 함께 작성한다. (`{TEMPLATE}/docs/dev.md` 6.1절)

### 6.3 Input / Output Model

* Input / Output Model은 ABR 전용 타입으로 정의하고, IA의 요청·응답 형식과 공유하지 않는다.
* Output Model에 Aggregate를 그대로 노출하지 않는다. 필요한 값만 담는다.

### 6.4 권한 확인

* `docs/security/`의 권한 정책, `features/abr/`의 Actor / Permission, `docs/architecture/security/identity-access-design.md`의 검사 위치를 따른다.
* 요청자 정보(Actor, Tenant, 권한)는 Input Model 또는 Context로 전달받는다. 인증 Token을 직접 해석하지 않는다.

### 6.5 Transaction 경계

* `features/abr/`의 Transaction Boundary를 따른다.
* Transaction은 `UnitOfWork` / `TransactionManager` 같은 Port로 표현하고, 구현 기술을 직접 사용하지 않는다.
* 하나의 Use Case에서 여러 Aggregate를 변경해야 하면 설계를 다시 검토하고 `open-request.md`에 기록한다.

### 6.6 Domain Event 발행

* EBR이 기록한 Event를 `EventPublisher` Port로 발행한다.
* 저장(Commit)이 성공한 후에 발행하는 것을 원칙으로 한다.

---

## 7. 테스트

`{TEMPLATE}/TEST.md` 5.2절 기준에 더해 다음을 지킨다.

* Main Flow 1개, Alternative / Exception Flow마다 1개 이상의 테스트를 작성한다.
* 권한 없음 시나리오를 반드시 포함한다.
* 실패 시 저장·발행이 일어나지 않는지(Transaction 경계)를 검증한다.

---

## 8. 작업 절차

`{TEMPLATE}/docs/dev.md` 9절의 3단계(구현)를 다음 순서로 수행한다.

1. 구현 대상 ABR Feature의 Flow, Port, Transaction, Event, Failure를 정리한다.
2. Input / Output Model과 Application Error를 정의한다.
3. Outbound Port Interface를 정의하고 Fake 구현을 작성한다.
4. Use Case를 구현한다.

---

## 9. 다음 단계(IA)로 넘기는 것

* Inbound Port(Use Case) 목록과 Input / Output Model
* Outbound Port 목록과 Method 시그니처 (IA의 Gateway가 구현할 계약)
* Application Error 코드 목록 (IA의 Error Mapping 대상)

---

## 10. 금지 사항

* 비즈니스 규칙을 ABR에 직접 작성하지 않는다. (EBR에 위임)
* Port에 구현 기술 용어(SQL, HTTP, Table, Endpoint)를 사용하지 않는다.
* Use Case가 다른 Use Case를 직접 호출하여 흐름을 연결하지 않는다. 공통 흐름이 필요하면 설계를 다시 검토한다.
* HTTP Status, 화면 메시지 등 표현 형식을 결정하지 않는다.

---

## 11. 완료 조건

`{TEMPLATE}/docs/dev.md` 12절과 함께 다음을 만족한다.

* [ ] 모든 Outbound Port가 Interface로 정의되어 있고 Fake 구현이 있다.
* [ ] Port 목록이 `docs/features/dependencies.md`와 일치한다.
* [ ] Main / Alternative / Exception Flow와 권한 없음에 대한 테스트가 있다.
