# Functional Specification Open Questions

- 작성 : TASK-00000008 (2026-12-12)
- 사용자에게 묻는 질문은 `TASKS/TASK-00000008/open-request.md`(Q-56 ~ Q-60)에 있다. 2026-12-12에 `PLAN/reference/decisions.md` WA-61 ~ WA-65가 답으로 추가되어 반영했다 (OQ-FEAT-001, 003, 008, 009, 011 Closed).
- 다른 TASK에서 결정할 항목은 "결정 주체"에 TASK를 적었다.

| OQ | 질문 | 결정 주체 | 사용자 질문 | 현재 처리 | 영향 Feature | Status |
|---|---|---|---|---|---|---|
| OQ-FEAT-001 | 양만 바꿀 때 Calorie·Macro를 비례 계산할지, AI로 다시 추정할지 | 사용자 | Q-56 | AS-FEAT-002 비례 계산 | EBR-MEAL-003, ABR-MEAL-005, 014 | Closed — WA-61 (비례 계산) |
| OQ-FEAT-002 | 미래 식사 일시 허용 범위 | 사용자 | 기존 Q-35 (OQ-DOMAIN-011) | AS-FEAT-007 (+5분) | EBR-MEAL-005 | Open (중복 질문 안 함) |
| OQ-FEAT-003 | SNS Account의 Web 계정 삭제 요청 허용 방법 | 사용자 | Q-57 | AS-FEAT-013 App 안내 | ABR-IDENTITY-020 | Closed — WA-62 (SNS Web 본인 확인 후 접수, 기능 21-11) |
| OQ-FEAT-004 | mobile에서 기기 IANA 시간대 이름을 얻는 방법 (Flutter SDK는 약어·Offset만 제공) | TASK-00000015 / 개발 | - | 후보 : 시간대 Plugin 추가 또는 Platform Channel. technology-stack.md에 추가 필요 | FD-INTAKE-103, CF-04 | Open |
| OQ-FEAT-005 | common-foundation.md 3.1절 오류 코드 예시와 business-rules.md 8절을 api-catalog.md 4절 확정 코드(새 코드 `CONSENT_RENEWAL_REQUIRED`, `CORRECTION_PREVIEW_REQUIRED`, `WEB_VERIFICATION_INVALID` 포함)로 맞출지 | Architecture 문서 갱신 (TASK-00000009 또는 후속) | - | api-catalog.md를 기준으로 사용 | IA Error Mapping | Open |
| OQ-FEAT-006 | 범용 Idempotency 저장소(Table)가 필요한지 | TASK-00000010 | - | AS-FEAT-015 예약 Key로 충분하다고 가정 | IA-QUOTA-004 | Open |
| OQ-FEAT-007 | 공통 기반 후보 10-11(API 계약 내보내기·검사), 10-12(mobile App Shell)를 별도 기능 번호로 만들지 | TASK-00000015 | - | 후보로 번호만 예약 | README 3.1절 | Open |
| OQ-FEAT-008 | Meal Record 수정에서 AI 재추정 결과를 저장 전에 보여 줄지 (UC-MEAL-003 순서) | 사용자 | Q-58 | AS-FEAT-003 저장과 함께 반영 | ABR-MEAL-014, 105 | Closed — WA-63 (저장 시 1회 재추정 + 확인 화면, ABR-MEAL-019) |
| OQ-FEAT-009 | 약관·처리 방침 중요 변경 시 재동의 기능 제공 여부 (RG-05) | 사용자 | Q-59 | AS-FEAT-018 미제공 | EBR-IDENTITY-004, 21-10 | Closed — WA-64 (재동의, 기능 21-12) |
| OQ-FEAT-010 | Apple·Google SNS 연결 해제 실패 시 재시도 재료(사용자 제공 값)를 보관하지 않으므로 자동 재시도 불가 → Operator 처리 절차 | TASK-00000009, TASK-00000012 | - | `NEEDS_OPERATOR`로 남김 | ABR-IDENTITY-017 | Closed — TASK-00000009 OQ-SECARCH-007 (Operator가 확인 후 `MANUAL_CLOSED`) |
| OQ-FEAT-011 | iOS App Build·TestFlight 업로드에 쓸 macOS 환경 | 사용자 → TASK-00000011 | Q-60 | 미정 | FD-OPS-003-IOS | Closed — WA-65 (Mac은 사용자 준비) |

## 상세

## OQ-FEAT-001

### Question
양만 바꿀 때 Calorie·Macro를 비례 계산할지, AI로 다시 추정할지 (Q-56). 선택지 : ① 비례 계산 ② 항상 AI 재추정 ③ 비례 기본 + "AI로 다시 계산" 버튼. BR-MEAL-024는 "다시 계산"만 정한다.

### Related Features
EBR-MEAL-003, ABR-MEAL-005, 014, IA-MEAL-001, 002

### Impact
② 선택 시 양 변경도 Limit 1회를 쓰고 응답이 최대 30초가 된다. ③은 API에 재추정 요청 필드 추가

### Status
Closed — WA-61 적용 (EBR-MEAL-003 ③)

## OQ-FEAT-002

### Question
미래 식사 일시 허용 범위 (기존 Q-35, OQ-DOMAIN-011과 같은 질문이라 다시 묻지 않음).

### Related Features
EBR-MEAL-005

### Impact
허용 범위 값만 바뀜

### Status
Open (AS-FEAT-007 적용)

## OQ-FEAT-003

### Question
SNS Account가 Web에서 계정 삭제를 요청하는 방법 (Q-57). 선택지 : ① App 안내 ② Web SNS 재인증 ③ 요청 접수 후 Operator 처리.

### Related Features
ABR-IDENTITY-020, IA-IDENTITY-006, FD-IDENTITY-001, 003

### Impact
② 선택 시 Web용 SNS 로그인 설정·Feature 추가, ③ 선택 시 Operator 절차(TASK-00000012) 추가. Google Play 정책 충족 여부는 출시 전 확인

### Status
Closed — WA-62 적용 (EBR-IDENTITY-012, ABR-IDENTITY-022 ~ 024, IA-IDENTITY-021 ~ 023, FD-IDENTITY-006, W8 ~ W11)

## OQ-FEAT-004

### Question
mobile에서 기기 IANA 시간대 이름(예 : Asia/Seoul)을 얻는 방법. Flutter SDK의 DateTime은 약어·Offset만 주므로 Plugin 또는 Platform Channel이 필요하다. technology-stack.md에 없음.

### Related Features
FD-INTAKE-103, CF-04(`X-Time-Zone`), 날짜 의존 API 전체

### Impact
기술 선택만 영향, 계약(`X-Time-Zone` IANA 이름)은 그대로

### Status
Open → TASK-00000015 / 개발 시 Architecture 갱신

## OQ-FEAT-005

### Question
common-foundation.md 3.1절 오류 코드 예시를 api-catalog.md 4절 확정 코드로 맞출지.

### Related Features
IA 전체 Error Mapping

### Impact
문서 동기화만. 코드는 api-catalog.md 기준

### Status
Open → Architecture 문서 갱신 시

## OQ-FEAT-006

### Question
범용 Idempotency 저장소(Table)가 필요한지. 현재 AI 호출 요청만 `Idempotency-Key`를 받고 Recognition 예약 Key로 중복을 막는다.

### Related Features
IA-QUOTA-004, IA-MEAL-001, 002

### Impact
필요하면 공통 기반 기능 추가

### Status
Open → TASK-00000010

## OQ-FEAT-007

### Question
공통 기반 후보 10-11(API 계약 내보내기·검사), 10-12(mobile App Shell)를 별도 기능 번호로 TASK를 만들지.

### Related Features
README 3.1절, FD mobile 공통

### Impact
TASK 분할만 영향

### Status
Open → TASK-00000015

## OQ-FEAT-008

### Question
Meal Record 수정 시 AI 재추정 결과를 저장 전에 보여 줄지 (Q-58). UC-MEAL-003은 확인 후 저장 순서.

### Related Features
ABR-MEAL-014, 105, IA-MEAL-002, 103

### Impact
② 선택 시 미리보기 API 추가, AI 호출·Limit 사용이 늘 수 있음

### Status
Closed — WA-63 적용 (EBR-MEAL-009, ABR-MEAL-019, `POST /api/v1/meal-records/{id}/correction-previews`)

## OQ-FEAT-009

### Question
약관·처리 방침 중요 변경 시 재동의 기능 제공 여부 (Q-59, RG-05).

### Related Features
EBR-IDENTITY-004, 21-10, ABR-IDENTITY-106

### Impact
제공 시 FR 추가, 재동의 API·화면·Audit(AUDIT-USER-005) Feature 추가

### Status
Closed — WA-64 적용 (EBR-IDENTITY-013, ABR-IDENTITY-025, 109, `POST /api/v1/accounts/me/consents`)

## OQ-FEAT-010

### Question
Apple·Google 연결 해제 실패 시 자동 재시도 재료(사용자 제공 값)를 보관하지 않으므로 Operator 처리 절차가 필요하다 (SEC-PRIV-007).

### Related Features
ABR-IDENTITY-017, IA-IDENTITY-013, 014

### Impact
운영 절차·Audit(AUDIT-OPS-007)

### Status
Closed — TASK-00000009 OQ-SECARCH-007 결정 (Runbook은 TASK-00000012)

## OQ-FEAT-011

### Question
iOS App Build·TestFlight 업로드용 macOS 환경 (Q-60).

### Related Features
FD-OPS-003-IOS, ABR-OPS-005

### Impact
없으면 iOS 내부 배포 일정·방법 변경

### Status
Closed — WA-65 (사용자가 Mac 준비, Agent는 iOS 절차 문서·Script만) → TASK-00000011
