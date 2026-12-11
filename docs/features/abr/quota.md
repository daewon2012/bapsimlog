# ABR — quota

- 작성 : TASK-00000008 (2026-12-12)
- 입력 : [ebr/quota.md](../ebr/quota.md), [data-architecture.md](../../architecture/data-architecture.md) 4.3절, ADR-009
- 위치 : backend `bapsimlog/application/quota/` (mobile 없음)
- `meal` Module은 자신이 정의한 `QuotaPort`로만 quota를 부른다. `QuotaPort`의 구현은 quota의 IA-QUOTA-001(같은 Process 함수 호출, R-MOD-04)이며 아래 Use Case를 호출한다.

### ABR-QUOTA-001 Recognition 예약 (ReserveRecognition)

| 항목 | 내용 |
|---|---|
| Layer | ABR |
| Application / Module | backend / quota |
| Description | AI 호출 전 User 한도와 전체 상한에서 1회를 예약한다. 같은 Idempotency Key면 이전 예약·결과를 돌려준다. |
| Actor / Permission | User (meal Use Case 경유) / Food Recognition Request |
| Input | Account ID, User Time Zone, Idempotency Key, 요청 종류(`PHOTO_RECOGNITION` / `MANUAL_ENTRY` / `REESTIMATE`) |
| Output | 예약 ID + 만료 시각 / 이전 결과 있음(확정된 예약) / 거부(사유, 남은 횟수 0, 다음 가능 시각) |
| Flow | 1. 현지 날짜(EBR-SHARED-003). 2. `RecognitionUsageRepository.find_reservation_by_key(account_id, key)` 있으면 반환. 3. `RecognitionUsageRepository.try_reserve(account_id, local_date, limit, key, expires_at)` — 조건부 증가 (EBR-QUOTA-001 ①). 4. 실패 → RecognitionLimitReached → 거부. 5. 전체 상한 활성 시 `AiCallUsageRepository.try_reserve(seoul_date, cap)` — 실패 시 Rollback → DailyAICallCapReached → 거부. |
| EBR Used | EBR-QUOTA-001, 002, EBR-SHARED-003 |
| Ports Required | `RecognitionUsageRepository`, `AiCallUsageRepository` |
| Transaction Boundary | 1 ~ 5단계 짧은 UoW 1개 (Tx-A). AI 호출 전 Commit. |
| Events | RecognitionLimitReached, DailyAICallCapReached |
| Failure / Exception | `RECOGNITION_LIMIT_EXCEEDED`, `AI_DAILY_CAP_REACHED`, `TIME_ZONE_REQUIRED` |
| Dependencies | CF-01(Limit·Cap 설정), CF-06, CF-07 |
| Related Requirements | FR-MEAL-012, FR-MEAL-020 |
| Related Use Cases | UC-MEAL-001 E5, UC-MEAL-003 E1 |
| Related Scenarios | SCN-ERR-MEAL-003, SCN-BACKEND-MEAL-001 |
| Priority | Must |
| Acceptance Criteria | ① 남은 1회에 동시 2요청 → 하나만 예약. ② 같은 Key 재요청 → 같은 예약 ID, 예약 수 증가 없음. ③ 상한 0(비활성) → 전체 상한 검사 생략. |

### ABR-QUOTA-002 Recognition 확정·반환 (SettleRecognition)

| 항목 | 내용 |
|---|---|
| Layer | ABR |
| Application / Module | backend / quota |
| Description | AI 호출 결과에 따라 예약을 사용 수로 확정하거나 반환한다. |
| Actor / Permission | Server 내부 (meal Use Case 경유) |
| Input | 예약 ID, 결과 종류(`SUCCESS` / `FOOD_NOT_FOUND` / `SERVICE_ERROR` / `TIMEOUT`) |
| Output | 확정 후 사용 수, 남은 횟수 |
| Flow | 1. 예약 조회(이미 확정·반환이면 그대로 반환 — 멱등). 2. EBR-QUOTA-001 ② 규칙으로 User·전체 사용 수 반영. |
| EBR Used | EBR-QUOTA-001, 002 |
| Ports Required | `RecognitionUsageRepository`, `AiCallUsageRepository` |
| Transaction Boundary | 짧은 UoW 1개 (Tx-B). meal의 결과 반영 UoW와 같은 UoW로 묶을 수 있다 (같은 Database, ABR-MEAL-003 참고). |
| Events | 없음 |
| Failure / Exception | 예약 없음(만료 회수 후) → 사용 수 반영 없이 성공 처리 (User에게 유리) |
| Dependencies | CF-06 |
| Related Requirements | FR-MEAL-012 |
| Related Use Cases | UC-MEAL-001 |
| Related Scenarios | SCN-BACKEND-MEAL-001 |
| Priority | Must |
| Acceptance Criteria | ① `SERVICE_ERROR` → 사용 수 변화 없음. ② `FOOD_NOT_FOUND` → +1. ③ 2회 확정 → 1회만 반영. |

### ABR-QUOTA-003 남은 Recognition 횟수 조회 (GetRecognitionUsage)

| 항목 | 내용 |
|---|---|
| Layer | ABR |
| Application / Module | backend / quota |
| Description | 오늘 Limit, 사용 수, 남은 횟수, 다음 가능 시각, 한도 도달 여부(User·전체)를 돌려준다. App 표시와 meal의 식사 기록 시작 판정(`QuotaPort.status`)에 쓴다. |
| Actor / Permission | User / Recognition Usage Read Own |
| Input | Account ID, User Time Zone |
| Output | limit, used, remaining, resetsAt, limitReached, dailyCapReached |
| Flow | 1. 현지 날짜. 2. 사용·예약 수 조회. 3. 전체 상한 활성 시 전체 사용 수 조회. |
| EBR Used | EBR-QUOTA-001, 002 |
| Ports Required | `RecognitionUsageRepository`, `AiCallUsageRepository` |
| Transaction Boundary | 읽기 전용 |
| Events | 없음 |
| Failure / Exception | `TIME_ZONE_REQUIRED`, `AUTHENTICATION_REQUIRED` |
| Dependencies | CF-01, CF-04 |
| Related Requirements | FR-MEAL-012, FR-MEAL-020 |
| Related Use Cases | UC-MEAL-001 |
| Related Scenarios | SCN-ERR-MEAL-003 |
| Priority | Must |
| Acceptance Criteria | ① 사용 30 / 30 → remaining 0, limitReached true, resetsAt = 내일 00:00 현지. |

### ABR-QUOTA-004 만료 예약 회수 (ReclaimExpiredReservations)

| 항목 | 내용 |
|---|---|
| Layer | ABR |
| Application / Module | backend / quota |
| Description | 만료 시각이 지난 확정 안 된 예약을 반환한다 (주기 1분, User에게 유리하게 미차감). |
| Actor / Permission | Server 내부 |
| Input | 현재 시각, 건수 상한 |
| Output | 회수 건수 |
| Flow | `RecognitionUsageRepository.release_expired(now, limit)`, `AiCallUsageRepository.release_expired(now, limit)` |
| EBR Used | EBR-QUOTA-001 ③ |
| Ports Required | `RecognitionUsageRepository`, `AiCallUsageRepository` |
| Transaction Boundary | 묶음별 UoW, `SKIP LOCKED` 동작은 Gateway |
| Events | 없음 |
| Failure / Exception | 다음 주기 재처리 |
| Dependencies | CF-06, CF-11 |
| Related Requirements | FR-MEAL-012 |
| Related Use Cases | UC-MEAL-001 |
| Related Scenarios | SCN-ERR-MEAL-002 |
| Priority | Must |
| Acceptance Criteria | ① 만료 2분 지난 예약 → 반환, 사용 수 변화 없음. |

### ABR-QUOTA-005 quota 데이터 삭제 (PurgeQuotaData)

| 항목 | 내용 |
|---|---|
| Layer | ABR |
| Application / Module | backend / quota |
| Description | AccountDeletionRequested Job. 그 Account의 사용 수·예약을 삭제하고 AccountDataPurged(quota)를 발행한다. 전체 사용 수(AG-11)는 Account와 무관해 그대로 둔다. |
| Actor / Permission | Server 내부 |
| Input | Account ID |
| Output | 완료 |
| Flow | `RecognitionUsageRepository.delete_by_account` → AccountDataPurged |
| EBR Used | EBR-QUOTA-001 |
| Ports Required | `RecognitionUsageRepository` |
| Transaction Boundary | UoW 1개, 멱등 |
| Events | AccountDataPurged |
| Failure / Exception | Job 재시도 |
| Dependencies | CF-06, CF-11 |
| Related Requirements | FR-USER-004 |
| Related Use Cases | UC-USER-002 |
| Related Scenarios | SCN-BACKEND-USER-001 |
| Priority | Must |
| Acceptance Criteria | ① 실행 후 해당 Account 사용 수 행 없음. |

## Port 정의

| Port | Method | 정의 ABR |
|---|---|---|
| `RecognitionUsageRepository` | `find_reservation_by_key(account_id, idempotency_key)`, `try_reserve(account_id, local_date, limit, idempotency_key, expires_at) -> Reservation \| None`, `settle(reservation_id, outcome)`, `get_usage(account_id, local_date)`, `release_expired(now, limit)`, `delete_by_account(account_id)` | 001 ~ 005 |
| `AiCallUsageRepository` | `try_reserve(date, cap, reservation_id) -> bool`, `settle(reservation_id, outcome)`, `get_usage(date)`, `release_expired(now, limit)` | 001 ~ 004 |
| `QuotaPort` (meal이 정의, quota가 구현) | `status(account_id, time_zone)`, `reserve(account_id, time_zone, idempotency_key, kind)`, `settle(reservation_id, outcome)` | ABR-MEAL-001, 003 ~ 006, 014 |
