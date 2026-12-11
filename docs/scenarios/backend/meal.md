# Backend Scenario — MEAL (Server System)

- 작성 : TASK-00000003 (2026-12-12)
- AI Food Recognition Service 제공자는 Architecture 단계에서 후보 비교 후 정하고, 교체 가능하도록 Adapter로 설계한다 (WA-09). 별도 영양 DB는 쓰지 않는다.

---

## SCN-BACKEND-MEAL-001 Food Recognition 요청 처리

| 항목 | 내용 |
|---|---|
| Common Scenario | [SCN-COM-MEAL-001](../common/meal.md#scn-com-meal-001-meal-photo로-식사-기록) 5번, [SCN-COM-MEAL-002](../common/meal.md#scn-com-meal-002-recognition-result-수정-저장-전) 2~4번, [SCN-COM-MEAL-003](../common/meal.md#scn-com-meal-003-manual-entry로-식사-기록) 4번, [SCN-COM-MEAL-005](../common/meal.md#scn-com-meal-005-meal-record-수정) 3번 |
| Related Use Case | UC-MEAL-001, UC-MEAL-003 |
| Platform | Backend (Server System) |
| Actors | Server System, AI Food Recognition Service |
| Entry Point | S1 App의 인식 요청 (Meal Photo / 텍스트 / Food Item 수정) |

**Flow**
1. Login Session을 확인한다 ([SCN-COM-AUTH-006](../common/authentication.md)).
2. 요청 입력을 검증한다 — Meal Photo 형식·크기(기준 TBD) 또는 텍스트(음식 이름 필수, 양 > 0).
3. User 시간대 기준 오늘의 Food Recognition 요청 수가 Recognition Limit(기본 30, 설정값) 미만인지 확인한다 (WA-14, WA-22). AI Food Recognition Service를 실제 호출하는 요청(Meal Photo 인식, Manual Entry 추정, Food Item 종류 변경 재추정)만 횟수에 포함한다 (WA-25). Direct Entry는 이 처리를 거치지 않으며 횟수에 포함하지 않는다 (WA-39, FR-MEAL-020).
4. Meal Photo 요청이면 사진을 임시 보관한다 (Meal Record 저장 시 정식 보관으로 전환, 저장되지 않으면 정리 — 보관 기간 TBD, WA-16).
5. AI Food Recognition Service에 요청한다 (Meal Photo 또는 텍스트). 응답 대기 시간 한도는 TBD (RC-10).
6. 응답을 Recognition Result로 정규화한다:
   - Food Item별 이름, 추정 양, Calorie(kcal), Macro(탄수화물·단백질·지방, g) (D-03)
   - 합계 계산은 Server System이 한다 (AI 응답의 합계를 그대로 쓰지 않음)
   - 필수 값 누락·음수·비정상 값은 인식 실패로 처리한다
   - 음식이 없다는 응답은 인식 실패(음식 아님)로 처리한다
7. Recognition Limit 사용 수를 반영한다. AI가 응답한 요청(음식 없음 응답 포함)은 포함하고, AI 호출 실패(서비스 오류·시간 초과)는 차감하지 않는다 (WA-25).
8. Recognition Result를 추정값 표시와 함께 반환한다. 이 단계에서는 Meal Record를 만들지 않는다.

**System Interaction**
```mermaid
sequenceDiagram
    participant APP as S1 App
    participant SRV as Server System
    participant AI as AI Food Recognition Service
    APP->>SRV: 인식 요청 (Meal Photo / 텍스트)
    SRV->>SRV: 인증·입력 검증·Recognition Limit 확인
    alt 제한 초과
        SRV-->>APP: Recognition Limit 초과 (Direct Entry 안내)
    else 허용
        SRV->>AI: 인식 요청
        alt 정상 응답
            AI-->>SRV: Food Item·양·Calorie·Macro
            SRV->>SRV: 정규화·합계 계산·사용 수 반영
            SRV-->>APP: Recognition Result (추정값)
        else 음식 없음 / 비정상 응답
            SRV-->>APP: 인식 실패 (재촬영 / Manual Entry 안내)
        else 오류·시간 초과
            SRV-->>APP: 일시적 오류 (재시도 / Manual Entry / Direct Entry 안내, 사용 수 차감 없음)
        end
    end
```

**Retry Policy**
| 항목 | 내용 |
|---|---|
| 누가 | Server System (자동), User (수동) |
| 언제 | AI Food Recognition Service의 일시 오류·시간 초과 |
| 횟수 / 간격 | Server 자동 재시도 Count: TBD, Interval: TBD (User 대기 시간 기준 RC-10 안에서 결정) |
| 재시도 가능 | 시간 초과, 일시 오류, 요청 한도 초과(외부 서비스 측) |
| 재시도 불가 | 음식 없음, 입력 형식 오류, User Recognition Limit 초과 |
| 최종 실패 | User에게 재시도 / Manual Entry / Direct Entry 안내 ([SCN-ERR-MEAL-002](../error/meal.md), [SCN-COM-MEAL-007](../common/meal.md#scn-com-meal-007-direct-entry로-식사-기록), FR-MEAL-020) |

**Logging / Monitoring** : 요청 시각, User 식별자, 요청 종류(사진/텍스트/수정), 응답 시간, 결과(성공/음식 없음/오류/시간 초과), 외부 서비스 오류 코드. Meal Photo 내용과 외부 서비스 API Key는 Log에 남기지 않는다. 외부 서비스 오류율·응답 시간은 운영 확인 대상이다 (UC-OPS-004).

**Related Requirements** : FR-MEAL-020 (Direct Entry로의 전환, 이 처리 대상 아님)

**Failure Scenario References** : [SCN-ERR-MEAL-001](../error/meal.md) ~ 005, SCN-ERR-MEAL-010, [SCN-ERR-SYSTEM-002](../error/system.md)
