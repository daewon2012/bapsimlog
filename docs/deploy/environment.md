# 배포 환경

- 작성 : TASK-00000011 (2026-12-12)
- 지침서 : deploy.md 7.1절
- 입력 : [deployment-architecture.md](../architecture/deployment-architecture.md), [technology-stack.md](../architecture/technology-stack.md) 3절, [zone-design.md](../architecture/security/zone-design.md), [supply-chain-controls.md](../architecture/security/supply-chain-controls.md) 4절
- Host는 역할 이름(Test Host, Stage Host, Pub Host)으로만 적는다. 주소·계정은 적지 않는다.

## 1. 개발 PC

| 항목 | 내용 |
|---|---|
| OS | Windows 11 |
| Shell | **배포 Script는 Git Bash로 통일**한다 (`src/deploy/*.sh`). 패키지 Build만 AGENTS.md가 정한 `build-package.ps1`(PowerShell 7)이다. 모바일 Android Build는 PowerShell(`mobile/build-android.ps1`), iOS는 사용자의 Mac에서 Bash(`mobile/build-ios.sh`) |
| Container Engine | Docker Engine 29.8.1 (Docker Desktop), `docker build --platform`, `docker save --platform` |
| Compose | v2 5.x (`docker compose`) — `compose.yaml` 검증용 |
| SSH Client | Windows OpenSSH(`C:\Windows\System32\OpenSSH\ssh.exe`, `scp.exe`). Script가 자동으로 고르며 `SSH_BIN`·`SCP_BIN` 환경 변수로 바꿀 수 있다. 설정은 `src/config/ssh_config`(`Tools/setup-ssh/make-ssh.ps1`이 작성) |
| 그 밖의 도구 | Git, Git Bash(`sha256sum`, `tar`, `awk`, `base64`), uv 0.13.14, Image 점검 도구 Trivy (OQ-DEPLOY-003), Flutter 3.32.0 (App Build) |

## 2. 배포 환경 목록

| 배포 환경 | env 파일 | Secret 파일 | 대상 Host 역할 | SSH 별칭 | `DEPLOY_DIR` | `EDGE_TLS_MODE` | 배포 주체 |
|---|---|---|---|---|---|---|---|
| test | `src/env.test` | `src/env.test.local` | Test Host (내부망) | 사용자가 `DEPLOY_HOST`에 기입 | `/opt/bapsimlog` | `off` (EXC-SEC-001) | Agent·사용자 |
| stage | `src/env.stage` | `src/env.stage.local` (Stage 확정 시) | Stage Host (내부망, Test와 같은 구성) | 사용자 기입 | `/opt/bapsimlog` | `off` | 사용자 |
| pub | `src/env.pub` | `src/env.pub.local` | Pub Host (외부 HTTPS, WA-17) | 사용자 기입 | `/opt/bapsimlog` | `acme` | 사용자 |
| (sandbox) | `src/env.sandbox` | 없음 | 개발 PC — **배포 대상 아님** | - | - | `off` | Agent |

## 3. 배포 대상 Host (환경별 공통 기준)

| 항목 | Test Host | Stage Host | Pub Host | 확인 명령 (Host) |
|---|---|---|---|---|
| OS | Ubuntu 24.04 LTS | Ubuntu 24.04 LTS | Ubuntu 24.04 LTS (가정, WA-17) | `. /etc/os-release; echo $ID $VERSION_ID` |
| CPU | x86_64 = `linux/amd64` (WA-58) | 같음 | 같음 (가정) | `uname -m` |
| Docker Engine | 29.4.2 | 같음 | Test와 같게 (가정) | `docker version --format '{{.Server.Version}}'` |
| Compose | v1 1.29.2 (`docker-compose`) | 같음 | v1 또는 v2 (둘 다 지원, WA-04) | `docker-compose version --short` / `docker compose version` |
| 기타 도구 | `curl`, `sha256sum`, `tar`, `awk`, `bash` (Ubuntu 기본) | 같음 | 같음 | `preflight.sh`가 확인 |
| 자원 | 2 vCPU / 4GB RAM 이상 권장 | 같음 | 같음 (데이터 Disk 100GB 이상) | `nproc; free -m` |
| Disk 여유 | `DEPLOY_DIR` 파일 시스템에 `MIN_FREE_DISK_MB`(5,120MB) 이상 — 패키지(약 0.5~1GB) × 보관 3개 + Image 적재 공간 | 같음 | 같음 | `df -Pm /opt/bapsimlog` |

## 4. 디렉터리 구조

```text
{DEPLOY_DIR}/                    # 소유자 : 배포 계정, 750
├── compose.yaml                 # 현재 버전 패키지에서 복사 (Compose 정의)
├── compose.migrate.yaml         # Schema 변경용 (운영 Runbook에서만 사용)
├── edge/                        # Caddyfile.{acme,off,internal}, common.caddy
├── .env                         # 선택한 env 파일의 [Application] 영역 + APP_VERSION 등 (640)
├── .env.prev                    # 직전 .env (자동 Rollback·설정 되돌리기용)
├── secrets/                     # 700. <service>.secrets.env (600) : api, worker, db, migrate (+ .prev)
├── bin/host-deploy.sh           # 배포 Script가 매번 갱신하는 Host 측 Script
├── releases/{APP_VERSION}/      # 전달된 패키지 + sha256sums.txt, pkg/(압축 해제본)
├── current-version              # 현재 정상 버전
├── previous-version             # 직전 정상 버전 (Rollback 대상)
├── pending-version              # 교체 진행 중인 버전 (성공·실패 후 삭제)
├── rolled-back-from             # 마지막으로 되돌린 버전
├── verified/{APP_VERSION}       # (Test Host) Verification Record : Release, PackageSha256, VerifiedAt
├── logs/deploy-history.tsv      # 배포 기록 (일시, RUN_ID, 동작, 환경, 버전, 결과, 배포자, 상세)
├── logs/config-changes.log      # 설정 Key 단위 변경 기록 (값 없음, AUDIT-OPS-002)
├── .deploy.lock/                # 배포 잠금 (진행 중일 때만)
└── data/                        # 영속 데이터 — 재배포·Image 교체에도 유지 (NFR-DEPLOY-006)
    ├── pgdata/                  # db (Postgres Image가 소유권 설정)
    ├── meal-photos/             # api·worker, 소유자 APP_UID(10001), 700
    ├── edge-data/               # edge 인증서·ACME 계정, 소유자 EDGE_UID(10002), 700
    └── edge-config/             # edge 자동 저장 설정, 소유자 EDGE_UID(10002), 700
```

## 5. 계정·권한

| 항목 | 기준 | 근거 |
|---|---|---|
| 배포 계정 | Host마다 Operator 개인 계정 (공용 계정 금지). Root 직접 로그인 금지 | CTRL-SUPPLY-005, CTRL-NET-003 |
| 접속 인증 | SSH Key (`make-ssh.ps1`로 등록). 배포 Script는 `BatchMode=yes`로 실행하므로 **Key 인증만 지원**한다 (비밀번호 입력 없음, OQ-DEPLOY-008) | CTRL-AUTH-025 |
| Host Key | 첫 접속 Fingerprint를 Operator가 확인해 `src/config/known_hosts`에 고정, `StrictHostKeyChecking=yes` | CTRL-SUPPLY-005 |
| Docker 권한 | 배포 계정을 `docker` 그룹에 추가 (Operator만). Docker API 원격 비공개 | CTRL-NET-012, FW-014 |
| sudo | 최초 준비(디렉터리 생성·소유자 지정·방화벽)에서만 사용. 정기 배포·되돌리기는 sudo 없이 수행 | 최소 권한 |
| 디렉터리 | `DEPLOY_DIR` 750 / `secrets/` 700, 파일 600 / `.env` 640 | CTRL-SECRET-002 |

## 6. Network

| 구분 | 내용 | 근거 |
|---|---|---|
| 게시 Port | `edge`만 : Pub `0.0.0.0:80`, `0.0.0.0:443` / Test·Stage `0.0.0.0:EDGE_HTTP_PORT(80)`, HTTPS는 `127.0.0.1:443`(TLS off라 외부 미노출) | CTRL-NET-001, FW-001 ~ 003 |
| 내부 Port | `edge` Container 8080/8443, `api` 8000, `db` 5432 — Host에 게시하지 않음 | FW-006, 007, 014 |
| Docker Network | `front`(edge·api·worker, `FRONT_SUBNET` 고정), `back`(api·worker·db, `internal: true`) | zone-design.md 1절 |
| Host 방화벽 | `ufw` (Ubuntu 기본) Default Deny Inbound. 허용 : SSH(`HOST_SSH_PORT`, Pub은 허용 출처만 — Q-70), 80/443(Pub) 또는 `EDGE_HTTP_PORT`(Test·Stage 내부망). 규칙은 [first-time-setup.md](first-time-setup.md) Step 9 | FW-001 ~ 005, FW-999 |
| 주의 | Docker가 게시한 Port는 `ufw`를 우회할 수 있다 → 1차 통제는 Compose에서 `edge` 외 `ports` 금지, 배포 후 확인에서 게시 Port 점검 ([verification.md](verification.md) V-06) | zone-design.md 3절 |
| Outbound | api·worker → AI·SNS·Email(443/587/465), edge → ACME(443, Pub), Host → OS·Docker 갱신·NTP. Registry 접근 불필요 (Image는 패키지 안) | FW-008 ~ 010, NFR-DEPLOY-003 |

## 7. 사전 요구 사항 (최초 배포 전)

1. Host에 Ubuntu 24.04, Docker Engine, Compose(v1 1.29.2 또는 v2), `curl` 설치 — Host OS·Docker 설치·갱신은 운영 설계(정기 점검) 범위이며 이 문서는 확인만 한다.
2. 배포 계정, SSH Key 등록(`Tools/setup-ssh/make-ssh.ps1`), `docker` 그룹 소속.
3. `src/env.<환경>`의 `DEPLOY_HOST`(별칭), Pub은 `EDGE_SITE_ADDRESS`·`PUBLIC_BASE_URL`(Domain, WA-56) 기입.
4. `src/env.<환경>.local`에 필수 Secret(`DB_PASSWORD`, `DB_MIGRATION_PASSWORD`, `SESSION_HASH_KEY`, `LINK_HASH_KEY`) 기입 (환경마다 다른 값).
5. Pub : Domain의 DNS A 레코드가 Pub Host를 가리키고 80/443이 인터넷에서 도달 가능 (ACME 발급 조건).

## 8. Test Host 데이터 초기화

Test Host는 검증 전용이다 (deploy.md 9.5절). Test 데이터와 Seed는 이 Host에만 쓰고, 운영 데이터를 복사하지 않는다.

| 시점 | 방법 | 명령 (Test Host, `DEPLOY_DIR`) |
|---|---|---|
| 이전 실행 데이터가 결과에 영향을 줄 때 (예: 같은 Test 계정 중복) | Container 중지 → `data/pgdata`, `data/meal-photos` 비우기 → 다시 `release` (DB는 Image 초기화로 새로 생성) | `docker-compose -p bapsimlog -f compose.yaml down` → `sudo rm -rf data/pgdata/* data/meal-photos/*` → 개발 PC에서 `release.sh --env env.test <현재 버전보다 새 버전>` 또는 `--config-only` |
| Schema 준비 | 운영 설계의 `runbook-schema-migration.md`를 Test Host에 먼저 수행 | TASK-00000012 |

- 이 초기화는 **`env.test`에만** 수행한다. `env.stage`·`env.pub`에서는 하지 않는다.
- 초기화 후 `current-version`은 그대로이므로 같은 버전을 다시 올리려면 `release.sh --config-only`로 재기동한다.
