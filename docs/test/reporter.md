# 테스트 결과 Reporter

- 작성 : TASK-00000013 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/TEST.md` 9.1절, 13절
- 위치 : `src/tests/reporter/` (Code), `src/tests/reports/` (출력, git 제외)
- 원칙 : 테스트 Framework의 Reporter·Plugin 기능을 확장한다. backend(pytest)·mobile(flutter test)·정적 검사·Script 테스트 결과를 **하나의 공통 결과 형식**으로 모아 모든 Suite가 같은 Reporter를 쓴다.

## 1. 구조

```mermaid
flowchart TB
    subgraph SRC["결과 원천"]
        PY["pytest<br/>reporter/pytest_plugin.py<br/>(Hook : pytest_runtest_logreport)"]
        FL["flutter test --machine<br/>(JSON Event Stream)"]
        ST["static · build_check · ops 단계<br/>(Runner가 단계별 결과 기록)"]
        SH["deploy-smoke.sh · postdeploy<br/>(한 줄 결과)"]
        COV["coverage.json (pytest-cov)<br/>lcov.info (flutter)"]
    end
    subgraph RP["src/tests/reporter/"]
        CV["converters/<br/>flutter_machine.py · steps.py · smoke_lines.py"]
        RAW[("reports/.run/&lt;run-id&gt;/*.jsonl<br/>공통 결과 레코드")]
        AGG["aggregate.py<br/>통계 · Coverage · AC 연결률 · Baseline 비교"]
        AC["traceability/ac_catalog.py<br/>docs/features → AC 목록"]
    end
    OUT1["Console 요약 + 실패 상세"]
    OUT2["reports/{yyyyMMdd-HHmmss}-{suite}.md"]
    OUT3["reports/{yyyyMMdd-HHmmss}-{suite}.json"]
    PY --> RAW
    FL --> CV --> RAW
    ST --> CV
    SH --> CV
    RAW --> AGG
    COV --> AGG
    AC --> AGG
    AGG --> OUT1
    AGG --> OUT2
    AGG --> OUT3
```

| 구성 요소 | 책임 |
|---|---|
| `pytest_plugin.py` | 테스트마다 공통 결과 레코드 1줄(JSONL) 기록. Marker(`feature`, `sec`, `scenario`, 계층 Tag), Docstring(표시 이름), 실패 시 `assert` 비교(기대·실제), 오류 메시지, 실패 위치(파일:줄), Skip 사유 추출 |
| `converters/flutter_machine.py` | `flutter test --machine` Event(`testStart`, `testDone`, `error`, `print`)를 같은 레코드로 변환. 설명 문자열의 `[Feature ID]`, `tags`에서 계층·Domain 추출. `expect` 실패 메시지의 `Expected:`/`Actual:` 분리 |
| `converters/steps.py` | 정적 검사·빌드 검사·Script 테스트 단계(도구 1개 = 레코드 1개, 위반 1건 = 실패 상세 1줄)를 레코드로 변환 |
| `converters/smoke_lines.py` | `deploy-smoke.sh` 출력(`PASS S-03 1.8s` / `FAIL S-05 …`)을 레코드로 변환 |
| `traceability/ac_catalog.py` | `docs/features/{ebr,abr,ia}/*.md`의 Feature ID·Priority·Acceptance Criteria(①②… 번호)를 읽어 AC 목록 생성 (FD는 표의 AC 열) |
| `aggregate.py` | 통계·Coverage·AC 연결률·Baseline 비교 계산, Console·Markdown·JSON 출력, 종료 코드 결정 |

## 2. 공통 결과 레코드 (JSONL 1줄 = 테스트 1개)

| Field | 내용 | 예 |
|---|---|---|
| `suite` | 실행 Suite | `regression` |
| `app` | `backend` / `mobile` / `tests`(공통) / `scripts` | `backend` |
| `layer` | `EBR` / `ABR` / `IA` / `FD` / `E2E` / `BUG` / `STATIC` / `OPS` / `BUILD` / `POSTDEPLOY` / `PERF` | `ABR` |
| `domain` | 경로 또는 `domain` Marker | `meal` |
| `feature_id`, `ac` | Feature ID와 AC 번호 (없으면 `null` → 경고) | `ABR-MEAL-003`, `2` |
| `ids` | 추가 추적 ID : TEST-SEC, CTRL, SCN, NFR, BUG | `["TEST-SEC-028", "CTRL-AUTHZ-006"]` |
| `name` | 표시 이름 (한국어 Docstring / Dart 설명) | `[ABR-MEAL-003] AI 시간 초과면 …` |
| `node_id` | 실행 식별자 (pytest nodeid / Dart 파일+이름) | `tests/abr/meal/test_recognize.py::test_…` |
| `outcome` | `passed` / `failed` / `error` / `skipped` | `failed` |
| `duration_ms` | 실행 시간 | `412` |
| `expected`, `actual` | 실패 시 기대·실제 값 (길이 2,000자 제한, Secret Masking 적용) | `used=0`, `used=1` |
| `message`, `location` | 오류 메시지, 실패 위치(파일:줄) | `src/backend/…:57` |
| `skip_reason` | 건너뜀 사유 (해제 조건 포함 필수, TEST.md 12절) | `hardware Tag : 실제 기기 필요` |
| `tags` | 붙은 Tag 전체 | `["abr","security","smoke"]` |

- 출력에 Secret·Credential·Email 원문이 섞이지 않도록 Reporter가 같은 Masking 규칙(CTRL-LOG-004 Key 목록, Bearer·256bit 값 Pattern)을 적용한다 (TEST-SEC-041 Script 출력 검사 대상).

## 3. 상세 결과 (TEST.md 9.1)

테스트마다 : Suite, 계층, Domain, Feature ID(또는 Bug ID), 테스트 이름, 결과, 실행 시간, 실패 시 기대값·실제값·오류 메시지·실패 위치, 건너뜀 시 사유.

- Console : 실패·오류만 상세 출력 (성공은 통계만).
- Markdown : 계층별 표 + 실패·건너뜀 상세 절.
- JSON : 모든 레코드 + 통계 (도구 연동·Baseline 비교용).

## 4. 전체 통계

| 항목 | 내용 |
|---|---|
| 합계 | 전체 / 성공 / 실패(오류 포함) / 건너뜀 개수, 성공률, 총 실행 시간 |
| 계층별 집계 | EBR · ABR · IA · FD · E2E · BUG · STATIC · OPS (Total / Passed / Failed / Skipped) |
| Domain별 집계 | shared_kernel · identity · profile · meal · quota · intake · platform · ops |
| 실패 목록 | Feature ID, 이름, 실패 위치 |
| 느린 테스트 | 상위 10개 (Unit 5초 초과는 `slow` 경고) |
| Coverage 요약 | backend : 전체 Line, `bapsimlog/domain` + `bapsimlog/application`(EBR·ABR) Line / mobile : 전체 Line, `lib/domain` + `lib/application` Line — 기준 대비 표시 (TEST.md 13절 : EBR·ABR 90%, 전체 80%) |
| AC 연결률 | Priority `Must` Feature의 AC 중 테스트가 연결된 비율 (기준 100%), 연결 안 된 AC 목록 (`regression`·`full`에서 계산) |
| 보안 통제 연결 | 실행된 `security` 테스트가 가리키는 TEST-SEC·CTRL 개수와 자동 검증 대상 중 미연결 목록 ([security-tests.md](security-tests.md) 3절 기준, `security`·`full`에서 계산) |
| 목표 시간 | Suite 목표 시간([suites.md](suites.md) 3절) 초과 시 경고 |
| Baseline 비교 | 같은 Suite 직전 Report(또는 `-Baseline`) 대비 : 새로 실패, 새로 통과, 추가·삭제된 테스트, Coverage 변화(%p) |
| 격리 목록 | `flaky` Tag 테스트 목록 (실행 제외됨) |

## 5. 출력 형식

| 출력 | 위치 | 비고 |
|---|---|---|
| Console | 표준 출력 | 사람이 읽는 요약 + 실패 상세 |
| Markdown | `src/tests/reports/{yyyyMMdd-HHmmss}-{suite}.md` | TASK `report.md`의 Test Result에 경로 기록 (TEST.md 11절) |
| JSON | 같은 이름 `.json` | Baseline, 도구 연동. Schema 버전 Field `schema: 1` |
| Baseline 지정 | `src/tests/reports/baseline-{suite}.json` (선택, 사용자가 고정할 때) | 없으면 같은 Suite 최근 Report |

- 파일 이름은 개발 PC 현지 시각(KST), JSON 안에는 UTC ISO-8601도 기록한다.
- 사용자 Mac(iOS)에서 실행한 결과 JSON은 같은 형식이므로 `src/tests/reports/`로 복사하면 Baseline 비교·통합 보고에 쓸 수 있다 ([platform-hardware.md](platform-hardware.md) 1절).

출력 예 :

```text
=== Test Summary: regression (2027-01-20 14:03:11 KST) ===
Total 412 | Passed 410 | Failed 1 | Skipped 1 | 99.5% | 3m 42s

Layer    Total  Passed  Failed  Skipped
STATIC      9       9       0        0
EBR       128     128       0        0
ABR       161     160       1        0
IA         88      87       0        1
OPS        24      24       0        0
BUG         2       2       0        0

Domain   identity 141 | profile 18 | meal 132 | quota 27 | intake 31 | platform 39 | ops 24

Failed:
  [ABR-MEAL-003] AI 시간 초과면 FOOD_RECOGNITION_UNAVAILABLE이고 횟수를 차감하지 않는다
    expected: used=0 / actual: used=1
    at src/backend/tests/abr/meal/test_recognize_meal_photo.py:88

Skipped:
  [IA-MEAL-010] real-live 계약 : ai_live Tag, env.test에서만 실행

Coverage  backend EBR+ABR 93.1% (≥90 OK) | total 86.4% (≥80 OK)
          mobile  EBR+ABR 91.0% (≥90 OK) | total 81.2% (≥80 OK)
Must AC   312 / 315 linked (99.0%, 기준 100%) — 미연결 3개 : Report 파일 참조
Slowest   ia/identity/test_password_hasher_contract.py 2.1s …

vs Baseline (20270120-101500-regression): +6 tests, 1 newly failing, 0 newly passing, coverage +0.4%p
Report: src/tests/reports/20270120-140311-regression.md
```

## 6. 종료 코드와 판정

| 조건 | 종료 코드 |
|---|---|
| 실패·오류 0 | 0 |
| 실패 또는 오류 1건 이상 | 1 |
| 실행 준비 실패만 있음 (도구·Docker) | 2 |
| Coverage·AC 연결률 미달, 목표 시간 초과, `feature_id` 없는 테스트 | **경고만** (종료 코드 영향 없음). TEST.md 13절 : Coverage는 참고 지표 — 개발 TASK 완료 조건에서 별도로 확인 |

## 7. Reporter 자체 테스트 (`smoke`에 포함)

| 테스트 | 확인 |
|---|---|
| pytest Plugin 레코드 형식 | 통과·실패·건너뜀 표본 테스트를 내부 pytest 실행으로 돌려 레코드 Field 확인 |
| Flutter 변환기 | 녹화한 `--machine` 출력 Fixture → 레코드 |
| Baseline 비교 | 두 JSON Fixture → 새로 실패·새로 통과·추가·삭제 계산 |
| Masking | Bearer 값·Email이 든 실패 메시지가 출력에서 가려짐 |
| 종료 코드 | 실패 1건 → 1 |
