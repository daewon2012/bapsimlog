# `platform` Schema Table 정의

- 작성 : TASK-00000010 (2026-12-12)
- Module : backend 공통 기반 (CF-09 Audit 10-07, CF-11 Background Job 10-09, CF-12 Rate Limit 10-10). Domain Aggregate가 아닌 기술 기록이다.
- 형식·등급·오류 코드 규칙은 [identity.md](identity.md) 머리말과 같다.

Table 목록 : `background_job`, `audit_record`, `rate_limit_counter` (+ `alembic_version`은 [migration-plan.md](../migration-plan.md))

---

## background_job

### 개요
- 설명 : Background Job (Outbox, GLOSSARY). Domain Event 비동기 Handler와 재시도 작업을 같은 Transaction으로 기록하고 worker가 `FOR UPDATE SKIP LOCKED`로 가져간다.
- Domain 출처 : Architecture 결정 (ADR-013, CF-11, 지침서 6절 "Domain Event 저장")
- 보존 정책 : `DONE`은 완료 후 7일, `EXHAUSTED`는 완료 후 30일에 물리 삭제 (Cleanup Task·Audit AUDIT-USER-003이 후속 확인을 맡음). Payload에는 식별자만 담는다 (Email·사진·Food Item 금지, data-architecture.md 4.4절)

### Columns
| Column | 논리 타입 | NULL | DEFAULT | 보안 등급 | 설명 | 출처 Rule |
|---|---|---|---|---|---|---|
| `id` | IDENTIFIER | N | | I | Job ID (Correlation ID로 사용, CF-08) | |
| `job_name` | STRING(64) | N | | I | 예 : `identity.account_deletion.complete`, `meal.photo.remove` (dependencies.md 4.4절) | CF-11 |
| `payload` | DOCUMENT | N | | C | 인자 (식별자만 : `accountId`, `mealPhotoId`, `cleanupTaskId` 등) | data-architecture.md 4.4절 |
| `status` | CODE(12) | N | `'PENDING'` | I | `PENDING` / `RUNNING` / `DONE` / `EXHAUSTED` | CF-11 |
| `attempt_count` | INTEGER | N | `0` | I | 시도 횟수 (상한 기본 10) | NFR-REL-006 |
| `next_attempt_at` | TIMESTAMP | N | | I | 실행 가능 시각 (지수 대기 30초 → 최대 6시간) | CF-11 |
| `locked_until` | TIMESTAMP | Y | | I | `RUNNING` 점유 기한. 지나면 다시 가져갈 수 있음 (worker 비정상 종료 대비). NULL = 점유 없음 | AG-09 동시성 |
| `last_error_code` | STRING(64) | Y | | I | 마지막 실패 분류 | NFR-OPER-005 |
| `created_at` | TIMESTAMP | N | | I | 기록 시각 | |
| `updated_at` | TIMESTAMP | N | | I | 마지막 변경 | |
| `completed_at` | TIMESTAMP | Y | | I | `DONE`·`EXHAUSTED` 시각 | |

### Keys / Constraints
| 이름 | 종류 | Column | 규칙 | 위반 시 오류 코드 | 출처 Rule |
|---|---|---|---|---|---|
| `pk_bg_job` | PRIMARY KEY | `id` | | | |
| `ck_bg_job_status` | CHECK | `status` | 4개 허용 값 | `INTERNAL_ERROR` | CF-11 |
| `ck_bg_job_name_len` | CHECK | `job_name` | 길이 1 ~ 64 | `INTERNAL_ERROR` | CF-11 |
| `ck_bg_job_attempts` | CHECK | `attempt_count` | 0 이상 | `INTERNAL_ERROR` | NFR-REL-006 |
| `ck_bg_job_completed` | CHECK | `status`, `completed_at` | `DONE`·`EXHAUSTED`이면 `completed_at` 필수 | `INTERNAL_ERROR` | CF-11 |

### Foreign Keys
없음 (Payload 식별자는 여러 Schema를 가리킨다).

### Indexes
| 이름 | Column (순서) | UNIQUE | Access Pattern |
|---|---|---|---|
| `ix_bg_job_status_next` | `status`, `next_attempt_at` | N | AP-PLT-002, AP-OPS-004 |
| `ix_bg_job_completed_at` | `completed_at` | N | AP-PLT-003 |

### 입력 검증 값 (API / UI 공유)
없음.

---

## audit_record

### 개요
- 설명 : 보안 Audit 기록 (GLOSSARY "Audit 기록"). Application Log와 분리하고 추가만 한다. monitoring-design.md의 `platform.audit`을 예약어 회피 규칙으로 `audit_record`로 정했다 (OQ-DB-001).
- Domain 출처 : 보안 정책 (SEC-AUDIT-001 ~ 006, CF-09, CTRL-LOG-001 ~ 003)
- 보존 정책 : 1년. 삭제는 Migration 계정 소유 `platform.purge_expired_audit()`(하한 365일 고정)만, worker가 1일 주기 호출. Application 계정 권한 INSERT·SELECT만 (UPDATE·DELETE·TRUNCATE 없음)

### Columns
SEC-AUDIT-002 ① ~ ⑩ + `request_id`. Email 원문·Credential·식사 값·Manual Entry 텍스트 Column은 두지 않는다 (SEC-AUDIT-005, CTRL-LOG-003).

| Column | 논리 타입 | NULL | DEFAULT | 보안 등급 | 설명 | 출처 Rule |
|---|---|---|---|---|---|---|
| `id` | IDENTIFIER | N | | I | 식별자 (UUIDv7 — 시간 순서) | |
| `occurred_at` | TIMESTAMP | N | | C | ① Server 시각 (UTC) | SEC-AUDIT-002 ① |
| `event_id` | CODE(24) | N | | I | ② `AUDIT-AUTH-001` 형식 (audit-policy.md 2절 Catalog) | SEC-AUDIT-002 ② |
| `actor_type` | CODE(12) | N | | I | ③ `USER` / `ANONYMOUS` / `OPERATOR` / `SYSTEM` | SEC-AUDIT-002 ③ |
| `actor_id` | STRING(64) | Y | | C | ④ Account ID, Operator 식별 이름, SYSTEM 처리 이름. NULL = `ANONYMOUS` | SEC-AUDIT-002 ④ |
| `subject_hash` | BINARY(32) | Y | | C | 인증 전 요청 대상 = 정규화 Email Keyed Hash (SI-09). NULL = 해당 없음 | SEC-AUDIT-002, CTRL-LOG-003 |
| `resource_type` | CODE(32) | Y | | I | ⑤ 대상 종류 (`ACCOUNT`, `LOGIN_SESSION`, `MEAL_RECORD` 등) | SEC-AUDIT-002 ⑤ |
| `resource_id` | STRING(64) | Y | | C | ⑤ 대상 내부 식별자 | SEC-AUDIT-002 ⑤ |
| `result` | CODE(8) | N | | I | ⑥ `SUCCESS` / `FAILURE` / `DENIED` | SEC-AUDIT-002 ⑥ |
| `reason_code` | STRING(64) | Y | | I | ⑦ 실패 사유·오류 코드 | SEC-AUDIT-002 ⑦ |
| `source_ip` | STRING(45) | Y | | C | ⑧ 요청 출처 IP (`edge`가 설정한 값만, IPv6 최대 45자) | SEC-AUDIT-002 ⑧, CTRL-NET-009 |
| `app_platform` | CODE(8) | Y | | I | ⑧ `ANDROID` / `IOS` / `WEB` | SEC-AUDIT-002 ⑧ |
| `app_version` | STRING(32) | Y | | I | ⑧ App 버전 | SEC-AUDIT-002 ⑧ |
| `request_id` | STRING(64) | Y | | I | ⑨ `X-Request-Id` 또는 Job ID | SEC-AUDIT-002 ⑨, CF-08 |
| `environment` | CODE(8) | N | | I | ⑩ `SANDBOX` / `TEST` / `STAGE` / `PUB` | SEC-AUDIT-002 ⑩ |

### Keys / Constraints
| 이름 | 종류 | Column | 규칙 | 위반 시 오류 코드 | 출처 Rule |
|---|---|---|---|---|---|
| `pk_audit_record` | PRIMARY KEY | `id` | | | |
| `ck_audit_record_actor_type` | CHECK | `actor_type` | 4개 허용 값 | `INTERNAL_ERROR` (+ Log `audit_write_failed`) | SEC-AUDIT-002 ③ |
| `ck_audit_record_result` | CHECK | `result` | 3개 허용 값 | 같음 | SEC-AUDIT-002 ⑥ |
| `ck_audit_record_environment` | CHECK | `environment` | 4개 허용 값 | 같음 | SEC-AUDIT-002 ⑩ |
| `ck_audit_record_platform` | CHECK | `app_platform` | NULL 또는 3개 허용 값 | 같음 | SEC-AUDIT-002 ⑧ |
| `ck_audit_record_event_id_len` | CHECK | `event_id` | 길이 1 ~ 24 | 같음 | SEC-AUDIT-002 ② |

기록 실패는 User 요청을 막지 않는다. 단 Account Deletion 확정 Transaction 안의 기록 실패는 전체 Rollback (SEC-AUDIT-003).

### Foreign Keys
없음 (삭제된 Account의 ID도 1년 남는다 — SEC-DATA-007 ⑦).

### Indexes
| 이름 | Column (순서) | UNIQUE | Access Pattern |
|---|---|---|---|
| `ix_audit_record_occurred_at` | `occurred_at` | N | AP-PLT-011, AP-PLT-012, AP-OPS-001 |
| `ix_audit_record_event_time` | `event_id`, `occurred_at` | N | AP-OPS-001, AP-OPS-002 |
| `ix_audit_record_actor_time` | `actor_id`, `occurred_at` | N | AP-OPS-001 |

### 입력 검증 값 (API / UI 공유)
없음 (`AuditRecorder` Port가 허용 Field만 받는다, CTRL-LOG-003).

---

## rate_limit_counter

### 개요
- 설명 : Account·Email·출처 단위 Rate Limit Database 카운터 (고정 창). 여러 `api` Worker Process에서 정확해야 하는 제한만 둔다 (RL-03, 04, 05, 11). 출처(IP)·Email은 Keyed Hash로만 저장한다.
- Domain 출처 : Architecture·보안 결정 (CF-12, entry-point-controls.md 2절, EBR-IDENTITY-008). RL-07 하루 한도는 `quota`, RL-08은 `meal.meal_photo` 조회로 판정 (카운터 없음)
- 보존 정책 : 창 종료(`expires_at`, 최대 24시간) 후 만료. 조회 시 만료 판단 + 1일 주기 물리 삭제 (SEC-DATA-006, CTRL-APP-008)

### Columns
| Column | 논리 타입 | NULL | DEFAULT | 보안 등급 | 설명 | 출처 Rule |
|---|---|---|---|---|---|---|
| `id` | IDENTIFIER | N | | I | 식별자 | |
| `rule_code` | CODE(32) | N | | I | 아래 규칙 코드 | entry-point-controls.md 2절 |
| `subject_hash` | BINARY(32) | N | | C | 대상 Keyed Hash (SI-09) : 정규화 Email(+용도) / 출처 IP / Account ID | data-protection-design.md 5절 |
| `window_started_at` | TIMESTAMP | N | | I | 창 시작 (연속 실패 규칙은 첫 실패 시각) | |
| `attempt_count` | INTEGER | N | `0` | I | 창 안 횟수 (연속 실패 수) | |
| `blocked_until` | TIMESTAMP | Y | | I | 잠금 종료 (로그인 15분 잠금). NULL = 잠금 없음 | BR-AUTH-014, SEC-AUTHN-009 |
| `expires_at` | TIMESTAMP | N | | I | 행 만료 (창 끝 또는 잠금 끝 중 늦은 시각) | |
| `updated_at` | TIMESTAMP | N | | I | 마지막 시도 (메일 60초 간격 판정) | BR-AUTH-011 |

| `rule_code` | RL | 대상 | 기본값 |
|---|---|---|---|
| `ACCOUNT_CREATE_SOURCE` | RL-03 | 출처 | 10회/시간 |
| `LOGIN_FAILURE_EMAIL` | RL-04 | 정규화 Email (Login·재인증 PASSWORD·Web 삭제) | 연속 5회 → 15분 잠금, 성공·재설정 시 행 삭제 |
| `LOGIN_FAILURE_SOURCE` | RL-04 | 출처 | 실패 100회/시간 |
| `MAIL_EMAIL_HOUR` | RL-05 | 정규화 Email + 용도 | 60초 간격(`updated_at`), 5회/시간 |
| `MAIL_EMAIL_DAY` | RL-05 | 정규화 Email + 용도 | 10회/24시간 |
| `MAIL_SOURCE_HOUR` | RL-05 | 출처 | 20회/시간 |
| `REAUTH_ACCOUNT` | RL-11 | Account | 5회/10분 |

### Keys / Constraints
| 이름 | 종류 | Column | 규칙 | 위반 시 오류 코드 | 출처 Rule |
|---|---|---|---|---|---|
| `pk_rate_limit` | PRIMARY KEY | `id` | | | |
| `uq_rate_limit_rule_subject` | UNIQUE | `rule_code`, `subject_hash`, `window_started_at` | 창별 1행 | 수렴 (`ON CONFLICT` 시 증가) | CF-12 |
| `ck_rate_limit_rule_code` | CHECK | `rule_code` | 7개 허용 값 | `INTERNAL_ERROR` | entry-point-controls.md 2절 |
| `ck_rate_limit_attempts` | CHECK | `attempt_count` | 0 이상 | `INTERNAL_ERROR` | |
| `ck_rate_limit_hash_len` | CHECK | `subject_hash` | 32 Byte | `INTERNAL_ERROR` | ADR-005 |

제한 초과 응답(`RATE_LIMITED`, `LOGIN_ATTEMPTS_EXCEEDED`, `EMAIL_REQUEST_RATE_LIMITED`)은 Constraint가 아니라 ABR 판정이다 (EBR-IDENTITY-008).

### Foreign Keys
없음.

### Indexes
| 이름 | Column (순서) | UNIQUE | Access Pattern |
|---|---|---|---|
| `uq_rate_limit_rule_subject` | `rule_code`, `subject_hash`, `window_started_at` | Y | AP-PLT-021 |
| `ix_rate_limit_expires_at` | `expires_at` | N | AP-PLT-022 |

### 입력 검증 값 (API / UI 공유)
없음.
