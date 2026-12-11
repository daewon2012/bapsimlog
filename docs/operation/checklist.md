# 운영 점검 Checklist

- 작성 : TASK-00000012 (2026-12-12)
- 절차 상세 : [maintenance.md](maintenance.md). 환경마다 실행한다 (Pub 필수, Test·Stage는 사용 중일 때). 결과는 매번 `ops.sh record check-<주기> "<결과 요약>"`으로 남긴다.

Shell : 개발 PC Git Bash, 저장소 루트.

```bash
ENV_FILE=env.pub; OPS=./src/script/operation     # Agent는 env.test만
```

## 1. 일일 (5분)

| ☐ | 항목 | 확인 방법 | 판정 기준 | 이상 시 |
|---|---|---|---|---|
| ☐ | 서비스 상태 | `$OPS/status.sh --env "$ENV_FILE"` | 4개 `running`·`healthy`, `lock=none` | [incident-response.md#서비스-기동-실패](incident-response.md#서비스-기동-실패) |
| ☐ | 점검 항목 | `$OPS/healthcheck.sh --env "$ENV_FILE" --quiet` | `위험 0` (경고는 원인을 알고 있음) | [monitoring.md](monitoring.md) 2절 조치 문서 |
| ☐ | 일일 보고 메일 | 09:00 메일 수신 | 메일이 왔고 `ALERT` 없음 | 메일이 없으면 경보 경로 이상 → [incident-response.md#외부-연동-장애](incident-response.md#외부-연동-장애) |
| ☐ | 경보 기록 | Host `tail -n 20 <DEPLOY_DIR>/logs/alerts.log` ([logging.md](logging.md) 3.4) | 지난 24시간 새 줄이 모두 처리됨 | 해당 Playbook |
| ☐ | Backup 성공 | `$OPS/backup.sh --env "$ENV_FILE" --list` | 오늘 `daily` `OK` (26시간 이내) | [incident-response.md#backup-실패](incident-response.md#backup-실패) |
| ☐ | Host 밖 보관 | `OPS_BACKUP_OFFSITE` 설정 시 `healthcheck` `backup.offsite` OK / **미설정이면** `$OPS/backup.sh --env "$ENV_FILE" --pull latest` | Offsite `OK` / 개발 PC 사본 SHA-256 OK | [incident-response.md#backup-실패](incident-response.md#backup-실패) |
| ☐ | 외부 확인 | 외부 Uptime 서비스 화면 또는 `$OPS/external-check.sh --env "$ENV_FILE"` | 지난 24시간 실패 0 | [incident-response.md#host-응답-없음](incident-response.md#host-응답-없음) |

## 2. 주간 (20분)

| ☐ | 항목 | 확인 방법 | 판정 기준 | 이상 시 |
|---|---|---|---|---|
| ☐ | Disk·자원 추이 | `$OPS/status.sh --env "$ENV_FILE"` | Disk 70% 미만, Memory 합계 70% 미만, CPU 50% 미만 | [capacity.md](capacity.md) |
| ☐ | 재시작 | `healthcheck` `restart.*` 지난 주 경보 여부 (`alerts.log`) | 0 | [incident-response.md#반복-재시작](incident-response.md#반복-재시작) |
| ☐ | Log 오류 추이 | `$OPS/logs.sh --env "$ENV_FILE" --since 168h --errors \| wc -l` | 직전 주의 2배 미만 | 상위 오류 원인 확인 → 수정 TASK |
| ☐ | 정리 실패·고아 행 | `$OPS/ops.sh --env "$ENV_FILE" cleanup-tasks`, `orphan-check` | `NEEDS_OPERATOR` 0, 고아 행 0 | [security-operations.md](security-operations.md) 6절 |
| ☐ | 주간 정리 실행 | `grep cleanup src/.ops-log/operations-*.jsonl` 또는 Host `operations.jsonl` | 일요일 `cleanup DONE` | `$OPS/cleanup.sh --env "$ENV_FILE"` 수동 |
| ☐ | Backup 목록 | `$OPS/backup.sh --env "$ENV_FILE" --list` | 최근 7일 매일 `OK`, `full` 1개 이상 | [backup-restore.md](backup-restore.md) |
| ☐ | Cron 등록 | `$OPS/schedule.sh --env "$ENV_FILE" --show` | 블록 5줄 | `--install` |

## 3. 월간 (2시간)

| ☐ | 항목 | 확인 방법 | 판정 기준 | 이상 시 |
|---|---|---|---|---|
| ☐ | 취약점 점검·Base Image 갱신 | [maintenance.md](maintenance.md) 3절 | 수정판 있는 High·Critical 0 | 갱신 배포 |
| ☐ | Host OS 보안 갱신 | [maintenance.md](maintenance.md) 4절 | 갱신 후 `위험 0` | [incident-response.md](incident-response.md) |
| ☐ | 감사 Log·접속 기록 검토 | [security-operations.md](security-operations.md) 4절 | 모르는 작업·접속 0 | [security-operations.md](security-operations.md) 7절 |
| ☐ | 계정·권한 | `authorized_keys`, `docker`·`sudo` 그룹 ([security-operations.md](security-operations.md) 1.1) | 등록된 Operator만 | Key 삭제, Secret 교체 |
| ☐ | AI 사용량·비용 | `$OPS/ops.sh --env "$ENV_FILE" ai-usage --from <월초> --to <월말>` | 예산 안, Cap 도달 0 | MON-07 대응 |
| ☐ | 용량 추세 기록 | [capacity.md](capacity.md) 5절 | 3개월 안 80% 도달 예상 없음 | 증설 판단 |
| ☐ | 월 가용성 | `$OPS/external-check.sh --env "$ENV_FILE" --report <YYYY-MM>` 또는 외부 서비스 값 | 99% 이상 (계획 점검 제외) | 원인 장애 사후 기록 확인 |
| ☐ | 민감정보 Log 점검 | [logging.md](logging.md) 5절 | 0건 | Masking 수정 TASK |
| ☐ | Meal Photo 대조 | `$OPS/ops.sh --env "$ENV_FILE" photo-reconcile` (집계만) | 파일 없는 행 0, 행 없는 파일 0 | `--delete-orphan-files` (OQ-OPS-007) |

## 4. 분기 (반나절)

| ☐ | 항목 | 확인 방법 | 판정 기준 | 이상 시 |
|---|---|---|---|---|
| ☐ | 복원 훈련 (Test) | [backup-restore.md](backup-restore.md) 7절 | 성공, RTO 4시간 안, 재삭제 잔존 0 | Runbook·Script 수정 TASK, 다음 달 재훈련 |
| ☐ | 인증서 만료일 | `$OPS/external-check.sh --env env.pub` | `cert` 30일 초과 (자동 갱신 동작) | [security-operations.md](security-operations.md) 3절 |
| ☐ | OS·Container Engine 갱신 검토 | Ubuntu 지원 기간, Docker Engine·Compose 버전 (`docker version`, `docker-compose version`) | 지원 기간 6개월 이상 남음 | 갱신 계획 TASK |
| ☐ | 지원 종료 Runtime | Python 3.14, Postgres 18, Caddy 2 지원 기간 | 6개월 이상 남음 | 갱신 계획 (supply-chain-controls.md) |
| ☐ | 경보 경로 시험 | `$OPS/ops.sh --env "$ENV_FILE" alert-test` | 5분 안 메일 수신 | [monitoring.md](monitoring.md) 4절 |
| ☐ | Runbook 점검 | 지난 분기 장애·작업에서 Runbook과 다르게 한 단계 | 0 | 문서 수정 |

## 5. 반기·연간

| ☐ | 주기 | 항목 | 확인 방법 | 판정 기준 |
|---|---|---|---|---|
| ☐ | 반기 | Pub Backup 복원 확인 (EXC-SEC-002) | [backup-restore.md](backup-restore.md) 6·7절 | 성공, Test 데이터 삭제 완료 |
| ☐ | 반기 | 외부 Console 계정 | 각 Console 사용자·2단계 인증 | Operator만 |
| ☐ | 연간 | Secret 정기 교체 | [security-operations.md](security-operations.md) 2절 | SI-01 ~ 09, 11 ~ 13, 17 교체 기록 |
| ☐ | 연간 | Backup Key 쌍 교체 | [backup-restore.md](backup-restore.md) 3.2 | 새 공개 Key 적용, 이전 개인 Key Offline 보관 |
| ☐ | 연간 | 운영 기록 정리 | [maintenance.md](maintenance.md) 6절 | 최근 1년만 Host에 |
