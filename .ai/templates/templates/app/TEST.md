# Regression Test 작업 지침서

## 1. 목적

코드를 생성·수정한 뒤 **기존 기능이 깨지지 않았음을 자동으로 확인**할 수 있는 회귀 테스트(Regression Test)를 작성하고 유지한다.

회귀 테스트는 다음 두 가지 용도로 사용한다.

* 개발 중: Agent가 작업 완료 전에 변경의 안전성을 검증한다.
* 개발 후: 사용자가 기능 변경, 버그 수정, 리팩터링, Library 업그레이드 후 Test Host에 실제 설치한 버전을 `env.test` 설정으로 검증한다.

따라서 테스트는 **작성한 Agent가 없어도 누구나 같은 명령으로 실행하고 같은 결과를 얻을 수 있어야** 한다.

---

## 2. 적용 범위

다음 작업에는 반드시 이 지침서를 따른다.

* 새로운 코드를 생성하는 작업
* 기존 코드를 수정하는 작업 (기능 변경, 버그 수정, 리팩터링)
* Library, Framework, Runtime 버전을 변경하는 작업
* 설정(env, 설정 파일), Database Schema를 변경하는 작업

문서만 변경하는 작업은 제외한다.

### 2.1 테스트 설계 (TASK-00000013)

테스트 설계 TASK는 이 지침서를 기준으로, 확정된 Technology Stack과 설계 문서에 맞춘 **프로젝트 테스트 설계**를 `docs/test/`에 작성한다.

```text
docs/test/
├── README.md              # 테스트 설계 개요
├── test-strategy.md       # 계층별 테스트 종류·범위 (5절을 프로젝트에 적용)
├── tooling.md             # Test Framework, Coverage, 테스트 Container 등 도구와 버전, Stack 관례 위치 (4.1절)
├── suites.md              # Suite 구성, Tag 규칙, 실행 명령 이름 (8~9절)
├── test-environment.md    # env.sandbox, env.test, 테스트 Database, Fake·Fixture, 외부 의존 대체 방식 (6절)
├── platform-hardware.md   # Platform / 실제 장비 테스트 계획 (6.3절)
├── reporter.md            # Reporter 출력 항목과 형식 (9.1절)
├── security-tests.md      # 보안 통제(CTRL) 검증 테스트 계획 (docs/architecture/security/security-controls.md)
└── open-questions.md
```

* `docs/test/`는 **설계**, `src/tests/README.md`는 개발 TASK에서 작성하는 **실행 방법**(명령, 환경 준비)과 테스트 추적표다.
* 테스트 코드는 테스트 설계 TASK에서 작성하지 않고, 개발 TASK에서 생성된 코드에 맞추어 작성한다.

---

## 3. 핵심 원칙

| 원칙 | 설명 |
|---|---|
| 행위 검증 | 내부 구현이 아니라 **외부에서 관찰 가능한 결과**를 검증한다. 리팩터링으로 테스트가 깨지지 않아야 한다. |
| 결정성 | 같은 코드에서는 항상 같은 결과가 나와야 한다. 시간, 난수, 순서, Network에 의존하지 않는다. |
| 독립성 | 테스트 간 실행 순서와 공유 상태에 의존하지 않는다. 각 테스트는 단독 실행이 가능해야 한다. |
| 추적성 | 모든 테스트는 Feature ID 또는 Bug ID와 연결된다. |
| 속도 | 대부분의 테스트는 외부 환경 없이 빠르게 실행되어야 한다. 느린 테스트는 별도 Suite로 분리한다. |
| 가독성 | 테스트 이름만 보고 무엇을 검증하는지 알 수 있어야 한다. |

---

## 4. 폴더 구조

테스트 코드는 모두 `src/` 안에 두며, 용도에 따라 다음 두 위치로 나눈다.

| 구분 | 위치 | 내용 |
|---|---|---|
| 개발 테스트 | **Technology Stack 관례에 따른 위치** | 개발 중 작성하는 Unit 수준 테스트 (EBR, ABR, IA) |
| 계층별 / 전체 테스트 | **`src/tests/`** | 계층별 Suite, Integration, E2E, 버그 재현 테스트, 테스트 결과 보고 Code |

### 4.1 개발 테스트: Stack 관례를 따른다

개발 중 작성하는 테스트는 사용하는 언어·빌드 도구의 **표준 관례 위치**에 둔다.

| Stack | 관례 위치 예 |
|---|---|
| Go | 같은 폴더의 `*_test.go` |
| Rust | 같은 파일의 `#[cfg(test)]` Module |
| Java / Kotlin | `src/main/...` ↔ `src/test/...` |
| TypeScript / JavaScript | 같은 폴더의 `*.test.ts` 또는 `__tests__/` |
| Python | Package 옆 `tests/` |
| .NET | 별도 Test Project (`*.Tests`) |
| Flutter / Dart | Application 루트의 `test/` |

* 실제 적용할 관례는 Architecture 단계의 Technology Stack 결정에 따르며, `docs/test/tooling.md`에 설계하고 `src/tests/README.md`에 기록한다.
* 관례 위치에 두더라도 7절의 명명 규칙과 8절의 Suite Tag를 반드시 적용하여, `src/tests/`의 Suite에서 함께 실행될 수 있게 한다.

### 4.2 계층별 / 전체 테스트: `src/tests/`

여러 Module에 걸치거나 실행 환경이 필요한 테스트, 계층별·전체 테스트 실행 구성은 `src/tests/`에 둔다.

```text
src/tests/
├── README.md              # 실행 방법, Suite 구성, 환경 준비, Stack 관례 대응표
├── suites/                # 계층별 / 전체 Suite 구성 (ebr, abr, ia, fd, smoke, regression, integration, full)
├── contract/
│   └── ia/{domain}/       # Port 계약 테스트 (Fake와 실제 Gateway 공통)
├── integration/
│   └── fd/{type}/         # FD 테스트 (Persistence, External, OS / Device)
├── e2e/                   # Use Case / Scenario 단위 종단 테스트
├── regression/
│   └── bugs/              # 버그 재현 테스트
├── fakes/                 # Port의 Fake 구현 (In-Memory Repository 등)
├── fixtures/              # 테스트 데이터, 녹화된 외부 응답
├── helpers/               # 공통 Builder, Assertion
├── reporter/              # 테스트 결과 상세 / 전체 통계 보고 Code (9.1절)
└── reports/               # 실행 결과 출력 (생성물, 버전 관리 제외)
```

* `{domain}`은 `docs/features/`의 Domain 이름과 동일하게 사용한다.
* 여러 Application(backend, web, mobile, desktop)이 있으면 각 Application의 Suite를 `src/tests/suites/`에서 통합 실행할 수 있게 구성한다.

---

## 5. 계층별 테스트 기준

Clean Architecture 계층(`GLOSSARY.md`, `{TEMPLATE}/docs/features.md`)에 따라 테스트 종류와 기준을 정한다.

| 계층 | 테스트 종류 | 검증 대상 | 외부 의존 | 속도 | 위치 |
|---|---|---|---|---|---|
| EBR | Unit | 규칙, 불변 조건, 상태 전이, 계산 | 없음 | 매우 빠름 | Stack 관례 |
| ABR | Unit | Use Case 흐름, 분기, 실패 처리, Event 발행 | Port를 Fake / Mock으로 대체 | 빠름 | Stack 관례 |
| IA | Unit / Contract | Data Mapping, Error Mapping, ABR 호출, Port 구현 계약 | ABR 또는 FD를 대체 | 빠름 | Stack 관례 / `src/tests/contract/` |
| FD | Integration | 실제 DB, 외부 시스템, OS / Device 연동 | 실제 또는 Test용 Container | 느림 | `src/tests/integration/` |
| 전체 | E2E | Scenario의 Main / Exception Flow | 실제 실행 환경 | 매우 느림 | `src/tests/e2e/` |

### 5.1 EBR

* `docs/features/ebr/`의 각 Rule마다 **정상 1개 이상 + 위반 1개 이상**의 테스트를 작성한다.
* 경계값을 반드시 포함한다. (예: 이름 길이 0, 1, 50, 51자)
* 허용되지 않은 상태 전이가 실패하는지 검증한다.

### 5.2 ABR

* Main Flow 1개, Alternative / Exception Flow마다 1개 이상의 테스트를 작성한다.
* Port는 `src/tests/fakes/`의 Fake 구현을 우선 사용하고, 호출 여부 확인이 꼭 필요할 때만 Mock을 사용한다.
* 실패 시 상태가 변경되지 않는지(Transaction 경계)를 검증한다.

### 5.3 IA

* Controller: 입력 → ABR 입력 변환, ABR 결과·오류 → 응답 변환을 검증한다.
* Gateway: **Port 계약 테스트**를 작성하여 Fake 구현과 실제 Gateway가 같은 테스트를 통과하도록 한다.
* 필수 필드 누락, 잘못된 형식 입력의 처리를 검증한다.

### 5.4 FD

* 실제 외부 요소 또는 이를 대체하는 Test용 환경(Container, Emulator, Sandbox)에서 실행한다.
* 운영 환경, 운영 데이터, 실제 외부 계정에 연결하지 않는다.
* 실제 장비가 필요한 테스트(Wi-Fi Adapter 등)는 6.3의 규칙을 따른다.

### 5.5 E2E

* `docs/scenarios/`의 핵심 Scenario만 대상으로 한다. 모든 분기를 E2E로 검증하지 않는다.
* 세부 분기는 하위 계층 테스트로 검증한다.

---

## 6. 외부 의존성 처리

### 6.1 Test Double 사용 규칙

* Test Double은 **Port 경계에서만** 사용한다. EBR, ABR 내부 객체는 대체하지 않는다.
* 직접 소유하지 않은 외부 Library를 Mock하지 않는다. Gateway(IA)로 감싼 뒤 Port를 대체한다.
* Fake 구현은 `src/tests/fakes/`에 두고 여러 테스트에서 재사용한다.

### 6.2 시간, 난수, 식별자

* 현재 시각, 난수, UUID는 주입 가능한 형태(Clock, IdGenerator 등)로 사용하고 테스트에서 고정한다.
* `sleep`으로 비동기 동작을 기다리지 않는다. 완료 신호 또는 Timeout이 있는 대기를 사용한다.

### 6.3 Platform / Hardware 의존 기능

OS나 장비에 의존하는 기능(Wi-Fi Scan, GPS 등)은 다음과 같이 나눈다.

1. 실제 장비에서 수집한 응답을 `src/tests/fixtures/`에 저장한다. (민감정보는 제거)
2. 저장된 응답으로 Parsing, 변환, 분석 로직을 IA / ABR 테스트에서 검증한다.
3. 실제 장비 테스트는 `hardware` Tag를 붙여 기본 Suite에서 제외하고, 실행 방법을 `src/tests/README.md`에 기록한다.

---

## 7. 명명 및 추적 규칙

### 7.1 테스트 이름

테스트 이름은 **Feature ID + 조건 + 기대 결과**를 포함한다.

```text
[EBR-DEVICE-001] 이름이 51자이면 INVALID_DEVICE_NAME 오류가 발생한다
[ABR-DEVICE-001] Serial Number가 중복이면 DEVICE_ALREADY_EXISTS를 반환하고 저장하지 않는다
[BUG-0003] 빈 SSID AP가 포함되어도 스캔 결과 정렬이 실패하지 않는다
```

언어 특성상 이름에 공백·괄호를 쓸 수 없으면 `ebr_device_001_name_over_50_chars_fails` 형식을 사용한다.

### 7.2 테스트 구조

각 테스트는 **Given / When / Then (Arrange / Act / Assert)** 구조로 작성하고, 하나의 테스트는 하나의 행위만 검증한다.

### 7.3 Acceptance Criteria 연결

* `docs/features/`의 모든 Acceptance Criteria는 최소 1개의 테스트와 연결되어야 한다.
* 연결 정보는 `src/tests/README.md`의 추적표 또는 테스트 Tag로 관리한다.

| Feature ID | Acceptance Criteria | Test |
|---|---|---|
| EBR-DEVICE-001 | 51자 이름은 오류 | (Stack 관례 위치의 Device EBR 테스트 파일) |

---

## 8. Test Suite 구성

테스트는 Tag로 분류하고, Suite 구성은 `src/tests/suites/`에 둔다.
Stack 관례 위치의 개발 테스트와 `src/tests/`의 테스트를 모두 Tag로 수집하여 실행한다.

### 8.1 계층별 Suite

| Suite | 포함 범위 | 실행 시점 |
|---|---|---|
| `ebr` | EBR 테스트 | EBR 구현·변경 시 |
| `abr` | ABR 테스트 | ABR 구현·변경 시 |
| `ia` | IA Unit + Contract 테스트 | IA 구현·변경 시 |
| `fd` | FD Integration 테스트 | FD 구현·변경 시 |

### 8.2 전체 Suite

| Suite | 포함 범위 | 실행 시점 | 목표 시간 |
|---|---|---|---|
| `smoke` | 핵심 Use Case의 대표 테스트 | 수시, 작업 시작 전 | 1분 이내 |
| `regression` | ebr + abr + ia + regression/bugs | **모든 코드 변경 후 (기본)** | 5분 이내 |
| `integration` | regression + fd | 배포 전, Schema·외부 연동 변경 시 | 환경에 따름 |
| `full` | integration + e2e | 배포 전, Library 업그레이드 시 | 환경에 따름 |

* `hardware` Tag 테스트는 어떤 Suite에도 자동 포함하지 않는다.
* 목표 시간을 넘기면 느린 테스트를 하위 Suite로 옮기거나 계층을 낮춰 다시 작성한다.

---

## 9. 실행 방법

각 Suite는 **하나의 명령**으로 실행할 수 있어야 한다.
구체적인 명령은 `docs/test/suites.md`의 설계와 Technology Stack에 맞춰 `src/tests/README.md`에 작성한다.

```text
test:ebr / test:abr / test:ia / test:fd     ← 계층별
test:smoke
test:regression                             ← 기본
test:integration
test:full
```

* Agent의 회귀 테스트는 `env.sandbox` 설정으로 실행한다.
* `env.test` 설정의 테스트는 Agent와 사용자 모두 Test Host에 실제 설치한 버전을 대상으로 실행한다. (`{TEMPLATE}/docs/deploy.md` 9.5절)
* `env.stage`, `env.pub`로는 테스트 Suite를 실행하지 않는다. `env.stage`의 장기 안정성 테스트는 `{TEMPLATE}/docs/deploy.md` 9.6절을 따른다.
* 모든 Suite는 실행 후 9.1절의 Reporter로 결과를 출력한다.
* 테스트 실행 전 필요한 준비(Container 기동, Seed Data 등)는 Script로 자동화한다.

### 9.1 테스트 결과 Reporter

테스트 실행 시 **자세한 테스트 결과와 전체 통계**를 보여 주는 Code는 `src/tests/reporter/`에 둔다.
가능하면 테스트 Framework의 Reporter / Plugin 기능을 확장하여 구현하고, 모든 Suite가 같은 Reporter를 사용한다.

**상세 결과**: 테스트마다 다음을 출력한다.

* Suite, 계층(EBR / ABR / IA / FD / E2E), Domain
* Feature ID 또는 Bug ID, 테스트 이름
* 결과(성공 / 실패 / 건너뜀), 실행 시간
* 실패 시: 기대값과 실제값, 오류 메시지, 실패 위치(파일:줄)
* 건너뜀 시: 사유

**전체 통계**: 실행이 끝나면 다음을 출력한다.

* 전체 / 성공 / 실패 / 건너뜀 개수와 성공률, 총 실행 시간
* 계층별, Domain별 집계
* 실패 테스트 목록 (Feature ID, 실패 위치)
* 가장 느린 테스트 목록 (상위 10개)
* Coverage 요약 (13절 기준 대비)
* 직전 실행(Baseline) 대비 변화: 새로 실패, 새로 통과, 추가·삭제된 테스트

**출력 형식**

* Console: 사람이 읽기 쉬운 요약 + 실패 상세
* 파일: `src/tests/reports/{yyyyMMdd-HHmmss}-{suite}.md` (사람용), 같은 이름의 `.json` (Baseline 비교·도구 연동용)
* 실패가 하나라도 있으면 0이 아닌 종료 코드를 반환한다.

출력 예:

```text
=== Test Summary: regression (2026-10-22 14:03:11) ===
Total 128 | Passed 126 | Failed 1 | Skipped 1 | 98.4% | 42.7s

Layer   Total  Passed  Failed  Skipped
EBR        52      52       0        0
ABR        41      40       1        0
IA         33      33       0        1
BUG         2       2       0        0

Failed:
  [ABR-DEVICE-001] Serial Number 중복이면 저장하지 않는다
    expected: DEVICE_ALREADY_EXISTS / actual: OK
    at src/backend/application/device/...:57

vs Baseline: +8 tests, 1 newly failing, 0 newly passing
Report: src/tests/reports/20261022-140311-regression.md
```

---

## 10. 개발 작업 시 절차

코드를 생성·수정하는 TASK는 다음 순서로 진행한다.

1. **Baseline 확인**: 변경 전 `test:regression`을 실행하여 현재 상태를 기록한다. 이미 실패하는 테스트가 있으면 변경 전에 보고한다.
2. **테스트 작성**: 변경할 기능의 Acceptance Criteria에 대한 테스트를 먼저 또는 함께 작성한다.
3. **구현**: EBR → ABR → IA → FD 순서로 구현하며 계층별 테스트를 통과시킨다.
4. **회귀 확인**: `test:regression`을 실행하여 **전체 통과**를 확인한다.
5. **추가 확인**: Schema, 외부 연동, 설정을 변경했다면 `test:integration`도 실행한다.
6. **결과 보고**: 11절 형식으로 `report.md`에 기록한다.

전체 통과하지 않은 상태로 TASK를 DONE으로 변경하지 않는다.

### 10.1 버그 수정

1. 버그를 재현하는 테스트를 `src/tests/regression/bugs/`에 먼저 작성하고 **실패하는 것을 확인**한다.
2. 코드를 수정하여 테스트를 통과시킨다.
3. 테스트 이름에 Bug ID(또는 TASK ID)를 포함한다.
4. 버그 재현 테스트는 삭제하지 않는다.

### 10.2 리팩터링

* 리팩터링에서는 **기존 테스트의 기대 결과를 변경하지 않는다.**
* 기대 결과를 바꿔야 한다면 리팩터링이 아니라 기능 변경이므로 사유를 보고한다.

---

## 11. 결과 보고 형식

TASK 폴더(`TASKS/{TASK 이름}/`)의 `report.md`에 다음 내용을 기록한다.

```markdown
## Test Result

### 실행 Suite
regression (+ integration)

### 결과
- Baseline: 성공 120 / 실패 0 / 건너뜀 2
- 변경 후: 성공 128 / 실패 0 / 건너뜀 2
- Report: src/tests/reports/20261022-140311-regression.md

### 추가·변경한 테스트
- 추가: [ABR-DEVICE-001] Serial Number 중복 시 저장하지 않는다
- 변경: (기대 결과 변경 시 사유 필수)

### 건너뛴 테스트
- [FD-SCAN-001-ANDROID] hardware Tag, 실제 장비 필요
```

---

## 12. 테스트 유지 규칙

* 실패하는 테스트를 통과시키기 위해 **기대 결과를 임의로 바꾸거나 삭제하지 않는다.** 요구사항 변경으로 바꿔야 하면 근거(Requirement / TASK ID)를 보고서에 남긴다.
* 테스트를 건너뛰기(Skip) 처리하려면 사유와 해제 조건을 주석으로 남기고 `open-request.md`에 기록한다.
* 간헐적으로 실패하는 테스트(Flaky)는 즉시 원인을 찾는다. 원인을 바로 해결할 수 없으면 `flaky` Tag로 격리하고 보고한다.
* 사용하지 않게 된 기능의 테스트는 기능 삭제 TASK에서 함께 삭제한다.

---

## 13. Coverage 기준

| 대상 | 기준 |
|---|---|
| Priority `Must` Feature의 Acceptance Criteria | 100% 테스트 연결 |
| EBR, ABR Line Coverage | 90% 이상 |
| 전체 Line Coverage | 80% 이상 |

Coverage 수치는 참고 지표이며, Acceptance Criteria 연결과 실패 경로 검증을 우선한다.

---

## 14. 금지 사항

* 운영 환경, 운영 데이터, 실제 외부 계정·Secret을 테스트에서 사용하지 않는다.
* 실행 순서, 다른 테스트의 결과, 로컬 PC의 특정 경로·상태에 의존하지 않는다.
* `sleep` 기반 대기, 실제 현재 시각, 고정되지 않은 난수를 사용하지 않는다.
* 내부 구현(private 함수, 호출 순서 세부)을 검증하여 리팩터링을 방해하지 않는다.
* Assertion 없는 테스트, 항상 통과하는 테스트를 작성하지 않는다.
* 테스트 통과를 위해 `src/`에 테스트 전용 분기를 넣지 않는다.

---

## 15. 완료 조건 Checklist

* [ ] 변경한 기능의 모든 Acceptance Criteria에 테스트가 연결되어 있다.
* [ ] 개발 테스트는 Stack 관례 위치에, 계층별 / 전체 테스트는 `src/tests/`에 작성되어 있다.
* [ ] 계층별 테스트 기준(5절)에 맞는 종류로 작성되어 있다.
* [ ] Reporter의 상세 결과와 전체 통계에 실패가 없다.
* [ ] 버그 수정이면 재현 테스트가 `src/tests/regression/bugs/`에 있다.
* [ ] `test:regression`이 전체 통과한다.
* [ ] 필요한 경우 `test:integration`이 전체 통과한다.
* [ ] 새로운 실행 준비나 명령이 생겼다면 `src/tests/README.md`에 반영되어 있다.
* [ ] 결과가 `report.md`에 기록되어 있다.
