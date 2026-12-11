# 배포 도구 (Container · Image Build · 원격 접속)

- 작성 : TASK-00000014 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/dev-setup.md` 7.5절
- 입력 : [docs/deploy/environment.md](../deploy/environment.md) 1·5절, [docs/deploy/scripts.md](../deploy/scripts.md), [artifacts.md](../deploy/artifacts.md) 3절, [first-time-setup.md](../deploy/first-time-setup.md) Step 1·2, [backup-restore.md](../operation/backup-restore.md) 3.2절, `Tools/setup-ssh/README.md`, WA-04, WA-58, WA-72, WA-73

## 1. 도구

| 도구 | 용도 | 버전 | 필수 | 대상 OS | 근거 | 설치 방식 | 확인 명령 |
|---|---|---|---|---|---|---|---|
| Docker Desktop (Docker Engine) | Local Server, sandbox Compose, testcontainers, Image Build·`docker save` | Engine **29.x** (최소 29.4.2 = Host와 같은 Major, 기준 29.8.1 = Docker Desktop 4.93.0). 이미 29.x가 설치되어 있으면 갱신하지 않는다 | Y | Windows | ADR-014, technology-stack.md 3절 | 공식 Installer (`winget install --id Docker.DockerDesktop`), WSL2 Backend, **Linux Container Mode** | `docker version --format '{{.Server.Version}}'`, `docker info --format '{{.OSType}}'` = `linux` |
| Docker Compose v2 | `docker compose` (개발 PC) | **5.x** (최소 5.5.1, 기록 : 5.5.1 / TASK-00000011 검증 5.7.0) | Y | Windows | WA-04 | Docker Desktop 동봉 | `docker compose version --short` |
| Docker Buildx | `docker build --platform linux/amd64` | Docker Desktop 동봉 버전 | Y | Windows | WA-58, artifacts.md 3절 4-2 | Docker Desktop 동봉 | `docker buildx version`, `docker buildx ls`에 `linux/amd64` |
| Compose v1 1.29.2 | Host 호환 검사 | 개발 PC에 설치하지 않는다 | N | - | WA-04 | - | Host 검증은 첫 배포 TASK (`docker-compose config -q`) |
| Windows OpenSSH (ssh, scp, ssh-keygen) | 배포·운영 Script 전달·실행, `Tools/setup-ssh` | Windows 11 동봉 9.x | Y | Windows | docs/deploy/environment.md 1절 | 기본 설치 (없으면 Windows 선택적 기능 "OpenSSH Client" — 사용자 승인) | `& "$env:WINDIR\System32\OpenSSH\ssh.exe" -V` |
| Git Bash 도구 (`sha256sum`, `tar`, `awk`, `base64`, `cygpath`) | 배포 Script | Git for Windows 2.56.1 동봉 | Y | Windows | preflight.sh `require_local_tools` | Git for Windows | Git Bash에서 `command -v sha256sum tar awk base64 cygpath` |
| `tar` (PowerShell에서) | `build-package.ps1` | Windows 11 동봉 bsdtar 또는 Git `tar` | Y | Windows | build-package.ps1 사전 확인 | 기본 | `Get-Command tar` |
| Trivy | Image 취약점 검사 | 0.77.0 | Y | Windows | WA-73 | [toolchain.md](toolchain.md) 4절 | `trivy --version` |
| age / age-keygen | Backup 암호화 Key 생성(개발 PC), 복원 시 복호화 | **1.4.0** (Host apt 패키지 1.x와 형식 호환 — `age-encryption.org/v1`) | Y (운영 TASK 전) | Windows | backup-restore.md 3.2절, SI-11 | `winget install --id FiloSottile.age -e --version 1.4.0` 또는 공식 Release Zip | `age --version`, `age-keygen --version` |
| uv | `build-package.ps1`의 `uv build` | 0.13.14 | Y | Windows | build-package.ps1 | [toolchain.md](toolchain.md) 2절 | `uv --version` |
| Flutter 3.32.0 + Android SDK | `mobile/build-android.ps1` (AAB) | [platform-sdks.md](platform-sdks.md) | Y | Windows | client-distribution.md | - | `flutter --version` |
| Xcode 26 + Flutter 3.32.0 | `mobile/build-ios.sh` (IPA) | [platform-sdks.md](platform-sdks.md) 2절 | Y (iOS) | 사용자 Mac | WA-65 | 사용자 | `xcodebuild -version` |

## 2. Image Build 방식과 대상 Architecture

| 항목 | 정의 |
|---|---|
| Build 위치 | 개발 PC에서만 (Host Build 금지, TC-06, CTRL-SUPPLY-003) |
| 대상 | `IMAGE_PLATFORM=linux/amd64` (env.test = env.pub, WA-58) |
| 개발 PC가 x86_64일 때 | `docker build --platform linux/amd64` → Native Build (Emulation 없음) |
| 개발 PC가 arm64일 때 | 같은 명령, Docker Desktop의 QEMU Emulation 사용 (느림). 점검 결과에 기록 (OQ-DEVENV-006) |
| 외부 Image | `caddy:2.11.9-alpine`, `postgres:18.7-trixie`를 `deploy.conf`의 `*_IMAGE_DIGEST`로 Pull. Digest 기록은 `05010101`에서 `docker buildx imagetools inspect <image>`로 `linux/amd64` Manifest Digest 확인 후 `deploy.conf`에 기입 (현재 비어 있으면 `build-package.ps1` 사전 확인 실패) |
| 확인 | `docker image inspect bapsimlog-backend:<ver> --format '{{.Os}}/{{.Architecture}}'` = `linux/amd64` |
| 저장 | `docker save --platform linux/amd64` → 패키지 `images/*.tar` (artifacts.md 2절) |

## 3. 원격 접속 설정 (WA-72)

| 항목 | 규칙 | 주체 |
|---|---|---|
| SSH 설정 파일 | `src/config/ssh_config` (Git 관리, Host 별칭 블록. 실제 주소·계정은 이 파일과 Git 제외 Key에만 있고 문서·env 파일에는 별칭만) | `Tools/setup-ssh/make-ssh.ps1`이 작성 |
| Key 파일 | `src/config/<ssh_name>.key`, `.key.pub` — **Git 제외** (`.gitignore` `src/config/*.key*`). Key 내용은 열람·기록하지 않는다 | 사용자 실행 |
| Host Key 고정 | `src/config/known_hosts`, `StrictHostKeyChecking=yes`. 첫 접속 Fingerprint는 사용자가 Host Console 값과 대조 | 사용자 |
| 입력 파일 | `Tools/setup-ssh/.env` (Git 제외, 주소·계정·별칭) — `Tools/setup-ssh/env.example` 복사 후 사용자가 작성. Agent는 열람하지 않는다 | 사용자 |
| env 연결 | `src/env.test`의 `DEPLOY_HOST=`에 별칭(`ssh_name`) 기입 | 사용자 (Agent는 값 존재 여부만 확인) |
| 대상 | Test Host(필수, Agent 배포 TASK 전), Stage·Pub Host(사용자 필요 시) | 사용자 |
| 확인 | `./src/deploy/preflight.sh --env env.test --dry-run` (접속 없이 명령 출력), 실제 접속 확인은 `preflight.sh --env env.test` (Host 변경 없음, 읽기만) | Agent (사용자 설정 후) |

```mermaid
sequenceDiagram
    participant U as 사용자 (PowerShell 7)
    participant M as Tools/setup-ssh/make-ssh.ps1
    participant H as Test Host
    participant A as Agent (Git Bash)
    U->>U: env.example → .env 작성 (주소·계정·별칭)
    U->>M: -DryRun → 실행
    M->>H: 비밀번호 접속 (사용자 입력), 공유 Key 확인·등록
    M-->>U: src/config/ssh_config 별칭, Key 파일 (Git 제외)
    U->>U: src/env.test DEPLOY_HOST = 별칭
    A->>H: preflight.sh --env env.test (BatchMode, Key 인증)
    H-->>A: Docker·Compose·Disk 정보 (읽기)
```

## 4. 배포 Script 실행 환경

| 항목 | 정의 |
|---|---|
| Shell | Git Bash (`src/deploy/*.sh`, `src/script/operation/*.sh`), PowerShell 7 (`build-package.ps1`, `mobile/build-android.ps1`) |
| 실행 위치 | 저장소 루트 |
| ssh 선택 | Script가 `%WINDIR%\System32\OpenSSH\ssh.exe`를 자동 선택, `SSH_BIN`·`SCP_BIN`으로 변경 가능 (docs/deploy/environment.md 1절) |
| Agent 범위 | `--env env.test`만 (AGENTS.md). `env.stage`·`env.pub`는 사용자 |
| 개발 환경 TASK에서 확인할 것 | `build-package.ps1 -Release 0.0.0-devenv.1 -Env env.test -DryRun`의 "1. 사전 확인"에서 `도구 없음` 0건 (Dockerfile·Digest 경고는 해당 TASK 전이면 허용), 모든 배포·운영 Script `--help` 종료 코드 0, `shellcheck` 실행 |
