# 밥심로그 Repository Architecture (9단계)

- 작성 : TASK-00000007 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/architecture.md` 14절, `.ai/templates/templates/app/docs/dev.md` 5절, `.ai/templates/templates/app/TEST.md` 4절
- 관련 ADR : ADR-018

## 1. Repository 구성

**단일 Repository (Monorepo)** — 현재 프로젝트 저장소 하나에 backend, mobile, 배포·운영 Script, 테스트, 문서를 둔다.

근거 : 1인 개발(BC-03), API 계약 변경과 App·Server 변경을 한 Commit으로 묶음(NFR-MAIN-005), AGENTS.md 경로 규칙(`src/` 단일 Source 위치), Release Package Build가 한 저장소에서 동작(TC-06).

## 2. `src/` 구조

```text
src/
├── backend/                               # Application : backend (Server System)
│   ├── pyproject.toml, uv.lock            # 의존성 (Python 3.14, uv)
│   ├── Dockerfile                         # .build 결과물을 복사하는 Image 정의 (deploy.md 11.5절)
│   ├── alembic.ini
│   ├── migrations/                        # FD : Alembic Revision
│   ├── bapsimlog/
│   │   ├── domain/                        # EBR
│   │   │   ├── shared_kernel/             #   Account ID, Nutrition, User Time Zone
│   │   │   ├── identity/  profile/  meal/  quota/  intake/
│   │   ├── application/                   # ABR
│   │   │   ├── common/                    #   공통 Port : Clock, IdGenerator, UnitOfWork, AppLogger, AuditRecorder, EventPublisher, JobQueue
│   │   │   ├── identity/  profile/  meal/  quota/  intake/   # Use Case, Input/Output Model, Module Port
│   │   ├── adapters/                      # IA
│   │   │   ├── inbound/
│   │   │   │   ├── http/{domain}/         #   FastAPI Router(Controller), DTO, Presenter
│   │   │   │   ├── web/identity/          #   Web 안내 페이지·Web 계정 삭제 요청 (View Model)
│   │   │   │   └── jobs/{domain}/         #   Background Job Handler (worker 진입)
│   │   │   └── outbound/
│   │   │       ├── persistence/{domain}/  #   Repository Gateway (SQLAlchemy)
│   │   │       ├── ai/                    #   FoodRecognition Gateway (anthropic / fake), ACL 변환
│   │   │       ├── sns/                   #   Google·Apple·Kakao ID Token 검증, 연결 해제
│   │   │       ├── mail/                  #   SMTP Mail Gateway
│   │   │       └── storage/               #   Meal Photo 파일 Gateway
│   │   ├── infrastructure/                # FD
│   │   │   ├── config/  logging/  db/(Engine, Table 정의, UoW)  http/(App, Middleware, 오류 Handler)
│   │   │   ├── image/(Pillow)  scheduler/(worker Loop)  templates/(Jinja2)  clients/(anthropic, httpx, smtp)
│   │   └── main/                          # FD : Composition Root, 진입점 (api.py, worker.py, health.py, migrate.py)
│   └── tests/                             # 개발 테스트 (Python 관례 : Package 옆 tests/)
│       ├── ebr/{domain}/  abr/{domain}/  ia/{domain}/
├── mobile/                                # Application : mobile (S1 App, Flutter)
│   ├── pubspec.yaml, pubspec.lock, analysis_options.yaml, l10n.yaml
│   ├── android/  ios/                     # Platform 설정 (Package ID 기준 bapsimlog, D-01)
│   ├── lib/
│   │   ├── domain/{domain}/               # EBR
│   │   ├── application/{domain}/          # ABR (+ application/common/ Port)
│   │   ├── adapters/
│   │   │   ├── inbound/{domain}/          # IA : 화면 Controller/Presenter (Riverpod Notifier), View State
│   │   │   └── outbound/{domain}/         # IA : API Gateway, DTO (freezed / json_serializable)
│   │   ├── infrastructure/                # FD : Dio Client·Interceptor, secure storage, camera·picker·이미지 변환, SNS SDK, Deep Link
│   │   ├── ui/{domain}/                   # FD : Widget·Screen (S1 Camera-first Minimal Style)
│   │   ├── l10n/                          # FD : ARB 리소스 (app_ko.arb)
│   │   └── main.dart, app/                # FD : Composition Root (ProviderScope Override), GoRouter
│   ├── test/                              # 개발 테스트 (Flutter 관례 : Application 루트 test/)
│   │   ├── ebr/{domain}/  abr/{domain}/  ia/{domain}/
│   └── integration_test/                  # Flutter integration_test (E2E는 src/tests/e2e에서 구성)
├── shared/
│   └── api-contract/openapi.json          # backend가 생성한 API 계약 (mobile DTO·계약 테스트 기준)
├── deploy/                                # 배포 Script (TASK-00000011) : build-package.ps1, release, rollback, status, deploy.conf, compose.yaml, compose.sandbox.yaml, edge/Caddyfile
├── script/
│   └── operation/                         # 운영 Script (TASK-00000012)
├── tests/                                 # 계층별 / 전체 테스트 (TEST.md 4.2절)
│   ├── README.md  suites/  fakes/  contract/ia/{domain}/  integration/fd/{type}/  e2e/  regression/bugs/
├── config/                                # 개발 PC 설정 (ssh_config — Host 별칭, git 관리 규칙은 배포 설계)
├── env.example  env.sandbox  env.test  env.stage  env.pub  env.test.local  env.pub.local
├── .build/                                # (생성물, git 제외) Platform별 Build 결과
└── dist/                                  # (생성물, git 제외) Release Package
```

- `{domain}` = `identity`, `profile`, `meal`, `quota`, `intake` (기능 설계 `docs/features/`의 Domain 이름과 동일). mobile은 `quota`를 두지 않는다 ([application-architecture.md](application-architecture.md) 2.3절).
- Compose 정의(`compose.yaml`)와 Edge 설정은 Application 동작 코드가 아니라 배포 구성이므로 `src/deploy/`에 둔다.

## 3. dev.md 5절 기본 구조와의 대응

| dev.md 기본 | backend | mobile | 차이 이유 |
|---|---|---|---|
| `{application}/domain/{domain}/` (EBR) | `backend/bapsimlog/domain/{domain}/` | `mobile/lib/domain/{domain}/` | Python Package 이름(`bapsimlog`) 아래, Dart는 `lib/` 아래 (언어 관례) |
| `application/{domain}/` (ABR) | `bapsimlog/application/{domain}/` | `lib/application/{domain}/` | 동일 |
| `adapters/inbound`, `adapters/outbound` (IA) | `bapsimlog/adapters/inbound/http|web|jobs/{domain}/`, `outbound/persistence/{domain}/`, `outbound/ai|sns|mail|storage/` | `lib/adapters/inbound|outbound/{domain}/` | backend는 진입 방식(http / web / jobs)과 외부 대상별로 한 단계 더 나눔 |
| `infrastructure/` (FD) | `bapsimlog/infrastructure/` | `lib/infrastructure/` + `lib/ui/` + `lib/l10n/` | Flutter Widget은 FD지만 양이 많아 `ui/`로 분리 (Flutter 관례) |
| `main/` (FD, Composition Root) | `bapsimlog/main/` | `lib/main.dart`, `lib/app/` | Flutter 진입점 관례 |
| ORM Table 정의 | `infrastructure/db/` (FD Persistence Model), IA Gateway가 사용 | - | dev.md 6.3절 Persistence Model은 FD |
| FastAPI Router | `adapters/inbound/http/` (IA Controller) | - | Router 함수는 Controller 역할. App 조립·Router 등록은 `main/` |
| Riverpod Notifier | - | `adapters/inbound/` (IA Presenter) | Flutter 관례 예외 (ADR-004) |

## 4. 테스트 위치

| 구분 | backend | mobile | 공통 |
|---|---|---|---|
| 개발 테스트 (EBR·ABR·IA, Stack 관례) | `src/backend/tests/{ebr,abr,ia}/` (pytest) | `src/mobile/test/{ebr,abr,ia}/` (flutter_test) | - |
| Fake (ABR Port) | `src/tests/fakes/backend/` | `src/tests/fakes/mobile/` | TEST.md, dev.md 6.1절 |
| Port 계약 테스트 | `src/tests/contract/ia/{domain}/` (Fake·Gateway 공통) | 같음 (API 계약 : `openapi.json` 기준) | - |
| FD Integration | `src/tests/integration/fd/{persistence,external,storage}/` (testcontainers Postgres) | `src/tests/integration/fd/device/` (integration_test) | - |
| E2E | `src/tests/e2e/` (sandbox Compose 기동 후 API 시나리오) | 같음 (App 흐름은 integration_test 연결) | - |
| Suite 구성 | `src/tests/suites/` : `ebr`, `abr`, `ia`, `fd`, `smoke`, `regression`, `integration`, `full` | | TEST.md 8절 |

- Suite Tag : pytest marker(`@pytest.mark.ebr` 등), Flutter `tags`(`dart_test.yaml`)로 같은 이름을 쓴다.
- 테스트 이름에 Feature ID를 넣는다 (dev.md 8절). 상세 Tooling은 테스트 설계(TASK-00000013, `docs/test/tooling.md`).

## 5. Package / Namespace 명명 규칙

| 대상 | 규칙 | 예 |
|---|---|---|
| Python Package | `bapsimlog` (D-01), Module 폴더 snake_case | `bapsimlog.application.meal.save_meal_record` |
| Python Class·함수 | Class PascalCase, 함수 snake_case. 이름은 GLOSSARY 영문 용어 | `MealRecord`, `RecognitionResult`, `save_meal_record` |
| Use Case | 동사 + 대상 (Command), `Get…`(Query) | `SaveMealRecord`, `GetDailyIntake` |
| Port | 역할 + `Port` / Repository는 `…Repository` | `FoodRecognitionPort`, `MealRecordRepository` |
| Gateway | 기술 + 역할 + `Gateway` | `SqlMealRecordRepository`, `AnthropicFoodRecognitionGateway`, `FakeFoodRecognitionGateway` |
| Dart Package | `bapsimlog` (pubspec `name`), 파일 snake_case | `lib/application/meal/save_meal_record.dart` |
| App ID | Android applicationId / iOS Bundle ID는 `bapsimlog`를 포함한 역도메인 (Domain 확정 후, WA-56) | - |
| Container Image | `bapsimlog-backend:{APP_VERSION}` | - |
| Compose 서비스 | `edge`, `api`, `worker`, `db`, `migrate` | - |
| Database Schema | Module 이름 + `platform` | `meal`, `quota` |
| API 경로 | `/api/v1/{kebab-case 복수 Resource}` | `/api/v1/meal-records` |

## 6. 표준 명령 정의 위치

| 명령 | backend (`src/backend/pyproject.toml`의 Script, uv 실행) | mobile (`src/mobile/` — Makefile 대신 `tool/` Dart Script) | 전체 (`src/tests/suites/run.ps1` / `run.sh`) |
|---|---|---|---|
| `build` | `uv build` → `src/.build/{os}-{arch}/backend/` | `flutter build appbundle` / `flutter build ipa` (macOS) | `src/deploy/build-package.ps1` (Release Package) |
| `lint` | `ruff check`, `ruff format --check`, `mypy`, `lint-imports` | `flutter analyze` | 둘 다 실행 |
| `test:ebr` / `test:abr` / `test:ia` | `pytest -m ebr` 등 | `flutter test --tags ebr` 등 | Suite별 실행 |
| `test:fd` / `test:integration` | `pytest src/tests/integration` (testcontainers) | `flutter test integration_test` | - |
| `test:regression` | - | - | `env.sandbox`로 sandbox Compose 기동 → lint + 모든 Suite (NFR-MAIN-006) |
| `start` | `uvicorn bapsimlog.main.api:app` / `python -m bapsimlog.main.worker` | `flutter run --dart-define-from-file=...` | `docker compose -f src/deploy/compose.yaml -f src/deploy/compose.sandbox.yaml --env-file src/env.sandbox up` |

정확한 Script 파일 이름과 인자는 개발 환경 설계(TASK-00000014)·테스트 설계(TASK-00000013)에서 확정한다.

## 7. Git 관리

| 대상 | 규칙 |
|---|---|
| 제외 (`.gitignore`) | `src/env.*.local`, `src/.build/`, `src/dist/`, `.venv/`, `src/mobile/build/`, `.dart_tool/`, 서명 Key·Keystore (SEC-SECRET-001, 010) |
| 포함 | `uv.lock`, `pubspec.lock`, `openapi.json`, Migration Revision |
| 검사 | Commit 전 Secret 검사 (SEC-TEST-002, 도구는 TASK-00000013/14) |
