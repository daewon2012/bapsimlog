# Test Suite 구성과 실행 명령

- 작성 : TASK-00000013 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/TEST.md` 8절, 9절
- 관련 : [tooling.md](tooling.md), [test-environment.md](test-environment.md), [reporter.md](reporter.md), [repository-architecture.md](../architecture/repository-architecture.md) 6절, `src/deploy/build-package.ps1` Step 3
- 실제 명령·인자는 테스트 기반 구축 TASK가 `src/tests/README.md`에 기록한다. 이 문서는 이름·구성·규칙을 고정한다.

## 1. Suite 구성 한눈에 보기

```mermaid
flowchart TB
    subgraph AUTO["자동 Suite (env.sandbox, 개발 PC)"]
        ST["static<br/>Lint·타입·계층·Script·Compose·Secret 검사"]
        L["ebr · abr · ia(+contract)"]
        OPS["ops<br/>배포·운영 Script 테스트"]
        BUG["regression/bugs"]
        FD["fd<br/>testcontainers Postgres · Widget · Migration"]
        E2E["e2e<br/>sandbox Compose (edge·api·worker·db·mailpit·fake-sns)"]
        SM["smoke (1분)"]
        REG["regression (5분, 기본)"]
        INT["integration"]
        FULL["full (Release Gate)"]
        ST --> REG
        L --> REG
        OPS --> REG
        BUG --> REG
        REG --> INT
        FD --> INT
        INT --> FULL
        E2E --> FULL
    end
    subgraph OPT["수동 실행 Suite (자동 포함 안 함)"]
        SEC["security (모든 security Tag, sandbox)"]
        DEV["device (Android Emulator / iOS Simulator)"]
        PERF["perf (sandbox 성능·규모)"]
        HW["hardware (실제 기기, 사람 확인)"]
    end
    subgraph TESTHOST["env.test (Test Host 설치본 대상)"]
        DEP["deployed<br/>deploy-smoke + postdeploy 점검 + e2e remote_ok"]
        LIVE["ai-live<br/>실제 AI Provider 소량 확인"]
    end
```

## 2. Tag (pytest Marker / Dart Tag) 규칙

backend는 pytest Marker, mobile은 `dart_test.yaml` Tag로 **같은 이름**을 쓴다 (ADR-018). 계층 Tag는 하나만 붙인다.

| Tag | 종류 | 의미 | 붙이는 위치 |
|---|---|---|---|
| `ebr` / `abr` / `ia` / `fd` / `e2e` | 계층 (필수 1개) | TEST.md 5절 계층 | 테스트 Module 단위 (`pytestmark`) / `@Tags` |
| `contract` | 보조 | Port 계약·API 계약 테스트 (계층은 `ia`) | `src/tests/contract/` |
| `smoke` | 보조 | 핵심 Use Case 대표 테스트 (Docker 없이 1분 이내) | 각 기능 TASK가 대표 1 ~ 2개 지정 |
| `security` | 보조 | CTRL·TEST-SEC 검증 (`sec(...)` Marker와 함께) | [security-tests.md](security-tests.md) |
| `bug` | 보조 | 버그 재현 | `src/tests/regression/bugs/` |
| `ops` | 계층 대체 | 배포·운영 Script 테스트 (Docker·Host 없이, 가짜 env Fixture) | `src/tests/scripts/` |
| `static` | 계층 대체 | 정적 검사 Script | `src/tests/static/` |
| `build_check` | 계층 대체 | Release Package·App 결과물 검사 | `src/tests/build/` (Build Script가 호출) |
| `widget` | 보조 (`fd`와 함께) | Flutter Widget 테스트 (기기 불필요) | `src/mobile/test/fd/ui/` |
| `migration` | 보조 (`fd`와 함께) | Alembic Migration 테스트 | `src/tests/integration/fd/migration/` |
| `device` | 실행 조건 | Emulator·Simulator 필요 (`integration_test`) | `src/mobile/integration_test/` |
| `hardware` | 실행 조건 | 실제 기기·사람 확인 필요. **어떤 Suite에도 자동 포함하지 않는다** | [platform-hardware.md](platform-hardware.md) |
| `perf` | 실행 조건 | 성능·규모 측정 | `src/tests/perf/` |
| `ai_live` | 실행 조건 | 실제 AI Provider 호출 (비용 발생) | `src/tests/postdeploy/ai_live/` |
| `postdeploy` | 실행 조건 | Test Host 설치본 점검 (env.test) | `src/tests/postdeploy/` |
| `remote_ok` | 실행 조건 | Mailpit·Fake 없이 Test 계정만으로 실행 가능한 E2E (env.test에서도 실행) | `src/tests/e2e/` 일부 |
| `slow` | 실행 조건 | 1개 5초 초과 Unit — 허용하지 않는다. 붙으면 하위 Suite로 옮길 대상 (Reporter 경고) | - |
| `flaky` | 격리 | 간헐 실패 격리 (TEST.md 12절). Suite에서 제외하고 Reporter가 목록 표시, open-request 기록 | - |

- Domain은 Tag 대신 경로(`.../{domain}/...`)에서 Reporter가 읽는다. 경로에 Domain이 없으면 `domain("meal")` Marker를 붙인다.
- `--strict-markers` : 정의하지 않은 Marker는 오류다.

## 3. Suite 정의

### 3.1 계층별 Suite (TEST.md 8.1)

| Suite | backend 선택식 | mobile 선택식 | 외부 의존 | 실행 시점 |
|---|---|---|---|---|
| `ebr` | `-m "ebr and not flaky"` | `--tags ebr --exclude-tags flaky` | 없음 | EBR 구현·변경 |
| `abr` | `-m "abr and not flaky"` | `--tags abr` | 없음 (Fake) | ABR 구현·변경 |
| `ia` | `-m "ia and not flaky"` (contract 포함) | `--tags ia` | 없음 (Fake·녹화 응답) | IA 구현·변경 |
| `fd` | `-m "fd and not flaky"` | `--tags fd --exclude-tags device,hardware` | Docker (testcontainers) | FD 구현·변경 |

### 3.2 전체 Suite (TEST.md 8.2)

| Suite | 포함 범위 | 실행 시점 | 목표 시간 | 필요 |
|---|---|---|---|---|
| `smoke` | `smoke` Tag (EBR·ABR·IA 중심) + Reporter 자체 점검 | 수시, 작업 시작 전 | 1분 | uv, Flutter |
| `regression` (**기본**) | `static` 단계 + `ebr` + `abr` + `ia`(contract 포함) + `bug` + `ops`. `security` Tag 중 Unit·Contract는 여기 포함 | **모든 코드 변경 후**, 개발 TASK 완료 전 | 5분 | uv, Flutter, Git Bash (Docker 불필요) |
| `integration` | `regression` + `fd` (Postgres·Migration·Storage·외부 Mock 서버·Widget) | Schema·외부 연동·설정 변경 시, 배포 전 | 15분 이내 목표 | + Docker |
| `e2e` | `e2e` (sandbox Compose) | E2E TASK, 배포 전 | 15분 이내 목표 | + Docker |
| `full` | `integration` + `e2e` | **Release Package Build 전 (Release Gate)**, Library 업그레이드 | 30분 이내 목표 | + Docker |

### 3.3 보조 Suite (자동 포함 안 함)

| Suite | 포함 범위 | env | 실행 시점 | 실행 주체 |
|---|---|---|---|---|
| `security` | 모든 `security` Tag (Unit ~ E2E, sandbox) | env.sandbox | 보안 관련 변경, 통합 보안 TASK | Agent |
| `device` | `device` Tag (Android Emulator integration_test, App E2E) | env.sandbox (App은 sandbox API 사용) | mobile FD·E2E TASK, App 배포 전 | Agent (Android) / 사용자 Mac (iOS Simulator) |
| `perf` | `perf` Tag (부하·응답 시간·규모 Seed) | env.sandbox | 성능 TASK, 성능 관련 변경 (Query·Index·Worker 수) | Agent |
| `hardware` | `hardware` Tag + 수동 확인표 | (App Build의 API 주소 = Test Host, env.test) | Platform·실제 기기 TASK, App 내부 배포 전 | 사용자(기기 보유) + Agent(Android adb 가능 시) |
| `deployed` | `deploy-smoke.sh` + `postdeploy` + `e2e and remote_ok` | **env.test** | Test Host 배포 직후 (`verify.sh --record` 전), 배포 TASK | Agent·사용자 |
| `ai-live` | `ai_live` Tag | **env.test** | [test-environment.md](test-environment.md) 6절 조건일 때만 | Agent·사용자 |

- `hardware` Tag 테스트는 어떤 Suite에도 자동 포함하지 않는다 (TEST.md 8.2).
- 목표 시간을 넘기면 Reporter가 경고하고, 느린 테스트를 하위 Suite로 옮기거나 계층을 낮춰 다시 작성한다.

## 4. 실행 명령

### 4.1 표준 이름 ↔ 명령

모든 Suite는 **하나의 명령**으로 실행한다. 개발 PC(Windows)는 `run.ps1`, Mac·Linux는 같은 의미의 `run.sh`를 쓴다.

| 표준 이름 | Windows (PowerShell 7) | Mac / Linux (bash) |
|---|---|---|
| `test:ebr` / `test:abr` / `test:ia` / `test:fd` | `pwsh src/tests/suites/run.ps1 ebr` (abr, ia, fd) | `bash src/tests/suites/run.sh ebr` |
| `test:smoke` | `pwsh src/tests/suites/run.ps1 smoke` | `bash src/tests/suites/run.sh smoke` |
| `test:regression` | `pwsh src/tests/suites/run.ps1 regression` | `bash src/tests/suites/run.sh regression` |
| `test:integration` | `pwsh src/tests/suites/run.ps1 integration` | 같음 |
| `test:e2e` | `pwsh src/tests/suites/run.ps1 e2e` | 같음 |
| `test:full` | `pwsh src/tests/suites/run.ps1 full` | 같음 |
| `test:security` / `test:perf` / `test:device` | `pwsh src/tests/suites/run.ps1 security` (perf, device) | 같음 (iOS device는 Mac `run.sh device -Platform ios`) |
| `test:deployed` | `pwsh src/tests/suites/run.ps1 deployed -Env env.test -Version <APP_VERSION>` | 같음 |
| `test:ai-live` | `pwsh src/tests/suites/run.ps1 ai-live -Env env.test -MaxCalls 20` | 같음 |

### 4.2 공통 옵션

| 옵션 | 의미 | 기본 |
|---|---|---|
| `-Env <env 파일>` | `env.sandbox` 또는 `env.test`만 허용. **`env.stage`, `env.pub`, `*.local` 지정은 종료 코드 5로 거부** (TEST.md 9절, AGENTS.md) | `env.sandbox` |
| `-App backend\|mobile\|all` | 일부 Application만 | `all` |
| `-Filter <식>` | Marker/Tag 식 또는 Feature ID 추가 선택 (예 : `-Filter ABR-MEAL-003`) | - |
| `-Keep` | e2e·perf 종료 후 sandbox Compose를 남김 (조사용) | 끔 |
| `-NoCoverage` | Coverage 수집 생략 (빠른 반복) | 수집 |
| `-Baseline <json>` | 비교 기준 Report 지정 | 같은 Suite의 직전 Report |
| `-Version <APP_VERSION>` | `deployed`에서 확인할 설치 버전 | (deployed 필수) |
| `-MaxCalls <n>` | `ai-live` 실제 AI 호출 상한 | 20 (상한 50) |
| `--help` | 사용법 | - |

### 4.3 종료 코드 (배포·운영 Script와 같은 의미 체계)

| 코드 | 의미 |
|---|---|
| 0 | 모든 테스트 통과 (건너뜀은 허용, Report에 사유) |
| 1 | 테스트 실패 1건 이상 |
| 2 | 실행 준비 실패 (Docker 미기동, Compose 기동·Health 실패, 도구 없음) |
| 5 | 환경 선택 오류 (`env.stage`·`env.pub`·`*.local` 지정, Suite가 허용하지 않는 env, env 파일 없음) |
| 9 | 사용법 오류 (알 수 없는 Suite·옵션) |

### 4.4 Suite별 실행 순서 (Runner 동작)

```mermaid
sequenceDiagram
    participant U as Agent / 사용자
    participant R as run.ps1 / run.sh
    participant S as static 검사
    participant P as pytest (backend + src/tests)
    participant F as flutter test
    participant D as Docker (sandbox)
    participant RP as Reporter
    U->>R: run.ps1 full
    R->>R: env 확인 (sandbox/test만) · 도구 확인
    R->>S: ruff · mypy · lint-imports · flutter analyze · ShellCheck · PSScriptAnalyzer · Compose · Secret 검사
    R->>P: -m "(ebr or abr or ia or bug or ops) and not flaky" --cov
    R->>F: flutter test --machine --coverage --tags ebr,abr,ia
    R->>D: (integration) testcontainers는 pytest가 직접 기동
    R->>P: -m "fd and not flaky"
    R->>F: flutter test --tags fd --exclude-tags device,hardware
    R->>D: (e2e) Image Build → compose up --wait → migrate → seed
    R->>P: -m "e2e and not flaky" (edge 경유 HTTP)
    R->>D: compose down -v (‑Keep 아니면)
    R->>RP: 원시 결과(JSONL) + coverage.json + lcov.info + 정적 검사 결과
    RP-->>U: Console 요약 + reports/{시각}-full.md / .json, 종료 코드
```

- 한 단계가 실패해도 다음 단계는 계속 실행해 전체 결과를 모은다. 단, 실행 준비 실패(코드 2)는 해당 단계를 `error`로 기록하고 계속한다.
- e2e Compose Project 이름은 `bapsimlog-e2e`(고정), 끝나면 Volume까지 지운다. Port는 env.sandbox의 `127.0.0.1` 바인드만 쓴다.

## 5. 다른 절차와의 연결

| 절차 | 호출하는 Suite | 비고 |
|---|---|---|
| 개발 TASK 완료 (TEST.md 10절) | `regression` (필수), Schema·외부 연동·설정 변경 시 `integration` | Baseline → 변경 → 회귀 |
| Release Package Build (`build-package.ps1` Step 3) | 현재 `run.ps1 regression` 호출 → **`full`로 변경 제안** (CTRL-SUPPLY-007 : security Integration·E2E 포함 필요) | OQ-TEST-001 (테스트 기반 구축 TASK에서 Script 1줄 수정) |
| Schema 변경 Runbook Step 0 | `integration` (`migration` Tag 통과 기록) | runbook-schema-migration.md |
| Test Host 배포 직후 | `deployed -Env env.test` → 통과 시 `verify.sh --env env.test <버전> --record` | verification.md V-05 (`deploy-smoke.sh`는 verify.sh도 직접 호출) |
| Stage 장기 안정성 (사용자) | Suite 아님. `src/tests/perf/stage_load.py` 부하 Script만 사용자가 실행 | stability-test.md, TEST.md 9절 (stage로 Suite 실행 금지) |
| Mobile App 내부 배포 전 | `device` + `hardware` 확인표 + 빌드 검사 | client-distribution.md |
