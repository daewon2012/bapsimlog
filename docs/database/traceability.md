# Traceability

- 작성 : TASK-00000010 (2026-12-12)
- 지침서 18절. Domain ↔ Table, Rule ↔ Constraint, Port Method ↔ Access Pattern ↔ Index, 보안 결정 ↔ 구현을 연결한다.

## 1. Domain 요소 → Table

| Domain 요소 | 종류 | Table (Schema) | 비고 |
|---|---|---|---|
| AG-01 Account | Aggregate Root | `account` (identity) | Login Method(V-01)·Email Address(V-02)·Password Credential(V-03) Column으로 펼침 |
| Consent (V-04) | VO 컬렉션 | `account_consent` | 하위 Table, CASCADE |
| Account Deletion 진행 (ABR-IDENTITY-016) | Aggregate 내부 기록 | `account_deletion_step` | OQ-DB-002 |
| AG-02 Login Session | Aggregate Root | `login_session` | |
| AG-03 Email Link | Aggregate Root | `email_link` | |
| AG-04 Account Deletion Record | Aggregate Root | `account_deletion_record` | Account ID·삭제 일시만 |
| AG-05 Daily Calorie Goal | Aggregate Root | `daily_calorie_goal` (profile) | Calorie Goal Value(V-05) Column |
| Goal Change (V-06) | VO 컬렉션 | `goal_change` | 하위 Table, CASCADE |
| AG-06 Meal Recording Draft | Aggregate Root | `meal_recording_draft` (meal) | Entry Method(V-13)·Meal DateTime(V-16) Column |
| Recognition Result (V-15) / Food Item Value (V-14) | VO / VO 컬렉션 | `draft_food_item` (+ Draft `recognized_at`, 합계는 계산) | |
| AG-07 Meal Photo | Aggregate Root | `meal_photo` | Photo Attributes(V-19) Column (`byte_size`, `width_px`, `height_px`) |
| AG-08 Meal Record | Aggregate Root | `meal_record` | Meal Date(V-18), Nutrition(V-09) 합계 Column |
| Food Item | 내부 Entity | `food_item` | CASCADE |
| Nutrition·Calorie·Macro·Food Name·Food Quantity·Value Source (V-07 ~ V-12) | VO | `food_item`·`draft_food_item`·`preview_food_item` Column | 소수 1자리 |
| AG-09 Cleanup Task | Aggregate Root | `identity_cleanup_task` (`SNS_UNLINK`), `meal_cleanup_task` (`MEAL_PHOTO_REMOVAL`) | Module 소유에 따라 분리 (IA-IDENTITY-013, IA-MEAL-011). kind `ACCOUNT_DATA_REMOVAL`은 `background_job.status = 'EXHAUSTED'` + AUDIT-USER-003으로 나타낸다 (CF-11) |
| AG-10 Daily Recognition Usage | Aggregate Root | `daily_recognition_usage` (quota) | |
| Recognition 예약 (GLOSSARY) | Aggregate 내부 | `recognition_reservation` | Idempotency Key 저장 (OQ-FEAT-006) |
| AG-11 Daily AI Call Usage | Aggregate Root | `daily_ai_call_usage` | |
| Recognition Limit (V-20), Daily AI Call Cap (V-21) | VO (설정값) | Table 없음 | env 설정 (`RECOGNITION_DAILY_LIMIT`, `AI_DAILY_CALL_CAP`) |
| User Time Zone (V-17) | VO | `meal_time_zone` Column, `usage_on`·`effective_on` 계산 입력 | 요청마다 `X-Time-Zone` |
| Correction Preview (GLOSSARY, EBR-MEAL-009) | 기능 설계 개념 | `correction_preview`, `preview_food_item` | |
| Reauthentication Grant, Web SNS State, SNS 가입 Ticket, SNS Credential 사용 기록, Web Form Token | 기능·보안 설계 개념 | `reauth_grant`, `web_sns_verification`, `sns_registration_ticket`, `used_sns_credential`, `web_form_token` | Form Token은 OQ-DB-004 |
| Background Job, Audit 기록, Rate Limit 카운터 | 공통 기반 (CF-09, 11, 12) | `background_job`, `audit_record`, `rate_limit_counter` (platform) | |
| AG-12 Release Package, Verification Record, AG-13 Deployment Run | Aggregate (BC-06) | **Database 밖** : 개발 PC `src/dist/`, Host 배포 기록·잠금 파일 | `PackageStore`, `DeploymentLog` Port (features/abr/ops.md) |
| Daily Intake, Goal Comparison, Monthly Eating Habit, Macro Ratio, Meal Time Slot, Year Month (V-22 ~ V-27) | 계산 결과 VO | Table 없음 | AP-INT-001 ~ 004로 조회 시 계산 (NFR-INTEG-001) |
| Release Version, Integrity Value, Host Role, App Version (V-28 ~ V-31) | VO | Table 없음 (BC-06 파일, App 버전은 Header·Audit `app_version`) | |

결과 : Database에 저장하는 Aggregate 11개(AG-01 ~ 11)와 내부 Entity·VO 컬렉션이 모두 Table에 매핑되었다. 저장하지 않는 것(AG-12·13, 계산 VO, 설정 VO)은 사유를 적었다.

## 2. Business Rule → Constraint / Application 보장

| Rule | EBR | Constraint | Application 보장 (constraints.md 4절) |
|---|---|---|---|
| BR-AUTH-001 (OS별 Login Method) | EBR-IDENTITY-001 ① | `ck_account_login_provider`, `ck_sns_reg_ticket_provider` | OS별 노출 |
| BR-AUTH-002 (SNS 결과 판정) | EBR-IDENTITY-002 | `ck_account_subject_length`, `uq_used_sns_cred_provider_id` | 서명·iss·aud·exp·nonce |
| BR-AUTH-003 (Login Method당 Account 1개) | EBR-IDENTITY-001 ③ | `uq_account_login_method` | |
| BR-AUTH-004 (Account당 Login Method 1개) | EBR-IDENTITY-001 ② | `ck_account_login_method` | |
| BR-AUTH-005 (Email 유일) | EBR-IDENTITY-003 ② | `uq_account_email_normalized` | |
| BR-AUTH-006 (Email 형식) | EBR-IDENTITY-003 ① | `ck_account_email_length` | 형식 검사 |
| BR-AUTH-007 (비밀번호 규칙) | EBR-IDENTITY-003 ③ | - (원문 저장 안 함) | ○ |
| BR-AUTH-008 (필수 동의) | EBR-IDENTITY-004 | `ck_acct_consent_doc_type`, `ck_acct_consent_version_len` | 필수 문서 모두 |
| BR-AUTH-009 (미인증 로그인 불가) | EBR-IDENTITY-005 ② | `ck_account_verified`, `ck_account_pending_email` | |
| BR-AUTH-010 (Link 1회·기한) | EBR-IDENTITY-007 | `ck_email_link_used`, `ck_email_link_expiry` | 조건부 UPDATE |
| BR-AUTH-011, 014 (제한) | EBR-IDENTITY-008 | `uq_rate_limit_rule_subject` | ○ |
| BR-AUTH-012 (Link 대상) | EBR-IDENTITY-007 ⑥ | - | ○ |
| BR-AUTH-016 (소유 판정) | EBR-SHARED-001 ③ | `account_id` NOT NULL (모든 User 데이터 Table) | 조회 조건 |
| BR-AUTH-017, 018 (Session 만료·기기별) | EBR-IDENTITY-006 | `ck_login_session_status`, `ck_login_session_revoked`, `ck_login_session_period`, `uq_login_session_*` | Rotation |
| BR-AUTH-019, BR-USER-004, 006, 007 (삭제 상태) | EBR-IDENTITY-005 ⑤ ⑥ | `ck_account_status`, `ck_account_deleting` | 상태 전이·행 잠금 |
| BR-AUTH-020 (미인증 정리) | EBR-IDENTITY-005 ⑦ | - | `ix_account_status_created` |
| BR-USER-001, 002 (Goal 범위·기본값) | EBR-PROFILE-001 ① ② | `ck_daily_goal_kcal`, `ck_goal_change_kcal`, DEFAULT 2000 | |
| BR-USER-003 (적용 날짜 이력) | EBR-PROFILE-001 ③ ④ | `uq_goal_change_effective_on` | 이력 1개 이상 |
| BR-USER-005 (제거 조건) | EBR-IDENTITY-005 ⑧ | `uq_acct_del_step_context`, FK RESTRICT (`fk_login_session_account` 등) | ○ |
| BR-USER-008, 009 (Cleanup Task) | EBR-IDENTITY-010, EBR-MEAL-008 | `ck_id_cleanup_task_*`, `ck_meal_cleanup_*` | 상한 설정값 |
| BR-USER-010 (Deletion Record ID·일시만) | EBR-IDENTITY-010 ① | `account_deletion_record` Column 3개, `uq_acct_del_record_account` | |
| BR-MEAL-001 ~ 003 (사진 형식·크기·손상) | EBR-MEAL-001 ① | `ck_meal_photo_byte_size`, `ck_meal_photo_dimension` | Magic Byte·Decode |
| BR-MEAL-004 (사진 1장) | EBR-MEAL-006 ③ | `uq_meal_photo_meal_record` | Draft 사진 교체 |
| BR-MEAL-005 (결과 정상성) | EBR-MEAL-004 | `ck_*_ai_values` | Food Item ≤ 20 |
| BR-MEAL-006 (합계) | EBR-MEAL-003 ① | `ck_meal_record_total_*`, `ck_corr_preview_total` | ○ |
| BR-MEAL-007 (값 출처) | EBR-MEAL-002 ⑤ | `ck_*_value_source` | |
| BR-MEAL-008 ~ 011 (이름·양·Calorie·Macro) | EBR-MEAL-002, EBR-SHARED-002 | `ck_*_name_len`, `ck_*_quantity`, `ck_*_calorie`, `ck_*_macro` (draft·food·preview) | Direct Entry 이름 50자 |
| BR-MEAL-012 (Food Item 1개 이상) | EBR-MEAL-006 ④ | `ck_*_position` (≤ 20) | ○ |
| BR-MEAL-013 ~ 016 (식사 일시·Meal Date) | EBR-MEAL-005 | `ck_draft_meal_at`, `ck_meal_record_meal_at`, `ck_*_time_zone_len` | 미래 + 5분, `meal_on` 계산 |
| BR-MEAL-017 (중복 저장) | EBR-MEAL-006 ⑦, EBR-MEAL-007 ① | `uq_meal_record_source_draft`, `ck_draft_saved` | |
| BR-MEAL-018 (사진 연결 1개) | EBR-MEAL-001 ③ | `uq_meal_record_meal_photo`, `uq_meal_photo_meal_record`, `ck_meal_photo_attached` | 조건부 UPDATE |
| BR-MEAL-019 (Draft 만료) | EBR-MEAL-006 ⑧ | `ck_draft_expiry` | ○ |
| BR-MEAL-020 (사진 불변) | EBR-MEAL-007 ② | `fk_meal_record_meal_photo` RESTRICT | ○ |
| BR-MEAL-021 (version) | EBR-MEAL-007 ③ | `ck_meal_record_version` | 조건부 UPDATE·DELETE |
| BR-MEAL-022, 023 (삭제·사진 삭제) | EBR-MEAL-007 ⑤ | `fk_food_item_meal_record` CASCADE, `fk_meal_photo_meal_record` SET NULL | 정리 Job |
| BR-MEAL-024 (재계산) | EBR-MEAL-003 | `ck_preview_item_ai_values` | ○ |
| BR-MEAL-025, 026, 031 (Direct Entry·장애) | EBR-MEAL-006 ⑥ | `ck_draft_status`, `ck_draft_failure_kind` | ○ |
| BR-MEAL-027 ~ 030 (Limit·Cap·하루 경계) | EBR-QUOTA-001, 002, EBR-SHARED-003 | `uq_recog_usage_account_date`, `uq_ai_call_usage_usage_on`, `ck_recog_usage_counts`, `ck_ai_call_usage_counts`, `uq_recog_resv_idem_key`, `ck_recog_resv_*` | 조건부 UPDATE (ADR-009) |
| EBR-MEAL-009 (Correction Preview) | - | `uq_corr_preview_idem_key`, `ck_corr_preview_*` | consume 조건 |
| EBR-IDENTITY-009, 011, 012 (Grant·Ticket·State) | - | `ck_reauth_grant_*`, `uq_*_hash` | consume 조건 |
| EBR-IDENTITY-013 (재동의) | - | `uq_acct_consent_doc_version`, `ck_acct_consent_kind` | 기준 버전 비교 |

`ck_*` 표기는 같은 규칙의 Constraint가 여러 Table(draft·food·preview)에 있음을 뜻한다. 전체 이름은 [constraints.md](constraints.md).

## 3. Port Method → Access Pattern → Table

| Port (IA Gateway) | Method | Access Pattern | Table |
|---|---|---|---|
| `AccountRepository` (IA-IDENTITY-008) | `find_by_id` / `find_by_login_method` / `find_email_account_by_normalized_email` / `find_pending_verification_created_before` / `add` / `save` / `remove` | AP-ID-001 / 002 / 003 / 004 / 005 / 006 / 007 (+ 008 진행 기록) | `account`, `account_consent`, `account_deletion_step` |
| `LoginSessionRepository` (IA-IDENTITY-009) | `find_by_access_credential_hash` / `find_by_refresh_credential_hash_for_update` / `find_by_id`·`add`·`save`·`delete_by_account` / `revoke_all_by_account` / `delete_ended_before` | AP-ID-010 / 011 / 013 / 012 / 014 | `login_session`, `account` |
| `EmailLinkRepository` (IA-IDENTITY-010) | `find_by_link_hash` / `supersede_issued` / `mark_used_if_issued` / `add` / `delete_by_account` / `delete_created_before` | AP-ID-015 / 016 / 017 / 017 / 018 / 019 | `email_link` |
| `AccountDeletionRecordRepository` (IA-IDENTITY-011) | `add`, `exists_by_account_id` | AP-ID-036 (+ 정리 037) | `account_deletion_record` |
| `ReauthenticationGrantRepository` (IA-IDENTITY-012) | `add` / `consume`·`consume_web` / `delete_by_account` / `delete_expired_before` | AP-ID-020 / 021 / 022 / 023 | `reauth_grant` |
| `WebSnsVerificationRepository` (IA-IDENTITY-022) | `add`·`consume` / `delete_expired_before` | AP-ID-024 / 025 | `web_sns_verification` |
| `SnsRegistrationTicketRepository` (IA-IDENTITY-015) | `add`·`consume` / `delete_expired_before` | AP-ID-026 / 027 | `sns_registration_ticket` |
| `UsedSnsCredentialRepository` (IA-IDENTITY-015) | `mark_used` / `delete_expired_before` | AP-ID-028 / 029 | `used_sns_credential` |
| `IdentityCleanupTaskRepository` (IA-IDENTITY-013) | `add` / `find_by_id`·`save` / `find_needs_operator` | AP-ID-032 / 033 / 034 (+ 정리 035) | `identity_cleanup_task` |
| (Port 없음, OQ-DB-004) Web Form Token | 발급·사용·정리 | AP-ID-030, 031 | `web_form_token` |
| `DailyCalorieGoalRepository` (IA-PROFILE-003) | `find_by_account` / `find_by_account_for_update` / `add`·`save` / `delete_by_account` | AP-PRO-001 / 002 / 003 / 004 | `daily_calorie_goal`, `goal_change` |
| `MealIntakeReadPort` (IA-INTAKE-003) | `list_by_meal_date` / `list_by_meal_date_range` | AP-INT-001 / 002 | `meal_record`, `food_item` (읽기 전용) |
| `GoalHistoryReadPort` (IA-INTAKE-004) | `goal_for_date` / `goal_changes` | AP-INT-003 / 004 | `daily_calorie_goal`, `goal_change` (읽기 전용) |
| `MealRecordingDraftRepository` (IA-MEAL-005) | `find_by_id_and_account(_for_update)` / `add`·`save` / `find_expired_unsaved` / `delete_by_account` | AP-MEAL-001 / 005 / 002 / 003 (+ 정리 004) | `meal_recording_draft`, `draft_food_item` |
| `MealRecordRepository` (IA-MEAL-006) | `find_by_id_and_account` / `find_by_source_draft` / `add` / `update_if_version` / `delete_if_version` / `delete_by_account` | AP-MEAL-020 / 021 / 025 / 022 / 023 / 024 | `meal_record`, `food_item` |
| `MealPhotoRepository` (IA-MEAL-007) | `find_by_id_and_account` / `add`·`attach_if_temporary`·`mark_discard_pending`·`remove` / `claim_for_cleanup` / `list_storage_keys_by_account` / `exists_by_storage_keys` | AP-MEAL-010 / 011 / 013 / 014 / 015 (+ 012, 016) | `meal_photo` |
| `MealCleanupTaskRepository` (IA-MEAL-011) | `add`·`find_by_id`·`save` / `count_pending_by_account` | AP-MEAL-040 / 041 (+ 정리 042) | `meal_cleanup_task` |
| `MealRecordCorrectionPreviewRepository` (IA-MEAL-013) | `add`·`find_by_idempotency_key` / `consume` / `delete_expired_before` / `delete_by_account` | AP-MEAL-030 / 031 / 032 / 033 | `correction_preview`, `preview_food_item` |
| `MealPhotoStoragePort` (IA-MEAL-008) | 파일 | - (Database 밖, 저장 Key는 `meal_photo.storage_key`) | - |
| `QuotaPort` (IA-QUOTA-001) | `status` / `reserve` / `settle` | AP-QUO-003·011 / 001·002·010 / 008·012 | quota 3개 Table |
| `RecognitionUsageRepository` (IA-QUOTA-004) | `find_reservation_by_key` / `try_reserve` / `settle` / `get_usage` / `release_expired` / `delete_by_account` | AP-QUO-002 / 001 / 008 / 003 / 004 / 005 (+ 정리 006, 007) | `daily_recognition_usage`, `recognition_reservation` |
| `AiCallUsageRepository` (IA-QUOTA-005) | `try_reserve` / `settle` / `get_usage` / `release_expired` | AP-QUO-010 / 012 / 011 / 012 (+ 정리 013) | `daily_ai_call_usage`, `recognition_reservation` |
| `JobQueue`, `EventPublisher` (CF-11) | 기록 / worker 가져오기 / 정리 | AP-PLT-001 / 002 / 003 | `background_job` |
| `AuditRecorder` (CF-09) | 기록 / 정리 | AP-PLT-010 / 011 (+ 운영 012, OPS-001·002) | `audit_record` |
| `RateLimitPort` (CF-12) | 확인 / 증가·초기화 / 정리 | AP-PLT-020 / 021 / 022 | `rate_limit_counter` |
| `UnitOfWork`, `Clock`, `IdGenerator` (CF-06, 07) | Transaction·시각·ID | 모든 AP | - |
| 외부 Port (`SnsTokenVerifierPort`, `SnsAccountUnlinkPort`, `SnsAuthorizationCodePort`, `MailSenderPort`, `PasswordHasherPort`, `PasswordDenyListPort`, `CredentialGeneratorPort`, `ConsentDocumentCatalogPort`, `ImageProcessorPort`, `FoodRecognitionPort`, `ExternalCallRecorder`, `AppLogger`) | - | Database 사용 없음 | - |
| ops Port (`PackageStore`, `ImageBuilder`, `AppDistribution`, `HostAccess`, `DeploymentLog`) | - | Database 사용 없음 (파일) | - |
| mobile Port 전부 | - | Database 없음 (access-patterns.md 8절) | - |

결과 : backend의 모든 Repository·Read Port Method(dependencies.md 2절)가 Access Pattern과 Table에 매핑되었다. 생성·단건 수정 Access Pattern(AP-ID-005 ~ 007, 020, 032, 033, AP-MEAL-005, 025, AP-PRO-003, AP-QUO-008, AP-PLT-001, 010, 020, AP-OPS-006)은 PK 또는 위 UNIQUE Index를 쓴다.

## 4. Index → Access Pattern

모든 Index는 1개 이상의 Access Pattern 또는 FK 무결성 검사(지침서 10.3절 "FK Column에는 Index")를 근거로 가진다. 아래 표는 [tables/](tables/)에서 자동으로 모은 것이다.

| Schema | Table | Index | Column (순서) | UNIQUE | Access Pattern / 근거 |
|---|---|---|---|---|---|
| `identity` | `account` | `pk_account` | `id` | Y | AP-ID-001 |
| `identity` | `account` | `uq_account_login_method` | `login_provider`, `provider_subject` | Y | AP-ID-002 |
| `identity` | `account` | `uq_account_email_normalized` | `email_normalized` | Y | AP-ID-003 |
| `identity` | `account` | `ix_account_status_created` | `status`, `created_at` | N | AP-ID-004 |
| `identity` | `account_consent` | `uq_acct_consent_doc_version` | `account_id`, `document_type`, `document_version` | Y | AP-ID-001 (Account와 함께 읽기, 재동의 판정), FK Index |
| `identity` | `account_deletion_step` | `uq_acct_del_step_context` | `account_id`, `context_code` | Y | AP-ID-008, FK Index |
| `identity` | `login_session` | `uq_login_session_access_hash` | `access_hash` | Y | AP-ID-010 |
| `identity` | `login_session` | `uq_login_session_refresh_hash` | `refresh_hash` | Y | AP-ID-011 |
| `identity` | `login_session` | `uq_login_session_prev_refresh` | `previous_refresh_hash` | Y | AP-ID-011 |
| `identity` | `login_session` | `ix_login_session_acct_status` | `account_id`, `status` | N | AP-ID-012, AP-ID-013, FK Index |
| `identity` | `login_session` | `ix_login_session_ended_at` | `ended_at` | N | AP-ID-014 |
| `identity` | `login_session` | `ix_login_session_renewable` | `renewable_until` | N | AP-ID-014 |
| `identity` | `email_link` | `pk_email_link` | `id` | Y | AP-ID-017 |
| `identity` | `email_link` | `uq_email_link_link_hash` | `link_hash` | Y | AP-ID-015 |
| `identity` | `email_link` | `ix_email_link_account_purpose` | `account_id`, `purpose`, `status` | N | AP-ID-016, AP-ID-018, FK Index |
| `identity` | `email_link` | `ix_email_link_created_at` | `created_at` | N | AP-ID-019 |
| `identity` | `reauth_grant` | `uq_reauth_grant_grant_hash` | `grant_hash` | Y | AP-ID-021 |
| `identity` | `reauth_grant` | `ix_reauth_grant_account` | `account_id` | N | AP-ID-022, FK Index |
| `identity` | `reauth_grant` | `ix_reauth_grant_session` | `session_id` | N | FK Index |
| `identity` | `reauth_grant` | `ix_reauth_grant_expires_at` | `expires_at` | N | AP-ID-023 |
| `identity` | `web_sns_verification` | `uq_web_sns_verif_state_hash` | `state_hash` | Y | AP-ID-024 |
| `identity` | `web_sns_verification` | `ix_web_sns_verif_expires_at` | `expires_at` | N | AP-ID-025 |
| `identity` | `sns_registration_ticket` | `uq_sns_reg_ticket_hash` | `ticket_hash` | Y | AP-ID-026 |
| `identity` | `sns_registration_ticket` | `ix_sns_reg_ticket_expires_at` | `expires_at` | N | AP-ID-027 |
| `identity` | `used_sns_credential` | `uq_used_sns_cred_provider_id` | `provider`, `credential_id` | Y | AP-ID-028 |
| `identity` | `used_sns_credential` | `ix_used_sns_cred_expires_at` | `expires_at` | N | AP-ID-029 |
| `identity` | `web_form_token` | `uq_web_form_token_hash` | `token_hash` | Y | AP-ID-030 |
| `identity` | `web_form_token` | `ix_web_form_token_expires_at` | `expires_at` | N | AP-ID-031 |
| `identity` | `identity_cleanup_task` | `ix_id_cleanup_task_status_next` | `status`, `next_attempt_at` | N | AP-ID-034, AP-OPS-003 |
| `identity` | `identity_cleanup_task` | `ix_id_cleanup_task_completed` | `completed_at` | N | AP-ID-035 |
| `identity` | `account_deletion_record` | `uq_acct_del_record_account` | `account_id` | Y | AP-ID-036, AP-OPS-005 |
| `identity` | `account_deletion_record` | `ix_acct_del_record_deleted_at` | `deleted_at` | N | AP-ID-037 |
| `profile` | `daily_calorie_goal` | `uq_daily_goal_account` | `account_id` | Y | AP-PRO-001, AP-PRO-002, AP-PRO-004, AP-INT-003 |
| `profile` | `goal_change` | `uq_goal_change_effective_on` | `daily_calorie_goal_id`, `effective_on` | Y | AP-PRO-001, AP-INT-003, AP-INT-004, FK Index |
| `meal` | `meal_recording_draft` | `pk_draft` | `id` | Y | AP-MEAL-001 (+ `account_id` 조건) |
| `meal` | `meal_recording_draft` | `ix_draft_account` | `account_id` | N | AP-MEAL-003 |
| `meal` | `meal_recording_draft` | `ix_draft_status_expires` | `status`, `expires_at` | N | AP-MEAL-002, AP-MEAL-004 |
| `meal` | `meal_recording_draft` | `ix_draft_meal_photo` | `meal_photo_id` | N | FK Index |
| `meal` | `draft_food_item` | `uq_draft_item_position` | `draft_id`, `position` | Y | AP-MEAL-001 (Draft와 함께 읽기), FK Index |
| `meal` | `meal_photo` | `pk_meal_photo` | `id` | Y | AP-MEAL-010 (+ `account_id` 조건), AP-MEAL-011 |
| `meal` | `meal_photo` | `uq_meal_photo_storage_key` | `storage_key` | Y | AP-MEAL-015 |
| `meal` | `meal_photo` | `uq_meal_photo_meal_record` | `meal_record_id` | Y | FK Index |
| `meal` | `meal_photo` | `ix_meal_photo_account_uploaded` | `account_id`, `uploaded_at` | N | AP-MEAL-014, AP-MEAL-016 |
| `meal` | `meal_photo` | `ix_meal_photo_status_uploaded` | `status`, `uploaded_at` | N | AP-MEAL-013 |
| `meal` | `meal_record` | `pk_meal_record` | `id` | Y | AP-MEAL-020 (+ `account_id` 조건), AP-MEAL-022, AP-MEAL-023 |
| `meal` | `meal_record` | `uq_meal_record_source_draft` | `source_draft_id` | Y | AP-MEAL-021 |
| `meal` | `meal_record` | `uq_meal_record_meal_photo` | `meal_photo_id` | Y | FK Index, AP-MEAL-012 |
| `meal` | `meal_record` | `ix_meal_record_account_meal_on` | `account_id`, `meal_on`, `meal_at`, `id` | N | AP-INT-001, AP-INT-002, AP-MEAL-024 |
| `meal` | `food_item` | `uq_food_item_position` | `meal_record_id`, `position` | Y | AP-MEAL-020, AP-INT-001, AP-INT-002 (대표 음식 이름·Food Item 수·값 출처 요약), FK Index |
| `meal` | `correction_preview` | `pk_corr_preview` | `id` | Y | AP-MEAL-031 |
| `meal` | `correction_preview` | `uq_corr_preview_idem_key` | `account_id`, `idempotency_key` | Y | AP-MEAL-030, AP-MEAL-033 |
| `meal` | `correction_preview` | `ix_corr_preview_meal_record` | `meal_record_id` | N | FK Index |
| `meal` | `correction_preview` | `ix_corr_preview_expires_at` | `expires_at` | N | AP-MEAL-032 |
| `meal` | `preview_food_item` | `uq_preview_item_position` | `correction_preview_id`, `position` | Y | AP-MEAL-031, FK Index |
| `meal` | `meal_cleanup_task` | `ix_meal_cleanup_account_status` | `account_id`, `status` | N | AP-MEAL-041 |
| `meal` | `meal_cleanup_task` | `ix_meal_cleanup_status_next` | `status`, `next_attempt_at` | N | AP-MEAL-040, AP-OPS-003 |
| `meal` | `meal_cleanup_task` | `ix_meal_cleanup_completed_at` | `completed_at` | N | AP-MEAL-042 |
| `quota` | `daily_recognition_usage` | `uq_recog_usage_account_date` | `account_id`, `usage_on` | Y | AP-QUO-001, AP-QUO-003, AP-QUO-005 |
| `quota` | `daily_recognition_usage` | `ix_recog_usage_usage_on` | `usage_on` | N | AP-QUO-006 |
| `quota` | `recognition_reservation` | `uq_recog_resv_idem_key` | `account_id`, `idempotency_key` | Y | AP-QUO-002, AP-QUO-005, FK Index(`account_id` 선두) |
| `quota` | `recognition_reservation` | `ix_recog_resv_account_usage_on` | `account_id`, `usage_on` | N | FK Index (`fk_recog_resv_recog_usage`) |
| `quota` | `recognition_reservation` | `ix_recog_resv_ai_call_usage_on` | `ai_call_usage_on` | N | FK Index, AP-QUO-012 |
| `quota` | `recognition_reservation` | `ix_recog_resv_status_expires` | `status`, `expires_at` | N | AP-QUO-004, AP-QUO-012 |
| `quota` | `recognition_reservation` | `ix_recog_resv_settled_at` | `settled_at` | N | AP-QUO-007 |
| `quota` | `daily_ai_call_usage` | `uq_ai_call_usage_usage_on` | `usage_on` | Y | AP-QUO-010, AP-QUO-011, AP-QUO-013 |
| `platform` | `background_job` | `ix_bg_job_status_next` | `status`, `next_attempt_at` | N | AP-PLT-002, AP-OPS-004 |
| `platform` | `background_job` | `ix_bg_job_completed_at` | `completed_at` | N | AP-PLT-003 |
| `platform` | `audit_record` | `ix_audit_record_occurred_at` | `occurred_at` | N | AP-PLT-011, AP-PLT-012, AP-OPS-001 |
| `platform` | `audit_record` | `ix_audit_record_event_time` | `event_id`, `occurred_at` | N | AP-OPS-001, AP-OPS-002 |
| `platform` | `audit_record` | `ix_audit_record_actor_time` | `actor_id`, `occurred_at` | N | AP-OPS-001 |
| `platform` | `rate_limit_counter` | `uq_rate_limit_rule_subject` | `rule_code`, `subject_hash`, `window_started_at` | Y | AP-PLT-021 |
| `platform` | `rate_limit_counter` | `ix_rate_limit_expires_at` | `expires_at` | N | AP-PLT-022 |

## 5. 보안 결정 → Database 구현

| 결정 (출처) | Database 구현 |
|---|---|
| CTRL-DATA-001 모든 Column 등급 | tables/ "보안 등급" 열 (6절 검사 : 누락 0) |
| CTRL-DATA-002 저장 보호 (Argon2id, HMAC, C 등급 Column 암호화 안 함) | `password_hash`, `*_hash BINARY(32)`, `email_normalized` 평문 UNIQUE |
| CTRL-DATA-004 보관 기간 자동 파기 | data-classification.md 4절, 기준 Column Index |
| CTRL-DATA-005 Account Deletion 파기 | data-classification.md 5절, FK RESTRICT·CASCADE, `account_deletion_step` |
| CTRL-DATA-006 App 밖 Account Deletion (WA-62) | `web_sns_verification`, `reauth_grant`(`WEB`, 암호화 값 5분), `web_form_token` |
| CTRL-DATA-009 복원 후 재삭제 (WA-40) | `account_deletion_record` + AP-OPS-005 |
| CTRL-DATA-011 수집 최소화·동의 (WA-64) | SNS Email·이름 Column 없음, `account_consent`(`SIGN_UP`·`RENEWAL` 이력), `age_confirmed_at` |
| CTRL-AUTH-002, 015 Credential Hash 저장 | UNIQUE Hash Index 조회 (data-protection-design.md 5절) |
| CTRL-AUTH-005 Session 무효화 (관리 명령 포함) | `revoked_reason` `OPERATOR_REVOKED`, AP-ID-012 / AP-OPS-006 |
| CTRL-AUTH-022 계정 분리 | `migration_owner` / `app_rw` / `ops_readonly` 권한표 (data-classification.md 3절) |
| CTRL-AUTHZ-002 소유 범위 | 모든 User 데이터 Table `account_id` NOT NULL + Index 선두 |
| CTRL-AUTHZ-006 비용 한도 | `daily_recognition_usage`, `recognition_reservation`(`uq_recog_resv_idem_key`), `daily_ai_call_usage` |
| CTRL-AUTHZ-007 Operator 특권 (SI-17) | `ops_readonly` 열 단위 SELECT, Credential Table 제외 |
| CTRL-AUTHZ-008 SNS 연결 해제 실패 | `identity_cleanup_task` (`MANUAL_CLOSED`, `closed_reason_code`, Token 미저장) |
| CTRL-LOG-001 ~ 003 Audit | `audit_record` (SEC-AUDIT-002 Field, Append-only 권한, 하한 고정 정리 함수, Email은 `subject_hash`) |
| CTRL-APP-008 Rate Limit | `rate_limit_counter` (Keyed Hash, 창 만료) |
| CTRL-APP-015 임시 사진 정리 | `meal_photo.status`·`uploaded_at`, `ix_meal_photo_status_uploaded` |
| SEC-API-004 ③ Idempotency | `uq_recog_resv_idem_key`, `uq_corr_preview_idem_key` (OQ-FEAT-006) |

## 6. 검증 결과 (Script 검사, 2026-12-12)

| 검사 | 결과 |
|---|---|
| Table 수 / Column 수 / 이름 붙은 객체 수 | 28 / 255 (+ `preview_food_item` 공유 Column 8) / 222 |
| 이름 30자 초과 (Table·Constraint·Index) | 0건 (`ix_login_session_account_status` → `ix_login_session_acct_status`로 수정) |
| 보안 등급 없는 Column | 0건 |
| 오류 코드 없는 UNIQUE·CHECK·FK | 0건 (constraints.md 2 ~ 3절) |
| Access Pattern 없는 Index (FK Index 제외) | 0건 |
| Index가 참조하는 정의 안 된 Access Pattern | 0건 |
| 문서 안 Constraint·Index 이름 참조 중 정의 없는 이름 | 0건 |
| 저장 Aggregate(AG-01 ~ 11) Table 매핑 | 11 / 11 (AG-12, 13은 Database 밖 — 사유 기록) |
| backend Repository·Read Port Method 매핑 | 전부 (3절), Port 없는 저장 요구 3건은 OQ-DB-003, 004 |
| 오류 코드 이름 | api-catalog.md 4절·EBR Failure에 있는 이름만 사용 (새 코드 없음) |
| 민감정보 (IP 주소·Host 주소·계정 비밀번호·Key·Token 값) | 0건 (Secret은 SI 번호, 계정은 논리 이름만) |
| 제품 고유 타입·문법 | 논리 타입만 사용. 제품 의존 기능은 README 9절에 근거와 함께 표시 |
