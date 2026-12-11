# 밥심로그 Functional Requirements

- 작성 : TASK-00000004 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/requirement.md`
- 입력 : `PLAN/reference/`(product-definition, scope, constraints, source-requirements, decisions), `PLAN/reference/research/market-findings.md`(RC-xx), `docs/use-cases/`(19 Use Case), `docs/scenarios/`(87 Scenario), `GLOSSARY.md`
- 범위 : **S1 Camera-first Minimal App Variant(Android·iOS) + Server System** (D-02). 결제 제외 (D-04, OUT-09). Web·Desktop Client 없음 (OUT-01), 관리자 Web 없음 (WA-06).
- 기준 우선순위 : 사용자 결정(D-xx) > `PLAN/Require.md`(SRC-xx) > 작업 가정(WA-xx)
- 관련 문서 : [non-functional-requirements.md](non-functional-requirements.md), [requirements-traceability.md](requirements-traceability.md), [assumptions.md](assumptions.md), [open-questions.md](open-questions.md)

---

## 1. Overview

이 문서는 밥심로그가 **무엇을 해야 하는가**(WHAT)를 정의한다. 구현 방법(API Endpoint, Database Schema, Framework, 화면 구성)은 정하지 않으며, 이후 Domain(TASK-00000005), Security(TASK-00000006), Architecture(TASK-00000007), Feature(TASK-00000008), Test 단계의 기준으로 사용한다.

```mermaid
flowchart TB
    PD["Product Definition<br/>(CAP-01 ~ CAP-08, SRC-xx)"] --> UC["Use Case<br/>(19)"]
    UC --> SCN["Scenario<br/>(87)"]
    SCN --> FR["Functional Requirement<br/>(FR-*)"]
    SCN --> NFR["Non-Functional Requirement<br/>(NFR-*)"]
    FR --> NEXT["Domain → Security → Architecture → Feature → Test"]
    NFR --> NEXT
```

### 1.1 Actor
| Actor | 구분 | 비고 |
|---|---|---|
| User | Primary | 모든 USER·MEAL·INTAKE 기능은 로그인 후 사용 (WA-05) |
| Operator | Primary | Script로 배포·운영 (WA-06, 관리자 Web 없음) |
| AI Food Recognition Service | Secondary (외부) | Server System을 통해서만 호출 (A-05, WA-09) |
| SNS Identity Provider | Secondary (외부) | Google, Apple, Kakao (WA-02, WA-27) |
| Email 시스템 | Secondary (외부) | 인증·재설정 메일 발송 |
| App Distribution Platform | Secondary (외부) | Google Play Console 내부 테스트 트랙, TestFlight (WA-10) |

### 1.2 표기
- **기반** : `확정` = D·SRC·확정 제약 근거 / `가정 기반 (WA-xx)` = 작업 가정 근거. 사용자 답변이 WA와 다르면 해당 요구사항을 다시 검토한다 ([assumptions.md](assumptions.md)).
- **TBD** : 값이 정해지지 않은 항목. 결정 필요 항목은 [open-questions.md](open-questions.md)의 OQ ID로 연결한다.
- 모든 요구사항의 Status는 `Draft`이다 (지침서 35절).
- Scenario ID는 `SCN-...` 전체 이름으로 쓴다.

---

## 2. Requirement ID Convention

```text
FR-{DOMAIN}-{NNN}
DOMAIN : AUTH(인증) / USER(Account 관리) / MEAL(식사 기록) / INTAKE(하루·한 달 현황) / OPS(배포·운영) / COM(공통 처리)
NNN    : Domain 안의 순번 (001부터). 한 번 부여한 ID는 바꾸지 않는다. 내용이 바뀌면 변경 이력에 남긴다.
```

---

## 3. Summary Table

| ID | Requirement | Domain | Priority | Source | Basis | Status |
|---|---|---|---|---|---|---|
| FR-AUTH-001 | User는 SNS 계정(Google·Kakao, iOS는 Apple 추가)으로 로그인할 수 있어야 한다. | Auth | Must | UC-AUTH-001, SRC-12, RC-08 | 가정 기반 (WA-02, WA-27) | Draft |
| FR-AUTH-002 | Server System은 SNS 인증 결과를 검증한 뒤에만 로그인을 허용해야 한다. | Auth | Must | UC-AUTH-001 | 확정 | Draft |
| FR-AUTH-003 | 처음 사용하는 SNS 계정은 약관 동의 후 새 Account로 등록되어야 한다. | Auth | Must | UC-AUTH-001 A1 | 가정 기반 (WA-11) | Draft |
| FR-AUTH-004 | 같은 Email이라도 Login Method가 다르면 별도 Account로 취급해야 한다. | Auth | Must | UC-AUTH-001 E4 | 가정 기반 (WA-23) | Draft |
| FR-AUTH-005 | User는 Email 주소와 비밀번호로 가입할 수 있어야 한다. | Auth | Must | UC-AUTH-002, SRC-12 | 가정 기반 (WA-19) | Draft |
| FR-AUTH-006 | Email Sign Up Account는 Email 인증을 완료해야 사용 가능해야 한다. | Auth | Must | UC-AUTH-002 | 가정 기반 (WA-19) | Draft |
| FR-AUTH-007 | User는 Email 인증 메일 재발송을 요청할 수 있어야 한다. | Auth | Must | UC-AUTH-002 A1 | 가정 기반 (WA-19) | Draft |
| FR-AUTH-008 | User는 Email 주소와 비밀번호로 로그인할 수 있어야 한다. | Auth | Must | UC-AUTH-003, SRC-12 | 가정 기반 (WA-19) | Draft |
| FR-AUTH-009 | Email 인증 미완료 Account의 로그인은 거부하고 인증을 안내해야 한다. | Auth | Must | UC-AUTH-003 E2 | 가정 기반 (WA-19) | Draft |
| FR-AUTH-010 | User는 Email로 비밀번호 재설정을 요청할 수 있어야 한다. | Auth | Must | UC-AUTH-004 | 가정 기반 (WA-19) | Draft |
| FR-AUTH-011 | User는 재설정 Link로 새 비밀번호를 정할 수 있어야 한다. | Auth | Must | UC-AUTH-004 | 가정 기반 (WA-19) | Draft |
| FR-AUTH-012 | Email Link는 App 설치 기기에서는 App으로, 미설치 기기에서는 Web 안내 페이지로 처리되어야 한다. | Auth | Must | UC-AUTH-002, UC-AUTH-004 | 가정 기반 (WA-26) | Draft |
| FR-AUTH-013 | User는 현재 기기에서 로그아웃할 수 있어야 한다. | Auth | Must | UC-AUTH-005 | 확정 | Draft |
| FR-AUTH-014 | 로그인이 필요한 기능은 유효한 Login Session과 본인 데이터 확인 후에만 수행되어야 한다. | Auth | Must | UC-AUTH-010 | 가정 기반 (WA-05) | Draft |
| FR-AUTH-015 | Login Session은 App 재실행 후에도 유지되고, 만료 시 자동 갱신 또는 재로그인으로 처리되어야 한다. | Auth | Must | UC-AUTH-010 A1, E1 | 확정 | Draft |
| FR-AUTH-016 | 삭제된 Account의 Login Session으로 요청하면 기기 로그인 정보를 지우고 로그인 화면으로 보내야 한다. | Auth | Must | UC-AUTH-010 E3 | 가정 기반 (WA-13) | Draft |
| FR-AUTH-017 | 한 Account로 여러 기기에서 동시에 로그인할 수 있어야 한다. | Auth | Should | UC-AUTH-010 | 가정 기반 (WA-28) | Draft |
| FR-USER-001 | User는 Daily Calorie Goal을 조회하고 1,000 ~ 5,000 kcal 범위에서 변경할 수 있어야 한다. | User | Must | UC-USER-001, RC-05 | 가정 기반 (WA-11, WA-31) | Draft |
| FR-USER-002 | User는 Daily Calorie Goal을 기본값(2,000 kcal)으로 되돌릴 수 있어야 한다. | User | Should | UC-USER-001 A1 | 가정 기반 (WA-11) | Draft |
| FR-USER-003 | User는 앱 안에서 Account Deletion을 요청하고 최종 확인할 수 있어야 한다. | User | Must | UC-USER-002, RC-07 | 가정 기반 (WA-13) | Draft |
| FR-USER-004 | Account Deletion 시 Account·Meal Record·Meal Photo·Daily Calorie Goal을 삭제하고 모든 Login Session을 무효로 해야 한다. | User | Must | UC-USER-002 | 가정 기반 (WA-13, WA-16) | Draft |
| FR-USER-005 | Account Deletion 시 SNS Login 연결 해제를 SNS Identity Provider에 요청해야 한다. | User | Must | UC-USER-002 E1 | 가정 기반 (WA-13) | Draft |
| FR-USER-006 | Account Deletion 중 일부 삭제가 실패하면 Account를 삭제 상태로 두고 남은 데이터를 재시도로 정리해야 한다. | User | Must | UC-USER-002 E2 | 가정 기반 (WA-30) | Draft |
| FR-MEAL-001 | User는 카메라로 Meal Photo를 촬영해 식사 기록을 시작할 수 있어야 한다. | Meal | Must | UC-MEAL-001, SRC-01, RC-01 | 확정 | Draft |
| FR-MEAL-002 | User는 기기 앨범의 사진을 Meal Photo로 선택할 수 있어야 한다. | Meal | Must | UC-MEAL-001 A1, RC-01 | 가정 기반 (WA-21, WA-29) | Draft |
| FR-MEAL-003 | 카메라·사진 권한이 없으면 이유와 설정 방법을 안내하고 대체 기록 방법을 제공해야 한다. | Meal | Must | UC-MEAL-001 E1 | 확정 | Draft |
| FR-MEAL-004 | 지원하지 않는 형식·허용 크기 초과·손상된 Meal Photo는 거부해야 한다. | Meal | Must | UC-MEAL-001 TBD | 가정 기반 (WA-36) | Draft |
| FR-MEAL-005 | Server System은 Meal Photo의 Food Recognition 결과로 Food Item별 양·Calorie·Macro와 합계를 반환해야 한다. | Meal | Must | UC-MEAL-001, SRC-04, D-03, RC-02 | 확정 (제공자 WA-09) | Draft |
| FR-MEAL-006 | Recognition Result와 이를 기반으로 한 값은 추정값임을 표시해야 한다. | Meal | Must | CR-04, RC-09 | 확정 | Draft |
| FR-MEAL-007 | 음식이 없거나 인식에 실패하면 안내하고 재촬영 또는 Manual Entry를 제공해야 한다. | Meal | Must | UC-MEAL-001 E2, RC-04 | 가정 기반 (WA-08) | Draft |
| FR-MEAL-008 | AI Food Recognition Service 오류·응답 지연 시 안내하고 재시도 또는 Manual Entry를 제공해야 한다. | Meal | Must | UC-MEAL-001 E3 | 가정 기반 (WA-08) | Draft |
| FR-MEAL-009 | User는 저장 전 Recognition Result의 Food Item 종류·양을 수정할 수 있고, Calorie·Macro가 다시 계산되어야 한다. | Meal | Must | UC-MEAL-001 A2, RC-03 | 가정 기반 (WA-08) | Draft |
| FR-MEAL-010 | User는 저장 전 Recognition Result에 Food Item을 추가하거나 제외할 수 있어야 한다. | Meal | Should | UC-MEAL-001 A3 | 가정 기반 (WA-08, WA-20) | Draft |
| FR-MEAL-011 | User는 음식 이름·양을 텍스트로 입력해 AI 추정으로 식사를 기록(Manual Entry)할 수 있어야 한다. | Meal | Must | UC-MEAL-001 A4·A5, RC-04 | 가정 기반 (WA-08) | Draft |
| FR-MEAL-012 | AI Food Recognition Service를 호출하는 요청은 User별 하루 Recognition Limit을 넘을 수 없어야 한다. | Meal | Must | UC-MEAL-001 E5 | 가정 기반 (WA-14, WA-25, WA-22) | Draft |
| FR-MEAL-013 | Meal Record의 식사 일시는 기본값이 정해지고 User가 변경할 수 있어야 한다. | Meal | Must | UC-MEAL-001 A1, UC-MEAL-003 A1 | 가정 기반 (WA-21, WA-29, WA-22) | Draft |
| FR-MEAL-014 | 음식 이름·양·식사 일시 입력은 검증되고 잘못된 항목은 표시되어야 한다. | Meal | Must | UC-MEAL-001 E6, UC-MEAL-003 E3 | 가정 기반 (WA-36), 미래 일시 OQ-007 | Draft |
| FR-MEAL-015 | User가 확인한 Recognition Result를 Meal Record로 저장할 수 있어야 한다. | Meal | Must | UC-MEAL-001, SRC-01 | 확정 (사진 보관 WA-16) | Draft |
| FR-MEAL-016 | 저장 전 취소·이탈·App 종료 시 Recognition Result는 버리고 Meal Record를 만들지 않아야 한다. | Meal | Must | UC-MEAL-001 A6 | 가정 기반 (WA-24, WA-05) | Draft |
| FR-MEAL-017 | User는 자신의 Meal Record 상세를 조회할 수 있어야 한다. | Meal | Must | UC-MEAL-002 | 확정 | Draft |
| FR-MEAL-018 | User는 저장된 Meal Record의 Food Item·양·식사 일시를 수정할 수 있어야 한다. | Meal | Must | UC-MEAL-003 | 가정 기반 (WA-20, WA-08) | Draft |
| FR-MEAL-019 | User는 저장된 Meal Record를 삭제할 수 있어야 한다. | Meal | Must | UC-MEAL-004 | 가정 기반 (WA-20, WA-16) | Draft |
| FR-MEAL-020 | Recognition Limit 도달 또는 AI Food Recognition Service 장애 시 User는 음식 이름·Calorie·Macro를 직접 입력(Direct Entry)해 Meal Record를 저장할 수 있어야 한다. | Meal | Must | UC-MEAL-001 E3·E5 | 가정 기반 (WA-39) | Draft |
| FR-INTAKE-001 | User는 선택한 날짜의 Daily Intake(총 Calorie·Macro 합계)를 조회할 수 있어야 한다. | Intake | Must | UC-INTAKE-001, SRC-01, D-03 | 확정 (하루 경계 WA-22) | Draft |
| FR-INTAKE-002 | Daily Intake는 Daily Calorie Goal 대비 섭취량과 남은 양 또는 초과량으로 표시되어야 한다. | Intake | Must | UC-INTAKE-001, RC-05 | 가정 기반 (WA-11) | Draft |
| FR-INTAKE-003 | 선택한 날짜의 Meal Record 목록을 식사 일시 순으로 보여 주어야 한다. | Intake | Must | UC-INTAKE-001 | 확정 | Draft |
| FR-INTAKE-004 | User는 Daily Intake를 볼 날짜를 바꿀 수 있어야 한다. | Intake | Must | UC-INTAKE-001 A1 | 확정 (미래 날짜 TBD) | Draft |
| FR-INTAKE-005 | Meal Record가 없는 날은 0 kcal과 식사 기록 시작을 안내해야 한다. | Intake | Must | UC-INTAKE-001 A4 | 확정 | Draft |
| FR-INTAKE-006 | 홈의 현황은 기록 변경, 날짜 경계, 시간대 변경, Foreground 복귀 시 최신 상태로 갱신되어야 한다. | Intake | Must | UC-INTAKE-001 | 가정 기반 (WA-22, WA-28) | Draft |
| FR-INTAKE-007 | User는 월별 날짜별 Daily Intake 추이를 볼 수 있어야 한다. | Intake | Must | UC-INTAKE-002, SRC-05, RC-06 | 가정 기반 (WA-07) | Draft |
| FR-INTAKE-008 | 월별 Daily Calorie Goal 달성 일수를 보여 주어야 한다. | Intake | Must | UC-INTAKE-002, RC-06 | 가정 기반 (WA-07, WA-32) | Draft |
| FR-INTAKE-009 | 월간 Macro(탄수화물·단백질·지방) 균형을 보여 주어야 한다. | Intake | Must | UC-INTAKE-002, D-03 | 가정 기반 (WA-07, WA-37) | Draft |
| FR-INTAKE-010 | Meal Record가 있는 날짜를 표시하는 식사 기록 달력을 제공하고, 날짜 선택 시 해당 일 현황을 보여 주어야 한다. | Intake | Must | UC-INTAKE-002 A2, RC-06 | 가정 기반 (WA-07) | Draft |
| FR-INTAKE-011 | 월별 식사 시간대 분포를 보여 주어야 한다. | Intake | Should | UC-INTAKE-002 | 가정 기반 (WA-07, WA-37) | Draft |
| FR-INTAKE-012 | User는 Monthly Eating Habit을 볼 달을 바꿀 수 있고, 진행 중인 달은 오늘까지만 집계해야 한다. | Intake | Must | UC-INTAKE-002 A1·A3 | 가정 기반 (WA-07) | Draft |
| FR-INTAKE-013 | Meal Record가 없는 달은 기록 없음과 식사 기록 시작을 안내해야 한다. | Intake | Must | UC-INTAKE-002 E1 | 확정 | Draft |
| FR-OPS-001 | Operator는 개발 PC에서 Release마다 한 번 Release Package를 만들 수 있어야 한다. | Ops | Must | UC-OPS-001, SRC-14 | 확정 | Draft |
| FR-OPS-002 | 이미 있는 버전으로 Release Package를 다시 만들 수 없어야 한다. | Ops | Must | UC-OPS-001 E2 | 확정 | Draft |
| FR-OPS-003 | Operator는 대상 환경을 지정해 Release Package를 Host에 복사·설치·기동할 수 있어야 한다. | Ops | Must | UC-OPS-002, SRC-15, SRC-16 | 확정 (Compose v1 WA-04) | Draft |
| FR-OPS-004 | Pub Host·Stage Host에는 Test Host 확인을 통과한 같은 Release Package만 설치되어야 한다. | Ops | Must | UC-OPS-002 E4 | 확정 | Draft |
| FR-OPS-005 | Operator는 Host 최초 배포 시 사전 점검과 환경 설정 배치를 수행할 수 있어야 한다. | Ops | Must | UC-OPS-002 A1 | 가정 기반 (WA-17) | Draft |
| FR-OPS-006 | Operator는 대상 Host를 직전 정상 버전으로 되돌릴 수 있어야 한다. | Ops | Must | UC-OPS-003 | 확정 | Draft |
| FR-OPS-007 | 같은 Host에 배포·되돌리기가 동시에 실행되지 않아야 한다. | Ops | Should | UC-OPS-002, UC-OPS-003 | 확정 | Draft |
| FR-OPS-008 | Operator는 Server System의 상태·버전·대표 기능·외부 연동·Log 오류를 확인할 수 있어야 한다. | Ops | Must | UC-OPS-004 | 가정 기반 (WA-18) | Draft |
| FR-OPS-009 | Operator는 S1 App 빌드를 Android·iOS 내부 테스터에게 배포할 수 있어야 한다. | Ops | Must | UC-OPS-005 | 가정 기반 (WA-10) | Draft |
| FR-COM-001 | Network 단절·응답 없음 시 오류를 안내하고 User 수동 재시도를 제공해야 한다 (Offline 저장 없음). | Common | Must | CR-03 | 가정 기반 (WA-05) | Draft |
| FR-COM-002 | Server System 내부 오류·저장소 장애 시 변경을 반영하지 않고 일시적 오류로 안내해야 한다. | Common | Must | CR-03 | 확정 | Draft |
| FR-COM-003 | Server System이 지원하지 않는 App 버전의 요청은 거부하고 업데이트를 안내해야 한다. | Common | Must | UC-OPS-005 E3 | 확정 (정책 TBD) | Draft |

| Domain | 수 | Must | Should | Could |
|---|---|---|---|---|
| AUTH | 17 | 16 | 1 | 0 |
| USER | 6 | 5 | 1 | 0 |
| MEAL | 20 | 19 | 1 | 0 |
| INTAKE | 13 | 12 | 1 | 0 |
| OPS | 9 | 8 | 1 | 0 |
| COM | 3 | 3 | 0 | 0 |
| **합계** | **68** | **63** | **5** | **0** |

---

## 4. Authentication (AUTH)

### FR-AUTH-001 SNS Login

| 항목 | 내용 |
|---|---|
| Requirement | User는 SNS 계정으로 밥심로그 Account에 로그인할 수 있어야 한다. 제공 방식은 Android: Google·Kakao, iOS: Google·Apple(Sign in with Apple)·Kakao이다. |
| Actor | User, SNS Identity Provider |
| Preconditions | S1 App 설치, 로그인 상태 아님, Network 연결 |
| Trigger | User가 로그인 화면에서 SNS Login 방식 하나를 선택한다. |
| Expected Behavior | 선택한 SNS Identity Provider 인증을 시작하고, 인증 성공 후 Server System이 Login Session을 발급하면 홈(Daily Intake)을 보여 준다. |
| Failure / Exception | 인증 취소·실패 → 로그인되지 않았음을 안내하고 로그인 화면 유지, 데이터 변경 없음. SNS Identity Provider 장애·응답 없음 → 잠시 후 재시도 안내. |
| Related Use Cases | UC-AUTH-001 |
| Related Scenarios | SCN-COM-AUTH-001, SCN-MOBILE-AUTH-001, SCN-ERR-AUTH-001, SCN-ERR-AUTH-002 |
| Priority | Must |
| Source | SRC-12, CAP-01, RC-08, IN-01 |
| Basis | 가정 기반 (WA-02 SNS 종류, WA-27 Android Apple 미제공) |

**Acceptance Criteria**
- AC-1 : Android S1 App에는 Google·Kakao SNS Login이 제공되고 Apple 로그인은 표시되지 않는다.
- AC-2 : iOS S1 App에는 Google·Apple·Kakao SNS Login이 제공된다.
- AC-3 : 기존 Account에 연결된 SNS 계정으로 인증하면 Login Session이 발급되고 홈이 표시된다.
- AC-4 : User가 SNS 인증을 취소하면 Login Session과 Account가 생성되지 않고 로그인 화면이 유지된다.
- AC-5 : SNS Identity Provider가 응답하지 않으면 재시도 안내가 표시되고 데이터가 바뀌지 않는다.

### FR-AUTH-002 SNS 인증 결과 검증

| 항목 | 내용 |
|---|---|
| Requirement | Server System은 S1 App이 전달한 SNS 인증 결과의 유효성(발급자, 대상 App, 만료, 위조 여부)을 검증한 뒤에만 Account를 식별하고 Login Session을 발급해야 한다. |
| Actor | Server System, SNS Identity Provider |
| Preconditions | S1 App이 SNS 인증 결과를 받았다. |
| Trigger | S1 App이 SNS 인증 결과로 로그인을 요청한다. |
| Expected Behavior | 검증 성공 시 SNS 계정 식별자로 Account를 찾고 Login Session을 발급한다. |
| Failure / Exception | 검증 실패(위조·만료·다른 App용) → 요청 거부, 로그인 실패 안내, 데이터 변경 없음. 같은 인증 결과 재사용 허용 여부는 TBD (TASK-00000006). |
| Related Use Cases | UC-AUTH-001 |
| Related Scenarios | SCN-BACKEND-AUTH-001, SCN-ERR-AUTH-003 |
| Priority | Must |
| Source | UC-AUTH-001 Main Flow 5 |
| Basis | 확정 |

**Acceptance Criteria**
- AC-1 : 유효한 SNS 인증 결과로 요청하면 Login Session이 발급된다.
- AC-2 : 만료되었거나 변조된 인증 결과, 다른 App용으로 발급된 인증 결과로 요청하면 거부되고 Login Session이 발급되지 않는다.
- AC-3 : 검증 실패 시 Account가 생성·변경되지 않는다.

### FR-AUTH-003 SNS 첫 로그인 시 Account 등록

| 항목 | 내용 |
|---|---|
| Requirement | 연결된 Account가 없는 SNS 계정으로 처음 로그인하면, 서비스 이용약관·개인정보 처리 방침(외부 AI 전송 포함) 동의를 받은 뒤 새 Account를 만들고 SNS 계정을 연결해야 한다. 새 Account의 Daily Calorie Goal은 2,000 kcal로 정한다. |
| Actor | User, Server System |
| Preconditions | FR-AUTH-002 검증 성공, 연결된 Account 없음 |
| Trigger | Server System이 연결된 Account가 없음을 확인한다. |
| Expected Behavior | 동의 요청 → 동의 시 Account 생성·SNS 연결·기본 Daily Calorie Goal 설정 → Login Session 발급 |
| Failure / Exception | 동의 거부 → Account를 만들지 않고 로그인 화면으로 돌아간다. 같은 SNS 계정의 첫 로그인 요청이 동시에 와도 Account는 하나만 생성된다 (NFR-REL-003). |
| Related Use Cases | UC-AUTH-001 |
| Related Scenarios | SCN-COM-AUTH-001, SCN-BACKEND-AUTH-001, SCN-ERR-AUTH-004 |
| Priority | Must |
| Source | UC-AUTH-001 A1, RC-12, IN-01 |
| Basis | 가정 기반 (WA-11 기본값). 동의 항목은 TBD (TASK-00000006) |

**Acceptance Criteria**
- AC-1 : 처음 사용하는 SNS 계정으로 로그인하면 동의 요청이 표시된다.
- AC-2 : 동의하면 Account가 1개 생성되고 Daily Calorie Goal이 2,000 kcal이며 Login Session이 발급된다.
- AC-3 : 동의를 거부하면 Account와 Login Session이 생성되지 않는다.
- AC-4 : 같은 SNS 계정으로 두 번째 로그인하면 새 Account가 생성되지 않고 기존 Account로 로그인된다.

### FR-AUTH-004 Login Method별 Account 분리

| 항목 | 내용 |
|---|---|
| Requirement | 같은 Email 주소를 가진 계정이라도 Login Method(Google / Apple / Kakao / Email)가 다르면 자동으로 연결하지 않고 별도 Account로 취급해야 한다. Account 연결 기능은 제공하지 않는다. |
| Actor | Server System |
| Preconditions | 다른 Login Method의 Account가 같은 Email 주소를 갖고 있다. |
| Trigger | SNS 첫 로그인 또는 Email Sign Up·비밀번호 재설정 요청 |
| Expected Behavior | SNS 첫 로그인은 새 Account 생성 (FR-AUTH-003). Email Sign Up의 중복 확인과 비밀번호 재설정 대상 확인은 Email Login Account만 대상으로 한다. |
| Failure / Exception | 같은 Email의 Email Login Account로 다시 가입하면 이미 가입된 Email로 안내한다 (FR-AUTH-005). |
| Related Use Cases | UC-AUTH-001, UC-AUTH-002, UC-AUTH-004 |
| Related Scenarios | SCN-BACKEND-AUTH-001, SCN-ERR-AUTH-005, SCN-ERR-AUTH-013 |
| Priority | Must |
| Source | UC-AUTH-001 E4, UC-AUTH-004 A1 |
| Basis | 가정 기반 (WA-23) |

**Acceptance Criteria**
- AC-1 : Email Login Account와 같은 Email의 Google 계정으로 처음 SNS Login하면 별도 Account가 생성되고 두 Account의 Meal Record는 서로 보이지 않는다.
- AC-2 : SNS Login Account만 있는 Email로 비밀번호 재설정을 요청하면 재설정 메일이 발송되지 않는다 (응답 문구는 FR-AUTH-010과 같다).

### FR-AUTH-005 Email Sign Up

| 항목 | 내용 |
|---|---|
| Requirement | User는 Email 주소·비밀번호를 입력하고 약관·개인정보 처리 방침에 동의하여 Email Login Account를 만들 수 있어야 한다. 새 Account의 Daily Calorie Goal은 2,000 kcal로 정한다. |
| Actor | User, Server System |
| Preconditions | 로그인 상태 아님, Network 연결 |
| Trigger | User가 Email로 가입을 선택한다. |
| Expected Behavior | Server System이 Email 형식, 비밀번호 규칙, 필수 동의를 검증하고 같은 Email의 Email Login Account가 없으면 `인증대기` Account를 만든다. |
| Failure / Exception | 형식 오류·비밀번호 규칙 위반·필수 동의 누락 → 잘못된 항목 표시, 데이터 변경 없음. 이미 가입된 Email → 로그인·비밀번호 재설정 제안, 데이터 변경 없음. 동의 거부 → 가입 중단. |
| Related Use Cases | UC-AUTH-002 |
| Related Scenarios | SCN-COM-AUTH-002, SCN-ERR-AUTH-004, SCN-ERR-AUTH-005, SCN-ERR-AUTH-006 |
| Priority | Must |
| Source | SRC-12, IN-01 |
| Basis | 가정 기반 (WA-19, WA-11). 비밀번호 규칙은 TBD (TASK-00000006) |

**Acceptance Criteria**
- AC-1 : 올바른 Email·비밀번호·필수 동의로 가입하면 `인증대기` Account가 1개 생성된다.
- AC-2 : Email 형식이 틀리거나 비밀번호 규칙을 어기거나 필수 동의가 없으면 Account가 생성되지 않고 해당 항목이 표시된다.
- AC-3 : 이미 Email Login Account가 있는 Email로 가입하면 Account가 생성되지 않는다.
- AC-4 : 같은 Email로 가입 요청이 동시에 와도 Account는 하나만 생성된다 (NFR-REL-003).

### FR-AUTH-006 Email 인증 (소유 확인)

| 항목 | 내용 |
|---|---|
| Requirement | Email Sign Up으로 만든 Account는 Email 인증 메일의 Link로 소유 확인을 완료해야 `사용가능` 상태가 되어야 한다. |
| Actor | User, Server System, Email 시스템 |
| Preconditions | `인증대기` Account가 있다. |
| Trigger | Account 생성 직후 / User가 인증 Link를 연다. |
| Expected Behavior | Account 생성 후 Email 시스템에 인증 메일 발송을 요청한다. 유효한 Link가 열리면 Account를 `사용가능`으로 바꾸고 Email Login으로 안내한다. |
| Failure / Exception | 메일 발송 실패 → `인증대기` Account 유지, 재발송 제공. Link 만료·재사용·변조 → 인증하지 않고 재발송 안내. Link 유효 기간·재사용 허용 여부는 TBD (TASK-00000006). 인증 완료 후에는 자동 로그인하지 않고 Email Login으로 안내한다 (WA-19 적용, OQ-010). 미인증 Account 정리 정책은 TBD (TASK-00000005). |
| Related Use Cases | UC-AUTH-002 |
| Related Scenarios | SCN-COM-AUTH-002, SCN-MOBILE-AUTH-002, SCN-ERR-AUTH-009, SCN-ERR-AUTH-010 |
| Priority | Must |
| Source | UC-AUTH-002 Main Flow 7 ~ 10 |
| Basis | 가정 기반 (WA-19) |

**Acceptance Criteria**
- AC-1 : 가입 직후 인증 메일 발송이 요청된다.
- AC-2 : 유효한 인증 Link를 열면 Account가 `사용가능`이 되고 Email Login이 가능해진다.
- AC-3 : 만료되었거나 변조된 Link를 열면 Account 상태가 바뀌지 않고 재발송 안내가 표시된다.
- AC-4 : 메일 발송이 실패해도 `인증대기` Account는 유지되고 재발송할 수 있다.

### FR-AUTH-007 Email 인증 메일 재발송

| 항목 | 내용 |
|---|---|
| Requirement | `인증대기` Account의 User는 인증 메일 재발송을 요청할 수 있어야 하며, 재발송은 간격·횟수 제한 안에서만 수행되어야 한다. |
| Actor | User, Server System, Email 시스템 |
| Preconditions | `인증대기` Account |
| Trigger | User가 재발송을 요청한다 (가입 안내 화면, 미인증 로그인 안내, 만료 Link 안내). |
| Expected Behavior | 제한 안이면 새 인증 메일 발송을 요청한다. 이전 Link의 유효 여부는 TBD (TASK-00000006). |
| Failure / Exception | 제한 초과 → 발송하지 않고 잠시 후 다시 시도 안내. 발송 실패 → 재시도 안내. |
| Related Use Cases | UC-AUTH-002, UC-AUTH-003 |
| Related Scenarios | SCN-COM-AUTH-002, SCN-ERR-AUTH-010, SCN-ERR-AUTH-014 |
| Priority | Must |
| Source | UC-AUTH-002 A1, E3, E4 |
| Basis | 가정 기반 (WA-19). 재발송 간격·횟수 제한값 TBD (NFR-SEC-007) |

**Acceptance Criteria**
- AC-1 : 제한 안의 재발송 요청은 새 인증 메일 발송으로 이어진다.
- AC-2 : 제한을 넘는 재발송 요청은 메일을 보내지 않고 안내만 표시한다.

### FR-AUTH-008 Email Login

| 항목 | 내용 |
|---|---|
| Requirement | User는 Email 인증이 완료된 Account에 Email 주소와 비밀번호로 로그인할 수 있어야 한다. |
| Actor | User, Server System |
| Preconditions | `사용가능` Email Login Account, Network 연결 |
| Trigger | User가 Email Login을 요청한다. |
| Expected Behavior | Email·비밀번호가 맞으면 Login Session을 발급하고 홈을 보여 준다. |
| Failure / Exception | Email 또는 비밀번호 불일치 → 어느 항목이 틀렸는지 구분하지 않고 로그인 실패 안내 (NFR-SEC-005). 반복 실패 제한은 NFR-SEC-006. |
| Related Use Cases | UC-AUTH-003 |
| Related Scenarios | SCN-COM-AUTH-003, SCN-BACKEND-AUTH-001, SCN-ERR-AUTH-007 |
| Priority | Must |
| Source | SRC-12, IN-01 |
| Basis | 가정 기반 (WA-19) |

**Acceptance Criteria**
- AC-1 : 올바른 Email·비밀번호로 요청하면 Login Session이 발급되고 홈이 표시된다.
- AC-2 : 없는 Email과 틀린 비밀번호의 실패 안내 문구가 같다.
- AC-3 : 실패 시 Login Session이 발급되지 않는다.

### FR-AUTH-009 Email 인증 미완료 Account 로그인 처리

| 항목 | 내용 |
|---|---|
| Requirement | `인증대기` Account로 Email Login을 시도하면 로그인을 허용하지 않고 Email 인증이 필요함을 안내하며 인증 메일 재발송을 제공해야 한다. |
| Actor | User, Server System |
| Preconditions | `인증대기` Account |
| Trigger | Email Login 요청 |
| Expected Behavior | Login Session을 발급하지 않고 인증 필요 안내와 재발송(FR-AUTH-007)을 제공한다. 비밀번호가 맞은 경우에만 인증 필요를 알릴지는 TBD (TASK-00000006). |
| Failure / Exception | - |
| Related Use Cases | UC-AUTH-003 |
| Related Scenarios | SCN-ERR-AUTH-008, SCN-BACKEND-AUTH-001 |
| Priority | Must |
| Source | UC-AUTH-003 E2 |
| Basis | 가정 기반 (WA-19) |

**Acceptance Criteria**
- AC-1 : `인증대기` Account로 로그인하면 Login Session이 발급되지 않는다.
- AC-2 : 인증 필요 안내와 재발송 수단이 제공된다.

### FR-AUTH-010 비밀번호 재설정 요청

| 항목 | 내용 |
|---|---|
| Requirement | User는 Email 주소를 입력해 비밀번호 재설정 메일을 요청할 수 있어야 하며, 응답은 Account 존재 여부와 관계없이 같아야 한다. |
| Actor | User, Server System, Email 시스템 |
| Preconditions | 로그인 상태 아님, Network 연결 |
| Trigger | User가 Email Login 화면에서 비밀번호 재설정을 요청한다. |
| Expected Behavior | 해당 Email의 Email Login Account가 있으면 재설정 Link를 만들어 Email 시스템에 발송을 요청한다. 화면에는 항상 같은 "메일을 확인하세요" 안내를 보여 준다. |
| Failure / Exception | 대상 Account 없음(SNS Login Account만 있는 경우 포함) → 메일을 보내지 않고 같은 안내. 발송 실패 → 잠시 후 다시 요청 안내. 반복 요청 → 간격·횟수 제한 (TBD, NFR-SEC-007). |
| Related Use Cases | UC-AUTH-004 |
| Related Scenarios | SCN-COM-AUTH-004, SCN-ERR-AUTH-010, SCN-ERR-AUTH-013, SCN-ERR-AUTH-014 |
| Priority | Must |
| Source | UC-AUTH-004, product-definition.md 6절 |
| Basis | 가정 기반 (WA-19, WA-23) |

**Acceptance Criteria**
- AC-1 : 등록된 Email로 요청하면 재설정 메일 발송이 요청된다.
- AC-2 : 등록되지 않은 Email로 요청하면 메일이 발송되지 않고, 화면 안내 문구는 AC-1과 같다.
- AC-3 : 제한을 넘는 반복 요청은 메일을 보내지 않는다.

### FR-AUTH-011 새 비밀번호 설정

| 항목 | 내용 |
|---|---|
| Requirement | User는 유효한 재설정 Link에서 새 비밀번호를 입력해 저장할 수 있어야 하며, 저장 후 해당 Account의 기존 Login Session 처리 정책을 적용해야 한다. |
| Actor | User, Server System |
| Preconditions | 재설정 Link를 받았다. |
| Trigger | User가 재설정 Link를 열고 새 비밀번호를 입력한다. |
| Expected Behavior | Server System이 Link 기한과 비밀번호 규칙을 검증하고 새 비밀번호를 저장한다. 완료 후 Email Login으로 안내한다. 기존 Login Session 무효화 여부는 TBD (TASK-00000006, UC-AUTH-004는 "모두 끝낸다"를 잠정 흐름으로 둠). |
| Failure / Exception | Link 만료·재사용·변조 → 비밀번호 변경 없음, 재요청 안내. 비밀번호 규칙 위반 → 규칙 안내 후 재입력. |
| Related Use Cases | UC-AUTH-004 |
| Related Scenarios | SCN-COM-AUTH-004, SCN-MOBILE-AUTH-002, SCN-ERR-AUTH-006, SCN-ERR-AUTH-009 |
| Priority | Must |
| Source | UC-AUTH-004 Main Flow 5 ~ 8 |
| Basis | 가정 기반 (WA-19) |

**Acceptance Criteria**
- AC-1 : 유효한 Link에서 규칙에 맞는 새 비밀번호를 저장하면 새 비밀번호로 Email Login이 되고 이전 비밀번호로는 되지 않는다.
- AC-2 : 만료된 Link에서는 비밀번호가 바뀌지 않는다.
- AC-3 : 규칙에 맞지 않는 비밀번호는 저장되지 않는다.

### FR-AUTH-012 Email Link 열기 처리

| 항목 | 내용 |
|---|---|
| Requirement | Email 인증·비밀번호 재설정 Link는 S1 App이 설치된 기기에서는 S1 App의 해당 단계로 열리고, App이 없는 기기에서는 Server System이 제공하는 Web 안내 페이지(App 설치 안내 + Email 인증 결과 표시 + 비밀번호 재설정 입력)로 처리되어야 한다. |
| Actor | User, S1 App, Server System |
| Preconditions | 인증 또는 재설정 메일을 받았다. |
| Trigger | User가 메일의 Link를 연다. |
| Expected Behavior | Android(App Links)·iOS(Universal Links)에서 App으로 연결한다. App이 없으면 Web 안내 페이지에서 인증 완료 또는 새 비밀번호 입력을 수행한다. |
| Failure / Exception | Link 무효 → FR-AUTH-006·011의 처리. 로그인 상태에서 다른 Account의 Link를 연 경우 처리는 TBD (TASK-00000006). |
| Related Use Cases | UC-AUTH-002, UC-AUTH-004 |
| Related Scenarios | SCN-MOBILE-AUTH-002, SCN-ERR-AUTH-009 |
| Priority | Must |
| Source | UC-AUTH-002, UC-AUTH-004 |
| Basis | 가정 기반 (WA-26). Web 안내 페이지는 Web Client(OUT-01)가 아닌 최소 안내 페이지이다. |

**Acceptance Criteria**
- AC-1 : S1 App이 설치된 Android·iOS 기기에서 Link를 열면 S1 App의 인증 완료 또는 재설정 입력 단계가 표시된다.
- AC-2 : S1 App이 없는 기기(PC 메일 등)에서 인증 Link를 열면 Web 안내 페이지에서 인증이 완료되고 App 설치 안내가 표시된다.
- AC-3 : S1 App이 없는 기기에서 재설정 Link를 열면 Web 안내 페이지에서 새 비밀번호를 저장할 수 있다.

### FR-AUTH-013 Logout

| 항목 | 내용 |
|---|---|
| Requirement | User는 확인 후 현재 기기에서 로그아웃할 수 있어야 한다. |
| Actor | User |
| Preconditions | 로그인 상태 |
| Trigger | User가 로그아웃을 요청한다. |
| Expected Behavior | 확인 후 Server System에 해당 기기 Login Session 무효화를 요청하고, 기기에 남은 로그인 정보와 표시 중인 User 데이터를 지우고 로그인 화면을 보여 준다. |
| Failure / Exception | 확인 취소 → 로그인 유지. Network 단절 → 기기 측 로그아웃은 완료하고 Server 측 Login Session은 만료로 정리 (확정 정책 TASK-00000006). |
| Related Use Cases | UC-AUTH-005 |
| Related Scenarios | SCN-COM-AUTH-005, SCN-ERR-NETWORK-001 |
| Priority | Must |
| Source | F-03 |
| Basis | 확정 |

**Acceptance Criteria**
- AC-1 : 로그아웃 후 기기에 로그인 정보가 남지 않고 로그인 화면이 표시된다.
- AC-2 : 로그아웃한 기기의 이전 Login Session으로 보낸 요청은 거부된다.
- AC-3 : Network가 끊긴 상태에서도 기기 측 로그아웃이 완료된다.
- AC-4 : 로그아웃은 Account와 Meal Record를 바꾸지 않는다.

### FR-AUTH-014 인증·본인 데이터 확인

| 항목 | 내용 |
|---|---|
| Requirement | USER·MEAL·INTAKE 기능의 모든 요청은 유효한 Login Session으로만 처리되고, 요청 대상 데이터가 요청한 User 본인의 것인지 확인되어야 한다. 비로그인(Guest) 사용은 제공하지 않는다. |
| Actor | User, Server System |
| Preconditions | - |
| Trigger | User가 App을 실행하거나 로그인이 필요한 기능을 요청한다. |
| Expected Behavior | 유효한 Login Session이면 요청을 진행한다. 다른 User의 데이터를 요청하면 거부하고 "대상을 찾을 수 없음"과 같은 응답을 준다. |
| Failure / Exception | Login Session 없음·무효 → 로그인 화면, 요청 미처리. 다른 User 데이터 → 거부, 데이터 변경 없음. |
| Related Use Cases | UC-AUTH-010, UC-MEAL-002 |
| Related Scenarios | SCN-COM-AUTH-006, SCN-ERR-AUTHZ-001 |
| Priority | Must |
| Source | CR-01, CR-02, A-04 |
| Basis | 가정 기반 (WA-05) |

**Acceptance Criteria**
- AC-1 : Login Session 없이 보낸 USER·MEAL·INTAKE 요청은 처리되지 않는다.
- AC-2 : User A의 Login Session으로 User B의 Meal Record를 조회·수정·삭제하면 거부되고, 응답은 존재하지 않는 Meal Record와 구분되지 않는다.
- AC-3 : 로그인하지 않은 User에게는 로그인 화면 외 기능이 제공되지 않는다.

### FR-AUTH-015 Login Session 유지·갱신·만료

| 항목 | 내용 |
|---|---|
| Requirement | 로그인 후 App을 다시 실행해도 Login Session이 유효하면 재로그인 없이 사용할 수 있어야 하고, 만료되었지만 갱신 가능하면 User 조작 없이 갱신되어야 하며, 갱신할 수 없으면 로그인 화면으로 보내야 한다. |
| Actor | User, S1 App, Server System |
| Preconditions | 기기에 Login Session이 저장되어 있다. |
| Trigger | App 실행(Cold Start), Foreground 복귀, 기능 요청 |
| Expected Behavior | Login Session 확인 → 유효하면 진행, 갱신 가능하면 자동 갱신 후 원래 요청 재전송, 불가하면 로그인 화면. |
| Failure / Exception | 갱신 실패·무효 → 기기 로그인 정보 삭제 후 로그인 화면. 유효 기간·갱신 방식·재전송 횟수는 TBD (TASK-00000006). |
| Related Use Cases | UC-AUTH-010 |
| Related Scenarios | SCN-COM-AUTH-006, SCN-MOBILE-AUTH-003, SCN-ERR-AUTH-011 |
| Priority | Must |
| Source | UC-AUTH-010 Goal, A1, E1 |
| Basis | 확정 (기간 TBD) |

**Acceptance Criteria**
- AC-1 : 로그인 후 App을 종료하고 다시 실행하면 Login Session 유효 기간 안에서는 로그인 화면 없이 홈이 표시된다.
- AC-2 : 갱신 가능한 만료 상태에서 요청하면 User 조작 없이 요청이 완료된다.
- AC-3 : 갱신할 수 없는 Login Session이면 로그인 화면이 표시되고 기기의 로그인 정보가 지워진다.

### FR-AUTH-016 삭제된 Account의 Login Session 처리

| 항목 | 내용 |
|---|---|
| Requirement | 삭제(또는 삭제 처리 중)된 Account의 Login Session으로 요청하면 거부하고, S1 App은 기기의 로그인 정보와 User 데이터를 지우고 로그인 화면을 보여 주어야 한다. |
| Actor | S1 App, Server System |
| Preconditions | 다른 기기에서 Account Deletion이 수행되었다. |
| Trigger | 해당 Account의 Login Session으로 요청 |
| Expected Behavior | 요청 거부 → 기기 정리 → 로그인 화면. Account 삭제 사실 표시 여부는 TBD (TASK-00000006). |
| Failure / Exception | - |
| Related Use Cases | UC-AUTH-010, UC-USER-002 |
| Related Scenarios | SCN-ERR-AUTH-012 |
| Priority | Must |
| Source | UC-AUTH-010 E3 |
| Basis | 가정 기반 (WA-13, WA-30) |

**Acceptance Criteria**
- AC-1 : Account Deletion 후 다른 기기의 기존 Login Session으로 보낸 요청은 거부된다.
- AC-2 : 해당 기기에는 로그인 화면이 표시되고 이전 User 데이터가 남지 않는다.

### FR-AUTH-017 여러 기기 동시 로그인

| 항목 | 내용 |
|---|---|
| Requirement | 한 Account로 여러 기기에서 동시에 로그인 상태를 유지할 수 있어야 한다. 한 기기의 로그아웃은 다른 기기의 Login Session에 영향을 주지 않는다. |
| Actor | User |
| Preconditions | - |
| Trigger | 두 번째 기기에서 로그인 |
| Expected Behavior | 기기별 Login Session이 각각 발급·유지된다. 기기 간 변경 반영은 FR-INTAKE-006, 수정 충돌은 NFR-INTEG-002를 따른다. |
| Failure / Exception | 기기 수 상한은 TBD (정하지 않으면 제한 없음, TASK-00000006). |
| Related Use Cases | UC-AUTH-010 |
| Related Scenarios | SCN-COM-AUTH-006, SCN-ERR-INTAKE-001 |
| Priority | Should |
| Source | Q-27 |
| Basis | 가정 기반 (WA-28) |

**Acceptance Criteria**
- AC-1 : 기기 A에서 로그인한 상태로 기기 B에서 로그인해도 기기 A의 Login Session은 유효하다.
- AC-2 : 기기 A에서 로그아웃해도 기기 B는 계속 사용할 수 있다.

---

## 5. User (USER)

### FR-USER-001 Daily Calorie Goal 조회·변경

| 항목 | 내용 |
|---|---|
| Requirement | User는 현재 Daily Calorie Goal(kcal)을 확인하고 허용 범위(1,000 ~ 5,000 kcal) 안의 정수 값으로 변경할 수 있어야 한다. 변경한 값은 Daily Intake 표시에 반영된다. |
| Actor | User |
| Preconditions | 로그인 상태, Account에 Daily Calorie Goal 존재 (가입 시 2,000 kcal) |
| Trigger | User가 Daily Calorie Goal 변경을 요청한다. |
| Expected Behavior | 현재 값 표시 → 새 값 입력 → 검증 → 저장 → 변경 완료 안내와 Daily Intake 반영 |
| Failure / Exception | 숫자 아님·빈 값·허용 범위 밖 → 허용 범위 안내, 데이터 변경 없음. 저장 실패·Network 단절 → 재시도 제공, 기존 값 유지. 같은 값 재저장은 결과가 같다. |
| Related Use Cases | UC-USER-001 |
| Related Scenarios | SCN-COM-USER-001, SCN-ERR-USER-001 |
| Priority | Must |
| Source | RC-05, G-02 |
| Basis | 가정 기반 (WA-11 기본값, WA-31 허용 범위 1,000 ~ 5,000 kcal 정수). 과거 날짜 판정에 쓰는 목표(이력 보관)는 TBD (TASK-00000005) |

**Acceptance Criteria**
- AC-1 : 새 Account의 Daily Calorie Goal은 2,000 kcal이다.
- AC-2 : 허용 범위 안의 값을 저장하면 다음 Daily Intake 조회에 새 값이 쓰인다.
- AC-3 : 허용 범위 밖 값(예: 999, 5,001)·소수·숫자가 아닌 값은 저장되지 않고 허용 범위가 안내된다.
- AC-5 : 1,000과 5,000은 저장된다.
- AC-4 : 다른 User의 Daily Calorie Goal은 조회·변경할 수 없다.

### FR-USER-002 Daily Calorie Goal 기본값 복원

| 항목 | 내용 |
|---|---|
| Requirement | User는 Daily Calorie Goal을 기본값 2,000 kcal로 되돌릴 수 있어야 한다. |
| Actor | User |
| Preconditions | 로그인 상태 |
| Trigger | User가 기본값으로 되돌리기를 선택한다. |
| Expected Behavior | 2,000 kcal로 저장하고 Daily Intake에 반영한다. |
| Failure / Exception | FR-USER-001과 같다. |
| Related Use Cases | UC-USER-001 |
| Related Scenarios | SCN-COM-USER-001 |
| Priority | Should |
| Source | UC-USER-001 A1 |
| Basis | 가정 기반 (WA-11) |

**Acceptance Criteria**
- AC-1 : 기본값 복원 후 Daily Calorie Goal이 2,000 kcal이다.

### FR-USER-003 Account Deletion 요청·확인

| 항목 | 내용 |
|---|---|
| Requirement | User는 S1 App 안에서 Account Deletion을 요청할 수 있어야 하며, 삭제되는 데이터(Account, 모든 Meal Record·Meal Photo, Daily Calorie Goal)와 복구할 수 없음을 안내받고 최종 확인한 뒤에만 삭제가 시작되어야 한다. |
| Actor | User |
| Preconditions | 로그인 상태, Network 연결 |
| Trigger | User가 계정 삭제를 요청한다. |
| Expected Behavior | 안내 → 최종 확인 → (정책 시) 재인증 → 삭제 시작 (FR-USER-004) |
| Failure / Exception | 확인 취소 → 변경 없음. 재인증 실패·취소 → 삭제 시작 안 함. 중복 요청(여러 번·여러 기기) → 하나의 삭제 처리로 수렴하고 진행 상태 반환. 삭제 처리 중 다른 기능 요청 → 거부. Network 단절 → 삭제 시작 안 함. 재인증 정책은 TBD (TASK-00000006). |
| Related Use Cases | UC-USER-002 |
| Related Scenarios | SCN-COM-USER-002, SCN-ERR-USER-004 |
| Priority | Must |
| Source | RC-07, R-05, S-15 (App Store 5.1.1(v)) |
| Basis | 가정 기반 (WA-13) |

**Acceptance Criteria**
- AC-1 : 계정 삭제 기능이 S1 App 안에서 제공된다 (Web·메일 요청이 아님).
- AC-2 : 최종 확인 전에는 어떤 데이터도 삭제되지 않는다.
- AC-3 : 같은 Account의 삭제 요청을 두 기기에서 동시에 보내도 삭제 처리는 하나만 수행된다.

### FR-USER-004 Account Deletion 데이터 삭제

| 항목 | 내용 |
|---|---|
| Requirement | Account Deletion이 확인되면 Server System은 User의 Meal Record, Meal Photo, Daily Calorie Goal, Account를 삭제하고 모든 기기의 Login Session을 무효로 해야 한다. S1 App은 기기의 로그인 정보와 User 데이터를 지우고 삭제 완료를 안내한 뒤 로그인 화면을 보여 주어야 한다. |
| Actor | Server System, S1 App |
| Preconditions | FR-USER-003 최종 확인 |
| Trigger | 삭제 시작 |
| Expected Behavior | 데이터 삭제 → SNS 연결 해제(FR-USER-005) → Account 삭제·Login Session 무효 → 기기 정리 → 완료 안내 |
| Failure / Exception | 일부 삭제 실패 → FR-USER-006. 삭제 후 같은 SNS 계정·Email로 다시 가입하면 새 Account가 만들어진다. 삭제 후 남기는 최소 감사 기록 범위와 Backup 내 데이터 처리는 TBD (NFR-AUDIT-002, NFR-BACKUP-004). |
| Related Use Cases | UC-USER-002 |
| Related Scenarios | SCN-COM-USER-002, SCN-BACKEND-USER-001 |
| Priority | Must |
| Source | RC-07, S-15 |
| Basis | 가정 기반 (WA-13, WA-16) |

**Acceptance Criteria**
- AC-1 : 삭제 완료 후 Server System에 해당 Account의 Meal Record·Meal Photo·Daily Calorie Goal·Account가 남아 있지 않다 (Backup 제외, NFR-BACKUP-004).
- AC-2 : 삭제 완료 후 모든 기기의 기존 Login Session이 거부된다.
- AC-3 : 삭제한 SNS 계정으로 다시 로그인하면 새 Account 등록 절차(FR-AUTH-003)가 진행된다.

### FR-USER-005 SNS Login 연결 해제

| 항목 | 내용 |
|---|---|
| Requirement | SNS Login Account를 삭제할 때 Server System은 해당 SNS Identity Provider에 연결 해제(Apple 로그인 Token 해지 등)를 요청해야 한다. 연결 해제 실패는 Account 삭제를 막지 않는다. |
| Actor | Server System, SNS Identity Provider |
| Preconditions | 삭제 대상 Account가 SNS Login Account이다. |
| Trigger | Account Deletion 처리 |
| Expected Behavior | 연결 해제 요청 → 성공 시 기록. |
| Failure / Exception | 실패 → Account 삭제는 계속 진행하고 실패를 기록하여 Server System이 재시도하거나 Operator가 확인할 수 있게 한다 (재시도 수치 TBD). SNS별 필수 해제 범위는 TBD (TASK-00000006). |
| Related Use Cases | UC-USER-002 |
| Related Scenarios | SCN-BACKEND-USER-001, SCN-ERR-USER-003 |
| Priority | Must |
| Source | UC-USER-002 Main Flow 5, E1, R-05 |
| Basis | 가정 기반 (WA-13) |

**Acceptance Criteria**
- AC-1 : Apple 로그인 Account 삭제 시 Apple에 Token 해지 요청이 수행된다.
- AC-2 : 연결 해제 요청이 실패해도 Account는 삭제되고, 실패 건이 Operator가 확인할 수 있는 형태로 기록된다.

### FR-USER-006 Account Deletion 부분 실패 처리

| 항목 | 내용 |
|---|---|
| Requirement | Account Deletion 중 일부 데이터(Meal Photo 파일 등) 삭제가 실패하면, Account를 삭제 상태로 전환해 로그인할 수 없게 하고, 남은 데이터는 Server System이 재시도로 정리해야 한다. |
| Actor | Server System |
| Preconditions | 삭제 처리 중 일부 단계 실패 |
| Trigger | 데이터 삭제 단계의 실패 |
| Expected Behavior | Account `삭제 처리 중` 전환 → 로그인·기능 요청 거부 → 남은 데이터 재시도 정리 → 완료 시 Account 제거. User에게는 삭제 요청이 접수되었음을 안내한다. |
| Failure / Exception | 재시도로도 정리되지 않으면 Operator가 확인할 수 있게 기록한다. 재시도 Count·Interval TBD. |
| Related Use Cases | UC-USER-002 |
| Related Scenarios | SCN-ERR-USER-002, SCN-BACKEND-USER-001 |
| Priority | Must |
| Source | UC-USER-002 E2, Q-29 |
| Basis | 가정 기반 (WA-30) |

**Acceptance Criteria**
- AC-1 : Meal Photo 삭제를 실패하도록 만든 상태에서 Account Deletion을 수행하면 해당 Account로 로그인할 수 없다.
- AC-2 : 실패 원인을 제거하면 남은 Meal Photo가 Operator 조작 없이 정리된다.
- AC-3 : Account는 다시 `사용가능` 상태로 돌아가지 않는다.

---

## 6. Meal (MEAL)

### FR-MEAL-001 카메라로 Meal Photo 촬영

| 항목 | 내용 |
|---|---|
| Requirement | User는 홈에서 바로 카메라를 열어 Meal을 촬영하고, 촬영본을 확인한 뒤 사용을 확정하거나 다시 촬영할 수 있어야 한다. S1 Camera-first Style에서 촬영은 홈의 핵심 동작이다. |
| Actor | User |
| Preconditions | 로그인 상태, 카메라 권한 허용 |
| Trigger | User가 홈에서 식사 기록(촬영)을 시작한다. |
| Expected Behavior | 카메라 미리보기 → 촬영 → 확인 → 확정 시 긴 변 1,600px JPEG로 변환(WA-36) 후 Food Recognition 요청 (FR-MEAL-005) |
| Failure / Exception | 권한 없음 → FR-MEAL-003. 촬영본이 비었거나 변환 실패 → 다시 촬영 안내. 다시 촬영은 Recognition Limit에 포함하지 않는다. |
| Related Use Cases | UC-MEAL-001 |
| Related Scenarios | SCN-COM-MEAL-001, SCN-MOBILE-MEAL-001 |
| Priority | Must |
| Source | SRC-01, CAP-02, RC-01, IN-02, D-02(S1) |
| Basis | 확정 |

**Acceptance Criteria**
- AC-1 : 홈에서 한 번의 조작으로 카메라 촬영을 시작할 수 있다.
- AC-2 : 촬영 후 확정 전에 다시 촬영할 수 있고, 다시 촬영은 Recognition Limit 사용 수를 늘리지 않는다.
- AC-3 : 확정한 Meal Photo로 Food Recognition이 시작된다.

### FR-MEAL-002 앨범에서 Meal Photo 선택

| 항목 | 내용 |
|---|---|
| Requirement | User는 촬영 대신 기기에 저장된 사진 한 장을 Meal Photo로 선택해 식사를 기록할 수 있어야 한다. |
| Actor | User |
| Preconditions | 로그인 상태 |
| Trigger | User가 식사 기록에서 앨범 선택을 고른다. |
| Expected Behavior | OS 사진 선택기로 사진 선택 → 업로드용 변환(HEIC 등 포함, NFR-COMP-007) → 식사 일시 기본값 결정(FR-MEAL-013) → Food Recognition 요청 |
| Failure / Exception | 사진 접근 제한·거부 → FR-MEAL-003. 클라우드 사진을 받지 못함·형식 오류 → FR-MEAL-004. |
| Related Use Cases | UC-MEAL-001 |
| Related Scenarios | SCN-COM-MEAL-001, SCN-MOBILE-MEAL-002 |
| Priority | Must |
| Source | RC-01, F-05, G-05 |
| Basis | 가정 기반 (WA-21, WA-29) |

**Acceptance Criteria**
- AC-1 : Android·iOS 모두 앨범에서 사진 한 장을 골라 Food Recognition을 시작할 수 있다.
- AC-2 : 촬영 일시 메타데이터가 있는 사진은 그 일시가 식사 일시 기본값으로 표시된다.

### FR-MEAL-003 카메라·사진 권한 거부 처리

| 항목 | 내용 |
|---|---|
| Requirement | 카메라 또는 사진 접근 권한이 없거나 제한되면, S1 App은 권한이 필요한 이유와 설정 이동 방법을 안내하고, 다른 기록 방법(앨범 선택 또는 Manual Entry)을 제공해야 한다. |
| Actor | User, OS |
| Preconditions | 권한 거부·제한 상태 |
| Trigger | 촬영 또는 앨범 선택 시작 |
| Expected Behavior | OS별 권한 요청 규칙에 따라 요청(iOS 사용 목적 문구 포함), 거부 시 안내·설정 이동·대체 방법 제공. iOS 제한된 사진 접근에서는 허용된 사진만 선택 가능. |
| Failure / Exception | 데이터 변경 없음 |
| Related Use Cases | UC-MEAL-001 |
| Related Scenarios | SCN-ERR-AUTHZ-002, SCN-ERR-AUTHZ-003, SCN-MOBILE-MEAL-001, SCN-MOBILE-MEAL-002 |
| Priority | Must |
| Source | UC-MEAL-001 E1, A8 |
| Basis | 확정 |

**Acceptance Criteria**
- AC-1 : 카메라 권한을 거부하면 안내와 설정 이동 수단, Manual Entry가 제공된다.
- AC-2 : 사진 권한을 거부해도 카메라 촬영과 Manual Entry는 사용할 수 있다.
- AC-3 : iOS 빌드에 카메라·사진 사용 목적 문구가 포함된다.

### FR-MEAL-004 Meal Photo 형식·크기 검증

| 항목 | 내용 |
|---|---|
| Requirement | Server System은 지원하지 않는 형식, 허용 크기(5MB)를 넘는 사진, 손상된 파일을 Meal Photo로 받지 않아야 하며, S1 App은 다른 사진 선택 또는 다시 촬영을 안내해야 한다. |
| Actor | S1 App, Server System |
| Preconditions | Meal Photo 확정 |
| Trigger | Meal Photo 전송 |
| Expected Behavior | 형식·크기 검증 통과 시 Food Recognition 진행. 거부 시 Recognition Limit 사용 수를 늘리지 않는다. |
| Failure / Exception | 거부 → 안내, 데이터 변경 없음 |
| Related Use Cases | UC-MEAL-001 |
| Related Scenarios | SCN-ERR-MEAL-005, SCN-BACKEND-MEAL-001 |
| Priority | Must |
| Source | UC-MEAL-001 TBD |
| Basis | 가정 기반 (WA-36) — App 입력 형식 JPEG·PNG·HEIC, App이 긴 변 1,600px JPEG로 변환, 업로드 최대 5MB (NFR-PERF-003) |

**Acceptance Criteria**
- AC-1 : 5MB를 넘는 파일이나 지원하지 않는 형식은 거부되고 Food Recognition이 호출되지 않는다.
- AC-2 : 거부된 요청은 Recognition Limit 사용 수를 늘리지 않는다.

### FR-MEAL-005 Food Recognition과 Recognition Result

| 항목 | 내용 |
|---|---|
| Requirement | Server System은 Meal Photo를 AI Food Recognition Service로 인식하여, 한 장의 Meal Photo에 있는 하나 이상의 Food Item별 이름·추정 양·Calorie(kcal)·Macro(탄수화물·단백질·지방, g)와 그 합계를 Recognition Result로 반환해야 한다. 합계는 Server System이 계산한다. 이 단계에서는 Meal Record를 만들지 않는다. |
| Actor | Server System, AI Food Recognition Service |
| Preconditions | 로그인 상태, Recognition Limit 미만, Meal Photo 검증 통과 |
| Trigger | Meal Photo 확정 후 전송 |
| Expected Behavior | Recognition Limit 확인 → AI 호출 → 응답 정규화(필수 값 누락·음수·비정상 값은 인식 실패) → 합계 계산 → 사용 수 반영 → Recognition Result 반환. Mobile App은 AI Food Recognition Service를 직접 호출하지 않는다. |
| Failure / Exception | 음식 없음·비정상 응답 → FR-MEAL-007. 오류·시간 초과 → FR-MEAL-008. 한도 초과 → FR-MEAL-012. |
| Related Use Cases | UC-MEAL-001 |
| Related Scenarios | SCN-COM-MEAL-001, SCN-BACKEND-MEAL-001 |
| Priority | Must |
| Source | SRC-04, CAP-03, D-03, RC-02, IN-03, A-05 |
| Basis | 확정 (외부 AI 결과 사용·별도 영양 DB 없음은 WA-09) |

**Acceptance Criteria**
- AC-1 : 음식 2종이 있는 Meal Photo로 요청하면 Food Item이 2개 이상인 Recognition Result가 반환될 수 있다 (Food Item 목록 형태로 반환).
- AC-2 : Recognition Result의 각 Food Item에 이름, 추정 양, Calorie(kcal), 탄수화물·단백질·지방(g)이 있다.
- AC-3 : Recognition Result 합계는 Food Item 값의 합과 같다.
- AC-4 : AI 응답에 음수 또는 필수 값 누락이 있으면 Recognition Result로 반환되지 않고 인식 실패로 처리된다.
- AC-5 : Recognition Result 반환만으로는 Meal Record가 생성되지 않는다.

### FR-MEAL-006 추정값 표시

| 항목 | 내용 |
|---|---|
| Requirement | Recognition Result, Meal Record, Daily Intake, Monthly Eating Habit에 표시하는 Calorie·Macro 값은 AI 추정값임을 User가 알 수 있게 표시해야 한다. |
| Actor | User |
| Preconditions | - |
| Trigger | Recognition Result·Meal Record 표시 |
| Expected Behavior | 추정값 표시 문구 또는 표식을 보여 준다 (표현은 Screen 단계). Direct Entry(FR-MEAL-020)로 입력한 값은 추정값이 아니라 직접 입력 값으로 구분한다. |
| Failure / Exception | - |
| Related Use Cases | UC-MEAL-001, UC-MEAL-002 |
| Related Scenarios | SCN-COM-MEAL-001, SCN-COM-MEAL-004 |
| Priority | Must |
| Source | RC-09, CR-04, OUT-05 |
| Basis | 확정 |

**Acceptance Criteria**
- AC-1 : Recognition Result 확인 화면과 Meal Record 상세 화면에 추정값 표시가 있다.

### FR-MEAL-007 인식 실패 처리

| 항목 | 내용 |
|---|---|
| Requirement | AI Food Recognition Service가 음식을 찾지 못했거나 응답이 비정상이면, 인식하지 못했음을 안내하고 다시 촬영 또는 Manual Entry를 제공해야 한다. Meal Record는 만들지 않는다. |
| Actor | User, Server System |
| Preconditions | Food Recognition 요청 |
| Trigger | 음식 없음 또는 비정상 응답 |
| Expected Behavior | 인식 실패 안내 → 다시 촬영 / Manual Entry(이 Meal Photo를 함께 저장) 선택 제공. 이 요청으로 Recognition Limit에 도달하면 Direct Entry(FR-MEAL-020)를 제공한다. |
| Failure / Exception | 이 요청은 AI를 실제 호출했으므로 Recognition Limit에 포함된다 (WA-25). |
| Related Use Cases | UC-MEAL-001 |
| Related Scenarios | SCN-ERR-MEAL-001, SCN-BACKEND-MEAL-001 |
| Priority | Must |
| Source | RC-04, UC-MEAL-001 E2 |
| Basis | 가정 기반 (WA-08, WA-25) |

**Acceptance Criteria**
- AC-1 : 음식이 없는 사진으로 요청하면 인식 실패 안내와 다시 촬영·Manual Entry 선택지가 표시된다.
- AC-2 : 인식 실패 후 Meal Record가 생성되지 않는다.
- AC-3 : 인식 실패 요청은 Recognition Limit 사용 수를 1 늘린다.

### FR-MEAL-008 AI Food Recognition Service 오류·지연 처리

| 항목 | 내용 |
|---|---|
| Requirement | AI Food Recognition Service가 오류를 반환하거나 응답 시간 한도를 넘으면, Server System은 재시도 가능한 오류를 자동 재시도한 뒤에도 실패할 때 일시적 오류로 응답하고, S1 App은 재시도 또는 Manual Entry를 제공해야 한다. |
| Actor | Server System, User |
| Preconditions | Food Recognition 요청 |
| Trigger | 외부 서비스 오류·시간 초과·외부 요청 한도 초과·Outbound 불가 |
| Expected Behavior | 자동 재시도(NFR-REL-005) → 최종 실패 시 일시적 오류 응답 → 재시도 / Direct Entry(FR-MEAL-020) 제공 (Manual Entry도 AI를 쓰므로 장애 중에는 Direct Entry로 기록). Meal Record 없음. |
| Failure / Exception | 서비스 오류로 실패한 요청은 Recognition Limit에서 차감하지 않는다 (WA-25). |
| Related Use Cases | UC-MEAL-001, UC-MEAL-003 |
| Related Scenarios | SCN-ERR-MEAL-002, SCN-BACKEND-MEAL-001 |
| Priority | Must |
| Source | UC-MEAL-001 E3, RC-10 |
| Basis | 가정 기반 (WA-08, WA-25, WA-18, WA-39). 응답 시간 P95 ≤ 15초 (WA-33, NFR-PERF-001) |

**Acceptance Criteria**
- AC-1 : AI 서비스가 오류를 반환하도록 만든 상태에서 요청하면 일시적 오류 안내와 재시도·Direct Entry가 표시된다.
- AC-2 : 이 실패는 Recognition Limit 사용 수를 늘리지 않는다.
- AC-3 : 응답 시간 한도를 넘으면 User가 무한히 기다리지 않고 실패 안내를 받는다.

### FR-MEAL-009 Recognition Result 수정 (저장 전)

| 항목 | 내용 |
|---|---|
| Requirement | User는 저장 전 Recognition Result의 Food Item 종류(이름) 또는 양을 수정할 수 있어야 하며, 수정된 Food Item의 Calorie·Macro와 합계가 다시 계산되어야 한다. |
| Actor | User, Server System, AI Food Recognition Service |
| Preconditions | Recognition Result 확인 중 (식사 기록 진행) |
| Trigger | User가 Food Item 종류 또는 양을 바꾼다. |
| Expected Behavior | 종류 변경 → AI 텍스트 추정으로 재계산 (Recognition Limit 포함, WA-25). 양만 변경 → 재계산 (비례 계산 여부는 설계 단계). 갱신된 값과 합계 표시. |
| Failure / Exception | 재계산 실패(AI 오류·한도 초과) → 수정 전 값 유지, 재시도 또는 취소 제공. 잘못된 입력 → FR-MEAL-014. |
| Related Use Cases | UC-MEAL-001 |
| Related Scenarios | SCN-COM-MEAL-002, SCN-ERR-MEAL-010, SCN-BACKEND-MEAL-001 |
| Priority | Must |
| Source | RC-03, G-01, R-02 |
| Basis | 가정 기반 (WA-08, WA-25) |

**Acceptance Criteria**
- AC-1 : Food Item의 양을 2배로 바꾸면 해당 Food Item과 합계의 Calorie·Macro가 다시 계산되어 표시된다.
- AC-2 : Food Item 종류를 바꾸면 새 종류 기준 Calorie·Macro가 표시된다.
- AC-3 : 재계산이 실패하면 수정 전 값이 유지된다.

### FR-MEAL-010 Food Item 추가·제외 (저장 전)

| 항목 | 내용 |
|---|---|
| Requirement | User는 저장 전 Recognition Result에 인식되지 않은 Food Item을 텍스트로 추가하거나, 잘못 인식된 Food Item을 제외할 수 있어야 하며, 합계가 다시 계산되어야 한다. |
| Actor | User, Server System |
| Preconditions | Recognition Result 확인 중 |
| Trigger | User가 Food Item 추가 또는 제외를 선택한다. |
| Expected Behavior | 추가 → Manual Entry 텍스트 추정(Recognition Limit 포함). 제외 → 합계 재계산. |
| Failure / Exception | 모든 Food Item을 제외하면 저장할 수 없다 (최소 1개). 추정 실패 → FR-MEAL-008. |
| Related Use Cases | UC-MEAL-001 |
| Related Scenarios | SCN-COM-MEAL-002 |
| Priority | Should |
| Source | UC-MEAL-001 A3 |
| Basis | 가정 기반 (WA-08은 종류·양 수정만 명시, WA-20 "Food Item 수정"을 추가·제외 포함으로 해석). Q-19 후반부는 사용자 확인 대기 (OQ-006) |

**Acceptance Criteria**
- AC-1 : Food Item을 하나 추가하면 합계가 추가된 값만큼 늘어난다.
- AC-2 : Food Item을 하나 제외하면 합계가 그 값만큼 줄어든다.
- AC-3 : Food Item이 0개이면 저장할 수 없다.

### FR-MEAL-011 Manual Entry

| 항목 | 내용 |
|---|---|
| Requirement | User는 음식 이름과 양을 텍스트로 입력하여 AI Food Recognition Service의 추정 Calorie·Macro로 식사를 기록할 수 있어야 한다. 인식 실패 후 Manual Entry는 해당 Meal Photo를 함께 저장하고, 사진 없이 시작한 Manual Entry는 Meal Photo 없이 저장한다. |
| Actor | User, Server System, AI Food Recognition Service |
| Preconditions | 로그인 상태, Recognition Limit 미만 |
| Trigger | 인식 실패·AI 오류·권한 거부 후 또는 User가 직접 텍스트 입력을 선택한다. |
| Expected Behavior | 입력 검증 → Recognition Limit 확인 → AI 텍스트 추정 → Recognition Result 표시(추정값) → 저장(FR-MEAL-015) |
| Failure / Exception | 빈 이름·0 이하 양·200자 초과 텍스트 → FR-MEAL-014. 추정 실패 → FR-MEAL-007·008. 한도 초과 → FR-MEAL-012 (Direct Entry 제공). |
| Related Use Cases | UC-MEAL-001 |
| Related Scenarios | SCN-COM-MEAL-003, SCN-BACKEND-MEAL-001 |
| Priority | Must |
| Source | RC-04, G-04, GLOSSARY Manual Entry |
| Basis | 가정 기반 (WA-08, WA-25) |

**Acceptance Criteria**
- AC-1 : 촬영 없이 "음식 이름 + 양"을 입력하면 Calorie·Macro가 포함된 Recognition Result가 표시된다.
- AC-2 : 사진 없이 저장한 Meal Record에는 Meal Photo가 없고 상세 화면에 값만 표시된다.
- AC-3 : 인식 실패 후 Manual Entry로 저장한 Meal Record에는 원래 Meal Photo가 포함된다.
- AC-4 : Manual Entry 추정 요청은 Recognition Limit 사용 수를 1 늘린다.

### FR-MEAL-012 Recognition Limit

| 항목 | 내용 |
|---|---|
| Requirement | Server System은 AI Food Recognition Service를 실제 호출하는 요청(Meal Photo 인식, Manual Entry 추정, Food Item 종류 변경·추가 재추정)을 User별 하루 Recognition Limit(기본 30회, 설정값) 안에서만 처리해야 한다. AI 서비스 오류로 실패한 요청은 차감하지 않는다. 하루는 User 시간대 00:00 ~ 24:00이다. |
| Actor | Server System, User |
| Preconditions | - |
| Trigger | AI 호출이 필요한 요청 |
| Expected Behavior | 사용 수가 한도 미만이면 진행 후 사용 수 반영. 한도에 도달하면 AI를 호출하지 않고 오늘 더 이상 인식할 수 없으며 다음 날 00:00 이후 가능함을 안내하고 Direct Entry(FR-MEAL-020)를 제공한다. 전체 하루 AI 호출 상한(설정값, 기본 비활성, WA-38)에 도달한 경우도 같게 처리한다 (NFR-OPER-003). |
| Failure / Exception | 한도 초과 → 데이터 변경 없음. 기존 Meal Record 조회·수정(값 직접 수정 없는 식사 일시 변경 등)·삭제는 제한받지 않는다. |
| Related Use Cases | UC-MEAL-001, UC-MEAL-003 |
| Related Scenarios | SCN-ERR-MEAL-003, SCN-BACKEND-MEAL-001 |
| Priority | Must |
| Source | R-03 (AI 비용), UC-MEAL-001 E5 |
| Basis | 가정 기반 (WA-14 한도, WA-25 포함 기준, WA-22 하루 경계, WA-38 전체 상한, WA-39 Direct Entry) |

**Acceptance Criteria**
- AC-1 : 한도를 3으로 설정한 환경에서 4번째 인식 요청은 AI를 호출하지 않고 한도 초과 안내를 받는다.
- AC-2 : AI 서비스 오류로 실패한 요청 뒤에는 사용 수가 바뀌지 않는다.
- AC-3 : User 시간대 기준 날짜가 바뀌면 사용 수가 0부터 다시 계산된다.
- AC-4 : 한도 값은 코드 변경 없이 설정으로 바꿀 수 있다 (NFR-OPER-002).
- AC-5 : 한도 초과 안내와 함께 Direct Entry가 제공된다.

### FR-MEAL-013 식사 일시 기본값·변경

| 항목 | 내용 |
|---|---|
| Requirement | Meal Record의 식사 일시 기본값은 카메라 촬영이면 촬영 시각, 앨범 사진이면 사진의 촬영 일시 메타데이터(없으면 등록 시각), Manual Entry면 입력 시각이어야 하며, User는 저장 전·후에 식사 일시를 바꿀 수 있어야 한다. 식사 일시는 기록 당시 User 시간대와 함께 저장한다. |
| Actor | User, S1 App, Server System |
| Preconditions | 식사 기록 진행 또는 저장된 Meal Record |
| Trigger | 식사 기록 시작, User의 일시 변경 |
| Expected Behavior | 기본값 표시 → 변경 시 해당 날짜의 Daily Intake에 반영. 다른 날짜로 바꾸면 이전·새 날짜의 Daily Intake가 모두 바뀐다. |
| Failure / Exception | 비정상 일시(미래 일시 허용 여부 TBD, OQ-007) → FR-MEAL-014. 기기 시간대가 바뀌면 이후 저장분은 새 시간대로 저장 (과거 기록 집계 기준은 TBD, TASK-00000005). |
| Related Use Cases | UC-MEAL-001, UC-MEAL-003 |
| Related Scenarios | SCN-COM-MEAL-001, SCN-MOBILE-MEAL-002, SCN-COM-MEAL-005, SCN-ERR-INTAKE-002 |
| Priority | Must |
| Source | UC-MEAL-001 A1, UC-MEAL-003 A1, G-05 |
| Basis | 가정 기반 (WA-21, WA-29, WA-22) |

**Acceptance Criteria**
- AC-1 : 카메라로 촬영한 Meal Record의 기본 식사 일시는 촬영 시각이다.
- AC-2 : 어제 찍은 앨범 사진을 오늘 등록하면 기본 식사 일시는 어제 촬영 일시이다.
- AC-3 : 촬영 일시 메타데이터가 없는 앨범 사진은 등록 시각이 기본값이다.
- AC-4 : 식사 일시를 어제로 바꾸면 해당 Meal Record의 값이 어제 Daily Intake에 포함되고 오늘 Daily Intake에서 빠진다.

### FR-MEAL-014 식사 입력 검증

| 항목 | 내용 |
|---|---|
| Requirement | Manual Entry·Direct Entry·Recognition Result 수정·Meal Record 수정에서 음식 이름은 비어 있으면 안 되고 텍스트 입력은 200자 이하, 양은 0 g 초과 5,000 g 이하여야 하며, 식사 일시는 허용 범위 안이어야 한다. 잘못된 항목은 표시하고 다시 입력받아야 한다. 최종 검증은 Server System이 한다. |
| Actor | User, S1 App, Server System |
| Preconditions | 입력 |
| Trigger | 저장·재계산 요청 |
| Expected Behavior | 검증 실패 시 해당 항목 표시, 데이터 변경 없음, Recognition Limit 변화 없음 |
| Failure / Exception | - |
| Related Use Cases | UC-MEAL-001, UC-MEAL-003 |
| Related Scenarios | SCN-ERR-MEAL-004 |
| Priority | Must |
| Source | UC-MEAL-001 E6, UC-MEAL-003 E3 |
| Basis | 가정 기반 (WA-36 양 범위·텍스트 길이). **미래 식사 일시 허용 : TBD (OQ-007)** |

**Acceptance Criteria**
- AC-1 : 빈 음식 이름, 양 0 이하 또는 5,000 g 초과, 201자 이상 텍스트로 요청하면 거부되고 AI가 호출되지 않는다.
- AC-2 : S1 App 검사를 우회한 잘못된 요청도 Server System이 거부한다.

### FR-MEAL-015 Meal Record 저장

| 항목 | 내용 |
|---|---|
| Requirement | User가 확인한 Recognition Result를 저장하면 Server System은 Meal Photo(있는 경우), 식사 일시·시간대, Food Item 목록(이름·양·Calorie·Macro), 총 Calorie·Macro로 Meal Record를 저장해야 하며, 저장 결과는 해당 날짜 Daily Intake와 해당 월 Monthly Eating Habit에 반영되어야 한다. |
| Actor | User, Server System |
| Preconditions | Recognition Result 확인 중, 로그인 상태 |
| Trigger | User가 저장한다. |
| Expected Behavior | 저장 → 완료 안내 → 해당 날짜 Daily Intake 표시 (FR-INTAKE-006). 저장 재시도 시 Food Recognition을 다시 요청하지 않는다. |
| Failure / Exception | 저장 실패 → 재시도 제공, Meal Record 없음. Meal Photo 저장과 Meal Record 저장 중 하나만 성공한 상태를 남기지 않는다 (NFR-REL-004). 같은 식사 기록 진행의 중복 저장 요청 → 하나만 생성 (NFR-REL-001). |
| Related Use Cases | UC-MEAL-001 |
| Related Scenarios | SCN-COM-MEAL-001, SCN-COM-MEAL-003, SCN-ERR-MEAL-006, SCN-ERR-MEAL-007 |
| Priority | Must |
| Source | SRC-01, CAP-04, IN-04 |
| Basis | 확정 (Meal Photo Server 보관은 WA-16) |

**Acceptance Criteria**
- AC-1 : 저장 후 해당 날짜 Daily Intake의 총 Calorie가 저장한 Meal Record의 총 Calorie만큼 늘어난다.
- AC-2 : 저장된 Meal Record를 다시 열면 저장 시 확인한 Food Item·값·식사 일시·Meal Photo가 같다.
- AC-3 : 저장 버튼을 연속으로 누르거나 Timeout 후 재시도해도 Meal Record는 하나만 생성된다.
- AC-4 : 저장 실패 후 재시도는 Recognition Limit 사용 수를 늘리지 않는다.

### FR-MEAL-016 저장 전 취소·이탈

| 항목 | 내용 |
|---|---|
| Requirement | 저장 전 User가 식사 기록을 취소하거나 화면을 벗어나거나 App이 종료되면, Recognition Result는 버리고 Meal Record를 만들지 않아야 한다. Server System에 임시 보관된 Meal Photo는 정리되어야 한다. Background 전환 후 App Process가 살아 있으면 진행 상태를 유지한다. |
| Actor | User, S1 App, Server System |
| Preconditions | 식사 기록 진행 중 |
| Trigger | 취소, 뒤로 가기·Swipe Back 이탈, App 종료, OS에 의한 Process 종료 |
| Expected Behavior | 결과가 있는 상태에서 이탈하면 버릴지 확인한다(표현은 Screen 단계). 종료 후 재실행 시 복원하지 않는다. 임시 Meal Photo 정리 (보관 기간 TBD). |
| Failure / Exception | 이미 사용한 Recognition Limit은 되돌리지 않는다. |
| Related Use Cases | UC-MEAL-001 |
| Related Scenarios | SCN-ERR-MEAL-012, SCN-MOBILE-MEAL-003 |
| Priority | Must |
| Source | UC-MEAL-001 A6, Q-23 |
| Basis | 가정 기반 (WA-24, WA-05, WA-16) |

**Acceptance Criteria**
- AC-1 : Recognition Result 확인 중 취소하면 Meal Record가 생성되지 않는다.
- AC-2 : Recognition Result 확인 중 App을 강제 종료하고 다시 실행하면 결과가 복원되지 않고 홈이 표시된다.
- AC-3 : 저장되지 않은 임시 Meal Photo는 정리 기준 시간 경과 후 Server System에 남지 않는다 (기준 시간 TBD).

### FR-MEAL-017 Meal Record 상세 조회

| 항목 | 내용 |
|---|---|
| Requirement | User는 자신의 Meal Record를 선택해 Meal Photo, 식사 일시, Food Item별 양·Calorie·Macro, 합계를 볼 수 있어야 한다. |
| Actor | User |
| Preconditions | 로그인 상태, 본인 Meal Record |
| Trigger | Daily Intake 목록 또는 달력에서 Meal Record 선택 |
| Expected Behavior | 본인 확인 후 내용 표시, 추정값 표시. 사진 없는 Meal Record는 값만 표시. 상세에서 수정·삭제로 이동 가능. |
| Failure / Exception | 대상 없음(이미 삭제)·타인 기록 → "찾을 수 없음" 안내와 목록 새로 고침. Meal Photo 불러오기 실패 → 사진 자리에 실패 표시, 나머지 값 표시, 재시도 가능. |
| Related Use Cases | UC-MEAL-002 |
| Related Scenarios | SCN-COM-MEAL-004, SCN-ERR-MEAL-008, SCN-ERR-MEAL-011, SCN-ERR-AUTHZ-001 |
| Priority | Must |
| Source | SRC-01, F-09, CAP-04 |
| Basis | 확정 |

**Acceptance Criteria**
- AC-1 : 저장한 Meal Record를 선택하면 Meal Photo·식사 일시·Food Item별 값·합계가 표시된다.
- AC-2 : 다른 기기에서 삭제된 Meal Record를 열면 찾을 수 없음 안내 후 목록이 새로 고쳐진다.
- AC-3 : Meal Photo를 불러오지 못해도 Food Item과 값은 표시된다.

### FR-MEAL-018 Meal Record 수정

| 항목 | 내용 |
|---|---|
| Requirement | User는 저장된 자신의 Meal Record의 Food Item 종류·양과 식사 일시를 수정할 수 있어야 하며, 수정 결과는 Calorie·Macro 재계산 후 Daily Intake·Monthly Eating Habit에 반영되어야 한다. Meal Photo는 바꾸지 않는다. |
| Actor | User, Server System, AI Food Recognition Service |
| Preconditions | 로그인 상태, 본인 Meal Record |
| Trigger | Meal Record 상세에서 수정 선택 |
| Expected Behavior | 수정 → 재계산(FR-MEAL-009와 같은 방식, Food Item 추가·제외는 FR-MEAL-010 허용 시) → 저장 → 반영 |
| Failure / Exception | 재계산 실패 → Meal Record 변경 없음. 수정 중 다른 기기에서 수정·삭제됨 → 충돌 감지, 이번 수정 미저장, 최신 내용 다시 불러오기 안내 (NFR-INTEG-002). 잘못된 입력 → FR-MEAL-014. 저장 실패 → 기존 값 유지, 재시도. 취소 → 변경 없음. |
| Related Use Cases | UC-MEAL-003 |
| Related Scenarios | SCN-COM-MEAL-005, SCN-BACKEND-MEAL-001, SCN-ERR-MEAL-004, SCN-ERR-MEAL-006, SCN-ERR-MEAL-009, SCN-ERR-MEAL-010 |
| Priority | Must |
| Source | RC-03, UC-MEAL-003 |
| Basis | 가정 기반 (WA-20, WA-08) |

**Acceptance Criteria**
- AC-1 : Food Item 양을 바꿔 저장하면 Meal Record와 해당 날짜 Daily Intake 합계가 바뀐다.
- AC-2 : 두 기기에서 같은 Meal Record를 동시에 수정하면 나중 저장은 거부되고 먼저 저장된 값이 유지된다.
- AC-3 : 수정 후에도 Meal Photo는 그대로이다.

### FR-MEAL-019 Meal Record 삭제

| 항목 | 내용 |
|---|---|
| Requirement | User는 확인 후 자신의 Meal Record를 삭제할 수 있어야 하며, 연결된 Meal Photo도 삭제되고 Daily Intake·Monthly Eating Habit에서 해당 값이 빠져야 한다. |
| Actor | User, Server System |
| Preconditions | 로그인 상태, 본인 Meal Record |
| Trigger | Meal Record 상세에서 삭제 선택 |
| Expected Behavior | 복구 불가 안내 → 확인 → Meal Record·Meal Photo 삭제 → 반영된 Daily Intake 표시 |
| Failure / Exception | 취소 → 변경 없음. 이미 삭제됨 → 삭제 성공과 같은 결과, 목록 새로 고침. Meal Photo 삭제만 실패 → Meal Record 삭제 완료로 표시, Meal Photo는 정리 대상으로 기록 후 Server System이 재시도. 삭제 실패·Network 단절 → Meal Record 유지, 재시도 제공. |
| Related Use Cases | UC-MEAL-004 |
| Related Scenarios | SCN-COM-MEAL-006, SCN-ERR-MEAL-008, SCN-ERR-MEAL-009, SCN-ERR-MEAL-013 |
| Priority | Must |
| Source | F-09 (삭제), UC-MEAL-004 |
| Basis | 가정 기반 (WA-20, WA-16) |

**Acceptance Criteria**
- AC-1 : 삭제 후 해당 Meal Record는 조회되지 않고 Daily Intake 합계에서 빠진다.
- AC-2 : 같은 삭제 요청을 두 번 보내도 오류 없이 같은 결과가 된다.
- AC-3 : 삭제한 Meal Record의 Meal Photo는 정리 후 Server System에 남지 않는다.

### FR-MEAL-020 Direct Entry (AI 없는 직접 입력)

| 항목 | 내용 |
|---|---|
| Requirement | User의 Recognition Limit(또는 전체 하루 AI 호출 상한)에 도달했거나 AI Food Recognition Service 장애로 인식·추정이 실패했을 때, User는 AI 없이 음식 이름·Calorie(kcal, 필수)·Macro(탄수화물·단백질·지방 g, 선택)를 직접 입력해 Meal Record를 저장할 수 있어야 한다. Direct Entry는 Recognition Limit에 포함되지 않는다. |
| Actor | User, Server System |
| Preconditions | 로그인 상태. Recognition Limit 도달(FR-MEAL-012) 또는 AI 서비스 장애 응답(FR-MEAL-008)을 받았다. |
| Trigger | 한도 초과 안내 또는 일시적 오류 안내에서 User가 직접 입력을 선택한다. |
| Expected Behavior | Food Item(이름·Calorie·Macro) 1개 이상 입력 → 입력 검증(FR-MEAL-014) → 식사 일시 기본값·변경(FR-MEAL-013) → 저장(FR-MEAL-015와 같은 저장·중복 방지 규칙). AI를 호출하지 않는다. 사진 흐름에서 진입했으면 해당 Meal Photo를 함께 저장한다 (AS-08). 저장된 값은 AI 추정값이 아니라 User 입력값임을 구분해 표시한다. Daily Intake·Monthly Eating Habit 집계에는 다른 Meal Record와 같이 포함된다. |
| Failure / Exception | 음식 이름 없음·200자 초과·Calorie 누락 또는 0 미만·Macro 음수 → 해당 항목 표시, 데이터 변경 없음. Calorie 상한은 TBD (OQ-007). 저장 실패·Network 단절 → FR-COM-001·002. 한도·장애 조건이 아닐 때의 Direct Entry 제공 여부는 정하지 않았다 (WA-39 범위 밖, Screen 단계에서 노출하지 않음). |
| Related Use Cases | UC-MEAL-001 |
| Related Scenarios | SCN-ERR-MEAL-002, SCN-ERR-MEAL-003, SCN-COM-MEAL-003, SCN-BACKEND-MEAL-001, SCN-ERR-MEAL-004, SCN-ERR-MEAL-006 |
| Priority | Must |
| Source | UC-MEAL-001 E3·E5, TASK-00000004 Gap (Recognition Limit 초과 후 기록 수단 없음) |
| Basis | 가정 기반 (WA-39). UC-MEAL-001·Scenario 문서에 대응 Alternative Flow 반영 필요 (TASK-00000004 report.md "후속 반영 필요") |

**Acceptance Criteria**
- AC-1 : Recognition Limit에 도달한 User가 Direct Entry로 "김밥, 450 kcal"을 저장하면 Meal Record가 생성되고 오늘 Daily Intake가 450 kcal 늘어난다.
- AC-2 : AI 서비스가 오류를 반환하는 상태에서 Direct Entry로 저장할 수 있고, 이 과정에서 AI가 호출되지 않는다.
- AC-3 : Direct Entry 저장 전후 Recognition Limit 사용 수가 같다.
- AC-4 : Macro를 입력하지 않아도 저장되고, 입력하지 않은 Macro는 0이 아닌 "입력 없음"으로 구분된다 (집계 시 처리 규칙은 TASK-00000005).
- AC-5 : Calorie를 비우거나 음수를 입력하면 저장되지 않는다.
- AC-6 : Meal Record 상세에서 Direct Entry 값은 AI 추정값 표시 대신 직접 입력 값으로 표시된다.

---

## 7. Intake (INTAKE)

### FR-INTAKE-001 Daily Intake 조회

| 항목 | 내용 |
|---|---|
| Requirement | User는 선택한 날짜(기본: 오늘)의 Daily Intake, 즉 그 날짜 Meal Record의 총 Calorie(kcal)와 Macro(탄수화물·단백질·지방, g) 합계를 볼 수 있어야 한다. 날짜는 User 시간대 00:00 ~ 24:00 기준이다. App을 열면 오늘의 Daily Intake(홈)가 표시된다. |
| Actor | User, Server System |
| Preconditions | 로그인 상태 |
| Trigger | App 실행(홈), 기록 저장 후 복귀, 날짜 선택 |
| Expected Behavior | 해당 날짜 Meal Record 합계 계산 → 표시 (추정값 표시 포함) |
| Failure / Exception | Network 단절·Server 오류 → 불러오지 못했음 안내, 재시도 제공 (FR-COM-001). |
| Related Use Cases | UC-INTAKE-001 |
| Related Scenarios | SCN-COM-INTAKE-001 |
| Priority | Must |
| Source | SRC-01, CAP-05, IN-05, D-03 |
| Basis | 확정 (하루 경계 WA-22) |

**Acceptance Criteria**
- AC-1 : 오늘 Meal Record 3건(각 500·600·700 kcal)이 있으면 Daily Intake 총 Calorie는 1,800 kcal이다.
- AC-2 : Macro 합계는 각 Meal Record Macro의 합과 같다.
- AC-3 : 23:30에 기록한 Meal Record는 그 날짜에, 00:30에 기록한 Meal Record는 다음 날짜에 포함된다 (User 시간대 기준).

### FR-INTAKE-002 Daily Calorie Goal 대비 표시

| 항목 | 내용 |
|---|---|
| Requirement | Daily Intake는 그 날짜에 적용되는 Daily Calorie Goal과 함께 섭취량, 남은 Calorie(목표 미만) 또는 초과량(목표 초과)으로 표시되어야 한다. |
| Actor | User |
| Preconditions | FR-INTAKE-001 |
| Trigger | Daily Intake 표시 |
| Expected Behavior | 남은 양 = Goal − 섭취량, 초과 시 초과량 = 섭취량 − Goal 표시 (표현은 Screen 단계) |
| Failure / Exception | 과거 날짜에 적용할 Goal(당시 값/현재 값)은 TBD (TASK-00000005) |
| Related Use Cases | UC-INTAKE-001, UC-USER-001 |
| Related Scenarios | SCN-COM-INTAKE-001, SCN-COM-USER-001 |
| Priority | Must |
| Source | RC-05, G-02 |
| Basis | 가정 기반 (WA-11) |

**Acceptance Criteria**
- AC-1 : Goal 2,000 kcal, 섭취 1,800 kcal이면 남은 Calorie 200 kcal이 표시된다.
- AC-2 : Goal 2,000 kcal, 섭취 2,300 kcal이면 초과량 300 kcal이 표시된다.

### FR-INTAKE-003 날짜별 Meal Record 목록

| 항목 | 내용 |
|---|---|
| Requirement | Daily Intake와 함께 그 날짜의 Meal Record 목록을 식사 일시 순으로 Meal Photo 미리보기와 Calorie로 보여 주어야 하며, 항목을 선택하면 상세(FR-MEAL-017)로 이동해야 한다. |
| Actor | User |
| Preconditions | FR-INTAKE-001 |
| Trigger | Daily Intake 표시 |
| Expected Behavior | 목록 표시, 선택 시 상세 이동 |
| Failure / Exception | 일부 Meal Photo 미리보기를 불러오지 못하면 값은 표시하고 해당 사진 자리만 실패 표시 (부분 실패). |
| Related Use Cases | UC-INTAKE-001, UC-MEAL-002 |
| Related Scenarios | SCN-COM-INTAKE-001, SCN-ERR-MEAL-011 |
| Priority | Must |
| Source | UC-INTAKE-001 Main Flow 5 |
| Basis | 확정 |

**Acceptance Criteria**
- AC-1 : 목록 순서가 식사 일시 오름차순이다.
- AC-2 : Meal Photo 한 장을 불러오지 못해도 목록의 모든 Calorie 값이 표시된다.

### FR-INTAKE-004 날짜 이동

| 항목 | 내용 |
|---|---|
| Requirement | User는 이전·다음 날짜 또는 특정 날짜(달력에서 선택 포함)를 선택해 해당 날짜의 Daily Intake를 볼 수 있어야 한다. |
| Actor | User |
| Preconditions | 로그인 상태 |
| Trigger | 날짜 선택 |
| Expected Behavior | 선택한 날짜로 FR-INTAKE-001 ~ 003 수행 |
| Failure / Exception | 미래 날짜 선택 허용 여부 TBD (Screen 단계, OQ-007) |
| Related Use Cases | UC-INTAKE-001, UC-INTAKE-002 |
| Related Scenarios | SCN-COM-INTAKE-001, SCN-COM-INTAKE-002 |
| Priority | Must |
| Source | UC-INTAKE-001 A1 |
| Basis | 확정 |

**Acceptance Criteria**
- AC-1 : 어제를 선택하면 어제 날짜의 Daily Intake와 Meal Record 목록이 표시된다.

### FR-INTAKE-005 기록 없는 날

| 항목 | 내용 |
|---|---|
| Requirement | 선택한 날짜에 Meal Record가 없으면 Daily Intake 0 kcal과 Daily Calorie Goal을 보여 주고 식사 기록 시작(촬영)을 안내해야 한다. |
| Actor | User |
| Preconditions | 해당 날짜 Meal Record 없음 |
| Trigger | Daily Intake 표시 |
| Expected Behavior | 0 kcal, Goal, 촬영 안내 표시 |
| Failure / Exception | - |
| Related Use Cases | UC-INTAKE-001 |
| Related Scenarios | SCN-COM-INTAKE-001 |
| Priority | Must |
| Source | UC-INTAKE-001 A4 |
| Basis | 확정 |

**Acceptance Criteria**
- AC-1 : 새 Account의 첫 홈 화면에 0 kcal, 2,000 kcal Goal, 촬영 안내가 표시된다.

### FR-INTAKE-006 현황 최신화

| 항목 | 내용 |
|---|---|
| Requirement | 홈과 월간 화면의 현황은 (1) 이 기기에서 Meal Record·Daily Calorie Goal을 바꾸면 즉시, (2) App이 Foreground로 돌아올 때 날짜(00:00)·기기 시간대가 바뀌었으면 새 날짜·시간대 기준으로, (3) 마지막 조회 후 기준 시간이 지났으면 다시 조회해 갱신되어야 한다. 다른 기기의 변경은 다음 조회 시 반영된다. |
| Actor | S1 App |
| Preconditions | 로그인 상태 |
| Trigger | 기록 변경, Foreground 복귀, 날짜·시간대 변경 |
| Expected Behavior | 재조회 후 최신 현황 표시. Push 알림·Background 주기 갱신은 사용하지 않는다 (OUT-10). |
| Failure / Exception | 재조회 실패 → FR-COM-001. 재조회 기준 시간 TBD. |
| Related Use Cases | UC-INTAKE-001, UC-INTAKE-002, UC-MEAL-001 |
| Related Scenarios | SCN-MOBILE-INTAKE-001, SCN-ERR-INTAKE-001, SCN-ERR-INTAKE-002 |
| Priority | Must |
| Source | UC-INTAKE-001 Trigger |
| Basis | 가정 기반 (WA-22, WA-28) |

**Acceptance Criteria**
- AC-1 : Meal Record를 저장·수정·삭제한 직후 홈 Daily Intake가 변경을 반영한다.
- AC-2 : 23:59에 Background로 보낸 App을 00:01에 Foreground로 돌리면 홈이 새 날짜의 Daily Intake를 표시한다.
- AC-3 : 기기 시간대를 바꾼 뒤 Foreground로 돌아오면 새 시간대 기준 오늘이 표시된다.

### FR-INTAKE-007 월간 Daily Intake 추이

| 항목 | 내용 |
|---|---|
| Requirement | User는 선택한 달(기본: 이번 달)의 날짜별 Daily Intake 추이를 볼 수 있어야 한다. |
| Actor | User, Server System |
| Preconditions | 로그인 상태 |
| Trigger | Monthly Eating Habit 요청 |
| Expected Behavior | 해당 월 날짜별 총 Calorie 표시 (Daily Calorie Goal 기준선 표시 여부는 Screen 단계) |
| Failure / Exception | Network 단절·Server 오류 → FR-COM-001 |
| Related Use Cases | UC-INTAKE-002 |
| Related Scenarios | SCN-COM-INTAKE-002 |
| Priority | Must |
| Source | SRC-05, CAP-06, RC-06, IN-06 |
| Basis | 가정 기반 (WA-07) |

**Acceptance Criteria**
- AC-1 : 월간 추이의 각 날짜 값은 같은 날짜의 Daily Intake 총 Calorie와 같다.

### FR-INTAKE-008 Daily Calorie Goal 달성 일수

| 항목 | 내용 |
|---|---|
| Requirement | 선택한 달에서 Daily Calorie Goal을 달성한 날의 수를 보여 주어야 한다. 달성일은 그날 Meal Record가 1건 이상이고 Daily Intake ≤ Daily Calorie Goal인 날이다. Meal Record가 없는 날은 판정에서 제외한다. |
| Actor | User |
| Preconditions | FR-INTAKE-007 |
| Trigger | Monthly Eating Habit 표시 |
| Expected Behavior | 판정 기준에 따라 달성 일수 / 기록한 일수를 표시 |
| Failure / Exception | - |
| Related Use Cases | UC-INTAKE-002 |
| Related Scenarios | SCN-COM-INTAKE-002 |
| Priority | Must |
| Source | RC-06 |
| Basis | 가정 기반 (WA-07, WA-32 달성 판정). 과거 날짜 Goal 적용 방식 TBD (TASK-00000005) |

**Acceptance Criteria**
- AC-1 : Goal 2,000 kcal에서 Daily Intake 2,000 kcal인 날은 달성, 2,001 kcal인 날은 미달성으로 센다.
- AC-2 : Meal Record가 없는 날은 달성·미달성 어느 쪽에도 세지 않는다.

### FR-INTAKE-009 월간 Macro 균형

| 항목 | 내용 |
|---|---|
| Requirement | 선택한 달의 Meal Record에 대한 탄수화물·단백질·지방 합계와 비율을 보여 주어야 한다. |
| Actor | User |
| Preconditions | FR-INTAKE-007 |
| Trigger | Monthly Eating Habit 표시 |
| Expected Behavior | Macro 합계(g)와 Calorie 비중 비율 표시 (탄수화물·단백질 4 kcal/g, 지방 9 kcal/g 환산, WA-37) |
| Failure / Exception | - |
| Related Use Cases | UC-INTAKE-002 |
| Related Scenarios | SCN-COM-INTAKE-002 |
| Priority | Must |
| Source | D-03, RC-06 |
| Basis | 가정 기반 (WA-07, WA-37) |

**Acceptance Criteria**
- AC-1 : 월간 Macro 합계는 해당 월 Meal Record Macro 합과 같다.
- AC-2 : 세 비율의 합은 100%이다 (반올림 오차 제외).
- AC-3 : 탄수화물 100 g, 단백질 50 g, 지방 20 g이면 비율은 400 : 200 : 180 kcal 비중(약 51% : 26% : 23%)으로 표시된다.

### FR-INTAKE-010 식사 기록 달력

| 항목 | 내용 |
|---|---|
| Requirement | 선택한 달의 달력에 Meal Record가 있는 날짜를 표시하고, 날짜를 선택하면 해당 날짜의 Daily Intake와 Meal Record 목록을 보여 주어야 한다. |
| Actor | User |
| Preconditions | FR-INTAKE-007 |
| Trigger | 달력 표시·날짜 선택 |
| Expected Behavior | 기록 있는 날짜 표시, 선택 시 FR-INTAKE-004로 이동 |
| Failure / Exception | - |
| Related Use Cases | UC-INTAKE-002, UC-INTAKE-001, UC-MEAL-002 |
| Related Scenarios | SCN-COM-INTAKE-002 |
| Priority | Must |
| Source | RC-06 |
| Basis | 가정 기반 (WA-07) |

**Acceptance Criteria**
- AC-1 : Meal Record가 있는 날짜만 기록 있음으로 표시된다.
- AC-2 : 날짜를 선택하면 해당 날짜의 Daily Intake가 표시된다.

### FR-INTAKE-011 식사 시간대 분포

| 항목 | 내용 |
|---|---|
| Requirement | 선택한 달의 Meal Record를 식사 일시의 시간대별로 모은 분포를 보여 주어야 한다. 식사 구분(아침·점심·저녁·간식)은 입력받지 않고 식사 일시로 판단한다. |
| Actor | User |
| Preconditions | FR-INTAKE-007 |
| Trigger | Monthly Eating Habit 표시 |
| Expected Behavior | 아침(05:00~10:00), 점심(10:00~15:00), 저녁(15:00~21:00), 야식(21:00~05:00) 구간별 Meal Record 수(또는 Calorie) 표시. 경계 시각은 뒤 구간에 포함한다 (예: 10:00은 점심). |
| Failure / Exception | - |
| Related Use Cases | UC-INTAKE-002 |
| Related Scenarios | SCN-COM-INTAKE-002 |
| Priority | Should |
| Source | WA-07 |
| Basis | 가정 기반 (WA-07, WA-37 시간대 구간) |

**Acceptance Criteria**
- AC-1 : 구간별 값의 합이 해당 월 Meal Record 수(또는 총 Calorie)와 같다.
- AC-2 : 식사 일시 04:30인 Meal Record는 야식, 05:00인 Meal Record는 아침에 포함된다.

### FR-INTAKE-012 월 선택·진행 중인 달

| 항목 | 내용 |
|---|---|
| Requirement | User는 이전·다음 달을 선택해 Monthly Eating Habit을 볼 수 있어야 하며, 진행 중인 달은 오늘까지의 기록만 집계하고 기록 없는 지난 날짜는 "기록 없음"으로 표시해야 한다. |
| Actor | User |
| Preconditions | 로그인 상태 |
| Trigger | 월 선택 |
| Expected Behavior | 선택한 달로 FR-INTAKE-007 ~ 011 수행 |
| Failure / Exception | - |
| Related Use Cases | UC-INTAKE-002 |
| Related Scenarios | SCN-COM-INTAKE-002 |
| Priority | Must |
| Source | UC-INTAKE-002 A1, A3 |
| Basis | 가정 기반 (WA-07) |

**Acceptance Criteria**
- AC-1 : 지난 달을 선택하면 지난 달 전체 날짜 기준으로 표시된다.
- AC-2 : 이번 달은 내일 이후 날짜가 집계·판정에 포함되지 않는다.

### FR-INTAKE-013 기록 없는 달

| 항목 | 내용 |
|---|---|
| Requirement | 선택한 달에 Meal Record가 없으면 기록이 없음을 안내하고 식사 기록 시작을 안내해야 한다. |
| Actor | User |
| Preconditions | 해당 월 Meal Record 없음 |
| Trigger | Monthly Eating Habit 표시 |
| Expected Behavior | 기록 없음 안내 + 촬영 안내 |
| Failure / Exception | - |
| Related Use Cases | UC-INTAKE-002 |
| Related Scenarios | SCN-COM-INTAKE-002 |
| Priority | Must |
| Source | UC-INTAKE-002 E1 |
| Basis | 확정 |

**Acceptance Criteria**
- AC-1 : Meal Record가 없는 달을 선택하면 기록 없음 안내가 표시되고 오류가 나지 않는다.

---

## 8. Operations (OPS)

> Host는 역할 이름(Test Host, Stage Host, Pub Host)으로만 표기한다. Script 이름·명령·Runbook은 배포 설계에서 정의한다.

### FR-OPS-001 Release Package 생성

| 항목 | 내용 |
|---|---|
| Requirement | Operator는 개발 PC에서 Release 버전을 지정해 Server System Docker 이미지를 빌드하고, 이미지·배포 구성 파일·무결성 확인 값을 묶은 Release Package를 Release마다 한 번 만들 수 있어야 한다. 대상 Host Platform이 개발 PC와 다르면 대상 Platform용 이미지를 만든다. |
| Actor | Operator |
| Preconditions | 개발 PC에 Docker 설치(ENV-01), Source 버전 확정, 회귀 테스트 통과 |
| Trigger | Operator가 패키지 생성을 실행한다. |
| Expected Behavior | Source 상태·버전 확인 → 빌드 → 패키지·무결성 값 생성 → 위치·버전 보고 |
| Failure / Exception | 빌드 실패·Disk 부족 → 원인 출력 후 중단, 불완전한 패키지를 남기지 않음. |
| Related Use Cases | UC-OPS-001 |
| Related Scenarios | SCN-COM-OPS-001, SCN-ERR-OPS-001, SCN-ERR-OPS-012 |
| Priority | Must |
| Source | SRC-07, SRC-14, TC-03, TC-06, CAP-08 |
| Basis | 확정 |

**Acceptance Criteria**
- AC-1 : 한 번의 실행으로 지정 버전의 Release Package와 무결성 확인 값이 만들어진다.
- AC-2 : 빌드를 실패시키면 해당 버전 패키지가 남지 않는다.
- AC-3 : 같은 Release Package를 env.test·env.pub 대상 모두에 사용할 수 있다 (환경별 재빌드 없음).

### FR-OPS-002 같은 버전 패키지 거부

| 항목 | 내용 |
|---|---|
| Requirement | 이미 존재하는 버전으로 Release Package를 만들려 하면 중단하고 새 버전을 쓰도록 안내해야 한다 (같은 Tag 재사용 금지). |
| Actor | Operator |
| Preconditions | 같은 버전 패키지 존재 |
| Trigger | 패키지 생성 실행 |
| Expected Behavior | 중단, 기존 패키지 유지 |
| Failure / Exception | - |
| Related Use Cases | UC-OPS-001 |
| Related Scenarios | SCN-ERR-OPS-002 |
| Priority | Must |
| Source | UC-OPS-001 E2 |
| Basis | 확정 |

**Acceptance Criteria**
- AC-1 : 같은 버전으로 두 번째 생성을 실행하면 중단되고 기존 패키지 내용이 바뀌지 않는다.

### FR-OPS-003 Server System 배포

| 항목 | 내용 |
|---|---|
| Requirement | Operator는 개발 PC에서 대상 환경(env.test / env.stage / env.pub)과 Release 버전을 지정해, ssh로 Script를 실행하고 scp로 Release Package를 대상 Host에 복사한 뒤, 무결성을 다시 확인하고 이미지를 적재하여 Docker Compose로 Container를 만들고 시작할 수 있어야 한다. 현재 운영 버전은 이전 버전으로 기록된다. |
| Actor | Operator |
| Preconditions | Release Package 존재, 대상 환경 설정 준비, ssh 접속 가능, Host에 Docker·Docker Compose 설치 |
| Trigger | Operator가 배포를 실행한다. |
| Expected Behavior | 대상·무결성 확인 표시 → 복사 → Host 무결성 확인·이미지 적재 → 이전 버전 기록 → Operator 진행 확인 → Container 생성·시작(필요한 Database 변경 포함) → Health Check 대기 → 배포 기록 |
| Failure / Exception | ssh 접속 실패·복사 중단·무결성 불일치·Host 저장 공간 부족 → 중단, 서비스 영향 없음. Container 기동 실패·Health Check 시간 초과 → 실패 보고, 되돌리기(FR-OPS-006). Operator가 확인 지점에서 중단 → Container 변경 없음. 배포 중 User 요청은 일시적 오류로 처리 (중단 허용 시간 TBD, NFR-AVAIL-002). |
| Related Use Cases | UC-OPS-002 |
| Related Scenarios | SCN-COM-OPS-002, SCN-ERR-OPS-003, SCN-ERR-OPS-004, SCN-ERR-OPS-005, SCN-ERR-OPS-012, SCN-ERR-SYSTEM-003 |
| Priority | Must |
| Source | SRC-08, SRC-15, SRC-16, TC-04, TC-06, IN-09, IN-10 |
| Basis | 확정 (Host Compose v1 호환은 WA-04) |

**Acceptance Criteria**
- AC-1 : env.test를 지정한 한 번의 실행으로 Test Host에 새 버전 Container가 기동되고 Health Check가 정상이 된다.
- AC-2 : 무결성 값이 다른 패키지로 실행하면 Container가 바뀌기 전에 중단된다.
- AC-3 : 배포 후 기존 User 데이터(Postgres)가 유지된다.
- AC-4 : 배포 후 현재 버전·이전 버전·배포 기록을 확인할 수 있다.

### FR-OPS-004 배포 순서 확인 (Test Host 확인 기록)

| 항목 | 내용 |
|---|---|
| Requirement | Pub Host·Stage Host 배포는 같은 Release Package(무결성 값 일치)가 Test Host 확인(FR-OPS-008)을 통과한 기록이 있을 때만 진행되어야 하며, 같은 버전이 이미 운영 중이면 중단해야 한다. |
| Actor | Operator |
| Preconditions | Pub·Stage 배포 요청 |
| Trigger | 배포 실행 |
| Expected Behavior | 확인 기록 일치 시 진행 |
| Failure / Exception | 기록 없음·불일치·같은 버전 운영 중 → 중단, 서비스 영향 없음 |
| Related Use Cases | UC-OPS-002 |
| Related Scenarios | SCN-ERR-OPS-006, SCN-COM-OPS-002 |
| Priority | Must |
| Source | UC-OPS-002 Preconditions, E4, AGENTS.md 릴리즈 순서 |
| Basis | 확정 |

**Acceptance Criteria**
- AC-1 : Test Host 확인을 통과하지 않은 버전으로 env.pub 배포를 실행하면 중단된다.
- AC-2 : Test Host 확인을 통과한 같은 패키지는 env.pub 배포가 진행된다.

### FR-OPS-005 최초 배포 준비

| 항목 | 내용 |
|---|---|
| Requirement | 대상 Host에 처음 설치할 때 Operator는 Host 사전 점검(Docker·Docker Compose 버전, 저장 공간, 외부 통신), 배포 디렉터리 준비, 환경 설정과 Secret 배치를 수행할 수 있어야 한다. |
| Actor | Operator |
| Preconditions | 대상 Host 최초 배포 |
| Trigger | 최초 배포 실행 |
| Expected Behavior | 점검 결과 보고 → 준비 → FR-OPS-003 진행 |
| Failure / Exception | 점검 실패 → 중단, 원인 보고 |
| Related Use Cases | UC-OPS-002 |
| Related Scenarios | SCN-COM-OPS-002, SCN-ERR-OPS-007 |
| Priority | Must |
| Source | UC-OPS-002 A1 |
| Basis | 가정 기반 (WA-17 Pub Host 구성, WA-18 Outbound 통신) |

**Acceptance Criteria**
- AC-1 : 빈 Test Host에서 최초 배포를 실행하면 사전 점검 결과가 보고되고 배포가 완료된다.
- AC-2 : Secret 값은 env.*.local 파일로만 배치되고 패키지·Log에 포함되지 않는다 (NFR-SEC-008).

### FR-OPS-006 Deployment Rollback

| 항목 | 내용 |
|---|---|
| Requirement | Operator는 대상 환경을 지정해 직전 정상 버전으로 Container를 되돌릴 수 있어야 하며, 되돌리기 결과와 기록이 남아야 한다. |
| Actor | Operator |
| Preconditions | Host에 이전 버전 기록과 이미지 존재 |
| Trigger | 배포 후 확인 실패, Health Check 시간 초과, 운영 중 결함 발견 |
| Expected Behavior | 이전 버전 표시 → Operator 확인 → Container 교체 → Health Check 대기 → 확인(FR-OPS-008) → 기록 |
| Failure / Exception | 이전 버전 없음 → 중단. 이전 버전과 호환되지 않는 Database 변경 → 중단 (조치 방식 TBD, 배포·운영 설계). 이전 버전 기동 실패 → 장애 대응 절차 (TBD). 취소 → 현재 상태 유지. |
| Related Use Cases | UC-OPS-003 |
| Related Scenarios | SCN-COM-OPS-003, SCN-ERR-OPS-005, SCN-ERR-OPS-008, SCN-ERR-OPS-009 |
| Priority | Must |
| Source | CAP-08 |
| Basis | 확정 |

**Acceptance Criteria**
- AC-1 : 새 버전 배포 후 되돌리기를 실행하면 이전 버전 Container가 기동되고 동작 버전이 이전 버전으로 확인된다.
- AC-2 : 되돌린 후 User 데이터가 유지된다.
- AC-3 : 이전 버전이 없는 Host에서 실행하면 Container를 바꾸지 않고 중단된다.

### FR-OPS-007 동시 배포·되돌리기 방지

| 항목 | 내용 |
|---|---|
| Requirement | 같은 대상 Host에 배포·되돌리기가 동시에 실행되면 먼저 시작한 작업만 진행하고 나중 작업은 중단해야 한다. |
| Actor | Operator |
| Preconditions | 같은 Host에 작업 진행 중 |
| Trigger | 두 번째 작업 실행 |
| Expected Behavior | 두 번째 작업 중단·안내 |
| Failure / Exception | 잠금 방식은 배포 설계 |
| Related Use Cases | UC-OPS-002, UC-OPS-003 |
| Related Scenarios | SCN-ERR-OPS-010 |
| Priority | Should |
| Source | UC-OPS-002, UC-OPS-003 |
| Basis | 확정 |

**Acceptance Criteria**
- AC-1 : 배포 진행 중 같은 Host로 되돌리기를 실행하면 되돌리기가 중단되고 진행 중 배포는 계속된다.

### FR-OPS-008 Service Health Verification

| 항목 | 내용 |
|---|---|
| Requirement | Operator는 대상 환경을 지정해 Container·Health 상태, 동작 버전과 배포 기록 일치, 대표 기능(Pub Host는 데이터 변경 없는 조회 위주), 외부 연동(AI Food Recognition Service, SNS Identity Provider, Email 시스템) 연결 가능 여부, 최근 Log 오류를 확인하고 항목별 결과를 받을 수 있어야 한다. Test Host에서 모든 항목이 통과하면 확인 기록을 남긴다. |
| Actor | Operator |
| Preconditions | 대상 Host에 Server System 배포됨 |
| Trigger | 배포·되돌리기 완료 후, 또는 정기 점검 |
| Expected Behavior | 항목별 확인 → 결과 보고 → (Test Host 통과 시) 확인 기록. 정기 점검은 기록 없이 결과만 보고. |
| Failure / Exception | 항목 실패 → 실패 항목 보고, 확인 기록 없음. 외부 연동 실패 → 원인 구분 기준은 운영 설계 (WA-18). Host 접속 실패 → 확인 불가 보고. 외부 연동 확인 방법·비용 영향 TBD. |
| Related Use Cases | UC-OPS-004 |
| Related Scenarios | SCN-COM-OPS-004, SCN-ERR-OPS-003, SCN-ERR-OPS-005, SCN-ERR-OPS-007 |
| Priority | Must |
| Source | CAP-08, IN-10 |
| Basis | 가정 기반 (WA-18) |

**Acceptance Criteria**
- AC-1 : 정상 배포 후 확인을 실행하면 모든 항목이 통과로 보고되고 Test Host에서는 확인 기록이 생긴다.
- AC-2 : Container 하나를 멈춘 상태에서 확인하면 해당 항목이 실패로 보고되고 확인 기록이 생기지 않는다.
- AC-3 : 동작 버전이 배포 기록과 다르면 실패로 보고된다.

### FR-OPS-009 Mobile App 내부 테스트 배포

| 항목 | 내용 |
|---|---|
| Requirement | Operator는 연결할 Server System 환경을 정해 S1 App의 Android·iOS 빌드를 만들고 서명하여 Google Play Console 내부 테스트 트랙과 TestFlight에 올려 내부 테스터가 설치할 수 있게 해야 한다. 정식 스토어 출시는 범위 밖이다. |
| Actor | Operator, App Distribution Platform |
| Preconditions | 연결 대상 Server System 동작 중, Android 서명 정보·iOS 빌드 환경(macOS) 준비, 개발자 계정 준비(사용자) |
| Trigger | 새 S1 App 버전 내부 배포 시작 |
| Expected Behavior | 빌드·서명 → 업로드 → Platform 처리 → 테스터 안내 |
| Failure / Exception | 빌드·서명 실패 → 수정 후 재빌드. Platform 거절 → 수정 후 새 빌드 번호로 재업로드. 플랫폼별 개별 재시도. 요구 Server 버전 없음 → Server System 먼저 배포. |
| Related Use Cases | UC-OPS-005 |
| Related Scenarios | SCN-COM-OPS-005, SCN-MOBILE-OPS-001, SCN-ERR-OPS-011 |
| Priority | Must |
| Source | product-definition.md 6절 (App Store) |
| Basis | 가정 기반 (WA-10) |

**Acceptance Criteria**
- AC-1 : 내부 테스터가 Google Play 내부 테스트 트랙에서 S1 App을 설치할 수 있다.
- AC-2 : 내부 테스터가 TestFlight에서 S1 App을 설치할 수 있다.
- AC-3 : 설치한 App이 지정한 Server System 환경에 연결된다.

---

## 9. Common (COM)

### FR-COM-001 통신 오류 처리

| 항목 | 내용 |
|---|---|
| Requirement | Network 단절, 응답 시간 초과, 연결 끊김, Meal Photo 업로드 중단 시 S1 App은 오류와 재시도 방법을 안내하고 User 수동 재시도를 제공해야 한다. Offline 저장·자동 전송 Queue는 제공하지 않는다. 입력 중인 화면 내용과 확정한 Meal Photo는 App 실행 중 유지되어 다시 입력·촬영하지 않고 재시도할 수 있어야 한다. |
| Actor | User, S1 App |
| Preconditions | - |
| Trigger | 통신 실패 |
| Expected Behavior | 요청 전 단절 → Server 데이터 변경 없음. 결과 불명 → "결과를 확인하지 못함" 안내, 같은 요청으로 재시도 시 결과 1회 반영 (NFR-REL-001). 업로드 중단 → Food Recognition 미시작, Recognition Limit 변화 없음. |
| Failure / Exception | 조회 요청 자동 재시도 Count·Interval TBD |
| Related Use Cases | UC-AUTH-001 ~ 005, UC-USER-001 ~ 002, UC-MEAL-001 ~ 004, UC-INTAKE-001 ~ 002 (CR-03) |
| Related Scenarios | SCN-ERR-NETWORK-001, SCN-ERR-NETWORK-002, SCN-ERR-NETWORK-003 |
| Priority | Must |
| Source | CR-03 |
| Basis | 가정 기반 (WA-05) |

**Acceptance Criteria**
- AC-1 : 비행기 모드에서 Meal Record 저장을 시도하면 오류 안내와 재시도 수단이 표시되고 Server 데이터가 바뀌지 않는다.
- AC-2 : 업로드 중 Network를 끊었다가 복구하면 다시 촬영하지 않고 재전송할 수 있다.
- AC-3 : App을 다시 실행했을 때 Offline으로 저장된 기록이 자동 전송되지 않는다 (Offline 저장 없음).

### FR-COM-002 Server System 오류 처리

| 항목 | 내용 |
|---|---|
| Requirement | Server System 내부 오류 또는 Database·저장소 장애 시, 해당 요청의 변경은 모두 반영하지 않고, S1 App은 내부 오류 상세 없이 일시적 오류와 재시도를 안내해야 한다. |
| Actor | Server System, S1 App |
| Preconditions | - |
| Trigger | 예상하지 못한 처리 오류, Postgres 연결 불가, 저장 공간 부족 |
| Expected Behavior | 변경 미반영(NFR-REL-004), 오류 기록(NFR-OBS-002), 일시적 오류 응답 |
| Failure / Exception | 정리되지 않은 Meal Photo는 정리 대상으로 기록 |
| Related Use Cases | 모든 User Use Case (CR-03), UC-MEAL-001 E7, UC-USER-002 E2 |
| Related Scenarios | SCN-ERR-SYSTEM-001, SCN-ERR-SYSTEM-002 |
| Priority | Must |
| Source | CR-03 |
| Basis | 확정 |

**Acceptance Criteria**
- AC-1 : Database 연결을 끊은 상태에서 Meal Record 저장을 요청하면 Meal Record와 Meal Photo가 남지 않고 일시적 오류가 안내된다.
- AC-2 : 오류 응답에 Stack 정보·내부 경로·Secret이 포함되지 않는다.

### FR-COM-003 App·Server 버전 비호환 처리

| 항목 | 내용 |
|---|---|
| Requirement | Server System은 지원하지 않는 S1 App 버전 또는 요청 형식을 식별해 처리를 거부해야 하며, S1 App은 업데이트가 필요함을 안내해야 한다. |
| Actor | Server System, S1 App, User |
| Preconditions | 지원 범위 밖 App 버전 |
| Trigger | App 실행·요청 |
| Expected Behavior | 거부, 업데이트 안내, 데이터 변경 없음 |
| Failure / Exception | 강제 업데이트 정책·최소 지원 버전 관리 방식·문구 TBD (배포 설계 client-distribution) |
| Related Use Cases | UC-OPS-005, UC-AUTH-010 |
| Related Scenarios | SCN-ERR-SYSTEM-004, SCN-MOBILE-AUTH-003 |
| Priority | Must |
| Source | UC-OPS-005 E3 |
| Basis | 확정 (정책 TBD) |

**Acceptance Criteria**
- AC-1 : 최소 지원 버전보다 낮은 App 버전으로 요청하면 처리되지 않고 업데이트 안내가 표시된다.
- AC-2 : 지원 범위 안의 App 버전은 정상 처리된다.

---

## 10. External Integration (요약)

| External System | 관련 FR | 요구 사항 요약 |
|---|---|---|
| AI Food Recognition Service | FR-MEAL-005, 007 ~ 012, 018, 020 (장애 시 대체) | Server System만 호출, Food Item·양·Calorie·Macro 추정, 오류·지연·한도 처리 |
| SNS Identity Provider | FR-AUTH-001 ~ 003, FR-USER-005 | Google·Apple(iOS)·Kakao 인증, 결과 검증, 삭제 시 연결 해제 |
| Email 시스템 | FR-AUTH-006, 007, 010 | 인증·재설정 메일 발송, 발송 실패 처리 |
| App Distribution Platform | FR-OPS-009 | 내부 테스트 배포 |

결제(Payment Provider)는 Out of Scope (D-04)이며 관련 요구사항을 두지 않는다.

---

## 11. Open Issues

| 구분 | 내용 | 참조 |
|---|---|---|
| 작업 가정 적용 (사용자 확인 대기) | Goal 허용 범위 WA-31, 달성 판정 WA-32, 사진·양·텍스트 범위 WA-36, 시간대·Macro 비율 WA-37, 전체 AI 상한 WA-38, Direct Entry WA-39, Food Item 추가·제외 WA-20, 인증 후 자동 로그인 없음 WA-19 | OQ-001, 002, 006 ~ 010 (FR-USER-001, FR-INTAKE-008, 009, 011, FR-MEAL-004, 010, 012, 014, 020, FR-AUTH-006) |
| Open Question | 미래 식사 일시 기록·미래 날짜 조회 허용 (WA-36에 없음) | OQ-007 (FR-MEAL-013, FR-MEAL-014, FR-INTAKE-004) |
| TBD → TASK-00000006 | 약관·동의 항목, 비밀번호 규칙, 로그인 실패 제한, Login Session 기간·갱신, Link 기한·재사용, 재인증, SNS 연결 해제 범위, 재설정 후 기존 Login Session 처리 | FR-AUTH-003 ~ 015, FR-USER-003, 005 |
| TBD → TASK-00000005 | Daily Calorie Goal 이력(과거 날짜 판정), 시간대 변경 시 과거 기록 집계 기준, 미인증 Account 정리, 상태 이름 | FR-USER-001, FR-INTAKE-002, 008, FR-MEAL-013 |
| TBD → TASK-00000007 / 배포 설계 | 재시도 수치, 중복 요청 식별 방식, 임시 Meal Photo 보관 시간, 강제 업데이트 정책, 잠금 방식 | FR-MEAL-004, 016, FR-COM-003, FR-OPS-007 |

상세 : [open-questions.md](open-questions.md)

---

## 변경 이력
| 날짜 | 내용 |
|---|---|
| 2026-12-12 | TASK-00000004 최초 작성 (FR 67개, Status Draft) |
| 2026-12-12 | 재작업: WA-31 ~ WA-40 반영 — FR-USER-001, FR-MEAL-001·004·007·008·011·012·014, FR-INTAKE-008·009·011, FR-AUTH-006 TBD 해소, FR-MEAL-020 Direct Entry 추가 (FR 68개) |
