# 운영 설계 미결 사항 (Open Questions)

- 작성 : TASK-00000012 (2026-12-12)
- 상태 : `Open`(결정 필요) / `Assumed`(가정으로 설계) / `Closed`(이 TASK에서 결정) / `Handover`(다른 TASK로 넘김)
- 사용자 질문은 `TASKS/TASK-00000012/open-request.md` 질문 번호를 함께 적는다.

| ID | 질문 / 사항 | 현재 설계 (가정) | 영향 | 상태 |
|---|---|---|---|---|
| OQ-OPS-001 | Meal Photo Backup 포함 여부 (NFR-BACKUP-002, SEC-BACKUP-006) — **Q-80** | 포함 (`OPS_BACKUP_PHOTOS=yes`), 7일 전체 + 매일 증분, 같은 암호화·14일·재삭제 | 제외하면 `no`로 바꾸고, 복원 시 파일 없는 행은 OQ-OPS-007 처리. Backup Disk 약 P × 3 감소 ([capacity.md](capacity.md)) | Assumed — Q-80 |
| OQ-OPS-002 | Host 밖 Backup 위치 (WA-56, SEC-BACKUP-002) | `OPS_BACKUP_OFFSITE` 비움 → 개발 PC `backup.sh --pull latest` 매일 ([checklist.md](checklist.md)) | 위치가 정해지면 `<SSH 별칭>:<경로>`만 채운다. Credential SI-12는 Host `~/.ssh/` Key | Open — 사용자 (WA-56) |
| OQ-OPS-003 | Backup 암호화 도구 (OQ-SECARCH-003) | **age** (공개 Key 방식, 단일 바이너리, amd64 패키지). Host에는 공개 Key만, 복호화는 개발 PC | - | Closed (도구). 위치는 OQ-OPS-002 |
| OQ-OPS-004 | `app_rw`·`ops_readonly` Role 생성 (OQ-DEPLOY-005) | `db` 초기화 Script(`docker-entrypoint-initdb.d`) 또는 Migration `0007`이 만든다. `ops_readonly` 비밀번호는 생성 후 `ops.sh set-db-password --role ops_readonly`로 설정 | 초기화 Script를 Compose에 Mount하면 `compose.yaml`·`PACKAGE_FILES` 추가 | Handover — 공통 기반 개발 TASK |
| OQ-OPS-005 | backend 운영 Interface 구현 | `python -m bapsimlog.main.health --detail --format kv` (Key : `database`, `exhausted_jobs`, `pending_delayed_jobs`, `needs_operator_tasks`, `orphan_rows`), `health --worker`, `python -m bapsimlog.main.migrate upgrade\|heads\|current\|downgrade`, `python -m bapsimlog.main.admin` 하위 명령 : `security-report --window-minutes N` (출력 `MON-ID<TAB>ALERT\|DAILY\|OK<TAB>count<TAB>기준`), `audit-query`, `revoke-sessions`, `cleanup-tasks`, `close-cleanup-task`, `data-access`, `ai-usage`, `export-deleted-accounts --since <ISO>`(ID 한 줄씩), `redelete-accounts --ids-stdin`(출력 `redeleted=N`, `remaining_deleted_accounts=N`), `photo-reconcile [--delete-orphan-files]`, `orphan-check`, `send-alert --to --subject`(본문 표준 입력) | 구현 전에는 `healthcheck` `health.detail` 경고, `security-report` MON-00, 복원 Step 10 실패(서비스를 열지 않음) | Handover — backend 개발 TASK |
| OQ-OPS-006 | worker 마지막 실행 시각 저장 위치 (OQ-DB-009) | Database Table 없이 Container 안 Heartbeat 파일(`/tmp`, 180초 이내)을 `health --worker`가 확인 | - | Closed (OQ-DB-009 결정) |
| OQ-OPS-007 | 파일 없는 Meal Photo 행 처리 (OQ-DB-010) | `photo-reconcile`이 파일 없는 행 수를 집계, 행 없는 파일은 `--delete-orphan-files`로 삭제. App은 사진 없는 기록을 "사진 없음" 표시 (AP-MEAL-015 재사용) | App 표시 방식 구현 필요 | Handover — App·backend 개발 TASK |
| OQ-OPS-008 | Cleanup Task `MANUAL_CLOSED` 경로 (OQ-DB-006) | identity·meal 두 종류 모두 같은 상태, backend 관리 명령 `close-cleanup-task --kind identity\|meal`(`app_rw`)로만 변경, AUDIT-OPS-007 | 기능 설계 보완 | Assumed |
| OQ-OPS-009 | 외부 가용성 확인 수단 — **Q-81** | 답이 없으면 개발 PC 작업 스케줄러 + `external-check.sh --record` (PC가 꺼진 시간은 측정 공백) | 외부 Uptime 서비스를 쓰면 그 서비스 설정·통보 주소만 정하면 된다 (Secret 없음) | Open — Q-81 |
| OQ-OPS-010 | Container Log 보관 기간 (NFR-OBS-005, monitoring-design.md "상한 90일 권장") | 크기 기준 Container당 50MB (`compose.yaml` 10MB × 5). 보안 증빙은 Audit 1년 | 기간 기준이 필요하면 Log 수집 도구 추가 (ADR-017 범위 밖) | Assumed |
| OQ-OPS-011 | 계획 점검 시간을 가용성 계산에서 제외 (NFR-AVAIL-001 TBD) | 공지한 계획 점검은 제외, `ops.sh record maintenance-window`로 기록 | 포함하면 월 점검 시간 예산이 7.2시간에 들어간다 | Assumed |
| OQ-OPS-012 | 복원 훈련 주기 (NFR-BACKUP-005) | Test 분기 1회, Pub Backup 확인 반기 1회 (EXC-SEC-002) | - | Assumed |
| OQ-OPS-013 | `host-deploy.sh verify`의 `compose logs --since`가 Compose v1 1.29.2에 없을 수 있음 (OQ-DEPLOY-013) | 운영 Script(`logs`, `healthcheck`)는 `docker logs --since`를 써서 회피. 배포 확인(verify)은 배포 Script 범위 | v1 Host에서 배포·복원 마지막 확인이 실패할 수 있다 | Handover — 배포 TASK (첫 `env.test` 배포에서 확인) |
| OQ-OPS-014 | 운영 기록 `chattr +a` 적용 | 선택. 기본은 개발 PC 사본과 대조 | 적용 시 연간 정리에 sudo 필요 | Assumed |
| OQ-OPS-015 | Host 시간대 | KST 가정 (Cron 03:30 Backup, 09:00 보고). `schedule.sh --install`이 시간대를 출력 | UTC Host이면 `operation.conf` CRON 값을 환산 | Assumed — 첫 설치 시 확인 |
| OQ-OPS-016 | 점검 중 안내 화면 (monitoring-design.md 5절 "edge 유지보수 모드") | 1차 범위는 `edge` 중지(연결 실패)로 단순화. App은 연결 실패 메시지 표시 | 안내 화면이 필요하면 Caddy 정적 응답 설정 추가 TASK | Assumed |
| OQ-OPS-017 | db Container 안 local 접속 인증 | 공식 `postgres` Image 기본(local trust)으로 `pg_dump`·`pg_restore`·`psql`이 비밀번호 없이 동작한다고 가정 | `pg_hba.conf`를 바꾸면 Backup·복원·진단 Query가 비밀번호를 요구 → `.pgpass` 방식 추가 | Assumed — 첫 `env.test` Backup에서 확인 |
| OQ-OPS-018 | Host 상실·Database 손상 시 Backup 이후 삭제 요청 목록 | 현재 Database에서 수집할 수 없으면 지원 메일 등에서 Account ID를 모아 `--deleted-ids-file`로 전달, 못 모으면 기록에 공백 기간을 남긴다 | 최대 24시간 사이 삭제한 Account가 복원될 수 있다 (WA-40 한계). Deletion Record의 Host 밖 사본(예 : 일일 보고에 ID 수만)은 범위 밖 | Assumed — 개인정보처리방침 고지 검토 (WA-55) |
| OQ-OPS-019 | 개인정보 유출 통지 기한·신고 기준 | 알게 된 때부터 72시간 이내 판단 (국내 법 기준 가정) | 기한·규모 기준 확정 | Open — 사용자 법률 검토 (WA-55) |
| OQ-OPS-020 | Host Disk 크기 ([capacity.md](capacity.md) 4절) | 권장 시작값 100GB는 사진 Backup 포함 시 약 3개월에 70% 도달 (가정 추정) | 첫 달 실측 후 Disk 확장 또는 Backup 별도 Disk·Offsite | Open — 사용자 (Host 사양) |
| OQ-OPS-021 | `ops_readonly` 비밀번호 Key `DB_OPS_READONLY_PASSWORD` (SI-17, OQ-SECARCH-010) | `env.<환경>.local`에만, Container에 주입하지 않음, `src/env.example`에 주석 추가 | secret-controls.md SI-17 "(제안)" 표기 정리 | Handover — 보안 문서 갱신 |
