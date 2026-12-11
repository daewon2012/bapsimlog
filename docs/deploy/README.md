# 밥심로그 배포 설계 (Deployment Design)

- 작성 : TASK-00000011 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/deploy.md`
- 입력 : [deployment-architecture.md](../architecture/deployment-architecture.md), [technology-stack.md](../architecture/technology-stack.md), [repository-architecture.md](../architecture/repository-architecture.md), [security/](../architecture/security/) (zone-design, secret-controls, supply-chain-controls, data-protection-design, client-device-controls), [features/fd/operator-cli.md](../features/fd/operator-cli.md), ops EBR·ABR·IA, [UC-OPS.md](../use-cases/UC-OPS.md), FR-OPS-001 ~ 009, NFR-DEPLOY·AVAIL·RECOVERY, `PLAN/reference/decisions.md`(WA-04, 10, 17, 34, 35, 58, 65)
- Script : `src/deploy/` ([scripts.md](scripts.md))
- Database Migration은 이 절차에 포함하지 않는다 — 운영 설계 `docs/operation/runbook-schema-migration.md`(TASK-00000012). 배포 전 Checklist에서 필요 여부를 확인한다.
- Host는 역할 이름(Test Host, Stage Host, Pub Host)과 SSH 별칭 변수로만 적는다. 주소·계정·Secret 값은 이 문서들에 없다.

## 1. 배포 방식 요약

1. 개발 PC에서 Release마다 **한 번** 패키지를 Build한다 : `build-package.ps1 -Release $release -Env env.test,env.pub` → `src/dist/<버전>/bapsimlog-<버전>.linux-amd64.tar.gz` + `sha256sums.txt` (Image 3개 포함).
2. `release.sh --env <env 파일> <버전>`이 SSH(scp)로 Host `{DEPLOY_DIR}/releases/`에 전달 → Host에서 무결성 확인·Image 적재 → `.env`·서비스별 Secret 파일 배치 → 확인 지점 → Docker Compose(v1/v2)로 Container 교체 → Health → 확인 → 기록.
3. 릴리즈 순서 : `env.sandbox` 회귀 테스트 → `env.test` 실제 설치 검증(Verification Record) → **같은 패키지**로 `env.pub` → 필요 시 `env.stage` 장기 안정성 테스트.
4. 실패하면 `release.sh`가 직전 버전으로 자동 Rollback, 배포 후 문제는 `rollback.sh`.

## 2. 문서 읽는 순서

| 순서 | 문서 | 내용 |
|---|---|---|
| 1 | [variables.md](variables.md) | Runbook 변수, `--env` 선택 규칙 |
| 2 | [environment.md](environment.md) | 개발 PC, 배포 환경 목록, Host 기준, 디렉터리, 계정·권한, Network, Test 데이터 초기화 |
| 3 | [artifacts.md](artifacts.md) | 패키지·Image 이름, Tag 규칙, Build 순서, 보관·삭제, 기록 |
| 4 | [configuration.md](configuration.md) | Compose, env 파일, `.env` 생성, Secret 주입, 인증서 |
| 5 | [first-time-setup.md](first-time-setup.md) | **Runbook** : Host 최초 준비 |
| 6 | [release-runbook.md](release-runbook.md) | **Runbook** : 정기 배포, 릴리즈 순서 |
| 7 | [rollback-runbook.md](rollback-runbook.md) | **Runbook** : 되돌리기, 설정 되돌리기, Migration 호환 |
| 8 | [verification.md](verification.md) | 배포 후 확인 항목·판정 기준, Verification Record |
| 9 | [stability-test.md](stability-test.md) | `env.stage` 장기 안정성 테스트 |
| 10 | [client-distribution.md](client-distribution.md) | S1 App 내부 테스트 배포 (Play 내부 테스트, TestFlight) |
| 11 | [troubleshooting.md](troubleshooting.md) | 증상별 원인·조치 |
| 12 | [checklist.md](checklist.md) | 배포 전·중·후 Checklist |
| 13 | [scripts.md](scripts.md) | Script 목록, 사용법, 종료 코드 |
| 14 | [open-questions.md](open-questions.md) | 미결 사항 |

## 3. 빠른 배포 요약

```powershell
# PowerShell 7 (저장소 루트) — Release마다 1회
.\src\deploy\build-package.ps1 -Release 1.4.2 -Env env.test,env.pub
```

```bash
# Git Bash (저장소 루트)
./src/deploy/release.sh --env env.test 1.4.2 --dry-run      # 대상·명령 확인
./src/deploy/release.sh --env env.test 1.4.2                # Test Host 실제 설치 (확인 지점 y)
./src/deploy/verify.sh  --env env.test 1.4.2 --record       # 대표 기능 확인 + Verification Record
./src/deploy/release.sh --env env.pub  1.4.2                # 사용자 : 같은 패키지로 운영 (환경 이름 pub 입력)
./src/deploy/status.sh  --env env.pub                       # 현재 버전·상태
./src/deploy/rollback.sh --env env.pub                      # 문제 시 직전 버전으로
```

## 4. 다이어그램

### 4.1 배포 흐름

```mermaid
sequenceDiagram
    actor D as 배포자 (Operator)
    participant PC as 개발 PC
    participant TH as Test Host
    participant H as 배포 대상 Host
    participant C as Compose

    D->>PC: build-package.ps1 -Release APP_VERSION -Env env.test,env.pub
    PC->>PC: 회귀 테스트, Platform별 1회 Build, Trivy, docker save, tar.gz + sha256sums.txt
    D->>PC: release.sh --env ENV_FILE APP_VERSION
    PC->>PC: ENV_FILE → DEPLOY_ENV, DEPLOY_HOST, DEPLOY_DIR 출력 (pub·stage 환경 이름 확인)
    PC->>PC: 패키지 SHA-256 · Platform · Secret 필수 Key · 환경 간 재사용 확인
    opt ENV_FILE이 env.pub 또는 env.stage
        PC->>TH: get-verified APP_VERSION (ssh)
        TH-->>PC: PackageSha256 (패키지와 대조)
    end
    PC->>H: check · lock (ssh)
    PC->>H: scp 패키지 + sha256sums.txt → releases/
    H->>H: sha256sum -c, 압축 해제, docker load, Platform · Image ID 확인
    PC->>H: .env · secrets/*.env (ssh 표준 입력)
    D->>PC: 확인 지점 승인
    PC->>H: activate (previous-version 기록, 설정 교체)
    H->>C: compose config -q → up -d --remove-orphans
    C-->>H: Health Check (healthy 대기)
    H->>H: verify (Container · 버전 · /health · 게시 Port · Log)
    alt 확인 통과
        H->>H: current-version 갱신, logs/ 기록, 오래된 Release 정리
        opt env.test
            D->>PC: verify.sh --record → verified/APP_VERSION
        end
    else 확인 실패
        H->>C: .env·Secret *.prev 복원 + 직전 버전 up -d (자동 Rollback)
    end
```

### 4.2 배포 구성

```mermaid
flowchart TB
    subgraph PC["개발 PC (Windows, Z-MGMT)"]
        BP["build-package.ps1"]
        RS["release.sh / rollback.sh / verify.sh<br/>status.sh / cleanup.sh (Git Bash)"]
        DIST[("src/dist/APP_VERSION/<br/>tar.gz + sha256sums.txt")]
        ENV["src/env.test · env.stage · env.pub<br/>+ env.*.local (Git 제외)"]
        BP --> DIST
        ENV --> RS
        DIST --> RS
    end
    subgraph HOST["배포 대상 Host (Ubuntu 24.04, Docker, Compose v1/v2)"]
        DIR["DEPLOY_DIR<br/>releases/ · .env · secrets/ (700)<br/>current-version · previous-version · verified/ · logs/"]
        subgraph front["Network front"]
            edge["edge (Caddy)<br/>8080/8443"]
            api["api (backend)"]
            worker["worker (backend)"]
        end
        subgraph back["Network back (internal)"]
            db[("db (Postgres 18.7)")]
        end
        V1[("data/pgdata")]
        V2[("data/meal-photos")]
        V3[("data/edge-data · edge-config")]
    end
    RS -->|"ssh · scp (SSH 별칭, Key 인증)"| DIR
    DIR -->|compose.yaml · .env · env_file| edge
    INTERNET([S1 App / Browser]) -->|"Host 443·80 (Pub) / EDGE_HTTP_PORT (Test·Stage)"| edge
    edge --> api
    api --> db
    worker --> db
    api --- V2
    worker --- V2
    db --- V1
    edge --- V3
```

### 4.3 되돌리기 흐름

```mermaid
flowchart TB
    F["실패 판정<br/>Health 시간 초과 · verification.md 실패 · 운영 결함"] --> Q{"release.sh 실행 중?"}
    Q -->|예| AUTO["자동 Rollback<br/>.env·Secret *.prev + 직전 버전"]
    Q -->|아니오| RB["rollback.sh --env ENV_FILE"]
    RB --> CK{"previous-version 있음<br/>RollbackCompatible=yes?"}
    CK -->|아니오| STOP["변경 없음<br/>Fix Forward / Backup 복구 (운영)"]
    CK -->|예| CP["확인 지점"] --> SW["previous-version Image로 교체"]
    AUTO --> HC["Health 대기"]
    SW --> HC
    HC --> VF{"verification.md"}
    VF -->|통과| OK["current-version 갱신 · 기록"]
    VF -->|실패| INC["운영 장애 대응"]
```

### 4.4 릴리즈 순서

```mermaid
flowchart TB
    A["1. 회귀 테스트 (env.sandbox)<br/>Agent"] --> B["2. 실제 설치 검증 (env.test)<br/>release + verify --record"]
    B -->|"통과 (Verification Record)"| C["3. 릴리즈 (env.pub)<br/>같은 패키지, 사용자"]
    B -->|실패| F["수정 후 새 버전으로 1단계부터"]
    C -->|필요할 때| D["4. 장기 안정성 테스트 (env.stage)<br/>사용자, 기본 3일"]
    D -->|실패| F
```

## 5. 보안 통제 반영

| 통제 | 반영 위치 |
|---|---|
| 게시 Port는 edge만, internal back Network (CTRL-NET-001, 002) | `compose.yaml`, verification.md V-06 |
| Secret 분리·서비스별 주입·인자 노출 금지·환경 간 재사용 금지 (CTRL-SECRET-002, 003, 005, SEC-SECRET-003) | configuration.md 4절, `lib/common.sh` |
| 운영 환경 선택 확인 (CTRL-SECRET-011) | `--confirm-env`, 환경 이름 입력 |
| 패키지 무결성·같은 패키지 승격 (CTRL-SUPPLY-003, 004) | `sha256sums.txt`, Verification Record |
| Image Digest 고정·취약점 점검 (CTRL-SUPPLY-001, 002) | `deploy.conf`, `build-package.ps1` 4-3·4-4, `images.list` Image ID 대조 |
| 배포 경로 통제 : Key 인증, Host Key 고정, 동시 배포 잠금 (CTRL-SUPPLY-005, CTRL-AUTH-025) | `ssh -o BatchMode=yes -o StrictHostKeyChecking=yes`, `.deploy.lock` |
| Container 제한 : 비 Root, `read_only`, `cap_drop`, `no-new-privileges` (zone-design.md 5절) | `compose.yaml` |
| 설정 변경 기록 (CTRL-SUPPLY-008, AUDIT-OPS-002) | `logs/config-changes.log` (Key 이름만) |
| TLS·HSTS·경로 허용 목록·요청 크기 (CTRL-NET-005, 007, 008, 009) | `edge/Caddyfile.acme`, `edge/common.caddy` |
| App 결과물 검사·공개 값만 주입 (CTRL-CLIENT-004, 005, CTRL-SECRET-004) | `mobile/build-android.ps1`, `mobile/build-ios.sh` |
