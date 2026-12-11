# IA — quota

- 작성 : TASK-00000008 (2026-12-12)
- 입력 : [abr/quota.md](../abr/quota.md), ADR-009, [data-architecture.md](../../architecture/data-architecture.md) 4.3절
- 위치 : backend `bapsimlog/interface/quota/`, `bapsimlog/infrastructure/quota/`. quota는 mobile 전용 IA가 없다 (남은 횟수 표시는 IA-MEAL-104 `get_recognition_usage`).

## 1. Inbound

### IA-QUOTA-001 QuotaPort In-Process Adapter

| 항목 | 내용 |
|---|---|
| Layer | IA |
| Application / Module | backend / quota |
| Direction / Type | Inbound(quota 기준) / Controller — meal이 정의한 `QuotaPort`를 구현해 quota ABR을 부르는 Module 간 Adapter (application-architecture.md Module 경계) |
| Description | meal ABR의 `QuotaPort.status / reserve / settle` 호출을 quota ABR 호출로 바꾼다. 같은 Process·같은 UoW에서 실행한다. |
| Calls ABR | ABR-QUOTA-001(reserve), 002(settle), 003(status) |
| Implements Port | `QuotaPort` (정의 : ABR-MEAL 3절) |
| Input | `account_id`, `time_zone`, `idempotency_key`(UUID), `kind`(`PHOTO_RECOGNITION` / `MANUAL_ENTRY` / `REESTIMATE`), `reservation_id`, `outcome` |
| Output | `QuotaStatus(limit, used, remaining, resets_at, limit_reached, daily_cap_reached)`, `ReserveResult(Reserved(reservation_id, expires_at) / AlreadySettled(reservation_id, outcome) / Rejected(reason, status))` |
| Data Mapping | meal Port 타입 ↔ quota Command / Result (meal은 quota 내부 타입을 import하지 않는다) |
| Error Mapping | 한도 거부는 오류가 아니라 `Rejected(reason=USER_LIMIT / DAILY_CAP)`로 돌려준다 → meal이 `RECOGNITION_LIMIT_EXCEEDED` / `AI_DAILY_CAP_REACHED`로 판정. Database 장애 → `SERVICE_TEMPORARILY_UNAVAILABLE` |
| Dependencies | CF-06 |
| Related Requirements / UC | FR-MEAL-012, FR-MEAL-018 / UC-MEAL-001, 003 |
| Priority | Must |
| Acceptance Criteria | ① meal 코드에 quota Domain 타입 import 없음 (Import 규칙 검사). |

### IA-QUOTA-002 Recognition Usage Controller

| 항목 | 내용 |
|---|---|
| Layer | IA |
| Application / Module | backend / quota |
| Direction / Type | Inbound / Controller |
| Calls ABR | ABR-QUOTA-003 |
| Endpoint | `GET /api/v1/recognition-usages/today` |
| Input | Header `X-Time-Zone` 필수. Query 없음 |
| Output | 200 `RecognitionUsageDto{limit, used, remaining, resetsAt, limitReached, dailyCapReached}` |
| Data Mapping | `RequesterContext` + Time Zone → `GetRecognitionUsageQuery`. `resetsAt` = 다음 현지 00:00을 RFC 3339(Offset 포함) |
| Error Mapping | `TIME_ZONE_REQUIRED` 422, Database 장애 503 |
| Dependencies | CF-03, CF-04 |
| Related Requirements / UC / SCN | FR-MEAL-012 / UC-MEAL-001 / SCN-ERR-MEAL-005 |
| Priority / Acceptance Criteria | Must / ① 예약 중 1건 + 사용 29 → `remaining` 0이 아니라 1, `used` 29 (예약은 사용 수에 넣지 않음). |

### IA-QUOTA-003 quota Job Handler

| 항목 | 내용 |
|---|---|
| Layer | IA |
| Application / Module | backend / quota |
| Direction / Type | Inbound / Controller (주기 작업·Job) |
| Calls ABR | ABR-QUOTA-004 (주기 `quota.reservation.reclaim`, 1분), ABR-QUOTA-005 (Job `quota.account_data.purge`, `AccountDeletionConfirmed` 구독) |
| Input | `limit`(기본 1,000), `accountId` |
| Output / Data Mapping | 회수 건수 → 운영 Log. Payload → Command |
| Error Mapping | 일시 오류 → `RETRY` |
| Dependencies / Priority | CF-02, CF-11 / Must |
| Acceptance Criteria | ① 2분 지난 예약이 다음 실행에서 반환된다. |

## 2. Outbound

- 공통 항목 : Layer = IA, Application / Module = backend / quota, Direction = Outbound, Type = Gateway, Dependencies = CF-06, Priority = Must (005는 Should), FD = FD-QUOTA-001.

| ID | 이름 | Implements Port | Data Mapping (Domain 속성) | Error Mapping | Acceptance Criteria |
|---|---|---|---|---|---|
| IA-QUOTA-004 | Recognition Usage Gateway | `RecognitionUsageRepository` | 일별 사용 : (`accountId`, `localDate`) → `usedCount`, `reservedCount`. 예약 : `reservationId`, `accountId`, `localDate`, `idempotencyKey`, `kind`, `status`(`RESERVED` / `SETTLED` / `RELEASED`), `outcome`, `expiresAt`, `createdAt`. `try_reserve`는 조건(`used + reserved < limit`) 갱신 1문장 + 예약 추가 | (Account, Idempotency Key) 유일 위반 → 기존 예약 반환, Database 장애 → `SERVICE_TEMPORARILY_UNAVAILABLE` | 동시 2요청(남은 1) → 1건만 예약 |
| IA-QUOTA-005 | AI Call Usage Gateway | `AiCallUsageRepository` | (`seoulDate`) → `usedCount`, `reservedCount`, 예약 ID 목록. 상한 0이면 집계만 | 같음 | 상한 도달 시 `try_reserve` false |
