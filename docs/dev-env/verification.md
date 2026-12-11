# 환경 준비 완료 검증 기준 (Verification)

- 작성 : TASK-00000014 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/dev-setup.md` 12절
- 사용 : TASK-00000015는 각 개발 환경 TASK의 완료 조건에 아래 V-DEV ID를 넣는다 ([setup-tasks.md](setup-tasks.md) "검증" 열). 마지막 TASK `01090101`은 전체를 한 번에 확인한다.
- 실행 위치 : 개발 PC, 저장소 루트, PowerShell 7 (Bash 항목은 Git Bash). 사용자 Mac 항목(V-DEV-50 ~ 52)은 사용자가 실행한다.

## 1. 통합 점검 Script

| 항목 | 정의 |
|---|---|
| 파일 | `Tools/dev-env/check-dev-env.ps1` (작성 : `01090101`, 앞 TASK들이 항목을 추가하며 키워도 된다) |
| 동작 | V-DEV 항목을 순서대로 실행해 `ID \| 항목 \| 기대 \| 실제 \| PASS/FAIL/SKIP` 표 출력. 읽기·Build·테스트만 하며 설치·설정 변경은 하지 않는다 |
| 옵션 | `-Only <ID,...>`, `-Skip <ID,...>`, `-Quick`(버전 확인 V-DEV-01 ~ 19만), `-Report <경로>`(Markdown 결과 저장 — 기본 `TASKS/<TASK>/dev-env-check.md`) |
| 종료 코드 | 0 = 필수 항목 모두 PASS / 1 = FAIL 1개 이상 / 2 = 실행 준비 실패(Docker 꺼짐 등) |
| 출력 금지 | Secret 값, 사용자 이름이 들어간 경로(`%USERPROFILE%`로 치환), Host 주소 |

## 2. 검증 항목

### 2.1 도구 버전 (toolchain.md·platform-sdks.md·deploy-tools.md 확인 명령)

| ID | 검증 항목 | 기준 | 확인 방법 |
|---|---|---|---|
| V-DEV-01 | PowerShell 7 | 7.6.x (기준 7.6.11) | `pwsh -NoProfile -Command '$PSVersionTable.PSVersion.ToString()'` |
| V-DEV-02 | Git / Git Bash 도구 | Git ≥ 2.50 (기준 2.56.1), `sha256sum tar awk base64 cygpath` 존재 | `git --version`, check-plan C-06 명령 |
| V-DEV-03 | uv / Python | uv 0.13.14, `uv run python --version` = 3.14.11 (`src/backend`에서) | `uv --version`; `Push-Location src/backend; uv run --locked python --version` |
| V-DEV-04 | Docker | Engine 29.x, OSType linux, Compose 5.x ≥ 5.5.1, buildx `linux/amd64` | check-plan C-12 ~ C-15 명령 |
| V-DEV-05 | Flutter | 3.32.0 / Dart 3.8.0 | `flutter --version --machine` |
| V-DEV-06 | JDK | 17.0.x | `java -version` |
| V-DEV-07 | Android SDK | check-plan C-22 6개 구성요소, `flutter doctor` Android toolchain `[✓]`, License 동의 완료 | `sdkmanager --list_installed`, `flutter doctor` |
| V-DEV-08 | Emulator | 가속 사용 가능, AVD 2개 | `emulator -accel-check`, `emulator -list-avds` |
| V-DEV-09 | 정적·보안 도구 | ShellCheck 0.12.0, PSScriptAnalyzer 1.25.0, Trivy 0.77.0, osv-scanner 2.7.1, gitleaks 8.30.1 | 각 `--version` (toolchain.md 4절) |
| V-DEV-10 | Python dev 도구 | `uv run --locked`로 pytest 9.2.0, pytest-asyncio 1.5.0, pytest-cov 7.1.0, pytest-timeout 2.4.0, ruff 0.17.7, mypy 2.4.1, import-linter 2.17, pip-audit 2.10.1, testcontainers 4.15.0 | `uv run --locked python -c "import importlib.metadata as m; [print(p, m.version(p)) for p in ['pytest','pytest-asyncio','pytest-cov','pytest-timeout','ruff','mypy','import-linter','pip-audit','testcontainers']]"` |
| V-DEV-11 | 배포 도구 | OpenSSH ssh·scp, age 1.4.0 | `ssh -V`, `age --version` |

### 2.2 Build · Lint · 의존성 검사

| ID | 검증 항목 | 기준 | 확인 방법 |
|---|---|---|---|
| V-DEV-20 | backend 의존성 설치 | Lock 그대로 설치, 변경 없음 | `uv sync --locked` (src/backend) 종료 코드 0, `git status --porcelain src/backend/uv.lock` 빈 출력 |
| V-DEV-21 | backend Build | Wheel 생성 | `uv build --out-dir ../.build/linux-amd64/backend` 종료 코드 0, `*.whl` 존재 |
| V-DEV-22 | backend Lint·Format·Type | 오류 0 | `uv run ruff check`, `uv run ruff format --check`, `uv run mypy bapsimlog` |
| V-DEV-23 | 계층 의존성 검사 | 샘플 Contract 통과 | `uv run lint-imports` 종료 코드 0 (dev.md 4.3절) |
| V-DEV-24 | mobile 의존성 | Lock 그대로 해석 | `flutter pub get --enforce-lockfile` (src/mobile) 종료 코드 0 |
| V-DEV-25 | mobile Lint | 오류 0 | `flutter analyze` 종료 코드 0 |
| V-DEV-26 | mobile Android Build | 골격 App Debug APK Build, compileSdk·targetSdk 36 | `flutter build apk --debug` 종료 코드 0, `aapt2 dump badging <apk>`에 `targetSdkVersion:'36'` |
| V-DEV-27 | Emulator 실행 | 골격 App 설치·실행 | Emulator `bapsimlog-api36` 기동 → `flutter test integration_test/smoke_test.dart -d emulator-5554` 1개 통과 (골격 TASK가 만든 1개 테스트) |
| V-DEV-28 | Script 정적 검사 | 기존 배포·운영 Script에 Error 0 | `shellcheck -S error src/deploy/*.sh src/deploy/lib/*.sh src/deploy/remote/*.sh src/script/operation/*.sh` 종료 코드 0, `Invoke-ScriptAnalyzer -Path src/deploy -Recurse -Severity Error` 결과 0건 (Warning은 결과 기록, 수정은 82-01-03) |

### 2.3 Local Server · 테스트 도구

| ID | 검증 항목 | 기준 | 확인 방법 |
|---|---|---|---|
| V-DEV-30 | dev Local Server 기동 | 명령 하나로 db·mailpit healthy | `pwsh src/script/dev/services.ps1 up` 종료 코드 0 → `services.ps1 status`에 2개 healthy |
| V-DEV-31 | Application 접속 | backend(골격)가 dev DB에 접속 | `uv run python -c "<psycopg 연결 후 SELECT 1>"`(골격 TASK의 `bapsimlog.main.health --db` 또는 동등 명령) 결과 1 — 비밀번호는 Script가 파일에서 읽음 |
| V-DEV-32 | dev 초기화 | `reset -Yes` 후 빈 DB로 재생성 | `services.ps1 reset -Yes` 종료 코드 0, 이전 확인용 Table/Row 없음 |
| V-DEV-33 | dev·sandbox 분리 | 다른 Project·Volume·Port | `docker volume ls --filter name=bapsimlog-dev` 1개, testcontainers 실행 중에도 dev 데이터 유지 |
| V-DEV-34 | backend 샘플 테스트 | pytest 1개 통과 (`timeout` 적용) | `uv run pytest tests/test_devenv_sample.py --timeout=60` 종료 코드 0 (`test:smoke`·Reporter는 82-01-01에서 확인) |
| V-DEV-35 | testcontainers | `postgres:18.7-trixie`로 Container 기동·`SELECT 1` | 샘플 테스트 1개 (`-m fd` 표시 없이 별도 파일) 종료 코드 0 |
| V-DEV-36 | mobile 샘플 테스트 | flutter_test 1개 통과 | `flutter test test/devenv_sample_test.dart` 종료 코드 0 |
| V-DEV-37 | 취약점·Secret 검사 실행 | 도구가 Lock·저장소를 읽고 결과 출력 | `uv run pip-audit` / `osv-scanner scan source --lockfile src/mobile/pubspec.lock` / `gitleaks dir . --no-banner --redact` / `gitleaks git --no-banner --redact` — 실행 성공(종료 코드 0 또는 "발견" 1). 발견 항목은 목록화해 해당 TASK로 넘김. **gitleaks 저장소 검사는 0건이어야 한다** |
| V-DEV-38 | Commit 전 Hook | Staged 가짜 Secret 차단 | `core.hooksPath=.githooks`, 가짜 Key 문자열 Staged → `git commit --dry-run`이 아닌 Hook 직접 실행(`bash .githooks/pre-commit`) 종료 코드 1 → Unstage·삭제 |

### 2.4 설정

| ID | 검증 항목 | 기준 | 확인 방법 |
|---|---|---|---|
| V-DEV-40 | env Key | `env.example`의 필수 Key가 Agent 범위 env 파일(`env.sandbox`, `env.test`, `env.test.local`)에 존재, 금지 Key 없음 | `pwsh Tools/dev-env/check-env-keys.ps1` 종료 코드 0 ([configuration.md](configuration.md) 5절) |
| V-DEV-41 | 사용자 범위 env | `env.stage`, `env.pub`, `env.pub.local` Key 검사 | **사용자가** `check-env-keys.ps1 -IncludeUserEnv` 실행, 결과(OK 개수만) 전달 |
| V-DEV-42 | Git 제외 | `*.local`, `src/config/*.key`, `src/.dev/`, `Tools/setup-ssh/.env`, `key.properties` 제외 | `git check-ignore -q <경로>` 모두 0 |
| V-DEV-43 | Repository 규칙 | `.editorconfig`, `.gitattributes`, `core.autocrlf=false`, `*.sh` LF·실행 비트 | `git ls-files --eol src/deploy/*.sh`에 `i/lf`, `git ls-files -s src/deploy/*.sh`에 `100755` |

### 2.5 배포 도구

| ID | 검증 항목 | 기준 | 확인 방법 |
|---|---|---|---|
| V-DEV-45 | Release Package 사전 확인 | 도구 누락 0 | `pwsh -File src/deploy/build-package.ps1 -Release 0.0.0-devenv.1 -Env env.test -DryRun`의 "1. 사전 확인"에 `도구 없음` 0건. Dockerfile 없음 경고는 backend 개발 전이면 허용. Digest 형식 경고 0건 (`05010101` 이후) |
| V-DEV-46 | 대상 Architecture Image Build | `linux/amd64` Image 생성 | 임시 Dockerfile(`FROM python:3.14.11-slim-trixie` + `RUN python -V`, Scratchpad)로 `docker build --platform linux/amd64 -t bapsimlog-devenv-check:1 <dir>` → `docker image inspect --format '{{.Os}}/{{.Architecture}}'` = `linux/amd64` → Image 삭제. 실제 패키지 Build는 첫 배포 TASK |
| V-DEV-47 | Image 취약점 검사 실행 | Trivy가 DB를 받고 Scan | `trivy image --severity HIGH,CRITICAL --ignore-unfixed postgres:<Digest>` 실행 성공 (결과는 기록만) |
| V-DEV-48 | SSH 접속 (Test Host) | Key 인증·Host Key 고정으로 접속 | 사용자 `05030201` 완료 후 `./src/deploy/preflight.sh --env env.test` 종료 코드 0 (Host 변경 없음). 사용자 작업 전이면 `SKIP (사용자 대기)` |
| V-DEV-49 | 배포·운영 Script 도움말 | 모든 Script `--help` 종료 코드 0 | Git Bash에서 `for s in src/deploy/*.sh src/script/operation/*.sh; do bash "$s" --help >/dev/null \|\| echo "FAIL $s"; done` 출력 없음 |

### 2.6 사용자 준비 (Agent 확인 불가 → 사용자 결과 전달)

| ID | 검증 항목 | 기준 | 확인 방법 (사용자) |
|---|---|---|---|
| V-DEV-50 | Mac 도구 | macOS ≥ 15.6, Xcode 26.x, Flutter 3.32.0, CocoaPods 1.16.2 | `sw_vers -productVersion; xcodebuild -version; flutter --version; pod --version` 출력의 버전 줄 |
| V-DEV-51 | iOS 골격 Build | 서명 없는 Simulator Build 성공 | `flutter build ios --simulator --debug` (src/mobile) 종료 코드 0 — 실패 시 Q-100 결정 |
| V-DEV-52 | iOS 배포 Build 가능성 | IPA Archive 성공 | `./src/deploy/mobile/build-ios.sh --env env.test --build-name 0.0.1 --build-number 1 --dry-run` 후 실제 Build는 App 등록 후 (80-05) |
| V-DEV-53 | 외부 Console 준비 | 체크리스트([setup-tasks.md](setup-tasks.md) 4절) 항목별 완료 | 사용자가 완료 여부만 회신, 공개 Key는 env.test에 기입, Secret은 env.test.local에 기입 → Agent가 V-DEV-40으로 Key 존재 확인 |

## 3. 완료 판정

| 판정 | 조건 |
|---|---|
| 개발 시작 가능 (공통 기능·테스트 기반 TASK 착수) | V-DEV-01 ~ 11, 20 ~ 25, 28, 30 ~ 38, 40, 42, 43 PASS |
| Android 개발·`device` Suite 가능 | 위 + V-DEV-26, 27 PASS |
| 배포 TASK 착수 가능 | 위 + V-DEV-45 ~ 49 PASS, V-DEV-48은 사용자 SSH 설정 후 PASS |
| iOS 작업 가능 | V-DEV-50 ~ 52 사용자 PASS 회신 |
| 사용자 범위 | V-DEV-41, 53 회신 (없으면 관련 TASK만 대기) |

- FAIL 항목이 남으면 `01090101`은 DONE으로 바꾸지 않고, 원인 TASK 번호와 함께 report.md에 남긴다.
- 사용자 대기 항목(SKIP)은 판정을 막지 않지만 의존하는 TASK(배포·iOS)의 착수를 막는다.
