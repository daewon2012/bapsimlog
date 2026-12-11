# 운영 설계 완료 (TASK-00000012)
- 작성 : 2026-12-12 / 지침서 : `.ai/templates/templates/app/docs/operation.md` / 결과 위치 : `docs/operation/`, `src/script/operation/`, `src/env.*`, `src/deploy/lib/common.sh`, `docs/deploy/` 일부, `.gitignore`
- 실제 Host 운영 작업 : 하지 않음. 실제 기동·중지, Backup·복원 훈련, Cron 등록은 TASK-00000015가 생성하는 운영 TASK에서 `env.test`로 수행한다.
- 실제 `env.*.local`·Secret 미열람, 실제 Host 미접속. 검증은 scratchpad의 가짜 env·Secret·공개 Key Fixture로만 했다.
- 이 보고서는 작업 Agent가 반환한 내용을 그대로 저장한 것이다 (Agent의 report 파일 쓰기가 막혀 상위 작업자가 저장).

## 결과 요약
| 항목 | 결과 |
|---|---|
| 설계 문서 | `docs/operation/` 15개 : README, variables, service-catalog, runbook-start-stop, runbook-config-change, runbook-schema-migration, monitoring, logging, backup-restore, incident-response, security-operations, maintenance, capacity, checklist, open-questions |
| Runbook | 기동·중지·재시작·재부팅 후 복구·외부 차단 / 설정 변경(Application·운영) / Schema 변경(Step 0 ~ 9 + 4.1 최초 Schema + 실패 표 + Rollback 호환 표) / Backup·복원(4.1 ~ 4.4, Host 상실 복구, 훈련) / DB 비밀번호 교체(security-operations 2.2) / OS·Docker 갱신(maintenance 4절). 모든 Step에 실행 위치·명령·예상 결과·판정 기준·실패 시 조치 |
| 다이어그램 (mermaid) | README 운영 구성, service-catalog 의존 관계, monitoring 감시 구성, logging Correlation, backup-restore 재삭제 Sequence, incident-response 대응 흐름 |
| 운영 Script | `src/script/operation/` : status, start, stop, restart, logs, healthcheck, backup, restore, migrate, cleanup, ops, schedule, external-check (.sh 13개) + operation.conf + lib/ops-common.sh + remote/host-ops.sh |
| 배포 규칙 재사용 | `src/deploy/lib/common.sh`를 그대로 source : `--env` 선택 규칙, pub·stage `--yes --confirm-env`, 종료 코드 0 ~ 9, ssh 별칭, Secret 표준 입력, 잠금, Compose v1/v2 판별, 기록 |
| env 파일 | env.test·stage·pub : `DB_USER=app_rw`, `DB_MIGRATION_USER=migration_owner`, `DB_OPS_READONLY_ROLE=ops_readonly`, [운영] 영역 `OPS_BACKUP_DIR`, `OPS_BACKUP_PHOTOS`, `OPS_BACKUP_OFFSITE`, `OPS_BACKUP_RECIPIENT_FILE`, `OPS_ALERT_MAIL_TO`, `OPS_LOCAL_BACKUP_DIR`. env.sandbox는 DB 이름만. env.example 주석·`DB_OPS_READONLY_PASSWORD` 안내 |
| 배포 Script 수정 (최소) | `render_app_env`가 `OPS_*` Key를 Host `.env`에서 제외 (운영 Script가 `ops.env`로 보냄) |
| Git 제외 | `.gitignore`에 `src/.ops-log/`, `*.agekey` |

## 운영 흐름
1. 운영 Script(개발 PC) → `ops_install`이 Host `{DEPLOY_DIR}/bin/host-ops.sh`, `ops.env`(operation.conf + OPS_*, Secret 없음), `ops/backup-recipient.pub` 갱신 → ssh로 `host-ops.sh <하위 명령>` 실행 → Host·개발 PC 양쪽 운영 기록.
2. 감시 : Host Cron(`schedule.sh --install`) healthcheck 5분(CRIT만 경보) / security-report 15분(MON ALERT) / 일일 보고 09:00 / backup 03:30 / cleanup 주간. 경보는 `api` 안 `admin send-alert` → SMTP(SI-04) → `OPS_ALERT_MAIL_TO`, 모두 `logs/alerts.log`에도 기록, 같은 경보 60분 억제. Host 밖 확인은 `external-check.sh`(개발 PC) 또는 외부 Uptime 서비스(Q-81).
3. Backup : `pg_dump -Fc`(db 안, migration_owner) | `age -R 공개 Key` → 평문 파일 없음. 사진은 7일 전체 + 매일 증분(`tar --newer-mtime`, 10분 겹침), manifest·SHA-256·status, 14일 보관(최근 1개는 항상 유지), Offsite `scp`+원격 대조 또는 개발 PC `--pull`.
4. 복원 : 개발 PC 사본 SHA-256·manifest·복호화 시험·사진 묶음(전체 → 증분) 확인 → 잠금·확인 지점 → pre-restore Backup → Backup 이후 삭제 Account ID 수집 → edge·api·worker 중지 → 개발 PC 복호화 Stream을 ssh 표준 입력으로 `pg_restore` → 사진(missing-only 기본) → 운영 Head까지 migrate → edge 닫힌 채 api·worker 기동 → `redelete-accounts`(잔존 0 아니면 edge 열지 않음) → `photo-reconcile --delete-orphan-files` → edge 개방·verify·기록.
5. Schema 변경 : Expand/Contract 호환 규칙, 대상 버전 Image로 `compose.migrate.yaml run`, 직전 `pre-migrate` Backup(Database만), 확인 지점, 비호환이면 `--stop-services`, 실패 시 Down Migration 또는 pre-migrate 복원. 새 Host는 `migrate.sh --initial`(설정·Secret 전달 → `bootstrap-db`로 db만 기동 → Schema 생성) → `release.sh` 첫 배포.

## 검증 결과 (가짜 env·Secret·공개 Key Fixture. 실제 Host·Secret 미사용)
| Script | 문법 검사 (bash -n) | --help | --dry-run |
|---|---|---|---|
| status.sh | 통과 | 0 | 0 (`--check` 0) |
| start.sh / stop.sh / restart.sh | 통과 | 0 | 0 (pub `--yes --confirm-env pub` `--service edge` 0, `--down` 0) |
| logs.sh | 통과 | 0 | 0 |
| healthcheck.sh | 통과 | 0 | 0 |
| backup.sh | 통과 | 0 | 실행·`--list`·`--pull latest`·`--prune`·`--verify` 0 |
| restore.sh | 통과 | 0 | 사본 없음 0, 사진 포함 Fixture(missing-only 묶음) 0, `--photos replace` 0, 다른 환경 5 / `--allow-cross-env` 0, 변조 파일 2 |
| migrate.sh | 통과 | 0 | 적용·`--status`·`--downgrade` 0, `--initial` test 0 / pub 0(가짜 env.pub.local Fixture 필요 — release.sh와 같은 동작) |
| cleanup.sh / schedule.sh | 통과 | 0 | 0 |
| ops.sh | 통과 | 0 | security-report `--daily`, revoke(pub), record, alert-test, audit-query, set-db-password 0 (가짜 Secret 값 출력 0건) |
| external-check.sh | 통과 | 0 | `--record` 0 |
| lib/ops-common.sh, remote/host-ops.sh, deploy/lib/common.sh | 통과 | host-ops 0 | - |
| ShellCheck | 미설치로 미실행 (Q-73) | | |

거부 사례 : `--env` 생략 5 / env.sandbox 5 / 실제 env.test(DEPLOY_HOST 빈 값) 5 / `*.local` 5 / pub 비대화형 5 / pub `--yes`만 5 / 알 수 없는 옵션 9 / 서비스 이름 오류 9 / `--down`+서비스 9 / restore `--backup` 없음 9 / restore에 age 없음 1 / Backup ID 형식 9 / 버전 형식 9 / `--stop-services`+`--initial` 9 / ops 알 수 없는 하위 명령 9 / revoke 사유 없음 9 / data-access 목적 없음 9 / logs `--since` 형식 9 / external-check 실제 env.test 5 / test 비대화형 stop 8 / schedule 동작 없음 9.
host-ops.sh 단위 확인(임시 디렉터리) : help 0, 명령 없음·오류·상대 `--dir` 9, record 0(JSON 1줄)·action 오류 9, backup-list 0, backup-verify 0 / 변조 4, backup-prune(22일 지난 Backup·남은 `.partial` 삭제, 나머지 유지), schedule install dry-run Cron 블록 출력, backup dry-run 0 / label 오류 9, healthcheck dry-run 0, 허용 밖 admin 9, migrate-apply 버전 오류 9, restore-add-ids prepare 전 7 / 후 잘못된 ID 제외, restore-prepare 시각 오류 9, photos-load mode 오류 9, cleanup `--logs` dry-run 0, send-alert dry-run 0, db-set-password 짧은 값 9 / Role 오류 9 / dry-run 0(값 미출력), backup-chain 전체 → 증분 목록 정상 / 끊긴 묶음 7(PHOTO_CHAIN_BROKEN), photo_plan 증분 기준·since 계산 확인.
문서 : 표 열 수 일치, 문서 내 링크·Anchor 전부 확인(깨진 링크 0).

## DB 계정 이름 정합 (WA-74)
- 배포 설계 잠정 이름 `bapsimlog_app` / `bapsimlog_migrator` → `app_rw` / `migration_owner`, `ops_readonly` 추가. 수정 : `src/env.test`, `env.stage`, `env.pub`, `env.sandbox`, `env.example`, `docs/deploy/configuration.md`(DB 행, `DB_OPS_READONLY_ROLE` 행, OPS_* 주석), `docs/deploy/open-questions.md` OQ-DEPLOY-005(이름 Closed, Role 생성 Script는 OQ-OPS-004로 Handover).
- `*.local`을 제외한 docs·src 검색에서 이전 이름 잔존 0. `TASKS/TASK-00000011/report.md`의 이전 이름은 이력이라 그대로 둠.

## 사용자가 채울 값
| 파일 / 위치 | Key / 작업 |
|---|---|
| src/env.test, env.stage, env.pub | `OPS_ALERT_MAIL_TO`(경보 메일 주소), `OPS_BACKUP_OFFSITE`(Host 밖 위치 `<SSH 별칭>:<경로>`, WA-56), 필요 시 `OPS_BACKUP_DIR`, `OPS_LOCAL_BACKUP_DIR` |
| src/env.<환경>.local | `DB_OPS_READONLY_PASSWORD` (SI-17) |
| src/config/backup-recipient.<환경>.pub | `age-keygen`으로 환경별 Key 쌍 생성, 공개 Key 배치. 개인 Key는 Offline 매체 2개 (backup-restore.md 3.2) |
| Host (sudo, 1회) | `apt install age`, `/var/backups/bapsimlog` 생성 (backup-restore.md 3.1) |
| 외부 확인 | Q-81 답에 따라 외부 Uptime 등록 또는 개발 PC 작업 스케줄러 등록 (monitoring.md 5절) |

## Assumptions
- 사진 Backup 포함(Q-80), 외부 확인은 개발 PC 방식(Q-81 답 전), Host 시간대 KST, db Container local trust 인증(OQ-OPS-017)
- 경보 메일은 backend `admin send-alert`(SMTP SI-04) 재사용, 추가 Secret 없음
- backend 운영 Interface(health `--detail`/`--worker`, migrate, admin 하위 명령 13개)는 이 문서의 형식으로 구현된다 (OQ-OPS-005 Handover)
- worker Heartbeat는 Container `/tmp` 파일(180초), Database Table 없음 (OQ-DB-009 Closed)
- Cleanup Task `MANUAL_CLOSED`는 identity·meal 공통, 관리 명령으로만 (OQ-DB-006)
- Container Log는 크기 기준 50MB(10MB × 5), 계획 점검은 가용성 계산 제외, 복원 훈련 Test 분기·Pub Backup 반기
- 유출 통지 72시간 판단 (법률 검토 WA-55에서 확정)
- 점검 중 안내는 edge 중지로 단순화 (OQ-OPS-016)
- Host 상실 시 Backup 이후 삭제 요청 목록은 수동 수집 (OQ-OPS-018, WA-40 한계)

## Open Questions
- 사용자 : Q-80, Q-81 (open-request.md)
- 사용자 결정 대기(기존 질문 연계) : OQ-OPS-002(Offsite 위치, WA-56), 019(유출 통지 기한, WA-55), 020(Host Disk 크기 — 100GB는 사진 Backup 포함 시 약 3개월에 70% 추정)
- 다른 TASK : OQ-OPS-004(Role 생성 Script), 005(backend 운영 Interface), 007(App "사진 없음" 표시), 013(host-deploy verify의 `compose logs --since`가 Compose v1 1.29.2에 없을 가능성 — OQ-DEPLOY-013과 함께 첫 env.test 배포에서 확인), 021(secret-controls.md SI-17 정리)

## TASK-00000015 입력 (운영 TASK 후보)
1. Test Host 운영 준비 : age 설치, Backup 디렉터리, Backup Key 쌍, `status.sh --check`, `schedule.sh --install`, `alert-test` (backup-restore.md 3.1, monitoring.md 6절)
2. Test Host 최초 Schema : `migrate.sh --initial` → `release.sh` (runbook-schema-migration.md 4.1) — 배포 TASK와 순서 조정
3. Test Host 기동·중지·재시작·재부팅 후 복구 실행 확인 (runbook-start-stop.md)
4. Test Host Backup·복원 훈련 1회 (재삭제 포함, backup-restore.md 7절)
5. Test Host Migration 적용·실패 복구 훈련 (runbook-schema-migration.md)
6. 외부 확인 등록 (Q-81)
7. backend 개발 TASK에 OQ-OPS-005 Interface, 공통 기반 TASK에 OQ-OPS-004 Role 생성 포함
- Pub·Stage 운영 작업은 사용자 수행 항목

## 완료 조건 (지침서 18절)
- [x] Deliverables 문서 모두 작성 (15개) / [x] Runbook 단계별 위치·명령·예상 결과·판정·실패 조치 / [x] 변수·디렉터리가 docs/deploy와 일치 (`DEPLOY_*`, `{DEPLOY_DIR}` 구조, 추가 파일은 variables.md 5절) / [x] 서비스 의존·Port·Volume·Health·재시작 정책·기동 순서 / [x] 감시 항목별 정상·경고·위험 기준과 조치 문서 / [x] Backup 대상·주기·보관, 복원 Runbook, 복원 훈련 / [x] 장애 등급·대응 흐름·필수 Playbook 10종 / [x] 정기 점검, 계정·Secret·인증서 교체, 감사 Log 검토 / [x] Migration Runbook (직전 Backup, 확인 지점, 호환 규칙, 실패 복구) / [x] Script 문법 검사·`--help`·`--dry-run` / [x] open-questions.md
- TASK 완료 조건 1·2 충족

## 하지 않은 것
- 실제 Host 작업 (기동·중지, Backup·복원, Cron 등록, age 설치), 외부 Uptime 등록
- ShellCheck 실행 (미설치, Q-73), PowerShell 운영 Script (필요 없음 — 모두 Git Bash)
- backend 관리 명령·Health 상세·Role 생성 Script 구현 (다른 TASK)
- GLOSSARY 용어 추가, secret-controls.md·monitoring-design.md 원문 수정 (Handover 항목으로 기록)
