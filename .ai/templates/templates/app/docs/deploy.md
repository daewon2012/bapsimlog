# Deployment Design 작업 지시서

## 1. 목적

Architecture, 기능 설계, 보안 아키텍처를 바탕으로 **배포 절차와 환경을 설계**하고, 배포에 사용할 **Script**를 작성한다.

이 단계의 결과 문서는 **Runbook(실행 절차서)** 이어야 한다.
배포 경험이 없는 사람도 문서를 위에서부터 순서대로 따라 하기만 하면 배포를 완료하고, 문제가 생기면 이전 버전으로 되돌릴 수 있어야 한다.

이 프로젝트의 배포 기본 방식은 다음과 같다. (TASKS.md TASK-00000011)

```text
개발 PC에서 Container Image를 포함한 패키지를 Build (build-package.ps1)
    ↓
SSH로 배포 대상 Host에 패키지 전달
    ↓
배포 대상 Host에서 패키지의 Image를 적재하고 Compose로 Container 교체·기동
```

* 새 버전은 `env.test`로 실제 설치를 검증한 뒤 `env.pub`로 릴리즈하고, 그 후 필요할 때 `env.stage`로 장기 안정성을 테스트한다. (9.5절)
* Database Migration은 이 절차에 포함하지 않는다. 운영 설계(`{TEMPLATE}/docs/operation.md` 8.3절)에서 다룬다. (13절)
* 운영 중 기동·중지·감시·장애 대응은 운영 설계(`{TEMPLATE}/docs/operation.md`)에서 다룬다.

용어는 `GLOSSARY.md`를 따른다.

---

## 2. 전체 흐름에서의 위치

```text
System Architecture (Deployment Architecture)
    ↓
Functional Specification / Security Architecture
    ↓
Deployment Design            ← 현재 단계 (절차 설계 + Script 작성)
    ↓
Operation Design             ← 배포된 서비스의 운영
    ↓
TASK 생성                    ← 배포 TASK (AGENTS.md Major 80)
    ↓
배포 TASK 수행               ← 실제 배포로 Runbook 검증·보완
```

* 이 단계에서는 Application 코드가 아직 없을 수 있다. Script는 문법 검증과 **Dry-run**으로 확인하고, 실제 배포 검증은 생성된 배포 TASK(Major 80)에서 수행한다.
* 실제 배포에서 Runbook과 다른 점이 발견되면 배포 TASK에서 Runbook을 수정한다.

---

## 3. 작업 전 확인할 문서

```text
AGENTS.md                              # env.example / env.sandbox / env.test / env.stage / env.pub / env.*.local 규칙
PLAN/reference/                        # 기존 배포 환경, Host 정보, 제약 (개발 PC OS, Host OS, 도구 버전)
docs/architecture/
    deployment-architecture.md         # 환경, 실행 단위, 대상 OS·CPU, Topology, 장애 대응
    technology-stack.md                # Container Engine, Compose, Reverse Proxy 등과 버전
    repository-architecture.md         # Script 위치, Build 명령
    observability-architecture.md      # Log, Health Check
    adr.md
docs/architecture/security/
    zone-design.md                     # Port, 방화벽 규칙, 외부 노출
    secret-controls.md                 # pub 환경 Secret 저장·주입 방식
    supply-chain-controls.md           # Image 취약점 점검, Base Image, 배포 경로 통제
    data-protection-design.md          # TLS 구간, 인증서
docs/features/fd/                       # Application별 실행 요소, Platform
docs/features/platform-specific-features.md
```

* 설계 문서에 없는 배포 도구·Infrastructure를 임의로 추가하지 않는다. 필요하면 `docs/deploy/open-questions.md`에 기록한다.
* Client Application(desktop, mobile)처럼 Container가 아닌 배포 대상이 있으면 13.3절을 따른다.

---

## 4. Deliverables (결과물)

### 4.1 설계 문서 (`docs/deploy/`)

```text
docs/deploy/
├── README.md                  # 개요, 배포 흐름 다이어그램, 문서 읽는 순서, 빠른 배포 요약
├── variables.md               # Runbook에서 사용하는 변수 정의 (6절)
├── environment.md             # 배포 대상 환경: Host, 디렉터리, 계정, Port, 사전 요구 사항
├── artifacts.md               # 패키지·Image 이름, Tag 규칙, 보관·삭제 정책
├── configuration.md           # Compose 파일, 배포 환경별 env 파일, Secret 주입, 인증서 배치
├── first-time-setup.md        # 배포 대상 Host 최초 준비 Runbook
├── release-runbook.md         # 정기 배포 Runbook (패키지 확인 → 전달 → 교체 → 확인), 릴리즈 순서
├── rollback-runbook.md        # 이전 버전으로 되돌리기 Runbook
├── verification.md            # 배포 후 확인 항목과 판정 기준
├── stability-test.md          # env.stage 장기 안정성 테스트 방법과 판정 기준 (9.6절)
├── client-distribution.md     # (해당 시) Client Application 배포 절차
├── troubleshooting.md         # 증상별 원인과 조치
├── checklist.md               # 배포 전·중·후 Checklist
├── scripts.md                 # Script 목록, 사용법, 옵션, 종료 코드
└── open-questions.md
```

### 4.2 Script

* Script 위치는 `docs/architecture/repository-architecture.md`를 따른다. 정의가 없으면 `src/deploy/`를 사용한다.
* Script 목록과 요구 사항은 11절을 따른다.

---

## 5. 핵심 원칙

| 원칙 | 설명 |
|---|---|
| 따라 하면 끝나는 문서 | 모든 단계에 실행 위치, 명령, 예상 결과, 실패 시 조치를 적는다. 판단이 필요한 단계를 만들지 않는다. |
| 같은 결과 | 같은 버전을 몇 번 배포해도 같은 결과가 나와야 한다. (Idempotent) |
| 버전 고정 | `latest` Tag로 배포하지 않는다. 모든 배포는 명확한 버전 Tag를 사용한다. |
| 되돌릴 수 있음 | 모든 배포는 직전 버전으로 되돌릴 수 있어야 하며, 되돌리기 절차도 Runbook으로 작성한다. |
| 확인 후 완료 | Container 기동만으로 완료로 보지 않는다. 9절의 확인 항목을 통과해야 완료다. |
| 실제 설치 검증 | Agent가 수행해도 `env.test`의 서버에 실제 설치하여 확인한다. Mock, Dry-run으로 대신하지 않는다. (9.5절) |
| 같은 패키지 사용 | `env.test`에서 검증한 패키지를 다시 Build하지 않고 `env.pub`, `env.stage`에 설치한다. (9.5절, 11.5절) |
| Secret 분리 | Secret 값은 문서, Script, 명령 인자, Image, 형상 관리에 넣지 않는다. |
| 실제 주소 비노출 | Host 주소·계정은 문서에 쓰지 않고 SSH 설정의 별칭(alias)과 변수로 참조한다. |
| 최소 권한 | 배포 계정은 배포에 필요한 권한만 가진다. (`supply-chain-controls.md`) |

---

## 6. 변수 정의 (`variables.md`)

Runbook과 Script는 실제 값 대신 **변수**를 사용한다. 모든 변수를 다음 표로 정의한다.

| 변수 | 의미 | 예 | 값의 위치 | 민감 여부 |
|---|---|---|---|---|
| `ENV_FILE` | 배포 대상 환경을 정하는 env 파일 (6.1절) | `env.pub` | 배포 명령의 `--env` 옵션 | N |
| `DEPLOY_ENV` | 배포 환경 이름 | `pub` | 선택한 env 파일 (배포 대상 영역) | N |
| `DEPLOY_HOST` | 배포 대상 Host의 SSH 별칭 | `op` | 선택한 env 파일 (별칭만. 실제 주소·계정은 개발 PC의 SSH 설정) | N (별칭만) |
| `DEPLOY_DIR` | Host의 배포 디렉터리 | `/opt/myapp` | 선택한 env 파일 (배포 대상 영역) | N |
| `IMAGE_PLATFORM` | 대상 CPU Architecture | `linux/amd64` | 선택한 env 파일 (배포 대상 영역) | N |
| `APP_NAME` | Compose Project 이름 | `myapp` | `src/deploy/deploy.conf` (환경 공통) | N |
| `APP_VERSION` | 배포할 버전 Tag | `1.4.2` | 배포 명령 인자 | N |

* 실제 Host 주소, 사용자 이름, Key 파일은 개발 PC의 SSH 설정에만 둔다. 문서에는 SSH 설정 작성 방법만 적는다.
* 민감 변수(Secret)는 이 표에 값을 적지 않고, 위치(`secret-controls.md` 방식)만 적는다.
* Runbook의 명령은 변수를 그대로 사용하여 **복사해서 실행할 수 있는 형태**로 작성한다.

### 6.1 배포 대상 환경 선택 (`--env` 옵션)

모든 배포 Script는 `--env <env 파일>` 옵션을 **필수**로 받는다. **어떤 env 파일을 지정하느냐에 따라 배포 대상 Host와 경로가 달라진다.**

```text
release --env env.pub 1.4.2
          │
          └─ env.pub의 배포 대상 영역을 읽음
               DEPLOY_ENV=pub, DEPLOY_HOST=<운영 Host 별칭>, DEPLOY_DIR=<운영 경로>, IMAGE_PLATFORM=...
               → 이 Host·경로로 패키지 Platform, 전달 위치, 교체 위치, 기록 위치가 결정된다
```

| 지정한 env 파일 | 배포 대상 | `DEPLOY_HOST` | `DEPLOY_DIR` |
|---|---|---|---|
| `env.test` | 배포 테스트 서버 (Test Host) | Test Host의 SSH 별칭 | Test Host의 배포 디렉터리 |
| `env.stage` | 테스트 서버 (Stage) | 테스트 서버의 SSH 별칭 | 테스트 서버의 배포 디렉터리 |
| `env.pub` | 운영 서버 (Production) | 운영 서버의 SSH 별칭 | 운영 서버의 배포 디렉터리 |

**env 파일 구성**

각 배포 환경의 env 파일은 두 영역으로 나눈다.

| 영역 | 내용 | 사용 위치 |
|---|---|---|
| 배포 대상 영역 | `DEPLOY_ENV`, `DEPLOY_HOST`, `DEPLOY_DIR`, `IMAGE_PLATFORM` 등 배포 Script가 쓰는 값 | 개발 PC의 배포 Script만 사용 |
| Application 설정 영역 | `env.example`의 Key (DB 접속, Port, Log Level 등) | 배포 시 Host의 `{DEPLOY_DIR}/.env`로 전달되어 Compose가 사용 |

**규칙**

* 배포 환경은 `test`(배포 테스트 서버), `stage`(테스트 서버), `pub`(운영 서버)이며, 각각 `env.test`, `env.stage`, `env.pub`를 사용한다. 배포 환경 목록과 각 env 파일은 `environment.md`에 정의한다.
* 새 버전은 `env.test`로 먼저 설치하여 확인한 뒤 같은 버전을 `env.pub`로 릴리즈한다. `env.stage`는 그 후 장기 안정성 테스트가 필요할 때 사용한다. (9.5절)
* `env.test`의 `IMAGE_PLATFORM`은 `env.pub`와 같아야 한다. 다르면 Script는 중단한다.
* Agent는 `env.test`까지만 배포한다. `env.stage`, `env.pub`는 사용자가 배포한다.
* `env.sandbox`(Agent의 개발 PC 실행과 회귀 테스트 실행)는 **배포 대상이 아니다.** Script는 배포 대상 영역이 없는 파일을 `--env`로 받으면 중단한다.
* `--env`를 생략하거나, 파일이 없거나, 배포 대상 영역의 필수 변수가 비어 있으면 즉시 중단한다. **기본값으로 특정 환경을 선택하지 않는다.**
* 배포 대상 영역에는 SSH 별칭과 경로만 쓴다. 실제 주소·계정은 개발 PC의 SSH 설정에, Secret(Host SSH 비밀번호, DB 비밀번호 등)은 `env.test.local`, `env.pub.local`(Stage는 `env.stage.local`)에 두고 `secret-controls.md` 방식으로 주입한다.
* Script는 시작할 때 **선택된 env 파일, `DEPLOY_ENV`, `DEPLOY_HOST`, `DEPLOY_DIR`, 버전**을 출력한다.
* 운영 환경(`env.pub`)은 확인 지점에서 환경 이름을 직접 입력해야 진행한다. 자동 실행은 `--yes --confirm-env pub`처럼 환경 이름을 함께 지정해야 한다.
* `current-version`, `previous-version`, `logs/`는 `DEPLOY_DIR` 아래에 있으므로 환경별로 분리된다. Rollback도 같은 `--env`로 실행한다.
* 운영 Script(`src/script/operation/`, `{TEMPLATE}/docs/operation.md`)도 같은 `--env` 규칙을 사용한다.

---

## 7. 환경과 산출물 정의

### 7.1 배포 환경 (`environment.md`)

| 항목 | 정의할 내용 |
|---|---|
| 개발 PC | OS, Shell, 필요한 도구와 버전 (Container Engine, Compose, SSH Client) |
| 배포 환경 목록 | 배포 환경 이름, 사용하는 env 파일, 대상 Host 역할, SSH 별칭, `DEPLOY_DIR` (6.1절) |
| 배포 대상 Host (환경별) | OS·버전, CPU Architecture, Container Engine·Compose 버전, Disk 여유 공간 기준 |
| 디렉터리 구조 | `DEPLOY_DIR` 아래 구조 (아래 예) |
| 계정·권한 | 배포 계정, Container Engine 실행 권한, 디렉터리 권한 |
| Network | 외부 노출 Port, 내부 Port, 방화벽 규칙 (`zone-design.md` 참조) |
| 사전 요구 사항 | 최초 배포 전에 Host에 준비되어 있어야 하는 것 |

```text
{DEPLOY_DIR}/
├── compose.yaml          # Compose 정의
├── .env                  # 선택한 env 파일의 Application 설정 영역 (Secret은 주입 방식에 따름)
├── releases/             # 전달된 패키지와 sha256sums.txt 보관 (보관 개수는 artifacts.md)
├── current-version       # 현재 배포된 버전 기록
├── previous-version      # 직전 버전 기록 (Rollback용)
├── verified/             # (Test Host) 확인을 통과한 버전과 패키지 SHA-256 기록 (9.5절)
└── logs/                 # 배포 기록
```

### 7.2 산출물과 버전 (`artifacts.md`)

| 항목 | 규칙 |
|---|---|
| 패키지 이름 | `{APP_NAME}-{APP_VERSION}.{os}-{arch}.tar.gz` (예: `myapp-1.4.2.linux-amd64.tar.gz`, 11.5절) |
| 패키지 무결성 | 같은 폴더의 `sha256sums.txt`로 확인 |
| Image 이름 | `{APP_NAME}-{application}` (예: `myapp-backend`) |
| Tag | 정확한 버전 (예: `1.4.2`). 필요하면 형상 관리 Commit ID를 Label로 기록 |
| 금지 | `latest` Tag 배포, 같은 Tag에 다른 내용 덮어쓰기 |
| 보관 | Host와 `src/dist/`에 보관할 이전 버전 수 (예: 최근 3개) |
| 삭제 | 보관 개수를 넘는 Image와 파일의 정리 방법 |
| 기록 | 배포 일시, 버전, 배포자, 결과를 `logs/`에 기록 |

### 7.3 설정 (`configuration.md`)

* Compose 파일 구성: 서비스, Image Tag 변수화, Restart 정책, Health Check, Volume, Network, Log 설정
* 배포 환경별 env 파일(`env.test`, `env.stage`, `env.pub`)의 배포 대상 영역 Key와 Application 설정 영역 Key, 값의 출처 (`env.example` 기준, `AGENTS.md`)
* env 파일에서 Host의 `.env`를 만드는 방식 (배포 대상 영역은 전달하지 않음)
* Secret 주입 방식 (`secret-controls.md`): Host 어디에 두고, 누가 읽을 수 있으며, Container에 어떻게 전달되는가
* 인증서 배치 위치와 갱신 방식 (`data-protection-design.md`)
* 설정 변경 시 재배포 필요 여부

---

## 8. Runbook 작성 형식

모든 Runbook(`first-time-setup.md`, `release-runbook.md`, `rollback-runbook.md`)은 다음 형식을 따른다.

### 8.1 문서 머리말

```markdown
# {Runbook 이름}

- 목적:
- 소요 시간(예상):
- 실행자 권한:
- 사전 조건: (이전에 끝나 있어야 하는 것, Checklist 링크)
- 서비스 중단: 있음 / 없음 (있으면 예상 중단 시간)
- 되돌리기: (실패 시 사용할 Runbook)
```

### 8.2 단계 형식

각 단계는 다음 항목을 **모두** 가진다.

````markdown
### Step 3. 패키지를 배포 대상 Host로 전달한다

- 실행 위치: 개발 PC
- 목적: Build한 패키지를 Host에 복사한다.
- 명령:
  ```bash
  ./src/deploy/transfer.sh --env "$ENV_FILE" "$APP_VERSION"
  ```
- 예상 결과: `Transferred myapp-1.4.2.linux-amd64.tar.gz` 출력, 종료 코드 0
- 확인 방법:
  ```bash
  ssh "$DEPLOY_HOST" "cd $DEPLOY_DIR/releases && sha256sum -c --ignore-missing sha256sums.txt"
  ```
- 실패 시: `troubleshooting.md#전달-실패` 확인. 해결되지 않으면 이후 단계를 진행하지 않는다. (서비스 영향 없음)
````

### 8.3 작성 규칙

* 단계는 실행 순서대로 번호를 붙이고, **한 단계에 한 가지 행동**만 둔다.
* 명령은 그대로 복사해서 실행할 수 있어야 한다. 변수는 6절에 정의된 것만 사용한다.
* "적절히", "필요하면" 같은 판단 표현을 쓰지 않는다. 분기가 필요하면 조건과 각 경우의 다음 단계를 명시한다.
* 서비스에 영향을 주는 단계(Container 교체 등)는 **영향 있음**을 표시하고, 그 직전 단계에 확인 지점을 둔다.
* 개발 PC 운영체제가 Windows이면 Shell 종류(PowerShell / Bash)를 명시하고, 그 Shell에서 동작하는 명령으로 쓴다.

---

## 9. 배포 절차 설계

### 9.1 최초 준비 (`first-time-setup.md`)

배포 대상 Host에 처음 배포하기 전에 한 번 수행하는 절차를 작성한다.

1. 개발 PC SSH 설정: `DEPLOY_HOST` 별칭 작성 방법, 접속 확인 명령
2. Host 사전 점검: OS·CPU·Container Engine·Compose 버전, Disk 여유 공간 확인 명령과 기준
3. 배포 계정과 권한 확인
4. `DEPLOY_DIR` 디렉터리 구조 생성
5. 배포 환경의 env 파일(`--env`로 지정할 파일) 준비, Compose 파일과 `.env` 배치, Secret 주입 준비 (`secret-controls.md`)
   * 최초 준비 Runbook도 `--env`로 대상 환경을 지정하며, 배포 환경마다 한 번씩 수행한다.
6. 방화벽·Port 확인 (`zone-design.md`)
7. 인증서 배치 (해당 시)
8. 최초 배포 수행 → `release-runbook.md`로 이동

### 9.2 정기 배포 (`release-runbook.md`)

`release` 전에 `build-package.ps1`로 패키지를 만들어 둔다. (11.5절) `release`는 패키지를 Build하지 않는다.

다음 단계를 기본으로 하고, 프로젝트에 맞게 구체화한다.

| 단계 | 실행 위치 | 내용 | 서비스 영향 |
|---|---|---|---|
| 0 | 개발 PC | 배포 대상 환경의 env 파일 결정(`ENV_FILE`), 배포 전 Checklist 확인 (테스트 통과, 버전 결정, Migration 필요 여부) | 없음 |
| 1 | 개발 PC | 배포할 버전의 Source 확인 (형상 관리 상태, 버전 Tag) | 없음 |
| 2 | 개발 PC | `src/dist/{APP_VERSION}/`의 패키지를 `sha256sums.txt`로 확인. 패키지 Platform과 `IMAGE_PLATFORM` 일치 확인 | 없음 |
| 3 | 개발 PC | `env.pub`, `env.stage`: Test Host의 확인 통과 기록과 패키지 SHA-256 대조 (9.5절) | 없음 |
| 4 | 개발 PC → Host | 패키지와 `sha256sums.txt` 전달 (SSH) | 없음 |
| 5 | Host | 패키지 무결성 확인, 압축 해제, `images/`의 Image 적재, 이름·Tag 확인 | 없음 |
| 6 | Host | 현재 버전을 `previous-version`에 기록 | 없음 |
| 7 | Host | **확인 지점**: 진행 여부 결정 | 없음 |
| 8 | Host | Compose로 Container 교체 | **있음** |
| 9 | Host | Health Check 대기 | 있음 |
| 10 | 개발 PC / Host | 배포 후 확인 (`verification.md`) | - |
| 11 | Host | 성공: `current-version` 갱신, 배포 기록, Test Host이면 `verified/` 기록 / 실패: `rollback-runbook.md` 실행 | - |
| 12 | Host | 보관 개수를 넘는 이전 Image 정리 | 없음 |

* 패키지 전달 방식(`scp` 등)과 전달이 중단되었을 때의 재시도 방법을 정한다.
* Container 교체 방식(전체 재생성, 서비스별 교체)과 예상 중단 시간을 적는다.

### 9.3 되돌리기 (`rollback-runbook.md`)

* 되돌리기를 시작하는 조건 (예: 9절 확인 실패, Health Check 시간 초과)
* `previous-version`의 Image로 Container를 교체하는 단계
* 되돌린 후 확인 (`verification.md`)
* 되돌릴 수 없는 경우(예: 호환되지 않는 Database 변경)와 그때의 조치 → `open-questions.md` 또는 운영 장애 대응으로 연결

### 9.4 배포 후 확인 (`verification.md`)

| 확인 항목 | 확인 방법 (명령) | 판정 기준 | 실패 시 |
|---|---|---|---|
| Container 상태 | Compose 상태 조회 | 모든 서비스 `running`, Health `healthy` | Rollback |
| 대상 환경 | 배포 기록의 `DEPLOY_ENV`, `DEPLOY_HOST` 확인 | 의도한 env 파일의 환경과 일치 | 즉시 중단, 잘못 배포된 Host를 Rollback |
| 버전 | 버전 확인 Endpoint 또는 Label 조회 | 배포한 `APP_VERSION`과 일치 | Rollback |
| Health Check | Health Endpoint 호출 | 정상 응답 | Rollback |
| 핵심 기능 | 대표 Scenario 1~3개 확인 (조회 위주, 데이터 변경 없음) | 정상 동작 | Rollback |
| Log | 최근 Log의 오류 확인 | 기동 오류 없음 | 원인 확인 후 판단 기준에 따라 Rollback |
| 외부 노출 | 허용된 Port만 열려 있는지 확인 (`zone-design.md`) | 목록과 일치 | 즉시 조치 |

### 9.5 릴리즈 순서 (`release-runbook.md`)

새 버전은 다음 순서로 릴리즈한다. 앞 단계를 통과해야 다음 단계로 진행한다.

```mermaid
flowchart TB
    A["1. 회귀 테스트 (env.sandbox)"] --> B["2. 실제 설치 검증 (env.test)"]
    B -->|통과| C["3. 릴리즈 (env.pub)"]
    B -->|실패| F["수정 후 새 버전으로 1단계부터"]
    C -->|필요할 때| D["4. 장기 안정성 테스트 (env.stage)"]
    D -->|실패| F
```

| 단계 | env 파일 | 수행 주체 | 필수 | 내용 |
|---|---|---|---|---|
| 1. 회귀 테스트 | `env.sandbox` | Agent | 필수 | `test:integration` 이상 통과 (`{TEMPLATE}/TEST.md`) |
| 2. 실제 설치 검증 | `env.test` | Agent 또는 사용자 | 필수 | `build-package.ps1`로 만든 패키지를 Test Host에 실제 설치하고 `verification.md` 전 항목 통과 |
| 3. 릴리즈 | `env.pub` | 사용자 | 필수 | 2단계에서 검증한 패키지를 **다시 Build하지 않고** 운영 서버에 설치 |
| 4. 장기 안정성 테스트 | `env.stage` | 사용자 | 선택 | 릴리즈 후 사용자가 필요하다고 판단할 때 수행 (9.6절) |

**실제 설치 검증 규칙**

* Agent가 수행하는 작업도 `env.test`의 `DEPLOY_HOST`에 `release`로 **실제 설치**한다. `env.sandbox`, Mock, `--dry-run`으로 대신하지 않는다.
* Agent는 `release`가 출력한 `DEPLOY_ENV`가 `test`인지 확인한다. `env.stage`, `env.pub`로는 실행하지 않는다.
* Test Host 접속 실패, `env.test` 누락 등으로 실제 설치를 할 수 없으면 완료로 처리하지 않는다. `TASKS/{TASK 이름}/open-request.md`에 이유를 기록하고 TASK를 DONE으로 변경하지 않는다.
* 실패하면 Test Host에서 원인을 확인하고 수정한 뒤 **새 버전**으로 1단계부터 다시 수행한다. 같은 Tag를 다시 쓰지 않는다.
* Test Host는 검증 전용이다. Test Data와 Seed는 이 Host에만 사용하고, 이전 실행의 Data가 결과에 영향을 주지 않도록 초기화 방법을 `environment.md`에 정의한다. 운영 Data를 복사하지 않는다.
* Test Host에서는 `verification.md`의 핵심 기능 확인에 **Data를 변경하는 Scenario**도 포함할 수 있다. 운영 서버의 확인은 9.4절대로 조회 위주로 수행한다.
* 확인을 통과하면 `{DEPLOY_DIR}/verified/{APP_VERSION}`에 버전, 패키지 SHA-256, 확인 일시를 기록한다.

**같은 패키지 사용 규칙**

* 패키지는 Release마다 한 번만 Build한다. (11.5절) `env.pub`, `env.stage`에는 같은 패키지를 설치하고, env 파일의 설정만 달라진다.
* `release --env env.pub`, `release --env env.stage`는 Test Host의 확인 통과 기록에서 버전과 패키지 SHA-256이 일치하는지 확인한다. 기록이 없거나 다르면 중단한다.

**참고한 방식**

| 프로젝트 | 방식 | 이 프로젝트 적용 |
|---|---|---|
| Apache Airflow | 투표한 RC 산출물을 다시 Build하지 않고 정식 버전으로 승격 | 같은 패키지 사용 규칙 |
| Apache Airflow | 정식 릴리즈 전에 RC를 실제 Staging·Test 설치본에서 확인 | 실제 설치 검증 |
| Prometheus | Pre-release로 Prombench를 3일 실행하며 직전 Minor의 안정 버전과 비교 | 9.6절 장기 안정성 테스트 |
| Prometheus (Prombench) | 시험별 자원은 시험마다 만들고 제거 | Test Data 초기화 |
| Prometheus (promu) | Platform별 Build 후 `tar.gz`와 `sha256sums.txt` 생성 | 11.5절 패키지 Build |

Prometheus는 정식 릴리즈 **전에** 장기 Benchmark를 수행하지만, 이 프로젝트는 정식 릴리즈 **후에** `env.stage`에서 수행한다.

### 9.6 장기 안정성 테스트 (`stability-test.md`)

`env.pub`에 릴리즈한 버전을 `env.stage`에 설치하고 오랜 시간 실행하여, 짧은 배포 후 확인으로는 드러나지 않는 문제를 찾는다. 사용자가 필요할 때 수행하며, 수행 여부는 릴리즈 완료 조건이 아니다.

| 항목 | 정의할 내용 |
|---|---|
| 수행 조건 | 수행을 권장하는 변경 (예: Runtime·Library 업그레이드, 저장 구조 변경) |
| 기간 | 기본 3일. 버전의 위험도에 따라 사용자가 조정 |
| 부하 | 운영과 비슷한 요청량을 만드는 방법 |
| 측정 항목 | Memory·Disk 증가 추세, Container 재시작 횟수, 오류율, 응답 시간 |
| Baseline | `env.stage`에서 측정한 직전 버전의 결과 |
| 판정 기준 | Baseline 대비 허용 범위 |
| 실패 시 조치 | 수정 버전을 9.5절 1단계부터 릴리즈한다. 운영 영향이 있으면 `rollback-runbook.md`로 `env.pub`를 되돌린다 |
| 결과 기록 | 버전, 기간, 측정 결과, 판정을 기록하고 다음 Baseline으로 사용 |

* 측정은 설계 문서에 정의된 관측 수단(`observability-architecture.md`)을 사용한다.

---

## 10. 다이어그램

`README.md`에 다음 Mermaid 다이어그램을 포함한다. (`AGENTS.md` 문서 작성 형식)

* 배포 흐름 (`sequenceDiagram`): 개발 PC → (SSH) → Host → Compose → Health Check → 확인
* 배포 구성 (`flowchart TB`): 개발 PC, Host, Container, Volume, 외부 노출 Port
* 되돌리기 흐름 (`flowchart TB`): 실패 판정 → 이전 버전 교체 → 확인
* 릴리즈 순서 (`flowchart TB`): 9.5절의 `env.sandbox` → `env.test` → `env.pub` → `env.stage`

```mermaid
sequenceDiagram
    actor D as 배포자
    participant PC as 개발 PC
    participant H as 배포 대상 Host
    participant C as Compose

    D->>PC: build-package.ps1 -Release APP_VERSION -Env env.test,env.pub
    PC->>PC: Platform별 1회 Build, 취약점 점검, 패키지와 sha256sums.txt 생성
    D->>PC: release.sh --env ENV_FILE APP_VERSION
    PC->>PC: ENV_FILE에서 DEPLOY_HOST, DEPLOY_DIR 결정, 대상 출력
    PC->>PC: 패키지 무결성과 Platform 확인
    opt ENV_FILE이 env.pub 또는 env.stage
        PC->>PC: Test Host의 확인 통과 기록과 패키지 SHA-256 대조
    end
    PC->>H: 패키지 전달 (SSH)
    H->>H: 패키지 무결성 확인, Image 적재, previous-version 기록
    D->>H: 확인 지점 승인
    H->>C: Container 교체
    C-->>H: Health Check
    alt 확인 통과
        H->>H: current-version 갱신, 기록
    else 확인 실패
        H->>C: previous-version으로 교체 (Rollback)
    end
```

---

## 11. Script 작성

### 11.1 Script 목록

| Script | 실행 위치 | 역할 |
|---|---|---|
| `deploy.conf` | - | 환경과 무관한 공통 값 (`APP_NAME`, 보관 개수 등). 환경별 대상은 `--env`로 지정한 env 파일에서 읽는다 |
| `preflight` | 개발 PC | 도구 버전, SSH 접속, Host Disk 여유 공간 확인 |
| `build-package.ps1` | 개발 PC | Release의 패키지와 `sha256sums.txt` 생성 (11.5절) |
| `transfer` | 개발 PC | 패키지를 Host로 전달하고 무결성 확인 |
| `release` | 개발 PC | preflight → 패키지 확인 → transfer → 확인 지점 → 교체 → 확인을 순서대로 실행 |
| `rollback` | 개발 PC | previous-version으로 되돌리기 |
| `status` | 개발 PC | Host의 현재 버전, Container 상태 조회 |
| `cleanup` | 개발 PC | 보관 개수를 넘는 패키지·Image·파일 정리 |

* 확장자와 Shell 종류는 개발 PC 환경에 맞춘다. (예: Windows 개발 PC이면 PowerShell 또는 Git Bash 중 하나로 통일하고 `environment.md`에 기록)

### 11.2 Script 요구 사항

| 요구 사항 | 설명 |
|---|---|
| 즉시 중단 | 한 명령이 실패하면 즉시 중단하고 0이 아닌 종료 코드를 반환한다. |
| 환경 선택 | `--env <env 파일>`을 필수로 받고, 6.1절 규칙에 따라 배포 대상을 결정·출력한다. 운영 환경은 환경 이름 확인을 요구한다. |
| 사전 확인 | 실행 전에 필요한 도구, 변수, 접속을 확인하고 부족하면 이유를 출력하고 중단한다. |
| 승격 확인 | `env.pub`, `env.stage` 배포는 Test Host의 확인 통과 기록과 패키지 SHA-256이 일치해야 진행한다. (9.5절) |
| Dry-run | `--dry-run` 옵션으로 실제 변경 없이 실행할 명령을 출력한다. |
| 확인 지점 | 서비스에 영향을 주는 단계 전에 확인을 요청한다. 자동 실행용 `--yes` 옵션을 둔다. |
| 같은 결과 | 같은 버전으로 여러 번 실행해도 결과가 같다. |
| 기록 | 실행 일시, 버전, 단계별 결과를 출력하고 Host의 `logs/`에 기록한다. |
| Secret 보호 | Secret을 인자, 출력, Log에 남기지 않는다. |
| 도움말 | `--help`로 사용법, 옵션, 예시, 종료 코드를 출력한다. |

### 11.3 `scripts.md`

Script마다 다음을 작성한다.

```markdown
## release

- 사용법: `release --env <env 파일> <APP_VERSION> [--dry-run] [--yes] [--confirm-env <환경 이름>]`
- 하는 일: (단계 목록)
- 사전 조건:
- 종료 코드: 0 성공 / 1 사전 확인 실패 / 2 패키지 확인 실패 / 3 전달 실패 / 4 확인 실패(Rollback 수행됨) / 5 환경 선택 오류(`--env` 누락·파일 없음·배포 대상 영역 없음) / 6 승격 확인 실패(Test Host 확인 기록 없음·패키지 SHA-256 불일치)
- 예시:
```

### 11.4 이 단계의 Script 검증

* 문법 검사(해당 Shell의 Lint 도구)를 통과한다.
* `--help`, `--dry-run`이 동작한다.
* 실제 배포 검증은 생성된 배포 TASK(Major 80)에서 수행한다.

### 11.5 패키지 Build (`build-package.ps1`)

Prometheus의 패키지 Build 방식(`promu crossbuild`, `promu tarball`, `promu checksum`)을 차용한다. Release마다 패키지를 **한 번** 만들고, 모든 배포 환경은 이 패키지를 설치한다.

```powershell
.\src\deploy\build-package.ps1 -Release $release -Env env.test,env.pub
```

| 인자 | 필수 | 설명 |
|---|---|---|
| `-Release` | Y | 배포 버전 (`APP_VERSION`). 예: `1.4.2` |
| `-Env` | Y | 이 패키지를 설치할 env 파일 목록. `src/`에서 찾는다. 각 파일의 `IMAGE_PLATFORM`으로 Build 대상을 정한다 |
| `-DryRun` | N | 실제 변경 없이 실행할 명령을 출력한다 |

**처리 순서**

1. `-Release` 형식, 도구, 형상 관리 상태를 확인한다. Commit되지 않은 변경이 있거나 같은 Release의 패키지가 이미 있으면 중단한다.
2. `-Env`의 각 파일에서 **배포 대상 영역만** 읽어 `IMAGE_PLATFORM`을 모은다. 같은 Platform은 한 번만 Build한다. `env.test`와 `env.pub`의 Platform이 다르면 중단한다. (6.1절)
3. Application 실행 파일을 `src/.build/{os}-{arch}/`에 Build한다.
4. Dockerfile은 Compile하지 않고 `src/.build/{os}-{arch}/`의 결과물을 복사하여 Image를 만든다. Compile이 없는 Stack은 이 단계에서 Source를 복사한다.
5. Image 취약점을 점검한다. (`supply-chain-controls.md`)
6. Image를 `images/{application}.tar`로 저장하고, 패키지 파일과 함께 `tar.gz`로 묶는다.
7. 패키지별 SHA-256을 `sha256sums.txt`에 기록한다.

**결과물**

```text
src/dist/{APP_VERSION}/
├── sha256sums.txt
└── {APP_NAME}-{APP_VERSION}.{os}-{arch}.tar.gz
    └── {APP_NAME}-{APP_VERSION}.{os}-{arch}/
        ├── images/{application}.tar   # Container Image
        ├── compose.yaml               # Compose 정의
        ├── VERSION                    # Release, Revision, Branch, BuildUser, BuildDate
        ├── LICENSE
        └── NOTICE
```

* 패키지에 넣을 파일 목록은 `deploy.conf`에 정의한다.
* 패키지에는 env 파일과 Secret을 넣지 않는다. `.env`는 `release`가 지정한 env 파일에서 만들어 Host에 전달한다. (7.3절)
* 패키지 Build는 `env.test` 설치 전에 수행한다. `env.stage`처럼 `-Env`에 없던 환경도 Platform이 같으면 같은 패키지를 사용한다. 맞는 패키지가 없으면 `release`는 중단한다.
* 종료 코드: 0 성공 / 1 사전 확인 실패 / 2 Build 실패 / 5 환경 선택 오류

**Prometheus 방식과의 대응**

| Prometheus | 이 프로젝트 |
|---|---|
| `.promu.yml`의 `crossbuild.platforms` | `-Env`로 지정한 env 파일의 `IMAGE_PLATFORM` |
| `.promu.yml`의 `tarball.files` | `deploy.conf`의 패키지 파일 목록 |
| `-ldflags`의 Version, Revision, Branch, BuildUser, BuildDate | 패키지의 `VERSION` 파일 |
| `.build/{OS}-{ARCH}/`의 결과물을 복사하는 Dockerfile | 4단계의 Dockerfile |
| `prometheus-{version}.{os}-{arch}.tar.gz` | `{APP_NAME}-{APP_VERSION}.{os}-{arch}.tar.gz` |
| `sha256sums.txt` | `sha256sums.txt` |

Prometheus는 Container Image를 패키지 밖에 따로 배포하지만, 이 프로젝트는 SSH로 Host에 전달하므로 Image를 패키지 안에 넣는다.

---

## 12. Troubleshooting과 Checklist

### 12.1 `troubleshooting.md`

| 증상 | 가능한 원인 | 확인 명령 | 조치 |
|---|---|---|---|
| SSH 접속 실패 | 별칭 설정, Key 권한, Network | `ssh -v "$DEPLOY_HOST" exit` | SSH 설정 확인 |
| Image Architecture 불일치 | `IMAGE_PLATFORM` 누락 | Image 정보 조회 | 지정 후 새 버전으로 패키지 Build |
| Disk 부족 | 이전 Image 누적 | Disk 사용량 조회 | `cleanup` 실행 |
| Health Check 실패 | 설정 누락, 의존 서비스 미기동 | Container Log 조회 | 원인 조치 또는 Rollback |

배포 TASK에서 발생한 새로운 문제는 이 표에 추가한다.

### 12.2 `checklist.md`

* **배포 전**: 배포 대상 env 파일과 출력된 `DEPLOY_ENV`·`DEPLOY_HOST` 확인, 테스트 통과(`test:integration` 이상), `env.pub`·`env.stage`이면 `env.test` 실제 설치 검증 통과, 버전 결정, 변경 사항 정리, Migration 필요 여부 확인, Disk 여유 공간, 배포 시간 공지(서비스 중단 시)
* **배포 중**: 각 Step 결과 확인, 확인 지점 승인
* **배포 후**: `verification.md` 전 항목 통과, 배포 기록, 운영 담당 공유

---

## 13. 범위 밖 항목과 특수 배포

### 13.1 Database Migration

* Database Migration은 배포 절차에 포함하지 않는다. 운영 Database 적용 절차는 운영 설계의 `docs/operation/runbook-schema-migration.md`가 담당한다.
* 배포 전 Checklist에 "이번 버전에 Migration이 필요한가"를 확인 항목으로 두고, 필요하면 **`runbook-schema-migration.md`를 먼저 수행한 뒤에** 배포를 진행하도록 한다. 운영 적용 전에 Test Host에도 같은 Runbook을 먼저 수행하여 검증한다.
* Migration이 필요한 버전의 Rollback 가능 여부를 `rollback-runbook.md`에 표시한다.

### 13.2 배포 대상 Host 운영체제 관리

* OS 갱신, Container Engine 갱신은 운영 설계의 정기 점검(`{TEMPLATE}/docs/operation.md`)에서 다룬다.

### 13.3 Client Application 배포 (`client-distribution.md`)

desktop, mobile 등 Container가 아닌 Application이 있으면 다음을 정의한다.

* 배포 산출물 형태 (설치 파일, Package)와 Build 절차
* 서명, 무결성 확인 방식 (`client-device-controls.md`)
* 배포 경로 (내부 공유, Store 등)와 사용자 설치·갱신 절차
* Server와의 버전 호환 정책 (Client가 지원해야 하는 Server API 버전)

---

## 14. 작성 절차

1. 입력 문서에서 배포 대상(Application, Container, Client), 환경, 제약, 보안 통제를 정리한다.
2. `variables.md`에 변수를 정의한다.
3. `environment.md`, `artifacts.md`, `configuration.md`를 작성한다.
4. 8절 형식으로 `first-time-setup.md`, `release-runbook.md`, `rollback-runbook.md`를 작성한다.
5. `verification.md`, `troubleshooting.md`, `checklist.md`를 작성한다.
6. 11절에 따라 Script를 작성하고 `scripts.md`를 작성한다.
7. Script의 문법 검사, `--help`, `--dry-run`을 확인한다.
8. `README.md`에 다이어그램과 빠른 배포 요약을 작성한다.
9. 처음 읽는 사람의 관점에서 Runbook을 처음부터 끝까지 읽고, 판단이 필요한 단계·정의되지 않은 변수·빠진 실패 조치가 없는지 검토한다.
10. `open-questions.md`를 정리한다.

---

## 15. 금지 사항

* Secret 값, 실제 Host 주소, 사용자 이름, Key 파일 내용을 문서·Script·형상 관리에 넣지 않는다.
* `latest` Tag로 배포하거나 같은 Tag에 다른 Image를 덮어쓰지 않는다.
* 같은 Release의 패키지를 다시 만들어 덮어쓰지 않는다.
* 패키지에 env 파일과 Secret을 넣지 않는다.
* 되돌리기 절차 없이 배포 절차를 완성으로 보지 않는다.
* 실패 시 조치가 없는 단계를 만들지 않는다.
* 설계 문서에 없는 배포 도구·Infrastructure를 임의로 도입하지 않는다.
* 이 단계에서 실제 배포 대상 Host에 변경을 가하지 않는다. (실제 배포는 배포 TASK에서 수행)

---

## 16. 완료 조건 Checklist

* [ ] `docs/deploy/` 하위에 Deliverables 문서가 모두 작성되어 있다. (해당 없는 문서는 "해당 없음"과 이유)
* [ ] 모든 Runbook 단계에 실행 위치, 명령, 예상 결과, 확인 방법, 실패 시 조치가 있다.
* [ ] Runbook의 모든 변수가 `variables.md`에 정의되어 있고, 실제 주소·Secret이 문서에 없다.
* [ ] 최초 준비, 정기 배포, 되돌리기 Runbook이 모두 있다.
* [ ] 배포 후 확인 항목과 판정 기준이 정의되어 있다.
* [ ] 릴리즈 순서(`env.test` → `env.pub` → 필요 시 `env.stage`)와 같은 패키지 사용 규칙이 Runbook과 Script에 반영되어 있다.
* [ ] `build-package.ps1 -Release $release -Env env.test,env.pub`가 `tar.gz`와 `sha256sums.txt`를 만든다.
* [ ] 장기 안정성 테스트의 기간, 측정 항목, Baseline, 판정 기준이 `stability-test.md`에 정의되어 있다.
* [ ] Script가 작성되어 있고 문법 검사, `--help`, `--dry-run`이 동작한다.
* [ ] Image Tag 규칙과 보관·정리 정책이 정의되어 있다.
* [ ] 배포 환경별 env 파일과 `--env` 선택 규칙(필수 지정, 기본값 없음, 운영 환경 확인, 배포 대상이 아닌 env 파일 거부)이 Script와 Runbook에 반영되어 있다.
* [ ] 보안 통제(Port, Secret 주입, 배포 경로, Image 점검)가 절차에 반영되어 있다.
* [ ] Database Migration과의 관계(배포 전 확인, Rollback 가능 여부)가 정의되어 있다.
* [ ] 결정되지 않은 사항이 `open-questions.md`에 기록되어 있다.
