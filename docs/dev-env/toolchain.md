# Toolchain (Runtime · Package 관리 · Build · Lint · 테스트 도구)

- 작성 : TASK-00000014 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/dev-setup.md` 7.2절, 8절
- 입력 : [technology-stack.md](../architecture/technology-stack.md), ADR-002·004·018, [repository-architecture.md](../architecture/repository-architecture.md) 6절, [tooling.md](../test/tooling.md) 1·5절, [suites.md](../test/suites.md), [supply-chain-controls.md](../architecture/security/supply-chain-controls.md), WA-73
- 버전 확인 : 2026-12-12. Technology Stack에 있는 도구는 그 버전을 그대로 쓴다 (재확인하지 않음). tooling.md의 "TBD(01)" 도구와 개발 PC 도구는 공식 Release 페이지·Registry(GitHub Release, PyPI, PowerShell Gallery)에서 확인한 버전이다 ([open-questions.md](open-questions.md) 4절 출처).
- 버전 규칙 : 동작에 영향을 주는 도구(Runtime, Database, Container)는 배포 대상과 같은 Major. 개발 PC 단독 도구는 **정확한 버전**으로 설치하고, 점검 결과가 다르면 `버전 불일치`로 기록해 설치 TASK에서 맞춘다. "허용 범위"가 있는 도구는 표에 최소·최대를 적었다.

## 1. 공통 개발 PC 도구

| 도구 | 용도 | 버전 | 필수 | 대상 OS | 근거 | 설치 방식 | 확인 명령 |
|---|---|---|---|---|---|---|---|
| Git for Windows (Git + Git Bash) | 형상 관리, 배포·운영 Script 실행 Shell (`sha256sum`, `tar`, `awk`, `base64`, `cygpath`) | 2.56.1.windows.2 (허용 2.50 이상) | Y | Windows | docs/deploy/environment.md 1절, tooling.md 5절 | `winget install --id Git.Git --version 2.56.1.2 -e` 또는 공식 Installer | `git --version`, `& "$env:ProgramFiles\Git\bin\bash.exe" --version` |
| PowerShell 7 | `build-package.ps1`, `build-android.ps1`, `run.ps1`, 점검 Script | 7.6.11 (LTS, 허용 7.6.x) | Y | Windows (Mac은 불필요) | `#Requires -Version 7.0`, AGENTS.md | `winget install --id Microsoft.PowerShell --version 7.6.11.0 -e` 또는 공식 MSI | `pwsh -NoProfile -Command '$PSVersionTable.PSVersion.ToString()'` |
| Windows OpenSSH Client | 배포·운영 Script의 ssh·scp, `Tools/setup-ssh` | Windows 11 기본 동봉 (9.x) | Y | Windows | docs/deploy/environment.md 1절 | Windows 선택적 기능 (기본 설치) | `& "$env:WINDIR\System32\OpenSSH\ssh.exe" -V` |
| winget | 설치 도구 | Windows 11 기본 (App Installer) | N (설치 TASK 편의) | Windows | - | 기본 | `winget --version` |

## 2. backend (Python)

| 도구 | 용도 | 버전 | 필수 | 대상 OS | 근거 | 설치 방식 | 확인 명령 |
|---|---|---|---|---|---|---|---|
| uv | Python 설치·가상 환경·의존성·Build | 0.13.14 | Y | Windows (Mac 선택) | ADR-002, technology-stack.md | 공식 설치 Script(버전 고정 URL `astral.sh/uv/0.13.14/install.ps1`) 또는 `winget install --id astral-sh.uv --version 0.13.14 -e` | `uv --version` |
| Python (CPython) | backend 실행·테스트·도구 | 3.14.11 | Y | Windows | ADR-002 | `uv python install 3.14.11` (uv 관리, 시스템 Python과 무관). `src/backend/.python-version` = `3.14.11` | `uv python find 3.14.11`, `uv run python --version` |
| FastAPI 외 실행 의존성 | backend Runtime | technology-stack.md 1절 버전 | Y | - | technology-stack.md | `src/backend/pyproject.toml` + `uv.lock`, `uv sync --locked` | `uv tree --locked --depth 1` |
| pytest / pytest-asyncio / pytest-cov | Test Framework | 9.2.0 / 1.5.0 / 7.1.0 | Y | Windows | ADR-018 | `pyproject.toml` `[dependency-groups] dev` (Lock 고정) | `uv run --locked pytest --version` |
| pytest-timeout | 테스트 매달림 방지 | **2.4.0** (2.5.0은 PyPI에서 철회(yanked)되어 제외) | Y | Windows | tooling.md 1.1 (TBD(01) 확정) | dev group | `uv run --locked python -c "import importlib.metadata as m; print(m.version('pytest-timeout'))"` |
| testcontainers[postgres] | FD Integration 실제 Postgres | 4.15.0 | Y | Windows | ADR-018 | dev group | 같은 방식 (`testcontainers`) |
| Ruff | Lint·Format | 0.17.7 | Y | Windows | ADR-018 | dev group | `uv run --locked ruff --version` |
| mypy | Type 검사 | 2.4.1 | Y | Windows | ADR-018 | dev group | `uv run --locked mypy --version` |
| import-linter | 계층 의존성 검사 (dev.md 4.3절) | 2.17 | Y | Windows | ADR-018 | dev group | `uv run --locked lint-imports --help` (종료 코드 0) |
| pip-audit | Python 의존성 취약점 검사 | **2.10.1** (Python ≥ 3.10) | Y | Windows | tooling.md 1.3 (TBD(01) 확정), CTRL-SUPPLY-001 | dev group | `uv run --locked pip-audit --version` |

- Python 의존성은 모두 `src/backend/pyproject.toml` + `uv.lock`(Hash 포함)으로 고정하고 `uv sync --locked`로만 설치한다 (supply-chain-controls.md 1절). 개발 PC 전역 `pip install`은 쓰지 않는다.
- `requires-python = "==3.14.*"` 로 두고, 실행 Image(`python:3.14.11-slim-trixie`)와 Patch까지 맞춘다.
- 개발 PC Python Patch가 Image와 다르면(예 : 3.14.12 출시 후) Image 갱신과 함께 `.python-version`을 바꾼다 (technology-stack.md 5절).

## 3. mobile (Flutter)

| 도구 | 용도 | 버전 | 필수 | 대상 OS | 근거 | 설치 방식 | 확인 명령 |
|---|---|---|---|---|---|---|---|
| Flutter SDK (Dart 동봉) | S1 App 개발·Build·테스트 | 3.32.0 (Dart 3.8.0), channel stable | Y | Windows, 사용자 Mac | ADR-004, TC-01 | 공식 Archive Zip `flutter_windows_3.32.0-stable.zip`을 `%LOCALAPPDATA%\flutter-sdk\3.32.0\flutter`에 풀고 사용자 PATH에 `bin` 추가 (`flutter upgrade` 금지) | `flutter --version --machine` (`frameworkVersion` = `3.32.0`, `dartSdkVersion` = `3.8.0`) |
| Flutter Package | App 의존성 | technology-stack.md 2절 버전 | Y | - | ADR-004 | `src/mobile/pubspec.yaml`(정확한 버전, `^` 미사용) + `pubspec.lock`, `flutter pub get --enforce-lockfile` | `flutter pub deps --style=compact` |
| flutter_lints | Lint | 6.0.0 | Y | - | ADR-018 | dev_dependencies | `flutter analyze` |
| mocktail | Mock | 1.0.5 | Y | - | ADR-018 | dev_dependencies | `flutter pub deps` |
| build_runner / freezed / json_serializable | 코드 생성 | 2.17.1 / 3.2.5 / 6.15.2 | Y | - | ADR-004 | dev_dependencies | `dart run build_runner --version` |
| JDK, Android SDK, Emulator | Android Build·실행 | [platform-sdks.md](platform-sdks.md) | Y | Windows | - | - | - |

- `pubspec.lock` 해석 가능 여부(ADR-004 후속 : Analyzer 충돌 시 freezed·json_serializable 조정)는 setup-tasks.md의 `01030301`에서 확인한다. 조정이 필요하면 Patch·Minor만 바꾸고 technology-stack.md를 갱신한다 (Major는 새 ADR).

## 4. 정적 검사 · 보안 검사 도구 (개발 PC, WA-73)

| 도구 | 용도 | 버전 | 필수 | 대상 OS | 근거 | 설치 방식 | 확인 명령 |
|---|---|---|---|---|---|---|---|
| ShellCheck | Bash Script 정적 검사 (`static` 단계, 배포·운영 Script) | **0.12.0** | Y | Windows | WA-73, CTRL-APP-004, tooling.md 1.3 | 공식 GitHub Release `shellcheck-v0.12.0.zip`(Windows x86_64) → `%LOCALAPPDATA%\bapsimlog-tools\bin`, SHA-256 확인 | `shellcheck --version` |
| PSScriptAnalyzer | PowerShell Script 정적 검사 | **1.25.0** | Y | Windows | CTRL-APP-004, tooling.md 1.3 | `Install-PSResource PSScriptAnalyzer -Version 1.25.0 -Scope CurrentUser` (또는 `Install-Module ... -RequiredVersion 1.25.0 -Scope CurrentUser`) | `pwsh -NoProfile -Command "(Get-Module -ListAvailable PSScriptAnalyzer).Version"` |
| Trivy | Container Image 취약점 검사 (`build-package.ps1` 4-4, `deploy.conf IMAGE_SCAN_TOOL=trivy`) | **0.77.0** | Y | Windows | WA-73, CTRL-SUPPLY-001, OQ-DEPLOY-003 | 공식 Release `trivy_0.77.0_windows-64bit.zip` → 같은 bin 폴더, Checksum 확인 | `trivy --version` |
| osv-scanner | `pubspec.lock`(·`uv.lock`) 취약점 검사 | **2.7.1** | Y | Windows | CTRL-SUPPLY-001, tooling.md 1.3 | 공식 Release `osv-scanner_windows_amd64.exe` → 같은 bin 폴더(`osv-scanner.exe`), Checksum 확인 | `osv-scanner --version` |
| gitleaks (Secret Scanner 확정) | 저장소·Package·Image·AAB Secret 검사 (`static`, 빌드 검사, Commit 전 Hook) | **8.30.1** | Y | Windows | CTRL-SECRET-003, 004, TEST-SEC-030, 031, OQ-SECARCH-004 (후보 gitleaks 채택) | 공식 Release `gitleaks_8.30.1_windows_x64.zip` → 같은 bin 폴더, Checksum 확인 | `gitleaks version` |
| `Tools/check-secrets.ps1` | Commit 전 Secret·백업·생성물 파일 이름 검사 (기존 도구) | 저장소 버전 | Y | Windows | Tools/, artifacts.md 2절 | 저장소 포함 | `pwsh -File Tools/check-secrets.ps1` (종료 코드 0/1) |

- Secret Scanner로 gitleaks를 확정한 이유 : 단일 실행 파일(Windows 지원), 디렉터리·Git 이력·표준 입력 Scan 모두 지원(Package·`docker save` tar 압축 해제본 검사 가능), 규칙 파일(`.gitleaks.toml`)로 Fake Secret 예외 관리. 대안 trufflehog는 검증 호출(외부 API)을 기본 수행해 sandbox 원칙과 맞지 않는다.
- Trivy 취약점 DB는 첫 실행 때 내려받는다 (약 1 GB 이하, `%LOCALAPPDATA%\trivy` Cache). Build 때 매번 갱신하며, 오프라인이면 Build 사전 확인에서 실패로 보고한다.
- `bapsimlog-tools\bin` 폴더 하나를 사용자 PATH에 추가한다 (사용자 단위 환경 변수, 설치 TASK에서 사용자 승인 — Q-101). 관리자 권한이 필요 없는 방식을 우선한다.

## 5. 배포·운영 도구

[deploy-tools.md](deploy-tools.md) 참조 (Docker Desktop, buildx, OpenSSH, age).

## 6. 표준 실행 명령

Application(backend, mobile)에 관계없이 같은 명령 이름을 쓴다. 진입점은 `pwsh src/script/dev/dev.ps1 <명령> [-App backend|mobile|all]` (Mac·Linux는 `bash src/script/dev/dev.sh`)로 만들고, 테스트 Suite는 테스트 설계의 Runner(`src/tests/suites/run.ps1`)에 위임한다 — 작성은 setup-tasks.md `01030101`.

| 명령 | backend (`src/backend/`) | mobile (`src/mobile/`) | 전체 / 비고 |
|---|---|---|---|
| `setup` | `uv sync --locked` | `flutter pub get --enforce-lockfile` | 둘 다 |
| `build` | `uv build --out-dir ../.build/linux-amd64/backend` | `flutter build apk --debug` (개발 확인용) / 배포 Build는 `src/deploy/mobile/build-android.ps1` | Release Package는 `src/deploy/build-package.ps1` |
| `lint` | `uv run ruff check`, `uv run ruff format --check`, `uv run mypy bapsimlog`, `uv run lint-imports` | `flutter analyze` | + `shellcheck`, `Invoke-ScriptAnalyzer` (static 단계) |
| `format` | `uv run ruff format` | `dart format lib test integration_test` | - |
| `test:<suite>` | `pwsh src/tests/suites/run.ps1 <suite>` (ebr·abr·ia·fd·smoke·regression·integration·e2e·full·security·perf·device) | 같음 | [suites.md](../test/suites.md). 테스트 기반 구축 전에는 `uv run pytest`, `flutter test`로 샘플 1개 실행 |
| `audit` | `uv run pip-audit` | `osv-scanner scan source --lockfile src/mobile/pubspec.lock` | + `gitleaks dir . --no-banner` / `gitleaks git` |
| `start` | `uv run uvicorn bapsimlog.main.api:app --host 127.0.0.1 --port 8000` (env.sandbox + dev Local Server) | `flutter run --dart-define-from-file=<sandbox define 파일>` (Emulator, `adb reverse tcp:8080 tcp:8080`) | sandbox 전체 Compose : `docker compose -p bapsimlog-sbx -f src/deploy/compose.yaml -f src/deploy/compose.sandbox.yaml --env-file src/env.sandbox up -d` (82-01-04가 작성) |
| `services:up/down/reset/status` | - | - | dev Local Server ([local-services.md](local-services.md) 3절) |

## 7. 의존성 방향 검사 (dev.md 4.3절)

| Application | 도구 | 설정 | 실행 |
|---|---|---|---|
| backend | import-linter 2.17 | `src/backend/pyproject.toml` `[tool.importlinter]` : `domain` → 외부 금지, `application` → `adapters`·`infrastructure` 금지, `adapters` → `infrastructure`·`main` 금지 (Contract는 공통 기능 TASK가 작성) | `uv run lint-imports` |
| mobile | `flutter analyze` + 자체 검사 Script (`src/tests/static/check_dart_layers.py` — `lib/domain/` 등에서 금지 import 검색) | 82-01-03이 작성 | `static` 단계 |

개발 환경 TASK에서는 도구가 **실행 가능한지**만 확인한다 (골격 Package에 `domain`이 `infrastructure`를 import하지 못하게 하는 샘플 Contract 1개로 `lint-imports` 종료 코드 0). Contract 내용은 공통 기능 TASK(Major 10)에서 작성한다.
