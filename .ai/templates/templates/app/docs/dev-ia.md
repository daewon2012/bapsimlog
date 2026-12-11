# IA (Interface Adapters) 개발 작업 지침서

> 이 문서를 읽기 전에 공통 규칙인 `{TEMPLATE}/docs/dev.md`를 먼저 읽는다.

## 1. 목적

`docs/features/ia/`에 설계된 **IA 기능을 코드로 구현**한다.

IA는 ABR과 외부 세계 사이에서 **데이터와 호출 형식을 변환**하는 계층이다.

* Inbound: 외부 요청을 ABR 입력으로 바꾸어 Use Case를 호출하고, 결과를 외부 응답 형식으로 바꾼다.
* Outbound: ABR의 Outbound Port를 구현하고, 내부 형식을 FD가 이해하는 형식으로 바꾼다.

IA는 비즈니스 판단을 하지 않는다. **변환과 연결만** 담당한다.

---

## 2. 선행 조건과 추가 확인 문서

선행 조건: 연결할 Use Case와 Outbound Port가 구현되어 있고 `test:abr`이 통과한다.

`{TEMPLATE}/docs/dev.md` 3절의 공통 문서에 더해 다음을 확인한다.

```text
docs/scenarios/     # 화면, API 호출 흐름
docs/database/      # Schema (Gateway의 저장 형식)
docs/security/      # 인증 정보 전달, 입력 검증, 출력 Encoding 정책
docs/architecture/security/
    entry-point-controls.md     # 진입점(Controller)별 인증, Permission, 입력 검증, Rate Limit, CSRF, 감사
    data-protection-design.md   # 응답·Log Masking 지점, Gateway의 암호화 처리
```

---

## 3. 구현 대상

| 방향 | 구현 요소 | 역할 |
|---|---|---|
| Inbound | Controller / Handler | 외부 요청(API, UI Event, Scheduler, Message, CLI)을 Input Model로 변환하여 Use Case 호출 |
| Inbound | Presenter / ViewModel | Output Model을 응답·화면 형식으로 변환 |
| Inbound | Request / Response DTO | 외부와 주고받는 데이터 형식 |
| Outbound | Gateway (Port 구현체) | Outbound Port를 구현하고 FD를 호출 (Repository, 외부 API Client, Scanner Adapter 등) |
| Outbound | Persistence Model | 저장 형식(Record, Document)과 Query |
| 공통 | Mapper | DTO ↔ Model, Domain ↔ Persistence Model 변환 |
| 공통 | Error Mapper | Application / Domain Error ↔ 외부 오류 형식, 외부 오류 → Application Error |

---

## 4. 코드 위치

`{TEMPLATE}/docs/dev.md` 5절의 `src/{application}/adapters/` 아래에 다음과 같이 둔다.

```text
adapters/
├── inbound/{domain}/
│   ├── controllers/
│   ├── presenters/
│   └── dto/
└── outbound/{domain}/
    ├── gateways/          # Port 구현체
    ├── persistence/       # Persistence Model, Query
    └── mappers/
```

---

## 5. 의존성 규칙

| 허용 | 금지 |
|---|---|
| ABR (Use Case, Port, Model) | ABR을 거치지 않고 EBR을 직접 변경 |
| EBR 타입의 **읽기·생성** (Mapping 목적) | 다른 Domain의 Gateway 직접 호출 |
| FD가 제공하는 Interface (DB Client, HTTP Client 등) | 비즈니스 규칙 판단 |
| Serialization / Validation Library (형식 검증 목적) | Framework 설정·기동 코드 (FD의 책임) |

* Framework 타입(Request, Response, ORM Session 등)을 사용하는 것은 허용하지만, 변환 로직은 Framework 없이 테스트할 수 있도록 Mapper로 분리한다.
* Query, Persistence Model은 IA(Gateway)에 두고, DB 연결·Driver·Migration 실행은 FD에 둔다.

---

## 6. 구현 규칙

### 6.1 Controller

```text
1. 외부 요청 수신
2. 형식 검증 (필수값, 타입, 길이 형식) – 비즈니스 규칙 검증은 하지 않는다
3. 인증 정보에서 Actor / Tenant / 권한 추출 → Input Model에 포함
4. Request DTO → Input Model 변환
5. Use Case 호출
6. Output Model 또는 Error → Presenter / Error Mapper로 변환
```

* Controller 하나는 Use Case 하나를 호출하는 것을 원칙으로 한다.
* 조건 분기는 형식 변환에 필요한 경우에만 사용한다.

### 6.2 Presenter / ViewModel

* Output Model을 응답·화면 형식으로 변환한다. (날짜 형식, 단위, 표시용 문자열)
* 화면 표시 규칙과 비즈니스 규칙을 구분한다. "신호 품질 등급 산정"은 EBR, "등급을 색으로 표시"는 Presenter다.

### 6.3 Gateway (Port 구현체)

* ABR의 Port 시그니처를 **그대로** 구현한다. (`{TEMPLATE}/docs/dev.md` 6.1절)
* Domain 객체 ↔ Persistence Model / 외부 형식 변환은 Mapper로 분리한다.
* 외부 오류(DB 제약 위반, Timeout, 외부 API 오류)는 Application Error로 변환한다. 외부 예외 타입이 ABR로 새어 나가지 않게 한다.
* Schema는 `docs/database/`를 따른다.

### 6.4 Error Mapping

* `docs/features/ia/`의 Error Mapping 표를 그대로 구현한다.
* 매핑되지 않은 오류는 공통 내부 오류로 변환하고, 상세 정보는 Log에만 남긴다. (응답에 Stack Trace, 내부 메시지를 노출하지 않는다.)

### 6.5 보안

* `docs/architecture/security/entry-point-controls.md`에서 구현 대상 Controller에 정의된 통제를 모두 구현한다. (정책 근거는 `docs/security/`)
* 민감정보는 DTO, 오류 응답에 포함하지 않는다.

---

## 7. 테스트

`{TEMPLATE}/TEST.md` 5.3절 기준에 더해 다음을 지킨다.

* Controller, Presenter, Mapper의 Unit 테스트에서는 Use Case를 Fake / Mock으로 대체한다.
  * 정상 변환, 필수값 누락, 잘못된 형식, 모든 Error Mapping 항목을 검증한다.
* Gateway의 **Port 계약 테스트**는 `src/tests/contract/ia/{domain}/`에 작성한다.
  * 같은 계약 테스트를 Fake와 실제 Gateway가 모두 통과해야 한다.
  * 실제 Gateway로 실행하는 계약 테스트는 FD가 필요하므로 `fd` Tag를 함께 붙인다.

---

## 8. 작업 절차

`{TEMPLATE}/docs/dev.md` 9절의 3단계(구현)를 다음 순서로 수행한다.

1. 구현 대상 IA Feature의 Data Mapping, Error Mapping, 연결 Use Case / Port를 정리한다.
2. Outbound: Port 계약 테스트를 작성하고 Fake로 통과하는지 확인한다.
3. Outbound: Mapper, Persistence Model, Gateway를 구현한다.
4. Inbound: DTO, Mapper, Controller, Presenter, Error Mapper를 구현한다.

---

## 9. 다음 단계(FD)로 넘기는 것

* Controller 목록과 연결할 진입점(Route, 화면, Scheduler, Message Topic)
* Gateway 목록과 각 Gateway가 요구하는 FD 자원(DB, 외부 API, OS / Device API)
* 실제 Gateway로 실행해야 하는 계약 테스트 목록

---

## 10. 금지 사항

* 비즈니스 규칙과 비즈니스 분기를 작성하지 않는다.
* Controller에서 Gateway·Repository를 직접 호출하지 않는다. 반드시 Use Case를 거친다.
* Port 시그니처를 IA 편의에 맞게 변경하지 않는다. 변경이 필요하면 ABR TASK로 돌아가 설계를 검토한다.
* 외부 예외, DB Record, HTTP 타입을 ABR로 전달하지 않는다.
* Framework 기동, DI 구성, DB 연결 설정을 IA에 작성하지 않는다. (FD의 책임)

---

## 11. 완료 조건

`{TEMPLATE}/docs/dev.md` 12절과 함께 다음을 만족한다.

* [ ] 모든 Outbound Port에 Gateway 구현체가 있다.
* [ ] 모든 Use Case에 연결된 Inbound Controller가 있다. (설계상 외부 진입점이 있는 경우)
* [ ] Error Mapping 표의 모든 항목이 구현·테스트되어 있다.
* [ ] Port 계약 테스트를 Fake 구현이 통과한다.
