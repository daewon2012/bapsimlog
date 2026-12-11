# 11단계 : 통제 목록과 검증 (Security Controls)

- 작성 : TASK-00000009 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/architecture-security.md` 15.2절
- ID 형식 : `CTRL-{영역}-{NNN}`, 영역 = NET, AUTH, AUTHZ, DATA, SECRET, APP, CLIENT, LOG, SUPPLY (지침서 15.2절). Backup·Privacy는 DATA, Audit·Monitoring은 LOG, Security Operations(Build·Release)는 SUPPLY에 둔다.
- 사용처 : **TASK-00000015**는 2절(기능 번호·계층별 배치)을 보고 각 개발 TASK의 목표·완료 조건에 해당 CTRL과 검증 방법을 넣는다. 배포·운영·테스트 설계(TASK-00000011 ~ 13)는 1절의 "infra"·"운영"·"검증 방법"을 입력으로 쓴다.
- 구현 위치 표기 : `backend` / `mobile` / `infra`(Compose·Caddy·Host) / `운영`(Operator CLI·Runbook) + 계층(EBR / ABR / IA / FD) + 구성 요소. 기능 번호는 [docs/features/README.md](../../features/README.md) 3절.
- 검증 방법 표기 (`.ai/templates/templates/app/TEST.md` 종류 + 점검) : **Unit**(EBR·ABR, Fake Port), **Contract**(IA·API 계약, Fake Gateway), **Integration**(testcontainers Postgres·실제 Gateway 조합, sandbox), **E2E**(sandbox 전체 흐름), **정적 검사**(Lint·설정 파일 검사 Script), **빌드 검사**(Release Package·App 결과물), **배포 후 점검**(Test Host), **운영 점검**(정기 점검표), **감시**(monitoring-design.md MON), **수동**(기기·화면). 괄호 안은 [security-traceability.md](../../security/security-traceability.md) 4.2절 TEST-SEC ID.

## 1. 통제 목록

### 1.1 NET — Network·Host·Container

| ID | 통제 | 구현 위치 (Application / 계층 / 구성 요소) | 기능 번호 · Feature | 근거 정책 | 대응 위협 | 검증 방법 |
|---|---|---|---|---|---|---|
| CTRL-NET-001 | Host에 게시하는 Port는 `edge`만 (Pub 443·80, Test·Stage `EDGE_HTTP_PORT`). `api` 8000·`db` 5432·Docker API 미게시 | infra / FD / `compose.yaml`, Docker | 80-02 · FD-OPS-002 | SEC-NET-002, 003, 009 | THR-023 | 정적 검사 (Compose `ports` 검사) + 배포 후 점검 : 외부 Port Scan (TEST-SEC-035) |
| CTRL-NET-002 | Network 분리 : `front`(edge·api·worker), `back`(api·worker·db, `internal: true`). `edge`는 `back` 미연결, `db`는 외부 통신 불가 | infra / FD / `compose.yaml` | 80-02 · FD-OPS-002 | SEC-NET-001, 003, SEC-AUTHN-018 ⑤ | THR-023, 044, 047 | 정적 검사 + 배포 후 점검 : `edge`→`db` 연결 실패, `db` Outbound 실패 (TEST-SEC-034) |
| CTRL-NET-003 | Host 방화벽 Default Deny Inbound, FW-001 ~ 014 허용·거부 규칙 (zone-design.md 3절) | infra / Host 방화벽 | 80-02 · FD-OPS-002 (배포 설계) | SEC-NET-009, 004, 002 | THR-023, 033 | 배포 후 점검 : 외부 Port Scan, 규칙 목록 대조 (TEST-SEC-035) |
| CTRL-NET-004 | SSH 관리 접근 : Pub은 허용 출처만(방식 OQ-SECARCH-001), Test·Stage는 내부망만, Root 직접 로그인 금지, 접속 시도 제한(Should), Docker API 원격 비활성 | infra / Host `sshd` | 80-02 · FD-OPS-002 | SEC-NET-004, SEC-AUTHN-017 | THR-033, 031 | 배포 후 점검 : `sshd` 설정 확인 Script, 허용 밖 출처 접속 실패 (TEST-SEC-035) |
| CTRL-NET-005 | TLS : Pub `EDGE_TLS_MODE=acme`, TLS 1.2 ~ 1.3, HSTS 1년, `/api/*`·`/health` 평문 요청은 400(전환 안 함), `/web/*`·`/.well-known/*`만 308 전환 | infra / FD / `edge` Caddyfile | 10-10 (Edge) · FD 공통 | SEC-NET-005, 002, SEC-DATA-002 | THR-005, 022 | 배포 후 점검 : TLS 버전·인증서·HSTS·평문 API 거부 (TEST-SEC-036) |
| CTRL-NET-006 | Test·Stage 평문 예외 보호 : `EDGE_TLS_MODE=off`는 `APP_ENV` test·stage에서만 허용(Pub이면 기동 거부), Test 데이터만, 평문 허용은 내부 테스트 App Flavor만 | backend / FD / CF-01 Settings 검증 + infra env + mobile Flavor | 10-01 · CF-01 | SEC-NET-006, SEC-OPS-001 | THR-032 | Unit (Settings 검증 : pub + off → 실패) + 빌드 검사 (CTRL-CLIENT-004와 함께) |
| CTRL-NET-007 | Edge 경로 허용 목록 (`/api/v1/*`, `/health`, `/web/*`, `/.well-known/` 2개) 밖은 404. FastAPI `docs_url`·`redoc_url`·`openapi_url`은 sandbox 외 비활성 | infra / FD / `edge`, backend / FD / App Factory | 10-06, 10-10 · FD 공통 | SEC-NET-008 ⑤, SEC-API-007 | THR-039 | E2E (sandbox Compose : `/docs`·임의 경로 404) (TEST-SEC-037) |
| CTRL-NET-008 | 요청 크기·시간 상한 : 업로드 Route 6MB, 그 밖 64KB, Header 10초, Body 60초/10초, `api` 응답 대기 45초 | infra / FD / `edge` | 10-10, 23-01 · FD 공통 | SEC-NET-008 ②, SEC-API-003 ② | THR-017, 028 | E2E (6MB 초과·64KB 초과 → 413) (TEST-SEC-037, 053) |
| CTRL-NET-009 | 출처 정보 신뢰 전달 : `edge`가 `X-Forwarded-For`를 연결 IP로 덮어씀, `X-Request-Id` 생성. `api`(Uvicorn `forwarded_allow_ips`)는 `FRONT_SUBNET`의 `edge`만 신뢰. `Server` Header 제거 | infra / FD / `edge`, backend / FD / Uvicorn 설정 | 10-06, 10-10 · CF-08, CF-12 | SEC-NET-008 ⑦ ⑧ | THR-034, 001 | E2E (위조 `X-Forwarded-For`가 Rate Limit Key에 쓰이지 않음) |
| CTRL-NET-010 | Outbound 대상 고정 : 외부 호출 주소는 설정값만(User 입력 URL 없음), `db`는 `back`(internal)로 외부 불가. Host Egress 허용 목록은 배포 설계 판단(Should) | backend / IA / 외부 Gateway (IA-MEAL-010, IA-IDENTITY-014, 016, 019), infra | 23-02, 21-01, 21-08 · IA-MEAL-010, IA-IDENTITY-014, 016, 019 | SEC-NET-007, SEC-APP-009 ① | THR-023, 044 | Contract (Gateway가 설정 Base URL만 사용) + 배포 후 점검 (`db` Outbound 실패) |
| CTRL-NET-011 | Container 실행 보안 : 비 Root, `cap_drop: ALL`, `read_only` + `tmpfs`, `no-new-privileges`, Privileged·Docker Socket·Host Network 금지 (`db` 예외는 zone-design.md 5절) | infra / FD / `compose.yaml`, backend Dockerfile | 80-01, 80-02 · FD-OPS-001, 002 | SEC-OPS-006, SEC-NET-001 ④ | THR-044, 028 | 정적 검사 (Compose·Dockerfile 검사 Script) + 배포 후 점검 (`docker inspect`) |
| CTRL-NET-012 | Host 기본 보안 : OS·Docker 보안 업데이트 자동 적용, 불필요 서비스 없음, Docker 그룹 = Operator만, NTP 시각 동기화 | infra / Host | 81 (운영) · FD-OPS-002 | SEC-OPS-005, SEC-AUDIT-004 ⑤ | THR-031, 044 | 운영 점검 (점검표 : 업데이트 상태, Docker 그룹 구성원, 시각 동기화) |
| CTRL-NET-013 | Email Link·App 연결 Domain : Link는 `PUBLIC_BASE_URL`(HTTPS)만, `/.well-known/assetlinks.json`·`apple-app-site-association`은 설정값으로 생성해 HTTPS로만 제공 (`application/json`) | backend / FD / FD-IDENTITY-003, IA-IDENTITY-019 | 21-05 · FD-IDENTITY-003 | SEC-NET-010 | THR-008, 041 | Contract (연결 파일 형식·Content-Type) + 배포 후 점검 (OS 검증 도구) (TEST-SEC-038) |

### 1.2 AUTH — 인증·Login Session

| ID | 통제 | 구현 위치 | 기능 번호 · Feature | 근거 정책 | 대응 위협 | 검증 방법 |
|---|---|---|---|---|---|---|
| CTRL-AUTH-001 | Default Deny 인증 : App Factory가 모든 `/api/v1` Router에 인증 의존성 기본 적용, 인증 전 허용은 api-catalog.md 2절 "없음" 행의 닫힌 목록만. Webhook Router 없음 | backend / IA + FD / 인증 의존성, App Factory | 10-04 · IA-IDENTITY-003, CF-04 | SEC-AUTHN-001, SEC-AUTHZ-001, SEC-API-001, SEC-API-008 | THR-011 | Contract (등록된 모든 Route를 열거해 허용 목록과 대조, 목록 밖 무인증 요청 401) (TEST-SEC-001, 002, 024) |
| CTRL-AUTH-002 | Login Session 발급 : `ACTIVE`만, 로그인마다 기기별 새 Session, 사용·갱신 Credential 256bit 불투명, HMAC-SHA256(SI-08)만 저장, 개인정보 미포함 | backend / EBR-IDENTITY-006, ABR-IDENTITY-001, 002, 006, IA-IDENTITY-009, 018 | 21-01, 21-03, 21-06 | SEC-SESS-001, 006 ①, SEC-DATA-003 ① | THR-005, 006 | Unit (EBR 발급 조건) + Integration (Database에 원문 없음) (TEST-SEC-016, 021) |
| CTRL-AUTH-003 | 요청 인증 : Bearer → HMAC 조회 → Session 상태·만료·Account `ACTIVE`를 매 요청 확인. 만료 = `SESSION_EXPIRED`, 그 밖 = `AUTHENTICATION_REQUIRED`(사유·삭제 사실 비노출) | backend / ABR-IDENTITY-010, IA-IDENTITY-003, 009 | 21-06, 10-04 | SEC-SESS-002, 004, 007, SEC-API-001 | THR-005, 037 | Unit (ABR, FixedClock) + Integration (TEST-SEC-017, 019, 022) |
| CTRL-AUTH-004 | 갱신 Rotation·재사용 감지 : 갱신 Credential 1회용, 행 잠금으로 동시 갱신 1건만, 직전 값 재제시 → Session `REVOKED` + AUDIT-AUTH-006, `renewableUntil` 30일 Sliding, `ACTIVE`만 | backend / EBR-IDENTITY-006, ABR-IDENTITY-011, IA-IDENTITY-009 | 21-06 | SEC-SESS-002, 003, SEC-API-004 ④ | THR-006, 042 | Unit + Integration (동시 갱신·재사용) (TEST-SEC-018) |
| CTRL-AUTH-005 | Login Session 무효화 : Logout(현재), 비밀번호 재설정·Account Deletion(전체), Operator 긴급 무효화(관리 명령 + 운영 Script) | backend / ABR-IDENTITY-008, 012, 015, 관리 명령, 운영 Script | 21-04, 21-07, 21-08, 81 | SEC-SESS-004, SEC-AUTHN-013 ① | THR-005, 036 | Integration (무효화 후 요청 401) (TEST-SEC-013, 019) + 운영 Script `--dry-run` |
| CTRL-AUTH-006 | 여러 기기 로그인 : 상한 없음, 기기별 독립 Session·무효화. 과다 Session은 MON-08 감시 | backend / EBR-IDENTITY-006, ABR-IDENTITY-012 | 21-06, 21-07 | SEC-SESS-005 | THR-005 | Integration (기기 A Logout 후 B 사용 가능) (TEST-SEC-020) |
| CTRL-AUTH-007 | Credential 전달 : `Authorization: Bearer`만(Query·Cookie 미사용), 갱신 Credential은 Body, Credential 응답 `Cache-Control: no-store`, Edge·App Log에 Authorization·Query 미기록 | backend / IA-IDENTITY-001 ~ 004, FD 인증 의존성, infra `edge` Log 설정 | 10-04, 21-01 ~ 21-06 | SEC-SESS-008, SEC-API-001 | THR-005 | Contract (Query Credential 거부, 응답 Header) + Integration (Log 검색) (TEST-SEC-023) |
| CTRL-AUTH-008 | SNS ID Token 검증 : JWKS 서명(`RS256`만), `iss`·`aud`(설정 Client ID)·`exp`(오차 60초)·nonce(Apple SHA-256) 일치, (provider, credentialId) 사용 기록으로 재사용 거부, OS별 provider 허용, (provider, `sub`)로만 식별·SNS Email 미저장 | backend / EBR-IDENTITY-001, 002, 012, ABR-IDENTITY-001, 014, 023, IA-IDENTITY-015, 016, 023, FD-IDENTITY-001, 006 | 21-01, 21-08, 21-11 | SEC-AUTHN-003, 004, SEC-API-004 ④ | THR-003, 004 | Unit (EBR 판정) + Contract (Fake JWKS : 위조 서명·다른 aud·만료·nonce 불일치·재사용) (TEST-SEC-003, 004) |
| CTRL-AUTH-009 | SNS 가입 Ticket : 256bit, Hash 저장, 10분, 1회. 동의·만 14세 확인 후 Account 생성 | backend / EBR-IDENTITY-011, ABR-IDENTITY-002, IA-IDENTITY-015 | 21-01 | SEC-AUTHN-003, SEC-PRIV-003 ② | THR-004 | Unit + Integration (재사용·만료 Ticket 거부) |
| CTRL-AUTH-010 | Email 정규화·형식 : trim → NFC → casefold, ≤ 254자, 형식 검사, 정규화 값 유일 제약 | backend / EBR-IDENTITY-003, IA-IDENTITY-008 · mobile / EBR-IDENTITY-101 (사전 검사) | 21-02, 21-03 | SEC-AUTHN-005 | THR-002 | Unit (EBR) + Integration (대소문자만 다른 가입 중복 처리) (TEST-SEC-005) |
| CTRL-AUTH-011 | 비밀번호 규칙 : 8 ~ 64 Code Point(NFC), Email과 같은 값 거부, 거부 목록(배포 파일) 거부, 조합 강제 없음. App 검사는 편의용 | backend / EBR-IDENTITY-003, IA-IDENTITY-017 · mobile / EBR-IDENTITY-101 | 21-02, 21-04 | SEC-AUTHN-006 | THR-001 | Unit (경계값 7·8·64·65, 거부 목록) (TEST-SEC-006) |
| CTRL-AUTH-012 | 비밀번호 Hash : Argon2id `t=3, m=64MiB, p=4` (하한 OWASP 최소), 로그인 시 `needs_rehash` 재Hash, Thread Pool + Process당 동시 4건, 원문 Log·응답·Audit 금지 | backend / FD-IDENTITY-004, IA-IDENTITY-017, ABR-IDENTITY-003, 006, 008, 014 | 21-02, 21-03, 21-04, 21-08 | SEC-AUTHN-007, SEC-DATA-003 ① | THR-001 | Integration (Database에 원문 없음, Parameter 변경 후 Rehash) (TEST-SEC-007) + 성능 측정 (검증 ≤ 500ms) |
| CTRL-AUTH-013 | 존재 비노출 : 로그인 실패 `INVALID_CREDENTIALS` 하나, `EMAIL_NOT_VERIFIED`는 비밀번호 일치 시만, 가입·재설정 요청 같은 202, 이미 가입 Email엔 안내 메일, 없는 Email도 `dummy_verify` | backend / ABR-IDENTITY-003, 004, 006, 007, IA-IDENTITY-017 | 21-02, 21-03, 21-04 | SEC-AUTHN-008 | THR-002 | Unit (ABR 응답 동일) + Integration (응답 Body·Status 비교) (TEST-SEC-008) |
| CTRL-AUTH-014 | 로그인 실패 제한 : 정규화 Email Keyed Hash 카운터(연속 5회 → 15분, 성공·재설정 시 0, 영구 잠금 없음, 없는 Email도 계산) + 출처 실패 100회/시간. 재인증·Web 삭제 Form 실패 포함 | backend / EBR-IDENTITY-008, ABR-IDENTITY-006, 014, 020 + Database 카운터 | 21-03, 21-08 | SEC-AUTHN-009, SEC-AUTHN-014, SEC-APP-006 | THR-001, 038 | Unit (EBR 판정, FixedClock) + Integration (TEST-SEC-009) |
| CTRL-AUTH-015 | Email Link : 256bit, HMAC(SI-09) 저장, 24시간·1시간, 용도 확인, 조건부 UPDATE 1회, 재발송 시 이전 `SUPERSEDED`, 무효 사유 비노출, 재설정 Link는 저장 성공 시 `USED`, Log·Referer 유출 방지 | backend / EBR-IDENTITY-007, ABR-IDENTITY-004, 005, 007, 008, 009, IA-IDENTITY-010, 018, 019 | 21-02, 21-04, 21-05 | SEC-AUTHN-010 | THR-008 | Unit (상태 전이) + Integration (동시 2회 처리 1건 성공, 만료·대체·변조 거부) (TEST-SEC-010) |
| CTRL-AUTH-016 | Link 처리와 로그인 상태 분리 : Link 처리로 Session 발급·Account 전환 없음, 대상 Email Mask 표시 | backend / ABR-IDENTITY-005, 008, 009 · mobile / ABR-IDENTITY-105, IA-IDENTITY-103 | 21-05 | SEC-AUTHN-011, SEC-DEVICE-005 ③ | THR-008 | Unit (mobile ABR : 현재 Session 불변) + 수동 (TEST-SEC-011) |
| CTRL-AUTH-017 | 메일 발송 제한 : Email·용도 60초·5회/시간·10회/일 + 출처 20회/시간 + Account 생성 출처 10회/시간(RL-03), 없는 Email도 계산, 같은 응답 | backend / EBR-IDENTITY-008, ABR-IDENTITY-003, 004, 007 + Database 카운터 | 21-02, 21-04 | SEC-AUTHN-012, SEC-APP-006, SEC-API-009 ② | THR-009, 013 | Unit + Integration (61초 전 재요청·6번째 요청 미발송) (TEST-SEC-012) |
| CTRL-AUTH-018 | 재설정 후 처리 : 모든 Session `REVOKED(PASSWORD_RESET)`, 다른 재설정 Link `SUPERSEDED`, 실패 카운터 0, 변경 알림 메일, 자동 로그인 없음 | backend / ABR-IDENTITY-008 | 21-04 | SEC-AUTHN-013 | THR-005 | Integration (재설정 후 다른 기기 Session 401) (TEST-SEC-013) |
| CTRL-AUTH-019 | Account Deletion 재인증 : 비밀번호 또는 같은 SNS(`sub` 일치), Grant 256bit·Hash·Session 묶음·5분·1회, 실패는 CTRL-AUTH-014 계산 | backend / EBR-IDENTITY-009, ABR-IDENTITY-014, 015, IA-IDENTITY-004, 012 · mobile / ABR-IDENTITY-108 | 21-08 | SEC-AUTHN-014, SEC-API-004 ④ | THR-036, 004 | Unit + Integration (재인증 없음·5분 경과·다른 SNS·다른 Session 거부) (TEST-SEC-014) |
| CTRL-AUTH-020 | 미인증 Account : `PENDING_VERIFICATION`에 Session 미발급, 7일 경과 자동 삭제(1시간 주기) | backend / EBR-IDENTITY-005, ABR-IDENTITY-006, 018, IA-IDENTITY-007 | 21-03, 21-09 | SEC-AUTHN-015 | THR-013 | Unit + Integration (FixedClock 7일) (TEST-SEC-015) |
| CTRL-AUTH-021 | Identity 분리 : App API에 운영 기능 없음, User Session으로 운영 작업 불가, Credential 종류별 다른 값·저장 위치. MFA 미적용(N/A) — 관리자 Web·결제 도입 시 재검토 | backend / IA 전체 Router 구성, 운영 | 10-04, 80 | SEC-AUTHN-002, 016 | THR-031 | Contract (Route 목록에 운영 기능 없음) (TEST-SEC-029) + 설계 검토 |
| CTRL-AUTH-022 | Database 계정 분리 : Application 계정 DML만(DDL·Role 생성 없음), Migration 계정 Schema 소유, 운영 조회 계정 SELECT만, `postgres` 기본 계정 비밀번호 Secret 값, `pg_hba` scram-sha-256(Trust 없음) | infra / `db` 초기화 Script, backend `migrate` | 10-05, 80-02 · FD-OPS-002 | SEC-AUTHN-018, SEC-OPS-002 | THR-047, 023 | Integration (Test Host : Credential 없는 접속 거부, Application 계정 DDL 실패) (TEST-SEC-032) |
| CTRL-AUTH-023 | 외부 호출 인증·TLS : 인증서·Host 이름 검증(httpx `verify` 끄기 금지, SMTP STARTTLS 필수), 서비스·환경별 Credential, Timeout, 제공자 사용량 상한 설정 | backend / IA-MEAL-010, IA-IDENTITY-014, 016, 019, FD-MEAL-004, FD-IDENTITY-001, 002 | 21-01, 21-02, 21-08, 23-02 | SEC-AUTHN-019, SEC-NET-005 ④, SEC-DATA-002 | THR-003, 022 | 정적 검사 (Ruff·grep : `verify=False` 금지) + Integration (자체 서명 인증서 Mock 서버 연결 실패) (TEST-SEC-033) |
| CTRL-AUTH-024 | 발송 메일 위조 방지 : 발송 Domain SPF·DKIM·DMARC, 메일 Link는 `PUBLIC_BASE_URL`만, 메일에 비밀번호·Session 없음 | infra / DNS (발송 Domain), backend / IA-IDENTITY-019 | 21-02, 21-04 · FD-IDENTITY-002 | SEC-AUTHN-020 | THR-010 | Unit (Template Link 주소) + 배포 후 점검 (DNS 기록 확인) |
| CTRL-AUTH-025 | Operator Host 인증 : 개인 계정, Pub은 SSH Key(Passphrase) 기본, 비밀번호 방식은 `env.<환경>.local`만, Root 직접 로그인 금지, 환경별 다른 Credential | infra / Host, 운영 / 배포 Script | 80-02, 81 · IA-OPS-002 | SEC-AUTHN-017, SEC-OPS-002 | THR-031, 033 | 배포 후 점검 (`sshd` 설정) + 운영 점검 |

### 1.3 AUTHZ — 인가

| ID | 통제 | 구현 위치 | 기능 번호 · Feature | 근거 정책 | 대응 위협 | 검증 방법 |
|---|---|---|---|---|---|---|
| CTRL-AUTHZ-001 | `RequesterContext` 단일 출처 : Account ID는 Login Session에서만, 모든 User Use Case 입력에 필수, Body·Query·Header의 Account 식별자 무시·거부 | backend / IA 인증 의존성, ABR 전체 Use Case | 10-04 · CF-04, ABR-PROFILE-*, ABR-MEAL-*, ABR-QUOTA-003, ABR-INTAKE-* | SEC-AUTHZ-002 ②, SEC-AUTHZ-006 | THR-011, 012 | Unit (ABR : Context 없으면 호출 불가) + Contract (Body에 accountId → 422) (TEST-SEC-027) |
| CTRL-AUTHZ-002 | 소유 조건 강제 : User 데이터 Repository Port Method는 `account_id` 필수, 조회·수정·삭제·목록·집계에 항상 조건, 하위 Resource는 상위 소유 확인, 조회 범위 고정(날짜·월) | backend / IA-MEAL-005, 006, 007, IA-PROFILE-003, IA-INTAKE-003, 004, IA-QUOTA-004 | 22-01, 23-01 ~ 23-09, 24-03, 25-01, 25-02 | SEC-AUTHZ-002, SEC-API-002, SEC-API-003 ③ | THR-011, 049 | Integration (User A로 User B Resource 조회·수정·삭제 → 404, 0건 변경) (TEST-SEC-025) |
| CTRL-AUTHZ-003 | 다른 Account = 없음 : 같은 404 코드·Body, 판정용 존재 확인(Boolean)으로 AUDIT-AUTHZ-001만 기록 | backend / ABR-MEAL-002, 005 ~ 015, IA Gateway | 23-01 ~ 23-08 | SEC-AUTHZ-003 | THR-011 | Integration (응답 동일 + Audit 생성) (TEST-SEC-025, 066) |
| CTRL-AUTHZ-004 | Account 상태 기반 접근 : 매 요청 `ACTIVE` 확인, `PENDING_VERIFICATION` Session 없음, `DELETING` 전부 거부 + AUDIT-AUTHZ-002, `ACTIVE` 복귀 없음 | backend / EBR-IDENTITY-005, ABR-IDENTITY-010 | 21-06, 21-08 | SEC-AUTHZ-005 | THR-037 | Integration (TEST-SEC-022) |
| CTRL-AUTHZ-005 | Meal Photo 접근 : Bearer + 소유(Meal Record·Draft 경유) + 상태(`DISCARD_PENDING`·삭제 제외) 확인 후 `api` Stream. 공개 URL·서명 URL·`edge` 정적 제공 없음, `image/jpeg`·nosniff·`private, no-store` | backend / ABR-MEAL-013, IA-MEAL-003, 007, 008, FD-MEAL-002 · infra (`edge` 미Mount) | 23-06 | SEC-AUTHZ-004, SEC-FILE-003 ④ | THR-011 | Integration (다른 Account·삭제 사진 404, 응답 Header) (TEST-SEC-026) |
| CTRL-AUTHZ-006 | 비용 기능 한도 : QuotaPort 예약(조건부 UPDATE `used+reserved<limit`) → 확정·반환, (Account, Idempotency-Key) 유일, 만료 예약 1분 회수, Daily AI Call Cap 같은 방식, `ACTIVE`만 | backend / EBR-QUOTA-001, 002, ABR-QUOTA-001, 002, 004, IA-QUOTA-001, 004, 005, ABR-MEAL-003, 004, 019 | 24-01, 24-02, 24-04, 23-02, 23-07 | SEC-AUTHZ-008, SEC-API-004 ③, SEC-API-009 ① | THR-013, 043 | Unit (EBR) + Integration (동시 31요청 → 30건 예약, 재전송 이중 차감 없음) (TEST-SEC-028) |
| CTRL-AUTHZ-007 | Operator 특권 관리 : Operator = Host Credential 보유자, 개인 데이터 조회·추출은 목적·대상 필수 운영 Script + 읽기 전용 운영 조회 계정 + AUDIT-OPS-006, 추출 파일 암호화·즉시 삭제, Database 직접 수정 금지(Runbook 예외 기록), App에 관리자 기능 없음 | 운영 / Operator CLI (81), infra `db` 계정 | 81 · IA-OPS-002 | SEC-AUTHZ-007, SEC-DATA-008 | THR-031, 046 | 운영 Script 테스트 (목적 인자 없으면 거부, 기록 생성) (TEST-SEC-040) + 운영 점검 |
| CTRL-AUTHZ-008 | SNS 연결 해제 실패 처리 (OQ-FEAT-010) : Kakao는 Admin Key로 자동 재시도, Apple·Google `PERMANENT_FAILURE` 또는 재료 없음 → Cleanup Task `NEEDS_OPERATOR`. Operator는 `ops cleanup-tasks` Script로 목록(Provider·Task ID만) 확인 → 해제 불가 확인 후 `MANUAL_CLOSED` + 사유 기록(AUDIT-OPS-007), 연결 해제 값·SNS Token 저장 안 함 | backend / EBR-IDENTITY-010, ABR-IDENTITY-016, 017, 024, IA-IDENTITY-013, 014 · 운영 Script | 21-08, 21-11, 81 | SEC-PRIV-007 ⑤, SEC-DATA-007 ④ | THR-045 | Unit (ABR : 결과별 Task 상태) + Contract (Fake Unlink Gateway 3종) (TEST-SEC-070) + 운영 Script `--dry-run` |

### 1.4 DATA — 데이터 보호·Backup·개인정보

| ID | 통제 | 구현 위치 | 기능 번호 · Feature | 근거 정책 | 대응 위협 | 검증 방법 |
|---|---|---|---|---|---|---|
| CTRL-DATA-001 | 데이터 등급 표시 : Database 설계의 모든 Column에 등급(R / C / I / P) 표시, 새 항목은 FR 근거·등급 결정 후 추가 | 설계 / Database 설계 (TASK-00000010) | 20-01 ~ 25-02 (Table 정의) | SEC-DATA-001, SEC-PRIV-002 ① | THR-020 | 설계 검토 (Database 설계 Checklist : 등급 없는 Column 0개) |
| CTRL-DATA-002 | 저장 데이터 보호 : 비밀번호 Argon2id, Credential·Link HMAC, Backup 암호화, Pub Host Disk 암호화(권장, 불가 시 RISK-SEC-007 수용 기록), C 등급 Column 암호화 안 함(재검토 계기 : 민감정보 해당 확인) | backend / FD-IDENTITY-004, 005 · infra / Pub Host Disk | 21-xx, 80-02 | SEC-DATA-003, SEC-PRIV-005 ② | THR-024 | Integration (Database에 R 등급 원문 없음) + 배포 후 점검 (Disk 암호화 상태 또는 수용 기록) |
| CTRL-DATA-003 | AI 전송 최소화 : 재인코딩 사진 또는 음식 이름·양 텍스트만, Account·Email·기기·위치·식사 일시 미전송, 요청 추적 값은 1회성 UUID, 제공자 조건(학습 미사용·보관·국외 고지, WA-54) | backend / IA-MEAL-010, FD-MEAL-004 | 23-02, 23-03, 23-07 | SEC-DATA-005 ① ~ ③, SEC-PRIV-004 ① | THR-020, 018 | Contract (Fake 수신 서버가 받은 Body·Header에 금지 항목 0건) (TEST-SEC-059) |
| CTRL-DATA-004 | 보관 기간 자동 파기 : data-protection-design.md 7절 주기 작업(미인증 7일, Session 30일, Link 7일, 임시 사진 24시간 상한, Audit·Deletion Record 1년 등), 복구 불가 삭제, 실패 시 Job 재시도 → Cleanup Task | backend / worker (CF-11), ABR-IDENTITY-018, 019, ABR-MEAL-016, ABR-QUOTA-004, CF-09 정리 | 10-07, 10-09, 21-09, 23-09, 24-04 | SEC-DATA-006, SEC-PRIV-008, SEC-SESS-006 ②, SEC-AUDIT-006 | THR-032 | Integration (FixedClock : 기간 경과 행·파일 삭제) (TEST-SEC-060) |
| CTRL-DATA-005 | Account Deletion 파기 : 재인증 후 한 Transaction(`DELETING` + 전체 Session `REVOKED` + Audit + Job) → Module별 purge Job → 사진 삭제 → SNS 연결 해제(Kakao·Apple 필수, Google 권장) → Account 제거 + Deletion Record(ID·일시만) | backend / ABR-IDENTITY-015, 016, 017, ABR-PROFILE-005, ABR-MEAL-018, ABR-QUOTA-005, IA Job Handler | 21-08, 22-02, 23-09, 24-04 | SEC-DATA-007, SEC-PRIV-007 ③ ⑤, SEC-PRIV-008 | THR-035, 045 | E2E (삭제 후 Account ID로 Database·저장소 검색 0건, Deletion Record·Audit 제외) (TEST-SEC-061, 070) |
| CTRL-DATA-006 | App 밖 Account Deletion 경로 : `/web/account-deletion` (Email Account : 비밀번호 + Form Token → CTRL-DATA-005 흐름). SNS Account(WA-62) : Web SNS 로그인(Authorization Code, scope `openid`, state·nonce 10분 1회 + `__Host-` Browser 결합 Cookie) → ID Token 검증(CTRL-AUTH-008) → Web 삭제 확인 결과(5분·1회·같은 Browser) → 최종 확인 + Form Token → CTRL-DATA-005 흐름. 연결 해제용 Token은 암호화 최대 5분 보관 후 폐기 | backend / EBR-IDENTITY-012, ABR-IDENTITY-020, 022, 023, 024, IA-IDENTITY-006, 012, 021, 022, 023, FD-IDENTITY-006 | 21-11 | SEC-PRIV-007 ④ | THR-038 | E2E (Web 삭제 → 로그인 불가) |
| CTRL-DATA-007 | Backup 암호화 : `pg_dump` 출력을 바로 공개 Key 암호화(Host엔 공개 Key만), 개인 Key Offline 분리. Meal Photo Backup을 하기로 하면 같은 방식 (SEC-BACKUP-006 TBD) | 운영 / Backup Script (81) | 81 | SEC-BACKUP-001, 006, SEC-DATA-003 ① | THR-024 | 운영 점검 (Key 없이 열기 실패, Host에 개인 Key 없음) (TEST-SEC-058) |
| CTRL-DATA-008 | Backup 위치·보관·무결성 : 운영 Database Disk와 다른 위치(Host 밖 권장, WA-56), 14일 보관·만료 자동 삭제, SHA-256 기록·복원 전 대조, 실패 MON-13 | 운영 / Backup Script, infra Z-BACKUP | 81 | SEC-BACKUP-002, 004, 005 | THR-024 | 운영 점검 (복원 연습, 무결성 대조) |
| CTRL-DATA-009 | 복원 통제 : Operator만 Runbook으로, 복원 후 서비스 개방 전 Account Deletion Record 기준 재삭제, 기록 AUDIT-OPS-005 | 운영 / 복원 Script (81), backend 관리 명령(재삭제) | 81 | SEC-BACKUP-003, 004 | THR-025, 024 | Test Host 연습 (삭제 전 Backup 복원 → 재삭제·로그인 불가) (TEST-SEC-062) |
| CTRL-DATA-010 | 환경 데이터 분리 : sandbox·Test·Stage는 Test 데이터만, Pub 데이터 복사 금지, Pub Backup 복원 검증은 EXC-SEC-002 조건(`EXTERNAL_SENDING_DISABLED=true`, 검증 후 삭제, 기록) | 운영 / Runbook, backend / CF-01 설정 (외부 발송 차단 Flag) | 10-01, 81 | SEC-DATA-009, SEC-NET-006 ② | THR-032 | Unit (Flag 켜면 Mail·AI·Unlink Gateway 호출 0건) + 운영 점검 |
| CTRL-DATA-011 | 수집 최소화·동의 : SNS Scope 최소(OpenID, Profile·Email 미요청·미저장), 필수 동의 2개 + 만 14세 확인을 Account 생성 전, 동의 문서 버전·시각 저장, 중요 변경 시 재동의(WA-64 : 재동의 기준 버전 비교, 동의 전 `ESSENTIAL` 외 요청 403 `CONSENT_RENEWAL_REQUIRED`, 재동의 이력 추가 + AUDIT-USER-005) | backend / EBR-IDENTITY-004, 013, ABR-IDENTITY-002, 003, 010, 013, 021, 025, IA-IDENTITY-003, 004, 005, 020 · mobile / ABR-IDENTITY-109, IA-IDENTITY-107, FD-IDENTITY-101, 102 | 21-01, 21-02, 21-10, 21-12 | SEC-PRIV-002, 003, SEC-DATA-005 ④ | THR-020 | Unit (EBR 동의 판정) + Integration (동의 없이 Account 생성 0건, 모든 Account에 버전·시각) (TEST-SEC-068) |
| CTRL-DATA-012 | 고지·위탁 관리 : 약관·처리 방침 Web(W7)·App 열람, 처리 방침 항목(위탁·국외 이전·Backup 14일·보안 기록 1년·위치 미수집), Store 신고 일치, 적용 규정 목록 관리, AI·메일 제공자 변경 전 방침 갱신 | backend / IA-IDENTITY-006, 020, ABR-IDENTITY-021 · 운영 / 출시 Checklist | 21-10, 80-05 | SEC-PRIV-001, 004 ② ③ ⑤, 005, 006 | THR-020 | 수동 (로그인 전·후 열람) (TEST-SEC-069) + 출시 Checklist 검토 |

### 1.5 SECRET — Secret

| ID | 통제 | 구현 위치 | 기능 번호 · Feature | 근거 정책 | 대응 위협 | 검증 방법 |
|---|---|---|---|---|---|---|
| CTRL-SECRET-001 | Secret 위치·환경 분리 : `env.test.local`·`env.pub.local`(·`env.stage.local`)에만, `.gitignore`, `env.example` Key만, `env.sandbox` 가짜 값, 환경별 다른 값(값 출력 없는 Hash 비교) | infra / `src/env.*`, `.gitignore`, 배포 Script | 10-01, 80-01 | SEC-SECRET-001 ① ~ ③, 002 ①, 003 | THR-021, 032 | 정적 검사 (`git check-ignore`, env.example 값 없음, test·pub 값 불일치) (TEST-SEC-039) |
| CTRL-SECRET-002 | Host 배치·주입 : 배포 Script가 SSH로 `{DEPLOY_DIR}/secrets/`(700)에 서비스별 파일(600) 기록, Compose `env_file`로 필요한 Container에만(secret-controls.md 2절), Key 파일은 Read-only Mount | 운영 / 배포 Script, infra `compose.yaml` | 80-02 · FD-OPS-002 | SEC-SECRET-002, 005 | THR-021, 044 | 정적 검사 (`db`에 AI Key 없음 등 Container별 Key 대조) + 배포 후 점검 (권한) |
| CTRL-SECRET-003 | 산출물 Secret 금지·Scan : Dockerfile Secret 금지, `.dockerignore`, Package 허용 목록, 저장소·Image(`docker save`)·Package Secret Scan 0건이어야 빌드 계속 | 운영 / `build-package.ps1` (80-01), backend Dockerfile | 80-01 · FD-OPS-001 | SEC-SECRET-001 ④ ⑤, SEC-TEST-002, SEC-OPS-004 ② | THR-021 | 빌드 검사 (TEST-SEC-031) |
| CTRL-SECRET-004 | S1 App Secret 금지 : `--dart-define` 공개 값만, App은 AI·메일 직접 호출 없음, 빌드 후 AAB·IPA Secret Scan | mobile / CF-01 (Build 설정), 운영 / App 빌드 Script | 10-01, 80-05 · FD-OPS-003 | SEC-SECRET-004, SEC-TEST-004 | THR-040 | 빌드 검사 (TEST-SEC-030) |
| CTRL-SECRET-005 | Secret 출력 금지 : pydantic `SecretStr`, 설정 오류에 Key 이름만, Health·오류에 환경 변수 없음, Script는 Secret을 명령 인자로 넘기지 않고 `--dry-run`·오류 출력 Mask | backend / FD CF-01, 운영 Script | 10-01, 10-02, 80 | SEC-SECRET-008, 002 ④ | THR-027, 021 | Unit (Settings `repr`에 값 없음) + 운영 Script 테스트 (`--dry-run` 출력 검색) (TEST-SEC-041) |
| CTRL-SECRET-006 | 교체 : SI-08 현재·이전 Key 병행 조회(무중단), SI-09 교체 시 진행 중 Link 무효 허용, 그 밖 교체 + 재기동, 교체 Runbook·기록(AUDIT-OPS-004) | backend / IA-IDENTITY-018 (Key 목록), 운영 Runbook | 21-06, 81 | SEC-SECRET-006 | THR-021 | Unit (이전 Key Hash로 조회 성공, 갱신 후 현재 Key) + 운영 점검 |
| CTRL-SECRET-007 | 유출 대응 : 제공자 폐기 → 교체, SI-08은 병행 없이 교체(전체 재로그인), SI-01·02는 접근 기록 확인, SI-03은 사용량 확인·상한, 영향·유출 판단 | 운영 / Runbook (81) | 81 | SEC-SECRET-007 | THR-021 | 운영 연습 (교체 절차 Dry Run) |
| CTRL-SECRET-008 | 인증서 : Caddy ACME 자동 발급·갱신, Private Key는 `edge-data`(edge만), 만료 14일 전 경보(MON-12) | infra / `edge` | 80-02 | SEC-SECRET-009 | THR-048 | 배포 후 점검 (인증서 만료일) + 감시 (MON-12) |
| CTRL-SECRET-009 | App 서명 Key·Store 계정 : 저장소 밖 + 암호화 Offline Backup, Play App Signing, Console 계정 2단계 인증, `key.properties`·Keystore Git 제외 | 운영 / App 빌드 환경 (개발 PC, macOS) | 80-05 · FD-OPS-003 | SEC-SECRET-010, SEC-SECRET-005 | THR-029, 040 | 정적 검사 (Git에 Keystore 없음) + 운영 점검 |
| CTRL-SECRET-010 | Backup Key 분리 : 복호화 개인 Key(SI-11)는 Host·Backup 저장소에 두지 않고 Operator Offline 2부, Host엔 공개 Key만 | 운영 / Backup Script | 81 | SEC-SECRET-011, SEC-BACKUP-001 | THR-024 | 운영 점검 (Host·Backup 위치에 개인 Key 없음) |
| CTRL-SECRET-011 | 접근 최소화 : Operator만 Secret 접근, Agent는 sandbox·test만, Script의 stage·pub 실행은 대화형 확인 또는 `--confirm-env`, Secret을 문서·채팅으로 전달 금지 | 운영 / 배포·운영 Script | 80-02, 81 | SEC-SECRET-005, 003 | THR-021 | 운영 Script 테스트 (비대화형 `--env env.pub` 확인 인자 없이 → 거부) |

### 1.6 APP — Application 입력·출력·파일

| ID | 통제 | 구현 위치 | 기능 번호 · Feature | 근거 정책 | 대응 위협 | 검증 방법 |
|---|---|---|---|---|---|---|
| CTRL-APP-001 | IA 형식 검증 : Pydantic DTO(타입·길이·열거값·`extra="forbid"`), 제어 문자 거부, NFC 정규화 후 길이, IANA 시간대, Content-Type 허용 목록, 배열 상한(Food Item 20, 동의 5), 조회 범위 고정 | backend / IA 모든 Controller, FD CF-05 | 10-03 · 모든 IA Controller | SEC-APP-001, SEC-API-003 ① ③ ④ | THR-014, 049 | Contract (경계값·위반 값·알 수 없는 Field·허용 외 Content-Type → 400/422, 저장 0건) (TEST-SEC-042, 053) |
| CTRL-APP-002 | EBR 업무 규칙 검증 : Goal 1,000 ~ 5,000, 양 0 초과 5,000g, Direct Entry Calorie 0 ~ 5,000·Macro 0 ~ 1,000·이름 1 ~ 50, Manual Entry 1 ~ 200, 식사 일시 규칙, 상태 전이 | backend / EBR-PROFILE-001, EBR-MEAL-002 ~ 007, EBR-SHARED-* · mobile / EBR-*-101 (사전 안내) | 20-01, 22-01, 23-xx | SEC-APP-001 | THR-012, 014 | Unit (EBR 경계값) |
| CTRL-APP-003 | Mass Assignment·Server 계산 값 : 요청 DTO에 Account 식별자·상태·합계·Value Source·version·시각·사진 경로 Field 없음, Server가 계산·결정 | backend / IA-MEAL-012 (Mapper), EBR-MEAL-003, IA 전체 DTO | 23-02 ~ 23-07, 22-01 | SEC-APP-005, SEC-AUTHZ-006 | THR-012 | Contract (해당 Field 포함 요청 → 422, 저장 값 불변) (TEST-SEC-027) |
| CTRL-APP-004 | Injection 방지 : SQLAlchemy Parameter Binding만(문자열 결합 SQL 금지), 동적 정렬·Filter 없음, 사용자 입력으로 Shell 실행 금지, Script 인자 배열 전달 | backend / IA Gateway 전체, 운영 Script | 10-05, 80, 81 | SEC-APP-002 | THR-014 | 정적 검사 (Ruff `S` 규칙 : S608·S602·S603 등, ShellCheck·PSScriptAnalyzer) + Integration (SQL Injection Payload 저장 시 문자열 그대로) (TEST-SEC-043) |
| CTRL-APP-005 | 출력 Encoding : Jinja2 `autoescape` 켬, Web 페이지에 User 데이터 미표시(Mask Email만), JavaScript 없음, mobile은 User·AI 문자열을 Text Widget으로만 표시(HTML·Markdown 해석 없음) | backend / IA-IDENTITY-006, FD-IDENTITY-003 · mobile / FD-MEAL-104, FD-INTAKE-101 | 21-05, 21-08, 21-10, 23-xx (mobile) | SEC-APP-003 | THR-015 | Integration (XSS Payload가 Escape되어 출력) + 수동 (App 화면) (TEST-SEC-044) |
| CTRL-APP-006 | CSRF (Web Form) : GET 상태 변경 없음, POST는 Server 저장 1회용 Form Token(30분, 용도·대상 묶음) + `Origin`·`Sec-Fetch-Site` 확인. API는 Cookie 미사용 → CSRF 불필요 | backend / IA-IDENTITY-006, 021, ABR-IDENTITY-005, 008, 020, 024 | 21-05, 21-11 | SEC-APP-004 | THR-016, 038 | Integration (Token 없음·재사용·다른 Origin 제출 → 거부) (TEST-SEC-045) |
| CTRL-APP-007 | CORS 미허용 : CORS Middleware 없음, `Access-Control-Allow-*` Header 미전송, Web 페이지는 같은 Origin Server 렌더링 | backend / FD App Factory, infra `edge` | 10-03 | SEC-API-005 | THR-016 | Contract (다른 Origin Preflight에 허용 Header 없음) (TEST-SEC-055) |
| CTRL-APP-008 | Rate Limit : entry-point-controls.md 2절 RL-01 ~ 11 (출처 = FD Middleware Token Bucket, Account·Email = ABR + Database 카운터), 초과 시 일반 안내 + AUDIT-SEC-002(창당 1회) | backend / FD Middleware (CF-12), ABR-IDENTITY-003, 004, 006, 007, 011, 014, ABR-MEAL-001, 002, ABR-QUOTA-001 | 10-10, 21-xx, 23-01, 23-02 | SEC-APP-006, SEC-API-009 ①, SEC-NET-008 ③ | THR-001, 009, 013, 028, 038 | Integration (각 RL 초과 → 429 + Audit) (TEST-SEC-046) |
| CTRL-APP-009 | 오류 처리 : RFC 9457 Problem Details + `code`·`errorId`만, Stack·SQL·경로·외부 오류 원문·버전 없음, 전역 Handler, 예외 시 거부 쪽으로 종료, Pub `debug=False` | backend / FD 전역 Handler, IA Error Mapper (CF-03) | 10-03 | SEC-APP-007, SEC-AUTHZ-001 (Fail Securely), SEC-OPS-001 ② | THR-027, 039 | Contract (강제 예외 → 500 Body에 내부 정보 없음, errorId로 Log 연결) (TEST-SEC-047) |
| CTRL-APP-010 | AI·외부 응답 불신 : 고정 System 지시와 User 데이터 구역 분리, 구조화 출력 JSON Schema 검증, 값 범위(Food Item ≤ 20, 이름 1 ~ 50, 양 0 초과 5,000, Calorie 0 ~ 5,000, Macro 0 ~ 1,000) 위반 → 인식 실패, 응답으로 기능 호출·URL 접근 없음. SNS·SMTP 응답도 형식 검증 | backend / IA-MEAL-010 (ACL), EBR-MEAL-004, IA-IDENTITY-014, 016, 019 | 23-02, 23-03, 23-07 | SEC-APP-008 | THR-019 | Unit (EBR 범위 판정) + Contract (Fake AI : 지시문 사진·텍스트, Schema 밖·범위 밖 응답 → 저장 0건) (TEST-SEC-048) |
| CTRL-APP-011 | Path Traversal·SSRF : 사진 저장 Key = Server 생성 UUIDv4, 경로 = 설정 Root + `{앞 2자리}/{key}.jpg`, 정규화 후 Root 안인지 확인, 요청 값으로 경로 생성 안 함, 식별자는 UUID Parse, User URL 가져오기 없음 | backend / IA-MEAL-008, FD-MEAL-002, IA-MEAL-003 | 23-01, 23-06, 23-09 | SEC-APP-009, SEC-FILE-003 ① | THR-030 | Contract (경로 문자 포함 식별자 → 422/404) + Unit (경로 생성) (TEST-SEC-049) |
| CTRL-APP-012 | Meal Photo 업로드 검증 : Edge 6MB + App 5MB(Stream 중 초과 즉시 중단), `image/jpeg` Part 1개, Magic Byte(JPEG), Decode 전 픽셀 상한(긴 변 4,096px·`MAX_IMAGE_PIXELS`), 처리 시간 상한, 실제 Decode 성공, 파일 이름 무시, 임시 이름 → 원자 Rename, 거부 시 AUDIT-SEC-003 | backend / IA-MEAL-001, 009, EBR-MEAL-001, ABR-MEAL-001, 002, FD-MEAL-003 | 23-01 | SEC-FILE-001, SEC-API-003 ② | THR-017 | Integration (위장 형식·손상·Bomb·5MB 초과 거부, 임시 파일 잔존 없음) (TEST-SEC-050) |
| CTRL-APP-013 | 메타데이터 제거 재인코딩 : Pillow Decode → 방향 보정 → EXIF·XMP 등 모든 메타데이터 없이 JPEG 재인코딩 → 저장·AI 전송은 재인코딩본만 (원본 Byte 미저장 → Malware 검사 N/A 근거) | backend / IA-MEAL-009, FD-MEAL-003 | 23-01 | SEC-FILE-002 ②, SEC-FILE-005, SEC-PRIV-010 | THR-018, 017 | Integration (GPS EXIF 사진 → 저장본·AI 전송본에 위치 없음) (TEST-SEC-051) |
| CTRL-APP-014 | 저장 파일 보호 : `meal-photos`는 `api`·`worker`만 Mount, Web 공개 경로 밖, 파일 0640·실행 권한 없음, 업로드 파일을 Code로 해석하지 않음, 제공 시 Content-Type 고정 | backend / FD-MEAL-002, infra `compose.yaml` | 23-01, 23-06 | SEC-FILE-003 ② ③ ④ | THR-017, 030 | 정적 검사 (Compose Mount 대상) + Integration (파일 권한) |
| CTRL-APP-015 | 임시 사진·Draft 정리 : Draft 6시간 만료, `TEMPORARY` 사진 15분 주기 정리(상한 24시간), 실패 Job 재시도 | backend / ABR-MEAL-010, 016, IA-MEAL-004 (worker) | 23-05, 23-09 | SEC-FILE-004 | THR-018 | Integration (FixedClock : 24시간 내 정리) (TEST-SEC-052) |
| CTRL-APP-016 | 멱등·중복 : Meal Record 저장은 `sourceDraftId` 유일, AI 호출 API는 `Idempotency-Key`(Account, Key) 유일, 삭제·목표 저장·Account Deletion 멱등 | backend / ABR-MEAL-008, 009, 015, 019, ABR-QUOTA-001, FD-MEAL-001, FD-QUOTA-001 | 23-04, 23-07, 23-08, 24-01, 21-08 | SEC-API-004 ① ② ③ | THR-043 | Integration (같은 요청 재전송 → 1건·1회 차감) (TEST-SEC-054) |
| CTRL-APP-017 | App 버전 확인 : `X-App-Version` < `MIN_SUPPORTED_APP_VERSION` → 426 `UNSUPPORTED_APP_VERSION` (`app-compatibility` 제외), 권한 근거로 쓰지 않음 | backend / FD Middleware (CF-12) · mobile / IA-IDENTITY-104 (업데이트 화면) | 10-10 | SEC-API-006 | THR-050 | Contract (최소 버전 미만 → 426) (TEST-SEC-056) |
| CTRL-APP-018 | Health 노출 최소화 : 공개 `/health`는 `{"status":"ok"}`·503만, 상세는 Container 내부 명령만, 어떤 출력에도 Secret·환경 변수·내부 주소 없음 | backend / FD Health (CF-08) | 10-06 | SEC-API-007 | THR-039 | Contract (응답 Field 1개) (TEST-SEC-057) |
| CTRL-APP-019 | 보안 Header : 공통(`edge`) nosniff·`-Server`·HSTS(Pub) / API(`api`) 개인 데이터 `Cache-Control: no-store`, 정확한 Content-Type / Web(`api`) CSP `default-src 'none'; style-src 'self'; img-src 'self'; form-action 'self'; frame-ancestors 'none'; base-uri 'none'`, `X-Frame-Options: DENY`, `Referrer-Policy: no-referrer`, `no-store` | infra / `edge` · backend / FD Middleware, IA-IDENTITY-006 | 10-10, 21-05 | SEC-APP-010, SEC-AUTHN-010 ⑨ | THR-008, 015, 016 | Contract (Route 종류별 Header 확인) (TEST-SEC-037) |
| CTRL-APP-020 | 기동 시 보안 설정 검증 (Fail Securely) : Rate Limit·Recognition Limit·최소 App 버전·보관 기간 범위, HMAC Key 길이 ≥ 32 Byte, `APP_ENV=pub`에서 `EDGE_TLS_MODE=off`·`AI_PROVIDER=fake`·SMTP 평문·Debug 금지 → 위반 시 기동 실패(값은 출력 안 함) | backend / FD CF-01 Settings | 10-01 | SEC-OPS-001 ② ⑤ | THR-032, 040 | Unit (위반 조합별 기동 실패) |

### 1.7 CLIENT — S1 App (`mobile`)

| ID | 통제 | 구현 위치 | 기능 번호 · Feature | 근거 정책 | 대응 위협 | 검증 방법 |
|---|---|---|---|---|---|---|
| CTRL-CLIENT-001 | Login Session 보안 저장 : flutter_secure_storage만, iOS `unlocked_this_device`, Android Backup 제외, iOS 재설치 첫 실행 시 Keychain 삭제 | mobile / FD-IDENTITY-101 (`SessionStorePort` 구현), ABR-IDENTITY-106 | 21-06, 10-04 (mobile) · FD-IDENTITY-101-ANDROID / -IOS | SEC-DEVICE-001 | THR-007 | Unit (첫 실행 로직, Fake Storage) + 수동 기기 (일반 파일 검색, 재설치, Backup 제외) (TEST-SEC-063) |
| CTRL-CLIENT-002 | 기기 데이터 정리 : Logout·삭제·`AUTHENTICATION_REQUIRED`·갱신 실패 시 Credential·상태·메모리 Image·임시 파일 삭제, 디스크 Cache·앨범 저장 없음 | mobile / ABR-IDENTITY-107, 108, FD-IDENTITY-101, FD-MEAL-101, 103, 104 | 21-07, 21-08, 23-01 (mobile) | SEC-DEVICE-002, SEC-SESS-007 | THR-007 | Unit (mobile ABR : 정리 Port 호출) + 수동 기기 (TEST-SEC-064) |
| CTRL-CLIENT-003 | 갱신 단일화 : Dio Interceptor가 `SESSION_EXPIRED` 시 갱신 1회(동시 요청은 대기 후 결과 공유), 원요청 1회 재전송, 실패 시 정리 → 로그인 | mobile / FD CF-04 (Dio Interceptor), IA-IDENTITY-105 | 10-04 (mobile), 21-06 | SEC-SESS-003 ④ ⑤ | THR-042, 006 | Unit (동시 3요청 → 갱신 1회, 재전송 1회) |
| CTRL-CLIENT-004 | 릴리즈 빌드 보안 : 평문 통신 금지(Android Network Security Config, iOS ATS), Test·Stage 평문은 내부 테스트 Flavor만, Debug 기능·상세 Log 제거, 난독화(Should), 인증서 검증 끄기 금지, 내부 테스트 배포도 같은 설정 | mobile / FD 공통 (10-12 App Shell 후보), 운영 App 빌드 (80-05) | 10-12, 80-05 · FD-OPS-003 | SEC-DEVICE-003, SEC-NET-005 ⑤, SEC-NET-006 ③, SEC-TEST-004 | THR-040, 022 | 빌드 검사 (Manifest·Network Security Config·Info.plist 검사 Script) (TEST-SEC-036) |
| CTRL-CLIENT-005 | OS 권한 최소화 : 카메라는 촬영 시 요청, 사진은 Photo Picker / PHPicker(권한 없음), 위치·마이크·연락처 미선언(Plugin 병합 권한 제거), 목적 문구 | mobile / FD-MEAL-101, 102 (-ANDROID / -IOS), IA-MEAL-105 | 23-01 (mobile) | SEC-DEVICE-004, SEC-PRIV-002 ⑤, SEC-PRIV-010 | THR-018 | 빌드 검사 (병합된 Manifest·Info.plist 권한 목록 = 허용 목록) (TEST-SEC-065) |
| CTRL-CLIENT-006 | Deep Link 처리 : App Links(`autoVerify`)·Universal Links만, 경로 `/web/email-verification`·`/web/password-reset`만, token은 Route 위치·Log·저장 없이 ABR로 전달, 그 밖 무시, Custom Scheme 미사용 | mobile / FD-IDENTITY-103, IA-IDENTITY-103 | 21-05 (mobile) | SEC-DEVICE-005, SEC-NET-010 | THR-041, 008 | Unit (URI Parser : 허용 외 경로 무시, Route 위치에 token 없음) + 수동 (OS 검증) (TEST-SEC-038) |
| CTRL-CLIENT-007 | 업로드 전 메타데이터 제거 : 촬영 일시만 먼저 추출해 별도 값으로, JPEG 변환 시 EXIF 제거(`keepExif: false`) | mobile / IA-MEAL-105, 106, FD-MEAL-103 | 23-01 (mobile) | SEC-FILE-002 ① | THR-018 | Unit (변환 결과에 EXIF 없음 — Fake/실제 Converter 계약) + Server 측 CTRL-APP-013으로 이중 확인 |
| CTRL-CLIENT-008 | App 무결성 확인 (Play Integrity / App Attest)·Root 탐지 : **미도입**(Could). 도입 판단 기준(Cap 도달 7일 중 3일 등)을 MON-07로 감시해 충족 시 새 ADR | 설계 결정 + 감시 (CTRL-LOG-007) | 24-02, 81 | SEC-DEVICE-006, SEC-API-009 ③ | THR-013 | 감시 (MON-07, 판단 기준 충족 여부 월간 검토) |
| CTRL-CLIENT-009 | App Log 금지 항목 : `print` 금지(Lint `avoid_print`), `AppLogger`는 Debug Build에서만, Credential·Email·식사 데이터 Field 없음 | mobile / ABR `AppLogger` Port, FD CF-02 (mobile) | 10-02 (mobile) | SEC-DEVICE-003 ③, SEC-DATA-004 ⑤ | THR-027 | 정적 검사 (Lint) + Unit (`AppLogger` 허용 Field) |

### 1.8 LOG — Audit·Log·감시·사고 대응

| ID | 통제 | 구현 위치 | 기능 번호 · Feature | 근거 정책 | 대응 위협 | 검증 방법 |
|---|---|---|---|---|---|---|
| CTRL-LOG-001 | Audit 생성 : ABR가 `AuditRecorder` Port로 Catalog 이벤트를 성공·실패 모두 기록 (monitoring-design.md 2.1절 위치), SEC-AUDIT-002 Field, 인증 전 요청은 Email Keyed Hash, 출처는 `edge` 설정 값 | backend / ABR (각 Feature), IA Audit Gateway, FD (CF-09) | 10-07, 21-xx, 23-xx, 24-01 | SEC-AUDIT-001, 002, SEC-MON-001 | THR-026, 035 | Integration (이벤트별 필수 Field 있는 기록 생성) (TEST-SEC-066) |
| CTRL-LOG-002 | Audit 분리·보호 : `platform.audit` 별도 Table, Application 계정 INSERT·SELECT만, 1년 하한이 고정된 `SECURITY DEFINER` 정리 함수만 삭제, 보안 상태 변경과 같은 Transaction, 기록 실패 감시, Host 시각 동기화 | backend / FD CF-09, infra `db` 권한 (Database 설계) | 10-07 | SEC-AUDIT-003, 004, 006 | THR-026 | Integration (Application 계정 UPDATE·DELETE 실패, 정리 함수가 1년 미만 행 유지) (TEST-SEC-067) |
| CTRL-LOG-003 | Audit 내용 제한 : Audit 기록 생성 함수가 허용 Field만 받음(Email 원문·Credential·식사 값·Manual Entry 텍스트 없음), Deletion Record는 ID·일시만 | backend / ABR `AuditRecorder` Port 정의, IA Audit Gateway | 10-07 | SEC-AUDIT-005 | THR-027 | Unit (Port 서명) + Integration (Log·Audit 금지 항목 검색 0건) (TEST-SEC-041) |
| CTRL-LOG-004 | Application Log Masking : structlog 금지 Key Processor(`password`, `token`, `authorization`, `email`, `api_key`, `credential`, `link` 등 → `***`), Email은 Keyed Hash만, `AppLogger` 허용 Field Method, JSON Encoding으로 Log Injection 차단, Edge Access Log Query·Authorization 제외, `request_id` 연결 | backend / ABR `AppLogger`, FD CF-02, infra `edge` Log 설정 | 10-02, 10-06 | SEC-DATA-004, SEC-SECRET-008, SEC-APP-002 ④, SEC-TEST-005 | THR-005, 027 | Unit (Processor) + E2E (대표 Scenario 후 Log 검색 0건) (TEST-SEC-041, 023) |
| CTRL-LOG-005 | Operator 운영 기록 : 배포·되돌리기·확인·설정 변경·Secret 교체·Backup·복원·긴급 무효화·개인 데이터 조회·정리 실패 처리를 Script가 자동 Append(`operations.jsonl`, Host + 개발 PC 사본), 수동 작업은 `ops record`, Host 접속은 OS 인증 Log | 운영 / Operator CLI (80, 81) | 80-01 ~ 80-05, 81 | SEC-AUDIT-007, SEC-AUTHZ-007 ③ | THR-026, 031, 046 | 운영 Script 테스트 (실행 후 기록 존재·형식) (TEST-SEC-040) |
| CTRL-LOG-006 | 보안 감시 보고 : `ops security-report`가 MON-01 ~ 17 조건을 Audit·Log·Health에서 계산 (일일 보고 + 15분 경보 모드) | 운영 / 운영 Script (81) | 81 | SEC-MON-001 | THR-001, 013 | 운영 Script 테스트 (Seed Audit로 조건 계산) |
| CTRL-LOG-007 | 경보 : MON 조건 충족 시 Operator에게 메일(`ALERT_MAIL_TO`), 같은 조건 1시간 1회, 공개 Health·인증서는 Host 밖에서 확인. 도구 최종 확정은 TASK-00000012 | 운영 / Cron + 운영 Script, 외부 확인 | 81 | SEC-MON-002, SEC-SECRET-009, SEC-BACKUP-005 | THR-001, 006, 009, 013, 048 | 운영 점검 (조건을 인위로 만들어 수신 확인) |
| CTRL-LOG-008 | 사고 대응 수단 : 긴급 Session 무효화(관리 명령 + Script), 출처 차단, AI Cap·Key 폐기, Secret 긴급 교체, 서비스 일시 중단, 유출 통지 판단 (monitoring-design.md 5 ~ 6절) | 운영 / Runbook·Script (81), backend 관리 명령 | 81 | SEC-MON-003, SEC-PRIV-009, SEC-SECRET-007 | THR-021, 031 | 운영 Script `--dry-run` + 사고 대응 연습 (운영 TASK) |

### 1.9 SUPPLY — 공급망·빌드·배포·운영 설정

| ID | 통제 | 구현 위치 | 기능 번호 · Feature | 근거 정책 | 대응 위협 | 검증 방법 |
|---|---|---|---|---|---|---|
| CTRL-SUPPLY-001 | 의존성 고정·취약점 검사 : `uv.lock`·`pubspec.lock`, pip-audit·osv-scanner·Trivy(후보)로 Release마다 검사, High·Critical 차단(예외 기록) | 운영 / `build-package.ps1` (80-01), 개발 환경 (01) | 80-01 · FD-OPS-001 | SEC-OPS-003 ① ② ③ ⑤, SEC-TEST-003 | THR-029 | 빌드 검사 (검사 결과 보고서, 차단 동작) |
| CTRL-SUPPLY-002 | Base Image 고정·갱신 : 공식 Image Tag + Digest, Multi-stage·비 Root, 월 1회 + 공지 시 갱신, 지원 종료 Runtime 금지 | backend Dockerfile, infra `compose.yaml` | 80-01 | SEC-OPS-003 ② ④ | THR-029 | 정적 검사 (Digest 없는 Image 참조 0건) + 운영 점검 (갱신 이력) |
| CTRL-SUPPLY-003 | 빌드·Package 무결성 : 개발 PC Build만(Host Build 0회), 허용 목록 Package, `sha256sums.txt`, 같은 버전 거부, Host 설치 전 `sha256sum -c` | 운영 / `build-package.ps1`, 배포 Script (80-01, 80-02) | 80-01, 80-02 · ABR-OPS-001, 002, FD-OPS-001, 002 | SEC-OPS-004 ① ③ | THR-029 | 운영 Script 테스트 (변조 Package → `PACKAGE_INTEGRITY_MISMATCH`, 같은 버전 → `RELEASE_VERSION_ALREADY_EXISTS`) |
| CTRL-SUPPLY-004 | Pub·Stage 배포 전제 : 같은 Package Hash의 Test Host Verification Record 필요 | 운영 / 배포 Script (80-02), ABR-OPS-002, 004 | 80-02, 80-04 | SEC-OPS-004 ④ | THR-029 | 운영 Script 테스트 (기록 없음 → `VERIFICATION_RECORD_REQUIRED`) |
| CTRL-SUPPLY-005 | 배포 경로 통제 : 개인 배포 계정, SSH Key + Host Key 고정(`StrictHostKeyChecking=yes`), 잠금 파일(동시 배포 방지), `{DEPLOY_DIR}` 권한, Script 인자 배열 | 운영 / 배포 Script (80-02, 80-03), infra Host | 80-02, 80-03 · IA-OPS-002, FD-OPS-002 | SEC-OPS-004, SEC-AUTHN-017, SEC-NET-004 | THR-029, 031 | 정적 검사 (Script : Host Key 검사 끄기 없음) + 운영 Script 테스트 (`--dry-run`, 동시 실행 거부) |
| CTRL-SUPPLY-006 | Source·개발 환경 보호 : 저장소 접근 Operator만·2단계 인증(Should), CI 도입 시 Pub Credential 분리, 개발 PC 업데이트·Disk 암호화·화면 잠금(Should) | 운영 / 개발 PC, 원격 저장소 설정 | 01, 80 | SEC-OPS-004 ⑤ ⑥, SEC-OPS-005 ④ | THR-021, 031 | 운영 점검 (점검표) |
| CTRL-SUPPLY-007 | 보안 회귀 테스트 : TEST-SEC 중 자동화 항목을 `security` Marker / Tag로 `src/tests/`에 두고 회귀 테스트에 포함, Release 빌드 전 통과 필수 | 테스트 / `src/tests/` (TASK-00000013 설계), `build-package.ps1` | 82, 80-01 | SEC-TEST-001 | THR-011, 001 | 빌드 검사 (회귀 결과에 `security` Suite 포함·통과) |
| CTRL-SUPPLY-008 | 운영 설정 변경 관리 : 환경 차이는 env 파일로만, 보안·비용 설정은 env 변경 + 재기동 Script로만(Database 직접 수정 없음), 설정 Key 단위 변경 전·후 기록(Secret 제외) AUDIT-OPS-002 | 운영 / 배포 Script `--config-only` (80-02), backend CF-01 | 10-01, 80-02 | SEC-OPS-007, SEC-OPS-001 ① ③ | THR-013 | 운영 Script 테스트 (변경 후 기록에 Key·전후 값) (TEST-SEC-040) |
| CTRL-SUPPLY-009 | 기본·공용 계정 금지 : Database 초기 계정은 Secret 값, Image 기본 비밀번호 미사용, 릴리즈 App에 테스트 계정·우회 로그인 없음, Test 계정은 `env.test.local`만 | infra `db` 초기화, mobile Build 설정, 운영 | 80-01, 80-02, 80-05 | SEC-OPS-002 | THR-031, 023 | 빌드 검사 (릴리즈 결과물에 테스트 계정 문자열 없음) + Integration (TEST-SEC-031, 032) |

## 2. 기능 번호·계층별 통제 배치 (TASK-00000015 입력)

개발 TASK(`TASK-AA BB CC NN`)를 만들 때, 해당 기능 번호(AA·BB)·계층(CC = 01 EBR / 02 ABR / 03 IA / 04 FD)의 CTRL을 TASK 목표에 넣고 "검증 방법"을 완료 조건에 넣는다. b = backend, m = mobile.

### 2.1 공통 기반 (Major 10)

| 기능 번호 | EBR | ABR | IA | FD |
|---|---|---|---|---|
| 10-01 Configuration | - | - | - | b : CTRL-APP-020, CTRL-SECRET-005, CTRL-NET-006, CTRL-DATA-010 (외부 발송 차단 Flag), CTRL-SUPPLY-008 / m : CTRL-SECRET-004 |
| 10-02 Logging | - | b : CTRL-LOG-004 (`AppLogger` 허용 Field) / m : CTRL-CLIENT-009 | - | b : CTRL-LOG-004 (structlog Masking) / m : CTRL-CLIENT-009 |
| 10-03 Error Handling·Validation | - | - | b : CTRL-APP-001, 009 | b : CTRL-APP-007, 009 (전역 Handler, `debug=False`) |
| 10-04 인증 / 인가 기반 | - | b : CTRL-AUTHZ-001 (`RequesterContext`) | b : CTRL-AUTH-001, 007, CTRL-AUTHZ-001, CTRL-AUTH-021 | b : CTRL-AUTH-001 (App Factory 조립) / m : CTRL-CLIENT-001, 003, 002 |
| 10-05 Transaction·Clock / ID | - | - | b : CTRL-APP-004 (Parameter Binding) | b : CTRL-AUTH-022 (Database 계정 연결) |
| 10-06 Observability·Health | - | - | - | b : CTRL-APP-018, CTRL-NET-007 (`docs_url` 비활성), CTRL-NET-009 (`request_id`) |
| 10-07 Audit | - | b : CTRL-LOG-001, 003 (`AuditRecorder` Port) | b : CTRL-LOG-001 (Audit Gateway) | b : CTRL-LOG-002, CTRL-DATA-004 (1년 정리) |
| 10-08 국제화 | - | - | - | - |
| 10-09 Background Job | - | - | b : Job Payload Schema 검증 (entry-point-controls.md 5절) | b : CTRL-DATA-004 (주기 작업 실행) |
| 10-10 Rate Limit·App 버전 | - | b : CTRL-APP-008 (`RateLimitPort`) | b : CTRL-APP-008 (Database 카운터 Gateway) | b : CTRL-APP-008, 017, 019, CTRL-NET-009 (Middleware) / infra : CTRL-NET-005, 007, 008 / m : CTRL-APP-017 (426 화면) |
| 10-12 (후보) mobile App Shell | - | - | m : CTRL-CLIENT-006 (Router) | m : CTRL-CLIENT-004, 005 |

### 2.2 Domain 기능 (Major 20 ~ 25)

| 기능 번호 | EBR (01) | ABR (02) | IA (03) | FD (04) |
|---|---|---|---|---|
| 20-01 Shared Kernel | CTRL-APP-002 (Nutrition·Time Zone 범위) | - | - | - |
| 21-01 SNS Login·가입 | CTRL-AUTH-008 (EBR-IDENTITY-001, 002), CTRL-AUTH-009 (EBR-IDENTITY-011), CTRL-DATA-011 (EBR-IDENTITY-004) | CTRL-AUTH-002, 008, 009, CTRL-AUTH-017 (RL-03), CTRL-LOG-001 / m : CTRL-DATA-011 (Scope) | CTRL-AUTH-007, 008 (IA-IDENTITY-015, 016), CTRL-APP-001 | b : CTRL-AUTH-023 (FD-IDENTITY-001) / m : CTRL-DATA-011, CTRL-CLIENT-001 (FD-IDENTITY-102, 101) |
| 21-02 Email Sign Up·인증 | CTRL-AUTH-010, 011, 015, 017 (EBR-IDENTITY-003, 007, 008), CTRL-DATA-011 | CTRL-AUTH-013, 015, 017, CTRL-LOG-001 | CTRL-AUTH-015 (IA-IDENTITY-010, 018), CTRL-AUTH-024 (IA-IDENTITY-019), CTRL-AUTH-010 (IA-IDENTITY-008) | CTRL-AUTH-012 (FD-IDENTITY-004), CTRL-AUTH-023, 024 (FD-IDENTITY-002) |
| 21-03 Email Login | CTRL-AUTH-014 (EBR-IDENTITY-008), CTRL-AUTH-020 (EBR-IDENTITY-005) | CTRL-AUTH-002, 012, 013, 014, 020, CTRL-LOG-001 | CTRL-AUTH-012 (IA-IDENTITY-017), CTRL-AUTH-014 (카운터 Gateway) | CTRL-AUTH-012 (FD-IDENTITY-004) |
| 21-04 비밀번호 재설정 | CTRL-AUTH-011, 015 | CTRL-AUTH-013, 015, 017, 018, CTRL-AUTH-005 | CTRL-AUTH-015, CTRL-AUTH-024 | CTRL-AUTH-012 |
| 21-05 Email Link·Web 안내 페이지 | CTRL-AUTH-015 (EBR-IDENTITY-007) | CTRL-AUTH-015, 016 / m : CTRL-AUTH-016 (ABR-IDENTITY-105) | CTRL-APP-005, 006, 019 (IA-IDENTITY-006) / m : CTRL-CLIENT-006 (IA-IDENTITY-103) | b : CTRL-NET-013, CTRL-APP-005 (FD-IDENTITY-003) / m : CTRL-CLIENT-006 (FD-IDENTITY-103) |
| 21-06 Login Session 인증·갱신 | CTRL-AUTH-002, 004 (EBR-IDENTITY-006) | CTRL-AUTH-003, 004, CTRL-AUTHZ-004, CTRL-LOG-001 / m : CTRL-CLIENT-001, 003 | CTRL-AUTH-003, 004, 007 (IA-IDENTITY-003, 009), CTRL-SECRET-006 (IA-IDENTITY-018) | b : FD-IDENTITY-005 (Hash Index) / m : CTRL-CLIENT-001, 003 |
| 21-07 Logout | CTRL-AUTH-005 | CTRL-AUTH-005, 006 / m : CTRL-CLIENT-002 | CTRL-AUTH-005 | m : CTRL-CLIENT-002 |
| 21-08 Account Deletion | CTRL-AUTH-019 (EBR-IDENTITY-009), CTRL-AUTHZ-008 (EBR-IDENTITY-010) | CTRL-AUTH-019, CTRL-DATA-005, 006, CTRL-AUTHZ-008, CTRL-AUTH-014, CTRL-LOG-001 / m : CTRL-CLIENT-002 | CTRL-AUTH-019 (IA-IDENTITY-004, 012), CTRL-AUTHZ-008 (IA-IDENTITY-013, 014), CTRL-APP-006 (IA-IDENTITY-006 W6) | CTRL-AUTH-023 (FD-IDENTITY-001) / m : CTRL-CLIENT-002 |
| 21-09 Identity 배경 정리 | CTRL-AUTH-020 | CTRL-AUTH-020, CTRL-DATA-004 | IA-IDENTITY-007 (Job Payload 검증) | - |
| 21-10 동의 문서 | CTRL-DATA-011 | CTRL-DATA-011, 012 | CTRL-DATA-012 (IA-IDENTITY-005, 020) | CTRL-APP-005 (W7) |
| 21-11 App 밖(Web) Account Deletion (WA-62) | CTRL-DATA-006, CTRL-AUTH-008 (EBR-IDENTITY-012) | CTRL-DATA-005, 006, CTRL-AUTH-008, 014, CTRL-AUTHZ-008, CTRL-LOG-001 (ABR-IDENTITY-020, 022 ~ 024) | CTRL-APP-005, 006, CTRL-DATA-006 (IA-IDENTITY-006, 012, 021 ~ 023) | CTRL-AUTH-023 (FD-IDENTITY-006), CTRL-APP-005 (W5, W8 ~ W11) |
| 21-12 재동의 (WA-64) | CTRL-DATA-011 (EBR-IDENTITY-013) | CTRL-DATA-011, CTRL-LOG-001 (ABR-IDENTITY-010, 013, 025) / m : CTRL-DATA-011 (ABR-IDENTITY-109) | CTRL-DATA-011 (IA-IDENTITY-003 기능 분류, 004, 020) / m : IA-IDENTITY-107 | - / m : FD-IDENTITY-101 |
| 22-01 Daily Calorie Goal | CTRL-APP-002 (EBR-PROFILE-001) | CTRL-AUTHZ-001 | CTRL-AUTHZ-002 (IA-PROFILE-003), CTRL-APP-001, 003 | - |
| 22-02 Profile 수명주기 | - | CTRL-DATA-005 (ABR-PROFILE-005) | IA-PROFILE-002 (Job Payload 검증) | - |
| 23-01 식사 기록 시작·사진 | CTRL-APP-012 (EBR-MEAL-001) | CTRL-AUTHZ-001, CTRL-APP-008 (RL-08), CTRL-LOG-001 (AUDIT-SEC-003) / m : CTRL-CLIENT-002 | CTRL-APP-011 (IA-MEAL-008), CTRL-APP-012, 013 (IA-MEAL-009), CTRL-AUTHZ-002 (IA-MEAL-005, 007) / m : CTRL-CLIENT-005, 007 (IA-MEAL-105, 106) | b : CTRL-APP-011, 013, 014 (FD-MEAL-002, 003) / m : CTRL-CLIENT-005, 007 (FD-MEAL-101 ~ 103) |
| 23-02 Food Recognition·Manual Entry | CTRL-APP-010 (EBR-MEAL-004) | CTRL-AUTHZ-006, CTRL-APP-016 | CTRL-APP-010, CTRL-DATA-003, CTRL-AUTH-023, CTRL-NET-010 (IA-MEAL-010) | CTRL-DATA-003, CTRL-AUTH-023 (FD-MEAL-004) |
| 23-03 Recognition Result 수정 | CTRL-APP-002, 003 (EBR-MEAL-002, 003) | CTRL-AUTHZ-001, 003, 006 | CTRL-APP-003 (IA-MEAL-012), CTRL-AUTHZ-002 | - |
| 23-04 Meal Record 저장 | CTRL-APP-002 (EBR-MEAL-005 ~ 007) | CTRL-APP-016, CTRL-AUTHZ-001 | CTRL-AUTHZ-002 (IA-MEAL-006) | CTRL-APP-016 (FD-MEAL-001 `sourceDraftId` 유일) |
| 23-05 식사 기록 취소 | - | CTRL-APP-015 (ABR-MEAL-010), CTRL-AUTHZ-003 | CTRL-AUTHZ-002 | - |
| 23-06 상세 조회·Meal Photo 제공 | - | CTRL-AUTHZ-003, 005 (ABR-MEAL-012, 013) | CTRL-AUTHZ-005, CTRL-APP-011, 019 (IA-MEAL-003) | CTRL-AUTHZ-005 (FD-MEAL-002) / m : CTRL-CLIENT-002 (FD-INTAKE-101·FD-MEAL-104 디스크 Cache 없음), CTRL-APP-005 |
| 23-07 Meal Record 수정 | CTRL-APP-002, 003 | CTRL-AUTHZ-003, 006, CTRL-APP-016 | CTRL-APP-003, 010, CTRL-AUTHZ-002 | - |
| 23-08 Meal Record 삭제 | - | CTRL-AUTHZ-003, CTRL-APP-016 | CTRL-AUTHZ-002 | - |
| 23-09 Meal 배경 정리 | - | CTRL-APP-015, CTRL-DATA-004, 005 (ABR-MEAL-016 ~ 018) | CTRL-APP-011 (IA-MEAL-004, 008) | - |
| 24-01 Recognition Limit | CTRL-AUTHZ-006 (EBR-QUOTA-001) | CTRL-AUTHZ-006, CTRL-LOG-001 (AUDIT-SEC-001) | CTRL-AUTHZ-006 (IA-QUOTA-001, 004) | CTRL-AUTHZ-006, CTRL-APP-016 (FD-QUOTA-001) |
| 24-02 전체 하루 AI 상한 | CTRL-AUTHZ-006 (EBR-QUOTA-002) | CTRL-AUTHZ-006 | CTRL-AUTHZ-006 (IA-QUOTA-005) | CTRL-AUTHZ-006 |
| 24-03 남은 횟수 조회 | - | CTRL-AUTHZ-001 | CTRL-AUTHZ-002 (IA-QUOTA-002) | - |
| 24-04 Quota 배경 정리 | - | CTRL-AUTHZ-006 (예약 회수), CTRL-DATA-005 (ABR-QUOTA-005) | IA-QUOTA-003 (Job Payload 검증) | - |
| 25-01 Daily Intake | - | CTRL-AUTHZ-001 | CTRL-AUTHZ-002 (IA-INTAKE-003, 004), CTRL-APP-001 | - / m : CTRL-CLIENT-002 |
| 25-02 Monthly Eating Habit | - | CTRL-AUTHZ-001 | CTRL-AUTHZ-002, CTRL-APP-001 (월 범위 고정) | - |

### 2.3 배포·운영 (Major 80 / 81)

| 기능 번호 | CTRL |
|---|---|
| 80-01 Release Package Build | CTRL-SUPPLY-001, 002, 003, 007, 009, CTRL-SECRET-003, CTRL-NET-011 (Dockerfile) |
| 80-02 Server System Deployment | CTRL-NET-001, 002, 003, 004, 005, 011, CTRL-SECRET-001, 002, 008, 011, CTRL-SUPPLY-003, 004, 005, 008, CTRL-AUTH-022, 025, CTRL-DATA-002 (Disk), CTRL-LOG-005 |
| 80-03 Deployment Rollback | CTRL-SUPPLY-005, CTRL-LOG-005 |
| 80-04 Service Health Verification | CTRL-SUPPLY-004, CTRL-APP-018, 배포 후 점검 항목(TEST-SEC-034 ~ 038) |
| 80-05 Mobile App Internal Test Distribution | CTRL-CLIENT-004, 005, CTRL-SECRET-004, 009, CTRL-DATA-012 (Store 신고) |
| 81 운영 (TASK-00000012가 기능 번호 확정) | CTRL-AUTHZ-007, 008, CTRL-DATA-007 ~ 010, CTRL-SECRET-006, 007, 010, CTRL-LOG-005 ~ 008, CTRL-NET-012, CTRL-AUTH-005 (긴급 무효화) |
| 82 테스트 | CTRL-SUPPLY-007 |

## 3. Security Test Catalog ↔ 통제

| TEST-SEC | 담당 CTRL | 검증 종류 |
|---|---|---|
| 001, 002, 024 | CTRL-AUTH-001 | Contract |
| 003, 004 | CTRL-AUTH-008 | Unit + Contract |
| 005 | CTRL-AUTH-010 | Unit + Integration |
| 006 | CTRL-AUTH-011 | Unit |
| 007 | CTRL-AUTH-012 | Integration |
| 008 | CTRL-AUTH-013 | Integration |
| 009 | CTRL-AUTH-014 | Integration |
| 010 | CTRL-AUTH-015 | Integration |
| 011 | CTRL-AUTH-016 | Unit + 수동 |
| 012 | CTRL-AUTH-017 | Integration |
| 013 | CTRL-AUTH-018, 005 | Integration |
| 014 | CTRL-AUTH-019 | Integration |
| 015 | CTRL-AUTH-020 | Integration |
| 016 | CTRL-AUTH-002 | Unit + Integration |
| 017 | CTRL-AUTH-003 | Integration |
| 018 | CTRL-AUTH-004 | Integration |
| 019 | CTRL-AUTH-003, 005 | Integration |
| 020 | CTRL-AUTH-006 | Integration |
| 021 | CTRL-AUTH-002, CTRL-DATA-004 | Integration |
| 022 | CTRL-AUTHZ-004, CTRL-AUTH-003 | Integration |
| 023 | CTRL-AUTH-007, CTRL-LOG-004 | Contract + Integration |
| 025 | CTRL-AUTHZ-002, 003 | Integration |
| 026 | CTRL-AUTHZ-005 | Integration |
| 027 | CTRL-AUTHZ-001, CTRL-APP-003 | Contract |
| 028 | CTRL-AUTHZ-006 | Integration |
| 029 | CTRL-AUTH-021 | Contract + 검토 |
| 030 | CTRL-SECRET-004 | 빌드 검사 |
| 031 | CTRL-SECRET-003, CTRL-SUPPLY-009 | 빌드 검사 |
| 032 | CTRL-AUTH-022 | Integration (Test Host) |
| 033 | CTRL-AUTH-023 | Integration |
| 034 | CTRL-NET-002 | 배포 후 점검 |
| 035 | CTRL-NET-001, 003, 004 | 배포 후 점검 |
| 036 | CTRL-NET-005, CTRL-CLIENT-004 | 배포 후 점검 + 빌드 검사 |
| 037 | CTRL-NET-007, 008, CTRL-APP-019 | E2E + Contract |
| 038 | CTRL-NET-013, CTRL-CLIENT-006 | 수동 |
| 039 | CTRL-SECRET-001 | 정적 검사 |
| 040 | CTRL-LOG-005, CTRL-AUTHZ-007, CTRL-SUPPLY-008 | 운영 Script 테스트 |
| 041 | CTRL-LOG-003, 004, CTRL-SECRET-005 | E2E |
| 042 | CTRL-APP-001 | Contract |
| 043 | CTRL-APP-004 | 정적 검사 + Integration |
| 044 | CTRL-APP-005 | Integration + 수동 |
| 045 | CTRL-APP-006 | Integration |
| 046 | CTRL-APP-008 | Integration |
| 047 | CTRL-APP-009 | Contract |
| 048 | CTRL-APP-010 | Contract |
| 049 | CTRL-APP-011 | Contract |
| 050 | CTRL-APP-012 | Integration |
| 051 | CTRL-APP-013 | Integration |
| 052 | CTRL-APP-015 | Integration |
| 053 | CTRL-APP-001, CTRL-NET-008 | Contract + E2E |
| 054 | CTRL-APP-016 | Integration |
| 055 | CTRL-APP-007 | Contract |
| 056 | CTRL-APP-017 | Contract |
| 057 | CTRL-APP-018 | Contract |
| 058 | CTRL-DATA-007 | 운영 점검 |
| 059 | CTRL-DATA-003 | Contract |
| 060 | CTRL-DATA-004 | Integration |
| 061 | CTRL-DATA-005 | E2E |
| 062 | CTRL-DATA-009 | Test Host 연습 |
| 063 | CTRL-CLIENT-001 | 수동 (기기) |
| 064 | CTRL-CLIENT-002 | 수동 (기기) |
| 065 | CTRL-CLIENT-005 | 빌드 검사 |
| 066 | CTRL-LOG-001, CTRL-AUTHZ-003 | Integration |
| 067 | CTRL-LOG-002 | Integration |
| 068 | CTRL-DATA-011 | Integration |
| 069 | CTRL-DATA-012 | 수동 |
| 070 | CTRL-DATA-005, CTRL-AUTHZ-008 | Contract |

- TEST-SEC 070개 모두 담당 CTRL이 있다. 자동화 가능한 항목(Unit / Contract / Integration / E2E)은 CTRL-SUPPLY-007에 따라 회귀 테스트(`security` Marker)에 들어간다 (SEC-TEST-001).

## 4. 요약

| 영역 | 수 | ID 범위 | 주 구현 위치 |
|---|---|---|---|
| NET | 13 | CTRL-NET-001 ~ 013 | infra (`edge`, Compose, Host), backend FD |
| AUTH | 25 | CTRL-AUTH-001 ~ 025 | backend EBR·ABR·IA·FD (identity), infra |
| AUTHZ | 8 | CTRL-AUTHZ-001 ~ 008 | backend ABR·IA, 운영 |
| DATA | 12 | CTRL-DATA-001 ~ 012 | backend, 운영 (Backup) |
| SECRET | 11 | CTRL-SECRET-001 ~ 011 | 운영 Script, infra, backend FD |
| APP | 20 | CTRL-APP-001 ~ 020 | backend IA·EBR·FD |
| CLIENT | 9 | CTRL-CLIENT-001 ~ 009 | mobile |
| LOG | 8 | CTRL-LOG-001 ~ 008 | backend CF-02·09, 운영 |
| SUPPLY | 9 | CTRL-SUPPLY-001 ~ 009 | 운영 (빌드·배포), 테스트 |
| **합계** | **115** | | |

```mermaid
pie title 영역별 통제 수 (115개)
    "AUTH" : 25
    "APP" : 20
    "NET" : 13
    "DATA" : 12
    "SECRET" : 11
    "CLIENT" : 9
    "SUPPLY" : 9
    "AUTHZ" : 8
    "LOG" : 8
```

| 검증 종류 (주된 것) | 통제 수 (중복 포함 대략) |
|---|---|
| 자동 테스트 (Unit / Contract / Integration / E2E) | 74 |
| 빌드 검사·정적 검사 | 20 |
| 배포 후 점검·운영 점검·감시·수동 | 35 |
