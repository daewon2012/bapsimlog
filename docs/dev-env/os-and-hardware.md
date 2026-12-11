# 운영체제 · Hardware · Shell

- 작성 : TASK-00000014 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/dev-setup.md` 7.1절
- 입력 : [docs/deploy/environment.md](../deploy/environment.md) 1절, [docs/deploy/scripts.md](../deploy/scripts.md), [platform-hardware.md](../test/platform-hardware.md) 1절, WA-58, WA-65

## 1. 지원 운영체제

| 대상 | 운영체제 | CPU | 용도 | 필수 | 근거 |
|---|---|---|---|---|---|
| 개발 PC | Windows 11 Pro/Enterprise 23H2 (Build 22631) 이상 | x86_64 (권장 기준) | backend 개발·테스트, Android Build·Emulator, Release Package Build, 배포·운영 Script 실행 | Y | ENV-01, docs/deploy/environment.md |
| 사용자 Mac | macOS 15.6 이상 (Xcode 26 실행 조건) | Apple Silicon 또는 Intel | iOS Build·서명·TestFlight 업로드, iOS Simulator·실제 기기 테스트 | Y (iOS 배포 시) | WA-65, client-distribution.md |

- 개발 PC가 Windows on ARM(arm64)이면 [environment-matrix.md](environment-matrix.md) 2절의 대응을 따른다 (OQ-DEVENV-006).
- Linux·macOS를 backend 개발 PC로 쓰는 경우는 정의하지 않는다 (`run.sh`·배포 Script는 Bash라 동작은 가능하나 `build-package.ps1`, `build-android.ps1`은 PowerShell 7 필요).

## 2. 최소 Hardware (개발 PC)

| 항목 | 최소 | 권장 | 계산 근거 |
|---|---|---|---|
| CPU | 4 Core, 가상화(VT-x / AMD-V) Firmware 사용 가능 | 8 Core 이상 | Docker Desktop(WSL2), Android Emulator 가속, Gradle Build 병행 |
| Memory | 16 GB | 32 GB | Docker Desktop WSL2 할당 4 ~ 6 GB(sandbox Compose 5 Container + testcontainers), Emulator 1대 2 ~ 4 GB(API 36), Gradle Daemon 2 ~ 4 GB, IDE 2 GB |
| Disk 여유 | 100 GB (SSD) | 200 GB | Android SDK + System Image 2개 ≈ 20 GB, Flutter SDK·Pub Cache ≈ 5 GB, Gradle Cache ≈ 5 GB, Docker Image·Volume ≈ 15 GB, Release Package 보관 3개 × 1 GB, Trivy DB ≈ 1 GB, uv Cache ≈ 2 GB |
| Network | 외부 Registry(PyPI, pub.dev, Docker Hub, Google Maven, GitHub Release) 접속, Test Host 내부망 접속 | - | 설치·Lock 해석·Image Pull, 배포 TASK |

## 3. Shell과 Script 작성 기준

| Shell | 버전 | 사용처 | 작성 규칙 | 근거 |
|---|---|---|---|---|
| PowerShell 7 (`pwsh`) | 7.6.11 (LTS) | `build-package.ps1`, `mobile/build-android.ps1`, `src/tests/suites/run.ps1`, `Tools/` 도구, 개발 환경 점검 Script | `#Requires -Version 7.0`, `$ErrorActionPreference='Stop'`, 외부 명령 종료 코드 검사, PSScriptAnalyzer 통과, UTF-8 **BOM 포함** 저장 | docs/deploy/scripts.md 2절, AGENTS.md |
| Windows PowerShell 5.1 | OS 기본 | `Tools/setup-ssh/make-ssh.ps1`만 (5.1·7 겸용) | 새 Script는 5.1을 대상으로 하지 않는다 | Tools/setup-ssh/README.md |
| Git Bash | Git for Windows 2.56.1 동봉 bash | 배포·운영 Script(`src/deploy/*.sh`, `src/script/operation/*.sh`), `run.sh` | `set -Eeuo pipefail`, ShellCheck 통과, LF 줄바꿈, Host(Ubuntu bash 5.2)와 같은 문법만, GNU 전용 옵션은 Git Bash에도 있는 것만 (`sha256sum`, `tar`, `awk`, `base64`, `cygpath`) | docs/deploy/scripts.md |
| bash (사용자 Mac) | macOS 기본 bash 3.2 또는 Homebrew bash 5 | `mobile/build-ios.sh`, `run.sh device -Platform ios` | macOS 기본 bash 3.2에서도 동작 (연관 배열·`mapfile` 금지) | client-distribution.md 4절 |

- 명령 예시는 저장소 루트를 현재 디렉터리로 둔다. 사용자 이름이 들어가는 절대 경로를 Script·문서에 쓰지 않는다 (`$env:USERPROFILE`, `$HOME`, `%LOCALAPPDATA%` 사용).

## 4. 운영체제 간 차이 대응

| 항목 | 규칙 | 적용 방법 |
|---|---|---|
| 경로 구분자 | 문서·설정·Script는 `/`를 쓴다. PowerShell은 `Join-Path`, Bash에서 Windows 실행 파일에 넘길 때만 `cygpath -w` | 기존 `src/deploy/lib/common.sh` `native_path` 방식 유지 |
| 줄바꿈 | 저장소는 **LF**. 예외 : `*.ps1`, `*.psm1`, `*.psd1`, `*.cmd`, `*.bat`은 CRLF | `.gitattributes`로 강제 ([editor-and-vcs.md](editor-and-vcs.md) 2절), `core.autocrlf=false` |
| 파일명 대소문자 | 배포 Host·Container는 대소문자를 구분한다. 이름은 소문자 `snake_case`(Python·Dart) / `kebab-case`(Script·문서). 대소문자만 다른 이름 금지 | 정적 검사(`static` 단계)에 대소문자 충돌 검사 추가 제안 (82-01-03) |
| 문자 Encoding | 모든 Source·문서 UTF-8. PowerShell Script만 UTF-8 BOM (5.1 호환·한국어 출력) | `.editorconfig` `charset` |
| 실행 권한 | `*.sh`는 Git Index에 실행 권한(`100755`) 기록, Host에서는 항상 `bash <script>` 또는 ssh 표준 입력으로 실행해 권한에 의존하지 않는다 | `git update-index --chmod=+x` (Repository 구조 TASK) |
| 파일 권한 의미 | Windows에서는 POSIX 권한(0600 등) 검증 불가 | 권한 검증은 Linux Container 안(e2e)·Host에서만 (test-environment.md 6절) |
| 시간대 | 개발 PC 시간대와 무관하게 테스트는 `FixedClock`·명시 시간대 사용 | TEST.md, test-environment.md 6절 |

## 5. 필요한 OS 기능

| 기능 | 용도 | 확인 (읽기 전용) | 변경 주체 |
|---|---|---|---|
| CPU 가상화 (Firmware) | WSL2, Emulator 가속 | `(Get-CimInstance Win32_Processor).VirtualizationFirmwareEnabled` | 사용자 (BIOS/UEFI 설정) |
| WSL2 (Virtual Machine Platform) | Docker Desktop WSL2 Backend | `wsl --status` | 사용자 승인 후 설치 TASK (관리자) |
| Windows Hypervisor Platform (WHPX) | Android Emulator 하드웨어 가속 (Hyper-V·WSL2와 공존) | `emulator -accel-check` (Android SDK 설치 후) | **사용자 승인** (관리자, 재부팅 필요할 수 있음) — Q-101 |
| 개발자 모드 | 필요 없음 (Flutter Windows Desktop Build를 하지 않으므로 Symlink 권한 불필요) | - | - |
| 긴 경로 (`core.longpaths`) | Flutter·Gradle 깊은 경로 | `git config --get core.longpaths` | Repository 단위 `git config core.longpaths true` (Registry 변경 없음) |
| BitLocker·화면 잠금 | `env.*.local`·서명 Key 보호 (SEC-OPS-005 ④, Should) | `manage-bde -status`는 관리자 필요 → 사용자 확인 | 사용자 |
