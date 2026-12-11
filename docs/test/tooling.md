# 테스트 도구 (Tooling)

- 작성 : TASK-00000013 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/TEST.md` 4.1절, 8절, 9절
- 입력 : [technology-stack.md](../architecture/technology-stack.md), [repository-architecture.md](../architecture/repository-architecture.md) 4·6절, ADR-018, WA-73
- 원칙 : Technology Stack에 이미 있는 도구를 우선 쓴다. 새 도구는 꼭 필요한 것만 추가하고 **버전은 개발 환경 설계(TASK-00000014)가 Registry에서 확인해 Lock 파일로 고정**한다 (이 문서의 "TBD(01)" 표시).
- 설치는 개발 환경 TASK(Major 01)에서 한다. 테스트 기반 구축 TASK(Major 82)는 설치된 도구로 설정·Runner·Reporter만 만든다.

## 1. 도구 목록

### 1.1 backend (Python)

| 용도 | 도구 | 버전 | 출처 | 비고 |
|---|---|---|---|---|
| Runtime / 의존성 | Python, uv | 3.14.11, 0.13.14 | technology-stack.md | 테스트도 `uv run`으로 실행 (Lock 고정, 개발 PC에 설치된 다른 Python 버전과 무관) |
| Test Framework | pytest | 9.2.0 | ADR-018 | Marker로 Suite Tag 구현 |
| 비동기 테스트 | pytest-asyncio | 1.5.0 | ADR-018 | `asyncio_mode = "strict"`, Event Loop Scope는 함수 단위 |
| Coverage | pytest-cov (coverage.py) | 7.1.0 | ADR-018 | `--cov-report=json` 출력을 Reporter가 읽는다 |
| 실제 Postgres | testcontainers (Postgres Module) | 4.15.0 | ADR-018 | Image `postgres:18.7-trixie` (운영과 같은 Image·Digest) |
| HTTP 계약·Fake 외부 서버 | httpx `MockTransport` / `ASGITransport` | 0.29.0 (Stack) | technology-stack.md | 새 Library 없이 외부 HTTP 응답 대체·요청 Body 검사, FastAPI App 직접 호출 |
| 이미지 Fixture 생성 | Pillow | 13.0.0 (Stack) | technology-stack.md | GPS EXIF 사진, 손상 JPEG, Pixel Bomb 등을 테스트 실행 시 생성 (Binary Fixture 최소화) |
| 테스트용 Key 생성 | cryptography | 51.0.1 (Stack) | technology-stack.md | Fake JWKS(RS256) Key 쌍을 실행 시 생성. 저장소에 개인 Key를 두지 않는다 |
| 시간 제한 | pytest-timeout | 2.4.0 (TASK-00000014) | 추가 | 매달림 방지 (기본 60초, E2E 300초). `sleep` 대기 금지 규칙과 함께 사용 |
| Lint (테스트 포함) | Ruff | 0.17.7 | ADR-018 | 테스트 코드에도 같은 규칙. `S` 규칙(Bandit)은 테스트 폴더에서 `S101`(assert)만 허용 |
| 타입 검사 | mypy | 2.4.1 | ADR-018 | Fake가 Port 서명을 지키는지 검사 (Fake는 Port Protocol 구현) |
| 계층 의존 검사 | import-linter | 2.17 | ADR-018 | `regression` 앞단 `static` 단계에서 실행 |

### 1.2 mobile (Flutter)

| 용도 | 도구 | 버전 | 출처 | 비고 |
|---|---|---|---|---|
| Framework | Flutter / Dart | 3.32.0 / 3.8.0 | technology-stack.md | |
| Unit·Widget 테스트 | flutter_test (SDK) | SDK 동봉 | ADR-018 | `dart_test.yaml`의 `tags`로 Suite Tag |
| Mock | mocktail | 1.0.5 | ADR-018 | 호출 확인이 꼭 필요할 때만. Port Fake 우선 |
| 기기·Emulator 통합 테스트 | integration_test (SDK) | SDK 동봉 | ADR-018 | Android Emulator(개발 PC) / iOS Simulator·실제 기기(사용자 Mac) |
| 결과 수집 | `flutter test --machine` (JSON Event) | SDK | - | Reporter 변환기 입력 |
| Coverage | `flutter test --coverage` (lcov) | SDK | - | `coverage/lcov.info`를 Reporter가 읽는다 |
| Lint | flutter_lints | 6.0.0 | ADR-018 | `avoid_print` 필수 (CTRL-CLIENT-009) |

### 1.3 정적 검사·빌드 검사·보안 도구

| 용도 | 도구 | 버전 | 사용 위치 | 근거 |
|---|---|---|---|---|
| Shell Script 검사 | ShellCheck | 0.12.0 (TASK-00000014) | `static` 단계, 운영·배포 Script | WA-73, CTRL-APP-004 |
| PowerShell Script 검사 | PSScriptAnalyzer | 1.25.0 (TASK-00000014) | `static` 단계, `build-package.ps1`·`run.ps1` | CTRL-APP-004 |
| Image 취약점 검사 | Trivy | 0.77.0 (TASK-00000014) | 빌드 검사 (`build-package.ps1`) | WA-73, CTRL-SUPPLY-001 |
| 의존성 취약점 검사 | pip-audit, osv-scanner | 2.10.1, 2.7.1 (TASK-00000014) | 빌드 검사 | CTRL-SUPPLY-001 |
| Secret 검사 | gitleaks (TASK-00000014 확정) | 8.30.1 (TASK-00000014) | `static`(저장소), 빌드 검사(Package·Image·AAB·IPA) | CTRL-SECRET-003, 004, TEST-SEC-030, 031 |
| Compose 검사 | 자체 검사 Script(Python, `src/tests/static/`) + `docker compose config` | Stack | `static` 단계 | CTRL-NET-001, 002, 011, CTRL-SUPPLY-002 |
| Mobile 결과물 검사 | 자체 검사 Script(병합 Manifest·Info.plist·Network Security Config 파싱) + Android SDK `aapt2`/`apkanalyzer` | Android SDK 동봉 | 빌드 검사 (`build-android.ps1`, `build-ios.sh`) | CTRL-CLIENT-004, 005, TEST-SEC-036, 065 |

### 1.4 E2E·배포 후 확인·부하

| 용도 | 도구 | 근거 |
|---|---|---|
| API E2E | pytest + httpx (외부 HTTP Client로 `edge` 경유 호출) | 새 도구 없음 |
| 메일 수신 (sandbox) | Mailpit v1.35.0 (`axllent/mailpit:v1.35.0`) HTTP API | ADR-012 |
| 배포 후 대표 기능 확인 | `src/tests/smoke/deploy-smoke.sh` (Bash, `curl`, `jq` 대신 Python 1줄 JSON 판독 — 도구 추가 최소화) | verification.md 3절, OQ-DEPLOY-010 |
| 외부 Port 점검 (Test Host) | Python 표준 `socket` 연결 점검 Script | TEST-SEC-035 (nmap 미도입) |
| 부하·성능 측정 | 자체 Python 부하 Script (`asyncio` + httpx, `src/tests/perf/`) | WA-33, WA-34, stability-test.md (Locust·k6 미도입 — 도구 수 최소화) |

## 2. Stack 관례 위치 (TEST.md 4.1절 적용)

| 구분 | backend | mobile | 공통 (`src/tests/`) |
|---|---|---|---|
| EBR Unit | `src/backend/tests/ebr/{domain}/test_*.py` | `src/mobile/test/ebr/{domain}/*_test.dart` | - |
| ABR Unit | `src/backend/tests/abr/{domain}/test_*.py` | `src/mobile/test/abr/{domain}/*_test.dart` | - |
| IA Unit (Controller·Mapper·Presenter) | `src/backend/tests/ia/{domain}/test_*.py` | `src/mobile/test/ia/{domain}/*_test.dart` | - |
| Widget 테스트 (FD `ui/`) | - | `src/mobile/test/fd/ui/{domain}/*_test.dart` (tag `fd`) | - |
| Port 계약 (Fake·실제 Gateway 공통) | - | - | `src/tests/contract/ia/{domain}/test_*.py` |
| API 계약 (openapi.json ↔ mobile DTO) | - | - | `src/tests/contract/api/` (Python 검사 + Dart DTO 직렬화 Golden JSON) |
| FD Integration | - | `src/mobile/integration_test/` (기기 필요, 실행 구성은 `src/tests/integration/fd/device/`) | `src/tests/integration/fd/{persistence,external,storage,migration,web}/` |
| E2E | - | `src/mobile/integration_test/e2e/` (App 흐름) | `src/tests/e2e/{auth,user,meal,intake,system,security}/` (API·Web 흐름) |
| 버그 재현 | - | - | `src/tests/regression/bugs/` (`test_bug_{ID}_*.py` / `bug_{ID}_*_test.dart`는 mobile 쪽 `test/regression/bugs/`) |
| Fake | - | `src/tests/fakes/mobile/` | `src/tests/fakes/backend/`, `src/tests/fakes/servers/`(Container로 띄우는 Fake 외부 서버) |
| Fixture | - | - | `src/tests/fixtures/{ai,sns,images,mail,seed}/` |
| Helper (Builder·Assertion) | - | `src/tests/helpers/mobile/` | `src/tests/helpers/backend/` |
| 정적 검사 Script | - | - | `src/tests/static/` |
| 빌드 검사 Script | - | - | `src/tests/build/` |
| 배포·운영 Script 테스트 | - | - | `src/tests/scripts/{deploy,operation}/` |
| 배포 후 확인·점검 | - | - | `src/tests/smoke/deploy-smoke.sh`, `src/tests/postdeploy/` |
| 성능·부하 | - | - | `src/tests/perf/` |
| Suite·Runner | - | - | `src/tests/suites/` (`run.ps1`, `run.sh`, `suites.toml`) |
| Reporter | - | - | `src/tests/reporter/` |
| 결과 | - | - | `src/tests/reports/` (git 제외) |

### 2.1 Import 경로 규칙

| Stack | 규칙 |
|---|---|
| Python | `src/backend/pyproject.toml`의 `[tool.pytest.ini_options]`에 `testpaths = ["tests", "../tests"]`, `pythonpath = ["../tests"]`. 공통 Fake는 `from fakes.backend.clock import FixedClock`처럼 가져온다. `src/tests/conftest.py`가 공통 Fixture·Marker 등록·Reporter Plugin을 둔다 |
| Dart | `src/mobile/test/`의 테스트는 `src/tests/fakes/mobile/fakes.dart`(Barrel)를 상대 경로로 가져온다. 그 파일은 `package:bapsimlog/...`로 Port를 가져온다. 분석 도구가 문제를 보이면 Path Package(`bapsimlog_test_fakes`)로 바꾼다 (OQ-TEST-003) |

## 3. 명명·추적 규칙 (TEST.md 7절 적용)

| 대상 | 규칙 | 예 |
|---|---|---|
| Python 테스트 함수 | `test_{feature_id 소문자}_{ac 번호}_{조건}_{기대 결과}` + Marker `@pytest.mark.feature("ABR-MEAL-003", ac=2)` + 한국어 Docstring 1줄(Reporter 표시 이름) | `test_abr_meal_003_ac2_ai_timeout_returns_unavailable_without_quota_use` / Docstring `[ABR-MEAL-003] AI 시간 초과면 FOOD_RECOGNITION_UNAVAILABLE이고 횟수를 차감하지 않는다` |
| Dart 테스트 설명 | `'[{Feature ID}] {조건}이면 {기대 결과}'` + `tags: ['abr', 'meal']` | `'[EBR-MEAL-101] 양이 5,001g이면 입력 오류를 표시한다'` |
| 보안 테스트 | Feature ID + `security` Marker/Tag + `sec("TEST-SEC-025", "CTRL-AUTHZ-002")` Marker | `@pytest.mark.sec("TEST-SEC-025", ctrl="CTRL-AUTHZ-002")` |
| E2E | `[E2E-{영역}-{NN}]` + 관련 Scenario Marker `scenario("SCN-COM-MEAL-001")` | `[E2E-MEAL-01] Meal Photo 인식 후 수정·저장하면 홈 Daily Intake에 반영된다` |
| 버그 재현 | `[BUG-{번호}]` 또는 `[TASK-{ID}]` | `test_bug_0003_empty_food_name_sort` |
| 계약 테스트 | 같은 테스트를 Fake·실제 Gateway에 Parametrize (`impl` = `fake` / `real-recorded` / `real-live`) | `test_ia_meal_010_contract_schema_violation_is_rejected[fake]` |

- 하나의 테스트는 하나의 행위만, Given/When/Then 주석 3단 구조 (TEST.md 7.2).
- Acceptance Criteria 번호(①②…)는 `ac=` 숫자로 쓴다. Reporter가 [test-strategy.md](test-strategy.md) 3절 AC 연결률을 계산한다.

## 4. 설정 파일 (테스트 기반 구축 TASK가 작성)

| 파일 | 내용 |
|---|---|
| `src/backend/pyproject.toml` `[tool.pytest.ini_options]` | `markers` 목록([suites.md](suites.md) 2절), `testpaths`, `pythonpath`, `asyncio_mode`, `timeout`, `addopts = -p reporter.pytest_plugin --strict-markers` |
| `src/backend/pyproject.toml` `[tool.coverage]` | `source = ["bapsimlog"]`, Branch Coverage, 제외 : `bapsimlog/main/*`(Composition Root), Migration |
| `src/mobile/dart_test.yaml` | `tags:` 목록 ([suites.md](suites.md) 2절), `hardware`·`device` Tag 기본 제외(`skip`) |
| `src/tests/suites/suites.toml` | Suite → (backend Marker 식, mobile Tag 식, 추가 단계, 허용 env) 정의. `run.ps1`·`run.sh`가 공통으로 읽는다 |
| `.gitignore` | `src/tests/reports/`, `src/backend/.coverage*`, `src/mobile/coverage/` |

## 5. 개발 환경 TASK(TASK-00000014)로 넘기는 설치 목록

| 도구 | 개발 PC (Windows) | 사용자 Mac (iOS, WA-65) |
|---|---|---|
| uv, Python 3.14.11 (uv 관리) | 필수 | 선택 (backend 테스트는 Windows에서) |
| Docker Engine + Compose v2 | 필수 (testcontainers, sandbox Compose) | 불필요 |
| Flutter 3.32.0 + Android SDK(API 36) + Emulator System Image(API 36, x86_64) | 필수 | Flutter 3.32.0 + Xcode + iOS Simulator |
| Git Bash (run.sh·Script 테스트), PowerShell 7 | 필수 | bash (기본) |
| ShellCheck, PSScriptAnalyzer, Trivy, pip-audit, osv-scanner, Secret Scanner, pytest-timeout | 필수 (WA-73) | 불필요 |
