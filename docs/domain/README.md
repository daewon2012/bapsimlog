# 밥심로그 Domain Analysis & Modeling

- 작성 : TASK-00000005 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/domain.md` (읽기 전용)
- 입력 : `docs/requirements/`(FR 68, NFR 93), `docs/use-cases/`(19), `docs/scenarios/`(87), `PLAN/reference/`(D-01 ~ D-04, WA-02 ~ WA-40), `GLOSSARY.md`
- 범위 : S1 App(Android·iOS) + Server System (D-02). 도메인 규칙은 App Variant와 무관하다 (WA-15). 결제 제외 (D-04).
- 기준 우선순위 : 사용자 결정(D) > `PLAN/Require.md`(SRC) > 작업 가정(WA) > 도메인 가정(DA, 이 단계)

## 1. 분석 개요

밥심로그의 비즈니스 핵심은 **"사진 한 장으로 식사를 기록(식사 기록)하고, 그 기록을 하루·한 달 단위로 목표와 비교해 습관을 보는 것(섭취 분석)"** 이다. 이 둘을 Core Subdomain으로 깊게 모델링하고, 목표 관리·AI 사용량 관리·개인 데이터 수명 관리는 Supporting, 인증·외부 AI 연동·배포 운영은 Generic으로 필요한 만큼만 모델링했다. API·화면·Table·Class는 다루지 않는다.

```mermaid
flowchart TB
    subgraph CORE["Core"]
        MR["식사 기록<br/>BC-03 Meal Recording"]
        IA["섭취 분석<br/>BC-05 Intake Analysis"]
    end
    subgraph SUP["Supporting"]
        UP["목표 관리<br/>BC-02 User Profile"]
        RQ["AI 사용량 관리<br/>BC-04 Recognition Quota"]
        LC["개인 데이터 수명 관리<br/>(Account Deletion, Cleanup Task)"]
    end
    subgraph GEN["Generic"]
        ID["인증·계정<br/>BC-01 Identity & Account"]
        AI["외부 AI 연동<br/>(BC-03 변환 계층)"]
        OP["배포·운영<br/>BC-06 Release Operations"]
    end
    MR -->|Meal Record| IA
    UP -->|날짜별 Goal| IA
    RQ -->|인식 허용| MR
    AI -->|Recognition Result| MR
    ID -->|Account ID| MR
    ID -->|AccountDeletionRequested| LC
```

## 2. 결과 요약

| 항목 | 수 | 문서 |
|---|---|---|
| Subdomain | 8 (Core 2, Supporting 3, Generic 3) | [subdomains.md](subdomains.md) |
| Bounded Context | 6 (+ 외부 시스템 4, Shared Kernel 1) | [bounded-contexts.md](bounded-contexts.md) |
| Entity | 15 (Aggregate 내부 Entity Food Item·Verification Record 포함) | [domain-model.md](domain-model.md) |
| Value Object | 31 | [value-objects.md](value-objects.md) |
| Domain Event | 25 | [domain-events.md](domain-events.md) |
| Business Rule | 84 (AUTH 21, USER 11, MEAL 31, INTAKE 11, OPS 8, COM 2) | [business-rules.md](business-rules.md) |
| 오류 코드 | 60 | [business-rules.md](business-rules.md) 8절 |
| 상태 전이 | 9 Entity | [state-transition.md](state-transition.md) |
| Aggregate | 13 | [aggregates.md](aggregates.md) |
| Traceability | FR 68/68, UC 19/19, BR 84/84 | [domain-traceability.md](domain-traceability.md) |
| 도메인 가정 | DA-01 ~ DA-11 | [assumptions.md](assumptions.md) |
| Open Question | OQ-DOMAIN-001 ~ 012 (사용자 질문 Q-38 ~ Q-45) | [open-questions.md](open-questions.md) |

## 3. Domain 목록

| Domain (ID 접두어) | 주요 개념 | Rule |
|---|---|---|
| AUTH | Account, Login Method, Email Link, Login Session | BR-AUTH-001 ~ 021 |
| USER | Daily Calorie Goal, Account Deletion, Account Deletion Record, Cleanup Task | BR-USER-001 ~ 011 |
| MEAL | Meal Recording Draft, Meal Photo, Recognition Result, Meal Record, Food Item, Daily Recognition Usage | BR-MEAL-001 ~ 031 |
| INTAKE | Daily Intake, Goal Comparison, Monthly Eating Habit, Macro Ratio, Meal Time Slot | BR-INTAKE-001 ~ 011 |
| OPS | Release Package, Verification Record, Deployment Run | BR-OPS-001 ~ 008 |
| COM | App Version, 요청 단위 원자성 | BR-COM-001 ~ 002 |

## 4. 이전 단계에서 넘어온 TBD 처리

| TBD (출처) | 처리 |
|---|---|
| Daily Calorie Goal 이력 — 과거 날짜 판정 (FR-USER-001, FR-INTAKE-002, 008) | Goal Change 이력 모델 + BR-USER-003 (DA-01, OQ-DOMAIN-001) |
| 시간대 변경 시 과거 기록 집계 기준 (FR-MEAL-013, NFR-INTEG-003) | BR-MEAL-016 : 기록에 저장된 시간대 기준 (DA-02, OQ-DOMAIN-002) |
| 미인증 Account 정리 (FR-AUTH-006) | BR-AUTH-020, 기간 TBD (DA-09, OQ-DOMAIN-005) |
| 상태 이름 (Scenario README, UC-USER-002 E2) | [state-transition.md](state-transition.md) : `PENDING_VERIFICATION`(인증대기) / `ACTIVE`(사용가능) / `DELETING`(삭제 처리 중) 등 9개 Entity |
| Direct Entry 입력 없는 Macro 집계 (FR-MEAL-020 AC-4) | BR-INTAKE-002 (DA-03, OQ-DOMAIN-003) |

## 5. 이후 단계 안내

| 단계 | 이 문서에서 볼 곳 |
|---|---|
| Security (TASK-00000006) | 개인 데이터를 가진 Entity(Account, Meal Photo, Meal Record, Consent), BR-AUTH-* 의 TBD 값, OQ-DOMAIN-009, 012 |
| Architecture (TASK-00000007) | Bounded Context·Context Map, Generic Subdomain의 외부 솔루션 검토, OQ-DOMAIN-010 |
| Feature (TASK-00000008) | Aggregate의 Command·Rule·Event, 상태 전이, 오류 코드 |
| Database (TASK-00000010) | Aggregate → Table, 불변 조건 → Constraint, Volatile Rule은 CHECK 금지, 동시 수정 가능성 → version |
| Test | Business Rule 예시표의 정상·위반·경계 값 |

용어는 `GLOSSARY.md`의 "도메인 분석에서 추가한 용어 (TASK-00000005)" 절에 추가했다.
