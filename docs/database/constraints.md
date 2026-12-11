# Constraint 목록과 위반 시 오류 코드

- 작성 : TASK-00000010 (2026-12-12)
- 지침서 11절. 2 ~ 3절 표는 [tables/](tables/) 정의를 그대로 모은 것이다 (Table 정의가 기준, 이 표는 같은 내용의 색인).
- 오류 코드 이름은 [api-catalog.md](../features/api-catalog.md) 4절과 EBR `Failure`를 그대로 쓴다. 기능 설계에 없는 새 오류 코드는 만들지 않았다.

## 1. Constraint 위반 처리 원칙 (IA Gateway Error Mapping 기준)

Constraint는 마지막 방어선이다. 같은 규칙은 EBR·ABR이 먼저 검증한다 (지침서 11.5절). IA Gateway는 Database 오류를 다음 4가지로 변환한다.

| 구분 | 대상 Constraint | Gateway 동작 | API 응답 |
|---|---|---|---|
| ① 수렴 (정상 동시성 경로) | 동시 요청·재전송이 정상적으로 일으키는 UNIQUE 위반 : `uq_account_login_method`, `uq_account_email_normalized`, `uq_meal_record_source_draft`, `uq_recog_resv_idem_key`, `uq_corr_preview_idem_key`, `uq_daily_goal_account`, `uq_recog_usage_account_date`, `uq_ai_call_usage_usage_on`, `uq_acct_consent_doc_version`, `uq_acct_del_step_context`, `uq_acct_del_record_account`, `uq_rate_limit_rule_subject` | Rollback(또는 `ON CONFLICT`) 후 기존 행을 읽어 같은 결과를 돌려준다. 내부 코드(`ACCOUNT_ALREADY_EXISTS`, `MEAL_RECORD_ALREADY_SAVED`)는 ABR 분기에만 쓴다 | 첫 요청과 같은 성공 응답 (NFR-REL-001 ~ 003, SEC-API-004 ③, WA-52 존재 비노출) |
| ② Domain 오류 (판정 결과) | 조건부 UPDATE 0행·사용 기록 UNIQUE : `uq_used_sns_cred_provider_id` | ABR이 결과(bool / None)로 Domain 오류를 만든다 | 표의 오류 코드 (예 : `INVALID_SNS_CREDENTIAL`, `MEAL_RECORD_CONFLICT`, `EMAIL_LINK_INVALID`) |
| ③ 입력 규칙 방어 (CHECK) | 입력 값 범위·길이·허용 값 CHECK | EBR이 먼저 거부하므로 정상 경로에서는 발생하지 않는다. 발생하면 Application 결함 : Log `db_constraint_violated`(Constraint 이름만, 값 없음) | `INTERNAL_ERROR` (500). 표의 "오류 코드"는 같은 규칙의 Domain 코드로, IA·UI 검증과 공유하는 기준이다 |
| ④ 내부 불변 조건 | 상태 조합·Hash 길이·합계 범위·난수 충돌 UNIQUE·FK | Log `db_constraint_violated` + 오류 응답. 난수 충돌(`*_hash`, `storage_key`)은 새 값으로 1회 재시도 | `INTERNAL_ERROR` (500), Database 연결·Timeout은 `SERVICE_TEMPORARILY_UNAVAILABLE` (503) |

- 표의 "`INTERNAL_ERROR`"는 ④, "수렴"은 ①이다. 그 밖의 Domain 코드는 ② 또는 ③이며, ③에 해당하는 Constraint는 위반 시 응답이 `INTERNAL_ERROR`이고 Log·테스트의 기준 코드로 표의 값을 쓴다.
- Constraint 이름은 Migration과 Gateway Error Mapping이 참조하므로 바꾸지 않는다 (지침서 14절).

## 2. Keys / UNIQUE / CHECK (Table별)


### 2.1 `identity`

| Table | 이름 | 종류 | Column | 규칙 | 위반 시 오류 코드 | 출처 Rule |
|---|---|---|---|---|---|---|
| `account` | `uq_account_login_method` | UNIQUE | `login_provider`, `provider_subject` | 같은 SNS Login Method는 1개 Account (NULL끼리는 중복 아님) | `ACCOUNT_ALREADY_EXISTS` (내부) → 수렴 : 기존 Account로 로그인 | BR-AUTH-003, NFR-REL-003 |
| `account` | `uq_account_email_normalized` | UNIQUE | `email_normalized` | Email Login Account 사이 Email 유일 | `ACCOUNT_ALREADY_EXISTS` (내부) → 수렴 : 같은 접수 응답 + 안내 메일 (WA-52) | BR-AUTH-005 |
| `account` | `ck_account_status` | CHECK | `status` | `PENDING_VERIFICATION`, `ACTIVE`, `DELETING` | `INTERNAL_ERROR` | state-transition.md 1절 |
| `account` | `ck_account_login_provider` | CHECK | `login_provider` | `GOOGLE`, `APPLE`, `KAKAO`, `EMAIL` | `UNSUPPORTED_LOGIN_METHOD` | BR-AUTH-001 |
| `account` | `ck_account_login_method` | CHECK | `login_provider`, `provider_subject`, `email`, `email_normalized`, `password_hash` | `EMAIL`이면 Email·정규화 Email·비밀번호 Hash 필수이고 `provider_subject` NULL. SNS면 `provider_subject` 필수이고 Email·비밀번호 Hash NULL | `INTERNAL_ERROR` | BR-AUTH-004, WA-23 |
| `account` | `ck_account_email_length` | CHECK | `email`, `email_normalized` | NULL 또는 길이 3 ~ 254 | `INVALID_EMAIL_FORMAT` | BR-AUTH-006 |
| `account` | `ck_account_subject_length` | CHECK | `provider_subject` | NULL 또는 길이 1 ~ 255 | `INVALID_SNS_CREDENTIAL` | BR-AUTH-002 |
| `account` | `ck_account_pending_email` | CHECK | `status`, `login_provider` | `PENDING_VERIFICATION`은 `EMAIL`만 | `INTERNAL_ERROR` | EBR-IDENTITY-005 ① |
| `account` | `ck_account_verified` | CHECK | `login_provider`, `status`, `email_verified_at` | `EMAIL`이고 `PENDING_VERIFICATION`이 아니면 `email_verified_at` 필수 | `EMAIL_NOT_VERIFIED` | BR-AUTH-009 |
| `account` | `ck_account_deleting` | CHECK | `status`, `deletion_requested_at` | `DELETING`이면 `deletion_requested_at` 필수 | `INTERNAL_ERROR` | BR-USER-004, 006 |
| `account_consent` | `uq_acct_consent_doc_version` | UNIQUE | `account_id`, `document_type`, `document_version` | 같은 문서 같은 버전 동의는 1건 | 수렴 (이미 동의함 → 성공 응답) | EBR-IDENTITY-013 ③ |
| `account_consent` | `ck_acct_consent_doc_type` | CHECK | `document_type` | `TERMS_OF_SERVICE`, `PRIVACY_POLICY` | `CONSENT_REQUIRED` | BR-AUTH-008 |
| `account_consent` | `ck_acct_consent_version_len` | CHECK | `document_version` | 길이 1 ~ 20 | `CONSENT_REQUIRED` | BR-AUTH-008 |
| `account_consent` | `ck_acct_consent_kind` | CHECK | `consent_kind` | `SIGN_UP`, `RENEWAL` | `INTERNAL_ERROR` | WA-64 |
| `account_deletion_step` | `uq_acct_del_step_context` | UNIQUE | `account_id`, `context_code` | Context별 1건 | 수렴 (Job 재실행 멱등) | CF-11 멱등 |
| `account_deletion_step` | `ck_acct_del_step_context` | CHECK | `context_code` | `PROFILE`, `MEAL`, `QUOTA` | `INTERNAL_ERROR` | BR-USER-005 |
| `login_session` | `uq_login_session_access_hash` | UNIQUE | `access_hash` | Credential 유일 | `INTERNAL_ERROR` (난수 충돌 — 재발급) | SEC-SESS-006 |
| `login_session` | `uq_login_session_refresh_hash` | UNIQUE | `refresh_hash` | 같음 | `INTERNAL_ERROR` | SEC-SESS-003 |
| `login_session` | `uq_login_session_prev_refresh` | UNIQUE | `previous_refresh_hash` | 같음 (NULL 여러 건 허용) | `INTERNAL_ERROR` | SEC-SESS-003 ③ |
| `login_session` | `ck_login_session_status` | CHECK | `status` | `ACTIVE`, `EXPIRED`, `REVOKED` | `INTERNAL_ERROR` | state-transition.md 2절 |
| `login_session` | `ck_login_session_reason` | CHECK | `revoked_reason` | NULL 또는 5개 허용 값 | `INTERNAL_ERROR` | EBR-IDENTITY-006 |
| `login_session` | `ck_login_session_revoked` | CHECK | `status`, `revoked_reason`, `ended_at` | `REVOKED`이면 `revoked_reason`·`ended_at` 필수 | `INTERNAL_ERROR` | EBR-IDENTITY-006 |
| `login_session` | `ck_login_session_period` | CHECK | `expires_at`, `renewable_until` | `expires_at <= renewable_until` | `INTERNAL_ERROR` | EBR-IDENTITY-006 ② |
| `login_session` | `ck_login_session_hash_len` | CHECK | Hash 3개 | NULL 또는 32 Byte | `INTERNAL_ERROR` | ADR-005 |
| `login_session` | `ck_login_session_device_os` | CHECK | `device_os` | `ANDROID`, `IOS` | `VALIDATION_FAILED` | BR-AUTH-001 |
| `email_link` | `uq_email_link_link_hash` | UNIQUE | `link_hash` | 유일 | `INTERNAL_ERROR` (난수 충돌) | SEC-AUTHN-010 |
| `email_link` | `ck_email_link_purpose` | CHECK | `purpose` | 2개 허용 값 | `EMAIL_LINK_INVALID` | BR-AUTH-010 |
| `email_link` | `ck_email_link_status` | CHECK | `status` | `ISSUED`, `USED`, `SUPERSEDED` | `INTERNAL_ERROR` | state-transition.md 3절 |
| `email_link` | `ck_email_link_used` | CHECK | `status`, `used_at` | `USED`이면 `used_at` 필수 | `INTERNAL_ERROR` | BR-AUTH-010 |
| `email_link` | `ck_email_link_expiry` | CHECK | `expires_at`, `created_at` | `expires_at > created_at` | `INTERNAL_ERROR` | EBR-IDENTITY-007 ① |
| `email_link` | `ck_email_link_hash_len` | CHECK | `link_hash` | 32 Byte | `INTERNAL_ERROR` | ADR-005 |
| `reauth_grant` | `uq_reauth_grant_grant_hash` | UNIQUE | `grant_hash` | 유일 | `INTERNAL_ERROR` | SEC-AUTHN-014 |
| `reauth_grant` | `ck_reauth_grant_channel` | CHECK | `channel` | `APP`, `WEB` | `INTERNAL_ERROR` | WA-62 |
| `reauth_grant` | `ck_reauth_grant_binding` | CHECK | `channel`, `session_id`, `browser_binding_hash`, `encrypted_unlink_value` | `APP` : `session_id` 필수, Browser·암호화 값 NULL / `WEB` : `browser_binding_hash` 필수, `session_id` NULL | `REAUTHENTICATION_REQUIRED` | EBR-IDENTITY-009, 012 |
| `reauth_grant` | `ck_reauth_grant_used_clear` | CHECK | `used_at`, `encrypted_unlink_value` | 사용 후 암호화 값 NULL | `INTERNAL_ERROR` | EBR-IDENTITY-012 ⑤ |
| `reauth_grant` | `ck_reauth_grant_hash_len` | CHECK | Hash 2개 | NULL 또는 32 Byte | `INTERNAL_ERROR` | ADR-005 |
| `web_sns_verification` | `uq_web_sns_verif_state_hash` | UNIQUE | `state_hash` | 유일 | `INTERNAL_ERROR` | EBR-IDENTITY-012 |
| `web_sns_verification` | `ck_web_sns_verif_provider` | CHECK | `provider` | `GOOGLE`, `APPLE`, `KAKAO` | `WEB_VERIFICATION_INVALID` | EBR-IDENTITY-012 ① |
| `web_sns_verification` | `ck_web_sns_verif_hash_len` | CHECK | Hash 3개 | 32 Byte | `INTERNAL_ERROR` | ADR-005 |
| `sns_registration_ticket` | `uq_sns_reg_ticket_hash` | UNIQUE | `ticket_hash` | 유일 | `INTERNAL_ERROR` | EBR-IDENTITY-011 |
| `sns_registration_ticket` | `ck_sns_reg_ticket_provider` | CHECK | `provider` | 3개 허용 값 | `UNSUPPORTED_LOGIN_METHOD` | BR-AUTH-001 |
| `sns_registration_ticket` | `ck_sns_reg_ticket_subject_len` | CHECK | `provider_subject` | 길이 1 ~ 255 | `INVALID_SNS_CREDENTIAL` | BR-AUTH-002 |
| `sns_registration_ticket` | `ck_sns_reg_ticket_hash_len` | CHECK | `ticket_hash` | 32 Byte | `INTERNAL_ERROR` | ADR-005 |
| `used_sns_credential` | `uq_used_sns_cred_provider_id` | UNIQUE | `provider`, `credential_id` | 같은 Token 1회 | `INVALID_SNS_CREDENTIAL` (`mark_used` = false) | EBR-IDENTITY-002 ②, SEC-AUTHN-003 |
| `used_sns_credential` | `ck_used_sns_cred_provider` | CHECK | `provider` | 3개 허용 값 | `INTERNAL_ERROR` | BR-AUTH-001 |
| `used_sns_credential` | `ck_used_sns_cred_id_len` | CHECK | `credential_id` | 길이 1 ~ 128 | `INVALID_SNS_CREDENTIAL` | SEC-AUTHN-003 |
| `web_form_token` | `uq_web_form_token_hash` | UNIQUE | `token_hash` | 유일 | `INTERNAL_ERROR` | CTRL-APP-006 |
| `web_form_token` | `ck_web_form_token_purpose` | CHECK | `purpose` | 4개 허용 값 | `INTERNAL_ERROR` | CTRL-APP-006 |
| `web_form_token` | `ck_web_form_token_hash_len` | CHECK | Hash 2개 | NULL 또는 32 Byte | `INTERNAL_ERROR` | ADR-005 |
| `identity_cleanup_task` | `ck_id_cleanup_task_kind` | CHECK | `kind` | `SNS_UNLINK` | `INTERNAL_ERROR` | AG-09 |
| `identity_cleanup_task` | `ck_id_cleanup_task_provider` | CHECK | `provider` | 3개 허용 값 | `INTERNAL_ERROR` | SEC-PRIV-007 |
| `identity_cleanup_task` | `ck_id_cleanup_task_status` | CHECK | `status` | 4개 허용 값 | `INTERNAL_ERROR` | EBR-IDENTITY-010 |
| `identity_cleanup_task` | `ck_id_cleanup_task_attempts` | CHECK | `attempt_count` | 0 이상 | `INTERNAL_ERROR` | BR-USER-009 |
| `identity_cleanup_task` | `ck_id_cleanup_task_pending` | CHECK | `status`, `next_attempt_at` | `PENDING`이면 `next_attempt_at` 필수 | `INTERNAL_ERROR` | NFR-REL-006 |
| `identity_cleanup_task` | `ck_id_cleanup_task_completed` | CHECK | `status`, `completed_at` | `DONE`·`MANUAL_CLOSED`이면 `completed_at` 필수 | `INTERNAL_ERROR` | EBR-IDENTITY-010 ④ |
| `account_deletion_record` | `uq_acct_del_record_account` | UNIQUE | `account_id` | Account당 1건 | 수렴 (중복 무시, IA-IDENTITY-011) | EBR-IDENTITY-010 ① |

### 2.2 `profile`

| Table | 이름 | 종류 | Column | 규칙 | 위반 시 오류 코드 | 출처 Rule |
|---|---|---|---|---|---|---|
| `daily_calorie_goal` | `uq_daily_goal_account` | UNIQUE | `account_id` | Account당 1개 | 수렴 (동시 생성 → 기존 값 사용, IA-PROFILE-003) | AG-05, domain-model.md 2.5절 |
| `daily_calorie_goal` | `ck_daily_goal_kcal` | CHECK | `current_goal_kcal` | 1000 ~ 5000 | `INVALID_CALORIE_GOAL` | BR-USER-001 |
| `daily_calorie_goal` | `ck_daily_goal_version` | CHECK | `version` | 1 이상 | `INTERNAL_ERROR` |  |
| `goal_change` | `uq_goal_change_effective_on` | UNIQUE | `daily_calorie_goal_id`, `effective_on` | 적용 날짜 중복 없음 (같은 날은 교체) | `INTERNAL_ERROR` (Goal 행 잠금으로 직렬화되므로 도달 시 결함) | BR-USER-003, DA-01 |
| `goal_change` | `ck_goal_change_kcal` | CHECK | `goal_kcal` | 1000 ~ 5000 | `INVALID_CALORIE_GOAL` | BR-USER-001 |

### 2.3 `meal`

| Table | 이름 | 종류 | Column | 규칙 | 위반 시 오류 코드 | 출처 Rule |
|---|---|---|---|---|---|---|
| `meal_recording_draft` | `ck_draft_status` | CHECK | `status` | 7개 허용 값 | `INTERNAL_ERROR` | EBR-MEAL-006 ① |
| `meal_recording_draft` | `ck_draft_entry_method` | CHECK | `entry_method` | 3개 허용 값 | `INTERNAL_ERROR` | V-13 |
| `meal_recording_draft` | `ck_draft_failure_kind` | CHECK | `failure_kind` | NULL 또는 5개 허용 값 | `INTERNAL_ERROR` | BR-MEAL-005, 031 |
| `meal_recording_draft` | `ck_draft_saved` | CHECK | `status`, `saved_meal_record_id` | `SAVED`이면 `saved_meal_record_id` 필수 | `INTERNAL_ERROR` | BR-MEAL-017 |
| `meal_recording_draft` | `ck_draft_meal_at` | CHECK | `meal_at` | 2000-01-01 00:00 UTC 이후 | `INVALID_MEAL_DATETIME` | BR-MEAL-014, AS-FEAT-007 |
| `meal_recording_draft` | `ck_draft_time_zone_len` | CHECK | `meal_time_zone` | 길이 1 ~ 64 | `TIME_ZONE_REQUIRED` | BR-MEAL-015 |
| `meal_recording_draft` | `ck_draft_expiry` | CHECK | `expires_at`, `created_at` | `expires_at > created_at` | `INTERNAL_ERROR` | BR-MEAL-019 |
| `meal_recording_draft` | `ck_draft_version` | CHECK | `version` | 1 이상 | `INTERNAL_ERROR` |  |
| `draft_food_item` | `uq_draft_item_position` | UNIQUE | `draft_id`, `position` | Draft 안 순서 유일 | `INTERNAL_ERROR` |  |
| `draft_food_item` | `ck_draft_item_position` | CHECK | `position` | 1 ~ 20 | `VALIDATION_FAILED` | AS-FEAT-008 |
| `draft_food_item` | `ck_draft_item_name_len` | CHECK | `name` | 길이 1 ~ 200 | `INVALID_FOOD_NAME` | BR-MEAL-008 |
| `draft_food_item` | `ck_draft_item_quantity` | CHECK | `quantity_g` | NULL 또는 0 초과 5000 이하 | `INVALID_FOOD_QUANTITY` | BR-MEAL-009 |
| `draft_food_item` | `ck_draft_item_calorie` | CHECK | `calorie_kcal` | 0 ~ 5000 | `INVALID_CALORIE` | BR-MEAL-010, WA-48 |
| `draft_food_item` | `ck_draft_item_macro` | CHECK | Macro 3개 | 각각 NULL 또는 0 ~ 1000 | `INVALID_MACRO` | BR-MEAL-011, WA-48 |
| `draft_food_item` | `ck_draft_item_ai_values` | CHECK | `value_source`, `quantity_g`, Macro 3개 | `AI_ESTIMATED`이면 양·Macro 3개 필수 | `FOOD_NOT_RECOGNIZED` | BR-MEAL-005, 011 |
| `draft_food_item` | `ck_draft_item_value_source` | CHECK | `value_source` | 2개 허용 값 | `INTERNAL_ERROR` | BR-MEAL-007 |
| `meal_photo` | `uq_meal_photo_storage_key` | UNIQUE | `storage_key` | 파일 Key 유일 | `INTERNAL_ERROR` (난수 충돌 — 새 Key) | SEC-FILE-003 |
| `meal_photo` | `uq_meal_photo_meal_record` | UNIQUE | `meal_record_id` | Meal Record당 사진 최대 1개 (NULL 여러 건 허용) | `MULTIPLE_PHOTOS_NOT_ALLOWED` | BR-MEAL-004, 018 |
| `meal_photo` | `ck_meal_photo_status` | CHECK | `status` | 3개 허용 값 | `INTERNAL_ERROR` | EBR-MEAL-001 |
| `meal_photo` | `ck_meal_photo_attached` | CHECK | `status`, `meal_record_id` | `ATTACHED`이면 `meal_record_id` 필수 | `MEAL_PHOTO_UNAVAILABLE` | BR-MEAL-018 |
| `meal_photo` | `ck_meal_photo_byte_size` | CHECK | `byte_size` | 1 ~ 5,242,880 | `PHOTO_TOO_LARGE` | BR-MEAL-002, WA-36 |
| `meal_photo` | `ck_meal_photo_dimension` | CHECK | `width_px`, `height_px` | 각각 1 ~ 1,600 | `INVALID_PHOTO_FILE` | BR-MEAL-003, SEC-FILE-002 |
| `meal_record` | `uq_meal_record_source_draft` | UNIQUE | `source_draft_id` | Draft 1개당 Meal Record 최대 1건 (UUIDv7이므로 전역 유일 = Account 안 유일) | `MEAL_RECORD_ALREADY_SAVED` → 수렴 : Rollback 후 기존 Meal Record 반환 (200) | BR-MEAL-017, NFR-REL-001 |
| `meal_record` | `uq_meal_record_meal_photo` | UNIQUE | `meal_photo_id` | Meal Photo는 최대 1개 Meal Record (NULL 여러 건 허용) | `MEAL_PHOTO_UNAVAILABLE` | BR-MEAL-018 |
| `meal_record` | `ck_meal_record_entry_method` | CHECK | `entry_method` | 3개 허용 값 | `INTERNAL_ERROR` | V-13 |
| `meal_record` | `ck_meal_record_meal_at` | CHECK | `meal_at` | 2000-01-01 00:00 UTC 이후 | `INVALID_MEAL_DATETIME` | BR-MEAL-014 |
| `meal_record` | `ck_meal_record_time_zone_len` | CHECK | `meal_time_zone` | 길이 1 ~ 64 | `TIME_ZONE_REQUIRED` | BR-MEAL-015 |
| `meal_record` | `ck_meal_record_total_calorie` | CHECK | `total_calorie_kcal` | 0 ~ 100,000 | `TOTAL_MISMATCH` (내부) | BR-MEAL-006 |
| `meal_record` | `ck_meal_record_total_macro` | CHECK | 합계 Macro 3개 | 각각 NULL 또는 0 ~ 20,000 | `TOTAL_MISMATCH` (내부) | EBR-SHARED-002 |
| `meal_record` | `ck_meal_record_version` | CHECK | `version` | 1 이상 | `INTERNAL_ERROR` | BR-MEAL-021 |
| `food_item` | `uq_food_item_position` | UNIQUE | `meal_record_id`, `position` | 순서 유일 | `INTERNAL_ERROR` |  |
| `food_item` | `ck_food_item_position` | CHECK | `position` | 1 ~ 20 | `VALIDATION_FAILED` | AS-FEAT-008 |
| `food_item` | `ck_food_item_name_len` | CHECK | `name` | 길이 1 ~ 200 | `INVALID_FOOD_NAME` | BR-MEAL-008 |
| `food_item` | `ck_food_item_quantity` | CHECK | `quantity_g` | NULL 또는 0 초과 5000 이하 | `INVALID_FOOD_QUANTITY` | BR-MEAL-009 |
| `food_item` | `ck_food_item_calorie` | CHECK | `calorie_kcal` | 0 ~ 5000 | `INVALID_CALORIE` | BR-MEAL-010 |
| `food_item` | `ck_food_item_macro` | CHECK | Macro 3개 | 각각 NULL 또는 0 ~ 1000 | `INVALID_MACRO` | BR-MEAL-011 |
| `food_item` | `ck_food_item_ai_values` | CHECK | `value_source`, `quantity_g`, Macro 3개 | `AI_ESTIMATED`이면 양·Macro 필수 | `FOOD_NOT_RECOGNIZED` | BR-MEAL-005 |
| `food_item` | `ck_food_item_value_source` | CHECK | `value_source` | 2개 허용 값 | `INTERNAL_ERROR` | BR-MEAL-007 |
| `correction_preview` | `uq_corr_preview_idem_key` | UNIQUE | `account_id`, `idempotency_key` | 같은 Key 재요청은 1건 | 수렴 : 이전 Preview 반환 (200, 이중 차감 없음) | SEC-API-004 ③, ABR-MEAL-019 |
| `correction_preview` | `ck_corr_preview_status` | CHECK | `status` | `ISSUED`, `USED` | `INTERNAL_ERROR` | EBR-MEAL-009 |
| `correction_preview` | `ck_corr_preview_used` | CHECK | `status`, `used_at` | `USED`이면 `used_at` 필수 | `INTERNAL_ERROR` | EBR-MEAL-009 ③ |
| `correction_preview` | `ck_corr_preview_base_version` | CHECK | `base_version` | 1 이상 | `CORRECTION_PREVIEW_REQUIRED` | EBR-MEAL-009 |
| `correction_preview` | `ck_corr_preview_total` | CHECK | 합계 4개 | Calorie 0 ~ 100,000, Macro NULL 또는 0 ~ 20,000 | `TOTAL_MISMATCH` (내부) | BR-MEAL-006 |
| `correction_preview` | `ck_corr_preview_fp_len` | CHECK | `changes_fingerprint` | 32 Byte | `INTERNAL_ERROR` |  |
| `preview_food_item` | `uq_preview_item_position` | UNIQUE | `correction_preview_id`, `position` | 순서 유일 | `INTERNAL_ERROR` |  |
| `preview_food_item` | `ck_preview_item_position` | CHECK | `position` | 1 ~ 20 | `VALIDATION_FAILED` | AS-FEAT-008 |
| `preview_food_item` | `ck_preview_item_name_len` | CHECK | `name` | 길이 1 ~ 200 | `INVALID_FOOD_NAME` | BR-MEAL-008 |
| `preview_food_item` | `ck_preview_item_quantity` | CHECK | `quantity_g` | NULL 또는 0 초과 5000 이하 | `INVALID_FOOD_QUANTITY` | BR-MEAL-009 |
| `preview_food_item` | `ck_preview_item_calorie` | CHECK | `calorie_kcal` | 0 ~ 5000 | `INVALID_CALORIE` | BR-MEAL-010 |
| `preview_food_item` | `ck_preview_item_macro` | CHECK | Macro 3개 | 각각 NULL 또는 0 ~ 1000 | `INVALID_MACRO` | BR-MEAL-011 |
| `preview_food_item` | `ck_preview_item_ai_values` | CHECK | `value_source`, 양, Macro | `AI_ESTIMATED`이면 양·Macro 필수 | `RECALCULATION_FAILED` | BR-MEAL-005, 024 |
| `preview_food_item` | `ck_preview_item_value_source` | CHECK | `value_source` | 2개 허용 값 | `INTERNAL_ERROR` | BR-MEAL-007 |
| `meal_cleanup_task` | `ck_meal_cleanup_kind` | CHECK | `kind` | `MEAL_PHOTO_REMOVAL` | `INTERNAL_ERROR` | AG-09 |
| `meal_cleanup_task` | `ck_meal_cleanup_status` | CHECK | `status` | 4개 허용 값 | `INTERNAL_ERROR` | EBR-MEAL-008 |
| `meal_cleanup_task` | `ck_meal_cleanup_attempts` | CHECK | `attempt_count` | 0 이상 | `INTERNAL_ERROR` | BR-USER-009 |
| `meal_cleanup_task` | `ck_meal_cleanup_pending` | CHECK | `status`, `next_attempt_at` | `PENDING`이면 `next_attempt_at` 필수 | `INTERNAL_ERROR` | NFR-REL-006 |
| `meal_cleanup_task` | `ck_meal_cleanup_completed` | CHECK | `status`, `completed_at` | `DONE`·`MANUAL_CLOSED`이면 `completed_at` 필수 | `INTERNAL_ERROR` | EBR-MEAL-008 |

### 2.4 `quota`

| Table | 이름 | 종류 | Column | 규칙 | 위반 시 오류 코드 | 출처 Rule |
|---|---|---|---|---|---|---|
| `daily_recognition_usage` | `uq_recog_usage_account_date` | UNIQUE | `account_id`, `usage_on` | Account·날짜별 1행 | 수렴 (`INSERT ... ON CONFLICT DO NOTHING` 후 조건부 UPDATE) | AG-10, ADR-009 |
| `daily_recognition_usage` | `ck_recog_usage_counts` | CHECK | `used_count`, `reserved_count` | 둘 다 0 이상 | `INTERNAL_ERROR` (Limit 초과는 조건부 UPDATE 0행 → `RECOGNITION_LIMIT_EXCEEDED`) | BR-MEAL-027 |
| `recognition_reservation` | `uq_recog_resv_idem_key` | UNIQUE | `account_id`, `idempotency_key` | 같은 Key 재전송은 1건 | 수렴 : 기존 예약·결과 반환 (이중 차감 없음) | SEC-API-004 ③, EBR-QUOTA-001 ⑤ |
| `recognition_reservation` | `ck_recog_resv_kind` | CHECK | `kind` | 3개 허용 값 | `INTERNAL_ERROR` | IA-QUOTA-001 |
| `recognition_reservation` | `ck_recog_resv_status` | CHECK | `status` | 3개 허용 값 | `INTERNAL_ERROR` | EBR-QUOTA-001 |
| `recognition_reservation` | `ck_recog_resv_outcome` | CHECK | `outcome` | NULL 또는 5개 허용 값 | `INTERNAL_ERROR` | BR-MEAL-028 |
| `recognition_reservation` | `ck_recog_resv_settled` | CHECK | `status`, `settled_at`, `outcome` | `RESERVED`가 아니면 `settled_at`·`outcome` 필수 | `INTERNAL_ERROR` | EBR-QUOTA-001 ② |
| `daily_ai_call_usage` | `uq_ai_call_usage_usage_on` | UNIQUE | `usage_on` | 날짜별 1행 | 수렴 (`ON CONFLICT DO NOTHING`) | AG-11 |
| `daily_ai_call_usage` | `ck_ai_call_usage_counts` | CHECK | `used_count`, `reserved_count` | 둘 다 0 이상 | `INTERNAL_ERROR` (상한 도달은 조건부 UPDATE 0행 → `AI_DAILY_CAP_REACHED`) | BR-MEAL-030 |

### 2.5 `platform`

| Table | 이름 | 종류 | Column | 규칙 | 위반 시 오류 코드 | 출처 Rule |
|---|---|---|---|---|---|---|
| `background_job` | `ck_bg_job_status` | CHECK | `status` | 4개 허용 값 | `INTERNAL_ERROR` | CF-11 |
| `background_job` | `ck_bg_job_name_len` | CHECK | `job_name` | 길이 1 ~ 64 | `INTERNAL_ERROR` | CF-11 |
| `background_job` | `ck_bg_job_attempts` | CHECK | `attempt_count` | 0 이상 | `INTERNAL_ERROR` | NFR-REL-006 |
| `background_job` | `ck_bg_job_completed` | CHECK | `status`, `completed_at` | `DONE`·`EXHAUSTED`이면 `completed_at` 필수 | `INTERNAL_ERROR` | CF-11 |
| `audit_record` | `ck_audit_record_actor_type` | CHECK | `actor_type` | 4개 허용 값 | `INTERNAL_ERROR` (+ Log `audit_write_failed`) | SEC-AUDIT-002 ③ |
| `audit_record` | `ck_audit_record_result` | CHECK | `result` | 3개 허용 값 | 같음 | SEC-AUDIT-002 ⑥ |
| `audit_record` | `ck_audit_record_environment` | CHECK | `environment` | 4개 허용 값 | 같음 | SEC-AUDIT-002 ⑩ |
| `audit_record` | `ck_audit_record_platform` | CHECK | `app_platform` | NULL 또는 3개 허용 값 | 같음 | SEC-AUDIT-002 ⑧ |
| `audit_record` | `ck_audit_record_event_id_len` | CHECK | `event_id` | 길이 1 ~ 24 | 같음 | SEC-AUDIT-002 ② |
| `rate_limit_counter` | `uq_rate_limit_rule_subject` | UNIQUE | `rule_code`, `subject_hash`, `window_started_at` | 창별 1행 | 수렴 (`ON CONFLICT` 시 증가) | CF-12 |
| `rate_limit_counter` | `ck_rate_limit_rule_code` | CHECK | `rule_code` | 7개 허용 값 | `INTERNAL_ERROR` | entry-point-controls.md 2절 |
| `rate_limit_counter` | `ck_rate_limit_attempts` | CHECK | `attempt_count` | 0 이상 | `INTERNAL_ERROR` |  |
| `rate_limit_counter` | `ck_rate_limit_hash_len` | CHECK | `subject_hash` | 32 Byte | `INTERNAL_ERROR` | ADR-005 |

PRIMARY KEY는 모든 Table에 `pk_{약칭}`(`id`)로 있다 (README 3, 5절).

## 3. Foreign Keys

| Table | 이름 | Column | 참조 | ON DELETE | ON UPDATE | 위반 시 오류 코드 |
|---|---|---|---|---|---|---|
| `account_consent` | `fk_acct_consent_account` | `account_id` | `identity.account.id` | CASCADE | RESTRICT | `INTERNAL_ERROR` (하위 행의 부모 없음 — 결함) |
| `account_deletion_step` | `fk_acct_del_step_account` | `account_id` | `identity.account.id` | CASCADE | RESTRICT | `INTERNAL_ERROR` (하위 행의 부모 없음 — 결함) |
| `login_session` | `fk_login_session_account` | `account_id` | `identity.account.id` | RESTRICT (다른 Aggregate. Account 제거 전 Session 삭제 — ABR-IDENTITY-016) | RESTRICT | `ACCOUNT_DELETION_INCOMPLETE` (내부, 제거 순서 결함) → Job 재시도 |
| `email_link` | `fk_email_link_account` | `account_id` | `identity.account.id` | RESTRICT (Account 제거 전 Link 삭제 — ABR-IDENTITY-016, 018) | RESTRICT | `ACCOUNT_DELETION_INCOMPLETE` (내부) → Job 재시도 |
| `reauth_grant` | `fk_reauth_grant_account` | `account_id` | `identity.account.id` | RESTRICT | RESTRICT | `ACCOUNT_DELETION_INCOMPLETE` (내부) → Job 재시도 |
| `reauth_grant` | `fk_reauth_grant_login_session` | `session_id` | `identity.login_session.id` | CASCADE (발급 Session 없이는 쓸 수 없는 값) | RESTRICT | `INTERNAL_ERROR` (하위 행의 부모 없음 — 결함) |
| `goal_change` | `fk_goal_change_daily_goal` | `daily_calorie_goal_id` | `profile.daily_calorie_goal.id` | CASCADE | RESTRICT | `INTERNAL_ERROR` (하위 행의 부모 없음 — 결함) |
| `meal_recording_draft` | `fk_draft_meal_photo` | `meal_photo_id` | `meal.meal_photo.id` | SET NULL (다른 Aggregate. 다시 촬영·정리로 사진 행이 지워져도 끝난 Draft는 의미 유지 — 지침서 10.3절 SET NULL 기준) | RESTRICT | `RESOURCE_NOT_FOUND` (없는 사진 지정) |
| `draft_food_item` | `fk_draft_item_draft` | `draft_id` | `meal.meal_recording_draft.id` | CASCADE | RESTRICT | `INTERNAL_ERROR` (하위 행의 부모 없음 — 결함) |
| `meal_photo` | `fk_meal_photo_meal_record` | `meal_record_id` | `meal.meal_record.id` | SET NULL (Meal Record 삭제 Transaction이 먼저 `DISCARD_PENDING`으로 바꾸고 삭제 — ABR-MEAL-015) | RESTRICT | `INTERNAL_ERROR` (하위 행의 부모 없음 — 결함) |
| `meal_record` | `fk_meal_record_meal_photo` | `meal_photo_id` | `meal.meal_photo.id` | RESTRICT (연결된 사진 행은 Meal Record보다 먼저 지울 수 없음 — 위반 `MEAL_PHOTO_IMMUTABLE` 내부) | RESTRICT | `MEAL_PHOTO_IMMUTABLE` (내부) → `INTERNAL_ERROR` |
| `food_item` | `fk_food_item_meal_record` | `meal_record_id` | `meal.meal_record.id` | CASCADE | RESTRICT | `INTERNAL_ERROR` (하위 행의 부모 없음 — 결함) |
| `correction_preview` | `fk_corr_preview_meal_record` | `meal_record_id` | `meal.meal_record.id` | CASCADE (대상 Meal Record 없이는 쓸 수 없는 결과. Meal Record 삭제 Transaction이 따로 지우지 않아도 된다) | RESTRICT | `INTERNAL_ERROR` (하위 행의 부모 없음 — 결함) |
| `preview_food_item` | `fk_preview_item_corr_preview` | `correction_preview_id` | `meal.correction_preview.id` | CASCADE | RESTRICT | `INTERNAL_ERROR` (하위 행의 부모 없음 — 결함) |
| `recognition_reservation` | `fk_recog_resv_recog_usage` | `account_id`, `usage_on` | `quota.daily_recognition_usage` (`account_id`, `usage_on`) — `uq_recog_usage_account_date` 참조 | CASCADE (같은 Aggregate AG-10 내부) | RESTRICT | `INTERNAL_ERROR` (일별 행 먼저 생성 — AP-QUO-001) |
| `recognition_reservation` | `fk_recog_resv_ai_call_usage` | `ai_call_usage_on` | `quota.daily_ai_call_usage.usage_on` — `uq_ai_call_usage_usage_on` 참조 | RESTRICT (다른 Aggregate. AI 사용 행은 1년, 예약은 2일 보관이므로 충돌 없음) | RESTRICT | `INTERNAL_ERROR` (AI 사용 행 먼저 생성 — AP-QUO-010) |

Schema를 넘는 참조(`account_id` 등)와 수명이 다른 참조(`source_draft_id`, `saved_meal_record_id`, Cleanup Task `account_id`·`storage_key`)는 FK가 없다 — 사유는 [README.md](README.md) 7절.

## 4. Application 보장 규칙 (Database Constraint로 표현하지 않는 것)

다른 행·다른 Table 조회, 설정값, 현재 시각, 상태 전이가 필요한 규칙은 CHECK로 만들지 않고 EBR / ABR이 보장한다 (지침서 11.3절).

| Rule | 내용 | 보장 위치 | Database 보조 수단 |
|---|---|---|---|
| BR-AUTH-012 | Email Link는 Email Login Account에만 | EBR-IDENTITY-007 ⑥, ABR-IDENTITY-007 | - |
| BR-AUTH-010 | Link 1회 사용·기한 | EBR-IDENTITY-007 | 조건부 UPDATE (`status='ISSUED' AND expires_at > now`) |
| BR-AUTH-011, 014 | 메일 발송·로그인 실패 제한 | EBR-IDENTITY-008, CF-12 | `rate_limit_counter` |
| BR-AUTH-017, SEC-SESS-003 | Session 만료·갱신 Rotation·재사용 감지 | EBR-IDENTITY-006 | 갱신 행 잠금 (`FOR UPDATE`) |
| BR-AUTH-020, WA-47 | 미인증 7일 정리 | ABR-IDENTITY-018 | `ix_account_status_created` |
| BR-USER-005 | 모든 Context 삭제 완료 후 Account 제거 | ABR-IDENTITY-016 | `account_deletion_step`, FK RESTRICT (Session·Link·Grant가 남으면 Account 삭제 실패) |
| BR-USER-006, 007 | 삭제 확정 중복·되돌리기 금지 (상태 전이) | EBR-IDENTITY-005 | Account 행 잠금 |
| BR-USER-003 | Goal 이력 1개 이상 | EBR-PROFILE-001 | Goal 생성과 첫 이력 같은 Transaction |
| BR-MEAL-004, 012 | Draft 사진 1장, Food Item 1 ~ 20개 | EBR-MEAL-006 ③ ④, EBR-MEAL-007 ④ | `ck_*_position` 1 ~ 20 |
| BR-MEAL-006, NFR-INTEG-004 | 합계 = Food Item 합 | EBR-MEAL-003 ① (합계는 Food Item과 같은 Transaction에서만 갱신) | `ck_meal_record_total_*` 범위 |
| BR-MEAL-008 (Direct Entry 1 ~ 50자) | Direct Entry 입력 이름 길이 | EBR-MEAL-002 ① | `ck_*_name_len` 1 ~ 200 (공통 상한) |
| BR-MEAL-014 (미래 + 5분) | 현재 시각 기준 상한 | EBR-MEAL-005 ② | 하한(2000-01-01)만 CHECK |
| BR-MEAL-016, WA-44 | `meal_on` = `meal_at`의 `meal_time_zone` 현지 날짜 | EBR-MEAL-005 ④ (세 값을 함께 저장) | - |
| BR-MEAL-017 | 같은 Draft 중복 저장 | ABR-MEAL-008 | `uq_meal_record_source_draft` (수렴) |
| BR-MEAL-018 | 사진은 `TEMPORARY`에서만 연결 | ABR-MEAL-008 (`attach_if_temporary`) | 조건부 UPDATE + `uq_meal_record_meal_photo`, `uq_meal_photo_meal_record` |
| BR-MEAL-019, 025, 026, 031 | Draft 상태 전이·Direct Entry 허용 상태 | EBR-MEAL-006 | Draft 행 잠금 |
| BR-MEAL-020 | 연결 후 사진 변경 금지 | EBR-MEAL-007 ② (API에 변경 필드 없음) | `fk_meal_record_meal_photo` RESTRICT |
| BR-MEAL-021 | version 비교 | ABR-MEAL-014, 015 | `version` 조건부 UPDATE·DELETE |
| BR-MEAL-027, 030 | 사용 수 + 예약 수 < Limit / Cap (설정값) | EBR-QUOTA-001, 002 | 한 문장 조건부 UPDATE (ADR-009) |
| BR-MEAL-028, WA-25 | 서비스 오류는 차감 안 함 | EBR-QUOTA-001 ② | 예약 `outcome` |
| BR-MEAL-029, WA-22, WA-49 | 하루 경계 (요청 시간대 / Asia/Seoul) | EBR-SHARED-003 | `usage_on`, `ai_call_usage_on` 저장 |
| BR-USER-009 | 재시도 상한 10회 (설정값) | CF-11, EBR-IDENTITY-010 ③ | `attempt_count` ≥ 0 |
| EBR-MEAL-009 | Preview 10분·1회·같은 조건 | ABR-MEAL-014 | 조건부 UPDATE (`consume`) |
| EBR-IDENTITY-009, 011, 012 | Grant·Ticket·State 1회·기한·결합 | ABR-IDENTITY-002, 015, 023, 024 | 조건부 UPDATE (`consume`) |
| SEC-AUTHZ-002 | 소유 범위 조회 | 모든 Repository (`account_id` 필수 인자) | `account_id` NOT NULL + Index 선두 Column |
| 보존 기간 하한 (Audit·Deletion Record 1년) | Application 계정이 먼저 지우지 못함 | 정리 함수 (Migration 계정 소유) | 권한 : INSERT·SELECT만 (data-classification.md 3절) |
