# `quota` Schema Table 정의

- 작성 : TASK-00000010 (2026-12-12)
- Module : backend `quota` (BC-04 Recognition Quota). 기능 24-01 ~ 24-04. `meal`은 `QuotaPort`(IA-QUOTA-001)로만 사용
- 형식·등급·오류 코드 규칙은 [identity.md](identity.md) 머리말과 같다.
- 한도 판정 `used_count + reserved_count < limit`은 설정값(`RECOGNITION_DAILY_LIMIT` 기본 30, `AI_DAILY_CALL_CAP` 기본 0=비활성)을 쓰므로 CHECK가 아니라 **한 문장 조건부 UPDATE**로 보장한다 (ADR-009, EBR-QUOTA-001 ①, [constraints.md](../constraints.md) 3절).

Table 목록 : `daily_recognition_usage`, `recognition_reservation`, `daily_ai_call_usage`

---

## daily_recognition_usage

### 개요
- 설명 : Account × 현지 날짜별 Recognition 사용 수와 예약 수.
- Domain 출처 : AG-10 Daily Recognition Usage Aggregate Root (Recognition Limit V-20, User Time Zone V-17)
- 보존 정책 : `usage_on`이 90일 지난 행 물리 삭제 (data-protection-design.md 7절 "Database 설계 확정" → 90일로 확정, SEC-DATA-001 권장 범위). Account Deletion 시 삭제 (`quota.account_data.purge`)

### Columns
| Column | 논리 타입 | NULL | DEFAULT | 보안 등급 | 설명 | 출처 Rule |
|---|---|---|---|---|---|---|
| `id` | IDENTIFIER | N | | I | 식별자 | |
| `account_id` | IDENTIFIER | N | | C | User (Schema 밖 — FK 없음) | BR-MEAL-027 |
| `usage_on` | DATE | N | | C | 사용 날짜 = 요청 시점 `X-Time-Zone` 현지 날짜 | BR-MEAL-029, WA-22 |
| `used_count` | INTEGER | N | `0` | C | 확정된 사용 수 (정상·음식 없음 결과만, 증가만) | BR-MEAL-028, WA-25 |
| `reserved_count` | INTEGER | N | `0` | C | 확정 전 예약 수 | ADR-009 |
| `created_at` | TIMESTAMP | N | | I | 생성 | |
| `updated_at` | TIMESTAMP | N | | I | 마지막 변경 | |

### Keys / Constraints
| 이름 | 종류 | Column | 규칙 | 위반 시 오류 코드 | 출처 Rule |
|---|---|---|---|---|---|
| `pk_recog_usage` | PRIMARY KEY | `id` | | | |
| `uq_recog_usage_account_date` | UNIQUE | `account_id`, `usage_on` | Account·날짜별 1행 | 수렴 (`INSERT ... ON CONFLICT DO NOTHING` 후 조건부 UPDATE) | AG-10, ADR-009 |
| `ck_recog_usage_counts` | CHECK | `used_count`, `reserved_count` | 둘 다 0 이상 | `INTERNAL_ERROR` (Limit 초과는 조건부 UPDATE 0행 → `RECOGNITION_LIMIT_EXCEEDED`) | BR-MEAL-027 |

### Foreign Keys
없음 (README 7절).

### Indexes
| 이름 | Column (순서) | UNIQUE | Access Pattern |
|---|---|---|---|
| `uq_recog_usage_account_date` | `account_id`, `usage_on` | Y | AP-QUO-001, AP-QUO-003, AP-QUO-005 |
| `ix_recog_usage_usage_on` | `usage_on` | N | AP-QUO-006 |

### 입력 검증 값 (API / UI 공유)
| Column | 필수 | 길이 / 범위 | 형식 / 허용 값 |
|---|---|---|---|
| `X-Time-Zone` (→ `usage_on`) | Y | 1 ~ 64 | IANA 이름 |

---

## recognition_reservation

### 개요
- 설명 : Recognition 예약 (GLOSSARY). AI 호출 전 1회를 잡아 두고 결과로 확정·반환한다. (Account, Idempotency Key)로 재전송을 수렴시킨다 — 범용 Idempotency Table 대신 쓰는 저장소 (OQ-FEAT-006 결정).
- Domain 출처 : AG-10 내부 (EBR-QUOTA-001, ADR-009). Daily AI Call Usage 예약도 같은 행이 나타낸다 (`ai_call_usage_on`)
- 보존 정책 : `RESERVED`는 2분 후 만료 → worker 1분 주기로 `RELEASED`. 끝난 예약(`SETTLED`·`RELEASED`)은 `settled_at` 후 2일에 물리 삭제 (재전송 수렴 기간 확보, OQ-DB-003). Account Deletion 시 삭제

### Columns
| Column | 논리 타입 | NULL | DEFAULT | 보안 등급 | 설명 | 출처 Rule |
|---|---|---|---|---|---|---|
| `id` | IDENTIFIER | N | | I | `reservationId` | |
| `account_id` | IDENTIFIER | N | | C | User | EBR-QUOTA-001 |
| `usage_on` | DATE | N | | C | User 현지 날짜 (일별 사용 행 Key) | BR-MEAL-029 |
| `ai_call_usage_on` | DATE | N | | I | 전체 AI 호출 날짜 (Asia/Seoul). 상한 비활성이어도 집계 | WA-49, EBR-QUOTA-002 ② |
| `idempotency_key` | IDENTIFIER | N | | I | `Idempotency-Key` (App UUID) | SEC-API-004 ③ |
| `kind` | CODE(20) | N | | I | `PHOTO_RECOGNITION` / `MANUAL_ENTRY` / `REESTIMATE` | IA-QUOTA-001 |
| `status` | CODE(12) | N | `'RESERVED'` | I | `RESERVED` / `SETTLED` / `RELEASED` | EBR-QUOTA-001 ② ③ |
| `outcome` | CODE(16) | Y | | I | `SUCCESS` / `FOOD_NOT_FOUND` / `SERVICE_ERROR` / `TIMEOUT` / `EXPIRED`. NULL = 미확정 | BR-MEAL-028 |
| `expires_at` | TIMESTAMP | N | | I | 예약 + 2분 | data-architecture.md 4.3절 |
| `created_at` | TIMESTAMP | N | | I | 예약 시각 | |
| `settled_at` | TIMESTAMP | Y | | I | 확정·반환 시각. NULL = `RESERVED` | |

### Keys / Constraints
| 이름 | 종류 | Column | 규칙 | 위반 시 오류 코드 | 출처 Rule |
|---|---|---|---|---|---|
| `pk_recog_resv` | PRIMARY KEY | `id` | | | |
| `uq_recog_resv_idem_key` | UNIQUE | `account_id`, `idempotency_key` | 같은 Key 재전송은 1건 | 수렴 : 기존 예약·결과 반환 (이중 차감 없음) | SEC-API-004 ③, EBR-QUOTA-001 ⑤ |
| `ck_recog_resv_kind` | CHECK | `kind` | 3개 허용 값 | `INTERNAL_ERROR` | IA-QUOTA-001 |
| `ck_recog_resv_status` | CHECK | `status` | 3개 허용 값 | `INTERNAL_ERROR` | EBR-QUOTA-001 |
| `ck_recog_resv_outcome` | CHECK | `outcome` | NULL 또는 5개 허용 값 | `INTERNAL_ERROR` | BR-MEAL-028 |
| `ck_recog_resv_settled` | CHECK | `status`, `settled_at`, `outcome` | `RESERVED`가 아니면 `settled_at`·`outcome` 필수 | `INTERNAL_ERROR` | EBR-QUOTA-001 ② |

### Foreign Keys
| 이름 | Column | 참조 | ON DELETE | ON UPDATE |
|---|---|---|---|---|
| `fk_recog_resv_recog_usage` | `account_id`, `usage_on` | `quota.daily_recognition_usage` (`account_id`, `usage_on`) — `uq_recog_usage_account_date` 참조 | CASCADE (같은 Aggregate AG-10 내부) | RESTRICT |
| `fk_recog_resv_ai_call_usage` | `ai_call_usage_on` | `quota.daily_ai_call_usage.usage_on` — `uq_ai_call_usage_usage_on` 참조 | RESTRICT (다른 Aggregate. AI 사용 행은 1년, 예약은 2일 보관이므로 충돌 없음) | RESTRICT |

### Indexes
| 이름 | Column (순서) | UNIQUE | Access Pattern |
|---|---|---|---|
| `uq_recog_resv_idem_key` | `account_id`, `idempotency_key` | Y | AP-QUO-002, AP-QUO-005, FK Index(`account_id` 선두) |
| `ix_recog_resv_account_usage_on` | `account_id`, `usage_on` | N | FK Index (`fk_recog_resv_recog_usage`) |
| `ix_recog_resv_ai_call_usage_on` | `ai_call_usage_on` | N | FK Index, AP-QUO-012 |
| `ix_recog_resv_status_expires` | `status`, `expires_at` | N | AP-QUO-004, AP-QUO-012 |
| `ix_recog_resv_settled_at` | `settled_at` | N | AP-QUO-007 |

### 입력 검증 값 (API / UI 공유)
| Column | 필수 | 길이 / 범위 | 형식 / 허용 값 |
|---|---|---|---|
| `idempotency_key` (`Idempotency-Key` Header, API 22 ~ 25, 39) | Y | | UUID (없으면 `VALIDATION_FAILED`) |

---

## daily_ai_call_usage

### 개요
- 설명 : 전체 하루 AI 실제 호출 수 (모든 User). 상한 활성 시 판정, 비활성이면 비용 확인용 집계.
- Domain 출처 : AG-11 Daily AI Call Usage Aggregate Root (Daily AI Call Cap V-21)
- 보존 정책 : `usage_on` 후 1년(366일) 물리 삭제 (NFR-OPER-003 비용 추세 확인. 개인 데이터 아님. 이 설계에서 정한 값 — OQ-DB-003)

### Columns
| Column | 논리 타입 | NULL | DEFAULT | 보안 등급 | 설명 | 출처 Rule |
|---|---|---|---|---|---|---|
| `id` | IDENTIFIER | N | | I | 식별자 | |
| `usage_on` | DATE | N | | I | Asia/Seoul 날짜 | WA-49 |
| `used_count` | INTEGER | N | `0` | I | 확정 호출 수 | BR-MEAL-030 |
| `reserved_count` | INTEGER | N | `0` | I | 예약 수 | EBR-QUOTA-002 |
| `created_at` | TIMESTAMP | N | | I | 생성 | |
| `updated_at` | TIMESTAMP | N | | I | 마지막 변경 | |

### Keys / Constraints
| 이름 | 종류 | Column | 규칙 | 위반 시 오류 코드 | 출처 Rule |
|---|---|---|---|---|---|
| `pk_ai_call_usage` | PRIMARY KEY | `id` | | | |
| `uq_ai_call_usage_usage_on` | UNIQUE | `usage_on` | 날짜별 1행 | 수렴 (`ON CONFLICT DO NOTHING`) | AG-11 |
| `ck_ai_call_usage_counts` | CHECK | `used_count`, `reserved_count` | 둘 다 0 이상 | `INTERNAL_ERROR` (상한 도달은 조건부 UPDATE 0행 → `AI_DAILY_CAP_REACHED`) | BR-MEAL-030 |

### Foreign Keys
없음.

### Indexes
| 이름 | Column (순서) | UNIQUE | Access Pattern |
|---|---|---|---|
| `uq_ai_call_usage_usage_on` | `usage_on` | Y | AP-QUO-010, AP-QUO-011, AP-QUO-013 |

### 입력 검증 값 (API / UI 공유)
없음 (Server 내부 값).
