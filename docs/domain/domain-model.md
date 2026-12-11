# 밥심로그 Domain Model (3단계 : 데이터·개념)

- 작성 : TASK-00000005 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/domain.md` 8절
- 값의 종류는 비즈니스 수준(문자열, 정수, 소수, 날짜, 시각, 참/거짓, 코드, 목록)으로만 적는다. 저장 형식·Table은 Database 설계(TASK-00000010)에서 정한다.
- 범위·형식은 Business Rule로 등록하고 Rule ID를 연결했다 ([business-rules.md](business-rules.md)). Value Object 상세는 [value-objects.md](value-objects.md).
- `DA-xx`는 이 단계의 도메인 가정이다 ([assumptions.md](assumptions.md)).

## 1. 개념 추출과 Entity / Value Object 판단

Use Case·Scenario·Requirement의 명사에서 화면·버튼·기술 용어를 뺀 개념 후보를 지침서 8.2 기준으로 판단했다.

| 개념 | 판단 | 이유 (식별 / 상태 변화 / 독립 추적) | Context |
|---|---|---|---|
| Account | Entity | 같은 Email이어도 Login Method가 다르면 다른 Account (WA-23). 상태가 바뀐다 | BC-01 |
| Login Session | Entity | 기기마다 따로 발급·무효화된다 (WA-28) | BC-01 |
| Email Link | Entity | 발급된 Link마다 사용·만료 여부를 추적한다 | BC-01 |
| Account Deletion Record (삭제 기록) | Entity | Backup 복구 후 재삭제 기준으로 독립 조회된다 (WA-40). 생성 후 바뀌지 않는다 | BC-01 |
| Daily Calorie Goal | Entity | Account마다 하나, 값이 바뀌고 이력을 가진다 | BC-02 |
| Meal Recording Draft (식사 기록 진행) | Entity | 저장 전 여러 상태를 거치고, 중복 저장 방지의 기준이 된다 | BC-03 |
| Meal Photo | Entity | 같은 사진이어도 업로드마다 다른 것이고, 임시 → 연결 → 정리 상태를 거친다 | BC-03 |
| Meal Record | Entity | 저장 후 수정·삭제되며 독립 조회된다 | BC-03 |
| Food Item (Meal Record 안) | Entity (Aggregate 내부) | 같은 값의 Food Item이 둘 있어도 따로 수정·제외해야 한다 | BC-03 |
| Cleanup Task (정리 작업) | Entity | 실패한 삭제를 재시도하며 상태가 바뀐다 (NFR-REL-006) | BC-01, BC-03 |
| Daily Recognition Usage | Entity | Account × 날짜마다 사용 수가 늘어난다 | BC-04 |
| Daily AI Call Usage | Entity | 날짜마다 전체 호출 수가 늘어난다 (WA-38) | BC-04 |
| Release Package | Entity | Release 버전으로 식별, 확인 후 상태가 바뀐다 | BC-06 |
| Verification Record (Test Host 확인 기록) | Entity | 독립 조회되는 배포 조건 (FR-OPS-004) | BC-06 |
| Deployment Run (배포 실행) | Entity | 실행마다 결과가 기록된다 (NFR-AUDIT-001) | BC-06 |
| Login Method, Email Address, Password Credential, Consent | Value Object | 값이 같으면 같고, 바꾸려면 새 값으로 교체 | BC-01 |
| Calorie Goal Value, Goal Change | Value Object | 값 자체 | BC-02 |
| Recognition Result, Food Item Value, Food Name, Food Quantity, Calorie, Macro, Nutrition, Value Source, Entry Method, Meal DateTime, User Time Zone, Meal Date, Photo Attributes | Value Object | 소유자(Draft, Meal Record)에 속하고 값으로 비교 | BC-03 (Nutrition·User Time Zone은 Shared Kernel) |
| Recognition Limit, Daily AI Call Cap | Value Object | 운영 설정값 | BC-04 |
| Daily Intake, Goal Comparison, Monthly Eating Habit, Macro Ratio, Meal Time Slot, Year Month | Value Object (계산 결과) | 저장 대상이 아닌 계산 값. Meal Record가 바뀌면 다시 계산 | BC-05 |
| Release Version, Integrity Value, Host Role, App Version | Value Object | 값 자체 | BC-06, 공통 |
| 제외 | - | 홈, 카메라 미리보기, 달력 화면, 버튼, Token, Container, Script → 화면·기술 용어. Recognition Result 확인 화면의 "추정값 표시"는 Value Source의 표현이다 | - |

## 2. Entity 속성

### 2.1 Account (BC-01)

| 속성 | 의미 | 값의 종류 | 필수 | 범위 / 형식 | 단위 | 변경 가능 | 출처 |
|---|---|---|---|---|---|---|---|
| `accountId` | Account 식별자 | 식별자 | Y | 밥심로그 내부에서 유일 | | N | FR-AUTH-003, 005 |
| `status` | Account 상태 | 코드 | Y | `PENDING_VERIFICATION`(인증대기) / `ACTIVE`(사용가능) / `DELETING`(삭제 처리 중) ([state-transition.md](state-transition.md) 1절) | | Y | FR-AUTH-006, FR-USER-006 |
| `loginMethod` | 이 Account에 로그인하는 방식과 외부 식별자 | Login Method (VO) | Y | Account당 정확히 1개 (BR-AUTH-004), 같은 Login Method는 1개 Account에만 (BR-AUTH-003) | | N | FR-AUTH-001, 004, WA-23 |
| `emailCredential` | Email Login용 Email 주소와 비밀번호 | Email Address + Password Credential (VO) | Email Login만 Y | BR-AUTH-005 ~ 007 | | 비밀번호만 Y (재설정) | FR-AUTH-005, 011, WA-19 |
| `consents` | 약관·개인정보 처리 방침 동의 기록 | Consent 목록 (VO) | Y | 필수 동의 전부 포함 (BR-AUTH-008) | | 추가만 (재동의 정책 TBD) | FR-AUTH-003, 005, AS-04 |
| `createdAt` | 등록 시각 | 시각 (UTC) | Y | | | N | FR-AUTH-003 |
| `emailVerifiedAt` | Email 인증 완료 시각 | 시각 (UTC) | Email Login이고 `ACTIVE` 이후 Y | | | N | FR-AUTH-006 |
| `deletionConfirmedAt` | Account Deletion 최종 확인 시각 | 시각 (UTC) | `DELETING`이면 Y | | | N | FR-USER-003 |

### 2.2 Login Session (BC-01)

| 속성 | 의미 | 값의 종류 | 필수 | 범위 / 형식 | 단위 | 변경 가능 | 출처 |
|---|---|---|---|---|---|---|---|
| `sessionId` | Login Session 식별자 | 식별자 | Y | 유일 | | N | FR-AUTH-015 |
| `accountId` | 로그인한 Account | 식별자 (Account) | Y | | | N | FR-AUTH-014 |
| `status` | 상태 | 코드 | Y | `ACTIVE` / `EXPIRED` / `REVOKED` | | Y | FR-AUTH-013, 015, 016 |
| `issuedAt` | 발급 시각 | 시각 (UTC) | Y | | | N | FR-AUTH-015 |
| `expiresAt` | 사용 만료 시각 | 시각 (UTC) | Y | 기간 TBD (TASK-00000006, NFR-SEC-011) | | Y (갱신) | FR-AUTH-015 |
| `renewableUntil` | 갱신 가능 기한 | 시각 (UTC) | Y | 기간 TBD (TASK-00000006) | | Y (갱신) | FR-AUTH-015 |
| `revokedReason` | 무효화 이유 | 코드 | `REVOKED`이면 Y | `LOGOUT` / `ACCOUNT_DELETED` / `PASSWORD_RESET` (적용 여부 TBD, TASK-00000006) | | N | FR-AUTH-011, 013, FR-USER-004 |

### 2.3 Email Link (BC-01)

| 속성 | 의미 | 값의 종류 | 필수 | 범위 / 형식 | 단위 | 변경 가능 | 출처 |
|---|---|---|---|---|---|---|---|
| `linkId` | Link 식별자 | 식별자 | Y | 추측할 수 없는 값 (방식은 TASK-00000006) | | N | FR-AUTH-006, 010 |
| `accountId` | 대상 Account | 식별자 (Account) | Y | Email Login Account만 (BR-AUTH-012) | | N | FR-AUTH-004, 010 |
| `purpose` | 용도 | 코드 | Y | `EMAIL_VERIFICATION` / `PASSWORD_RESET` | | N | FR-AUTH-006, 010 |
| `status` | 상태 | 코드 | Y | `ISSUED` / `USED` / `EXPIRED` / `SUPERSEDED` | | Y | FR-AUTH-006, 011 |
| `issuedAt` | 발급 시각 | 시각 (UTC) | Y | | | N | FR-AUTH-007 |
| `expiresAt` | 만료 시각 | 시각 (UTC) | Y | 기간 TBD (NFR-SEC-012) | | N | FR-AUTH-006, 011 |

### 2.4 Account Deletion Record (BC-01)

| 속성 | 의미 | 값의 종류 | 필수 | 범위 / 형식 | 단위 | 변경 가능 | 출처 |
|---|---|---|---|---|---|---|---|
| `accountId` | 삭제한 Account 식별자 | 식별자 | Y | | | N | WA-40, NFR-AUDIT-002 |
| `deletedAt` | 삭제 일시 (최종 확인 시각) | 시각 (UTC) | Y | | | N | WA-40 |

그 밖의 속성(Email, Login Method, 식사 데이터)은 두지 않는다 (BR-USER-010).

### 2.5 Daily Calorie Goal (BC-02)

| 속성 | 의미 | 값의 종류 | 필수 | 범위 / 형식 | 단위 | 변경 가능 | 출처 |
|---|---|---|---|---|---|---|---|
| `accountId` | 소유 Account (Account당 1개) | 식별자 (Account) | Y | | | N | FR-USER-001 |
| `currentValue` | 현재 목표 | Calorie Goal Value (VO) | Y | 정수 1,000 ~ 5,000 (BR-USER-001), 기본 2,000 (BR-USER-002) | kcal | Y | FR-USER-001, 002, WA-11, WA-31 |
| `changeHistory` | 날짜별 적용 이력 | Goal Change 목록 (VO) | Y | 1개 이상, 적용 시작 날짜 중복 없음 (BR-USER-003, DA-01) | | 추가·같은 날 교체 | FR-INTAKE-002, 008, DA-01 |

### 2.6 Meal Recording Draft — 식사 기록 진행 (BC-03)

| 속성 | 의미 | 값의 종류 | 필수 | 범위 / 형식 | 단위 | 변경 가능 | 출처 |
|---|---|---|---|---|---|---|---|
| `draftId` | 식사 기록 진행 식별자. 중복 저장 판정 기준 | 식별자 | Y | | | N | FR-MEAL-015, NFR-REL-001 |
| `accountId` | 기록하는 User | 식별자 (Account) | Y | | | N | FR-AUTH-014 |
| `entryMethod` | 기록 방식 | Entry Method (VO) | Y | `PHOTO_RECOGNITION` / `MANUAL_ENTRY` / `DIRECT_ENTRY` | | Y (사진 인식 → Manual Entry / Direct Entry 전환) | FR-MEAL-007, 011, 020 |
| `status` | 진행 상태 | 코드 | Y | [state-transition.md](state-transition.md) 4절 | | Y | UC-MEAL-001 |
| `mealPhotoId` | 사용 중인 Meal Photo | 식별자 (Meal Photo) | 사진 흐름이면 Y | 0 또는 1개 | | Y (다시 촬영 시 교체, DA-10) | FR-MEAL-001, 002, AS-08 |
| `recognitionResult` | 현재 Recognition Result | Recognition Result (VO) | `RESULT_READY`이면 Y | BR-MEAL-005, 006 | | Y (수정·재계산 시 교체) | FR-MEAL-005, 009, 010 |
| `mealDateTime` | 식사 일시 (기본값 후 변경 가능) | Meal DateTime (VO) | Y | BR-MEAL-013, 014, 015 | | Y | FR-MEAL-013 |
| `startedAt` | 시작 시각 | 시각 (UTC) | Y | | | N | FR-MEAL-016 (임시 Meal Photo 정리 기준) |
| `savedMealRecordId` | 저장으로 만든 Meal Record | 식별자 (Meal Record) | `SAVED`이면 Y | 최대 1개 (BR-MEAL-017) | | N | NFR-REL-001 |

### 2.7 Meal Photo (BC-03)

| 속성 | 의미 | 값의 종류 | 필수 | 범위 / 형식 | 단위 | 변경 가능 | 출처 |
|---|---|---|---|---|---|---|---|
| `mealPhotoId` | Meal Photo 식별자 | 식별자 | Y | | | N | FR-MEAL-015 |
| `accountId` | 소유 User | 식별자 (Account) | Y | | | N | FR-AUTH-014 |
| `status` | 상태 | 코드 | Y | `TEMPORARY` / `ATTACHED` / `DISCARD_PENDING` | | Y | FR-MEAL-016, 019 |
| `attributes` | 형식·크기·촬영 일시 메타데이터 | Photo Attributes (VO) | Y | JPEG, 5MB 이하 (BR-MEAL-001 ~ 003) | | N | FR-MEAL-004, WA-36 |
| `uploadedAt` | Server System이 받은 시각 | 시각 (UTC) | Y | | | N | FR-MEAL-016 |
| `mealRecordId` | 연결된 Meal Record | 식별자 (Meal Record) | `ATTACHED`이면 Y | 최대 1개 (BR-MEAL-018) | | N (연결 후 바꾸지 않음, BR-MEAL-020) | FR-MEAL-018 |

위치 메타데이터 처리는 TBD (NFR-PRIV-004, TASK-00000006). 사진 원본 보관 기간은 Account Deletion 또는 Meal Record 삭제까지 (WA-16).

### 2.8 Meal Record (BC-03)

| 속성 | 의미 | 값의 종류 | 필수 | 범위 / 형식 | 단위 | 변경 가능 | 출처 |
|---|---|---|---|---|---|---|---|
| `mealRecordId` | Meal Record 식별자 | 식별자 | Y | | | N | FR-MEAL-015 |
| `accountId` | 소유 User | 식별자 (Account) | Y | | | N | FR-AUTH-014, NFR-SEC-002 |
| `sourceDraftId` | 만든 식사 기록 진행 | 식별자 (Meal Recording Draft) | Y | Account 안에서 유일 (BR-MEAL-017) | | N | NFR-REL-001 |
| `entryMethod` | 기록 방식 | Entry Method (VO) | Y | | | N | FR-MEAL-011, 020 |
| `mealDateTime` | 식사 일시 (UTC + 기록 당시 User 시간대) | Meal DateTime (VO) | Y | BR-MEAL-014, 015 | | Y | FR-MEAL-013, 018 |
| `mealDate` | 집계 날짜 | Meal Date (VO, 계산) | Y | BR-MEAL-016 (DA-02) | | 식사 일시를 따라 바뀜 | FR-INTAKE-001 |
| `mealPhotoId` | Meal Photo | 식별자 (Meal Photo) | N | 0 또는 1개 (BR-MEAL-018) | | N (BR-MEAL-020) | FR-MEAL-011, 018 |
| `foodItems` | Food Item 목록 | Food Item 목록 (Entity) | Y | 1개 이상 (BR-MEAL-012) | | Y | FR-MEAL-015, 018 |
| `total` | 총 Calorie·Macro | Nutrition (VO, 계산) | Y | Food Item 합계 (BR-MEAL-006) | kcal, g | Food Item을 따라 바뀜 | FR-MEAL-005, NFR-INTEG-004 |
| `version` | 수정 차수 | 정수 | Y | 1부터, 수정마다 1 증가 (BR-MEAL-021) | | Y | NFR-INTEG-002 |
| `createdAt` / `updatedAt` | 저장·마지막 수정 시각 | 시각 (UTC) | Y | | | updatedAt만 | FR-MEAL-018 |

### 2.9 Food Item — Meal Record 내부 (BC-03)

| 속성 | 의미 | 값의 종류 | 필수 | 범위 / 형식 | 단위 | 변경 가능 | 출처 |
|---|---|---|---|---|---|---|---|
| `foodItemId` | Meal Record 안에서의 식별자 | 식별자 (지역) | Y | Meal Record 안에서 유일 | | N | FR-MEAL-018 |
| `name` | 음식 이름 | Food Name (VO) | Y | BR-MEAL-008 | | Y (종류 변경 → 재계산, BR-MEAL-024) | FR-MEAL-009, 014 |
| `quantity` | 양 | Food Quantity (VO) | `AI_ESTIMATED`이면 Y, Direct Entry는 N (DA-05) | BR-MEAL-009 | g | Y (재계산, BR-MEAL-024) | FR-MEAL-005, 014, 020 |
| `nutrition` | Calorie·Macro | Nutrition (VO) | Y | BR-MEAL-010, 011 | kcal, g | 재계산·직접 입력으로만 | FR-MEAL-005, 020, D-03 |
| `valueSource` | 값 출처 | Value Source (VO) | Y | `AI_ESTIMATED` / `USER_ENTERED` (BR-MEAL-007, DA-04) | | 재계산 시 `AI_ESTIMATED` | FR-MEAL-006, 020 |

### 2.10 Cleanup Task — 정리 작업 (BC-01, BC-03)

| 속성 | 의미 | 값의 종류 | 필수 | 범위 / 형식 | 단위 | 변경 가능 | 출처 |
|---|---|---|---|---|---|---|---|
| `cleanupTaskId` | 식별자 | 식별자 | Y | | | N | NFR-REL-006 |
| `kind` | 정리 종류 | 코드 | Y | `MEAL_PHOTO_REMOVAL`(Meal Photo 파일) / `SNS_UNLINK`(SNS 연결 해제) / `ACCOUNT_DATA_REMOVAL`(Account Deletion 남은 데이터) | | N | FR-USER-005, 006, FR-MEAL-016, 019 |
| `targetId` | 정리 대상 식별자 (Meal Photo / Account) | 식별자 | Y | 개인 식사 데이터·Email을 담지 않는다 (NFR-PRIV-002) | | N | NFR-AUDIT-002 |
| `status` | 상태 | 코드 | Y | `PENDING` / `DONE` / `NEEDS_OPERATOR` | | Y | FR-USER-006, NFR-OPER-005 |
| `attemptCount` | 시도 횟수 | 정수 | Y | 0 이상, 상한 TBD (BR-USER-009) | 회 | Y | FR-USER-006 |
| `nextAttemptAt` | 다음 시도 시각 | 시각 (UTC) | `PENDING`이면 Y | 간격 TBD | | Y | FR-USER-006 |
| `lastFailureReason` | 마지막 실패 원인 분류 | 코드 | N | 내부 정보·개인 데이터 제외 | | Y | NFR-OPER-005 |

### 2.11 Daily Recognition Usage (BC-04)

| 속성 | 의미 | 값의 종류 | 필수 | 범위 / 형식 | 단위 | 변경 가능 | 출처 |
|---|---|---|---|---|---|---|---|
| `accountId` | User | 식별자 (Account) | Y | | | N | FR-MEAL-012 |
| `usageDate` | 사용 날짜 | 날짜 | Y | 요청 시점 User 시간대 기준 (BR-MEAL-029, DA-07) | | N | FR-MEAL-012, WA-22 |
| `usedCount` | 사용 수 | 정수 | Y | 0 ≤ usedCount ≤ Recognition Limit (BR-MEAL-027) | 회 | Y (증가만) | FR-MEAL-012, WA-14 |

### 2.12 Daily AI Call Usage (BC-04)

| 속성 | 의미 | 값의 종류 | 필수 | 범위 / 형식 | 단위 | 변경 가능 | 출처 |
|---|---|---|---|---|---|---|---|
| `usageDate` | 날짜 | 날짜 | Y | 기준 시간대 TBD (OQ-DOMAIN-007) | | N | NFR-OPER-003, WA-38 |
| `callCount` | 전체 AI 실제 호출 수 | 정수 | Y | 0 이상. 상한 활성 시 ≤ Daily AI Call Cap (BR-MEAL-030) | 회 | Y (증가만) | NFR-OPER-003 |

### 2.13 Release Package (BC-06)

| 속성 | 의미 | 값의 종류 | 필수 | 범위 / 형식 | 단위 | 변경 가능 | 출처 |
|---|---|---|---|---|---|---|---|
| `releaseVersion` | Release 버전 | Release Version (VO) | Y | 유일, 재사용 금지 (BR-OPS-001) | | N | FR-OPS-001, 002 |
| `integrityValue` | 무결성 확인 값 | Integrity Value (VO) | Y | | | N | FR-OPS-001, 003 |
| `targetPlatform` | 대상 Host Platform | 코드 | Y | | | N | FR-OPS-001 |
| `status` | 상태 | 코드 | Y | `BUILT` / `VERIFIED` | | Y | FR-OPS-004 |
| `builtAt` | 생성 시각 | 시각 | Y | | | N | FR-OPS-001 |

### 2.14 Verification Record — Test Host 확인 기록 (BC-06)

| 속성 | 의미 | 값의 종류 | 필수 | 범위 / 형식 | 단위 | 변경 가능 | 출처 |
|---|---|---|---|---|---|---|---|
| `releaseVersion` | 확인한 Release 버전 | Release Version (VO) | Y | | | N | FR-OPS-004 |
| `integrityValue` | 확인한 패키지의 무결성 값 | Integrity Value (VO) | Y | Release Package 값과 같아야 함 (BR-OPS-003) | | N | FR-OPS-004 |
| `hostRole` | 확인한 Host | Host Role (VO) | Y | `TEST`만 (BR-OPS-007) | | N | FR-OPS-008 |
| `itemResults` | 항목별 결과 | 목록 (항목 이름, 통과 여부) | Y | 모두 통과 (BR-OPS-007) | | N | FR-OPS-008 |
| `verifiedAt` | 확인 시각 | 시각 | Y | | | N | NFR-AUDIT-001 |

### 2.15 Deployment Run — 배포 실행 (BC-06)

| 속성 | 의미 | 값의 종류 | 필수 | 범위 / 형식 | 단위 | 변경 가능 | 출처 |
|---|---|---|---|---|---|---|---|
| `runId` | 실행 식별자 | 식별자 | Y | | | N | NFR-AUDIT-001 |
| `hostRole` | 대상 Host | Host Role (VO) | Y | `TEST` / `STAGE` / `PUB` | | N | FR-OPS-003 |
| `kind` | 실행 종류 | 코드 | Y | `DEPLOY` / `ROLLBACK` | | N | FR-OPS-003, 006 |
| `releaseVersion` | 설치할 버전 | Release Version (VO) | Y | | | N | FR-OPS-003 |
| `previousVersion` | 실행 전 운영 버전 | Release Version (VO) | N (최초 배포는 없음) | | | N | FR-OPS-003, 006 |
| `status` | 상태 | 코드 | Y | `IN_PROGRESS` / `SUCCEEDED` / `FAILED` / `CANCELLED` | | Y | FR-OPS-003, 007 |
| `startedAt` / `endedAt` | 시작·종료 시각 | 시각 | startedAt Y | | | endedAt만 | NFR-AUDIT-001 |

Host의 현재 운영 버전과 직전 정상 버전은 마지막 `SUCCEEDED` Deployment Run들로 판단한다.

## 3. 관계

| 관계 | 다중성 | 필수 | 의미 |
|---|---|---|---|
| Account **is identified by** Login Method | 1 : 1 | 필수 | Account마다 Login Method 정확히 1개 (WA-23) |
| Account **records** Consent | 1 : 1..* | 필수 | 가입 시 필수 동의 (AS-04) |
| Account **holds** Login Session | 1 : 0..* | 선택 | 여러 기기 동시 로그인 (WA-28) |
| Account **receives** Email Link | 1 : 0..* | 선택 | Email Login Account만 |
| Account **has** Daily Calorie Goal | 1 : 1 | 필수 | 가입 시 2,000 kcal로 생성 (WA-11) |
| Daily Calorie Goal **keeps** Goal Change | 1 : 1..* | 필수 | 날짜별 적용 이력 (DA-01) |
| Account **starts** Meal Recording Draft | 1 : 0..* | 선택 | |
| Meal Recording Draft **uses** Meal Photo | 1 : 0..1 | 선택 | Manual Entry·Direct Entry(사진 없이 시작)는 없음 |
| Meal Recording Draft **holds** Recognition Result | 1 : 0..1 | 선택 | `RESULT_READY`에서 1 |
| Meal Recording Draft **produces** Meal Record | 1 : 0..1 | 선택 | 중복 저장 방지 (BR-MEAL-017) |
| Account **owns** Meal Record | 1 : 0..* | 선택 | 본인만 접근 (A-04) |
| Meal Record **contains** Food Item | 1 : 1..* | 필수 | 구성 (Meal Record 삭제 시 함께 사라짐) |
| Meal Record **shows** Meal Photo | 1 : 0..1 | 선택 | Meal Photo는 최대 1개 Meal Record에 연결 |
| Account **consumes** Daily Recognition Usage | 1 : 0..* (날짜별 1) | 선택 | |
| Meal Record **is aggregated into** Daily Intake | N : 1 (Meal Date 기준) | - | 계산 관계 (BC-05) |
| Daily Intake **is compared with** Daily Calorie Goal (해당 날짜 적용 값) | N : 1 | - | 계산 관계 |
| Monthly Eating Habit **summarizes** Daily Intake | 1 : 28..31 | - | 계산 관계 |
| Account Deletion **leaves** Account Deletion Record | 1 : 1 | 필수 | WA-40 |
| Cleanup Task **targets** Meal Photo / Account | N : 1 | 필수 | 식별자만 참조 |
| Release Package **is verified by** Verification Record | 1 : 0..1 | 선택 | Test Host 통과 시 |
| Deployment Run **installs** Release Package | N : 1 | 필수 | |

## 4. 생명주기

| Entity | 생성 (언제·누가·Use Case) | 거치는 상태 | 삭제·종료 | 삭제 후 보존 |
|---|---|---|---|---|
| Account | SNS 첫 로그인 동의 시(`ACTIVE`) 또는 Email Sign Up 시(`PENDING_VERIFICATION`) — User, UC-AUTH-001, 002 | `PENDING_VERIFICATION` → `ACTIVE` → `DELETING` | Account Deletion 정리 완료 시 제거 (UC-USER-002). 미인증 Account 정리 기간은 TBD (BR-AUTH-020, OQ-DOMAIN-005) | Account Deletion Record (Account ID·삭제 일시)만. Backup 안 데이터는 14일 만료 시 소멸 (WA-40, WA-35) |
| Login Session | 로그인 성공 시 — Server System, UC-AUTH-001, 003 | `ACTIVE` ↔ (갱신) → `EXPIRED` / `REVOKED` | 만료·Logout·Account Deletion | 보존 기간 TBD (TASK-00000006) |
| Email Link | Email Sign Up, 재발송, 비밀번호 재설정 요청 — UC-AUTH-002, 004 | `ISSUED` → `USED` / `EXPIRED` / `SUPERSEDED` | 사용·만료 | 보존 기간 TBD (TASK-00000006). Account Deletion 시 함께 삭제 |
| Account Deletion Record | Account Deletion 최종 확인 시 — Server System, UC-USER-002 | 없음 (불변) | 삭제 시점 TBD (Backup 보관 기간 14일 이후 필요 없음, OQ-DOMAIN-009) | - |
| Daily Calorie Goal | Account 등록 시 — Server System (`AccountRegistered`) | 없음 (값 변경) | Account Deletion | 없음 |
| Meal Recording Draft | Meal Photo 확정, Manual Entry 시작, Direct Entry 시작 — User, UC-MEAL-001 | 4절 상태 전이 | `SAVED` / `DISCARDED`. App 종료 시 폐기 (WA-24) | 없음 (복원하지 않음) |
| Meal Photo | Server System이 사진을 받을 때 — UC-MEAL-001 | `TEMPORARY` → `ATTACHED` / `DISCARD_PENDING` | Meal Record 삭제, Draft 폐기, Account Deletion 후 정리 | 없음 (운영 저장소에서 삭제, NFR-PRIV-005). Backup 포함 여부 TBD (NFR-BACKUP-002) |
| Meal Record | 저장 — User, UC-MEAL-001 | `SAVED` (수정 시 version 증가) | User 삭제(UC-MEAL-004), Account Deletion | 없음 (Backup 14일 만료 시 소멸, WA-40) |
| Food Item | Meal Record 저장·수정 시 | 없음 | 수정에서 제외, Meal Record 삭제 | 없음 |
| Cleanup Task | 삭제 실패·임시 Meal Photo 폐기 시 — Server System | `PENDING` → `DONE` / `NEEDS_OPERATOR` | `DONE` | 보존 기간 TBD (NFR-OBS-005) |
| Daily Recognition Usage | 그 날짜 첫 AI 호출 반영 시 — Server System | 없음 (사용 수 증가) | 지난 날짜는 판정에 쓰지 않음. 보존 기간 TBD. Account Deletion 시 삭제 | 없음 |
| Daily AI Call Usage | 그 날짜 첫 AI 호출 시 | 없음 | 보존 기간 TBD (NFR-OPER-003 사용량 확인) | - |
| Release Package | Operator, UC-OPS-001 | `BUILT` → `VERIFIED` | 보관 개수 TBD (NFR-RECOVERY-002 : 이전 버전 1개 이상 유지) | - |
| Verification Record | Test Host 확인 통과 시 — Operator, UC-OPS-004 | 없음 | 보존 기간 TBD | - |
| Deployment Run | 배포·되돌리기 시작 — Operator, UC-OPS-002, 003 | `IN_PROGRESS` → `SUCCEEDED` / `FAILED` / `CANCELLED` | 종료 | 기록 유지 (NFR-AUDIT-001) |

## 5. 전체 모델 다이어그램

```mermaid
classDiagram
    direction LR
    class Account {
        accountId
        status
        loginMethod
        emailCredential
        consents
    }
    class LoginSession {
        sessionId
        status
        expiresAt
    }
    class EmailLink {
        linkId
        purpose
        status
        expiresAt
    }
    class AccountDeletionRecord {
        accountId
        deletedAt
    }
    class DailyCalorieGoal {
        currentValue
        changeHistory
    }
    class MealRecordingDraft {
        draftId
        entryMethod
        status
        recognitionResult
        mealDateTime
    }
    class MealPhoto {
        mealPhotoId
        status
        attributes
    }
    class MealRecord {
        mealRecordId
        entryMethod
        mealDateTime
        mealDate
        total
        version
    }
    class FoodItem {
        name
        quantity
        nutrition
        valueSource
    }
    class DailyRecognitionUsage {
        usageDate
        usedCount
    }
    class CleanupTask {
        kind
        targetId
        status
        attemptCount
    }
    class DailyIntake {
        <<계산 결과>>
        mealDate
        totalNutrition
        recordCount
    }
    class MonthlyEatingHabit {
        <<계산 결과>>
        yearMonth
        achievementDays
        macroRatio
        timeSlotDistribution
    }
    Account "1" --> "0..*" LoginSession : holds
    Account "1" --> "0..*" EmailLink : receives
    Account "1" --> "1" DailyCalorieGoal : has
    Account "1" --> "0..*" MealRecord : owns
    Account "1" --> "0..*" DailyRecognitionUsage : consumes
    Account "1" ..> "1" AccountDeletionRecord : leaves on deletion
    MealRecordingDraft "1" --> "0..1" MealPhoto : uses
    MealRecordingDraft "1" --> "0..1" MealRecord : produces
    MealRecord "1" *-- "1..*" FoodItem : contains
    MealRecord "1" --> "0..1" MealPhoto : shows
    CleanupTask ..> MealPhoto : targets
    MealRecord "0..*" ..> "1" DailyIntake : aggregated into
    DailyCalorieGoal ..> DailyIntake : compared with
    DailyIntake "28..31" ..> "1" MonthlyEatingHabit : summarized by
```

BC-06(Release Package, Verification Record, Deployment Run)은 User 데이터와 관계가 없어 별도로 그린다.

```mermaid
classDiagram
    class ReleasePackage {
        releaseVersion
        integrityValue
        status
    }
    class VerificationRecord {
        releaseVersion
        integrityValue
        hostRole
        verifiedAt
    }
    class DeploymentRun {
        hostRole
        kind
        releaseVersion
        previousVersion
        status
    }
    ReleasePackage "1" --> "0..1" VerificationRecord : verified by
    DeploymentRun "0..*" --> "1" ReleasePackage : installs
```
