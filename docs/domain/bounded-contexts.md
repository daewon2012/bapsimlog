# 밥심로그 Bounded Context (2단계)

- 작성 : TASK-00000005 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/domain.md` 7절
- Context 경계는 Architecture 단계(TASK-00000007)에서 Application / Module 구성의 입력이 된다. 이 문서는 Module·배포 단위를 정하지 않는다.
- Server System의 도메인 규칙은 App Variant(S1·S2·S3)와 무관하다 (WA-15, NFR-MAIN-002). App Variant는 어느 Context의 개념도 아니다.

## 1. Context 목록

| ID | Bounded Context | Subdomain | 책임 | 포함 개념 |
|---|---|---|---|---|
| BC-01 | Identity & Account (인증·계정) | SD-06 Generic, SD-05 (시작점) | Account 등록·상태, Login Method, 동의 기록, Email 인증·비밀번호 재설정, Login Session, Account Deletion 시작과 완료, 삭제 기록 | Account, Login Method, Email Credential, Consent, Email Link, Login Session, Account Deletion Record |
| BC-02 | User Profile (사용자 설정) | SD-03 Supporting | Daily Calorie Goal 조회·변경·기본값 복원, 날짜별 적용 이력 | Daily Calorie Goal, Goal Change |
| BC-03 | Meal Recording (식사 기록) | SD-01 Core, SD-07 (변환 계층), SD-05 (식사 데이터 삭제) | 식사 기록 진행, Meal Photo, Food Recognition 요청·결과 정규화, Recognition Result 수정·재계산, Meal Record 저장·수정·삭제, Direct Entry, 임시·삭제 Meal Photo 정리 | Meal Recording Draft, Meal Photo, Recognition Result, Food Item, Meal Record, Nutrition, Meal DateTime |
| BC-04 | Recognition Quota (AI 사용량) | SD-04 Supporting | User별 하루 Recognition Limit, 전체 하루 AI 호출 상한, 사용 수 포함 판정 | Daily Recognition Usage, Recognition Limit, Daily AI Call Usage, Daily AI Call Cap |
| BC-05 | Intake Analysis (섭취 분석) | SD-02 Core | Daily Intake 계산, Goal 대비 판정, Monthly Eating Habit 계산 | Daily Intake, Goal Comparison, Monthly Eating Habit, Goal Achievement Day, Macro Ratio, Meal Time Slot |
| BC-06 | Release Operations (배포·운영) | SD-08 Generic | Release Package, Test Host 확인 기록, Host별 배포·되돌리기 실행 | Release Package, Verification Record, Deployment Run, Host Role |

데이터 정리 작업(Cleanup Task)은 SD-05의 공통 개념으로, 실패한 삭제를 남기는 각 Context(BC-01 SNS 연결 해제, BC-03 Meal Photo 정리)가 자기 것을 소유한다 ([domain-model.md](domain-model.md) 2.10).

## 2. Context Map

```mermaid
flowchart TB
    subgraph EXT["외부 시스템"]
        IDP["SNS Identity Provider<br/>(Google·Apple·Kakao)"]
        MAIL["Email 시스템"]
        AI["AI Food Recognition Service"]
        ADP["App Distribution Platform"]
    end
    BC01["BC-01 Identity & Account"]
    BC02["BC-02 User Profile"]
    BC03["BC-03 Meal Recording"]
    BC04["BC-04 Recognition Quota"]
    BC05["BC-05 Intake Analysis"]
    BC06["BC-06 Release Operations"]
    SK[["Shared Kernel<br/>Account ID · Nutrition(Calorie·Macro) · User Time Zone"]]

    IDP -->|"인증 결과 (ACL)"| BC01
    BC01 -->|"메일 발송 요청"| MAIL
    BC01 -->|"Account ID (Upstream / OHS)"| BC02
    BC01 -->|"Account ID (Upstream / OHS)"| BC03
    BC01 -->|"Account ID (Upstream / OHS)"| BC04
    BC01 -.->|"AccountRegistered"| BC02
    BC01 -.->|"AccountDeletionRequested"| BC02
    BC01 -.->|"AccountDeletionRequested"| BC03
    BC01 -.->|"AccountDeletionRequested"| BC04
    BC03 -->|"인식 허용 확인·사용 반영 (Customer / Supplier)"| BC04
    BC03 -->|"인식 요청"| ACL["AI 응답 변환 계층<br/>(Anti-Corruption Layer)"]
    ACL --> AI
    BC03 -->|"Meal Record (Upstream, 조회 전용)"| BC05
    BC02 -->|"날짜별 Daily Calorie Goal (Upstream, 조회 전용)"| BC05
    BC06 -->|"Mobile App 빌드 (외부 수행)"| ADP
    SK --- BC02
    SK --- BC03
    SK --- BC05
```

- 실선 : 데이터를 제공(Upstream)하고 사용(Downstream)하는 관계. 점선 : Domain Event로 반응하는 관계 ([domain-events.md](domain-events.md)).
- Event 전달 방식(동기 / 비동기, Broker 사용 여부)은 정하지 않는다 (Architecture 결정).

## 3. Context 간 관계

| Upstream (제공) | Downstream (사용) | 관계 유형 | 주고받는 것 | 근거 |
|---|---|---|---|---|
| BC-01 Identity & Account | BC-02, BC-03, BC-04 | Open Host Service | 요청한 User의 Account ID (본인 데이터 확인 기준, BR-AUTH-016) | FR-AUTH-014 |
| BC-01 Identity & Account | BC-02 User Profile | Domain Event | `AccountRegistered` → 기본 Daily Calorie Goal 2,000 kcal 생성 (BR-USER-002) | FR-AUTH-003, FR-AUTH-005 |
| BC-01 Identity & Account | BC-02, BC-03, BC-04 | Domain Event | `AccountDeletionRequested` → 각 Context가 해당 Account 데이터 삭제, 완료를 BC-01에 알림 | FR-USER-004, WA-13 |
| BC-04 Recognition Quota | BC-03 Meal Recording | Customer / Supplier | AI 호출 전 허용 여부(BR-MEAL-027, 030), 호출 결과에 따른 사용 반영(BR-MEAL-028) | FR-MEAL-012 |
| AI Food Recognition Service (외부) | BC-03 Meal Recording | Anti-Corruption Layer | 외부 응답 → Recognition Result (정상성 판정 BR-MEAL-005). 외부 용어·형식이 도메인으로 들어오지 않는다 | FR-MEAL-005, NFR-MAIN-001, WA-09 |
| SNS Identity Provider (외부) | BC-01 | Anti-Corruption Layer | 인증 결과 검증(BR-AUTH-002) 후 Login Method 식별자만 사용 | FR-AUTH-002 |
| BC-03 Meal Recording | BC-05 Intake Analysis | Upstream / Downstream (조회 전용) | Meal Record의 Meal Date·총 Calorie·Macro·식사 일시 | FR-INTAKE-001, NFR-INTEG-001 |
| BC-02 User Profile | BC-05 Intake Analysis | Upstream / Downstream (조회 전용) | 날짜별 적용 Daily Calorie Goal (BR-USER-003) | FR-INTAKE-002, 008 |
| BC-06 Release Operations | (없음) | 독립 | User 데이터와 관계없음 | FR-OPS-* |

Shared Kernel : `Account ID`, `Nutrition`(Calorie kcal, Macro g), `User Time Zone`은 BC-02·03·05가 같은 의미로 쓴다. 변경 시 세 Context를 함께 검토한다.

## 4. Context마다 의미가 다른 용어

같은 단어가 Context에 따라 다르게 쓰이는 경우 Context를 함께 적는다 (GLOSSARY.md에도 반영).

| 용어 | Context | 의미 |
|---|---|---|
| 하루 (Day) | Recognition Quota | **요청 시점** User 기기 시간대의 오늘 00:00 ~ 24:00. 사용 수가 0부터 다시 시작하는 단위 (BR-MEAL-029, WA-22) |
| 하루 (Day) | Intake Analysis | Meal Record의 **Meal Date** (식사 일시를 그 Meal Record에 저장된 시간대로 본 날짜) (BR-MEAL-016, DA-02) |
| Food Item | Meal Recording (식사 기록 진행 중) | Recognition Result 안의 확정 전 값. 수정·추가·제외할 때마다 새 Recognition Result로 바뀐다 (Value Object) |
| Food Item | Meal Recording (Meal Record) | 저장된 Meal Record 안에서 구분되어 수정되는 항목 (Meal Record 내부 Entity) |
| Account | Identity & Account | 상태·Login Method·동의 기록을 가진 계정 전체 |
| Account | 그 밖의 Context | 데이터 소유자를 가리키는 Account ID만 의미한다 |
| Version (버전) | Release Operations | Release Package의 Release 버전 (재사용 금지, BR-OPS-001) |
| Version (버전) | Meal Recording | Meal Record의 수정 차수. 동시 수정 충돌 판정에 쓴다 (BR-MEAL-021) |
| Version (버전) | 공통 (App 호환) | Mobile App 빌드 버전. 최소 지원 App 버전과 비교한다 (BR-COM-001) |

## 5. Context별 상세

### BC-01 Identity & Account
- 책임 : 누가 요청하는지 확인(Login Session), 어떤 Account인지 식별(Login Method), 사용 가능한 상태인지 판정(Account Status), Account Deletion의 시작과 완료.
- 하지 않는 것 : 식사 데이터·목표 값의 내용. 다른 Context에는 Account ID만 준다.
- 외부 의존 : SNS Identity Provider(인증 결과), Email 시스템(인증·재설정 메일 발송).
- 수치 TBD : 비밀번호 규칙, Login Session 기간, Email Link 기한, 실패·발송 제한 (TASK-00000006).

### BC-02 User Profile
- 책임 : Daily Calorie Goal 값과 변경 이력.
- 현재 포함 개념은 Daily Calorie Goal 하나다. 체중 등 신체 정보는 범위 밖이다 (WA-11, OUT-07).

### BC-03 Meal Recording
- 책임 : 식사 기록 진행부터 Meal Record 수명 끝까지. 값의 합계 계산(BR-MEAL-006)과 값 출처 구분(BR-MEAL-007)은 이 Context가 정한다.
- 식사 기록 진행(Meal Recording Draft)은 저장 전 상태이며 App 종료 시 버린다 (WA-24). 어디에(App / Server) 보관하는지는 Architecture 결정이다.
- AI 응답 변환 계층 : 외부 AI 응답의 형식·용어를 Recognition Result로 바꾸고 BR-MEAL-005로 정상성을 판정한다.

### BC-04 Recognition Quota
- 책임 : "지금 AI를 호출해도 되는가"와 "이번 호출을 사용 수에 넣는가"를 판정한다.
- Recognition Limit·전체 하루 AI 호출 상한 값은 운영 중 바뀌는 설정값이다 (Volatile, NFR-OPER-002, 003).

### BC-05 Intake Analysis
- 책임 : 계산·판정만 한다. 상태를 저장하는 Aggregate가 없다 (Meal Record와 Daily Calorie Goal에서 매번 계산하는 결과). 계산 결과를 미리 저장할지는 Architecture 결정이다.
- 집계 일관성 : Daily·Monthly 합계는 항상 Meal Record 합과 같다 (BR-INTAKE-009, NFR-INTEG-001).

### BC-06 Release Operations
- 책임 : Release Package 유일성·무결성, Test Host 확인 후 Pub·Stage 설치, Host별 동시 실행 금지, 되돌리기.
- Actor는 Operator뿐이다. 실제 주소·계정은 문서에 쓰지 않고 Host 역할 이름(Test / Stage / Pub Host)만 쓴다.
