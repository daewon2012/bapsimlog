# Common Scenario — MEAL (식사 기록)

- 작성 : TASK-00000003 (2026-12-12)
- 관련 Use Case : [UC-MEAL.md](../../use-cases/UC-MEAL.md) (UC-MEAL-001 ~ 004)
- 공통 전제 : 모든 Scenario는 [SCN-COM-AUTH-006](authentication.md) 인증 확인을 통과한 뒤 시작한다 (CR-01). Network 단절 시 Offline 저장 없이 오류 안내·재시도 (CR-03, WA-05).
- Food Recognition은 Server System을 거쳐 AI Food Recognition Service로 수행한다. Mobile App은 AI Food Recognition Service를 직접 호출하지 않는다 (WA-09).
- Calorie 단위 kcal, Macro 단위 g. Recognition Result와 그 값은 추정값임을 표시한다 (CR-04, D-03).

## 상태 모델

### 식사 기록 진행 (저장 전, Server에 Meal Record 없음)
```mermaid
stateDiagram-v2
    [*] --> 사진확정: 촬영 / 앨범 선택 (SCN-COM-MEAL-001)
    [*] --> 텍스트입력: Manual Entry (SCN-COM-MEAL-003)
    사진확정 --> 인식중: Food Recognition 요청
    텍스트입력 --> 인식중: 텍스트 추정 요청
    인식중 --> 결과확인: Recognition Result 수신
    인식중 --> 인식실패: 음식 아님 / AI 오류 / Recognition Limit
    인식실패 --> 사진확정: 다시 촬영
    인식실패 --> 텍스트입력: Manual Entry 전환
    결과확인 --> 결과확인: Food Item 수정 → 재계산 (SCN-COM-MEAL-002)
    결과확인 --> 저장됨: 저장
    결과확인 --> 취소됨: 취소 / 이탈
    인식실패 --> 직접입력: Direct Entry (WA-39)
    [*] --> 직접입력: Recognition Limit 도달 시 (SCN-COM-MEAL-007)
    직접입력 --> 저장됨: 저장 (AI 호출 없음)
    취소됨 --> [*]
```

### Meal Record (저장 후)
```mermaid
stateDiagram-v2
    [*] --> 저장됨: SCN-COM-MEAL-001 / 003 / 007
    저장됨 --> 저장됨: 수정 (SCN-COM-MEAL-005)
    저장됨 --> 삭제됨: 삭제 (SCN-COM-MEAL-006) / Account Deletion
    삭제됨 --> [*]
```

---

## SCN-COM-MEAL-001 Meal Photo로 식사 기록

| 항목 | 내용 |
|---|---|
| Related Use Case | UC-MEAL-001 Meal Recording (Main Flow, A1, A6, A7) |
| Purpose | User가 Meal Photo 하나로 Food Item과 Calorie·Macro를 Meal Record로 남겨 Daily Intake에 반영한다 (SRC-01, SRC-04, D-03). |
| Actors | User, AI Food Recognition Service, System |
| Preconditions | User가 로그인 상태이다. Network 연결. 오늘 Food Recognition 요청 수가 Recognition Limit(기본 30회, WA-14) 미만이다. |
| Trigger | User가 식사 기록을 시작한다 (S1 Camera-first: 홈의 핵심 동작). |

**Main Flow**
1. User가 식사 기록을 시작한다.
2. User가 Meal Photo를 얻는다 — 촬영 또는 기기에 저장된 사진 선택 (WA-21). 플랫폼별 방법은 [SCN-MOBILE-MEAL-001](../mobile/meal.md), [SCN-MOBILE-MEAL-002](../mobile/meal.md).
3. User가 Meal Photo 사용을 확정한다. 확정 전에는 다시 얻을 수 있으며 Recognition Limit에 포함하지 않는다 (UC-MEAL-001 A7).
4. System이 Meal Photo를 Server System으로 보낸다.
5. Server System이 Food Recognition을 처리한다 ([SCN-BACKEND-MEAL-001](../backend/meal.md)): Recognition Limit 확인 → AI Food Recognition Service 요청 → Food Item 목록(여러 개 가능, RC-02)·추정 양·Calorie·Macro 정리.
6. System이 Recognition Result(Food Item별 값과 합계, 추정값 표시)와 식사 일시를 보여 준다. 식사 일시 기본값은 촬영·등록 시각이다 (WA-21).
7. User가 Recognition Result를 확인한다. 필요하면 수정한다 ([SCN-COM-MEAL-002](#scn-com-meal-002-recognition-result-수정-저장-전)). 식사 일시를 바꿀 수 있다 (WA-21).
8. User가 저장을 요청한다.
9. Server System이 Meal Photo, 식사 일시(UTC와 User 시간대, WA-22), Food Item 목록, 총 Calorie·Macro로 Meal Record를 저장한다 (WA-16).
10. System이 저장 완료를 알리고 해당 날짜의 Daily Intake에 반영된 결과를 보여 준다 ([SCN-COM-INTAKE-001](intake.md)).

**Alternative Flow**
- 2a. 앨범 선택 시 식사 일시 기본값은 사진의 촬영 일시(EXIF)가 있으면 그 값, 없으면 등록 시각이다. User가 변경할 수 있다 (WA-29).
- 3a~8a. User가 취소·이탈하면 Meal Record를 만들지 않는다 ([SCN-ERR-MEAL-012](../error/meal.md)).
- 5a. 인식에 실패하면 다시 촬영 또는 Manual Entry([SCN-COM-MEAL-003](#scn-com-meal-003-manual-entry로-식사-기록))로 전환한다 ([SCN-ERR-MEAL-001](../error/meal.md), [SCN-ERR-MEAL-002](../error/meal.md)).
- 5b. AI Food Recognition Service 장애 또는 Recognition Limit 도달이면 Direct Entry([SCN-COM-MEAL-007](#scn-com-meal-007-direct-entry로-식사-기록))로 전환할 수 있다 (WA-39, FR-MEAL-020).

| Entity | Before State | Action | After State |
|---|---|---|---|
| 식사 기록 진행 | 없음 | 2~7 | 사진확정 → 인식중 → 결과확인 |
| Meal Record | 없음 | 저장 (9) | 저장됨 |
| Recognition Limit 사용 수 | n | Food Recognition 요청 (5) | n+1 (AI가 응답한 요청만 포함, AI 호출 실패는 차감 없음 — WA-25) |
| Daily Intake (해당 날짜) | 기존 합계 | 반영 | 합계 + Meal Record 값 |

**Business Rules**
- Recognition Limit: User별 하루 30회(설정값) (WA-14). 하루 경계는 User 기기 시간대 00:00 (WA-22).
- Recognition Result는 추정값임을 항상 표시한다 (RC-09, CR-04). 단, Direct Entry 값은 User 입력값으로 구분한다 (WA-39).
- 한 번의 저장 요청은 Meal Record 하나만 만든다 (중복 저장 방지, [SCN-ERR-MEAL-007](../error/meal.md)).
- 저장 재시도 시 Food Recognition을 다시 요청하지 않는다 (UC-MEAL-001 E7).
- 식사 구분(아침·점심·저녁·간식)은 입력하지 않는다. 식사 시간대는 식사 일시로 판단한다 (UC-MEAL-001 TBD, WA-07).
- Meal Photo는 계정 삭제 또는 Meal Record 삭제 시까지 보관한다 (WA-16).

**Related Data** : Meal Photo, Recognition Result, Food Item, Meal Record, Recognition Limit 사용 기록, Daily Intake

**Related Scenarios**
- Platform : [SCN-MOBILE-MEAL-001](../mobile/meal.md) 촬영, [SCN-MOBILE-MEAL-002](../mobile/meal.md) 앨범 선택, [SCN-MOBILE-MEAL-003](../mobile/meal.md) 인식 중 Background 전환
- Backend : [SCN-BACKEND-MEAL-001](../backend/meal.md)
- Failure : [SCN-ERR-AUTHZ-002](../error/authorization.md) 카메라 권한 거부, SCN-ERR-AUTHZ-003 사진 접근 제한, [SCN-ERR-MEAL-001](../error/meal.md) ~ 007, SCN-ERR-MEAL-012, [SCN-ERR-NETWORK-003](../error/network.md) 업로드 중단, [SCN-ERR-NETWORK-002](../error/network.md)

```mermaid
sequenceDiagram
    actor U as User
    participant APP as S1 App
    participant SRV as Server System
    participant AI as AI Food Recognition Service
    U->>APP: 식사 기록 시작, Meal Photo 확정
    APP->>SRV: Meal Photo 전송
    SRV->>SRV: 인증·Recognition Limit 확인 (WA-14)
    SRV->>AI: Food Recognition 요청
    AI-->>SRV: Food Item·양·Calorie·Macro
    SRV-->>APP: Recognition Result (추정값)
    U->>APP: 확인 (필요 시 수정, 식사 일시 변경)
    APP->>SRV: Meal Record 저장 요청 (중복 방지 식별 포함)
    SRV-->>APP: 저장 완료
    APP-->>U: Daily Intake 반영 결과
```

---

## SCN-COM-MEAL-002 Recognition Result 수정 (저장 전)

| 항목 | 내용 |
|---|---|
| Related Use Case | UC-MEAL-001 A2, A3 |
| Purpose | AI가 잘못 인식한 Food Item의 종류·양을 User가 바로잡아 정확한 값으로 저장한다 (WA-08, RC-03). |
| Actors | User, AI Food Recognition Service, System |
| Preconditions | Recognition Result가 표시되어 있다 (결과확인 상태). |
| Trigger | User가 Food Item 하나의 수정을 요청한다. |

**Main Flow**
1. User가 Food Item의 종류(음식 이름) 또는 양을 바꾼다.
2. 종류가 바뀌면 Server System이 AI Food Recognition Service에 텍스트 기반 추정을 요청해 해당 Food Item의 Calorie·Macro를 다시 구한다 (WA-08, WA-09).
3. 양만 바뀌면 Server System이 해당 Food Item의 Calorie·Macro를 다시 계산한다 (비례 계산 / AI 재추정 방식은 설계 단계에서 결정, UC-MEAL-001 A2).
4. Server System이 Food Item별 값과 합계를 다시 계산한다.
5. System이 갱신된 Recognition Result를 보여 준다. [SCN-COM-MEAL-001](#scn-com-meal-001-meal-photo로-식사-기록) 7번으로 돌아간다.

**Alternative Flow**
- 1a. Food Item 추가(Manual Entry 텍스트 추정)·제외 — WA-08은 종류·양 수정만 명시. 추가·제외 허용 여부는 Q-19 답변 대기 (UC-MEAL-001 A3). 허용 시 4번으로 진행한다.

| Entity | Before State | Action | After State |
|---|---|---|---|
| Recognition Result (저장 전) | 원래 값 | 수정·재계산 | 수정된 값 (아직 저장 안 됨) |
| Recognition Limit 사용 수 | n | 텍스트 재추정 (2) | n+1 (AI 실제 호출, WA-25) |

**Business Rules** : 수정된 값도 추정값으로 표시한다 (WA-08). 재계산 실패 시 수정 전 값이 유지된다.

**Related Scenarios** : [SCN-ERR-MEAL-010](../error/meal.md) 재계산 실패, SCN-ERR-MEAL-004 잘못된 입력, SCN-ERR-MEAL-003 Recognition Limit

---

## SCN-COM-MEAL-003 Manual Entry로 식사 기록

| 항목 | 내용 |
|---|---|
| Related Use Case | UC-MEAL-001 A4 (인식 실패 후), A5 (사진 없이), E1 (카메라 권한 거부 후 대체) |
| Purpose | 사진 인식이 실패했거나 User가 원할 때 음식 이름·양 텍스트로 Calorie·Macro를 추정해 기록한다 (WA-08, RC-04). |
| Actors | User, AI Food Recognition Service, System |
| Preconditions | User가 로그인 상태이다. Network 연결. |
| Trigger | User가 텍스트 입력을 선택한다 (처음부터 또는 인식 실패 후). |

**Main Flow**
1. User가 Manual Entry를 선택한다.
2. User가 음식 이름과 양을 하나 이상 제출한다.
3. System이 필수 항목(음식 이름, 양 > 0)을 검증한다.
4. Server System이 AI Food Recognition Service에 텍스트 기반 추정을 요청하고 Recognition Result를 정리한다 ([SCN-BACKEND-MEAL-001](../backend/meal.md)).
5. [SCN-COM-MEAL-001](#scn-com-meal-001-meal-photo로-식사-기록) 6번(결과 확인)부터 같은 흐름으로 저장한다.

**Alternative Flow**
- 1a. 인식 실패 후 전환이면 확정한 Meal Photo를 Meal Record에 함께 저장한다 (UC-MEAL-001 A4).
- 1b. 처음부터 Manual Entry이면 Meal Record에 Meal Photo가 없다 (UC-MEAL-001 A5).

| Entity | Before State | Action | After State |
|---|---|---|---|
| Meal Record | 없음 | 저장 | 저장됨 (Meal Photo 있음 / 없음) |
| Recognition Limit 사용 수 | n | 텍스트 추정 | n+1 (AI 실제 호출, WA-25) |

**Business Rules**
- Manual Entry 결과도 추정값으로 표시한다 (WA-08).
- Manual Entry는 AI를 호출하므로 Recognition Limit에 포함한다 (WA-25). Limit 도달 또는 AI 장애 시에는 AI를 쓰지 않는 Direct Entry([SCN-COM-MEAL-007](#scn-com-meal-007-direct-entry로-식사-기록), FR-MEAL-020)를 제공한다.

**Related Scenarios** : [SCN-COM-MEAL-007](#scn-com-meal-007-direct-entry로-식사-기록) Direct Entry, [SCN-ERR-MEAL-004](../error/meal.md) 잘못된 입력, SCN-ERR-MEAL-002 AI 오류, SCN-ERR-MEAL-003 Recognition Limit, SCN-ERR-MEAL-006 저장 실패, SCN-ERR-MEAL-007 중복 저장

---

## SCN-COM-MEAL-004 Meal Record 상세 확인

| 항목 | 내용 |
|---|---|
| Related Use Case | UC-MEAL-002 Meal Record Detail View |
| Purpose | User가 저장된 Meal Record의 Meal Photo, 식사 일시, Food Item별 양·Calorie·Macro, 합계를 다시 확인한다. |
| Actors | User, System |
| Preconditions | User가 로그인 상태이다. 확인할 Meal Record가 있다. |
| Trigger | User가 Daily Intake 목록 또는 Monthly Eating Habit 달력에서 Meal Record 하나를 선택한다. |

**Main Flow**
1. User가 Meal Record 하나를 선택한다.
2. Server System이 Meal Record가 User 소유인지 확인하고 내용을 반환한다 (CR-02).
3. System이 Meal Photo, 식사 일시, Food Item별 값, 합계를 추정값 표시와 함께 보여 준다.
4. User가 수정([SCN-COM-MEAL-005](#scn-com-meal-005-meal-record-수정)) 또는 삭제([SCN-COM-MEAL-006](#scn-com-meal-006-meal-record-삭제))로 진행할 수 있다.

**Alternative Flow** : 3a. Meal Photo가 없는 Meal Record(Manual Entry)는 값만 보여 준다.

| Entity | Before State | Action | After State |
|---|---|---|---|
| Meal Record | 저장됨 | 조회 | 저장됨 (변경 없음) |

**Related Scenarios** : [SCN-ERR-MEAL-008](../error/meal.md) 대상 없음, SCN-ERR-MEAL-011 Meal Photo 불러오기 실패, [SCN-ERR-AUTHZ-001](../error/authorization.md) 타인 데이터, [SCN-ERR-NETWORK-001](../error/network.md)

---

## SCN-COM-MEAL-005 Meal Record 수정

| 항목 | 내용 |
|---|---|
| Related Use Case | UC-MEAL-003 Meal Record Correction |
| Purpose | 저장 후 잘못을 발견한 User가 Food Item·양·식사 일시를 바로잡아 Daily Intake를 정확하게 유지한다 (WA-20). |
| Actors | User, AI Food Recognition Service (종류 변경 시), System |
| Preconditions | User가 로그인 상태이다. 수정할 Meal Record가 User 소유이다. |
| Trigger | User가 Meal Record 상세에서 수정을 요청한다. |

**Main Flow**
1. User가 수정을 요청하고, System이 현재 Food Item 목록·양·식사 일시를 수정 가능한 상태로 보여 준다.
2. User가 Food Item의 종류·양 또는 식사 일시를 바꾼다 (WA-20, WA-21).
3. Food Item이 바뀌면 Server System이 [SCN-COM-MEAL-002](#scn-com-meal-002-recognition-result-수정-저장-전)와 같은 방식으로 Calorie·Macro와 합계를 다시 계산한다.
4. User가 저장을 요청한다.
5. Server System이 User가 수정을 시작할 때 본 내용 이후 Meal Record가 바뀌거나 삭제되지 않았는지 확인한다 (UC-MEAL-003 E2).
6. Server System이 Meal Record를 갱신한다.
7. System이 갱신 완료를 알리고 관련 날짜의 Daily Intake·Monthly Eating Habit에 반영한다. 식사 일시가 다른 날짜로 바뀌면 이전 날짜와 새 날짜가 모두 바뀐다.

**Alternative Flow** : 4a. User가 취소하면 Meal Record는 변경되지 않는다.

| Entity | Before State | Action | After State |
|---|---|---|---|
| Meal Record | 저장됨 (값 A) | 수정 | 저장됨 (값 B). Meal Photo는 변경 없음 |
| Daily Intake (이전·새 날짜) | 기존 합계 | 재집계 | 수정 반영 |

**Business Rules**
- Meal Photo는 수정 대상이 아니다 (UC-MEAL-003 Postconditions).
- 동시 변경 충돌 시 이번 수정은 저장하지 않는다 (UC-MEAL-003 E2).
- Food Item 추가·제외 허용 여부는 Q-19 답변 대기 (SCN-COM-MEAL-002 1a와 같음).

**Related Scenarios** : [SCN-ERR-MEAL-009](../error/meal.md) 동시 충돌, SCN-ERR-MEAL-010 재계산 실패, SCN-ERR-MEAL-004 잘못된 입력, SCN-ERR-MEAL-008 대상 없음, SCN-ERR-MEAL-006 저장 실패, [SCN-ERR-NETWORK-002](../error/network.md)

---

## SCN-COM-MEAL-006 Meal Record 삭제

| 항목 | 내용 |
|---|---|
| Related Use Case | UC-MEAL-004 Meal Record Deletion |
| Purpose | 잘못·중복 기록한 Meal Record를 없애 Daily Intake가 실제 섭취와 맞게 한다 (WA-20). |
| Actors | User, System |
| Preconditions | User가 로그인 상태이다. 삭제할 Meal Record가 User 소유이다. |
| Trigger | User가 Meal Record 상세에서 삭제를 요청한다. |

**Main Flow**
1. User가 삭제를 요청한다.
2. System이 복구할 수 없음을 안내하고 확인을 요청한다. User가 확인한다.
3. Server System이 Meal Record와 연결된 Meal Photo를 삭제한다 (WA-16).
4. System이 삭제 완료를 알리고 Daily Intake·Monthly Eating Habit에서 값을 뺀 결과를 보여 준다.

**Alternative Flow** : 2a. User가 취소하면 변경이 없다.

| Entity | Before State | Action | After State |
|---|---|---|---|
| Meal Record / Meal Photo | 저장됨 | 삭제 | 삭제됨 (없음) |
| Daily Intake | 기존 합계 | 재집계 | 합계 − 해당 값 |

**Business Rules** : 이미 삭제된 Meal Record의 삭제 요청은 성공과 같은 결과로 처리한다 (UC-MEAL-004 E1, 멱등).

**Related Scenarios** : [SCN-ERR-MEAL-008](../error/meal.md) 대상 없음, SCN-ERR-MEAL-013 Meal Photo 삭제 부분 실패, SCN-ERR-MEAL-009 동시 충돌, [SCN-ERR-NETWORK-002](../error/network.md)

---

## SCN-COM-MEAL-007 Direct Entry로 식사 기록

| 항목 | 내용 |
|---|---|
| Related Use Case | UC-MEAL-001 A9 (E3·E5에서 진입) |
| Related Requirement | FR-MEAL-020 (WA-39, AS-08) |
| Purpose | Recognition Limit에 도달했거나 AI Food Recognition Service가 장애일 때도 User가 AI 없이 식사를 기록할 수 있게 한다 (WA-39). |
| Actors | User, System (AI Food Recognition Service 참여 없음) |
| Preconditions | User가 로그인 상태이다. Network 연결. AI 인식·추정이 Recognition Limit 도달([SCN-ERR-MEAL-003](../error/meal.md)) 또는 AI 장애([SCN-ERR-MEAL-002](../error/meal.md))로 불가하다. |
| Trigger | User가 실패 안내에서 직접 입력을 선택한다. |

**Main Flow**
1. User가 Direct Entry를 선택한다.
2. User가 Food Item별 음식 이름과 Calorie(kcal)를 입력한다 (필수). Macro(탄수화물·단백질·지방, g)는 선택 입력이다.
3. System이 입력을 검증한다 (음식 이름 필수, Calorie 필수·숫자, Macro 입력 시 숫자 — 범위는 FR-MEAL-014) ([SCN-ERR-MEAL-004](../error/meal.md)).
4. System이 Food Item별 값과 합계를 보여 주고, 식사 일시를 정한다 (기본값과 변경은 SCN-COM-MEAL-001과 같음, WA-21·WA-29).
5. User가 저장을 요청한다.
6. Server System이 AI Food Recognition Service를 호출하지 않고 Meal Record를 저장한다. 사진 흐름에서 진입했으면 확정한 Meal Photo를 함께 저장한다 (AS-08). 입력하지 않은 Macro는 "입력 없음"으로 둔다 (AS-08).
7. System이 저장 완료를 알리고 Daily Intake에 반영한다 ([SCN-COM-INTAKE-001](intake.md)).

| Entity | Before State | Action | After State |
|---|---|---|---|
| 식사 기록 진행 | 인식실패 / (Limit 도달) | 직접 입력 | 직접입력 |
| Meal Record | 없음 | 저장 (6) | 저장됨 (입력 출처: User 직접 입력) |
| Recognition Limit 사용 수 | n | - | n (포함하지 않음, WA-39) |

**Business Rules**
- Direct Entry는 AI를 호출하지 않으며 Recognition Limit에 포함하지 않는다 (WA-39).
- Direct Entry 값은 추정값으로 표시하지 않고 User 입력값임을 구분해 표시한다 (CR-04 예외, WA-39, FR-MEAL-006).
- 저장·중복 방지 규칙은 SCN-COM-MEAL-001과 같다 ([SCN-ERR-MEAL-007](../error/meal.md)). Daily Intake·Monthly Eating Habit 집계에 다른 Meal Record와 같이 포함된다.
- 입력하지 않은 Macro를 Daily Intake·월간 Macro 균형 합계에서 어떻게 표시할지(0으로 합산 / 별도 표시)는 TBD (TASK-00000005·Screen 단계).

**Related Data** : Meal Record(값 출처 구분), Food Item, Meal Photo(선택)

**Related Scenarios** : [SCN-ERR-MEAL-002](../error/meal.md), [SCN-ERR-MEAL-003](../error/meal.md) (진입), [SCN-ERR-MEAL-004](../error/meal.md) 잘못된 입력, SCN-ERR-MEAL-006 저장 실패, SCN-ERR-MEAL-007 중복 저장, [SCN-ERR-NETWORK-001](../error/network.md), [SCN-ERR-NETWORK-002](../error/network.md)

---

## Failure Checklist (지침서 20절)

| 항목 | MEAL-001 | MEAL-002 | MEAL-003 | MEAL-004 | MEAL-005 | MEAL-006 | MEAL-007 |
|---|---|---|---|---|---|---|---|
| Network Failure | NETWORK-001, 003 | NETWORK-001 | NETWORK-001 | NETWORK-001 | NETWORK-001 | NETWORK-001 | NETWORK-001 |
| Authentication Failure | AUTH-011 | AUTH-011 | AUTH-011 | AUTH-011 | AUTH-011 | AUTH-011 | AUTH-011 |
| Permission Denied | AUTHZ-002, 003 | N/A | N/A | AUTHZ-001 | AUTHZ-001 | AUTHZ-001 | N/A |
| Invalid Input | MEAL-005 | MEAL-004 | MEAL-004 | N/A | MEAL-004 | N/A | MEAL-004 |
| Missing Input | MEAL-004 | MEAL-004 | MEAL-004 | N/A | MEAL-004 | N/A | MEAL-004 |
| Duplicate Request | MEAL-007 | 마지막 수정 기준 | MEAL-007 | N/A (조회) | MEAL-009 | 멱등 (MEAL-008) | MEAL-007 |
| Resource Not Found | N/A | N/A | N/A | MEAL-008 | MEAL-008 | MEAL-008 | N/A |
| State Conflict | MEAL-012 | N/A | N/A | N/A | MEAL-009 | MEAL-009 | N/A |
| Server Error | SYSTEM-001, MEAL-006 | SYSTEM-001 | SYSTEM-001, MEAL-006 | SYSTEM-001 | MEAL-006 | SYSTEM-001 | SYSTEM-001, MEAL-006 |
| External API Failure | MEAL-001, 002 | MEAL-010 | MEAL-002 | N/A | MEAL-010 | N/A | N/A (AI 호출 없음) |
| Timeout | MEAL-002, NETWORK-002 | MEAL-010 | MEAL-002 | NETWORK-002 | NETWORK-002 | NETWORK-002 | NETWORK-002 |
| Retry | MEAL-002 (Server 자동 TBD + User 수동) | User 수동 | User 수동 | User 수동 | User 수동 | User 수동 | User 수동 |
| Partial Failure | MEAL-011 (사진 저장·기록 저장 분리 시 TBD) | N/A | N/A | MEAL-011 | N/A | MEAL-013 | N/A |
| Concurrent Request | MEAL-007 | N/A | MEAL-007 | N/A | MEAL-009 | MEAL-009 | MEAL-007 |
