# FD — backend (Server System)

- 작성 : TASK-00000008 (2026-12-12)
- 입력 : [technology-stack.md](../../architecture/technology-stack.md), [adr.md](../../architecture/adr.md), [deployment-architecture.md](../../architecture/deployment-architecture.md), [non-functional-requirements.md](../../requirements/non-functional-requirements.md)
- FD는 IA가 연결되는 실제 외부 요소의 **필요 능력과 제약**을 정의한다. 기술은 technology-stack.md에서 확정된 것만 적고, 미정은 [open-questions.md](../open-questions.md)·Architecture Q로 둔다.
- 모든 backend FD에 공통인 Web Server·Runtime·Database 연결·Log·Job 실행은 공통 기반(CF)이 제공한다 (2절 표). 아래 Domain FD는 그 위의 Module별 외부 요소다.

## 1. Domain FD

| 항목 | FD-IDENTITY-001 SNS Identity Provider | FD-IDENTITY-002 메일 발송 (SMTP) | FD-IDENTITY-003 Web 안내 페이지 · App Link 연결 파일 |
|---|---|---|---|
| Layer / Type | FD / External System (인증 Provider) | FD / Messaging (Email) | FD / UI (Server 렌더링 HTML) + Web 정적 파일 |
| Application / Module | backend / identity | backend / identity | backend / identity |
| Connected IA | IA-IDENTITY-014, 016 | IA-IDENTITY-019 | IA-IDENTITY-006, 020, 021 |
| Required Capabilities | ① Google·Apple·Kakao OIDC 공개 Key(JWKS) 조회 ② ID Token 서명·`iss`·`aud`·`exp`·`nonce` 검증 ③ 연결 해제 : Kakao 사용자 연결 끊기(Admin Key), Apple Token revoke(authorization code → Token 교환), Google Token revoke | ① SMTP Submission(STARTTLS 또는 TLS)으로 Transactional 메일 발송 ② 발신 Domain SPF·DKIM·DMARC ③ 한국어 UTF-8 본문 | ① 한국어 HTML Form(Email 인증 완료, 새 비밀번호, Web 계정 삭제 요청(Email 로그인·SNS 선택·삭제 확인, WA-62), 약관) ② CSRF Token ③ `/.well-known/assetlinks.json`·`apple-app-site-association` 제공 (App Links / Universal Links 검증) |
| Constraints | 외부 호출 Timeout : JWKS 5초, 연결 해제 10초. JWKS는 Process Memory Cache. Client ID·Admin Key·Apple Key는 비밀 값(CF-01, 문서·Log 금지) | 발송 Timeout 10초, 발송 실패 시 재시도 없음(사용자가 재발송). Link 값 Log 금지 | 외부 Script·CDN 없음, 자동 Escape, `no-store`, `Referrer-Policy: no-referrer`, CSP |
| Platforms | Server (Linux Container) | Server | Server (Browser는 iOS Safari·Android Chrome 최신) |
| Technology | PyJWT 2.15.1 + cryptography, httpx 0.29.0 (ADR-006). Kakao·Apple·Google 연결 해제 API | aiosmtplib 5.1.3, 외부 Transactional 메일 서비스(제공자 TBD — Architecture Q-55), 개발 Mailpit v1.35.0 (ADR-012) | Jinja2 3.1.6 (ADR-016), Caddy가 HTTPS 종단 (ADR-011) |
| NFR | 외부 장애 시 503 + 재시도 안내 (FR-COM-002) | 메일 도착 지연은 제공자 의존 | 접근성 기본(Label·대비) |
| Related Requirements | FR-AUTH-001 ~ 003, FR-USER-005 | FR-AUTH-005 ~ 007, 010 | FR-AUTH-006, 011, 012, FR-USER-003 |
| Priority | Must | Must | Must |
| Acceptance Criteria | ① JWKS 조회 실패 → 503, Login Session 없음. ② Kakao 해제 실패 → Cleanup Task 생성 | ① Mailpit에서 Link 흐름 회귀 테스트 통과 | ① Android·iOS 연결 파일 검증 통과 (배포 후) |

| 항목 | FD-IDENTITY-004 비밀번호 Hash | FD-IDENTITY-005 identity 저장소 | FD-PROFILE-001 profile 저장소 |
|---|---|---|---|
| Layer / Type | FD / External Library (암호) | FD / Persistence | FD / Persistence |
| Application / Module | backend / identity | backend / identity | backend / profile |
| Connected IA | IA-IDENTITY-017 | IA-IDENTITY-008 ~ 013, 015, 018 | IA-PROFILE-003, IA-INTAKE-004 |
| Required Capabilities | Argon2id Hash·검증·Rehash 판정, 같은 비용의 가짜 검증 | ① Login Method·정규화 Email 유일 제약 ② 조건부 UPDATE(Email Link·재인증 결과·Ticket 1회 사용) ③ 행 잠금(갱신 Credential) ④ Keyed Hash 값으로 조회 Index ⑤ 만료 기준 대량 삭제 | Account당 1행 + 날짜별 변경 이력, 행 잠금 |
| Constraints | 비용 Parameter는 TASK-00000009 (SEC-AUTHN-007). 검증 시간 목표 수백 ms 이하 | Credential 원문 저장 금지(Hash만), SNS 연결 해제 값 저장 금지 | - |
| Platforms | Server | Server | Server |
| Technology | argon2-cffi 25.1.0 (ADR-006) | PostgreSQL 18.7 + SQLAlchemy 2.1.10 + psycopg 3.3.10, Alembic 1.20.1 (ADR-003). Table 설계는 TASK-00000010 | 같음 |
| Related Requirements | FR-AUTH-005, 008, 011 | FR-AUTH 전체, FR-USER-003 ~ 006 | FR-USER-001, 002 |
| Priority | Must | Must | Must |
| Acceptance Criteria | Parameter 변경 후 로그인 시 Rehash | testcontainers Postgres에서 동시 갱신 1건만 성공 | 같은 날 2회 변경 → 1건 |

| 항목 | FD-MEAL-001 meal 저장소 | FD-MEAL-002 Meal Photo 파일 Volume | FD-MEAL-003 이미지 처리 | FD-MEAL-004 AI Food Recognition Service |
|---|---|---|---|---|
| Layer / Type | FD / Persistence | FD / Persistence (File System) | FD / External Library | FD / External System |
| Application / Module | backend / meal | backend / meal | backend / meal | backend / meal |
| Connected IA | IA-MEAL-005, 006, 007, 011, IA-INTAKE-003 | IA-MEAL-008 | IA-MEAL-009 | IA-MEAL-010 |
| Required Capabilities | ① Meal Record 저장 Transaction 안에서 Meal Record 생성 + Meal Photo 조건부 연결 + Draft `SAVED` (ADR-008) ② `sourceDraftId` 유일 ③ version 조건부 UPDATE·DELETE ④ `FOR UPDATE SKIP LOCKED` 정리 조회 ⑤ (Account, Meal Date) 조회 Index | ① 임시 이름 → fsync → Rename 원자 기록 ② Web 공개 경로 밖 ③ api·worker Container 공유 Mount ④ Backup 대상 | ① JPEG Magic Byte 판별·Decode ② 방향 보정·긴 변 1,600px 축소 ③ EXIF·GPS 등 메타데이터 제거 재인코딩 ④ Decompression Bomb 제한(최대 픽셀 수) | ① 이미지 + 텍스트 입력 Vision 추정 ② JSON Schema 구조화 출력 ③ 입력 데이터 학습 미사용 약관 |
| Constraints | 저장 Transaction에서 외부 호출 금지 | 디스크 용량 감시(운영 설계), 경로 Traversal 불가 | 처리 시간 상한, 메모리 상한 | P95 ≤ 15초(QA-001), 시도당 Timeout 15초 + 재시도 1회, 전체 30초. API Key 비밀 값. 개인 식별 정보 미전송(SEC-DATA-005). 비용 상한 = 전체 하루 AI 호출 상한(FD-QUOTA-001) |
| Platforms | Server | Server (Host Disk) | Server | Server → 외부 API (HTTPS) |
| Technology | PostgreSQL 18.7 + SQLAlchemy (ADR-003, ADR-008) | Host 파일 Volume (Docker Volume Mount) (ADR-007) | Pillow 13.0.0 (ADR-007), python-multipart 0.0.34 | Anthropic Python SDK 2.20.0, 모델 설정값 `AI_MODEL` (ADR-010, Proposed — 기본 제공자·모델 확정은 Architecture Q-54). 테스트·sandbox는 Fake Gateway |
| Related Requirements | FR-MEAL-015 ~ 019 | FR-MEAL-001, 002, 017, 019 | FR-MEAL-004 | FR-MEAL-005 ~ 011, 018 |
| Priority | Must | Must | Must | Must |
| Acceptance Criteria | 저장 중 Process 종료 → Meal Record·사진 연결 둘 다 없음 | Rename 전 종료 → 임시 파일만 남고 정리됨 | EXIF GPS 포함 사진 → 저장 파일에 GPS 없음 | Fake·실제 Gateway가 같은 계약 테스트 통과 |

| 항목 | FD-QUOTA-001 quota 저장소 | FD-INTAKE-001 intake 조회 모델 |
|---|---|---|
| Layer / Type | FD / Persistence | FD / Persistence (Read) |
| Application / Module | backend / quota | backend / intake |
| Connected IA | IA-QUOTA-004, 005 | IA-INTAKE-003, 004 |
| Required Capabilities | ① 조건부 증가 UPDATE(`used + reserved < limit`) 원자성 ② (Account, Idempotency Key) 유일 ③ 만료 예약 회수 조회 | (Account, Meal Date) 범위 조회, Goal 이력 날짜 조회. 월 31일 범위 조회 P95 ≤ 1초(QA-002) |
| Constraints | Database 외 Cache 없음 (ADR-001) | 집계는 조회 시 계산, 별도 집계 Table 없음 (NFR-INTEG-001) |
| Platforms | Server | Server |
| Technology | PostgreSQL 18.7 (ADR-003, ADR-009) | PostgreSQL 18.7 (ADR-003) |
| Related Requirements | FR-MEAL-012 | FR-INTAKE-001 ~ 013 |
| Priority | Must | Must |
| Acceptance Criteria | 동시 31요청(Limit 30) → 30건만 예약 | 월 100건 Meal Record 조회 1초 이내 |

| 항목 | FD-IDENTITY-006 SNS Web 로그인 (Authorization Code, WA-62) |
|---|---|
| Layer / Type | FD / External System (인증 Provider, Web) |
| Application / Module | backend / identity |
| Connected IA | IA-IDENTITY-023 (검증은 IA-IDENTITY-016 공용) |
| Required Capabilities | ① Google·Kakao·Apple의 Web용 OIDC Authorization Code 흐름(인가 주소, code → Token 교환) ② ID Token에 nonce 포함 ③ 연결 해제에 쓸 Token 획득 (Google access token, Kakao access token, Apple refresh token) ④ Apple `form_post` Callback |
| Constraints | Web Client ID·Client Secret·Apple Services ID·Key는 비밀 값(CF-01, 문서·Log 금지). Redirect URI는 provider Console에 등록한 고정 주소만. 교환 Timeout 10초. 받은 Token은 최대 5분 암호화 보관 후 폐기(SEC-PRIV-007) |
| Platforms | Server → provider (HTTPS), Browser(iOS Safari·Android Chrome·Desktop) |
| Technology | httpx 0.29.0, PyJWT 2.15.1 (ADR-006). provider Web 설정(Google OAuth Web Client, Kakao REST Key·Redirect, Apple Services ID `SNS_APPLE_SERVICE_ID`) |
| Related Requirements | FR-USER-003, FR-USER-005 (WA-62) |
| Priority | Must |
| Acceptance Criteria | ① 3개 provider Web 로그인으로 본인 확인 성공 (Stage). ② Redirect URI 불일치 요청은 provider가 거부 |

## 2. 공통 FD (공통 기반 기능이 담당)

| 외부 요소 | 담당 CF / 기능 번호 | 사용 IA | 기술 (ADR) |
|---|---|---|---|
| HTTP Server · ASGI | CF-03, CF-05 / 10-03 | 모든 Controller | FastAPI 0.167.0, Uvicorn 0.56.0, Pydantic 2.14.4 (ADR-002) |
| HTTPS 진입점 (TLS, 요청 크기, 보안 Header, Rate Limit 1차) | CF-12 / 10-10 | 모든 Inbound | Caddy 2.11.9 (ADR-011) |
| 설정·비밀 값 | CF-01 / 10-01 | 모든 Gateway | pydantic-settings 2.16.4, `env.*.local` (Repository 밖) |
| Log | CF-02 / 10-02 | 전체 | structlog 26.1.0, Docker json-file (ADR-017) |
| Audit 저장 | CF-09 / 10-07 | ABR Audit 기록 | PostgreSQL Audit Table (ADR-017) |
| Transaction · Clock · ID | CF-06, CF-07 / 10-05 | Repository Gateway | SQLAlchemy UoW, UUIDv7 (ADR-015) |
| Background Job · Scheduler | CF-11 / 10-09 | 각 Job Handler | Postgres Job Table + worker (ADR-013) |
| Health Check | CF-08 / 10-06 | `GET /health`, FD-OPS-002 확인 | FastAPI Endpoint (ADR-017) |
