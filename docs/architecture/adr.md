# 밥심로그 Architecture Decision Records

- 작성 : TASK-00000007 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/architecture.md` 15절
- ADR은 삭제하지 않는다. 결정이 바뀌면 새 ADR을 만들고 이전 ADR을 `Superseded by ADR-xxx`로 표시한다.
- 작업 가정(WA)에 근거한 ADR은 해당 WA가 바뀌면 다시 검토한다.

| ADR | 제목 | Status |
|---|---|---|
| ADR-001 | Server System은 Modular Monolith 1개 + Postgres 1개 | Accepted |
| ADR-002 | backend 언어·Framework : Python 3.14 + FastAPI (비동기) | Accepted |
| ADR-003 | Database·Data Access·Migration : PostgreSQL 18 + SQLAlchemy 2.1 + Alembic | Accepted |
| ADR-004 | mobile 구조·Library : Flutter + Riverpod + GoRouter + Dio, 로컬 Database 없음 | Accepted |
| ADR-005 | Login Session Credential : 불투명 무작위 값 + Server 저장(Keyed Hash) | Accepted |
| ADR-006 | 자체 인증 : SNS는 OIDC ID Token Server 검증, Email은 Argon2id | Accepted |
| ADR-007 | Meal Photo 저장 : Host 파일 Volume (Port로 교체 가능) | Accepted |
| ADR-008 | 식사 기록 진행 Server 보관과 Meal Record·Meal Photo 원자 저장 | Accepted |
| ADR-009 | Recognition Limit : 예약 → 확정 방식 | Accepted |
| ADR-010 | AI Food Recognition Adapter와 기본 제공자 | Proposed (제공자·모델 사용자 확인 Q-54) |
| ADR-011 | HTTPS 진입점 : Caddy | Accepted |
| ADR-012 | 메일 발송 : SMTP Adapter + 외부 메일 발송 서비스 | Proposed (제공자 사용자 확인 Q-55) |
| ADR-013 | 배경 처리 : 같은 Image의 worker + Postgres Job Table | Accepted |
| ADR-014 | 배포 단위 : Docker Compose(v1 호환) 단일 Host, Image 포함 Release Package | Accepted |
| ADR-015 | ID·API 형식 : UUIDv7, REST `/api/v1`, Problem Details | Accepted |
| ADR-016 | Web 안내 페이지 : backend의 Server 렌더링 HTML | Accepted |
| ADR-017 | 관측 : 구조화 JSON Log + Audit Table, 별도 Monitoring Stack 미도입 | Accepted |
| ADR-018 | 단일 Repository와 품질 도구 (Ruff, mypy, import-linter, pytest, flutter_test) | Accepted |

---

## ADR-001 Server System은 Modular Monolith 1개 + Postgres 1개

### Status
Accepted

### Context
환경마다 Host 1대(WA-34), 1인 개발·운영(BC-03), Meal Record 저장과 Meal Photo 연결·Recognition Limit 판정에 즉시 일관성 필요(FD-02, FD-03, OQ-DOMAIN-010). 개발자 추천도 단일 Backend + Postgres(REF-07). 지침서 5절 "가장 단순한 구조".

### Decision
Server System을 **backend 하나**(Bounded Context별 Module : identity, profile, meal, quota, intake)로 만들고, Database는 PostgreSQL 1개(Module별 Schema)만 둔다. 배경 처리는 같은 Image의 `worker` Process로 분리한다(ADR-013). Message Broker·Cache Server는 두지 않는다. Module 경계는 import-linter로 강제한다.

### Alternatives
| 대안 | 장점 | 단점 |
|---|---|---|
| Microservice (Context별 Service) | 독립 배포·확장 | 분산 Transaction·Network 장애·운영 대상 증가, 1인 운영 불가 수준, 규모 대비 과함 |
| Monolith (Module 경계 없음) | 가장 빠른 시작 | Context 경계 붕괴, 기능 설계(Domain별 TASK)와 불일치 |
| BaaS(Supabase / Firebase) 중심 | 인증·Storage 즉시 사용 | TC-05·TC-03과 충돌 가능, 보안 정책(SEC-SESS)·삭제 통제 어려움, 국외 이전 대상 증가 |

### Consequences
- 긍정 : 원자성 요구를 Database Transaction으로 해결, 배포·관측 대상 최소, 기능 설계 Domain과 Module 1:1.
- 부정 : 수평 확장 시 재설계 필요(현재 요구 없음). 한 Process 장애가 모든 기능에 영향 → 재시작 정책으로 보완.
- 후속 : 규모가 WA-34를 크게 넘으면 Host 수직 확장 → 필요 시 새 ADR.

### Related
QA-008, QA-009, QA-016, WA-34, REF-07, NFR-REL-004

---

## ADR-002 backend 언어·Framework : Python 3.14 + FastAPI (비동기)

### Status
Accepted

### Context
개발자 경험 Python·FastAPI·PostgreSQL(PLAN/Flutter_사양.md, REF-02). Food Recognition은 외부 AI 응답을 최대 30초 기다린다(QA-001) → 대기 중 다른 요청을 처리할 비동기 I/O 필요. API 계약을 mobile과 공유해야 한다(NFR-MAIN-005).

### Decision
Python 3.14.11 + FastAPI 0.167.0 + Uvicorn 0.56.0 + Pydantic 2.14.4, 의존성 관리는 uv. I/O(Database, HTTP, SMTP)는 async로 쓰고 CPU 작업(이미지 재인코딩, Argon2)은 Thread Pool에서 실행한다. OpenAPI 문서를 생성해 `src/shared/api-contract/openapi.json`으로 Commit한다.

### Alternatives
| 대안 | 장점 | 단점 |
|---|---|---|
| Django (+ DRF) | 관리 기능·ORM 일체 | 관리자 Web 불필요(WA-06), 비동기 경로 제약, Clean Architecture 계층 분리 어려움 |
| Go / Kotlin | 성능·정적 타입 | 개발자 경험 없음 → 학습 비용, 1인 개발 일정 영향 |
| Python 3.15 | 최신 | 출시 2개월, 의존 Library 지원 확인 전 |

### Consequences
- 긍정 : 기존 경험 활용, 외부 대기 중 처리량 확보, 계약 자동 생성.
- 부정 : 동적 언어 → mypy·계약 테스트로 보완. Argon2·Pillow는 Thread Pool 크기 관리 필요.
- 후속 : TASK-00000014에서 uv·Python 설치 계획, Lock 파일 확정.

### Related
QA-001, QA-022, NFR-MAIN-005, REF-02, BC-03

---

## ADR-003 Database·Data Access·Migration : PostgreSQL 18 + SQLAlchemy 2.1 + Alembic

### Status
Accepted

### Context
Postgres 확정(TC-05). 조건부 UPDATE, `FOR UPDATE SKIP LOCKED`, Unique 제약, 낙관적 잠금이 필요하다(data-architecture.md 4 ~ 5절). Schema 변경을 버전 관리해야 한다(NFR-MAIN-004).

### Decision
PostgreSQL 18.7(Image `postgres:18.7-trixie`), SQLAlchemy 2.1.10(asyncio) + psycopg 3.3.10, Alembic 1.20.1. ORM Table 정의는 FD에 두고 Repository Gateway(IA)가 EBR ↔ Persistence Model을 변환한다. Application 계정과 Migration 계정을 분리하고, Migration은 Expand / Contract 방식으로 직전 Release와 호환되게 쓴다.

### Alternatives
| 대안 | 장점 | 단점 |
|---|---|---|
| PostgreSQL 17.12 | 더 오래 검증 | 지원 기간 짧음, 18에 결정적 문제 없음 |
| PostgreSQL 19.0 | 최신 | 출시 직후 (x.0) |
| asyncpg + 직접 SQL | 빠름 | Unit of Work·Migration 연계를 직접 구현, 개발 비용 |
| SQLModel | 간결 | Pydantic·ORM 결합으로 계층 분리(DTO ↔ Persistence) 어려움 |

### Consequences
- 긍정 : 동시성 불변 조건을 Database 기능으로 보장, 개발자 경험(REF-02).
- 부정 : ORM 변환 코드 증가 → Gateway 계약 테스트로 관리.
- 후속 : Database 설계(TASK-00000010)에서 Table·Index·제약, 운영 설계에서 Migration Runbook.

### Related
QA-007 ~ QA-011, NFR-MAIN-004, TC-05, SEC-AUTHN-018

---

## ADR-004 mobile 구조·Library : Flutter + Riverpod + GoRouter + Dio, 로컬 Database 없음

### Status
Accepted

### Context
Flutter 3.32.0 확정(TC-01), Android·iOS 동등(QA-021), Offline·Guest 미제공(WA-05), 저장 전 결과 기기 미보관(WA-24). 개발자 추천 Riverpod·GoRouter·Dio(REF-03). Clean Architecture 4계층을 mobile에도 적용해야 한다.

### Decision
- 상태 관리 flutter_riverpod 3.5.0(Code 생성 미사용), 화면 이동 go_router 18.2.0, HTTP dio 5.11.1, DTO freezed 3.2.5 + json_serializable 6.15.2, 보안 저장 flutter_secure_storage 11.2.0, 촬영 camera 0.12.2, 앨범 image_picker 1.2.4(OS 사진 선택기), 변환 flutter_image_compress 2.5.1, Deep Link app_links 7.2.2, 차트·달력 fl_chart 1.3.2·table_calendar 3.3.0, 지역화 gen-l10n.
- 계층 : EBR(표시·검증 규칙) / ABR(Client Use Case, Port) / IA(Riverpod Notifier Presenter, API Gateway·DTO) / FD(Widget, Dio, Plugin). **IA Presenter가 Riverpod `Notifier`를 상속하는 것은 Flutter 관례 예외**로 허용하고, Widget은 View State만 읽는다.
- 로컬 Database(Drift)·Offline 동기화는 두지 않는다 (REF-04 미채택).

### Alternatives
| 대안 | 장점 | 단점 |
|---|---|---|
| Bloc | 명확한 Event 흐름 | Boilerplate 증가, 개발자 추천과 다름 |
| Riverpod Generator 사용 | 선언 간결 | build_runner 의존 증가, Analyzer 충돌 위험 |
| Drift Local-first (REF-04) | Offline 기록 | WA-05와 충돌, 동기화 충돌 처리 복잡 |

### Consequences
- 긍정 : Test에서 Provider Override로 Fake 주입, Package 수 최소.
- 부정 : Riverpod 의존이 IA에 존재 → 의존 규칙 검사에서 예외 처리.
- 후속 : TASK-00000014에서 `pubspec.lock`으로 해석 가능 여부 확인(Analyzer 충돌 시 freezed·json_serializable 버전 조정). iOS Build용 macOS 환경 필요.

### Related
QA-021, NFR-COMP-001 ~ 004, SEC-DEVICE-001, 004, 005, WA-05, WA-24, REF-03, REF-04

---

## ADR-005 Login Session Credential : 불투명 무작위 값 + Server 저장(Keyed Hash)

### Status
Accepted

### Context
SEC-SESS-001 ~ 008 : 사용 Credential 1시간, 갱신 Credential 30일·1회용 Rotation·재사용 감지, Account Deletion·Logout·비밀번호 재설정 시 즉시 거부(SEC-SESS-004, 007, QA-004), 개인정보 미포함, Server에 Hash 저장. 형식은 Architecture 결정 (security open-questions 4절).

### Decision
사용·갱신 Credential 모두 **256bit 무작위 불투명 값**으로 발급하고 Database에는 HMAC-SHA256(Key SI-08) 값만 저장한다. 매 요청 Hash로 Login Session을 조회해 Session 상태·만료·Account 상태를 확인한다. 서명 Token(JWT)은 쓰지 않는다.

### Alternatives
| 대안 | 장점 | 단점 |
|---|---|---|
| JWT 사용 Credential + 불투명 갱신 Credential | 요청마다 Database 조회 없음 | Account Deletion·Logout 후 최대 1시간 유효 → QA-004 위반, 막으려면 Deny List 조회가 필요해 장점 소멸. 서명 Key 관리·알고리즘 혼동 위험 |
| Server Session + Cookie | 표준 Web 방식 | Mobile 전용 API에 Cookie·CSRF 부담 (SEC-SESS-008 Cookie 미사용) |

### Consequences
- 긍정 : 즉시 무효화, 구현 단순, 내용 노출 없음.
- 부정 : 요청마다 Index 조회 1회 (WA-34 규모에서 영향 작음, QA-002 측정으로 확인).
- 후속 : Hash Key 교체 시 모든 Session 무효(재로그인) — 운영 Runbook. 보안 Architecture(TASK-00000009)에서 CTRL로 상세화.

### Related
QA-004, SEC-SESS-001 ~ 008, SEC-SECRET-002, SI-08

---

## ADR-006 자체 인증 : SNS는 OIDC ID Token Server 검증, Email은 Argon2id

### Status
Accepted

### Context
Google·Apple·Kakao + Email(WA-02, WA-19, WA-27). SNS 인증 결과 검증(SEC-AUTHN-003), Account 식별 기준(SEC-AUTHN-004), 비밀번호 적응형 Hash(SEC-AUTHN-007). 외부 인증 서비스 사용 여부는 Architecture 검토 대상(subdomains.md SD-06, REF-05).

### Decision
- S1 App이 각 SNS 공식 Plugin(google_sign_in 7.2.0, sign_in_with_apple 8.2.0, kakao_flutter_sdk_user 2.1.0)으로 **OIDC ID Token**(Server가 만든 1회용 nonce 포함)을 받아 Server로 보낸다. Server는 Provider JWKS로 서명, `iss`, `aud`(설정된 Client ID), `exp`, `nonce`를 PyJWT 2.15.1로 검증하고 `sub`를 Login Method 외부 식별자로 쓴다. Kakao는 OpenID Connect 활성화를 전제로 한다.
- Email 비밀번호는 Argon2id(argon2-cffi 25.1.0). 비용 값은 TASK-00000009.
- SNS 연결 해제(Account Deletion)는 재인증 때 받은 값과 Server Credential(SI-05 ~ 07)로 Provider API를 호출하며, SNS Token을 장기 보관하지 않는다 (ASSUMPTION-SEC-015).
- Firebase Auth·Supabase Auth는 쓰지 않는다.

### Alternatives
| 대안 | 장점 | 단점 |
|---|---|---|
| Firebase Auth / Supabase Auth (REF-05) | 구현량 감소 | 외부 처리위탁·국외 이전 추가, Session 정책(SEC-SESS)·Account Deletion 연동을 외부 제약에 맞춰야 함, Kakao 지원은 별도 구현 |
| Access Token으로 SNS 사용자 정보 API 조회 | Provider마다 단순 | 매 로그인 외부 호출, Audience 검증 약함(Token 대체 공격) |

### Consequences
- 긍정 : 외부 의존 최소, 검증 방식 통일(OIDC), Account 데이터 직접 통제.
- 부정 : Provider별 설정(Client ID, Apple Key, Kakao OIDC) 관리 필요.
- 후속 : TASK-00000009에서 nonce 발급·저장, Apple Client Secret 생성, Kakao 연결 해제 방식 CTRL 상세화.

### Related
FD-05, SEC-AUTHN-003, 004, 007, SEC-PRIV-007, WA-02, WA-23, WA-27

---

## ADR-007 Meal Photo 저장 : Host 파일 Volume (Port로 교체 가능)

### Status
Accepted

### Context
Meal Photo 원본을 Server에 저장, 위치는 Architecture 결정(WA-16, SEC-FILE-003 ⑤). 단일 Host(WA-34), 1인 운영. 소유 확인 후 제공(SEC-AUTHZ-004), 메타데이터 제거(SEC-FILE-002), 공개 경로 금지(SEC-NET-003).

### Decision
Host 디렉터리를 `api`·`worker` Container에 Volume으로 Mount해 JPEG 파일로 저장한다. 파일 이름은 추측 불가 UUIDv4 Key, 업로드는 임시 이름 기록 후 원자적 Rename. 제공은 api가 소유 확인 후 Stream한다(서명 URL 미사용). 접근은 ABR `MealPhotoStoragePort`로만 한다.

### Alternatives
| 대안 | 장점 | 단점 |
|---|---|---|
| MinIO Container (S3 호환, REF-06) | 표준 API, 확장 대비 | 구성 요소·Secret·Backup 대상 증가, 단일 Host에서 이점 작음 |
| 외부 Object Storage (S3 등) | 내구성·용량 | 처리위탁·국외 이전 추가, 비용, Test·Stage 내부망 고려 |
| Database BLOB | Transaction 일체 | Database 크기·Backup 시간 증가 |

### Consequences
- 긍정 : 구성 단순, Network 경계 밖 노출 없음.
- 부정 : Host Disk 용량·Backup이 Operator 책임 (NFR-SCALE-002, NFR-BACKUP-002 TBD). 파일·Database 불일치 가능성 → 고아 파일 점검.
- 후속 : 용량·Backup 요구가 커지면 S3 호환 Gateway 추가 후 새 ADR (S1 App 변경 없음).

### Related
WA-16, SEC-FILE-001 ~ 004, SEC-AUTHZ-004, NFR-SCALE-002

---

## ADR-008 식사 기록 진행 Server 보관과 Meal Record·Meal Photo 원자 저장

### Status
Accepted

### Context
OQ-DOMAIN-010 ① : Meal Record 생성과 Meal Photo `ATTACHED`가 함께 성공·실패해야 한다(BR-MEAL-018, NFR-REL-004). 저장 중복 방지(BR-MEAL-017, NFR-REL-001). Draft 보관 위치는 Architecture 결정(AG-06). Server 계산 값만 신뢰(SEC-APP-005, NFR-INTEG-004).

### Decision
- Meal Recording Draft를 **Server Database**에 둔다. Recognition Result·수정 결과·합계는 Server가 계산해 Draft에 저장하고 App은 Draft ID만 가진다. 만료 6시간.
- Meal Photo 파일은 업로드 시 최종 위치에 쓰고 상태 `TEMPORARY`로 기록한다.
- 저장 요청은 **한 Transaction**에서 ① Draft 잠금·상태 확인 ② Meal Record INSERT(`source_draft_id` Unique) ③ Meal Photo `TEMPORARY → ATTACHED` 조건부 UPDATE ④ Draft `SAVED`를 수행한다. ③이 0행이면 Rollback.
- 정리 worker는 `TEMPORARY` + 기준 시간 경과 행만 `SKIP LOCKED`로 가져가 파일을 지운다.
- 같은 Draft 재저장은 Unique 충돌을 감지해 기존 Meal Record를 반환한다.

### Alternatives
| 대안 | 장점 | 단점 |
|---|---|---|
| Draft를 App에 두고 저장 시 전체 값 전송 | Server 상태 감소 | Client 값 신뢰 문제(Calorie 조작), Recognition Result 검증 반복, 중복 판정 키 별도 필요 |
| 저장 시 사진 업로드 (사진 + Record 동시) | 임시 사진 없음 | 인식 전 사진이 필요하므로 불가능 |
| 저장 시 파일 이동(임시 → 정식 폴더) | 폴더로 상태 구분 | 파일 이동과 Database Commit 사이 불일치 → 보상 처리 필요 |

### Consequences
- 긍정 : 분산 Transaction 없이 원자성·멱등성 달성 (QA-007, QA-008).
- 부정 : Draft Table 관리·정리 작업 필요. App 재시작 시 진행 중 Draft는 버려진다(WA-24와 일치).
- 후속 : 기능 설계에서 Draft API, Database 설계에서 제약·Index.

### Related
OQ-DOMAIN-010, BR-MEAL-017, 018, NFR-REL-001, 004, SEC-FILE-004, WA-24

---

## ADR-009 Recognition Limit : 예약 → 확정 방식

### Status
Accepted

### Context
OQ-DOMAIN-010 ② : 사용 수 ≤ Limit(BR-MEAL-027)을 여러 기기 동시 요청에서도 보장, 실제 호출 결과에 따라 포함 여부 결정(BR-MEAL-028, WA-25 : 서비스 오류 미차감), 재전송 이중 차감 금지(SEC-API-004 ③), 판정·반영은 Server에서 원자적으로(SEC-AUTHZ-008). AI 호출은 최대 30초.

### Decision
quota Module이 `QuotaPort.reserve / settle`을 제공한다.
- reserve : 짧은 Transaction에서 `UPDATE usage SET reserved = reserved + 1 WHERE account=? AND date=? AND used + reserved < :limit` (1행이면 성공). 전체 상한이 활성이면 같은 Transaction에서 전체 사용 수도 같은 방식으로 예약. 예약 기록(Idempotency Key, 만료 2분) 저장.
- AI 호출은 Transaction 밖에서 수행.
- settle : 결과가 성공·음식 없음이면 `used+1, reserved-1`, 서비스 오류·시간 초과면 `reserved-1`.
- 만료된 미확정 예약은 worker가 반환(`reserved-1`).
- 같은 Idempotency Key 재요청은 기존 예약·결과를 반환.

### Alternatives
| 대안 | 장점 | 단점 |
|---|---|---|
| AI 호출 전체를 행 잠금 Transaction으로 감쌈 | 구현 단순 | 최대 30초 잠금·Connection 점유, 같은 User 요청 직렬 대기 |
| 호출 후에만 증가 (사전 확인만) | 단순 | 동시 요청 시 한도 초과 가능 → QA-009 위반 |
| 선차감 후 실패 시 환불 | 단순 | 예약과 사실상 동일하나 "사용 수" 의미가 일시적으로 틀림, 통계 왜곡 |

### Consequences
- 긍정 : 한도 초과 0건, 긴 잠금 없음, 장애 시 User에 유리하게 회수.
- 부정 : 예약 상태·만료 회수 작업 필요.
- 후속 : Database 설계에서 usage·reservation Table, 기능 설계에서 Idempotency-Key 규칙.

### Related
OQ-DOMAIN-010, BR-MEAL-027 ~ 030, SEC-AUTHZ-008, SEC-API-004, WA-14, WA-25, WA-38, WA-49, QA-009

---

## ADR-010 AI Food Recognition Adapter와 기본 제공자

### Status
Proposed — 구조(Port + Adapter)는 Accepted, 기본 제공자·모델은 사용자 확인 대기 (Q-54)

### Context
외부 Vision LLM 사용, 제공자 교체 가능(WA-09, NFR-MAIN-001), 입력 데이터 학습 미사용·국외 이전 고지(WA-54, SEC-PRIV-004), 전송 최소화(SEC-DATA-005), 응답 불신(SEC-APP-008), P95 ≤ 15초(QA-001), Macro 포함(D-03), 비용 한도 TBD(BC-04).

### Decision
- ABR `FoodRecognitionPort`(입력 : JPEG Bytes 또는 음식 이름·양 텍스트 / 출력 : Food Item Value 목록 또는 `FoodNotRecognized` / 오류 : 재시도 가능·불가)를 정의하고, IA Gateway가 제공자 응답을 Recognition Result로 변환(ACL)·검증한다. Gateway는 설정 `AI_PROVIDER`로 Composition Root에서 고른다.
- 구현 : `fake`(sandbox·Test 기본, 결정적 결과), `anthropic`(기본 운영 후보).
- 기본 운영 후보 : Anthropic Claude, 공식 Python SDK `anthropic` 2.20.0, 모델 ID 설정값 `AI_MODEL` 기본 `claude-opus-5-5`. 비용·지연 대안은 `claude-sonnet-5-5`, `claude-haiku-5-5` (같은 Adapter, 설정만 변경). 요청은 이미지 + 고정 지시(System)와 User 데이터를 분리하고, **구조화 출력(JSON Schema, `output_config.format`)** 으로만 받는다. 지연을 줄이도록 effort는 낮게 설정한다(정확도와의 균형은 검증 데이터로 조정).
- 전송 데이터 : 메타데이터 제거 JPEG 또는 텍스트만. Account·기기·일시 정보 미전송.
- 공개 가격 기준(2026-11, 입력 / 출력 100만 Token당) : `claude-opus-5-5` $4 / $20, `claude-sonnet-5-5` $2 / $10, `claude-haiku-5-5` $0.10 / $0.50. 모델 선택은 정확도·비용 검증 후 사용자가 정한다.
- 제공자 약관(API 데이터 학습 미사용, 보관 기간, 국외 처리 지역)은 출시 전 사용자가 확인한다 (WA-54, WA-55).

### Alternatives
| 대안 | 장점 | 단점 |
|---|---|---|
| OpenAI API (Vision 모델) | 널리 사용 | 같은 구조로 Gateway 추가 가능 — 기본값으로 둘 근거가 요구사항에 없음 |
| Google Gemini API | 이미지 이해 성능·가격 | 같음. 무료 Tier는 학습 사용 조건 있어 WA-54 확인 필요 |
| 자체 모델·영양 Database | 비용 통제 | WA-09(별도 영양 DB 미도입)와 충돌, 1인 개발 불가 수준 |
| Vendor 중립 HTTP 직접 호출 | SDK 의존 없음 | 재시도·Timeout·오류 분류 재구현 |

### Consequences
- 긍정 : 제공자·모델 교체가 Gateway 추가 + 설정 변경으로 끝남 (S1 App 변경 0, QA-012). Fake로 회귀 테스트 비용 0.
- 부정 : 모델별 정확도 차이 → 소량 검증 데이터로 비교 필요. 기본 모델의 비용이 Haiku 대비 높음.
- 후속 : Q-54 답변 반영, 처리 방침에 수탁자·국외 이전 고지, TASK-00000009에서 Prompt Injection 대응 CTRL.

### Related
QA-001, QA-006, QA-012, WA-09, WA-54, SEC-DATA-005, SEC-APP-008, SEC-PRIV-004, NFR-MAIN-001, OQ-SEC-004

---

## ADR-011 HTTPS 진입점 : Caddy

### Status
Accepted

### Context
SEC-NET-008 : TLS 종료, 요청 크기 제한, 보안 Header, 공개 경로만 전달, 출처 정보 신뢰 전달. Pub은 공인 인증서·자동 갱신(SEC-SECRET-009), Test·Stage는 내부망 예외(EXC-SEC-001). 1인 운영.

### Decision
Caddy 2.11.9(`caddy:2.11.9-alpine`)를 `edge` Container로 둔다. Pub은 ACME 자동 인증서(Domain 필요, WA-56), Test·Stage는 설정값 `EDGE_TLS_MODE`로 `off`(EXC-SEC-001) 또는 `internal`. 요청 크기 상한(업로드 6MB, 기타 64KB), 보안 Header·HSTS, `Server` Header 제거, 경로 허용 목록, `X-Request-Id`·출처 정보 설정을 Caddyfile에 둔다. 출처(IP) 단위 Rate Limit은 Caddy 표준 Image에 없으므로 api Middleware가 담당한다(CF-12).

### Alternatives
| 대안 | 장점 | 단점 |
|---|---|---|
| nginx 1.30.9 + certbot | 내장 Rate Limit, 널리 사용 | 인증서 발급·갱신 Container·Cron 추가, 설정 복잡 |
| Traefik | 자동 인증서 | Docker Socket 연결 방식은 SEC-OPS-006과 충돌 (파일 설정은 가능하나 이점 감소) |
| Caddy + Rate Limit Plugin 직접 Build | Edge에서 Rate Limit | 비표준 Module 유지보수 부담 |

### Consequences
- 긍정 : 인증서 운영 자동화, 설정 단순.
- 부정 : Edge Rate Limit 부재 → Application Middleware로 보완 (TASK-00000009에서 재검토 가능).
- 후속 : 배포 설계에서 Caddyfile, Port, 방화벽.

### Related
SEC-NET-002, 005, 006, 008, 009, SEC-SECRET-009, SEC-APP-010, WA-17, WA-56

---

## ADR-012 메일 발송 : SMTP Adapter + 외부 메일 발송 서비스

### Status
Proposed — 구조 Accepted, 제공자 사용자 결정 대기 (Q-55)

### Context
Email 인증·재설정 메일(WA-19), 발신 인증 SPF·DKIM·DMARC(SEC-AUTHN-020), 메일 발송 Domain TBD(WA-56), 처리위탁 고지(SEC-PRIV-004). 1인 운영으로 자체 메일 Server 평판 관리는 부담.

### Decision
ABR `MailSenderPort`, IA `SmtpMailGateway`(aiosmtplib 5.1.3, STARTTLS/TLS, 10초 Timeout). 운영(test·stage·pub)은 외부 Transactional 메일 발송 서비스의 SMTP Submission을 쓰고, 제공자는 사용자가 정한다(SMTP 표준이라 제공자 교체 시 설정만 변경). sandbox는 Mailpit v1.35.0 Container로 받기만 한다. 메일은 요청 처리 Transaction Commit 후 발송하고, 실패 시 User에게 재발송 안내.

### Alternatives
| 대안 | 장점 | 단점 |
|---|---|---|
| 자체 Postfix | 외부 위탁 없음 | 발송 평판·Spam 차단·Reverse DNS 관리, 1인 운영 부담 |
| 제공자 HTTP API SDK | 발송 결과 상세 | 제공자 종속, 교체 시 코드 변경 |
| Outbox 비동기 발송 | 외부 장애와 분리 | Link 원문을 발송 전까지 보관해야 함(Hash 저장 원칙과 충돌) |

### Consequences
- 긍정 : 제공자 독립, 보관 Secret 최소.
- 부정 : 메일 장애 시 가입·재설정 즉시 실패 (재발송으로 회복, 기존 Login Session 기능 영향 없음).
- 후속 : Q-55 답변, 발송 Domain DNS 설정(배포 설계), 처리 방침 수탁자 고지.

### Related
WA-19, WA-56, SEC-AUTHN-012, 020, SEC-PRIV-004, NFR-AVAIL-004

---

## ADR-013 배경 처리 : 같은 Image의 worker + Postgres Job Table

### Status
Accepted

### Context
정리 작업 재시도·재시작 후 유지(NFR-REL-006), Account Deletion 최종 일관성(WA-30), 임시 Meal Photo·만료 Draft·만료 예약·미인증 Account 정리, 같은 작업 중복 처리 금지(AG-09). Broker 미도입 원칙(ADR-001).

### Decision
backend Image를 `worker` 명령으로 실행하는 Container 1개를 둔다. 비동기 Domain Event 반응은 `platform.background_job` Table(Outbox)에 같은 Transaction으로 기록하고, worker가 `FOR UPDATE SKIP LOCKED`로 가져가 처리한다. 주기 작업은 worker 안 asyncio Scheduler. 재시도는 지수 대기, 상한 후 `EXHAUSTED` + Cleanup Task.

### Alternatives
| 대안 | 장점 | 단점 |
|---|---|---|
| Celery + Redis | 성숙한 작업 Queue | 구성 요소 2개 추가, Transaction과 Queue 사이 불일치(Outbox 필요는 동일) |
| api Process 안 Background Task | Container 추가 없음 | Process 재시작 시 유실, 요청 처리와 자원 경쟁 |
| Host Cron + Script | 단순 | Application 코드·설정 중복, Container 밖 의존 |

### Consequences
- 긍정 : 작업 기록이 Database Backup에 포함, Transaction 일관성.
- 부정 : Polling 지연(수 초) — 요구 수준에서 문제 없음.
- 후속 : Database 설계에서 Job Table, 운영 설계에서 `EXHAUSTED` 확인 Script.

### Related
NFR-REL-006, NFR-OPER-005, WA-30, WA-47, SEC-FILE-004, AG-09

---

## ADR-014 배포 단위 : Docker Compose(v1 호환) 단일 Host, Image 포함 Release Package

### Status
Accepted

### Context
TC-03, TC-04, TC-06, WA-04(Host Compose 1.29.2), 한 Release 한 패키지(NFR-DEPLOY-004), Host Build 0회(NFR-DEPLOY-003), 자동 재기동(NFR-AVAIL-003), Zone 분리(SEC-NET-001). Host CPU 정보 없음.

### Decision
- 서비스 `edge`, `api`, `worker`, `db` (+ 1회 실행 `migrate`)를 하나의 `compose.yaml`로 정의한다. Compose 1.29.2가 지원하는 문법만 쓰고, Script는 `docker compose`·`docker-compose`를 모두 지원하며 항상 `-f`로 파일을 지정한다.
- Network `front`(edge·api·worker)와 `back`(internal : api·worker·db). `edge`만 Port 게시.
- `build-package.ps1`이 backend Image와 고정 Version의 `caddy`·`postgres` Image를 모두 tar로 Release Package에 넣는다 (Host Registry 접근 불필요).
- 모든 서비스 `restart: unless-stopped`, healthcheck, 비 Root 실행(backend), `cap_drop`, 읽기 전용 파일 System(가능한 Container).
- 대상 Platform은 `IMAGE_PLATFORM`(가정 `linux/amd64`, Q-53).

### Alternatives
| 대안 | 장점 | 단점 |
|---|---|---|
| Kubernetes(k3s) | 무중단 배포 | 1인 운영·단일 Host에 과함, TC-04 위반 |
| Registry 경유 Pull | 패키지 작음 | Registry 운영·Credential 추가, 내부망 Host 접근 문제 |
| Compose v2 전용 문법 | 기능 풍부 | Host 1.29.2에서 실패 (WA-04) |

### Consequences
- 긍정 : 1회 명령 배포·되돌리기(QA-016), Host 재현성.
- 부정 : 배포 중 수 초 ~ 수십 초 중단(≤ 5분 허용). Package 크기 증가(Postgres·Caddy Image 포함).
- 후속 : TASK-00000011에서 Compose·Script·방화벽·디렉터리, v1/v2 검증.

### Related
QA-013, QA-015 ~ QA-017, TC-03, TC-04, TC-06, WA-04, SEC-NET-001, SEC-OPS-004 ~ 006, NFR-DEPLOY-001 ~ 006

---

## ADR-015 ID·API 형식 : UUIDv7, REST `/api/v1`, Problem Details

### Status
Accepted

### Context
외부 노출 식별자 정책(지침서 10절), App·Server 버전 호환(NFR-MAIN-005, SEC-API-006), 공통 오류 형식(SEC-APP-007, NFR-OBS-002), App Variant 무관 API(WA-15).

### Decision
내부·외부 식별자는 UUIDv7(추측 방지는 소유 확인으로). API는 REST JSON, URL Major Version `/api/v1`, `X-App-Version` 최소 버전 확인(426), 오류는 RFC 9457 Problem Details + `code`·`errorId`. App Variant 분기 Header·필드를 두지 않는다.

### Alternatives
| 대안 | 장점 | 단점 |
|---|---|---|
| 순차 BIGINT + 별도 공개 ID | 저장 효율 | 두 ID 관리 |
| UUIDv4 | 표준 | Index 삽입 지역성 낮음 |
| GraphQL | 화면별 조회 최적화 | 1인 개발 복잡도, 권한 검사 범위 확대 |

### Consequences
- 긍정 : 단일 ID, 일관된 오류 처리, 버전 호환 관리.
- 부정 : UUID 16Byte 저장 비용 (규모상 무시 가능).

### Related
NFR-MAIN-002, 005, NFR-OBS-002, SEC-API-002, 006, SEC-APP-007, WA-15

---

## ADR-016 Web 안내 페이지 : backend의 Server 렌더링 HTML

### Status
Accepted

### Context
App이 없는 기기의 Email Link 처리(WA-26, WA-41), Web 계정 삭제 요청 경로(WA-57). Web Client는 범위 밖(OUT-01). XSS·CSRF·보안 Header 정책(SEC-APP-003, 004, 010).

### Decision
backend가 Jinja2 3.1.6 Template로 최소 HTML(인증 결과, 새 비밀번호 Form, 계정 삭제 요청 Form, App 설치 안내)을 제공한다. JavaScript 없이 Form POST, CSRF는 Server 저장 1회용 값, CSP `default-src 'self'`·Inline Script 금지. App Link 연결 파일(`/.well-known/assetlinks.json`, `apple-app-site-association`)도 같은 Domain에서 제공한다.

### Alternatives
| 대안 | 장점 | 단점 |
|---|---|---|
| 별도 SPA(Flutter Web 등) | UI 일관 | Application·배포 대상 추가, OUT-01과 경계 모호 |
| 정적 페이지 + API 호출 | 단순 | JavaScript 필요 → CSP·XSS 관리 증가 |

### Consequences
- 긍정 : 추가 Application 없음, 보안 정책 적용 단순.
- 부정 : Web 디자인은 최소 수준.

### Related
FR-AUTH-012, WA-26, WA-41, WA-57, SEC-APP-003, 004, 010, SEC-DEVICE-005

---

## ADR-017 관측 : 구조화 JSON Log + Audit Table, 별도 Monitoring Stack 미도입

### Status
Accepted

### Context
오류 Log 연결(NFR-OBS-002), 외부 호출 기록(NFR-OBS-003), Health Check(NFR-OBS-001), Log 개인정보 금지(NFR-PRIV-002), Audit 분리·1년 보관(SEC-AUDIT-003, 006), Alert·보관은 Could(NFR-OBS-005). 1인 운영.

### Decision
structlog 26.1.0 JSON Log → stdout → Docker `json-file` 회전. Audit은 `platform.audit` Table(추가만). Metric은 Log에서 운영 Script로 산출. 공개 Health는 최소 정보, 상세 Health는 Container 내부 명령. Prometheus·Loki·Sentry·Crashlytics는 도입하지 않는다.

### Alternatives
| 대안 | 장점 | 단점 |
|---|---|---|
| Prometheus + Grafana + Loki | 실시간 대시보드·Alert | Container 3개 이상 추가, 운영 부담 |
| SaaS 관측 서비스 | 설치 없음 | 처리위탁·비용·개인정보 전송 위험 |

### Consequences
- 긍정 : 구성 단순, 개인정보 외부 전송 없음.
- 부정 : 실시간 경보 약함 → 운영 설계에서 점검 Script·간단한 외부 Health 확인으로 보완.

### Related
NFR-OBS-001 ~ 006, NFR-PRIV-002, SEC-AUDIT-001 ~ 006, SEC-DATA-004, QA-018

---

## ADR-018 단일 Repository와 품질 도구

### Status
Accepted

### Context
1인 개발, API 계약 공유, 계층 의존성 자동 검사(dev.md 4.3절), 회귀 테스트(NFR-MAIN-006), TEST.md 4절 위치 규칙.

### Decision
단일 Repository에 `src/backend`, `src/mobile`, `src/shared/api-contract`, `src/deploy`, `src/script/operation`, `src/tests`를 둔다. backend : Ruff 0.17.7, mypy 2.4.1, import-linter 2.17, pytest 9.2.0 + pytest-asyncio 1.5.0 + pytest-cov 7.1.0, testcontainers 4.15.0. mobile : flutter_lints 6.0.0, flutter_test·integration_test, mocktail 1.0.5. Suite Tag는 두 Stack에서 같은 이름을 쓴다.

### Alternatives
| 대안 | 장점 | 단점 |
|---|---|---|
| backend·mobile 분리 Repository | 독립 이력 | 계약 변경 동기화 부담, AGENTS.md `src/` 단일 위치 규칙과 불일치 |

### Consequences
- 긍정 : 한 Commit에 계약·App·Server 변경, 회귀 테스트 한 번에 실행.
- 부정 : 도구 체인 두 개(Python, Dart) 관리.

### Related
QA-022, NFR-MAIN-005, 006, SEC-TEST-001, 002
