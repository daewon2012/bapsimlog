# 환경 구축 TASK 후보 (TASK 생성 입력)

- 작성 : TASK-00000014 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/dev-setup.md` 10절, AGENTS.md TASK ID 체계
- 사용 : TASK-00000015가 이 후보로 Major 01(개발환경)·05(외부 툴 설정) TASK를 만든다. 첫 TASK는 [check-plan.md](check-plan.md)에 따른 현재 상태 점검이다. 완료 조건에는 [verification.md](verification.md)의 V-DEV ID를 넣는다.
- ID 규칙 : `TASK-AABBCCNN` — AA Major(01 개발환경 / 05 외부 툴 설정), BB 중 분류, CC 세부 분류, NN 작업 번호. 아래 ID는 **후보**이며 TASK-00000015가 확정한다.
- 공통 규칙 (모든 후보 TASK의 목표에 넣는다)
  - 설치 전 `TASKS/TASK-01010101/current-state.md`를 확인해 `정상` 항목은 확인 명령만 다시 실행하고 넘어간다.
  - 설치·PATH(사용자 환경 변수)·OS 기능 변경은 Q-101 답변 범위 안에서만 한다. 관리자 권한·재부팅이 필요한 단계는 사용자에게 요청하고 결과를 기다린다.
  - 버전은 [toolchain.md](toolchain.md)·[platform-sdks.md](platform-sdks.md)·[deploy-tools.md](deploy-tools.md)의 값을 쓴다. 다른 버전이 필요하면 문서를 먼저 고치고 사유를 report.md에 남긴다.
  - 결과물 조건 : 작업 내용 설계 문서(1 ~ 3장)를 `TASKS/{TASK 이름}/`에 저장 (TASK-00000015 공통 규칙).
  - Secret·사용자 이름 경로·Host 주소를 결과에 기록하지 않는다.

## 1. 후보 목록

| 순서 | 후보 TASK ID | 이름 | Major | 내용 | 선행 | 수행 | 완료 기준 (검증) |
|---|---|---|---|---|---|---|---|
| 0 | TASK-01010101 | 현재 상태 점검 | 01 개발환경 | check-plan.md C-01 ~ C-40 읽기 전용 점검, `current-state.md` 작성, 이후 TASK별 "설치 필요/확인만" 표시 | - | Agent | 모든 점검 항목 상태 기록 (정상/없음/버전 불일치/확인 불가+이유), 민감정보 없음 |
| 1 | TASK-01020101 | Git·Git Bash 설정 | 01 | Git for Windows 2.56.1 (필요 시), Repository 단위 `core.autocrlf=false`, `core.longpaths=true`, Git Bash 도구 확인. `user.name`·`user.email`은 사용자 | 0 | Agent (+사용자 : Git 사용자 설정) | V-DEV-02 |
| 2 | TASK-01020102 | PowerShell 7.6 LTS | 01 | PowerShell 7.6.11 설치(필요 시) | 0 | Agent | V-DEV-01 |
| 3 | TASK-01020201 | uv·Python 3.14.11 | 01 | uv 0.13.14 설치, `uv python install 3.14.11` | 0 | Agent | V-DEV-03 (uv 버전, `uv python find 3.14.11`) |
| 4 | TASK-01030101 | Repository 기본 구조·Editor 설정 | 01 | `.editorconfig`, `.gitattributes`, `.gitignore` 보강(configuration.md 4절), `.vscode/extensions.json`·`settings.json`, `*.sh` 줄바꿈·실행 비트 정리, `src/script/dev/dev.ps1`·`dev.sh` 표준 명령 진입점 골격(toolchain.md 6절) | 1, 2 | Agent | V-DEV-42, V-DEV-43, `dev.ps1 -Help` 종료 코드 0 |
| 5 | TASK-01030201 | backend 의존성 선언·uv.lock 확정 | 01 | `src/backend/pyproject.toml`(technology-stack.md 1절 Runtime 의존성 + dev group : toolchain.md 2절), `.python-version`, `uv lock`, 최소 Package `bapsimlog/__init__.py`, 샘플 테스트 1개, import-linter 샘플 Contract. 충돌 시 Patch·Minor 조정 후 technology-stack.md 갱신 | 3, 4 | Agent | V-DEV-10, 20, 21, 22, 23, 34 |
| 6 | TASK-05020101 | JDK 17·Android SDK·Flutter 3.32.0 | 05 외부 툴 설정 | Temurin 17, Android cmdline-tools·platform 36·build-tools 36.0.0·platform-tools·emulator, Flutter 3.32.0 Zip 설치, 사용자 환경 변수(`JAVA_HOME`, `ANDROID_HOME`, PATH), `flutter config --no-analytics`, **License 동의는 사용자** | 0 | Agent + 사용자 (License) | V-DEV-05, 06, 07 |
| 7 | TASK-01030301 | mobile Flutter 골격·pubspec.lock 확정 | 01 | `flutter create --org <역도메인 — WA-56 확정 전 임시 값, 확정 시 변경> --project-name bapsimlog --platforms android,ios src/mobile`, `pubspec.yaml`(technology-stack.md 2절 정확한 버전), `flutter pub get` → `pubspec.lock`, Android `compileSdk`·`targetSdk` 36, AGP 8.9.1 / Gradle 8.12 / Kotlin 2.1.0, minSdk 확정(OQ-DEVENV-002), `analysis_options.yaml`, 샘플 Widget 테스트·`integration_test/smoke_test.dart` 1개. Analyzer 충돌 시 freezed·json_serializable 조정(ADR-004 후속) | 4, 6 | Agent | V-DEV-24, 25, 26, 36 |
| 8 | TASK-01040101 | 설정 파일 점검·env Key 검사 Script | 01 | `Tools/dev-env/check-env-keys.ps1` 작성(configuration.md 5절), `env.example`·`env.sandbox`에 `DEV_*` Key 추가, Agent 범위 env 검사, 사용자에게 `-IncludeUserEnv` 실행 요청 | 4 | Agent (+사용자 V-DEV-41) | V-DEV-40, (사용자) V-DEV-41 |
| 9 | TASK-01050101 | 테스트 도구 확인 | 01 | dev group 도구(pytest-timeout 2.4.0, pip-audit 2.10.1 포함) 실행 확인, testcontainers 샘플 1개, mobile 샘플 테스트 실행 확인. Suite·Reporter 코드는 만들지 않음 (82-01-01) | 5, 7, 11 | Agent | V-DEV-10, 34, 35, 36 |
| 10 | TASK-01050201 | 정적·보안 검사 도구·Commit Hook | 01 | ShellCheck 0.12.0, PSScriptAnalyzer 1.25.0, Trivy 0.77.0, osv-scanner 2.7.1, gitleaks 8.30.1 설치(`%LOCALAPPDATA%\bapsimlog-tools\bin`, Checksum 확인), `.gitleaks.toml`, `.githooks/pre-commit`, `core.hooksPath`, 기존 Script ShellCheck·PSScriptAnalyzer 실행 결과 기록 | 1, 2 | Agent | V-DEV-09, 28, 37, 38 |
| 11 | TASK-05010101 | Docker Desktop 점검·외부 Image Digest 고정 | 05 | Docker Engine 29.x·Linux Container·WSL2 확인(설치·설정 변경은 사용자 승인), `caddy:2.11.9-alpine`·`postgres:18.7-trixie`·`axllent/mailpit:v1.35.0`·`python:3.14.11-slim-trixie` `linux/amd64` Digest 확인 → `deploy.conf` `EDGE_IMAGE_DIGEST`·`DB_IMAGE_DIGEST` 기입, technology-stack.md 개발 PC 버전 갱신(OQ-DEVENV-001) | 0 | Agent (+사용자 : Docker 설치·WSL 변경 시) | V-DEV-04, 46 |
| 12 | TASK-05010201 | dev Local Server | 05 | `src/deploy/compose.dev.yaml`(db, mailpit — v1 호환 문법), `src/script/dev/services.ps1`(up/down/reset/status/seed), `src/.dev/` Git 제외, DB Role 초기화(배포 `db` 초기화 Script 재사용) | 4, 8, 11 | Agent | V-DEV-30, 32, 33 (V-DEV-31은 5 이후) |
| 13 | TASK-05020201 | Android Emulator | 05 | System Image API 36·30 (x86_64), AVD `bapsimlog-api36`·`bapsimlog-api30`, WHPX 가속(**사용자 승인·관리자**), 골격 App 실행 | 6, 7 | Agent + 사용자 (WHPX) | V-DEV-08, 27 |
| 14 | TASK-05030101 | 배포 도구 확인 | 05 | OpenSSH·Git Bash 도구·age 1.4.0, `build-package.ps1 -DryRun` 사전 확인, 임시 Image amd64 Build, Trivy Scan 실행, 모든 배포·운영 Script `--help` | 3, 10, 11 | Agent | V-DEV-11, 45, 46, 47, 49 |
| 15 | TASK-05030201 | Test Host SSH 별칭 등록 (사용자) | 05 | 사용자가 `Tools/setup-ssh/make-ssh.ps1`로 Test Host Key 로그인 설정(WA-72), `src/env.test` `DEPLOY_HOST` 기입. Agent는 `preflight.sh --env env.test` 확인만. Stage·Pub은 사용자 필요 시 | 14 | **사용자** → Agent 확인 | V-DEV-48 |
| 16 | TASK-05040101 | iOS Build 환경 (사용자 Mac) | 05 | macOS ≥ 15.6, Xcode 26.x, Flutter 3.32.0, CocoaPods 1.16.2, 저장소 Clone, 골격 iOS Simulator Build — **Flutter 3.32.0 + Xcode 26 호환 확인(Q-100)** | 7 | **사용자** (Agent는 절차 문서) | V-DEV-50, 51, 52 |
| 17 | TASK-05050101 | 외부 Console·계정 준비 (사용자) | 05 | 4절 체크리스트 : Apple Developer·App Store Connect, Google Play Console, Google Cloud OAuth Client(Android SHA-1·iOS·Web), Apple Sign in with Apple(Services ID·Key), Kakao Developers(Native App Key·키 해시·Admin Key), AI Provider Test Key, SMTP 발송 계정(Test), Android Upload Key, Backup age Key. 공개 값 → env.test, Secret → env.test.local | 7 (Package ID·SHA-1 필요) | **사용자** → Agent Key 존재 확인 | V-DEV-53, V-DEV-40 |
| 18 | TASK-01090101 | 환경 준비 완료 검증 | 01 | `Tools/dev-env/check-dev-env.ps1` 작성·실행, 결과 `TASKS/TASK-01090101/dev-env-check.md`, verification.md 3절 판정, 사용자 대기 항목 정리 | 1 ~ 14 (15 ~ 17은 SKIP 허용) | Agent | verification.md 3절 "개발 시작 가능"·"Android" 판정 PASS |

- TASKS.md Category 문구 제안 (20자 이내) : `## 개발환경 (01)`, `## 외부 툴 설정 (05)`.
- 상태 IDEA로 둘 것 없음. 사용자 TASK(15, 16, 17)는 TODO로 만들되 수행 주체가 사용자임을 목표 첫 줄에 쓴다.

## 2. 선행 관계

```mermaid
flowchart TB
    T0["01010101 현재 상태 점검"] --> T1["01020101 Git"]
    T0 --> T2["01020102 PowerShell 7.6"]
    T0 --> T3["01020201 uv·Python"]
    T0 --> T6["05020101 JDK·Android SDK·Flutter"]
    T0 --> T11["05010101 Docker·Digest"]
    T1 --> T4["01030101 Repository·Editor"]
    T2 --> T4
    T3 --> T5["01030201 backend Lock"]
    T4 --> T5
    T4 --> T7["01030301 mobile 골격·Lock"]
    T6 --> T7
    T4 --> T8["01040101 env Key 검사"]
    T1 --> T10["01050201 정적·보안 도구·Hook"]
    T2 --> T10
    T4 --> T12["05010201 dev Local Server"]
    T8 --> T12
    T11 --> T12
    T5 --> T9["01050101 테스트 도구 확인"]
    T7 --> T9
    T11 --> T9
    T6 --> T13["05020201 Emulator (WHPX 사용자 승인)"]
    T7 --> T13
    T3 --> T14["05030101 배포 도구"]
    T10 --> T14
    T11 --> T14
    T14 --> T15["05030201 SSH 별칭 (사용자)"]
    T7 --> T16["05040101 iOS Mac (사용자)"]
    T7 --> T17["05050101 외부 Console (사용자)"]
    T5 --> T18["01090101 완료 검증"]
    T9 --> T18
    T10 --> T18
    T12 --> T18
    T13 --> T18
    T14 --> T18
```

## 3. 다른 Major와의 의존 (TASK-00000015 참고)

| 후속 TASK | 이 후보 중 선행 | 이유 |
|---|---|---|
| 테스트 기반 구축 82-01-01 | 01090101 (최소 01030201, 01030301, 01050101) | uv·Python·Flutter·Docker·Git Bash 설치 후 (test-strategy.md 9.1) |
| 82-01-03 static·ops 단계 | 01050201 | ShellCheck·PSScriptAnalyzer·gitleaks 필요 |
| 82-01-04 sandbox E2E 기반 | 05010101, 05010201 | Digest·Compose·Mailpit |
| 공통 기능 10-xx (backend·mobile) | 01090101 | 골격·Lock·도구 |
| PLT-01 Android Emulator `device` | 05020201 | AVD·가속 |
| PLT-03 iOS Simulator | 05040101 | 사용자 Mac |
| 첫 배포 (80) | 05030101, 05030201, 05010101 | 도구·SSH·Digest |
| Client 배포 80-05 (Android 내부 테스트) | 05050101 (Upload Key·Play Console), 05020101 | 서명·Console |
| 운영 Backup 81 | 05030101 (age), 05050101 (age Key 생성) | backup-restore.md 3.2 |
| `ai-live`, Test Host SNS 실제 확인 | 05050101 | AI Test Key, SNS Test App |

## 4. 사용자 작업 체크리스트 (`05030201`, `05040101`, `05050101` 등)

| 항목 | 내용 | 결과 전달 방법 | 관련 |
|---|---|---|---|
| 설치 승인 범위 | Q-101 답변 (사용자 단위 설치·PATH, 관리자 작업 목록) | open-request.md | 모든 설치 TASK |
| Git 사용자 설정 | `git config --global user.name`/`user.email` (값은 전달하지 않음) | "완료" 회신 | 01020101 |
| Android SDK License | `flutter doctor --android-licenses`에서 내용 확인 후 동의 | "완료" 회신 | 05020101 |
| WHPX 활성화 | 관리자 PowerShell `Enable-WindowsOptionalFeature -Online -FeatureName HypervisorPlatform` (재부팅 필요 시) | "완료" 회신 | 05020201 |
| Docker Desktop | 미설치·Engine 29 아님·Windows Container Mode일 때 설치·전환 | "완료" 회신 | 05010101 |
| Test Host SSH | `Tools/setup-ssh/.env` 작성 → `make-ssh.ps1 -DryRun` → 실행, Host Key Fingerprint 대조, `src/env.test` `DEPLOY_HOST` 기입 | "완료" 회신 (주소·계정 전달 금지) | 05030201, WA-72 |
| Mac 준비 | macOS ≥ 15.6, Xcode 26.x, Flutter 3.32.0, CocoaPods 1.16.2, V-DEV-50·51 결과 | 버전 줄·종료 코드 회신 | 05040101, WA-65, Q-100 |
| Apple Developer Program | 가입, App Store Connect App 등록(Bundle ID — Domain 확정 후 WA-56), Sign in with Apple Capability, Services ID(Web 계정 삭제·Apple 로그인), Sign in with Apple Key(.p8) | 공개 값 → env.test, .p8 경로 → env.test.local | 05050101, SI-06 |
| Google Play Console | 개발자 계정(2단계 인증), App 생성, 내부 테스트 트랙·테스터 목록, Play App Signing | "완료" 회신 | 05050101, client-distribution.md 2절 |
| Android Upload Key | `keytool`로 생성, 저장소 밖 보관 + Offline Backup, `key.properties` 작성 | "완료" 회신 | SEC-SECRET-010 |
| Google Cloud OAuth | Android Client(Debug·Upload·Play App Signing SHA-1), iOS Client, Web Client(Server `aud`·Web 계정 삭제) | Client ID(공개) → env.test | 05050101, WA-02 |
| Kakao Developers | Test App, Native App Key(공개), Android 키 해시(Debug·Upload·Play), iOS Bundle ID, Admin Key(Secret) | 공개 → env.test, Admin Key → env.test.local | 05050101, SI-05 |
| AI Provider | Test 전용 API Key, 사용량 상한, 학습 미사용 조건 확인(WA-54) | `AI_API_KEY` → env.test.local | SI-03, WA-59 |
| SMTP 발송 서비스 | Test 발송 계정, 발신 주소 | 설정값 → env.test, `SMTP_PASSWORD` → env.test.local | WA-60, Q-55 |
| Backup age Key | `age-keygen`(Offline 매체), 공개 Key → `src/config/backup-recipient.test.pub` | 공개 Key 파일 Commit | backup-restore.md 3.2 |
| 실제 기기 | Android 폰 USB 디버깅, iPhone iOS 15.8.6 | 기기 모델·OS 버전 회신 | WA-78, Q-91 |
