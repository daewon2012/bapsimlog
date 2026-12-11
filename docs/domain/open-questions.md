# 밥심로그 Domain Open Questions

- 작성 : TASK-00000005 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/domain.md` 14절
- 입력 문서만으로 결정할 수 없는 사항이다. 추측으로 확정하지 않았고, 모델링에 기준이 꼭 필요한 항목은 도메인 가정(DA, [assumptions.md](assumptions.md))을 두고 진행했다.
- 사용자에게 묻는 질문은 `TASKS/TASK-00000005/open-request.md`(Q-38 ~ Q-45)에 '답변 : ' 칸과 함께 있다.

## 요약

| OQ | 질문 | 결정 주체 | 사용자 질문 | 현재 기준 | Status |
|---|---|---|---|---|---|
| OQ-DOMAIN-001 | 과거 날짜 판정에 쓰는 Daily Calorie Goal | 사용자 | Q-38 | DA-01 | Open |
| OQ-DOMAIN-002 | 시간대 변경 시 과거 Meal Record의 날짜 | 사용자 | Q-39 | DA-02 | Open |
| OQ-DOMAIN-003 | 입력하지 않은 Macro의 집계 처리 | 사용자 | Q-40 | DA-03 | Open |
| OQ-DOMAIN-004 | Direct Entry 기록의 양·저장 후 값 수정 | 사용자 | Q-41 | DA-05 | Open |
| OQ-DOMAIN-005 | 미인증 Account 정리 기간 | 사용자 | Q-42 | DA-09 (자동 제거 안 함) | Open |
| OQ-DOMAIN-006 | Direct Entry Calorie·Macro 상한 | 사용자 | Q-43 | 하한만 (0 이상) | Open |
| OQ-DOMAIN-007 | 전체 하루 AI 호출 상한의 하루 기준 시간대 | 사용자 | Q-44 | 미정 (상한 기본 비활성) | Open |
| OQ-DOMAIN-008 | Direct Entry를 한도·장애가 아닐 때도 허용하는지 | 사용자 | Q-45 | 한도·장애 때만 제공 | Open |
| OQ-DOMAIN-009 | Account Deletion Record 보관 기간 | 보안 정책 (TASK-00000006) | - | 미정 | Open |
| OQ-DOMAIN-010 | Aggregate 사이 즉시 일관성이 필요한 Command 처리 방식 | Architecture (TASK-00000007) | - | 요구 조건만 기록 | Open |
| OQ-DOMAIN-011 | 미래 식사 일시 허용 | 사용자 | 기존 Q-35 (2) | 값 미정 | Open |
| OQ-DOMAIN-012 | Email Link 재발송 시 이전 Link 유효 여부, 재사용 | 보안 정책 (TASK-00000006) | - | `SUPERSEDED` 상태만 준비 | Open |

이전 단계가 이 단계로 넘긴 TBD의 처리 : Daily Calorie Goal 이력 → OQ-DOMAIN-001 / DA-01, 시간대 변경 시 과거 기록 집계 → OQ-DOMAIN-002 / DA-02, 미인증 Account 정리 → OQ-DOMAIN-005 / DA-09, 상태 이름 → [state-transition.md](state-transition.md)에서 확정, Direct Entry Macro 집계 → OQ-DOMAIN-003 / DA-03.

---

## OQ-DOMAIN-001

### Question
Daily Calorie Goal을 바꾸면, 바꾸기 전 날짜의 "남은 Calorie"와 월간 "목표 달성 일수"는 **당시 목표**로 판정합니까, **현재 목표**로 다시 판정합니까?

### Related Rules / Concepts
BR-USER-003, BR-INTAKE-004, BR-INTAKE-005, Goal Change, AG-05

### Impact
월간 달성 일수, 과거 날짜 Daily Intake 표시. 당시 목표를 쓰려면 변경 이력을 보관해야 한다 (Database 설계 입력). 현재 기준(DA-01)은 당시 목표.

### Status
Open (DA-01 적용)

답변 :

## OQ-DOMAIN-002

### Question
기기 시간대가 바뀌었을 때(예: 해외 여행), 이미 저장된 Meal Record는 **기록할 때의 시간대 날짜**에 남습니까, **현재 시간대로 다시 계산한 날짜**로 옮겨집니까?

### Related Rules / Concepts
BR-MEAL-016, BR-INTAKE-001, BR-INTAKE-008, Meal Date, NFR-INTEG-003 AC-2

### Impact
Daily Intake·월간 집계·식사 시간대 분포 결과. 현재 기준(DA-02)은 기록 당시 시간대.

### Status
Open (DA-02 적용)

답변 :

## OQ-DOMAIN-003

### Question
Direct Entry에서 Macro(탄수화물·단백질·지방)를 입력하지 않은 기록이 있을 때, 하루·월간 Macro 합계와 비율은 어떻게 계산합니까? ① 입력된 값만 더하고 "일부 입력 없음" 표시 ② 입력 없음을 0으로 계산 ③ Macro를 입력하지 않은 기록은 Macro 집계에서 통째로 제외

### Related Rules / Concepts
BR-INTAKE-002, BR-INTAKE-007, BR-MEAL-006, Nutrition

### Impact
월간 Macro 균형(FR-INTAKE-009)과 Meal Record 합계 표시. 현재 기준(DA-03)은 ①.

### Status
Open (DA-03 적용)

답변 :

## OQ-DOMAIN-004

### Question
(1) Direct Entry로 기록할 때 음식 양(g)도 입력받습니까? (2) Direct Entry로 저장한 Meal Record를 나중에 수정할 때 Calorie·Macro 값을 직접 고칠 수 있습니까, 아니면 다른 기록처럼 종류·양 수정 후 AI 재계산만 됩니까?

### Related Rules / Concepts
Food Item.quantity, BR-MEAL-009, BR-MEAL-024, FR-MEAL-018, FR-MEAL-020

### Impact
Food Item 필수 항목, Meal Record 수정 규칙 (값 직접 수정 허용 시 새 Rule과 Recognition Limit 영향 없음 확인 필요). 현재 기준(DA-05)은 양 없음, 저장 후 수정은 FR-MEAL-018 범위(종류·양·식사 일시)만.

### Status
Open (DA-05 적용)

답변 :

## OQ-DOMAIN-005

### Question
Email로 가입했지만 Email 인증을 하지 않은 Account를 얼마 뒤에 자동으로 지웁니까? (예: 7일, 30일, 지우지 않음)

### Related Rules / Concepts
BR-AUTH-020, UnverifiedAccountExpired, Account 상태 전이

### Impact
미인증 Account가 같은 Email 재가입을 막는 기간, 개인정보(Email) 보관 기간. 현재 기준(DA-09)은 자동 제거하지 않음.

### Status
Open (DA-09 적용)

답변 :

## OQ-DOMAIN-006

### Question
Direct Entry로 입력하는 Calorie와 Macro 값의 상한이 있습니까? (예: 한 음식 Calorie 10,000 kcal 이하)

### Related Rules / Concepts
BR-MEAL-010, BR-MEAL-011

### Impact
입력 검증과 오입력(자릿수 실수) 방지. 현재 기준은 0 이상만 검사. 기존 요구사항 TBD ("Direct Entry Calorie 상한", FR-MEAL-020).

### Status
Open

답변 :

## OQ-DOMAIN-007

### Question
전체 하루 AI 호출 상한(WA-38)을 쓸 때 "하루"는 어느 시간대 기준입니까? (예: 한국 시간 00:00 기준)

### Related Rules / Concepts
BR-MEAL-030, Daily AI Call Usage

### Impact
상한 초기화 시각. User별 한도(요청 시점 User 시간대, DA-07)와 달리 전체 상한은 하나의 기준이 필요하다. 상한은 기본 비활성이라 결정 전에도 진행 가능.

### Status
Open

답변 :

## OQ-DOMAIN-008

### Question
Recognition Limit 도달이나 AI 장애가 아닐 때도 User가 Direct Entry(AI 없이 이름·Calorie 직접 입력)를 쓸 수 있어야 합니까? 허용하지 않는다면 Server System도 이 조건을 검사해 거부해야 합니까?

### Related Rules / Concepts
BR-MEAL-025, `DIRECT_ENTRY_NOT_AVAILABLE`, Meal Recording Draft 상태 전이

### Impact
화면 노출, Server 검증 Rule 추가 여부. 현재 기준은 한도·장애 때만 제공(FR-MEAL-020, WA-39), Server 강제 여부 미정.

### Status
Open

답변 :

## OQ-DOMAIN-009

### Question
Account Deletion Record(Account ID·삭제 일시)를 언제까지 보관합니까? Backup 보관 기간(14일, WA-35)이 지나면 재삭제 기준으로 필요 없지만, 감사 목적 보관 기간이 있을 수 있다.

### Related Rules / Concepts
BR-USER-010, AG-04, NFR-AUDIT-002

### Impact
삭제 기록 수명. 보안 정책(TASK-00000006)의 "삭제 후 최소 기록 보관 기간"과 같은 항목.

### Status
Open (TASK-00000006에서 결정)

답변 :

## OQ-DOMAIN-010

### Question
다음 Command는 Aggregate 두 개 이상을 즉시 일관되게 바꿔야 한다. 처리 방식(한 저장 단위로 묶기, 예약 후 확정 등)을 어떻게 정하는가?
1. Meal Record 저장 : AG-08 Meal Record 생성 + AG-07 Meal Photo `ATTACHED` (BR-MEAL-018, NFR-REL-004 — 한쪽만 성공한 상태 금지)
2. Food Recognition : AG-10 사용 수 ≤ Recognition Limit (BR-MEAL-027) — 여러 기기에서 동시에 마지막 1회를 쓰는 경우, 호출 전 확인과 호출 후 반영(BR-MEAL-028) 사이에 한도를 넘지 않게 해야 한다

### Related Rules / Concepts
BR-MEAL-018, BR-MEAL-027, BR-MEAL-028, AG-07, AG-08, AG-10, AG-11

### Impact
Database Transaction 범위, 사용 수 예약 방식. 도메인 규칙은 결과 조건만 정의했다.

### Status
Open (TASK-00000007 Architecture에서 결정)

답변 :

## OQ-DOMAIN-011

### Question
현재 시각보다 미래인 식사 일시를 허용합니까? (기존 Q-35 (2), OQ-007)

### Related Rules / Concepts
BR-MEAL-014, `INVALID_MEAL_DATETIME`

### Impact
식사 일시 검증 기준값. 새 질문을 만들지 않고 기존 Q-35 답변을 기다린다.

### Status
Open (기존 Q-35)

답변 :

## OQ-DOMAIN-012

### Question
인증 메일을 다시 보내면 이전 Link는 무효(`SUPERSEDED`)가 됩니까? 한 Link를 여러 번 열 수 있습니까?

### Related Rules / Concepts
BR-AUTH-010, Email Link 상태 전이

### Impact
Email Link 상태 전이 (`SUPERSEDED` 사용 여부). 기존 요구사항 TBD (FR-AUTH-006, 007, NFR-SEC-012).

### Status
Open (TASK-00000006에서 결정)

답변 :
