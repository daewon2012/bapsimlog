# Log

- 작성 : TASK-00000012 (2026-12-12)
- 입력 : [monitoring-design.md](../architecture/security/monitoring-design.md) 1·2절, observability-architecture.md, NFR-OBS-001 ~ 005, CTRL-LOG-001 ~ 008
- Script : `src/script/operation/logs.sh` (조회), `ops.sh audit-query` (Audit), `cleanup.sh --logs` (회전)

## 1. Log 종류와 위치

| 종류 | 생성 | 위치 | 형식 | 회전·보관 | 조회 |
|---|---|---|---|---|---|
| Application Log (api, worker) | backend structlog (`request_id`, Job ID, 이벤트 이름) | Container stdout → Docker `json-file` | JSON 한 줄 | **10MB × 5 파일 (Container당 최대 50MB)**, Container 재생성 시 삭제 | `logs.sh --service api` |
| 접근 Log (edge) | Caddy access log (method, path, status, duration, `X-Request-Id`) | 같음 | JSON | 같음 | `logs.sh --service edge` |
| Database Log (db) | PostgreSQL (`ERROR`, `FATAL`, 접속 실패) | 같음 | Text | 같음 | `logs.sh --service db` |
| 외부 호출 기록 (`external_call`) | backend Application Log (AI·메일·SNS 호출 결과·시간) | Application Log | JSON | 같음 | `logs.sh --grep external_call` |
| Audit 기록 (AUDIT-AUTH·AUTHZ·USER·SEC) | backend → `platform.audit` Table | Database | Table 행 | **1년** (정리 함수가 1년 초과 행만 삭제) | `ops.sh audit-query` |
| 운영 기록 (AUDIT-OPS) | 배포·운영 Script 자동 + `ops.sh record` | Host `{DEPLOY_DIR}/logs/operations.jsonl` + 개발 PC `src/.ops-log/operations-<환경>.jsonl` | JSON 한 줄 (시각, 환경, 작업자, RUN_ID, action, result, detail) | **1년** (`OPS_LOG_RETENTION_DAYS`) | 3.4절 |
| 배포 기록 | 배포 Script | Host `logs/deploy-history.tsv`, `logs/config-changes.tsv` | TSV | 1년 | [docs/deploy/](../deploy/README.md) |
| 경보 기록 | `host-ops.sh` 경보 | Host `logs/alerts.log` | TSV (시각, 환경, 제목, 본문) | 10MB 넘으면 회전 1개 (`cleanup --logs`) | `ssh` 후 `tail` (3.4절) |
| Cron 실행 Log | Cron (healthcheck, backup 등) | Host `logs/ops-cron.log` | Text | 10MB 넘으면 회전 1개 | 3.4절 |
| Host 접속 기록 (AUDIT-OPS-003) | Host `sshd` | `/var/log/auth.log` (journald) | OS 형식 | OS logrotate (기본 4주) | 3.5절 |
| 가용성 기록 | `external-check.sh --record` | 개발 PC `src/.ops-log/availability-<환경>.tsv` | TSV | 1년 (월 보고 후 정리) | `external-check.sh --report` |

- Log 보관 기간 결정 : Container Log는 **크기 기준**(Container당 50MB)으로 둔다. 요청량이 적은 초기에는 수 주 분량이 남고, 요청이 늘면 짧아진다. monitoring-design.md의 "상한 90일 권장"을 넘지 않으며, 보안 증빙은 Container Log가 아니라 Audit(1년)이 맡는다 (OQ-OPS-010). Container Log를 더 오래 남겨야 하면 `compose.yaml`의 `max-file`을 늘리고 [capacity.md](capacity.md) Disk 기준을 다시 계산한다.
- monitoring-design.md 1절의 "서비스별 50MB × 10"은 배포 설계(`compose.yaml` : `max-size: 10m`, `max-file: 5`)에서 50MB로 정해졌다. 이 문서는 배포 설정을 따른다.

## 2. Correlation

모든 기록에 `request_id`(`X-Request-Id`) 또는 Job ID가 있다. 오류 응답의 `errorId` → edge 접근 Log → api Log → Audit 순서로 같은 ID를 검색한다.

```mermaid
flowchart LR
    app["App 오류 화면 errorId"] --> edge["edge 접근 Log<br/>logs.sh --service edge --grep <ID>"]
    edge --> api["api Log<br/>logs.sh --service api --grep <ID>"]
    api --> audit["Audit<br/>ops.sh audit-query (request_id)"]
    api --> job["worker Log (Job ID)<br/>logs.sh --service worker --grep <JobID>"]
```

## 3. 조회 방법

Shell : 개발 PC Git Bash, 저장소 루트, `ENV_FILE`·`OPS`는 [runbook-start-stop.md](runbook-start-stop.md) Step 0과 같다. `--since`는 `30m`, `2h`, `2026-12-12T09:00:00`(Host 시각) 형식이다. 생략하면 최근 1시간.

### 3.1 서비스별 최근 Log

| 목적 | 명령 | 예상 결과 |
|---|---|---|
| 서비스 하나 최근 30분 | `$OPS/logs.sh --env "$ENV_FILE" --service api --since 30m` | `api` 접두어 + 시각 + JSON 한 줄 |
| 마지막 200줄 | `$OPS/logs.sh --env "$ENV_FILE" --service worker --tail 200` | 같음 |
| 시간 범위 | `$OPS/logs.sh --env "$ENV_FILE" --service edge --since 2026-12-12T09:00:00 --until 2026-12-12T10:00:00` | 해당 시간대 접근 Log |
| 전체 서비스 | `$OPS/logs.sh --env "$ENV_FILE" --since 15m` | edge, api, worker, db 순서 |

### 3.2 오류만

```bash
$OPS/logs.sh --env "$ENV_FILE" --since 2h --errors
```

- 대상 : `"level": "error"|"critical"`, `Traceback`, 접근 Log `"status": 5xx`, PostgreSQL `ERROR`·`FATAL`·`PANIC`
- 판정 기준 : 15분에 10건 이상이면 `healthcheck`의 `logs.errors` 경고와 같은 기준. 같은 오류가 반복되면 [incident-response.md](incident-response.md)

### 3.3 ID·이벤트 검색

| 찾을 것 | 명령 |
|---|---|
| 오류 응답 `errorId`, `X-Request-Id` | `$OPS/logs.sh --env "$ENV_FILE" --since 24h --grep <ID>` |
| 외부 호출 실패 (AI, 메일, SNS) | `$OPS/logs.sh --env "$ENV_FILE" --service api --since 2h --grep external_call` |
| 주기 작업 실행 | `$OPS/logs.sh --env "$ENV_FILE" --service worker --since 24h --grep job_run` |
| Audit 기록 실패 (MON-16) | `$OPS/logs.sh --env "$ENV_FILE" --since 24h --grep audit_write_failed` |

### 3.4 운영 기록·경보·Cron Log

| 목적 | 실행 위치 | 명령 |
|---|---|---|
| 개발 PC 운영 기록 (최근 20건) | 개발 PC | `tail -n 20 src/.ops-log/operations-test.jsonl` |
| Host 운영 기록 | 개발 PC (SSH) | `ssh -F src/config/ssh_config <DEPLOY_HOST 별칭> 'tail -n 50 <DEPLOY_DIR>/logs/operations.jsonl'` |
| 경보 기록 | 같음 | `... 'tail -n 50 <DEPLOY_DIR>/logs/alerts.log'` |
| Cron 실행 결과 | 같음 | `... 'tail -n 100 <DEPLOY_DIR>/logs/ops-cron.log'` |
| Host·개발 PC 기록 대조 (MON-11) | 개발 PC | 두 파일의 같은 기간 `run_id` 목록 비교 — Host에만 있는 운영 작업이 있으면 [security-operations.md](security-operations.md) 5절 MON-11 |

### 3.5 Audit·Host 접속 기록

| 목적 | 명령 | 비고 |
|---|---|---|
| 기간별 Audit | `$OPS/ops.sh --env "$ENV_FILE" audit-query --from 2026-12-01T00:00:00Z --to 2026-12-02T00:00:00Z` | 결과에 Email 원문 없음 (Keyed Hash) |
| 특정 Event | `... audit-query --from <ISO> --to <ISO> --event-id AUDIT-AUTH-006` | 다음 Page는 `--cursor` |
| 특정 Actor | `... audit-query --from <ISO> --to <ISO> --actor-id <ACCOUNT_ID>` | - |
| Host SSH 접속 | Host : `sudo journalctl -u ssh --since "-7 days" \| grep -E "Accepted\|Failed"` | 월간 검토 ([security-operations.md](security-operations.md) 4절) |

## 4. 회전·정리

| 대상 | 방법 | 주기 | 영향 |
|---|---|---|---|
| Container Log | Docker `json-file` 자동 회전 (`max-size: 10m`, `max-file: 5`) | 자동 | 없음 |
| `alerts.log`, `ops-cron.log` | `cleanup.sh --logs` (10MB 넘으면 `.1`로 회전, 이전 `.1` 덮어씀) | 주 1회 Cron (`CRON_CLEANUP`) | 없음 |
| 경보 억제 상태 파일 (`logs/.state`) | `cleanup.sh --logs` (2일 지난 파일) | 주 1회 | 없음 |
| `operations.jsonl`, `deploy-history.tsv` | **자동 삭제하지 않는다** (Append 전용, 1년 보관). 1년이 지난 줄은 연 1회 Operator가 개발 PC 사본을 보관 위치로 옮긴 뒤 정리 ([maintenance.md](maintenance.md) 연간) | 연 1회 | 없음 |
| Audit (`platform.audit`) | worker 주기 작업이 `platform.purge_expired_audit()` (1년 초과 행만) | 매일 | 없음 |
| Host OS Log | OS logrotate / journald 설정 (기본값 유지) | OS | 없음 |

- 운영 기록 변경 방지 : Host `operations.jsonl`에 `chattr +a`를 적용할 수 있다 (선택, OQ-OPS-014). 적용하면 연간 정리 때 `sudo chattr -a` 후 정리하고 다시 적용한다. 개발 PC 사본과 대조하는 것이 기본 방식이다.

## 5. 민감정보 확인

Log·운영 기록·경보 메일에는 Secret, Email 원문, 비밀번호, Token, 사진 내용, 식사 메모가 없어야 한다 (CTRL-LOG-004, CTRL-SECRET-005).

### Step 1. Log에서 금지 패턴을 검색한다

- 실행 위치: 개발 PC (SSH)
- 목적: Masking 누락을 찾는다 (월 1회, 배포 후 Stage에서 1회).
- 명령:
  ```bash
  $OPS/logs.sh --env "$ENV_FILE" --since 24h \
    | grep -Eci '[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}|authorization: *bearer|"password"|refresh_token"?: *"[^*]|sk-[A-Za-z0-9]{16,}|-----BEGIN' || true
  ```
- 예상 결과: `0`
- 판정 기준: 1 이상이면 실패. 같은 명령을 `| grep -Ei ... | cut -c1-120`로 바꿔 **위치만** 확인하고 값은 기록·공유하지 않는다
- 실패 시: 해당 Log를 만든 코드의 Masking 수정 TASK 등록 → 보안 사고 여부 판단 ([security-operations.md](security-operations.md) 7절). Container Log는 `restart.sh`로 Container를 재생성해도 남으므로 노출된 Secret은 교체한다 ([security-operations.md](security-operations.md) 2절)

### Step 2. 운영 기록·경보 기록을 확인한다

- 실행 위치: 개발 PC
- 명령:
  ```bash
  grep -Eci '@[A-Za-z0-9.-]+\.[A-Za-z]{2,}|password=|PASSWORD=|BEGIN .*PRIVATE' src/.ops-log/operations-*.jsonl || true
  ```
- 예상 결과: 파일마다 `0`
- 판정 기준: 운영 Script는 Secret 값을 기록하지 않는다 (`set-db-password`도 Role 이름만). 1 이상이면 실패
- 실패 시: 해당 줄을 기록한 Script 수정 TASK, 노출 값 교체
