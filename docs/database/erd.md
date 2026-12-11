# ERD

- 작성 : TASK-00000010 (2026-12-12)
- 지침서 17절. 다중성·필수 여부는 [domain-model.md](../domain/domain-model.md) 3절 관계와 맞춘다.
- 표기 : 실선 관계(`--`)는 FK가 있는 관계, 점선 관계(`..`)는 Schema 경계 또는 수명 차이로 FK 없이 식별자만 두는 관계다 ([README.md](README.md) 7절). Column 타입은 논리 타입 이름만 적는다 (길이는 Table 정의).

## 1. 전체 ERD (Schema 간 관계)

```mermaid
erDiagram
    account ||--|{ account_consent : "records (identity)"
    account ||--o{ account_deletion_step : "tracks purge"
    account ||--o{ login_session : holds
    account ||--o{ email_link : receives
    account ||--o{ reauth_grant : "re-authenticated by"
    login_session |o--o{ reauth_grant : issues
    account ||..o| daily_calorie_goal : "has (profile)"
    daily_calorie_goal ||--|{ goal_change : keeps
    account ||..o{ meal_recording_draft : "starts (meal)"
    account ||..o{ meal_record : owns
    account ||..o{ meal_photo : uploads
    meal_recording_draft |o--o| meal_photo : uses
    meal_recording_draft ||--o{ draft_food_item : "holds result"
    meal_recording_draft ||..o| meal_record : produces
    meal_record ||--|{ food_item : contains
    meal_record |o--o| meal_photo : shows
    meal_record ||--o{ correction_preview : "previewed by"
    correction_preview ||--|{ preview_food_item : contains
    account ||..o{ daily_recognition_usage : "consumes (quota)"
    daily_recognition_usage ||--o{ recognition_reservation : reserves
    daily_ai_call_usage ||--o{ recognition_reservation : "counts AI call"
    account ||..o| account_deletion_record : "leaves on deletion"
    account ||..o{ identity_cleanup_task : "SNS unlink retry"
    account ||..o{ meal_cleanup_task : "photo file retry"
```

`platform` Schema(`background_job`, `audit_record`, `rate_limit_counter`)는 다른 Table과 FK 관계가 없다 (식별자는 Payload·`resource_id`·Keyed Hash로만, 4.5절). `web_sns_verification`, `sns_registration_ticket`, `used_sns_credential`, `web_form_token`은 Account 확인 전 단계 기록이라 관계가 없다 (2절).

## 2. identity

```mermaid
erDiagram
    account ||--|{ account_consent : records
    account ||--o{ account_deletion_step : tracks
    account ||--o{ login_session : holds
    account ||--o{ email_link : receives
    account ||--o{ reauth_grant : "granted to"
    login_session |o--o{ reauth_grant : "APP grant"
    account ||..o| account_deletion_record : "leaves (no FK)"
    account ||..o{ identity_cleanup_task : "targets (no FK)"

    account {
        IDENTIFIER id PK
        CODE status
        CODE login_provider UK "uq with provider_subject"
        STRING provider_subject UK
        STRING email
        STRING email_normalized UK
        STRING password_hash "R Argon2id"
        TIMESTAMP email_verified_at
        TIMESTAMP age_confirmed_at
        TIMESTAMP deletion_requested_at
        TIMESTAMP created_at
    }
    account_consent {
        IDENTIFIER id PK
        IDENTIFIER account_id FK
        CODE document_type UK
        STRING document_version UK
        CODE consent_kind
        TIMESTAMP agreed_at
    }
    account_deletion_step {
        IDENTIFIER id PK
        IDENTIFIER account_id FK
        CODE context_code UK
        TIMESTAMP completed_at
    }
    login_session {
        IDENTIFIER id PK
        IDENTIFIER account_id FK
        CODE status
        BINARY access_hash UK "R HMAC"
        BINARY refresh_hash UK "R HMAC"
        BINARY previous_refresh_hash UK
        TIMESTAMP expires_at
        TIMESTAMP renewable_until
        CODE revoked_reason
        TIMESTAMP ended_at
    }
    email_link {
        IDENTIFIER id PK
        IDENTIFIER account_id FK
        CODE purpose
        BINARY link_hash UK "R HMAC"
        CODE status
        TIMESTAMP expires_at
    }
    reauth_grant {
        IDENTIFIER id PK
        BINARY grant_hash UK
        IDENTIFIER account_id FK
        CODE channel
        IDENTIFIER session_id FK
        BINARY browser_binding_hash
        BINARY encrypted_unlink_value "R max 5 min"
        TIMESTAMP expires_at
    }
    account_deletion_record {
        IDENTIFIER id PK
        IDENTIFIER account_id UK
        TIMESTAMP deleted_at
    }
    identity_cleanup_task {
        IDENTIFIER id PK
        CODE kind
        IDENTIFIER account_id
        CODE provider
        STRING provider_subject
        CODE status
        INTEGER attempt_count
        TIMESTAMP next_attempt_at
    }
```

관계 없는 identity 기록 Table (Hash 값 1회 사용·만료 정리) :

```mermaid
erDiagram
    web_sns_verification {
        IDENTIFIER id PK
        BINARY state_hash UK
        CODE provider
        BINARY nonce_hash
        BINARY browser_binding_hash
        TIMESTAMP expires_at
        TIMESTAMP used_at
    }
    sns_registration_ticket {
        IDENTIFIER id PK
        BINARY ticket_hash UK
        CODE provider
        STRING provider_subject
        TIMESTAMP expires_at
        TIMESTAMP used_at
    }
    used_sns_credential {
        IDENTIFIER id PK
        CODE provider UK
        STRING credential_id UK
        TIMESTAMP expires_at
    }
    web_form_token {
        IDENTIFIER id PK
        BINARY token_hash UK
        CODE purpose
        BINARY target_hash
        TIMESTAMP expires_at
        TIMESTAMP used_at
    }
```

## 3. profile

```mermaid
erDiagram
    daily_calorie_goal ||--|{ goal_change : keeps

    daily_calorie_goal {
        IDENTIFIER id PK
        IDENTIFIER account_id UK "identity.account (no FK)"
        INTEGER current_goal_kcal "1000-5000"
        INTEGER version
        TIMESTAMP updated_at
    }
    goal_change {
        IDENTIFIER id PK
        IDENTIFIER daily_calorie_goal_id FK
        DATE effective_on UK
        INTEGER goal_kcal
        TIMESTAMP changed_at
    }
```

## 4. meal

```mermaid
erDiagram
    meal_recording_draft ||--o{ draft_food_item : "holds result"
    meal_recording_draft }o--o| meal_photo : uses
    meal_recording_draft ||..o| meal_record : "produces (source_draft_id, no FK)"
    meal_record ||--|{ food_item : contains
    meal_record |o--o| meal_photo : "shows (both directions UNIQUE)"
    meal_record ||--o{ correction_preview : "previewed by"
    correction_preview ||--|{ preview_food_item : contains
    meal_photo ||..o{ meal_cleanup_task : "file retry (storage_key, no FK)"

    meal_recording_draft {
        IDENTIFIER id PK
        IDENTIFIER account_id
        CODE status
        CODE entry_method
        IDENTIFIER meal_photo_id FK
        TIMESTAMP meal_at
        STRING meal_time_zone
        CODE failure_kind
        IDENTIFIER saved_meal_record_id
        TIMESTAMP expires_at
        INTEGER version
    }
    draft_food_item {
        IDENTIFIER id PK
        IDENTIFIER draft_id FK
        INTEGER position UK
        STRING name
        DECIMAL quantity_g
        DECIMAL calorie_kcal
        DECIMAL carbohydrate_g
        DECIMAL protein_g
        DECIMAL fat_g
        CODE value_source
    }
    meal_photo {
        IDENTIFIER id PK
        IDENTIFIER account_id
        IDENTIFIER storage_key UK "UUIDv4 file key"
        CODE status
        IDENTIFIER meal_record_id FK,UK
        INTEGER byte_size
        INTEGER width_px
        INTEGER height_px
        TIMESTAMP uploaded_at
    }
    meal_record {
        IDENTIFIER id PK
        IDENTIFIER account_id
        IDENTIFIER source_draft_id UK
        CODE entry_method
        IDENTIFIER meal_photo_id FK,UK
        TIMESTAMP meal_at "UTC"
        STRING meal_time_zone "IANA"
        DATE meal_on "local date"
        DECIMAL total_calorie_kcal
        DECIMAL total_carbohydrate_g
        DECIMAL total_protein_g
        DECIMAL total_fat_g
        BOOLEAN is_macro_partially_missing
        INTEGER version
    }
    food_item {
        IDENTIFIER id PK
        IDENTIFIER meal_record_id FK
        INTEGER position UK
        STRING name
        DECIMAL quantity_g
        DECIMAL calorie_kcal
        DECIMAL carbohydrate_g
        DECIMAL protein_g
        DECIMAL fat_g
        CODE value_source
    }
    correction_preview {
        IDENTIFIER id PK
        IDENTIFIER account_id UK
        IDENTIFIER idempotency_key UK
        IDENTIFIER meal_record_id FK
        INTEGER base_version
        BINARY changes_fingerprint
        CODE status
        TIMESTAMP expires_at
    }
    preview_food_item {
        IDENTIFIER id PK
        IDENTIFIER correction_preview_id FK
        INTEGER position UK
        STRING name
        DECIMAL calorie_kcal
        CODE value_source
    }
    meal_cleanup_task {
        IDENTIFIER id PK
        CODE kind
        IDENTIFIER account_id
        IDENTIFIER storage_key
        CODE status
        INTEGER attempt_count
        TIMESTAMP next_attempt_at
    }
```

## 5. quota

```mermaid
erDiagram
    daily_recognition_usage ||--o{ recognition_reservation : reserves
    daily_ai_call_usage ||--o{ recognition_reservation : "counts AI call"

    daily_recognition_usage {
        IDENTIFIER id PK
        IDENTIFIER account_id UK "identity.account (no FK)"
        DATE usage_on UK "request time zone"
        INTEGER used_count
        INTEGER reserved_count
    }
    recognition_reservation {
        IDENTIFIER id PK
        IDENTIFIER account_id FK,UK
        DATE usage_on FK
        DATE ai_call_usage_on FK "Asia/Seoul"
        IDENTIFIER idempotency_key UK
        CODE kind
        CODE status
        CODE outcome
        TIMESTAMP expires_at
        TIMESTAMP settled_at
    }
    daily_ai_call_usage {
        IDENTIFIER id PK
        DATE usage_on UK "Asia/Seoul"
        INTEGER used_count
        INTEGER reserved_count
    }
```

## 6. platform

```mermaid
erDiagram
    background_job {
        IDENTIFIER id PK
        STRING job_name
        DOCUMENT payload "identifiers only"
        CODE status
        INTEGER attempt_count
        TIMESTAMP next_attempt_at
        TIMESTAMP locked_until
        TIMESTAMP completed_at
    }
    audit_record {
        IDENTIFIER id PK
        TIMESTAMP occurred_at
        CODE event_id
        CODE actor_type
        STRING actor_id
        BINARY subject_hash
        CODE resource_type
        STRING resource_id
        CODE result
        STRING reason_code
        STRING source_ip
        STRING request_id
        CODE environment
    }
    rate_limit_counter {
        IDENTIFIER id PK
        CODE rule_code UK
        BINARY subject_hash UK
        TIMESTAMP window_started_at UK
        INTEGER attempt_count
        TIMESTAMP blocked_until
        TIMESTAMP expires_at
    }
```

## 7. Domain 모델과의 대응 확인

| Domain 관계 (domain-model.md 3절) | 다중성 | ERD |
|---|---|---|
| Account is identified by Login Method | 1 : 1 | `account` Column (`login_provider`, `provider_subject` / `email_normalized`) |
| Account records Consent | 1 : 1..* | `account ||--|{ account_consent` |
| Account holds Login Session | 1 : 0..* | `account ||--o{ login_session` |
| Account receives Email Link | 1 : 0..* | `account ||--o{ email_link` |
| Account has Daily Calorie Goal | 1 : 1 | `account ||..o| daily_calorie_goal` (생성 Transaction이 같아 실제 1:1, FK 없음이라 ERD는 0..1) |
| Daily Calorie Goal keeps Goal Change | 1 : 1..* | `daily_calorie_goal ||--|{ goal_change` |
| Account starts Meal Recording Draft | 1 : 0..* | `account ||..o{ meal_recording_draft` |
| Draft uses Meal Photo | 1 : 0..1 | `meal_recording_draft }o--o| meal_photo` (교체된 사진의 Draft가 끝난 뒤 남을 수 있어 사진 쪽 0..*) |
| Draft holds Recognition Result | 1 : 0..1 | `draft_food_item` 0..* (결과 = Food Item 1개 이상) |
| Draft produces Meal Record | 1 : 0..1 | `uq_meal_record_source_draft` |
| Account owns Meal Record | 1 : 0..* | `account ||..o{ meal_record` |
| Meal Record contains Food Item | 1 : 1..* | `meal_record ||--|{ food_item` |
| Meal Record shows Meal Photo | 1 : 0..1, 사진은 최대 1개 Meal Record | `uq_meal_record_meal_photo`, `uq_meal_photo_meal_record` |
| Account consumes Daily Recognition Usage | 1 : 0..* (날짜별 1) | `uq_recog_usage_account_date` |
| Account Deletion leaves Account Deletion Record | 1 : 1 | `account ||..o| account_deletion_record` |
| Cleanup Task targets Meal Photo / Account | N : 1 | `meal_cleanup_task`(storage_key), `identity_cleanup_task`(account_id) |
| Release Package / Verification Record / Deployment Run | - | Database에 두지 않음 (README 2절) |
| Daily Intake, Monthly Eating Habit (계산) | - | Table 없음, AP-INT-001·002 |
