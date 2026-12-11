# FD (Frameworks & Drivers) 개발 작업 지침서

> 이 문서를 읽기 전에 공통 규칙인 `{TEMPLATE}/docs/dev.md`를 먼저 읽는다.

## 1. 목적

`docs/features/fd/`에 설계된 **FD 기능을 코드로 구현**하고, EBR / ABR / IA를 실제 실행 환경에 연결하여 **동작하는 Application을 완성**한다.

FD는 가장 바깥 계층으로, Web Server, UI, Database, Message Broker, OS / Device API, 외부 서비스 등 실제 외부 요소와 이를 구동하는 설정 코드로 구성된다.

FD에는 가능한 한 적은 코드만 둔다. FD는 **조립(Wiring)과 설정**을 담당하고, 로직은 안쪽 계층에 둔다.

---

## 2. 선행 조건과 추가 확인 문서

선행 조건: 연결할 Controller와 Gateway가 구현되어 있고 `test:ia`가 통과한다.

`{TEMPLATE}/docs/dev.md` 3절의 공통 문서에 더해 다음을 확인한다.

```text
docs/features/fd/{platform}.md                 # 구현 대상 FD Feature (Required Capabilities, Constraints)
docs/features/platform-specific-features.md
docs/scenarios/                                # Platform별 UX 차이
docs/database/                                 # Schema, Migration 대상
docs/security/                                 # TLS, Secret 관리, Network 보안 정책
docs/architecture/security/
    zone-design.md                            # Zone 배치, Port·방화벽 규칙, 경계 통제
    identity-access-design.md                 # 인증 Middleware, Token 구현
    secret-controls.md                        # 환경별 Secret 저장·주입
    data-protection-design.md                 # TLS 구간, 저장 암호화, 키 관리
    monitoring-design.md                      # 보안 Log·감사 수집 경로
docs/architecture/
    deployment-architecture.md
    adr.md
```

---

## 3. 구현 대상

| 유형 | 구현 요소 | 예 |
|---|---|---|
| Composition Root | Application 진입점, 의존성 조립(DI) | `main`, Bootstrap, DI Container 설정 |
| Configuration | 설정 로딩, 환경별 설정 | `env.example`, `env.sandbox`, `env.test`, `env.stage`, `env.pub`, `env.*.local`(Secret) 로딩 |
| Web / Server | Router, Middleware, Server 기동 | Route ↔ Controller 연결, 인증 Middleware |
| UI | 화면, Component, Navigation | ViewModel을 표시하는 화면 |
| Persistence | DB 연결, Connection Pool, Migration, ORM 설정 | Schema Migration Script |
| Messaging | Broker 연결, Consumer / Producer 설정 | Topic ↔ Handler 연결 |
| OS / Device | Platform API 호출 Driver | Wi-Fi Scan, GPS, 권한 요청 |
| External System | 외부 SDK / HTTP Client 설정 | 인증 Provider, 외부 API |
| Scheduler | 주기 작업 등록 | Cron ↔ Handler 연결 |

---

## 4. 코드 위치

`{TEMPLATE}/docs/dev.md` 5절의 `src/{application}/main/`, `src/{application}/infrastructure/` 아래에 다음과 같이 둔다.

```text
main/                     # 진입점, Composition Root
infrastructure/
├── config/               # 설정 로딩
├── web/                  # Router, Middleware
├── ui/                   # 화면 (Client Application)
├── persistence/          # DB 연결, Migration
├── messaging/
├── external/             # 외부 SDK Client
└── platform/{platform}/  # OS / Device Driver (android, ios, windows ...)
```

Mobile / Desktop 등 Framework의 Project 구조가 정해져 있으면 Framework 관례를 따른다.

---

## 5. 의존성 규칙

| 허용 | 금지 |
|---|---|
| 모든 Framework, Library, SDK, Driver | 비즈니스 규칙, Use Case 흐름, 형식 변환 로직 작성 |
| IA (Controller, Gateway 연결) | Controller를 거치지 않고 Use Case를 Route에 직접 연결 |
| 조립 목적의 ABR / EBR 참조 (Composition Root) | FD 타입을 EBR / ABR 시그니처로 노출 |

Framework / Library 선택은 `technology-stack.md`와 `adr.md`를 따른다. 문서에 없는 Library를 추가하려면 `open-request.md`에 사유를 기록한다.

---

## 6. 구현 규칙

### 6.1 Composition Root

* 모든 Port ↔ Gateway, Inbound 진입점 ↔ Controller 연결은 **Composition Root 한 곳**에서 구성한다. (`{TEMPLATE}/docs/dev.md` 6.1절)
* 환경(dev / sandbox / test / stage / pub)에 따라 바뀌는 구성은 설정으로 분기하고, 코드 곳곳에 환경 분기를 넣지 않는다.
* 모든 Port에 구현체가 연결되었는지 기동 시 검증한다. 누락되면 기동에 실패해야 한다.

### 6.2 Configuration

* `AGENTS.md`의 규칙에 따라 `env.example`을 기준으로 `env.sandbox`, `env.test`, `env.stage`, `env.pub`를 구성하고, Secret은 `env.test.local`, `env.pub.local`에 둔다.
* `env.example`에는 모든 env 파일(`env.*.local` 포함)의 Key와 설명만 두고 실제 Secret 값을 넣지 않는다.
* 필수 설정이 없으면 기동 시 명확한 오류로 실패한다.
* Secret 저장·주입은 `docs/architecture/security/secret-controls.md`를 따른다.

### 6.3 Web / Server

* Route는 Controller만 호출한다.
* 인증, CORS, Rate Limit, 요청 크기 제한, TLS 등 보안 설정은 `docs/architecture/security/`의 `zone-design.md`, `identity-access-design.md`, `entry-point-controls.md`를 따른다.
* 공통 오류 응답, Logging, Tracing은 공통 기반 기능을 사용한다.

### 6.4 UI

* 화면은 Presenter / ViewModel이 제공한 값을 **표시**만 한다.
* 사용자 입력은 Controller로 전달한다. 화면에서 비즈니스 계산이나 판정을 하지 않는다.
* `docs/scenarios/`의 Platform별 UX 차이를 따른다.

### 6.5 Persistence

* Schema는 `docs/database/`를 따르고, 모든 Schema 변경은 **Migration Script**로 관리한다.
* Migration은 순방향 적용이 가능하고, 가능하면 되돌리기(Rollback) 절차를 함께 작성한다.
* Connection Pool, Timeout, Retry 설정을 명시적으로 정의한다.

### 6.6 OS / Device (Platform-Specific Feature)

* Platform별 Driver는 `platform/{platform}/`에 분리하고, 모두 같은 Gateway / Port 계약을 만족해야 한다.
* `platform-specific-features.md`의 미지원 시 처리(대체 기능, 비활성화, 안내)를 구현한다.
* Platform 권한(위치, Wi-Fi 등)은 요청·거부·재요청 흐름을 모두 처리한다.
* Platform 제약(호출 횟수 제한, Background 제한 등)은 Driver에서 처리하고, 결과를 Gateway를 통해 Application Error로 전달한다.

### 6.7 External System

* Timeout, Retry, Circuit Breaker 등 장애 대응 정책을 `deployment-architecture.md`와 Non-Functional Requirements에 맞춰 설정한다.
* 외부 계정 정보는 설정과 Secret으로만 주입한다.

---

## 7. 테스트

`{TEMPLATE}/TEST.md` 5.4절, 5.5절, 6.3절 기준에 더해 다음을 지킨다.

* IA 단계에서 작성한 Port 계약 테스트를 실제 Gateway + FD로 실행하여 통과시킨다.
* Migration이 빈 DB에서 처음부터 적용되는지 검증한다.
* Composition Root 기동 테스트(모든 Port 연결 확인)를 작성한다.
* 실제 장비가 필요한 테스트는 `hardware` Tag를 붙이고, 수집한 응답을 `src/tests/fixtures/`에 저장한다.
* 핵심 Scenario의 E2E 테스트를 `src/tests/e2e/`에 작성한다.

---

## 8. 작업 절차

`{TEMPLATE}/docs/dev.md` 9절의 3단계(구현)를 다음 순서로 수행한다.

1. 구현 대상 FD Feature의 Required Capabilities, Constraints, Platform 차이를 정리한다.
2. Configuration과 `env.*` 파일을 구성한다.
3. Persistence(연결, Migration) → External / Messaging → OS / Device Driver 순으로 Outbound FD를 구현한다.
4. Port 계약 테스트를 실제 Gateway로 실행하여 통과시킨다.
5. Web / Server, UI, Scheduler 등 Inbound FD를 구현하고 Controller와 연결한다.
6. Composition Root에서 전체를 조립하고 기동을 확인한다.
7. E2E 테스트를 작성하고 통과시킨다.

회귀 확인은 `test:integration`(필요 시 `test:full`)으로 수행한다.

---

## 9. 다음 단계(배포 / 운영)로 넘기는 것

* 실행 방법과 필요한 설정 Key 목록 (`env.example` 기준)
* 필요한 외부 자원 (DB, Broker, 외부 계정, Port 번호)
* Migration 적용 방법
* Platform별 지원 범위와 제약
* `hardware` Tag 테스트 목록과 실행 방법

---

## 10. 금지 사항

* Secret을 코드, `env.example`, Log, 문서에 남기지 않는다.
* 운영 DB, 운영 외부 계정에 개발·테스트로 연결하지 않는다.
* Migration 없이 Schema를 직접 변경하지 않는다.
* 문서에 없는 Framework / Library를 사유 없이 추가하지 않는다.

---

## 11. 완료 조건

`{TEMPLATE}/docs/dev.md` 12절과 함께 다음을 만족한다.

* [ ] Composition Root에서 모든 Port와 진입점이 연결되고 Application이 기동된다.
* [ ] `env.example`, `env.sandbox`, `env.test`, `env.stage`, `env.pub`, `env.test.local`, `env.pub.local`이 구성되어 있고 Secret이 노출되지 않는다.
* [ ] Migration이 빈 DB에 처음부터 적용된다.
* [ ] Port 계약 테스트를 실제 Gateway + FD가 통과한다.
* [ ] Platform별 미지원 처리와 권한 흐름이 구현되어 있다.
* [ ] `test:integration`(필요 시 `test:full`)이 전체 통과한다.
