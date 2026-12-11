# 밥심로그 Database 설계

- 작성 : TASK-00000010 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/database.md`
- 입력 : [docs/domain/](../domain/), [docs/features/](../features/), [data-architecture.md](../architecture/data-architecture.md), [common-foundation.md](../architecture/common-foundation.md), [docs/architecture/security/](../architecture/security/), [docs/security/](../security/), [decisions.md](../../PLAN/reference/decisions.md)
- 기준 우선순위 : 사용자 결정(D) > `PLAN/Require.md` > 작업 가정(WA). 결정 ID를 본문에 적는다.
- 이 문서는 논리 설계다. Table·Column·Constraint 이름은 Migration(개발 TASK)에서 그대로 쓴다. 제품(PostgreSQL 18.7, ADR-003) 고유 기능은 "제품 의존" 표시와 근거를 함께 적는다 (9절).

## 1. 문서 구성

| 문서 | 내용 |
|---|---|
| [README.md](README.md) | 설계 개요, 명명 규칙, 공통 Column, 논리 데이터 타입, ID·시각·Schema·FK·계정 정책 |
| [erd.md](erd.md) | 전체 ERD와 Schema(Module)별 ERD |
| [tables/identity.md](tables/identity.md) | `identity` Schema (Account, Login Session, Email Link 등 12개 Table) |
| [tables/profile.md](tables/profile.md) | `profile` Schema (Daily Calorie Goal, Goal Change) |
| [tables/meal.md](tables/meal.md) | `meal` Schema (Draft, Meal Photo, Meal Record, Food Item, Correction Preview, Cleanup Task) |
| [tables/quota.md](tables/quota.md) | `quota` Schema (Daily Recognition Usage, Recognition 예약, Daily AI Call Usage) |
| [tables/platform.md](tables/platform.md) | `platform` Schema (Background Job, Audit 기록, Rate Limit 카운터) |
| [constraints.md](constraints.md) | 전체 Constraint, 위반 시 오류 코드, Application 보장 규칙 |
| [access-patterns.md](access-patterns.md) | Port Method → Access Pattern → Index, Paging, 낙관적 잠금 |
| [data-classification.md](data-classification.md) | 데이터 등급, 보호 방식, Database 계정 권한, 보존·파기, Backup 복원 후 재삭제 |
| [migration-plan.md](migration-plan.md) | 초기 Alembic Revision 계획, 단계적 Constraint 적용 규칙 (코드 없음) |
| [traceability.md](traceability.md) | Domain ↔ Table, Rule ↔ Constraint, Port ↔ Access Pattern ↔ Index |
| [open-questions.md](open-questions.md) | 결정한 질문(OQ-FEAT-006 등)과 남은 질문 |

## 2. 설계 개요

| 항목 | 결정 | 근거 |
|---|---|---|
| Database | 관계형, PostgreSQL 18.7 1개 (Container `db`) | TC-05, ADR-003 |
| Schema | Module별 5개 : `identity`, `profile`, `meal`, `quota`, `platform`. `intake`는 저장 데이터 없음 (조회 전용 Read Gateway가 `meal`·`profile` Table을 읽음) | data-architecture.md 1.1절, R-MOD-01 |
| Table 수 | 28개 (identity 12, profile 2, meal 8, quota 3, platform 3) | [erd.md](erd.md) |
| Multi-Tenant | 없음. 격리 = 모든 User 데이터 Table의 `account_id` + Repository 조회 조건에 요청자 Account ID 강제 | data-architecture.md 3절, SEC-AUTHZ-002 |
| 집계 Table | 없음. Daily Intake·Monthly Eating Habit은 조회 시 계산 | data-architecture.md 6절, NFR-INTEG-001 |
| Cache·Message Broker | 없음. Background Job은 `platform.background_job` Table (Outbox) | ADR-001, ADR-013 |
| 파일 | Meal Photo 원본은 Host 파일 Volume. Database에는 저장 Key(UUIDv4)만 | ADR-007, SEC-FILE-003 |
| 삭제 방식 | 물리 삭제(행 `DELETE`)만. 논리 삭제(`deleted_at`)는 쓰지 않는다 | SEC-DATA-006 "복구 불가 삭제", WA-40 |
| DB에 두지 않는 Domain 개념 | Release Package·Verification Record·Deployment Run(BC-06)은 개발 PC `src/dist/`와 Host 배포 기록·잠금 파일에 둔다 (`PackageStore`, `DeploymentLog` Port). Daily Intake 등 BC-05 계산 결과 | features/abr/ops.md, value-objects.md |
| 범용 Idempotency Table | 두지 않는다. AI 호출 요청은 `quota.recognition_reservation`, 재추정은 `meal.correction_preview`의 (Account, Idempotency Key) 유일 제약으로 처리 | OQ-FEAT-006 결정 ([open-questions.md](open-questions.md)) |

## 3. 명명 규칙

지침서 7절을 따른다.

| 대상 | 규칙 | 예 |
|---|---|---|
| Schema | Module 이름 그대로 | `identity`, `meal` |
| Table | snake_case, 단수형, GLOSSARY 용어의 영어 이름 | `meal_record`, `login_session` |
| Column | snake_case. 시각 `_at`, 날짜 `_on`, Boolean `is_`/`has_`, Hash `_hash`, 단위 접미사(`_kcal`, `_g`) | `meal_at`, `meal_on`, `calorie_kcal` |
| Primary Key | `pk_{약칭}` | `pk_meal_record` |
| Foreign Key | `fk_{약칭}_{참조 약칭}` | `fk_food_item_meal_record` |
| Unique | `uq_{약칭}_{column}` | `uq_meal_record_source_draft` |
| Check | `ck_{약칭}_{규칙}` | `ck_food_item_calorie` |
| Index | `ix_{약칭}_{column}` | `ix_meal_record_account_meal_on` |
| 정리 함수 | `{schema}.purge_expired_{대상}()` | `platform.purge_expired_audit()` |

- 모든 이름은 30자 이내다. Table 이름이 길어 Constraint 이름이 30자를 넘는 Table은 아래 **약칭**을 Constraint·Index 이름에 쓴다 (약칭이 없는 Table은 Table 이름 그대로).
- 예약어(`user`, `order`, `group`, `key`, `value`, `session`, `audit`)를 Table·Column 이름으로 쓰지 않는다. 그래서 monitoring-design.md의 `platform.audit`은 `platform.audit_record`로 정한다 (OQ-DB-001).

| Table | 약칭 | Table | 약칭 |
|---|---|---|---|
| `account_consent` | `acct_consent` | `meal_recording_draft` | `draft` |
| `account_deletion_step` | `acct_del_step` | `draft_food_item` | `draft_item` |
| `account_deletion_record` | `acct_del_record` | `correction_preview` | `corr_preview` |
| `web_sns_verification` | `web_sns_verif` | `preview_food_item` | `preview_item` |
| `sns_registration_ticket` | `sns_reg_ticket` | `meal_cleanup_task` | `meal_cleanup` |
| `used_sns_credential` | `used_sns_cred` | `daily_recognition_usage` | `recog_usage` |
| `identity_cleanup_task` | `id_cleanup_task` | `recognition_reservation` | `recog_resv` |
| `daily_calorie_goal` | `daily_goal` | `daily_ai_call_usage` | `ai_call_usage` |
| `background_job` | `bg_job` | `rate_limit_counter` | `rate_limit` |

### 3.1 Domain 용어 → Column 이름

| Domain (GLOSSARY) | Column | 비고 |
|---|---|---|
| 식사 일시 (Meal DateTime) | `meal_at` (UTC) + `meal_time_zone` (IANA 이름) | V-16, BR-MEAL-015, WA-22 |
| 식사 날짜 (Meal Date) | `meal_on` | V-18, BR-MEAL-016, WA-44 |
| Login Method | `login_provider` + `provider_subject` | V-01 |
| Email Address | `email` (입력 원문) + `email_normalized` (비교·유일 Key) | V-02, EBR-IDENTITY-003 ① |
| Password Credential | `password_hash` (Argon2id 인코딩 문자열) | V-03, CTRL-AUTH-012 |
| Value Source | `value_source` | V-12 |
| Entry Method | `entry_method` | V-13 |
| Daily Recognition Usage 사용 날짜 | `usage_on` | BR-MEAL-029 |
| Goal Change 적용 시작 날짜 | `effective_on` | V-06, WA-43 |
| User Time Zone | `meal_time_zone`, `time_zone` | V-17 |

## 4. 논리 데이터 타입

지침서 8절의 타입만 쓴다. 제품 타입 대응은 FD(Migration)에서 한다 (참고용 대응을 함께 적는다).

| 논리 타입 | 이 설계의 용도 | 규칙 | PostgreSQL 대응 (참고) |
|---|---|---|---|
| `IDENTIFIER` | 모든 `id`, 참조 Column, Idempotency Key, 저장 Key | 128bit UUID. 내부 식별자는 UUIDv7(`IdGenerator`), Meal Photo 저장 Key는 UUIDv4 | `uuid` |
| `STRING(n)` | 이름, Email, 코드 아닌 문자열 | `n` = 문자 수. 필수 문자열은 NOT NULL + 길이 CHECK | `varchar(n)` |
| `TEXT` | 사용 안 함 | - | - |
| `INTEGER` | 횟수, version, 픽셀, Byte 크기, Calorie Goal | 32bit 범위 안 | `integer` |
| `DECIMAL(p,s)` | Calorie·Macro·양 | 소수 1자리 (`s=1`), Half-Up 반올림은 EBR (EBR-SHARED-002 ①, AS-FEAT-006) | `numeric(p,1)` |
| `BOOLEAN` | `is_` 플래그 | NOT NULL + DEFAULT | `boolean` |
| `DATE` | `meal_on`, `usage_on`, `effective_on` | 현지 날짜 (시간대 기준은 Column 설명) | `date` |
| `TIMESTAMP` | 모든 `_at` | **UTC 시각** (시간대 포함 형식으로 저장) | `timestamptz` |
| `CODE(n)` | 상태·열거 값 | CHECK로 허용 값 제한 (코드 Table 없음 — 값이 고정되고 표시명은 App 문구 Key) | `varchar(n)` |
| `BINARY(32)` | HMAC-SHA256 값 (Credential·Link·State·Email Keyed Hash) | 32 Byte 고정, 원문 아님 | `bytea` + 길이 CHECK |
| `BINARY` | 암호화된 연결 해제용 값 | 최대 5분 보관 (EBR-IDENTITY-012 ⑤) | `bytea` |
| `DOCUMENT` | Background Job Payload | 식별자만 담는다. 검색·Constraint 대상 아님 (근거 : Job 종류마다 인자 구성이 다름, ADR-013) | `jsonb` |

## 5. 공통 Column 정책

| Column | 적용 | 정책 |
|---|---|---|
| `id` | 모든 Table | `IDENTIFIER`, PK, UUIDv7. 생성은 Application(`IdGenerator`), DB DEFAULT 없음 |
| `public_id` | **두지 않음** | 내부 UUID가 순차값이 아니고(UUIDv7 74bit 무작위) 추측 방지는 소유 확인으로 보장하므로 `id`를 API에 그대로 노출한다 (data-architecture.md 2절, ADR-015). 지침서 9·10.2절의 예외로 기록 |
| `tenant_id` | 두지 않음 | Tenant 없음 |
| `account_id` | User 소유 데이터 Table 전부 | NOT NULL, Repository 조회 조건에 필수 (SEC-AUTHZ-002) |
| `created_at` / `updated_at` | Aggregate Root Table (변경 없는 기록 Table은 `created_at`만) | UTC. 값은 Application `Clock`. `updated_at`은 변경마다 Application이 갱신 (Trigger 없음) |
| `created_by` / `updated_by` | 두지 않음 | 행위자 기록은 `platform.audit_record` (SEC-AUDIT-001). User 데이터 작성자는 항상 `account_id` 본인 |
| `version` | `meal_record`, `meal_recording_draft`, `daily_calorie_goal` | 낙관적 잠금 (지침서 11.6절). 그 밖의 동시성은 조건부 UPDATE·UNIQUE·행 잠금 (data-architecture.md 5절) |
| `deleted_at` | 두지 않음 | 물리 삭제만 (2절) |

## 6. ID · 시각 · 시간대

| 항목 | 정책 | 근거 |
|---|---|---|
| 내부 ID | UUIDv7 (`uuid.uuid7()`), Application 생성 | ADR-015, CF-07 |
| Meal Photo 저장 Key | UUIDv4, `meal_photo.storage_key` UNIQUE. 파일 경로 `{앞 2자리}/{key}.jpg` | SEC-FILE-003 ① |
| Credential·Link·Ticket·State·Form Token | 원문 저장 없음. HMAC-SHA256(SI-08 / SI-09) 32 Byte를 `BINARY(32)`로 저장, UNIQUE Index로 조회 | ADR-005, data-protection-design.md 5절 |
| 시각 | 모든 `_at`은 UTC TIMESTAMP. 현재 시각은 `Clock` Port (DB `now()` DEFAULT에 의존하지 않음) | data-architecture.md 9절 |
| 식사 일시 | `meal_at`(UTC) + `meal_time_zone`(기록 당시 IANA 이름) + `meal_on`(저장 시 `meal_time_zone` 기준 현지 날짜를 Application이 계산). 기기 시간대가 나중에 바뀌어도 `meal_on`은 그대로, 식사 일시 수정 시 그 시점 시간대로 세 값을 함께 다시 저장 | WA-22, WA-44, BR-MEAL-015, 016 |
| Recognition 사용 날짜 | `usage_on` = 요청 시점 `X-Time-Zone` 현지 날짜 | BR-MEAL-029, WA-22 |
| 전체 AI 호출 날짜 | `daily_ai_call_usage.usage_on` = Asia/Seoul 날짜 | WA-49 |
| Goal 적용 날짜 | `goal_change.effective_on` = 변경 요청 시점 현지 날짜 | WA-43, BR-USER-003 |
| 기간 경과 판정 | 보존·만료는 UTC `_at` Column 비교 (`expires_at < :now`) | - |

## 7. Schema 경계와 Foreign Key 정책

| 규칙 | 내용 |
|---|---|
| 같은 Schema 안 | 모든 참조 Column에 FK. Aggregate 내부 하위 Table은 `CASCADE`, 다른 Aggregate 참조는 `RESTRICT` (예외는 Table 정의에 사유) |
| Schema를 넘는 참조 (`profile`·`meal`·`quota` → `identity.account`) | **FK를 두지 않는다** (지침서 10.3절 예외). 사유 : ① Module은 다른 Module Schema에 쓰지 않으며 Module별 Migration 순서를 독립시킨다 (R-MOD-01) ② Account 제거와 Module 데이터 삭제가 결과적 일관성(Background Job)으로 진행된다 — 미인증 Account 정리는 Account를 먼저 제거한 뒤 profile이 Goal을 지운다 (ABR-IDENTITY-018, ABR-PROFILE-005) ③ Cleanup Task는 Account 제거 후에도 남아야 한다 (IA-IDENTITY-013, IA-MEAL-011). 무결성 보장 : 모든 쓰기 Use Case가 `RequesterContext`의 `ACTIVE` Account만 쓰고(ABR-IDENTITY-010), Account 제거는 모든 Module Purge 완료 후에만 한다 (BR-USER-005). 고아 행 검사 Query를 운영 점검에 둔다 (data-classification.md 5절) |
| 수명이 짧은 Aggregate 참조 | `meal_record.source_draft_id`, `meal_recording_draft.saved_meal_record_id`는 참조 대상이 먼저 지워질 수 있어 FK 없이 식별자만 둔다 (Table 정의에 사유) |
| FK Index | 모든 FK Column에 Index (UNIQUE 또는 복합 Index의 첫 Column 포함) |
| ON UPDATE | 모두 `RESTRICT` (PK 변경 없음) |

## 8. Database 계정과 권한 (요약)

상세는 [data-classification.md](data-classification.md) 3절.

| 계정 (논리 이름) | Secret | 권한 |
|---|---|---|
| Migration 계정 `migration_owner` | SI-02 | 5개 Schema·모든 Table·정리 함수 소유, DDL. `migrate` Container만 |
| Application 계정 `app_rw` | SI-01 | 일반 Table DML. `platform.audit_record`·`identity.account_deletion_record`는 INSERT·SELECT만, 정리 함수 EXECUTE. DDL 없음 |
| 운영 조회 계정 `ops_readonly` | SI-17 (제안, OQ-SECARCH-010) | 지정 Table·Column SELECT만. Credential Hash·비밀번호 Hash·암호화 값 Column 제외 |

계정 이름은 설계 이름이며 실제 이름·비밀번호 생성은 배포 설계(TASK-00000011)의 `db` 초기화 Script가 정한다.

## 9. 제품 의존 항목 (PostgreSQL 18.7)

| 항목 | 사용 위치 | 근거 |
|---|---|---|
| `SELECT ... FOR UPDATE SKIP LOCKED` | Meal Photo 정리, Background Job, 만료 예약 회수 | ADR-008, 009, 013 (data-architecture.md 4.2, 4.4절) |
| `INSERT ... ON CONFLICT DO NOTHING` | 일별 사용 행 생성, SNS Credential 사용 기록, Account Deletion Record | ADR-009, IA-IDENTITY-011, 015 |
| `UPDATE ... RETURNING` 조건부 갱신 | Recognition 예약, Email Link 사용, Grant·Ticket·State·Preview consume | ADR-009 |
| `SECURITY DEFINER` 정리 함수 (하한 기간 고정) | `platform.purge_expired_audit()`, `identity.purge_expired_deletion_record()` | CTRL-LOG-002, monitoring-design.md 2절. 비즈니스 로직이 아니라 **보존 기간 하한을 Application 계정이 우회하지 못하게 하는 보안 통제**이므로 지침서 20절(로직 배제)의 예외로 기록 |
| 열 단위 권한 (`GRANT SELECT (col, ...)`) | `ops_readonly`의 `identity.account` 조회 | SQL 표준 기능, CTRL-AUTHZ-007 |
| UNIQUE의 NULL 취급 (NULL끼리 중복 아님, 기본 `NULLS DISTINCT`) | `account`의 `(login_provider, provider_subject)`, `email_normalized`, `meal_record.meal_photo_id`, `login_session.previous_refresh_hash` | SQL 표준 동작. 조건부 UNIQUE는 쓰지 않는다 (지침서 11.2절) |
| `jsonb` | `background_job.payload` | ADR-013 |
| Alembic 버전 Table | `platform.alembic_version` | ADR-003 ([migration-plan.md](migration-plan.md)) |

## 10. 검증 결과 요약

[traceability.md](traceability.md) 6절 참조 (Aggregate·Entity 매핑, Port Method 매핑, Constraint 오류 코드, Index ↔ Access Pattern, 이름 길이, 등급 표시).
