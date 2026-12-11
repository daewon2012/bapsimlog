# 테스트 환경 (env · Database · Fake · Fixture · 외부 의존 대체)

- 작성 : TASK-00000013 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/TEST.md` 6절, 9절, 14절
- 관련 : [deployment-architecture.md](../architecture/deployment-architecture.md) 1절, [common-foundation.md](../architecture/common-foundation.md) 1·7절, ADR-010, ADR-012, [dependencies.md](../features/dependencies.md) 2절(Port 목록), [verification.md](../deploy/verification.md), AGENTS.md "실행에 필요한 정보"
- Host는 역할 이름(Test Host / Stage Host / Pub Host)으로만 적는다. 주소·계정·Secret 값은 문서에 적지 않는다.

## 1. 환경별 테스트 범위

| 환경 | 위치 | env 파일 | 테스트에서의 사용 | 실행 주체 | 외부 의존 |
|---|---|---|---|---|---|
| sandbox | 개발 PC (Docker) | `env.sandbox` | 모든 자동 Suite (smoke ~ full, security, perf, device) | Agent (사용자도 가능) | **모두 대체** : AI = Fake Adapter, SNS = Fake 서버, Mail = Mailpit, Storage = 임시 디렉터리 / Volume |
| test | Test Host (설치본) | `env.test` + `env.test.local` | `deployed`, `ai-live`, Platform·실제 기기 확인의 API 대상 | Agent·사용자 | 실제 AI·SNS·Mail (Test 계정·Test App), Test 데이터만 |
| stage | Stage Host | `env.stage` | **테스트 Suite 실행 금지** (TEST.md 9절). 사용자가 장기 안정성 부하 Script만 실행 (stability-test.md) | 사용자 | `AI_PROVIDER=fake` 권장 (비용) |
| pub | Pub Host | `env.pub` | **테스트 Suite 실행 금지**. 배포 후 확인(verification.md V-09, 조회 위주)은 사용자 수동 | 사용자 | 실제 |

- Runner(`run.ps1`·`run.sh`)는 `env.stage`, `env.pub`, `*.local`을 `-Env`로 받으면 종료 코드 5로 거부한다. Agent는 env.stage·env.pub 파일을 읽지 않는다.

## 2. env.sandbox (Agent 회귀·통합·E2E)

### 2.1 Secret 없는 sandbox 실행

env.sandbox에는 Secret을 넣지 않고 `env.sandbox.local`도 만들지 않는다 (AGENTS.md). sandbox에 필요한 Secret 성격의 값(DB 비밀번호, `SESSION_HASH_KEY`, `LINK_HASH_KEY`, `UNLINK_VALUE_ENCRYPTION_KEY` 등)은 **Runner가 실행마다 무작위로 만들어** 임시 파일(`src/tests/reports/.run/<run-id>/sandbox.secrets.env`, git 제외)로 Compose·testcontainers에 넘기고, 실행이 끝나면 지운다. 값은 출력하지 않는다 (CTRL-SECRET-005).

### 2.2 env.sandbox에 추가할 [Application] Key (공통 기능 10-01·테스트 기반 TASK)

| Key | sandbox 값 (예) | 용도 |
|---|---|---|
| `AI_PROVIDER` | `fake` | 결정적 Fake AI (ADR-010). 자동 실행에서 실제 AI 호출·비용 0 |
| `AI_FAKE_LATENCY_MS` | `0` (perf에서 변경) | Fake 응답 지연 모의 (성능 측정용) |
| `RECOGNITION_DAILY_LIMIT` | `30` (E2E 한도 시나리오는 Override `3`) | WA-14 |
| `AI_DAILY_CALL_CAP` | `0` | WA-38 |
| `SMTP_HOST` / `SMTP_PORT` / `MAIL_FROM` | `mailpit` / `1025` / 가짜 발신 주소 | Mailpit 수신 (ADR-012) |
| `SNS_GOOGLE_JWKS_URL`, `SNS_APPLE_JWKS_URL`, `SNS_KAKAO_JWKS_URL`, 연결 해제·Token Endpoint 주소 | `http://fake-sns:8090/...` | Fake SNS 서버 (CTRL-NET-010 : 외부 주소는 설정값만) |
| `SNS_GOOGLE_CLIENT_IDS`, `SNS_APPLE_SERVICE_ID`, `SNS_KAKAO_APP_KEY_PUBLIC` | 가짜 Test 값 | ID Token `aud` 검증 |
| `MIN_SUPPORTED_APP_VERSION` | `1.0.0` | 426 E2E |
| `EXTERNAL_SEND_DISABLED` (CTRL-DATA-010 외부 발송 차단 Flag, 이름은 10-01 확정) | `false` | Flag 동작은 Unit으로 검증 |

- 정확한 Key 이름은 공통 기능 10-01(Configuration)이 확정하고 env.example에 설명을 추가한다. 이 표와 다르면 그 TASK가 이 문서를 고친다.
- `APP_ENV=pub` + `AI_PROVIDER=fake` 조합은 **기동 실패**여야 한다 (CTRL-APP-020 검증 항목으로 추가, Unit).

### 2.3 sandbox Compose (테스트 기반 구축 TASK가 `src/deploy/compose.sandbox.yaml` 작성)

| 서비스 | Image | 역할 | 게시 |
|---|---|---|---|
| `edge`, `api`, `worker`, `db` | 운영과 같은 정의 (`compose.yaml`) + Image Tag `bapsimlog-backend:sandbox` (개발 PC Build) | 실제 실행 구성 그대로 E2E | edge만 `127.0.0.1:8080` (env.sandbox) |
| `migrate` | 같은 Image | E2E 시작 시 `upgrade head` | 없음 |
| `mailpit` | `axllent/mailpit:v1.35.0` | SMTP 수신 + HTTP API로 Link 추출 | `127.0.0.1:8025` (API·UI), SMTP는 내부만 |
| `fake-sns` | 작은 Python 서버 (`src/tests/fakes/servers/fake_sns/`, Python 표준 Library만) | JWKS, Web Authorization Code Token 교환, 연결 해제 Endpoint(호출 기록·실패 Mode) | 내부만 + 테스트 Harness용 `127.0.0.1:8090` |

- Compose v1 호환 문법만 쓴다 (WA-04, deployment-architecture.md 4.1절). `profiles` 대신 Override 파일.
- 운영 `compose.yaml`의 보안 설정(비 Root, `read_only`, `cap_drop`, Network 분리)을 sandbox에서도 유지해 E2E가 실제 구성을 검증한다 (CTRL-NET-002, 011).

## 3. 테스트 Database

| 계층 | Database | 격리 방식 |
|---|---|---|
| EBR / ABR / IA Unit | 없음 (In-Memory Fake Repository) | 테스트마다 새 Fake |
| FD Integration (`fd`) | testcontainers `postgres:18.7-trixie` (운영과 같은 Image), Test Session당 Container 1개 | 시작 시 `db` 초기화 Script와 같은 방식으로 `migration_owner`·`app_rw`(·`ops_readonly`) Role 생성 → Alembic `upgrade head` → 테스트는 **`app_rw` 연결**로 실행(권한 테스트 의미 유지) → 테스트마다 `migration_owner`로 업무 Table `TRUNCATE ... CASCADE` |
| Migration (`fd`+`migration`) | 같은 Container의 별도 Database (테스트마다 `CREATE DATABASE`) | 빈 DB `upgrade head` → `downgrade base` → `upgrade head`, 직전 Release Schema에서 `upgrade head`, `autogenerate` 빈 Diff, Constraint 이름 대조 (migration-plan.md 3절) |
| E2E (`e2e`) | sandbox Compose `db` (Volume은 실행마다 새로) | Seed 후 테스트별 고유 Account (Email `e2e-{run}-{n}@example.test`) — 테스트 간 공유 데이터 없음 |
| perf | sandbox Compose `db` + 규모 Seed | 실행마다 새 Volume |
| Test Host | 운영 구성 Database (Test 데이터만) | 사전 생성 Test 계정, 테스트가 만든 데이터는 같은 테스트가 삭제 (이름 접두어 `e2e-`) |

- Docker가 없으면 `fd`·`e2e`는 실행 준비 실패(종료 코드 2)로 보고한다. 건너뛰기(Skip)로 숨기지 않는다.

## 4. Fake · Test Double

### 4.1 규칙 (TEST.md 6.1)

- Test Double은 **Port 경계에서만** 쓴다. EBR·ABR 내부 객체는 대체하지 않는다.
- 외부 Library(anthropic, httpx, PyJWT, aiosmtplib, dio, flutter_secure_storage)를 직접 Mock하지 않는다. Gateway로 감싼 뒤 Port를 Fake로 바꾼다.
- **Port를 정의하는 TASK가 그 Port의 Fake를 `src/tests/fakes/`에 함께 만든다.** Port 계약 테스트(`src/tests/contract/ia/{domain}/`)는 Fake와 실제 Gateway를 같은 테스트로 검증한다.
- Fake는 Port Protocol을 구현하고 mypy로 서명을 검사한다. Fake에 업무 규칙을 넣지 않는다 (저장·반환·기록만, 지정한 실패 Mode만).

### 4.2 backend Fake 목록 (`src/tests/fakes/backend/`)

| 대상 Port | Fake | 실패 Mode·기록 | Port 정의 기능 |
|---|---|---|---|
| `Clock`, `IdGenerator` | `FixedClock`(수동 진행 `advance()`), `SequenceIdGenerator`(UUIDv7 순번) | - | 10-05 |
| `UnitOfWork` | `InMemoryUnitOfWork` (Commit·Rollback 기록, 예외 시 변경 폐기) | Commit 실패 주입 | 10-05 |
| `EventPublisher`, `JobQueue` | `RecordingEventPublisher`, `InMemoryJobQueue` | 발행 목록 조회 | 10-09 |
| `AuditRecorder`, `AppLogger`, `ExternalCallRecorder` | `Recording*` (허용 Field만 받는 서명 그대로) | 기록 목록 + 금지 항목 검색 Helper | 10-02, 10-06, 10-07 |
| `RateLimitPort` | `InMemoryRateLimit` (FixedClock 연동) | 한도 도달 주입 | 10-10 |
| identity Repository 11종 (dependencies.md 2절) | `InMemory*Repository` (유일 제약·조건부 갱신을 같은 의미로 구현) | 충돌 주입 | 21-01 ~ 21-12 |
| `SnsTokenVerifierPort` | `FakeSnsTokenVerifier` (검증 결과를 미리 지정) | `INVALID_SNS_CREDENTIAL`, Provider 장애 | 21-01 |
| `SnsAccountUnlinkPort` | `FakeSnsAccountUnlink` (호출 기록, 받은 연결 해제 값 기록) | 성공 / 재시도 가능 / 영구 실패 (CTRL-AUTHZ-008) | 21-08 |
| `SnsAuthorizationCodePort` | `FakeSnsAuthorizationCode` | 교환 실패 | 21-11 |
| `PasswordHasherPort`, `PasswordDenyListPort` | `FakePasswordHasher`(빠른 결정적 Hash, Argon2 실제 검증은 FD 테스트), `InMemoryPasswordDenyList` | `needs_rehash` 지정 | 21-02 |
| `CredentialGeneratorPort` | `DeterministicCredentialGenerator` (순번 256bit 값) | - | 21-06 |
| `MailSenderPort` | `RecordingMailSender` (수신자·용도·Link만 기록) | `MAIL_SEND_FAILED` | 21-02 |
| `ConsentDocumentCatalogPort` | `StaticConsentDocumentCatalog` (버전 지정) | - | 21-10 |
| profile·meal·quota Repository, `QuotaPort`, intake Read Port | `InMemory*` | 동시 갱신 충돌 주입 | 22 ~ 25 |
| `MealPhotoStoragePort` | `InMemoryMealPhotoStorage` | 쓰기·삭제 실패 | 23-01 |
| `ImageProcessorPort` | `FakeImageProcessor` (입력별 결과 지정 : 정상·손상·형식 위장) | - | 23-01 |
| `FoodRecognitionPort` | `ScriptedFoodRecognition` (호출마다 결과 Queue : Food Item 목록 / FoodNotRecognized / 재시도 가능 오류 / 시간 초과 / Schema 위반) | 호출 입력 기록 (CTRL-DATA-003 검사) | 23-02 |

### 4.3 mobile Fake 목록 (`src/tests/fakes/mobile/`)

| 대상 Port | Fake |
|---|---|
| `AuthApiPort`, `ProfileApiPort`, `MealApiPort`, `IntakeApiPort` | `Fake*Api` (응답·API 오류 코드·`NetworkError`·Timeout 지정, 요청 기록) |
| `SnsSignInPort` | `FakeSnsSignIn` (취소·실패·성공 ID Token 문자열) — Platform별 Login Method 목록은 EBR 규칙으로 검증 (WA-27) |
| `SessionStorePort` | `InMemorySessionStore` (보안 저장 실제 검증은 hardware) |
| `PhotoSourcePort`, `ImageConverterPort` | `FakePhotoSource`(권한 거부·영구 거부·취소), `FakeImageConverter`(EXIF 제거 결과·실패) |
| `AppLifecyclePort`, `Clock` | `FakeAppLifecycle`(Foreground·시간대 변경 Event 발생), `FakeClock` |

### 4.4 Fake 외부 서버 (`src/tests/fakes/servers/`)

| 서버 | 사용 | 동작 |
|---|---|---|
| `fake_sns` | e2e (Compose 서비스), FD Integration(Process로 기동) | JWKS 제공(테스트 실행 시 생성한 공개 Key), Authorization Code → ID Token 교환, 연결 해제 요청 기록 + 응답 Mode(성공·5xx·영구 거부), 받은 요청 조회 API (`127.0.0.1`에서만) |
| Mailpit | e2e, FD-IDENTITY-002 Integration (testcontainers Generic Container) | SMTP 수신, `/api/v1/messages`로 Link 추출 |
| httpx `MockTransport` | Contract (IA Gateway) | Anthropic·SNS·JWKS 응답 재생(녹화 Fixture), 요청 Body·Header 검사 (TEST-SEC-059) |
| 자체 서명 TLS Mock 서버 | FD External (TEST-SEC-033) | 인증서 검증 실패 상대와 연결이 거부되는지 확인 |

## 5. AI Provider 대체 (ADR-010, QA-012)

### 5.1 세 가지 대체 수준

| 수준 | 구현 | 사용 Suite | 실제 AI 호출 |
|---|---|---|---|
| ABR Unit | `ScriptedFoodRecognition` (테스트 Fake, 4.2절) | abr | 없음 |
| IA Port 계약 | 같은 계약 테스트를 ① 런타임 Fake Gateway ② `AnthropicFoodRecognitionGateway` + httpx `MockTransport`(녹화·변조 응답 재생)로 실행 | ia (contract) | 없음 |
| 실행 구성 (sandbox·Stage 부하) | **런타임 Fake Gateway** `FakeFoodRecognitionGateway` (`AI_PROVIDER=fake`, backend `adapters/outbound/ai/`에 운영 코드로 포함 — ADR-010 결정) | e2e, perf, device, Stage 부하 | 없음 |

### 5.2 런타임 Fake Gateway의 결정적 규칙

테스트 전용 분기를 운영 경로에 넣지 않도록(TEST.md 14절) 규칙은 **Fake Gateway 자체의 동작**으로 정의하고, Fake는 `APP_ENV=pub`에서 선택할 수 없다.

| 입력 | 결과 |
|---|---|
| Meal Photo : 평균 밝기 기준 거의 흰색(재인코딩 후에도 유지되는 단색) | `FoodNotRecognized` (SCN-ERR-MEAL-001) |
| Meal Photo : 거의 검은색 단색 | 재시도 가능 오류 → Gateway 재시도 후 `FOOD_RECOGNITION_UNAVAILABLE` (SCN-ERR-MEAL-002) |
| Meal Photo : 그 밖 | 입력 SHA-256으로 내장 목록(한국 음식 10종, Calorie·Macro 고정값)에서 1 ~ 3개 선택 — 같은 입력은 항상 같은 결과 |
| Manual Entry 텍스트 : 내장 목록의 음식 이름 | 그 음식의 고정 값 × 양 비례 |
| Manual Entry 텍스트 : 예약어 `fake:not-food` / `fake:unavailable` / `fake:invalid-schema` | 각 오류 경로 (예약어는 Fake Gateway에만 존재) |
| 모든 입력 | `AI_FAKE_LATENCY_MS`만큼 지연 후 응답, 결과 형식은 실제 Gateway의 ACL 변환 이후 값과 같다 |

- Fixture 사진 : `src/tests/fixtures/images/`에 직접 만든 음식 사진 소수(사람·위치·개인정보 없음, EXIF 제거)와, 실행 시 Pillow로 만드는 단색·GPS EXIF·손상·Pixel Bomb 이미지. 출처 불명 사진은 쓰지 않는다.

### 5.3 실제 AI Provider 확인 (Real-Provider Smoke)

| 항목 | 정의 |
|---|---|
| 실행 위치 | **Test Host 설치본만** (`env.test`). 개발 PC Test Process는 AI Key를 갖지 않고 Test Host API를 HTTP로 호출한다. AI Key(SI-03)는 `env.test.local` → 배포 Script → Test Host Secret 파일로만 전달 |
| 1) 배포 Smoke | 모든 Test Host 배포 후 `deploy-smoke.sh` S-03 : Meal Photo 인식 1회 → 저장 → 삭제 (verification.md 3절) |
| 2) `ai-live` Suite | 아래 조건일 때만 실행 : `AI_PROVIDER`·`AI_MODEL` 변경(Q-54), `anthropic` SDK 버전 변경, Prompt·구조화 출력 Schema·ACL 변경, 첫 Pub 릴리즈 전. 참조 사진 세트(10장) + Manual Entry 5건, `-MaxCalls` 기본 20 |
| 판정 (실패) | 구조화 출력 Schema 위반 1건 이상, Gateway 오류율 > 10%, 인식 p95 > 15초 (WA-33, 표본 작아 참고 판정 — Report에 표본 수 표시) |
| 기록만 (실패 아님) | 참조 사진별 음식 이름 일치·Calorie 허용 범위(Fixture `fixtures/ai/reference-set.json`) 일치율, Token 사용량과 공개 가격 기준 추정 비용 (ADR-010) — 모델 선택 자료 (OQ-TEST-005) |
| 비용 통제 | 전용 Test 계정의 Recognition Limit(30) 안에서만, `-MaxCalls` 상한 50, Report에 호출 수 표시 |
| 실행하지 않는 곳 | smoke·regression·integration·e2e·full·perf·device (자동 Suite는 실제 AI 호출 0), env.stage·env.pub |

## 6. SNS · Mail · Storage · 시간

| 외부 요소 | Unit (ABR) | Contract / FD Integration | E2E (sandbox) | 실제 확인 |
|---|---|---|---|---|
| SNS ID Token 검증 (Google·Apple·Kakao) | `FakeSnsTokenVerifier` | 실행 시 생성 RSA Key로 서명한 Token + httpx MockTransport JWKS : 위조 서명·`alg` 변경·다른 `aud`·만료(오차 60초 경계)·nonce 불일치·재사용 (TEST-SEC-003) | `fake-sns` 서버 + Harness가 서명한 ID Token | Test Host + 실제 기기 SNS 로그인 (S-05, HW-AND-02, HW-IOS-02) |
| SNS 연결 해제 | `FakeSnsAccountUnlink` | Gateway 3종 × (성공·재시도·영구 실패) (TEST-SEC-070) | `fake-sns` 호출 기록으로 해제 요청·전달 값 확인 | Test Host 수동 (Test App의 연결 해제 확인) |
| Mail | `RecordingMailSender` | `SmtpMailGateway` ↔ Mailpit Container (STARTTLS 필수 설정 검사는 Unit) | Mailpit API로 Link 추출 | Test Host 수동 (가입·재설정 메일 수신) |
| Meal Photo 저장 | `InMemoryMealPhotoStorage` | 임시 디렉터리 Root로 실제 Gateway (경로 생성·Traversal·원자 쓰기) | Compose Volume | - |
| 파일 권한 0640 (CTRL-APP-014) | - | Windows에서는 의미가 다르므로 e2e(Linux Container 안 `stat`)로 검증 | e2e security | 배포 후 점검 |
| 현재 시각·ID·난수 | `FixedClock`, `SequenceIdGenerator`, 고정 Seed | 같음 | 실제 시각 (시간 경과가 필요한 검증은 E2E에서 하지 않고 Integration에서 FixedClock으로) | - |
| 배경 작업 (worker 주기 작업) | Handler 직접 호출 | Handler 직접 호출 + FixedClock (만료·7일·24시간·1년 정리) | worker 실행, 완료 신호(Job 상태) Polling(상한 60초) — `sleep` 고정 대기 금지 | - |

## 7. Test Data

| 종류 | 위치·방법 |
|---|---|
| Builder | `src/tests/helpers/backend/builders.py`, `src/tests/helpers/mobile/builders.dart` (Account, MealRecord, FoodItem, Goal 등. 기본값은 유효 값) |
| Fixture 파일 | `src/tests/fixtures/{ai,sns,images,mail,seed}/` — 녹화한 외부 응답은 Token·Key·계정·요청 ID를 제거한 뒤 저장 (TEST.md 6.3, 14절) |
| E2E Seed | E2E 시작 시 API로 Account 생성(Mailpit 인증) — Database 직접 삽입은 규모 Seed만 |
| 규모 Seed (perf) | `src/tests/perf/seed_scale.py` : 가입 User 1,000명 (WA-34), User당 90일 × 하루 3식 Meal Record (약 27만 건) + Goal 이력. migration_owner 연결로 일괄 삽입 |
| Test Host Test 계정 | 사전 생성 2개 (교차 Account 확인용). 추가 Key 제안 : `env.test`에 `TEST_ACCOUNT_EMAIL`, `TEST_ACCOUNT2_EMAIL`, `env.test.local`에 `TEST_ACCOUNT_PASSWORD`, `TEST_ACCOUNT2_PASSWORD` (Secret). env.example 반영은 테스트 기반 구축 TASK (OQ-TEST-004) |
| 금지 | 운영(Pub) 데이터 복사·사용 (CTRL-DATA-010), 실제 사람 개인정보, 실제 SNS 개인 계정 |

## 8. 테스트 기반 구축 TASK가 만들 것 (요약)

1. `src/tests/` 골격(TEST.md 4.2 + [tooling.md](tooling.md) 2절), `conftest.py`, Marker·Tag 등록, `dart_test.yaml`
2. `src/tests/suites/run.ps1`, `run.sh`, `suites.toml` (env 거부·종료 코드·Compose 수명 주기·임시 Secret 생성)
3. `src/tests/reporter/` ([reporter.md](reporter.md))
4. 공통 Fake : `FixedClock`, `SequenceIdGenerator` (나머지는 Port 정의 TASK)
5. `src/deploy/compose.sandbox.yaml`(mailpit, fake-sns), `src/tests/fakes/servers/fake_sns/`
6. `src/tests/README.md` (실행 방법, 환경 준비, Stack 관례 대응표, 추적표)
7. `test:smoke`가 Reporter 자체 점검 테스트로 동작 (기능 코드가 없어도 실행 가능)
