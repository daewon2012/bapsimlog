# Requirements Definition 완료 (TASK-00000004)

- 완료일 : 2026-12-12
- 지침서 : `.ai/templates/templates/app/docs/requirement.md`
- 범위 : S1 Camera-first Minimal App Variant(Android·iOS) + Server System (D-02), 결제 제외 (D-04)
- 기준 : 사용자 결정(D) > `PLAN/Require.md`(SRC) > 작업 가정(WA). WA 근거 요구사항은 Basis 열에 `가정 기반 (WA-xx)` 표시

## Functional Requirements
- 총 Requirement 수: 68
- Must: 63
- Should: 5 (FR-AUTH-017, FR-USER-002, FR-MEAL-010, FR-INTAKE-011, FR-OPS-007)
- Could: 0

| Domain | ID 범위 | 수 |
|---|---|---|
| AUTH | FR-AUTH-001 ~ 017 | 17 |
| USER | FR-USER-001 ~ 006 | 6 |
| MEAL | FR-MEAL-001 ~ 020 | 20 |
| INTAKE | FR-INTAKE-001 ~ 013 | 13 |
| OPS | FR-OPS-001 ~ 009 | 9 |
| COM | FR-COM-001 ~ 003 | 3 |

모든 FR에 Actor, Preconditions, Trigger, Expected Behavior, Failure / Exception, Related Use Cases, Related Scenarios, Priority, Source, Basis, Acceptance Criteria가 있다.

## Non-Functional Requirements (93, Must 63 / Should 26 / Could 4)
- Performance: 5 (NFR-PERF-001 ~ 005)
- Security: 14 (NFR-SEC-001 ~ 014)
- Scalability: 2 (NFR-SCALE-001 ~ 002)
- Availability: 4 (NFR-AVAIL-001 ~ 004)
- Reliability: 8 (NFR-REL-001 ~ 008)
- Maintainability: 6 (NFR-MAIN-001 ~ 006)
- Observability: 6 (NFR-OBS-001 ~ 006)
- 기타: Privacy 6, Data Integrity 4, Accessibility 4, Compatibility 8, Localization 2, Backup 5, Recovery 4, Auditability 3, Deployability 7, Operability 5
- 확정 제약 TC-01 ~ TC-06, BC-01은 새 ID 없이 Constraint로 참조 (NFR 1.1절)

## Traceability
- Use Case 19/19, Scenario 87/87이 하나 이상의 FR에 연결 (100%). Scenario 연결 없는 FR 0, UC·Scenario 연결 없는 NFR 0
- 표는 각 요구사항의 Related 항목을 Script로 모아 생성 (`docs/requirements/requirements-traceability.md` 3절). SRC·CAP·RC·D → Requirement 표는 2절

## 발견된 문제
- Requirement 충돌: 없음. 잠재 충돌 NFR-PRIV-005 ↔ Backup 보관은 재작업에서 WA-40으로 해소 (NFR-BACKUP-004 Must, 14일 만료 소멸 + 복구 후 재삭제). 그 외 검토 4건은 충돌 아님 (open-questions.md 3절)
- 누락 가능 Requirement: Recognition Limit 초과·AI 장애 시 기록 수단이 없던 Gap은 재작업에서 FR-MEAL-020 Direct Entry(WA-39)로 해소. 결제·Push·Offline은 범위 밖으로 유지
- 정의되지 않은 용어: 없음. GLOSSARY에 2개 추가 (Web 안내 페이지, Test Host 확인 기록)

## Open Questions
- 총 개수: 10 (OQ-001 ~ OQ-010)
  - 새 사용자 질문 8개 : Q-30 ~ Q-37 (`open-request.md`) — Goal 허용 범위, 달성 판정, 응답 시간 목표, 사용자 규모, 가용성·Backup·RPO/RTO, 입력 범위, 월간 표시 기준, AI 비용 한도
  - 기존 질문 연결 2개 : Q-18(Email 인증 후 자동 로그인), Q-19(Food Item 추가·제외)
- 다른 단계로 넘긴 TBD : 보안 정책(TASK-00000006), 도메인(TASK-00000005), Architecture(TASK-00000007), 배포·Screen·Test (open-questions.md 4절)

## Assumptions
- 총 개수: WA 29개(WA-02 ~ WA-30) + 제품 가정 A-01 ~ A-05 + 요구사항 단계 해석 AS-01 ~ AS-07 (모두 Needs Validation)
- 가정 기반 요구사항: FR 46 / 68, NFR 31 / 93 (재작업 후. WA-31 ~ WA-40 추가, AS-08·AS-09 추가) (assumptions.md에 WA별 영향 요구사항 목록)

## TBD 수치 (근거가 없어 만들지 않음)
재작업 후 남은 TBD : 인식 최대 대기 한도, Meal Photo Backup 여부, 1년 후 규모, 계획 점검 포함 여부, 미래 식사 일시·미래 날짜 조회, Direct Entry Calorie 상한, 월 AI 비용 금액, 재시도 횟수·간격, 외부 호출 시간 한도, Login Session 기간, Link 기한, 로그인 실패·메일 요청 제한, Log 보관 기간, Coverage 목표, 글자 확대 배율.
사용한 수치는 모두 WA 근거(WA-03, 04, 11, 14, 31 ~ 38, 40)와 Platform 지침(Touch Target 48dp / 44pt)이다.

## 생성/수정 파일
- docs/requirements/functional-requirements.md
- docs/requirements/non-functional-requirements.md
- docs/requirements/requirements-traceability.md
- docs/requirements/assumptions.md
- docs/requirements/open-questions.md
- TASKS/TASK-00000004/TASK-00000004.md
- TASKS/TASK-00000004/report.md
- TASKS/TASK-00000004/open-request.md
- GLOSSARY.md (용어 2개 추가, 기존 내용 유지)
- TASKS.md (TASK-00000004 상태)

## 완료 조건 점검

| 조건 | 결과 |
|---|---|
| TASKS.md 완료 조건 1 : `docs/requirements/`에 Requirements 문서 저장 | PASS |
| 각 요구사항 Acceptance Criteria | PASS (FR 67, NFR 93 전체, Script 확인) |
| Use Case·Scenario 추적성 | PASS (19/19, 87/87) |

### 지침서 36절 Definition of Done
| 항목 | 결과 |
|---|---|
| Product Definition / Scope / Glossary 검토 | PASS |
| 모든 주요 Use Case / Scenario 검토 | PASS (19 / 87) |
| FR 작성, 고유 ID, 중복 제거, Acceptance Criteria | PASS (ID 중복 0, SNS 가입은 FR-AUTH-003으로 통합 등) |
| NFR 작성, Performance·Security·Scalability·Availability·Reliability·Maintainability·Observability·Compatibility·Backup·Recovery 검토 | PASS (16개 범주 + Localization) |
| 측정 불가능한 표현 검토 | PASS (Target·AC를 검증 가능한 조건으로 작성, 수치 미정은 TBD) |
| 근거 없는 수치 생성 안 함 | PASS (위 TBD 목록) |
| Requirement와 Architecture 결정 혼합 안 함 | PASS (Framework·Endpoint·Schema 미결정. 확정 기술은 Constraint 참조) |
| Requirement 간 충돌 확인 | PASS (open-questions.md 3절) |
| 미결정 사항 Open Question 기록 | PASS (OQ-001 ~ 010) |
| 가정을 Assumption으로 분리 | PASS (assumptions.md) |
| Requirement에 Source 연결 | PASS (Source 열, traceability 2절) |
| Feature Definition에서 사용할 수 있는 수준 | PASS (Domain별 ID, AC, TBD 위치 명시) |

## 검증
- ID : FR 67·NFR 93 고유, Summary Table과 상세 절의 ID·Priority 일치, 문서 안 모든 FR/NFR 참조가 정의됨 (Script 확인)
- 용어 : GLOSSARY 공식 용어 사용. "SnapCalorie" 표기 없음
- 민감정보 : IP 주소 패턴, Email 주소, 계정 ID, 비밀번호·Token·Key 값 검색 결과 없음. Host는 역할 이름만 사용
- Diagram : Mermaid만 사용 (ASCII 그림 없음)

## 후속 제안
- Q-30 ~ Q-37 답변 후 해당 TBD를 채우고 Status를 Review로 올린다.
- 보안 정책(TASK-00000006)은 non-functional-requirements.md 4·5절의 TBD 목록을 입력으로 사용한다.

## 후속 반영 필요

FR-MEAL-020 Direct Entry(WA-39)는 아직 Use Case·Scenario 문서에 흐름이 없다. 이 TASK에서는 `docs/use-cases/`, `docs/scenarios/`를 수정하지 않았다. 아래 문서에 대응 흐름을 추가해야 한다.

| 문서 | 대상 | 반영 내용 |
|---|---|---|
| `docs/use-cases/UC-MEAL.md` | UC-MEAL-001 | 새 Alternative Flow "Direct Entry" (E3 AI 장애, E5 Recognition Limit 초과에서 진입, 이름·Calorie 필수·Macro 선택, AI 미호출, Limit 미포함). E3·E5의 안내 문구에 Direct Entry 제공 추가, E5의 "Manual Entry 같은 제한 적용 여부 TBD"를 WA-25로 갱신. 상태도에 인식실패 → 결과확인(Direct Entry) 전이 추가 |
| `docs/use-cases/overview.md` | CR-04 | "Recognition Result와 그 값은 추정값" 규칙에 Direct Entry 값은 직접 입력 값으로 구분한다는 예외 추가 |
| `docs/scenarios/common/meal.md` | SCN-COM-MEAL-003 (또는 새 Common Scenario) | Direct Entry 흐름과 Before/After State (Recognition Limit 사용 수 변화 없음) |
| `docs/scenarios/error/meal.md` | SCN-ERR-MEAL-002 | User Notification·Recovery에 Direct Entry 제공 추가 (Manual Entry는 장애 중 불가) |
| `docs/scenarios/error/meal.md` | SCN-ERR-MEAL-003 | User Notification에 Direct Entry 제공 추가, Q-24 TBD 문구를 WA-25로 갱신. 전체 하루 AI 상한(WA-38) 도달도 같은 처리 |
| `docs/scenarios/error/meal.md` | SCN-ERR-MEAL-004 | Direct Entry 입력 오류(Calorie 누락·음수, Macro 음수, 200자 초과) 조건 추가 |
| `docs/scenarios/backend/meal.md` | SCN-BACKEND-MEAL-001 | Direct Entry 저장은 AI 미호출·Limit 미반영임을 명시 (또는 Direct Entry 저장 처리 분기) |
| `docs/scenarios/README.md` | 2·3절 Index·Traceability | 새 Scenario를 추가하면 Index와 UC-MEAL-001 추적표 갱신 |

## 변경 이력
| 날짜 | 내용 |
|---|---|
| 2026-12-12 | 최초 작성 (상태 DONE) |
| 2026-12-12 | 재작업 (상태 변경 없음): `PLAN/reference/decisions.md` WA-31 ~ WA-40 반영. TBD 해소 — Goal 범위(WA-31), 달성 판정(WA-32), 응답 시간(WA-33), 규모(WA-34), 가용성·배포 중단·Backup·RPO/RTO(WA-35), 사진 형식·크기·변환·양 범위·텍스트 길이(WA-36), 시간대·Macro 비율(WA-37), 전체 AI 상한(WA-38). FR-MEAL-020 Direct Entry 추가(WA-39, FR 68개). NFR-PRIV-005 ↔ Backup 충돌 해소(WA-40, NFR-BACKUP-004 Must). open-questions.md·open-request.md 상태를 "작업 가정 WA-xx 적용 (사용자 확인 대기)"로 표시. GLOSSARY에 Direct Entry 추가. 추적성 재검증 : ID 중복 0, 미정의 참조 0, UC 19/19·Scenario 87/87 |
