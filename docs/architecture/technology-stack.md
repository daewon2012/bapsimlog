# 밥심로그 Technology Stack (4단계)

- 작성 : TASK-00000007 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/architecture.md` 9절
- 버전 확인 : 2026-12-12에 공개 Registry(PyPI, pub.dev, Docker Hub)에서 존재를 확인한 버전이다. Flutter Package는 **Dart 3.8 / Flutter 3.32.0 SDK 제약을 만족하는 버전**으로 골랐다 (TC-01). 의존성 충돌로 Patch·Minor 조정이 필요하면 개발 환경 설계(TASK-00000014)에서 Lock 파일(`uv.lock`, `pubspec.lock`)로 확정하고 이 문서를 갱신한다 (Major 변경은 새 ADR).
- 원칙 : 같은 문제에는 같은 기술. 개발자 경험(Flutter, Python, FastAPI, PostgreSQL — PLAN/Flutter_사양.md)과 1인 운영(BC-03)을 우선한다.

## 1. Server System (backend)

| 분류 | 선택 | 정확한 버전 | 대안 | 선택 근거 | ADR |
|---|---|---|---|---|---|
| 언어 / Runtime | Python (CPython) | 3.14.11 (Image `python:3.14.11-slim-trixie`) | Python 3.15.3 (출시 직후), Go, Kotlin | 개발자 경험, 3.14는 출시 1년 이상으로 Library 지원 안정, `uuid.uuid7()` 표준 제공. 3.15는 Library 호환 확인 전 | ADR-002 |
| Package·환경 관리 | uv | 0.13.14 | pip + venv, Poetry | Lock 파일로 재현 가능한 Build, 빠른 설치 | ADR-002 |
| Web Framework | FastAPI | 0.167.0 | Django, Litestar, Flask | 개발자 경험, 비동기 I/O(외부 AI 15초 대기 중 다른 요청 처리, QA-001), OpenAPI 자동 생성(API 계약) | ADR-002 |
| ASGI Server | Uvicorn | 0.56.0 | Hypercorn, Granian | FastAPI 표준 조합 | ADR-002 |
| Validation / DTO | Pydantic | 2.14.4 | attrs + 수동 검증 | FastAPI 기본, IA의 입력 형식 검증 | ADR-002 |
| 설정 Loader | pydantic-settings | 2.16.4 | python-dotenv 수동 | 필수 설정 검증·형 변환을 기동 시 수행 | ADR-002 |
| Database | PostgreSQL | 18.7 (Image `postgres:18.7-trixie`) | PostgreSQL 17.12, 19.0 (출시 직후) | TC-05 확정. 18은 출시 1년 이상 안정 Major, 지원 기간 2030년까지 | ADR-003 |
| Data Access | SQLAlchemy (asyncio) | 2.1.10 | SQLModel, asyncpg 직접 SQL | Unit of Work·조건부 UPDATE·`FOR UPDATE SKIP LOCKED` 표현, 개발자 경험(REF-02) | ADR-003 |
| Database Driver | psycopg (binary) | 3.3.10 | asyncpg 0.x | SQLAlchemy 공식 지원, 동기·비동기 모두 지원(Alembic 공용) | ADR-003 |
| Migration | Alembic | 1.20.1 | Flyway, 수동 SQL | SQLAlchemy 표준, 버전 순서 관리(NFR-MAIN-004) | ADR-003 |
| HTTP Client | httpx | 0.29.0 | aiohttp | 비동기, Timeout 설정, Test Mock 용이 (SNS JWKS·연결 해제) | ADR-002 |
| AI Food Recognition 기본 Adapter | Anthropic Python SDK (`anthropic`) | 2.20.0, 기본 모델 ID `claude-opus-5-5` (설정값 `AI_MODEL`) | OpenAI API, Google Gemini API, 다른 Claude 모델(`claude-sonnet-5-5`, `claude-haiku-5-5`) | Vision + 구조화 출력, API 데이터 학습 미사용 약관 확인 대상(WA-54). Port 뒤 교체 가능(QA-012). 비용·모델 최종 선택은 사용자 (Q-54) | ADR-010 |
| JWT 검증 (SNS ID Token) | PyJWT (+ cryptography) | 2.15.1 (+ 51.0.1) | Authlib, python-jose | OIDC ID Token 서명(JWKS)·`aud`·`iss`·`exp`·`nonce` 검증에 충분하고 단순 | ADR-006 |
| 비밀번호 Hash | argon2-cffi (Argon2id) | 25.1.0 | bcrypt, scrypt | 적응형 Hash (SEC-AUTHN-007). 비용 값은 TASK-00000009 | ADR-006 |
| 이미지 처리 | Pillow | 13.0.0 | pyvips | JPEG Decode 검증(손상 판정), EXIF 등 메타데이터 제거 재인코딩 (SEC-FILE-001, 002) | ADR-007 |
| Multipart 처리 | python-multipart | 0.0.34 | - | FastAPI 파일 업로드 필수 의존성 | ADR-002 |
| Web 안내 페이지 Template | Jinja2 | 3.1.6 | 별도 SPA | 최소 HTML, 자동 Escape (SEC-APP-003) | ADR-016 |
| 메일 발송 Client | aiosmtplib | 5.1.3 | 제공자별 HTTP SDK | 제공자 독립(SMTP 표준), 제공자 교체 시 설정만 변경 | ADR-012 |
| Logging | structlog (JSON 출력) | 26.1.0 | 표준 logging + json formatter | 구조화 Log, Context(Correlation ID) 결합, Masking Processor | ADR-017 |
| Cache | 사용 안 함 | - | Redis | 규모(WA-34)에서 Database 조회로 QA-002 충족 가능. 집계는 조회 시 계산(NFR-INTEG-001). JWKS·설정은 Process Memory | ADR-001 |
| Message Broker | 사용 안 함 | - | Redis + Celery, RabbitMQ | 배경 작업은 Postgres Job Table + worker로 충분 (REF-07) | ADR-013 |
| Object / File Storage | Host 파일 Volume (Docker Volume Mount) | - (Postgres와 같은 Host Disk) | MinIO(S3 호환), 외부 Object Storage | 1인 운영·단일 Host에서 구성 요소 최소. `MealPhotoStoragePort`로 교체 경로 유지 (WA-16) | ADR-007 |
| Lint / Format | Ruff | 0.17.7 | flake8 + black | 하나의 도구로 Lint·Format | ADR-018 |
| Type 검사 | mypy | 2.4.1 | pyright | 계층 간 타입 계약 확인 | ADR-018 |
| 계층 의존성 검사 | import-linter | 2.17 | 직접 작성 Architecture Test | EBR → 외부 의존 금지 등 Contract 자동 검사 (dev.md 4.3절) | ADR-018 |
| Test Framework | pytest, pytest-asyncio, pytest-cov | 9.2.0, 1.5.0, 7.1.0 | unittest | Python 표준 관례, Suite Tag(marker) 지원 (TEST.md 8절) | ADR-018 |
| Integration Test 환경 | testcontainers (Postgres) | 4.15.0 | 공유 Test Database | env.sandbox에서 실제 Postgres로 Gateway·Transaction 검증 | ADR-018 |

## 2. Mobile App (S1 App)

| 분류 | 선택 | 정확한 버전 | 대안 | 선택 근거 | ADR |
|---|---|---|---|---|---|
| Framework / 언어 | Flutter / Dart | 3.32.0 / 3.8.0 (Flutter 3.32.0 동봉) | - | TC-01 확정 | ADR-004 |
| Android 대상 | compile/target SDK 36, min SDK는 Flutter 3.32.0 기본값 | - | - | WA-03 | ADR-004 |
| iOS 대상 | Deployment Target 15.0 | - | - | WA-03 | ADR-004 |
| 상태 관리 | flutter_riverpod (Code 생성 미사용) | 3.5.0 | Bloc, Provider | 개발자 추천(REF-03), Test에서 Provider Override로 Fake 주입. Generator를 쓰지 않아 Build 의존성 축소 | ADR-004 |
| 화면 이동 | go_router | 18.2.0 | Navigator 2.0 직접, auto_route | Deep Link(Email Link) 경로 처리, 로그인 Redirect | ADR-004 |
| HTTP Client | dio | 5.11.1 | http | Interceptor(Credential·갱신 단일화·App 버전 Header), Timeout, Multipart | ADR-004 |
| DTO·불변 Model | freezed / freezed_annotation, json_serializable, build_runner | 3.2.5 / 3.1.0, 6.15.2, 2.17.1 | 수동 작성 | DTO·View State 불변성, JSON 변환 | ADR-004 |
| Login Session 보관 | flutter_secure_storage | 11.2.0 | shared_preferences(금지) | Android Keystore / iOS Keychain (SEC-DEVICE-001) | ADR-004 |
| 촬영 | camera | 0.12.2 | image_picker 카메라 모드 | S1 Camera-first 화면(촬영 중심 UI) | ADR-004 |
| 앨범 선택 | image_picker | 1.2.4 | photo_manager | Android Photo Picker / iOS PHPicker 사용, 전체 사진 권한 불필요 (SEC-DEVICE-004) | ADR-004 |
| 이미지 변환 | flutter_image_compress | 2.5.1 | image(순수 Dart) | HEIC·PNG → JPEG, 긴 변 1,600px, Native 처리로 빠름 (WA-36) | ADR-004 |
| SNS 로그인 | google_sign_in, sign_in_with_apple, kakao_flutter_sdk_user | 7.2.0, 8.2.0, 2.1.0 | Firebase Auth | 각 Provider 공식·표준 Plugin으로 ID Token(nonce 포함) 획득 → Server 검증 | ADR-006 |
| Deep Link | app_links | 7.2.2 | uni_links(중단) | Android App Links / iOS Universal Links로 Email Link 수신 (SEC-DEVICE-005) | ADR-004 |
| 차트 / 달력 | fl_chart, table_calendar | 1.3.2, 3.3.0 | syncfusion | 월간 추이·Macro 균형·식사 기록 달력 (WA-07), 무료 License | ADR-004 |
| 지역화 | flutter_localizations(SDK) + intl, gen-l10n(ARB) | SDK 동봉 + 0.20.3 | easy_localization | 한국어 1차, 문자열 리소스 분리 (NFR-L10N-001, 002) | ADR-004 |
| App 정보 | package_info_plus | 9.0.1 | - | `X-App-Version` Header 값 | ADR-004 |
| UUID | uuid | 4.7.0 | - | `Idempotency-Key` 생성 (v4 / v7) | ADR-004 |
| 로컬 Database | 사용 안 함 | - | Drift(SQLite) (REF-04) | Offline·Guest 미제공 (WA-05), 저장 전 결과 기기 보관 안 함 (WA-24) | ADR-004 |
| Mobile 오류 수집 | 사용 안 함 | - | Firebase Crashlytics, Sentry | NFR-OBS-006 Could, 외부 수집 서비스 연동 대상 아님 | ADR-017 |
| Lint | flutter_lints | 6.0.0 | very_good_analysis | Flutter 표준 | ADR-018 |
| Test | flutter_test(SDK), integration_test(SDK), mocktail | SDK 동봉, 1.0.5 | mockito(Code 생성) | Flutter 관례 위치 `test/`, Code 생성 없는 Mock | ADR-018 |

## 3. Infrastructure

| 분류 | 선택 | 정확한 버전 | 대안 | 선택 근거 | ADR |
|---|---|---|---|---|---|
| Host OS | Ubuntu | 24.04 LTS (Test·Stage 확정, Pub 가정 WA-17) | - | ENV-02, 03 | ADR-014 |
| CPU Architecture | linux/amd64 (가정) | - | linux/arm64 | Host CPU 정보 없음 → 가정, `IMAGE_PLATFORM`으로 설정 (Q-53) | ADR-014 |
| Container Runtime | Docker Engine | Host 29.4.2 / 개발 PC 29.8.1 | Podman | ENV 확정 | ADR-014 |
| Orchestration | Docker Compose (v1 문법 호환) | Host 1.29.2 / 개발 PC 5.5.1 | Kubernetes, Swarm | TC-04, WA-04 | ADR-014 |
| Reverse Proxy / TLS | Caddy | 2.11.9 (Image `caddy:2.11.9-alpine`) | nginx 1.30.9 + certbot | 자동 인증서 발급·갱신(ACME, SEC-SECRET-009), 요청 크기 제한·보안 Header·HTTP→HTTPS 전환 내장, 설정 단순 | ADR-011 |
| 개발용 메일 수신 | Mailpit | v1.35.0 (Image `axllent/mailpit:v1.35.0`) | MailHog(중단) | env.sandbox 전용. 실제 메일을 보내지 않고 Email Link 흐름 회귀 테스트 | ADR-012 |
| 메일 발송 서비스 | 외부 Transactional 메일 서비스 (SMTP Submission) | 제공자 TBD (Q-55) | 자체 Postfix | 발송 평판·SPF/DKIM 관리 부담 최소 | ADR-012 |
| Logging Stack | Container stdout JSON + Docker `json-file` Log Driver 회전 | Docker 내장 | Loki·Grafana, ELK | 1인 운영, 규모 작음. 수집 Stack 도입은 운영 설계에서 재검토 | ADR-017 |
| Monitoring | Health Check Endpoint + 운영 Script 점검 | - | Prometheus·Grafana | NFR-OBS-005 Could. 운영 설계(TASK-00000012)에서 Alert 방식 결정 | ADR-017 |
| CI/CD | 개발 PC Script (`src/deploy/build-package.ps1`, `release` 등) | PowerShell 7 / Bash | GitHub Actions | TC-06, AGENTS.md. 외부 CI 미사용 | ADR-014 |
| Backup 도구 | `pg_dump`(Postgres 18.7 동봉) + 암호화 | 18.7 | pgBackRest | 상세는 운영 설계(TASK-00000012) | - |

## 4. 사용하지 않는 기술과 이유

| 기술 | 이유 |
|---|---|
| Supabase / Firebase (Auth, DB, Storage) (REF-05) | Postgres 자체 운영 확정(TC-05), Docker 단일 Host 배포(TC-03), 인증 정책(SEC-SESS-*)과 Account Deletion을 직접 통제, 국외 이전·처리위탁 대상 최소화 |
| Kubernetes, Microservice, Redis, Celery (REF-07) | 단일 Host·소규모(WA-34), 1인 운영 |
| RevenueCat·인앱 결제 | 결제 Out of Scope (D-04) |
| Mobile 로컬 Database (Drift) | WA-05, WA-24 |
| 별도 Web Frontend Framework | Web 안내 페이지는 Server 렌더링 최소 HTML (ADR-016) |

## 5. 버전 관리 규칙

- 모든 Python 의존성은 `src/backend/pyproject.toml` + `uv.lock`, Flutter는 `src/mobile/pubspec.yaml` + `pubspec.lock`으로 고정한다.
- Container Image는 Tag + Digest로 고정하는 것을 원칙으로 한다 (Digest 기록은 배포 설계 TASK-00000011).
- 보안 갱신(Patch)은 회귀 테스트 통과 후 반영하고, Major 변경은 새 ADR로 남긴다 (SEC-OPS-003).
