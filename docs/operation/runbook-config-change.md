# 설정 변경 Runbook

- 목적: 운영 중인 버전을 바꾸지 않고 Application 설정(배포 환경별 env 파일 → Host `.env`), 운영 설정(`OPS_*`, `operation.conf` → Host `ops.env`·Cron)을 바꾼다.
- 사용 시점: Recognition Limit·Daily AI Call Cap·`AI_MODEL`·`MIN_SUPPORTED_APP_VERSION` 등 값 변경 (NFR-OPER-002, 003), 경보 수신 주소·Backup 위치 변경, 감시 기준값·Cron 주기 변경
- 소요 시간(예상): 10분
- 실행자 권한: Operator (개발 PC 저장소, Host 배포 계정). Agent는 `env.test`만
- 사전 조건: 진행 중인 배포·운영 작업 없음 (잠금 없음), 변경 내용과 이유를 정함
- 서비스 영향: Application 설정 — **중단 있음** (전체 재기동 수십 초) / 운영 설정 — 없음 / 데이터 변경 없음
- 실패 시 이동할 문서: [docs/deploy/rollback-runbook.md](../deploy/rollback-runbook.md) 4절 (R-설정), [incident-response.md](incident-response.md)

Shell : 개발 PC Git Bash, 저장소 루트.

## 1. 변경 종류와 방법

| 변경 | 수정 파일 | 적용 방법 | 서비스 영향 |
|---|---|---|---|
| Application 설정 값 | `src/env.<환경>` [Application] 영역 | `release.sh --env <파일> --config-only` (2절) | 재기동 수십 초 |
| Secret | `src/env.<환경>.local` | [security-operations.md](security-operations.md) 2절 (Secret 교체 Runbook) | 재기동 수십 초 |
| 운영 설정 `OPS_*` | `src/env.<환경>` [운영] 영역 | 다음 운영 Script 실행 시 Host `ops.env` 자동 갱신 → `schedule.sh --install`로 즉시 반영 (3절) | 없음 |
| 감시 기준값·Cron 주기 | `src/script/operation/operation.conf` | 3절과 같음 (모든 환경에 적용) | 없음 |
| Compose·Caddyfile | `src/deploy/compose.yaml`, `src/deploy/edge/` | **새 버전** Build·배포 ([docs/deploy/release-runbook.md](../deploy/release-runbook.md)) | 배포와 같음 |
| [배포 대상] 영역 (Host 별칭·경로) | `src/env.<환경>` | 다음 Script 실행부터. `DEPLOY_DIR` 변경은 새 Host 최초 준비와 같다 | - |

**규칙**

- 설정 변경과 배포가 겹치지 않게 한다 : `release.sh --config-only`는 배포 잠금(`.deploy.lock`)을 잡으므로 다른 배포·되돌리기·운영 작업(start/stop/restart/restore/migrate)과 동시에 실행되지 않는다. 잠금이 있으면 종료 코드 7로 중단된다.
- 새 버전 배포 직전·직후에 설정 변경을 함께 하지 않는다 (원인 구분). 같은 날 해야 하면 배포 → 확인 → 설정 변경 순서로 따로 실행한다.
- 변경 순서 : `env.test` 적용·확인 → `env.pub` (→ `env.stage`).
- 변경 전 env 파일은 Git으로 이력이 남는다. Commit 메시지에 변경 이유를 적는다 (Secret 파일 `*.local`은 Git 밖 — Operator 저장소 밖 Backup).
- Key 이름 단위 변경 기록은 Host `logs/config-changes.log`(값 없음, AUDIT-OPS-002)에 자동으로 남는다.

## 2. Application 설정 변경

### Step 0. 대상 환경을 정한다

- 실행 위치: 개발 PC
- 목적: 대상 환경 지정
- 명령:
  ```bash
  ENV_FILE=env.test     # 확인 후 env.pub
  OPS=./src/script/operation
  ```
- 예상 결과: 출력 없음
- 판정 기준: 해당 없음
- 실패 시: 해당 없음

### Step 1. 현재 상태와 직전 설정을 확인한다

- 실행 위치: 개발 PC (SSH)
- 목적: 정상 상태에서 시작하는지 확인 (변경 전 Backup = Host `.env`는 적용 시 자동으로 `.env.prev`가 된다)
- 명령:
  ```bash
  $OPS/healthcheck.sh --env "$ENV_FILE" --quiet
  git diff -- "src/$ENV_FILE"
  ```
- 예상 결과: `위험 0 / 경고 0`, diff에 의도한 Key만 바뀜
- 판정 기준: 점검 실패 상태에서는 설정 변경을 하지 않는다 (원인 구분 불가). diff에 Secret 값이 있으면 중단 (Secret은 `.local`에만)
- 실패 시: 점검 실패 → [incident-response.md](incident-response.md) 먼저

### Step 2. env 파일을 수정하고 저장소에 기록한다

- 실행 위치: 개발 PC
- 목적: 변경을 원본(저장소)에 남긴다
- 명령:
  ```bash
  # 편집기로 src/$ENV_FILE 의 [Application] 영역 값 수정 후
  git add "src/$ENV_FILE" && git commit -m "config($ENV_FILE): <Key> <이전> -> <새 값> (<이유>)"
  ```
- 예상 결과: Commit 1개
- 판정 기준: Commit에 `.local` 파일이 없다
- 실패 시: 해당 없음

### Step 3. Dry-run으로 적용 범위를 확인한다

- 실행 위치: 개발 PC
- 목적: Host 접속 없이 실행할 명령과 대상 확인
- 명령:
  ```bash
  ./src/deploy/release.sh --env "$ENV_FILE" --config-only --dry-run
  ```
- 예상 결과: 대상 env·Host 별칭·`DEPLOY_DIR` 출력, `activate-config` 명령 출력
- 판정 기준: 대상이 의도한 환경
- 실패 시: 종료 코드 5 → env 파일 [배포 대상] 영역 확인

### Step 4. 적용한다 (**서비스 중단 있음**)

- 실행 위치: 개발 PC (SSH)
- 목적: Host `.env`·Secret 파일 재배치 → 전체 재기동 → Health·확인
- 명령:
  ```bash
  ./src/deploy/release.sh --env "$ENV_FILE" --config-only     # Pub은 확인 지점에서 pub 입력
  ```
- 예상 결과: `[host] .env 변경: <Key>` (값 없음), `완료 : 설정 재배치`
- 판정 기준: 종료 코드 0
- 실패 시: 종료 코드 4 → Step 6 (원복)

### Step 5. 변경 효과를 확인한다

- 실행 위치: 개발 PC (SSH)
- 목적: 새 값이 적용되었는지와 부작용 확인
- 명령:
  ```bash
  $OPS/healthcheck.sh --env "$ENV_FILE" --quiet
  $OPS/logs.sh --env "$ENV_FILE" --service api --since 10m --errors
  ```
- 예상 결과: 점검 정상, 오류 없음. 값별 확인 예 : Recognition Limit → 시험 계정으로 한도 도달 확인(Test Host), AI Cap → `ops.sh ai-usage`
- 판정 기준: 오류 Log가 변경 전보다 늘면 실패
- 실패 시: Step 6

### Step 6. (실패 시) 직전 설정으로 원복한다

- 실행 위치: 개발 PC (SSH)
- 목적: Host의 `.env.prev`·`secrets/*.prev`로 되돌리고 재기동 (**중단 있음**)
- 명령:
  ```bash
  ./src/deploy/rollback.sh --env "$ENV_FILE" --config
  git revert --no-edit HEAD        # 저장소 원본도 되돌린다
  ```
- 예상 결과: `설정 되돌리기 재기동`, 확인 통과
- 판정 기준: 종료 코드 0, Step 5 기준 통과
- 실패 시: [docs/deploy/rollback-runbook.md](../deploy/rollback-runbook.md) 5절, [incident-response.md](incident-response.md)

## 3. 운영 설정 변경 (`OPS_*`, `operation.conf`)

### Step 1. 수정하고 기록한다

- 실행 위치: 개발 PC
- 목적: 원본 수정
- 명령:
  ```bash
  # src/$ENV_FILE [운영] 영역 또는 src/script/operation/operation.conf 수정
  git add -A src/script/operation/operation.conf "src/$ENV_FILE" && git commit -m "ops-config: <내용>"
  ```
- 예상 결과: Commit 1개
- 판정 기준: Secret 없음
- 실패 시: 해당 없음

### Step 2. Host에 반영하고 Cron을 다시 등록한다

- 실행 위치: 개발 PC (SSH)
- 목적: Host `ops.env` 갱신, Cron 주기 반영 (서비스 영향 없음)
- 명령:
  ```bash
  $OPS/schedule.sh --env "$ENV_FILE" --install
  $OPS/schedule.sh --env "$ENV_FILE" --show
  ```
- 예상 결과: `check OK`, `Cron 설치 완료`, 표시된 주기가 새 값
- 판정 기준: 종료 코드 0
- 실패 시: `check` 실패 항목을 [backup-restore.md](backup-restore.md) 3.1 Host 준비로 해결

### Step 3. 경보 경로를 시험한다 (경보 주소를 바꾼 경우)

- 실행 위치: 개발 PC (SSH)
- 목적: 새 주소로 경보 메일이 오는지 확인
- 명령:
  ```bash
  $OPS/ops.sh --env "$ENV_FILE" alert-test
  ```
- 예상 결과: 5분 안에 `[bapsimlog/<env>] alert-test` 메일 수신
- 판정 기준: 수신하지 못하면 실패
- 실패 시: [incident-response.md#외부-연동-장애](incident-response.md#외부-연동-장애) (메일)

## 4. 기록

| 항목 | 위치 |
|---|---|
| 값 변경 이력 (무엇을, 왜) | Git Commit (env 파일, operation.conf) |
| Host 적용 (Key 이름, 시각, RUN_ID) | Host `logs/config-changes.log`, `logs/deploy-history.tsv`(`config`) |
| 운영 설정 반영 | Host `logs/operations.jsonl` (`schedule-install`) |
