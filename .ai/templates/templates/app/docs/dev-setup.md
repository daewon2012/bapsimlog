# Development Environment Design 작업 지시서

## 1. 목적

이전 단계의 설계 문서를 분석하여 **개발에 필요한 모든 환경 요소**를 정의하고, 환경을 점검·구축하는 **계획**을 세운다.

이 단계는 **계획만** 수행한다. 현재 개발 PC의 점검, 설치, 설정은 TASK 생성(TASK-00000015)이 만드는 개발 환경 TASK에서 수행한다.

정의 대상은 다음과 같다.

* 운영체제, Hardware, Shell
* 언어 Runtime, Package 관리, Build, Lint, Formatter
* 테스트 도구, Reporter 실행 환경
* Local Server (Database, Cache, Message Broker, 외부 시스템 대체 등)
* Platform SDK, Emulator, 실제 장비
* Container, 배포 도구
* 설정 파일(`env.*`), Secret 관리
* Editor, 형상 관리 설정

이 단계의 결과는 TASK 생성(TASK-00000015)에서 **개발 환경 구축 TASK**를 만드는 입력이 된다.
누가 언제 개발 PC를 새로 준비하더라도 **같은 환경을 같은 순서로** 만들 수 있어야 한다.

---

## 2. 전체 흐름에서의 위치

```text
Architecture / 기능 설계 / Database / 배포 / 운영 / 테스트 설계
    ↓
Development Environment Design   ← 현재 단계 (정의 + 점검·구축 계획)
    ↓
TASK 생성                        ← 환경 구축 TASK 생성 (AGENTS.md: 개발환경 01, 외부 툴 설정 05)
    ↓
환경 구축 TASK 수행               ← 현재 상태 점검(9절 계획), 설치·설정, 검증 기준(12절) 통과
    ↓
EBR → ABR → IA → FD 개발
```

* 이 단계에서는 **정의와 계획**만 수행한다. 현재 PC 점검 명령 실행, Software 설치, 시스템 설정 변경은 하지 않는다. (11절)
* 점검과 설치·설정은 생성된 환경 구축 TASK에서 수행한다.

---

## 3. 작업 전 확인할 문서

```text
AGENTS.md                         # src/, src/tests/, env 파일 규칙, 문서 형식
{TEMPLATE}/TEST.md                           # 테스트 Suite, Reporter, env.sandbox, env.test
{TEMPLATE}/docs/dev.md                        # 코드 위치, 의존성 자동 검사
docs/architecture/
    technology-stack.md           # 언어, Framework, DB, Broker 등
    repository-architecture.md    # Repository / 폴더 구조
    deployment-architecture.md    # 실행 환경, 대상 OS·CPU Architecture
    adr.md                        # 기술 결정 근거
docs/features/
    fd/                           # 외부 요소, Platform별 요구
    platform-specific-features.md # Platform별 지원 범위
docs/database/                     # Database 종류, Migration
docs/security/                     # Secret 관리, TLS, 접근 제어 정책
docs/architecture/security/
    secret-controls.md            # 환경별(dev / sandbox / test / stage / pub) Secret 저장·주입 방식
    supply-chain-controls.md      # 의존성 취약점 점검 도구, 빌드·배포 통제
docs/deploy/                       # 배포 방식, 배포 도구, 배포 대상 Host
docs/operation/                    # 기동 방식, 모니터링, 로그
docs/test/                         # 테스트 도구, 테스트 환경
docs/requirements/non-functional-requirements.md
```

* 설계 문서에 없는 도구를 임의로 추가하지 않는다. 필요한 도구가 문서에 없으면 `open-questions.md`에 기록한다.
* 설계 문서끼리 버전이나 도구가 다르면 `adr.md`를 우선하고, 차이를 `open-questions.md`에 기록한다.

---

## 4. Deliverables (결과물)

`docs/dev-env/` 폴더 하위에 다음 문서를 작성한다.

```text
docs/dev-env/
├── README.md                 # 개요, 환경 준비 순서(Quick Start), 문서 안내
├── environment-matrix.md     # dev / sandbox / test / stage / pub 환경 비교
├── os-and-hardware.md        # 운영체제, Hardware, Shell, OS 설정
├── toolchain.md              # Runtime, Package 관리, Build, Lint, Formatter, 테스트 도구
├── local-services.md         # Local Server 구성, Port, Data, Seed
├── platform-sdks.md          # Platform SDK, Emulator, 실제 장비
├── deploy-tools.md           # Container, Image Build, 원격 접속 도구
├── configuration.md          # env 파일, 설정 Key, Secret 관리
├── editor-and-vcs.md         # Editor 설정, 형상 관리, Hook
├── check-plan.md             # 현재 개발 PC 점검 계획 (점검 항목, 확인 명령, 판정 기준)
├── verification.md           # 환경 준비 완료 검증 기준과 확인 명령
├── setup-tasks.md            # 환경 구축 TASK 후보 (TASK 생성 입력)
└── open-questions.md
```

---

## 5. 핵심 원칙

| 원칙 | 설명 |
|---|---|
| 근거 기반 | 모든 도구와 버전은 설계 문서(특히 Technology Stack, ADR)에 근거한다. |
| 정확한 버전 | "최신", "LTS" 대신 **정확한 버전**을 적는다. 범위를 허용할 때는 최소·최대 버전을 적는다. |
| 운영 환경과 일치 | Runtime, Database, Container 도구처럼 동작에 영향을 주는 요소는 배포 대상 환경과 같은 Major 버전을 사용한다. |
| 재현 가능 | 문서만 보고 새 PC에서 같은 환경을 만들 수 있어야 한다. 수작업 설정은 최소화하고 Script로 만들 대상을 표시한다. |
| 한 번에 기동 | Local Server는 명령 하나로 기동·중지·초기화할 수 있도록 설계한다. |
| Secret 분리 | Secret 값은 문서, `env.example`, 형상 관리에 남기지 않는다. |
| 비파괴 점검 | 점검 계획의 확인 명령은 버전 확인 등 **읽기 전용 명령**만 사용하도록 정의한다. |

---

## 6. 환경 비교 (Environment Matrix)

`environment-matrix.md`에 dev / sandbox / test / stage / pub 환경을 비교한다.

| 항목 | dev (개발 PC) | sandbox (Agent 회귀 테스트) | test (배포 테스트 서버) | stage (테스트 서버) | pub (운영 서버) | 일치 필요 | 근거 |
|---|---|---|---|---|---|---|---|
| 운영체제 | | | | | | test·stage·pub 일치 권장 | |
| CPU Architecture | | | | | | **필수** (Image Build 대상) | |
| 언어 Runtime | | | | | | Major 일치 | |
| Database | | | | | | Major 일치 | |
| Container Engine / Compose | | | | | | Major 일치 | |
| 설정 파일 | `env.sandbox` | `env.sandbox` | `env.test` | `env.stage` | `env.pub` | | AGENTS.md |

* 개발 PC와 배포 대상의 운영체제·CPU Architecture가 다르면, 빌드 결과물(Container Image 등)을 대상 Architecture로 만드는 방법을 정의한다.
* 일치하지 않는 항목이 있으면 그 영향과 대응을 기록한다. 특히 test·stage와 pub가 다르면 test·stage에서 확인한 결과가 pub와 다를 수 있으므로 차이와 확인 방법을 기록한다.

---

## 7. 정의 항목

### 7.1 운영체제와 Hardware (`os-and-hardware.md`)

* 지원하는 개발 PC 운영체제와 버전, CPU Architecture
* 최소 Hardware 사양 (CPU, Memory, Disk) — Local Server, Emulator 실행을 고려
* 기본 Shell과 Script 작성 기준 (예: 어떤 Shell 문법으로 Script를 작성하는가)
* 필요한 OS 기능 (가상화, 하위 시스템, 권한 등)
* **운영체제 간 차이 대응**

| 항목 | 정의할 내용 |
|---|---|
| 경로 구분자 | Script·설정에서 사용할 경로 표기 |
| 줄바꿈 | 형상 관리에 저장할 줄바꿈 형식(LF / CRLF)과 자동 변환 규칙 |
| 파일명 대소문자 | 대소문자를 구분하는 환경(Container, 배포 Host)을 기준으로 이름 규칙 적용 |
| 문자 Encoding | 모든 Source·문서 UTF-8 |
| 실행 권한 | Script 실행 권한 처리 방법 |

### 7.2 Toolchain (`toolchain.md`)

| 분류 | 정의할 내용 |
|---|---|
| 언어 Runtime | 언어, 정확한 버전, 버전 관리 도구 사용 여부 |
| Package 관리 | Package Manager, Lock 파일 사용, 사설 저장소 필요 여부 |
| Build | Build 도구, Build 명령, 결과물 위치 |
| Lint / Formatter | 도구, 설정 파일 위치, 실행 명령 |
| 정적 분석 | 의존성 방향 검사(`{TEMPLATE}/docs/dev.md` 4.3절), 보안 검사(Secret Scan 등) |
| 테스트 | Test Framework, Coverage 도구, 테스트 Container 도구, Reporter 실행 환경 (`{TEMPLATE}/TEST.md`, `docs/test/`) |
| 실행 명령 | `build`, `lint`, `format`, `test:*`, `start` 등 표준 명령 이름 |

* 표준 명령 이름은 Application(backend, web, mobile, desktop)에 관계없이 **같은 이름**을 사용하도록 정의한다.

### 7.3 Local Server (`local-services.md`)

개발과 테스트에 필요한 Server를 Local에서 실행하는 방법을 정의한다.

| 분류 | 예 |
|---|---|
| Database | Architecture에서 확정된 Database |
| Cache / Broker | Cache, Message Broker |
| Storage | Object Storage 대체 |
| 외부 시스템 대체 | 외부 API Mock / Sandbox, 인증 Provider 대체, Mail 수신 확인 도구 |
| Reverse Proxy | Local HTTPS, Routing이 필요한 경우 |
| 관측 | 운영 설계에서 요구하는 Log / Metric 확인 도구 (필요한 경우) |

각 Server마다 다음을 정의한다.

| 항목 | 내용 |
|---|---|
| 용도 | 개발 / 테스트 / 둘 다 |
| 버전 | 배포 대상과 같은 Major 버전 |
| 실행 방식 | Container(Compose 등) 우선. 직접 설치가 필요하면 이유 기록 |
| Port | 아래 Port 표에 등록 |
| Data | 저장 위치, 영속 여부, 초기화 방법 |
| 초기 데이터 | Migration, Seed Data 적용 방법 |
| 접속 정보 | `env.sandbox`의 Key 이름 (값은 기록하지 않음) |

**Port 할당 표**

| Server | Port | 용도 | 충돌 시 대체 Port |
|---|---|---|---|
| Application (backend) | | dev | |
| Database (dev) | | dev | |
| Database (sandbox) | | sandbox (dev와 분리) | |

* dev와 test의 Database는 **분리**한다. 테스트가 개발 데이터를 지우지 않아야 한다.
* 개발용 Compose 구성은 운영용 구성과 분리하되, 같은 Image·버전을 사용하도록 정의한다.
* 기동 / 중지 / 초기화(Data 삭제 후 재생성) 명령을 정의한다.

### 7.4 Platform SDK와 장비 (`platform-sdks.md`)

`docs/features/fd/`와 `platform-specific-features.md`의 Platform마다 정의한다.

| 항목 | 내용 |
|---|---|
| SDK / Toolchain | Platform SDK와 버전, 최소 지원 OS 버전 |
| Emulator / Simulator | 종류, 버전, 실행 조건 (예: 특정 OS에서만 실행 가능) |
| 실제 장비 | 필요한 장비(예: 특정 Wi-Fi Adapter, Mobile 기기), 수량, 용도(`hardware` Tag 테스트) |
| Browser | Web E2E 테스트 대상 Browser와 버전 |
| 제약 | 개발 PC 운영체제에서 Build할 수 없는 Platform과 대응 방법 |

### 7.5 배포 도구 (`deploy-tools.md`)

`docs/deploy/`의 배포 방식을 개발 PC에서 수행하기 위한 도구를 정의한다.

* Container Engine, Compose 도구와 버전 (배포 대상과 Major 일치)
* Image Build 방식, 대상 CPU Architecture
* 원격 접속 도구(SSH 등), 접속 설정 방식 — Key 파일 위치 규칙만 적고 Key 자체는 기록하지 않는다
* 배포 Script 실행 환경 (Shell, 필요한 명령)

### 7.6 설정과 Secret (`configuration.md`)

`AGENTS.md`의 규칙에 따라 설정 파일을 설계한다.

| 파일 | 용도 | 형상 관리 |
|---|---|---|
| `env.example` | 모든 env 파일(`env.*.local` 포함)의 Key와 설명, 예시 값(가짜) | 포함 |
| `env.sandbox` | Agent의 개발 PC 실행과 회귀 테스트 실행 | 포함 (Secret 없음) |
| `env.test` | 배포 테스트 서버(Test Host) 배포 설정 | 포함 (Secret 없음) |
| `env.stage` | 테스트 서버(Stage) 배포 설정 | 포함 (Secret 없음) |
| `env.pub` | 운영 서버(Production) 배포 설정 | 포함 (Secret 없음) |
| `env.test.local` | Test Host Secret. Secret Key(Host SSH 비밀번호, DB 비밀번호 등)만 둔다 | **제외** |
| `env.pub.local` | 운영 서버 Secret. Secret Key(Host SSH 비밀번호, DB 비밀번호 등)만 둔다 | **제외** |

* 설정 Key 목록을 정의한다: Key 이름, 설명, 필수 여부, 환경별 값의 출처(직접 입력 / Secret 저장소 / 자동 생성).
* Secret 저장·주입은 `docs/architecture/security/secret-controls.md`를 따른다.
* 형상 관리 제외 대상(`env.*.local`, Key 파일, Local Data, `src/.build/`, `src/dist/`)을 정의한다.

### 7.7 Editor와 형상 관리 (`editor-and-vcs.md`)

* 권장 Editor와 필수 확장 기능 (Language 지원, Lint 연동, Markdown / Mermaid 미리보기)
* 공통 Editor 설정 파일 (들여쓰기, Encoding, 줄바꿈)
* 형상 관리 도구, 줄바꿈·대용량 파일 처리 규칙, 제외 목록
* Commit 전 자동 검사(Hook): Format, Lint, Secret Scan 등 적용 여부

---

## 8. 도구 정의 형식

모든 도구는 다음 형식의 표로 정의한다.

| 도구 | 용도 | 버전 | 필수 | 대상 OS | 근거 | 설치 방식 | 확인 명령 |
|---|---|---|---|---|---|---|---|
| (예) 언어 Runtime | Backend 실행 | x.y.z | Y | 전체 | technology-stack.md, ADR-003 | 공식 설치 / 버전 관리 도구 | `{runtime} --version` |
| (예) Container Engine | Local Server, Image Build | x.y | Y | 전체 | deployment-architecture.md | 공식 설치 | `{engine} --version` |

* **근거**가 없는 도구는 정의하지 않는다.
* **확인 명령**은 읽기 전용이어야 한다. (버전 출력, 상태 조회)
* 선택 도구는 필수 = N으로 표시하고 사용하는 상황을 적는다.

---

## 9. 현재 상태 점검 계획 (`check-plan.md`)

이 단계에서는 점검을 **실행하지 않고**, 환경 구축 TASK가 수행할 점검을 계획한다.

| 점검 항목 | 필요 버전 / 조건 | 확인 명령 (읽기 전용) | 판정 기준 | 불일치 시 조치 TASK |
|---|---|---|---|---|
| (예) 언어 Runtime | x.y.z | `{runtime} --version` | Major·Minor 일치 | 기본 도구 설치 |
| (예) Container Engine | x.y | `{engine} --version` | Major 일치 | 배포 도구 |
| (예) 가상화 기능 | 사용 가능 | (OS별 확인 방법) | 사용 가능 | OS 설정 (수동, 사용자 승인) |

점검 TASK가 결과를 기록할 형식도 정의한다.

* 결과 파일: 점검 TASK 폴더(`TASKS/{점검 TASK 이름}/`)의 `current-state.md`
* 결과 형식: 점검 항목 \| 필요 버전 \| 현재 버전 \| 상태(`정상` / `없음` / `버전 불일치` / `확인 불가`) \| 조치
* 점검 일시와 개발 PC 정보(운영체제, CPU Architecture)를 함께 기록한다.
* 확인할 수 없는 항목(관리자 권한 필요, 장비 미연결 등)은 `확인 불가`와 이유를 적는다.
* 개인 정보, Secret, 내부 Host 주소 등 민감정보를 기록하지 않는다.

---

## 10. 환경 구축 TASK 후보 (`setup-tasks.md`)

정의 항목과 점검 계획을 바탕으로, TASK 생성 단계에서 사용할 **환경 구축 TASK 후보**를 작성한다.
첫 TASK는 **현재 상태 점검**이며, 그 결과에 따라 이후 TASK에서 설치가 필요 없는 항목은 확인만 하고 넘어간다.

| 순서 | 후보 TASK | Major | 내용 | 선행 | 완료 기준 |
|---|---|---|---|---|---|
| 0 | 현재 상태 점검 | 01 개발환경 | `check-plan.md`에 따라 읽기 전용 점검, `current-state.md` 작성 | - | 모든 점검 항목의 상태가 기록됨 |
| 1 | 기본 도구 설치 | 01 개발환경 | Runtime, Package Manager, Git 설정 | 0 | 확인 명령 결과가 필요 버전과 일치 |
| 2 | Repository 기본 구조 | 01 개발환경 | `src/`, `src/tests/` 구조, Editor 설정, 형상 관리 제외 목록 | 1 | 구조 생성, Lint 실행 가능 |
| 3 | 설정 파일 | 01 개발환경 | `env.example`, `env.sandbox`, `env.test.local`, `env.pub.local` 생성 규칙 | 2 | Application이 `env.sandbox`로 기동 |
| 4 | Local Server | 05 외부 툴 설정 | Compose 구성, sandbox DB, Seed | 1 | 명령 하나로 기동·초기화 |
| 5 | 테스트 도구 | 01 개발환경 | Test Framework, Coverage 도구, 테스트 Container 도구 설치·설정 (Suite·Reporter 코드는 테스트 TASK Major 82에서 작성) | 2 | 도구 확인 명령 결과가 필요 버전과 일치, 샘플 테스트 1개 실행 |
| 6 | Platform SDK | 05 외부 툴 설정 | SDK, Emulator | 1 | 샘플 Build 성공 |
| 7 | 배포 도구 | 05 외부 툴 설정 | Container Build, 원격 접속 설정 | 1 | 대상 Architecture Image Build 성공 |

* Major 번호는 `AGENTS.md`의 TASK ID 체계를 따른다.
* 설치 순서와 선행 관계가 드러나도록 작성한다.

---

## 11. 허용 작업과 금지 작업

### 11.1 이 단계 (계획)

| 허용 | 금지 |
|---|---|
| 설계 문서 읽기, `docs/dev-env/` 문서 작성 | 현재 PC 점검 명령 실행 |
| | Software 설치·삭제·업그레이드 |
| | 시스템 설정, 환경 변수, 레지스트리 변경 |

### 11.2 점검 TASK (`check-plan.md` 수행 시)

점검 계획은 생성된 점검 TASK가 다음 범위에서 수행하도록 정의한다.

| 허용 | 금지 |
|---|---|
| 버전 확인, 설치 여부 확인, 상태 조회 같은 읽기 전용 명령 | Software 설치·삭제·업그레이드 (설치는 이후 설치 TASK에서 수행) |
| 설정 파일 존재 여부 확인 | 시스템 설정, 환경 변수, 레지스트리 변경 |
| | 실행 중인 Process·Container 중지 |
| | Secret, Key 파일 내용 열람·기록 |

---

## 12. 환경 준비 완료 검증 기준 (`verification.md`)

환경 구축 TASK들이 모두 끝났을 때 **개발을 시작할 수 있는 상태**인지 판단하는 기준과 확인 명령을 정의한다.

| 검증 항목 | 기준 | 확인 방법 |
|---|---|---|
| 도구 버전 | 모든 필수 도구가 필요 버전과 일치 | 8절의 확인 명령 |
| Build | 빈 Project(또는 샘플)가 Build 된다 | `build` |
| Lint / Format | 오류 없이 실행된다 | `lint`, `format` |
| 의존성 검사 | 계층 의존성 검사가 실행된다 | `{TEMPLATE}/docs/dev.md` 4.3절 |
| Local Server | 명령 하나로 기동되고 Application이 접속한다 | 기동 명령, 접속 확인 |
| 테스트 도구 | Test Framework로 샘플 테스트 1개가 실행된다 (`test:smoke`와 Reporter는 테스트 기반 구축 TASK에서 확인) | 샘플 테스트 실행 명령 |
| 설정 | `env.example`의 모든 필수 Key가 해당 env 파일(`env.sandbox`, `env.test`, `env.stage`, `env.pub`, `env.*.local`)에 존재한다 | 설정 검증 Script |
| 배포 도구 | 배포 대상 Architecture의 패키지가 만들어진다 | `build-package.ps1` 명령 |

* 이 기준은 환경 구축 TASK의 완료 조건으로 사용한다.
* 검증 명령은 가능하면 하나의 Script(예: 환경 점검 Script)로 묶을 수 있도록 정의한다.

---

## 13. 작성 절차

1. 입력 문서를 읽고 필요한 도구, Server, Platform, 버전, 근거를 목록으로 정리한다.
2. `environment-matrix.md`로 dev / sandbox / test / stage / pub 환경을 비교하고 불일치를 확인한다.
3. 7절의 항목별 문서를 8절 형식으로 작성한다.
4. Local Server의 Port, Data, 초기화 방법을 정의한다.
5. 설정 Key 목록과 env 파일 구성을 정의한다.
6. 9절에 따라 `check-plan.md`(점검 항목, 확인 명령, 판정 기준, 결과 형식)를 작성한다.
7. 정의 항목과 점검 계획을 바탕으로 `setup-tasks.md`를 작성한다.
8. `verification.md`에 환경 준비 완료 기준을 정의한다.
9. `README.md`에 환경 준비 순서(Quick Start)를 정리하고, `open-questions.md`를 정리한다.

---

## 14. 금지 사항

* 이 단계에서 현재 PC 점검 명령을 실행하거나, Software를 설치하거나, 시스템 설정을 변경하지 않는다.
* 근거 없는 도구, "최신" 같은 모호한 버전을 정의하지 않는다.
* Secret, 비밀번호, Key 파일 내용, 내부 접속 주소를 문서에 기록하지 않는다.
* dev와 test가 같은 Database·Data를 공유하도록 설계하지 않는다.
* 배포 대상과 동작에 영향을 주는 도구(Runtime, Database, Container)의 Major 버전을 근거 없이 다르게 정의하지 않는다.
* 특정 개인 PC에만 있는 경로·설정에 의존하는 절차를 만들지 않는다.

---

## 15. 완료 조건 Checklist

* [ ] `docs/dev-env/` 하위에 Deliverables 문서가 모두 작성되어 있다.
* [ ] 모든 도구와 Server에 정확한 버전, 근거, 확인 명령이 정의되어 있다.
* [ ] dev / sandbox / test / stage / pub 환경 비교와 불일치 대응이 정리되어 있다.
* [ ] Local Server의 Port, Data, 초기화 방법이 정의되어 있고, dev / sandbox가 분리되어 있다.
* [ ] 운영체제 간 차이(경로, 줄바꿈, 대소문자, Encoding) 대응이 정의되어 있다.
* [ ] 설정 Key 목록과 env 파일별 형상 관리 여부가 정의되어 있다.
* [ ] 현재 개발 PC 점검 계획(점검 항목, 확인 명령, 판정 기준, 결과 형식)이 `check-plan.md`에 정의되어 있다.
* [ ] 환경 구축 TASK 후보가 "현재 상태 점검"부터 순서·선행 관계·완료 기준과 함께 정리되어 있다.
* [ ] 환경 준비 완료 검증 기준이 정의되어 있다.
* [ ] 결정되지 않은 사항이 `open-questions.md`에 기록되어 있다.
