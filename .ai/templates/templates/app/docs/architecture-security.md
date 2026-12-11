# Security Architecture Design 작업 지시서

## 1. 목적

보안 정책 단계(`{TEMPLATE}/docs/security.md`)에서 정의한 정책을, 확정된 System Architecture와 기능 설계 위에서 **구체적인 구성 요소와 통제(Control)로 구현하는 방법**을 설계한다.

| 문서 | 역할 | 결과 위치 |
|---|---|---|
| `{TEMPLATE}/docs/security.md` | **무엇을** 지켜야 하는가 (정책, 원칙, 자산, Actor, 위협 후보, Matrix, 보안 테스트 요구) | `docs/security/` |
| **이 문서** | 정책을 **어떤 통제로, 어느 구성 요소·계층에서, 어떻게 검증하며** 지키는가 | `docs/architecture/security/` |

이 문서는 정책을 **다시 정의하지 않는다.** 정책, 원칙, 자산, Actor, Matrix는 `docs/security/`의 결과 문서를 SEC ID로 참조하고, 이 단계에서는 다음만 결정한다.

* 실제 데이터 흐름에 대한 위협 분석
* 정책을 구현하는 통제와 그 위치 (Application, 계층, 구성 요소)
* 실제 Zone 구성, Port, 인증·인가 흐름, Secret·키 저장 방식 같은 **구현 결정**
* 기능 설계의 진입점별 통제
* 통제별 검증 방법
* Top-down 보안 다이어그램

보안 원칙(Least Privilege, Default Deny, Defense in Depth 등)은 `{TEMPLATE}/docs/security.md` 2절을 따른다.

용어는 `GLOSSARY.md`를 따른다.

---

## 2. 전체 흐름에서의 위치

```text
Domain Analysis
    ↓
Security Policy ({TEMPLATE}/docs/security.md)          ← 정책 정의
    ↓
System Architecture ({TEMPLATE}/docs/architecture.md)  ← 보안 구조 개요 (7단계)
    ↓
Functional Specification ({TEMPLATE}/docs/features.md) ← 진입점, 외부 연동, Platform
    ↓
Security Architecture Design               ← 현재 단계: 정책 → 통제
    ↓
Database Design                            ← 데이터 보호 구현 결정 사용
    ↓
배포 / 운영 / 테스트 / 개발 환경 설계 / 개발 ← 통제 구현과 검증
```

* 정책 단계에서 "Architecture에서 결정"으로 남긴 항목(인증 기술, Secret 저장소, Reverse Proxy 제품, Port 번호, Alert 도구 등)은 이 단계에서 Architecture의 Technology Stack을 기준으로 구체화한다.
* Technology Stack에 없는 보안 제품·Library가 필요하면 ADR 후보로 `open-questions.md`에 기록한다.

---

## 3. 작업 전 확인할 문서

### 3.1 보안 정책 단계 결과 (재정의하지 않고 참조)

| 문서 (`docs/security/`) | 이 단계에서 사용하는 내용 |
|---|---|
| `security-policy.md` | SEC 정책 목록(Summary Table), 보호 자산, 보안 Actor, Trust Boundary 원칙 |
| `authentication.md` | 인증 주체별 정책, Authentication Matrix, Session·Token 정책 |
| `authorization.md` | 권한 모델, Authorization Matrix, 소유권, Tenant 격리 정책 |
| `network-security.md` | Network Zone 정책, 노출 정책, Network Exposure Matrix, TLS 정책 |
| `secrets-management.md` | Secret 유형, Secret Inventory, 저장·교체·Logging 정책 |
| `data-security.md` | 데이터 분류, 전송·저장 암호화 정책, Masking, Backup, 삭제 정책 |
| `application-security.md`, `api-security.md` | 입력 검증, Injection, XSS, CSRF, Rate Limit, Upload, 오류 처리 정책 |
| `device-security.md` | 장비 인증, 명령, Provisioning, 물리 위험 정책 |
| `audit-policy.md` | 감사 대상, Audit Matrix, Monitoring·Alert 후보 |
| `compliance.md` | 개인정보, 최소 수집, 보존·삭제 요구 |
| `threat-model.md` | 위협 후보 목록 |
| `security-traceability.md` | SEC 정책 ↔ Requirement |

* 정책 단계에서 작성하지 않은 선택 문서는 `security-policy.md`의 해당 절을 참조한다.
* 정책이 없거나 모호해서 통제를 정할 수 없으면 정책을 임의로 만들지 않고 `open-questions.md`에 기록한다.

### 3.2 그 밖의 입력

```text
GLOSSARY.md
docs/domain/                        # 민감 데이터가 속한 Aggregate, 소유 관계
docs/architecture/
    system-context.md
    application-architecture.md    # Application, 통신 방식
    technology-stack.md            # 통제 구현 기술의 기준
    data-architecture.md
    common-foundation.md           # 인증·인가 기반, Logging, Error Handling
    deployment-architecture.md
    security-overview.md           # 보안 구조 개요
    diagrams/                      # 상위 다이어그램 (이름 일치 기준)
docs/features/
    ia/                            # Controller = 외부 진입점, Error Mapping
    fd/                            # 외부 요소, Platform별 기능
    platform-specific-features.md
```

---

## 4. Deliverables (결과물)

`docs/architecture/security/` 폴더 하위에 다음 문서를 작성한다.
정책 단계 결과(`docs/security/`)와 파일 이름이 겹치지 않도록 **설계·통제 중심의 이름**을 사용한다.

```text
docs/architecture/security/
├── README.md                     # 설계 요약, 문서 안내
├── data-flow.md                  # 1단계: 실제 구성 요소 기준 데이터 흐름
├── threat-analysis.md            # 2단계: STRIDE 위협 분석, 위험 평가
├── zone-design.md                # 3단계: Zone 구성, 경계 통제, Port·방화벽 규칙
├── identity-access-design.md     # 4단계: 인증·인가 구현 위치와 흐름
├── data-protection-design.md     # 5단계: 암호화 구간, 키 관리 구현
├── secret-controls.md            # 6단계: 환경별 Secret 저장·주입·교체 구현
├── entry-point-controls.md       # 7단계: 진입점별 통제, 계층별 배치
├── client-device-controls.md     # 8단계: Client Application, 장비 통제 구현
├── monitoring-design.md          # 9단계: 보안 Log·감사·경보 구현 흐름
├── supply-chain-controls.md      # 10단계: 의존성·빌드·배포 통제 구현
├── security-controls.md          # 11단계: 통제 목록과 검증 방법
├── control-traceability.md       # SEC 정책 ↔ 위협 ↔ 통제 ↔ 구현 위치 ↔ 검증
├── open-questions.md
└── diagrams/                     # 16절: Top-down Mermaid 다이어그램
```

---

## 5. 작성 원칙

| 원칙 | 설명 |
|---|---|
| 정책 재정의 금지 | 정책 문장, 자산 목록, Actor, Matrix를 다시 쓰지 않는다. SEC ID와 문서 경로로 참조한다. |
| 정책 완전 반영 | 모든 SEC 정책은 하나 이상의 통제(CTRL)로 구현된다. |
| 근거 있는 통제 | 모든 통제는 하나 이상의 SEC 정책 또는 위협(THR)에 근거한다. |
| 구현 위치 명시 | 모든 통제에 Application, 계층(EBR / ABR / IA / FD), 구성 요소를 적는다. |
| 검증 가능 | 모든 통제에 검증 방법(테스트, 점검, 감시)을 적는다. |
| 이름 일치 | 구성 요소 이름은 `docs/architecture/`와 동일하게 사용한다. |

---

## 6. 1단계: 데이터 흐름

`data-flow.md`에 작성한다.

* **참조**: 보호 자산과 분류는 `security-policy.md`(Protected Assets), `data-security.md`(Data Classification)를 따른다.
* **이 단계에서 결정**:
  * 자산이 실제로 저장되는 구성 요소(Application, 저장소, Client Local)
  * Actor, Application, 저장소, 외부 시스템 사이의 실제 데이터 흐름
  * 각 흐름이 운반하는 자산 분류와 통과하는 Trust Boundary (`security-policy.md`의 경계 원칙을 실제 구성 요소에 대응)

이 흐름은 2단계 위협 분석의 대상이 된다.

---

## 7. 2단계: 위협 분석

`threat-analysis.md`에 작성한다.

* **참조**: 위협 후보는 `threat-model.md`(없으면 `{TEMPLATE}/docs/security.md` 11절 목록)를 입력으로 사용한다.
* **이 단계에서 결정**: 데이터 흐름의 각 요소(Actor, Process, 저장소, 흐름, 경계)에 대해 **STRIDE** 관점으로 위협을 구체화하고 위험을 평가한다.

| 분류 | 위협 | 대응 성격 |
|---|---|---|
| S (Spoofing) | 신원 위장 | 인증 |
| T (Tampering) | 데이터·코드 변조 | 무결성 보호 |
| R (Repudiation) | 행위 부인 | 감사 기록 |
| I (Information Disclosure) | 정보 유출 | 암호화, 접근 통제, Masking |
| D (Denial of Service) | 서비스 거부 | Rate Limit, 자원 제한 |
| E (Elevation of Privilege) | 권한 상승 | 인가, 최소 권한 |

| ID | 대상 요소 | STRIDE | 위협 | 위협 후보 | 가능성 | 영향 | 위험 | 대응 통제 | 잔여 위험 |
|---|---|---|---|---|---|---|---|---|---|
| THR-001 | 로그인 API | S | 비밀번호 무차별 대입 | Brute Force | High | High | **High** | CTRL-AUTH-002, CTRL-APP-004 | Low |
| THR-002 | Device 조회 API | E | 다른 Tenant의 Device 조회 | Tenant Data Leakage | Medium | High | **High** | CTRL-AUTHZ-003 | Low |

* 위험 = 가능성 × 영향 (High / Medium / Low)
* High 위험은 반드시 대응 통제를 가진다. 수용하는 위험은 근거를 기록하고 `open-questions.md`에 확인 요청을 남긴다.

---

## 8. 3단계: Zone 설계

`zone-design.md`에 작성한다.

* **참조**: Zone 정책, 노출 정책, Network Exposure Matrix, TLS 정책은 `network-security.md`를 따른다.
* **이 단계에서 결정**:
  * 정책의 논리 Zone을 실제 구성 요소(Host, Container, Network)에 배치
  * 각 경계에서 수행하는 통제 (TLS 종료, 인증 확인, Rate Limit, 요청 크기 제한, 보안 Header 등)
  * 실제 Port와 방화벽 허용 규칙 (나가는 연결 포함)

| 규칙 ID | From (Zone / 구성 요소) | To (Zone / 구성 요소) | Protocol | Port | 허용 | 근거 정책 |
|---|---|---|---|---|---|---|
| FW-001 | Internet | Reverse Proxy | HTTPS | (정의) | 허용 | SEC-NET-001 |
| FW-002 | backend | Database | DB Protocol | (정의) | 허용 | SEC-NET-002 |
| FW-999 | 모든 출처 | 모든 대상 | - | - | **거부** | Default Deny |

---

## 9. 4단계: 신원·접근 설계

`identity-access-design.md`에 작성한다.

* **참조**: 인증 주체별 정책, Session·Token 정책은 `authentication.md`, 권한 모델·Matrix·Tenant 격리 정책은 `authorization.md`를 따른다.
* **이 단계에서 결정**:
  * 인증 방식의 구현 (Token 형식·서명 방식, 저장 위치, 갱신·폐기 흐름)
  * 인가 **검사 위치**

| 검사 | 위치 (계층) | 구성 요소 | 근거 정책 |
|---|---|---|---|
| 인증 여부 확인 | FD | 인증 Middleware | SEC-AUTHN-… |
| 요청자 정보 추출 | IA | Controller | |
| 기능 권한 확인 | ABR | Use Case (`{TEMPLATE}/docs/dev-abr.md` 권한 확인) | SEC-AUTHZ-… |
| 소유권·Tenant 확인 | ABR + 조회 조건 | Use Case, Gateway | SEC-AUTHZ-… |

  * Tenant 격리 구현 방식과 Database 설계(`tenant_id`)와의 연결
  * 관리자·운영 접근 경로의 구현 (접근 수단, 권한 분리, 기록)

---

## 10. 5단계: 데이터 보호 설계

`data-protection-design.md`에 작성한다.

* **참조**: 암호화·Masking·Backup·삭제 정책은 `data-security.md`, 보존·삭제 요구는 `compliance.md`를 따른다.
* **이 단계에서 결정**:
  * 실제 암호화 구간과 방식 (Client ↔ Edge ↔ Application ↔ Data)
  * 저장 암호화의 적용 계층 (저장소 단위 / Column 단위)과 대상
  * 키 종류, 저장 위치, 접근 권한, 교체 방식
  * Masking 적용 지점 (API 응답, 화면, Log)
  * 암호화한 데이터의 검색 방식 (검색용 Hash 등) → Database 설계로 전달

---

## 11. 6단계: Secret 통제

`secret-controls.md`에 작성한다.

* **참조**: Secret 유형, Secret Inventory, 저장·교체·Logging 정책은 `secrets-management.md`를 따른다.
* **이 단계에서 결정**:

| Secret (Inventory 항목) | sandbox 저장 / 주입 | test 저장 / 주입 | stage 저장 / 주입 | pub 저장 / 주입 | 교체 방식 | 근거 정책 |
|---|---|---|---|---|---|---|
| (예) DB 계정 | `env.sandbox` (Local DB, 가짜 값) | `env.test.local` → 배포 시 주입 | `env.stage.local` → 배포 시 주입 | `env.pub.local` → 배포 시 주입 | 수동 / 자동 | SEC-SECRET-… |

  * `env.*` 파일, `env.*.local` Secret 파일(`AGENTS.md`)과 Secret 저장소의 관계
  * 유출 방지 구현 (형상 관리 제외, Log Masking, Secret Scan 위치)
  * Secret 값은 기록하지 않는다.

---

## 12. 7단계: 진입점 통제

`entry-point-controls.md`에 작성한다.

* **참조**: 입력 검증, Injection, XSS, CSRF, Rate Limit, Upload, 오류 처리 정책은 `application-security.md`, `api-security.md`를 따른다.
* **이 단계에서 결정**: 기능 설계의 **모든 외부 진입점**(IA Controller, 장비 연동, 파일 Import 등)에 적용할 통제

| 진입점 (IA Feature) | 인증 | Permission | 입력 검증 | Rate Limit | CSRF | 출력 Encoding | 감사 기록 | 관련 위협 |
|---|---|---|---|---|---|---|---|---|
| IA-DEVICE-001 Device 등록 | 필수 | `device:create` | IA 형식 + EBR 규칙 | 사용자당 N/분 | 해당 시 | JSON | Y | THR-002 |
| IA-AUTH-001 로그인 | 없음 | - | 형식 | IP·계정당 N/분 | 해당 시 | - | Y | THR-001 |

**계층별 통제 배치 (Clean Architecture)**

| 계층 | 담당 통제 |
|---|---|
| EBR | 비즈니스 불변 조건(값 범위, 상태 전이)으로 잘못된 데이터 차단 |
| ABR | 권한·소유권·Tenant 확인, 감사 Event 발생 |
| IA | 입력 형식 검증, 요청자 정보 추출, 오류 Masking, 출력 Encoding |
| FD | TLS, 인증 Middleware, Rate Limit, 보안 Header, Secret 로딩, 암호화 Library |

---

## 13. 8단계: Client·장비 통제

`client-device-controls.md`에 작성한다.

* **참조**: 장비 인증·명령·Provisioning·물리 위험 정책은 `device-security.md`를 따른다.
* **이 단계에서 결정**:
  * Client Application(desktop, mobile, web)에 저장하는 Credential·Token·데이터의 보호 구현
  * OS 권한 요청 범위와 Platform별 구현 (`platform-specific-features.md`)
  * Client 갱신 파일의 무결성 확인 방식
  * 장비에서 받은 값을 외부 입력으로 검증하는 위치

---

## 14. 9단계: 감시 설계

`monitoring-design.md`에 작성한다.

* **참조**: 감사 대상, Audit Matrix, Monitoring·Alert 후보는 `audit-policy.md`를 따른다.
* **이 단계에서 결정**:
  * 보안 Log·감사 기록의 생성 위치(계층, 구성 요소), 수집 경로, 저장소, 변경 불가 보관 방식
  * Alert 후보별 탐지 조건, 경보 도구, 수신자
  * 대응 조치의 구현 수단 (계정 잠금, Token 폐기, Secret 긴급 교체) — 절차 상세는 운영 설계에서 작성

---

## 15. 10~11단계: 공급망 통제와 통제 검증

### 15.1 공급망 통제 (`supply-chain-controls.md`)

* **참조**: Dependency Security, Build / CI Security 정책은 `{TEMPLATE}/docs/security.md` 91~92절의 결과(`security-policy.md`)를 따른다.
* **이 단계에서 결정**:
  * 취약점 점검 도구와 실행 시점 (개발, 빌드, 배포 전)
  * Container Base Image와 갱신 주기
  * 빌드 결과물 무결성 확인 방식
  * 배포 경로(개발 PC → 배포 Host)의 접근 통제, 배포 계정 권한, 배포 Key 보관

### 15.2 통제 목록과 검증 (`security-controls.md`)

모든 통제를 ID와 함께 정리한다.

```text
CTRL-{영역}-{NUMBER}
영역: NET, AUTH, AUTHZ, DATA, SECRET, APP, CLIENT, LOG, SUPPLY
```

| ID | 통제 | 구현 위치 (Application / 계층 / 구성 요소) | 근거 정책 | 대응 위협 | 검증 방법 |
|---|---|---|---|---|---|
| CTRL-AUTH-002 | 로그인 실패 5회 시 계정 잠금 | backend / ABR | SEC-AUTHN-001 | THR-001 | ABR Unit 테스트 |
| CTRL-AUTHZ-003 | 모든 조회에 Tenant 조건 적용 | backend / ABR + IA Gateway | SEC-AUTHZ-002 | THR-002 | Contract / Integration 테스트 |
| CTRL-NET-001 | Database 외부 Port 미노출 | Deployment | SEC-NET-002 | THR-005 | 배포 후 Port 점검 |

* 보안 테스트 요구사항과 Negative Test 목록은 `docs/security/`의 Security Testing 결과를 참조하고, 각 항목을 담당 통제와 검증 방법에 연결한다.
* 검증 방법은 `{TEMPLATE}/TEST.md`의 테스트 종류(Unit, Contract, Integration, E2E) 또는 점검·감시 방법으로 적는다.
* 테스트로 검증하는 통제는 개발 TASK의 완료 조건에 포함될 수 있도록 Feature ID와 연결한다.

---

## 16. Top-down 다이어그램 작성

설계를 마친 뒤, 전체 보안 시스템을 **큰 그림에서 세부로(Top-down)** 내려가는 순서로 Mermaid 다이어그램 파일을 `docs/architecture/security/diagrams/`에 생성한다.

### 16.1 파일과 순서

| 순서 | 파일 | 수준 | 내용 | Mermaid 형식 |
|---|---|---|---|---|
| 1 | `01-security-context.mmd` | 시스템 전체 | 위협 주체, 최상위 Trust Boundary, 위협 주체가 접근할 수 있는 진입점 | `flowchart TB` |
| 2 | `02-security-zones.mmd` | 영역 | Architecture 7번 Zone 개요의 상세화: 경계 통제(CTRL), 노출 Interface·Port | `flowchart TB` |
| 3 | `03-data-flow.mmd` | 데이터 | 데이터 흐름, 자산 분류, 통과하는 Trust Boundary | `flowchart TB` |
| 4 | `04-identity-access.mmd` | 신원·접근 | 인증·인가 구성 요소와 검사 위치(FD → IA → ABR) | `flowchart TB` |
| 5 | `05-sequence-authn-{subject}.mmd` | 동작 | 인증 흐름 (로그인, Token 갱신·폐기, 장비 인증) | `sequenceDiagram` |
| 6 | `06-sequence-authz-{use-case}.mmd` | 동작 | 요청이 각 검사 위치를 통과하는 인가 흐름, 거부 분기 | `sequenceDiagram` |
| 7 | `07-data-protection.mmd` | 데이터 보호 | 암호화 구간, 저장 암호화, 키 저장 위치 | `flowchart TB` |
| 8 | `08-monitoring.mmd` | 감시 | 보안 Log·감사 기록 흐름, 탐지, 경보 | `flowchart TB` |
| 9 | `09-supply-chain.mmd` | 빌드·배포 | 의존성 → 빌드 → Image → 배포 경로와 통제 지점 | `flowchart TB` |

* 5번은 인증 주체(사람, 장비, 서비스)마다, 6번은 High 위험 위협과 관련된 Use Case마다 작성한다.
* `diagrams/README.md`에 위 순서대로 파일 목록과 각 다이어그램의 한 줄 설명을 작성한다.

**시스템 Architecture 다이어그램과의 역할 분담**

| 시스템 Architecture (`docs/architecture/diagrams/`) | 보안 Architecture (이 문서) |
|---|---|
| `01-system-context.mmd`: Actor, 외부 시스템 | 1번은 Actor·외부 시스템을 다시 그리지 않고, **위협 주체와 최상위 경계**를 더한다. Actor·외부 시스템은 같은 이름으로 최소한만 표시한다. |
| `07-security-boundary.mmd`: Zone 개요, 외부 노출 지점 | 2번은 7번의 **Zone 이름과 구성 요소 배치를 그대로** 사용하고, 경계 통제·Port·통제 ID를 더한다. |
| (인증 흐름 없음) | 인증·인가 흐름은 5·6번에서만 그린다. |

* 이 단계에서 Zone 구성(Zone 추가·삭제, 구성 요소의 Zone 이동, 외부 노출 지점 변경)이 바뀌면 `docs/architecture/diagrams/07-security-boundary.mmd`와 `docs/architecture/security-overview.md`를 함께 수정하고, 변경 내용을 `open-questions.md` 또는 `README.md`에 기록한다.

### 16.2 작성 규칙

* 구조 다이어그램은 위에서 아래로 읽히도록 `flowchart TB`를 사용한다.
* **Application, 저장소, 외부 시스템 이름은 `docs/architecture/diagrams/`와 동일하게** 사용한다. 보안 다이어그램에서 새로운 구성 요소를 만들지 않는다. (보안 전용 구성 요소는 예외로 하되 `security-controls.md`에 있어야 한다.)
* 상위 다이어그램의 요소는 하위 다이어그램에서 같은 이름으로 다시 나타나야 한다.
* Trust Boundary와 Zone은 `subgraph`로 표현한다.
* 통제 지점에는 통제 ID를 표시한다. (예: `proxy[Reverse Proxy<br/>CTRL-NET-001]`)
* 자산이 흐르는 관계선에는 데이터 분류를 표시한다. (예: `-->|개인정보 / TLS|`)
* 하나의 다이어그램은 약 20개 요소 이내로 유지하고, 넘으면 하위 다이어그램으로 나눈다.
* Secret 값, 실제 IP·Host 주소, 계정 이름은 넣지 않는다.
* 각 파일 첫 줄에 주석으로 제목과 관련 설계 문서를 적는다. (`%% 02 Security Zones - zone-design.md`)

### 16.3 예시

```mermaid
%% 02 Security Zones - zone-design.md
flowchart TB
    attacker([External Attacker])
    user([Field Engineer])

    subgraph internet[Internet - 신뢰 안 함]
        desktop[desktop]
    end
    subgraph edge[Edge Zone]
        proxy[Reverse Proxy<br/>CTRL-NET-001 TLS<br/>CTRL-APP-004 Rate Limit]
    end
    subgraph app[Application Zone]
        backend[backend<br/>CTRL-AUTH-001 Token 검증]
    end
    subgraph data[Data Zone - 외부 노출 없음]
        db[(Database<br/>CTRL-DATA-002 저장 암호화)]
    end

    user --> desktop
    desktop -->|HTTPS 443| proxy
    attacker -.차단.-> db
    proxy -->|내부 Network| backend
    backend -->|DB 계정| db
```

```mermaid
%% 06 Authorization - Device 조회 - identity-access-design.md
sequenceDiagram
    actor U as Tenant Admin
    participant FD as FD: Auth Middleware
    participant IA as IA: DeviceController
    participant ABR as ABR: GetDevice
    participant DB as Database

    U->>FD: GET /devices/{publicId} + Token
    alt Token 무효
        FD-->>U: 401
    else Token 유효
        FD->>IA: 요청 + 인증 정보
        IA->>ABR: Query(publicId, Actor, Tenant)
        ABR->>ABR: Permission 확인 (CTRL-AUTHZ-001)
        ABR->>DB: 조회 (publicId AND tenant) (CTRL-AUTHZ-003)
        alt 다른 Tenant / 없음
            ABR-->>IA: NOT_FOUND
            IA-->>U: 404
        else 허용
            ABR-->>IA: Result
            IA-->>U: 200
        end
    end
```

---

## 17. Traceability

`control-traceability.md`에 작성한다. (SEC 정책 ↔ Requirement 추적은 `docs/security/security-traceability.md`가 담당한다.)

| SEC 정책 | 위협 | 통제 | 구현 위치 | 관련 Feature | 검증 방법 | 다이어그램 |
|---|---|---|---|---|---|---|
| SEC-AUTHN-001 | THR-001 | CTRL-AUTH-002 | backend / ABR | ABR-AUTH-001 | ABR Unit 테스트 | 05 |
| SEC-AUTHZ-002 | THR-002 | CTRL-AUTHZ-003 | backend / ABR, IA | ABR-DEVICE-002 | Integration 테스트 | 06 |

* `security-policy.md` Summary Table의 모든 SEC 정책이 하나 이상의 통제에 연결되어야 한다.
* 모든 High 위험 위협이 하나 이상의 통제에 연결되어야 한다.
* 모든 외부 진입점(IA Controller)이 `entry-point-controls.md`에 있어야 한다.

---

## 18. Open Questions

```markdown
## OQ-SECARCH-001

### Question
### Related Policies / Threats / Controls
### Impact
### Status
Open | Answered | Closed

답변 :
```

---

## 19. 작성 절차

1. `docs/security/` 결과 문서에서 SEC 정책 목록, 자산, Matrix, 위협 후보를 확인한다. (재작성하지 않는다)
2. Architecture와 기능 설계에서 구성 요소, 외부 진입점, 외부 연동, Platform을 정리한다.
3. **1단계** 실제 구성 요소 기준 데이터 흐름을 정의한다.
4. **2단계** STRIDE로 위협을 구체화하고 위험을 평가한다.
5. **3~6단계** Zone·Port, 인증·인가 구현, 데이터 보호, Secret 통제를 결정한다.
6. **7~8단계** 진입점별 통제와 Client·장비 통제를 정의한다.
7. **9~10단계** 감시 구현과 공급망 통제를 정의한다.
8. **11단계** 통제 목록과 검증 방법을 정리한다.
9. **Top-down 다이어그램**을 16절 순서대로 생성하고, 시스템 Architecture 다이어그램과 이름이 일치하는지 확인한다.
10. Traceability와 Open Questions를 정리한다.

---

## 20. 금지 사항

* `docs/security/`의 정책, 자산 목록, Actor, Matrix를 이 단계 결과 문서에 다시 작성하지 않는다. (참조만 한다)
* 정책보다 약한 통제를 설계하거나 정책을 임의로 완화·추가하지 않는다. 필요하면 `open-questions.md`에 기록한다.
* Secret 값, 비밀번호, Key, 실제 IP·Host 주소, 계정 이름을 문서·다이어그램에 기록하지 않는다.
* 자체 암호 알고리즘, 검증되지 않은 인증 방식을 설계하지 않는다.
* Client 측 검사(화면 숨김, Client 검증)만으로 인가·검증을 대신하지 않는다.
* 근거(정책, 위협) 없는 통제, 통제 없는 High 위험을 남기지 않는다.
* 시스템 Architecture 문서와 다른 구성 요소 이름을 사용하지 않는다.

---

## 21. 완료 조건 Checklist

* [ ] `docs/architecture/security/` 하위에 Deliverables 문서가 모두 작성되어 있다.
* [ ] 정책·자산·Matrix를 다시 쓰지 않고 `docs/security/` 문서를 참조하고 있다.
* [ ] 실제 데이터 흐름이 자산 분류·Trust Boundary와 함께 정의되어 있다.
* [ ] 위협이 STRIDE로 분석되어 있고, 모든 High 위험에 대응 통제 또는 수용 근거가 있다.
* [ ] Zone 배치, 경계 통제, Port·방화벽 규칙이 정의되어 있다.
* [ ] 인증 구현과 인가 검사 위치(FD / IA / ABR)가 정의되어 있다.
* [ ] 데이터 보호, 키, Secret의 구현 방식이 환경별로 정의되어 있다.
* [ ] 모든 외부 진입점에 통제가 정의되어 있다.
* [ ] 감시·공급망 통제가 정의되어 있다.
* [ ] 모든 통제에 ID, 구현 위치, 근거, 검증 방법이 있고, 모든 SEC 정책이 하나 이상의 통제에 연결되어 있다.
* [ ] `diagrams/`에 Top-down 순서의 Mermaid 파일이 모두 생성되어 있고, 시스템 Architecture 다이어그램과 이름이 일치한다.
* [ ] 2번의 Zone 이름·구성 요소 배치가 `docs/architecture/diagrams/07-security-boundary.mmd`와 일치한다. (Zone 구성이 바뀌었으면 7번도 수정되어 있다)
* [ ] 결정되지 않은 사항이 `open-questions.md`에 기록되어 있다.
