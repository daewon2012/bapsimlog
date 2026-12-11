# 밥심로그 Aggregates (7단계)

- 작성 : TASK-00000005 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/domain.md` 12절
- 원칙 : Aggregate는 하나의 변경 단위에서 불변 조건이 지켜져야 하는 범위다. 작게 유지하고, 다른 Aggregate는 식별자로만 참조하며, 한 Command는 원칙적으로 하나의 Aggregate만 바꾼다. 여러 Aggregate가 함께 바뀌는 곳은 Domain Event로 연결하고, 즉시 일관성이 필요한 곳은 [open-questions.md](open-questions.md) OQ-DOMAIN-010에 기록했다.
- 동시 수정 가능성은 Database 설계의 동시성 제어(`version`) 입력이다.

## 0. 목록

| # | Aggregate | Root | Context | 동시 수정 가능성 |
|---|---|---|---|---|
| AG-01 | Account | Account | BC-01 | 있음 |
| AG-02 | Login Session | Login Session | BC-01 | 낮음 |
| AG-03 | Email Link | Email Link | BC-01 | 있음 |
| AG-04 | Account Deletion Record | Account Deletion Record | BC-01 | 없음 |
| AG-05 | Daily Calorie Goal | Daily Calorie Goal | BC-02 | 있음 |
| AG-06 | Meal Recording Draft | Meal Recording Draft | BC-03 | 있음 |
| AG-07 | Meal Photo | Meal Photo | BC-03 | 있음 |
| AG-08 | Meal Record | Meal Record | BC-03 | 있음 |
| AG-09 | Cleanup Task | Cleanup Task | BC-01, BC-03 | 있음 |
| AG-10 | Daily Recognition Usage | Daily Recognition Usage | BC-04 | 있음 (높음) |
| AG-11 | Daily AI Call Usage | Daily AI Call Usage | BC-04 | 있음 (높음) |
| AG-12 | Release Package | Release Package | BC-06 | 낮음 |
| AG-13 | Deployment Run | Deployment Run | BC-06 | 있음 |

BC-05 Intake Analysis에는 Aggregate가 없다. Daily Intake·Monthly Eating Habit은 AG-08 Meal Record와 AG-05 Daily Calorie Goal에서 계산하는 결과(Value Object)이며 상태를 바꾸는 Command가 없다. Verification Record는 AG-12에 속한다.

```mermaid
flowchart TB
    subgraph BC01["BC-01 Identity & Account"]
        AG01["AG-01 Account"]
        AG02["AG-02 Login Session"]
        AG03["AG-03 Email Link"]
        AG04["AG-04 Account Deletion Record"]
    end
    subgraph BC02["BC-02 User Profile"]
        AG05["AG-05 Daily Calorie Goal"]
    end
    subgraph BC03["BC-03 Meal Recording"]
        AG06["AG-06 Meal Recording Draft"]
        AG07["AG-07 Meal Photo"]
        AG08["AG-08 Meal Record"]
        AG09["AG-09 Cleanup Task"]
    end
    subgraph BC04["BC-04 Recognition Quota"]
        AG10["AG-10 Daily Recognition Usage"]
        AG11["AG-11 Daily AI Call Usage"]
    end
    AG02 -->|accountId| AG01
    AG03 -->|accountId| AG01
    AG05 -->|accountId| AG01
    AG06 -->|mealPhotoId| AG07
    AG08 -->|mealPhotoId| AG07
    AG08 -->|sourceDraftId| AG06
    AG09 -->|targetId| AG07
    AG10 -->|accountId| AG01
    AG06 -.->|"허용 확인 / 사용 반영"| AG10
    AG06 -.-> AG11
```

---

## AG-01 Account Aggregate

| 항목 | 내용 |
|---|---|
| Root | Account |
| 포함 개념 | Account (Entity), Login Method, Email Address, Password Credential, Consent (Value Object) |
| 보장하는 불변 조건 | BR-AUTH-003 (Login Method 하나에 Account 하나), BR-AUTH-004 (Login Method 1개), BR-AUTH-005 (Email 유일), BR-AUTH-006, 007, 008 (필수 동의), BR-AUTH-009, 019, BR-USER-004, 006, 007 (상태 전이) |
| Command | SNS 첫 등록, Email Sign Up, Email 인증 완료, 새 비밀번호 설정, Account Deletion 확정, Account 제거, 미인증 정리 |
| 발생 Event | AccountRegistered, EmailVerified, PasswordChanged, AccountDeletionRequested, AccountDeleted, UnverifiedAccountExpired |
| 참조하는 다른 Aggregate (식별자) | 없음 (다른 Aggregate가 accountId로 참조) |
| 동시 수정 가능성 | 있음 — 같은 SNS 계정·Email의 동시 첫 등록(BR-AUTH-003, 005), 두 기기의 동시 Account Deletion 확정(BR-USER-006). Login Method·Email 유일성은 Aggregate 사이 불변 조건이라 Database 유일 제약 후보 |

## AG-02 Login Session Aggregate

| 항목 | 내용 |
|---|---|
| Root | Login Session |
| 포함 개념 | Login Session (Entity) |
| 보장하는 불변 조건 | BR-AUTH-017 (만료·갱신), BR-AUTH-018 (기기별 독립) |
| Command | 발급, 갱신, Logout, 무효화 (Account Deletion, 비밀번호 변경 정책 TBD) |
| 발생 Event | 없음 (다른 Context가 반응할 사건 아님) |
| 참조하는 다른 Aggregate (식별자) | Account |
| 동시 수정 가능성 | 낮음 — 같은 Login Session의 갱신 요청이 동시에 오는 경우 (갱신 재사용 정책은 TASK-00000006) |

## AG-03 Email Link Aggregate

| 항목 | 내용 |
|---|---|
| Root | Email Link |
| 포함 개념 | Email Link (Entity) |
| 보장하는 불변 조건 | BR-AUTH-010 (유효성, 1회 사용), BR-AUTH-011 (발송 제한), BR-AUTH-012 (대상) |
| Command | 발급, 사용, 만료, 대체 |
| 발생 Event | EmailVerificationRequested, PasswordResetRequested |
| 참조하는 다른 Aggregate (식별자) | Account |
| 동시 수정 가능성 | 있음 — 같은 Link를 두 기기(App, Web 안내 페이지)에서 동시에 여는 경우 한 번만 `USED` |

## AG-04 Account Deletion Record Aggregate

| 항목 | 내용 |
|---|---|
| Root | Account Deletion Record |
| 포함 개념 | Account Deletion Record (Entity) |
| 보장하는 불변 조건 | BR-USER-010 (Account ID·삭제 일시만) |
| Command | 생성 (Account Deletion 확정 시) |
| 발생 Event | 없음 |
| 참조하는 다른 Aggregate (식별자) | Account (제거 후에도 ID만 보관) |
| 동시 수정 가능성 | 없음 (생성 후 불변, Account당 1건) |

## AG-05 Daily Calorie Goal Aggregate

| 항목 | 내용 |
|---|---|
| Root | Daily Calorie Goal |
| 포함 개념 | Daily Calorie Goal (Entity), Calorie Goal Value, Goal Change (Value Object) |
| 보장하는 불변 조건 | BR-USER-001 (범위), BR-USER-002 (기본값), BR-USER-003 (적용 날짜 이력 : 날짜 중복 없음, 1개 이상) |
| Command | 생성 (AccountRegistered 반응), 변경, 기본값 복원, 삭제 (AccountDeletionRequested 반응) |
| 발생 Event | DailyCalorieGoalChanged, AccountDataPurged |
| 참조하는 다른 Aggregate (식별자) | Account |
| 동시 수정 가능성 | 있음 — 여러 기기에서 동시 변경 (WA-28). 같은 값 재저장은 멱등 (NFR-REL-002). 마지막 저장 값 적용 |

## AG-06 Meal Recording Draft Aggregate

| 항목 | 내용 |
|---|---|
| Root | Meal Recording Draft |
| 포함 개념 | Meal Recording Draft (Entity), Recognition Result, Food Item Value, Entry Method, Meal DateTime (Value Object) |
| 보장하는 불변 조건 | BR-MEAL-004 (Meal Photo 1장), BR-MEAL-005, 006 (결과 정상성·합계), BR-MEAL-012, 013, 017 (Meal Record 최대 1건), BR-MEAL-019, 025, 026, 031 (상태 전이) |
| Command | 시작, 인식 결과 반영, 다시 촬영, Manual Entry 요청, 재시도, Food Item 수정·추가·제외, 식사 일시 변경, 저장, Direct Entry 저장, 취소 |
| 발생 Event | FoodRecognized, FoodRecognitionFailed, FoodRecognitionUnavailable, MealRecordingDraftDiscarded |
| 참조하는 다른 Aggregate (식별자) | Account, Meal Photo, Meal Record (`savedMealRecordId`) |
| 동시 수정 가능성 | 있음 — 저장 버튼 연속 누름·Timeout 후 재시도 (BR-MEAL-017). 보관 위치(App / Server)는 Architecture 결정 |

## AG-07 Meal Photo Aggregate

| 항목 | 내용 |
|---|---|
| Root | Meal Photo |
| 포함 개념 | Meal Photo (Entity), Photo Attributes (Value Object) |
| 보장하는 불변 조건 | BR-MEAL-001 ~ 003 (형식·크기·손상), BR-MEAL-018 (최대 1개 Meal Record), BR-MEAL-020 (연결 후 변경 없음) |
| Command | 등록, 연결, 정리 대상 지정, 제거 |
| 발생 Event | 없음 (Meal Record·Draft Event에 포함) |
| 참조하는 다른 Aggregate (식별자) | Account, Meal Record |
| 동시 수정 가능성 | 있음 — 저장(연결)과 정리 기준 시간 경과 정리가 겹치는 경우. 정리는 `TEMPORARY` 중 기준 시간이 지난 것만 대상 |

Meal Photo를 Meal Record 안에 두지 않은 이유 : Meal Record가 생기기 전(`TEMPORARY`)부터 존재하고 정리 수명이 다르다. 대신 Meal Record 저장과 Meal Photo 연결은 함께 성공하거나 함께 실패해야 한다 (BR-MEAL-018, NFR-REL-004) → OQ-DOMAIN-010.

## AG-08 Meal Record Aggregate

| 항목 | 내용 |
|---|---|
| Root | Meal Record |
| 포함 개념 | Meal Record (Entity), Food Item (내부 Entity), Nutrition, Calorie, Macro, Food Name, Food Quantity, Value Source, Entry Method, Meal DateTime, Meal Date (Value Object) |
| 보장하는 불변 조건 | BR-MEAL-006 (합계 = Food Item 합), BR-MEAL-007, 008 ~ 011 (값 검증), BR-MEAL-012 (Food Item 1개 이상), BR-MEAL-014 ~ 016 (식사 일시·Meal Date), BR-MEAL-017 (sourceDraftId 유일), BR-MEAL-020 (Meal Photo 불변), BR-MEAL-021 (version), BR-MEAL-022, 023 |
| Command | 생성(저장·Direct Entry 저장), Food Item 수정·추가·제외, 식사 일시 변경, 삭제, 삭제 (Account Deletion) |
| 발생 Event | MealRecordSaved, MealRecordCorrected, MealRecordDeleted, AccountDataPurged |
| 참조하는 다른 Aggregate (식별자) | Account, Meal Photo, Meal Recording Draft |
| 동시 수정 가능성 | 있음 — 여러 기기 동시 수정·삭제 (WA-28, NFR-INTEG-002) → version 비교 (BR-MEAL-021) |

## AG-09 Cleanup Task Aggregate

| 항목 | 내용 |
|---|---|
| Root | Cleanup Task |
| 포함 개념 | Cleanup Task (Entity) |
| 보장하는 불변 조건 | BR-USER-008, 009 (재시도·상한·Operator 확인), BR-MEAL-019, 023 |
| Command | 생성, 재시도 결과 반영, Operator 처리 완료 |
| 발생 Event | CleanupTaskExhausted |
| 참조하는 다른 Aggregate (식별자) | Meal Photo 또는 Account (targetId) |
| 동시 수정 가능성 | 있음 — 재시도 실행이 둘 이상 동시에 같은 작업을 잡는 경우 한 번만 처리 (방식은 Architecture) |

## AG-10 Daily Recognition Usage Aggregate

| 항목 | 내용 |
|---|---|
| Root | Daily Recognition Usage |
| 포함 개념 | Daily Recognition Usage (Entity), Recognition Limit, User Time Zone (Value Object) |
| 보장하는 불변 조건 | BR-MEAL-027 (사용 수 ≤ Limit), BR-MEAL-028 (포함 기준), BR-MEAL-029 (하루 경계) |
| Command | 허용 확인, 사용 반영 (FoodRecognized·FoodRecognitionFailed 반응), 삭제 (Account Deletion) |
| 발생 Event | RecognitionLimitReached, AccountDataPurged |
| 참조하는 다른 Aggregate (식별자) | Account |
| 동시 수정 가능성 | 있음 (높음) — 여러 기기·연속 요청이 동시에 마지막 1회를 쓰려 할 때 사용 수가 Limit을 넘으면 안 된다. 호출 전 확인과 호출 후 반영 사이의 처리 방식(예약 후 확정 등)은 Architecture → OQ-DOMAIN-010 |

## AG-11 Daily AI Call Usage Aggregate

| 항목 | 내용 |
|---|---|
| Root | Daily AI Call Usage |
| 포함 개념 | Daily AI Call Usage (Entity), Daily AI Call Cap (Value Object) |
| 보장하는 불변 조건 | BR-MEAL-030 (상한 활성 시 전체 사용 수 ≤ 상한), BR-MEAL-028 |
| Command | 허용 확인, 사용 반영 |
| 발생 Event | DailyAICallCapReached |
| 참조하는 다른 Aggregate (식별자) | 없음 |
| 동시 수정 가능성 | 있음 (높음) — 모든 User의 AI 호출이 같은 날짜 값을 바꾼다. 상한이 비활성(기본)이면 사용량 확인용 집계만 한다 |

## AG-12 Release Package Aggregate

| 항목 | 내용 |
|---|---|
| Root | Release Package |
| 포함 개념 | Release Package (Entity), Verification Record (Entity), Release Version, Integrity Value, Host Role (Value Object) |
| 보장하는 불변 조건 | BR-OPS-001 (버전 유일), BR-OPS-007 (확인 기록 조건) |
| Command | 생성, Test Host 확인 결과 반영 |
| 발생 Event | ReleasePackageBuilt, ReleasePackageVerified |
| 참조하는 다른 Aggregate (식별자) | 없음 |
| 동시 수정 가능성 | 낮음 (1인 Operator, A-02) |

## AG-13 Deployment Run Aggregate

| 항목 | 내용 |
|---|---|
| Root | Deployment Run |
| 포함 개념 | Deployment Run (Entity), Host Role, Release Version (Value Object) |
| 보장하는 불변 조건 | BR-OPS-002 ~ 006, 008 |
| Command | 배포 시작, 되돌리기 시작, 성공·실패 반영, 중단 |
| 발생 Event | ServerSystemDeployed, DeploymentFailed, DeploymentRolledBack |
| 참조하는 다른 Aggregate (식별자) | Release Package (releaseVersion) |
| 동시 수정 가능성 | 있음 — 같은 Host에 배포·되돌리기 동시 시작 (BR-OPS-005, FR-OPS-007). Host별 실행 1개 보장 방식(잠금)은 배포 설계 |

---

## 여러 Aggregate가 함께 바뀌는 Command

| Command | 바뀌는 Aggregate | 연결 방식 | 즉시 일관성 필요 |
|---|---|---|---|
| Meal Record 저장 | AG-06 Draft (`SAVED`), AG-08 Meal Record (생성), AG-07 Meal Photo (`ATTACHED`) | Meal Record 생성 + Meal Photo 연결은 함께 성공 또는 실패 (BR-MEAL-018, NFR-REL-004). Draft 상태는 결과를 따른다 | **필요** → OQ-DOMAIN-010 |
| Food Recognition | AG-06 Draft, AG-10, AG-11 사용 수 | FoodRecognized / FoodRecognitionFailed Event | 사용 수 ≤ Limit은 **필요** (BR-MEAL-027) → OQ-DOMAIN-010 |
| Account Deletion | AG-01, AG-02(전부), AG-04, AG-05, AG-06 ~ 08, AG-10 | AccountDeletionRequested → 각 Context 삭제 → AccountDataPurged → Account 제거 (최종 일관성). 확정 즉시 로그인·요청 거부는 AG-01 상태(`DELETING`)로 보장 | 불필요 (WA-30) |
| Meal Record 삭제 | AG-08, AG-07 | MealRecordDeleted → Meal Photo 삭제, 실패 시 Cleanup Task | 불필요 (FR-MEAL-019) |
| Account 등록 | AG-01, AG-05 | AccountRegistered → 기본 Goal 생성 | 첫 홈 표시 전 Goal 필요 (FR-INTAKE-005 AC-1). 생성 전 조회는 기본값 2,000 kcal로 응답해도 결과가 같다 |
