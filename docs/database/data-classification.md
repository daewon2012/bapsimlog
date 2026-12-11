# 데이터 분류 · 보호 · 보존과 파기

- 작성 : TASK-00000010 (2026-12-12)
- 지침서 13절. 정책은 [data-security.md](../security/data-security.md)(SEC-DATA-001 ~ 009, SEC-BACKUP-001 ~ 006), 구현 결정은 [data-protection-design.md](../architecture/security/data-protection-design.md), [identity-access-design.md](../architecture/security/identity-access-design.md), [monitoring-design.md](../architecture/security/monitoring-design.md), [security-controls.md](../architecture/security/security-controls.md)를 따른다. 여기서는 Table·Column 수준 적용만 적는다.
- 모든 Column의 등급은 [tables/](tables/) 정의의 "보안 등급" 열에 있다 (CTRL-DATA-001 : 등급 없는 Column 0개 — [traceability.md](traceability.md) 6절 검사).

## 1. 데이터 등급 적용

| 등급 | 저장 규칙 (SEC-DATA-001) | 이 설계의 Column |
|---|---|---|
| R (Restricted) | 원문 저장 금지(Credential류), Log 금지, Backup 암호화 | `account.password_hash`(Argon2id), 모든 `*_hash` Credential·State·Token Column(HMAC-SHA256), `reauth_grant.encrypted_unlink_value`(Application 암호화, 5분), `used_sns_credential.credential_id`. Meal Photo **파일**(Database 밖) |
| C (Confidential) | 본인·Need-to-Know, Log 원문 금지, 전송 암호화 | `account_id`(모든 User 데이터 Table), Email·SNS 식별자, Consent, 상태 시각, Goal·Goal Change, Draft·Meal Record·Food Item·Nutrition·식사 일시·시간대, Recognition 사용 수, Audit 기록(출처 IP 포함), Rate Limit `subject_hash`, Cleanup Task `provider_subject`·`storage_key`, Job Payload |
| I (Internal) | Operator만, 오류 응답 노출 금지 | 기술 식별자(`id`), 상태 코드, 시도 횟수, 만료 시각, 전체 AI 호출 수, Job 이름 |
| P (Public) | 무결성만 | 없음 (약관 본문은 Database 밖 설정·Template) |

### 1.1 Table별 최고 등급

| 최고 등급 | Table |
|---|---|
| R | `account`, `login_session`, `email_link`, `reauth_grant`, `web_sns_verification`, `sns_registration_ticket`, `used_sns_credential`, `web_form_token` |
| C | `account_consent`, `account_deletion_step`, `account_deletion_record`, `identity_cleanup_task`, `daily_calorie_goal`, `goal_change`, `meal_recording_draft`, `draft_food_item`, `meal_photo`, `meal_record`, `food_item`, `correction_preview`, `preview_food_item`, `meal_cleanup_task`, `daily_recognition_usage`, `recognition_reservation`, `background_job`, `audit_record`, `rate_limit_counter` |
| I | `daily_ai_call_usage`, `platform.alembic_version` |

## 2. 보호 방식 (보안 아키텍처 결정 반영)

| 대상 | 보호 방식 | Database 설계 반영 | 근거 |
|---|---|---|---|
| 비밀번호 | Argon2id Hash (`t=3, m=64MiB, p=4`, 인코딩 문자열에 Parameter 포함 → Rehash 판정) | `account.password_hash` STRING(255), 원문 Column 없음 | CTRL-AUTH-012, identity-access-design.md 3.2절 |
| Login Session·Email Link·Grant·Ticket·Web State·Form Token | 32 Byte 난수 원문은 Client에만, Server는 HMAC-SHA256(SI-08 / SI-09)만 | `BINARY(32)` + UNIQUE Index로 조회 (검색용 Hash = 저장 값) | CTRL-AUTH-002, 015, data-protection-design.md 5절 |
| Web SNS nonce | 원문 대신 HMAC | `web_sns_verification.nonce_hash` | 수집 최소화 (IA-IDENTITY-022 저장 형식 결정) |
| SNS 연결 해제용 Token | Application 인증 암호화, 최대 5분, 사용·만료 즉시 NULL | `reauth_grant.encrypted_unlink_value` + `ck_reauth_grant_used_clear` + 1시간 주기 삭제 | EBR-IDENTITY-012 ⑤, SEC-PRIV-007, AS-FEAT-021 (Key Secret 등록은 OQ-DB-005) |
| Email (로그인 Key) | **Column 암호화 안 함** (단일 Host에서 Key와 데이터가 같은 곳, 로그인 검색 Key). 정규화 평문 UNIQUE | `email_normalized` | data-protection-design.md 2절, SEC-DATA-003 ③, CTRL-DATA-002 |
| Email (제한 카운터·Audit 식별자) | 정규화 Email Keyed Hash (SI-09), 없는 Email도 같은 방식 | `rate_limit_counter.subject_hash`, `audit_record.subject_hash` | data-protection-design.md 5절, CTRL-LOG-003 |
| 출처 IP | Rate Limit은 Keyed Hash만, Audit은 원문 (SEC-AUDIT-002 ⑧ 조사 목적) | `rate_limit_counter.subject_hash`, `audit_record.source_ip` | SEC-DATA-001 2절 "요청 출처 정보" |
| Meal Record 등 C 등급 | Column 암호화 안 함. 접근 통제(계정 권한·소유 범위 조회)·Disk 암호화(권장)·Backup 암호화로 보호 | 모든 조회 Index의 선두 `account_id` | CTRL-DATA-002, WA-66 (Disk 암호화 미확정 위험 수용) |
| Meal Photo 파일 | Database에는 UUIDv4 저장 Key만, 파일은 메타데이터 제거 재인코딩 JPEG | `meal_photo.storage_key` | SEC-FILE-003, CTRL-APP-013 |
| AI 전송 | Database 값 중 음식 이름·양만 전송 (Account ID·식사 일시·시간대 미전송) | 해당 Column은 Gateway에서 제외 | CTRL-DATA-003 |
| 재검토 계기 | 식사 기록이 법률상 민감정보로 확인되면(OQ-SEC-005) C 등급 Column 암호화 + Email Blind Index를 추가 (`email_normalized` → HMAC Column으로 교체, Migration은 Expand → Backfill → Contract) | migration-plan.md 4절 규칙으로 적용 | SEC-PRIV-005 |

### 2.1 Masking

Masking은 Database 밖(API·Web 페이지·Log·운영 Script 출력)에서 한다 (data-protection-design.md 4절). Database 설계 반영 : 운영 조회 계정은 Credential Hash Column을 볼 수 없고(3절), 운영 Script가 Email을 Mask해 출력한다 (CTRL-SECRET-005, CTRL-AUTHZ-007). Database View로 Masking하지 않는다 (지침서 20절).

## 3. Database 계정과 권한 (CTRL-AUTH-022, CTRL-LOG-002, CTRL-AUTHZ-007)

| 계정 (논리 이름) | Secret | 사용 Container / 주체 | 권한 |
|---|---|---|---|
| `migration_owner` | SI-02 | `migrate` (Alembic), `db` 최초 초기화 | 5개 Schema·모든 Table·정리 함수 소유. DDL. Application 실행에 쓰지 않음 |
| `app_rw` | SI-01 | `api`, `worker` | 아래 표. DDL·Role 생성 없음 |
| `ops_readonly` | SI-17 (제안, OQ-SECARCH-010 → 이 설계에서 권한 확정, Secret 목록 갱신은 OQ-DB-005) | 운영 Script만 (Container 주입 없음) | 아래 표. SELECT만 |
| 기본 관리자 계정 | 기본 관리자 비밀번호 Secret | 비상 복구만 (Runbook) | 전체 (`pg_hba` scram-sha-256, Trust 없음) |

| Table | `app_rw` | `ops_readonly` |
|---|---|---|
| `identity.account` | SELECT, INSERT, UPDATE, DELETE | 열 단위 SELECT : `password_hash` 제외 전부 |
| `identity.account_consent`, `account_deletion_step`, `identity_cleanup_task` | SELECT, INSERT, UPDATE, DELETE | SELECT |
| `identity.login_session` | SELECT, INSERT, UPDATE, DELETE | 열 단위 SELECT : `access_hash`, `refresh_hash`, `previous_refresh_hash` 제외 |
| `identity.email_link` | SELECT, INSERT, UPDATE, DELETE | 열 단위 SELECT : `link_hash` 제외 |
| `identity.reauth_grant`, `web_sns_verification`, `sns_registration_ticket`, `used_sns_credential`, `web_form_token` | SELECT, INSERT, UPDATE, DELETE | 없음 (Credential 전용 Table) |
| `identity.account_deletion_record` | **SELECT, INSERT만** + `identity.purge_expired_deletion_record()` EXECUTE | SELECT |
| `profile.*`, `meal.*`, `quota.*` | SELECT, INSERT, UPDATE, DELETE | SELECT (조사·열람 요청 대응은 목적·대상 필수 운영 Script로만, AUDIT-OPS-006) |
| `platform.background_job`, `platform.rate_limit_counter` | SELECT, INSERT, UPDATE, DELETE | SELECT (`rate_limit_counter.subject_hash`는 Hash라 원문 없음) |
| `platform.audit_record` | **SELECT, INSERT만** + `platform.purge_expired_audit()` EXECUTE | SELECT (`ops audit-query`, `ops security-report`) |
| `platform.alembic_version` | SELECT (기동 시 Schema 버전 확인) | SELECT |

- 정리 함수는 `migration_owner` 소유 `SECURITY DEFINER`이며 함수 안에 하한을 고정한다 : Audit `occurred_at < now − 365일`, Deletion Record `deleted_at < now − 365일` (365일 ≥ Backup 14일이므로 SEC-DATA-006 "Backup 보관보다 먼저 지우지 않음" 충족). 인자로 기간을 받지 않는다 (제품 의존, README 9절).
- `TRUNCATE`·`REFERENCES`·`TRIGGER` 권한은 `app_rw`에 주지 않는다.
- Operator의 Database 직접 수정은 금지다 (Runbook 예외 기록, CTRL-AUTHZ-007). Cleanup Task `MANUAL_CLOSED`, 긴급 Session 무효화는 backend 관리 명령(`app_rw` 사용, AUDIT-OPS-007 / CTRL-AUTH-005)으로 한다 (OQ-DB-006).

## 4. 보존 기간과 파기

파기는 행 물리 `DELETE`(파일은 `unlink`)다. 실패하면 Background Job 재시도 → 상한 후 Cleanup Task (`NEEDS_OPERATOR`) + AUDIT-USER-003 (data-protection-design.md 7절). 주기 작업은 worker Scheduler가 실행한다 (CF-11).

| Table | 보존 기간 | 파기 방식·계기 | 기준 Column / Access Pattern | 주기 작업 (dependencies.md 4.4절) | 근거 |
|---|---|---|---|---|---|
| `account` (+ `account_consent`, `account_deletion_step` CASCADE) | Account Deletion 완료까지 / 미인증 7일 | 물리 삭제 | `id` (AP-ID-007), `status`+`created_at` (AP-ID-004) | `identity.account_deletion.complete` Job, `identity.unverified_account.expire` 1시간 | WA-13, WA-47, BR-USER-005 |
| `login_session` | 종료 후 30일 | 물리 삭제 | `ended_at`, `renewable_until` (AP-ID-014) | `identity.credential.purge` 1시간 | SEC-SESS-006 |
| `email_link` | 생성 후 8일 (종료 후 7일 이상) | 물리 삭제 | `created_at` (AP-ID-019) | 같음 | ASSUMPTION-SEC-011 |
| `reauth_grant`, `web_sns_verification`, `sns_registration_ticket`, `web_form_token` | 만료 후 1일 내 (`encrypted_unlink_value`는 사용 즉시 NULL) | 물리 삭제 | `expires_at` (AP-ID-023, 025, 027, 031) | 같음 | data-protection-design.md 7절 |
| `used_sns_credential` | Token `exp` 후 1일 내 | 물리 삭제 | `expires_at` (AP-ID-029) | 같음 | 같음 |
| `identity_cleanup_task`, `meal_cleanup_task` | 완료(`DONE`·`MANUAL_CLOSED`) 후 30일. 미완료는 Operator 확인까지 | 물리 삭제 | `completed_at` (AP-ID-035, AP-MEAL-042) | 1일 (Port 추가 필요, OQ-DB-003) | SEC-DATA-006 (Database 설계 확정) |
| `account_deletion_record` | 삭제 일시 후 1년 (Backup 14일 이전 삭제 금지) | 하한 고정 정리 함수 | `deleted_at` (AP-ID-037) | 1일 (CF-09) | OQ-DOMAIN-009 결정, WA-40 |
| `daily_calorie_goal` (+ `goal_change`) | Account Deletion까지 | 물리 삭제 | `account_id` (AP-PRO-004) | `profile.account_data.purge` Job | WA-13 |
| `meal_record` (+ `food_item`, `correction_preview` CASCADE) | User 삭제 또는 Account Deletion까지 | 물리 삭제 | `id`+`version` (AP-MEAL-023), `account_id` (AP-MEAL-024) | `meal.account_data.purge` Job | WA-20, WA-13 |
| `meal_photo` (`ATTACHED`) + 파일 | Meal Record 삭제 또는 Account Deletion까지 | `DISCARD_PENDING` → 파일 `unlink` → 행 삭제 | `status`+`uploaded_at` (AP-MEAL-013) | `meal.cleanup` 15분, `meal.photo.remove` Job | WA-16 |
| `meal_photo` (`TEMPORARY`) + 파일 | 업로드 후 6시간 (상한 24시간) | 같음 | 같음 | `meal.cleanup` 15분 | SEC-FILE-004 |
| `meal_recording_draft` (+ `draft_food_item`) | 미저장 6시간 → `DISCARDED`, 끝난 행은 생성 후 약 24시간 | 물리 삭제 | `status`+`expires_at` (AP-MEAL-002, 004) | `meal.cleanup` 15분 | AS-FEAT-010, WA-24 |
| `correction_preview` (+ `preview_food_item`) | 10분 (만료·사용 후 다음 주기) | 물리 삭제 | `expires_at` (AP-MEAL-032) | `meal.cleanup` 15분 | EBR-MEAL-009 ⑥ |
| `daily_recognition_usage` | `usage_on` 후 90일 / Account Deletion | 물리 삭제 | `usage_on` (AP-QUO-006) | 1일 (Port 추가 필요, OQ-DB-003) | data-protection-design.md 7절 (90일 확정) |
| `recognition_reservation` | `RESERVED` 2분 → `RELEASED`, 끝난 예약 2일 | 상태 변경 / 물리 삭제 | `status`+`expires_at` (AP-QUO-004), `settled_at` (AP-QUO-007) | `quota.reservation.reclaim` 1분, 정리 1일 | ADR-009 |
| `daily_ai_call_usage` | 1년 (366일) | 물리 삭제 | `usage_on` (AP-QUO-013) | 1일 | NFR-OPER-003 (OQ-DB-003) |
| `background_job` | `DONE` 7일 / `EXHAUSTED` 30일 | 물리 삭제 | `completed_at` (AP-PLT-003) | 1일 | CF-11 (이 설계에서 확정) |
| `audit_record` | 1년 | 하한 고정 정리 함수 | `occurred_at` (AP-PLT-011) | 1일 (CF-09) | SEC-AUDIT-006 |
| `rate_limit_counter` | 창 종료 (최대 24시간) | 조회 시 만료 판단 + 물리 삭제 | `expires_at` (AP-PLT-022) | 1일 | SEC-DATA-006 |
| Backup (Database Dump) | 14일 | Backup Script가 만료본 삭제 | - | 운영 (TASK-00000012) | WA-35, SEC-BACKUP-004 |

## 5. Account Deletion 데이터 삭제 순서 (WA-13, WA-30, CTRL-DATA-005)

| 순서 | Transaction | 변경 Table | 근거 |
|---|---|---|---|
| 1 | 확정 (한 Transaction, ABR-IDENTITY-015) | `account.status = 'DELETING'`, `deletion_requested_at` / `login_session` 전부 `REVOKED(ACCOUNT_DELETED)` / `reauth_grant` 사용 / `audit_record` AUDIT-USER-001 / `background_job` (AccountDeletionRequested) | data-architecture.md 4.1절 |
| 2 | Module Purge Job (각각 멱등) | `profile` : `daily_calorie_goal`(+이력) / `meal` : `meal_record`(+`food_item`, `correction_preview`), `meal_recording_draft`(+항목), `meal_photo` → `DISCARD_PENDING` → 파일 삭제 → 행 삭제 (실패 시 `meal_cleanup_task`) / `quota` : `daily_recognition_usage`(+`recognition_reservation` CASCADE) | ABR-PROFILE-005, ABR-MEAL-018, ABR-QUOTA-005 |
| 3 | 완료 기록 | `account_deletion_step` (Context별 1행) | ABR-IDENTITY-016 |
| 4 | SNS 연결 해제 (Transaction 밖) | 실패 시 `identity_cleanup_task` (`provider`, `provider_subject`만) | SEC-PRIV-007, CTRL-AUTHZ-008 |
| 5 | Account 제거 (한 Transaction) | `email_link`, `login_session`, `reauth_grant` 삭제 → `account` 삭제 (`account_consent`, `account_deletion_step` CASCADE) → `account_deletion_record` INSERT → `audit_record` AUDIT-USER-002 | ABR-IDENTITY-016, BR-USER-010 |

- 삭제 후 남는 Account 식별자 : `account_deletion_record`(1년), `audit_record`(1년), 미완료 Cleanup Task(완료 후 30일). 처리 방침에 고지한다 (SEC-DATA-007 ⑦). TEST-SEC-061의 "Account ID 검색 0건" 검사는 이 세 Table을 제외 대상으로 둔다 (CTRL-DATA-005).
- 고아 행 점검 (Schema 간 FK 없음 보완, README 7절) : 운영 점검 Query로 `account`에 없는 `account_id`를 가진 `profile`·`meal`·`quota` 행 수를 센다 (기대 0, Account Deletion 진행 중 제외). 결과는 상세 Health 항목 후보로 운영 설계(TASK-00000012)에 넘긴다.

## 6. Backup 복원 후 재삭제 (WA-40, SEC-BACKUP-004, CTRL-DATA-009)

1. 복원 직후 `edge`를 열기 전에 backend 관리 명령(재삭제)을 실행한다.
2. `account_deletion_record` 전체를 읽어(AP-OPS-005) `account`에 같은 `id`가 있으면 5절 2 ~ 5단계를 즉시 실행한다 (SNS 연결 해제는 이미 했으므로 생략, Meal Photo 파일은 남은 경우만 삭제).
3. Backup 시점 이후 생성되어 Record가 복원본에 없는 삭제는, 복원 전 운영 Database의 Record 또는 Audit(AUDIT-USER-002)에서 Account ID 목록을 가져와 같은 방법으로 처리한다 (Runbook은 TASK-00000012).
4. 결과는 AUDIT-OPS-005.

## 7. 감사 (지침서 13.3절)

- `created_by` / `updated_by` Column 대신 `platform.audit_record`(Append-only, 권한으로 보장)를 쓴다.
- 같은 Transaction 기록 : Account Deletion 확정·완료, Session 일괄 무효화 등 보안 상태 변경 (CF-09). 로그인 실패 등은 독립 Insert, 실패해도 요청을 막지 않음.
- Host 시각 NTP 동기화 (SEC-AUDIT-004 ⑤) — `occurred_at`은 Application `Clock` UTC.

## 8. 환경 데이터 분리

sandbox·Test·Stage Database에는 Test 데이터만 둔다. Pub Backup 복원 검증은 EXC-SEC-002 조건(`EXTERNAL_SENDING_DISABLED=true`, 검증 후 삭제, 기록)에서만 (CTRL-DATA-010). `audit_record.environment`로 기록 환경을 구분한다.
