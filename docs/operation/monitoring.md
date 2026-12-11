# 감시 (Monitoring)

- 작성 : TASK-00000012 (2026-12-12)
- 입력 : [monitoring-design.md](../architecture/security/monitoring-design.md) (MON-01 ~ 17), observability-architecture.md 5절, NFR-AVAIL-001(월 99%), NFR-OBS-001 ~ 005, WA-35
- 원칙 : 별도 감시 Stack을 두지 않는다 (ADR-017, 1인 운영). **Host Cron + 운영 Script + 메일 경보** + **Host 밖 외부 확인** 두 경로로 감시한다.

## 1. 감시 구성

```mermaid
flowchart LR
    subgraph host["배포 대상 Host"]
        cron["Cron (schedule.sh가 등록)"]
        hc["host-ops.sh healthcheck --alert<br/>5분"]
        sr["host-ops.sh security-report --alert<br/>15분 / --daily 09:00"]
        bk["host-ops.sh backup --alert<br/>03:30"]
        api["api Container<br/>admin send-alert (SMTP SI-04)"]
        alog["logs/alerts.log"]
        cron --> hc & sr & bk
        hc & sr & bk -->|위험·경보| api
        hc & sr & bk --> alog
    end
    subgraph out["Host 밖"]
        ext["external-check.sh (개발 PC 작업 스케줄러 5분)<br/>또는 외부 Uptime 서비스 (Q-81)"]
    end
    api -->|메일| op["Operator 메일<br/>OPS_ALERT_MAIL_TO"]
    ext -->|공개 /health, 인증서| edge["edge (HTTPS)"]
    ext -->|실패| op
```

| 경로 | 무엇을 | 실행 | 한계 |
|---|---|---|---|
| Host Cron | 2절 항목, 보안 감시 MON-01 ~ 16, Backup | `schedule.sh --install`로 등록 ([variables.md](variables.md) 3절 주기) | Host 전체 장애·`api` 중단 시 메일 발송 불가 → 외부 확인이 보완 |
| 외부 확인 | 공개 `/health` (MON-17), 인증서 만료 (MON-12), 월 가용성 | `external-check.sh --record` (개발 PC) 또는 외부 Uptime 서비스 (Q-81) | 개발 PC가 꺼져 있으면 확인 공백 |
| 수동 | `status.sh`, `healthcheck.sh` 결과 확인 | [checklist.md](checklist.md) 일일 | - |

## 2. 감시 항목과 기준값

기준값은 `src/script/operation/operation.conf`([variables.md](variables.md) 3절)에 있다. `healthcheck.sh`가 `LEVEL(OK/WARN/CRIT) ITEM VALUE CRITERIA` 형식으로 출력하고, Cron은 **CRIT 항목만 경보**한다 (WARN은 일일 보고에 포함).

| 감시 항목 (ITEM) | 확인 방법 | 정상 | 경고 (WARN) | 위험 (CRIT) | 주기 | 조치 문서 |
|---|---|---|---|---|---|---|
| `container.<서비스>` | `docker inspect` 상태·Health | `running/healthy` | `starting` | `exited`, `unhealthy`, 없음 | 5분 (자동) | [incident-response.md#서비스-기동-실패](incident-response.md#서비스-기동-실패) |
| `restart.<서비스>` | Container RestartCount 하루 증가분 | 0 | 1회/일 이상 | 3회/일 이상 | 5분 (자동) | [incident-response.md#반복-재시작](incident-response.md#반복-재시작) |
| `health.public` | Host 안에서 edge 경유 `/health` 응답 시간 | 200, 1000ms 미만 | 1000ms 이상 | 응답 없음 (10초) | 5분 (자동) | [incident-response.md#응답-지연시간-초과](incident-response.md#응답-지연시간-초과) |
| `health.database` | 상세 Health (`python -m bapsimlog.main.health --detail --format kv`) | `ok` | - | `ok` 아님 | 5분 (자동) | [incident-response.md#database-접속-실패](incident-response.md#database-접속-실패) |
| `health.detail` | 상세 Health 명령 실행 가능 여부 | 실행됨 | 실행 실패 (api 이상·명령 미구현) | - | 5분 (자동) | [incident-response.md#서비스-기동-실패](incident-response.md#서비스-기동-실패) |
| `jobs.exhausted` | 상세 Health 재시도 상한 도달 Job 수 (MON-10) | 0 | - | 1 이상 | 5분 (자동) | [security-operations.md](security-operations.md) 6절 |
| `jobs.pending_delayed` | 예정 시각이 지났는데 실행 안 된 Job 수 | 0 | 1 이상 | - | 5분 (자동) | [incident-response.md#서비스-기동-실패](incident-response.md#서비스-기동-실패) (worker) |
| `cleanup.needs_operator` | 정리 실패 `NEEDS_OPERATOR` 건수 (MON-10) | 0 | - | 1 이상 | 5분 (자동) | [security-operations.md](security-operations.md) 6절 |
| `data.orphan_rows` | 고아 행 수 (account 없는 profile·meal·quota) | 0 | 1 이상 | - | 5분 (자동) | [security-operations.md](security-operations.md) 6절 |
| `disk.deploy` / `disk.backup` | `df` (DEPLOY_DIR, OPS_BACKUP_DIR) (MON-14) | 70% 미만 | 70% 이상 | 80% 이상 | 5분 (자동) | [incident-response.md#disk-부족](incident-response.md#disk-부족), [capacity.md](capacity.md) |
| `backup.latest` | 최근 Backup 나이·결과 (MON-13) | 26시간 미만, `Result=OK` | - | 26시간 이상, 실패, 없음 | 5분 (자동) | [incident-response.md#backup-실패](incident-response.md#backup-실패) |
| `backup.offsite` | 최근 Backup Host 밖 복사 결과 (`OPS_BACKUP_OFFSITE` 설정 시) | `OK` | - | `FAILED` | 5분 (자동) | [incident-response.md#backup-실패](incident-response.md#backup-실패) |
| `logs.errors` | api·worker 최근 15분 `error`·`critical`·Traceback 수 | 10건 미만 | 10건 이상 | - | 5분 (자동) | [logging.md](logging.md) 3절, [incident-response.md](incident-response.md) |
| `edge.5xx` | edge 접근 Log 최근 15분 5xx 비율 (요청 20건 이상일 때) | 5% 미만 | 5% 이상 | - | 5분 (자동) | [incident-response.md#응답-지연시간-초과](incident-response.md#응답-지연시간-초과) |
| `tls.cert` | Host 안에서 인증서 만료일 (`EDGE_TLS_MODE=acme`) (MON-12) | 30일 초과 | 30일 이하 | 14일 미만, 조회 실패 | 5분 (자동) | [security-operations.md](security-operations.md) 3절 |
| `deploy.lock` | 배포 잠금 디렉터리 나이 | 없음 | 120분 이상 남음 | - | 5분 (자동) | [docs/deploy/troubleshooting.md#잠금이-남아-있음](../deploy/troubleshooting.md#잠금이-남아-있음) |
| 보안 감시 MON-01 ~ 16 | `security-report` (backend 관리 명령 + Host MON-11) | `OK` | `DAILY` (일일 보고) | `ALERT` | 15분 (자동) | [security-operations.md](security-operations.md) 5절 |
| 외부 공개 Health (MON-17) | `external-check.sh` / 외부 Uptime | 200, 1000ms 미만 | 1000ms 이상 | 실패 (5분 연속 = 연속 1회 이상 기록 시 확인) | 5분 (외부) | [incident-response.md#host-응답-없음](incident-response.md#host-응답-없음) |
| 외부 인증서 만료 (MON-12) | `external-check.sh` | 30일 초과 | 30일 이하 | 14일 미만 | 5분 (외부) | [security-operations.md](security-operations.md) 3절 |
| Container 자원 | `status.sh` (`docker stats --no-stream`) | [capacity.md](capacity.md) 1절 | 같음 | 같음 | 주 (수동) | [capacity.md](capacity.md) |
| 월 가용성 | `external-check.sh --report YYYY-MM` | 99% 이상 | - | 99% 미만 | 월 (수동) | [maintenance.md](maintenance.md) 월간 |

- `healthcheck.sh` 종료 코드 : 0 = 경고·위험 없음, 4 = 경고 또는 위험 있음, 1 = 접속·도구 오류.
- 상세 Health의 Key(`database`, `exhausted_jobs`, `pending_delayed_jobs`, `needs_operator_tasks`, `orphan_rows`)는 backend가 구현한다 (Handover OQ-OPS-005). 구현 전에는 `health.detail` WARN이 나온다.

## 3. 보안 감시 MON 연결

| MON | 탐지 위치 | 경보 방식 | 대응 |
|---|---|---|---|
| MON-01, 03, 04, 06, 07, 10, 16 | backend `admin security-report` (Audit·Log 집계) | `ALERT` → 메일 | [security-operations.md](security-operations.md) 5절 |
| MON-02, 05, 08, 09, 15 | 같음 | `DAILY` → 일일 보고 메일 | 같음 |
| MON-11 예상하지 않은 운영 작업 | Host : 최근 15분 Container 시작 + `operations.jsonl`·`deploy-history.tsv` 기록 없음 | `ALERT` | [security-operations.md](security-operations.md) 5절 MON-11 |
| MON-12 인증서 | `healthcheck` `tls.cert` + `external-check.sh` | CRIT → 메일 / 외부 확인 실패 | [security-operations.md](security-operations.md) 3절 |
| MON-13 Backup | `backup --alert` 실패 즉시 + `healthcheck` `backup.latest` | 메일 | [incident-response.md#backup-실패](incident-response.md#backup-실패) |
| MON-14 저장 공간 | `healthcheck` `disk.*` 80% | 메일 | [incident-response.md#disk-부족](incident-response.md#disk-부족) |
| MON-17 공개 Health | 외부 확인 | 외부 서비스 통보 / `external-check.sh` 종료 코드 4 | [incident-response.md#host-응답-없음](incident-response.md#host-응답-없음) |

- `security-report` 관리 명령이 실패하면 `MON-00 ALERT`(관리 명령 실패)로 경보한다 — 감시가 멈춘 것을 알리기 위해서다.

## 4. 경보

| 항목 | 결정 |
|---|---|
| 수단 | 메일. `host-ops.sh`가 `api` Container 안의 `python -m bapsimlog.main.admin send-alert --to <주소> --subject <제목>`(본문 표준 입력)을 실행 → 밥심로그 SMTP 경로(SI-04). 추가 Secret 없음 |
| 수신자 | `OPS_ALERT_MAIL_TO` (env 파일 [운영] 영역, Operator 1명). **비어 있으면 메일 없이 `logs/alerts.log`에만** 기록 → 운영 시작 전 반드시 채운다 |
| 본문 | 항목·값·기준·시각만. 개인 데이터·Secret·Email 원문 없음 |
| 폭주 방지 | 같은 경보 Key는 60분(`ALERT_SUPPRESS_MINUTES`)에 1회 |
| 기록 | 모든 경보는 Host `logs/alerts.log`에 남는다 (메일 실패 시에도) |
| 메일 경로 자체 장애 | `api` 중단·SMTP 장애 시 메일이 나가지 않는다 → 외부 확인(MON-17)과 [checklist.md](checklist.md) 일일 `alerts.log` 확인이 보완 |
| 시험 | `ops.sh --env "$ENV_FILE" alert-test` — 제목 `alert-test` 메일 수신 확인 (경보 주소를 바꿨을 때, 분기 점검) |

### Step 1. 경보 경로를 시험한다

- 실행 위치: 개발 PC (SSH)
- 목적: 경보 메일이 Operator에게 도착하는지 확인한다.
- 명령:
  ```bash
  ./src/script/operation/ops.sh --env "$ENV_FILE" alert-test
  ```
- 예상 결과: `경보 발송 : alert-test`, 5분 안에 메일 수신
- 판정 기준: 메일이 오지 않으면 실패
- 실패 시: `logs.sh --service api --since 10m --grep send_alert`로 SMTP 오류 확인 → [incident-response.md#외부-연동-장애](incident-response.md#외부-연동-장애). `OPS_ALERT_MAIL_TO`가 비어 있으면 [runbook-config-change.md](runbook-config-change.md) 3절

## 5. 외부 확인과 가용성 측정

| 방식 | 설정 | 기록 |
|---|---|---|
| ① 외부 Uptime 서비스 (권장, Q-81) | `PUBLIC_BASE_URL/health`를 5분마다, 실패 시 Operator 메일. 인증서 만료 확인 기능이 있으면 14일 전 경보 | 서비스의 월 가용성 값을 기록 |
| ② 개발 PC (Q-81 답이 없을 때 기본) | Windows 작업 스케줄러에 5분마다 `"C:\Program Files\Git\bin\bash.exe" -lc "cd <저장소> && ./src/script/operation/external-check.sh --env env.pub --record"` | `src/.ops-log/availability-<환경>.tsv` (시각, 결과, 응답 ms, 인증서 남은 일수) |

- 월 가용성 = 성공 확인 수 / 전체 확인 수 (`external-check.sh --env env.pub --report 2026-12`). 목표 99% (월 약 7.2시간 이하 중단, NFR-AVAIL-001).
- 개발 PC 방식은 PC가 꺼진 시간이 측정에서 빠진다. 측정 공백을 결과와 함께 기록한다.
- **공지한 계획 점검 시간은 가용성 계산에서 제외**한다 (OQ-OPS-011 가정). 점검 시작·종료를 `ops.sh record maintenance-window "<시작>~<종료>"`로 남긴다.

## 6. 감시 시작 (Host마다 1회)

| Step | 실행 위치 | 명령 | 예상 결과 / 판정 | 실패 시 |
|---|---|---|---|---|
| 1 | 개발 PC | `$OPS/status.sh --env "$ENV_FILE" --check` | `check OK` (`FAIL` 줄 없음 : age·curl·openssl 등 도구, compose, ops.env, Backup 디렉터리, 공개 Key) | `FAIL` 항목 준비 → [backup-restore.md](backup-restore.md) 3.1 |
| 2 | 개발 PC | `$OPS/schedule.sh --env "$ENV_FILE" --install` | `Cron 설치 완료 (시간대 KST)` | 시간대가 다르면 OQ-OPS-015 — Cron 시각을 Host 시간대로 환산 |
| 3 | 개발 PC | `$OPS/ops.sh --env "$ENV_FILE" alert-test` | 메일 수신 | 4절 Step 1 실패 시 |
| 4 | 개발 PC | 5절 외부 확인 등록 | 첫 기록 `OK` | `external-check.sh --env "$ENV_FILE"` 단독 실행으로 원인 확인 |
| 5 | 개발 PC | 다음 날 `$OPS/backup.sh --env "$ENV_FILE" --list` | `daily` Backup 1개 `OK` | [incident-response.md#backup-실패](incident-response.md#backup-실패) |
