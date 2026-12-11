# 운영 변수 정의

- 작성 : TASK-00000012 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/operation.md` 3절
- 공통 변수(`ENV_FILE`, `DEPLOY_ENV`, `DEPLOY_HOST`, `DEPLOY_DIR`, `IMAGE_PLATFORM`, `APP_NAME`, `APP_VERSION`, `BACKEND_IMAGE`, `KEEP_RELEASES`, `HEALTH_TIMEOUT_SECONDS`, `APP_UID`, `RUN_ID` 등)는 [docs/deploy/variables.md](../deploy/variables.md)를 그대로 사용한다. 이 문서는 **운영에만 필요한 변수**를 정의한다.
- 실제 Host 주소·계정·Secret 값은 적지 않는다. Host는 SSH 별칭(`DEPLOY_HOST`)으로만 참조한다.

## 1. 환경 선택

운영 Script(`src/script/operation/*.sh`)는 배포 Script와 **같은 규칙**으로 `--env <env 파일>`을 필수로 받는다 (`src/deploy/lib/common.sh`를 그대로 사용).

| 지정 | 대상 | 확인 |
|---|---|---|
| `--env env.test` | Test Host | 대상 출력 후 진행 (Agent·사용자) |
| `--env env.stage` | Stage Host | 환경 이름 직접 입력 또는 `--yes --confirm-env stage` (사용자) |
| `--env env.pub` | Pub Host (운영) | 환경 이름 직접 입력 또는 `--yes --confirm-env pub` (사용자) |
| 생략, `env.sandbox`, `env.example`, `*.local`, 필수 값 빈 칸 | - | 즉시 중단 (종료 코드 5) |

- Agent는 `env.test`만 사용한다. `env.stage`, `env.pub` 운영 작업은 사용자가 수행한다 (AGENTS.md).
- 서비스·데이터에 영향을 주는 Script(`stop`, `restart`, `restore`, `migrate`, `cleanup`, `backup --prune`, `ops.sh` 변경 명령, `schedule.sh --install/--remove`)는 확인 지점이 있고, 비대화형 실행은 `--yes`가 없으면 중단한다 (종료 코드 8).

## 2. env 파일 [운영] 영역 (`src/env.test`, `env.stage`, `env.pub`)

`OPS_`로 시작하는 Key는 운영 Script 전용이다. `release.sh`는 Host `.env`에 넣지 않고(`render_app_env`가 제외), 운영 Script가 Host `{DEPLOY_DIR}/ops.env`로 보낸다. Secret을 넣지 않는다.

| 변수 | 의미 | 예 / 기본 | 사용자 입력 | 근거 |
|---|---|---|---|---|
| `OPS_BACKUP_DIR` | Host Backup 디렉터리 (운영 데이터 `{DEPLOY_DIR}/data` 밖, 가능하면 다른 Disk) | `/var/backups/bapsimlog` | 다른 Disk가 있으면 그 경로 | NFR-BACKUP-003 |
| `OPS_BACKUP_PHOTOS` | Meal Photo Backup 포함 | `yes` (Q-80 가정) | Q-80 답변 | NFR-BACKUP-002, SEC-BACKUP-006 |
| `OPS_BACKUP_OFFSITE` | Host 밖 Backup 복사 위치 `<SSH 별칭>:<절대 경로>` (Host의 `~/.ssh/config` 별칭) | 비움 → 개발 PC Pull로 보관 | **채움 (WA-56 TBD)** | SEC-BACKUP-002 |
| `OPS_BACKUP_RECIPIENT_FILE` | Backup 암호화 age **공개 Key** 파일 (`src/` 기준) | `config/backup-recipient.<환경>.pub` | Key 생성 후 파일 배치 ([backup-restore.md](backup-restore.md) 3.1) | SEC-SECRET-011 |
| `OPS_ALERT_MAIL_TO` | 경보 메일 수신 주소 (monitoring-design.md의 `ALERT_MAIL_TO`) | 비움 → `logs/alerts.log`에만 기록 | **채움** | CTRL-LOG-007 |
| `OPS_LOCAL_BACKUP_DIR` | 개발 PC Backup 사본 위치 (저장소 밖) | 비움 → `~/bapsimlog-backups/<환경>` | 선택 | data-protection-design.md 9절 |
| `DB_OPS_READONLY_ROLE` | 운영 조회 계정 Role 이름 ([Application] 영역, Migration `0007` 조건) | `ops_readonly` | - | WA-74, SI-17 |

## 3. 운영 공통 설정 (`src/script/operation/operation.conf`)

환경과 무관한 값이다. 바꾸면 다음 운영 Script 실행 때 Host `ops.env`에 반영되고, Cron 주기를 바꾸면 `schedule.sh --install`을 다시 실행한다.

| 변수 | 값 | 의미 | 근거 |
|---|---|---|---|
| `BACKUP_RETENTION_DAYS` | 14 | Backup 보관 일수 | WA-35, NFR-BACKUP-001 |
| `BACKUP_PHOTOS_FULL_DAYS` | 7 | Meal Photo 전체 Backup 간격 (그 사이 증분) | [backup-restore.md](backup-restore.md) 1절 |
| `BACKUP_MAX_AGE_HOURS` | 26 | 최근 Backup이 이보다 오래되면 위험 (MON-13) | WA-35 (하루 1회) |
| `BACKUP_MIN_DB_BYTES` | 1024 | 암호화 Dump 최소 크기 | - |
| `DISK_WARN_PCT` / `DISK_CRIT_PCT` | 70 / 80 | Disk 사용률 경고 / 위험 | MON-14, observability-architecture.md 5절 |
| `RESTART_WARN_PER_DAY` / `RESTART_CRIT_PER_DAY` | 1 / 3 | Container 하루 재시작 횟수 | 지침서 9절 예 |
| `HEALTH_SLOW_MS` | 1000 | 공개 Health 응답 지연 경고 | NFR-PERF-002 (p95 1초) |
| `ERROR_WINDOW_MINUTES` / `ERROR_WARN_COUNT` | 15 / 10 | 오류 Log 검사 창·경고 건수 | NFR-OBS-002 |
| `ERROR_5XX_WARN_PCT` | 5 | edge 5xx 비율 경고 (요청 20건 이상일 때) | observability-architecture.md 5절 |
| `CERT_WARN_DAYS` / `CERT_CRIT_DAYS` | 30 / 14 | TLS 인증서 남은 일수 | MON-12 |
| `LOCK_STALE_MINUTES` | 120 | 배포 잠금 장기 잔존 경고 | FR-OPS-007 |
| `ALERT_SUPPRESS_MINUTES` | 60 | 같은 경보 재통보 간격 | monitoring-design.md 4절 |
| `OPS_LOG_RETENTION_DAYS` | 365 | 운영 기록 보관 | monitoring-design.md 1절 |
| `CRON_HEALTHCHECK` | `*/5 * * * *` | 점검 + 위험 경보 | MON-14, MON-17 보조 |
| `CRON_SECURITY_REPORT` | `*/15 * * * *` | 보안 감시 경보 | monitoring-design.md 4절 |
| `CRON_DAILY_REPORT` | `0 9 * * *` | 일일 보고 메일 | 같음 |
| `CRON_BACKUP` | `30 3 * * *` | 매일 Backup (사용량 적은 시각) | WA-35 |
| `CRON_CLEANUP` | `0 4 * * 0` | 주간 정리 | maintenance.md |

## 4. Runbook Shell 변수 (개발 PC Git Bash, 저장소 루트)

| 변수 | 의미 | 정하는 곳 |
|---|---|---|
| `ENV_FILE` | 대상 env 파일 (`env.test` / `env.stage` / `env.pub`) | 각 Runbook Step 0 |
| `OPS` | 운영 Script 디렉터리 `./src/script/operation` | 각 Runbook Step 0 |
| `APP_VERSION` | 배포·Migration 대상 버전 | [runbook-schema-migration.md](runbook-schema-migration.md) Step 0 |
| `BACKUP_ID` | Backup 식별자 `YYYYMMDDTHHMMSSZ-<label>` (UTC, label = `daily`·`manual`·`pre-migrate`·`pre-restore`) | `backup.sh --list` 결과 |
| `AGE_IDENTITY` | Backup 복호화 **개인 Key 파일 경로** (Offline 매체를 연결했을 때만 존재, 내용은 출력하지 않는다) | [backup-restore.md](backup-restore.md) 4.2 Step 0 |

## 5. Host 파일 (배포 디렉터리 구조에 추가되는 것)

[docs/deploy/environment.md](../deploy/environment.md) 4절 구조에 다음이 추가된다.

```text
{DEPLOY_DIR}/
├── bin/host-ops.sh              # 운영 Script가 매번 갱신 (Cron도 이 사본 실행)
├── ops.env                      # 운영 설정 (operation.conf + OPS_* 영역, Secret 없음, 640)
├── ops/backup-recipient.pub     # Backup 암호화 공개 Key (개인 Key는 Host에 두지 않는다)
├── restore/{RUN_ID}/            # 복원 중에만 존재 (삭제 Account ID 목록, 600) — 완료 시 삭제
└── logs/
    ├── operations.jsonl         # 운영 기록 (AUDIT-OPS-001 ~ 007, Append)
    ├── ops-cron.log             # Cron 실행 출력 (10MB 회전)
    ├── alerts.log               # 발생한 경보 (10MB 회전)
    └── alert-state/             # 경보 재통보 억제·재시작 기준 상태 파일
{OPS_BACKUP_DIR}/                # 700, 배포 계정 소유
└── {BACKUP_ID}/
    ├── db.dump.age              # pg_dump custom → age 암호화
    ├── photos.tar.age           # (OPS_BACKUP_PHOTOS=yes) 전체 또는 증분
    ├── manifest.txt             # BackupId, Label, Env, CreatedAt, AppVersion, MigrationRevision, Includes, PhotosMode·Base·Since
    ├── sha256sums.txt
    └── status                   # Result=OK, Offsite=OK|FAILED|PENDING|NONE
```

## 6. 개발 PC 파일

| 경로 | 내용 | Git |
|---|---|---|
| `src/.ops-log/operations-<환경>.jsonl` | 운영 기록 개발 PC 사본 (monitoring-design.md 1절) | 제외 (`.gitignore`) |
| `src/.ops-log/availability-<환경>.tsv` | `external-check.sh --record` 결과 (월 가용성 계산) | 제외 |
| `src/config/backup-recipient.<환경>.pub` | age 공개 Key (공개해도 되는 값) | 포함 가능 |
| `{OPS_LOCAL_BACKUP_DIR}/{BACKUP_ID}/` | 암호화된 Backup 사본 | 저장소 밖 |
| 개인 Key `*.agekey` | Offline 매체에만. 개발 PC Disk에 상시 두지 않는다 | 제외 (`.gitignore *.agekey`) |

## 7. Database 계정 (WA-74)

| 계정 | env Key | 사용 | 운영 Script에서의 사용 |
|---|---|---|---|
| `migration_owner` | `DB_MIGRATION_USER` (= `POSTGRES_USER`) | `migrate`, `db` 초기화 | Host `db` Container 안 local 접속으로 `pg_dump`·`pg_restore`·Revision 조회 (비밀번호 불필요, Docker 권한 = Operator) |
| `app_rw` | `DB_USER` | `api`, `worker` | backend 관리 명령(`python -m bapsimlog.main.admin`)이 `api` Container 안에서 사용 |
| `ops_readonly` | `DB_OPS_READONLY_ROLE` | 운영 조회 (SI-17) | 관리 명령이 동작하지 않을 때의 진단 조회 (`psql -U ops_readonly`, [incident-response.md](incident-response.md) 6절). 비밀번호(SI-17)는 Host 밖 원격 조회를 도입할 때만 필요 |
