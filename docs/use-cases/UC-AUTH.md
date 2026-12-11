# AUTH Use Cases

- 작성 : TASK-00000002 (2026-12-12)
- 공통 규칙·Actor 정의 : [overview.md](overview.md)
- 근거 : SRC-12, CAP-01, F-01 ~ F-03, WA-02, WA-05, RC-08
- Email Login의 세부 방식은 확정되지 않았다. 이 문서의 UC-AUTH-002 ~ 004는 **Email 주소 + 비밀번호, 가입 시 Email 인증, 메일로 비밀번호 재설정**을 잠정 흐름으로 작성했다. 확인 필요: Q-18 → 작업 가정 WA-19 적용

## Use Case 목록
| Use Case ID | Use Case Name | Actor | Goal |
|-------------|---------------|-------|------|
| UC-AUTH-001 | SNS Login | User | SNS 계정으로 Account에 로그인한다(첫 로그인 시 Account 생성). |
| UC-AUTH-002 | Email Sign Up | User | Email 주소로 새 Account를 만든다. |
| UC-AUTH-003 | Email Login | User | Email Login으로 기존 Account에 로그인한다. |
| UC-AUTH-004 | Email Password Reset | User | 잊어버린 Email Login 비밀번호를 다시 설정한다. |
| UC-AUTH-005 | Logout | User | 현재 기기에서 로그인 상태를 끝낸다. |
| UC-AUTH-010 | Authentication Check (공통) | User | 로그인이 필요한 기능을 유효한 로그인 상태로만 사용한다. |

```mermaid
stateDiagram-v2
    [*] --> 로그아웃상태
    로그아웃상태 --> 로그인상태: UC-AUTH-001 SNS Login / UC-AUTH-003 Email Login
    로그아웃상태 --> Email인증대기: UC-AUTH-002 Email Sign Up
    Email인증대기 --> 로그아웃상태: Email 인증 완료
    로그인상태 --> 로그아웃상태: UC-AUTH-005 Logout / 로그인 상태 만료 (UC-AUTH-010)
    로그인상태 --> [*]: UC-USER-002 Account Deletion
```

## 상세 Use Cases

### UC-AUTH-001 SNS Login

**Use Case ID:** UC-AUTH-001
**Use Case Name:** SNS Login

**Actor:** User
**Secondary Actor:** SNS Identity Provider (Google, Apple, Kakao — WA-02)

**Goal:** User가 이미 사용 중인 SNS 계정으로 밥심로그 Account에 로그인한다. 처음 사용하는 SNS 계정이면 Account를 새로 만든다.

**Preconditions:**
- User가 S1 App을 설치했고 로그인 상태가 아니다.
- 기기가 Network에 연결되어 있다 (WA-05).

**Trigger:** User가 로그인 화면에서 SNS Login 방식(Google / Apple / Kakao) 하나를 선택한다.

**Main Flow:**
1. User가 SNS Login 방식 하나를 선택한다.
2. System이 선택한 SNS Identity Provider의 인증 절차를 시작한다.
3. User가 SNS Identity Provider에서 인증하고 정보 제공에 동의한다.
4. SNS Identity Provider가 인증 결과를 반환한다.
5. Server System이 인증 결과의 유효성을 검증한다.
6. Server System이 SNS 계정에 연결된 Account를 찾는다.
7. Server System이 로그인 상태를 발급한다.
8. System이 홈(UC-INTAKE-001 Daily Intake Review)을 보여 준다.

**Alternative Flow:**
- A1. 처음 사용하는 SNS 계정 (가입)
  - 6a. 연결된 Account가 없다.
  - 6b. System이 서비스 이용약관·개인정보 처리 방침(외부 AI 전송 포함, RC-12)에 대한 동의를 요청한다. 동의 항목은 TBD (보안 정책 TASK-00000006).
  - 6c. User가 동의한다.
  - 6d. Server System이 Account를 만들고 SNS 계정을 연결한다. Daily Calorie Goal은 기본값 2,000 kcal로 정한다 (WA-11).
  - 6e. Main Flow 7번으로 진행한다.
- A2. Alternative Flow - iOS
  - 1a. iOS에서는 Apple 로그인(Sign in with Apple)을 다른 SNS Login과 함께 제공한다 (RC-08, WA-02).
- A3. Alternative Flow - Android
  - 1a. Android에서도 Apple 로그인 제공 여부는 TBD (WA-02는 3종 제공으로 가정, 플랫폼별 노출은 Screen 단계에서 확인).

**Exception Flow:**
- E1. User가 SNS 인증을 취소하거나 인증에 실패
  - 3a. SNS Identity Provider가 취소·실패를 반환한다.
  - 3b. System이 로그인되지 않았음을 안내하고 로그인 화면으로 돌아간다. 재시도 가능. 데이터 변경 없음.
- E2. SNS Identity Provider 장애·응답 없음
  - 4a. 인증 결과를 받지 못한다.
  - 4b. System이 잠시 후 다시 시도하도록 안내한다. 재시도 가능. 데이터 변경 없음.
- E3. 인증 결과 검증 실패 (위조·만료)
  - 5a. Server System이 인증 결과를 거부한다.
  - 5b. System이 로그인 실패를 안내한다. 재시도 가능. 데이터 변경 없음.
- E4. 같은 Email 주소를 쓰는 다른 Account가 이미 있음
  - 6a. SNS 계정의 Email 주소가 다른 Login Method의 Account와 같다.
  - 6b. 자동 연결하지 않고 별도 Account를 생성한다 (WA-23). 확인 필요: Q-22 → 작업 가정 WA-23 적용
- E5. 약관 동의 거부
  - 6c'. User가 동의하지 않는다.
  - 6c''. System이 Account를 만들지 않고 로그인 화면으로 돌아간다. 데이터 변경 없음.
- E6. Network 단절 — 공통 규칙 CR-03.

**Postconditions:**
- Success: User가 로그인 상태이다. 첫 로그인이면 Account가 생성되고 SNS 계정과 연결되어 있다.
- Failure: 로그인 상태가 발급되지 않고 Account가 생성되지 않는다.

**Related Requirements:** TBD (TASK-00000004에서 부여) — 근거: SRC-12, F-01, RC-08, WA-02
**Related APIs:** TBD - 기능 설계 단계(TASK-00000008)의 IA 설계에서 정의
**Related Screens:** TBD - Screen Definition 단계에서 정의

---

### UC-AUTH-002 Email Sign Up

**Use Case ID:** UC-AUTH-002
**Use Case Name:** Email Sign Up

**Actor:** User
**Secondary Actor:** Email 시스템

**Goal:** SNS 계정 없이 Email 주소로 밥심로그 Account를 만든다.

**Preconditions:**
- User가 로그인 상태가 아니다.
- 기기가 Network에 연결되어 있다.

**Trigger:** User가 Email로 가입을 선택한다.

**Main Flow:**
1. User가 Email로 가입을 선택한다.
2. System이 Email 주소·비밀번호 입력과 약관·개인정보 처리 동의를 요청한다 (동의 항목 TBD, RC-12).
3. User가 Email 주소·비밀번호를 입력하고 동의한다.
4. Server System이 입력 형식과 비밀번호 규칙(TBD, 보안 정책)을 검증한다.
5. Server System이 같은 Email 주소의 Account가 없는지 확인한다.
6. Server System이 Email 인증 대기 상태의 Account를 만든다. Daily Calorie Goal은 기본값 2,000 kcal로 정한다 (WA-11).
7. Server System이 Email 시스템에 Email 인증 메일 발송을 요청한다.
8. System이 인증 메일을 확인하도록 안내한다.
9. User가 메일의 인증 절차를 완료한다.
10. Server System이 Account를 사용 가능 상태로 바꾼다.
11. User가 UC-AUTH-003 Email Login으로 로그인한다.

**Alternative Flow:**
- A1. 인증 메일 재발송
  - 8a. User가 인증 메일 재발송을 요청한다.
  - 8b. Server System이 새 인증 메일 발송을 요청한다(재발송 간격 제한 TBD). Main Flow 9번으로 진행한다.
- A2. 인증 완료 후 자동 로그인 여부는 TBD (Main Flow 11번 대신 로그인 상태 발급 가능). 확인 필요: Q-18 → 작업 가정 WA-19 적용

**Exception Flow:**
- E1. 이미 가입된 Email 주소
  - 5a. 같은 Email 주소의 Account가 있다.
  - 5b. System이 이미 가입된 Email임을 안내하고 로그인(UC-AUTH-003) 또는 비밀번호 재설정(UC-AUTH-004)을 제안한다. 데이터 변경 없음.
- E2. 잘못된 입력 (Email 형식 오류, 비밀번호 규칙 위반, 필수 동의 누락)
  - 4a. 검증에 실패한다.
  - 4b. System이 잘못된 항목을 표시한다. User가 수정 후 재시도. 데이터 변경 없음.
- E3. Email 시스템 발송 실패
  - 7a. 발송 요청이 실패한다.
  - 7b. System이 발송 실패를 안내하고 재발송(A1)을 제공한다. 인증 대기 Account는 유지된다.
- E4. 인증 기한 만료 (기한 TBD)
  - 9a. 인증 링크·코드가 만료되었다.
  - 9b. System이 만료를 안내하고 재발송(A1)을 제공한다.
- E5. Network 단절 — CR-03.

**Postconditions:**
- Success: Email 인증이 완료된 Account가 생성되어 있다.
- Failure: Account가 생성되지 않았거나, Email 인증 대기 상태로 남는다(대기 상태 Account 정리 정책 TBD).

**Related Requirements:** TBD — 근거: SRC-12, F-02
**Related APIs:** TBD - 기능 설계 단계(TASK-00000008)의 IA 설계에서 정의
**Related Screens:** TBD - Screen Definition 단계에서 정의

---

### UC-AUTH-003 Email Login

**Use Case ID:** UC-AUTH-003
**Use Case Name:** Email Login

**Actor:** User

**Goal:** Email 주소와 비밀번호로 기존 Account에 로그인한다.

**Preconditions:**
- User가 로그인 상태가 아니다.
- Email 인증이 완료된 Account가 있다 (UC-AUTH-002).
- 기기가 Network에 연결되어 있다.

**Trigger:** User가 Email Login을 선택한다.

**Main Flow:**
1. User가 Email Login을 선택한다.
2. User가 Email 주소와 비밀번호를 입력한다.
3. Server System이 Account와 비밀번호를 검증한다.
4. Server System이 로그인 상태를 발급한다.
5. System이 홈(UC-INTAKE-001)을 보여 준다.

**Alternative Flow:**
- A1. 비밀번호를 잊음
  - 2a. User가 비밀번호 재설정을 선택한다. UC-AUTH-004로 진행한다.

**Exception Flow:**
- E1. 인증 실패 (Email 또는 비밀번호 불일치)
  - 3a. 검증에 실패한다.
  - 3b. System이 어느 항목이 틀렸는지 구분하지 않고 로그인 실패를 안내한다. 재시도 가능. 반복 실패 시 제한 정책은 TBD (보안 정책). 데이터 변경 없음.
- E2. Email 인증이 끝나지 않은 Account
  - 3a. Account가 인증 대기 상태이다.
  - 3b. System이 Email 인증이 필요함을 안내하고 인증 메일 재발송을 제공한다 (UC-AUTH-002 A1).
- E3. Network 단절 — CR-03.

**Postconditions:**
- Success: User가 로그인 상태이다.
- Failure: 로그인 상태가 발급되지 않는다.

**Related Requirements:** TBD — 근거: SRC-12, F-02
**Related APIs:** TBD - 기능 설계 단계(TASK-00000008)의 IA 설계에서 정의
**Related Screens:** TBD - Screen Definition 단계에서 정의

---

### UC-AUTH-004 Email Password Reset

**Use Case ID:** UC-AUTH-004
**Use Case Name:** Email Password Reset

**Actor:** User
**Secondary Actor:** Email 시스템

**Goal:** 비밀번호를 잊은 User가 Email 확인을 거쳐 새 비밀번호를 정하고 Account를 다시 사용한다.

**Preconditions:**
- User가 로그인 상태가 아니다.
- 기기가 Network에 연결되어 있다.

**Trigger:** User가 Email Login 화면에서 비밀번호 재설정을 요청한다.

**Main Flow:**
1. User가 비밀번호 재설정을 요청하고 Email 주소를 입력한다.
2. Server System이 해당 Email의 Account를 찾는다.
3. Server System이 Email 시스템에 비밀번호 재설정 메일 발송을 요청한다.
4. System이 메일을 확인하도록 안내한다 (Account 존재 여부와 관계없이 같은 문구).
5. User가 메일의 재설정 절차에서 새 비밀번호를 입력한다.
6. Server System이 재설정 기한과 비밀번호 규칙을 검증하고 새 비밀번호를 저장한다.
7. Server System이 기존 로그인 상태를 모두 끝낸다 (정책 TBD, 보안 정책).
8. System이 재설정 완료를 안내하고 UC-AUTH-003으로 안내한다.

**Alternative Flow:**
- A1. SNS Login만 연결된 Account의 Email
  - 2a. Account가 SNS Login으로만 연결되어 있다.
  - 2b. 처리 방식(재설정 메일 대신 SNS Login 안내 등)은 TBD. 확인 필요: Q-22 → 작업 가정 WA-23 적용

**Exception Flow:**
- E1. 대상 Account 없음
  - 2a. 해당 Email의 Account가 없다.
  - 2b. System은 메일을 보내지 않고, Account 존재 여부가 드러나지 않도록 Main Flow 4번과 같은 문구를 보여 준다. 데이터 변경 없음.
- E2. 재설정 기한 만료 (기한 TBD)
  - 6a. System이 만료를 안내하고 재요청을 제공한다. 비밀번호 변경 없음.
- E3. 새 비밀번호 규칙 위반
  - 6a. System이 규칙을 안내하고 다시 입력받는다.
- E4. Email 시스템 발송 실패
  - 3a. System이 잠시 후 다시 요청하도록 안내한다. 데이터 변경 없음.

**Postconditions:**
- Success: Account의 비밀번호가 새 값으로 바뀌어 있다.
- Failure: 기존 비밀번호가 유지된다.

**Related Requirements:** TBD — 근거: SRC-12, F-02, product-definition.md 6절(Email 시스템 용도). 확인 필요: Q-18 → 작업 가정 WA-19 적용
**Related APIs:** TBD - 기능 설계 단계(TASK-00000008)의 IA 설계에서 정의
**Related Screens:** TBD - Screen Definition 단계에서 정의

---

### UC-AUTH-005 Logout

**Use Case ID:** UC-AUTH-005
**Use Case Name:** Logout

**Actor:** User

**Goal:** User가 현재 기기에서 로그인 상태를 끝내 다른 사람이 자신의 기록을 보지 못하게 한다.

**Preconditions:**
- User가 로그인 상태이다.

**Trigger:** User가 로그아웃을 요청한다.

**Main Flow:**
1. User가 로그아웃을 요청한다.
2. System이 로그아웃 여부를 확인한다.
3. User가 확인한다.
4. Server System이 해당 기기의 로그인 상태를 무효로 한다.
5. System이 기기에 남은 로그인 정보와 화면에 표시하던 User 데이터를 지운다.
6. System이 로그인 화면을 보여 준다.

**Alternative Flow:**
- A1. 확인 단계에서 취소
  - 3a. User가 취소한다. 로그인 상태가 유지된다.

**Exception Flow:**
- E1. Network 단절로 Server System에 알릴 수 없음
  - 4a. System은 기기의 로그인 정보를 지우고 로그아웃을 완료한다(Server 측 로그인 상태는 만료로 정리). 처리 정책 확정은 보안 정책(TASK-00000006).

**Postconditions:**
- Success: 기기에 로그인 정보가 없고, 로그인 화면이 표시된다. Account와 Meal Record는 변경되지 않는다.
- Failure: (해당 없음 — 기기 측 로그아웃은 항상 완료)

**Related Requirements:** TBD — 근거: F-03 (추론, 로그인 기능에 수반)
**Related APIs:** TBD - 기능 설계 단계(TASK-00000008)의 IA 설계에서 정의
**Related Screens:** TBD - Screen Definition 단계에서 정의

---

### UC-AUTH-010 Authentication Check (공통)

**Use Case ID:** UC-AUTH-010
**Use Case Name:** Authentication Check

**Actor:** User

**Goal:** User가 로그인이 필요한 기능(USER, MEAL, INTAKE Domain)을 유효한 로그인 상태에서만 사용하고, 앱을 다시 열 때 다시 로그인하지 않아도 되게 한다.

**Preconditions:**
- S1 App이 설치되어 있다.

**Trigger:** User가 App을 실행하거나, 로그인이 필요한 기능을 요청한다.

**Main Flow:**
1. User가 App을 실행하거나 기능을 요청한다.
2. System이 기기에 저장된 로그인 상태를 확인한다.
3. Server System이 로그인 상태가 유효한지와 요청 데이터가 User 본인 것인지 확인한다 (CR-02).
4. 요청한 Use Case를 계속 진행한다.

**Alternative Flow:**
- A1. 로그인 상태 갱신
  - 3a. 로그인 상태가 곧 만료되거나 만료되었지만 갱신 가능하다.
  - 3b. System이 User 조작 없이 로그인 상태를 갱신한다(갱신 방식은 보안 정책에서 정의). Main Flow 4번으로 진행한다.

**Exception Flow:**
- E1. 로그인 상태 없음·만료·무효 (인증 실패)
  - 2a/3a. 유효한 로그인 상태가 없다.
  - 3b. System이 로그인 화면을 보여 준다 (UC-AUTH-001 / 003). 요청한 처리는 수행하지 않는다.
- E2. 다른 User의 데이터 요청 (권한 부족)
  - 3a. 요청 데이터가 User 본인 것이 아니다.
  - 3b. Server System이 요청을 거부하고, System은 대상을 찾을 수 없다고 안내한다. 데이터 변경 없음.
- E3. 삭제된 Account의 로그인 상태
  - 3a. Account가 삭제되었다 (UC-USER-002).
  - 3b. System이 기기의 로그인 정보를 지우고 로그인 화면을 보여 준다.

**Postconditions:**
- Success: 유효한 로그인 상태로 요청이 진행된다.
- Failure: 요청은 처리되지 않고, User는 로그인 화면으로 이동한다.

**Related Requirements:** TBD — 근거: WA-05 (모든 기능 로그인 후 사용), A-04
**Related APIs:** TBD - 기능 설계 단계(TASK-00000008)의 IA 설계에서 정의
**Related Screens:** TBD - Screen Definition 단계에서 정의
