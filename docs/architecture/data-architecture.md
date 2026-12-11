# 밥심로그 Data Architecture (5단계)

- 작성 : TASK-00000007 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/architecture.md` 10절
- 이 문서는 Database 설계(TASK-00000010, `.ai/templates/templates/app/docs/database.md`)의 입력이다. Table·Column은 여기서 정하지 않는다.
- 관련 ADR : ADR-003, ADR-005, ADR-007, ADR-008, ADR-009, ADR-013, ADR-015

## 1. 저장소 구성

| 저장소 | 제품 | 내용 | 소유 | 근거 |
|---|---|---|---|---|
| 운영 Database | PostgreSQL 18.7 (Container `db`) | 모든 Context의 상태, Login Session, Email Link, Draft, Recognition 사용 수, Background Job, Audit 기록 | backend (Database 1개, Schema는 Module별로 나눔) | TC-05, ADR-003 |
| Meal Photo 저장소 | Host 파일 Volume (`meal-photos`, `api`·`worker`만 Mount) | 메타데이터를 제거한 JPEG 원본 | backend `meal` Module | WA-16, ADR-007 |
| 인증서 저장소 | Caddy Data Volume (`edge-data`) | TLS 인증서·Key (Pub) | edge | SEC-SECRET-009 |
| Backup 저장소 | Host 밖 (위치 TBD) | 암호화 Database Dump (Meal Photo 포함 여부 TBD) | Operator | NFR-BACKUP-001 ~ 003, TASK-00000012 |
| S1 App 기기 저장 | OS 보안 저장소 | 사용 Credential·갱신 Credential만 | mobile | SEC-DEVICE-001, WA-05 |

### 1.1 Context별 Schema 소유

하나의 Database 안에서 Module별 Postgres **Schema**를 나눠 소유를 드러낸다. Module은 다른 Module Schema의 Table에 쓰지 않는다. `intake`의 조회 전용 Read Model만 `meal`·`profile` Table을 읽을 수 있다 (R-MOD-01).

| Schema | Module | 주요 데이터 (Aggregate) |
|---|---|---|
| `identity` | identity | Account(Login Method, Email Credential, Consent), Login Session, Email Link, Account Deletion Record, SNS 연결 해제 Cleanup Task |
| `profile` | profile | Daily Calorie Goal, Goal Change |
| `meal` | meal | Meal Recording Draft, Meal Photo(메타 정보·상태), Meal Record, Food Item, Meal Photo Cleanup Task |
| `quota` | quota | Daily Recognition Usage, Recognition 예약, Daily AI Call Usage |
| `platform` | platform | Background Job(Outbox), Audit 기록, Idempotency 기록 |

Database 계정 : Application 계정(DML만, Schema 변경 권한 없음, SI-01)과 Migration 계정(Schema 소유, SI-02)을 분리한다 (SEC-AUTHN-018 ③). Audit Table은 Application 계정에 INSERT·SELECT만 준다 (SEC-AUDIT-004).

## 2. ID 전략

| 항목 | 결정 | 근거 |
|---|---|---|
| 내부 식별자 | **UUIDv7** (시간 순서 + 74bit 무작위). ABR의 `IdGenerator` Port, FD 구현은 Python 3.14 `uuid.uuid7()` | 순차 값 노출 방지, B-Tree Index 삽입 효율, 분산 생성 불필요 (ADR-015) |
| 외부 노출 식별자 | 내부 UUID를 그대로 API에 노출한다. 추측 방지는 식별자가 아니라 **소유 확인**(SEC-AUTHZ-002, SEC-API-002)으로 보장한다 | 단순성 |
| Meal Photo 저장 Key | Meal Photo ID와 별개의 **UUIDv4**(122bit 무작위)로 파일 경로를 만든다 (`{앞 2자리}/{key}.jpg`) | SEC-FILE-003 ① 추측 불가 경로 |
| Credential·Link 값 | 256bit 무작위 값(`secrets.token_urlsafe(32)`). Database에는 HMAC-SHA256(Key SI-08 / SI-09) 값만 저장 | SEC-SESS-006, SEC-AUTHN-010, ADR-005 |
| Idempotency Key | App이 만든 UUID. (Account ID, Key) 단위로 저장 | SEC-API-004 |

## 3. Multi-Tenant

사용하지 않는다. 밥심로그는 단일 서비스이며 Tenant 개념이 없다 ([security-policy.md](../security/security-policy.md) 5절). 데이터 격리는 **Account 소유 Column(account_id) + 모든 조회 조건에 요청자 Account ID 강제**로 한다. Repository Port Method는 Account ID를 필수 인자로 받는다 (SEC-AUTHZ-002, TB-09).

## 4. 일관성

### 4.1 Transaction 범위

- 원칙 : 한 요청 = 한 Transaction(Unit of Work) = 한 Aggregate 변경 (aggregates.md).
- ABR이 `UnitOfWork` Port로 경계를 정하고, FD가 SQLAlchemy `AsyncSession`으로 구현한다.
- **예외 (같은 Database이므로 한 Transaction으로 묶는다)** — 즉시 일관성이 필요한 Command만 :

| Command | 한 Transaction에 포함 | 근거 |
|---|---|---|
| Meal Record 저장 / Direct Entry 저장 | Meal Record 생성(sourceDraftId 유일) + Meal Photo `TEMPORARY → ATTACHED` 조건부 변경(사진 있는 경우) + Draft `SAVED` | BR-MEAL-017, 018, NFR-REL-004, OQ-DOMAIN-010 ① (ADR-008) |
| Account Deletion 확정 | Account `DELETING` + 모든 Login Session `REVOKED` + Account Deletion Record 생성 + Audit 기록 + Background Job(AccountDeletionRequested) | SEC-SESS-004 ③, SEC-AUDIT-003 |
| Account 등록 | Account 생성 + 기본 Daily Calorie Goal 생성(동기 Handler) + Consent | FR-INTAKE-005 AC-1 (생성 전 조회 회피) |
| Meal Record 삭제 | Meal Record 삭제 + Meal Photo 정리 Job 등록 | FR-MEAL-019 (파일 삭제는 Commit 후 worker) |

### 4.2 OQ-DOMAIN-010 ① Meal Record + Meal Photo 원자 저장 (ADR-008)

```mermaid
sequenceDiagram
    participant App as S1 App
    participant API as backend api
    participant FS as Meal Photo 저장소
    participant DB as Postgres
    App->>API: Meal Photo 업로드 (Draft 시작)
    API->>API: JPEG 검증·메타데이터 제거 재인코딩
    API->>FS: 임시 이름으로 기록 → fsync → 최종 Key로 Rename
    API->>DB: Meal Photo(TEMPORARY) + Draft 생성 (Tx-1)
    Note over API,DB: Rename 후 Tx-1 실패 → 파일만 남음 → 고아 파일 점검이 정리
    App->>API: 저장 (Draft ID)
    API->>DB: BEGIN
    API->>DB: Draft 상태 확인 (FOR UPDATE)
    API->>DB: Meal Record INSERT (source_draft_id UNIQUE)
    API->>DB: UPDATE Meal Photo SET ATTACHED WHERE id=? AND status='TEMPORARY'
    alt 1행 변경
        API->>DB: Draft SAVED, COMMIT
        API-->>App: 201 Meal Record
    else 0행 (정리가 먼저 가져감) 또는 오류
        API->>DB: ROLLBACK
        API-->>App: 오류 (Draft 만료 / 재시도)
    end
    Note over App,API: 같은 Draft 재요청 → UNIQUE 충돌 → 기존 Meal Record 반환 (NFR-REL-001)
```

- 파일은 업로드 시점에 최종 위치에 쓰이고 저장 시점에는 **Database 상태만** 바뀌므로 파일과 Database 사이의 분산 Transaction이 필요 없다.
- 정리(worker)는 `TEMPORARY`이고 기준 시간(업로드 후 6시간)이 지난 Meal Photo만 `UPDATE ... SET status='CLEANING' WHERE status='TEMPORARY' AND uploaded_at < :cutoff ... FOR UPDATE SKIP LOCKED`로 가져간 뒤 파일을 지운다. 저장 Transaction과 같은 행을 잠그므로 둘 중 하나만 성공한다 (AG-07 동시성).
- 정리 기준 6시간, 실행 주기 15분 → 최대 보관 약 6시간 15분 ≤ 상한 24시간 (SEC-FILE-004, ASSUMPTION-SEC-012, FR-MEAL-016 TBD 해소).
- 업로드 중 연결이 끊기면 임시 이름 파일은 Rename 전에 버리고, 남은 임시 파일·Database에 없는 파일은 worker의 고아 파일 점검(하루 1회)이 지운다 (NFR-REL-007).

### 4.3 OQ-DOMAIN-010 ② Recognition Limit 동시성 (ADR-009)

```mermaid
sequenceDiagram
    participant API as backend api (meal)
    participant Q as quota (QuotaPort)
    participant DB as Postgres
    participant AI as AI Food Recognition Service
    API->>Q: reserve(accountId, localDate, idempotencyKey)
    Q->>DB: Tx-A BEGIN
    Q->>DB: 같은 Idempotency Key 예약/결과 있으면 그대로 반환
    Q->>DB: INSERT usage(account, date) ON CONFLICT DO NOTHING
    Q->>DB: UPDATE usage SET reserved=reserved+1 WHERE used+reserved < limit RETURNING
    alt 0행
        Q-->>API: LIMIT_REACHED (Direct Entry 안내)
    else 1행
        Q->>DB: (상한 활성 시) 전체 하루 사용 수 같은 방식 예약, 실패 시 ROLLBACK
        Q->>DB: 예약 기록(만료 = 지금 + 2분) INSERT, COMMIT
        Q-->>API: reservationId
        API->>AI: 인식 요청 (Transaction 밖, 최대 30초)
        AI-->>API: 결과 / 오류
        API->>Q: settle(reservationId, outcome)
        Q->>DB: Tx-B : 성공·음식 없음 → used+1, reserved-1 / 서비스 오류·시간 초과 → reserved-1
    end
```

- 판정 기준 : `used + reserved < Recognition Limit` 을 **한 문장 조건부 UPDATE**로 검사·증가하므로 동시 요청이 마지막 1회를 함께 가져갈 수 없다 (QA-009). 사용 수(`used`)는 결과 확정 후에만 늘어난다 (BR-MEAL-028, WA-25 : 서비스 오류는 차감하지 않음).
- AI 호출 중에는 Transaction·행 잠금을 잡지 않는다 (긴 Transaction 방지).
- Process가 호출 도중 죽어 확정하지 못한 예약은 만료 시각이 지나면 worker가 반환한다(`reserved-1`) — 사용자에게 유리한 쪽(차감 안 함)으로 회수한다.
- 같은 `Idempotency-Key` 재전송은 저장된 예약·결과를 그대로 돌려주어 두 번 차감하지 않는다 (SEC-API-004 ③).
- 하루 경계 : User 한도는 요청 시점 `X-Time-Zone` 기준 현지 날짜(BR-MEAL-029), 전체 상한은 Asia/Seoul 날짜(WA-49).

### 4.4 Aggregate 간 결과적 일관성

| 흐름 | 방식 |
|---|---|
| AccountDeletionRequested → profile·meal·quota 데이터 삭제 → Account 제거 | Background Job(Outbox)을 같은 Transaction에 기록 → worker가 Module별 Purge Handler를 차례로 실행(각 Handler는 멱등) → 모두 끝나면 Account 제거. Meal Photo 파일 삭제 실패는 Cleanup Task로 재시도 (WA-30) |
| MealRecordDeleted → Meal Photo 파일 삭제 | 같은 Transaction에 정리 Job 기록 → worker가 파일 삭제, 실패 시 지수 대기 재시도, 상한(기본 10회) 후 `EXHAUSTED`로 Operator 확인 (NFR-OPER-005) |
| 미인증 Account 7일 경과 삭제 (WA-47), 만료 Draft·Login Session·Email Link 정리 | worker 주기 작업 |

Background Job은 `FOR UPDATE SKIP LOCKED`로 가져가 같은 작업을 두 번 처리하지 않는다 (AG-09 동시성). Job Payload에는 식별자만 담고 개인 데이터(Email, 사진, Food Item)는 담지 않는다.

## 5. 동시성 제어

| 대상 | 방식 |
|---|---|
| Meal Record 수정·삭제 | 낙관적 잠금 : `version` Column, `UPDATE ... WHERE id=? AND version=?` 0행이면 `MEAL_RECORD_VERSION_CONFLICT` (BR-MEAL-021, QA-011) |
| Account 첫 등록(같은 SNS 계정·Email 동시) | Unique 제약(Login Method 외부 식별자, 정규화 Email) + 충돌 시 기존 결과로 수렴 (NFR-REL-003) |
| Email Link 사용 | `UPDATE ... SET status='USED' WHERE status='ISSUED' AND expires_at > now()` 조건부 변경 |
| Login Session 갱신 | 갱신 Credential Hash로 행 잠금 후 Rotation. 이미 사용된 값이면 Session `REVOKED` (SEC-SESS-003) |
| Daily Calorie Goal | 마지막 저장 값 적용 (같은 값 재저장 멱등) |
| Recognition 사용 수 | 4.3절 조건부 UPDATE |
| Deployment Run | Host의 잠금 파일 (배포 설계 TASK-00000011) |

## 6. Cache

사용하지 않는다. Daily Intake·Monthly Eating Habit은 조회 시 Meal Record에서 계산한다 (집계 Table 없음 → NFR-INTEG-001 자동 충족). 성능은 `(account_id, meal_date)` Index로 확보한다 (Database 설계에서 확정). 1,000명 × 하루 수 건 규모에서 한 달 조회는 수백 행 수준이다. 측정 결과 QA-002를 넘으면 그때 집계 Table을 ADR로 도입한다.

Process Memory 사용 : SNS JWKS 공개 Key(만료 24시간), 설정값(Recognition Limit 등 — 변경 시 재기동, NFR-OPER-002).

## 7. 파일 / 대용량 데이터

| 항목 | 결정 |
|---|---|
| 위치 | Host 파일 Volume, Container 경로 `/data/meal-photos` (`api`·`worker`만 Mount). Web 공개 경로 밖 (SEC-FILE-003 ②) |
| 형식 | 서버에서 재인코딩한 JPEG만 (메타데이터 제거, 긴 변 ≤ 1,600px). 실행 권한 없음 |
| 참조 | Meal Photo 행에 저장 Key만 저장. 제공은 `GET /api/v1/meal-photos/{id}/content` (소유 확인 후 Stream, `Content-Type: image/jpeg`, `nosniff`, `no-store`) — 서명 URL을 쓰지 않는다 (SEC-AUTHZ-004) |
| 용량 산정 | 재인코딩 후 장당 약 0.3 ~ 0.5MB 가정 × 기록 수. 예 : 활성 User 500명 × 하루 3건 × 0.4MB ≈ 하루 0.6GB, 연 약 220GB. 실제 기록 수·증설 기준은 NFR-SCALE-002 TBD → Health 점검에 사용량 포함 (NFR-OBS-004) |
| 교체 경로 | 용량·Backup 요구가 커지면 `MealPhotoStoragePort`의 S3 호환 Gateway를 추가해 교체 (ADR-007) |

## 8. 보존 / Backup

| 대상 | 보존 | 근거 |
|---|---|---|
| Meal Record·Meal Photo | Meal Record 삭제 또는 Account Deletion까지 | WA-16, SEC-DATA-006 |
| 임시 Meal Photo·만료 Draft | 업로드 후 6시간 (상한 24시간) | SEC-FILE-004 |
| 끝난 Login Session | 종료 후 30일 내 삭제 | SEC-SESS-006 |
| Email Link 기록 | 7일 후 삭제 | ASSUMPTION-SEC (Q-46) |
| Audit 기록, Account Deletion Record | 1년 | SEC-AUDIT-006, WA-51 |
| Database Backup | 하루 1회, 14일 보관, 암호화, Host 밖 저장 (RPO 24시간, RTO 4시간) | WA-35, SEC-BACKUP-001 ~ 004 |
| Meal Photo Backup | TBD (NFR-BACKUP-002, SEC-BACKUP-006) — 운영 설계에서 결정 | - |
| Backup 복구 후 | Account Deletion Record 기준으로 삭제된 Account 재삭제 (WA-40) | SEC-BACKUP-004 |

## 9. 시각

- 모든 시각은 UTC `timestamptz`로 저장한다. 현재 시각은 ABR `Clock` Port로 얻는다.
- 식사 일시는 UTC + 기록 당시 User Time Zone(IANA 이름)을 함께 저장하고 Meal Date는 저장 시 계산해 함께 둔다 (WA-22, WA-44, DA-02).
- Daily Calorie Goal 적용 날짜는 날짜(`date`) 값으로 저장한다 (WA-43).
- Host·Container 시각은 NTP로 동기화한다 (SEC-AUDIT-004 ⑤).
