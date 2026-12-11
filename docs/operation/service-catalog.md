# 서비스 목록 (Service Catalog)

- 작성 : TASK-00000012 (2026-12-12)
- 지침서 : operation.md 7절
- 입력 : `src/deploy/compose.yaml`, `src/deploy/compose.migrate.yaml`, [deployment-architecture.md](../architecture/deployment-architecture.md), [docs/deploy/configuration.md](../deploy/configuration.md) 1절
- Compose Project 이름 `bapsimlog`(`APP_NAME`), 명령은 항상 `-p bapsimlog -f compose.yaml` (v2 `docker compose`가 없으면 v1 `docker-compose`, WA-04).

## 1. 서비스

| 서비스 | 역할 | Image | 의존 서비스 | 내부 Port | 외부 노출 | Volume (영속 데이터) | Health Check | 재시작 정책 |
|---|---|---|---|---|---|---|---|---|
| `edge` | TLS 종료, Routing, HTTP→HTTPS 308, 접근 Log | `caddy:2.11.9-alpine` (`EDGE_IMAGE`) | `api` (healthy) | 8080 / 8443 (Host 80 / 443 게시) | **Y** (유일) | `data/edge-data`(인증서·ACME 계정), `data/edge-config` | Caddy Admin `127.0.0.1:2019/config/` (15초, 5회) | `unless-stopped` |
| `api` | backend REST API (Uvicorn, Worker 2) | `bapsimlog-backend:{APP_VERSION}` | `db` (healthy) | 8000 | N | `data/meal-photos` | `GET 127.0.0.1:8000/health` (10초, 6회, 시작 20초) | `unless-stopped` |
| `worker` | 주기 작업·Background Job (정리, Account Deletion, 예약 회수) | 같은 Image, `python -m bapsimlog.main.worker` | `db` (healthy) | 없음 | N | `data/meal-photos` | `python -m bapsimlog.main.health --worker` : Heartbeat 파일(`/tmp`, 180초 이내) (30초, 3회) | `unless-stopped` |
| `db` | PostgreSQL 18.7 | `postgres:18.7-trixie` (`DB_IMAGE`) | 없음 | 5432 (`back` Network만) | N | `data/pgdata` | `pg_isready` (10초, 10회, 시작 30초) | `unless-stopped` |
| `migrate` | Schema 변경 1회 실행 (Alembic, `migration_owner`) | backend Image (대상 버전) | `db` (실행 중이어야 함, `--no-deps`) | 없음 | N | 없음 | 종료 코드 0 | 없음 (`run --rm`) — [runbook-schema-migration.md](runbook-schema-migration.md)에서만 |

- Network : `front`(edge·api·worker, Outbound 가능, Subnet `FRONT_SUBNET`), `back`(api·worker·db, `internal: true`).
- 모든 Container Log : `json-file`, 10MB × 5 (Container당 최대 50MB, [logging.md](logging.md)).
- Docker 서비스는 부팅 시 자동 시작(`systemctl is-enabled docker` = `enabled`)이어야 Host 재부팅 후 자동 기동된다 (NFR-AVAIL-003).

## 2. 의존 관계와 기동·중지 순서

```mermaid
flowchart TB
    internet([User 기기 / Browser]) -->|HTTPS 443| edge
    subgraph host["배포 대상 Host — Compose Project bapsimlog"]
        edge["edge (Caddy)"] -->|depends_on healthy| api["api"]
        api -->|depends_on healthy| db[("db")]
        worker["worker"] -->|depends_on healthy| db
        migrate["migrate (1회 실행)"] -.->|run --no-deps| db
        api --- photos[("data/meal-photos")]
        worker --- photos
        db --- pg[("data/pgdata")]
        edge --- cert[("data/edge-data")]
    end
    api -->|Outbound| ext[[AI · SNS · Email]]
    worker -->|Outbound| ext
```

| 구분 | 순서 | 근거·방법 |
|---|---|---|
| 기동 | `db` → (`db` healthy) → `api`, `worker` → (`api` healthy) → `edge` | `depends_on: condition: service_healthy`. `start.sh` = `up -d --no-recreate` |
| 중지 | `edge` (외부 차단) → `api`, `worker` (진행 중 요청·Job 종료, SIGTERM 10초) → `db` | `stop.sh`가 이 순서로 `compose stop` |
| 서비스 1개 재시작 | 해당 서비스만 | `restart.sh --service <이름>`. `db` 재시작 중 api·worker 요청은 수 초 실패 |

## 3. 영속 데이터와 Backup 연결

| Host 경로 | 내용 | Backup | 복구 방법 |
|---|---|---|---|
| `data/pgdata` | Database (Account, Meal Record, Audit 등) | **매일** `pg_dump` 암호화 (`db.dump.age`, 14일) | [backup-restore.md](backup-restore.md) 4절 |
| `data/meal-photos` | Meal Photo 원본 (WA-16) | 주 1회 전체 + 매일 증분 (`photos.tar.age`, 14일) — Q-80 답변 전 포함 가정 | 같음 (사진 묶음) |
| `data/edge-data`, `data/edge-config` | TLS 인증서·ACME 계정 (SI-10) | 하지 않음 — Caddy가 자동 재발급 | [security-operations.md](security-operations.md) 3절 |
| `.env`, `compose*.yaml`, `edge/` | 설정 | 하지 않음 — 저장소의 env 파일과 Release Package로 재현 (NFR-RECOVERY-003) | `release.sh` |
| `secrets/*.secrets.env` | Secret | 하지 않음 — 원본은 개발 PC `env.<환경>.local` (Operator가 저장소 밖 Backup, SEC-SECRET-002 ⑤) | `release.sh --config-only` |
| `logs/` (deploy-history, operations.jsonl, config-changes) | 배포·운영 기록 (1년) | 개발 PC 사본 (`src/.ops-log/`) | - |

## 4. 운영 명령 대응

| 작업 | Script (`./src/script/operation/`) | Runbook |
|---|---|---|
| 상태 | `status.sh --env <파일> [--check]` | [runbook-start-stop.md](runbook-start-stop.md) 1절 |
| 기동 / 중지 / 재시작 | `start.sh`, `stop.sh`, `restart.sh` (`--service` 지정 가능) | 같음 2 ~ 5절 |
| Log | `logs.sh` | [logging.md](logging.md) |
| 점검 | `healthcheck.sh`, `external-check.sh` | [monitoring.md](monitoring.md) |
| Backup / 복원 | `backup.sh`, `restore.sh` | [backup-restore.md](backup-restore.md) |
| Schema 변경 | `migrate.sh` | [runbook-schema-migration.md](runbook-schema-migration.md) |
| 정리 | `cleanup.sh` (+ 배포 `src/deploy/cleanup.sh`) | [maintenance.md](maintenance.md) |
| 보안·관리 명령 | `ops.sh` | [security-operations.md](security-operations.md) |
| 자동 실행 등록 | `schedule.sh` | [monitoring.md](monitoring.md) 4절 |
