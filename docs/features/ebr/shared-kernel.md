# EBR — Shared Kernel (기능 번호 20-01)

- 작성 : TASK-00000008 (2026-12-12)
- 기준 : [bounded-contexts.md](../../domain/bounded-contexts.md) Shared Kernel, [value-objects.md](../../domain/value-objects.md), [application-architecture.md](../../architecture/application-architecture.md) 3.3절
- 위치 : backend `src/backend/bapsimlog/domain/shared_kernel/`, mobile `src/mobile/lib/domain/shared_kernel/` (mobile은 표시·사전 검증용 사본, 101번대)
- 여러 Module이 함께 쓰는 Value Object만 둔다. Module 사이 공유는 이것과 `platform` 추상화뿐이다 (R-MOD-01).

## EBR-SHARED-001 Account ID

| 항목 | 내용 |
|---|---|
| Layer | EBR |
| Application / Module | backend / shared_kernel |
| Description | 모든 Context가 Account를 가리키는 식별자 Value Object. 다른 Context는 Account Aggregate를 직접 참조하지 않고 이 값만 가진다. |
| Actor / Permission | 해당 없음 (값 객체) |
| Input | 식별자 값 (UUID) |
| Output | Account ID (불변, 같음 비교) |
| Failure / Exception | 형식 위반 → `VALIDATION_FAILED` (IA가 경로·본문 식별자 형식을 먼저 검사하므로 EBR까지 오면 내부 결함) |
| Dependencies | 없음 (표준 Library만) |
| Rules | ① 값은 UUID이다 (생성은 ABR `IdGenerator`, EBR은 생성하지 않음). ② 값이 같으면 같은 Account다. ③ 데이터 소유 판정은 Account ID 비교로만 한다 (BR-AUTH-016). |
| Related Requirements | FR-AUTH-014, NFR-SEC-002 |
| Related Use Cases | UC-AUTH-010 |
| Related Scenarios | SCN-ERR-AUTHZ-001 |
| Priority | Must |
| Acceptance Criteria | ① 같은 UUID로 만든 두 Account ID는 같다. ② UUID가 아닌 값으로 만들면 오류가 난다. |

## EBR-SHARED-002 Nutrition (Calorie · Macro)

| 항목 | 내용 |
|---|---|
| Layer | EBR |
| Application / Module | backend / shared_kernel |
| Description | Calorie(kcal)와 Macro(탄수화물·단백질·지방, g) 묶음 Value Object와 합산 규칙. Food Item, Meal Record 합계, Daily Intake, 월간 집계가 같은 규칙을 쓴다 (D-03). |
| Actor / Permission | 해당 없음 |
| Input | Calorie, 탄수화물, 단백질, 지방 (각 Macro는 "입력 없음" 가능) |
| Output | Nutrition, 합계 Nutrition(+ "일부 Macro 입력 없음" 표시) |
| Failure / Exception | 음수 Calorie → `INVALID_CALORIE`, 음수 Macro → `INVALID_MACRO` |
| Dependencies | 없음 |
| Rules | ① Calorie ≥ 0 kcal, Macro 각각 ≥ 0 g (BR-MEAL-010, 011). 값은 소수 1자리까지(Decimal, 반올림 Half-Up) 보관한다 (AS-FEAT-006). ② Macro는 "입력 없음"(None)을 0과 구분한다 (BR-MEAL-011). ③ 합산 : Calorie는 모두 더한다. Macro는 값이 있는 것만 더하고 하나라도 "입력 없음"이면 `macroPartiallyMissing = true`, 모두 "입력 없음"이면 합계도 "입력 없음" (BR-INTAKE-002, WA-42, WA-45). ④ 빈 목록의 합계는 0 kcal, Macro 0 g (BR-INTAKE-011). ⑤ 단위 변환·표시 문자열은 두지 않는다 (IA·FD). |
| Related Requirements | FR-MEAL-005, FR-MEAL-020, FR-INTAKE-001, FR-INTAKE-009 |
| Related Use Cases | UC-MEAL-001, UC-INTAKE-001, UC-INTAKE-002 |
| Related Scenarios | SCN-COM-MEAL-001, SCN-COM-MEAL-007, SCN-COM-INTAKE-001 |
| Priority | Must |
| Acceptance Criteria | ① (100 kcal, 10/5/2 g) + (50 kcal, 입력 없음/3/1 g) = 150 kcal, 탄수화물 10 g, `macroPartiallyMissing = true`. ② 음수 Calorie 생성 시 `INVALID_CALORIE`. ③ 빈 목록 합계는 0 kcal. |

## EBR-SHARED-003 User Time Zone · 현지 날짜

| 항목 | 내용 |
|---|---|
| Layer | EBR |
| Application / Module | backend / shared_kernel |
| Description | User 기기 시간대(IANA 이름)와 UTC 시각 → 현지 날짜·시각 변환, 하루 경계 계산. Meal Date, Recognition Limit 하루, Goal 적용 날짜가 같은 규칙을 쓴다. |
| Actor / Permission | 해당 없음 |
| Input | IANA 시간대 이름, UTC 시각 |
| Output | User Time Zone, 현지 날짜(Date), 그 날짜의 시작·끝 UTC 시각 |
| Failure / Exception | 알 수 없는 시간대 이름 → `TIME_ZONE_REQUIRED` (BR-MEAL-015) |
| Dependencies | 없음 (표준 Library `zoneinfo`) |
| Rules | ① 하루 = 현지 00:00 ~ 24:00 (WA-22). ② 기본 시간대는 Asia/Seoul이지만 기본값 적용은 ABR·IA가 아니라 입력이 없을 때 거부한다 — API는 `X-Time-Zone`을 필수로 받는다 (AS-FEAT-005). ③ 현재 시각은 인자로 받는다 (dev.md 6.4). ④ 전체 하루 AI 호출 상한의 하루는 Asia/Seoul 고정 (WA-49). |
| Related Requirements | FR-MEAL-012, FR-MEAL-013, FR-INTAKE-001, FR-INTAKE-006 |
| Related Use Cases | UC-MEAL-001, UC-INTAKE-001 |
| Related Scenarios | SCN-ERR-INTAKE-002 |
| Priority | Must |
| Acceptance Criteria | ① 2026-12-12T15:30Z, Asia/Seoul → 현지 날짜 2026-12-13. ② "Mars/Base" 시간대 → `TIME_ZONE_REQUIRED`. ③ Asia/Seoul 2026-12-13의 시작 UTC = 2026-12-12T15:00Z. |

## EBR-SHARED-101 Nutrition 표시 규칙 (mobile)

| 항목 | 내용 |
|---|---|
| Layer | EBR |
| Application / Module | mobile / shared_kernel |
| Description | 화면이 쓰는 Nutrition 값 객체와 표시 판정 : 추정값(`AI_ESTIMATED`) / 직접 입력값(`USER_ENTERED`) 구분, "Macro 일부 미입력" 판정. Server가 계산한 값을 그대로 쓰고 다시 합산하지 않는다 (NFR-INTEG-004). |
| Actor / Permission | 해당 없음 |
| Input | Server 응답의 Nutrition, Value Source |
| Output | 표시 판정 (추정 표시 여부, 미입력 표시 여부) |
| Failure / Exception | 없음 |
| Dependencies | Dart 표준만 |
| Rules | ① 값 출처가 하나라도 `AI_ESTIMATED`이면 합계는 "추정" 표시 (BR-MEAL-007, CR-04). ② `macroPartiallyMissing`이면 "Macro 일부 미입력" 표시 (WA-42). ③ 소수 1자리 표시. |
| Related Requirements | FR-MEAL-006, FR-MEAL-020 |
| Related Use Cases | UC-MEAL-001, UC-MEAL-002, UC-INTAKE-001 |
| Related Scenarios | SCN-COM-MEAL-001, SCN-COM-MEAL-007 |
| Priority | Must |
| Acceptance Criteria | ① `AI_ESTIMATED` 1개 + `USER_ENTERED` 1개 Meal Record → 추정 표시 true. ② 모두 `USER_ENTERED` → 추정 표시 false. |
