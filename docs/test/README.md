# 밥심로그 테스트 설계 개요

- 작성 : TASK-00000013 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/TEST.md` (2.1절 테스트 설계)
- 범위 : S1 App(Android·iOS, Flutter) + Server System(backend `api`·`worker`, FastAPI·SQLAlchemy·PostgreSQL 18) + Operator CLI(배포·운영 Script) (D-02). 결제 제외 (D-04)
- 이 폴더는 **설계**다. 실행 방법(명령, 환경 준비)과 테스트 추적표는 개발 TASK가 `src/tests/README.md`에 작성한다. 테스트 코드는 개발·테스트 TASK가 생성된 코드에 맞추어 작성한다 (TASK-00000015가 TASK 생성).

## 1. 문서 구성

| 문서 | 내용 |
|---|---|
| [test-strategy.md](test-strategy.md) | 계층별 테스트 종류·범위, 품질 목표, E2E 목록, Scenario(88)·FR(68)·NFR(93) 추적, 성능·규모 테스트, 테스트 TASK 후보 |
| [tooling.md](tooling.md) | 도구·버전, Stack 관례 위치, 명명·추적 규칙, 설정 파일, 설치 목록(→ TASK-00000014) |
| [suites.md](suites.md) | Tag 규칙, Suite 구성(계층별·전체·보조·env.test), 실행 명령(`run.ps1`·`run.sh`), 종료 코드 |
| [test-environment.md](test-environment.md) | env.sandbox / env.test 사용 범위, 테스트 Database, Fake·Fixture, AI·SNS·Mail·Storage 대체, 실제 AI Provider 확인 조건 |
| [platform-hardware.md](platform-hardware.md) | Android(Windows 개발 PC·Emulator·기기), iOS(사용자 Mac·기기, WA-65), Browser 실제 장비 확인표와 TASK 후보 |
| [reporter.md](reporter.md) | Reporter 구조, 상세 결과·전체 통계, Markdown·JSON 출력, Baseline 비교, 종료 코드 |
| [security-tests.md](security-tests.md) | CTRL 115 → 검증 테스트, TEST-SEC 70 → Suite, AS-FEAT-021 검증, 통합 보안 TASK 후보 |
| [open-questions.md](open-questions.md) | 미결 사항 OQ-TEST-001 ~ 015 |

## 2. 테스트 흐름

```mermaid
flowchart TB
    DEV["개발 TASK (EBR → ABR → IA → FD)"] -->|Baseline · 변경 후| REG["test:regression (env.sandbox, 5분)<br/>static + ebr + abr + ia(contract) + bug + ops"]
    DEV -->|Schema · 외부 연동 · 설정 변경| INT["test:integration<br/>+ fd (testcontainers Postgres)"]
    REG --> FULL["test:full = Release Gate<br/>integration + e2e (sandbox Compose)"]
    INT --> FULL
    FULL --> BUILD["build-package.ps1<br/>(Release Package 1개, 빌드 검사)"]
    BUILD --> TH["Test Host 설치 (env.test)"]
    TH --> DEP["test:deployed (env.test)<br/>deploy-smoke S-01 ~ 06 + 배포 후 보안 점검 + remote_ok E2E"]
    DEP --> REC["verify.sh --record<br/>(Verification Record)"]
    REC --> PUB["env.pub 릴리즈 (사용자)"]
    PUB -.-> STG["env.stage 장기 안정성 (사용자, 부하 Script만)"]
    TH -.->|AI 설정·SDK·Prompt 변경 시| LIVE["test:ai-live (env.test, 실제 AI ≤ 20회)"]
    TH -.->|App 내부 배포 전| HW["hardware 확인표 (Android 기기 / iOS 기기 · 사용자 Mac)"]
```

## 3. 핵심 결정

| 주제 | 결정 | 근거 |
|---|---|---|
| Framework | backend pytest 9.2.0 (+ asyncio, cov, testcontainers 4.15.0), mobile flutter_test·integration_test·mocktail 1.0.5. 같은 Tag 이름 | ADR-018 |
| 위치 | 개발 테스트는 `src/backend/tests/`, `src/mobile/test/` / 계층별·전체 테스트, Fake, Fixture, Suite, Reporter는 `src/tests/` | TEST.md 4절, repository-architecture.md 4절 |
| 기본 회귀 | `test:regression` (Docker 불필요, 5분) — 모든 코드 변경 후 필수 | TEST.md 8.2, 10절 |
| Release Gate | `test:full` 통과 후 Release Package Build (`build-package.ps1` 호출 Suite 변경 제안 OQ-TEST-001) | CTRL-SUPPLY-007 |
| AI | 자동 Suite는 실제 AI 호출 0 : ABR Fake, IA 계약(Fake·Anthropic Gateway + 녹화 응답), 실행 구성은 런타임 Fake Gateway(`AI_PROVIDER=fake`, 결정적 규칙). 실제 Provider 확인은 Test Host 설치본에서만 (배포 Smoke 1회 + 조건부 `ai-live` ≤ 20회) | ADR-010, WA-33, WA-59 |
| 외부 의존 | SNS = Fake JWKS·`fake-sns` 서버, Mail = Mailpit, Storage = 임시 디렉터리·Volume, Database = 운영과 같은 `postgres:18.7-trixie` | ADR-012, TEST.md 6절 |
| env | Agent : env.sandbox(자동 Suite), env.test(`deployed`·`ai-live`). **env.stage·env.pub로는 Suite 실행 금지** — Runner가 종료 코드 5로 거부. sandbox Secret은 Runner가 실행마다 무작위 생성(파일로 남기지 않음) | AGENTS.md, TEST.md 9절 |
| 보안 | CTRL 115개 모두 검증 방법 연결(자동 105). AS-FEAT-021 검증 9개. 통합 보안 TASK 9개 | security-tests.md |
| Platform | Agent : Windows에서 backend·Android(Emulator API 36·30). iOS Build·Simulator·기기는 사용자 Mac (WA-65), 결과 JSON 반입. Android에는 Apple 로그인 없음 확인 (WA-27) | platform-hardware.md |
| 성능·규모 | sandbox에서 1,000명 Seed + 동시 50명, 조회·저장 p95 ≤ 1초, 인식 p95 ≤ 15초는 Test Host `ai-live`로 참고 측정 | WA-33, WA-34 |
| 정적·Script | ShellCheck·PSScriptAnalyzer·Trivy는 개발 PC 도구 (설치는 TASK-00000014) | WA-73 |

## 4. 추적 수치

| 대상 | 연결 | 문서 |
|---|---|---|
| Use Case | 19 / 19 (E2E·하위 계층) | test-strategy.md 5·9절 |
| Scenario | 88 / 88 | test-strategy.md 6절 |
| FR | 68 / 68 | test-strategy.md 7절 |
| NFR | 93 / 93 (보안·개인정보 20개는 TEST-SEC로, 운영·배포 항목은 운영·배포 TASK로) | test-strategy.md 8절 |
| CTRL | 115 / 115 (자동 105, sandbox 자동 94, 기능 TASK 소유 73) | security-tests.md 3절 |
| TEST-SEC | 70 / 70 | security-tests.md 4절 |
| Platform-Specific FD | 14 / 14 (FD-OPS-003 2개는 배포 TASK·PLT-03) | platform-hardware.md 4절 |
| E2E | API·Web 18개 + App 4개 + 보안 E2E 4개 TASK(SEC-INT-02 ~ 04, 09) | test-strategy.md 5절 |

## 5. TASK-00000015 입력 요약

| 생성할 TASK | 기준 | 위치 |
|---|---|---|
| 테스트 기반 구축 (Major 82, 기능 개발 TASK보다 먼저, 개발 환경 TASK 이후) | 82-01-01 ~ 04 | test-strategy.md 9.1절 |
| E2E (Use Case별, 관련 기능 TASK 이후) | 82-02-01 ~ 06 | test-strategy.md 9.2절 |
| Platform·실제 장비 (해당 Platform FD TASK 이후) | PLT-01 ~ 05 | platform-hardware.md 5절 |
| 통합 보안 | SEC-INT-01 ~ 09 | security-tests.md 6절 |
| 성능·Stage 부하 Script | 82-05-01, 02 | test-strategy.md 8.1, 9.3절 |
| 배포 후 확인 Script (첫 배포 TASK보다 먼저) | 82-06-01 (`deploy-smoke.sh`, `deployed`, `ai-live`) | test-strategy.md 9.3절, verification.md 3절 |
| 기능 개발 TASK 완료 조건에 넣을 테스트 | 계층별 기준, 해당 CTRL 테스트, AS-FEAT-021(21-11) | test-strategy.md 4절, security-tests.md 3·5절 |
| 개발 환경 TASK(TASK-00000014)에 넘길 설치 | 도구 목록 | tooling.md 5절, OQ-TEST-009 |
