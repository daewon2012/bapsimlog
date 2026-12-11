# IA — profile

- 작성 : TASK-00000008 (2026-12-12)
- 입력 : [abr/profile.md](../abr/profile.md), [api-catalog.md](../api-catalog.md) 2.2절
- 위치 : backend `bapsimlog/interface/profile/`, `bapsimlog/infrastructure/profile/`, mobile `lib/interface/profile/`
- 공통 처리는 [identity.md](identity.md) 머리말과 같다 (CF-03 ~ CF-05, `no-store`).

## 1. backend

### IA-PROFILE-001 Daily Calorie Goal Controller

| 항목 | 내용 |
|---|---|
| Layer | IA |
| Application / Module | backend / profile |
| Direction / Type | Inbound / Controller (+ Mapper) |
| Description | Goal 조회·변경·기본값 복원 API. |
| Actor / Permission | 인증된 User / Goal Read Own, Goal Update Own |
| Calls ABR | ABR-PROFILE-001, 002, 003 |
| Endpoint | `GET`·`PUT /api/v1/daily-calorie-goals/current`, `POST /api/v1/daily-calorie-goals/current/reset` |
| Input | PUT Body `calorieGoalKcal` : 필수, JSON 정수(소수·문자열 거부는 Schema, 범위 1,000 ~ 5,000 판정은 EBR-PROFILE-001). Header `X-Time-Zone` 필수 (IANA 1 ~ 64자) |
| Output | 200 `{calorieGoalKcal, effectiveFrom(YYYY-MM-DD), isDefault, defaultCalorieGoalKcal: 2000}` |
| Data Mapping | `RequesterContext` + Body + Time Zone → `ChangeDailyCalorieGoalCommand(account_id, goal, time_zone)`. 결과 Goal → DTO. 이력은 응답하지 않는다 |
| Error Mapping | `INVALID_CALORIE_GOAL` → 422 + `fieldErrors[calorieGoalKcal]`, 정수 아님 → 422 `VALIDATION_FAILED`, `TIME_ZONE_REQUIRED` → 422 |
| Dependencies | CF-03, CF-04, CF-05 |
| Related Requirements | FR-USER-001, 002 |
| Related Use Cases / Scenarios | UC-USER-001 / SCN-COM-USER-001, SCN-ERR-USER-001, 002 |
| Priority | Must (reset은 Should) |
| Acceptance Criteria | ① `calorieGoalKcal: 999` → 422 필드 오류. ② `"2000"`(문자열) → 422. ③ reset → 2,000. |

### IA-PROFILE-002 profile Event / Job Handler

| 항목 | 내용 |
|---|---|
| Layer | IA |
| Application / Module | backend / profile |
| Direction / Type | Inbound / Controller (Domain Event 구독·Background Job → ABR) |
| Calls ABR | ABR-PROFILE-004 (`AccountRegistered` 동기 구독, 가입 Transaction 안), ABR-PROFILE-005 (`AccountDeletionConfirmed` · `UnverifiedAccountExpired` → Job `profile.account_data.purge`) |
| Input | Event Payload `accountId` UUID, `occurredAt` |
| Output | 처리 결과 (Job : `SUCCEEDED` / `RETRY`) |
| Data Mapping | Event → `CreateDefaultGoalCommand(account_id, registered_at)` / `PurgeProfileDataCommand(account_id, emit_purged)` |
| Error Mapping | 일시 오류 → `RETRY`, 이미 처리됨 → 성공(멱등) |
| Dependencies | CF-06, CF-11 |
| Related Requirements / UC | FR-USER-002, FR-USER-004 / UC-AUTH-001, 002, UC-USER-002 |
| Priority / Acceptance Criteria | Must / ① 같은 Event 2회 → Goal 1개. |

### IA-PROFILE-003 Daily Calorie Goal Gateway

| 항목 | 내용 |
|---|---|
| Layer | IA |
| Application / Module | backend / profile |
| Direction / Type | Outbound / Gateway |
| Implements Port | `DailyCalorieGoalRepository`, 그리고 intake의 `GoalHistoryReadPort` 조회 원천 (조회 구현은 IA-INTAKE-004) |
| Data Mapping | Daily Calorie Goal : `accountId`, `currentGoalKcal`, `changes[]`(`effectiveFrom` 현지 날짜, `goalKcal`, `changedAt`), `version`. 조회 조건 : Account ID (행 잠금 조회 포함) |
| Error Mapping | Account ID 유일 위반(동시 생성) → 기존 값 사용(멱등), Database 장애 → `SERVICE_TEMPORARILY_UNAVAILABLE` |
| FD | FD-PROFILE-001 |
| Dependencies / Priority | CF-06 / Must |
| Acceptance Criteria | ① 같은 날짜 2회 변경 → 이력 1건(마지막 값). |

## 2. mobile

- 공통 항목 : Layer = IA, Application / Module = mobile / profile, Dependencies = CF-03, CF-04, CF-10, Priority = Must.

| ID | 이름 | Direction / Type | Calls ABR / Implements Port | Data Mapping | Error Mapping | FD | Related (FR / UC / SCN) | Acceptance Criteria |
|---|---|---|---|---|---|---|---|---|
| IA-PROFILE-101 | Goal 설정 Presenter | Inbound / Presenter | ABR-PROFILE-101 | 화면 State(현재 Goal, 입력 문자열, 범위 안내 1,000 ~ 5,000, 저장 중, 필드 오류 Key). 저장 성공 → 홈 갱신 신호(Riverpod Provider 무효화) | `INVALID_CALORIE_GOAL` → 필드 문구 | FD-PROFILE-101 | FR-USER-001, 002 / UC-USER-001 / SCN-COM-USER-001 | 숫자 외 입력 시 저장 버튼 비활성 |
| IA-PROFILE-102 | Profile API Gateway | Outbound / Gateway | `ProfileApiPort` | `get_goal` / `change_goal` / `reset_goal` ↔ api-catalog.md 16 ~ 18번 DTO | Problem Details → `ApplicationError`, Network → `NetworkError` | FD-PROFILE-101 (dio) | FR-USER-001 | 계약 테스트 일치 |
