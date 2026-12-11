# 밥심로그 Domain Assumptions

- 작성 : TASK-00000005 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/domain.md` 14절
- 기준 : 사용자 결정(D) > `PLAN/Require.md`(SRC) > 작업 가정(WA, `PLAN/reference/decisions.md`). 요구사항 단계 해석(AS)은 `docs/requirements/assumptions.md`.
- 1절은 이 단계에서 새로 둔 도메인 가정(DA)이다. 이전 단계가 "TASK-00000005에서 정한다"고 넘긴 항목을 모델링하려면 한 가지 기준이 필요해 정했으며, 사용자 결정이 아니다. 모두 Status **Needs Validation**이고, 사용자 확인은 [open-questions.md](open-questions.md)와 `TASKS/TASK-00000005/open-request.md`에 있다.
- 답변이 가정과 다르면 "영향 Rule / 개념"을 수정한다. Rule ID는 유지하고 내용만 바꾸며, 규칙이 사라지면 `Deprecated`로 표시한다.

## 1. 도메인 가정 (DA)

| ID | 가정 | 근거 | 영향 Rule / 개념 | 확인 | Status |
|---|---|---|---|---|---|
| DA-01 | Daily Calorie Goal을 바꾸면 **변경한 날(User 시간대)부터** 새 값을 적용하고, 그 이전 날짜는 당시 적용 중이던 값을 쓴다. 같은 날 여러 번 바꾸면 마지막 값. 이를 위해 Goal 변경 이력(Goal Change)을 보관한다. | 과거 달성 기록이 목표를 바꿀 때마다 달라지지 않아야 월간 습관 확인(SRC-05)이 의미가 있다. 이력을 보관하면 "현재 값 일괄 적용"으로도 바꿀 수 있다 | BR-USER-003, BR-INTAKE-004, BR-INTAKE-005, Goal Change, AG-05 | OQ-DOMAIN-001, Q-38 | Needs Validation |
| DA-02 | Meal Record의 Meal Date는 **그 Meal Record에 저장된 시간대(기록 또는 식사 일시 변경 당시 기기 시간대)** 로 계산한다. 기기 시간대가 나중에 바뀌어도 과거 기록의 날짜는 바뀌지 않는다. 식사 시간대(아침·점심…)도 같은 기준이다. | WA-22 "UTC로 저장하고 User 시간대를 함께 저장해 집계". 여행 후 과거 기록이 다른 날로 옮겨지지 않는다 | BR-MEAL-016, BR-INTAKE-001, BR-INTAKE-008, Meal Date | OQ-DOMAIN-002, Q-39 | Needs Validation |
| DA-03 | Direct Entry에서 입력하지 않은 Macro("입력 없음")는 합계에서 **0으로 보지 않고 제외**하며, 합계에 "일부 Macro 입력 없음" 표시를 둔다. 모두 입력 없음이면 합계도 입력 없음. | FR-MEAL-020 AC-4 ("0이 아닌 입력 없음"). 0으로 더하면 Macro 비율이 실제보다 낮게 보인다 | BR-INTAKE-002, BR-MEAL-006, BR-INTAKE-007, Nutrition.macroPartiallyMissing | OQ-DOMAIN-003, Q-40 | Needs Validation |
| DA-04 | 값 출처(AI 추정 / 직접 입력)는 Meal Record가 아니라 **Food Item 단위**로 둔다. | 한 Meal Record 안에 두 출처가 섞일 수 있는 경우(Direct Entry 기록을 나중에 AI로 수정 등)에도 표시가 정확하다. Meal Record 단위 Entry Method도 함께 둔다 | BR-MEAL-007, Value Source, Food Item | - (설계 판단) | Needs Validation |
| DA-05 | Direct Entry Food Item에는 **양(g)이 없다** (입력받지 않음). 양은 AI 추정 Food Item에만 필수이다. | FR-MEAL-020 입력 항목은 이름·Calorie·Macro뿐이고 양이 없다 | Food Item.quantity, BR-MEAL-009 | OQ-DOMAIN-004, Q-41 | Needs Validation |
| DA-06 | Account Deletion Record의 삭제 일시는 **최종 확인 시각**이며, 최종 확인 즉시 만든다 (정리 완료 전). | Backup 복구 후 재삭제(WA-40)는 삭제 처리 중에 생긴 데이터도 대상이어야 한다 | AG-04, BR-USER-010 | - | Needs Validation |
| DA-07 | Recognition Limit의 하루는 **요청 시점** User 기기 시간대 기준이다 (Meal Date와 다를 수 있음). | FR-MEAL-012 "하루는 User 시간대 00:00 ~ 24:00", WA-22 | BR-MEAL-029, Daily Recognition Usage | - | Needs Validation |
| DA-08 | Account Deletion이 끝나면 Account는 `DELETED` 상태로 남지 않고 **제거**된다. 남는 것은 Account Deletion Record뿐이다. | WA-13, WA-40, NFR-PRIV-005 (삭제 데이터 미보관) | Account 상태 전이, AG-01, AG-04 | - | Needs Validation |
| DA-09 | 미인증(`PENDING_VERIFICATION`) Account 정리 기간이 정해지기 전에는 **자동 제거하지 않는다**. | 근거 없는 기간을 만들지 않는다 (지침서 16절) | BR-AUTH-020, UnverifiedAccountExpired | OQ-DOMAIN-005, Q-42 | Needs Validation |
| DA-10 | 다시 촬영하면 **같은 식사 기록 진행**에서 Meal Photo만 바꾸고, 이전 Meal Photo는 정리 대상이 된다. | FR-MEAL-001 AC-2, UC-MEAL-001 A7, BR-MEAL-004 (진행당 1장) | BR-MEAL-004, Meal Photo 상태 전이 | - | Needs Validation |
| DA-11 | Direct Entry 입력 중을 별도 상태로 두지 않고, `AI_UNAVAILABLE`·`LIMIT_REACHED`에서 바로 저장(`SAVED`)으로 전이한다. 한도 도달 상태에서 기록을 시작하면 식사 기록 진행은 `LIMIT_REACHED`에서 시작한다. | 입력 중 상태는 Server가 판정할 규칙이 없다 (App 화면 상태) | Meal Recording Draft 상태 전이 | - | Needs Validation |

## 2. 이 단계에서 사용한 작업 가정 (WA)

| WA | 요지 | 사용한 Rule / 개념 |
|---|---|---|
| WA-02, WA-27 | SNS 종류, Android Apple 미제공 | BR-AUTH-001, Login Method |
| WA-05 | Guest·Offline 없음 | BR-AUTH-015, FR-COM-001 처리 |
| WA-07 | 월간 화면 내용 | Monthly Eating Habit, BR-INTAKE-005 ~ 011 |
| WA-08 | 결과 수정·Manual Entry | BR-MEAL-024, Entry Method |
| WA-09 | 외부 AI 사용, 교체 가능 | SD-07, AI 응답 변환 계층 |
| WA-11 | Goal 기본 2,000 kcal | BR-USER-002 |
| WA-13, WA-16 | 앱 내 계정 삭제, Meal Photo Server 보관 | BR-USER-004, 005, Meal Photo 생명주기 |
| WA-14 | Recognition Limit 30회 | BR-MEAL-027 |
| WA-15 | App Variant 무관 Server | Bounded Context 정의, BR-COM-001 |
| WA-19 | Email + 비밀번호, Email 인증, 재설정 메일 | BR-AUTH-005 ~ 013, Email Link |
| WA-20 | 저장 후 수정·삭제 | BR-MEAL-020 ~ 023, Meal Record 상태 전이 |
| WA-21, WA-29 | 앨범 선택, 식사 일시 기본값 | BR-MEAL-013 |
| WA-22 | 하루 경계·UTC + 시간대 저장 | BR-MEAL-015, 016, 029, BR-INTAKE-006 |
| WA-23 | Login Method별 별도 Account | BR-AUTH-004 |
| WA-24 | 저장 전 결과는 App 종료 시 버림 | BR-MEAL-019 |
| WA-25 | 사용 수 포함 기준 | BR-MEAL-028 |
| WA-26 | Web 안내 페이지 | Email Link 처리 (FR-AUTH-012) |
| WA-28 | 여러 기기 동시 로그인 | BR-AUTH-018, BR-MEAL-021 |
| WA-30 | 삭제 부분 실패 시 삭제 상태·재시도 | BR-USER-007, 009, Cleanup Task |
| WA-31 | Goal 1,000 ~ 5,000 kcal | BR-USER-001 |
| WA-32 | 달성일 기준 | BR-INTAKE-005 |
| WA-36 | 사진 형식·크기, 양 범위, 200자 | BR-MEAL-001, 002, 008, 009 |
| WA-37 | 식사 시간대 구간, Macro Calorie 비중 | BR-INTAKE-007, 008 |
| WA-38 | 전체 하루 AI 호출 상한 | BR-MEAL-030 |
| WA-39 | Direct Entry | BR-MEAL-025, 026, Entry Method |
| WA-40 | 삭제 기록·Backup 재삭제 | BR-USER-005, 010, Account Deletion Record |

요구사항 단계 해석 중 사용한 것 : AS-01(BR-AUTH-015), AS-02(BR-MEAL-024, 028), AS-03(BR-MEAL-012), AS-04(BR-AUTH-008), AS-05(BR-MEAL-013), AS-06(BR-AUTH-019), AS-08(BR-MEAL-007, 011, 013), AS-09(BR-INTAKE-008).

사용하지 않은 WA : WA-03, WA-04, WA-06, WA-10, WA-12, WA-17, WA-18, WA-33 ~ WA-35 (기술·운영·성능 가정으로 도메인 규칙에 영향 없음).

## 3. 범위 확인

- 결제(인앱 결제·구독)는 도메인 모델에 포함하지 않는다 (D-04, OUT-09).
- 체중 등 신체 정보, Push 알림, 관리자 Web, Offline 기록은 모델에 없다 (WA-11, OUT-10, WA-06, WA-05).
- 모델은 S1 App에 한정되지 않는다. S2·S3 App도 같은 Context·Rule을 쓸 수 있다 (WA-15). App Style·App Variant는 도메인 개념이 아니다.
