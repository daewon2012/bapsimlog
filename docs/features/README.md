# 밥심로그 Functional Specification (기능 설계)

- 작성 : TASK-00000008 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/features.md` (계층별 개발 지침 `dev.md`, `dev-ebr.md`, `dev-abr.md`, `dev-ia.md`, `dev-fd.md`와 맞춤)
- 입력 : `docs/use-cases/`(19 UC), `docs/scenarios/`(88 SCN), `docs/requirements/`(68 FR, 93 NFR), `docs/domain/`, `docs/security/`, `docs/architecture/`, `PLAN/reference/decisions.md`, `GLOSSARY.md`
- 범위 : **S1 Camera-first Minimal App(Android·iOS) + Server System** (D-02). 결제 제외 (D-04). Web·Desktop Client 없음 (OUT-01) → `fd/web.md`, `fd/desktop.md`는 작성하지 않는다.
- 기준 우선순위 : 사용자 결정(D) > `PLAN/Require.md` > 작업 가정(WA). WA를 근거로 쓴 곳은 WA ID를 표시한다.
- 이 문서 묶음은 보안 아키텍처(TASK-00000009), Database 설계(TASK-00000010), 배포·운영·테스트 설계, 개발 TASK 생성(TASK-00000015)의 입력이다.

## 문서 구성

| 문서 | 내용 |
|---|---|
| [README.md](README.md) | Application / Module 구성, 기능 번호(Feature No.), 전체 기능 Map, 작성 규칙 |
| [ebr/](ebr/) | 1단계 EBR : [shared-kernel](ebr/shared-kernel.md), [identity](ebr/identity.md), [profile](ebr/profile.md), [meal](ebr/meal.md), [quota](ebr/quota.md), [intake](ebr/intake.md), [ops](ebr/ops.md) |
| [abr/](abr/) | 2단계 ABR : [identity](abr/identity.md), [profile](abr/profile.md), [meal](abr/meal.md), [quota](abr/quota.md), [intake](abr/intake.md), [ops](abr/ops.md) |
| [ia/](ia/) | 3단계 IA : [identity](ia/identity.md), [profile](ia/profile.md), [meal](ia/meal.md), [quota](ia/quota.md), [intake](ia/intake.md), [ops](ia/ops.md) |
| [api-catalog.md](api-catalog.md) | IA에서 정의한 API 전체 목록, 공통 Header, 오류 코드 확정표 (`openapi.json` 작성 기준) |
| [fd/](fd/) | 4단계 FD : [backend](fd/backend.md), [mobile](fd/mobile.md), [operator-cli](fd/operator-cli.md) |
| [platform-specific-features.md](platform-specific-features.md) | Android / iOS 차이와 미지원 시 처리 |
| [feature-traceability.md](feature-traceability.md) | FR ↔ UC ↔ SCN ↔ EBR ↔ ABR ↔ IA ↔ FD, UC → ABR, 보안 정책 연결 입력 |
| [dependencies.md](dependencies.md) | 계층 의존, Port 목록, 기능 선후 관계, 공통 기반 기능 사용, 미정 기술 |
| [assumptions.md](assumptions.md) | 기능 설계 가정 (AS-FEAT-*) |
| [open-questions.md](open-questions.md) | 미결 사항 (OQ-FEAT-*) |

---

## 1. Actor / Platform (0단계)

| Actor | 사용하는 Application | 비고 |
|---|---|---|
| User | mobile (S1 App), backend Web 안내 페이지(Email Link, Web 계정 삭제 요청) | 모든 기능은 로그인 후 (WA-05). Guest 없음 |
| Operator | 배포·운영 Script (Operator CLI), Host | 관리자 Web 없음 (WA-06) |
| AI Food Recognition Service | backend `meal` (Outbound) | Anthropic API 기본 (ADR-010, WA-59, 설정값) |
| SNS Identity Provider | backend `identity`, mobile `identity` | Google·Kakao·Apple(iOS만) (WA-02, WA-27) |
| Email 시스템 | backend `identity` | SMTP (ADR-012, WA-60) |
| App Distribution Platform | Operator CLI | Play Console 내부 테스트 / TestFlight (WA-10) |

| Platform | 대상 | 근거 |
|---|---|---|
| Android | S1 App, compile/target SDK 36 | WA-03, NFR-COMP-002 |
| iOS | S1 App, 15.0 이상 | WA-03, NFR-COMP-003 |
| Server (Linux Container, amd64) | backend `api`, `worker` | ADR-001, WA-58 |
| Browser (Web 안내 페이지만) | backend가 Server 렌더링하는 HTML | ADR-016, FR-AUTH-012, WA-57 |
| Operator CLI (개발 PC, Host) | 배포·운영 Script | UC-OPS-*, TASK-00000011 / 12 |

## 2. Application / Module 구성

| Application | 실행 단위 | Module (`{domain}`) | 책임 |
|---|---|---|---|
| backend (Server System) | `api`(HTTP), `worker`(배경 처리) | `shared_kernel`, `identity`, `profile`, `meal`, `quota`, `intake`, `platform`(공통 기반) | REST API, Web 안내 페이지, AI 중계, 저장, 집계 계산, 배경 정리 |
| mobile (S1 App) | Flutter App 1개 | `identity`, `profile`, `meal`, `intake`, `platform`(공통 기반) | 촬영·앨범·변환, 결과 확인·수정, 홈·월간 화면, 로그인 UI, Session 보관 |
| Operator CLI | PowerShell / Shell Script | `ops` | Release Package Build, 배포, 되돌리기, 확인, App 내부 배포 (BC-06) |

- Module 이름은 Architecture가 정한 이름을 그대로 쓴다 ([application-architecture.md](../architecture/application-architecture.md) 2.1절). 파일 이름 `{domain}`과 Feature ID의 DOMAIN도 이 이름을 대문자로 쓴다 (AS-FEAT-001).
- mobile에는 `quota` Module이 없다. 남은 횟수·한도 도달은 `meal` 화면에서 표시한다 (application-architecture.md 2.3절).

### 2.1 Use Case DOMAIN → Module 배정 (0단계 완료 조건)

| Use Case | UC DOMAIN | backend Module | mobile Module |
|---|---|---|---|
| UC-AUTH-001 ~ 005, 010 | AUTH | identity | identity |
| UC-USER-001 | USER | profile | profile |
| UC-USER-002 | USER | identity (+ profile·meal·quota 데이터 삭제 Handler) | identity |
| UC-MEAL-001 | MEAL | meal (+ quota 한도) | meal |
| UC-MEAL-002 ~ 004 | MEAL | meal | meal |
| UC-INTAKE-001, 002 | INTAKE | intake | intake |
| UC-OPS-001 ~ 005 | OPS | ops (Operator CLI, BC-06) | - |
| (공통) CR-03, FR-COM-001 ~ 003 | COM | platform (공통 기반 CF-03, CF-12) | platform |

```mermaid
flowchart TB
    subgraph MOBILE["mobile (S1 App, Flutter)"]
        MI[identity] 
        MP[profile]
        MM[meal]
        MN[intake]
        MPL[[platform : Dio · Session 보관 · 오류 표시 · ARB]]
    end
    subgraph BACKEND["backend (api · worker)"]
        BI[identity]
        BP[profile]
        BM[meal]
        BQ[quota]
        BN[intake]
        SK[[shared_kernel]]
        BPL[[platform : CF-01 ~ CF-12]]
    end
    subgraph OPSCLI["Operator CLI"]
        OPS[ops : build · deploy · rollback · verify]
    end
    MI -->|/api/v1/auth, login-sessions, accounts| BI
    MP -->|/api/v1/daily-calorie-goals| BP
    MM -->|/api/v1/meal-recording-drafts, meal-records, meal-photos, recognition-usages| BM
    MN -->|/api/v1/daily-intakes, monthly-eating-habits| BN
    BM -->|QuotaPort| BQ
    BN -->|Read Port| BM
    BN -->|Read Port| BP
    BI -.->|Domain Event| BP
    BI -.->|Domain Event| BM
    BI -.->|Domain Event| BQ
    OPS -->|Release Package| BACKEND
```

---

## 3. 기능 번호 (Feature No.) — TASK ID Major·Middle 입력

TASK ID 형식 `TASK-AA BB CC NN` (AGENTS.md)에서 **AA(Major)·BB(Middle)** 를 여기서 고정한다. CC(Minor)는 계층 `01 EBR / 02 ABR / 03 IA / 04 FD`, NN은 TASK-00000015가 backend·mobile·순서에 따라 부여한다. 각 계층 Feature ID(예 : `ABR-MEAL-003`)는 아래 기능 번호 하나에 속한다.

### 3.1 공통 기반 기능 (Major 10) — Domain보다 먼저 구현

[common-foundation.md](../architecture/common-foundation.md) 0절의 "공통 기능 TASK 후보"를 그대로 쓴다. 기능 설계는 이 기능을 새로 정의하지 않고 사용만 한다 ([dependencies.md](dependencies.md) 4절).

| 기능 번호 | 공통 기반 기능 | 포함 CF | 기능 설계에서 추가로 확정한 것 |
|---|---|---|---|
| 10-01 | Configuration | CF-01 | 기능별 설정 Key 목록 ([dependencies.md](dependencies.md) 4.2절) |
| 10-02 | Logging | CF-02 | - |
| 10-03 | Error Handling · Validation | CF-03, CF-05 | 오류 코드 확정표 ([api-catalog.md](api-catalog.md) 4절) |
| 10-04 | 인증 / 인가 기반 | CF-04 | `SessionAuthenticator` 구현은 Domain 기능 21-06이 제공 |
| 10-05 | Transaction · Clock / ID | CF-06, CF-07 | - |
| 10-06 | Observability (Health Check 포함) | CF-08 | `GET /health` |
| 10-07 | Audit | CF-09 | 기능별 Audit 이벤트 ([dependencies.md](dependencies.md) 4.3절) |
| 10-08 | 국제화 | CF-10 | 오류 코드 → 문구 매핑 대상 목록 |
| 10-09 | Background Job / Domain Event | CF-11 | 기능별 Job·주기 작업 목록 ([dependencies.md](dependencies.md) 4.4절) |
| 10-10 | Rate Limit · App 버전 확인 | CF-12 | `GET /api/v1/app-compatibility` |
| 10-11 (후보) | API 계약 생성 (`openapi.json` 내보내기·검사) | - | OQ-FEAT-007 |
| 10-12 (후보) | mobile App Shell (GoRouter·인증 Redirect·공통 Widget·Theme) | - | OQ-FEAT-007 |

### 3.2 Domain 기능 (Major 20 ~ 25)

구현 순서는 Major 번호 순 (선후 관계는 [dependencies.md](dependencies.md) 3절).

| 기능 번호 | Module | 기능 | Use Case | Priority | EBR | ABR (backend / mobile) | IA (backend / mobile) | FD |
|---|---|---|---|---|---|---|---|---|
| **20-01** | shared_kernel | Shared Kernel (Account ID, Nutrition, User Time Zone) | 공통 | Must | EBR-SHARED-001 ~ 003, 101 | - | - | - |
| **21-01** | identity | SNS Login · SNS 가입 | UC-AUTH-001 | Must | EBR-IDENTITY-001, 002, 004, 005, 011 | 001, 002 / 101 | 001, 008, 009, 015, 016, 018, 020 / 101, 105, 106 | FD-IDENTITY-001, 005, 101, 102 |
| **21-02** | identity | Email Sign Up · Email 인증 · 재발송 | UC-AUTH-002 | Must | EBR-IDENTITY-003, 004, 005, 007, 008, 101 | 003, 004, 005 / 102 | 002, 008, 010, 017, 018, 019 / 102, 105 | FD-IDENTITY-002, 004, 005, 101 |
| **21-03** | identity | Email Login | UC-AUTH-003 | Must | EBR-IDENTITY-003, 005, 006, 008 | 006 / 103 | 002, 008, 009, 017, 018 / 101, 105 | FD-IDENTITY-004, 005, 101 |
| **21-04** | identity | 비밀번호 재설정 | UC-AUTH-004 | Must | EBR-IDENTITY-003, 005, 006, 007, 008 | 007, 008 / 104 | 002, 008, 009, 010, 017, 018, 019 / 102, 105 | FD-IDENTITY-002, 004, 005, 101 |
| **21-05** | identity | Email Link 처리 · Web 안내 페이지 | UC-AUTH-002, 004 | Must | EBR-IDENTITY-007 | 009 / 105 | 002, 006, 010 / 103, 105 | FD-IDENTITY-003, 103 |
| **21-06** | identity | Login Session 인증 · 갱신 · 내 Account 조회 | UC-AUTH-010 | Must | EBR-IDENTITY-005, 006 | 010, 011, 013 / 106 | 003, 004, 008, 009, 018 / 104, 105 | FD-IDENTITY-005 |
| **21-07** | identity | Logout | UC-AUTH-005 | Must | EBR-IDENTITY-006 | 012 / 107 | 003, 009 / 104, 105 | FD-IDENTITY-005, 101 |
| **21-08** | identity | Account Deletion (재인증, 확정, 진행, SNS 연결 해제) | UC-USER-002 | Must | EBR-IDENTITY-005, 006, 009, 010 | 014, 015, 016, 017 / 108 | 004, 006, 007, 008, 009, 011, 012, 013, 014, 016, 017, 018 / 104, 105, 106 | FD-IDENTITY-001, 003, 005, 101 |
| **21-09** | identity | Identity 배경 정리 (미인증 Account, 만료 Session·Link·Ticket·재인증) | UC-AUTH-002, 010 | Must | EBR-IDENTITY-005, 006, 007, 009, 011 | 018, 019 | 007, 008, 009, 010, 012, 015 | FD-IDENTITY-005 |
| **21-10** | identity | 동의 문서 제공 | UC-AUTH-001, 002 | Must | EBR-IDENTITY-004 | 021 / (101, 102에서 사용) | 005, 006, 020 / 105 | FD-IDENTITY-003 |
| **21-11** | identity | App 밖(Web) Account Deletion 요청 — Email Account 로그인 삭제, SNS Account Web 본인 확인 후 삭제 요청 접수 (WA-62) | UC-USER-002 | Must | EBR-IDENTITY-005, 008, 010, 012 | 020, 022, 023, 024 | 006, 008, 011, 012, 014, 016, 017, 021, 022, 023 | FD-IDENTITY-001, 003, 005, 006 |
| **21-12** | identity | 약관·처리방침 재동의 · 동의 전 기능 제한 (WA-64) | UC-AUTH-010 | Must | EBR-IDENTITY-013 | 010, 013, 025 / 109 | 003, 004, 008, 020 / 105, 107 | FD-IDENTITY-005, 101 |
| **22-01** | profile | Daily Calorie Goal 조회 · 변경 · 기본값 복원 | UC-USER-001 | Must | EBR-PROFILE-001, 101 | 001, 002, 003 / 101 | 001, 003 / 101, 102 | FD-PROFILE-001, 101 |
| **22-02** | profile | Profile Account 수명주기 반응 (기본 Goal 생성, 데이터 삭제) | UC-AUTH-001, 002, UC-USER-002 | Must | EBR-PROFILE-001 | 004, 005 | 002, 003 | FD-PROFILE-001 |
| **23-01** | meal | 식사 기록 시작 · Meal Photo 등록 · 다시 촬영 | UC-MEAL-001 | Must | EBR-MEAL-001, 005, 006, 101 | 001, 002, 011 / 101, 102 | 001, 005, 007, 008, 009, 012 / 101, 104, 105, 106 | FD-MEAL-001, 002, 003, 101, 102, 103 |
| **23-02** | meal | Food Recognition · Manual Entry 추정 | UC-MEAL-001 | Must | EBR-MEAL-002, 003, 004, 006 | 003, 004 / 102, 103 | 001, 005, 010, 012 / 102, 104 | FD-MEAL-001, 004, 104 |
| **23-03** | meal | Recognition Result 수정 (저장 전 Food Item 수정·추가·제외) | UC-MEAL-001 | Must | EBR-MEAL-002, 003, 006, 101 | 005, 006, 007 / 102 | 001, 005, 010, 012 / 102, 104 | FD-MEAL-001, 004, 104 |
| **23-04** | meal | Meal Record 저장 (일반 · Direct Entry) | UC-MEAL-001 | Must | EBR-MEAL-005, 006, 007, 101 | 008, 009 / 102, 103 | 001, 005, 006, 007 / 102, 104 | FD-MEAL-001, 104 |
| **23-05** | meal | 식사 기록 취소 | UC-MEAL-001 | Must | EBR-MEAL-001, 006 | 010 / 102 | 001, 005, 007 / 102, 104 | FD-MEAL-001, 104 |
| **23-06** | meal | Meal Record 상세 조회 · Meal Photo 제공 | UC-MEAL-002 | Must | EBR-MEAL-007 | 012, 013 / 104 | 002, 003, 006, 007, 008 / 103, 104 | FD-MEAL-001, 002, 104 |
| **23-07** | meal | Meal Record 수정 (양만 변경 비례 계산 WA-61, AI 재추정은 저장 시 1회 + 확인 화면 WA-63) | UC-MEAL-003 | Must | EBR-MEAL-002, 003, 005, 007, 009, 101 | 014, 019 / 105 | 002, 006, 010, 012, 013 / 103, 104 | FD-MEAL-001, 004, 104 |
| **23-08** | meal | Meal Record 삭제 | UC-MEAL-004 | Must | EBR-MEAL-007, 008 | 015 / 106 | 002, 006, 011 / 103, 104 | FD-MEAL-001, 104 |
| **23-09** | meal | Meal 배경 정리 (임시 사진·만료 Draft·사진 삭제 재시도·고아 파일·Account 데이터 삭제) | UC-MEAL-001, 004, UC-USER-002 | Must | EBR-MEAL-001, 006, 008 | 016, 017, 018 | 004, 005, 006, 007, 008, 011 | FD-MEAL-001, 002 |
| **24-01** | quota | Recognition Limit 예약 · 확정 · 반환 (QuotaPort) | UC-MEAL-001, 003 | Must | EBR-QUOTA-001 | 001, 002 | 001, 004 | FD-QUOTA-001 |
| **24-02** | quota | 전체 하루 AI 호출 상한 | UC-MEAL-001 | Should | EBR-QUOTA-002 | 001, 002 (분기) | 001, 005 | FD-QUOTA-001 |
| **24-03** | quota | 남은 Recognition 횟수 조회 | UC-MEAL-001 | Must | EBR-QUOTA-001 | 003 / (meal 102에서 사용) | 002 / 104 | FD-QUOTA-001, FD-MEAL-104 |
| **24-04** | quota | Quota 배경 정리 (만료 예약 회수, Account 데이터 삭제) | UC-MEAL-001, UC-USER-002 | Must | EBR-QUOTA-001 | 004, 005 | 003, 004, 005 | FD-QUOTA-001 |
| **25-01** | intake | Daily Intake 조회 (홈) | UC-INTAKE-001 | Must | EBR-INTAKE-001, 101 | 001 / 101 | 001, 003, 004 / 101, 103, 104 | FD-INTAKE-001, 101, 103 |
| **25-02** | intake | Monthly Eating Habit 조회 | UC-INTAKE-002 | Must | EBR-INTAKE-002 | 002 / 102 | 002, 003, 004 / 102, 103 | FD-INTAKE-001, 102 |

- 표의 ABR·IA 번호는 같은 Module의 Feature ID 번호다 (예 : 23-02의 ABR `003` = `ABR-MEAL-003`). `/` 뒤는 mobile Feature(101번대).
- 한 기능 번호 안에서 backend와 mobile은 같은 Minor(계층)에 속하는 별도 TASK(NN이 다름)로 만들 수 있다. mobile Feature는 backend API(IA)가 준비된 뒤 구현한다.

### 3.3 배포·운영 기능 (Major 80 / 81)

Operator CLI 기능은 Application 계층 코드가 아니라 Script다. 계층(EBR ~ FD) 구분은 설계 단위로만 쓰고, TASK ID의 Minor는 "세부 분류"다 (AGENTS.md). 상세 설계는 TASK-00000011(배포), TASK-00000012(운영).

| 기능 번호 | 기능 | Use Case | Feature |
|---|---|---|---|
| 80-01 | Release Package Build | UC-OPS-001 | EBR-OPS-001, ABR-OPS-001, IA-OPS-001, FD-OPS-001 |
| 80-02 | Server System Deployment | UC-OPS-002 | EBR-OPS-002, ABR-OPS-002, IA-OPS-001, 002, FD-OPS-002 |
| 80-03 | Deployment Rollback | UC-OPS-003 | EBR-OPS-002, ABR-OPS-003, IA-OPS-001, 002, FD-OPS-002 |
| 80-04 | Service Health Verification | UC-OPS-004 | EBR-OPS-001, ABR-OPS-004, IA-OPS-002, FD-OPS-002 |
| 80-05 | Mobile App Internal Test Distribution | UC-OPS-005 | ABR-OPS-005, IA-OPS-001, FD-OPS-003 |

---

## 4. Feature ID 규칙

| 항목 | 규칙 |
|---|---|
| 형식 | `{LAYER}-{DOMAIN}-{NNN}` (지침서 14절). LAYER = EBR / ABR / IA / FD |
| DOMAIN | Module 이름 대문자 : `SHARED`(shared_kernel), `IDENTITY`, `PROFILE`, `MEAL`, `QUOTA`, `INTAKE`, `OPS` |
| 번호 구간 | **001 ~ 099 : backend**, **101 ~ 199 : mobile**. Operator CLI는 OPS 001 ~ |
| Platform-Specific | 상위 FD ID 뒤에 `-ANDROID` / `-IOS` (예 : `FD-MEAL-102-ANDROID`) |
| 불변 | 한 번 부여한 ID는 바꾸거나 재사용하지 않는다. 폐기 시 `Deprecated` 표시 |
| 코드·테스트 연결 | 테스트 이름과 개발 TASK 계획에 Feature ID를 넣는다 (dev.md 8절) |

## 5. 작성 형식

- 각 Feature는 지침서 15절 공통 항목(Layer, Application / Module, Description, Actor / Permission, Input, Output, Failure / Exception, Dependencies, Related Requirements / Use Cases / Scenarios, Priority, Acceptance Criteria)과 계층별 추가 항목을 **`항목 | 내용` 표**로 쓴다 (문서 길이를 줄이기 위함, 항목 이름은 지침서와 같음).
- 오류 코드는 [docs/domain/business-rules.md](../domain/business-rules.md) 8절 코드를 기준으로 하고, API에서 쓰는 최종 코드·HTTP 대응은 [api-catalog.md](api-catalog.md) 4절에 확정한다.
- 안쪽 계층(EBR·ABR)에는 HTTP·SQL·화면 요소를 쓰지 않는다. API 형식은 IA에만, 기술은 FD에만 적는다.

## 6. 요약 수치

| 계층 | backend | mobile | Operator CLI | 합계 |
|---|---|---|---|---|
| EBR | 30 | 5 | 2 | 37 |
| ABR | 56 | 18 | 5 | 79 |
| IA | 48 | 19 | 2 | 69 |
| FD | 13 | 11 (+ Platform-Specific 12) | 3 (+ Platform-Specific 2) | 27 (+14) |
| API | REST 40 (Domain 38 + 공통 2), Web 안내 페이지 11, App Link 연결 파일 2 | | | |

## 7. 다음 단계로 넘기는 것

| 대상 | 넘기는 것 |
|---|---|
| 보안 아키텍처 (TASK-00000009) | 진입점 목록(IA Controller·Web·Job), 외부 연동 FD(AI·SNS·SMTP·파일), 인증 전 허용 요청 목록([api-catalog.md](api-catalog.md) 2절), Audit 이벤트([dependencies.md](dependencies.md) 4.3절), 보안 정책 ↔ Feature 연결([feature-traceability.md](feature-traceability.md) 4절) |
| Database 설계 (TASK-00000010) | Repository Port Method(조회 조건), 입력 필드 형식([api-catalog.md](api-catalog.md), ia/), 오류 코드, 새 저장 대상(SNS 가입 Ticket, 재인증 결과, 시도 카운터) |
| 테스트 설계 (TASK-00000013) | 각 Feature의 Acceptance Criteria, Port 목록(Fake 대상) |
| 개발 TASK 생성 (TASK-00000015) | 3절 기능 번호, Feature ID, 선후 관계 |
