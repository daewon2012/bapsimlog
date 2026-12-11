# Domain Analysis & Modeling 완료 (TASK-00000005)

- 완료일 : 2026-12-12
- 지침서 : `.ai/templates/templates/app/docs/domain.md`
- 범위 : S1 App(Android·iOS) + Server System (D-02). 도메인 규칙은 App Variant와 무관 (WA-15). 결제 제외 (D-04)
- 기준 : 사용자 결정(D) > `PLAN/Require.md`(SRC) > 작업 가정(WA) > 도메인 가정(DA, 이 단계). WA·DA를 쓴 곳에 ID 표시. 근거 없는 수치는 TBD

## 결과 요약

| 항목 | 결과 |
|---|---|
| Subdomain | 8 — Core 2 (식사 기록, 섭취 분석), Supporting 3 (목표 관리, AI 사용량 관리, 개인 데이터 수명 관리), Generic 3 (인증·계정, 외부 AI 음식 인식 연동, 배포·운영) |
| Bounded Context | 6 — Identity & Account, User Profile, Meal Recording, Recognition Quota, Intake Analysis, Release Operations (+ Shared Kernel : Account ID·Nutrition·User Time Zone, 외부 시스템 4) |
| Entity | 15 |
| Value Object | 31 |
| Aggregate | 13 (Intake Analysis는 계산 전용이라 Aggregate 없음) |
| Domain Event | 25 |
| Business Rule | 84 — AUTH 21, USER 11, MEAL 31, INTAKE 11, OPS 8, COM 2 (불변 16, 검증 15, 계산 8, 판정·정책 27, 상태 전이 13, 시간 5) |
| 오류 코드 | 60 (Rule 위반 58 + 상태 전이 전용 2) |
| 상태 전이 | 9 Entity (Account, Login Session, Email Link, Meal Recording Draft, Meal Photo, Meal Record, Cleanup Task, Deployment Run, Release Package) — 허용되지 않는 전이와 오류 코드 포함 |
| Traceability | FR 68/68, Use Case 19/19, Business Rule 84/84 (적용 대상·출처) |

## 이전 단계에서 넘어온 TBD 처리
| TBD | 처리 |
|---|---|
| Daily Calorie Goal 이력 (과거 날짜 판정) | Goal Change 이력 + BR-USER-003 (DA-01 : 변경한 날부터 적용), Q-38 |
| 시간대 변경 시 과거 기록 집계 기준 | BR-MEAL-016 (DA-02 : 기록에 저장된 시간대 기준), Q-39 |
| 미인증 Account 정리 | BR-AUTH-020, 기간 TBD (DA-09 : 결정 전 자동 제거 없음), Q-42 |
| 상태 이름 | `docs/domain/state-transition.md`에서 확정 (`PENDING_VERIFICATION`/인증대기, `ACTIVE`/사용가능, `DELETING`/삭제 처리 중 등) |
| Direct Entry 입력 없는 Macro 집계 | BR-INTAKE-002 (DA-03 : 0이 아니라 제외 + 일부 입력 없음 표시), Q-40 |

## Assumptions
- 도메인 가정 DA-01 ~ DA-11 (모두 Needs Validation). 사용자 확인이 필요한 것은 DA-01, 02, 03, 05, 09
- 사용한 작업 가정 : WA-02, 05, 07 ~ 09, 11, 13 ~ 16, 19 ~ 32, 36 ~ 40 / 요구사항 해석 AS-01 ~ 06, 08, 09 (`docs/domain/assumptions.md` 2절)

## Open Questions
- 총 12개 (OQ-DOMAIN-001 ~ 012)
  - 새 사용자 질문 8개 : Q-38 ~ Q-45 (`open-request.md`) — Goal 과거 적용, 시간대 변경, Macro 입력 없음 집계, Direct Entry 양·수정, 미인증 정리 기간, Direct Entry 값 상한, 전체 AI 상한 시간대, Direct Entry 상시 허용
  - 기존 질문 연결 1개 : Q-35 (2) 미래 식사 일시 (OQ-DOMAIN-011)
  - 다른 단계 결정 3개 : 삭제 기록 보관 기간·Email Link 재발송 처리 (TASK-00000006), Aggregate 사이 즉시 일관성 처리 방식 (TASK-00000007)

## 발견된 사항
- 즉시 일관성이 필요한 Command 2건 : Meal Record 저장 + Meal Photo 연결, Recognition Limit 사용 수(동시 요청) → OQ-DOMAIN-010 (Architecture)
- Business Rule이 없는 FR 3개 : FR-MEAL-003(기기 권한), FR-OPS-005(Host 사전 점검), FR-OPS-009(외부 Platform 배포) — 도메인 규칙 대상 아님, 개념 또는 사유를 Traceability에 기록
- 수치 TBD로 둔 Rule : 비밀번호 규칙, Email Link 기한, 메일·로그인 제한, Login Session 기간(TASK-00000006), 미인증 정리 기간, Direct Entry 값 상한, 미래 식사 일시, 정리 재시도 횟수·간격, 임시 Meal Photo 정리 기준 시간

## 생성/수정 파일
- docs/domain/README.md
- docs/domain/subdomains.md
- docs/domain/bounded-contexts.md
- docs/domain/domain-model.md
- docs/domain/value-objects.md
- docs/domain/business-rules.md
- docs/domain/state-transition.md
- docs/domain/domain-events.md
- docs/domain/aggregates.md
- docs/domain/domain-traceability.md
- docs/domain/assumptions.md
- docs/domain/open-questions.md
- GLOSSARY.md (용어 21개 추가, 기존 내용 유지 — 추가 전 내용과 앞부분이 같은지 비교 확인)
- TASKS/TASK-00000005/TASK-00000005.md, report.md, open-request.md
- TASKS.md (TASK-00000005 상태)

수정하지 않은 것 : `docs/use-cases/`, `docs/scenarios/` (다른 작업이 동시에 수정 중일 수 있어 FR-MEAL-020 기준으로만 반영), `docs/requirements/`, 템플릿 폴더.

## 완료 조건 점검

| 조건 | 결과 |
|---|---|
| TASKS.md 완료 조건 1 : `docs/domain/`에 Domain 문서 저장 | PASS (지침서 4절 Deliverables 12개 모두) |

### 지침서 17절 Checklist
| 항목 | 결과 |
|---|---|
| `docs/domain/` 하위 Deliverables 문서 모두 작성 | PASS (12/12) |
| Subdomain Core / Supporting / Generic 분류와 근거 | PASS (Core 2개) |
| 비즈니스 용어 GLOSSARY.md 정의, 동의어 정리 | PASS (21개 추가, Context별 의미 다른 용어 : 하루, Food Item, Version) |
| Entity / Value Object 속성, 관계, 생명주기 | PASS (Entity 15 속성표·관계표·생명주기표, VO 31 구성 값·사용처·생명주기) |
| Business Rule ID, 분류, 오류 코드, 정상·위반·경계 예시, 출처 | PASS (84개, Script로 필드 확인. 오류가 없는 계산·표시 규칙은 "오류 없음"으로 명시) |
| 상태를 가지는 Entity의 상태 전이와 허용되지 않는 전이 | PASS (9개) |
| Aggregate Root, 불변 조건, Command, Event, 동시 수정 가능성 | PASS (13개) |
| 모든 Functional Requirement Traceability 연결 | PASS (68/68) |
| 결정되지 않은 사항 open-questions.md 기록 | PASS (12개) |

### 검증
- Rule ID 중복 0, 문서 안 BR·OQ-DOMAIN·DA·Event 참조 중 정의되지 않은 것 0 (Script 확인)
- FR·NFR 참조는 모두 `docs/requirements/`에 있는 ID
- Mermaid 코드 블록 짝 확인, ASCII 그림 없음
- 민감정보(IP 주소, 계정, 비밀번호, Token, Key) 검색 결과 0건

## 후속 반영 제안
- `docs/requirements/`의 "TBD (TASK-00000005)" 표기(FR-USER-001, FR-INTAKE-002, 008, FR-MEAL-013, FR-MEAL-020 AC-4, NFR-INTEG-003 AC-2)를 DA·BR ID로 갱신하는 것은 요구사항 문서 재작업 때 반영 권장
- Scenario의 Before / After State 표기를 `docs/domain/state-transition.md` 상태 이름으로 맞추는 것은 Scenario 재작업 때 반영 권장
