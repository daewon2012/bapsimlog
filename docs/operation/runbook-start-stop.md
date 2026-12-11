# 기동·중지·재시작·상태 확인 Runbook

- 목적: 배포된 Server System(Compose 서비스 `edge`, `api`, `worker`, `db`)의 상태를 확인하고 기동·중지·재시작한다.
- 사용 시점: 정기 점검, 장애 대응, Host 작업(OS 갱신·재부팅) 전후, 점검 공지 후 외부 차단
- 소요 시간(예상): 상태 확인 1분 / 기동·재시작 3분 / 중지 1분 / 재부팅 후 확인 10분
- 실행자 권한: Operator (Host 배포 계정, `docker` 그룹, sudo 불필요 — 재부팅만 sudo). Agent는 `env.test`만
- 사전 조건: [docs/deploy/first-time-setup.md](../deploy/first-time-setup.md) 완료, 첫 배포 완료(`current-version` 있음), 개발 PC `src/config/ssh_config` 별칭으로 접속 가능
- 서비스 영향: 상태 확인 없음 / 중지·재시작 **중단 있음** (전체 약 1분, 서비스별 수 초) / 데이터 변경 없음
- 실패 시 이동할 문서: [incident-response.md](incident-response.md)

Shell : 개발 PC Git Bash, 저장소 루트. 모든 Script는 `--dry-run`으로 실행할 명령만 미리 볼 수 있다.

## 0. 공통 준비

### Step 0. 대상 환경을 정한다

- 실행 위치: 개발 PC (Git Bash)
- 목적: 작업할 환경과 Script 위치를 Shell 변수로 정한다.
- 명령:
  ```bash
  ENV_FILE=env.test                 # env.stage, env.pub (사용자만)
  OPS=./src/script/operation
  ```
- 예상 결과: 출력 없음
- 판정 기준: `echo "$ENV_FILE"` 이 의도한 환경
- 실패 시: 해당 없음

## 1. 상태 확인

### Step 1. 상태를 조회한다

- 실행 위치: 개발 PC (SSH)
- 목적: 버전, 잠금, 서비스 상태·Health·재시작 수, 자원, Disk, 데이터 용량, Migration Revision, 최근 Backup을 한 번에 본다.
- 명령:
  ```bash
  $OPS/status.sh --env "$ENV_FILE"
  ```
- 예상 결과: `current-version=<버전>`, `lock=none`, 서비스 4개 `running` / `healthy`, `disk (DEPLOY_DIR) : NN% used`, `latest_backup=<오늘 BACKUP_ID>`
- 판정 기준: 하나라도 `exited`·`unhealthy`·`missing`이면 실패. Disk 70% 이상이면 경고, 80% 이상 위험 ([monitoring.md](monitoring.md) 2절)
- 실패 시: 서비스 이상 → [incident-response.md#서비스-기동-실패](incident-response.md#서비스-기동-실패), Disk → [incident-response.md#disk-부족](incident-response.md#disk-부족), `lock=` 값이 2시간 이상 → [docs/deploy/troubleshooting.md#잠금이-남아-있음](../deploy/troubleshooting.md#잠금이-남아-있음)

### Step 2. 감시 항목을 점검한다

- 실행 위치: 개발 PC (SSH)
- 목적: 감시 기준값을 넘은 항목만 확인한다.
- 명령:
  ```bash
  $OPS/healthcheck.sh --env "$ENV_FILE" --quiet
  ```
- 예상 결과: `healthcheck : 위험 0 / 경고 0 / 전체 N`, 종료 코드 0
- 판정 기준: 종료 코드 4이면 출력된 `WARN`·`CRIT` 항목을 [monitoring.md](monitoring.md) 2절 표의 조치 문서로 처리
- 실패 시: 종료 코드 1(접속·도구) → [docs/deploy/troubleshooting.md#ssh-접속-실패](../deploy/troubleshooting.md#ssh-접속-실패)

## 2. 전체 기동

- 사용 시점: 전체 중지(3절) 후, `stop.sh --down` 후, Host 재부팅 후 자동 기동이 안 되었을 때(5절)

### Step 1. 현재 상태를 확인한다

- 실행 위치: 개발 PC (SSH)
- 목적: 이미 실행 중인 서비스와 잠금 여부 확인
- 명령:
  ```bash
  $OPS/status.sh --env "$ENV_FILE"
  ```
- 예상 결과: 서비스가 `exited` 또는 `missing`, `lock=none`
- 판정 기준: `lock=` 값이 있으면 다른 배포·운영 작업 중이므로 기다린다
- 실패 시: 잠금 잔존 → [docs/deploy/troubleshooting.md#잠금이-남아-있음](../deploy/troubleshooting.md#잠금이-남아-있음)

### Step 2. 기동한다

- 실행 위치: 개발 PC (SSH)
- 목적: `db` → `api`·`worker` → `edge` 순서로 기동하고 Health를 기다린다 (`up -d --no-recreate`, 설정은 바꾸지 않음).
- 명령:
  ```bash
  $OPS/start.sh --env "$ENV_FILE"
  ```
- 예상 결과: `healthy : edge api worker db (NNs)`, `완료 : 기동`
- 판정 기준: 종료 코드 0. 종료 코드 4 = `HEALTH_TIMEOUT_SECONDS`(180초) 안에 healthy가 되지 않음
- 실패 시: [incident-response.md#서비스-기동-실패](incident-response.md#서비스-기동-실패)

### Step 3. 기동 후 확인한다

- 실행 위치: 개발 PC (SSH)
- 목적: 감시 항목 전체(Container, `/health`, 오류 Log, Backup, 인증서)와 Host 밖 공개 Health 확인
- 명령:
  ```bash
  $OPS/healthcheck.sh --env "$ENV_FILE" --quiet
  $OPS/external-check.sh --env "$ENV_FILE"
  ```
- 예상 결과: `위험 0 / 경고 0`, `external-check <env> : OK (health 200 NNms ...)`
- 판정 기준: 두 명령 모두 종료 코드 0
- 실패 시: [incident-response.md#응답-지연시간-초과](incident-response.md#응답-지연시간-초과)

## 3. 전체 중지 (서비스 중단)

### Step 1. 중지 전 확인한다

- 실행 위치: 개발 PC
- 목적: 사용자 영향과 진행 중 작업 확인
- 명령:
  ```bash
  $OPS/status.sh --env "$ENV_FILE"
  $OPS/logs.sh --env "$ENV_FILE" --service worker --since 10m --grep job_run
  ```
- 예상 결과: 잠금 없음. 최근 10분 `job_run` 이벤트(진행 중 Job)를 확인
- 판정 기준: Pub은 사전 공지(앱 공지·스토어 설명, 계획 점검은 24시간 전)를 했는가. Account Deletion Job은 중지해도 재기동 후 재시도된다 (멱등, WA-30)
- 실패 시: 공지 전이면 중지하지 않는다 (긴급 장애 대응은 예외, 사후 공지)

### Step 2. 중지한다

- 실행 위치: 개발 PC (SSH)
- 목적: `edge` → `api`·`worker` → `db` 순서로 중지
- 명령:
  ```bash
  $OPS/stop.sh --env "$ENV_FILE"            # 확인 지점에서 y (Pub은 환경 이름 pub 입력)
  # Container까지 지울 때 (Host 이전·Docker 갱신 전) : $OPS/stop.sh --env "$ENV_FILE" --down
  ```
- 예상 결과: `완료 : 중지 (<env>)`
- 판정 기준: 종료 코드 0. 8 = 확인 지점에서 중단(변경 없음)
- 실패 시: 특정 Container가 멈추지 않으면 Host에서 `docker ps`로 확인 후 [incident-response.md#서비스-기동-실패](incident-response.md#서비스-기동-실패)

### Step 3. 중지를 확인한다

- 실행 위치: 개발 PC (SSH)
- 목적: 모든 서비스가 멈췄는지 확인
- 명령:
  ```bash
  $OPS/status.sh --env "$ENV_FILE"
  ```
- 예상 결과: 4개 서비스 `exited` (또는 `--down`이면 `missing`)
- 판정 기준: `running`이 남아 있으면 실패
- 실패 시: Step 2 반복, 그래도 남으면 Host에서 `docker compose -p bapsimlog -f compose.yaml stop <서비스>`(v1은 `docker-compose`) 후 기록(`ops.sh record`)

## 4. 재시작

| 대상 | 명령 | 영향 |
|---|---|---|
| 서비스 1개 | `$OPS/restart.sh --env "$ENV_FILE" --service worker` | 해당 서비스만 수 초. `api`면 요청 실패 수 초, `db`면 api·worker 요청 실패 수 초 |
| 전체 | `$OPS/restart.sh --env "$ENV_FILE"` | 약 1분 중단 |

### Step 1. 재시작한다

- 실행 위치: 개발 PC (SSH)
- 목적: 프로세스 재시작 (Memory 누수 의심, 외부 연결 고착 등). `.env`를 다시 읽지 않는다 — 설정 변경은 [runbook-config-change.md](runbook-config-change.md)
- 명령:
  ```bash
  $OPS/restart.sh --env "$ENV_FILE" --service api      # 또는 --service 없이 전체
  ```
- 예상 결과: `healthy : edge api worker db`, `완료 : 재시작`
- 판정 기준: 종료 코드 0
- 실패 시: 종료 코드 4 → [incident-response.md#반복-재시작](incident-response.md#반복-재시작)

### Step 2. 재시작 후 확인한다

- 실행 위치: 개발 PC (SSH)
- 목적: 오류 Log가 계속 나오지 않는지 확인
- 명령:
  ```bash
  $OPS/logs.sh --env "$ENV_FILE" --since 5m --errors
  ```
- 예상 결과: 출력 없음 또는 재시작 직후 연결 오류 몇 줄
- 판정 기준: 재시작 2분 이후에도 오류가 분당 1건 이상이면 실패
- 실패 시: [incident-response.md](incident-response.md) 증상별 Playbook

## 5. Host 재부팅 후 복구 (NFR-AVAIL-003)

### Step 1. 재부팅 전 준비한다 (계획 재부팅만)

- 실행 위치: 개발 PC (SSH)
- 목적: 재부팅 직전 Backup과 기록
- 명령:
  ```bash
  $OPS/backup.sh --env "$ENV_FILE" --label manual --photos no
  $OPS/ops.sh --env "$ENV_FILE" record host-reboot "OS 갱신 후 재부팅"
  ```
- 예상 결과: `Backup 완료`, `기록 : host-reboot`
- 판정 기준: 종료 코드 0
- 실패 시: Backup 실패면 재부팅을 미루고 [incident-response.md#backup-실패](incident-response.md#backup-실패)

### Step 2. 재부팅한다

- 실행 위치: 배포 대상 Host (SSH 접속 후)
- 목적: OS 재부팅 (**서비스 중단 있음**, 약 2 ~ 5분)
- 명령:
  ```bash
  systemctl is-enabled docker        # enabled 확인
  sudo systemctl reboot
  ```
- 예상 결과: `enabled` 출력 후 접속 끊김
- 판정 기준: `enabled`가 아니면 재부팅 전에 `sudo systemctl enable docker`
- 실패 시: 해당 없음

### Step 3. 자동 기동을 확인한다

- 실행 위치: 개발 PC (SSH) — 재부팅 3분 후
- 목적: Operator 조작 없이 모든 서비스가 healthy인지 확인 (`restart: unless-stopped`)
- 명령:
  ```bash
  $OPS/healthcheck.sh --env "$ENV_FILE" --quiet
  ```
- 예상 결과: 종료 코드 0 (`restart.*`는 재부팅으로 늘지 않는다 — 재부팅은 Container 재시작 횟수에 포함되지 않음)
- 판정 기준: `container.*` CRIT이 있으면 자동 기동 실패
- 실패 시: Step 4

### Step 4. (자동 기동 실패 시) 수동 기동한다

- 실행 위치: 개발 PC (SSH)
- 목적: 멈춘 서비스를 기동
- 명령:
  ```bash
  $OPS/start.sh --env "$ENV_FILE"
  ```
- 예상 결과: `완료 : 기동`
- 판정 기준: 종료 코드 0. 이후 `stop.sh`로 멈춘 서비스는 재부팅 후에도 멈춘 상태로 남는다(`unless-stopped`)는 점을 기록에 남긴다
- 실패 시: [incident-response.md#서비스-기동-실패](incident-response.md#서비스-기동-실패)

## 6. 점검용 외부 차단 (edge만 중지)

계획 점검(Host 작업, 데이터 확인) 중 외부 요청만 막고 내부 서비스는 유지한다. S1 App은 연결 오류 안내(FR-COM-001)를 보인다.

| Step | 실행 위치 | 명령 | 예상 결과 / 판정 | 실패 시 |
|---|---|---|---|---|
| 1. 차단 | 개발 PC | `$OPS/stop.sh --env "$ENV_FILE" --service edge` | `완료 : 중지`, 외부 `external-check.sh` 실패(CRIT)가 정상 | 3절 Step 3 |
| 2. 작업 | - | 계획한 작업 수행, `ops.sh record` 로 기록 | - | - |
| 3. 개방 | 개발 PC | `$OPS/start.sh --env "$ENV_FILE" --service edge` | `healthy`, `external-check.sh` OK | [incident-response.md#서비스-기동-실패](incident-response.md#서비스-기동-실패) |

## 7. 기록

모든 기동·중지·재시작은 Script가 Host `logs/operations.jsonl`과 개발 PC `src/.ops-log/operations-<환경>.jsonl`에 일시, RUN_ID, 작업자, 대상, 결과를 자동 기록한다 (CTRL-LOG-005). Host에서 직접 실행한 명령은 `$OPS/ops.sh --env "$ENV_FILE" record <action> "<내용>"`으로 남긴다.
