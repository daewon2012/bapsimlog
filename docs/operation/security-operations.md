# 보안 운영 (Security Operations)

- 작성 : TASK-00000012 (2026-12-12)
- 입력 : [secret-controls.md](../architecture/security/secret-controls.md) (SI-01 ~ 17, 4절 교체), [monitoring-design.md](../architecture/security/monitoring-design.md) (MON-01 ~ 17, 5·6절), [data-protection-design.md](../architecture/security/data-protection-design.md), WA-55, WA-56, WA-70, WA-74
- 원칙 : Secret 값은 `env.<환경>.local`에만 둔다. 문서·명령 인자·Log·채팅·TASK 문서에 값을 쓰지 않는다. Agent는 `env.test`·`env.test.local`만 다룬다.

Shell : 개발 PC Git Bash, 저장소 루트. `ENV_FILE`, `OPS`는 [runbook-start-stop.md](runbook-start-stop.md) Step 0.

## 1. 운영 계정·권한

| 계정 | 용도 | 권한 | 보관 | 검토 |
|---|---|---|---|---|
| Host 배포 계정 (SSH Key, SI-13) | 배포·운영 Script | `docker` 그룹, sudo는 OS 작업만 | 개발 PC SSH Key (Passphrase), `src/config/ssh_config` 별칭 | 분기 : `~/.ssh/authorized_keys` Key 수·주석 확인 |
| Host 제공자 Console | 재부팅, 방화벽, Disk | 제공자 관리자 | 개인 계정 + 2단계 인증 | 반기 |
| Database `migration_owner` (SI-02) | Migration, Backup(`pg_dump`, local), 복원 | Schema 소유자 | `env.<환경>.local` `DB_MIGRATION_PASSWORD` → `migrate`·`db` Secret 파일 | 연 1회 교체 |
| Database `app_rw` (SI-01) | api, worker | 필요한 Table DML, Audit은 `INSERT`·`SELECT`만 | `DB_PASSWORD` → `api`·`worker` Secret 파일 | 연 1회 교체 |
| Database `ops_readonly` (SI-17) | 운영 진단 Query ([incident-response.md](incident-response.md) 4절) | `SELECT`만 (개인 데이터 열 제외는 Database 설계 기준) | `DB_OPS_READONLY_PASSWORD` (Container에 주입하지 않음) | 연 1회 교체 |
| 외부 Console (AI, 메일, Kakao, Apple, Google, Store) | Key 발급·사용량 | 제공자 관리자 | 개인 계정 + 2단계 인증 (CTRL-SECRET-009) | 반기 |
| Backup 개인 Key (SI-11) | 복원 | - | Offline 매체 2개 | 연 1회 새 Key 쌍 |

### 1.1 계정 추가·삭제

| 작업 | 절차 | 기록 |
|---|---|---|
| Operator 추가 (SSH) | 새 Operator 개발 PC에서 Key 생성 → 현재 Operator가 Host `authorized_keys`에 추가 (주석에 이름·날짜) → 새 Operator가 `status.sh --env env.test`로 확인 | `ops.sh record account-add "<역할> ssh key"` |
| Operator 삭제·변경 | `authorized_keys`에서 Key 삭제 → **모든 Server Secret 교체** (2절, secret-controls.md 4절 "Operator 변경") → Console 계정 권한 회수 | `ops.sh record account-remove "<역할>"` |
| 분기 검토 | 아래 명령으로 Key 수·주석 확인. 모르는 Key가 있으면 [7절](#7-보안-사고-대응과-통지) | `ops.sh record access-review "<결과>"` |

```bash
ssh -F src/config/ssh_config <DEPLOY_HOST 별칭> 'wc -l < ~/.ssh/authorized_keys; awk "{print \$NF}" ~/.ssh/authorized_keys; getent group docker sudo'
```

- 예상 결과 : Key 수 = 등록된 Operator 수, 주석이 모두 알고 있는 이름, `docker`·`sudo` 그룹에 배포 계정만

## 2. Secret 교체

### 2.1 Secret별 교체 방법

| Secret | 주기 | 교체 방법 | 서비스 영향 |
|---|---|---|---|
| SI-01 `DB_PASSWORD` (`app_rw`) | 연 1회 / 유출 의심 즉시 | 2.2절 | 재기동 약 1분 |
| SI-02 `DB_MIGRATION_PASSWORD` (`migration_owner`) | 같음 | 2.2절 (`--role migration_owner`) | 재기동 약 1분 |
| SI-17 `DB_OPS_READONLY_PASSWORD` (`ops_readonly`) | 같음 | 2.2절 Step 1 ~ 3 (`--role ops_readonly`, 재배치 불필요) | 없음 |
| SI-03 AI API Key | 연 1회 / 유출 | 2.3절 (제공자 Console에서 새 Key → 교체 → 이전 Key 폐기) | 재기동 약 1분 |
| SI-04 SMTP Credential | 같음 | 2.3절 | 같음 |
| SI-05 Kakao Admin Key, SI-07 Google Credential | 같음 | 2.3절 | 같음 |
| SI-06 Apple Key (.p8) | Apple 정책 / 유출 | 2.3절 (`SNS_APPLE_PRIVATE_KEY_FILE` 파일 교체) | 같음 |
| SI-08 `SESSION_HASH_KEY` | 연 1회 | 2.4절 (이전 Key 30일 병행, 무중단) | 재기동만 |
| SI-08 (유출) | 즉시 | 2.4절 긴급 (이전 Key 없이 → 전체 재로그인) | 전체 User 재로그인 |
| SI-09 `LINK_HASH_KEY` | 연 1회 | 2.3절 (진행 중 Email Link 무효 허용) | 재기동 |
| SI-10 TLS Key | 자동 (Caddy) | 3절 | 없음 |
| SI-11 Backup Key 쌍 | 연 1회 | [backup-restore.md](backup-restore.md) 3.2 (새 Key 쌍 → 공개 Key 파일 교체 → 다음 Backup부터 적용, 이전 개인 Key 1년 보관) | 없음 |
| SI-12 Backup 저장소 Credential | 연 1회 (위치 확정 후) | Host `~/.ssh/` Offsite용 Key 교체 → `backup.sh --label manual`로 Offsite 복사 확인 | 없음 |
| SI-13 Host SSH Key | 연 1회 / Operator 변경 | 새 Key 추가 → 새 Key로 접속 확인 → 이전 Key 삭제 (1.1절) | 없음 |

- 새 값 생성 (개발 PC, 값은 화면에 남기지 않고 바로 편집기로 붙여 넣는다) : `openssl rand -base64 36 | tr -d '/+=' | cut -c1-40` — 40자 영문·숫자 (Database 비밀번호 형식 조건 24자 이상 충족).
- 환경마다 다른 값 (SEC-SECRET-003). 배포 Script가 Test와 Pub 값이 같으면 중단한다.
- 기록 : 모든 교체는 AUDIT-OPS-004 — `ops.sh record secret-rotation "<SI 번호> <사유>"` (값 없이).

### 2.2 Database 계정 비밀번호 교체 (SI-01, 02, 17)

- 목적: Database Role 비밀번호와 Container Secret 파일을 같은 새 값으로 바꾼다.
- 사용 시점: 연 1회 정기, 유출 의심, Operator 변경
- 소요 시간(예상): 10분
- 실행자 권한: Operator (`env.<환경>.local` 편집 권한). Agent는 `env.test`만
- 사전 조건: 최근 Backup OK (`backup.sh --list`), 배포 잠금 없음
- 서비스 영향: Step 3 ~ 4 사이 새 Database 연결 실패 가능 (수십 초), Step 4 재기동 **중단 약 1분**. 사용량이 적은 시각에 한다
- 실패 시 이동할 문서: [incident-response.md#database-접속-실패](incident-response.md#database-접속-실패)

#### Step 1. 새 값을 env.local에 넣는다

- 실행 위치: 개발 PC
- 목적: 새 비밀번호를 Secret 파일에만 저장한다.
- 명령: 편집기로 `src/env.<환경>.local`을 열어 해당 Key(`DB_PASSWORD` / `DB_MIGRATION_PASSWORD` / `DB_OPS_READONLY_PASSWORD`)를 새 값으로 바꾼다. 이전 값은 Step 4 확인 전까지 Offline 메모에만 둔다
- 예상 결과: 파일 저장
- 판정 기준: 24자 이상, 영문·숫자·`_.~+/=-`만
- 실패 시: 해당 없음

#### Step 2. Dry-run

- 실행 위치: 개발 PC
- 명령:
  ```bash
  $OPS/ops.sh --env "$ENV_FILE" set-db-password --role app_rw --dry-run
  ```
- 예상 결과: `[dry-run] (값 출력 안 함) | ssh ... db-set-password app_rw`
- 판정 기준: 값이 출력되지 않는다, 종료 코드 0
- 실패 시: `값이 없다` → Step 1

#### Step 3. Database 비밀번호를 바꾼다 (**데이터 변경 : Role 비밀번호**)

- 실행 위치: 개발 PC → Host (ssh 표준 입력)
- 명령:
  ```bash
  $OPS/ops.sh --env "$ENV_FILE" set-db-password --role app_rw
  ```
- 예상 결과: 확인 질문 → `비밀번호 변경 완료 : app_rw (다음 : release.sh --config-only 로 Container Secret 갱신)`
- 판정 기준: 종료 코드 0. `ops_readonly`면 여기서 끝 (Step 5로)
- 실패 시: `ALTER ROLE 실패` → db 상태 확인 ([incident-response.md#database-접속-실패](incident-response.md#database-접속-실패)). Database 비밀번호는 바뀌지 않았으므로 Step 1 값을 되돌린다

#### Step 4. Container Secret을 다시 배치하고 재기동한다 (**중단 약 1분**)

- 실행 위치: 개발 PC
- 명령:
  ```bash
  ./src/deploy/release.sh --env "$ENV_FILE" --config-only
  ```
- 예상 결과: Secret 파일 재배치, 재기동, 배포 확인 통과
- 판정 기준: `healthcheck.sh` `health.database` OK, `logs.sh --service api --since 5m --grep "password authentication failed"` 결과 없음
- 실패 시: 새 값이 Container에 반영되지 않았으면 다시 실행. 계속 실패하면 Step 1의 이전 값으로 env.local을 되돌리고 Step 3 → 4를 다시 (이전 값으로 원복)

#### Step 5. 기록한다

- 명령: `$OPS/ops.sh --env "$ENV_FILE" record secret-rotation "SI-01 app_rw 정기"` (Script가 `set-db-password` 기록을 자동으로 남긴다)
- 판정 기준: 이전 값 메모를 폐기했다

### 2.3 외부 서비스 Key·Hash Key 교체 (SI-03 ~ 07, 09)

| Step | 실행 위치 | 명령·작업 | 예상 결과 / 판정 | 실패 시 |
|---|---|---|---|---|
| 1 | 제공자 Console | 새 Key 발급 (이전 Key는 아직 유지) | 새 Key | - |
| 2 | 개발 PC | `src/env.<환경>.local` 해당 Key 교체 (Apple은 `.p8` 파일 경로) | 저장 | - |
| 3 | 개발 PC | `./src/deploy/release.sh --env "$ENV_FILE" --config-only --dry-run` → 실제 실행 (**중단 약 1분**) | 배포 확인 통과 | [runbook-config-change.md](runbook-config-change.md) Step 6 |
| 4 | 개발 PC | 기능 확인 : AI 분석 1회(SI-03), `ops.sh alert-test`(SI-04), SNS 로그인 1회(SI-05 ~ 07), Email Link 1회(SI-09) | 성공 | 이전 Key로 되돌리고 원인 확인 |
| 5 | 제공자 Console | 이전 Key 폐기 (Revoke) | 폐기됨 | - |
| 6 | 개발 PC | `ops.sh record secret-rotation "<SI> <사유>"` | 기록 | - |

### 2.4 Session Hash Key 교체 (SI-08)

| 방식 | 절차 | 결과 |
|---|---|---|
| 정기 (무중단) | ① `env.<환경>.local`에서 현재 `SESSION_HASH_KEY` 값을 `SESSION_HASH_KEY_PREVIOUS`로 옮기고 새 값 설정 → ② `release.sh --config-only` → ③ **30일 뒤** `SESSION_HASH_KEY_PREVIOUS`를 비우고 다시 `release.sh --config-only` → 각 단계 `ops.sh record secret-rotation` | 기존 Login Session 유지, 30일 안에 갱신되면서 새 Key로 전환 |
| 긴급 (유출) | `SESSION_HASH_KEY` 새 값, `SESSION_HASH_KEY_PREVIOUS` 비움 → `release.sh --config-only` → 필요 시 `ops.sh revoke-sessions --all --reason "<사유>"` | 모든 User 재로그인 (App 안 공지) |

## 3. TLS 인증서 갱신

Pub은 `EDGE_TLS_MODE=acme` — Caddy가 만료 30일 전에 자동 갱신한다 (SI-10). 운영자는 감시(MON-12)와 실패 원인 해결만 한다.

| Step | 실행 위치 | 명령 | 예상 결과 / 판정 | 실패 시 |
|---|---|---|---|---|
| 1 | 개발 PC | `$OPS/external-check.sh --env "$ENV_FILE"` | `external-check <환경> : OK (health 200 <ms>ms, cert <N>d)` — N 30 초과 OK | 2로 |
| 2 | 개발 PC | `$OPS/logs.sh --env "$ENV_FILE" --service edge --since 72h --grep acme` | 갱신 시도·오류 Log | 아래 표 |
| 3 | 개발 PC | 원인 해결 후 `$OPS/restart.sh --env "$ENV_FILE" --service edge` (**edge 중단 수 초**) | 10분 안에 `cert <N>d` 가 60 이상 | 아래 표 |
| 4 | 개발 PC | `ops.sh record cert-renewal "<원인·조치>"` | 기록 | - |

| 갱신 실패 원인 (Log 단서) | 조치 |
|---|---|
| DNS가 Host를 가리키지 않음 (`no such host`, `unauthorized`) | DNS A 기록 확인 (사용자, WA-56) |
| 80 Port 차단 (HTTP-01 Challenge 실패, `timeout during connect`) | Host·제공자 방화벽 80 허용 확인 |
| 발급 한도 (`rateLimited`) | 대기 (한도 해제 시각 Log 확인). 반복 재시작으로 한도를 더 쓰지 않는다 |
| `data/edge-data` 권한·Disk | [incident-response.md#disk-부족](incident-response.md#disk-부족), 소유자 확인 |

- 상세는 [docs/deploy/troubleshooting.md#인증서-발급-실패](../deploy/troubleshooting.md#인증서-발급-실패).
- 만료일 정기 확인 : 분기 ([checklist.md](checklist.md)). Test·Stage(`off`/`internal`)는 해당 없음.

## 4. 감사 Log·접속 기록 정기 검토 (월 1회)

| 검토 | 명령 | 판정 기준 | 이상 시 |
|---|---|---|---|
| 보안 감시 24시간 결과 | `$OPS/ops.sh --env "$ENV_FILE" security-report --daily` | `ALERT` 0, `DAILY` 항목은 원인 설명 가능 | 5절 |
| 운영자 작업 (AUDIT-OPS) | `tail -n 200 src/.ops-log/operations-<환경>.jsonl` 과 Host `logs/operations.jsonl` 대조 ([logging.md](logging.md) 3.4) | 모든 작업이 Operator가 아는 작업 | MON-11 대응 |
| 개인 데이터 조회 (AUDIT-OPS-006) | `$OPS/ops.sh --env "$ENV_FILE" audit-query --from <월초> --to <월말> --event-id AUDIT-OPS-006` | 모두 목적 기록 있음 | 목적 없는 조회 → 사고 기록 |
| 긴급 무효화·정리 종결 | `... audit-query ... --event-id AUDIT-OPS-007` | 각 건 사유 있음 | - |
| Host SSH 접속 | Host `sudo journalctl -u ssh --since "-31 days"` 에서 `Accepted` 줄의 계정·Key 지문 | 알고 있는 Key만, 허용 출발지(WA-70) 밖 접속 없음 | 7절 |
| 실패 로그인 급증 | 같은 Log의 `Failed`·`Invalid user` 수 | 방화벽이 허용 출발지만 열었으면 0에 가까움 | 방화벽 규칙 확인 |
| AI 사용량 (NFR-OPER-003) | `$OPS/ops.sh --env "$ENV_FILE" ai-usage --from <월초> --to <월말>` | Cap 도달 일수 0, 비용이 예산 안 | MON-07 대응 |

- 결과는 `ops.sh record audit-review "<월> 이상 없음"` (이상이 있으면 "이상 N건")으로 남긴다.

## 5. 보안 경보 대응

| MON | 내용 | 1차 대응 (명령) | 다음 |
|---|---|---|---|
| MON-00 | `security-report` 관리 명령 실패 (감시 중단) | `logs.sh --service api --since 30m --errors` | api 이상이면 [incident-response.md#서비스-기동-실패](incident-response.md#서비스-기동-실패) |
| MON-01 | 로그인 실패·대기 급증 | `audit-query --event-id AUDIT-AUTH-002` 출처 확인 → 특정 출처면 Host 방화벽 임시 거부 (사용자, `ops.sh record firewall-change "<요약>"`) | 출처 제한 설정 하향 ([runbook-config-change.md](runbook-config-change.md)) |
| MON-03 | 갱신 Credential 재사용 | `audit-query --event-id AUDIT-AUTH-006` 로 Account 확인 → `ops.sh revoke-sessions --account <ID> --reason "MON-03"` | 반복이면 Account 조사 |
| MON-04 | 다른 Account 접근 거부 반복 | Account·출처 확인 → `revoke-sessions --account <ID>` 또는 출처 차단 | - |
| MON-06 | 메일 발송 급증·실패 | `logs.sh --grep external_call` mail 확인 → 남용이면 발송 제한 설정 하향 | SMTP 제공자 상태 |
| MON-07 | AI 호출·비용 급증 | `ops.sh ai-usage` → `AI_DAILY_CAP` 활성·하향 ([runbook-config-change.md](runbook-config-change.md)) → 제공자 Console 사용량 상한 | Key 유출 의심이면 SI-03 즉시 교체 (2.3절) |
| MON-10 | 정리 실패 상한 도달 | 6절 Cleanup Task 처리 | - |
| MON-11 | 운영 기록 없는 Container 시작·작업 | ① Host `logs/operations.jsonl`·`deploy-history.tsv`와 개발 PC 사본 대조 ② `journalctl -u ssh` 접속 확인 ③ 본인 작업(기록 누락)이면 `ops.sh record` 보완 ④ 아니면 **침해 의심** → 7절 | Docker 자동 재시작(재부팅·OOM)이면 [incident-response.md#반복-재시작](incident-response.md#반복-재시작) |
| MON-12 | 인증서 만료 임박 | 3절 | - |
| MON-13 | Backup 실패 | [incident-response.md#backup-실패](incident-response.md#backup-실패) | - |
| MON-14 | 저장 공간 | [incident-response.md#disk-부족](incident-response.md#disk-부족) | - |
| MON-16 | Audit 기록 실패 | `logs.sh --grep audit_write_failed` → db 상태 | [incident-response.md#database-접속-실패](incident-response.md#database-접속-실패) |
| MON-17 | 공개 Health 실패 | [incident-response.md#host-응답-없음](incident-response.md#host-응답-없음) | - |
| MON-02, 05, 08, 09, 15 (일일 보고) | 집계 확인 | `audit-query`로 원인 확인, 같은 Account·출처 반복이면 위 대응 | - |

긴급 수단 (monitoring-design.md 5절) :

| 수단 | 명령 | 영향 | 기록 |
|---|---|---|---|
| 특정 Account Session 무효화 | `$OPS/ops.sh --env "$ENV_FILE" revoke-sessions --account <ACCOUNT_ID> --reason "<사유>"` | 해당 User 재로그인 | AUDIT-AUTH-005, OPS-007 |
| 전체 Session 무효화 | `... revoke-sessions --all --reason "<사유>"` (또는 2.4절 긴급) | 전체 재로그인 | 같음 |
| 출처 차단 | Host 방화벽 임시 거부 규칙 (사용자) | 해당 출처 | `ops.sh record firewall-change` |
| 서비스 일시 중단 | `$OPS/stop.sh --env "$ENV_FILE" --service edge` (외부 차단, OQ-OPS-016) | **전체 중단** | 자동 (AUDIT-OPS-001) |

## 6. 운영 관리 명령 (데이터 정리·개인 데이터 조회)

| 작업 | 명령 | 사용 시점 | 기록 |
|---|---|---|---|
| 정리 실패 목록 (MON-10, `cleanup.needs_operator`) | `$OPS/ops.sh --env "$ENV_FILE" cleanup-tasks` | 경보 시, 주간 | - |
| 수동 처리 후 종결 | 제공자 Console에서 연결 해제·삭제를 직접 처리한 뒤 `... close-cleanup-task --task <TASK_ID> --kind identity --reason "<처리 내용>"` → `MANUAL_CLOSED` (OQ-OPS-008) | 같음 | AUDIT-OPS-007 |
| 고아 행 확인 (`data.orphan_rows`) | `... orphan-check` | 경고 시 | - |
| Meal Photo 행·파일 대조 | `... photo-reconcile` (집계만) / `... photo-reconcile --delete-orphan-files` (행 없는 파일 삭제, **데이터 변경**) | 복원 후 자동, 월간 | 운영 기록 |
| 개인 데이터 조회 (문의 대응) | `... data-access --account <ACCOUNT_ID> --purpose "<문의 번호·목적>"` — Email Mask, 필요한 항목만 | User 문의·법적 요청 | AUDIT-OPS-006 |

- `close-cleanup-task`의 `--kind`는 `identity`(외부 연결 해제) 또는 `meal`(사진 파일 정리) 중 해당하는 것을 쓴다.
- 개인 데이터를 화면 밖(메일·채팅·문서)으로 옮기지 않는다. 문의 답변에는 필요한 사실만 쓴다.

## 7. 보안 사고 대응과 통지

monitoring-design.md 6절 흐름을 따른다.

| Step | 내용 | 명령·문서 | 기한 |
|---|---|---|---|
| 1 탐지·기록 시작 | 경보·신고·외부 통보 | `ops.sh record incident-start "보안 <요약>"` | 즉시 |
| 2 확인 | Audit·Log·운영 기록 조회 | 4절 명령, [logging.md](logging.md) 3절 | 1시간 |
| 3 차단 | 5절 긴급 수단, 필요하면 edge 중지 | 5절 | 확인 즉시 |
| 4 Secret 교체 | 관련 Secret 폐기·교체 (SI-08 긴급, SI-01·02면 Database 접근 기록 확인, SI-03이면 사용량 확인) | 2절 | 차단 직후 |
| 5 영향 범위 | 대상 Account 수, 데이터 종류 (Email, 식사 기록, 사진, 건강 관련 목표) | `audit-query`, `data-access` | 24시간 |
| 6 유출 판단 | 개인정보 유출이면 7.1 | - | 확인 즉시 |
| 7 복구 | 수정 배포, 필요 시 Backup 복원 | [docs/deploy/release-runbook.md](../deploy/release-runbook.md), [backup-restore.md](backup-restore.md) 4.2 | - |
| 8 사후 기록 | [incident-response.md](incident-response.md) 5절 양식 + 재발 방지 TASK | - | 1주 |

### 7.1 개인정보 유출 통지

- 개인정보 유출을 **알게 된 때부터 72시간 이내** 정보주체 통지와 관계 기관 신고를 판단한다 (국내 개인정보 보호법 기준으로 가정 — 정확한 기한·신고 대상 규모 기준은 출시 전 사용자 법률 검토 WA-55에서 확정, OQ-OPS-019).
- 통지 수단 : Email 로그인 User는 Account Email, SNS 로그인 User는 App 안 공지·Store 공지 (SEC-PRIV-009).
- 통지 내용 : 유출 항목, 시점·경위, 피해 최소화를 위해 User가 할 일(재로그인, 비밀번호 변경 해당 시), 대응 조치, 문의처.
- 기록 : 통지·신고 일시와 대상 수를 사고 기록에 남긴다.
