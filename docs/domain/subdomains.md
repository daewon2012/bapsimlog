# 밥심로그 Subdomain (1단계 : 비즈니스 핵심 식별)

- 작성 : TASK-00000005 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/domain.md` 6절
- 기준 : 사용자 결정(D) > `PLAN/Require.md`(SRC) > 작업 가정(WA). WA 근거는 WA ID로 표시한다.

## 0. 분류 요약

| Subdomain | 분류 | 핵심 질문 | Bounded Context | 관련 FR |
|---|---|---|---|---|
| SD-01 식사 기록 (Meal Recording) | **Core** | 사진 한 장으로 먹은 것과 Calorie·Macro를 얼마나 쉽고 정확하게 남기는가 | Meal Recording | FR-MEAL-001 ~ 020 |
| SD-02 섭취 분석 (Intake Analysis) | **Core** | 기록을 하루·한 달 단위로 목표와 비교해 습관을 보여 주는가 | Intake Analysis | FR-INTAKE-001 ~ 013 |
| SD-03 목표 관리 (Calorie Goal) | Supporting | User별 하루 목표 Calorie를 정하고 날짜별로 적용하는가 | User Profile | FR-USER-001, 002 |
| SD-04 AI 사용량 관리 (Recognition Quota) | Supporting | 외부 AI 호출 비용을 User별·전체 하루 상한으로 제한하는가 | Recognition Quota | FR-MEAL-012, NFR-OPER-002, 003 |
| SD-05 개인 데이터 수명 관리 (Personal Data Lifecycle) | Supporting | Account Deletion 시 User 데이터를 남김없이 지우고 실패분을 정리하는가 | Identity & Account (Account Deletion), Meal Recording, User Profile, Recognition Quota | FR-USER-003 ~ 006, FR-MEAL-016, 019 |
| SD-06 인증·계정 (Identity & Access) | Generic | 누가 요청하는지 확인하고 본인 데이터만 허용하는가 | Identity & Account | FR-AUTH-001 ~ 017, FR-COM-003 |
| SD-07 외부 AI 음식 인식 연동 (AI Recognition Integration) | Generic | 외부 AI 응답을 밥심로그의 Recognition Result로 바꾸는가 | Meal Recording의 변환 계층 (Anti-Corruption Layer) | FR-MEAL-005, 008, NFR-MAIN-001 |
| SD-08 배포·운영 (Release Operations) | Generic | 같은 Release Package를 검증 순서대로 설치·되돌리는가 | Release Operations | FR-OPS-001 ~ 009 |

```mermaid
flowchart TB
    subgraph CORE["Core"]
        SD01["SD-01 식사 기록"]
        SD02["SD-02 섭취 분석"]
    end
    subgraph SUP["Supporting"]
        SD03["SD-03 목표 관리"]
        SD04["SD-04 AI 사용량 관리"]
        SD05["SD-05 개인 데이터 수명 관리"]
    end
    subgraph GEN["Generic"]
        SD06["SD-06 인증·계정"]
        SD07["SD-07 외부 AI 음식 인식 연동"]
        SD08["SD-08 배포·운영"]
    end
    SD01 -->|Meal Record| SD02
    SD03 -->|Daily Calorie Goal| SD02
    SD04 -->|인식 허용 여부| SD01
    SD07 -->|Recognition Result| SD01
    SD06 -->|Account 식별| SD01
    SD06 -->|Account Deletion| SD05
    SD05 -->|데이터 삭제| SD01
```

Core는 2개다 (지침서 6.2 : 보통 1 ~ 3개). 결제(D-04, OUT-09), 체중 기록(WA-11, OUT-07), Push 알림(OUT-10), 관리자 Web(WA-06)은 범위 밖이므로 Subdomain으로 두지 않는다.

---

## SD-01 식사 기록 (Meal Recording)

### 분류
Core

### 설명
User가 Meal Photo(촬영 또는 앨범) 또는 텍스트(Manual Entry)로 식사를 기록하고, Food Recognition으로 얻은 Recognition Result(Food Item별 양·Calorie·Macro)를 확인·수정한 뒤 Meal Record로 저장·수정·삭제하는 업무. AI를 쓸 수 없을 때(Recognition Limit 도달, AI 장애)는 Direct Entry로 기록한다.

### 근거
- 제품 존재 이유 : "식사 때마다 음식 사진을 찍어서 하루의 식사량을 Calorie로 관리"(SRC-01), "AI로 사진을 인식해서 자동으로 Calorie를 계산"(SRC-04). S1 Camera-first Style의 홈 핵심 동작 (D-02).
- 차별화 : 사진 한 장 → 여러 Food Item 인식(RC-02), 결과 수정과 재계산(WA-08), Calorie와 Macro 동시 제공(D-03), 추정값/직접 입력 값 구분(FR-MEAL-006).
- 복잡도 : 기록 방식 3종(사진 인식, Manual Entry, Direct Entry), 식사 기록 진행(Meal Recording Draft) 상태 6개, 식사 일시·시간대 규칙, 중복 저장 방지, 동시 수정 충돌, 임시 Meal Photo 정리.
- 관련 Requirement : FR-MEAL-001 ~ 020, NFR-REL-001, 004, 007, NFR-INTEG-002 ~ 004

### 포함 Use Case
UC-MEAL-001, UC-MEAL-002, UC-MEAL-003, UC-MEAL-004

### 비고
- AI 추정 품질(어떤 AI를 쓰는가)은 SD-07(Generic)로 분리했다. 밥심로그 고유의 가치는 AI 자체가 아니라 **결과를 확인·수정·저장하는 기록 흐름**에 있다.

---

## SD-02 섭취 분석 (Intake Analysis)

### 분류
Core

### 설명
Meal Record를 User 시간대 기준 날짜(Meal Date)로 모아 Daily Intake(총 Calorie·Macro)를 계산하고, Daily Calorie Goal 대비 남은 양·초과량을 판정하며, 한 달 단위 Monthly Eating Habit(추이, 목표 달성 일수, Macro 균형, 식사 기록 달력, 식사 시간대 분포)을 계산하는 업무.

### 근거
- 제품 목표 : "사용자가 한 달 동안 자신의 식생활 습관을 확인한다"(SRC-05), Daily Intake 관리(SRC-01).
- 차별화 : 기록에서 습관으로 이어지는 화면(RC-05, RC-06). 월간 내용은 WA-07.
- 복잡도 : 하루 경계와 시간대(WA-22), 목표 달성 판정(WA-32), Macro Calorie 비중(WA-37), 식사 시간대 구간(WA-37, AS-09), 진행 중인 달 집계, 과거 날짜의 목표 적용(DA-01), 입력 없는 Macro 처리(DA-03).
- 관련 Requirement : FR-INTAKE-001 ~ 013, NFR-INTEG-001

### 포함 Use Case
UC-INTAKE-001, UC-INTAKE-002

### 비고
- 상태를 바꾸는 Command가 없는 **계산·판정 중심** Subdomain이다. 계산 규칙은 [business-rules.md](business-rules.md)의 BR-INTAKE-*에 공식과 기준값을 모두 적었다.

---

## SD-03 목표 관리 (Calorie Goal)

### 분류
Supporting

### 설명
User별 Daily Calorie Goal(기본 2,000 kcal, 허용 1,000 ~ 5,000 kcal)을 조회·변경·기본값 복원하고, 변경 이력을 날짜별 적용 기준으로 유지하는 업무.

### 근거
- SD-02의 판정 기준값을 제공하지만 그 자체로 차별화 요소는 아니다. 규칙이 단순하다 (범위, 기본값, 적용 날짜).
- 관련 Requirement : FR-USER-001, FR-USER-002, FR-AUTH-003, FR-AUTH-005 (가입 시 기본값). WA-11, WA-31.

### 포함 Use Case
UC-USER-001

### 비고
- 과거 날짜에 어떤 목표를 적용할지는 이전 단계가 이 단계로 넘긴 TBD이다. 작업 가정 DA-01(변경한 날부터 적용, 이전 날짜는 당시 값)로 모델링하고 OQ-DOMAIN-001로 확인한다.

---

## SD-04 AI 사용량 관리 (Recognition Quota)

### 분류
Supporting

### 설명
외부 AI Food Recognition Service 호출을 User별 하루 Recognition Limit(기본 30회, 설정값)과 전체 하루 AI 호출 상한(설정값, 기본 비활성)으로 제한하고, 어떤 요청이 사용 수에 포함되는지 판정하는 업무.

### 근거
- AI 비용 위험(R-03, BC-04)을 막는 밥심로그 고유 정책이지만 User에게 주는 차별화 가치는 아니다.
- 관련 Requirement : FR-MEAL-012, FR-MEAL-007, 008, 011, 020, NFR-OPER-002, NFR-OPER-003. WA-14, WA-25, WA-38, WA-39, AS-02.

### 포함 Use Case
UC-MEAL-001 (E5), UC-MEAL-003

### 비고
- 사용 수 포함 기준은 BR-MEAL-028에 한 곳으로 모았다.

---

## SD-05 개인 데이터 수명 관리 (Personal Data Lifecycle)

### 분류
Supporting

### 설명
Account Deletion 시 Account·Meal Record·Meal Photo·Daily Calorie Goal을 삭제하고 모든 Login Session을 무효로 하며, 일부 실패(Meal Photo 파일, SNS 연결 해제)는 정리 작업(Cleanup Task)으로 재시도하고, 삭제 기록(Account ID·삭제 일시만)을 남기는 업무. 저장하지 않은 임시 Meal Photo와 삭제한 Meal Record의 Meal Photo 정리도 포함한다.

### 근거
- 스토어 정책(App Store 5.1.1(v), S-15)과 개인정보 보호(NFR-PRIV-005)를 지키기 위한 필수 업무이며, 밥심로그의 데이터 구성(Meal Photo 파일 포함)에 맞춘 고유 처리가 필요하다.
- 관련 Requirement : FR-USER-003 ~ 006, FR-AUTH-016, FR-MEAL-016, FR-MEAL-019, NFR-PRIV-005, NFR-REL-006, NFR-AUDIT-002, NFR-BACKUP-004, NFR-OPER-005. WA-13, WA-16, WA-30, WA-40.

### 포함 Use Case
UC-USER-002, UC-MEAL-004, UC-MEAL-001 (A6)

### 비고
- 별도 Bounded Context를 두지 않고, Account Deletion은 Identity & Account Context가 시작하고 각 Context가 `AccountDeletionRequested` Event에 반응해 자기 데이터를 지운다 ([bounded-contexts.md](bounded-contexts.md) 3절).

---

## SD-06 인증·계정 (Identity & Access)

### 분류
Generic

### 설명
SNS Login(Google·Apple·Kakao), Email Login(Email + 비밀번호, Email 인증, 비밀번호 재설정), Login Session 발급·갱신·무효화, 본인 데이터 확인, 약관 동의 기록.

### 근거
- 어느 앱에나 있는 표준 업무이고 표준 해법(OAuth/OIDC, 인증 서비스)이 있다.
- 관련 Requirement : FR-AUTH-001 ~ 017, FR-COM-003, NFR-SEC-001 ~ 012, NFR-PRIV-001. WA-02, WA-19, WA-23, WA-26 ~ WA-28.

### 포함 Use Case
UC-AUTH-001 ~ 005, UC-AUTH-010

### 비고
- 외부 인증 서비스·라이브러리 사용 여부는 결정하지 않는다 → **Architecture 검토 대상** (TASK-00000007).
- 비밀번호 규칙, Login Session 기간, Link 기한, 실패 제한 수치는 보안 정책(TASK-00000006)에서 정한다. 이 문서는 그 값을 쓰는 규칙의 자리(BR ID, 오류 코드)만 정의한다.

---

## SD-07 외부 AI 음식 인식 연동 (AI Recognition Integration)

### 분류
Generic

### 설명
Meal Photo 또는 텍스트(음식 이름·양)를 외부 AI Food Recognition Service에 보내고, 응답을 Food Item·양·Calorie·Macro로 정규화하며, 필수 값 누락·음수 등 비정상 응답을 인식 실패로 판정한다.

### 근거
- Vision 지원 LLM API 등 외부 솔루션을 그대로 쓴다 (WA-09, A-05). 별도 영양 DB를 두지 않는다.
- 제공자를 Mobile App 변경 없이 교체할 수 있어야 한다 (NFR-MAIN-001).
- 관련 Requirement : FR-MEAL-005, FR-MEAL-007, FR-MEAL-008, NFR-REL-005, NFR-REL-008, NFR-PRIV-003, NFR-SEC-009.

### 포함 Use Case
UC-MEAL-001, UC-MEAL-003

### 비고
- 제공자 선정·호출 방식·재시도 수치는 **Architecture 검토 대상**. 도메인은 응답 정상성 규칙(BR-MEAL-005)만 정의한다.

---

## SD-08 배포·운영 (Release Operations)

### 분류
Generic

### 설명
Operator가 Release Package를 Release마다 한 번 만들고, Test Host 확인을 통과한 같은 패키지만 Pub Host·Stage Host에 설치하며, 되돌리기와 Service Health Verification을 수행하는 업무. Mobile App 내부 테스트 배포(FR-OPS-009)는 외부 App Distribution Platform이 수행하므로 도메인 규칙이 없다.

### 근거
- User 가치와 무관한 운영 업무이며 표준 도구(Docker Compose, CI/CD)가 있다.
- 관련 Requirement : FR-OPS-001 ~ 009, NFR-AUDIT-001, NFR-DEPLOY-*.

### 포함 Use Case
UC-OPS-001 ~ 005

### 비고
- 최소한으로 모델링한다 (Release Package, Deployment Run, Verification Record). Script·잠금 방식은 배포 설계(`deploy.md`)에서 정한다.
