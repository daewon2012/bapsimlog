# System Architecture Design 작업 지시서

## 1. 목적

요구사항, Use Case, Scenario, 도메인 분석(기능·데이터), 보안 정책을 바탕으로 **전체 시스템의 구조와 주요 기술 결정**을 설계한다.

이 단계에서 답해야 하는 질문은 다음과 같다.

```text
시스템은 누구와, 어떤 외부 시스템과 상호작용하는가?
시스템은 어떤 Application들로 구성되고, 각각의 책임은 무엇인가?
Application 내부는 어떤 구조(Clean Architecture 4계층)로 구성되는가?
Application과 외부 시스템은 어떤 방식으로 통신하는가?
어떤 언어, Framework, Database, Infrastructure를 사용하는가? 그 근거는 무엇인가?
데이터는 어디에 어떻게 저장되고, 일관성은 어떻게 보장하는가?
모든 기능이 공통으로 사용하는 기반 기능(설정, 로그, 오류, 인증 등)은 무엇인가?
보안 정책은 어떤 구조적 통제로 구현되는가?
시스템은 어디에, 어떤 형태로 배포·운영되는가?
Source Code는 어떤 구조로 관리되는가?
```

설계를 마친 뒤에는 전체 시스템을 **Top-down 순서의 Mermaid 다이어그램 파일**로 작성한다. (16절)

용어는 `GLOSSARY.md`를 따른다.

---

## 2. 전체 흐름에서의 위치

```text
Use Case → Scenario → Requirements
    ↓
Domain Analysis (기능·데이터)    ← 입력 (docs/domain/)
    ↓
Security & Compliance          ← 입력 (docs/security/)
    ↓
System Architecture Design     ← 현재 단계
    ↓
Functional Specification       ← Application 구성, Technology Stack, 공통 기반 기능 사용
    ↓
Security Architecture Design   ← 보안 구조 개요(7단계)를 상세 통제로 설계 ({TEMPLATE}/docs/architecture-security.md)
    ↓
Database Design                ← Database 종류, ID 전략, Multi-Tenant 방식 사용
    ↓
배포 / 운영 / 테스트 / 개발 환경 설계 ← Deployment Architecture, Technology Stack 사용
```

* 이 단계의 "기능" 입력은 도메인 분석(`docs/domain/`)의 행위 분석(Command, Business Rule, Domain Event)이다.
* 상세 기능 설계(`docs/features/`)는 이 단계의 결과를 사용하여 이후에 작성된다.

| 이후 단계 | 이 단계 결과를 사용하는 방식 |
|---|---|
| `{TEMPLATE}/docs/features.md` | Application / Module 구성, FD 사용 기술, 공통 기반 기능 |
| `{TEMPLATE}/docs/database.md` | Database 종류·제품, ID 전략, Multi-Tenant 방식, 일관성 전략 |
| `{TEMPLATE}/docs/dev.md`, `dev-*.md` | 코드 위치(Repository Architecture), Technology Stack, ADR |
| `{TEMPLATE}/docs/dev-setup.md` | Technology Stack, Deployment Architecture (대상 OS·CPU) |
| 배포 / 운영 설계 | Deployment Architecture, Observability Architecture |
| `{TEMPLATE}/TEST.md` | 테스트 도구 선택의 기준이 되는 언어·Framework |

---

## 3. 작업 전 확인할 문서

```text
GLOSSARY.md
PLAN/reference/                  # 초기 분석 자료 (기술 제약, 기존 환경)
docs/use-cases/                   # Actor, 외부 시스템, 핵심 흐름
docs/scenarios/                   # Platform별 흐름, 오류 처리
docs/requirements/
    functional-requirements.md
    non-functional-requirements.md   # 성능, 가용성, 확장성, 보안, 호환성 등 품질 요구
docs/domain/
    subdomains.md                # Core / Supporting / Generic
    bounded-contexts.md          # Context 경계 → Module 구성
    domain-events.md             # Application 간 연동 후보
    aggregates.md                # 일관성 경계, 동시 수정 가능성
docs/security/                    # 인증·인가, 데이터 보호, Network, Secret, 감사 정책
```

부족한 내용은 `PLAN/`의 원본 문서를 확인한다.

---

## 4. Deliverables (결과물)

`docs/architecture/` 폴더 하위에 다음 문서를 작성한다.

```text
docs/architecture/
├── README.md                       # 설계 요약, 문서 안내
├── architecture-drivers.md         # 1단계: 핵심 기능, 품질 속성, 제약
├── system-context.md               # 2단계: Actor, 외부 시스템, 시스템 경계
├── application-architecture.md     # 3단계: Application 구성, 내부 구조, 통신
├── technology-stack.md             # 4단계: 기술 선택과 정확한 버전
├── data-architecture.md            # 5단계: Database, ID 전략, 일관성, 저장소
├── common-foundation.md            # 6단계: 공통 기반 기능
├── security-overview.md            # 7단계: 보안 구조 개요 (상세는 security/, {TEMPLATE}/docs/architecture-security.md)
├── deployment-architecture.md      # 8단계: 실행 환경, 배포 구성
├── observability-architecture.md   # 8단계: 로그, Metric, 추적, 경보
├── repository-architecture.md      # 9단계: Repository와 코드 구조
├── adr.md                          # 주요 기술 결정 기록 (ADR)
├── architecture-traceability.md    # Driver / Requirement / Security ↔ 결정·구성 요소
├── open-questions.md
└── diagrams/                       # 16절: Top-down Mermaid 다이어그램
    ├── README.md
    ├── 01-system-context.mmd
    ├── 02-containers.mmd
    ├── 03-context-map.mmd
    ├── 04-components-{application}.mmd
    ├── 05-sequence-{use-case}.mmd
    ├── 06-deployment.mmd
    └── 07-security-boundary.mmd
```

---

## 5. 핵심 원칙

| 원칙 | 설명 |
|---|---|
| Driver 기반 | 모든 구조와 기술 결정은 Architecture Driver(핵심 기능, 품질 속성, 제약)에 근거한다. |
| 가장 단순한 구조 | 요구사항을 만족하는 **가장 단순한 구조**를 선택한다. 필요 근거 없이 분산 구조, Microservice, Message Broker를 도입하지 않는다. |
| 결정의 기록 | 되돌리기 어려운 결정은 모두 ADR로 남긴다. 대안과 선택 이유를 함께 기록한다. |
| Clean Architecture | 모든 Application은 EBR → ABR → IA → FD 계층과 의존성 규칙(FD → IA → ABR → EBR)을 따른다. |
| 보안 내재화 | 보안 정책은 구현 후 추가하지 않고, 구성 요소와 경계로 설계에 포함한다. |
| 운영 가능성 | 배포, 관측, 장애 대응을 설계 단계에서 고려한다. |
| 현실성 | 팀 역량, 운영 복잡도, 비용, 기존 환경(PLAN의 제약)을 근거에 포함한다. |

---

## 6. 1단계: Architecture Drivers

`architecture-drivers.md`에 구조를 결정짓는 요소를 정리한다.

### 6.1 핵심 기능 Driver

* Core Subdomain의 Use Case, 구조에 큰 영향을 주는 기능(실시간 처리, 대량 데이터, 장비 연동, Offline 동작 등)을 선별한다.

### 6.2 품질 속성 (Quality Attribute)

Non-Functional Requirements를 **측정 가능한 시나리오**로 정리하고 우선순위를 정한다.

| ID | 품질 속성 | 시나리오 | 측정 기준 | 우선순위 | 출처 |
|---|---|---|---|---|---|
| QA-001 | 성능 | 사용자가 목록 화면을 열 때 | 95%가 1초 이내 응답 | High | NFR-PERF-001 |
| QA-002 | 가용성 | 서버 재시작 시 | 1분 이내 서비스 복구 | Medium | NFR-AVAIL-001 |

품질 속성 예: 성능, 확장성, 가용성, 신뢰성, 보안, 유지보수성, 이식성(Platform), 운영성, 관측 가능성

### 6.3 제약 (Constraint)

* 이미 정해진 기술·환경·조직 제약을 정리한다. (예: 배포 방식, 대상 Host 환경, 개발 PC 운영체제, 사용해야 하는 기술)
* 제약마다 출처(PLAN, Requirement, 보안 정책)를 기록한다.

---

## 7. 2단계: System Context

`system-context.md`에 시스템 경계를 정의한다.

* 시스템을 사용하는 Actor (Use Case의 Actor)
* 시스템이 연동하는 외부 시스템, 외부 장비, OS 기능
* 각 연동의 방향, 목적, 주고받는 데이터, 연동 방식(개략)
* 시스템의 책임 범위와 범위 밖 (`PLAN/reference/` 또는 Requirement 근거)

---

## 8. 3단계: Application Architecture

`application-architecture.md`에 작성한다.

### 8.1 Application 구성

* Platform(Server, Web, Mobile, Desktop 등)과 실행 단위 기준으로 Application을 나눈다.
* Application마다 책임, 대상 Actor, 대상 Platform, 포함 Bounded Context를 정의한다.

| Application | 책임 | Platform | 포함 Context | 근거 |
|---|---|---|---|---|
| (예) backend | API 제공, 데이터 저장, 분석 | Server | Inventory, Analysis | UC-…, QA-… |
| (예) desktop | 신호 수집, 결과 표시 | Windows | Scan | FR-…, Platform 제약 |

### 8.2 Module 구성

* Bounded Context를 Application 내부의 **Module**로 매핑한다. (기능 설계의 `{domain}`과 일치)
* Module 사이의 의존 관계와 허용 방향을 정의한다. Module 간 순환 의존을 허용하지 않는다.

### 8.3 내부 구조 (Clean Architecture)

* 모든 Application은 EBR / ABR / IA / FD 4계층으로 구성한다.
* Application별로 각 계층에 무엇이 위치하는지(예: UI는 FD, API Controller는 IA) 정리한다.
* 여러 Application이 공유하는 코드(공유 EBR 등)의 범위와 관리 방식을 정의한다.

### 8.4 통신 방식

| 연동 | 방식 | 동기 / 비동기 | 데이터 형식 | 인증 | 오류·재시도 | 근거 |
|---|---|---|---|---|---|---|
| (예) desktop → backend | REST API | 동기 | JSON | Token | 재시도 3회 | QA-… |
| (예) backend 내부 Context 간 | Domain Event | 비동기 | | | | aggregates.md |

* API 형식(REST 등), Versioning 규칙, 오류 응답 공통 형식을 정의한다.
* 비동기 통신은 근거(품질 속성, Aggregate 간 결과적 일관성)가 있을 때만 도입한다.

---

## 9. 4단계: Technology Stack

`technology-stack.md`에 다음 분류의 기술을 결정한다.

```text
Programming Language / Runtime      Framework (Server, Web, Mobile, Desktop)
Database Product                    Data Access / Migration Tool
Cache / Message Broker              Object / File Storage
Reverse Proxy / API Gateway         Container Runtime / Orchestration
Host Operating System               Logging / Monitoring Stack
CI/CD Tool                          Test Framework ({TEMPLATE}/TEST.md 기준)
```

### 9.1 작성 형식

| 분류 | 선택 | 정확한 버전 | 대안 | 선택 근거 | ADR |
|---|---|---|---|---|---|
| (예) Database | (제품명) | x.y | (대안 제품) | QA-001, 팀 경험, 운영 비용 | ADR-004 |

### 9.2 선택 기준

* Driver(품질 속성, 제약), 팀 역량, 운영 복잡도, 보안, 유지보수성, 확장성, 비용, Community·지원 기간
* 모든 Application에 걸쳐 **같은 문제에는 같은 기술**을 사용하는 것을 원칙으로 한다.
* 사용하지 않는 분류는 "사용 안 함"과 이유를 기록한다.

---

## 10. 5단계: Data Architecture

`data-architecture.md`에 작성한다. 이 내용은 Database 설계(`{TEMPLATE}/docs/database.md`)의 입력이 된다.

| 항목 | 결정할 내용 |
|---|---|
| 저장소 구성 | Database 종류(관계형 등)와 제품, Application·Context별 소유 관계 |
| ID 전략 | 내부 식별자 생성 방식(무작위 고유값 / 순차값), 외부 노출 식별자 정책 |
| Multi-Tenant | 사용 여부와 격리 방식(공유 Table + Tenant Column / 분리) |
| 일관성 | Transaction 범위(원칙: 하나의 Aggregate), Aggregate 간 결과적 일관성 방식(Domain Event, Outbox 등) |
| 동시성 | 동시 수정 제어 방식 (낙관적 잠금 등) |
| Cache | 사용 대상, 무효화 정책 |
| 파일 / 대용량 데이터 | 저장 위치와 참조 방식 |
| 보존 / Backup | 보존 기간, Backup 주기와 복구 목표 (보안·운영 정책 근거) |
| 시각 | 저장 기준 Time Zone (UTC 원칙) |

---

## 11. 6단계: 공통 기반 기능 (Common Foundation)

`common-foundation.md`에 모든 Application과 Module이 공통으로 사용하는 기반 기능을 정의한다.
기능 설계와 개발 지침서(`{TEMPLATE}/docs/dev.md` 7절)는 여기서 정의한 기반 기능을 사용한다.

| 기반 기능 | 정의할 내용 |
|---|---|
| Configuration | 설정 로딩 방식, `env.*` 파일 구조(AGENTS.md), 필수 설정 검증 |
| Logging | Log 형식(구조화 여부), Level 기준, 민감정보 Masking |
| Error Handling | 오류 분류(Domain / Application / System), **공통 오류 응답 형식** |
| 인증 / 인가 기반 | 인증 방식, 요청자 정보(Actor, Tenant, 권한) 전달 방식 |
| Validation | 입력 형식 검증 위치(IA)와 공통 규칙 |
| Transaction | Transaction 관리 방식 (ABR의 Port로 추상화) |
| Clock / ID | 현재 시각, 식별자 생성의 추상화 (ABR Port) |
| Observability | Metric, Tracing, 상관 ID(Correlation ID) 전달 |
| Audit | 감사 기록 대상과 방식 (보안 정책 근거) |
| 국제화 | 다국어·지역 형식 필요 여부 |

각 기반 기능마다 **추상화가 위치하는 계층**(예: ABR의 Port)과 **구현이 위치하는 계층**(FD)을 명시한다.

---

## 12. 7단계: Security Architecture

`security-overview.md`에 보안 구조의 **개요**를 작성한다. 상세 설계(위협 모델, 진입점별 통제, 통제 목록, 보안 다이어그램)는 기능 설계 이후 `{TEMPLATE}/docs/architecture-security.md`에 따라 `docs/architecture/security/`에 작성한다.

이 단계에서 결정할 개요는 다음과 같다. 다른 구조 결정(Application 구성, Technology Stack, Deployment)에 영향을 주기 때문이다.

* 신뢰 경계(Trust Boundary)와 보안 영역(Zone)의 큰 구성
* 인증 방식(자체 인증 / 외부 Identity Provider 등)과 Token·Session 방식
* Secret 저장·주입 방식
* 외부 노출 지점(Reverse Proxy 등)의 구성
* 주요 SEC 정책과 이를 담당할 구성 요소의 대응 (개략)

---

## 13. 8단계: Deployment / Observability Architecture

### 13.1 Deployment (`deployment-architecture.md`)

| 항목 | 결정할 내용 |
|---|---|
| 환경 | dev / sandbox / test / stage / pub 환경의 구성과 차이 (sandbox: Agent의 회귀 테스트, test: 배포 테스트 서버, stage: 테스트 서버, pub: 운영 서버) |
| 실행 단위 | Application별 실행 형태(Container, 설치형 등)와 대상 OS·CPU Architecture |
| Topology | Host, Container, Network, Port 배치 |
| 배포 방식 | Build 위치, 결과물 전달 방식, 기동 방식 (제약 근거) |
| 확장 / 복구 | 수평 확장 여부, 재시작 정책, 장애 시 복구 절차 개요 |
| 장애 대응 | 외부 연동 Timeout, 재시도, Circuit Breaker 정책 |

상세 배포 절차와 Script는 배포 설계 단계에서 작성한다.

### 13.2 Observability (`observability-architecture.md`)

* Log 수집·보관 위치, Metric 항목(품질 속성 측정 기준과 연결), 추적 방식, 경보 기준
* 운영 설계 단계에서 상세화할 항목을 표시한다.

---

## 14. 9단계: Repository Architecture

`repository-architecture.md`에 작성한다. 개발 지침서(`{TEMPLATE}/docs/dev.md` 5절)와 개발 환경 설계가 이 문서를 따른다.

* Repository 구성 (단일 / 복수)과 근거
* `src/` 하위 구조: Application별 폴더, Clean Architecture 계층 폴더, 공유 Module (`{TEMPLATE}/docs/dev.md` 5절 기본 구조와의 대응)
* 테스트 위치: Stack 관례 위치와 `src/tests/` (`{TEMPLATE}/TEST.md` 4절)
* Package / Namespace 명명 규칙
* 표준 명령(`build`, `lint`, `test:*`, `start`)의 정의 위치

---

## 15. ADR (Architecture Decision Record)

되돌리기 어렵거나 여러 Application에 영향을 주는 결정은 `adr.md`에 기록한다.

```markdown
## ADR-001 {결정 제목}

### Status
Proposed | Accepted | Superseded by ADR-xxx

### Context
(관련 Driver, 품질 속성, 제약)

### Decision
### Alternatives
| 대안 | 장점 | 단점 |
|---|---|---|

### Consequences
(긍정적 영향, 부정적 영향, 후속 작업)

### Related
QA-…, SEC-…, FR-…
```

* ADR은 삭제하지 않는다. 결정이 바뀌면 새 ADR을 만들고 이전 ADR을 `Superseded`로 표시한다.

---

## 16. Top-down 다이어그램 작성

설계를 마친 뒤, 전체 시스템을 **큰 그림에서 세부로(Top-down)** 내려가는 순서로 Mermaid 다이어그램 파일을 `docs/architecture/diagrams/`에 생성한다.

### 16.1 파일과 순서

| 순서 | 파일 | 수준 | 내용 | Mermaid 형식 |
|---|---|---|---|---|
| 1 | `01-system-context.mmd` | 시스템 전체 | 시스템을 하나의 상자로 두고 Actor, 외부 시스템·장비와의 관계 | `flowchart TB` |
| 2 | `02-containers.mmd` | Application | Application, Database, Cache, Broker, 외부 시스템과 통신 방식 | `flowchart TB` |
| 3 | `03-context-map.mmd` | Domain | Bounded Context와 Context 간 관계, 소속 Application | `flowchart TB` |
| 4 | `04-components-{application}.mmd` | Application 내부 | Module과 EBR / ABR / IA / FD 계층, 주요 Port·Gateway | `flowchart TB` |
| 5 | `05-sequence-{use-case}.mmd` | 동작 | Core Use Case의 주요 흐름 (Actor → FD → IA → ABR → EBR → 저장소) | `sequenceDiagram` |
| 6 | `06-deployment.mmd` | 배포 | 환경별 Host, Container, Network, Port, 배포 경로 | `flowchart TB` |
| 7 | `07-security-boundary.mmd` | 보안 개요 | 신뢰 경계·Zone 개요, Zone별 구성 요소, 외부 노출 지점 (구성 요소 수준) | `flowchart TB` |

* 4번은 Application마다, 5번은 Core Subdomain의 핵심 Use Case마다 하나씩 작성한다.
* `diagrams/README.md`에 위 순서대로 파일 목록과 각 다이어그램의 한 줄 설명을 작성한다.

**7번 보안 개요 다이어그램의 범위**

* 7번은 기능 설계(TASK-00000008)가 보안 아키텍처 설계보다 먼저 참조할 **개요**다. `security-overview.md`의 내용만 그린다.
* 포함: Zone(`subgraph`), Zone별 구성 요소(2번과 같은 이름), 외부에서 진입하는 지점
* 제외: 인증·인가 흐름, Port 번호, 방화벽 규칙, 통제 ID(CTRL), 데이터 분류 → 보안 아키텍처 다이어그램(`docs/architecture/security/diagrams/`)에서 그린다.
* Zone 이름은 보안 아키텍처 다이어그램에서 그대로 사용된다. 보안 아키텍처 설계(TASK-00000009)에서 Zone 구성이 바뀌면 그 TASK에서 7번도 함께 수정한다.

### 16.2 작성 규칙

* 구조 다이어그램은 위에서 아래로 읽히도록 `flowchart TB`를 사용한다.
* **상위 다이어그램의 요소는 하위 다이어그램에서 같은 이름으로 다시 나타나야 한다.** (예: 2번의 `backend`는 4번 `04-components-backend.mmd`의 최상위 경계)
* 하위 다이어그램은 상위 다이어그램에 없는 Application·외부 시스템을 새로 만들지 않는다.
* 요소 이름은 `GLOSSARY.md`와 설계 문서의 이름을 그대로 사용한다.
* 관계선에는 목적이나 통신 방식을 표시한다. (예: `backend -->|REST / HTTPS| db`)
* 하나의 다이어그램은 약 20개 요소 이내로 유지하고, 넘으면 하위 다이어그램으로 나눈다.
* Secret, 실제 IP·Host 주소, 계정 정보를 다이어그램에 넣지 않는다.
* 각 파일 첫 줄에 주석으로 제목과 관련 설계 문서를 적는다. (`%% 02 Containers - application-architecture.md`)

### 16.3 예시

```mermaid
%% 01 System Context - system-context.md
flowchart TB
    user([Field Engineer])
    admin([Tenant Admin])
    system[Wi-Fi Analysis System]
    adapter[[Wi-Fi Adapter / OS API]]
    idp[[External Identity Provider]]

    user -->|측정·진단| system
    admin -->|Device·사용자 관리| system
    system -->|AP 정보 수집| adapter
    system -->|인증 위임| idp
```

```mermaid
%% 02 Containers - application-architecture.md
flowchart TB
    user([Field Engineer])
    subgraph system[Wi-Fi Analysis System]
        desktop[desktop<br/>신호 수집·표시]
        web[web<br/>관리 화면]
        backend[backend<br/>API·분석]
        db[(Database)]
    end
    adapter[[Wi-Fi Adapter / OS API]]

    user --> desktop
    user --> web
    desktop -->|REST / HTTPS| backend
    web -->|REST / HTTPS| backend
    backend -->|Data Access| db
    desktop -->|Driver| adapter
```

```mermaid
%% 04 Components backend - application-architecture.md
flowchart TB
    subgraph backend
        subgraph FD[FD]
            http[HTTP Server]
            dbdrv[Database Driver]
        end
        subgraph IA[IA]
            ctrl[DeviceController]
            gw[DeviceGateway]
        end
        subgraph ABR[ABR]
            uc[RegisterDevice]
            port{{DeviceRepository Port}}
        end
        subgraph EBR[EBR]
            dev[Device Aggregate]
        end
    end
    http --> ctrl --> uc --> dev
    uc --> port
    gw -.implements.-> port
    gw --> dbdrv
```

---

## 17. Traceability

`architecture-traceability.md`에 다음을 작성한다.

| 출처 | ID | 반영된 결정 / 구성 요소 | ADR | 다이어그램 |
|---|---|---|---|---|
| 품질 속성 | QA-001 | Cache 도입, 목록 Index 전략 | ADR-005 | 02 |
| 보안 정책 | SEC-AUTHN-001 | 인증 Module, Token 검증 Middleware | ADR-007 | 07 |
| Use Case | UC-SCAN-001 | desktop 수집 → backend 저장 흐름 | ADR-002 | 05 |

* 모든 High 우선순위 품질 속성, 모든 보안 정책, 모든 Core Use Case가 하나 이상의 결정·구성 요소에 연결되어야 한다.

---

## 18. Open Questions

입력 문서만으로 결정할 수 없는 사항은 추측으로 확정하지 않는다.

```markdown
## OQ-ARCH-001

### Question
### Options
### Impact
### Status
Open | Answered | Closed

답변 :
```

---

## 19. 작성 절차

1. 입력 문서를 읽고 Actor, 외부 시스템, 품질 요구, 제약, Subdomain, Context를 정리한다.
2. **1단계** Architecture Driver(핵심 기능, 품질 속성 시나리오, 제약)를 정의한다.
3. **2단계** System Context를 정의한다.
4. **3단계** Application, Module, 내부 구조, 통신 방식을 설계한다.
5. **4단계** Technology Stack을 선택하고 ADR을 작성한다.
6. **5단계** Data Architecture를 결정한다.
7. **6단계** 공통 기반 기능을 정의한다.
8. **7단계** 보안 정책을 구조적 통제로 매핑한다.
9. **8단계** Deployment / Observability Architecture를 설계한다.
10. **9단계** Repository Architecture를 정의한다.
11. **Top-down 다이어그램**을 16절 순서대로 생성하고, 설계 문서와 이름·구성이 일치하는지 확인한다.
12. Traceability와 Open Questions를 정리한다.

---

## 20. 금지 사항

* 근거(Driver, 제약, 정책) 없이 기술이나 구조를 선택하지 않는다.
* 필요 근거 없이 복잡한 구조(Microservice, 분산 Transaction, 다중 Database)를 도입하지 않는다.
* Clean Architecture 의존성 규칙에 어긋나는 구조(예: EBR이 Framework에 의존)를 설계하지 않는다.
* 버전을 "최신"처럼 모호하게 적지 않는다.
* 설계 문서와 다른 이름·구성을 다이어그램에 사용하지 않는다.
* Secret, 실제 IP·Host 주소, 계정 정보를 문서·다이어그램에 기록하지 않는다.
* 상세 기능 설계, Table 설계, 배포 Script를 이 단계에서 작성하지 않는다.

---

## 21. 완료 조건 Checklist

* [ ] `docs/architecture/` 하위에 Deliverables 문서가 모두 작성되어 있다.
* [ ] 품질 속성이 측정 가능한 시나리오와 우선순위로 정의되어 있다.
* [ ] 모든 Application의 책임, Platform, 포함 Context, 내부 4계층 구성이 정의되어 있다.
* [ ] 모든 기술 선택에 정확한 버전, 대안, 근거, ADR이 있다.
* [ ] Database 종류, ID 전략, Multi-Tenant 방식, 일관성 전략이 결정되어 있다.
* [ ] 공통 기반 기능이 추상화 계층과 구현 계층과 함께 정의되어 있다.
* [ ] 보안 구조 개요(신뢰 경계, 인증 방식, Secret 방식, 외부 노출 지점)가 결정되어 있다.
* [ ] 환경별 배포 구성과 관측 방식이 정의되어 있다.
* [ ] Repository와 `src/` 구조가 `{TEMPLATE}/docs/dev.md`, `{TEMPLATE}/TEST.md`와 일치한다.
* [ ] `diagrams/`에 Top-down 순서의 Mermaid 파일이 모두 생성되어 있고, 상위·하위 다이어그램의 요소 이름이 일치한다.
* [ ] High 품질 속성, 보안 정책, Core Use Case가 Traceability에 연결되어 있다.
* [ ] 결정되지 않은 사항이 `open-questions.md`에 기록되어 있다.
