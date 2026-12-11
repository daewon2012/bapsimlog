# 밥심로그 Architecture Traceability

- 작성 : TASK-00000007 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/architecture.md` 17절
- 다이어그램 번호 : 01 System Context, 02 Containers, 03 Context Map, 04 Components, 05 Sequence, 06 Deployment, 07 Security Boundary

## 1. 품질 속성 (QA)

| 출처 | ID | 우선순위 | 반영된 결정 / 구성 요소 | ADR | 다이어그램 |
|---|---|---|---|---|---|
| 품질 속성 | QA-001 Recognition P95 15초 | High | 비동기 FastAPI, AI 시간 한도(시도 20초·전체 30초)·재시도 1회·Circuit Breaker, effort 낮춤 | ADR-002, ADR-010 | 05-meal-001 |
| 품질 속성 | QA-002 조회·저장 P95 1초 | Medium | 조회 시 계산 + Index, Cache 미도입, Session 조회 1회 | ADR-001, ADR-005 | 05-intake-001, 002 |
| 품질 속성 | QA-003 접근 통제 | High | Default Deny Router 목록, RequesterContext, Repository Port Account ID 필수, 존재 비노출 404 | ADR-005, ADR-015 | 04-backend, 05-meal-003 |
| 품질 속성 | QA-004 즉시 무효화 | High | 불투명 Credential + Server Session 조회 | ADR-005 | 04-backend |
| 품질 속성 | QA-005 Secret 0건 | High | env.*.local, 서비스별 Secret 파일, Package·App에 Secret 없음 | ADR-014 | 06 |
| 품질 속성 | QA-006 개인정보 Log·AI 최소화 | High | Logger Masking, AI Adapter 전송 최소화 | ADR-010, ADR-017 | 05-meal-001 |
| 품질 속성 | QA-007 저장 중복 0 | High | Server Draft + `source_draft_id` Unique | ADR-008 | 05-meal-001 |
| 품질 속성 | QA-008 원자성 | High | 한 Transaction 저장, 파일 선저장 + 상태 전환, 정리 SKIP LOCKED | ADR-008, ADR-013 | 05-meal-001 |
| 품질 속성 | QA-009 Limit 동시성 | High | 예약 → 확정 조건부 UPDATE, 만료 예약 회수 | ADR-009 | 05-meal-001, 03 |
| 품질 속성 | QA-010 집계 일관성 | High | 집계 Table 없이 조회 시 계산, Server 합계 계산 | ADR-001 | 05-intake-001, 002 |
| 품질 속성 | QA-011 동시 수정 충돌 | High | `version` 낙관적 잠금, 409 | ADR-003 | 05-meal-003 |
| 품질 속성 | QA-012 AI 교체 | High | `FoodRecognitionPort` + Gateway, `AI_PROVIDER` 설정, Fake | ADR-010 | 03, 04-backend |
| 품질 속성 | QA-013 자동 재기동 | Medium | `restart: unless-stopped`, healthcheck, depends_on | ADR-014 | 06 |
| 품질 속성 | QA-014 외부 장애 격리 | Medium | 외부 호출은 해당 Use Case에만, Circuit Breaker, Direct Entry | ADR-010, ADR-012 | 05-intake-001 |
| 품질 속성 | QA-015 배포 중단·가용성 | Medium | Compose 교체 수 초, 이전 Release 보관 | ADR-014 | 06 |
| 품질 속성 | QA-016 1인 운영 명령 | High | Image 포함 Release Package, 단일 Script | ADR-014 | 06 |
| 품질 속성 | QA-017 Compose v1·v2 | High | v1 호환 문법 규칙, `-f` 지정, 두 명령 Wrapper | ADR-014 | 06 |
| 품질 속성 | QA-018 관측 | High | errorId·Request ID, `external_call` Log, Health Check | ADR-017 | 02 |
| 품질 속성 | QA-019 복구 | Medium | Backup(운영 설계), Expand / Contract Migration, 이전 Release 보관 | ADR-003, ADR-014 | 06 |
| 품질 속성 | QA-020 삭제 데이터 미보관 | High | Account Deletion Background Job, 파일 정리 재시도, Deletion Record 재삭제 | ADR-013 | 03 |
| 품질 속성 | QA-021 Android·iOS 동등 | High | Flutter 단일 Code Base, 공식 Plugin | ADR-004 | 04-mobile |
| 품질 속성 | QA-022 계층 검사·회귀 테스트 | Medium | import-linter, Suite Tag, sandbox Compose | ADR-018 | 04 |

## 2. Core Use Case

| 출처 | ID | 반영된 결정 / 구성 요소 | ADR | 다이어그램 |
|---|---|---|---|---|
| Use Case | UC-MEAL-001 Meal Recording | mobile 변환·업로드 → api meal Draft → quota 예약 → AI Adapter → 원자 저장 | ADR-007 ~ ADR-010 | 02, 03, 05-meal-001 |
| Use Case | UC-MEAL-002 Meal Record Detail View | meal 조회 Use Case, Meal Photo 소유 확인 Stream | ADR-007 | 02, 04-backend |
| Use Case | UC-MEAL-003 Meal Record Correction | 소유 확인, AI 재계산(예약·확정), `version` 충돌 | ADR-009, ADR-003 | 05-meal-003 |
| Use Case | UC-MEAL-004 Meal Record Deletion | 멱등 삭제 + 정리 Job, 파일 삭제 재시도 | ADR-013 | 03 |
| Use Case | UC-INTAKE-001 Daily Intake Review | intake Read Port, 조회 시 계산 | ADR-001 | 05-intake-001 |
| Use Case | UC-INTAKE-002 Monthly Eating Habit Review | 월 범위 집계 Query, fl_chart·table_calendar | ADR-001, ADR-004 | 05-intake-002 |
| Use Case | UC-AUTH-001 ~ 005, 010 | identity Module, OIDC 검증, Session 관리, Web 안내 페이지 | ADR-005, ADR-006, ADR-016 | 03, 07 |
| Use Case | UC-USER-001, 002 | profile Module, Account Deletion Job | ADR-013 | 03 |
| Use Case | UC-OPS-001 ~ 004 | Release Package·Compose 배포·Health Check (Script는 TASK-00000011/12) | ADR-014, ADR-017 | 06 |
| Use Case | UC-OPS-005 | mobile 내부 테스트 배포 (Play 내부 트랙·TestFlight) | ADR-004 | 06 |

## 3. 보안 정책 (SEC)

| 출처 | ID | 반영된 결정 / 구성 요소 | ADR | 다이어그램 |
|---|---|---|---|---|
| 보안 정책 | SEC-AUTHN-001, 002 | 인증 전 허용 Router 목록(Default Deny), User·Operator Identity 분리(Operator API 권한 없음) | ADR-005 | 07 |
| 보안 정책 | SEC-AUTHN-003, 004, 005 | OIDC ID Token 검증(nonce), `sub` 기준 Login Method, Email 정규화 (IA DTO + EBR) | ADR-006 | 03 |
| 보안 정책 | SEC-AUTHN-006, 007, 009, 012, 013, 015 | identity ABR 규칙 + Database 카운터, Argon2id, 재설정 후 Session 무효화, 미인증 7일 정리(worker) | ADR-006, ADR-013 | 04-backend |
| 보안 정책 | SEC-AUTHN-008, 010, 011, 014 | 응답 통일, Email Link Hash·1회 사용, Web 안내 페이지 분리, 재인증 5분 1회용 값 | ADR-005, ADR-016 | 07 |
| 보안 정책 | SEC-AUTHN-016 | N/A (MFA 미도입) | - | - |
| 보안 정책 | SEC-AUTHN-017, 018, 019 | Host SSH, Database 계정 분리, 외부 호출 Server Credential | ADR-014, ADR-003 | 06, 07 |
| 보안 정책 | SEC-AUTHN-020 | 메일 발송 Domain SPF·DKIM·DMARC (제공자 선택 후) | ADR-012 | 02 |
| 보안 정책 | SEC-SESS-001 ~ 008 | 불투명 Credential, Keyed Hash 저장, Rotation·재사용 감지, 즉시 무효화, 기기별 Session, Header 전달, mobile 갱신 단일화 | ADR-005 | 04-backend, 04-mobile |
| 보안 정책 | SEC-AUTHZ-001, 002, 003 | Default Deny, Repository Account ID 필수, 404 통일 | ADR-005, ADR-015 | 05-meal-003 |
| 보안 정책 | SEC-AUTHZ-004 | Meal Photo api Stream 제공(소유 확인), 서명 URL 미사용 | ADR-007 | 02 |
| 보안 정책 | SEC-AUTHZ-005, 006 | 매 요청 Account 상태 확인, Server 계산 값만 사용 | ADR-005, ADR-008 | 04-backend |
| 보안 정책 | SEC-AUTHZ-007 | Operator는 Host SSH + Script만 (관리자 API 없음) | ADR-014 | 07 |
| 보안 정책 | SEC-AUTHZ-008 | quota 예약 → 확정 | ADR-009 | 05-meal-001 |
| 보안 정책 | SEC-NET-001 ~ 004, 009 | Zone·Network(front/back internal), edge만 Port 게시, Database 비공개, SSH 허용 출처 | ADR-014 | 06, 07 |
| 보안 정책 | SEC-NET-005, 006, 008, 010 | Caddy TLS·HSTS·크기 제한·Header, Test·Stage 예외 설정값, Email Link Domain | ADR-011 | 07 |
| 보안 정책 | SEC-NET-007 | `db`는 internal Network(외부 불가), Outbound 허용 목록은 TASK-00000011 | ADR-014 | 07 |
| 보안 정책 | SEC-APP-001, 002, 005 | Pydantic `extra=forbid`, SQLAlchemy Binding, Server 계산 값 | ADR-002, ADR-003 | 04-backend |
| 보안 정책 | SEC-APP-003, 004, 010 | Jinja2 자동 Escape, CSRF 1회용 값, CSP·보안 Header | ADR-016, ADR-011 | 07 |
| 보안 정책 | SEC-APP-006 | Account·Email 단위 Database 카운터 + 출처 단위 Middleware (값은 TASK-00000009) | ADR-011 | 04-backend |
| 보안 정책 | SEC-APP-007 | Problem Details, errorId, 내부 정보 미노출 | ADR-015 | 04-backend |
| 보안 정책 | SEC-APP-008 | AI Adapter : 지시·데이터 분리, 구조화 출력 Schema 검증, 범위 검증 (ACL) | ADR-010 | 03, 05-meal-001 |
| 보안 정책 | SEC-APP-009 | 외부 호출 대상은 설정 고정 주소만, 파일 경로는 Server 생성 Key만 | ADR-007, ADR-010 | 04-backend |
| 보안 정책 | SEC-FILE-001 ~ 004 | 파일 서명·Decode 검증, Pillow 재인코딩, 비공개 Volume, 6시간 정리 | ADR-007, ADR-008 | 05-meal-001 |
| 보안 정책 | SEC-FILE-005 | N/A (재인코딩으로 대체) | - | - |
| 보안 정책 | SEC-API-001 ~ 005 | Bearer Header, Object 권한, 크기·범위 제한, Idempotency-Key·Draft ID, CORS 미허용(Web 안내 페이지는 같은 Origin Form) | ADR-005, ADR-015, ADR-016 | 04-backend |
| 보안 정책 | SEC-API-006, 007 | `MIN_SUPPORTED_APP_VERSION` 426, 공개 Health 최소 정보 | ADR-015, ADR-017 | 02 |
| 보안 정책 | SEC-API-008 | N/A (Webhook 없음) | - | - |
| 보안 정책 | SEC-API-009 | Recognition Limit·Rate Limit 1차 통제, App 무결성 확인 초기 미도입 | ADR-009 | - |
| 보안 정책 | SEC-SECRET-001 ~ 008 | env 파일 체계, 서비스별 주입, App에 Secret 없음, Masking, 교체 = 재기동 | ADR-014, ADR-017 | 06 |
| 보안 정책 | SEC-SECRET-009 | Caddy ACME 자동 갱신 | ADR-011 | 06 |
| 보안 정책 | SEC-SECRET-010, 011 | App 서명 Key 저장소 밖(TASK-00000014), Backup Key 분리(TASK-00000012) | ADR-018 | - |
| 보안 정책 | SEC-DATA-001 ~ 003 | 등급별 저장(Hash·Argon2id), TLS, Disk 암호화는 배포 설계 확인 | ADR-005, ADR-011 | 07 |
| 보안 정책 | SEC-DATA-004, 005 | Logger Masking, AI 전송 최소화 | ADR-017, ADR-010 | 05-meal-001 |
| 보안 정책 | SEC-DATA-006, 007 | 보존 기간별 worker 정리, Account Deletion Job | ADR-013 | 03 |
| 보안 정책 | SEC-DATA-008 | Data Export (Should) — 기능 설계에서 범위 결정, 구조 영향 없음 | - | - |
| 보안 정책 | SEC-DATA-009 | sandbox·test는 Test 데이터만, 환경별 Secret | ADR-014 | 06 |
| 보안 정책 | SEC-BACKUP-001 ~ 006 | Backup은 Host 밖 암호화 (운영 설계), Meal Photo Backup TBD | - | 06 |
| 보안 정책 | SEC-DEVICE-001 ~ 006 | flutter_secure_storage, Logout·삭제 시 기기 정리, 릴리즈 빌드 HTTPS만, OS 사진 선택기·위치 권한 없음, app_links, Root 검사 미도입 | ADR-004 | 04-mobile |
| 보안 정책 | SEC-AUDIT-001 ~ 007 | `platform.audit` Table(추가만, 1년), Host 운영 기록 | ADR-017 | 04-backend |
| 보안 정책 | SEC-MON-001 ~ 003 | `external_call`·보안 이벤트 Log, 경보 후보 | ADR-017 | - |
| 보안 정책 | SEC-PRIV-001 ~ 010 | 수집 최소화(위치 미수집), Consent 저장, 수탁자(AI·메일) 고지, 삭제·연결 해제, Store 고지 | ADR-006, ADR-010, ADR-012 | 01 |
| 보안 정책 | SEC-OPS-001 ~ 007 | env 분리, 기본 계정 금지, Lock 파일·취약점 점검, Package SHA-256, 비 Root·cap_drop, 설정 변경 기록 | ADR-014, ADR-018 | 06 |
| 보안 정책 | SEC-TEST-001, 002 | 회귀 Suite에 보안 Negative Test, Secret 검사 | ADR-018 | - |

## 4. 도메인 결정 요청

| 출처 | ID | 반영 | ADR |
|---|---|---|---|
| Domain Open Question | OQ-DOMAIN-010 ① | 한 Transaction 저장 + 파일 선저장 | ADR-008 |
| Domain Open Question | OQ-DOMAIN-010 ② | 예약 → 확정 | ADR-009 |
| Aggregate | AG-06 보관 위치 | Server Database | ADR-008 |
| Aggregate | AG-09 중복 처리 방지 | SKIP LOCKED | ADR-013 |
| Bounded Context | Event 전달 방식 | 동기 Handler + Database Outbox | ADR-013 |
| Bounded Context | BC-05 계산 결과 저장 여부 | 저장하지 않음 | ADR-001 |
| Subdomain | SD-06 외부 인증 서비스 사용 여부 | 미사용 (자체 인증) | ADR-006 |
| Subdomain | SD-07 제공자·호출 방식·재시도 | Adapter, 기본 후보, 재시도 1회 | ADR-010 |
| Requirement | NFR-REL-005, 008 (재시도·Timeout 값) | deployment-architecture.md 6절 | ADR-010 |
| Requirement | FR-MEAL-016 (임시 사진 정리 기준 시간) | 6시간, 15분 주기 | ADR-008 |
