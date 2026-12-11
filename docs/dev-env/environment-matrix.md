# 환경 비교 (Environment Matrix)

- 작성 : TASK-00000014 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/dev-setup.md` 6절
- 입력 : [deployment-architecture.md](../architecture/deployment-architecture.md) 1절, [technology-stack.md](../architecture/technology-stack.md), [docs/deploy/environment.md](../deploy/environment.md), [test-environment.md](../test/test-environment.md) 1절, AGENTS.md "실행에 필요한 정보"
- Host는 역할 이름으로만 적는다. 주소·계정은 적지 않는다.

## 1. 비교표

| 항목 | dev (개발 PC) | sandbox (Agent 회귀 테스트) | test (Test Host) | stage (Stage Host) | pub (Pub Host) | 일치 필요 | 근거 |
|---|---|---|---|---|---|---|---|
| 운영체제 | Windows 11 (23H2 이상) | 개발 PC의 Docker Desktop Linux Container (WSL2) | Ubuntu 24.04 LTS | Ubuntu 24.04 LTS | Ubuntu 24.04 LTS (가정) | test·stage·pub 일치 | ENV-01 ~ 03, WA-17 |
| CPU Architecture | x86_64 (권장, 점검 항목) | linux/amd64 Container | linux/amd64 | linux/amd64 | linux/amd64 (가정) | **필수** : Image는 `IMAGE_PLATFORM=linux/amd64`로 Build | WA-58, ADR-014 |
| 언어 Runtime (backend) | Python 3.14.11 (uv 관리, 테스트·도구 실행용) | `python:3.14.11-slim-trixie` Image | 같은 Image | 같은 Image | 같은 Image | Major·Minor·Patch 일치 (Lock + Image Digest) | ADR-002 |
| 언어 Runtime (mobile) | Flutter 3.32.0 / Dart 3.8.0 | - (Emulator `device` Suite는 dev에서) | - | - | - | 사용자 Mac과 같은 Flutter 3.32.0 | ADR-004, TC-01 |
| Database | `postgres:18.7-trixie` Container (dev 전용 Compose Project) | 같은 Image (실행마다 새 Volume) / testcontainers 같은 Image | 같은 Image (Digest 고정) | 같음 | 같음 | Major 일치 (18), Image Digest 일치 | ADR-003, deploy.conf |
| Reverse Proxy | 사용 안 함 (uvicorn 직접) | `caddy:2.11.9-alpine` (`EDGE_TLS_MODE=off`) | 같은 Image (`off`) | 같은 Image (`off`) | 같은 Image (`acme`) | Image 일치 | ADR-011 |
| Container Engine | Docker Engine 29.x (Docker Desktop) | 같음 | Docker Engine 29.4.2 | 29.4.2 | Test와 같게 (가정) | Major 일치 (29) | ADR-014 |
| Compose | v2 `docker compose` 5.x (기록 : 5.5.1 / 5.7.0) | 같음 | v1 `docker-compose` 1.29.2 | 1.29.2 | v1 또는 v2 | **문법 호환** (v1 지원 문법만, WA-04) | deployment-architecture.md 4.1절 |
| 메일 | Mailpit v1.35.0 (dev Compose) | Mailpit v1.35.0 | 외부 SMTP (Test 계정) | 외부 SMTP | 외부 SMTP | 다름 (의도) | ADR-012, WA-60 |
| AI | 사용 안 함 또는 `AI_PROVIDER=fake` | `fake` (실제 호출 0) | 실제 Provider (Test Key) | `fake` 권장 | 실제 Provider | 다름 (의도) | ADR-010, test-environment.md 5절 |
| SNS 인증 | fake-sns (sandbox와 공용 구현) | fake-sns Container | 실제 Provider (Test App) | 실제 | 실제 | 다름 (의도) | test-environment.md 6절 |
| TLS | 없음 (127.0.0.1 HTTP) | 없음 (`off`) | 없음 (`off`, EXC-SEC-001) | 없음 | ACME 공인 인증서 | pub만 TLS | configuration.md(deploy) 5절 |
| 설정 파일 | `env.sandbox` | `env.sandbox` (+ Runner가 실행마다 만드는 임시 Secret) | `env.test` + `env.test.local` | `env.stage` (+ `env.stage.local`) | `env.pub` + `env.pub.local` | 같은 Key 집합 (`env.example`) | AGENTS.md |
| 사용 주체 | Operator·Agent | Agent 전용 | Agent·Operator | Operator | Operator | - | AGENTS.md |
| Shell | PowerShell 7.6 / Git Bash (Git for Windows 2.56) | 같음 | bash (Ubuntu 기본) | 같음 | 같음 | 배포 Script는 Bash 문법 | docs/deploy/scripts.md |

## 2. 불일치와 대응

| 불일치 | 영향 | 대응 | 확인 방법 |
|---|---|---|---|
| 개발 PC는 Windows, 배포 대상은 Linux | 경로·줄바꿈·파일 권한·대소문자 차이로 Host에서만 실패 | backend는 개발 PC에서도 Linux Container(sandbox)로 E2E 실행. `.sh`는 LF 고정, 권한은 Container 안에서 검증 ([os-and-hardware.md](os-and-hardware.md) 4절) | `test:e2e`(sandbox), 배포 TASK의 `deployed` Suite |
| CPU Architecture : 개발 PC가 arm64(Windows on ARM)일 경우 | Image Build가 Emulation(QEMU)으로 느려지고, Android Emulator x86_64 Image 사용 불가 | 개발 PC는 x86_64를 기준으로 한다. arm64이면 점검 결과에 기록하고 `docker build --platform linux/amd64`(buildx QEMU)와 arm64 System Image로 대체 — 영향은 open-questions.md OQ-DEVENV-006 | check-plan.md C-02, `docker image inspect --format '{{.Architecture}}'` = `amd64` |
| Compose : 개발 PC v2, Host v1 1.29.2 | v2 전용 문법이 Host에서 실패 | Compose 파일은 v1 지원 문법만 (WA-04). 개발 PC에서는 `docker compose config`로, Host에서는 첫 배포 TASK에서 `docker-compose config -q`로 검증 | build-package.ps1 4-6, 배포 TASK |
| Docker Engine : 개발 PC 29.x(Desktop)와 Host 29.4.2 Minor 차이 | Build 결과 Image는 OCI 형식이므로 영향 작음. 새 Build 기능(예 : 새 `--platform` 동작) 사용 시 Host 적재 실패 가능 | Major 29 일치를 필수로 한다. Host에서 쓰는 기능은 `docker load`, Compose 실행뿐이다 | 배포 TASK의 Image Platform·ID 대조 (`images.list`) |
| test·stage는 TLS off, pub은 ACME | HSTS·인증서 관련 동작은 test에서 확인 불가 | pub 확인은 사용자 수동 V-09 (조회 위주). `EDGE_TLS_MODE=internal`로 test에서 TLS 경로만 선택 확인 가능 | docs/deploy/verification.md |
| test는 실제 AI·SNS, sandbox는 Fake | Fake와 실제 응답 형식 차이 | Port 계약 테스트(Fake·녹화 응답 공통)와 Test Host `ai-live`·Smoke로 보완 | test-environment.md 5절 |
| dev의 Flutter는 Windows, iOS Build는 사용자 Mac | iOS 고유 문제는 사용자 Mac에서만 발견 | 같은 Flutter 3.32.0·같은 `pubspec.lock`을 Mac에서 사용, iOS 결과 Report JSON 반입 | platform-hardware.md 1절, PLT-03 |
| Pub Host 구성은 가정 (WA-17) | test에서 확인한 결과가 pub에서 다를 수 있다 | 배포 Script `preflight.sh`가 OS·Docker·Compose·Disk를 매 배포 확인, 차이는 배포 기록에 남김 | docs/deploy/environment.md 3절 |

## 3. 환경별 Database 분리

```mermaid
flowchart TB
    subgraph PC["개발 PC (Docker Desktop)"]
        DEVDB[("dev : Compose Project bapsimlog-dev<br/>Volume bapsimlog-dev-pgdata (영속)<br/>127.0.0.1:15432")]
        SBXDB[("sandbox : Compose Project bapsimlog-sbx-RUN<br/>실행마다 새 Volume, 게시 없음")]
        TCDB[("fd Integration : testcontainers<br/>Session마다 새 Container, 임의 Port")]
    end
    subgraph TH["Test Host"]
        TDB[("test : db Container<br/>Test 데이터만")]
    end
    subgraph PH["Pub Host"]
        PDB[("pub : db Container<br/>실제 User 데이터")]
    end
    DEVDB -. "공유하지 않음" .- SBXDB
    SBXDB -. "공유하지 않음" .- TCDB
```

- dev와 sandbox·테스트 Database는 Compose Project 이름·Volume·Port가 모두 다르다. 테스트가 개발 데이터를 지우지 않는다 ([local-services.md](local-services.md) 2절).
- 운영(Pub) 데이터는 어떤 개발·테스트 환경으로도 복사하지 않는다 (CTRL-DATA-010).
