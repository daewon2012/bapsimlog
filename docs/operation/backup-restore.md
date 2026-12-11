# Backup·복원 (Backup·Restore)

- 작성 : TASK-00000012 (2026-12-12)
- 입력 : WA-35 (하루 1회, 14일, RPO 24시간, RTO 4시간), WA-40 (삭제 데이터와 Backup, 복원 후 재삭제), WA-56 (Host 밖 위치 TBD), [data-protection-design.md](../architecture/security/data-protection-design.md) 9절, [secret-controls.md](../architecture/security/secret-controls.md) SI-11·12, NFR-BACKUP-001 ~ 005
- Script : `src/script/operation/backup.sh`, `restore.sh` (Host 쪽 `remote/host-ops.sh`)

## 1. Backup 대상·방식·주기

| 대상 | 방식 | 주기·시각 | 서비스 영향 | 보관 | 근거 |
|---|---|---|---|---|---|
| Database (`bapsimlog`, Audit·Account Deletion Record 포함) | `db` Container 안 `pg_dump -Fc -U migration_owner` → **age 공개 Key 암호화** Pipe → `db.dump.age` (평문 파일 없음) | 매일 03:30 (`CRON_BACKUP`), Migration 직전(`pre-migrate`), 복원 직전(`pre-restore`), 수동(`manual`) | 없음 (`pg_dump`는 일관된 Snapshot, 쓰기 막지 않음) | 14일 | WA-35, NFR-BACKUP-001 |
| Meal Photo (`data/meal-photos`) | `tar` → age 암호화 → `photos.tar.age`. **7일마다 전체, 그 사이는 증분**(직전 사진 Backup 시작 10분 전 이후 바뀐 파일) | Database와 같은 실행 (`OPS_BACKUP_PHOTOS=yes`) | 없음 | 14일 (전체 2개 이상이 항상 남는다) | Q-80 가정 (NFR-BACKUP-002) |
| 설정 (`env.<환경>`, `compose.yaml`, `edge/Caddyfile`) | Git 저장소 (Secret 없음) + Release 패키지 (`releases/<버전>/`) | 변경 시 Commit | 없음 | Git 이력 | - |
| Secret (`env.<환경>.local`, Apple Key 파일) | **Backup하지 않는다.** Operator가 개발 PC 밖 Offline 매체(암호화)에 보관 | 변경 시 | - | - | secret-controls.md |
| TLS 인증서 (`data/edge-data`) | Backup하지 않는다 — Caddy가 새 Host에서 다시 발급 (ACME) | - | - | - | SI-10 |
| 운영·배포 기록 (`logs/`) | 개발 PC 사본 `src/.ops-log/` (Script가 매번 Append) | 실행 시 | 없음 | 1년 | CTRL-LOG-005 |
| Backup 개인 Key (SI-11) | Offline 매체 2개 (서로 다른 장소) | Key 생성 시 | - | Key를 쓴 Backup이 모두 만료될 때까지 + 이전 Key 1개 | 3.2절 |

Backup 1개의 구조 (Host `OPS_BACKUP_DIR/<BACKUP_ID>/`, BACKUP_ID = `YYYYMMDDTHHMMSSZ-<daily|manual|pre-migrate|pre-restore>`, UTC):

```text
20261212T183000Z-daily/
├── db.dump.age        # pg_dump custom 형식, age 암호화
├── photos.tar.age     # (사진 포함 시) 전체 또는 증분
├── manifest.txt       # BackupId, Env, CreatedAt, AppVersion, MigrationRevision, Includes, RecipientSha256, PhotosMode/Base/Since
├── sha256sums.txt     # *.age, manifest.txt
└── status             # Result=OK, Offsite=OK|FAILED|PENDING|NONE
```

- 성공 판정 (Script가 자동 확인) : Dump 크기 1024 Byte 이상, 모든 `.age` 파일 Header `age-encryption.org/v1`, SHA-256 대조 통과, `*.partial` → 완료 디렉터리 이동. 하나라도 실패하면 `Result`가 없고 MON-13 경보.
- 정리 : 14일 초과분 자동 삭제 (`backup --prune`, 매 Backup 후·주간 cleanup). **가장 최근 1개는 기간이 지나도 남긴다** (Backup이 연속 실패해도 마지막 복원 지점 유지).

## 2. 보관 위치 (운영 Host와 분리)

| 단계 | 위치 | 설정 | 상태 |
|---|---|---|---|
| 1차 | Host `OPS_BACKUP_DIR` (`/var/backups/bapsimlog`, 운영 데이터 `{DEPLOY_DIR}/data` 밖) | env 파일 [운영] | 기본 |
| 2차 (권장) | Host 밖 저장소 `OPS_BACKUP_OFFSITE=<SSH 별칭>:<경로>` — Backup 직후 `scp` + 원격 SHA-256 대조, 실패 시 MON-13 | Host `~/.ssh/config` 별칭, Credential SI-12 | **TBD (WA-56)** |
| 2차 (Offsite 결정 전) | 개발 PC `OPS_LOCAL_BACKUP_DIR` (기본 `~/bapsimlog-backups/<환경>`, 저장소 밖) — `backup.sh --pull latest` **매일** ([checklist.md](checklist.md) 일일). 사진 증분 묶음을 복원하려면 기준 전체부터 매일 사본이 모두 있어야 하므로 빠진 날은 `--pull <ID>`로 채운다 | - | 임시 |

- Backup 파일은 암호화되어 있으므로 Host 밖 저장소·개발 PC에 그대로 두어도 개인 Key 없이는 읽을 수 없다.
- 같은 Disk 경고 : `status.sh --check`가 Backup 디렉터리와 운영 데이터가 같은 파일 시스템이면 `WARN`을 출력한다. 이때 2차 보관이 없으면 Disk 고장 시 RPO를 지킬 수 없다.

## 3. 암호화와 Host 준비

### 3.1 Host 준비 (Host마다 1회, 첫 배포 후)

| Step | 실행 위치 | 명령 | 예상 결과 / 판정 | 실패 시 |
|---|---|---|---|---|
| 1 | 개발 PC | 3.2절 Key 생성 (환경마다 Key 쌍 1개) | `src/config/backup-recipient.<환경>.pub` 파일 (공개 Key 한 줄 `age1...`) | - |
| 2 | Host (SSH, sudo) | `sudo apt-get install -y age` | `age --version` 1.x | 패키지가 없으면 age 공식 Release 바이너리(amd64, WA-58)를 `/usr/local/bin`에 설치 |
| 3 | Host (SSH, sudo) | `sudo install -d -m 700 -o "$(id -un)" -g "$(id -gn)" /var/backups/bapsimlog` | 디렉터리 소유자 = 배포 계정, 700 | 다른 경로를 쓰면 `OPS_BACKUP_DIR`도 바꾼다 |
| 4 | 개발 PC | `$OPS/status.sh --env "$ENV_FILE" --check` | `check OK` (운영 Script가 `ops.env`, `ops/backup-recipient.pub`, `bin/host-ops.sh`를 Host에 설치) | `FAIL` 줄의 항목을 준비 |
| 5 | 개발 PC | `$OPS/backup.sh --env "$ENV_FILE" --label manual` | `Backup 완료 : <BACKUP_ID> (... MB, db,photos, revision ...)` | 출력된 `BACKUP_FAILED` 이유 → [incident-response.md#backup-실패](incident-response.md#backup-실패) |
| 6 | 개발 PC | `$OPS/schedule.sh --env "$ENV_FILE" --install` | Cron 등록 ([monitoring.md](monitoring.md) 6절) | - |
| 7 | 개발 PC | 4.2절 복원을 **Test Host에서 1회** 실행 (복원 훈련 첫 회, 7절) | 성공 기록 | 4.4절 |

### 3.2 Backup Key 생성 (SI-11)

- 실행 위치 : 개발 PC (Git Bash). 개인 Key 파일은 **저장소 밖**, 화면에 내용을 출력하지 않는다.
- 명령 (age 설치 : `winget install FiloSottile.age` 또는 age 공식 Release):
  ```bash
  ENV_NAME=test    # stage, pub
  umask 077
  age-keygen -o "/<Offline 매체>/backup-$ENV_NAME-$(date +%Y).agekey" 2> /dev/null
  age-keygen -y "/<Offline 매체>/backup-$ENV_NAME-$(date +%Y).agekey" > "src/config/backup-recipient.$ENV_NAME.pub"
  ```
- 예상 결과 : 공개 Key 파일 1줄 (`age1` 시작). 공개 Key는 Secret이 아니며 저장소에 Commit한다.
- 판정 기준 : 개인 Key 파일이 Offline 매체 2개에 있고, 개발 PC 내부 Disk에는 남지 않는다. `.gitignore`가 `*.agekey`를 제외한다.
- Key 교체 : 연 1회 새 Key 쌍 → 공개 Key 파일 교체 → 다음 운영 Script 실행 때 Host 반영. **이전 개인 Key는 그 Key로 만든 Backup이 모두 만료(14일)된 뒤에도 1년 보관**한다 (Offline 사본 복원 대비). manifest의 `RecipientSha256`으로 어느 Key인지 구분한다 ([security-operations.md](security-operations.md) 2절).

## 4. Backup·복원 Runbook

### 4.1 수동 Backup과 확인

| Step | 실행 위치 | 명령 | 예상 결과 | 판정 기준 | 실패 시 |
|---|---|---|---|---|---|
| 1 | 개발 PC | `$OPS/backup.sh --env "$ENV_FILE" --label manual` | `Backup 완료 : <ID>` | 종료 코드 0 | [incident-response.md#backup-실패](incident-response.md#backup-실패) |
| 2 | 개발 PC | `$OPS/backup.sh --env "$ENV_FILE" --list` | 목록 맨 아래 `<ID> OK db,photos full(또는 incremental) <버전> <Revision> <MB>` | `OK`, 크기가 직전 Backup의 50% ~ 200% | 크기가 크게 다르면 `status.sh`로 데이터 용량 확인 |
| 3 | 개발 PC | `$OPS/backup.sh --env "$ENV_FILE" --verify <ID>` | 파일마다 `<파일>: OK`, 이어서 manifest 내용 | 종료 코드 0 | 종료 코드 4 → 그 Backup은 쓰지 않는다, 다시 Backup |
| 4 | 개발 PC | `$OPS/backup.sh --env "$ENV_FILE" --pull latest` (또는 `--pull <ID>`) | 파일마다 `<파일>: OK` (개발 PC 사본 대조) | `OPS_LOCAL_BACKUP_DIR/<ID>/` 존재, 종료 코드 0 | 종료 코드 3 → SSH 확인 |

### 4.2 복원 (특정 Backup 시점으로 되돌리기)

- 목적: Database(필요하면 Meal Photo)를 지정 Backup 시점으로 되돌리고, 그 사이 삭제된 Account를 다시 삭제한 뒤 서비스를 연다.
- 사용 시점: 데이터 손상·잘못된 Migration·Host 장애 복구, 복원 훈련
- 소요 시간(예상): Database 1GB 기준 30분, 사진 포함 1 ~ 2시간 (RTO 4시간 안)
- 실행자 권한: Operator. 개인 Key(Offline 매체)를 가진 사람. Agent는 Test Host 훈련만
- 사전 조건: 개발 PC에 `age`, 복원할 Backup이 Host 또는 개발 PC(`OPS_LOCAL_BACKUP_DIR`)에 있음, 운영 중 버전(`current-version`) 존재
- 서비스 영향: **중단 있음** (Step 6 ~ 11, 30분 ~ 2시간), **데이터 변경 있음** (Backup 시점 이후 Database 변경은 사라진다)
- 실패 시 이동할 문서: 4.4절

`restore.sh`가 Step 1 ~ 11을 순서대로 실행한다. 아래는 Script의 각 단계와 Operator가 확인할 내용이다.

#### Step 0. 복원할 Backup과 개인 Key를 준비한다

- 실행 위치: 개발 PC
- 목적: 복원 지점을 정하고 개인 Key 매체를 연결한다.
- 명령:
  ```bash
  ENV_FILE=env.test; OPS=./src/script/operation
  $OPS/backup.sh --env "$ENV_FILE" --list
  BACKUP_ID=20261212T183000Z-daily            # 목록에서 선택 (문제 발생 직전의 OK Backup)
  AGE_IDENTITY=/<Offline 매체>/backup-test-2026.agekey
  ```
- 예상 결과: 목록에 `BACKUP_ID`가 `OK`로 있다
- 판정 기준: manifest의 `RecipientSha256`과 개인 Key가 짝인지는 Step 2에서 확인된다
- 실패 시: Host에 없으면 Host 밖 저장소에서 `OPS_LOCAL_BACKUP_DIR/<BACKUP_ID>/`로 복사해 둔다

#### Step 0-1. Dry-run으로 순서를 확인한다

- 실행 위치: 개발 PC
- 명령:
  ```bash
  $OPS/restore.sh --env "$ENV_FILE" --backup "$BACKUP_ID" --identity "$AGE_IDENTITY" --dry-run
  ```
- 예상 결과: Step 1 ~ 11의 명령 목록, 사진 묶음(`전체 → 증분`) 목록, 종료 코드 0
- 판정 기준: 대상 환경·BACKUP_ID·사진 모드가 의도와 같다
- 실패 시: 종료 코드 9 → 인자 확인, 5 → 환경·Backup 환경 불일치 (6절)

#### Step 1 ~ 3. 사본·Key·사진 묶음 확인, 잠금, **확인 지점**

- 실행 위치: 개발 PC → Host (SSH)
- 명령:
  ```bash
  $OPS/restore.sh --env "$ENV_FILE" --backup "$BACKUP_ID" --identity "$AGE_IDENTITY"
  ```
- 예상 결과: `manifest : CreatedAt=... Env=test Includes=db,photos ...`, `복호화 시험 OK`, `사진 묶음 : <전체 ID> <증분 ID>...`, 확인 질문 (환경 이름 입력)
- 판정 기준: 이 단계까지는 서비스 영향이 없다. 확인 질문에서 `CreatedAt`이 복원하려는 시점인지 확인한다
- 실패 시: `BACKUP_INTEGRITY_MISMATCH`(종료 코드 2) → 다른 Backup 또는 Host 밖 사본. `복호화 실패`(1) → 맞는 개인 Key. `PHOTO_CHAIN_BROKEN`(7) → `--photos-from <더 최근 Backup>` 또는 `--photos skip`. 모두 **변경 없음**

#### Step 4. 현재 상태 Backup (pre-restore)

- 예상 결과: `Backup 완료 : <ID>-pre-restore` (Database만)
- 판정 기준: 복원이 잘못되면 이 Backup으로 되돌릴 수 있다
- 실패 시: Database 손상으로 Dump가 안 되면 `--skip-pre-backup`을 붙여 처음부터 다시 실행 (되돌릴 지점이 없어지므로 기록에 남긴다)

#### Step 5. Backup 이후 삭제된 Account 수집

- 예상 결과: `Backup 이후 삭제 Account N건 수집 (ID만)` — 현재 Database의 Account Deletion Record·AUDIT-USER-002에서 `CreatedAt` 이후 삭제분
- 판정 기준: Host `restore/<RUN_ID>/deleted-accounts.txt` (600, Account ID만, 완료 시 삭제)
- 실패 시: `WARN 현재 Database에서 삭제 목록을 가져오지 못했다`(Database 손상·Host 상실) → Backup 이후 삭제 요청을 다른 경로(지원 메일 기록, 개발 PC 운영 기록)에서 Account ID로 모아 파일 한 줄에 하나씩 만들고 `--deleted-ids-file <파일>`로 다시 실행. 모을 수 없으면 기록에 "삭제 목록 공백 (Backup 시점 ~ 장애 시점)"을 남긴다 (OQ-OPS-018)

#### Step 6 ~ 7. 서비스 닫기, Database 교체 (**중단·데이터 변경**)

- 예상 결과: `서비스 닫기 : edge → api·worker 중지`, `Database 교체`, `restored_revision=<Backup 당시 Revision>`
- 판정 기준: 개인 Key 복호화는 개발 PC에서, 복호화된 Stream은 ssh 표준 입력으로만 전달된다 (Host에 평문 파일 없음)
- 실패 시: `RESTORE_DB_FAILED` → 4.4절 ①

#### Step 8. Meal Photo 복원

- 예상 결과: `사진 적용 : <전체 ID> (missing-only)` → 증분 ID들 (missing-only)
- 판정 기준: 기본 `missing-only` = Host에 없는 파일만 복원 (현재 파일 유지). 사진 디렉터리 자체가 손상되었으면 `--photos replace`
- 실패 시: `RESTORE_PHOTOS_FAILED` → 4.4절 ②

#### Step 9. Schema를 운영 버전에 맞춘다

- 예상 결과: `Migration 완료 : <Backup Revision> → <운영 Head>` 또는 `변경 없음`
- 판정 기준: Backup이 이전 버전에서 만들어졌어도 운영 중 Image의 Head로 올린다 (Down Migration은 하지 않는다)
- 실패 시: [runbook-schema-migration.md](runbook-schema-migration.md) 5절. 서비스는 닫힌 상태로 둔다

#### Step 10. 재삭제 (WA-40, **edge 닫힌 상태**)

- 예상 결과: api·worker 기동 → `redelete-accounts` 출력 `redeleted=N`, `remaining_deleted_accounts=0` → `photo-reconcile` 결과 (행 없는 파일 삭제 수, 파일 없는 행 수)
- 판정 기준: `remaining_deleted_accounts=0`이 아니면 Script가 **edge를 열지 않고** 중단한다 (NFR-BACKUP-004)
- 실패 시: 4.4절 ③

#### Step 11. 서비스 개방·확인

- 예상 결과: 전체 기동, `verify` 통과, `완료 : 복원`
- 판정 기준: `healthcheck.sh --env "$ENV_FILE"` 위험 0, App에서 로그인·기록 조회 1회 (Test는 Agent, Pub은 Operator)
- 실패 시: [incident-response.md](incident-response.md)

#### Step 12. 기록한다

- 명령: 4.3절 양식을 `ops.sh record restore "<요약>"`으로 남기고, 상세는 TASK 또는 사고 기록 문서에 둔다
- 판정 기준: 4.3절 항목 모두 기록

### 4.3 복원 기록 양식

```text
복원 일시 (시작~종료, 중단 시간) :
환경 / Host 별칭 :
작업자 :
사유 (장애 번호 / 훈련) :
BACKUP_ID / CreatedAt / AppVersion / MigrationRevision :
사진 : 모드 (missing-only|replace|skip), 묶음 ID 목록
pre-restore Backup ID (또는 생략 사유) :
재삭제 : 수집 N건, 추가 파일 N건, remaining_deleted_accounts=0
photo-reconcile : 행 없는 파일 삭제 N, 파일 없는 행 N
데이터 손실 범위 (Backup 시점 ~ 장애 시점) :
결과 / RTO 달성 여부 (4시간) :
후속 조치 (TASK 후보) :
```

### 4.4 복원 실패 시

| 상황 | 상태 | 조치 |
|---|---|---|
| ① Database 교체 실패 (`RESTORE_DB_FAILED`) | 서비스 닫힘, Database 비어 있거나 일부 | 원인(Disk 부족, Dump 손상) 해결 후 같은 Backup으로 다시. 같은 Backup이 계속 실패하면 직전 Backup 또는 `<ID>-pre-restore`로 복원 (`--skip-pre-backup` 사용 — Database가 비어 있으므로) |
| ② 사진 복원 실패 | Database는 복원됨, 서비스 닫힘 | `--photos-from`을 다른 Backup으로 바꿔 다시, 또는 `--photos skip`으로 진행 후 파일 없는 행은 `photo-reconcile`이 집계 (App은 사진 없음 표시, OQ-OPS-007) |
| ③ 재삭제 실패, 잔존 1건 이상 | 서비스 닫힘 (edge 중지) | `logs.sh --service api --since 30m --errors`로 원인 확인 → `ops.sh --env "$ENV_FILE" cleanup-tasks` → 수정 후 `restore.sh` 대신 Host 명령 재실행은 하지 않고 **같은 Backup으로 restore.sh 전체를 다시** 실행 (`--skip-pre-backup`, 이미 pre-restore가 있음). 외부 연결 해제 실패는 Cleanup Task로 남고 잔존 수에는 포함되지 않는다 |
| ④ 확인(verify) 실패 | 서비스 열림 | [incident-response.md](incident-response.md). 필요하면 `<ID>-pre-restore`로 다시 복원 |
| ⑤ 개인 Key 분실 | 복원 불가 | 다른 Offline 사본 확인. 모두 없으면 해당 Key의 Backup은 사용할 수 없다 → 즉시 새 Key 쌍 생성(3.2절) 후 새 Backup |

## 5. Host 상실 시 전체 복구 (RTO 4시간)

| Step | 실행 위치 | 내용 | 문서 | 예상 시간 |
|---|---|---|---|---|
| 1 | - | 장애 판정·기록 시작 ([incident-response.md#host-응답-없음](incident-response.md#host-응답-없음)) | - | 15분 |
| 2 | 새 Host | OS·Docker·방화벽·배포 계정 준비 | [docs/deploy/first-time-setup.md](../deploy/first-time-setup.md) | 60분 |
| 3 | 개발 PC | 최근 Backup을 `OPS_LOCAL_BACKUP_DIR/<ID>/`에 준비 (Host 밖 저장소 또는 개발 PC 사본) | 2절 | 15분 |
| 4 | 개발 PC / 새 Host | 3.1절 Step 2 ~ 4 (age, Backup 디렉터리, `--check`) | 3.1절 | 15분 |
| 5 | 개발 PC | Backup의 `AppVersion`으로 `migrate.sh --initial` → `release.sh` (빈 Schema로 첫 배포) | [runbook-schema-migration.md](runbook-schema-migration.md) 4.1 | 30분 |
| 6 | 개발 PC | **DNS를 새 Host로 바꾸기 전**에 4.2절 복원 (Step 5는 새 Database가 비어 있어 0건 → 삭제 목록 공백 처리) | 4.2절 | 60분 |
| 7 | 개발 PC | DNS·방화벽 전환, 인증서 발급 확인 (`external-check.sh`) | [docs/deploy/troubleshooting.md#인증서-발급-실패](../deploy/troubleshooting.md#인증서-발급-실패) | 30분 |
| 8 | 개발 PC | `schedule.sh --install`, `alert-test`, 기록 | [monitoring.md](monitoring.md) 6절 | 15분 |

- RPO : 마지막 OK Backup 시점 (최대 24시간 + 2시간 여유, `BACKUP_MAX_AGE_HOURS=26`). Host 밖 사본이 없으면 Host 상실 시 RPO를 지킬 수 없다 → 2절 2차 보관이 필수다.
- Backup 버전 차이 : 운영 버전이 Backup의 `AppVersion`보다 새로우면 Step 5를 운영 버전으로 하고, 4.2 Step 9가 Schema를 올린다.

## 6. 다른 환경 Backup 복원 (EXC-SEC-002)

- 기본 : 각 환경은 자기 Backup만 복원한다. `restore.sh`는 manifest `Env`가 대상과 다르면 종료 코드 5로 중단한다.
- Pub Backup을 Test Host에 복원해 확인하는 경우만 `--allow-cross-env`를 쓴다. 조건 : Test `env.test`에 `EXTERNAL_SENDING_DISABLED=true` 적용 후 실행, Pub 개인 Key는 Operator만 사용, 확인 직후 Test Database·사진 초기화(빈 Backup 복원 또는 `stop.sh --down` 후 data 삭제 — 사용자 승인), `ops.sh record cross-env-restore "<요약>"`.
- **다른 환경 Backup을 Pub에 복원하는 것은 Script가 거부한다.**

## 7. 복원 훈련

| 항목 | 결정 |
|---|---|
| 주기 | Test Host : **분기 1회** (Test 자신의 Backup). Pub Backup 확인 : **반기 1회**, EXC-SEC-002 조건으로 Test Host에서 (OQ-OPS-012) |
| 절차 | 4.2절 전체를 Test Host에서 실행. 훈련 전 Test에 `manual` Backup → 계정 1개 삭제(App 또는 관리 명령) → 그 이전 Backup으로 복원 → 삭제한 계정이 다시 삭제되었는지(`remaining_deleted_accounts=0`, 로그인 불가) 확인 |
| 측정 | 시작 ~ Step 11 완료 시간 (RTO 4시간 대비), Backup 나이 (RPO 24시간 대비) |
| 기록 | 4.3절 양식 + `ops.sh record restore-drill "<요약>"` |
| 실패 시 | Runbook·Script 수정 TASK 후보로 남기고 다음 달 다시 훈련 |

## 8. 삭제 데이터와 Backup (WA-40)

```mermaid
sequenceDiagram
    participant OP as Operator (개발 PC)
    participant H as host-ops.sh (Host)
    participant API as api (admin 명령)
    participant DB as db
    OP->>H: restore-prepare (Backup CreatedAt)
    H->>API: export-deleted-accounts --since CreatedAt
    API->>DB: 현재 Database의 Deletion Record·AUDIT-USER-002
    API-->>H: Account ID 목록 (ID만)
    OP->>H: restore-close (edge·api·worker 중지)
    OP->>H: age -d (개발 PC) | restore-db-load (표준 입력)
    H->>DB: dropdb → createdb → pg_restore
    OP->>H: restore-photos-load (전체 → 증분)
    OP->>H: migrate-apply (운영 Head)
    OP->>H: restore-redelete
    H->>API: redelete-accounts --ids-stdin (수집 ID + 복원본 Deletion Record 전체)
    API->>DB: Account·Meal·사진 삭제, 외부 연결 해제는 Cleanup Task
    API-->>H: remaining_deleted_accounts=0
    H->>API: photo-reconcile --delete-orphan-files
    OP->>H: restore-open (edge 기동)
```

- Backup 안의 삭제된 User 데이터는 보관 기간 14일 만료 시 Backup과 함께 사라진다. 그 전에 복원하면 위 순서로 서비스를 열기 전에 다시 삭제한다 (개인정보처리방침 고지는 WA-40 · WA-55).
- 재삭제는 Account Deletion Record(Account ID·삭제 일시만)를 근거로 한다. Account Deletion Record는 1년 보관되며 14일 이전 행은 지우지 않는다 (monitoring-design.md 2절).
- 사진 : `missing-only` 복원은 현재 Host에 남은 파일을 유지하고 없는 파일만 채운다. 복원된 Database에 행이 없는 파일(Backup 이후 생긴 사진, 재삭제된 Account의 사진)은 `photo-reconcile --delete-orphan-files`가 지운다.
