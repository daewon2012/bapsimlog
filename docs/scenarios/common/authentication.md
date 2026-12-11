# Common Scenario — AUTH (인증)

- 작성 : TASK-00000003 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/scenario.md` 5절
- 관련 Use Case : [UC-AUTH.md](../../use-cases/UC-AUTH.md) (UC-AUTH-001 ~ 005, 010)
- 범위 : S1 App(Android·iOS) + Server System (D-02). 플랫폼 차이는 [mobile/authentication.md](../mobile/authentication.md), Server 내부 처리는 [backend/authentication.md](../backend/authentication.md)
- 이 문서의 "System"은 Mobile App과 Server System을 함께 가리키고, Server에서만 수행하는 단계는 "Server System"으로 쓴다. 구체적인 UI 요소는 쓰지 않는다.

## 상태 모델

### Account
```mermaid
stateDiagram-v2
    [*] --> 인증대기: Email Sign Up (SCN-COM-AUTH-002)
    [*] --> 사용가능: SNS 첫 로그인 (SCN-COM-AUTH-001)
    인증대기 --> 사용가능: Email 인증 완료
    인증대기 --> [*]: 정리 정책 TBD (미인증 Account)
    사용가능 --> [*]: Account Deletion (SCN-COM-USER-002)
```

### Login Session
```mermaid
stateDiagram-v2
    [*] --> 유효: 로그인 성공 (AUTH-001 / AUTH-003)
    유효 --> 유효: 갱신 (SCN-COM-AUTH-006)
    유효 --> 만료: 유효 기간 경과 (기간 TBD, 보안 정책)
    만료 --> 유효: 갱신 가능 시 자동 갱신
    만료 --> [*]: 갱신 불가 → 재로그인 필요
    유효 --> 무효: Logout / 비밀번호 재설정 / Account Deletion
    무효 --> [*]
```

---

## SCN-COM-AUTH-001 SNS Login

| 항목 | 내용 |
|---|---|
| Related Use Case | UC-AUTH-001 SNS Login |
| Purpose | User가 SNS 계정(Google, Apple, Kakao — WA-02)으로 로그인한다. 처음 쓰는 SNS 계정이면 Account를 만든다. |
| Actors | User, SNS Identity Provider, System |
| Preconditions | User가 로그인 상태가 아니다. 기기가 Network에 연결되어 있다 (WA-05). |
| Trigger | User가 SNS Login 방식 하나를 선택한다. |

**Main Flow**
1. User가 SNS Login 방식 하나를 선택한다.
2. System이 선택한 SNS Identity Provider의 인증 절차를 시작한다.
3. User가 SNS Identity Provider에서 인증하고 정보 제공에 동의한다.
4. SNS Identity Provider가 인증 결과를 System에 돌려준다.
5. Server System이 인증 결과의 유효성을 검증한다 ([SCN-BACKEND-AUTH-001](../backend/authentication.md)).
6. Server System이 (SNS Identity Provider, SNS 계정 식별자)로 연결된 Account를 찾는다.
7. 연결된 Account가 없으면(첫 로그인):
   1. System이 서비스 이용약관·개인정보 처리 방침(외부 AI 전송 포함, RC-12) 동의를 요청한다. 동의 항목은 TBD (TASK-00000006).
   2. User가 동의한다.
   3. Server System이 Account를 만들고 SNS 계정을 연결한다. Daily Calorie Goal은 기본값 2,000 kcal (WA-11).
8. Server System이 Login Session을 발급한다.
9. System이 홈(Daily Intake, [SCN-COM-INTAKE-001](intake.md))으로 진입한다.

**Postconditions**
- User가 로그인 상태이다. 첫 로그인이면 Account가 `사용가능` 상태로 생성되어 SNS 계정과 연결되어 있다.

| Entity | Before State | Action | After State |
|---|---|---|---|
| Account | 없음 또는 사용가능 | 첫 로그인 / 재로그인 | 사용가능 |
| Login Session | 없음 | 발급 | 유효 |

**Business Rules**
- 같은 Email 주소라도 Login Method(Google / Apple / Kakao / Email)가 다르면 자동 연결하지 않고 별도 Account로 취급한다. Account 연결 기능은 제공하지 않는다 (WA-23).
- 약관·개인정보 처리(외부 AI 전송 포함) 동의 없이 Account를 만들지 않는다 (RC-12).
- 로그인 없이 쓸 수 있는 기능은 없다 (WA-05).

**Related Data** : Account, SNS 계정 연결(Login Method), 약관 동의 기록, Login Session, Daily Calorie Goal

**Related Scenarios**
- Platform : [SCN-MOBILE-AUTH-001](../mobile/authentication.md) SNS Login (Android / iOS)
- Backend : [SCN-BACKEND-AUTH-001](../backend/authentication.md) 인증 결과 검증과 Account 식별
- Failure : [SCN-ERR-AUTH-001](../error/authentication.md) 인증 취소·실패, SCN-ERR-AUTH-002 SNS Identity Provider 장애, SCN-ERR-AUTH-003 인증 결과 검증 실패, SCN-ERR-AUTH-004 약관 동의 거부, [SCN-ERR-NETWORK-001](../error/network.md), [SCN-ERR-NETWORK-002](../error/network.md), [SCN-ERR-SYSTEM-001](../error/system.md)

**Notes**
- UC-AUTH-001 E4(같은 Email의 다른 Account)는 WA-23에 따라 오류가 아니라 별도 Account 생성 흐름(7번)으로 처리한다.
- Login Method 노출: Android는 Google·Kakao(+Email), iOS는 Google·Apple·Kakao(+Email). Android에서는 Apple 로그인을 제공하지 않는다 (WA-27).

---

## SCN-COM-AUTH-002 Email Sign Up

| 항목 | 내용 |
|---|---|
| Related Use Case | UC-AUTH-002 Email Sign Up |
| Purpose | SNS 계정 없이 Email 주소와 비밀번호로 Account를 만들고 Email 소유를 확인한다 (WA-19). |
| Actors | User, Email 시스템, System |
| Preconditions | User가 로그인 상태가 아니다. 기기가 Network에 연결되어 있다. |
| Trigger | User가 Email 가입을 요청한다. |

**Main Flow**
1. User가 Email 가입을 요청한다.
2. System이 Email 주소·비밀번호와 약관·개인정보 처리 동의를 요청한다.
3. User가 Email 주소·비밀번호를 제출하고 동의한다.
4. Server System이 Email 형식, 비밀번호 규칙(TBD, TASK-00000006), 필수 동의를 검증한다.
5. Server System이 같은 Email 주소의 Email Login Account가 없는지 확인한다.
6. Server System이 `인증대기` 상태의 Account를 만든다. Daily Calorie Goal은 기본값 2,000 kcal (WA-11).
7. Server System이 Email 시스템에 Email 인증 메일 발송을 요청한다.
8. System이 인증 메일 확인을 안내한다.
9. User가 메일의 인증 Link를 연다 ([SCN-MOBILE-AUTH-002](../mobile/authentication.md)).
10. Server System이 인증 Link의 유효성(기한·재사용 가능 여부 TBD, TASK-00000006)을 확인하고 Account를 `사용가능`으로 바꾼다.
11. System이 인증 완료를 안내하고 Email Login([SCN-COM-AUTH-003](#scn-com-auth-003-email-login))으로 안내한다. 인증 완료 후 자동 로그인 여부는 TBD (Q-18 답변 대기, WA-19는 자동 로그인을 정하지 않음).

**Alternative Flow**
- 8a. User가 인증 메일 재발송을 요청하면 Server System이 새 인증 메일을 요청한다. 이전 Link의 유효 여부는 TBD (TASK-00000006). 재발송 간격·횟수 제한은 TBD ([SCN-ERR-AUTH-014](../error/authentication.md)).

**Postconditions**

| Entity | Before State | Action | After State |
|---|---|---|---|
| Account | 없음 | 가입 요청 (6) | 인증대기 |
| Account | 인증대기 | Email 인증 완료 (10) | 사용가능 |
| Login Session | 없음 | - | 없음 (자동 로그인 TBD) |

**Business Rules**
- Email Login Account는 Email 주소당 하나이다. SNS Login Account와는 Email이 같아도 별개다 (WA-23).
- Email 인증이 끝나지 않은 Account로는 로그인할 수 없다 (WA-19).
- 미인증 Account의 보관 기간·정리 정책은 TBD.

**Related Data** : Account(Email, 비밀번호 Hash, 상태), Email 인증 Link(기한·사용 여부), 약관 동의 기록

**Related Scenarios**
- Platform : [SCN-MOBILE-AUTH-002](../mobile/authentication.md) Email Link 열기
- Failure : [SCN-ERR-AUTH-005](../error/authentication.md) 이미 가입된 Email, SCN-ERR-AUTH-006 입력 오류, SCN-ERR-AUTH-009 Link 만료·재사용, SCN-ERR-AUTH-010 메일 발송 실패, SCN-ERR-AUTH-014 재발송 반복, SCN-ERR-AUTH-004 동의 거부, [SCN-ERR-NETWORK-002](../error/network.md) (가입 요청 결과 불명)

---

## SCN-COM-AUTH-003 Email Login

| 항목 | 내용 |
|---|---|
| Related Use Case | UC-AUTH-003 Email Login |
| Purpose | Email 주소와 비밀번호로 기존 Account에 로그인한다 (WA-19). |
| Actors | User, System |
| Preconditions | User가 로그인 상태가 아니다. `사용가능` 상태의 Email Login Account가 있다. Network 연결. |
| Trigger | User가 Email Login을 요청한다. |

**Main Flow**
1. User가 Email 주소와 비밀번호를 제출한다.
2. Server System이 Email Login Account를 찾고 비밀번호를 검증한다.
3. Server System이 Account 상태가 `사용가능`인지 확인한다.
4. Server System이 Login Session을 발급한다.
5. System이 홈([SCN-COM-INTAKE-001](intake.md))으로 진입한다.

**Alternative Flow**
- 1a. User가 비밀번호를 잊었으면 [SCN-COM-AUTH-004](#scn-com-auth-004-email-password-reset)로 진행한다.

| Entity | Before State | Action | After State |
|---|---|---|---|
| Login Session | 없음 | 발급 | 유효 |

**Business Rules**
- 로그인 실패 시 Email과 비밀번호 중 어느 것이 틀렸는지 구분하지 않는다 (UC-AUTH-003 E1).
- 반복 실패 시 제한 정책은 TBD (TASK-00000006).

**Related Scenarios**
- Failure : [SCN-ERR-AUTH-007](../error/authentication.md) 인증 실패, SCN-ERR-AUTH-008 Email 미인증 Account, [SCN-ERR-NETWORK-001](../error/network.md), [SCN-ERR-SYSTEM-001](../error/system.md)

---

## SCN-COM-AUTH-004 Email Password Reset

| 항목 | 내용 |
|---|---|
| Related Use Case | UC-AUTH-004 Email Password Reset |
| Purpose | 비밀번호를 잊은 User가 재설정 메일 Link로 새 비밀번호를 정한다 (WA-19). |
| Actors | User, Email 시스템, System |
| Preconditions | User가 로그인 상태가 아니다. Network 연결. |
| Trigger | User가 비밀번호 재설정을 요청한다. |

**Main Flow**
1. User가 비밀번호 재설정을 요청하고 Email 주소를 제출한다.
2. Server System이 해당 Email의 Email Login Account를 찾는다.
3. Account가 있으면 Server System이 재설정 Link(기한·재사용 가능 여부 TBD)를 만들고 Email 시스템에 발송을 요청한다.
4. System이 Account 존재 여부와 관계없이 같은 문구로 메일 확인을 안내한다.
5. User가 메일의 재설정 Link를 열고 새 비밀번호를 제출한다 ([SCN-MOBILE-AUTH-002](../mobile/authentication.md)).
6. Server System이 Link 유효성과 비밀번호 규칙을 검증하고 새 비밀번호를 저장한다.
7. Server System이 해당 Account의 기존 Login Session을 모두 무효로 한다 (정책 TBD, TASK-00000006).
8. System이 재설정 완료를 안내하고 Email Login으로 안내한다.

| Entity | Before State | Action | After State |
|---|---|---|---|
| 비밀번호 | 기존 값 | 재설정 (6) | 새 값 |
| 재설정 Link | 발급됨 | 사용 (6) | 사용됨 (재사용 가능 여부 TBD) |
| Login Session (기존) | 유효 | 무효화 (7, TBD) | 무효 |

**Business Rules**
- Account 존재 여부가 드러나지 않게 같은 안내를 보여 준다 (UC-AUTH-004 E1).
- SNS Login만 연결된 Account는 비밀번호가 없다. WA-23에 따라 SNS Login Account는 Email Login Account와 별개이므로, 해당 Email의 Email Login Account가 없으면 메일을 보내지 않는다(같은 안내 문구).

**Related Scenarios**
- Platform : [SCN-MOBILE-AUTH-002](../mobile/authentication.md)
- Failure : [SCN-ERR-AUTH-013](../error/authentication.md) 대상 Account 없음, SCN-ERR-AUTH-009 Link 만료·재사용, SCN-ERR-AUTH-006 비밀번호 규칙 위반, SCN-ERR-AUTH-010 메일 발송 실패, SCN-ERR-AUTH-014 요청 반복

**Notes** : Link를 App이 설치되지 않은 기기(예: PC 메일)에서 열면 Server System이 제공하는 웹 안내 페이지(앱 설치 안내 + 비밀번호 재설정 입력)로 처리한다 (WA-26, [SCN-MOBILE-AUTH-002](../mobile/authentication.md)).

---

## SCN-COM-AUTH-005 Logout

| 항목 | 내용 |
|---|---|
| Related Use Case | UC-AUTH-005 Logout |
| Purpose | 현재 기기에서 로그인 상태를 끝내 다른 사람이 User의 기록을 보지 못하게 한다. |
| Actors | User, System |
| Preconditions | User가 로그인 상태이다. |
| Trigger | User가 로그아웃을 요청한다. |

**Main Flow**
1. User가 로그아웃을 요청한다.
2. System이 로그아웃 의사를 확인하고 User가 확인한다.
3. Server System이 해당 기기의 Login Session을 무효로 한다.
4. System이 기기에 저장된 로그인 정보와 표시 중이던 User 데이터를 지운다.
5. System이 로그인 진입 상태로 돌아간다.

**Alternative Flow**
- 2a. User가 취소하면 로그인 상태가 유지된다.
- 3a. Network 단절로 Server System에 알리지 못하면 기기 측 로그아웃(4~5)은 완료하고, Server 측 Login Session은 만료로 정리된다 (UC-AUTH-005 E1, 최종 정책 TASK-00000006).

| Entity | Before State | Action | After State |
|---|---|---|---|
| Login Session (해당 기기) | 유효 | 무효화 | 무효 (3a: 만료 시까지 유효로 남음) |
| Account, Meal Record | 변경 없음 | - | 변경 없음 |

**Business Rules** : 기기 측 로그아웃은 Network 상태와 관계없이 항상 완료된다.

**Related Scenarios** : [SCN-ERR-NETWORK-001](../error/network.md)

---

## SCN-COM-AUTH-006 Authentication Check (Login Session 확인·갱신)

| 항목 | 내용 |
|---|---|
| Related Use Case | UC-AUTH-010 Authentication Check |
| Purpose | 로그인이 필요한 모든 요청(USER, MEAL, INTAKE)을 유효한 Login Session과 본인 데이터 범위에서만 처리하고, App을 다시 열 때 재로그인 없이 사용하게 한다. |
| Actors | User, System |
| Preconditions | S1 App이 설치되어 있다. |
| Trigger | User가 App을 실행·복귀하거나 로그인이 필요한 기능을 요청한다. |

**Main Flow**
1. System이 기기에 저장된 Login Session을 확인한다.
2. Server System이 요청마다 Login Session의 유효성을 확인한다.
3. Server System이 요청 대상 데이터가 Login Session의 Account 소유인지 확인한다 (CR-02).
4. 요청한 Scenario를 계속 진행한다.

**Alternative Flow**
- 2a. Login Session이 곧 만료되거나 만료되었지만 갱신 가능하면, System이 User 조작 없이 갱신하고 원래 요청을 다시 보낸다 (갱신 방식·재전송 횟수 TBD, TASK-00000006).

| Entity | Before State | Action | After State |
|---|---|---|---|
| Login Session | 유효 / 만료(갱신 가능) | 확인 / 갱신 | 유효 |

**Business Rules**
- 모든 User 기능은 로그인 후에만 사용한다 (CR-01, WA-05).
- User는 자신의 Account 데이터만 조회·변경한다 (CR-02).
- 다른 User 데이터 요청은 "대상 없음"과 같은 응답으로 거부해 존재 여부를 드러내지 않는다 (UC-AUTH-010 E2).

**Related Scenarios**
- Platform : [SCN-MOBILE-AUTH-003](../mobile/authentication.md) App 실행·Foreground 복귀 시 확인
- Failure : [SCN-ERR-AUTH-011](../error/authentication.md) Login Session 만료·무효, SCN-ERR-AUTH-012 삭제된 Account, [SCN-ERR-AUTHZ-001](../error/authorization.md) 타인 데이터 접근

**Notes** : 한 Account로 여러 기기에서 동시에 로그인할 수 있다 (WA-28). Login Session은 기기별로 발급·무효화된다.

---

## Failure Checklist (지침서 20절)

| 항목 | AUTH-001 | AUTH-002 | AUTH-003 | AUTH-004 | AUTH-005 | AUTH-006 |
|---|---|---|---|---|---|---|
| Network Failure | NETWORK-001 | NETWORK-001 | NETWORK-001 | NETWORK-001 | 3a (기기 측 완료) | NETWORK-001 |
| Authentication Failure | AUTH-001, 003 | N/A | AUTH-007, 008 | AUTH-009 | N/A | AUTH-011, 012 |
| Permission Denied | N/A | N/A | N/A | N/A | N/A | AUTHZ-001 |
| Invalid Input | AUTH-003 | AUTH-006 | AUTH-007 | AUTH-006 | N/A | N/A |
| Missing Input | AUTH-004 (동의 없음) | AUTH-006 | AUTH-007 | AUTH-006 | N/A | N/A |
| Duplicate Request | BACKEND-AUTH-001 (연결 Account 재사용) | AUTH-005, 014 | N/A | AUTH-014 | 반복 로그아웃: 결과 동일 | 2a 갱신 |
| Resource Not Found | N/A | N/A | AUTH-007 | AUTH-013 | N/A | AUTH-012 |
| State Conflict | N/A | AUTH-009 | AUTH-008 | AUTH-009 | N/A | AUTH-011 |
| Server Error | SYSTEM-001 | SYSTEM-001 | SYSTEM-001 | SYSTEM-001 | 3a | SYSTEM-001 |
| External API Failure | AUTH-002 | AUTH-010 | N/A | AUTH-010 | N/A | N/A |
| Timeout | AUTH-002, NETWORK-002 | NETWORK-002 | NETWORK-002 | NETWORK-002 | 3a | NETWORK-002 |
| Retry | User 수동 | User 수동 (재발송) | User 수동 | User 수동 | N/A | 자동 갱신 (횟수 TBD) |
| Partial Failure | N/A (단일 대상) | AUTH-010 (Account 생성, 메일 실패) | N/A | N/A | 3a | N/A |
| Concurrent Request | BACKEND-AUTH-001 (첫 로그인 동시 요청) | AUTH-005 | N/A | Link 재사용 TBD | N/A | 여러 기기 동시 Login Session 허용 (WA-28) |

(표의 ID는 `SCN-ERR-` 또는 `SCN-` 접두어를 생략한 것이다.)
