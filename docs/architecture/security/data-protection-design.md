# 5단계 : 데이터 보호 설계

- 작성 : TASK-00000009 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/architecture-security.md` 10절
- 참조 (재정의하지 않음) : 등급·암호화·Masking·Backup·삭제 정책은 [data-security.md](../../security/data-security.md) (SEC-DATA-001 ~ 009, SEC-BACKUP-001 ~ 006), 보존·삭제·위탁은 [compliance.md](../../security/compliance.md) (SEC-PRIV-001 ~ 010)
- 다이어그램 : [diagrams/07-data-protection.mmd](diagrams/07-data-protection.mmd)

## 1. 전송 구간 암호화

| 구간 | 방식 | Pub | Test·Stage | CTRL |
|---|---|---|---|---|
| `mobile` / Browser ↔ `edge` | TLS 1.2 / 1.3, 공인 인증서(ACME), HSTS | 필수 | EXC-SEC-001 조건에서 HTTP 허용 (`EDGE_TLS_MODE=off`), 조건이 깨지면 `internal` | CTRL-NET-005, 006 |
| `edge` ↔ `api` | HTTP (`front` Network, Host 밖으로 나가지 않음) | 암호화 안 함 (SEC-NET-005 ③) | 같음 | CTRL-NET-002 |
| `api` / `worker` ↔ `db` | PostgreSQL 평문 (`back` internal) + scram-sha-256 인증 | 암호화 안 함 (SEC-NET-005 ③) | 같음 | CTRL-NET-002, CTRL-AUTH-022 |
| `api` / `worker` → AI·SNS | HTTPS, 인증서·Host 이름 검증 (`verify` 끄기 금지) | 필수 | 필수 (SEC-NET-006 ④) | CTRL-AUTH-023 |
| `api` → Email 시스템 | SMTP Submission STARTTLS(필수, 실패 시 발송 안 함) 또는 Implicit TLS | 필수 | 필수 (sandbox Mailpit만 평문) | CTRL-AUTH-023 |
| Host → Z-BACKUP | 이미 암호화된 Backup 파일을 TLS 또는 SSH로 전송 | 필수 | 필수 | CTRL-DATA-007, 008 |
| 개발 PC → Host | SSH / scp | 필수 | 필수 | CTRL-NET-004 |

- `sandbox`(개발 PC)만 Mailpit·Fake AI를 평문으로 쓴다. `APP_ENV`가 `test`·`stage`·`pub`이면 SMTP TLS 끄기 설정을 기동 단계에서 거부한다 (CTRL-APP-020).

## 2. 저장 데이터 보호

| 대상 | 등급 | 보호 방식 | 적용 계층 | CTRL |
|---|---|---|---|---|
| 비밀번호 | R | Argon2id Hash (identity-access-design.md 3.2절 Parameter) | backend FD-IDENTITY-004 (IA-IDENTITY-017) | CTRL-AUTH-012 |
| Login Session·Email Link·재인증 결과·SNS 가입 Ticket·Form Token | R | HMAC-SHA256 (SI-08 / SI-09) 값만 저장, 원문 없음 | backend IA-IDENTITY-018 | CTRL-AUTH-002, 015 |
| Email·SNS 식별자·Meal Record 등 C 등급 | C | **Column 단위 암호화 안 함** (SEC-DATA-003 ③ 유지 — 단일 Host에서 Key와 데이터가 같은 곳, Email은 로그인 검색 Key). 접근 통제·Disk 보호·Backup 암호화로 보호 | - | CTRL-DATA-002 |
| `pgdata`, `meal-photos` Volume (Host Disk) | R | Pub Host Disk(또는 데이터 Partition) 암호화 **권장** (LUKS 등). Pub Host 제공 형태(VM·물리) 확인 후 배포 설계에서 결정, 불가하면 RISK-SEC-007 수용 기록 | infra (Host) | CTRL-DATA-002 |
| Meal Photo 파일 | R | 메타데이터 제거 재인코딩본만 저장, 추측 불가 이름, `api`·`worker`만 Mount, 파일 권한 0640 (App UID) | backend FD-MEAL-002 | CTRL-APP-013, 014 |
| Backup | R | 생성 즉시 공개 Key 암호화 (Host에는 공개 Key만) | 운영 Script | CTRL-DATA-007 |
| Secret | R | `env.<환경>.local` (Git 제외), Host 600 파일 | 배포 Script | CTRL-SECRET-001, 002 |
| TLS Private Key | R | `edge-data` Volume (`edge`만 Mount) | infra | CTRL-SECRET-008 |
| Application Log | I | 개인 데이터·Secret을 쓰지 않으므로 암호화 안 함 (SEC-DATA-003 ④) | CF-02 | CTRL-LOG-004 |

- SEC-PRIV-005 재검토 계기 : 식사 기록이 법률상 민감정보로 확인되면(OQ-SEC-005) Column 암호화 도입을 다시 검토한다. 그때는 별도 Key(SI 추가)와 Blind Index(Email 검색용 HMAC)를 Database 설계에 추가한다.

## 3. 키 관리

| 키 (SI) | 용도 | 저장 위치 | 접근 주체 | 교체 방식 | CTRL |
|---|---|---|---|---|---|
| SI-08 `SESSION_HASH_KEY` (+ `_PREVIOUS`) | Login Session·재인증·Ticket·Form Token HMAC | `env.<환경>.local` → `api`·`worker` Secret 파일 | `api`, `worker` | 이전 Key 병행 조회로 무중단 교체, 유출 시 병행 없이 교체 | CTRL-SECRET-006 |
| SI-09 `LINK_HASH_KEY` | Email Link HMAC, Email Keyed Hash(제한 카운터·Audit 식별자) | 같음 | `api`, `worker` | 교체 시 진행 중 Link·카운터 무효 허용 | CTRL-SECRET-006 |
| SI-10 TLS Private Key | HTTPS | `edge-data` | `edge` | ACME 자동 갱신 | CTRL-SECRET-008 |
| SI-11 Backup 암호화 Key | Backup 복호화 (개인 Key) | **Host에 두지 않음** — Operator Offline 보관 2부. Host에는 암호화용 공개 Key만 | Operator | 연 1회 + 유출 의심 시 새 Key 쌍 (이전 Backup은 14일 후 만료) | CTRL-SECRET-010 |

- 키 길이 : HMAC Key는 32 Byte 이상 무작위 값(생성은 `secrets.token_bytes(32)` 등). 기동 시 길이 검사, 짧으면 기동 실패 (CTRL-APP-020).
- 자체 암호 알고리즘을 쓰지 않는다 : HMAC-SHA256(표준 Library `hmac`), Argon2id(argon2-cffi), TLS(Caddy·httpx), Backup 암호화(검증된 공개 Key 도구 — OQ-SECARCH-003).

## 4. Masking 적용 지점

| 지점 | 대상 | 규칙 | CTRL |
|---|---|---|---|
| API 응답 | `GET /accounts/me` Email | 본인 응답이므로 원문 (본인 확인 화면) | - |
| Web 안내 페이지 | 대상 Account Email | `a***@d***.com` 형태 (data-security.md Masking 규칙) | CTRL-APP-005 |
| mobile 화면 (Link 처리) | 대상 Email | 같은 Mask | CTRL-AUTH-016 |
| Application Log | Email, Credential, 비밀번호, Authorization, API Key, 식사 내용 | 기록 금지 Key는 `***`, Email은 Keyed Hash(SI-09)만 | CTRL-LOG-004 |
| Audit | Email | 정규화 Email Keyed Hash | CTRL-LOG-003 |
| 운영 Script 출력 | Email, API Key | Email Mask, API Key 끝 4자리 (`****ABCD`) | CTRL-SECRET-005, CTRL-AUTHZ-007 |
| 오류 응답 | 입력 값 | `fieldErrors`에 Field 이름·코드만, 값 미포함 | CTRL-APP-009 |

## 5. 암호화 데이터 검색 (Database 설계 입력)

| 대상 | 검색 방식 |
|---|---|
| Login Session (사용·갱신) | `HMAC(SI-08, Credential)` 값으로 Unique Index 조회 |
| Email Link·재인증 결과·Ticket·Form Token | HMAC 값 Unique Index |
| Email (로그인) | 정규화 Email 평문 Unique Index (Column 암호화 안 함) |
| 로그인 실패·메일 발송 카운터, Audit 식별자 | `HMAC(SI-09, 정규화 Email)` 값 — 없는 Email도 같은 방식 |
| SNS ID Token 사용 기록 | (provider, credentialId) Unique |

## 6. 외부 전송 최소화 (AI)

| 항목 | 구현 (IA-MEAL-010, FD-MEAL-004) | CTRL |
|---|---|---|
| 보내는 것 | 재인코딩 JPEG(base64, 메타데이터 없음) 또는 음식 이름·양 텍스트, 고정 System 지시 | CTRL-DATA-003 |
| 보내지 않는 것 | Account ID, Email, 기기 정보, 위치, 식사 일시, 시간대, Request ID와 Account 연결 값 | CTRL-DATA-003 |
| 추적 값 | 요청마다 새 UUID (Account와 연결 불가). `X-Request-Id`는 외부로 보내지 않음 | CTRL-DATA-003 |
| 제공자 조건 | 입력 학습 미사용·짧은 보관(WA-54), TLS, 국외 처리 시 처리 방침·동의 화면 고지. 제공자·모델 변경(`AI_PROVIDER`, `AI_MODEL`)은 처리 방침 갱신 확인 후 설정 변경 (CTRL-SUPPLY-008 기록) | CTRL-DATA-012 |
| 검증 | Contract 테스트 : Fake 수신 서버가 받은 요청 Body·Header에 금지 항목 0건 (TEST-SEC-059) | - |

## 7. 보관·파기 구현

| 데이터 | 기간 (SEC-DATA-006) | 구현 | 기능 / 계층 | CTRL |
|---|---|---|---|---|
| 미인증 Account | 7일 | worker 주기(1시간) `identity.unverified_account.expire` | 21-09 / ABR-IDENTITY-018 | CTRL-AUTH-020 |
| 종료 Login Session / Email Link / 재인증·Ticket·Form Token / SNS Token 사용 기록 | 30일 / 7일 / 만료 즉시 ~ 1일 / `exp` 후 | worker 주기(1시간) `identity.credential.purge` | 21-09 / ABR-IDENTITY-019 | CTRL-DATA-004 |
| 임시 Meal Photo·만료 Draft | Draft 6시간 만료(AS-FEAT-010), 사진 상한 24시간 | worker 주기(15분) `meal.cleanup` | 23-09 / ABR-MEAL-016 | CTRL-APP-015 |
| Recognition 예약 | 만료 시 회수 (1분) | `quota.reservation.reclaim` | 24-04 / ABR-QUOTA-004 | CTRL-AUTHZ-006 |
| Recognition Usage 일별 행 | 90일 (Database 설계 확정) | worker 주기(1일) | 24-04 | CTRL-DATA-004 |
| Audit, Account Deletion Record, 삭제 처리 기록 | 1년 (Backup 14일보다 먼저 삭제 안 함) | worker 주기(1일), `platform` 정리 함수 (CTRL-LOG-002) | 10-07 | CTRL-DATA-004, CTRL-LOG-002 |
| Rate Limit 카운터 | 창 종료 시 | 조회 시 만료 판단 + 1일 정리 | 10-10 | CTRL-APP-008 |
| Cleanup Task | 완료 후 30일 | worker 주기(1일) | 21-09, 23-09 | CTRL-DATA-004 |
| Application Log | 운영 설계 (권장 상한 90일) | Docker 회전 + 운영 정리 | 81 | CTRL-LOG-004 |
| Backup | 14일 | Backup Script가 만료본 삭제 | 81 | CTRL-DATA-008 |

- 파기는 행 `DELETE`·파일 `unlink`(복구 불가 삭제). 실패하면 Background Job 재시도 → 상한 후 Cleanup Task (NEEDS_OPERATOR) + AUDIT-USER-003.

## 8. Account Deletion 데이터 흐름 (CTRL-DATA-005)

```mermaid
sequenceDiagram
    participant API as api : ABR-IDENTITY-015
    participant DB as db
    participant W as worker
    participant IDP as SNS Identity Provider
    API->>DB: 한 Transaction : Account DELETING + 모든 Login Session REVOKED + Audit AUDIT-USER-001 + Job 기록
    W->>DB: profile·meal·quota purge Job (ABR-PROFILE-005, ABR-MEAL-018, ABR-QUOTA-005)
    W->>W: Meal Photo 파일 삭제 (실패 시 재시도)
    W->>IDP: 연결 해제 (Kakao 필수, Apple 필수, Google 권장)
    alt 연결 해제 실패
        W->>DB: Identity Cleanup Task (RETRYABLE 재시도 / NEEDS_OPERATOR)
    end
    W->>DB: Account 제거 + Account Deletion Record(Account ID·삭제 일시) + AUDIT-USER-002
```

## 9. Backup 보호 (CTRL-DATA-007 ~ 009)

| 항목 | 구현 결정 (도구 상세는 운영 설계 TASK-00000012) |
|---|---|
| 생성 | `pg_dump`(custom 형식) 출력을 파일로 쓰지 않고 바로 공개 Key 암호화 도구로 Pipe → 암호화 파일만 Disk에 남김 |
| 암호화 Key | 공개 Key 방식 : Host에는 수신자 공개 Key만, 개인 Key(SI-11)는 Operator Offline 보관. Host 침해로 과거 Backup을 복호화할 수 없다 (SEC-SECRET-011) |
| 무결성 | 암호화 파일 SHA-256을 함께 기록, 전송 후·복원 전 대조 |
| 위치 | Host 밖 저장소(권장, 위치 WA-56 TBD) + 운영 Database Disk와 다른 경로. 결정 전에는 Host의 별도 디렉터리 + 개발 PC 정기 복사 |
| 보관 | 14일, 만료본 자동 삭제 |
| Meal Photo Backup | 사용자 결정 대기 (SEC-BACKUP-006). 하기로 하면 같은 방식(암호화·14일·재삭제) 적용 |
| 복원 | Operator만, Runbook으로만. 복원 후 **서비스를 열기 전** Account Deletion Record의 모든 Account 재삭제 → `edge` 개방. 기록 AUDIT-OPS-005 |
| 복원 검증 | 기본은 Test Host 자신의 Backup. Pub Backup 복원 확인은 EXC-SEC-002 조건 (외부 발송 차단 설정 `EXTERNAL_SENDING_DISABLED=true`, 검증 직후 삭제, 기록) |
