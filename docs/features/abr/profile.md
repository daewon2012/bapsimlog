# ABR — profile

- 작성 : TASK-00000008 (2026-12-12)
- 입력 : [ebr/profile.md](../ebr/profile.md), [UC-USER.md](../../use-cases/UC-USER.md) UC-USER-001, [data-architecture.md](../../architecture/data-architecture.md) 4절
- 위치 : backend `bapsimlog/application/profile/`, mobile `lib/application/profile/`
- 공통 Port : `UnitOfWork`, `Clock`, `EventPublisher`, `JobQueue`, `RequesterContext` (CF-04, 06, 07, 11)

## 1. backend Use Case

### ABR-PROFILE-001 Daily Calorie Goal 조회 (GetDailyCalorieGoal)

| 항목 | 내용 |
|---|---|
| Layer | ABR |
| Application / Module | backend / profile |
| Description | 본인 현재 Goal과 기본값을 조회한다. Goal이 아직 없으면(생성 직전) 기본값 2,000을 응답한다 (aggregates.md "Account 등록"). |
| Actor / Permission | User / Daily Calorie Goal Read Own |
| Input | `RequesterContext`, User Time Zone(오늘 날짜 판정) |
| Output | 현재 Goal(kcal), 적용 시작 날짜, 기본값 여부, 기본값(2,000) |
| Flow | 1. `DailyCalorieGoalRepository.find_by_account(account_id)`. 2. 오늘 적용값 판정(EBR-PROFILE-001). |
| EBR Used | EBR-PROFILE-001 |
| Ports Required | `DailyCalorieGoalRepository` |
| Transaction Boundary | 읽기 전용 |
| Events | 없음 |
| Failure / Exception | `AUTHENTICATION_REQUIRED`, `TIME_ZONE_REQUIRED` |
| Dependencies | CF-04 |
| Related Requirements | FR-USER-001 |
| Related Use Cases | UC-USER-001 |
| Related Scenarios | SCN-COM-USER-001 |
| Priority | Must |
| Acceptance Criteria | ① 새 Account → 2,000, 기본값 true. ② 다른 Account의 Goal은 조회되지 않는다. |

### ABR-PROFILE-002 Daily Calorie Goal 변경 (ChangeDailyCalorieGoal)

| 항목 | 내용 |
|---|---|
| Layer | ABR |
| Application / Module | backend / profile |
| Description | 본인 Goal을 변경한다. 변경한 현지 날짜부터 적용한다 (WA-43). 같은 값 재저장은 멱등. |
| Actor / Permission | User / Update Own |
| Input | `RequesterContext`, Goal(정수), User Time Zone |
| Output | 변경된 Goal, 적용 시작 날짜 |
| Flow | 1. `Clock.now` + Time Zone → 오늘 현지 날짜. 2. Repository에서 Goal 조회(행 잠금). 3. EBR-PROFILE-001 변경 (범위·이력). 4. 저장 → DailyCalorieGoalChanged. |
| EBR Used | EBR-PROFILE-001, EBR-SHARED-003 |
| Ports Required | `DailyCalorieGoalRepository` |
| Transaction Boundary | 2 ~ 4단계 UoW 1개 |
| Events | DailyCalorieGoalChanged |
| Failure / Exception | `INVALID_CALORIE_GOAL`, `TIME_ZONE_REQUIRED` |
| Dependencies | CF-04, CF-06, CF-07 |
| Related Requirements | FR-USER-001, FR-INTAKE-002, FR-INTAKE-008 |
| Related Use Cases | UC-USER-001 |
| Related Scenarios | SCN-COM-USER-001, SCN-ERR-USER-001 |
| Priority | Must |
| Acceptance Criteria | ① 1,800 저장 → 오늘부터 1,800, 어제는 이전 값. ② 5,001 → `INVALID_CALORIE_GOAL`, 변화 없음. ③ 두 기기 동시 변경 → 마지막 저장 값. |

### ABR-PROFILE-003 Daily Calorie Goal 기본값 복원 (ResetDailyCalorieGoal)

| 항목 | 내용 |
|---|---|
| Layer | ABR |
| Application / Module | backend / profile |
| Description | Goal을 기본값(2,000)으로 되돌린다 = 2,000으로 변경 (BR-USER-002). |
| Actor / Permission | User / Reset Own |
| Input | `RequesterContext`, User Time Zone |
| Output | ABR-PROFILE-002와 같음 |
| Flow | ABR-PROFILE-002를 기본값으로 수행 |
| EBR Used | EBR-PROFILE-001 |
| Ports Required | `DailyCalorieGoalRepository` |
| Transaction Boundary | UoW 1개 |
| Events | DailyCalorieGoalChanged (값이 바뀐 경우만) |
| Failure / Exception | `TIME_ZONE_REQUIRED` |
| Dependencies | CF-04, CF-06 |
| Related Requirements | FR-USER-002 |
| Related Use Cases | UC-USER-001 A1 |
| Related Scenarios | SCN-COM-USER-001 |
| Priority | Should |
| Acceptance Criteria | ① 1,800 → 복원 → 2,000. ② 이미 2,000 → 변화 없음, 성공. |

### ABR-PROFILE-004 기본 Goal 생성 (CreateDefaultGoalOnAccountRegistered)

| 항목 | 내용 |
|---|---|
| Layer | ABR |
| Application / Module | backend / profile |
| Description | AccountRegistered 동기 Handler. Account 등록과 같은 Transaction에서 기본 Goal 2,000을 만든다 (data-architecture.md 4.1절). |
| Actor / Permission | Server 내부 (Event Handler) |
| Input | AccountRegistered(Account ID, 등록 시각) |
| Output | Daily Calorie Goal |
| Flow | 이미 있으면 끝(멱등), 없으면 생성 |
| EBR Used | EBR-PROFILE-001 |
| Ports Required | `DailyCalorieGoalRepository` |
| Transaction Boundary | 발행한 Use Case(ABR-IDENTITY-002, 003)의 UoW 안 |
| Events | 없음 |
| Failure / Exception | 실패 시 발행 UoW 전체 Rollback (BR-COM-002) |
| Dependencies | CF-11 |
| Related Requirements | FR-USER-002, FR-INTAKE-005 |
| Related Use Cases | UC-AUTH-001, UC-AUTH-002 |
| Related Scenarios | SCN-COM-AUTH-001, SCN-COM-AUTH-002 |
| Priority | Must |
| Acceptance Criteria | ① 가입 직후 Goal 2,000 존재. ② 같은 Event 2회 → Goal 1개. |

### ABR-PROFILE-005 profile 데이터 삭제 (PurgeProfileData)

| 항목 | 내용 |
|---|---|
| Layer | ABR |
| Application / Module | backend / profile |
| Description | AccountDeletionRequested(Background Job)·UnverifiedAccountExpired(동기)에 반응해 Goal·이력을 삭제하고 AccountDataPurged(profile)를 발행한다. |
| Actor / Permission | Server 내부 |
| Input | Account ID |
| Output | 삭제 완료 |
| Flow | 1. `DailyCalorieGoalRepository.delete_by_account`. 2. AccountDataPurged(profile) 발행 (UnverifiedAccountExpired 경로는 발행하지 않음). |
| EBR Used | EBR-PROFILE-001 |
| Ports Required | `DailyCalorieGoalRepository` |
| Transaction Boundary | Job 1건 = UoW 1개, 멱등 |
| Events | AccountDataPurged |
| Failure / Exception | Job 재시도 (CF-11) |
| Dependencies | CF-06, CF-11 |
| Related Requirements | FR-USER-004, FR-USER-006 |
| Related Use Cases | UC-USER-002 |
| Related Scenarios | SCN-BACKEND-USER-001 |
| Priority | Must |
| Acceptance Criteria | ① 실행 후 Goal 없음 + AccountDataPurged. ② 재실행 → 같은 결과. |

## 2. mobile Client Use Case

- 공통 항목 : Layer = ABR, Application / Module = mobile / profile, Actor = User, Transaction Boundary·Events 없음, Dependencies = CF-03, CF-04, CF-10.

| ID | Use Case | Flow 요약 | EBR Used | Ports Required | Failure / Exception 처리 | Related Requirements | Related Use Cases / Scenarios | Priority | Acceptance Criteria |
|---|---|---|---|---|---|---|---|---|---|
| ABR-PROFILE-101 | Goal 설정 흐름 | 현재 Goal 조회 → 입력 사전 검증 → 변경 또는 기본값 복원 → 홈 갱신 신호 | EBR-PROFILE-101 | `ProfileApiPort` (`get_goal`, `change_goal`, `reset_goal`) | `INVALID_CALORIE_GOAL` → 필드 오류, Network 실패 → 재시도 안내 (값 미변경) | FR-USER-001, 002 | UC-USER-001 / SCN-COM-USER-001, SCN-ERR-USER-001 | Must | ① 저장 성공 후 홈의 남은 Calorie가 새 Goal 기준. |

## 3. Port 정의

| Port | Method | 정의 ABR |
|---|---|---|
| `DailyCalorieGoalRepository` | `find_by_account(account_id)`, `find_by_account_for_update(account_id)`, `add(goal)`, `save(goal)`, `delete_by_account(account_id)` | 001 ~ 005 |
| `ProfileApiPort` (mobile) | `get_goal()`, `change_goal(value)`, `reset_goal()` | 101 |
