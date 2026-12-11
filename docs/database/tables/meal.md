# `meal` Schema Table 정의

- 작성 : TASK-00000010 (2026-12-12)
- Module : backend `meal` (BC-03 Meal Recording). 기능 23-01 ~ 23-09. 읽기 : intake `MealIntakeReadPort` (IA-INTAKE-003, 쓰기 없음)
- 형식·등급·오류 코드 규칙은 [identity.md](identity.md) 머리말과 같다.
- 수치 Column(Calorie·Macro·양)은 `DECIMAL(p,1)` 소수 1자리다 (EBR-SHARED-002 ①, AS-FEAT-006). Food Item 1개 범위 : Calorie 0 ~ 5,000 kcal, Macro 각 0 ~ 1,000 g, 양 0 초과 5,000 g 이하 (BR-MEAL-009 ~ 011, WA-36, WA-48). 합계 범위 : Food Item 최대 20개 × 상한 → Calorie ≤ 100,000.0, Macro ≤ 20,000.0.

Table 목록 : `meal_recording_draft`, `draft_food_item`, `meal_photo`, `meal_record`, `food_item`, `correction_preview`, `preview_food_item`, `meal_cleanup_task`

---

## meal_recording_draft

### 개요
- 설명 : 식사 기록 진행 (Server 보관). 저장 전 Recognition Result와 상태를 가진다. 중복 저장 방지 기준 (BR-MEAL-017).
- Domain 출처 : AG-06 Meal Recording Draft Aggregate Root (Entry Method V-13, Meal DateTime V-16)
- 보존 정책 : 미저장 Draft는 생성 + 6시간(`expires_at`, 설정 `DRAFT_TTL_HOURS` 기본 6, 상한 24) 경과 시 `DISCARDED` (BR-MEAL-019, AS-FEAT-010). 끝난 Draft(`SAVED`·`DISCARDED`) 행은 `expires_at` + 18시간(= 생성 후 약 24시간)에 물리 삭제 (`meal.cleanup`, OQ-DB-003). Account Deletion 시 삭제

### Columns
| Column | 논리 타입 | NULL | DEFAULT | 보안 등급 | 설명 | 출처 Rule |
|---|---|---|---|---|---|---|
| `id` | IDENTIFIER | N | | I | Draft ID (`draftId`) | NFR-REL-001 |
| `account_id` | IDENTIFIER | N | | C | 기록하는 User (Schema 밖 — FK 없음) | BR-AUTH-016 |
| `status` | CODE(20) | N | | I | `RECOGNIZING` / `RESULT_READY` / `RECOGNITION_FAILED` / `AI_UNAVAILABLE` / `LIMIT_REACHED` / `SAVED` / `DISCARDED`. 시작 상태가 2가지라 DEFAULT 없음 | state-transition.md 4절, EBR-MEAL-006 ① ② |
| `entry_method` | CODE(20) | N | | C | `PHOTO_RECOGNITION` / `MANUAL_ENTRY` / `DIRECT_ENTRY` | BR-MEAL-025, 026 |
| `meal_photo_id` | IDENTIFIER | Y | | I | 사용 중인 Meal Photo. NULL = 사진 없이 시작했거나 사진 행이 정리됨 | BR-MEAL-004, DA-10 |
| `meal_at` | TIMESTAMP | N | | C | 식사 일시 (UTC, 기본값 후 변경 가능) | BR-MEAL-013, 014 |
| `meal_time_zone` | STRING(64) | N | | C | 식사 일시의 User Time Zone (IANA) | BR-MEAL-015, WA-22 |
| `failure_kind` | CODE(24) | Y | | I | 마지막 AI 결과 분류 : `FOOD_NOT_FOUND` / `SERVICE_ERROR` / `TIMEOUT` / `RECOGNITION_LIMIT` / `AI_DAILY_CAP`. NULL = 실패 없음 | IA-MEAL-005 |
| `recognized_at` | TIMESTAMP | Y | | I | 현재 Recognition Result 생성 시각. NULL = 결과 없음 | V-15 |
| `saved_meal_record_id` | IDENTIFIER | Y | | I | 저장으로 만든 Meal Record. FK 없음 (Meal Record가 먼저 삭제될 수 있음) | BR-MEAL-017 |
| `expires_at` | TIMESTAMP | N | | I | 미저장 만료 시각 (생성 + `DRAFT_TTL_HOURS`) | BR-MEAL-019, AS-FEAT-010 |
| `version` | INTEGER | N | `1` | I | 낙관적 잠금 (IA-MEAL-005). 상태 변경은 행 잠금(`find_by_id_and_account_for_update`)으로 직렬화 | BR-MEAL-017 |
| `created_at` | TIMESTAMP | N | | I | 시작 시각 (`startedAt`) | FR-MEAL-016 |
| `updated_at` | TIMESTAMP | N | | I | 마지막 변경 | |

Recognition Result 합계는 저장하지 않고 `draft_food_item`에서 계산한다 (BR-MEAL-006, 정규화).

### Keys / Constraints
| 이름 | 종류 | Column | 규칙 | 위반 시 오류 코드 | 출처 Rule |
|---|---|---|---|---|---|
| `pk_draft` | PRIMARY KEY | `id` | | | |
| `ck_draft_status` | CHECK | `status` | 7개 허용 값 | `INTERNAL_ERROR` | EBR-MEAL-006 ① |
| `ck_draft_entry_method` | CHECK | `entry_method` | 3개 허용 값 | `INTERNAL_ERROR` | V-13 |
| `ck_draft_failure_kind` | CHECK | `failure_kind` | NULL 또는 5개 허용 값 | `INTERNAL_ERROR` | BR-MEAL-005, 031 |
| `ck_draft_saved` | CHECK | `status`, `saved_meal_record_id` | `SAVED`이면 `saved_meal_record_id` 필수 | `INTERNAL_ERROR` | BR-MEAL-017 |
| `ck_draft_meal_at` | CHECK | `meal_at` | 2000-01-01 00:00 UTC 이후 | `INVALID_MEAL_DATETIME` | BR-MEAL-014, AS-FEAT-007 |
| `ck_draft_time_zone_len` | CHECK | `meal_time_zone` | 길이 1 ~ 64 | `TIME_ZONE_REQUIRED` | BR-MEAL-015 |
| `ck_draft_expiry` | CHECK | `expires_at`, `created_at` | `expires_at > created_at` | `INTERNAL_ERROR` | BR-MEAL-019 |
| `ck_draft_version` | CHECK | `version` | 1 이상 | `INTERNAL_ERROR` | |

### Foreign Keys
| 이름 | Column | 참조 | ON DELETE | ON UPDATE |
|---|---|---|---|---|
| `fk_draft_meal_photo` | `meal_photo_id` | `meal.meal_photo.id` | SET NULL (다른 Aggregate. 다시 촬영·정리로 사진 행이 지워져도 끝난 Draft는 의미 유지 — 지침서 10.3절 SET NULL 기준) | RESTRICT |

### Indexes
| 이름 | Column (순서) | UNIQUE | Access Pattern |
|---|---|---|---|
| `pk_draft` | `id` | Y | AP-MEAL-001 (+ `account_id` 조건) |
| `ix_draft_account` | `account_id` | N | AP-MEAL-003 |
| `ix_draft_status_expires` | `status`, `expires_at` | N | AP-MEAL-002, AP-MEAL-004 |
| `ix_draft_meal_photo` | `meal_photo_id` | N | FK Index |

### 입력 검증 값 (API / UI 공유)
| Column | 필수 | 길이 / 범위 | 형식 / 허용 값 |
|---|---|---|---|
| `meal_at` (`mealDateTime`) | 변경 시 Y | 2000-01-01 이후, 현재 + 5분 이하 | ISO 8601 UTC (EBR-MEAL-005 ②) |
| `meal_time_zone` (`X-Time-Zone`) | Y | 1 ~ 64 | IANA 이름 (`zoneinfo`로 확인) |
| Manual Entry 텍스트 (저장 안 함, AI 입력) | Y | 1 ~ 200 | (WA-36, EBR-MEAL-101) |
| Meal Photo 업로드 | 사진 흐름 Y | ≤ 5,242,880 Byte | JPEG (BR-MEAL-001, 002) |

---

## draft_food_item

### 개요
- 설명 : Draft의 Recognition Result 안 Food Item Value. 수정·추가·제외 시 교체한다.
- Domain 출처 : AG-06 내부 Recognition Result(V-15)의 Food Item Value(V-14) 컬렉션 → 하위 Table
- 보존 정책 : Draft와 함께 삭제 (CASCADE)

### Columns
| Column | 논리 타입 | NULL | DEFAULT | 보안 등급 | 설명 | 출처 Rule |
|---|---|---|---|---|---|---|
| `id` | IDENTIFIER | N | | I | Food Item ID (API `foodItemId`) | FR-MEAL-014 |
| `draft_id` | IDENTIFIER | N | | I | 소유 Draft | |
| `position` | INTEGER | N | | I | 표시 순서 1 ~ 20 | AS-FEAT-008 |
| `name` | STRING(200) | N | | C | 음식 이름 (앞뒤 공백 제외) | BR-MEAL-008 |
| `quantity_g` | DECIMAL(6,1) | Y | | C | 양 (g). NULL = Direct Entry에서 입력 안 함 | BR-MEAL-009, WA-46 |
| `calorie_kcal` | DECIMAL(6,1) | N | | C | Calorie | BR-MEAL-010 |
| `carbohydrate_g` | DECIMAL(6,1) | Y | | C | 탄수화물. NULL = 입력 없음 (0과 구분) | BR-MEAL-011, WA-42 |
| `protein_g` | DECIMAL(6,1) | Y | | C | 단백질. NULL = 입력 없음 | BR-MEAL-011 |
| `fat_g` | DECIMAL(6,1) | Y | | C | 지방. NULL = 입력 없음 | BR-MEAL-011 |
| `value_source` | CODE(16) | N | | C | `AI_ESTIMATED` / `USER_ENTERED` | BR-MEAL-007 |

### Keys / Constraints
| 이름 | 종류 | Column | 규칙 | 위반 시 오류 코드 | 출처 Rule |
|---|---|---|---|---|---|
| `pk_draft_item` | PRIMARY KEY | `id` | | | |
| `uq_draft_item_position` | UNIQUE | `draft_id`, `position` | Draft 안 순서 유일 | `INTERNAL_ERROR` | |
| `ck_draft_item_position` | CHECK | `position` | 1 ~ 20 | `VALIDATION_FAILED` | AS-FEAT-008 |
| `ck_draft_item_name_len` | CHECK | `name` | 길이 1 ~ 200 | `INVALID_FOOD_NAME` | BR-MEAL-008 |
| `ck_draft_item_quantity` | CHECK | `quantity_g` | NULL 또는 0 초과 5000 이하 | `INVALID_FOOD_QUANTITY` | BR-MEAL-009 |
| `ck_draft_item_calorie` | CHECK | `calorie_kcal` | 0 ~ 5000 | `INVALID_CALORIE` | BR-MEAL-010, WA-48 |
| `ck_draft_item_macro` | CHECK | Macro 3개 | 각각 NULL 또는 0 ~ 1000 | `INVALID_MACRO` | BR-MEAL-011, WA-48 |
| `ck_draft_item_ai_values` | CHECK | `value_source`, `quantity_g`, Macro 3개 | `AI_ESTIMATED`이면 양·Macro 3개 필수 | `FOOD_NOT_RECOGNIZED` | BR-MEAL-005, 011 |
| `ck_draft_item_value_source` | CHECK | `value_source` | 2개 허용 값 | `INTERNAL_ERROR` | BR-MEAL-007 |

### Foreign Keys
| 이름 | Column | 참조 | ON DELETE | ON UPDATE |
|---|---|---|---|---|
| `fk_draft_item_draft` | `draft_id` | `meal.meal_recording_draft.id` | CASCADE | RESTRICT |

### Indexes
| 이름 | Column (순서) | UNIQUE | Access Pattern |
|---|---|---|---|
| `uq_draft_item_position` | `draft_id`, `position` | Y | AP-MEAL-001 (Draft와 함께 읽기), FK Index |

### 입력 검증 값 (API / UI 공유)
| Column | 필수 | 길이 / 범위 | 형식 / 허용 값 |
|---|---|---|---|
| `name` | Y | 1 ~ 200 (공백 제외) | Direct Entry 입력은 1 ~ 50 (WA-48, Application 검증) |
| `quantity_g` | AI 추정 Y / Direct Entry N | 0 초과 ~ 5,000 | 소수 1자리 |
| `calorie_kcal` | Y | 0 ~ 5,000 | 소수 1자리 |
| `carbohydrate_g`, `protein_g`, `fat_g` | AI 추정 Y / Direct Entry N | 0 ~ 1,000 | 소수 1자리 |
| Food Item 수 | Y | 1 ~ 20 | (BR-MEAL-012, AS-FEAT-008 — Application 보장) |

---

## meal_photo

### 개요
- 설명 : Meal Photo 메타 정보와 상태. 파일은 Host Volume에 `storage_key`로 저장한다 (메타데이터 제거 재인코딩 JPEG).
- Domain 출처 : AG-07 Meal Photo Aggregate Root (Photo Attributes V-19)
- 보존 정책 : `ATTACHED`는 Meal Record 삭제·Account Deletion까지 (WA-16). `TEMPORARY`는 업로드 후 6시간 경과 시 정리(15분 주기, 최대 약 6시간 15분 ≤ 상한 24시간, SEC-FILE-004). 파일 삭제 성공 후 행 물리 삭제

### Columns
| Column | 논리 타입 | NULL | DEFAULT | 보안 등급 | 설명 | 출처 Rule |
|---|---|---|---|---|---|---|
| `id` | IDENTIFIER | N | | I | Meal Photo ID (API `mealPhotoId`) | FR-MEAL-015 |
| `account_id` | IDENTIFIER | N | | C | 소유 User (Schema 밖 — FK 없음) | BR-AUTH-016 |
| `storage_key` | IDENTIFIER | N | | C | 파일 저장 Key (UUIDv4, 추측 불가). 파일 내용(R)은 Database에 두지 않음 | SEC-FILE-003 ①, ADR-007 |
| `status` | CODE(16) | N | `'TEMPORARY'` | I | `TEMPORARY` / `ATTACHED` / `DISCARD_PENDING` | state-transition.md 5절 |
| `meal_record_id` | IDENTIFIER | Y | | I | 연결된 Meal Record. NULL = 미연결 | BR-MEAL-018 |
| `byte_size` | INTEGER | N | | I | 재인코딩 후 파일 크기 (Byte) | BR-MEAL-002 |
| `width_px` | INTEGER | N | | I | 가로 픽셀 (긴 변 ≤ 1,600) | SEC-FILE-002 |
| `height_px` | INTEGER | N | | I | 세로 픽셀 | SEC-FILE-002 |
| `uploaded_at` | TIMESTAMP | N | | C | Server 수신 시각 (정리 기준) | FR-MEAL-016 |
| `updated_at` | TIMESTAMP | N | | I | 마지막 변경 | |

형식은 항상 JPEG이므로 형식 Column을 두지 않는다 (BR-MEAL-001). EXIF 촬영 일시는 Draft `meal_at` 기본값 계산에만 쓰고 저장하지 않는다 (NFR-PRIV-004 위치 메타데이터 미보관).

### Keys / Constraints
| 이름 | 종류 | Column | 규칙 | 위반 시 오류 코드 | 출처 Rule |
|---|---|---|---|---|---|
| `pk_meal_photo` | PRIMARY KEY | `id` | | | |
| `uq_meal_photo_storage_key` | UNIQUE | `storage_key` | 파일 Key 유일 | `INTERNAL_ERROR` (난수 충돌 — 새 Key) | SEC-FILE-003 |
| `uq_meal_photo_meal_record` | UNIQUE | `meal_record_id` | Meal Record당 사진 최대 1개 (NULL 여러 건 허용) | `MULTIPLE_PHOTOS_NOT_ALLOWED` | BR-MEAL-004, 018 |
| `ck_meal_photo_status` | CHECK | `status` | 3개 허용 값 | `INTERNAL_ERROR` | EBR-MEAL-001 |
| `ck_meal_photo_attached` | CHECK | `status`, `meal_record_id` | `ATTACHED`이면 `meal_record_id` 필수 | `MEAL_PHOTO_UNAVAILABLE` | BR-MEAL-018 |
| `ck_meal_photo_byte_size` | CHECK | `byte_size` | 1 ~ 5,242,880 | `PHOTO_TOO_LARGE` | BR-MEAL-002, WA-36 |
| `ck_meal_photo_dimension` | CHECK | `width_px`, `height_px` | 각각 1 ~ 1,600 | `INVALID_PHOTO_FILE` | BR-MEAL-003, SEC-FILE-002 |

### Foreign Keys
| 이름 | Column | 참조 | ON DELETE | ON UPDATE |
|---|---|---|---|---|
| `fk_meal_photo_meal_record` | `meal_record_id` | `meal.meal_record.id` | SET NULL (Meal Record 삭제 Transaction이 먼저 `DISCARD_PENDING`으로 바꾸고 삭제 — ABR-MEAL-015) | RESTRICT |

### Indexes
| 이름 | Column (순서) | UNIQUE | Access Pattern |
|---|---|---|---|
| `pk_meal_photo` | `id` | Y | AP-MEAL-010 (+ `account_id` 조건), AP-MEAL-011 |
| `uq_meal_photo_storage_key` | `storage_key` | Y | AP-MEAL-015 |
| `uq_meal_photo_meal_record` | `meal_record_id` | Y | FK Index |
| `ix_meal_photo_account_uploaded` | `account_id`, `uploaded_at` | N | AP-MEAL-014, AP-MEAL-016 |
| `ix_meal_photo_status_uploaded` | `status`, `uploaded_at` | N | AP-MEAL-013 |

### 입력 검증 값 (API / UI 공유)
| Column | 필수 | 길이 / 범위 | 형식 / 허용 값 |
|---|---|---|---|
| 업로드 파일 | Y | ≤ 5,242,880 Byte | JPEG Magic Byte, Decode 가능 (App은 긴 변 1,600px JPEG로 변환 후 업로드, WA-36) |

---

## meal_record

### 개요
- 설명 : 저장된 식사 기록. 합계(Nutrition)는 저장 시 EBR이 계산한 값을 함께 저장한다 (조회 성능, IA-MEAL-006 — 비정규화 근거 : 월간 조회 P95 ≤ 1초 QA-002, 값은 Food Item 변경과 같은 Transaction에서만 갱신).
- Domain 출처 : AG-08 Meal Record Aggregate Root (Meal DateTime V-16, Meal Date V-18, Nutrition V-09)
- 보존 정책 : User 삭제 또는 Account Deletion까지 (WA-20, WA-13). 물리 삭제. Backup에는 14일 남는다 (WA-40)

### Columns
| Column | 논리 타입 | NULL | DEFAULT | 보안 등급 | 설명 | 출처 Rule |
|---|---|---|---|---|---|---|
| `id` | IDENTIFIER | N | | I | Meal Record ID | FR-MEAL-015 |
| `account_id` | IDENTIFIER | N | | C | 소유 User (Schema 밖 — FK 없음) | BR-AUTH-016, NFR-SEC-002 |
| `source_draft_id` | IDENTIFIER | N | | I | 만든 Draft. FK 없음 (Draft는 약 24시간 후 삭제) | BR-MEAL-017 |
| `entry_method` | CODE(20) | N | | C | 기록 방식 (저장 후 변경 없음) | V-13 |
| `meal_photo_id` | IDENTIFIER | Y | | I | Meal Photo. NULL = 사진 없음. 저장 후 변경 없음 | BR-MEAL-018, 020 |
| `meal_at` | TIMESTAMP | N | | C | 식사 일시 (UTC) | BR-MEAL-014, 015 |
| `meal_time_zone` | STRING(64) | N | | C | 기록(또는 식사 일시 수정) 당시 User Time Zone | BR-MEAL-015, WA-22 |
| `meal_on` | DATE | N | | C | Meal Date = `meal_time_zone` 기준 현지 날짜 (Application 계산). 기기 시간대가 바뀌어도 유지 | BR-MEAL-016, WA-44 |
| `total_calorie_kcal` | DECIMAL(8,1) | N | | C | 총 Calorie = Σ Food Item | BR-MEAL-006, NFR-INTEG-004 |
| `total_carbohydrate_g` | DECIMAL(8,1) | Y | | C | 탄수화물 합. NULL = 모든 Food Item이 입력 없음 | EBR-SHARED-002 ③ |
| `total_protein_g` | DECIMAL(8,1) | Y | | C | 단백질 합. NULL 의미 같음 | 같음 |
| `total_fat_g` | DECIMAL(8,1) | Y | | C | 지방 합. NULL 의미 같음 | 같음 |
| `is_macro_partially_missing` | BOOLEAN | N | `FALSE` | C | 합계에 "입력 없음" Macro가 섞였는지 | WA-42, WA-45 |
| `version` | INTEGER | N | `1` | I | 수정 차수 (1부터, 수정마다 + 1) | BR-MEAL-021 |
| `created_at` | TIMESTAMP | N | | C | 저장 시각 | FR-MEAL-018 |
| `updated_at` | TIMESTAMP | N | | C | 마지막 수정 시각 | FR-MEAL-018 |

### Keys / Constraints
| 이름 | 종류 | Column | 규칙 | 위반 시 오류 코드 | 출처 Rule |
|---|---|---|---|---|---|
| `pk_meal_record` | PRIMARY KEY | `id` | | | |
| `uq_meal_record_source_draft` | UNIQUE | `source_draft_id` | Draft 1개당 Meal Record 최대 1건 (UUIDv7이므로 전역 유일 = Account 안 유일) | `MEAL_RECORD_ALREADY_SAVED` → 수렴 : Rollback 후 기존 Meal Record 반환 (200) | BR-MEAL-017, NFR-REL-001 |
| `uq_meal_record_meal_photo` | UNIQUE | `meal_photo_id` | Meal Photo는 최대 1개 Meal Record (NULL 여러 건 허용) | `MEAL_PHOTO_UNAVAILABLE` | BR-MEAL-018 |
| `ck_meal_record_entry_method` | CHECK | `entry_method` | 3개 허용 값 | `INTERNAL_ERROR` | V-13 |
| `ck_meal_record_meal_at` | CHECK | `meal_at` | 2000-01-01 00:00 UTC 이후 | `INVALID_MEAL_DATETIME` | BR-MEAL-014 |
| `ck_meal_record_time_zone_len` | CHECK | `meal_time_zone` | 길이 1 ~ 64 | `TIME_ZONE_REQUIRED` | BR-MEAL-015 |
| `ck_meal_record_total_calorie` | CHECK | `total_calorie_kcal` | 0 ~ 100,000 | `TOTAL_MISMATCH` (내부) | BR-MEAL-006 |
| `ck_meal_record_total_macro` | CHECK | 합계 Macro 3개 | 각각 NULL 또는 0 ~ 20,000 | `TOTAL_MISMATCH` (내부) | EBR-SHARED-002 |
| `ck_meal_record_version` | CHECK | `version` | 1 이상 | `INTERNAL_ERROR` | BR-MEAL-021 |

### Foreign Keys
| 이름 | Column | 참조 | ON DELETE | ON UPDATE |
|---|---|---|---|---|
| `fk_meal_record_meal_photo` | `meal_photo_id` | `meal.meal_photo.id` | RESTRICT (연결된 사진 행은 Meal Record보다 먼저 지울 수 없음 — 위반 `MEAL_PHOTO_IMMUTABLE` 내부) | RESTRICT |

### Indexes
| 이름 | Column (순서) | UNIQUE | Access Pattern |
|---|---|---|---|
| `pk_meal_record` | `id` | Y | AP-MEAL-020 (+ `account_id` 조건), AP-MEAL-022, AP-MEAL-023 |
| `uq_meal_record_source_draft` | `source_draft_id` | Y | AP-MEAL-021 |
| `uq_meal_record_meal_photo` | `meal_photo_id` | Y | FK Index, AP-MEAL-012 |
| `ix_meal_record_account_meal_on` | `account_id`, `meal_on`, `meal_at`, `id` | N | AP-INT-001, AP-INT-002, AP-MEAL-024 |

### 입력 검증 값 (API / UI 공유)
| Column | 필수 | 길이 / 범위 | 형식 / 허용 값 |
|---|---|---|---|
| `meal_at` | 수정 시 선택 | 2000-01-01 이후, 현재 + 5분 이하 | ISO 8601 UTC |
| `meal_time_zone` (`X-Time-Zone`) | Y | 1 ~ 64 | IANA 이름 |
| `version` (수정 `If-Match` 대응 Body / 삭제 Query) | Y | 1 이상 | 정수 |

---

## food_item

### 개요
- 설명 : Meal Record 안의 Food Item (Aggregate 내부 Entity). 수정 시 목록을 교체한다.
- Domain 출처 : AG-08 내부 Food Item Entity
- 보존 정책 : Meal Record와 함께 삭제 (CASCADE)

### Columns
| Column | 논리 타입 | NULL | DEFAULT | 보안 등급 | 설명 | 출처 Rule |
|---|---|---|---|---|---|---|
| `id` | IDENTIFIER | N | | I | Food Item ID (Meal Record 안에서 유일 — 전역 UUID) | FR-MEAL-018 |
| `meal_record_id` | IDENTIFIER | N | | I | 소유 Meal Record | |
| `position` | INTEGER | N | | I | 표시 순서 1 ~ 20 | AS-FEAT-008 |
| `name` | STRING(200) | N | | C | 음식 이름 | BR-MEAL-008 |
| `quantity_g` | DECIMAL(6,1) | Y | | C | 양. NULL = Direct Entry 미입력 | BR-MEAL-009, DA-05 |
| `calorie_kcal` | DECIMAL(6,1) | N | | C | Calorie | BR-MEAL-010 |
| `carbohydrate_g` | DECIMAL(6,1) | Y | | C | NULL = 입력 없음 | BR-MEAL-011 |
| `protein_g` | DECIMAL(6,1) | Y | | C | NULL = 입력 없음 | BR-MEAL-011 |
| `fat_g` | DECIMAL(6,1) | Y | | C | NULL = 입력 없음 | BR-MEAL-011 |
| `value_source` | CODE(16) | N | | C | `AI_ESTIMATED` / `USER_ENTERED` | BR-MEAL-007 |

### Keys / Constraints
| 이름 | 종류 | Column | 규칙 | 위반 시 오류 코드 | 출처 Rule |
|---|---|---|---|---|---|
| `pk_food_item` | PRIMARY KEY | `id` | | | |
| `uq_food_item_position` | UNIQUE | `meal_record_id`, `position` | 순서 유일 | `INTERNAL_ERROR` | |
| `ck_food_item_position` | CHECK | `position` | 1 ~ 20 | `VALIDATION_FAILED` | AS-FEAT-008 |
| `ck_food_item_name_len` | CHECK | `name` | 길이 1 ~ 200 | `INVALID_FOOD_NAME` | BR-MEAL-008 |
| `ck_food_item_quantity` | CHECK | `quantity_g` | NULL 또는 0 초과 5000 이하 | `INVALID_FOOD_QUANTITY` | BR-MEAL-009 |
| `ck_food_item_calorie` | CHECK | `calorie_kcal` | 0 ~ 5000 | `INVALID_CALORIE` | BR-MEAL-010 |
| `ck_food_item_macro` | CHECK | Macro 3개 | 각각 NULL 또는 0 ~ 1000 | `INVALID_MACRO` | BR-MEAL-011 |
| `ck_food_item_ai_values` | CHECK | `value_source`, `quantity_g`, Macro 3개 | `AI_ESTIMATED`이면 양·Macro 필수 | `FOOD_NOT_RECOGNIZED` | BR-MEAL-005 |
| `ck_food_item_value_source` | CHECK | `value_source` | 2개 허용 값 | `INTERNAL_ERROR` | BR-MEAL-007 |

### Foreign Keys
| 이름 | Column | 참조 | ON DELETE | ON UPDATE |
|---|---|---|---|---|
| `fk_food_item_meal_record` | `meal_record_id` | `meal.meal_record.id` | CASCADE | RESTRICT |

### Indexes
| 이름 | Column (순서) | UNIQUE | Access Pattern |
|---|---|---|---|
| `uq_food_item_position` | `meal_record_id`, `position` | Y | AP-MEAL-020, AP-INT-001, AP-INT-002 (대표 음식 이름·Food Item 수·값 출처 요약), FK Index |

### 입력 검증 값 (API / UI 공유)
`draft_food_item`과 같다.

---

## correction_preview

### 개요
- 설명 : Meal Record 수정 재추정 결과 (Correction Preview, WA-63). AI 재추정 1회 결과와 반영 후 합계를 보관하고 확정 시 1회 사용한다.
- Domain 출처 : 기능 설계 개념 (EBR-MEAL-009, GLOSSARY "Correction Preview", `MealRecordCorrectionPreviewRepository`)
- 보존 정책 : 유효 10분. 만료·사용 후 `meal.cleanup`(15분)에서 물리 삭제. Meal Record 삭제 시 CASCADE, Account Deletion 시 삭제

### Columns
| Column | 논리 타입 | NULL | DEFAULT | 보안 등급 | 설명 | 출처 Rule |
|---|---|---|---|---|---|---|
| `id` | IDENTIFIER | N | | I | `correctionPreviewId` | |
| `account_id` | IDENTIFIER | N | | C | 요청 User | EBR-MEAL-009 ③ |
| `meal_record_id` | IDENTIFIER | N | | I | 대상 Meal Record | EBR-MEAL-009 ③ |
| `base_version` | INTEGER | N | | I | 기준 Meal Record version | BR-MEAL-021 |
| `changes_fingerprint` | BINARY(32) | N | | I | 변경 목록의 SHA-256 (확정 요청과 일치 확인) | EBR-MEAL-009 ③ |
| `idempotency_key` | IDENTIFIER | N | | I | `Idempotency-Key` (App UUID) | SEC-API-004 |
| `status` | CODE(8) | N | `'ISSUED'` | I | `ISSUED` / `USED`. 만료는 `expires_at` | EBR-MEAL-009 |
| `total_calorie_kcal` | DECIMAL(8,1) | N | | C | 반영 후 총 Calorie | BR-MEAL-006 |
| `total_carbohydrate_g` | DECIMAL(8,1) | Y | | C | 반영 후 합 (NULL 의미는 `meal_record`와 같음) | EBR-SHARED-002 |
| `total_protein_g` | DECIMAL(8,1) | Y | | C | 같음 | |
| `total_fat_g` | DECIMAL(8,1) | Y | | C | 같음 | |
| `is_macro_partially_missing` | BOOLEAN | N | `FALSE` | C | 같음 | WA-42 |
| `expires_at` | TIMESTAMP | N | | I | 생성 + 10분 | EBR-MEAL-009 ③ |
| `used_at` | TIMESTAMP | Y | | I | 사용 시각. NULL = 미사용 | |
| `created_at` | TIMESTAMP | N | | I | 생성 | |

### Keys / Constraints
| 이름 | 종류 | Column | 규칙 | 위반 시 오류 코드 | 출처 Rule |
|---|---|---|---|---|---|
| `pk_corr_preview` | PRIMARY KEY | `id` | | | |
| `uq_corr_preview_idem_key` | UNIQUE | `account_id`, `idempotency_key` | 같은 Key 재요청은 1건 | 수렴 : 이전 Preview 반환 (200, 이중 차감 없음) | SEC-API-004 ③, ABR-MEAL-019 |
| `ck_corr_preview_status` | CHECK | `status` | `ISSUED`, `USED` | `INTERNAL_ERROR` | EBR-MEAL-009 |
| `ck_corr_preview_used` | CHECK | `status`, `used_at` | `USED`이면 `used_at` 필수 | `INTERNAL_ERROR` | EBR-MEAL-009 ③ |
| `ck_corr_preview_base_version` | CHECK | `base_version` | 1 이상 | `CORRECTION_PREVIEW_REQUIRED` | EBR-MEAL-009 |
| `ck_corr_preview_total` | CHECK | 합계 4개 | Calorie 0 ~ 100,000, Macro NULL 또는 0 ~ 20,000 | `TOTAL_MISMATCH` (내부) | BR-MEAL-006 |
| `ck_corr_preview_fp_len` | CHECK | `changes_fingerprint` | 32 Byte | `INTERNAL_ERROR` | |

### Foreign Keys
| 이름 | Column | 참조 | ON DELETE | ON UPDATE |
|---|---|---|---|---|
| `fk_corr_preview_meal_record` | `meal_record_id` | `meal.meal_record.id` | CASCADE (대상 Meal Record 없이는 쓸 수 없는 결과. Meal Record 삭제 Transaction이 따로 지우지 않아도 된다) | RESTRICT |

### Indexes
| 이름 | Column (순서) | UNIQUE | Access Pattern |
|---|---|---|---|
| `pk_corr_preview` | `id` | Y | AP-MEAL-031 |
| `uq_corr_preview_idem_key` | `account_id`, `idempotency_key` | Y | AP-MEAL-030, AP-MEAL-033 |
| `ix_corr_preview_meal_record` | `meal_record_id` | N | FK Index |
| `ix_corr_preview_expires_at` | `expires_at` | N | AP-MEAL-032 |

### 입력 검증 값 (API / UI 공유)
| Column | 필수 | 길이 / 범위 | 형식 / 허용 값 |
|---|---|---|---|
| `idempotency_key` (`Idempotency-Key`) | Y | | UUID |
| `correctionPreviewId` (수정 확정) | AI 변경 포함 시 Y | | UUID (EBR-MEAL-009 ①) |

---

## preview_food_item

### 개요
- 설명 : Correction Preview의 반영 후 Food Item 목록. 확정 시 `food_item` 목록을 이 값으로 교체한다.
- Domain 출처 : Correction Preview 내부 Food Item Value(V-14) 컬렉션 → 하위 Table
- 보존 정책 : `correction_preview`와 함께 삭제 (CASCADE)

### Columns
`food_item`과 같은 값 Column(`position`, `name`, `quantity_g`, `calorie_kcal`, `carbohydrate_g`, `protein_g`, `fat_g`, `value_source`, 등급 C)에 다음 두 Column을 둔다.

| Column | 논리 타입 | NULL | DEFAULT | 보안 등급 | 설명 | 출처 Rule |
|---|---|---|---|---|---|---|
| `id` | IDENTIFIER | N | | I | 식별자 | |
| `correction_preview_id` | IDENTIFIER | N | | I | 소유 Preview | |

### Keys / Constraints
| 이름 | 종류 | Column | 규칙 | 위반 시 오류 코드 | 출처 Rule |
|---|---|---|---|---|---|
| `pk_preview_item` | PRIMARY KEY | `id` | | | |
| `uq_preview_item_position` | UNIQUE | `correction_preview_id`, `position` | 순서 유일 | `INTERNAL_ERROR` | |
| `ck_preview_item_position` | CHECK | `position` | 1 ~ 20 | `VALIDATION_FAILED` | AS-FEAT-008 |
| `ck_preview_item_name_len` | CHECK | `name` | 길이 1 ~ 200 | `INVALID_FOOD_NAME` | BR-MEAL-008 |
| `ck_preview_item_quantity` | CHECK | `quantity_g` | NULL 또는 0 초과 5000 이하 | `INVALID_FOOD_QUANTITY` | BR-MEAL-009 |
| `ck_preview_item_calorie` | CHECK | `calorie_kcal` | 0 ~ 5000 | `INVALID_CALORIE` | BR-MEAL-010 |
| `ck_preview_item_macro` | CHECK | Macro 3개 | 각각 NULL 또는 0 ~ 1000 | `INVALID_MACRO` | BR-MEAL-011 |
| `ck_preview_item_ai_values` | CHECK | `value_source`, 양, Macro | `AI_ESTIMATED`이면 양·Macro 필수 | `RECALCULATION_FAILED` | BR-MEAL-005, 024 |
| `ck_preview_item_value_source` | CHECK | `value_source` | 2개 허용 값 | `INTERNAL_ERROR` | BR-MEAL-007 |

### Foreign Keys
| 이름 | Column | 참조 | ON DELETE | ON UPDATE |
|---|---|---|---|---|
| `fk_preview_item_corr_preview` | `correction_preview_id` | `meal.correction_preview.id` | CASCADE | RESTRICT |

### Indexes
| 이름 | Column (순서) | UNIQUE | Access Pattern |
|---|---|---|---|
| `uq_preview_item_position` | `correction_preview_id`, `position` | Y | AP-MEAL-031, FK Index |

### 입력 검증 값 (API / UI 공유)
`draft_food_item`과 같다.

---

## meal_cleanup_task

### 개요
- 설명 : Meal Photo 파일 삭제가 재시도 상한(기본 10회)에 도달한 정리 작업. Account 데이터 삭제 후에도 남는다 (IA-MEAL-011).
- Domain 출처 : AG-09 Cleanup Task (kind `MEAL_PHOTO_REMOVAL`)
- 보존 정책 : `DONE`·`MANUAL_CLOSED` 후 30일에 물리 삭제 (SEC-DATA-006, 이 설계에서 확정)

### Columns
| Column | 논리 타입 | NULL | DEFAULT | 보안 등급 | 설명 | 출처 Rule |
|---|---|---|---|---|---|---|
| `id` | IDENTIFIER | N | | I | Task ID | |
| `kind` | CODE(24) | N | `'MEAL_PHOTO_REMOVAL'` | I | `MEAL_PHOTO_REMOVAL`만 (meal) | AG-09 |
| `account_id` | IDENTIFIER | N | | C | 사진 소유 User (FK 없음 — Account 제거 후에도 유지) | BR-MEAL-023 |
| `storage_key` | IDENTIFIER | N | | C | 지울 파일 Key | IA-MEAL-011 |
| `status` | CODE(16) | N | `'PENDING'` | I | `PENDING` / `DONE` / `NEEDS_OPERATOR` / `MANUAL_CLOSED` | EBR-MEAL-008, CTRL-AUTHZ-008 (MANUAL_CLOSED는 identity와 같은 운영 절차, OQ-DB-006) |
| `attempt_count` | INTEGER | N | `0` | I | 시도 횟수 | BR-USER-009 |
| `next_attempt_at` | TIMESTAMP | Y | | I | 다음 시도. NULL = 재시도 없음 | NFR-REL-006 |
| `last_error_code` | STRING(64) | Y | | I | 마지막 실패 분류 | NFR-OPER-005 |
| `created_at` | TIMESTAMP | N | | I | 생성 | |
| `updated_at` | TIMESTAMP | N | | I | 마지막 변경 | |
| `completed_at` | TIMESTAMP | Y | | I | 완료 시각 (보존 기준) | |

### Keys / Constraints
| 이름 | 종류 | Column | 규칙 | 위반 시 오류 코드 | 출처 Rule |
|---|---|---|---|---|---|
| `pk_meal_cleanup` | PRIMARY KEY | `id` | | | |
| `ck_meal_cleanup_kind` | CHECK | `kind` | `MEAL_PHOTO_REMOVAL` | `INTERNAL_ERROR` | AG-09 |
| `ck_meal_cleanup_status` | CHECK | `status` | 4개 허용 값 | `INTERNAL_ERROR` | EBR-MEAL-008 |
| `ck_meal_cleanup_attempts` | CHECK | `attempt_count` | 0 이상 | `INTERNAL_ERROR` | BR-USER-009 |
| `ck_meal_cleanup_pending` | CHECK | `status`, `next_attempt_at` | `PENDING`이면 `next_attempt_at` 필수 | `INTERNAL_ERROR` | NFR-REL-006 |
| `ck_meal_cleanup_completed` | CHECK | `status`, `completed_at` | `DONE`·`MANUAL_CLOSED`이면 `completed_at` 필수 | `INTERNAL_ERROR` | EBR-MEAL-008 |

### Foreign Keys
없음 (README 7절).

### Indexes
| 이름 | Column (순서) | UNIQUE | Access Pattern |
|---|---|---|---|
| `ix_meal_cleanup_account_status` | `account_id`, `status` | N | AP-MEAL-041 |
| `ix_meal_cleanup_status_next` | `status`, `next_attempt_at` | N | AP-MEAL-040, AP-OPS-003 |
| `ix_meal_cleanup_completed_at` | `completed_at` | N | AP-MEAL-042 |

### 입력 검증 값 (API / UI 공유)
없음 (내부 Job·운영 Script만).
