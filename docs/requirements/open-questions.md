# 밥심로그 Requirements Open Questions

- 작성 : TASK-00000004 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/requirement.md` 29절
- 사용자에게 묻는 질문은 `TASKS/TASK-00000004/open-request.md`(Q-30 ~ Q-37)에 '답변 : ' 칸과 함께 있다. 2026-12-12에 `PLAN/reference/decisions.md` WA-31 ~ WA-40이 작업 가정으로 추가되어 요구사항에 반영했다 (사용자 확인 대기). 기존 질문(Q-18, Q-19)은 `TASKS/TASK-00000002/open-request.md`에서 답변을 기다린다.
- 다른 단계에서 결정할 TBD는 4절에 모았다.

## 1. 요약

| OQ | 질문 | 결정 주체 | 사용자 질문 | 관련 요구사항 | Status |
|---|---|---|---|---|---|
| OQ-001 | Daily Calorie Goal 허용 범위 | 사용자 | Q-30 | FR-USER-001 | 작업 가정 WA-31 적용 (사용자 확인 대기) |
| OQ-002 | Daily Calorie Goal 달성 판정 기준 | 사용자 | Q-31 | FR-INTAKE-008 | 작업 가정 WA-32 적용 (사용자 확인 대기) |
| OQ-003 | Food Recognition·조회 응답 시간 목표 | 사용자 | Q-32 | NFR-PERF-001, NFR-PERF-002, NFR-REL-005, NFR-REL-008 | 작업 가정 WA-33 적용 (사용자 확인 대기) — 인식 최대 대기 한도는 Architecture 단계 |
| OQ-004 | 서비스 규모 (User 수, 동시 사용자) | 사용자 | Q-33 | NFR-SCALE-001, NFR-SCALE-002 | 작업 가정 WA-34 적용 (사용자 확인 대기) — 1년 후 규모 TBD |
| OQ-005 | 가용성 목표, 배포 중 중단 허용, Backup 주기·보관, RPO/RTO | 사용자 | Q-34 | NFR-AVAIL-001, NFR-AVAIL-002, NFR-BACKUP-001, NFR-BACKUP-002, NFR-RECOVERY-001 | 작업 가정 WA-35 적용 (사용자 확인 대기) — Meal Photo Backup 여부 TBD |
| OQ-006 | 저장 전 Food Item 추가·제외 허용 | 사용자 | 기존 Q-19 | FR-MEAL-010, FR-MEAL-018 | 작업 가정 WA-20 적용 (사용자 확인 대기, Q-19) |
| OQ-007 | 양 상한, 미래 식사 일시 기록, 미래 날짜 조회 허용 | 사용자 | Q-35 | FR-MEAL-013, FR-MEAL-014, FR-INTAKE-004 | 작업 가정 WA-36 적용 (사용자 확인 대기) — 미래 식사 일시·미래 날짜 조회는 WA-36에 없어 Open |
| OQ-008 | 식사 시간대 분포 구간, Macro 비율 기준 | 사용자 | Q-36 | FR-INTAKE-009, FR-INTAKE-011 | 작업 가정 WA-37 적용 (사용자 확인 대기) |
| OQ-009 | AI 사용 비용 한도와 초과 시 대응 | 사용자 | Q-37 | NFR-OPER-003, FR-MEAL-012, FR-MEAL-020 | 작업 가정 WA-38 적용 (사용자 확인 대기) — 월 비용 금액 TBD |
| OQ-010 | Email 인증 완료 후 자동 로그인 여부 | 사용자 | 기존 Q-18 | FR-AUTH-006 | 작업 가정 WA-19 적용 (사용자 확인 대기, Q-18) — 자동 로그인 없이 Email Login 안내 |

---

## 2. 상세

### OQ-001 Daily Calorie Goal 허용 범위
- Question : Daily Calorie Goal로 입력할 수 있는 최솟값·최댓값(kcal)과 단위(정수, 10 kcal 단위 등)는?
- Why : 범위 검증(FR-USER-001 AC-3)과 오류 안내 문구에 필요하다. 근거 없는 값을 만들지 않았다.
- Related Requirements : FR-USER-001
- Related Scenarios : SCN-COM-USER-001, SCN-ERR-USER-001
- Status : 작업 가정 WA-31 적용 (사용자 확인 대기)

### OQ-002 Daily Calorie Goal 달성 판정 기준
- Question : 하루를 "달성"으로 세는 기준은? (예: Daily Intake ≤ Goal / Goal ± 일정 범위 / 기타)
- Why : 월간 달성 일수(FR-INTAKE-008)의 계산 규칙. 기록 없는 날은 판정에서 제외한다(UC-INTAKE-002 A3).
- Related Requirements : FR-INTAKE-008
- Related Scenarios : SCN-COM-INTAKE-002
- Status : 작업 가정 WA-32 적용 (사용자 확인 대기)

### OQ-003 응답 시간 목표
- Question : (1) Meal Photo 확정부터 Recognition Result 표시까지 목표(P95)와 최대 대기 한도, (2) 조회 화면 응답 목표는?
- Why : RC-10(값 TBD). Server 자동 재시도 횟수와 외부 호출 한도는 이 값 안에서 정한다.
- Related Requirements : NFR-PERF-001, NFR-PERF-002, NFR-REL-005, NFR-REL-008
- Related Scenarios : SCN-BACKEND-MEAL-001, SCN-ERR-MEAL-002, SCN-ERR-NETWORK-002
- Status : 작업 가정 WA-33 적용 (사용자 확인 대기) — 인식 최대 대기 한도는 Architecture 단계

### OQ-004 서비스 규모
- Question : 초기·1년 후 예상 User 수, 동시 사용자 수는?
- Why : 저장 용량, Host 사양, 성능 시험 기준. product-definition.md 7절 TBD.
- Related Requirements : NFR-SCALE-001, NFR-SCALE-002
- Status : 작업 가정 WA-34 적용 (사용자 확인 대기) — 1년 후 규모 TBD

### OQ-005 가용성·Backup·복구
- Question : Pub Host의 가용성 목표, 배포 중 허용 중단 시간, Database·Meal Photo Backup 주기와 보관 기간, RPO·RTO는?
- Why : 지침서 13·19·20절은 근거 없는 수치를 금지한다. 1인 운영(A-02)과 단일 Host 구성을 고려한 사용자 결정이 필요하다.
- Related Requirements : NFR-AVAIL-001, NFR-AVAIL-002, NFR-BACKUP-001, NFR-BACKUP-002, NFR-RECOVERY-001
- Related Scenarios : SCN-ERR-SYSTEM-003, SCN-ERR-OPS-009
- Status : 작업 가정 WA-35 적용 (사용자 확인 대기) — Meal Photo Backup 여부 TBD

### OQ-006 Food Item 추가·제외
- Question : 저장 전 Recognition Result(및 저장 후 수정)에서 Food Item을 추가·제외할 수 있는가? (기존 Q-19 후반부)
- Why : WA-08은 종류·양 수정만 명시한다. 요구사항은 Should로 두고 가정 기반으로 진행했다.
- Related Requirements : FR-MEAL-010, FR-MEAL-018
- Related Scenarios : SCN-COM-MEAL-002
- Status : 작업 가정 WA-20 적용 (사용자 확인 대기, Q-19)

### OQ-007 입력 범위
- Question : (1) 한 Food Item 양의 상한, (2) 미래 일시로 식사를 기록할 수 있는지, (3) 미래 날짜의 Daily Intake를 조회할 수 있는지?
- Why : 입력 검증 규칙(FR-MEAL-014)과 날짜 이동(FR-INTAKE-004).
- Related Requirements : FR-MEAL-013, FR-MEAL-014, FR-INTAKE-004
- Related Scenarios : SCN-ERR-MEAL-004
- Status : 작업 가정 WA-36 적용 (사용자 확인 대기) — 미래 식사 일시·미래 날짜 조회는 WA-36에 없어 Open

### OQ-008 월간 표시 기준
- Question : (1) 식사 시간대 분포의 구간(예: 아침·점심·저녁·야식의 시각 경계 또는 1시간 단위), (2) Macro 비율을 g 기준으로 볼지 Calorie 환산 기준으로 볼지?
- Why : WA-07 표시 내용의 계산 규칙.
- Related Requirements : FR-INTAKE-009, FR-INTAKE-011
- Related Scenarios : SCN-COM-INTAKE-002
- Status : 작업 가정 WA-37 적용 (사용자 확인 대기)

### OQ-009 AI 사용 비용 한도
- Question : 월 AI 사용 비용 한도가 있는가? 한도에 가까워지면 Recognition Limit 조정·Operator 확인 등 어떻게 대응하는가?
- Why : BC-04(비용 한도 TBD), R-03(AI 비용). Recognition Limit(WA-14) 값의 근거.
- Related Requirements : NFR-OPER-003, FR-MEAL-012
- Status : 작업 가정 WA-38 적용 (사용자 확인 대기) — 월 비용 금액 TBD

### OQ-010 Email 인증 후 자동 로그인
- Question : Email 인증을 완료하면 바로 로그인 상태가 되어야 하는가? (기존 Q-18 후반부, WA-19는 정하지 않음)
- Why : FR-AUTH-006 완료 후 흐름. 현재는 Email Login으로 안내한다.
- Related Requirements : FR-AUTH-006
- Related Scenarios : SCN-COM-AUTH-002
- Status : 작업 가정 WA-19 적용 (사용자 확인 대기, Q-18) — 자동 로그인 없이 Email Login 안내

---

## 3. Requirement Conflict 검토

| 검토 | 결과 |
|---|---|
| WA-05(로그인 후 사용) ↔ Email Link Web 안내 페이지(WA-26) | 충돌 아님. Web 안내 페이지는 인증·재설정 처리 전용이며 식사 기능을 제공하지 않는다 (FR-AUTH-012, OUT-01 유지). |
| Recognition Limit(FR-MEAL-012) ↔ Manual Entry 대체 경로(FR-MEAL-011) | 충돌 아님. 둘 다 AI를 호출하므로 같은 한도를 적용한다 (WA-25). 한도 초과·AI 장애 시 기록 수단이 없어지는 Gap은 **WA-39 Direct Entry(FR-MEAL-020)로 해소** (AI 미호출, Limit 미포함). |
| Account Deletion 후 Backup 보관(NFR-BACKUP-001) ↔ 삭제 데이터 미보관(NFR-PRIV-005) | **해소 (WA-40)**. 운영 저장소는 즉시 삭제, Backup 안 데이터는 보관 기간 14일(WA-35) 만료 시 소멸, Backup 복구 시 삭제 기록(Account ID·삭제 일시만)으로 재삭제, 개인정보 처리 방침에 고지 (NFR-PRIV-005, NFR-BACKUP-004, NFR-AUDIT-002). |
| 여러 기기 로그인(FR-AUTH-017) ↔ 수정 충돌(NFR-INTEG-002) | 충돌 아님. 버전 비교로 나중 수정 거부. |
| UC-AUTH-004 "기존 로그인 상태 모두 종료" ↔ 여러 기기 로그인 | 정책 TBD (TASK-00000006). FR-AUTH-011에 TBD로 기록. |

중복 검토 : 인증 요구는 FR-AUTH-014(기능 동작)와 NFR-SEC-001·002(품질·검증 범위)로 관점을 나누었고, 같은 의미의 FR은 하나로 통합했다 (예: SNS 가입은 FR-AUTH-003에 포함, 별도 가입 FR 없음).

---

## 4. 다른 단계로 넘기는 TBD

| 단계 | 항목 | 관련 요구사항 |
|---|---|---|
| 보안 정책 (TASK-00000006) | 약관·동의 항목, 비밀번호 규칙, 로그인 실패 제한, 메일 요청 제한, Login Session 기간·갱신·기기 수, Link 기한·재사용, 재인증, SNS 연결 해제 범위, 재설정 후 Login Session 처리, 위치 메타데이터, Keychain 재설치 처리, Backup 내 삭제 데이터, 보안 이벤트 기록, 삭제 후 최소 기록 보관 기간, 미인증 Account 존재 노출 | FR-AUTH-002 ~ 017, FR-USER-003 ~ 005, NFR-SEC-*, NFR-PRIV-001·004, NFR-BACKUP-004, NFR-AUDIT-002·003 |
| 도메인 분석 (TASK-00000005) | Daily Calorie Goal 이력(과거 날짜 판정), 시간대 변경 시 과거 기록 집계 기준, 미인증 Account 정리, 상태 이름 | FR-USER-001, FR-INTAKE-002, 008, FR-MEAL-013, NFR-INTEG-003 |
| Architecture (TASK-00000007) | 인식 최대 대기 한도, 재시도 수치, 호출 시간 한도, 중복 요청 식별 방식, 임시 Meal Photo 보관 시간, 양 변경 시 비례 계산 여부, Meal Photo 저장 위치 (WA-16) | FR-MEAL-004, 009, 016, NFR-PERF-003, NFR-REL-001, 005, 008, NFR-COMP-007 |
| 배포·운영 설계 | Health Check 대기 시간, 동시 배포 잠금, 강제 업데이트 정책, 되돌릴 수 없는 DB 변경 조치, 장애 대응 절차, Log 보관·Alert | FR-OPS-003, 006, 007, FR-COM-003, NFR-MAIN-005, NFR-OBS-005 |
| Screen·UI 단계 | 목표 초과 표현, 수동 새로 고침, 글자 확대 배율, WCAG 적용, 반올림 규칙, 현황 재조회 기준 시간 | FR-INTAKE-002, 006, NFR-ACCESS-001, 004, NFR-INTEG-004 |
| Test 단계 | Coverage 목표, 성능 측정 조건 | NFR-MAIN-006, NFR-PERF-001, 002 |

## 변경 이력
| 날짜 | 내용 |
|---|---|
| 2026-12-12 | TASK-00000004 최초 작성 (OQ-001 ~ OQ-010) |
| 2026-12-12 | 재작업: OQ-001 ~ 005, 007 ~ 009를 WA-31 ~ WA-38 적용, OQ-006·010을 WA-20·WA-19 적용으로 표시 (모두 사용자 확인 대기). 3절 충돌·Gap 해소 (WA-39, WA-40) |
