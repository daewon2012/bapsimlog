# 밥심로그 운영 설계 (Operation Design)

- 작성 : TASK-00000012 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/operation.md`
- 입력 : [deployment-architecture.md](../architecture/deployment-architecture.md), [docs/deploy/](../deploy/README.md) (변수·디렉터리·Script 규칙), [security/](../architecture/security/) (monitoring-design, secret-controls, data-protection-design, supply-chain-controls), [docs/database/](../database/), NFR-AVAIL·BACKUP·RECOVERY·OBS·OPER, `PLAN/reference/decisions.md` (WA-04, 34, 35, 40, 47, 56, 58, 74)
- Script : `src/script/operation/` (6절)
- Host는 역할 이름(Test Host, Stage Host, Pub Host)과 SSH 별칭 변수(`DEPLOY_HOST`)로만 적는다. 주소·계정·Secret 값은 이 문서들에 없다.

## 1. 운영 방식 요약

1. 서버 System은 Host 1대의 Docker Compose Project `bapsimlog` (`edge` Caddy, `api`, `worker`, `db` PostgreSQL)이다 (WA-34). 운영 Script는 배포 Script와 같은 규칙(`--env env.test|env.stage|env.pub`, 종료 코드, ssh 별칭, Secret은 표준 입력, Compose v1/v2 자동 판별)을 쓴다.
2. 감시는 **Host Cron**(5분 점검, 15분 보안 감시, 매일 Backup·일일 보고)과 **Host 밖 외부 확인**(공개 `/health`, 인증서)으로 한다. 경보는 메일 1명 (Operator).
3. Backup은 매일 03:30 Database(`pg_dump`) + Meal Photo(7일 전체 + 증분)를 **age 공개 Key로 암호화**해 14일 보관한다. 개인 Key는 Offline. RPO 24시간, RTO 4시간 (WA-35).
4. 복원은 개발 PC에서 복호화해 ssh 표준 입력으로 보내고, **서비스를 열기 전에** Backup 이후 삭제된 Account를 다시 삭제한다 (WA-40).
5. Schema 변경은 Expand/Contract 규칙, 직전 Backup(`pre-migrate`), 확인 지점을 거쳐 `migrate.sh`로 적용한 뒤 배포한다.

## 2. 운영 구성

```mermaid
flowchart LR
    subgraph pc["개발 PC (Operator)"]
        ops["src/script/operation/*.sh<br/>--env env.test / stage / pub"]
        loc["src/.ops-log/ (운영 기록 사본)<br/>~/bapsimlog-backups/ (Backup 사본)"]
        key["Backup 개인 Key<br/>(Offline 매체)"]
        ext["external-check.sh<br/>(작업 스케줄러 5분)"]
    end
    subgraph host["배포 대상 Host (Test / Stage / Pub)"]
        hops["bin/host-ops.sh<br/>ops.env, ops/backup-recipient.pub"]
        cron["Cron : healthcheck · security-report · backup · cleanup"]
        subgraph compose["Compose Project bapsimlog"]
            edge["edge"] --> api["api"]
            worker["worker"]
            api --> db[("db")]
            worker --> db
        end
        data[("data/pgdata<br/>data/meal-photos<br/>data/edge-data")]
        bk[("OPS_BACKUP_DIR<br/>*.age, 14일")]
        logs["logs/ operations.jsonl<br/>alerts.log, ops-cron.log"]
    end
    off[("Host 밖 저장소<br/>OPS_BACKUP_OFFSITE (TBD)")]
    mail["Operator 메일"]
    ops -->|ssh 별칭, 표준 입력| hops
    cron --> hops
    hops -->|docker exec / compose| compose
    hops --> bk
    hops --> logs
    bk -->|scp + SHA-256| off
    bk -->|backup.sh --pull| loc
    key -.->|restore.sh 복호화 Stream| ops
    hops -->|admin send-alert| api
    api -->|SMTP| mail
    ext -->|HTTPS /health| edge
```

## 3. 문서 읽는 순서

| 순서 | 문서 | 내용 |
|---|---|---|
| 1 | [variables.md](variables.md) | 운영 변수, env [운영] 영역, `operation.conf`, Host 추가 파일 |
| 2 | [service-catalog.md](service-catalog.md) | 서비스·의존 관계·Port·Volume·Health·재시작 정책·기동 순서 |
| 3 | [runbook-start-stop.md](runbook-start-stop.md) | **Runbook** : 상태 확인, 기동, 중지, 재시작, 재부팅 후 복구 |
| 4 | [runbook-config-change.md](runbook-config-change.md) | **Runbook** : 설정 변경 (Application / 운영) |
| 5 | [runbook-schema-migration.md](runbook-schema-migration.md) | **Runbook** : 운영 Database Schema 변경 |
| 6 | [monitoring.md](monitoring.md) | 감시 항목·기준값·경보·외부 확인·가용성 |
| 7 | [logging.md](logging.md) | Log 종류·위치·조회·회전·민감정보 확인 |
| 8 | [backup-restore.md](backup-restore.md) | **Runbook** : Backup, 복원, Host 상실 복구, 복원 훈련 |
| 9 | [incident-response.md](incident-response.md) | 장애 등급, 대응 흐름, 증상별 Playbook |
| 10 | [security-operations.md](security-operations.md) | 계정, Secret·인증서 교체, 감사 검토, 보안 경보, 유출 통지 |
| 11 | [maintenance.md](maintenance.md) | 정기 점검 절차, 취약점·OS 갱신 |
| 12 | [capacity.md](capacity.md) | 자원 기준, 데이터 증가 추정, 증설 판단 |
| 13 | [checklist.md](checklist.md) | 일일·주간·월간·분기 Checklist |
| 14 | [open-questions.md](open-questions.md) | 결정되지 않은 사항, Handover |

처음 Host를 운영에 넣을 때 : [docs/deploy/first-time-setup.md](../deploy/first-time-setup.md) → [runbook-schema-migration.md](runbook-schema-migration.md) 4.1 (최초 Schema) → [docs/deploy/release-runbook.md](../deploy/release-runbook.md) → [backup-restore.md](backup-restore.md) 3.1 → [monitoring.md](monitoring.md) 6절.

## 4. 자주 쓰는 명령

```bash
ENV_FILE=env.test; OPS=./src/script/operation        # Agent는 env.test만. stage·pub은 사용자

$OPS/status.sh      --env "$ENV_FILE"                   # 상태 (버전, 서비스, 자원, Disk, Revision, 최근 Backup)
$OPS/healthcheck.sh --env "$ENV_FILE" --quiet           # 감시 항목 중 경고·위험만
$OPS/logs.sh        --env "$ENV_FILE" --service api --since 30m --errors
$OPS/restart.sh     --env "$ENV_FILE" --service worker  # 서비스 재시작 (확인 지점)
$OPS/backup.sh      --env "$ENV_FILE" --label manual    # 수동 Backup
$OPS/backup.sh      --env "$ENV_FILE" --pull latest     # 개발 PC로 Backup 사본
$OPS/migrate.sh     --env "$ENV_FILE" --status          # Migration Revision
$OPS/ops.sh         --env "$ENV_FILE" security-report   # 보안 감시 결과
$OPS/external-check.sh --env "$ENV_FILE"                # Host 밖에서 /health·인증서
```

- 모든 Script : `--help`, `--dry-run`(실행할 명령만 출력), `--yes`(비대화형 확인), `--confirm-env <환경>`(stage·pub 비대화형 필수).
- 종료 코드 : 0 성공 / 1 사전 확인 / 2 패키지·Backup 무결성 / 3 전달 / 4 확인·점검 실패 / 5 환경 선택 / 7 상태 충돌 / 8 확인 지점 중단 / 9 사용법.

## 5. 기록

| 기록 | 위치 | 남기는 방법 |
|---|---|---|
| 운영 작업 (AUDIT-OPS) | Host `logs/operations.jsonl` + 개발 PC `src/.ops-log/operations-<환경>.jsonl` | Script 자동. 수동 작업은 `ops.sh record <action> "<내용>"` |
| 배포·설정 | Host `logs/deploy-history.tsv`, `config-changes.tsv` | 배포 Script 자동 |
| 경보 | Host `logs/alerts.log` | 자동 |
| 가용성 | 개발 PC `src/.ops-log/availability-<환경>.tsv` | `external-check.sh --record` |

`src/.ops-log/`는 `.gitignore` 대상이다 (환경 기록, Secret 없음).

## 6. Script 목록 (`src/script/operation/`)

| Script | 역할 | 서비스·데이터 영향 |
|---|---|---|
| `status.sh` | 버전, 잠금, 서비스 상태·Health·재시작 수, 자원, Disk, Database·사진 용량, Revision, 최근 Backup. `--check` 운영 준비 점검 | 없음 |
| `start.sh` / `stop.sh` / `restart.sh` | 전체 또는 `--service` 기동·중지·재시작, `stop.sh --down` | 중단 (확인 지점) |
| `logs.sh` | 서비스별 Log (`--since`, `--until`, `--tail`, `--errors`, `--grep`) | 없음 |
| `healthcheck.sh` | [monitoring.md](monitoring.md) 2절 항목 점검, 기준 초과 출력 | 없음 |
| `backup.sh` | Backup 실행·성공 확인, `--list`, `--verify`, `--pull`, `--prune` | 없음 (`--prune`은 삭제, 확인 지점) |
| `restore.sh` | 지정 Backup 복원 + 재삭제 | **중단·데이터 변경** (확인 지점) |
| `migrate.sh` | Revision 확인, 직전 Backup 후 Migration 적용, `--initial`, `--downgrade` | **데이터 변경** (확인 지점) |
| `cleanup.sh` | 오래된 Backup·Image·운영 Log 정리 | 없음 (삭제, 확인 지점) |
| `ops.sh` | 보안 감시, Audit 조회, Session 무효화, Cleanup Task, 개인 데이터 조회, 사진 대조, 기록, 경보 시험, Database 비밀번호 변경 | 하위 명령별 |
| `schedule.sh` | Host Cron 등록·삭제·조회 | 없음 |
| `external-check.sh` | Host 밖 공개 Health·인증서 확인, 가용성 기록·월 보고 | 없음 |
| `operation.conf` | 기준값·주기 (환경 공통) | - |
| `lib/ops-common.sh` | 공통 함수 (`src/deploy/lib/common.sh` 사용) | - |
| `remote/host-ops.sh` | Host 쪽 실행 Script (운영 Script가 `bin/`에 설치, Cron도 사용) | - |
