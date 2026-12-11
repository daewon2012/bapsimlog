# `profile` Schema Table 정의

- 작성 : TASK-00000010 (2026-12-12)
- Module : backend `profile` (BC-02 User Profile). 기능 22-01, 22-02. 읽기 : intake `GoalHistoryReadPort` (IA-INTAKE-004, 쓰기 없음)
- 형식·등급·오류 코드 규칙은 [identity.md](identity.md) 머리말과 같다.

Table 목록 : `daily_calorie_goal`, `goal_change`

---

## daily_calorie_goal

### 개요
- 설명 : Account당 1개의 하루 목표 Calorie. 현재 값과 version을 가진다.
- Domain 출처 : AG-05 Daily Calorie Goal Aggregate Root (Calorie Goal Value V-05)
- 보존 정책 : Account Deletion(`profile.account_data.purge`) 또는 미인증 Account 정리(UnverifiedAccountExpired) 시 물리 삭제 (WA-13, WA-47)

### Columns
| Column | 논리 타입 | NULL | DEFAULT | 보안 등급 | 설명 | 출처 Rule |
|---|---|---|---|---|---|---|
| `id` | IDENTIFIER | N | | I | 식별자 | |
| `account_id` | IDENTIFIER | N | | C | 소유 Account (Schema 밖 참조 — FK 없음, README 7절) | BR-USER-001 |
| `current_goal_kcal` | INTEGER | N | `2000` | C | 현재 목표 (kcal). 기본값은 Domain 초기값 | BR-USER-001, 002, WA-11, WA-31 |
| `version` | INTEGER | N | `1` | I | 낙관적 잠금 (IA-PROFILE-003). 변경은 행 잠금으로 직렬화하고 마지막 값 적용 (WA-28) | NFR-INTEG-002 |
| `created_at` | TIMESTAMP | N | | C | 생성 (Account 등록과 같은 Transaction) | FR-INTAKE-005 |
| `updated_at` | TIMESTAMP | N | | C | 마지막 변경 | |

### Keys / Constraints
| 이름 | 종류 | Column | 규칙 | 위반 시 오류 코드 | 출처 Rule |
|---|---|---|---|---|---|
| `pk_daily_goal` | PRIMARY KEY | `id` | | | |
| `uq_daily_goal_account` | UNIQUE | `account_id` | Account당 1개 | 수렴 (동시 생성 → 기존 값 사용, IA-PROFILE-003) | AG-05, domain-model.md 2.5절 |
| `ck_daily_goal_kcal` | CHECK | `current_goal_kcal` | 1000 ~ 5000 | `INVALID_CALORIE_GOAL` | BR-USER-001 |
| `ck_daily_goal_version` | CHECK | `version` | 1 이상 | `INTERNAL_ERROR` | |

### Foreign Keys
없음 (`account_id`는 `identity` Schema — README 7절 예외).

### Indexes
| 이름 | Column (순서) | UNIQUE | Access Pattern |
|---|---|---|---|
| `uq_daily_goal_account` | `account_id` | Y | AP-PRO-001, AP-PRO-002, AP-PRO-004, AP-INT-003 |

### 입력 검증 값 (API / UI 공유)
| Column | 필수 | 길이 / 범위 | 형식 / 허용 값 |
|---|---|---|---|
| `current_goal_kcal` (`goalKcal`) | Y | 1,000 ~ 5,000 | 정수 (EBR-PROFILE-001 ①, EBR-PROFILE-101) |

---

## goal_change

### 개요
- 설명 : 날짜별 목표 적용 이력. 적용 시작 날짜는 변경 시점 User 현지 날짜(`X-Time-Zone`)이며, 같은 날 여러 번 바꾸면 마지막 값으로 교체한다.
- Domain 출처 : AG-05 내부 Goal Change(V-06) 컬렉션 → 하위 Table
- 보존 정책 : `daily_calorie_goal`과 함께 삭제 (CASCADE)

### Columns
| Column | 논리 타입 | NULL | DEFAULT | 보안 등급 | 설명 | 출처 Rule |
|---|---|---|---|---|---|---|
| `id` | IDENTIFIER | N | | I | 식별자 | |
| `daily_calorie_goal_id` | IDENTIFIER | N | | I | 소유 Goal | |
| `effective_on` | DATE | N | | C | 적용 시작 날짜 (변경 시점 현지 날짜) | BR-USER-003, WA-43 |
| `goal_kcal` | INTEGER | N | | C | 그 날짜부터 적용할 목표 | BR-USER-001 |
| `changed_at` | TIMESTAMP | N | | C | 변경 시각 (UTC) | V-06 |

### Keys / Constraints
| 이름 | 종류 | Column | 규칙 | 위반 시 오류 코드 | 출처 Rule |
|---|---|---|---|---|---|
| `pk_goal_change` | PRIMARY KEY | `id` | | | |
| `uq_goal_change_effective_on` | UNIQUE | `daily_calorie_goal_id`, `effective_on` | 적용 날짜 중복 없음 (같은 날은 교체) | `INTERNAL_ERROR` (Goal 행 잠금으로 직렬화되므로 도달 시 결함) | BR-USER-003, DA-01 |
| `ck_goal_change_kcal` | CHECK | `goal_kcal` | 1000 ~ 5000 | `INVALID_CALORIE_GOAL` | BR-USER-001 |

"이력 1개 이상"(BR-USER-003)은 다른 행 존재 여부라 CHECK로 표현하지 않는다 → Application 보장 ([constraints.md](../constraints.md) 3절).

### Foreign Keys
| 이름 | Column | 참조 | ON DELETE | ON UPDATE |
|---|---|---|---|---|
| `fk_goal_change_daily_goal` | `daily_calorie_goal_id` | `profile.daily_calorie_goal.id` | CASCADE | RESTRICT |

### Indexes
| 이름 | Column (순서) | UNIQUE | Access Pattern |
|---|---|---|---|
| `uq_goal_change_effective_on` | `daily_calorie_goal_id`, `effective_on` | Y | AP-PRO-001, AP-INT-003, AP-INT-004, FK Index |

### 입력 검증 값 (API / UI 공유)
| Column | 필수 | 길이 / 범위 | 형식 / 허용 값 |
|---|---|---|---|
| `goal_kcal` | Y | 1,000 ~ 5,000 | 정수 |
| `X-Time-Zone` (→ `effective_on` 계산) | Y | | IANA 시간대 이름, 없으면 `TIME_ZONE_REQUIRED` (AS-FEAT-005) |
