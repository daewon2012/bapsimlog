# 운영 Database Schema 변경(Migration) 적용 Runbook

- 목적: 새 Release가 요구하는 Database Schema 변경(Alembic Revision)을 운영 Database에 안전하게 적용한다. 배포 절차(`docs/deploy/`)는 Migration을 포함하지 않으므로, **Migration이 필요한 버전은 이 Runbook을 먼저 수행한 뒤 배포한다.**
- 사용 시점: 배포할 버전의 Release Note·[docs/deploy/checklist.md](../deploy/checklist.md) "배포 전"에서 "Schema 변경 있음"일 때, 새 Host의 최초 Schema 생성(4절), Backup 복원 후 Schema 맞춤(`restore.sh`가 자동 수행)
- 소요 시간(예상): 30분 (Backup 5분 + 적용 수 분, 큰 Table Backfill은 Revision별 예상 시간을 Release Note에 적는다)
- 실행자 권한: Operator (Host 배포 계정). `migrate` Container는 `migration_owner`(SI-02)로 실행된다. Agent는 `env.test`만
- 사전 조건: 대상 버전 패키지가 개발 PC `src/dist/<APP_VERSION>/`에 있음(`build-package.ps1`), `env.test`에서 이 Runbook과 배포를 먼저 통과(릴리즈 순서), Backup 공개 Key·Backup 디렉터리 준비([backup-restore.md](backup-restore.md) 3.1)
- 서비스 영향:
  - 호환되는 변경(Expand) — **중단 없음**, **데이터 변경 있음** (Schema)
  - 호환되지 않는 변경(Contract·비호환) — **중단 있음** (Step 4 ~ 배포 완료까지, 예상 시간을 Release Note에 적고 이 머리말에 옮겨 적는다), **데이터 변경 있음**
- 실패 시 이동할 문서: 이 문서 5절, [backup-restore.md](backup-restore.md) 4절

## 1. 입력

| 입력 | 위치 |
|---|---|
| Migration Script (Alembic Revision) | backend 소스의 Alembic `versions/` (공통 기반 10-05와 Module별 FD 개발 TASK가 작성, dev-fd.md 6.5절). Release Package의 backend Image 안에 포함 — Host에서 따로 복사하지 않는다 |
| 실행 정의 | `compose.migrate.yaml` (`migrate` 서비스 : 같은 backend Image, `python -m bapsimlog.main.migrate`, `secrets/migrate.secrets.env`, `back` Network) |
| Schema 설계 | [docs/database/](../database/README.md), [migration-plan.md](../database/migration-plan.md) |
| 데이터 보호·보존 | [data-protection-design.md](../architecture/security/data-protection-design.md) |
| 되돌리기 호환 표시 | 패키지 `VERSION`의 `RollbackCompatible` (`build-package.ps1 -RollbackIncompatible`) |

`migrate` 명령 인터페이스 (backend가 구현, [open-questions.md](open-questions.md) OQ-OPS-005) :

| 명령 | 동작 |
|---|---|
| `python -m bapsimlog.main.migrate upgrade` (기본) | `alembic upgrade head`. 이미 head면 변경 없이 종료 코드 0 |
| `python -m bapsimlog.main.migrate heads` | 이 Image의 head Revision 출력 |
| `python -m bapsimlog.main.migrate current` | Database의 현재 Revision 출력 |
| `python -m bapsimlog.main.migrate downgrade <REVISION>` | Down Migration (데이터 삭제를 일으키는 Downgrade는 운영에서 실행하지 않는다, migration-plan.md 1절) |

## 2. 전체 흐름

```mermaid
flowchart TB
    S0["Step 0 (개발 PC) 대상 버전·Migration 목록 확인<br/>test:integration에서 빈 DB·직전 버전 DB 적용 통과"] --> S1["Step 1 (Host) 현재 Revision · 대상 Head 확인"]
    S1 --> S2["Step 2 (Host) 직전 Backup pre-migrate + 성공 확인"]
    S2 --> S3{"Step 3 확인 지점<br/>호환되는 변경?"}
    S3 -->|예 Expand| S5["Step 5 Migration 적용 (데이터 변경)"]
    S3 -->|아니오| S4["Step 4 서비스 중지 (중단 시작)"] --> S5
    S5 --> S6["Step 6 결과 확인<br/>Revision · Table · Constraint · Index · 오류 Log"]
    S6 -->|실패| F["5절 실패 시<br/>Down Migration 또는 Backup 복원"]
    S6 -->|성공| S7["Step 7 (Step 4를 했으면) 재개는 Step 8 배포로"]
    S7 --> S8["Step 8 (개발 PC) release.sh 배포"]
    S8 --> S9["Step 9 기록"]
```

`migrate.sh`가 Step 1 ~ 6을 순서대로 수행한다 (패키지 전달·Image 적재 포함). 각 Step은 Script 출력의 `==== Step N` 과 대응한다.

## 3. 호환성 규칙 (Expand / Contract)

| 변경 | 같은 Release에 둘 수 있는가 | 서비스 중지 (Step 4) | Rollback (`RollbackCompatible`) |
|---|---|---|---|
| Table·Column 추가 (NULL 허용), Index 추가, CHECK 허용 값 확장 | 예 (Expand) | 불필요 | 가능 (`yes`) |
| NOT NULL·CHECK·UNIQUE 추가 | 다음 Release (Backfill·정리 후) | 불필요 (기존 데이터 위반 0건 확인 후) | 가능 |
| 이전 Release가 쓰는 Column·Table 삭제·이름 변경 (Contract) | **다음 Release 이후**로 미룬다 | 미룰 수 없으면 필요 | **불가** (`-RollbackIncompatible` → `no`) |
| 큰 Table Index | `CREATE INDEX CONCURRENTLY` (Transaction 밖 Revision) | 불필요 | 가능 |
| 이전 Release와 호환되지 않는 데이터 형식 변경 | 피한다 | **필요** | 불가 |

- 원칙: 이전 버전 Application과 함께 동작하는 변경을 먼저 적용하고, 삭제·변경은 다음 배포 이후로 미룬다 ([migration-plan.md](../database/migration-plan.md) 4절).
- 호환되지 않는 변경은 Step 4를 반드시 포함하고, 예상 중단 시간을 이 Runbook 머리말과 사용자 공지에 적는다 (NFR-AVAIL-002 5분 초과 시 계획 점검 공지).

## 4. 절차

### Step 0. 대상 버전과 Migration 목록을 확인한다

- 실행 위치: 개발 PC
- 목적: 적용할 Revision과 호환성, 사전 테스트 결과 확인
- 명령:
  ```bash
  ENV_FILE=env.test                 # test 통과 후 env.pub
  APP_VERSION=1.5.0                 # 배포할 버전
  OPS=./src/script/operation
  tar -xOzf "src/dist/$APP_VERSION/bapsimlog-$APP_VERSION.linux-amd64.tar.gz" --wildcards '*/VERSION'
  ```
- 예상 결과: `Release=1.5.0`, `RollbackCompatible=yes|no`. Release Note에 새 Revision 목록·호환 여부·예상 시간
- 판정 기준: `test:integration`의 Migration 테스트(빈 DB `upgrade head`, 직전 버전 Schema에서 `upgrade head`)가 통과 기록이 있어야 한다 ([migration-plan.md](../database/migration-plan.md) 3절). 없으면 중단
- 실패 시: 개발 TASK로 되돌린다 (Migration 테스트 보완)

### Step 1. 현재 Revision과 대상 Head를 확인한다

- 실행 위치: 개발 PC → Host (SSH)
- 목적: 적용 전 상태 기록 (서비스 영향 없음). 대상 Image가 Host에 없으면 먼저 패키지를 전달·적재한다.
- 명령:
  ```bash
  ./src/deploy/transfer.sh --env "$ENV_FILE" "$APP_VERSION"        # 이미 있으면 생략됨
  $OPS/migrate.sh --env "$ENV_FILE" --status            # 현재 Revision만
  ```
- 예상 결과: `current_revision=0007` 같은 값 (Schema가 없으면 `none` → 4.1 최초 Schema 생성)
- 판정 기준: 값을 작업 기록에 적는다. `migrate.sh <버전>`(Step 2 ~ 6)이 대상 Image 적재 후 `target_head`를 출력한다
- 실패 시: 접속 실패 → [docs/deploy/troubleshooting.md#ssh-접속-실패](../deploy/troubleshooting.md#ssh-접속-실패), Database 응답 없음 → [incident-response.md#database-접속-실패](incident-response.md#database-접속-실패)

### Step 2. Migration을 실행한다 (Script가 Step 2 ~ 6 수행)

- 실행 위치: 개발 PC (SSH)
- 목적: Image 적재 → 대상 Head 출력 → 잠금 → **직전 Backup** → 확인 지점 → (선택) 서비스 중지 → 적용 → 결과 Revision
- 명령:
  ```bash
  $OPS/migrate.sh --env "$ENV_FILE" "$APP_VERSION" --dry-run                 # 먼저 명령 확인
  $OPS/migrate.sh --env "$ENV_FILE" "$APP_VERSION"                            # 호환되는 변경
  # 호환되지 않는 변경 : $OPS/migrate.sh --env "$ENV_FILE" "$APP_VERSION" --stop-services
  ```
- 예상 결과: `target_head=<Revision>`, `Backup 완료 : <ID>-pre-migrate`, 확인 지점, `Migration 완료 : <이전> → <새 Revision>`
- 판정 기준: 종료 코드 0, 새 Revision = `target_head`
- 실패 시: 종료 코드별 — 1 사전 확인(Image·Secret 파일 없음) 변경 없음 / 4 Backup 실패 → Migration 미실행, [incident-response.md#backup-실패](incident-response.md#backup-실패) / 4 `MIGRATION_FAILED` → 5절 / 7 잠금 → 다른 작업 종료 대기 / 8 확인 지점 중단 → 변경 없음

### Step 3. (Script) 직전 Backup을 확인한다

- 실행 위치: Host (Script 자동)
- 목적: 실패 시 되돌릴 시점 확보 (`backup --label pre-migrate --photos no`, Database만)
- 명령: (Script 내부) 확인용 :
  ```bash
  $OPS/backup.sh --env "$ENV_FILE" --list | tail -n 3
  ```
- 예상 결과: 마지막 줄 `<BACKUP_ID>-pre-migrate OK db`
- 판정 기준: `RESULT=OK`. 이 ID를 작업 기록에 적는다
- 실패 시: Script가 Migration 전에 중단 (종료 코드 4)

### Step 4. (Script, 비호환 변경만) 서비스를 중지한다 — **중단 있음**

- 실행 위치: Host (Script 자동, `--stop-services`)
- 목적: 이전 버전 Application이 바뀐 Schema에 쓰지 않도록 `edge`·`api`·`worker` 중지 (`db`는 유지)
- 명령: (Script 내부) `host-ops.sh stop edge api worker`
- 예상 결과: `서비스 중지 (비호환 변경, 서비스 중단 시작)`
- 판정 기준: 이후 외부 `external-check.sh` 실패가 정상
- 실패 시: Script 중단, `status.sh`로 확인 후 `stop.sh --service ...`

### Step 5. (Script) Migration을 적용한다 — **데이터 변경 있음**

- 실행 위치: Host (Script 자동)
- 목적: 대상 버전 Image로 `migrate` 1회 실행 Container 실행
- 명령: (Script 내부, Host `{DEPLOY_DIR}`) :
  ```bash
  APP_VERSION=<대상> docker compose -p bapsimlog -f compose.yaml -f releases/<대상>/pkg/compose.migrate.yaml run --rm --no-deps -T migrate python -m bapsimlog.main.migrate upgrade
  ```
  (v1 Host는 `docker-compose`)
- 예상 결과: Alembic `Running upgrade <이전> -> <새>` 줄, 종료 코드 0
- 판정 기준: 0이 아니면 `MIGRATION_FAILED`
- 실패 시: 5절

### Step 6. 적용 결과를 확인한다

- 실행 위치: 개발 PC (SSH)
- 목적: Revision, Table·Constraint·Index 존재, 오류 Log 확인
- 명령:
  ```bash
  $OPS/migrate.sh --env "$ENV_FILE" --status "$APP_VERSION"
  $OPS/healthcheck.sh --env "$ENV_FILE" --quiet               # 비호환 변경으로 중지했으면 container CRIT은 예상됨
  $OPS/logs.sh --env "$ENV_FILE" --service db --since 15m --errors
  ```
- 예상 결과: `current_revision` = `target_head`. (호환 변경) 점검 정상 — 이전 버전 Application이 새 Schema에서 계속 동작. db 오류 Log 없음
- 판정 기준: Revision 불일치 또는 api 오류 Log 증가 → 실패. Release Note에 Revision별 확인 Query가 있으면 Host에서 `docker compose -p bapsimlog -f compose.yaml exec -T db psql -U ops_readonly -d bapsimlog -c "<Query>"`로 실행
- 실패 시: 5절

### Step 7. (Step 4를 했으면) 서비스 재개 방식을 정한다

- 실행 위치: 개발 PC
- 목적: 비호환 변경 후에는 이전 버전을 다시 켜지 않고 새 버전 배포로 재개한다
- 명령: Step 8로 진행 (배포가 `up -d`로 모든 서비스를 기동)
- 예상 결과: -
- 판정 기준: 배포를 할 수 없는 상황이면 5절 "되돌리기"를 따른다 (이전 버전은 새 Schema와 호환되지 않음)
- 실패 시: 5절

### Step 8. 배포한다

- 실행 위치: 개발 PC
- 목적: 새 Schema를 쓰는 버전 배포
- 명령:
  ```bash
  ./src/deploy/release.sh --env "$ENV_FILE" "$APP_VERSION"
  ```
- 예상 결과: [docs/deploy/release-runbook.md](../deploy/release-runbook.md) Step 4 ~ 9
- 판정 기준: 종료 코드 0
- 실패 시: `release.sh` 자동 Rollback → 이전 버전이 새 Schema에서 동작(호환 변경)하므로 서비스 유지. 비호환 변경이면 자동 Rollback도 실패할 수 있다 → 5절

### Step 9. 기록한다

- 실행 위치: 개발 PC
- 목적: 작업 기록 (AUDIT-OPS)
- 명령: Script가 `migrate`·`backup` 기록을 자동으로 남긴다. 추가로 :
  ```bash
  $OPS/ops.sh --env "$ENV_FILE" record schema-migration "$APP_VERSION <이전 Revision> -> <새 Revision>, backup <BACKUP_ID>, 중단 <분>"
  ```
- 예상 결과: `기록 : schema-migration`
- 판정 기준: 기록 항목 — 일시, 환경, 버전, 이전·새 Revision, pre-migrate Backup ID, 중단 시간, 결과
- 실패 시: 해당 없음

### 4.1 최초 Schema 생성 (새 Host, 빈 Database)

| Step | 실행 위치 | 명령 | 예상 결과 / 판정 | 실패 시 |
|---|---|---|---|---|
| 1 | 개발 PC | `$OPS/migrate.sh --env "$ENV_FILE" --status` | `current_revision=none (Schema 없음)` | Database 응답 없음 → [incident-response.md#database-접속-실패](incident-response.md#database-접속-실패) |
| 2 | 개발 PC | `$OPS/migrate.sh --env "$ENV_FILE" "$APP_VERSION" --initial` | 패키지 전달 → 설정·Secret 전달(`release.sh`와 같은 표준 입력 방식) → `bootstrap-db`(db만 기동, 초기화 Script가 `app_rw`·`ops_readonly` Role 생성) → 직전 Backup 생략 경고 → `Migration 완료 : none → 0007` | 운영 중인 버전·Schema가 있으면 Host가 거부(종료 코드 7) → `--initial` 없이 실행. db 기동 실패 → `logs.sh --service db` |
| 3 | 개발 PC | `./src/deploy/release.sh --env "$ENV_FILE" "$APP_VERSION"` | 첫 배포, 배포 확인 통과 | release-runbook.md |

- 첫 배포 순서 : 새 Host는 **migrate --initial(db만 기동 + Schema 생성) → release(첫 배포)** 순서로 한다. `release.sh`를 먼저 실행하면 api가 Schema 없음으로 기동·확인에 실패한다. Role 생성 Script는 Backend 인계 (OQ-OPS-004).

## 5. 실패 시

| 상황 | 조치 | 데이터 |
|---|---|---|
| Step 2 Backup 실패 | Migration을 실행하지 않았다. 원인 해결 후 처음부터 | 변경 없음 |
| Migration 실패, Transaction Rollback (PostgreSQL DDL은 Transaction 안) | Alembic이 Revision 단위로 Rollback → `--status`로 Revision이 이전 값인지 확인 → 이전 버전 서비스 유지(Step 4를 했으면 `start.sh`로 이전 버전 기동) → 원인 수정 후 새 버전으로 다시 | 이전 Revision 그대로 |
| 여러 Revision 중 일부만 적용 | `--status`로 적용된 Revision 확인. 적용된 Revision이 Expand뿐이면 이전 버전으로 서비스 유지 가능. Down Migration이 있고 데이터 손실이 없으면 `migrate.sh --env "$ENV_FILE" "$APP_VERSION" --downgrade <이전 Revision>` | 부분 변경 |
| Down Migration이 없거나 실패, 데이터 손상 | **pre-migrate Backup 복원** : [backup-restore.md](backup-restore.md) 4.2 (`restore.sh --backup <ID>-pre-migrate`). 복원 Script의 Schema 맞춤 단계는 운영 중 버전(이전 버전)의 Head로 맞춘다 | Backup 시점으로 (그 사이 몇 분의 쓰기 손실 — 호환 변경이면 서비스 중 쓰기 발생) |
| 배포(Step 8) 실패, 자동 Rollback 실패 | [docs/deploy/rollback-runbook.md](../deploy/rollback-runbook.md) 5절 → 필요 시 Backup 복원 | - |

**Migration이 적용된 버전에서 Application 되돌리기** ([docs/deploy/rollback-runbook.md](../deploy/rollback-runbook.md) 1절과 함께)

| 적용한 변경 | `rollback.sh`로 이전 버전 | Database |
|---|---|---|
| Expand만 (`RollbackCompatible=yes`) | 가능 — Schema는 새 Revision 그대로 두고 이전 Image 기동 | 되돌리지 않는다 |
| Contract·비호환 (`RollbackCompatible=no`) | **불가** (`ROLLBACK_INCOMPATIBLE`) | Fix Forward(수정 버전 배포)가 기본. 불가하면 pre-migrate Backup 복원 + 이전 버전 배포 |

## 6. 환경 순서와 시간 기록

1. `env.test` : 이 Runbook 전체 + 배포 + `verify.sh --record` (Agent 또는 사용자). 각 Step 시간을 Release Note에 기록 → Pub 중단 시간 예측 근거
2. `env.pub` : 같은 패키지로 이 Runbook + 배포 (사용자). Pub의 데이터량이 많으면 Test 측정 시간 × (Pub 행 수 / Test 행 수)로 예상
3. `env.stage` : 필요 시
