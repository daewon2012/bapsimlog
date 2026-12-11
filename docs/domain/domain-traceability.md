# 밥심로그 Domain Traceability

- 작성 : TASK-00000005 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/domain.md` 13절
- 1절은 Functional Requirement 68개 전부를 Rule·Aggregate·개념·Event에 연결한다. 2절은 Business Rule 84개 전부의 적용 대상과 출처(2절은 `business-rules.md`에서 Script로 생성). 3절은 Use Case 19개.
- "(계산)"은 BC-05의 계산 결과로, Aggregate가 아니라 AG-08 Meal Record·AG-05 Daily Calorie Goal에서 계산한다.

## 1. Requirement → Rule → Aggregate

| Requirement | Use Case | Business Rule | Aggregate | Entity / VO | Event |
|---|---|---|---|---|---|
| FR-AUTH-001 | UC-AUTH-001 | BR-AUTH-001 | AG-01 Account | Account, Login Method | - |
| FR-AUTH-002 | UC-AUTH-001 | BR-AUTH-002 | AG-01, AG-02 | Login Method, Login Session | - |
| FR-AUTH-003 | UC-AUTH-001 | BR-AUTH-003, BR-AUTH-008, BR-USER-002 | AG-01, AG-05 | Account, Consent, Daily Calorie Goal | AccountRegistered |
| FR-AUTH-004 | UC-AUTH-001, UC-AUTH-002, UC-AUTH-004 | BR-AUTH-004, BR-AUTH-005, BR-AUTH-012 | AG-01, AG-03 | Account, Login Method, Email Address | AccountRegistered |
| FR-AUTH-005 | UC-AUTH-002 | BR-AUTH-005 ~ 008, BR-USER-002 | AG-01, AG-05 | Account, Email Address, Password Credential, Consent | AccountRegistered, EmailVerificationRequested |
| FR-AUTH-006 | UC-AUTH-002 | BR-AUTH-009, BR-AUTH-010, BR-AUTH-020 | AG-01, AG-03 | Account, Email Link | EmailVerificationRequested, EmailVerified, UnverifiedAccountExpired |
| FR-AUTH-007 | UC-AUTH-002, UC-AUTH-003 | BR-AUTH-011 | AG-03 | Email Link | EmailVerificationRequested |
| FR-AUTH-008 | UC-AUTH-003 | BR-AUTH-013, BR-AUTH-014 | AG-01, AG-02 | Account, Password Credential, Login Session | - |
| FR-AUTH-009 | UC-AUTH-003 | BR-AUTH-009 | AG-01 | Account | - |
| FR-AUTH-010 | UC-AUTH-004 | BR-AUTH-011, BR-AUTH-012 | AG-03 | Email Link | PasswordResetRequested |
| FR-AUTH-011 | UC-AUTH-004 | BR-AUTH-007, BR-AUTH-010, BR-AUTH-021 | AG-01, AG-03 | Password Credential, Email Link | PasswordChanged |
| FR-AUTH-012 | UC-AUTH-002, UC-AUTH-004 | BR-AUTH-010 | AG-03 | Email Link | EmailVerified, PasswordChanged |
| FR-AUTH-013 | UC-AUTH-005 | BR-AUTH-018 | AG-02 | Login Session | - |
| FR-AUTH-014 | UC-AUTH-010, UC-MEAL-002 | BR-AUTH-015, BR-AUTH-016 | AG-02 (모든 소유 Aggregate의 accountId) | Login Session | - |
| FR-AUTH-015 | UC-AUTH-010 | BR-AUTH-017 | AG-02 | Login Session | - |
| FR-AUTH-016 | UC-AUTH-010, UC-USER-002 | BR-AUTH-019 | AG-01, AG-02 | Account, Login Session | AccountDeletionRequested |
| FR-AUTH-017 | UC-AUTH-010 | BR-AUTH-018 | AG-02 | Login Session | - |
| FR-USER-001 | UC-USER-001 | BR-USER-001, BR-USER-003, BR-COM-002 | AG-05 | Daily Calorie Goal, Calorie Goal Value, Goal Change | DailyCalorieGoalChanged |
| FR-USER-002 | UC-USER-001 | BR-USER-002 | AG-05 | Daily Calorie Goal, Calorie Goal Value | DailyCalorieGoalChanged |
| FR-USER-003 | UC-USER-002 | BR-USER-004, BR-USER-006, BR-AUTH-019 | AG-01 | Account | AccountDeletionRequested |
| FR-USER-004 | UC-USER-002 | BR-USER-005, BR-USER-010, BR-USER-011 | AG-01, AG-02, AG-04, AG-05, AG-06, AG-07, AG-08, AG-10 | Account, Account Deletion Record, Login Session, Meal Record, Meal Photo, Daily Calorie Goal | AccountDeletionRequested, AccountDataPurged, AccountDeleted |
| FR-USER-005 | UC-USER-002 | BR-USER-008 | AG-01, AG-09 | Login Method, Cleanup Task | AccountDeletionRequested, CleanupTaskExhausted |
| FR-USER-006 | UC-USER-002 | BR-USER-007, BR-USER-009 | AG-01, AG-09 | Account, Cleanup Task | AccountDataPurged, CleanupTaskExhausted |
| FR-MEAL-001 | UC-MEAL-001 | BR-MEAL-001, BR-MEAL-004, BR-MEAL-013 | AG-06, AG-07 | Meal Photo, Photo Attributes, Meal Recording Draft | - |
| FR-MEAL-002 | UC-MEAL-001 | BR-MEAL-001, BR-MEAL-013 | AG-06, AG-07 | Meal Photo, Photo Attributes, Meal DateTime | - |
| FR-MEAL-003 | UC-MEAL-001 | 도메인 규칙 없음 (기기 권한 처리는 Mobile App). 대체 기록 방법은 Entry Method로 반영 | AG-06 | Entry Method | - |
| FR-MEAL-004 | UC-MEAL-001 | BR-MEAL-001, BR-MEAL-002, BR-MEAL-003, BR-MEAL-028 | AG-07 | Meal Photo, Photo Attributes | - |
| FR-MEAL-005 | UC-MEAL-001 | BR-MEAL-005, BR-MEAL-006, BR-MEAL-027 | AG-06 | Recognition Result, Food Item Value, Nutrition | FoodRecognized |
| FR-MEAL-006 | UC-MEAL-001, UC-MEAL-002 | BR-MEAL-007 | AG-06, AG-08 | Value Source | - |
| FR-MEAL-007 | UC-MEAL-001 | BR-MEAL-005, BR-MEAL-025, BR-MEAL-028 | AG-06, AG-10 | Meal Recording Draft | FoodRecognitionFailed |
| FR-MEAL-008 | UC-MEAL-001, UC-MEAL-003 | BR-MEAL-025, BR-MEAL-028, BR-MEAL-031 | AG-06 | Meal Recording Draft | FoodRecognitionUnavailable |
| FR-MEAL-009 | UC-MEAL-001 | BR-MEAL-006, BR-MEAL-008, BR-MEAL-009, BR-MEAL-024 | AG-06 | Recognition Result, Food Item Value | FoodRecognized |
| FR-MEAL-010 | UC-MEAL-001 | BR-MEAL-006, BR-MEAL-012, BR-MEAL-024 | AG-06 | Recognition Result, Food Item Value | FoodRecognized |
| FR-MEAL-011 | UC-MEAL-001 | BR-MEAL-008, BR-MEAL-009, BR-MEAL-018, BR-MEAL-028 | AG-06, AG-08 | Entry Method, Food Name, Food Quantity | FoodRecognized |
| FR-MEAL-012 | UC-MEAL-001, UC-MEAL-003 | BR-MEAL-027, BR-MEAL-028, BR-MEAL-029, BR-MEAL-030 | AG-10, AG-11 | Daily Recognition Usage, Recognition Limit, Daily AI Call Usage, Daily AI Call Cap | RecognitionLimitReached, DailyAICallCapReached |
| FR-MEAL-013 | UC-MEAL-001, UC-MEAL-003 | BR-MEAL-013, BR-MEAL-015, BR-MEAL-016 | AG-06, AG-08 | Meal DateTime, User Time Zone, Meal Date | MealRecordCorrected |
| FR-MEAL-014 | UC-MEAL-001, UC-MEAL-003 | BR-MEAL-008, BR-MEAL-009, BR-MEAL-010, BR-MEAL-011, BR-MEAL-014 | AG-06, AG-08 | Food Name, Food Quantity, Calorie, Macro, Meal DateTime | - |
| FR-MEAL-015 | UC-MEAL-001 | BR-MEAL-006, BR-MEAL-012, BR-MEAL-017, BR-MEAL-018, BR-COM-002 | AG-06, AG-07, AG-08 | Meal Record, Food Item, Meal Photo | MealRecordSaved |
| FR-MEAL-016 | UC-MEAL-001 | BR-MEAL-019 | AG-06, AG-07, AG-09 | Meal Recording Draft, Meal Photo, Cleanup Task | MealRecordingDraftDiscarded |
| FR-MEAL-017 | UC-MEAL-002 | BR-AUTH-016, BR-MEAL-007, BR-MEAL-022 | AG-08 | Meal Record, Food Item | - (조회) |
| FR-MEAL-018 | UC-MEAL-003 | BR-MEAL-012, BR-MEAL-020, BR-MEAL-021, BR-MEAL-024, BR-COM-002 | AG-08 | Meal Record, Food Item | MealRecordCorrected |
| FR-MEAL-019 | UC-MEAL-004 | BR-MEAL-022, BR-MEAL-023 | AG-07, AG-08, AG-09 | Meal Record, Meal Photo, Cleanup Task | MealRecordDeleted |
| FR-MEAL-020 | UC-MEAL-001 (A9) | BR-MEAL-007, BR-MEAL-010, BR-MEAL-011, BR-MEAL-012, BR-MEAL-025, BR-MEAL-026, BR-INTAKE-002 | AG-06, AG-08 | Entry Method, Value Source, Calorie, Macro | MealRecordSaved |
| FR-INTAKE-001 | UC-INTAKE-001 | BR-INTAKE-001, BR-INTAKE-002, BR-MEAL-016 | (계산) AG-08 | Daily Intake, Meal Date, Nutrition | MealRecordSaved (반응) |
| FR-INTAKE-002 | UC-INTAKE-001, UC-USER-001 | BR-INTAKE-003, BR-INTAKE-004, BR-USER-003 | (계산) AG-05 | Goal Comparison, Goal Change | DailyCalorieGoalChanged (반응) |
| FR-INTAKE-003 | UC-INTAKE-001, UC-MEAL-002 | BR-INTAKE-001, BR-MEAL-016 | AG-08 | Meal Record, Meal DateTime | - |
| FR-INTAKE-004 | UC-INTAKE-001, UC-INTAKE-002 | BR-INTAKE-001 (미래 날짜 조회 TBD, OQ-007) | (계산) | Daily Intake, Meal Date | - |
| FR-INTAKE-005 | UC-INTAKE-001 | BR-INTAKE-011 | (계산) | Daily Intake | - |
| FR-INTAKE-006 | UC-INTAKE-001, UC-INTAKE-002, UC-MEAL-001 | BR-INTAKE-006, BR-INTAKE-009 | (계산) | Daily Intake, User Time Zone | MealRecordSaved, MealRecordCorrected, MealRecordDeleted, DailyCalorieGoalChanged (반응) |
| FR-INTAKE-007 | UC-INTAKE-002 | BR-INTAKE-006, BR-INTAKE-009 | (계산) | Monthly Eating Habit, Year Month | - |
| FR-INTAKE-008 | UC-INTAKE-002 | BR-INTAKE-004, BR-INTAKE-005 | (계산) AG-05 | Monthly Eating Habit, Goal Comparison | - |
| FR-INTAKE-009 | UC-INTAKE-002 | BR-INTAKE-002, BR-INTAKE-007 | (계산) | Macro Ratio, Nutrition | - |
| FR-INTAKE-010 | UC-INTAKE-002 | BR-INTAKE-010 | (계산) | Monthly Eating Habit, Meal Date | - |
| FR-INTAKE-011 | UC-INTAKE-002 | BR-INTAKE-008 | (계산) | Meal Time Slot | - |
| FR-INTAKE-012 | UC-INTAKE-002 | BR-INTAKE-006 | (계산) | Year Month | - |
| FR-INTAKE-013 | UC-INTAKE-002 | BR-INTAKE-011 | (계산) | Monthly Eating Habit | - |
| FR-OPS-001 | UC-OPS-001 | BR-OPS-001 | AG-12 | Release Package, Release Version, Integrity Value | ReleasePackageBuilt |
| FR-OPS-002 | UC-OPS-001 | BR-OPS-001 | AG-12 | Release Version | - |
| FR-OPS-003 | UC-OPS-002 | BR-OPS-002, BR-OPS-004 | AG-13 | Deployment Run, Host Role | ServerSystemDeployed, DeploymentFailed |
| FR-OPS-004 | UC-OPS-002 | BR-OPS-003, BR-OPS-004 | AG-12, AG-13 | Verification Record, Release Package | - |
| FR-OPS-005 | UC-OPS-002 | 도메인 규칙 없음 (Host 사전 점검·환경 설정 배치는 배포 설계 대상) | AG-13 | Host Role | - |
| FR-OPS-006 | UC-OPS-003 | BR-OPS-006, BR-OPS-008 | AG-13 | Deployment Run | DeploymentRolledBack, DeploymentFailed |
| FR-OPS-007 | UC-OPS-002, UC-OPS-003 | BR-OPS-005 | AG-13 | Deployment Run | - |
| FR-OPS-008 | UC-OPS-004 | BR-OPS-007 | AG-12 | Verification Record | ReleasePackageVerified |
| FR-OPS-009 | UC-OPS-005 | 도메인 대상 아님 (외부 App Distribution Platform이 수행, 밥심로그가 보관하는 상태 없음) | - | - | - |
| FR-COM-001 | (공통) | BR-COM-002 (실패 시 변경 없음). 통신 오류 안내·수동 재시도는 Mobile App 처리, Offline 저장 없음 (WA-05) | 모든 Aggregate | - | - |
| FR-COM-002 | (공통) | BR-COM-002 | 모든 Aggregate | - | - |
| FR-COM-003 | UC-OPS-005 | BR-COM-001 | - | App Version | - |

연결 결과 : FR 68 / 68. Business Rule이 없는 FR 3개(FR-MEAL-003, FR-OPS-005, FR-OPS-009)는 도메인 규칙이 아닌 기기·배포 절차이며, FR-MEAL-003·FR-OPS-005는 개념(Entry Method, Host Role)에 연결했다.

### 1.1 Non-Functional Requirement 중 도메인 규칙으로 반영한 것

| NFR | 반영 Rule / 개념 |
|---|---|
| NFR-SEC-001, 002 | BR-AUTH-015, BR-AUTH-016 |
| NFR-SEC-004, 005, 006, 007, 011, 012 | BR-AUTH-007, 013, 014, 011, 017, 010 (값 TBD) |
| NFR-PRIV-001 | BR-AUTH-008, Consent |
| NFR-PRIV-002 | Domain Event 포함 정보 원칙, Cleanup Task.targetId |
| NFR-PRIV-005, NFR-BACKUP-004, NFR-AUDIT-002 | BR-USER-005, BR-USER-010, Account Deletion Record |
| NFR-REL-001 | BR-MEAL-017 |
| NFR-REL-002 | BR-MEAL-022, BR-USER-006, BR-USER-001 |
| NFR-REL-003 | BR-AUTH-003, BR-AUTH-005 |
| NFR-REL-004 | BR-COM-002, BR-MEAL-018 |
| NFR-REL-006, NFR-OPER-005 | BR-USER-009, Cleanup Task |
| NFR-REL-007 | BR-MEAL-003 |
| NFR-INTEG-001 | BR-INTAKE-009 |
| NFR-INTEG-002 | BR-MEAL-021 |
| NFR-INTEG-003 | BR-MEAL-015, BR-MEAL-016 |
| NFR-INTEG-004 | BR-MEAL-006, Nutrition |
| NFR-PERF-003, NFR-COMP-007 | BR-MEAL-001, BR-MEAL-002 |
| NFR-OPER-002, 003 | BR-MEAL-027, BR-MEAL-030 |
| NFR-MAIN-001 | AI 응답 변환 계층 (BC-03), BR-MEAL-005 |
| NFR-MAIN-002 | Context 정의 (App Variant 무관, WA-15), App Version |
| NFR-MAIN-005 | BR-COM-001 |
| NFR-AUDIT-001 | Deployment Run, Verification Record |
| NFR-RECOVERY-002 | BR-OPS-006 |
| NFR-DEPLOY-004 | BR-OPS-001 |

## 2. Business Rule → 적용 대상 → 출처

모든 Rule이 하나 이상의 Entity / VO에 적용되고 하나 이상의 Requirement 또는 결정(WA·AS·DA)에 근거한다. 근거가 작업 가정(DA)인 Rule은 [assumptions.md](assumptions.md)에 기록했다.

| Rule | 이름 | 분류 | 적용 대상 | 출처 | Status |
|---|---|---|---|---|---|
| BR-AUTH-001 | 기기 OS별 Login Method | 판정 / 정책 | Login Method.provider | FR-AUTH-001, UC-AUTH-001, WA-02, WA-27 | Active |
| BR-AUTH-002 | SNS 인증 결과 검증 | 검증 | Login Method (SNS) 식별 | FR-AUTH-002, UC-AUTH-001 | Active |
| BR-AUTH-003 | Login Method 하나에 Account 하나 | 불변 조건 | Account.loginMethod | FR-AUTH-003 AC-4, NFR-REL-003 | Active |
| BR-AUTH-004 | Login Method별 별도 Account | 불변 조건 | Account.loginMethod | FR-AUTH-004, UC-AUTH-001 E4, WA-23 | Active |
| BR-AUTH-005 | Email Login Account의 Email 유일성 | 불변 조건 | Account.emailCredential.email | FR-AUTH-005 AC-3·4, FR-AUTH-004, NFR-REL-003 | Active |
| BR-AUTH-006 | Email 주소 형식 | 검증 | Email Address | FR-AUTH-005 AC-2, UC-AUTH-002 | Active |
| BR-AUTH-007 | 비밀번호 규칙 | 검증 | Password Credential | FR-AUTH-005, FR-AUTH-011 AC-3 | Active |
| BR-AUTH-008 | 필수 동의 후 Account 생성 | 판정 / 정책 | Account.consents | FR-AUTH-003, FR-AUTH-005, NFR-PRIV-001, AS-04 | Active |
| BR-AUTH-009 | Email 인증 전 로그인 불가 | 상태 전이 조건 | Account.status, Login Session 발급 | FR-AUTH-006, FR-AUTH-009, WA-19 | Active |
| BR-AUTH-010 | Email Link 유효성 | 상태 전이 조건 | Email Link.status, expiresAt, purpose | FR-AUTH-006 AC-3, FR-AUTH-011 AC-2, FR-AUTH-012 | Active |
| BR-AUTH-011 | 메일 발송 요청 제한 | 시간 규칙 | Email Link 발급 | FR-AUTH-007, FR-AUTH-010 AC-3 | Active |
| BR-AUTH-012 | Email Link 대상과 존재 비노출 | 판정 / 정책 | Email Link (PASSWORD_RESET) | FR-AUTH-010 AC-1·2, FR-AUTH-004 AC-2, NFR-SEC-005 | Active |
| BR-AUTH-013 | 로그인 실패 응답 구분 없음 | 판정 / 정책 | Email Login | FR-AUTH-008 AC-2, NFR-SEC-005 | Active |
| BR-AUTH-014 | 로그인 반복 실패 제한 | 시간 규칙 | Email Login | FR-AUTH-008, NFR-SEC-006 | Active |
| BR-AUTH-015 | 유효한 Login Session 필수 | 판정 / 정책 | 모든 User 요청 | FR-AUTH-014 AC-1·3, NFR-SEC-001, WA-05 | Active |
| BR-AUTH-016 | 본인 데이터만 접근 | 불변 조건 | 모든 소유 데이터의 accountId | FR-AUTH-014 AC-2, NFR-SEC-002, A-04 | Active |
| BR-AUTH-017 | Login Session 만료와 갱신 | 상태 전이 조건 | Login Session.status, expiresAt, renewableUntil | FR-AUTH-015, UC-AUTH-010 A1·E1 | Active |
| BR-AUTH-018 | Logout은 해당 Login Session만 종료 | 판정 / 정책 | Login Session | FR-AUTH-013, FR-AUTH-017, WA-28 | Active |
| BR-AUTH-019 | 삭제 중·삭제된 Account 요청 거부 | 상태 전이 조건 | Account.status, Login Session | FR-AUTH-016, FR-USER-003 (삭제 중 다른 기능 거부), FR-USER-006 AC-1, AS-06 | Active |
| BR-AUTH-020 | 미인증 Account 정리 | 시간 규칙 | Account.status, createdAt | FR-AUTH-006 ("미인증 Account 정리 정책은 TBD (TASK-00000005)") | Active |
| BR-AUTH-021 | 새 비밀번호 설정 후 이전 비밀번호 무효 | 판정 / 정책 | Account.emailCredential, Email Link | FR-AUTH-011 AC-1, UC-AUTH-004 | Active |
| BR-USER-001 | Daily Calorie Goal 허용 범위 | 검증 | Calorie Goal Value | FR-USER-001 AC-3·5, UC-USER-001, WA-31 | Active |
| BR-USER-002 | Daily Calorie Goal 기본값 | 판정 / 정책 | Daily Calorie Goal.currentValue | FR-USER-002, FR-AUTH-003 AC-2, FR-INTAKE-005 AC-1, WA-11 | Active |
| BR-USER-003 | Daily Calorie Goal 적용 날짜 | 판정 / 정책 | Daily Calorie Goal.changeHistory (Goal Change) | FR-USER-001 Basis, FR-INTAKE-002, FR-INTAKE-008 ("과거 날짜 Goal 적용 방식 TBD (TASK-00000005)") | Active |
| BR-USER-004 | Account Deletion 최종 확인 | 상태 전이 조건 | Account.status (`ACTIVE` → `DELETING`) | FR-USER-003 AC-2, UC-USER-002, WA-13 | Active |
| BR-USER-005 | Account Deletion 삭제 범위 | 불변 조건 | Account 소유 데이터 전체 | FR-USER-004 AC-1·2, NFR-PRIV-005, NFR-BACKUP-004, WA-13, WA-16, WA-40 | Active |
| BR-USER-006 | Account Deletion 단일 처리 | 판정 / 정책 | Account.status | FR-USER-003 AC-3, NFR-REL-002 | Active |
| BR-USER-007 | 삭제 처리 중 Account 복귀 금지 | 상태 전이 조건 | Account.status | FR-USER-006 AC-3, WA-30 | Active |
| BR-USER-008 | SNS 연결 해제 실패는 삭제를 막지 않음 | 판정 / 정책 | Account (SNS), Cleanup Task | FR-USER-005 AC-1·2, UC-USER-002 E1 | Active |
| BR-USER-009 | 삭제 실패분 재시도와 Operator 확인 | 판정 / 정책 | Cleanup Task | FR-USER-006 AC-2, FR-MEAL-016, FR-MEAL-019, NFR-REL-006, NFR-OPER-005, WA-30 | Active |
| BR-USER-010 | 삭제 기록 내용 제한 | 불변 조건 | Account Deletion Record | NFR-AUDIT-002, NFR-PRIV-005, WA-40 | Active |
| BR-USER-011 | 삭제 후 재가입은 새 Account | 판정 / 정책 | Account 생성 | FR-USER-004 AC-3 | Active |
| BR-MEAL-001 | Meal Photo 형식 | 검증 | Meal Photo.attributes.format | FR-MEAL-004 AC-1, NFR-PERF-003, NFR-COMP-007, WA-36 | Active |
| BR-MEAL-002 | Meal Photo 크기 | 검증 | Meal Photo.attributes.size | FR-MEAL-004 AC-1·2, NFR-PERF-003, WA-36 | Active |
| BR-MEAL-003 | 손상된 Meal Photo 거부 | 검증 | Meal Photo | FR-MEAL-004, NFR-REL-007 | Active |
| BR-MEAL-004 | 식사 기록 진행당 Meal Photo 1장 | 불변 조건 | Meal Recording Draft.mealPhotoId | FR-MEAL-001 AC-2, FR-MEAL-002 ("사진 한 장"), UC-MEAL-001 A7, DA-10 | Active |
| BR-MEAL-005 | Recognition Result 정상성 | 검증 | Recognition Result, Food Item Value | FR-MEAL-005 AC-2·4, FR-MEAL-007, UC-MEAL-001 E2 | Active |
| BR-MEAL-006 | 합계 계산 | 계산 | Recognition Result.total, Meal Record.total | FR-MEAL-005 AC-3, FR-MEAL-009, 010, NFR-INTEG-004 | Active |
| BR-MEAL-007 | 값 출처 구분 | 판정 / 정책 | Food Item.valueSource, Food Item Value.valueSource | FR-MEAL-006, FR-MEAL-020 AC-6, CR-04, RC-09, AS-08 | Active |
| BR-MEAL-008 | 음식 이름 | 검증 | Food Name | FR-MEAL-014 AC-1·2, FR-MEAL-011, FR-MEAL-020, UC-MEAL-001 E6, WA-36 | Active |
| BR-MEAL-009 | 음식 양 | 검증 | Food Quantity | FR-MEAL-014 AC-1, FR-MEAL-011, UC-MEAL-001 E6, WA-36 | Active |
| BR-MEAL-010 | Calorie 값 | 검증 | Calorie (Food Item.nutrition) | FR-MEAL-020 AC-5, FR-MEAL-005 AC-4, WA-39 | Active |
| BR-MEAL-011 | Macro 값과 입력 없음 | 검증 | Macro (Food Item.nutrition) | FR-MEAL-020 AC-4, FR-MEAL-005, D-03, AS-08 | Active |
| BR-MEAL-012 | Food Item 최소 1개 | 불변 조건 | Meal Record.foodItems, Recognition Result | FR-MEAL-010 AC-3, FR-MEAL-020, AS-03 | Active |
| BR-MEAL-013 | 식사 일시 기본값 | 판정 / 정책 | Meal Recording Draft.mealDateTime | FR-MEAL-013 AC-1 ~ 3, WA-21, WA-29, AS-05, AS-08 | Active |
| BR-MEAL-014 | 식사 일시 허용 범위 | 검증 | Meal DateTime | FR-MEAL-013, FR-MEAL-014, UC-MEAL-003 E3 | Active |
| BR-MEAL-015 | 식사 일시 저장 기준 | 불변 조건 | Meal DateTime | FR-MEAL-013, NFR-INTEG-003, WA-22 | Active |
| BR-MEAL-016 | Meal Date 계산 | 계산 | Meal Record.mealDate | FR-MEAL-013 ("과거 기록 집계 기준은 TBD, TASK-00000005"), FR-INTAKE-001 AC-3, NFR-INTEG-003, WA-22 | Active |
| BR-MEAL-017 | 식사 기록 진행당 Meal Record 1건 | 불변 조건 | Meal Record.sourceDraftId, Meal Recording Draft.savedMealRecordId | FR-MEAL-015 AC-3·4, NFR-REL-001, UC-MEAL-001 E7 | Active |
| BR-MEAL-018 | Meal Photo와 Meal Record 연결 | 불변 조건 | Meal Record.mealPhotoId, Meal Photo.status | FR-MEAL-015, FR-MEAL-011 AC-2·3, NFR-REL-004 | Active |
| BR-MEAL-019 | 저장 전 취소·이탈 시 폐기 | 시간 규칙 | Meal Recording Draft.status, Meal Photo.status | FR-MEAL-016 AC-1 ~ 3, UC-MEAL-001 A6, WA-24, WA-05 | Active |
| BR-MEAL-020 | 저장된 Meal Record의 Meal Photo 변경 금지 | 불변 조건 | Meal Record.mealPhotoId | FR-MEAL-018 AC-3 | Active |
| BR-MEAL-021 | 동시 수정 충돌 | 상태 전이 조건 | Meal Record.version | FR-MEAL-018 AC-2, NFR-INTEG-002, WA-28 | Active |
| BR-MEAL-022 | Meal Record 삭제 멱등 | 판정 / 정책 | Meal Record | FR-MEAL-019 AC-2, FR-MEAL-017 AC-2, NFR-REL-002 | Active |
| BR-MEAL-023 | Meal Record 삭제 시 Meal Photo 삭제 | 판정 / 정책 | Meal Photo.status, Cleanup Task | FR-MEAL-019 AC-3, WA-16 | Active |
| BR-MEAL-024 | Food Item 재계산 | 판정 / 정책 | Food Item, Food Item Value, Recognition Result | FR-MEAL-009 AC-1 ~ 3, FR-MEAL-010, FR-MEAL-018, UC-MEAL-001 A2·A3, WA-08 | Active |
| BR-MEAL-025 | Direct Entry 제공 조건 | 판정 / 정책 | Meal Recording Draft (`DIRECT_ENTRY` 전환) | FR-MEAL-020, FR-MEAL-007, FR-MEAL-008, FR-MEAL-012 AC-5, UC-MEAL-001 A9, WA-39 | Active |
| BR-MEAL-026 | Direct Entry는 AI를 쓰지 않음 | 불변 조건 | Meal Recording Draft (`DIRECT_ENTRY`), Daily Recognition Usage | FR-MEAL-020 AC-2·3, WA-39 | Active |
| BR-MEAL-027 | Recognition Limit | 판정 / 정책 | Daily Recognition Usage.usedCount, Recognition Limit | FR-MEAL-012 AC-1·4·5, UC-MEAL-001 E5, NFR-OPER-002, WA-14 | Active |
| BR-MEAL-028 | 사용 수 포함 기준 | 판정 / 정책 | Daily Recognition Usage.usedCount, Daily AI Call Usage.callCount | FR-MEAL-012 AC-2, FR-MEAL-004 AC-2, FR-MEAL-007 AC-3, FR-MEAL-008 AC-2, FR-MEAL-011 AC-4, FR-MEAL-015 AC-4, FR-MEAL-016, WA-25, AS-02 | Active |
| BR-MEAL-029 | Recognition Limit 하루 경계 | 계산 | Daily Recognition Usage.usageDate | FR-MEAL-012 AC-3, WA-22 | Active |
| BR-MEAL-030 | 전체 하루 AI 호출 상한 | 판정 / 정책 | Daily AI Call Usage.callCount, Daily AI Call Cap | FR-MEAL-012, NFR-OPER-003, WA-38 | Active |
| BR-MEAL-031 | AI 서비스 장애 시 결과 없음 | 상태 전이 조건 | Meal Recording Draft.status (`AI_UNAVAILABLE`) | FR-MEAL-008 AC-1 ~ 3, UC-MEAL-001 E3, NFR-AVAIL-004 | Active |
| BR-INTAKE-001 | Daily Intake 계산 | 계산 | Daily Intake | FR-INTAKE-001 AC-1 ~ 3, FR-MEAL-015 AC-1, FR-MEAL-020 AC-1, UC-INTAKE-001 | Active |
| BR-INTAKE-002 | Macro 입력 없음 집계 | 계산 | Nutrition 합계, Daily Intake, Monthly Eating Habit | FR-MEAL-020 AC-4 ("집계 시 처리 규칙은 TASK-00000005"), FR-INTAKE-001 AC-2, FR-INTAKE-009, AS-08 | Active |
| BR-INTAKE-003 | Goal 대비 남은 양·초과량 | 계산 | Goal Comparison | FR-INTAKE-002 AC-1·2, UC-INTAKE-001 | Active |
| BR-INTAKE-004 | 날짜에 적용하는 Goal | 판정 / 정책 | Goal Comparison, Goal Achievement Day | FR-INTAKE-002, FR-INTAKE-008, UC-USER-001 | Active |
| BR-INTAKE-005 | 목표 달성일 판정 | 판정 / 정책 | Goal Achievement Day, Monthly Eating Habit | FR-INTAKE-008 AC-1·2, UC-INTAKE-002 A3, WA-32 | Active |
| BR-INTAKE-006 | 월간 집계 기간 | 시간 규칙 | Year Month, Monthly Eating Habit | FR-INTAKE-012 AC-1·2, UC-INTAKE-002 A1 | Active |
| BR-INTAKE-007 | Macro 비율 | 계산 | Macro Ratio | FR-INTAKE-009 AC-1 ~ 3, WA-37, D-03 | Active |
| BR-INTAKE-008 | 식사 시간대 구간 | 판정 / 정책 | Meal Time Slot | FR-INTAKE-011 AC-1·2, WA-37, AS-09 | Active |
| BR-INTAKE-009 | 집계 일관성 | 불변 조건 | Daily Intake, Monthly Eating Habit | FR-INTAKE-007 AC-1, FR-INTAKE-009 AC-1, FR-INTAKE-011 AC-1, FR-MEAL-013 AC-4, FR-MEAL-018 AC-1, FR-MEAL-019 AC-1, NFR-INTEG-001 | Active |
| BR-INTAKE-010 | 기록 있는 날짜 | 판정 / 정책 | Monthly Eating Habit (달력) | FR-INTAKE-010 AC-1·2, WA-07 | Active |
| BR-INTAKE-011 | 기록 없는 날·달 | 계산 | Daily Intake, Monthly Eating Habit | FR-INTAKE-005 AC-1, FR-INTAKE-013 AC-1, UC-INTAKE-001 A4, UC-INTAKE-002 E1 | Active |
| BR-OPS-001 | Release 버전 유일 | 불변 조건 | Release Package.releaseVersion | FR-OPS-001, FR-OPS-002, NFR-DEPLOY-004 | Active |
| BR-OPS-002 | 무결성 일치 | 검증 | Release Package.integrityValue, Deployment Run | FR-OPS-003 | Active |
| BR-OPS-003 | Test Host 확인 후 Pub·Stage 설치 | 상태 전이 조건 | Deployment Run (hostRole `PUB`, `STAGE`), Release Package.status | FR-OPS-004, NFR-AUDIT-001 | Active |
| BR-OPS-004 | 같은 버전 운영 중이면 중단 | 상태 전이 조건 | Deployment Run (`DEPLOY`) | FR-OPS-004 | Active |
| BR-OPS-005 | Host별 동시 실행 금지 | 상태 전이 조건 | Deployment Run.status | FR-OPS-007 | Active |
| BR-OPS-006 | 되돌리기 대상 필요 | 상태 전이 조건 | Deployment Run (`ROLLBACK`).previousVersion | FR-OPS-006, NFR-RECOVERY-002 | Active |
| BR-OPS-007 | Verification Record 생성 조건 | 판정 / 정책 | Verification Record, Release Package.status (`BUILT` → `VERIFIED`) | FR-OPS-008, NFR-AUDIT-001 | Active |
| BR-OPS-008 | Database 비호환 되돌리기 중단 | 상태 전이 조건 | Deployment Run (`ROLLBACK`) | FR-OPS-006 | Active |
| BR-COM-001 | 최소 지원 App 버전 | 검증 | App Version | FR-COM-003, NFR-MAIN-005 | Active |
| BR-COM-002 | 실패한 Command는 상태를 바꾸지 않음 | 불변 조건 | 모든 Aggregate | FR-COM-002, NFR-REL-004, FR-USER-001 (저장 실패 시 기존 값 유지), FR-MEAL-018 | Active |

## 3. Use Case → Aggregate

| Use Case | Subdomain | Bounded Context | Aggregate | 주요 Rule |
|---|---|---|---|---|
| UC-AUTH-001 SNS Login | SD-06 | BC-01 | AG-01, AG-02, AG-05 | BR-AUTH-001 ~ 004, 008 |
| UC-AUTH-002 Email Sign Up | SD-06 | BC-01 | AG-01, AG-03, AG-05 | BR-AUTH-005 ~ 011, 020 |
| UC-AUTH-003 Email Login | SD-06 | BC-01 | AG-01, AG-02 | BR-AUTH-009, 013, 014 |
| UC-AUTH-004 Email Password Reset | SD-06 | BC-01 | AG-01, AG-03 | BR-AUTH-007, 010 ~ 012, 021 |
| UC-AUTH-005 Logout | SD-06 | BC-01 | AG-02 | BR-AUTH-018 |
| UC-AUTH-010 Authentication Check | SD-06 | BC-01 | AG-02 | BR-AUTH-015 ~ 019 |
| UC-USER-001 Daily Calorie Goal Setting | SD-03 | BC-02 | AG-05 | BR-USER-001 ~ 003 |
| UC-USER-002 Account Deletion | SD-05 | BC-01 (+ BC-02 ~ 04) | AG-01, AG-04, AG-09 외 소유 Aggregate | BR-USER-004 ~ 011 |
| UC-MEAL-001 Meal Recording | SD-01, SD-04, SD-07 | BC-03, BC-04 | AG-06, AG-07, AG-08, AG-10, AG-11 | BR-MEAL-001 ~ 019, 024 ~ 031 |
| UC-MEAL-002 Meal Record Detail View | SD-01 | BC-03 | AG-08 (조회) | BR-AUTH-016, BR-MEAL-007 |
| UC-MEAL-003 Meal Record Correction | SD-01 | BC-03 | AG-08, AG-10 | BR-MEAL-008 ~ 012, 014 ~ 016, 020, 021, 024 |
| UC-MEAL-004 Meal Record Deletion | SD-01, SD-05 | BC-03 | AG-07, AG-08, AG-09 | BR-MEAL-022, 023 |
| UC-INTAKE-001 Daily Intake Review | SD-02 | BC-05 | (계산) | BR-INTAKE-001 ~ 004, 009, 011 |
| UC-INTAKE-002 Monthly Eating Habit Review | SD-02 | BC-05 | (계산) | BR-INTAKE-002, 004 ~ 011 |
| UC-OPS-001 Release Package Build | SD-08 | BC-06 | AG-12 | BR-OPS-001 |
| UC-OPS-002 Server System Deployment | SD-08 | BC-06 | AG-12, AG-13 | BR-OPS-002 ~ 005 |
| UC-OPS-003 Deployment Rollback | SD-08 | BC-06 | AG-13 | BR-OPS-005, 006, 008 |
| UC-OPS-004 Service Health Verification | SD-08 | BC-06 | AG-12 | BR-OPS-007 |
| UC-OPS-005 Mobile App Internal Test Distribution | SD-08 | (외부 Platform) | - | BR-COM-001 (App 버전) |

연결 결과 : Use Case 19 / 19.
