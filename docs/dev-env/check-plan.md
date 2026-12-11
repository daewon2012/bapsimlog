# 현재 개발 PC 점검 계획 (Check Plan)

- 작성 : TASK-00000014 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/dev-setup.md` 9절, 11.2절
- 수행 : setup-tasks.md의 첫 TASK `TASK-01010101` (현재 상태 점검). **이 TASK(14)에서는 점검을 실행하지 않았다.**
- 필요 버전의 근거 : [toolchain.md](toolchain.md), [platform-sdks.md](platform-sdks.md), [deploy-tools.md](deploy-tools.md), [os-and-hardware.md](os-and-hardware.md)

## 1. 점검 규칙

| 허용 | 금지 |
|---|---|
| 버전 출력·설치 여부·상태 조회 같은 읽기 전용 명령 | Software 설치·삭제·갱신 (`winget install`, `flutter upgrade`, `sdkmanager --install`, `uv python install` 등) |
| 파일·폴더 **존재** 확인 (`Test-Path`), `git check-ignore` | 시스템 설정·환경 변수·Registry·PATH 변경 |
| Docker Desktop이 이미 실행 중일 때의 조회 (`docker version`, `docker info`) | Docker Desktop·Container·Emulator·Process 시작·중지 |
| | Secret·Key 파일 **내용** 열람·기록 (`*.local`, `src/config/*.key`, `Tools/setup-ssh/.env`, `%USERPROFILE%\.ssh\*`) |
| | License 동의 (`flutter doctor --android-licenses`) |

- 실행 Shell : PowerShell 7이 있으면 `pwsh`, 없으면 Windows PowerShell 5.1 (C-04 결과에 따름). Git Bash 항목은 `& "$env:ProgramFiles\Git\bin\bash.exe" -lc '<명령>'`.
- 명령이 없으면(`CommandNotFoundException`) `없음`, 관리자 권한이 필요하거나 Docker가 꺼져 있어 확인할 수 없으면 `확인 불가`와 이유를 적는다.
- 출력에 사용자 이름·주소가 섞이는 명령(예 : `where`, `$env:JAVA_HOME`, `flutter doctor -v`)은 **경로를 `%USERPROFILE%` 등으로 바꾸거나 "설정됨/없음"만** 기록한다.
- `flutter --version`, `flutter doctor`는 처음 실행 시 Cache(Dart SDK·Analytics 설정)를 만들 수 있다. Flutter가 설치되어 있을 때만 실행하고, 첫 실행으로 Cache가 생기면 결과에 기록한다 (Software 설치가 아님). Analytics 동의 화면이 나오면 응답하지 않고 `확인 불가`로 둔다.

## 2. 점검 항목

| ID | 점검 항목 | 필요 버전 / 조건 | 확인 명령 (읽기 전용) | 판정 기준 | 불일치 시 조치 TASK |
|---|---|---|---|---|---|
| C-01 | 운영체제 | Windows 11, Build 22631 이상 | `Get-CimInstance Win32_OperatingSystem \| Select-Object Caption, Version, BuildNumber` | Caption에 Windows 11, Build ≥ 22631 | OS 갱신 (사용자) |
| C-02 | CPU Architecture | x86_64 | `$env:PROCESSOR_ARCHITECTURE` (`AMD64`) | `AMD64` = 정상, `ARM64` = 버전 불일치(대체 절차, OQ-DEVENV-006) | 기록 후 대체 절차 |
| C-03 | Memory / Disk | 16 GB 이상 / 여유 100 GB 이상 | `[math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory/1GB)`, `Get-PSDrive -PSProvider FileSystem \| Select-Object Name, @{n='FreeGB';e={[math]::Round($_.Free/1GB)}}` | 기준 이상 (권장 미달은 "정상(권장 미달)") | 사용자 판단 |
| C-04 | PowerShell 7 | 7.6.11 (허용 7.6.x) | `pwsh -NoProfile -Command '$PSVersionTable.PSVersion.ToString()'` | 7.6.x | `01020102` |
| C-05 | Git | 2.56.1.windows.2 (허용 ≥ 2.50) | `git --version` | 허용 범위 | `01020101` |
| C-06 | Git Bash 도구 | bash, `sha256sum`, `tar`, `awk`, `base64`, `cygpath` | `& "$env:ProgramFiles\Git\bin\bash.exe" -lc 'bash --version \| head -1; command -v sha256sum tar awk base64 cygpath'` | 6개 모두 경로 출력 | `01020101` |
| C-07 | Repository Git 설정 | `core.autocrlf=false`, `core.longpaths=true`, `core.hooksPath=.githooks` | `git config --local --get core.autocrlf` (각 Key) | 값 일치 (없음 = 불일치) | `01030101`, `01050201` |
| C-08 | Git 사용자 설정 | 설정됨 | `git config --get user.name` → **값 기록 금지, "설정됨/없음"만** | 설정됨 | 사용자 |
| C-09 | uv | 0.13.14 | `uv --version` | 일치 | `01020201` |
| C-10 | Python 3.14.11 (uv 관리) | 3.14.11 | `uv python list --only-installed` (경로 열 제외하고 버전만 기록) | `cpython-3.14.11` 있음 | `01020201` |
| C-11 | 시스템 Python (참고) | 무관 | `Get-Command python, py -ErrorAction SilentlyContinue \| Select-Object Name, Version` | 기록만 (판정 없음) | - |
| C-12 | Docker Engine | 29.x (≥ 29.4.2) | `docker version --format '{{.Server.Version}}'` | Major 29 | `05010101` |
| C-13 | Docker Container Mode | linux (OQ-TEST-009) | `docker info --format '{{.OSType}}/{{.Architecture}}'` | `linux/x86_64` | `05010101` |
| C-14 | Docker Compose v2 | 5.x (≥ 5.5.1) | `docker compose version --short` | 허용 범위 | `05010101` |
| C-15 | Docker Buildx·Platform | `linux/amd64` 지원 | `docker buildx ls` | `linux/amd64` 포함 | `05010101` |
| C-16 | WSL2 | 설치·기본 Version 2 | `wsl --status` | Default Version 2 | `05010101` (사용자 승인) |
| C-17 | CPU 가상화 | Firmware 사용 가능 | `(Get-CimInstance Win32_Processor).VirtualizationFirmwareEnabled` (Hyper-V 실행 중이면 False로 보일 수 있음 → `systeminfo`의 "Hyper-V 요구 사항" 줄로 보조 확인) | True 또는 "하이퍼바이저가 감지됨" | 사용자 (BIOS) |
| C-18 | Flutter SDK | 3.32.0 / Dart 3.8.0, channel stable | `flutter --version --machine` | `frameworkVersion` = 3.32.0 | `05020101` |
| C-19 | Flutter Doctor 요약 | Android toolchain `[✓]` | `flutter doctor` (요약만, 경로 제거) | Android toolchain·Connected device 외 오류 없음 (Chrome·Visual Studio 항목은 무시) | `05020101` |
| C-20 | JDK | 17 (Major) | `java -version 2>&1` | `17.0.x` | `05020101` |
| C-21 | JAVA_HOME / ANDROID_HOME | 설정됨 | `[bool]$env:JAVA_HOME`, `[bool]($env:ANDROID_HOME ?? $env:ANDROID_SDK_ROOT)` — **경로 기록 금지** | True | `05020101` |
| C-22 | Android SDK 구성요소 | `platforms;android-36`, `build-tools;36.0.0`, `platform-tools`, `emulator`, System Image 36·30 (x86_64) | `sdkmanager --list_installed` | 6개 모두 있음 | `05020101`, `05020201` |
| C-23 | adb | 36.0.x | `adb version` (첫 줄) | 있음 | `05020101` |
| C-24 | Emulator 가속 | WHPX 사용 가능 | `emulator -accel-check` | `WHPX ... is installed and usable` 류 | `05020201` (사용자 승인) |
| C-25 | AVD | `bapsimlog-api36`, `bapsimlog-api30` | `emulator -list-avds` | 2개 | `05020201` |
| C-26 | ShellCheck | 0.12.0 | `shellcheck --version` | 일치 (기록 : TASK-00000011 시점 미설치) | `01050201` |
| C-27 | PSScriptAnalyzer | 1.25.0 | `pwsh -NoProfile -Command "Get-Module -ListAvailable PSScriptAnalyzer \| Select-Object -ExpandProperty Version"` | 1.25.0 포함 (기록 : TASK-00000011에서 1.24.0 사용) | `01050201` |
| C-28 | Trivy / osv-scanner / gitleaks | 0.77.0 / 2.7.1 / 8.30.1 | `trivy --version`, `osv-scanner --version`, `gitleaks version` | 각각 일치 | `01050201` |
| C-29 | age | 1.4.0 | `age --version` | 일치 | `05030101` |
| C-30 | OpenSSH Client | 있음 | `& "$env:WINDIR\System32\OpenSSH\ssh.exe" -V`, `Test-Path "$env:WINDIR\System32\OpenSSH\scp.exe"` | 둘 다 있음 | `05030101` |
| C-31 | Port 사용 여부 | 8000, 8080, 8443, 8025, 8090, 15432, 11025, 18025 비어 있음 | `Get-NetTCPConnection -State Listen -ErrorAction SilentlyContinue \| Where-Object LocalPort -in 8000,8080,8443,8025,8090,15432,11025,18025 \| Select-Object LocalPort, OwningProcess` (Process 이름만 `Get-Process -Id`로) | 없음 = 정상. 사용 중이면 대체 Port 기록 (local-services.md 2절) | `05010201` |
| C-32 | env 파일 존재 | example·sandbox·test·stage·pub·test.local·pub.local | `Test-Path src/env.example` 등 (**내용 열람 금지**) | 존재 기록 | `01040101` |
| C-33 | Secret 파일 Git 제외 | `.local`, `src/config/*.key`, `Tools/setup-ssh/.env` 제외 | `git check-ignore -q src/env.test.local; $LASTEXITCODE` (각 경로) | 모두 0 | `01030101` |
| C-34 | Repository 설정 파일 | `.editorconfig`, `.gitattributes`, `.githooks/pre-commit`, `.vscode/extensions.json` | `Test-Path` | 존재 (없음 = 조치) | `01030101`, `01050201` |
| C-35 | backend·mobile 골격 | `src/backend/pyproject.toml`·`uv.lock`, `src/mobile/pubspec.yaml`·`pubspec.lock` | `Test-Path` | 존재 (없음 = 조치) | `01030201`, `01030301` |
| C-36 | SSH 별칭 (Test Host) | `src/config/ssh_config`에 Host 블록 1개 이상 | `(Select-String -Path src/config/ssh_config -Pattern '^Host\s+\S' ).Count` — **HostName·User 줄은 출력하지 않음** | ≥ 1 (사용자 작업 전이면 `없음`) | `05030201` (사용자) |
| C-37 | deploy.conf Image Digest | `EDGE_IMAGE_DIGEST`, `DB_IMAGE_DIGEST` 형식 `sha256:` 64자 | `Select-String -Path src/deploy/deploy.conf -Pattern '^(EDGE\|DB)_IMAGE_DIGEST=sha256:[0-9a-f]{64}$'` | 2줄 | `05010101` |
| C-38 | VS Code (선택) | 무관 | `code --version` (첫 줄) | 기록만 | - |
| C-39 | 사용자 Mac (iOS) | macOS ≥ 15.6, Xcode 26.x, Flutter 3.32.0, CocoaPods 1.16.2 | Agent 확인 불가 — 사용자가 `05040101`에서 확인 | `확인 불가 (사용자 Mac)` | `05040101` (사용자) |
| C-40 | 외부 Console 계정·Key | Apple Developer, Play Console, Google Cloud OAuth, Kakao Developers, AI Provider, SMTP | Agent 확인 불가 (env.test의 공개 Key·env.test.local Key **존재 여부**만 `01040101` 검사 Script로) | `확인 불가` 또는 Key 존재 여부 | `05050101` (사용자) |

### 2.1 이전 TASK에 기록된 개발 PC 정보 (점검 전 참고값)

| 항목 | 기록 | 출처 |
|---|---|---|
| OS | Windows 11 Pro (Build 26300) | 이 TASK 실행 환경 정보 |
| Docker Engine / Compose | 29.8.1 / 5.5.1 | technology-stack.md 3절, deployment-architecture.md 1절 |
| Compose (실제 검증 시) | v2 5.7.0 | docs/deploy/configuration.md 1절 (TASK-00000011) |
| PSScriptAnalyzer | 1.24.0 (사용됨) | docs/deploy/scripts.md 5절 |
| ShellCheck | 미설치 | docs/deploy/scripts.md 5절 |
| PowerShell 7 | 사용됨 (버전 미기록) | TASK-00000011 Script 검증 |

이 값은 판정에 쓰지 않는다. 점검 TASK가 실제 값으로 current-state.md를 만들고, technology-stack.md의 개발 PC Docker·Compose 버전과 다르면 문서를 갱신한다 (OQ-DEVENV-001).

## 3. 결과 기록 형식

결과 파일 : `TASKS/TASK-01010101/current-state.md`

```markdown
# 개발 PC 현재 상태 (TASK-01010101)

- 점검 일시 : 2027-01-05 10:30 (Asia/Seoul)
- 개발 PC : Windows 11 Pro, Build <번호>, CPU Architecture AMD64, Memory <GB>, Disk 여유 <드라이브:GB>
- 실행 Shell : PowerShell <버전>
- 점검 계획 : docs/dev-env/check-plan.md (점검 ID C-01 ~ C-40)

| 점검 ID | 점검 항목 | 필요 버전 | 현재 버전 | 상태 | 조치 |
|---|---|---|---|---|---|
| C-09 | uv | 0.13.14 | 0.11.2 | 버전 불일치 | 01020201 |
| C-18 | Flutter SDK | 3.32.0 | - | 없음 | 05020101 |
| C-24 | Emulator 가속 | WHPX | - | 확인 불가 (Android SDK 없음) | 05020201 |

## 요약
- 정상 n / 없음 n / 버전 불일치 n / 확인 불가 n
- 설치가 필요 없는 TASK : (예) 01020101 — 확인만 하고 넘어간다
- 사용자 조치 필요 : (예) WHPX 활성화 승인, Mac 준비
```

| 상태 값 | 의미 |
|---|---|
| `정상` | 필요 버전·조건 충족 |
| `없음` | 명령·파일이 없음 |
| `버전 불일치` | 있으나 필요 버전·범위와 다름 |
| `확인 불가` | 관리자 권한 필요, Docker 꺼짐, 장비 미연결, 사용자 Mac 등 — **이유를 함께 적는다** |

- 개인 정보(사용자 이름, 이름이 들어간 경로, Email), Secret, Host 주소·SSH 별칭의 실제 접속 정보는 기록하지 않는다.
- 점검 결과는 이후 TASK의 입력이다. `정상` 항목의 설치 TASK는 확인 명령만 다시 실행하고 넘어간다.

## 4. 점검 흐름

```mermaid
flowchart TB
    S["TASK-01010101 시작"] --> A["C-01 ~ C-03 OS·Hardware"]
    A --> B["C-04 ~ C-11 Shell·Git·Python"]
    B --> D{"Docker Desktop 실행 중?"}
    D -->|예| E["C-12 ~ C-16 Docker"]
    D -->|아니오| F["C-12 ~ C-15 확인 불가 (시작하지 않음)"]
    E --> G["C-17 ~ C-25 가상화·Flutter·Android"]
    F --> G
    G --> H["C-26 ~ C-31 검사 도구·배포 도구·Port"]
    H --> I["C-32 ~ C-37 Repository·설정 (존재만)"]
    I --> J["C-38 ~ C-40 선택·사용자 항목"]
    J --> R["current-state.md 작성, 조치 TASK 표시"]
```
