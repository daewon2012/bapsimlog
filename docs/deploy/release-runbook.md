# 정기 배포 Runbook

- 목적: `build-package.ps1`로 만든 Release 패키지를 선택한 환경(`--env`)의 Host에 설치하고 Container를 교체한 뒤 확인한다.
- 소요 시간(예상): 패키지 Build 20분 + 환경당 배포 15분 (전달 속도에 따라 다름)
- 실행자 권한: Operator (개발 PC 저장소, Host 배포 계정 — sudo 불필요). Agent는 `env.test`만
- 사전 조건: [first-time-setup.md](first-time-setup.md) 완료, [checklist.md](checklist.md) "배포 전" 항목 확인, 이번 버전에 Database Migration이 필요하면 운영 설계 `docs/operation/runbook-schema-migration.md`를 **같은 환경에 먼저** 수행
- 서비스 중단: 있음 — Step 7 Container 교체 동안 수 초 ~ 1분 (상한 5분, NFR-AVAIL-002). 중단 중 S1 App은 공통 연결 오류 안내 (FR-COM-001)
- 되돌리기: 확인 실패 시 `release.sh`가 직전 버전으로 자동 Rollback 한다. 배포 성공 후 문제가 발견되면 [rollback-runbook.md](rollback-runbook.md)

Shell : 패키지 Build(Step 2)는 **PowerShell 7**, 그 밖의 개발 PC 단계는 **Git Bash**. 모두 저장소 루트에서 실행한다.

## 1. 릴리즈 순서

새 버전은 다음 순서로 릴리즈한다. 앞 단계를 통과해야 다음 단계로 진행한다 (deploy.md 9.5절).

```mermaid
flowchart TB
    A["1. 회귀 테스트 (env.sandbox)<br/>Agent · 필수"] --> B["2. 실제 설치 검증 (env.test)<br/>release + verify --record · 필수"]
    B -->|통과 : Verification Record| C["3. 릴리즈 (env.pub)<br/>같은 패키지 · 사용자 · 필수"]
    B -->|실패| F["원인 수정 → 새 버전으로 1단계부터<br/>(같은 Tag 재사용 금지)"]
    C -->|필요할 때| D["4. 장기 안정성 테스트 (env.stage)<br/>사용자 · 선택 (stability-test.md)"]
    D -->|실패| F
    C -->|운영 영향| R["rollback-runbook.md (env.pub)"]
```

| 단계 | env 파일 | 수행 주체 | 필수 | 이 Runbook에서 |
|---|---|---|---|---|
| 1. 회귀 테스트 | `env.sandbox` | Agent | 필수 | Step 2 (`build-package.ps1`이 `test:regression` 실행) |
| 2. 실제 설치 검증 | `env.test` | Agent 또는 사용자 | 필수 | Step 3 ~ 9 + Step 10 (Verification Record) |
| 3. 릴리즈 | `env.pub` | 사용자 | 필수 | 같은 패키지로 Step 3 ~ 9 (Step 2는 다시 하지 않음) |
| 4. 장기 안정성 테스트 | `env.stage` | 사용자 | 선택 | 같은 패키지로 Step 3 ~ 9, 이후 [stability-test.md](stability-test.md) |

**실제 설치 검증 규칙**

- Agent도 `env.test`의 Host에 `release.sh`로 **실제 설치**한다. `env.sandbox`, Mock, `--dry-run`으로 대신하지 않는다. `release.sh`가 출력한 `DEPLOY_ENV`가 `test`인지 확인한다.
- Test Host 접속 실패, `env.test` 누락 등으로 실제 설치를 할 수 없으면 완료로 처리하지 않는다. `TASKS/{TASK 이름}/open-request.md`에 이유를 기록하고 TASK를 DONE으로 바꾸지 않는다.
- 실패하면 Test Host에서 원인을 확인·수정하고 **새 버전**으로 1단계부터 다시 한다.
- Test Host는 데이터 변경 Scenario도 확인할 수 있다 ([verification.md](verification.md) 3절). 운영 서버는 조회 위주로만 확인한다.

**같은 패키지 사용 규칙**

- 패키지는 Release마다 한 번만 Build한다. `env.pub`, `env.stage`에는 같은 `src/dist/<APP_VERSION>/` 패키지를 설치하고 env 파일만 다르다.
- `release.sh --env env.pub`·`--env env.stage`는 Test Host `verified/<APP_VERSION>`의 `PackageSha256`과 패키지 SHA-256을 대조한다. 기록이 없거나 다르면 중단한다 (종료 코드 6, `VERIFICATION_RECORD_REQUIRED`).

## 2. 절차

### Step 0. 대상 환경과 버전을 정하고 배포 전 Checklist를 확인한다

- 실행 위치: 개발 PC (Git Bash)
- 목적: 이번 실행의 `ENV_FILE`, `APP_VERSION`을 정하고 배포 가능 여부를 판단한다.
- 명령:
  ```bash
  ENV_FILE=env.test          # 릴리즈 순서 2단계. 3단계는 env.pub, 4단계는 env.stage
  APP_VERSION=1.4.2          # 이번 Release 버전 (Semantic Version)
  ```
  [checklist.md](checklist.md) "배포 전" 항목을 모두 확인한다. 특히 "이번 버전에 Migration이 필요한가"가 예이면 운영 설계 `runbook-schema-migration.md`를 이 환경에 먼저 수행한다.
- 예상 결과: 출력 없음, Checklist 모두 확인
- 확인 방법: `echo "$ENV_FILE $APP_VERSION"`
- 실패 시: Checklist 항목이 하나라도 충족되지 않으면 배포하지 않는다 (서비스 영향 없음).

### Step 1. 배포할 Source를 확인한다

- 실행 위치: 개발 PC (Git Bash)
- 목적: Commit되지 않은 변경 없이 배포할 Commit에 있는지 확인한다 (Build 전, 릴리즈 순서 2단계에서만).
- 명령:
  ```bash
  git status --porcelain
  git log -1 --format='%H %s'
  ```
- 예상 결과: `git status` 출력 없음, 배포할 Commit 표시
- 확인 방법: Commit 메시지가 이번 Release 내용과 맞는다.
- 실패 시: 변경을 Commit한 뒤 다시 확인한다. `build-package.ps1`은 Commit되지 않은 변경이 있으면 중단한다.

### Step 2. Release 패키지를 Build한다 (Release마다 1회)

- 실행 위치: 개발 PC (**PowerShell 7**)
- 목적: Image를 포함한 패키지와 `sha256sums.txt`를 만든다. `env.pub`·`env.stage` 배포 때는 **이 Step을 건너뛴다** (같은 패키지 사용).
- 명령:
  ```powershell
  $release = '1.4.2'
  .\src\deploy\build-package.ps1 -Release $release -Env env.test,env.pub -DryRun
  .\src\deploy\build-package.ps1 -Release $release -Env env.test,env.pub
  ```
  직전 Release와 호환되지 않는 Database 변경이 있으면 `-RollbackIncompatible`을 붙인다 ([rollback-runbook.md](rollback-runbook.md) 1절).
- 예상 결과: `완료 : src/dist/1.4.2/ (bapsimlog-1.4.2.linux-amd64.tar.gz)`, 종료 코드 0
- 확인 방법:
  ```powershell
  Get-Content .\src\dist\$release\sha256sums.txt
  ```
- 실패 시: 종료 코드 1 → 사전 확인 항목(도구, Commit, 같은 Release 존재 = 새 버전 번호 사용, Digest), 2 → Build·취약점 점검·설정 검증 실패 원인 수정 후 **새 버전**으로 Build, 5 → env 파일 `IMAGE_PLATFORM`. [troubleshooting.md](troubleshooting.md#패키지-build-실패). 서비스 영향 없음.

### Step 3. 배포 명령을 Dry-run으로 확인한다

- 실행 위치: 개발 PC (Git Bash)
- 목적: 대상 Host·경로·패키지·실행할 명령을 Host에 접속하지 않고 확인한다.
- 명령:
  ```bash
  ./src/deploy/release.sh --env "$ENV_FILE" "$APP_VERSION" --dry-run
  ```
- 예상 결과: 처음에 `선택한 env 파일`, `DEPLOY_ENV`, `DEPLOY_HOST`, `DEPLOY_DIR`, `APP_VERSION` 출력, `패키지 확인 OK`, 이후 `[dry-run]` 명령 목록, 종료 코드 0
- 확인 방법: 출력된 `DEPLOY_ENV`가 Step 0에서 정한 환경과 같고, `[dry-run] WARN`이 없다.
- 실패 시: 종료 코드 5 → env 파일 (variables.md 2절), `패키지가 없다` 경고 → Step 2, Secret 경고 → first-time-setup.md Step 6. 서비스 영향 없음.

### Step 4. 배포를 실행한다 (Step 5 ~ 9를 Script가 순서대로 수행)

- 실행 위치: 개발 PC (Git Bash)
- 목적: 사전 점검 → (pub·stage) 승격 확인 → 잠금 → 전달 → 적재 → 설정 전달 → 확인 지점 → 교체 → Health → 확인 → 기록을 한 번에 수행한다.
- 명령:
  ```bash
  ./src/deploy/release.sh --env "$ENV_FILE" "$APP_VERSION" 2>&1 | tee "src/dist/$APP_VERSION/release-${ENV_FILE#env.}.log"
  ```
  `env.pub`·`env.stage`는 실행 중 환경 이름(`pub`/`stage`)을 직접 입력한다. 자동 실행은 `--yes --confirm-env pub`.
- 예상 결과: 아래 Step 5 ~ 9의 출력이 차례로 나오고 마지막에 `완료 : <env> ← <APP_VERSION>`, 종료 코드 0
- 확인 방법: `echo ${PIPESTATUS[0]}` → `0`
- 실패 시: 종료 코드별 조치 ([scripts.md](scripts.md) 종료 코드 표) — 1·2·3·5·6·7·8이면 Container는 바뀌지 않았다(서비스 영향 없음). 4이면 자동 Rollback 결과 메시지를 따른다.

### Step 5. (Script) 패키지 확인과 승격 확인

- 실행 위치: 개발 PC (release.sh Step 2·승격 확인·Step 3)
- 목적: `sha256sums.txt`로 패키지 무결성, 파일 이름으로 `IMAGE_PLATFORM` 일치를 확인하고, pub·stage는 Test Host Verification Record와 SHA-256을 대조한다. Secret 필수 Key·환경 간 재사용을 검사한다.
- 명령: Step 4가 실행한다. 단독 확인 : `./src/deploy/preflight.sh --env "$ENV_FILE" "$APP_VERSION"`
- 예상 결과: `패키지 확인 OK : … sha256=…`, (pub·stage) `승격 확인 OK`, `Secret 파일 확인 OK`, `Secret 환경 간 재사용 검사 OK`
- 확인 방법: 출력의 sha256 값이 `src/dist/$APP_VERSION/sha256sums.txt`와 같다.
- 실패 시: 종료 코드 2 (`PACKAGE_INTEGRITY_MISMATCH`) → 패키지 손상, 다시 Build하지 말고 원본 보관본을 확인한다. 6 (`VERIFICATION_RECORD_REQUIRED`) → 릴리즈 순서 2단계(env.test 검증)를 먼저 완료. 1 (Secret) → first-time-setup.md Step 6. 서비스 영향 없음.

### Step 6. (Script) 사전 점검·잠금·전달·적재

- 실행 위치: 개발 PC → Host
- 목적: Host Docker·Compose·Disk 확인, 동시 배포 방지 잠금, `scp`로 `{DEPLOY_DIR}/releases/<APP_VERSION>/`에 전달 후 Host `sha256sum` 재확인, `docker load`, Image Platform·Image ID 확인, `.env`·Secret 파일(`*.next`) 전달.
- 명령: Step 4가 실행한다. 전달만 다시 할 때 : `./src/deploy/transfer.sh --env "$ENV_FILE" "$APP_VERSION"`
- 예상 결과: `check OK`, `잠금 획득`, `Transferred …` 또는 `전달 생략`(이미 있음), `PACKAGE_OK`, `IMAGE_OK` 3줄, `.env.next 저장`, `secrets/<service>.secrets.env.next 저장` 4줄
- 확인 방법:
  ```bash
  ./src/deploy/status.sh --env "$ENV_FILE"
  ```
  `lock=… deploy <APP_VERSION>` (진행 중)
- 실패 시: 1 → `HOST_UNREACHABLE`·Disk ([troubleshooting.md](troubleshooting.md#ssh-접속-실패)), 3 → 전달 실패 : 같은 Step 4 명령을 다시 실행한다 (이미 받은 파일은 SHA-256이 맞으면 다시 보내지 않는다), 7 (`DEPLOYMENT_IN_PROGRESS`) → [troubleshooting.md](troubleshooting.md#잠금이-남아-있음), 7 (`VERSION_ALREADY_DEPLOYED`) → 이미 운영 중, 설정만 바꾸려면 `--config-only`. 서비스 영향 없음.

### Step 7. 확인 지점 → Container를 교체한다 (**영향 있음**)

- 실행 위치: 개발 PC (확인 입력) → Host
- 목적: Operator가 대상·버전을 마지막으로 확인한 뒤 `previous-version` 기록, `.env`·Secret 교체(이전 파일 `*.prev` 보관), `compose.yaml`·`edge/` 교체, `compose config -q`, `up -d --remove-orphans`.
- 명령: Step 4 실행 중 `확인 지점: … 진행합니까? [y/N]`에 `y` 입력 (`--yes`면 자동)
- 예상 결과: `Container 교체 시작 (<이전> → <APP_VERSION>) — 서비스 영향 있음`, Compose의 `Recreating`/`Started` 출력
- 확인 방법: Step 8 출력
- 실패 시: `N` 입력 → 종료 코드 8, Container 변경 없음 (`.env.next`는 다음 배포 때 덮어쓴다). `compose config` 오류 → 교체 전 중단, 자동 Rollback 경로로 이전 설정 복원.

### Step 8. (Script) Health를 기다린다

- 실행 위치: Host
- 목적: `edge`, `api`, `worker`, `db`가 `running`이고 Health가 `healthy`가 될 때까지 최대 `HEALTH_TIMEOUT_SECONDS`(180초) 기다린다.
- 명령: Step 4가 실행한다.
- 예상 결과: `모든 서비스 healthy (Ns)`
- 확인 방법: Step 9 출력
- 실패 시: 시간 초과 → 실패 서비스 목록 출력 후 자동 Rollback (종료 코드 4). [troubleshooting.md](troubleshooting.md#health-check-실패).

### Step 9. (Script) 배포 후 확인과 기록

- 실행 위치: Host → 개발 PC
- 목적: [verification.md](verification.md) 자동 항목(V-01 ~ V-07)을 확인하고 성공하면 `current-version` 갱신, `logs/deploy-history.tsv` 기록, 보관 개수를 넘는 Release 정리.
- 명령: Step 4가 실행한다. 다시 확인 : `./src/deploy/verify.sh --env "$ENV_FILE" "$APP_VERSION"`
- 예상 결과: `PASS` 줄들, `verify OK`, `기록 완료: current-version=<APP_VERSION>`, `완료 : <env> ← <APP_VERSION>`
- 확인 방법:
  ```bash
  ./src/deploy/status.sh --env "$ENV_FILE" --history 3
  ```
  `current-version=<APP_VERSION>`, 마지막 기록 `deploy <env> <APP_VERSION> SUCCEEDED`
- 실패 시: `FAIL` 항목이 있으면 `release.sh`가 직전 버전으로 자동 Rollback 하고 종료 코드 4로 끝난다. 자동 Rollback 후 [verification.md](verification.md)로 이전 버전을 확인하고, 원인을 수정한 **새 버전**으로 다시 시작한다.

### Step 10. 대표 기능을 확인하고 (Test Host) Verification Record를 남긴다

- 실행 위치: 개발 PC (Git Bash), 확인 대상은 S1 App 또는 API
- 목적: [verification.md](verification.md) 3절 대표 Scenario를 확인한다. `env.test`이면 통과 기록을 남겨 pub·stage 배포를 허용한다.
- 명령:
  ```bash
  # env.test : 자동 Smoke Script(src/tests/smoke/deploy-smoke.sh)가 있으면 자동 실행된다
  ./src/deploy/verify.sh --env env.test "$APP_VERSION" --record
  # Smoke Script가 아직 없으면 verification.md 3절을 수동 확인한 뒤
  ./src/deploy/verify.sh --env env.test "$APP_VERSION" --record --manual-smoke-ok
  # env.pub / env.stage : 조회 위주 확인만 (기록 없음)
  ./src/deploy/verify.sh --env "$ENV_FILE" "$APP_VERSION"
  ```
- 예상 결과: `Verification Record 기록 완료 (src/dist/<APP_VERSION>/verification-test.txt)` (test), `확인 완료` (pub·stage), 종료 코드 0
- 확인 방법:
  ```bash
  cat "src/dist/$APP_VERSION/verification-test.txt"
  ```
  `Release=<APP_VERSION>`, `PackageSha256=`가 `sha256sums.txt`와 같다.
- 실패 시: 대표 기능 실패 → 기록하지 않는다. 배포 직후이면 [rollback-runbook.md](rollback-runbook.md)를 수행하고, 원인 수정 후 새 버전으로 1단계부터.

### Step 11. 배포 후 Checklist와 다음 단계

- 실행 위치: 개발 PC
- 목적: [checklist.md](checklist.md) "배포 후"를 완료하고 릴리즈 순서의 다음 단계로 간다.
- 명령: `env.test` 통과 후 사용자에게 `env.pub` 릴리즈를 요청한다 (Agent는 pub·stage를 실행하지 않는다). `env.pub` 완료 후 필요하면 `env.stage`.
- 예상 결과: Checklist 완료, 운영 담당 공유
- 확인 방법: `logs/deploy-history.tsv`의 기록과 공유 내용이 같다.
- 실패 시: 공유 누락은 즉시 공유한다 (서비스 영향 없음).

## 3. 컨테이너 교체 방식과 예상 중단 시간

| 항목 | 내용 |
|---|---|
| 방식 | 전체 재생성 : `up -d --remove-orphans` — Image Tag가 바뀐 `api`·`worker`와 의존하는 `edge`만 재생성, `db`는 Image·설정이 같으면 유지 |
| 예상 중단 | `api` 재기동 + Health 통과까지 10 ~ 60초 (상한 `HEALTH_TIMEOUT_SECONDS` 180초 + 자동 Rollback 60초 → 최악 약 4분, NFR-AVAIL-002 5분 이내) |
| 데이터 | `data/`는 Bind Mount라 교체에 영향 없음 (NFR-DEPLOY-006) |
| 전달 중단 시 재시도 | Step 4 명령을 그대로 다시 실행 — Host에 SHA-256이 맞는 파일이 있으면 전달을 건너뛰고, 압축 해제·Image 적재도 같은 결과(Idempotent) |

## 4. 설정만 바꾸는 배포 (`--config-only`)

`src/env.<환경>`의 Application 값 또는 `src/env.<환경>.local`의 Secret만 바뀌었을 때 사용한다. 패키지 Build·전달 없이 `.env`·Secret 파일을 다시 만들고 재기동한다.

```bash
./src/deploy/release.sh --env "$ENV_FILE" --config-only --dry-run
./src/deploy/release.sh --env "$ENV_FILE" --config-only
```

실패하면 [rollback-runbook.md](rollback-runbook.md) 4절(R-설정) : `./src/deploy/rollback.sh --env "$ENV_FILE" --config` 로 `.env.prev`·`*.prev`를 복원한다.
