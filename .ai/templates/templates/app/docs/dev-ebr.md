# EBR (Enterprise Business Rule) 개발 작업 지침서

> 이 문서를 읽기 전에 공통 규칙인 `{TEMPLATE}/docs/dev.md`를 먼저 읽는다.

## 1. 목적

`docs/features/ebr/`에 설계된 **EBR 기능을 코드로 구현**한다.

EBR은 가장 안쪽 계층으로, 기술·플랫폼·Application과 무관하게 항상 성립하는 비즈니스 개념과 규칙이다.
EBR 코드는 Framework, Database, Network, UI가 바뀌어도 **수정 없이 재사용**될 수 있어야 한다.

EBR의 이름과 형태는 이후 모든 계층의 기준이 된다.

---

## 2. 선행 조건과 추가 확인 문서

선행 조건: 없음. (EBR은 다른 계층에 의존하지 않는다.)

`{TEMPLATE}/docs/dev.md` 3절의 공통 문서에 더해 다음을 확인한다.

```text
docs/domain/       # Aggregate, Value Object, Business Rule, 상태 전이
```

`docs/features/ebr/`와 `docs/domain/`의 내용이 다르면 `docs/domain/`을 우선하고, 차이를 `open-request.md`에 기록한다.

---

## 3. 구현 대상

| 구현 요소 | 설명 | 설계 출처 |
|---|---|---|
| Entity | 식별자를 가지며 생명주기 동안 상태가 변하는 객체 | `domain/domain-model.md` |
| Aggregate Root | 불변 조건을 지키는 일관성 경계의 진입점 | `domain/aggregates.md` |
| Value Object | 식별자 없이 값으로 비교되는 불변 객체 | `domain/value-objects.md` |
| Business Rule / Policy | 검증, 계산, 판정 규칙 | `features/ebr/` Rules, `domain/business-rules.md` |
| State Transition | 허용된 상태 전이와 전이 조건 | `domain/state-transition.md` |
| Domain Service | 하나의 Entity에 속하지 않는 순수 비즈니스 계산 | `features/ebr/` |
| Domain Event | 비즈니스적으로 의미 있는 사건 | `features/ebr/` Events |
| Domain Error | 규칙 위반을 표현하는 오류 (예: `INVALID_DEVICE_NAME`) | `features/ebr/` Failure |

---

## 4. 코드 위치

`{TEMPLATE}/docs/dev.md` 5절의 `src/{application}/domain/{domain}/` 아래에 다음과 같이 둔다.

```text
domain/{domain}/
├── entities/
├── value-objects/
├── services/
├── events/
└── errors/
```

여러 Application이 같은 EBR을 사용하면 `src/shared/domain/`으로 분리하고 `repository-architecture.md`에 기록한다.

---

## 5. 의존성 규칙

| 허용 | 금지 |
|---|---|
| 언어 표준 Library (컬렉션, 수학, 문자열) | Web / UI Framework |
| 같은 Domain 또는 공유 Domain의 EBR | Database, ORM, SQL |
| | HTTP, 파일 시스템, OS / Device API |
| | ABR, IA, FD 계층의 코드 |
| | Logging, Configuration 등 공통 기반 기능 |
| | Framework Annotation / Decorator (ORM Mapping, Serialization 등) |

EBR 코드의 import 목록에 금지 항목이 하나라도 있으면 설계를 다시 검토한다.

---

## 6. 구현 규칙

### 6.1 항상 유효한 객체

* 생성 시점(생성자, Factory)에 불변 조건을 검증하여 **유효하지 않은 객체가 만들어지지 않게** 한다.
* 상태 변경은 의미 있는 이름의 Method로만 수행한다. (`activate()`, `rename(name)`) 무분별한 Setter를 만들지 않는다.
* 상태 변경 Method는 변경 전에 상태 전이 규칙을 검증한다.

### 6.2 Value Object

* 불변(Immutable)으로 구현하고, 값으로 동등성을 비교한다.
* 원시 타입 대신 의미 있는 Value Object를 사용한다. (예: `string` 대신 `DeviceName`, `int` 대신 `Rssi`)
* 단위·범위 검증은 Value Object 생성 시 수행한다.

### 6.3 Aggregate

* 외부에서는 Aggregate Root를 통해서만 내부 객체를 변경한다.
* 다른 Aggregate는 객체 참조가 아니라 **식별자**로 참조한다.
* Aggregate 하나의 변경이 하나의 일관성 단위로 처리될 수 있도록 설계를 유지한다.

### 6.4 오류 처리

* 규칙 위반은 `docs/features/ebr/`의 Failure 항목에 정의된 Domain Error로 표현한다.
* 예외(Exception)와 결과 타입(Result) 중 무엇을 사용할지는 `technology-stack.md`의 결정을 따른다.

### 6.5 외부 값의 주입

현재 시각, 난수, 식별자가 필요하면 직접 호출하지 않고 **Method 인자로 전달**받는다. (`{TEMPLATE}/docs/dev.md` 6.4절)

```text
잘못된 예: device.expire()            // 내부에서 현재 시각 조회
올바른 예: device.expire(now)         // 호출자(ABR)가 현재 시각 전달
```

### 6.6 Domain Event

* Event는 상태 변경 Method 안에서 생성하여 Aggregate에 기록한다.
* Event를 발행(전송)하는 것은 ABR의 책임이다. EBR은 기록만 한다.

---

## 7. 테스트

`{TEMPLATE}/TEST.md` 5.1절 기준에 더해 다음을 지킨다.

* 각 Rule마다 정상 1개 이상 + 위반 1개 이상, 경계값을 반드시 포함한다.
* 허용되지 않은 상태 전이가 실패하는지 검증한다.
* Test Double을 사용하지 않는다. 필요하다면 EBR에 외부 의존이 섞인 것이므로 설계를 다시 검토한다.

---

## 8. 작업 절차

`{TEMPLATE}/docs/dev.md` 9절의 3단계(구현)를 다음 순서로 수행한다.

1. 구현 대상 Domain의 Rule, 상태, 오류 목록을 정리한다.
2. Value Object를 구현한다.
3. Entity / Aggregate를 구현한다.
4. Domain Service를 구현한다.
5. Domain Event와 Domain Error를 구현한다.

---

## 9. 다음 단계(ABR)로 넘기는 것

* 구현한 Aggregate / Entity / Value Object의 Public API 목록
* Domain Error 코드 목록
* Domain Event 목록

---

## 10. 금지 사항

* 저장, 조회, 전송, 화면 표시 등 I/O 코드를 작성하지 않는다.
* 테스트를 위해 Public API를 늘리거나 불변 조건을 약화하지 않는다.
* Getter / Setter만 있는 빈 객체(Anemic Model)를 만들고 규칙을 ABR로 옮기지 않는다.

---

## 11. 완료 조건

`{TEMPLATE}/docs/dev.md` 12절과 함께 다음을 만족한다.

* [ ] 모든 Rule과 상태 전이에 정상·위반·경계값 테스트가 있다.
* [ ] Domain Error 코드가 설계 문서와 일치한다.
* [ ] EBR 테스트에 Test Double이 없다.
