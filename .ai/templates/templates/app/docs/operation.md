# Operation Design 작업 지시서

## 1. 목적

Architecture, 배포 설계, 보안 아키텍처를 바탕으로 배포된 서비스를 **안정적으로 운영하는 방법**을 설계한다.

이 단계의 결과 문서는 **운영 Runbook(실행 절차서)** 이어야 한다.
운영 경험이 없는 사람도 문서를 보고 그대로 따라 하기만 하면 서비스 기동·중지, 상태 확인, Log 확인, Backup·복구, 장애 대응, 정기 점검을 수행할 수 있어야 한다.

이 프로젝트의 운영 기본 방식은 다음과 같다. (TASKS.md TASK-00000012)

```text
배포 대상 Host에서 Compose로 서비스를 기동·관리한다.
```

* 배포(새 버전 설치, 되돌리기)는 배포 설계(`{TEMPLATE}/docs/deploy.md`)를 따른다. 이 문서는 배포된 이후의 운영을 다룬다.

용어는 `GLOSSARY.md`를 따른다.

---

## 2. 전체 흐름에서의 위치

```text
System Architecture (Deployment / Observability Architecture)
    ↓
Security Architecture (monitoring-design, secret-controls)
    ↓
Deployment Design (docs/deploy/)
    ↓
Operation Design            ← 현재 단계
    ↓
TASK 생성                   ← 운영 TASK (AGENTS.md Major 81)
    ↓
운영 TASK 수행              ← 실제 환경에서 Runbook 검증·보완
```

* 이 단계에서는 실제 운영 Host를 변경하지 않는다. 실제 검증(기동·중지, Backup·복구 훈련 등)은 생성된 운영 TASK(Major 81)에서 수행하고, 다른 점이 발견되면 Runbook을 수정한다.

---

## 3. 작업 전 확인할 문서

```text
AGENTS.md
PLAN/reference/                         # 운영 환경, Host 자원, 기존 운영 방식, 제약
docs/requirements/
    non-functional-requirements.md      # 가용성, 복구 목표, 보존 기간, 성능 목표
docs/architecture/
    deployment-architecture.md          # Topology, 재시작 정책, 장애 대응 정책
    observability-architecture.md       # Log, Metric, 추적, 경보
    data-architecture.md                # 저장소, Backup 주기, 복구 목표
    technology-stack.md
docs/architecture/security/
    monitoring-design.md                # 보안 Log·감사·경보, 대응 수단
    secret-controls.md                  # Secret 교체 방식
    zone-design.md                      # Port, 관리 접근 경로
    supply-chain-controls.md            # 취약점 점검, Base Image 갱신
docs/database/                           # 데이터 보존·파기 정책, Backup 대상
docs/deploy/
    variables.md                        # 공통 변수 (같은 변수를 사용한다)
    environment.md                      # Host, 디렉터리, 계정
    configuration.md                    # Compose 파일, 배포 환경별 env 파일, --env 선택 규칙 (deploy.md 6.1절)
    rollback-runbook.md                 # 장애 대응 시 되돌리기
```

* 운영 Runbook의 변수는 `docs/deploy/variables.md`와 **같은 이름**을 사용한다. 운영에만 필요한 변수는 `docs/operation/variables.md`에 추가로 정의한다.

---

## 4. Deliverables (결과물)

### 4.1 설계 문서 (`docs/operation/`)

```text
docs/operation/
├── README.md                    # 개요, 운영 구성 다이어그램, 문서 읽는 순서, 자주 쓰는 명령 요약
├── variables.md                 # 운영 전용 변수 (공통 변수는 docs/deploy/variables.md)
├── service-catalog.md           # 서비스 목록, 의존 관계, Port, Volume, Health Check, 재시작 정책
├── runbook-start-stop.md        # 기동, 중지, 재시작, 상태 확인
├── runbook-config-change.md     # 설정(배포 환경별 env 파일, Host의 .env) 변경 절차
├── runbook-schema-migration.md  # 운영 Database Schema 변경(Migration) 적용 절차
├── monitoring.md                # 감시 항목, 기준값, 확인 방법, 경보
├── logging.md                   # Log 위치, 조회 방법, 보관·회전
├── backup-restore.md            # Backup 대상·주기·절차, 복구 절차, 복구 훈련
├── incident-response.md         # 장애 등급, 대응 흐름, 증상별 Playbook
├── maintenance.md               # 정기 점검(일·주·월·분기) 절차
├── security-operations.md       # 계정·권한 관리, Secret·인증서 교체, 감사 Log 검토
├── capacity.md                  # 자원(CPU, Memory, Disk) 기준과 증설 판단
├── checklist.md                 # 일일·주간·월간 점검 Checklist
└── open-questions.md
```

### 4.2 Script

* 운영 Script 위치는 `docs/architecture/repository-architecture.md`를 따른다. 정의가 없으면 `src/script/operation/`을 사용한다.
* Script 목록과 요구 사항은 12절을 따른다.

---

## 5. 핵심 원칙

| 원칙 | 설명 |
|---|---|
| 따라 하면 끝나는 문서 | 모든 단계에 실행 위치, 명령, 예상 결과, 확인 방법, 실패 시 조치를 적는다. |
| 판단 기준 명시 | "이상하면", "많으면" 대신 **수치 기준**(예: Disk 사용률 80% 이상)으로 쓴다. |
| 영향 표시 | 서비스 중단이나 데이터 변경이 있는 단계는 반드시 표시하고 직전에 확인 지점을 둔다. |
| 복구 가능 | Backup은 복구 절차와 복구 훈련까지 있어야 완성이다. |
| 기록 | 운영 작업(재시작, 설정 변경, 복구, 장애)은 일시, 작업자, 내용, 결과를 기록한다. |
| Secret 분리 | Secret 값은 문서, Script, 명령 인자, Log에 남기지 않는다. |
| 실제 주소 비노출 | Host 주소·계정은 SSH 별칭과 변수로 참조한다. |
| 최소 권한 | 운영 작업은 필요한 최소 권한으로 수행한다. |

---

## 6. Runbook 작성 형식

모든 Runbook은 `{TEMPLATE}/docs/deploy.md` 8절과 같은 형식을 사용한다.

### 6.1 문서 머리말

```markdown
# {Runbook 이름}

- 목적:
- 사용 시점: (언제 이 Runbook을 쓰는가)
- 소요 시간(예상):
- 실행자 권한:
- 사전 조건:
- 서비스 영향: 없음 / 중단 있음 (예상 시간) / 데이터 변경 있음
- 실패 시 이동할 문서:
```

### 6.2 단계 형식

````markdown
### Step 2. 서비스 상태를 확인한다

- 실행 위치: 개발 PC (SSH) / 배포 대상 Host
- 목적:
- 명령:
  ```bash
  ./src/script/operation/status.sh --env "$ENV_FILE"
  ```
- 예상 결과: 모든 서비스가 `running`, Health `healthy`
- 판정 기준: 하나라도 `unhealthy` 또는 `exited`이면 실패
- 실패 시: `incident-response.md#서비스-기동-실패`로 이동
````

### 6.3 작성 규칙

* 한 단계에 한 가지 행동만 둔다. 분기가 필요하면 조건과 각 경우의 다음 단계를 명시한다.
* 명령은 복사해서 그대로 실행할 수 있어야 한다. 변수는 정의된 것만 사용한다.
* 실제 명령은 Architecture에서 확정된 Container Engine·Compose 버전의 문법을 따른다. (위 예시는 형식 예시다)

---

## 7. 서비스 목록 (`service-catalog.md`)

Compose로 운영되는 모든 서비스를 정의한다.

| 서비스 | 역할 | Image | 의존 서비스 | 내부 Port | 외부 노출 | Volume (영속 데이터) | Health Check | 재시작 정책 |
|---|---|---|---|---|---|---|---|---|
| (예) proxy | TLS 종료, Routing | | backend | 443 | Y | 인증서 | | always |
| (예) backend | API | `myapp-backend` | db | 8080 | N | - | `/health` | unless-stopped |
| (예) db | Database | | - | 5432 | N | `db-data` | | unless-stopped |

* 서비스 기동 순서와 중지 순서를 의존 관계에 따라 정의한다.
* 영속 데이터가 있는 Volume은 13절 Backup 대상과 연결한다.
* 서비스 구성도를 Mermaid(`flowchart TB`)로 `README.md`에 포함한다.

---

## 8. 기동·중지·설정 변경

### 8.1 `runbook-start-stop.md`

다음 절차를 각각 Runbook으로 작성한다.

| 절차 | 포함 내용 |
|---|---|
| 상태 확인 | 서비스 상태, 버전(`current-version`), Health, 자원 사용량 |
| 전체 기동 | 기동 순서, Health Check 대기, 기동 후 확인 |
| 전체 중지 | 중지 전 확인(사용자 공지, 진행 중 작업), 중지 순서, 중지 확인 |
| 재시작 (전체 / 서비스별) | 영향 범위, 재시작, 확인 |
| Host 재부팅 후 복구 | 자동 기동 여부 확인, 수동 기동 절차 |

### 8.2 `runbook-config-change.md`

* 배포 환경별 env 파일(Application 설정 영역)과 Host의 `.env`, 또는 Compose 설정을 변경하는 절차 (`--env`로 대상 환경 지정)
* 변경 전 백업 → 변경 → 적용(재시작 범위) → 확인 → 실패 시 원복
* Secret 변경은 `security-operations.md`의 절차를 따른다.
* 설정 변경과 배포가 겹치지 않도록 하는 규칙

### 8.3 `runbook-schema-migration.md` (Database Schema 변경 적용)

운영 Database에 Schema 변경(Migration)을 적용하는 Runbook을 작성한다. 배포 절차(`docs/deploy/`)는 Migration을 포함하지 않으므로, **Migration이 필요한 버전은 이 Runbook을 먼저 수행한 뒤 배포한다.**

**입력**

* Migration Script: 개발 단계(FD, `{TEMPLATE}/docs/dev-fd.md` 6.5절)에서 작성된 Script와 그 위치
* Schema 설계: `docs/database/`
* 데이터 보호·보존 정책: `docs/architecture/security/data-protection-design.md`

**기본 단계**

| 단계 | 실행 위치 | 내용 | 영향 |
|---|---|---|---|
| 0 | 개발 PC | 적용할 Migration 목록과 대상 버전 확인, `test:integration`에서 Migration이 빈 DB·직전 버전 DB 모두에 적용됨을 확인 | 없음 |
| 1 | Host | 현재 적용된 Migration 버전 확인 | 없음 |
| 2 | Host | **Migration 직전 Backup** (`backup-restore.md`), Backup 성공 확인 | 없음 |
| 3 | Host | **확인 지점**: 진행 여부 결정, 필요하면 서비스 공지 | 없음 |
| 4 | Host | (호환되지 않는 변경인 경우) 서비스 중지 또는 쓰기 차단 | **중단 있음** |
| 5 | Host | Migration 적용 | **데이터 변경 있음** |
| 6 | Host | 적용 결과 확인 (Migration 버전, Table·Constraint·Index 존재, 오류 Log) | - |
| 7 | Host | (4단계를 했으면) 서비스 재개, 상태 확인 | - |
| 8 | 개발 PC | 배포 진행 → `docs/deploy/release-runbook.md` | - |
| 9 | Host | 작업 기록 (일시, Migration 버전, 결과) | 없음 |

**호환성 규칙**

* 가능하면 **이전 버전 Application과 함께 동작하는 변경**(Column·Table 추가, NULL 허용으로 시작)을 먼저 적용하고, 이전 버전이 사용하는 구조의 삭제·변경은 다음 배포 이후로 미룬다. (`{TEMPLATE}/docs/database.md` 14절의 단계적 적용)
* 이전 버전과 호환되지 않는 변경은 4단계(서비스 중지 또는 쓰기 차단)를 반드시 포함하고, 예상 중단 시간을 Runbook 머리말에 적는다.

**실패 시**

* Migration 도구가 되돌리기(Down Migration)를 지원하고 Script가 있으면 되돌리기 절차를 적는다.
* 되돌리기 Script가 없거나 실패하면 2단계 Backup으로 복구한다. (`backup-restore.md`의 복구 Runbook)
* Migration이 적용된 버전에서 Application을 되돌릴 때 가능 여부를 `docs/deploy/rollback-runbook.md`와 함께 표시한다.

---

## 9. 감시 (`monitoring.md`)

`observability-architecture.md`, `monitoring-design.md`를 바탕으로 감시 항목을 정의한다.

| 감시 항목 | 확인 방법 (명령 / 도구) | 정상 기준 | 경고 기준 | 위험 기준 | 확인 주기 | 조치 문서 |
|---|---|---|---|---|---|---|
| 서비스 Health | Health Endpoint | 정상 응답 | 응답 지연 1초 이상 | 응답 없음 | 1분 (자동) | `incident-response.md` |
| Disk 사용률 | Disk 사용량 조회 | 70% 미만 | 70% 이상 | 85% 이상 | 일 | `capacity.md` |
| Container 재시작 횟수 | Container 상태 조회 | 0 | 1회/일 | 3회 이상/일 | 일 | `incident-response.md` |
| 보안 경보 | `monitoring-design.md`의 경보 | 없음 | - | 발생 | 실시간 | `security-operations.md` |

* 기준값은 Non-Functional Requirements와 품질 속성(QA)에서 가져온다. 근거가 없으면 초기값을 정하고 `open-questions.md`에 기록한다.
* 자동 경보가 있는 항목과 사람이 직접 확인하는 항목을 구분한다.

---

## 10. Log (`logging.md`)

| 항목 | 정의할 내용 |
|---|---|
| Log 종류 | Application Log, 접근 Log, 보안·감사 Log, Container Engine Log |
| 위치 | 각 Log가 저장되는 위치 (Container 출력, 파일, 수집 시스템) |
| 조회 방법 | 서비스별 최근 Log, 시간 범위, 오류만 조회하는 명령 |
| 회전·보관 | Log 크기 제한, 보관 기간, 삭제 방법 (보안·Compliance 정책 근거) |
| 감사 Log | 변경 불가 보관 방식, 조회 권한 (`monitoring-design.md`) |
| 민감정보 | Log에 민감정보가 없는지 확인하는 방법 |

---

## 11. Backup·복구 (`backup-restore.md`)

| 항목 | 정의할 내용 |
|---|---|
| Backup 대상 | Database, 영속 Volume, 설정 파일(Host의 `.env`, Compose), 인증서 (Secret은 `secret-controls.md` 방식) |
| 방식·주기 | 대상별 Backup 방식, 주기, 실행 시각, 서비스 영향 |
| 보관 | 보관 위치(운영 Host와 분리), 보관 기간, 암호화 (`data-protection-design.md`) |
| 확인 | Backup 성공 확인 방법과 실패 시 조치 |
| 복구 목표 | 복구 시점 목표(RPO), 복구 시간 목표(RTO) — Non-Functional Requirements 근거 |
| 복구 절차 | 전체 복구, 특정 시점 복구, 일부 데이터 복구 Runbook |
| 복구 훈련 | 주기(예: 분기), 훈련 절차, 결과 기록 형식 |

* 복구 절차는 **데이터 변경 있음**으로 표시하고, 복구 전에 현재 상태를 Backup하는 단계를 둔다.

---

## 12. 장애 대응 (`incident-response.md`)

### 12.1 장애 등급

| 등급 | 기준 | 대응 시작 | 공유 대상 |
|---|---|---|---|
| Critical | 서비스 전체 중단, 데이터 손실·유출 가능성 | 즉시 | (정의) |
| Major | 핵심 기능 일부 중단 | 30분 이내 | (정의) |
| Minor | 비핵심 기능 오류, 성능 저하 | 업무 시간 내 | (정의) |

### 12.2 대응 흐름

```mermaid
flowchart TB
    detect[장애 감지<br/>경보 / 사용자 신고] --> grade[등급 판정]
    grade --> check[상태 확인<br/>runbook-start-stop.md]
    check --> recent{최근 배포·설정 변경?}
    recent -->|예| rollback[되돌리기<br/>docs/deploy/rollback-runbook.md]
    recent -->|아니오| playbook[증상별 Playbook]
    rollback --> verify[확인]
    playbook --> verify
    verify -->|해결| record[기록·사후 분석]
    verify -->|미해결| escalate[상위 대응 / 공유]
```

### 12.3 증상별 Playbook

다음 형식으로 예상되는 장애마다 작성한다.

```markdown
## 서비스 기동 실패

- 증상:
- 확인 명령:
- 가능한 원인과 조치:
  | 원인 | 확인 방법 | 조치 |
  |---|---|---|
- 조치 후 확인:
- 해결되지 않으면:
```

최소한 다음 Playbook을 작성한다.

* 서비스 기동 실패 / 반복 재시작
* 응답 지연·시간 초과
* Database 접속 실패
* Disk 부족
* 인증서 만료
* 외부 연동 장애 (`deployment-architecture.md`의 장애 대응 정책)
* 보안 경보 발생 (`security-operations.md`로 연결)

### 12.4 사후 기록

장애마다 발생 일시, 영향 범위, 원인, 조치, 재발 방지 대책을 기록한다. 재발 방지 대책이 코드 변경이면 TASK 후보로 남긴다.

---

## 13. 정기 점검과 보안 운영

### 13.1 `maintenance.md`

| 주기 | 점검 작업 |
|---|---|
| 일 | 서비스 상태, 경보 확인, Backup 성공 확인 |
| 주 | Disk·자원 추이, Log 오류 추이, 사용하지 않는 Image 정리 |
| 월 | 의존성·Base Image 취약점 점검(`supply-chain-controls.md`), 계정·권한 검토 |
| 분기 | 복구 훈련, Host OS·Container Engine 갱신 검토, 인증서 만료일 확인 |

각 작업은 6절 형식의 Runbook으로 작성하거나 해당 Runbook을 링크한다.

### 13.2 `security-operations.md`

* 운영 계정·권한 관리 (추가, 삭제, 정기 검토)
* Secret 교체 Runbook (`secret-controls.md`의 교체 방식)
* 인증서 갱신 Runbook
* 감사 Log 정기 검토 절차와 기준 (`monitoring-design.md`)
* 보안 경보 대응 (계정 잠금, Token 폐기, Secret 긴급 교체)

### 13.3 `capacity.md`

* 자원별 현재 사용량 확인 방법, 경고 기준, 증설·정리 판단 기준
* 데이터 증가 추세 확인 방법 (Non-Functional Requirements의 데이터량 근거)

---

## 14. Script 작성

### 14.1 Script 목록

| Script | 역할 |
|---|---|
| `status` | 서비스 상태, 버전, Health, 자원 사용량 요약 출력 |
| `start` / `stop` / `restart` | 서비스 기동·중지·재시작 (서비스 지정 가능) |
| `logs` | 서비스별 Log 조회 (시간 범위, 오류만) |
| `backup` | Backup 실행과 성공 확인 |
| `restore` | 지정 Backup으로 복구 (확인 지점 필수) |
| `migrate` | 현재 Migration 버전 확인, 직전 Backup 확인 후 Migration 적용 (확인 지점 필수) |
| `healthcheck` | `monitoring.md`의 감시 항목을 점검하고 기준 초과 항목 출력 |
| `cleanup` | 오래된 Log, Image, Backup 정리 (보관 정책 기준) |

* 배포 Script(`{TEMPLATE}/docs/deploy.md` 11절)와 같은 설정 파일·변수를 사용한다.
* 모든 운영 Script는 `{TEMPLATE}/docs/deploy.md` 6.1절과 같은 `--env <env 파일>` 옵션을 필수로 받고, 지정한 env 파일에 따라 대상 Host와 경로(`DEPLOY_HOST`, `DEPLOY_DIR`)가 결정된다. 기본값으로 특정 환경을 선택하지 않으며, 운영 환경은 환경 이름 확인을 요구한다.

### 14.2 Script 요구 사항

`{TEMPLATE}/docs/deploy.md` 11.2절과 같다. (즉시 중단, 사전 확인, Dry-run, 확인 지점, 기록, Secret 보호, 도움말)
추가로 `restore`, `stop`처럼 서비스나 데이터에 영향을 주는 Script는 `--yes` 없이 실행하면 반드시 확인을 요청한다.

---

## 15. Checklist (`checklist.md`)

* **일일**: 서비스 상태, 경보, Backup 결과
* **주간**: 자원 추이, Log 오류, Image 정리
* **월간**: 취약점 점검, 계정·권한 검토, 감사 Log 검토
* **분기**: 복구 훈련, 인증서 만료일, OS·Container Engine 갱신 검토

각 항목에 확인 방법(명령 또는 Runbook 링크)과 판정 기준을 적는다.

---

## 16. 작성 절차

1. 입력 문서에서 서비스, 의존 관계, 영속 데이터, 품질 목표, 보안 운영 요구를 정리한다.
2. `variables.md`(운영 전용 변수)와 `service-catalog.md`를 작성한다.
3. 6절 형식으로 `runbook-start-stop.md`, `runbook-config-change.md`, `runbook-schema-migration.md`를 작성한다.
4. `monitoring.md`, `logging.md`에 감시 항목·기준값·조회 방법을 정의한다.
5. `backup-restore.md`에 Backup과 복구 Runbook, 복구 훈련을 정의한다.
6. `incident-response.md`에 등급, 대응 흐름, 증상별 Playbook을 작성한다.
7. `maintenance.md`, `security-operations.md`, `capacity.md`, `checklist.md`를 작성한다.
8. 14절에 따라 Script를 작성하고 문법 검사, `--help`, `--dry-run`을 확인한다.
9. `README.md`에 운영 구성 다이어그램과 자주 쓰는 명령 요약을 작성한다.
10. 처음 읽는 사람의 관점에서 Runbook을 끝까지 읽고, 판단이 필요한 단계·수치 없는 기준·빠진 실패 조치가 없는지 검토한다.
11. `open-questions.md`를 정리한다.

---

## 17. 금지 사항

* Secret 값, 실제 Host 주소, 사용자 이름, Key 파일 내용을 문서·Script에 넣지 않는다.
* 수치 기준 없이 "이상하면", "많으면" 같은 판단 표현을 쓰지 않는다.
* 복구 절차와 복구 훈련 없이 Backup 설계를 완성으로 보지 않는다.
* 서비스·데이터 영향이 있는 단계를 표시 없이 두지 않는다.
* 배포 절차(`docs/deploy/`)와 다른 변수 이름·디렉터리 구조를 사용하지 않는다.
* 이 단계에서 실제 운영 Host에 변경을 가하지 않는다. (실제 검증은 운영 TASK에서 수행)

---

## 18. 완료 조건 Checklist

* [ ] `docs/operation/` 하위에 Deliverables 문서가 모두 작성되어 있다. (해당 없는 문서는 "해당 없음"과 이유)
* [ ] 모든 Runbook 단계에 실행 위치, 명령, 예상 결과, 판정 기준, 실패 시 조치가 있다.
* [ ] 변수 이름과 디렉터리 구조가 `docs/deploy/`와 일치한다.
* [ ] 모든 서비스의 의존 관계, Port, Volume, Health Check, 재시작 정책, 기동·중지 순서가 정의되어 있다.
* [ ] 감시 항목마다 정상·경고·위험 기준값과 조치 문서가 있다.
* [ ] Backup 대상·주기·보관과 복구 Runbook, 복구 훈련이 정의되어 있다.
* [ ] 장애 등급, 대응 흐름, 필수 Playbook이 작성되어 있다.
* [ ] 정기 점검, 보안 운영(계정, Secret·인증서 교체, 감사 Log 검토)이 정의되어 있다.
* [ ] Schema 변경(Migration) 적용 Runbook이 직전 Backup, 확인 지점, 호환성 규칙, 실패 시 복구와 함께 정의되어 있다.
* [ ] 운영 Script가 작성되어 있고 문법 검사, `--help`, `--dry-run`이 동작한다.
* [ ] 결정되지 않은 사항이 `open-questions.md`에 기록되어 있다.
