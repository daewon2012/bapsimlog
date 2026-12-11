# Access Patterns (UI / REST API / Job 조회 패턴과 지원 Index)

- 작성 : TASK-00000010 (2026-12-12)
- 지침서 12절. 출처 : ABR `Ports Required`의 Repository·Read Port Method ([dependencies.md](../features/dependencies.md) 2절), IA Gateway Data Mapping, CF(Job·Audit·Rate Limit), 운영 Script(security-controls.md CTRL-AUTHZ-007·008, monitoring-design.md)
- 모든 User 데이터 Access Pattern은 조건에 요청자 `account_id`를 포함한다 (SEC-AUTHZ-002). 다른 Account 행은 "없음"과 같게 처리한다 (`RESOURCE_NOT_FOUND` / `MEAL_RECORD_NOT_FOUND`).
- 예상 건수 근거 : 가입 User 1,000명, 동시 50명 (WA-34, NFR-SCALE-001), 활성 User 500명 × 하루 3건 가정 (data-architecture.md 7절) → Meal Record 연 약 55만 행, Food Item 약 3배. 정확한 User당 기록 수는 NFR-SCALE-002 TBD.
- 유형 : 단건 조회, 목록, 집계, 중복 확인, 생성, 수정, 삭제, 정리(Batch)

## 1. 목록·Paging 정책

| 항목 | 결정 |
|---|---|
| User 목록 API | 기능 설계에 Paging 목록 API가 없다. 하루 Meal Record 목록(API 35)은 하루 단위, 월간(API 36)은 한 달 단위로 **범위가 제한**되므로 Paging 없이 전체를 돌려준다 (한 달 수백 행 이하, data-architecture.md 6절). 정렬 키는 `meal_at ASC, id ASC` (유일·불변) |
| Batch(Job) 조회 | `limit`(기본 500, IA-MEAL-004) 묶음 반복. 정렬 키 = 조건 시각 + `id`. 동시 실행은 `FOR UPDATE SKIP LOCKED` |
| 운영 조회 (`ops audit-query`) | Cursor(Keyset) : `(occurred_at, id)` 오름차순, 기본 100행 |
| 낙관적 잠금 | `meal_record.version` : 수정(API 31) Body의 `version`, 삭제(API 32) Query `version`으로 `UPDATE/DELETE ... WHERE id = ? AND account_id = ? AND version = ?`, 0행이면 `MEAL_RECORD_CONFLICT` (BR-MEAL-021). ETag / If-Match Header는 쓰지 않는다 (api-catalog.md 기준). `meal_recording_draft.version`·`daily_calorie_goal.version`은 행 잠금(`FOR UPDATE`)으로 직렬화하고 version은 변경 검증용 |

## 2. identity

| ID | 출처 (Feature / Port Method) | 유형 | 조건 | 정렬 | Paging | 예상 건수 / 빈도 | Index |
|---|---|---|---|---|---|---|---|
| AP-ID-001 | ABR-IDENTITY-005 ~ 016, 025 / `AccountRepository.find_by_id` (+ Consent, Deletion Step) | 단건 | `id` | - | - | 1,000행 / 높음 | `pk_account`, `uq_acct_consent_doc_version`, `uq_acct_del_step_context` |
| AP-ID-002 | ABR-IDENTITY-001, 002, 023 / `find_by_login_method` | 단건 | `login_provider`, `provider_subject` | - | - | 중간 (SNS 로그인) | `uq_account_login_method` |
| AP-ID-003 | ABR-IDENTITY-003, 006, 007, 020 / `find_email_account_by_normalized_email` | 단건·중복 확인 | `email_normalized` | - | - | 중간 | `uq_account_email_normalized` |
| AP-ID-004 | ABR-IDENTITY-018 / `find_pending_verification_created_before(cutoff, limit)` | 정리 | `status = 'PENDING_VERIFICATION'`, `created_at < :cutoff` | `created_at`, `id` | limit | 수십 행 / 1시간 | `ix_account_status_created` |
| AP-ID-005 | ABR-IDENTITY-002, 003 / `add` (+ Consent, profile 기본 Goal 동기 Handler) | 생성 | - | - | - | 낮음 | `uq_account_login_method`, `uq_account_email_normalized` (동시 등록 수렴) |
| AP-ID-006 | ABR-IDENTITY-005, 008, 015, 025 / `save` | 수정 | `id` (+ Account Deletion 확정은 `FOR UPDATE` 행 잠금 — 두 기기 동시 확정, BR-USER-006) | - | - | 낮음 | `pk_account` |
| AP-ID-007 | ABR-IDENTITY-016, 018 / `remove` | 삭제 | `id` (Consent·Deletion Step CASCADE) | - | - | 낮음 | `pk_account` |
| AP-ID-008 | ABR-IDENTITY-016 / 완료 Context 기록·조회 (Account Aggregate 내부, OQ-DB-002) | 생성·목록 | `account_id` | - | - | Account Deletion당 3행 | `uq_acct_del_step_context` |
| AP-ID-010 | ABR-IDENTITY-010 (CF-04 모든 Bearer 요청) / `LoginSessionRepository.find_by_access_credential_hash` (Account 상태·Consent 함께) | 단건 | `access_hash` → `account.id` | - | - | 수천 행 / 매우 높음 (요청마다) | `uq_login_session_access_hash`, `pk_account` |
| AP-ID-011 | ABR-IDENTITY-011 / `find_by_refresh_credential_hash_for_update` (현재·직전 값) | 단건 (행 잠금) | `refresh_hash = :h OR previous_refresh_hash = :h` | - | - | 높음 (1시간마다 기기별) | `uq_login_session_refresh_hash`, `uq_login_session_prev_refresh` |
| AP-ID-012 | ABR-IDENTITY-008, 015 / `revoke_all_by_account`, 관리 명령 `revoke-sessions` (OQ-SECARCH-010) | 수정 (일괄) | `account_id`, `status <> 'REVOKED'` | - | - | Account당 수 행 / 낮음 | `ix_login_session_acct_status` |
| AP-ID-013 | ABR-IDENTITY-012, 016 / `find_by_id`, `add`, `save`, `delete_by_account` | 단건·생성·삭제 | `id` / `account_id` | - | - | 중간 | `pk_login_session`, `ix_login_session_acct_status` |
| AP-ID-014 | ABR-IDENTITY-019 / `delete_ended_before(cutoff, limit)` | 정리 | `ended_at < :cutoff` 또는 `renewable_until < :cutoff` (cutoff = now − 30일) | - | limit | 1시간 | `ix_login_session_ended_at`, `ix_login_session_renewable` |
| AP-ID-015 | ABR-IDENTITY-005, 008, 009 / `EmailLinkRepository.find_by_link_hash` | 단건 | `link_hash` | - | - | 낮음 | `uq_email_link_link_hash` |
| AP-ID-016 | ABR-IDENTITY-003, 004, 007 / `supersede_issued(account_id, purpose, now)` | 수정 (일괄) | `account_id`, `purpose`, `status = 'ISSUED'` | - | - | 낮음 | `ix_email_link_account_purpose` |
| AP-ID-017 | ABR-IDENTITY-005, 008 / `mark_used_if_issued(link_id, now)` | 조건부 수정 | `id`, `status = 'ISSUED'`, `expires_at > :now` (결과 행 수 → bool) | - | - | 낮음 | `pk_email_link` |
| AP-ID-018 | ABR-IDENTITY-016, 018 / `delete_by_account` | 삭제 | `account_id` | - | - | 낮음 | `ix_email_link_account_purpose` |
| AP-ID-019 | ABR-IDENTITY-019 / `delete_created_before(cutoff, limit)` | 정리 | `created_at < now − 8일` | - | limit | 1시간 | `ix_email_link_created_at` |
| AP-ID-020 | ABR-IDENTITY-014, 023 / `ReauthenticationGrantRepository.add` | 생성 | - | - | - | 낮음 | `pk_reauth_grant`, `uq_reauth_grant_grant_hash` |
| AP-ID-021 | ABR-IDENTITY-015, 024 / `consume(grant_hash, session_id, now)`, `consume_web(grant_hash, browser_binding_hash, now)` | 조건부 수정 | `grant_hash`, `used_at IS NULL`, `expires_at > :now`, 같은 `session_id` / `browser_binding_hash` (사용 시 `encrypted_unlink_value` NULL) | - | - | 낮음 | `uq_reauth_grant_grant_hash` |
| AP-ID-022 | ABR-IDENTITY-016 / `delete_by_account` | 삭제 | `account_id` | - | - | 낮음 | `ix_reauth_grant_account` |
| AP-ID-023 | ABR-IDENTITY-019 / `delete_expired_before(cutoff)` | 정리 | `expires_at < now − 1일` | - | - | 1시간 | `ix_reauth_grant_expires_at` |
| AP-ID-024 | ABR-IDENTITY-022, 023 / `WebSnsVerificationRepository.add`, `consume(state_hash, browser_binding_hash, now)` | 생성·조건부 수정 | `state_hash`, `used_at IS NULL`, `expires_at > :now`, `browser_binding_hash` | - | - | 낮음 | `uq_web_sns_verif_state_hash` |
| AP-ID-025 | ABR-IDENTITY-019 / `delete_expired_before` | 정리 | `expires_at < now − 1일` | - | - | 1시간 | `ix_web_sns_verif_expires_at` |
| AP-ID-026 | ABR-IDENTITY-001, 002 / `SnsRegistrationTicketRepository.add`, `consume(ticket_hash, now)` | 생성·조건부 수정 | `ticket_hash`, `used_at IS NULL`, `expires_at > :now` | - | - | 낮음 | `uq_sns_reg_ticket_hash` |
| AP-ID-027 | ABR-IDENTITY-019 / `delete_expired_before` | 정리 | `expires_at < now − 1일` | - | - | 1시간 | `ix_sns_reg_ticket_expires_at` |
| AP-ID-028 | ABR-IDENTITY-001, 014, 023 / `UsedSnsCredentialRepository.mark_used(provider, credential_id, expires_at)` | 중복 확인 + 생성 | `INSERT ... ON CONFLICT DO NOTHING` 결과 행 수 → bool | - | - | 중간 | `uq_used_sns_cred_provider_id` |
| AP-ID-029 | ABR-IDENTITY-019 / `delete_expired_before` | 정리 | `expires_at < now − 1일` | - | - | 1시간 | `ix_used_sns_cred_expires_at` |
| AP-ID-030 | IA-IDENTITY-006, 021 (W1 ~ W11) / Web Form Token 발급·사용 (Port 없음, OQ-DB-004) | 생성·조건부 수정 | `token_hash`, `purpose`, `target_hash`, `used_at IS NULL`, `expires_at > :now` | - | - | 낮음 | `uq_web_form_token_hash` |
| AP-ID-031 | ABR-IDENTITY-019 / Form Token 만료 정리 (OQ-DB-004) | 정리 | `expires_at < now − 1일` | - | - | 1시간 | `ix_web_form_token_expires_at` |
| AP-ID-032 | ABR-IDENTITY-016 / `IdentityCleanupTaskRepository.add` | 생성 | - | - | - | 낮음 | `pk_id_cleanup_task` |
| AP-ID-033 | ABR-IDENTITY-017 / `find_by_id`, `save` | 단건·수정 | `id` | - | - | 낮음 | `pk_id_cleanup_task` |
| AP-ID-034 | ABR-IDENTITY-017 / `find_needs_operator(limit)` | 목록 | `status = 'NEEDS_OPERATOR'` | `next_attempt_at`, `id` | limit | 수 행 | `ix_id_cleanup_task_status_next` |
| AP-ID-035 | 보존 정리 (Cleanup Task 완료 후 30일, Port 없음 → OQ-DB-003) | 정리 | `completed_at < now − 30일` | - | limit | 1일 | `ix_id_cleanup_task_completed` |
| AP-ID-036 | ABR-IDENTITY-015, 016, 020 / `AccountDeletionRecordRepository.add`, `exists_by_account_id` | 생성·중복 확인 | `account_id` (`ON CONFLICT DO NOTHING`) | - | - | 낮음 | `uq_acct_del_record_account` |
| AP-ID-037 | CF-09 보존 정리 / `identity.purge_expired_deletion_record()` | 정리 | `deleted_at < now − 365일` (함수 안 하한 고정) | - | - | 1일 | `ix_acct_del_record_deleted_at` |

## 3. profile · intake

| ID | 출처 (Feature / Port Method) | 유형 | 조건 | 정렬 | Paging | 예상 건수 / 빈도 | Index |
|---|---|---|---|---|---|---|---|
| AP-PRO-001 | ABR-PROFILE-001 / `DailyCalorieGoalRepository.find_by_account` (+ Goal Change) | 단건 | `account_id` | `effective_on` | - | Account당 1행 + 이력 수십 행 / 높음 (홈) | `uq_daily_goal_account`, `uq_goal_change_effective_on` |
| AP-PRO-002 | ABR-PROFILE-002, 003 / `find_by_account_for_update` | 단건 (행 잠금) | `account_id` | - | - | 낮음 | `uq_daily_goal_account` |
| AP-PRO-003 | ABR-PROFILE-002 ~ 004 / `add`, `save` (같은 날 Goal Change 교체) | 생성·수정 | `account_id` / (`daily_calorie_goal_id`, `effective_on`) | - | - | 낮음 | `uq_daily_goal_account`, `uq_goal_change_effective_on` |
| AP-PRO-004 | ABR-PROFILE-005 / `delete_by_account` | 삭제 | `account_id` (Goal Change CASCADE) | - | - | 낮음 | `uq_daily_goal_account` |
| AP-INT-001 | ABR-INTAKE-001 (API 35) / `MealIntakeReadPort.list_by_meal_date(account_id, meal_date)` (+ Food Item 요약 : 대표 이름, 수, 값 출처) | 목록 | `account_id`, `meal_on = :d` | `meal_at`, `id` ASC | 없음 (하루 범위) | 하루 수 건 / 높음 | `ix_meal_record_account_meal_on`, `uq_food_item_position` |
| AP-INT-002 | ABR-INTAKE-002 (API 36) / `list_by_meal_date_range(account_id, from, to)` | 목록·집계 | `account_id`, `meal_on BETWEEN :from AND :to` (최대 31일) | `meal_on`, `meal_at`, `id` | 없음 (월 범위) | 월 수백 행 / 중간, P95 ≤ 1초 (QA-002) | `ix_meal_record_account_meal_on`, `uq_food_item_position` |
| AP-INT-003 | ABR-INTAKE-001 / `GoalHistoryReadPort.goal_for_date(account_id, date)` | 단건 | Goal(`account_id`) → `effective_on <= :d` 최댓값 (없으면 최솟값) | `effective_on` DESC | - | 높음 | `uq_daily_goal_account`, `uq_goal_change_effective_on` |
| AP-INT-004 | ABR-INTAKE-002 / `goal_changes(account_id, until_date)` | 목록 | Goal(`account_id`), `effective_on <= :until` | `effective_on` | 없음 | 이력 수십 행 | `uq_goal_change_effective_on` |

## 4. meal

| ID | 출처 (Feature / Port Method) | 유형 | 조건 | 정렬 | Paging | 예상 건수 / 빈도 | Index |
|---|---|---|---|---|---|---|---|
| AP-MEAL-001 | ABR-MEAL-002 ~ 011 / `MealRecordingDraftRepository.find_by_id_and_account(_for_update)` (+ Draft Food Item) | 단건 (행 잠금) | `id`, `account_id` | `position` | - | 진행 중 수백 행 / 높음 | `pk_draft`, `uq_draft_item_position` |
| AP-MEAL-002 | ABR-MEAL-016 / `find_expired_unsaved(cutoff, limit)` | 정리 | `status NOT IN ('SAVED','DISCARDED')`, `expires_at < :now` | `expires_at`, `id` | limit 500 | 15분 | `ix_draft_status_expires` |
| AP-MEAL-003 | ABR-MEAL-018 / `delete_by_account` | 삭제 | `account_id` (Draft Food Item CASCADE) | - | - | 낮음 | `ix_draft_account` |
| AP-MEAL-004 | ABR-MEAL-016 보존 정리 : 끝난 Draft 행 삭제 (Port Method 없음 → OQ-DB-003) | 정리 | `status IN ('SAVED','DISCARDED')`, `expires_at < now − 18시간` | - | limit 500 | 15분 | `ix_draft_status_expires` |
| AP-MEAL-005 | ABR-MEAL-001 ~ 010 / `add`, `save` | 생성·수정 | `id` | - | - | 높음 | `pk_draft` |
| AP-MEAL-010 | ABR-MEAL-002, 013 / `MealPhotoRepository.find_by_id_and_account` | 단건 | `id`, `account_id` | - | - | 높음 (사진 표시) | `pk_meal_photo` |
| AP-MEAL-011 | ABR-MEAL-001, 002, 008 ~ 010, 015, 016 / `add`, `attach_if_temporary(photo_id, record_id)`, `mark_discard_pending`, `remove` | 생성·조건부 수정·삭제 | `id` (+ `status = 'TEMPORARY'`, 결과 행 수 → bool) | - | - | 높음 | `pk_meal_photo` |
| AP-MEAL-012 | ABR-MEAL-012, 013 / 사진 ↔ Meal Record 연결 확인 | 단건 | `meal_photo_id` / `meal_record_id` | - | - | 중간 | `uq_meal_record_meal_photo`, `uq_meal_photo_meal_record` |
| AP-MEAL-013 | ABR-MEAL-016 / `claim_for_cleanup(cutoff, limit)` (`FOR UPDATE SKIP LOCKED`) | 정리 | (`status = 'TEMPORARY'` AND `uploaded_at < now − 6시간`) OR `status = 'DISCARD_PENDING'` | `uploaded_at`, `id` | limit 500 | 15분 | `ix_meal_photo_status_uploaded` |
| AP-MEAL-014 | ABR-MEAL-018 / `list_storage_keys_by_account` | 목록 | `account_id` | - | 전체 (Account Deletion) | Account당 수백 ~ 수천 | `ix_meal_photo_account_uploaded` |
| AP-MEAL-015 | ABR-MEAL-017 / `exists_by_storage_keys(keys)` | 중복 확인 | `storage_key IN (...)` | - | 묶음 | 1일 | `uq_meal_photo_storage_key` |
| AP-MEAL-016 | ABR-MEAL-001, 002 (RL-08) / 업로드 수 확인 | 집계 | `account_id`, `uploaded_at >= now − 10분` / `status = 'TEMPORARY'` 수 ≤ 5 | - | - | 업로드마다 | `ix_meal_photo_account_uploaded` |
| AP-MEAL-020 | ABR-MEAL-012, 014 / `MealRecordRepository.find_by_id_and_account` (+ Food Item) | 단건 | `id`, `account_id` | `position` | - | 높음 | `pk_meal_record`, `uq_food_item_position` |
| AP-MEAL-021 | ABR-MEAL-008, 009 / `find_by_source_draft(draft_id)` (중복 저장 수렴) | 단건 | `source_draft_id` | - | - | 중간 | `uq_meal_record_source_draft` |
| AP-MEAL-022 | ABR-MEAL-014 / `update_if_version(record, expected_version)` (Food Item 목록 교체) | 조건부 수정 | `id`, `account_id`, `version = :v` | - | - | 낮음 | `pk_meal_record` |
| AP-MEAL-023 | ABR-MEAL-015 / `delete_if_version(record_id, account_id, expected_version)` | 조건부 삭제 | `id`, `account_id`, `version = :v` (Food Item CASCADE, Preview CASCADE, 사진 `DISCARD_PENDING` 선행) | - | - | 낮음 | `pk_meal_record` |
| AP-MEAL-024 | ABR-MEAL-018 / `delete_by_account` | 삭제 | `account_id` | - | 묶음 | Account Deletion | `ix_meal_record_account_meal_on` |
| AP-MEAL-025 | ABR-MEAL-008, 009 / `add` | 생성 | - | - | - | 하루 약 1,500건 | `uq_meal_record_source_draft`, `uq_meal_record_meal_photo` |
| AP-MEAL-030 | ABR-MEAL-019 / `MealRecordCorrectionPreviewRepository.find_by_idempotency_key(account_id, key)`, `add` | 단건·생성 | `account_id`, `idempotency_key` | - | - | 낮음 | `uq_corr_preview_idem_key` |
| AP-MEAL-031 | ABR-MEAL-014 / `consume(preview_id, account_id, record_id, base_version, changes_fingerprint)` (+ Preview Food Item) | 조건부 수정 | `id`, `account_id`, `meal_record_id`, `base_version`, `changes_fingerprint`, `status = 'ISSUED'`, `expires_at > :now` | `position` | - | 낮음 | `pk_corr_preview`, `uq_preview_item_position` |
| AP-MEAL-032 | ABR-MEAL-016 / `delete_expired_before(cutoff, limit)` | 정리 | `expires_at < :now` (사용·만료) | - | limit 500 | 15분 | `ix_corr_preview_expires_at` |
| AP-MEAL-033 | ABR-MEAL-018 / `delete_by_account` | 삭제 | `account_id` | - | - | 낮음 | `uq_corr_preview_idem_key` |
| AP-MEAL-040 | ABR-MEAL-016 / `MealCleanupTaskRepository.add`, `find_by_id`, `save`; 운영 `NEEDS_OPERATOR` 목록 | 생성·단건·목록 | `id` / `status` | `next_attempt_at`, `id` | limit | 수 행 | `pk_meal_cleanup`, `ix_meal_cleanup_status_next` |
| AP-MEAL-041 | ABR-MEAL-018 / `count_pending_by_account(account_id)` | 집계 | `account_id`, `status = 'PENDING'` | - | - | Account Deletion | `ix_meal_cleanup_account_status` |
| AP-MEAL-042 | 보존 정리 (완료 후 30일, Port 없음 → OQ-DB-003) | 정리 | `completed_at < now − 30일` | - | limit | 1일 | `ix_meal_cleanup_completed_at` |

## 5. quota

| ID | 출처 (Feature / Port Method) | 유형 | 조건 | 정렬 | Paging | 예상 건수 / 빈도 | Index |
|---|---|---|---|---|---|---|---|
| AP-QUO-001 | ABR-QUOTA-001 / `RecognitionUsageRepository.try_reserve(account_id, local_date, limit, idempotency_key, expires_at)` | 생성 + 조건부 수정 | `INSERT (account_id, usage_on) ON CONFLICT DO NOTHING` → `UPDATE ... SET reserved_count = reserved_count + 1 WHERE account_id = ? AND usage_on = ? AND used_count + reserved_count < :limit RETURNING` → 예약 INSERT | - | - | AI 요청마다 (하루 ≤ 30 × User) | `uq_recog_usage_account_date` |
| AP-QUO-002 | ABR-QUOTA-001 / `find_reservation_by_key(account_id, idempotency_key)` | 단건 | `account_id`, `idempotency_key` | - | - | AI 요청마다 | `uq_recog_resv_idem_key` |
| AP-QUO-003 | ABR-QUOTA-003 (API 34), `QuotaPort.status` / `get_usage(account_id, local_date)` | 단건 | `account_id`, `usage_on` | - | - | 높음 (홈·기록 시작) | `uq_recog_usage_account_date` |
| AP-QUO-004 | ABR-QUOTA-004 / `release_expired(now, limit)` (`FOR UPDATE SKIP LOCKED`) | 정리 | `status = 'RESERVED'`, `expires_at < :now` | `expires_at` | limit | 1분 | `ix_recog_resv_status_expires` |
| AP-QUO-005 | ABR-QUOTA-005 / `delete_by_account` | 삭제 | `account_id` (예약은 CASCADE 또는 먼저 삭제) | - | - | 낮음 | `uq_recog_usage_account_date`, `uq_recog_resv_idem_key` |
| AP-QUO-006 | 보존 정리 (90일, Port 없음 → OQ-DB-003) | 정리 | `usage_on < today − 90일` | - | limit | 1일 | `ix_recog_usage_usage_on` |
| AP-QUO-007 | 보존 정리 (끝난 예약 2일, Port 없음 → OQ-DB-003) | 정리 | `settled_at < now − 2일` | - | limit | 1일 | `ix_recog_resv_settled_at` |
| AP-QUO-008 | ABR-QUOTA-002 / `settle(reservation_id, outcome)` | 조건부 수정 | `id`, `status = 'RESERVED'` → 일별 행 `used+1, reserved-1` 또는 `reserved-1` | - | - | AI 요청마다 | `pk_recog_resv`, `uq_recog_usage_account_date` |
| AP-QUO-010 | ABR-QUOTA-001 / `AiCallUsageRepository.try_reserve(date, cap, reservation_id)` | 생성 + 조건부 수정 | `usage_on` (`ON CONFLICT DO NOTHING` → cap > 0이면 `used + reserved < :cap` 조건) | - | - | AI 요청마다 (전체 1행 경합) | `uq_ai_call_usage_usage_on` |
| AP-QUO-011 | ABR-QUOTA-003 / `get_usage(date)` | 단건 | `usage_on` | - | - | 높음 | `uq_ai_call_usage_usage_on` |
| AP-QUO-012 | ABR-QUOTA-002, 004 / `settle`, `release_expired` (예약 행의 `ai_call_usage_on`으로 대상 날짜 결정) | 조건부 수정 | 예약 `id` / `status = 'RESERVED'`, `expires_at < :now` | - | - | AI 요청마다 / 1분 | `ix_recog_resv_status_expires`, `ix_recog_resv_ai_call_usage_on` |
| AP-QUO-013 | 보존 정리 (1년, Port 없음 → OQ-DB-003) | 정리 | `usage_on < today − 366일` | - | - | 1일 | `uq_ai_call_usage_usage_on` |

## 6. platform (CF)

| ID | 출처 (Feature / Port Method) | 유형 | 조건 | 정렬 | Paging | 예상 건수 / 빈도 | Index |
|---|---|---|---|---|---|---|---|
| AP-PLT-001 | CF-11 / `JobQueue.enqueue`, `EventPublisher` 비동기 Handler 기록 | 생성 | - | - | - | 하루 수천 | `pk_bg_job` |
| AP-PLT-002 | CF-11 worker / 실행 대상 가져오기 (`FOR UPDATE SKIP LOCKED`), 결과 반영 | 목록 (잠금) | (`status = 'PENDING'` AND `next_attempt_at <= :now`) OR (`status = 'RUNNING'` AND `locked_until < :now`) | `next_attempt_at`, `id` | limit | 5초 Polling | `ix_bg_job_status_next` |
| AP-PLT-003 | CF-11 보존 정리 | 정리 | `status = 'DONE'` AND `completed_at < now − 7일` / `status = 'EXHAUSTED'` AND `completed_at < now − 30일` | - | limit | 1일 | `ix_bg_job_completed_at` |
| AP-PLT-010 | CF-09 / `AuditRecorder.record` | 생성 | - | - | - | 하루 수천 (로그인·갱신 제외 시 수백) | `pk_audit_record` |
| AP-PLT-011 | CF-09 / `platform.purge_expired_audit()` | 정리 | `occurred_at < now − 365일` (함수 안 하한 고정) | - | - | 1일 | `ix_audit_record_occurred_at` |
| AP-PLT-012 | 운영 `ops security-report` (MON, 15분) | 집계 | `occurred_at >= now − 창`, `event_id` 그룹 | - | - | 15분 | `ix_audit_record_occurred_at`, `ix_audit_record_event_time` |
| AP-PLT-020 | CF-12 / `RateLimitPort.check` | 단건 | `rule_code`, `subject_hash`, `window_started_at = :현재 창`, `expires_at > :now` | - | - | 인증 전 요청마다 | `uq_rate_limit_rule_subject` |
| AP-PLT-021 | CF-12 / `RateLimitPort.hit` / 성공 시 초기화 | 생성 + 수정·삭제 | `INSERT ... ON CONFLICT (rule_code, subject_hash, window_started_at) DO UPDATE SET attempt_count = attempt_count + 1` | - | - | 같음 | `uq_rate_limit_rule_subject` |
| AP-PLT-022 | CF-12 보존 정리 | 정리 | `expires_at < :now` | - | limit | 1일 | `ix_rate_limit_expires_at` |

## 7. 운영 (Operator Script · 관리 명령, 계정 `ops_readonly` 또는 backend 관리 명령)

| ID | 출처 | 유형 | 조건 | 정렬 | Paging | 빈도 | Index |
|---|---|---|---|---|---|---|---|
| AP-OPS-001 | `ops audit-query` (monitoring-design.md 2절) | 목록 | 기간 `occurred_at`, 선택 `event_id` / `actor_id` | `occurred_at`, `id` | Cursor 100행 | 수시 | `ix_audit_record_occurred_at`, `ix_audit_record_event_time`, `ix_audit_record_actor_time` |
| AP-OPS-002 | `ops security-report` 경보 (MON-01 ~ 16) | 집계 | `event_id`, `occurred_at >= now − 15분` | - | - | 15분 | `ix_audit_record_event_time` |
| AP-OPS-003 | `ops cleanup-tasks` (CTRL-AUTHZ-008) | 목록 | `status = 'NEEDS_OPERATOR'` (identity·meal Task, Provider·Task ID만 출력) | `next_attempt_at`, `id` | 전체 | 수시 | `ix_id_cleanup_task_status_next`, `ix_meal_cleanup_status_next` |
| AP-OPS-004 | 상세 Health (`python -m bapsimlog.main.health --detail`, NFR-OBS-004) | 집계 | `background_job.status = 'EXHAUSTED'` 수, `PENDING` 지연 수 | - | - | 수시 | `ix_bg_job_status_next` |
| AP-OPS-005 | Backup 복원 후 재삭제 (CTRL-DATA-009, WA-40) | 목록 + 존재 확인 | `account_deletion_record` 전체 → `account.id` 존재 여부 | `deleted_at` | 묶음 | 복원 시 | `uq_acct_del_record_account`, `pk_account` |
| AP-OPS-006 | 관리 명령 `revoke-sessions` (OQ-SECARCH-010, CTRL-AUTH-005) | 수정 (일괄) | `account_id` 또는 전체 `status <> 'REVOKED'` | - | 묶음 | 긴급 시 | `ix_login_session_acct_status` |

## 8. mobile

mobile은 Server 데이터를 기기에 저장하지 않는다 (Credential만 OS 보안 저장소, WA-05, WA-24). 따라서 mobile Port(`AuthApiPort`, `MealApiPort` 등)는 위 backend Access Pattern을 API로 사용하며 별도 Database Access Pattern이 없다.
