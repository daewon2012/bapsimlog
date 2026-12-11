# 되돌리기 Runbook (Rollback)

- 목적: 새 버전에 문제가 있을 때 대상 Host를 직전 정상 버전(`previous-version`)으로 되돌린다. 설정만 바꾼 배포가 실패했을 때는 직전 설정으로 되돌린다 (4절).
- 소요 시간(예상): 10분
- 실행자 권한: Operator (Host 배포 계정, sudo 불필요). Agent는 `env.test`만
- 사전 조건: 대상 Host에 `previous-version` 기록과 `releases/<previous-version>/`이 있다 (`release.sh`가 성공할 때마다 남긴다, 보관 3개). 되돌릴 버전이 Database와 호환된다 (1절)
- 서비스 중단: 있음 — Container 교체 동안 수 초 ~ 1분. Database는 바꾸지 않는다
- 되돌리기: 되돌리기 실패 시 5절 (운영 장애 대응으로 넘김)

Shell : 개발 PC Git Bash, 저장소 루트.

## 1. 되돌리기 시작 조건과 가능 여부

| 조건 | 동작 |
|---|---|
| `release.sh` 실행 중 Health 시간 초과, 배포 후 확인 실패 | `release.sh`가 **자동 Rollback** (직전 `.env`·Secret과 직전 버전으로 복원, 종료 코드 4). 이 Runbook은 필요 없다 — 자동 Rollback 후 [verification.md](verification.md)로 이전 버전을 확인한다 |
| `release.sh` 성공 후 대표 기능 확인(verify.sh) 실패 | 이 Runbook 2절 |
| 운영 중 새 버전 결함 발견 (Error Log 급증, 핵심 기능 실패) | 이 Runbook 2절 |
| `release.sh --config-only` 후 문제 | 이 Runbook 4절 (R-설정) |
| 자동 Rollback도 실패, 최초 배포 실패 | 3절, 5절 |

**Database 호환 (Migration과의 관계)**

- 배포 Script는 Database를 바꾸지 않는다. Schema 변경은 운영 설계 `runbook-schema-migration.md`로 배포 전에 적용하며, **확장 → 전환 → 축소**(Expand / Contract)로 작성하여 직전 Release가 새 Schema에서도 동작하게 한다 (NFR-MAIN-004). 이 경우 Rollback 가능하다.
- 직전 Release와 호환되지 않는 Database 변경(예 : 축소 단계의 Column 삭제를 같은 Release에 포함)이 있는 Release는 Build 때 `-RollbackIncompatible`을 붙인다 → 패키지 `VERSION`에 `RollbackCompatible=no`.
- `rollback.sh`는 현재 버전의 `RollbackCompatible=no`이면 아무것도 바꾸지 않고 중단한다 (`ROLLBACK_INCOMPATIBLE`, 종료 코드 7). 이때는 5절의 조치를 따른다.

| Release 종류 | Rollback 가능 | 표시 |
|---|---|---|
| Schema 변경 없음 | 가능 | `RollbackCompatible=yes` (기본) |
| 확장(Expand)만 — Column·Table 추가 | 가능 | `yes` |
| 축소(Contract) 포함 — 직전 Release가 쓰는 Column 삭제·이름 변경 | **불가** | `-RollbackIncompatible` → `no` |

## 2. 이전 버전으로 되돌리기

### Step 0. 대상 환경을 정한다

- 실행 위치: 개발 PC (Git Bash)
- 목적: 되돌릴 환경의 env 파일을 정한다. 배포 때와 같은 `--env`를 쓴다.
- 명령:
  ```bash
  ENV_FILE=env.test           # 문제가 난 환경 (env.pub, env.stage)
  ```
- 예상 결과: 출력 없음
- 확인 방법: `echo "$ENV_FILE"`
- 실패 시: 해당 없음

### Step 1. 현재 상태와 되돌릴 버전을 확인한다

- 실행 위치: 개발 PC (Git Bash) → Host (조회만)
- 목적: `current-version`, `previous-version`, 진행 중 잠금이 없는지 확인한다.
- 명령:
  ```bash
  ./src/deploy/status.sh --env "$ENV_FILE" --history 5
  ```
- 예상 결과: `current-version=<문제 버전>`, `previous-version=<되돌릴 버전>`, `lock=none`
- 확인 방법: `previous-version`이 비어 있지 않다.
- 실패 시: `previous-version`이 비어 있으면 3절. `lock=`에 값이 있으면 [troubleshooting.md](troubleshooting.md#잠금이-남아-있음). 서비스 영향 없음.

### Step 2. Dry-run으로 명령을 확인한다

- 실행 위치: 개발 PC (Git Bash)
- 목적: 대상과 실행할 명령을 Host 변경 없이 확인한다.
- 명령:
  ```bash
  ./src/deploy/rollback.sh --env "$ENV_FILE" --dry-run
  ```
- 예상 결과: 대상 출력, `[dry-run]` 명령 목록, 종료 코드 0
- 확인 방법: 출력된 `DEPLOY_ENV`가 Step 0의 환경과 같다.
- 실패 시: 종료 코드 5 → env 파일 확인 ([variables.md](variables.md) 2절).

### Step 3. 되돌리기를 실행한다 (확인 지점 후 **영향 있음**)

- 실행 위치: 개발 PC (Git Bash) → Host
- 목적: 잠금 → 되돌리기 가능 확인(`previous-version`, Host Release 보관, `RollbackCompatible`) → 확인 지점 → `previous-version` Image로 Container 교체 → Health 대기 → 배포 후 확인 → 기록.
- 명령:
  ```bash
  ./src/deploy/rollback.sh --env "$ENV_FILE"
  ```
  pub·stage는 환경 이름을 직접 입력한다. 자동 실행 : `--yes --confirm-env pub`. 확인 지점 질문에 `y`.
- 예상 결과: `ROLLBACK_TARGET=<이전 버전>`, `Container 교체 (<현재> → <이전>)`, `모든 서비스 healthy`, `verify OK`, `완료 : <env> <현재> → <이전> 되돌리기`, 종료 코드 0
- 확인 방법:
  ```bash
  ./src/deploy/status.sh --env "$ENV_FILE" --history 3
  ```
  `current-version=<이전 버전>`, 마지막 기록 `rollback <env> <이전 버전> SUCCEEDED`, `previous-version`은 비어 있다 (같은 되돌리기 반복 방지).
- 실패 시: 종료 코드 7 `NO_PREVIOUS_VERSION` → 3절, `ROLLBACK_INCOMPATIBLE` → 5절 (Container 변경 없음). 종료 코드 8 → Operator 취소, 변경 없음. 종료 코드 4 → 5절.

### Step 4. 되돌린 버전을 확인한다

- 실행 위치: 개발 PC (Git Bash)
- 목적: [verification.md](verification.md) 전 항목으로 서비스가 복구되었는지 확인한다.
- 명령:
  ```bash
  PREV=<Step 1의 previous-version>
  ./src/deploy/verify.sh --env "$ENV_FILE" "$PREV"
  ```
  대표 기능은 verification.md 3절대로 확인한다 (pub은 조회 위주).
- 예상 결과: `verify OK`, `확인 완료`
- 확인 방법: S1 App에서 로그인·Daily Intake 조회가 된다.
- 실패 시: 5절.

### Step 5. 기록과 후속 조치

- 실행 위치: 개발 PC
- 목적: 되돌린 사실과 원인을 남기고 수정 버전을 준비한다.
- 명령: 되돌리기 일시, 환경, 버전, 원인을 운영 담당에 공유하고 TASK·Issue에 기록한다. 원인을 수정한 **새 버전**을 [release-runbook.md](release-runbook.md) 릴리즈 순서 1단계부터 진행한다 (되돌린 버전 Tag는 다시 쓰지 않는다).
- 예상 결과: 공유·기록 완료
- 확인 방법: Host `logs/deploy-history.tsv`에 `rollback … SUCCEEDED` 기록이 있다.
- 실패 시: 해당 없음

## 3. 되돌릴 버전이 없을 때 (최초 배포 실패, `NO_PREVIOUS_VERSION`)

| 상황 | 조치 |
|---|---|
| 최초 배포가 Health·확인에 실패 | `release.sh`는 Container를 진단용으로 남겨 둔다. Host에서 `cd /opt/bapsimlog && docker-compose -p bapsimlog -f compose.yaml logs --tail 200 api worker db edge`로 원인을 확인하고, 원인을 수정한 **새 버전**으로 배포한다. 서비스는 아직 공개 전이다 |
| 되돌리기를 한 번 한 뒤 다시 되돌리려 함 | `previous-version`은 되돌리기 후 비워진다. 원하는 버전을 다시 배포하려면 `release.sh --env <파일> <버전>`(Host에 `releases/<버전>`이 있으면 전달 없이 적재) — pub·stage는 Verification Record 조건을 다시 만족해야 한다 |

## 4. 설정 되돌리기 (R-설정)

`release.sh --config-only`로 `.env`·Secret을 바꾼 뒤 기동·확인이 실패했을 때 직전 설정으로 돌아간다. 버전은 바꾸지 않는다.

### Step R1. 설정 되돌리기를 실행한다 (**영향 있음**)

- 실행 위치: 개발 PC (Git Bash) → Host
- 목적: Host의 `.env.prev`, `secrets/*.prev`를 현재 설정으로 복원하고 재기동한다.
- 명령:
  ```bash
  ./src/deploy/rollback.sh --env "$ENV_FILE" --config --dry-run
  ./src/deploy/rollback.sh --env "$ENV_FILE" --config
  ```
- 예상 결과: `.env(restore) 변경: <Key>` 줄, `모든 서비스 healthy`, `verify OK`, `완료 : <env> 설정 되돌리기`
- 확인 방법: `./src/deploy/status.sh --env "$ENV_FILE" --history 3` → `config-rollback … SUCCEEDED`
- 실패 시: 5절. 이어서 개발 PC의 `src/env.<환경>`·`.local`을 직전 값으로 고쳐 두어 다음 배포 때 다시 잘못된 설정이 나가지 않게 한다.

## 5. 되돌리기 실패 또는 되돌릴 수 없는 경우

| 상황 | 조치 (운영 설계 TASK-00000012 장애 대응으로 연결) |
|---|---|
| `ROLLBACK_INCOMPATIBLE` (Database 비호환) | Container를 바꾸지 않는다. ① 새 버전의 결함을 고친 **수정 버전**을 배포하는 것(Fix Forward)이 기본이다. ② 수정이 어렵고 운영 영향이 크면 운영 설계의 Backup 복구 Runbook으로 배포 전 Backup을 복원한 뒤 이전 버전을 배포한다 (데이터 손실 범위를 사용자에게 확인, Account Deletion Record 기준 재삭제) |
| 이전 버전 기동 실패 (종료 코드 4) | Host에서 `docker-compose … ps`, `logs`로 원인 확인. 운영 장애 대응 절차로 넘기고, 서비스 중단을 공지한다 |
| Host 접속 불가 | Host 관리 Console로 접속해 상태를 확인한다. 운영 장애 대응 절차 |

## 6. 되돌리기 흐름

```mermaid
flowchart TB
    S["실패 판정<br/>(Health 시간 초과 · 확인 실패 · 운영 결함)"] --> A{"release.sh 실행 중?"}
    A -->|예| AUTO["자동 Rollback<br/>.env·Secret *.prev 복원 + 직전 버전 up -d"]
    A -->|아니오| L["rollback.sh --env ENV_FILE<br/>잠금"]
    L --> C{"previous-version 있음?<br/>RollbackCompatible?"}
    C -->|없음| N["NO_PREVIOUS_VERSION<br/>변경 없음 → 수정 버전 배포"]
    C -->|비호환| I["ROLLBACK_INCOMPATIBLE<br/>변경 없음 → Fix Forward / Backup 복구"]
    C -->|가능| P["확인 지점"]
    P --> SW["previous-version Image로 교체"]
    AUTO --> H["Health 대기"]
    SW --> H
    H --> V{"verification.md 확인"}
    V -->|통과| R["current-version 갱신 · 기록"]
    V -->|실패| E["운영 장애 대응"]
```
