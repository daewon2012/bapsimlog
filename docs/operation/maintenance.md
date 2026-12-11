# 정기 점검 (Maintenance)

- 작성 : TASK-00000012 (2026-12-12)
- 입력 : [supply-chain-controls.md](../architecture/security/supply-chain-controls.md) (월 1회 Base Image 갱신, 분기 지원 종료 확인), [security-operations.md](security-operations.md), [backup-restore.md](backup-restore.md) 7절
- 점검 결과 확인 표는 [checklist.md](checklist.md). 이 문서는 각 작업의 **절차**와 자동화 범위를 정한다.

Shell : 개발 PC Git Bash, 저장소 루트. `ENV_FILE`, `OPS`는 [runbook-start-stop.md](runbook-start-stop.md) Step 0. 점검은 Pub부터가 아니라 **Test → Stage → Pub** 순서로 같은 명령을 실행한다 (OS·Docker 갱신처럼 변경이 있는 작업).

## 1. 자동 작업 (Host Cron, `schedule.sh --install`)

| 작업 | 주기 (Host 시각) | 결과 확인 |
|---|---|---|
| `healthcheck --alert` | 5분 | 위험 시 메일, `logs/ops-cron.log` |
| `security-report --alert` | 15분 | 경보 시 메일 |
| `security-report --daily` (일일 보고) | 매일 09:00 | 일일 보고 메일 (보안 감시 + 점검 경고 + 최근 Backup) |
| `backup --label daily --alert` | 매일 03:30 | 실패 시 메일, `backup.latest` |
| `cleanup` (Backup 14일 초과, dangling Image, Log 회전) | 매주 일요일 04:00 | `operations.jsonl` `cleanup DONE` |
| Audit 1년 초과 정리, 미인증 Account 7일 삭제(WA-47), Job 정리 | worker 주기 작업 | `jobs.*`, `cleanup.needs_operator` |

- Host 시간대가 KST가 아니면 Cron 시각이 달라진다. `schedule.sh --install` 출력의 시간대를 확인한다 (OQ-OPS-015).

## 2. 주기별 수동 작업

| 주기 | 작업 | 절차 | 소요 |
|---|---|---|---|
| 일 | 서비스 상태, 경보·일일 보고 확인, Backup 성공, (Offsite 전) 개발 PC Backup 사본 | [checklist.md](checklist.md) 1절 | 5분 |
| 주 | Disk·자원 추이, Log 오류 추이, Cleanup Task, Image 정리 결과, 외부 확인 기록 | [checklist.md](checklist.md) 2절 | 20분 |
| 월 | 의존성·Image 취약점 점검(3절), Base Image Patch 갱신 배포, 감사 Log·접속 기록 검토, 용량 추세 기록, 월 가용성, 민감정보 Log 점검, Host OS 보안 갱신(4절) | 3·4절, [security-operations.md](security-operations.md) 4절, [capacity.md](capacity.md) 5절, [logging.md](logging.md) 5절 | 2시간 |
| 분기 | 복원 훈련(Test), 인증서 만료일, OS·Container Engine 갱신 검토, 지원 종료 Runtime 확인, 운영 계정·SSH Key 검토, 경보 경로 시험 | [backup-restore.md](backup-restore.md) 7절, [security-operations.md](security-operations.md) 1·3절, 5절 | 반나절 |
| 반기 | Pub Backup 복원 확인 (EXC-SEC-002), 외부 Console 계정 검토 | [backup-restore.md](backup-restore.md) 6·7절 | 반나절 |
| 연 | Secret 정기 교체, Backup Key 쌍 교체, 운영 기록 1년 초과분 정리, 이 문서와 Runbook 재검토 | [security-operations.md](security-operations.md) 2절, [backup-restore.md](backup-restore.md) 3.2, 이 문서 6절 | 하루 |

## 3. 취약점 점검과 Base Image 갱신 (월 1회)

| Step | 실행 위치 | 명령 | 예상 결과 / 판정 | 실패 시 |
|---|---|---|---|---|
| 1 | 개발 PC | 운영 중 버전 Image 검사 : `trivy image --severity HIGH,CRITICAL --ignore-unfixed bapsimlog-backend:<운영 버전>` (Caddy·Postgres Image도 같은 명령) | 수정판 있는 High·Critical 0 | 2로 |
| 2 | 개발 PC | Base Image Patch 갱신 (Digest 갱신) → 회귀 테스트 → `build-package.ps1` (pip-audit·Trivy 포함) | 빌드 통과 | 예외는 `src/deploy/vuln-waivers`에 사유·만료일 |
| 3 | 개발 PC | Test → Stage → Pub 배포 ([docs/deploy/release-runbook.md](../deploy/release-runbook.md)) | 배포 확인 통과 | Rollback |
| 4 | 개발 PC | `ops.sh record vuln-check "<결과>"` | 기록 | - |

- 심각 취약점 공지(원격 실행 등)는 월 주기를 기다리지 않고 즉시 Step 2부터 한다.
- Postgres Minor 갱신은 Test Host에서 Backup → 배포 → 복원 훈련까지 확인 후 Pub에 적용한다.

## 4. Host OS·Docker 갱신

- 목적: Host 보안 갱신을 적용한다.
- 사용 시점: 월 1회 보안 갱신, 분기 Docker Engine·Compose 갱신 검토
- 소요 시간(예상): 30분 (재부팅 포함)
- 실행자 권한: Operator (sudo)
- 사전 조건: 최근 Backup OK, 배포 잠금 없음, Pub은 점검 공지 (재부팅 시)
- 서비스 영향: 패키지 갱신 없음 / Docker 갱신·재부팅 **중단 있음 (5 ~ 10분)**
- 실패 시 이동할 문서: [incident-response.md#서비스-기동-실패](incident-response.md#서비스-기동-실패)

### Step 1. 갱신 전 상태를 기록한다

- 실행 위치: 개발 PC
- 명령:
  ```bash
  $OPS/status.sh --env "$ENV_FILE"
  $OPS/backup.sh --env "$ENV_FILE" --label manual
  ```
- 예상 결과: 서비스 4개 `running/healthy`, `Backup 완료`
- 판정 기준: 이상 항목이 없어야 진행한다
- 실패 시: 먼저 이상 항목 해결

### Step 2. 패키지를 갱신한다

- 실행 위치: Host (SSH, sudo)
- 명령:
  ```bash
  sudo apt-get update && sudo apt-get upgrade -y
  apt-mark showhold
  test -f /var/run/reboot-required && echo REBOOT_REQUIRED || echo NO_REBOOT
  ```
- 예상 결과: 갱신 완료, `REBOOT_REQUIRED` 또는 `NO_REBOOT`
- 판정 기준: Docker 패키지(`docker-ce`, `docker-compose`)가 갱신 목록에 있으면 그 갱신은 **서비스 중단**(Engine 재시작)이다. Docker Engine 갱신은 Test Host에서 먼저 하고, Compose v1 1.29.2 Host는 v2 전환 여부를 따로 정한다 (WA-04)
- 실패 시: `apt` 오류 Log를 기록하고 중단. 서비스에는 영향 없음

### Step 3. (필요 시) 재부팅한다 (**중단 있음**)

- 실행 위치: Host
- 명령: `sudo reboot`
- 예상 결과: 5분 안에 SSH 재접속 가능
- 판정 기준: [runbook-start-stop.md](runbook-start-stop.md) 5절 재부팅 후 확인 통과 (Container `unless-stopped` 자동 기동)
- 실패 시: [incident-response.md#host-응답-없음](incident-response.md#host-응답-없음)

### Step 4. 확인하고 기록한다

- 실행 위치: 개발 PC
- 명령:
  ```bash
  $OPS/healthcheck.sh --env "$ENV_FILE" --quiet
  $OPS/ops.sh --env "$ENV_FILE" record host-update "apt upgrade, reboot=<yes|no>"
  ```
- 예상 결과: `위험 0 / 경고 0`, `기록 : host-update`
- 판정 기준: 종료 코드 0
- 실패 시: [incident-response.md](incident-response.md)

## 5. Image·Release 정리

| 대상 | 명령 | 주기 | 영향 |
|---|---|---|---|
| dangling Image | `$OPS/cleanup.sh --env "$ENV_FILE" --images` (주간 Cron에 포함) | 주 | 없음 |
| 오래된 Release·Image (`KEEP_RELEASES` 초과) | `./src/deploy/cleanup.sh --env "$ENV_FILE"` | 월 (배포 후) | 없음 (운영·이전 버전은 남는다) |

## 6. 운영 기록 연간 정리

| Step | 실행 위치 | 명령·작업 | 판정 |
|---|---|---|---|
| 1 | 개발 PC | `src/.ops-log/operations-<환경>.jsonl`을 연도별 파일로 저장소 밖 보관 위치에 복사 | 사본 존재 |
| 2 | Host | (`chattr +a` 적용 시 `sudo chattr -a`) 1년 지난 줄 삭제 후 다시 적용 — 사용자 승인 | 남은 줄이 최근 1년 |
| 3 | 개발 PC | `ops.sh record ops-log-archive "<연도>"` | 기록 |
