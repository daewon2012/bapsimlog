# 밥심로그 Use Case 개요

- 작성 : TASK-00000002 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/use-cases.md`
- 입력 : `PLAN/reference/`(product-definition, scope, actors-and-capabilities, source-requirements, constraints, decisions), `PLAN/reference/research/market-findings.md`
- 범위 : **S1 Camera-first Minimal App Variant(Android·iOS) + Server System** (D-02). 결제 기능은 제외 (D-04, OUT-09).
- 기준 우선순위 : 사용자 결정(D-xx) > `PLAN/Require.md`(SRC-xx) > 작업 가정(WA-xx). WA를 근거로 쓴 부분은 WA ID를 표시한다. WA 답변이 바뀌면 해당 Use Case를 수정한다.
- 용어 : `GLOSSARY.md` 공식 용어를 사용한다.

---

## 1. Actor

### 1.1 식별된 Actor
| ID | Actor | 구분 | 목표 | 근거 |
|---|---|---|---|---|
| ACT-01 | **User** | Primary (사람) | 로그인하여 Meal Photo로 식사를 기록하고, Daily Intake와 Monthly Eating Habit을 확인하여 식생활을 관리한다. 자신의 Account와 Daily Calorie Goal을 관리한다. | SRC-01, SRC-04, SRC-05, SRC-12, WA-11, WA-13 |
| ACT-02 | **Operator** | Primary (사람) | Server System을 빌드·배포·되돌리고 운영 상태를 확인한다. Mobile App 내부 테스트 배포를 수행한다. | SRC-14 ~ SRC-16, WA-06, WA-10 |
| ACT-03 | **AI Food Recognition Service** | Secondary (외부 시스템) | Meal Photo 또는 Manual Entry 텍스트로부터 Food Item·양·Calorie·Macro를 추정한다. 제공자는 Architecture 단계에서 결정 (WA-09). | SRC-04, D-03, WA-08, WA-09 |
| ACT-04 | **SNS Identity Provider** | Secondary (외부 시스템) | SNS Login 인증을 수행한다. 대상: Google, Apple(Sign in with Apple), Kakao (WA-02). | SRC-12, WA-02, RC-08 |
| ACT-05 | **Email 시스템** | Secondary (외부 시스템) | Email Login 관련 메일(Email 인증, 비밀번호 재설정)을 발송한다. 발송 서비스는 TBD. | SRC-12, product-definition.md 6절 |
| ACT-06 | **App Distribution Platform** (Google Play Console 내부 테스트 트랙 / TestFlight) | Secondary (외부 시스템) | Mobile App 내부 테스트 빌드를 테스터에게 배포한다 (WA-10). | WA-10, product-definition.md 6절 |

- Server System은 Use Case의 "시스템"(처리 주체)이며 Actor가 아니다. Test Host·Stage Host·Pub Host는 배포 대상이며 Actor가 아니다.

### 1.2 채택하지 않은 Actor 후보
| 후보 | 사유 | 근거 |
|---|---|---|
| Guest (비로그인 사용자) | 비로그인 사용·Offline 기록을 제공하지 않는다. 모든 기능은 로그인 후 사용 | WA-05 |
| Administrator | 관리자 Web을 제공하지 않는다. 운영 작업은 Operator가 Script·DB로 수행 | WA-06, OUT-11 |
| Scheduler (System Time) | 정기 실행(Batch) 업무 목표가 식별되지 않았다. Daily Intake·Monthly Eating Habit 집계 시점(조회 시 계산 / 사전 집계)은 Architecture 단계에서 판단 | actors-and-capabilities.md 1절 |
| Payment Provider | 결제는 Out of Scope | D-04 |

### 1.3 Actor 관계
```mermaid
flowchart LR
    U["User"]
    OP["Operator"]
    subgraph SYS["밥심로그 (S1 App + Server System)"]
        AUTH["AUTH<br/>로그인·가입·로그아웃"]
        USER["USER<br/>목표 Calorie·계정 삭제"]
        MEAL["MEAL<br/>식사 기록"]
        INTAKE["INTAKE<br/>하루·한 달 현황"]
        OPS["OPS<br/>배포·운영"]
    end
    AI["AI Food Recognition Service"]
    IDP["SNS Identity Provider<br/>(Google·Apple·Kakao, WA-02)"]
    MAIL["Email 시스템"]
    DIST["App Distribution Platform"]
    U --> AUTH
    U --> USER
    U --> MEAL
    U --> INTAKE
    OP --> OPS
    AUTH --> IDP
    AUTH --> MAIL
    USER --> IDP
    MEAL --> AI
    OPS --> DIST
```

---

## 2. Use Case 목록
| Use Case ID | Use Case Name | Actor | Goal | 문서 |
|---|---|---|---|---|
| UC-AUTH-001 | SNS Login | User (SNS Identity Provider) | SNS 계정으로 Account에 로그인한다(첫 로그인 시 Account 생성). | [UC-AUTH.md](UC-AUTH.md) |
| UC-AUTH-002 | Email Sign Up | User (Email 시스템) | Email 주소로 새 Account를 만든다. | [UC-AUTH.md](UC-AUTH.md) |
| UC-AUTH-003 | Email Login | User | Email Login으로 기존 Account에 로그인한다. | [UC-AUTH.md](UC-AUTH.md) |
| UC-AUTH-004 | Email Password Reset | User (Email 시스템) | 잊어버린 Email Login 비밀번호를 다시 설정한다. | [UC-AUTH.md](UC-AUTH.md) |
| UC-AUTH-005 | Logout | User | 현재 기기에서 로그인 상태를 끝낸다. | [UC-AUTH.md](UC-AUTH.md) |
| UC-AUTH-010 | Authentication Check (공통) | User | 로그인이 필요한 기능을 유효한 로그인 상태로만 사용한다. | [UC-AUTH.md](UC-AUTH.md) |
| UC-USER-001 | Daily Calorie Goal Setting | User | 자신의 하루 목표 Calorie를 정한다. | [UC-USER.md](UC-USER.md) |
| UC-USER-002 | Account Deletion | User (SNS Identity Provider) | Account와 모든 식사 데이터를 삭제한다. | [UC-USER.md](UC-USER.md) |
| UC-MEAL-001 | Meal Recording | User (AI Food Recognition Service) | 먹은 식사를 Meal Photo(또는 Manual Entry)로 Calorie·Macro와 함께 기록한다. | [UC-MEAL.md](UC-MEAL.md) |
| UC-MEAL-002 | Meal Record Detail View | User | 저장된 Meal Record의 사진·Food Item·Calorie·Macro를 확인한다. | [UC-MEAL.md](UC-MEAL.md) |
| UC-MEAL-003 | Meal Record Correction | User (AI Food Recognition Service) | 저장된 Meal Record의 Food Item·양·식사 일시를 바로잡는다. | [UC-MEAL.md](UC-MEAL.md) |
| UC-MEAL-004 | Meal Record Deletion | User | 잘못 기록한 Meal Record를 없앤다. | [UC-MEAL.md](UC-MEAL.md) |
| UC-INTAKE-001 | Daily Intake Review | User | 하루 동안 먹은 Calorie·Macro를 Daily Calorie Goal과 비교해 확인한다. | [UC-INTAKE.md](UC-INTAKE.md) |
| UC-INTAKE-002 | Monthly Eating Habit Review | User | 한 달 동안의 식생활 습관을 확인한다. | [UC-INTAKE.md](UC-INTAKE.md) |
| UC-OPS-001 | Release Package Build | Operator | 배포할 Server System 릴리즈 패키지를 만든다. | [UC-OPS.md](UC-OPS.md) |
| UC-OPS-002 | Server System Deployment | Operator | 릴리즈를 대상 Host(Test·Stage·Pub)에 설치·기동한다. | [UC-OPS.md](UC-OPS.md) |
| UC-OPS-003 | Deployment Rollback | Operator | 문제가 있는 릴리즈를 이전 릴리즈로 되돌린다. | [UC-OPS.md](UC-OPS.md) |
| UC-OPS-004 | Service Health Verification | Operator | 배포 후·운영 중 Server System이 정상 동작하는지 확인한다. | [UC-OPS.md](UC-OPS.md) |
| UC-OPS-005 | Mobile App Internal Test Distribution | Operator (App Distribution Platform) | S1 App 빌드를 내부 테스터에게 배포한다. | [UC-OPS.md](UC-OPS.md) |

| Domain | Use Case 수 |
|---|---|
| AUTH | 6 (공통 1 포함) |
| USER | 2 |
| MEAL | 4 |
| INTAKE | 2 |
| OPS | 5 |
| 합계 | 19 |

### 2.1 핵심 흐름 (Use Case 연결)
```mermaid
flowchart TB
    A["UC-AUTH-001 SNS Login<br/>UC-AUTH-002/003 Email 가입·로그인"] --> B["UC-INTAKE-001<br/>Daily Intake Review (홈)"]
    B --> C["UC-MEAL-001<br/>Meal Recording"]
    C --> B
    B --> D["UC-MEAL-002<br/>Meal Record Detail View"]
    D --> E["UC-MEAL-003 Correction"]
    D --> F["UC-MEAL-004 Deletion"]
    B --> G["UC-INTAKE-002<br/>Monthly Eating Habit Review"]
    G --> B
    B --> H["UC-USER-001 Daily Calorie Goal Setting"]
```

- S1 Camera-first Minimal Style에서 홈(Daily Intake)의 핵심 동작은 촬영이다. 화면 구성은 Screen Definition 단계에서 정의한다.

---

## 3. 공통 규칙
| ID | 규칙 | 적용 | 근거 |
|---|---|---|---|
| CR-01 | User Use Case는 모두 UC-AUTH-010의 인증 조건을 만족해야 시작된다. (AUTH-001~004 제외) | USER, MEAL, INTAKE | WA-05 |
| CR-02 | User는 자신의 Account에 속한 데이터(Meal Record, Meal Photo, Daily Calorie Goal)만 조회·변경할 수 있다. | USER, MEAL, INTAKE | A-04 |
| CR-03 | Network 단절·Server System 응답 없음 시 System은 오류를 안내하고 재시도를 제공한다. Offline 저장은 하지 않으며 데이터는 변경되지 않는다. | 모든 User Use Case | WA-05 |
| CR-04 | Calorie 단위는 kcal, Macro(탄수화물·단백질·지방) 단위는 g이다. Recognition Result와 그 값은 추정값임을 표시한다. 단, Direct Entry(WA-39)로 입력한 값은 추정값으로 표시하지 않고 User 입력값으로 구분한다. | MEAL, INTAKE | D-03, RC-09, WA-39 |
| CR-05 | 하루(날짜)의 경계는 User 기기 시간대의 0시 기준으로 잠정한다. 확인 필요: Q-21 → 작업 가정 WA-22 적용 | MEAL, INTAKE | 확인 필요 |
| CR-06 | 화면 문구는 한국어로 제공한다. | 모든 User Use Case | WA-12 |
| CR-07 | Android·iOS는 같은 업무 목표와 흐름을 제공한다. 차이는 Alternative Flow - Android / iOS로 기록한다. | 모든 User Use Case | A-03 |

---

## 4. 검토 (지침서 11절)

### Actor Coverage
| Actor | 주요 업무 | Use Case |
|---|---|---|
| User | 로그인·가입·로그아웃 | UC-AUTH-001 ~ 005, 010 |
| User | 식사 기록·확인·수정·삭제 | UC-MEAL-001 ~ 004 |
| User | 하루·한 달 현황 확인 | UC-INTAKE-001, 002 |
| User | 목표 Calorie·Account 관리 | UC-USER-001, 002 |
| Operator | 빌드·배포·되돌리기·확인, App 내부 배포 | UC-OPS-001 ~ 005 |
| AI Food Recognition Service | 인식·추정 | UC-MEAL-001, 003 |
| SNS Identity Provider | 인증, 연결 해제 | UC-AUTH-001, UC-USER-002 |
| Email 시스템 | 메일 발송 | UC-AUTH-002, 004 |
| App Distribution Platform | 내부 테스트 배포 | UC-OPS-005 |

### Goal Coverage (Core Capability 대응)
| Capability | Use Case |
|---|---|
| CAP-01 사용자 인증 | UC-AUTH-001 ~ 005, 010 |
| CAP-02 음식 사진 촬영·등록 | UC-MEAL-001 |
| CAP-03 AI 음식 인식·Calorie 자동 계산 (Macro 포함, D-03) | UC-MEAL-001, UC-MEAL-003 |
| CAP-04 식사 기록 관리 | UC-MEAL-001 ~ 004 |
| CAP-05 하루 섭취 Calorie 관리 | UC-INTAKE-001, UC-USER-001 |
| CAP-06 한 달 식생활 습관 확인 | UC-INTAKE-002 |
| CAP-07 Style별 App 제공 (S1) | 기능 Use Case가 아니라 제약(BC-01, RC-11). 모든 User Use Case는 S1 App Variant에서 수행 |
| CAP-08 Server 배포·운영 | UC-OPS-001 ~ 004 |

### Requirement Coverage
Requirement ID(REQ-xx)는 요구사항 정의(TASK-00000004)에서 부여한다. 현재는 원문 요구사항(SRC)·요구사항 후보(RC)·기능 후보(F)와 연결한다.

| 출처 | Use Case |
|---|---|
| SRC-01 | UC-MEAL-001, UC-INTAKE-001 |
| SRC-04 | UC-MEAL-001 |
| SRC-05 | UC-INTAKE-002 |
| SRC-12 | UC-AUTH-001 ~ 004 |
| SRC-14 / SRC-15 / SRC-16 | UC-OPS-001 / UC-OPS-002 / UC-OPS-002 |
| SRC-02, SRC-03, SRC-11 (Style) | 제약 — 모든 User Use Case (S1) |
| SRC-06 ~ SRC-10, SRC-13 | 기술 제약 — Use Case 대상 아님 (요구사항 Non-Functional·Architecture에서 다룸) |
| RC-01 | UC-MEAL-001 (촬영 확정, 앨범 선택은 Q-20) |
| RC-02, RC-03, RC-04, RC-09 | UC-MEAL-001 |
| RC-05 | UC-INTAKE-001 |
| RC-06 | UC-INTAKE-002 |
| RC-07 | UC-USER-002 |
| RC-08 | UC-AUTH-001 |
| RC-10, RC-12 | Non-Functional — UC-MEAL-001에 TBD로 연결 |
| RC-11 | 제약 |
| F-01 ~ F-13 | F-01: AUTH-001 / F-02: AUTH-002·003·004 / F-03: AUTH-005 / F-04~F-08: MEAL-001 / F-09: MEAL-002·004 / F-10: INTAKE-001 / F-11: INTAKE-002 / F-12: OPS-001 / F-13: OPS-002 |

### Duplication
- 사진 기록과 Manual Entry는 같은 목표(식사 기록)이므로 UC-MEAL-001 하나에 Alternative Flow로 둔다.
- 저장 전 Recognition Result 수정은 UC-MEAL-001의 Alternative Flow, 저장 후 수정은 UC-MEAL-003으로 분리한다 (시작 조건·결과가 다름: 새 Meal Record 생성 vs 기존 Meal Record 변경).
- SNS Login은 첫 로그인 시 Account를 만들므로 별도 "SNS Sign Up" Use Case를 두지 않는다.
- 날짜별 Meal Record 목록은 UC-INTAKE-001에 포함하고 별도 목록 Use Case를 두지 않는다.

### Boundary
- 각 Use Case는 하나의 목표만 가진다. Daily Calorie Goal 설정은 Daily Intake 확인과 분리했다 (목표 변경 vs 조회).

### Exception Coverage
| 예외 종류 | 대표 Use Case / Flow |
|---|---|
| 인증 실패 | UC-AUTH-001 E1, UC-AUTH-003 E1, UC-AUTH-010 E1 |
| 권한 부족 (타인 데이터, OS 권한) | UC-MEAL-002 E2, UC-MEAL-001 E1(카메라 권한) |
| 대상 없음 | UC-MEAL-002 E1, UC-AUTH-004 E1 |
| 중복 데이터 | UC-AUTH-002 E1, UC-AUTH-001 E4 |
| 잘못된 입력 | UC-AUTH-002 E2, UC-USER-001 E1, UC-MEAL-001 E6 |
| 상태 충돌 | UC-MEAL-003 E2, UC-OPS-002 E4 |
| 외부 시스템 오류 | UC-MEAL-001 E3, UC-AUTH-001 E2, UC-AUTH-002 E3 |
| 통신 오류 | CR-03, UC-MEAL-001 E4 |
| 저장 실패 | UC-MEAL-001 E7, UC-USER-002 E2 |
| 사용량 제한 | UC-MEAL-001 E5 (WA-14) |

---

## 5. 사용한 결정·작업 가정
| ID | 사용 위치 |
|---|---|
| D-02 | 범위 (S1 App + Server System) |
| D-03 | UC-MEAL-001 ~ 003, UC-INTAKE-001, 002 (Macro) |
| D-04 | 결제 Use Case 없음 |
| WA-02 | UC-AUTH-001 (Google·Apple·Kakao) |
| WA-05 | CR-01, CR-03, Guest 제외 |
| WA-06 | Administrator 제외 |
| WA-07 | UC-INTAKE-002 |
| WA-08 | UC-MEAL-001 (결과 수정, Manual Entry), UC-MEAL-003 |
| WA-09 | UC-MEAL-001 (외부 AI 결과 사용) |
| WA-10 | UC-OPS-005 |
| WA-11 | UC-USER-001, UC-INTAKE-001 |
| WA-12 | CR-06 |
| WA-13 | UC-USER-002 |
| WA-14 | UC-MEAL-001 E5, UC-MEAL-003 |
| WA-15 | Server System 처리는 App Variant와 무관하게 기술 |
| WA-16 | UC-MEAL-001, UC-MEAL-004, UC-USER-002 (Meal Photo 보관) |
| WA-17, WA-18 | UC-OPS-002 (Pub Host·Outbound 통신 가정) |

## 6. TBD·확인 필요 (요약)
- Email Login 방식(비밀번호 + Email 인증)과 비밀번호 재설정 → Q-18 → WA-19 (UC-AUTH-002 ~ 004는 잠정 흐름)
- 저장된 Meal Record 수정·삭제 허용 → Q-19 → WA-20 (UC-MEAL-003, 004는 잠정)
- 저장된 사진(앨범) 선택 등록, 과거 식사 일시 지정 → Q-20 → WA-21
- 하루 경계 시간대 → Q-21 → WA-22
- 같은 Email의 SNS·Email Account 연결 정책 → Q-22 → WA-23
- 외부 AI 전송 개인정보 동의 시점·방식 → 보안 정책(TASK-00000006)에서 정의 (RC-12)
- 인식 응답 시간 기준(RC-10), 하루 목표 Calorie 입력 허용 범위 → 요구사항 정의(TASK-00000004)
- 모든 Related APIs·Related Screens → TBD

---

## 변경 이력
| 날짜 | 내용 |
|---|---|
| 2026-12-12 | TASK-00000002 최초 작성 |
| 2026-12-12 | Q-18 ~ Q-22에 대한 작업 가정 WA-19 ~ WA-23(`PLAN/reference/decisions.md`)을 반영. UC-AUTH-001 E4(같은 Email의 다른 로그인 방식)는 별도 Account 생성으로 처리 |
| 2026-12-12 | WA-39 Direct Entry 반영: UC-MEAL-001 A9 추가(E3·E5에서 진입, FR-MEAL-020), E2·E5 Recognition Limit 포함 기준 WA-25 반영, CR-04 예외(Direct Entry 값은 추정값 아님) |
