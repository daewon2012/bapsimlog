# 장애 대응 (Incident Response)

- 작성 : TASK-00000012 (2026-12-12)
- 입력 : WA-35 (가용성 99%, RTO 4시간), [monitoring-design.md](../architecture/security/monitoring-design.md) 6절, [docs/deploy/rollback-runbook.md](../deploy/rollback-runbook.md), [docs/deploy/troubleshooting.md](../deploy/troubleshooting.md)
- 대응자 : Operator 1명 (ASSUMPTION-SEC-016). 공유 대상은 User(App 안 공지·Store 공지)와, 개인정보 유출 시 관계 기관

Shell : 개발 PC Git Bash, 저장소 루트. `ENV_FILE`, `OPS`는 [runbook-start-stop.md](runbook-start-stop.md) Step 0.

## 1. 장애 등급

| 등급 | 기준 (수치) | 대응 시작 | 공유 대상 | 예 |
|---|---|---|---|---|
| Critical | 공개 `/health` 실패 5분 이상, 로그인·식사 기록 전체 불가, 데이터 손실·유출 가능성 | 즉시 (인지 후 15분 이내) | User 공지 (30분 이상 지속 시), 유출이면 7절 통지 | Host 응답 없음, db 손상, MON-03·MON-11 확정 |
| Major | 핵심 기능 일부 불가 (AI 분석, 사진 업로드, SNS 로그인 1종, 메일 발송), 5xx 비율 5% 이상 15분, 응답 1초 이상 지속 | 30분 이내 | User 공지 (2시간 이상 지속 시) | 외부 연동 장애, worker 중단 |
| Minor | 비핵심 기능 오류, 성능 저하(경고 수준), 경고 항목 (Disk 70%, 인증서 30일) | 업무 시간 내 (24시간 이내) | 없음 | `jobs.pending_delayed` 경고 |

- 월 허용 중단 : 약 7.2시간 (99%). Critical 1건이 2시간을 넘으면 그 달 남은 변경 작업(배포·Migration)을 줄인다.

## 2. 대응 흐름

```mermaid
flowchart TB
    detect[장애 감지<br/>경보 메일 / 외부 확인 / User 신고] --> grade[등급 판정 1절]
    grade --> rec0["기록 시작<br/>ops.sh record incident-start"]
    rec0 --> check["상태 확인<br/>status.sh, healthcheck.sh"]
    check --> sec{보안 경보·유출 의심?}
    sec -->|예| secops[security-operations.md 5·7절]
    sec -->|아니오| recent{최근 24시간 배포·설정 변경·Migration?}
    recent -->|예| rollback[되돌리기<br/>docs/deploy/rollback-runbook.md<br/>runbook-config-change.md Step 6]
    recent -->|아니오| playbook[증상별 Playbook 3절]
    rollback --> verify[확인 : healthcheck 위험 0, external-check OK]
    playbook --> verify
    secops --> verify
    verify -->|해결| record[사후 기록 5절]
    verify -->|미해결 1시간| escalate[복원 판단<br/>backup-restore.md 4.2 / 5절]
    escalate --> verify
```

- 최근 변경 확인 : `tail -n 5 src/.ops-log/operations-<환경>.jsonl`, `docs/deploy` 배포 기록(`logs/deploy-history.tsv`).
- 미해결 판단 : Critical이 1시간 안에 해결되지 않으면 Backup 복원 또는 새 Host 복구를 준비한다 (RTO 4시간 = 판단 1시간 + 복구 3시간).

## 3. 증상별 Playbook

## 서비스 기동 실패

- 증상: `container.<서비스>` CRIT (`exited`, `unhealthy`, 없음), `start.sh`·`release.sh` Health 대기 시간 초과(종료 코드 4)
- 확인 명령:
  ```bash
  $OPS/status.sh --env "$ENV_FILE"
  $OPS/logs.sh --env "$ENV_FILE" --service <서비스> --tail 200
  ```
- 가능한 원인과 조치:

  | 원인 (Log 단서) | 조치 |
  |---|---|
  | 설정 오류 (`ValidationError`, `missing setting`, Key 이름만 출력) | 직전 설정 변경이면 [runbook-config-change.md](runbook-config-change.md) Step 6 원복 |
  | 새 버전 결함 (배포 직후) | [docs/deploy/rollback-runbook.md](../deploy/rollback-runbook.md) |
  | Database 연결 실패 | [Database 접속 실패](#database-접속-실패) |
  | Schema 불일치 (`relation ... does not exist`, `alembic` Revision 오류) | `$OPS/migrate.sh --env "$ENV_FILE" --status` → [runbook-schema-migration.md](runbook-schema-migration.md) |
  | Disk 가득 참 (`No space left on device`) | [Disk 부족](#disk-부족) |
  | Port 충돌 (edge `address already in use`) | Host : `sudo ss -ltnp` 에서 `:80`·`:443` 사용 Process 확인 → 다른 Process 중지 (사용자 승인) |
  | Image 없음 (`No such image`) | `./src/deploy/transfer.sh`로 운영 버전 Image 재전달 ([docs/deploy/release-runbook.md](../deploy/release-runbook.md)) |
  | worker Heartbeat 오래됨 (`health --worker` 실패) | `$OPS/restart.sh --env "$ENV_FILE" --service worker` |
  | 원인 불명, 일시 오류 | `$OPS/restart.sh --env "$ENV_FILE" --service <서비스>` 1회 |

- 조치 후 확인: `$OPS/healthcheck.sh --env "$ENV_FILE" --quiet` 위험 0, `$OPS/external-check.sh --env "$ENV_FILE"` 종료 코드 0
- 해결되지 않으면: 30분 안에 원인을 못 찾으면 직전 버전으로 Rollback → 그래도 실패하면 Backup 복원 판단 ([backup-restore.md](backup-restore.md) 4.2)

## 반복 재시작

- 증상: `restart.<서비스>` WARN(하루 1회 이상) / CRIT(3회 이상), Container 상태 `restarting`
- 확인 명령:
  ```bash
  $OPS/logs.sh --env "$ENV_FILE" --service <서비스> --since 6h --errors
  ssh -F src/config/ssh_config <DEPLOY_HOST 별칭> 'docker ps -a --filter label=com.docker.compose.service=<서비스> -q | xargs -r docker inspect --format "{{.Name}} OOMKilled={{.State.OOMKilled}} ExitCode={{.State.ExitCode}}"'
  ```
- 가능한 원인과 조치:

  | 원인 | 단서 | 조치 |
  |---|---|---|
  | Memory 부족 (OOM) | `OOMKilled=true`, Exit Code 137 | [capacity.md](capacity.md) 2절 — `compose.yaml` Memory 상한 조정 TASK 또는 Host 증설. 임시로 `restart.sh` |
  | Health Check 실패 반복 | Exit Code 0/1, Log에 Health 시간 초과 | [응답 지연·시간 초과](#응답-지연시간-초과) |
  | 처리되지 않은 예외로 종료 | `Traceback` | errorId로 원인 확인 → 수정 배포 또는 Rollback |
  | 운영 기록 없는 재시작 | `security-report`의 MON-11 | [보안 경보](#보안-경보) |

- 조치 후 확인: 다음 24시간 `restart.<서비스>` 0
- 해결되지 않으면: 결함이면 직전 버전 Rollback, 자원이면 증설 결정 (사용자)

## 응답 지연·시간 초과

- 증상: `health.public` WARN (1000ms 이상), `edge.5xx` 5% 이상, App 시간 초과 신고, 외부 확인 응답 지연
- 확인 명령:
  ```bash
  $OPS/status.sh --env "$ENV_FILE"                       # CPU·Memory, database_size_mb
  $OPS/logs.sh --env "$ENV_FILE" --service edge --since 30m --errors
  $OPS/logs.sh --env "$ENV_FILE" --service api --since 30m --grep external_call
  ```
- 가능한 원인과 조치:

  | 원인 | 판정 | 조치 |
  |---|---|---|
  | CPU·Memory 포화 | `docker stats` CPU 90% 이상 또는 Memory 90% 이상 | 원인 요청 확인 (접근 Log 상위 경로·출처) → 남용이면 [security-operations.md](security-operations.md) 5절 출처 차단, 아니면 [capacity.md](capacity.md) |
  | 외부 AI 지연 | `external_call` ai 시간이 수 초 | [외부 연동 장애](#외부-연동-장애) |
  | 느린 Query | db Log `duration` (설정 시), 6절 진단 Query의 장시간 Query | 장시간 Query 확인 후 수정 TASK. 잠금 대기면 해당 Session 종료는 사용자 승인 후 |
  | Disk I/O (Backup 시간대 03:30) | 지연이 Backup 시간에만 | 경고만. 반복되면 `CRON_BACKUP` 시각 조정 |

- 조치 후 확인: `health.public` 1000ms 미만, `edge.5xx` 5% 미만이 30분 유지
- 해결되지 않으면: 사용량 급증이면 AI Cap 하향 등 기능 제한 ([security-operations.md](security-operations.md) 5절 MON-07), 지속되면 Major로 올리고 User 공지

## Database 접속 실패

- 증상: `health.database` CRIT, api Log `connection refused`·`password authentication failed`·`too many connections`, `container.db` 비정상
- 확인 명령:
  ```bash
  $OPS/status.sh --env "$ENV_FILE"
  $OPS/logs.sh --env "$ENV_FILE" --service db --since 1h --errors
  ```
- 가능한 원인과 조치:

  | 원인 | 단서 | 조치 |
  |---|---|---|
  | db Container 중지 | `container.db` `exited` | `$OPS/start.sh --env "$ENV_FILE" --service db` → Log 확인 |
  | 비밀번호 불일치 | `password authentication failed for user "app_rw"` | 직전 Secret 교체 확인 → [security-operations.md](security-operations.md) 2.2 Step 3 (Database 비밀번호와 Container Secret을 같은 값으로) |
  | 연결 수 초과 | `too many connections` | `$OPS/restart.sh --env "$ENV_FILE" --service api` → 반복되면 Pool 설정 수정 TASK |
  | Disk 가득 참 | `No space left on device`, `PANIC` | [Disk 부족](#disk-부족) |
  | 데이터 손상 | `invalid page`, `could not read block`, 기동 시 `PANIC` 반복 | **쓰기를 멈춘다** (`$OPS/stop.sh --env "$ENV_FILE" --service edge`) → Backup 복원 ([backup-restore.md](backup-restore.md) 4.2, `--skip-pre-backup` 필요할 수 있음) |

- 조치 후 확인: `health.database` OK, 로그인 1회
- 해결되지 않으면: 1시간 안에 접속이 돌아오지 않으면 Backup 복원

## Disk 부족

- 증상: `disk.deploy` 또는 `disk.backup` WARN 70% / CRIT 80% (MON-14), `No space left on device`
- 확인 명령:
  ```bash
  $OPS/status.sh --env "$ENV_FILE"          # disk, database_size_mb, meal_photos_mb
  ssh -F src/config/ssh_config <DEPLOY_HOST 별칭> 'df -h; sudo du -xsh /var/lib/docker <DEPLOY_DIR>/data/* <DEPLOY_DIR>/releases /var/backups/bapsimlog 2>/dev/null'
  ```
- 가능한 원인과 조치 (위에서부터 순서대로, 모두 서비스 영향 없음):

  | 원인 | 조치 |
  |---|---|
  | 오래된 Backup·중단된 `*.partial` | `$OPS/cleanup.sh --env "$ENV_FILE" --backups` |
  | 사용하지 않는 Image | `$OPS/cleanup.sh --env "$ENV_FILE" --images`, `./src/deploy/cleanup.sh --env "$ENV_FILE"` (오래된 Release) |
  | Cron·경보 Log | `$OPS/cleanup.sh --env "$ENV_FILE" --logs` |
  | 데이터 증가 (Meal Photo, Database) | [capacity.md](capacity.md) 3절 증설 판단. 임시로 `OPS_BACKUP_PHOTOS`를 그대로 두고 Backup 보관을 줄이지 않는다 (WA-35) |
  | Host OS Log | `sudo journalctl --vacuum-size=200M` |

- 조치 후 확인: Disk 70% 미만
- 해결되지 않으면: 90% 이상이면 Backup 실패·db 중단 위험 → Disk 증설 또는 Backup 디렉터리를 다른 Disk로 옮김 (`OPS_BACKUP_DIR` 변경, [runbook-config-change.md](runbook-config-change.md) 3절). Backup을 수동으로 지우는 것은 최근 1개를 남기고 사용자 승인 후

## 인증서 만료

- 증상: `tls.cert` WARN 30일 / CRIT 14일 (MON-12), 외부 확인 인증서 오류, App HTTPS 오류
- 확인 명령:
  ```bash
  $OPS/external-check.sh --env "$ENV_FILE"
  $OPS/logs.sh --env "$ENV_FILE" --service edge --since 24h --grep acme   # 다음으로 --grep certificate
  ```
- 가능한 원인과 조치: [security-operations.md](security-operations.md) 3절 (갱신 실패 원인 표)
- 조치 후 확인: 인증서 남은 일수 60일 이상
- 해결되지 않으면: 만료 3일 전까지 갱신되지 않으면 User 공지 준비, DNS·방화벽(80/443) 확인을 사용자에게 요청

## 외부 연동 장애

- 증상: `external_call` 실패 증가, AI 분석 실패 신고, 메일 미도착(인증 메일·경보 메일), SNS 로그인 실패 (MON-02, MON-06)
- 확인 명령:
  ```bash
  $OPS/logs.sh --env "$ENV_FILE" --service api --since 1h --grep external_call
  $OPS/ops.sh --env "$ENV_FILE" ai-usage --from <오늘> --to <오늘>
  ```
- 가능한 원인과 조치:

  | 대상 | 단서 | 조치 |
  |---|---|---|
  | AI 제공자 | `external_call` ai `timeout`·`5xx`·`429` | 제공자 상태 확인. App은 수동 입력으로 계속 가능 (기능 저하, Major) — 대기. `429`·Cap 도달이면 [security-operations.md](security-operations.md) 5절 MON-07 |
  | 인증·Key 오류 | `401`·`403` | Key 만료·폐기 확인 → [security-operations.md](security-operations.md) 2절 교체 |
  | 메일 (SMTP) | `external_call` mail 실패, `alert-test` 미수신 | 제공자 상태·발송 한도 확인 → Credential 교체 필요 시 2절. 경보 메일도 끊기므로 [checklist.md](checklist.md) 일일 `alerts.log` 직접 확인 |
  | SNS (Kakao, Apple, Google) | 로그인 검증 실패 증가 | 제공자 Console에서 App 설정·Key 상태 확인 |

- 조치 후 확인: `external_call` 성공 비율이 평소 수준 (1시간 실패 10건 미만)
- 해결되지 않으면: 제공자 장애면 기록 후 대기, 2시간 이상이면 App 안 공지

## Backup 실패

- 증상: `BACKUP_FAILED` 경보 메일 (MON-13), `backup.latest` CRIT (26시간 이상·실패), `backup.offsite` CRIT
- 확인 명령:
  ```bash
  $OPS/backup.sh --env "$ENV_FILE" --list
  ssh -F src/config/ssh_config <DEPLOY_HOST 별칭> 'tail -n 50 <DEPLOY_DIR>/logs/ops-cron.log'
  $OPS/status.sh --env "$ENV_FILE" --check
  ```
- 가능한 원인과 조치:

  | 이유 (`BACKUP_FAILED: ...`) | 조치 |
  |---|---|
  | `age 없음`, `Backup 공개 Key 없음`, `Backup 디렉터리 없음` | [backup-restore.md](backup-restore.md) 3.1 |
  | `pg_dump 또는 암호화 실패`, `db Container 없음` | [Database 접속 실패](#database-접속-실패) |
  | `Dump 크기 비정상` | Database가 비어 있는지 확인 (`status.sh` `database_size_mb`). 복원·초기화 직후가 아니면 Critical (데이터 손실 가능) |
  | `Meal Photo 묶음 실패` | api Container 상태 확인 후 재실행 |
  | `SHA-256 확인 실패`, Disk 부족 | [Disk 부족](#disk-부족) |
  | `BACKUP_OFFSITE_FAILED` (Host 안 Backup은 정상) | Host에서 `ssh <Offsite 별칭>` 접속·공간 확인. 해결 전에는 `backup.sh --pull latest`로 개발 PC 보관 |
  | Cron이 실행되지 않음 (`ops-cron.log`에 기록 없음) | `$OPS/schedule.sh --env "$ENV_FILE" --show` → 없으면 `--install` |

- 조치 후 확인: `$OPS/backup.sh --env "$ENV_FILE" --label manual` 성공, `backup.latest` OK
- 해결되지 않으면: 2일 연속 Backup이 없으면 RPO 위반 → Critical로 올리고 원인 해결 전 배포·Migration 금지

## 보안 경보

- 증상: `보안 경보 MON-xx` 메일, `security-report` `ALERT`
- 확인 명령:
  ```bash
  $OPS/ops.sh --env "$ENV_FILE" security-report
  $OPS/ops.sh --env "$ENV_FILE" audit-query --from <경보 1시간 전> --to <지금> --event-id <관련 Event>
  ```
- 가능한 원인과 조치: [security-operations.md](security-operations.md) 5절 MON별 대응 표, 유출 의심은 7절
- 조치 후 확인: 다음 15분 `security-report` 해당 MON `OK`
- 해결되지 않으면: Critical로 올린다 (2절 흐름의 보안 분기)

## Host 응답 없음

- 증상: 외부 확인 실패 (MON-17), SSH 접속 불가, 경보 메일이 오지 않음
- 확인 명령:
  ```bash
  $OPS/external-check.sh --env "$ENV_FILE"
  ssh -F src/config/ssh_config -o ConnectTimeout=10 <DEPLOY_HOST 별칭> 'uptime; df -h /; free -m'
  ```
- 가능한 원인과 조치:

  | 상황 | 조치 |
  |---|---|
  | SSH 가능, 공개 Health 실패 | [서비스 기동 실패](#서비스-기동-실패) |
  | SSH 불가, Host 제공자 Console 접근 가능 | Console에서 상태 확인 → 재부팅 (사용자) → [runbook-start-stop.md](runbook-start-stop.md) 5절 재부팅 후 복구 |
  | 네트워크·DNS 문제 (Host는 정상) | DNS 응답·도메인 만료 확인 (사용자) |
  | Host 상실 (Disk 고장, 계정 정지) | [backup-restore.md](backup-restore.md) 5절 새 Host 복구 (RTO 4시간) |

- 조치 후 확인: `external-check.sh` 종료 코드 0, `healthcheck.sh` 위험 0
- 해결되지 않으면: 1시간 안에 Host가 돌아오지 않으면 새 Host 복구 시작

## 4. 공통 진단 Query (읽기 전용)

`ops_readonly` 계정으로 실행한다 (SI-17, `SELECT`만). Host에서 db Container 안 `psql` 사용 — local 접속은 trust 인증 가정 (OQ-OPS-017).

```bash
ssh -F src/config/ssh_config <DEPLOY_HOST 별칭>
cd <DEPLOY_DIR> && docker compose -p bapsimlog -f compose.yaml exec -T db \
  psql -U ops_readonly -d bapsimlog -c "<Query>"      # v1 Host : docker-compose
```

| 목적 | Query |
|---|---|
| 현재 연결 수 | `select usename, state, count(*) from pg_stat_activity group by 1,2;` |
| 1분 넘게 실행 중인 Query | `select pid, usename, now()-query_start as dur, left(query,80) from pg_stat_activity where state<>'idle' and now()-query_start > interval '1 minute';` |
| 잠금 대기 | `select pid, wait_event_type, wait_event from pg_stat_activity where wait_event_type='Lock';` |
| Database 크기 | `select pg_size_pretty(pg_database_size('bapsimlog'));` |
| 큰 Table 상위 10 | `select relname, pg_size_pretty(pg_total_relation_size(relid)) from pg_statio_user_tables order by pg_total_relation_size(relid) desc limit 10;` |
| Migration Revision | `select version_num from platform.alembic_version;` |

- 개인 데이터를 조회하는 Query는 여기서 실행하지 않는다. 필요하면 `ops.sh data-access` ([security-operations.md](security-operations.md) 6절, AUDIT-OPS-006).

## 5. 사후 기록

장애마다 [checklist.md](checklist.md)와 같은 위치(운영 기록 + TASK 문서)에 남긴다.

```text
장애 번호 / 등급 :
발생 시각 / 인지 시각 / 복구 시각 (중단 시간) :
감지 경로 (경보 MON·항목 / 외부 확인 / User 신고) :
영향 범위 (기능, User 수 추정, 데이터 손실 여부) :
원인 :
조치 (명령, Runbook 단계) :
재발 방지 대책 (코드 변경이면 TASK 후보) :
User 공지 / 관계 기관 신고 여부 :
```

- 시작과 종료를 `ops.sh record incident-start "<등급> <요약>"`, `ops.sh record incident-end "<요약>"`으로 남긴다. 가용성 계산(월 99%)에 중단 시간을 반영한다.
