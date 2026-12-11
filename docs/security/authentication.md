# 밥심로그 Authentication 정책

- 작성 : TASK-00000006 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/security.md` 12 ~ 23절, 109절, 114절
- 상위 문서 : [security-policy.md](security-policy.md) (자산 ASSET, Actor SA, Trust Boundary TB 정의), 위협 TH는 [threat-model.md](threat-model.md)
- 기준 : 사용자 결정(D) > `PLAN/Require.md` > 작업 가정(WA). 이 단계에서 정한 수치는 보안 가정(ASSUMPTION-SEC, [assumptions.md](assumptions.md))이며 사용자 확인(Q-46) 전까지 설계 기준으로 쓴다.
- Token 형식(서명 Token / 불투명 값), Library, 저장 방식은 Architecture(TASK-00000007)·보안 Architecture(TASK-00000009)에서 정한다. 이 문서는 **무엇을 만족해야 하는가**만 정한다.
- Related Features : Feature 설계(TASK-00000008) 전이므로 모든 정책의 Feature 연결은 TBD이다. 연결은 [security-traceability.md](security-traceability.md)에서 이후 갱신한다.
- 모든 정책의 Status는 `Draft`이다.

---

## 1. Overview

```mermaid
flowchart TB
    subgraph HUMAN["사람 Identity"]
        U["SA-02 User<br/>SNS Login / Email Login"]
        OP["SA-03 Operator<br/>Host 관리 접근 (App 안 관리 기능 없음)"]
    end
    subgraph SYSID["시스템 Identity"]
        APP["SA-04 S1 App<br/>(신뢰하지 않는 Client)"]
        SRV["SA-05 Server System"]
        BG["SA-06 Server 내부 배경 처리"]
    end
    subgraph EXT["외부 시스템"]
        IDP["SA-08 SNS Identity Provider"]
        AI["SA-07 AI Food Recognition Service"]
        MAIL["SA-09 Email 시스템"]
    end
    U -->|"Login Session (SEC-SESS-*)"| SRV
    APP -->|"SNS 인증 결과 전달 → Server 검증 (SEC-AUTHN-003)"| SRV
    SRV -->|"서버 Credential (SEC-AUTHN-019)"| AI
    SRV -->|"서버 Credential"| MAIL
    SRV -->|"Token 검증·연결 해제"| IDP
    SRV -->|"Database Credential (SEC-AUTHN-018)"| DB[("Database")]
    BG -->|"Database Credential"| DB
    OP -->|"개인 Host 접속 Credential (SEC-AUTHN-017)"| HOST["Host (Test / Stage / Pub)"]
```

- 사람(User, Operator), 내부 시스템, 외부 시스템의 인증을 **서로 다른 방식**으로 다룬다 (지침서 13절).
- Device(IoT 등 관리 기기)는 없다. User 휴대폰은 관리 대상 Device가 아니라 S1 App이 설치된 User 기기이며 [device-security.md](device-security.md)에서 다룬다.

## 2. Identity Types

### 2.1 Human User (SA-02)
| 항목 | 정책 |
|---|---|
| Login Identifier | SNS Login : SNS Identity Provider가 준 고유 식별자 (Email 아님, SEC-AUTHN-004) / Email Login : 정규화한 Email 주소 (SEC-AUTHN-005) |
| Credential Type | SNS Login : SNS 인증 결과(Server 검증) / Email Login : 비밀번호 |
| Login Method | Android : Google·Kakao·Email, iOS : Google·Apple·Kakao·Email (WA-02, WA-27) |
| MFA | 적용하지 않음 (SEC-AUTHN-016) |
| Session | 기기별 Login Session (SEC-SESS-001 ~ 008) |

### 2.2 Administrator
Not Applicable — 관리자 Web·관리자 Role이 없다 (WA-06, OUT-11). 운영 작업은 Operator가 Host에서 Script·Database로 수행한다.

### 2.3 Operator (SA-03)
App 안 계정이 없다. Host 접속 Credential로만 인증한다 (SEC-AUTHN-017).

### 2.4 Device
Not Applicable — 밥심로그는 관리 대상 Device(IoT, 매장 단말 등)를 두지 않는다. Device Credential·Provisioning이 없다 (지침서 21·22절 해당 없음). User 기기의 Login Session 보관은 SEC-DEVICE-001.

### 2.5 Internal Service (SA-05, SA-06)
Server System 내부 구성 요소(API 처리, 배경 처리, Database, Meal Photo 저장소) 사이 인증 (SEC-AUTHN-018).

### 2.6 External System (SA-07 ~ SA-09)
Server System이 외부 시스템을 호출할 때의 인증과 상대 확인 (SEC-AUTHN-019, SEC-AUTHN-020). 밥심로그를 호출하는 외부 API Consumer(공개 API, Webhook)는 없다.

## 3. Authentication Matrix (지침서 114절)

| Actor | Authentication Required | Credential Type | Session / Token | MFA |
|---|---|---|---|---|
| SA-01 Anonymous | 인증 전 허용 기능만 (SEC-AUTHN-001 표) | 없음 | 없음 | N/A |
| SA-02 User (SNS Login) | Yes | SNS 인증 결과 (Server 검증) | Login Session (사용 Credential + 갱신 Credential) | No (SEC-AUTHN-016) |
| SA-02 User (Email Login) | Yes | Email + 비밀번호 | Login Session | No (SEC-AUTHN-016) |
| Web 안내 페이지 이용자 | Email Link 소지 확인 | Email Link 값 (1회용) | 없음 (Link 처리 단위) | N/A |
| SA-03 Operator | Yes (Host 접속) | 개인 Host 접속 Credential (키 방식 권장) | SSH 접속 단위 | 키 방식 권장, 추가 요소 TBD (OQ-SEC-006) |
| SA-05 / SA-06 Server 내부 | Yes (Database·저장소) | 환경별 Database Credential | 연결 단위 | N/A |
| Server → 외부 시스템 | Yes | 외부 서비스 API Credential (SECRET 인벤토리) | 요청 단위 | N/A |

---

## 4. Authentication 정책

### SEC-AUTHN-001 보호 기능 인증 필수

| 항목 | 내용 |
|---|---|
| Purpose | 인증되지 않은 요청이 User 데이터와 비용이 드는 기능(AI 호출)에 접근하지 못하게 한다. |
| Applies To | Server System 모든 요청 (S1 App, Web 안내 페이지) |
| Actors | SA-01, SA-02 |
| Policy | 아래 "인증 전 허용 요청" 외의 모든 요청은 유효한 Login Session이 있어야 처리한다. 허용 목록에 없는 새 요청은 기본으로 인증이 필요하다 (Default Deny, SEC-AUTHZ-001). |
| Allowed (인증 전 허용 요청) | ① SNS Login ② Email Sign Up ③ Email Login ④ 인증 메일 재발송 ⑤ 비밀번호 재설정 요청 ⑥ Email Link 처리(인증 완료, 새 비밀번호 저장)와 Web 안내 페이지 ⑦ Health Check 공개 부분(SEC-API-007) ⑧ 서비스 이용약관·개인정보 처리 방침 열람 ⑨ 최소 지원 App 버전 확인(FR-COM-003) |
| Denied | Login Session 없음·만료(갱신 불가)·무효, `PENDING_VERIFICATION`·`DELETING` Account의 요청 |
| Controls | 요청 단위 인증 확인, 인증 전 허용 목록의 명시적 관리, 허용 요청에도 Rate Limit 적용 (SEC-APP-006) |
| Threats | TH-02, TH-03, TH-17 |
| Related | NFR-SEC-001, FR-AUTH-014, BR-AUTH-015, AS-01, WA-05, CR-01 |
| Verification | TEST-SEC-001 (인증 필요 요청 전수에 Login Session 없이 요청 → 모두 거부) |
| Status | Draft |

### SEC-AUTHN-002 Identity 유형 분리

| 항목 | 내용 |
|---|---|
| Purpose | 사람·내부 시스템·외부 시스템에 같은 Credential을 쓰지 않아 하나의 유출이 전체로 번지지 않게 한다. |
| Applies To | 모든 Identity (2절) |
| Policy | User Credential, Operator Credential, Server 내부 Credential, 외부 서비스 Credential은 서로 다른 값·다른 보관 위치를 가진다. User Login Session으로 운영 기능을 호출할 수 없고, App 안에는 운영 기능이 없다 (WA-06). |
| Denied | 공용 계정, Operator가 User Account로 운영 작업 수행, Server Credential을 S1 App에 포함 (SEC-SECRET-004) |
| Related | NFR-SEC-008, NFR-SEC-009, WA-06 |
| Verification | TEST-SEC-030 (App 패키지 검사), 문서 검토 |
| Status | Draft |

### SEC-AUTHN-003 SNS 인증 결과 검증

| 항목 | 내용 |
|---|---|
| Purpose | 위조·재사용·다른 App용 SNS 인증 결과로 다른 사람 Account에 로그인하는 것을 막는다. |
| Applies To | SNS Login (Google, Apple(iOS만), Kakao), Account Deletion 재인증 (SEC-AUTHN-014) |
| Actors | SA-02, SA-04, SA-08 |
| Policy | Server System은 S1 App이 전달한 SNS 인증 결과를 **Server에서** 검증한 뒤에만 Account를 식별한다. 검증 항목 : ① 발급자가 해당 SNS Identity Provider ② 대상이 밥심로그 App(App별 Client 식별자) ③ 만료 전 ④ 서명·무결성(Provider가 제공하는 방식) ⑤ 로그인 요청에 묶인 1회용 값(Provider가 지원하는 경우 nonce 등) 일치. **같은 인증 결과의 재사용은 허용하지 않는다** (FR-AUTH-002 TBD 결정). |
| Allowed | 검증을 모두 통과한 인증 결과 1회 |
| Denied | 만료, 서명 불일치, 다른 App용, 1회용 값 불일치, 이미 사용한 인증 결과, Android에서 Apple Login 요청(WA-27) |
| Controls | Provider 공개 키·검증 API 사용 (방식은 Architecture), 사용한 인증 결과 식별 값 기록(유효 기간 동안), 실패 시 Account 생성·변경 없음 |
| Threats | TH-05, TH-04 |
| Related | FR-AUTH-002, BR-AUTH-002, SCN-BACKEND-AUTH-001, SCN-ERR-AUTH-003, NFR-AUDIT-003 |
| Verification | TEST-SEC-003 (만료·변조·다른 App용·재사용 인증 결과 → 거부, Account 변경 없음) |
| Status | Draft |

### SEC-AUTHN-004 SNS Account 식별 기준

| 항목 | 내용 |
|---|---|
| Purpose | Email 일치만으로 다른 Login Method의 Account에 들어가는 Account Takeover를 막는다. |
| Policy | SNS Login Account는 SNS Identity Provider별 고유 식별자로만 식별한다. SNS가 준 Email은 Account 식별·연결에 쓰지 않는다. 같은 Email이어도 Login Method가 다르면 별도 Account다 (WA-23). |
| Denied | Email이 같다는 이유의 자동 연결, Client가 보낸 식별자 그대로 사용(검증된 인증 결과 안의 값만 사용) |
| Related | FR-AUTH-004, BR-AUTH-003, BR-AUTH-004, WA-23 |
| Verification | TEST-SEC-004 |
| Status | Draft |

### SEC-AUTHN-005 Email 주소 정규화·형식

| 항목 | 내용 |
|---|---|
| Purpose | 대소문자·공백 차이로 같은 Email의 Account가 둘 생기거나 제한(SEC-AUTHN-009, 012)을 우회하는 것을 막는다. |
| Policy | Email 주소는 앞뒤 공백을 제거하고 **대소문자를 구분하지 않고** 비교한다(저장·비교용 정규화 값 사용). 전체 길이는 최대 254자(RFC 5321 경로 길이 기준)이며 BR-AUTH-006 형식을 만족해야 한다. 표시용 원문 보관 여부는 Database 설계에서 정한다. |
| Denied | 254자 초과, 형식 위반, 제어 문자 포함 |
| Related | BR-AUTH-005, BR-AUTH-006, value-objects.md Email Address (대소문자 TBD 해소), NFR-SEC-013 |
| Verification | TEST-SEC-005 (대소문자만 다른 Email 가입 → 중복으로 처리) |
| Status | Draft |

### SEC-AUTHN-006 비밀번호 규칙

| 항목 | 내용 |
|---|---|
| Purpose | 추측·사전 공격에 약한 비밀번호를 막되 User가 긴 Passphrase를 쓸 수 있게 한다. |
| Applies To | Email Sign Up, 새 비밀번호 설정 (App, Web 안내 페이지) |
| Policy | (ASSUMPTION-SEC-001, NIST SP 800-63B 기준) ① 길이 **8자 이상 64자 이하** ② 문자 종류 조합을 강제하지 않는다 ③ 공백·Unicode 허용 ④ Email 주소와 같은 비밀번호 금지 ⑤ 흔히 쓰이거나 유출된 비밀번호 목록에 있는 값 거부 (Should, 목록 출처는 Architecture) ⑥ 주기적 강제 변경 없음. 최종 검증은 Server System이 한다 (App 검사는 편의용). |
| Denied | 8자 미만, 64자 초과, Email과 동일, 거부 목록 포함 |
| Controls | Server 측 규칙 검사, 거부 사유 안내 (규칙만 안내, 거부 목록 내용은 노출 안 함) |
| Threats | TH-01, TH-02 |
| Related | BR-AUTH-007, FR-AUTH-005, FR-AUTH-011, UC-AUTH-002, UC-AUTH-004, SCN-ERR-AUTH-006, WA-19 |
| Verification | TEST-SEC-006 |
| Status | Draft (값은 Q-46 확인 대기) |

### SEC-AUTHN-007 비밀번호 저장

| 항목 | 내용 |
|---|---|
| Purpose | Database·Backup이 유출되어도 비밀번호 원문을 알 수 없게 한다. |
| Policy | 비밀번호는 Account별 Salt를 쓰는 **느린 단방향(적응형) Hash**로만 저장한다. 복호화 가능한 암호화·평문·빠른 일반 Hash 저장은 금지한다. 알고리즘·비용 값은 보안 Architecture에서 정하고, 비용 값을 올릴 수 있게(로그인 시 재Hash) 설계한다. 비밀번호는 Log·응답·Audit에 기록하지 않는다. |
| Denied | 평문, 가역 암호화, Salt 없는 Hash, Log 기록 |
| Threats | TH-01, TH-21, TH-24 |
| Related | NFR-SEC-004, value-objects.md Password Credential |
| Verification | TEST-SEC-007 (Database에서 원문 검색 불가, Log 검색 결과 없음) |
| Status | Draft |

### SEC-AUTHN-008 인증 실패 응답과 Account 존재 비노출

| 항목 | 내용 |
|---|---|
| Purpose | 응답 차이로 가입 Email 목록을 알아내는 Account Enumeration을 막는다. |
| Applies To | Email Login, 비밀번호 재설정 요청, Email Sign Up, 인증 메일 재발송 |
| Policy | ① Email Login 실패는 Email·비밀번호 중 무엇이 틀렸는지 구분하지 않는다. ② `PENDING_VERIFICATION` Account의 "Email 인증 필요" 안내는 **비밀번호가 맞은 경우에만** 보여 주고, 틀리면 일반 실패와 같다 (FR-AUTH-009 TBD 결정). ③ 비밀번호 재설정 요청 응답은 Account 존재와 관계없이 같다. ④ **Email Sign Up 단계에서도 Email 존재를 노출하지 않는다** : 이미 가입된 Email이면 새 Account를 만들지 않고 화면에는 새 가입과 같은 "인증 메일을 확인하세요" 안내를 보여 주며, 해당 Email로 "이미 가입된 Email, 로그인·비밀번호 재설정 안내" 메일을 보낸다 (NFR-SEC-005 TBD 결정, OQ-SEC-002 / Q-47 확인 대기). ⑤ 응답 시간 차이도 최소화한다(존재하지 않는 경우에도 같은 처리 비용, Should). |
| Allowed | 실패 사유 코드는 Server 내부 Audit에만 기록 (SEC-AUDIT-001) |
| Denied | "가입되지 않은 Email", "비밀번호가 틀림" 등 구분 안내, 가입 화면의 "이미 가입된 Email" 즉시 안내 |
| Threats | TH-06 |
| Related | NFR-SEC-005, FR-AUTH-008 ~ 010, BR-AUTH-012, BR-AUTH-013, SCN-ERR-AUTH-005(후속 반영 필요), SCN-ERR-AUTH-007, SCN-ERR-AUTH-013 |
| Verification | TEST-SEC-008 (존재·비존재 Email의 응답 문구·상태 비교) |
| Status | Draft — ④는 기존 Scenario(SCN-ERR-AUTH-005)와 다르다. Security Policy Conflict SPC-01 ([open-questions.md](open-questions.md)) |

### SEC-AUTHN-009 로그인 반복 실패 제한

| 항목 | 내용 |
|---|---|
| Purpose | Email Login의 Brute Force·Credential Stuffing을 막으면서 다른 사람이 User를 오래 잠그는 DoS를 줄인다. |
| Policy | (ASSUMPTION-SEC-002, OWASP Authentication Cheat Sheet 기준) ① 같은 Email(정규화 값)에 **연속 5회 실패하면 15분 동안** 그 Email의 로그인을 받지 않는다. 대기 중에는 올바른 비밀번호로도 실패 응답(NFR-SEC-006 AC-1). 성공하면 연속 실패 수를 0으로 되돌린다. ② 같은 요청 출처(IP 등)에서 여러 Email로 반복 실패하면 출처 단위 제한을 함께 적용한다 (값은 보안 Architecture, 기본 시간당 상한 방식). ③ 대기 안내는 Account 존재 여부를 드러내지 않는다 (없는 Email도 같은 횟수 계산·같은 안내). ④ 영구 잠금은 하지 않는다 (DoS 방지). ⑤ 비밀번호 재설정 완료 시 연속 실패 수를 0으로 되돌린다. |
| Denied | 대기 시간 중 로그인, 출처 단위 상한 초과 요청 |
| Controls | 실패 카운터(Email 정규화 값의 Keyed Hash 기준 — Email 원문 미보관), 출처 단위 Rate Limit (SEC-APP-006), 보안 이벤트 기록·감시 (AUDIT-AUTH-003, SEC-MON-001) |
| Threats | TH-02, TH-25 |
| Related | NFR-SEC-006, BR-AUTH-014, UC-AUTH-003, SCN-ERR-AUTH-007 |
| Verification | TEST-SEC-009 (6번째 시도부터 15분간 거부, 출처 단위 제한, 비존재 Email 응답 동일) |
| Status | Draft (값은 Q-46 확인 대기) |

### SEC-AUTHN-010 Email Link 발급·유효성·재사용

| 항목 | 내용 |
|---|---|
| Purpose | Email Link를 추측·재사용·가로채기로 남의 Account를 인증하거나 비밀번호를 바꾸는 것을 막는다. |
| Applies To | `EMAIL_VERIFICATION`, `PASSWORD_RESET` Email Link (App, Web 안내 페이지) |
| Policy | ① Link 값(`linkId` 또는 Link 안의 비밀 값)은 **암호학적으로 안전한 난수 128bit 이상**이며 Server에는 원문이 아닌 Hash로만 저장한다 (domain-model `linkId` 방식 TBD 해소). ② 유효 기간 (ASSUMPTION-SEC-005) : Email 인증 **24시간**, 비밀번호 재설정 **1시간**. ③ 용도가 맞을 때만 처리한다. ④ **1회만 처리**한다 : 처리 성공 시 `USED`, 이후 같은 Link는 무효 안내. ⑤ **재발송·재요청하면 같은 Account·같은 용도의 이전 `ISSUED` Link는 모두 `SUPERSEDED`(무효)** 가 되고 가장 최근 Link만 유효하다 (OQ-DOMAIN-012 결정). ⑥ 변조·형식 오류 Link는 거부한다. ⑦ 무효 Link 안내는 사유(만료·사용됨·대체됨·없음)를 구분하지 않고 "유효하지 않은 Link, 다시 요청" 하나로 보여 준다. ⑧ 비밀번호 재설정 Link를 열어 화면을 보여 주는 것만으로는 `USED`가 되지 않고, 새 비밀번호 저장 성공 시 `USED`가 된다. ⑨ Link 값은 Log·Audit·Analytics·Referer로 새지 않게 한다 (SEC-APP-010 Referrer 정책). |
| Allowed | `ISSUED` 상태, 기한 전, 용도 일치, 대상 Account가 `PENDING_VERIFICATION`(인증) 또는 `ACTIVE` Email Login Account(재설정) |
| Denied | 만료, `USED`, `SUPERSEDED`, 용도 불일치, 대상 Account `DELETING`·삭제됨, 변조 |
| Controls | 1회 처리 원자성(같은 Link 동시 처리 시 하나만 성공), Hash 저장, 기한 확인, 상태 전이 기록 |
| Threats | TH-07 |
| Related | NFR-SEC-012, FR-AUTH-006, FR-AUTH-007, FR-AUTH-011, BR-AUTH-010, state-transition.md 3절(Email Link), SCN-ERR-AUTH-009, OQ-DOMAIN-012, WA-41 |
| Verification | TEST-SEC-010 (만료·재사용·대체된·변조 Link 거부, 동시 2회 처리 시 1회만 성공) |
| Status | Draft (기간은 Q-46 확인 대기) |

```mermaid
stateDiagram-v2
    [*] --> ISSUED: 발급 (가입, 재발송, 재설정 요청)
    ISSUED --> USED: 처리 성공 (인증 완료 / 새 비밀번호 저장)
    ISSUED --> EXPIRED: 유효 기간 경과 (24시간 / 1시간)
    ISSUED --> SUPERSEDED: 같은 Account·같은 용도의 새 Link 발급
    USED --> [*]
    EXPIRED --> [*]
    SUPERSEDED --> [*]
```

### SEC-AUTHN-011 Email Link 처리와 현재 로그인 상태 분리

| 항목 | 내용 |
|---|---|
| Purpose | 기기에 로그인된 Account와 Link 대상 Account가 다를 때 잘못된 Account에 결과가 적용되거나 자동 전환되는 것을 막는다. |
| Policy | Email Link 처리는 **Link 대상 Account에만** 적용하고 기기의 현재 Login Session과 무관하다. 로그인 상태에서 다른 Account의 Link를 열면 ① 인증 Link : 대상 Account 인증만 완료하고 현재 로그인은 그대로 둔다 ② 재설정 Link : 새 비밀번호 입력·저장은 대상 Account에 적용하고, 현재 로그인 Account는 바꾸지 않는다 ③ 어떤 경우에도 Link 처리로 자동 로그인·Account 전환을 하지 않는다 (WA-19, OQ-010). 화면에는 대상 Account의 Email을 마스킹해 보여 준다 (SEC-DATA-004 규칙). |
| Denied | Link 처리 결과로 Login Session 발급, 현재 로그인 Account에 결과 적용 |
| Related | FR-AUTH-012 (TBD 결정), SCN-MOBILE-AUTH-002 |
| Verification | TEST-SEC-011 |
| Status | Draft |

### SEC-AUTHN-012 메일 발송 요청 제한

| 항목 | 내용 |
|---|---|
| Purpose | 메일 폭탄(특정 사람에게 대량 발송), 발송 비용·평판 훼손, Enumeration 보조를 막는다. |
| Applies To | 인증 메일 발송·재발송, 비밀번호 재설정 메일, 이미 가입 안내 메일(SEC-AUTHN-008 ④) |
| Policy | (ASSUMPTION-SEC-003) ① 같은 Email(정규화 값)·같은 용도로 **최소 간격 60초**, **1시간 최대 5회**, **24시간 최대 10회** ② 같은 요청 출처의 전체 발송 요청도 기간당 상한을 둔다(값은 보안 Architecture) ③ 제한 초과 시 발송하지 않고 "잠시 후 다시 시도" 안내 — 안내는 Account 존재와 무관하게 같다 ④ 존재하지 않는 Email에 대한 요청도 같은 횟수로 계산한다. |
| Denied | 간격·횟수 초과 발송 |
| Controls | Email 기준 카운터(원문 미보관), 출처 기준 Rate Limit, 보안 이벤트 기록 (AUDIT-AUTH-008) |
| Threats | TH-08, TH-06 |
| Related | NFR-SEC-007, BR-AUTH-011, FR-AUTH-007, FR-AUTH-010, SCN-ERR-AUTH-014 |
| Verification | TEST-SEC-012 |
| Status | Draft (값은 Q-46 확인 대기) |

### SEC-AUTHN-013 비밀번호 재설정 후 처리

| 항목 | 내용 |
|---|---|
| Purpose | 탈취된 Login Session이 비밀번호를 바꾼 뒤에도 남아 있는 것을 막는다. |
| Policy | 새 비밀번호 저장이 성공하면 ① 해당 Account의 **모든 Login Session을 무효화**(`REVOKED`, `revokedReason = PASSWORD_RESET`)한다 (FR-AUTH-011·BR-AUTH-021 TBD 결정, UC-AUTH-004 잠정 흐름 확정) ② 같은 Account의 다른 `PASSWORD_RESET` Link를 `SUPERSEDED`로 바꾼다 ③ 로그인 반복 실패 수를 0으로 되돌린다 ④ 비밀번호가 변경되었음을 해당 Email로 알린다 (Should, 본인이 아닌 경우 대응 안내 포함) ⑤ 자동 로그인하지 않고 Email Login으로 안내한다. |
| Related | FR-AUTH-011, BR-AUTH-021, UC-AUTH-004, domain-model `revokedReason`, state-transition.md 2절 |
| Verification | TEST-SEC-013 (재설정 후 다른 기기 Login Session 요청 거부) |
| Status | Draft |

### SEC-AUTHN-014 Account Deletion 재인증

| 항목 | 내용 |
|---|---|
| Purpose | 잠금 해제된 채 분실·도난된 기기나 탈취된 Login Session으로 되돌릴 수 없는 Account Deletion이 실행되는 것을 막는다. |
| Applies To | Account Deletion 최종 확인 (UC-USER-002) |
| Policy | Account Deletion은 최종 확인 직전에 **재인증을 요구**한다 (FR-USER-003·BR-USER-004 TBD 결정). Email Login : 현재 비밀번호 재입력 / SNS Login : 같은 SNS 계정으로 다시 인증(SEC-AUTHN-003 검증, 인증된 SNS 식별자가 Account와 같아야 함). 재인증 결과는 **그 Login Session의 Account Deletion 1회에만, 5분 동안** 유효하다 (ASSUMPTION-SEC-006). SNS 재인증에서 받은 값은 SNS 연결 해제(SEC-PRIV-007, FR-USER-005)에 사용할 수 있다. 재인증 실패는 로그인 반복 실패 제한(SEC-AUTHN-009)과 같은 기준으로 계산한다. |
| Denied | 재인증 없이 삭제 시작, 다른 SNS 계정으로 재인증, 5분 경과 후 삭제 요청 |
| Threats | TH-03, TH-27 |
| Related | FR-USER-003, BR-USER-004, UC-USER-002 A2, SCN-ERR-USER-004, SCN-BACKEND-USER-001 |
| Verification | TEST-SEC-014 |
| Status | Draft |

### SEC-AUTHN-015 미인증 Account 처리

| 항목 | 내용 |
|---|---|
| Purpose | 소유 확인 없는 Email로 Account를 쓰거나, 남의 Email로 만든 미인증 Account가 계속 남아 개인정보(Email)를 보관하는 것을 막는다. |
| Policy | `PENDING_VERIFICATION` Account에는 Login Session을 발급하지 않는다. 가입 후 **7일**이 지나도록 인증하지 않은 Account는 자동 삭제한다 (WA-47). 자동 삭제는 Account Deletion Record를 남기지 않는다(User 데이터가 없음, Database 설계에서 확인). |
| Related | FR-AUTH-009, BR-AUTH-009, BR-AUTH-020, WA-47 |
| Verification | TEST-SEC-015 |
| Status | Draft |

### SEC-AUTHN-016 MFA

| 항목 | 내용 |
|---|---|
| Purpose | 다요소 인증 필요성을 명시적으로 판단한다. |
| Policy | User에게 MFA를 **적용하지 않는다**. 근거 : 관리자 기능 없음(WA-06), 결제 없음(D-04), SNS Login은 Identity Provider의 보안(2단계 인증 등)을 따르고, Email Login은 SEC-AUTHN-006·009와 Account Deletion 재인증(SEC-AUTHN-014)으로 보완한다. 관리자 Web·결제 도입 시 다시 검토한다. Operator는 App 계정이 없으며 Host 접속 강화는 SEC-AUTHN-017. |
| Related | 지침서 18절 |
| Status | Draft (Not Required) |

### SEC-AUTHN-017 Operator 인증 (Host 관리 접근)

| 항목 | 내용 |
|---|---|
| Purpose | Host·Database·Backup 전체 권한을 가진 운영 접근을 보호한다. |
| Applies To | Test Host, Stage Host, Pub Host의 SSH/파일 복사 접근 (TC-06) |
| Actors | SA-03 |
| Policy | ① Host 접속 Credential은 Operator 개인 것이며 공용 계정을 쓰지 않는다 ② 운영 계정은 원격 Root 직접 로그인을 쓰지 않고 필요한 경우만 권한 상승한다 ③ **키 방식 인증을 권장**(Should)하며, 비밀번호 방식을 쓰는 동안 비밀번호는 `env.<환경>.local`에만 둔다 (AGENTS.md) ④ 환경마다 다른 Credential을 쓴다 (SEC-SECRET-003) ⑤ Pub Host 관리 접근은 허용한 출처에서만 가능해야 한다 (SEC-NET-004) ⑥ 접속·배포 실행은 기록한다 (SEC-AUDIT-007). |
| Denied | 공용 계정, 저장소·문서·Log의 접속 정보, 다른 환경 Credential 재사용 |
| Threats | TH-29, TH-20, TH-18 |
| Related | NFR-SEC-008, NFR-DEPLOY-003, constraints.md TC-06, AGENTS.md |
| Verification | TEST-SEC-031 (저장소·Package Secret 검색), 운영 설계 점검표 |
| Status | Draft (키 방식 전환 여부 OQ-SEC-006) |

### SEC-AUTHN-018 Server 내부 구성 요소 인증

| 항목 | 내용 |
|---|---|
| Purpose | 같은 Host 안이라는 이유로 Database·저장소를 무인증으로 열지 않는다 (내부 Network 자동 신뢰 금지). |
| Policy | ① Database 접속에는 항상 Credential이 필요하다 ② Application이 쓰는 Database 계정은 Database 관리 권한(사용자 생성, 확장 설치 등)이 없는 최소 권한 계정이다 ③ Schema 변경용 계정을 따로 두는 것을 권장한다(Should, Architecture) ④ Database 기본 관리 계정의 기본 비밀번호를 쓰지 않는다 (SEC-OPS-002) ⑤ 내부 구성 요소 사이 통신은 내부 Network로 제한한다 (SEC-NET-003). 같은 Host 내부 통신의 암호화는 필수가 아니다 (EXC 아님 — Host 밖으로 나가지 않는 통신, SEC-NET-005). |
| Threats | TH-20, TH-10 |
| Related | NFR-SEC-008, TC-05 |
| Verification | TEST-SEC-032 (Credential 없이 Database 접속 시도 거부, Application 계정 권한 확인) |
| Status | Draft |

### SEC-AUTHN-019 외부 시스템 호출 인증

| 항목 | 내용 |
|---|---|
| Purpose | 외부 서비스 Credential 유출과 가짜 상대(중간자)로의 데이터 전송을 막는다. |
| Applies To | AI Food Recognition Service, SNS Identity Provider(검증·연결 해제), Email 시스템 |
| Policy | ① 외부 서비스 Credential은 Server System에만 있다 (NFR-SEC-009) ② 모든 외부 호출은 TLS이며 인증서와 Host 이름을 검증한다 (검증 끄기 금지) ③ Credential은 서비스별·환경별로 분리하고, 제공자가 지원하면 권한 범위·사용량 상한을 최소로 설정한다 ④ 호출 시간 한도를 둔다 (NFR-REL-008) ⑤ 외부 응답은 신뢰하지 않는 입력으로 검증한다 (SEC-APP-008). |
| Threats | TH-18, TH-19, TH-15 |
| Related | NFR-SEC-009, NFR-SEC-003, NFR-REL-008, WA-09, WA-18 |
| Verification | TEST-SEC-030, TEST-SEC-033 (인증서 검증 실패 상대와 통신 거부) |
| Status | Draft |

### SEC-AUTHN-020 발송 메일 위조 방지

| 항목 | 내용 |
|---|---|
| Purpose | 밥심로그를 사칭한 가짜 인증·재설정 메일(Phishing)과 정상 메일의 스팸 분류를 줄인다. |
| Policy | 인증·재설정 메일은 밥심로그 발송 Domain에서 보내며, 발송 Domain에 발신 인증(SPF, DKIM, DMARC)을 설정한다. 메일 본문 Link는 밥심로그 Domain(Pub Host HTTPS 주소)만 가리키고, 메일에 비밀번호·Login Session을 넣지 않는다. Email 시스템(발송 서비스)은 Architecture에서 정한다. |
| Threats | TH-07, TH-01 |
| Related | ACT-05, FR-AUTH-006, FR-AUTH-010 |
| Verification | 배포 전 발송 Domain 설정 확인 (운영 설계), TEST-SEC-012 |
| Status | Draft (발송 Domain TBD, OQ-SEC-006) |

---

## 5. Session / Token 정책

Login Session은 기기별로 발급하며 두 가지 Credential로 구성한다고 정의한다 (형식은 Architecture).

- **사용 Credential** : 기능 요청에 붙이는 짧은 수명의 값 (`expiresAt`)
- **갱신 Credential** : 사용 Credential을 다시 받기 위한 값 (`renewableUntil`). 1회용이며 갱신할 때마다 바뀐다.

```mermaid
sequenceDiagram
    participant App as S1 App
    participant Srv as Server System
    App->>Srv: 로그인 (SNS 인증 결과 또는 Email·비밀번호)
    Srv-->>App: 사용 Credential (1시간) + 갱신 Credential (30일)
    App->>Srv: 기능 요청 + 사용 Credential
    Srv-->>App: 처리 결과
    Note over App,Srv: 사용 Credential 만료
    App->>Srv: 갱신 요청 + 갱신 Credential
    Srv->>Srv: 갱신 Credential 확인 후 폐기, 새 값 발급 (Rotation)
    Srv-->>App: 새 사용 Credential + 새 갱신 Credential (30일 다시 시작)
    App->>Srv: 원래 요청 1회 재전송
    Note over App,Srv: 이미 폐기된 갱신 Credential이 다시 오면 탈취로 보고 그 Login Session 전체를 REVOKED
```

### SEC-SESS-001 Login Session 발급

| 항목 | 내용 |
|---|---|
| Purpose | 인증에 성공한 `ACTIVE` Account에만, 추측할 수 없는 기기별 Login Session을 준다. |
| Policy | ① 인증 성공 + Account `ACTIVE`일 때만 발급 ② 로그인마다 새 Login Session(기기별) 발급, 이전 값 재사용 금지 ③ Credential 값은 128bit 이상 무작위성 또는 Server 서명으로 위조할 수 없어야 한다 ④ Login Session에는 Account 식별자 외 개인정보(Email 등)를 넣지 않는다 (서명 Token 형식을 쓰더라도 내용은 노출될 수 있다고 본다) ⑤ 발급 대상(Audience)은 밥심로그 Server System API로 한정한다. |
| Denied | `PENDING_VERIFICATION`·`DELETING` Account, 검증 실패 |
| Threats | TH-03, TH-04 |
| Related | FR-AUTH-015, BR-AUTH-015, domain-model Login Session |
| Verification | TEST-SEC-016 |
| Status | Draft |

### SEC-SESS-002 Login Session 기간

| 항목 | 내용 |
|---|---|
| Purpose | 탈취된 Credential이 쓰일 수 있는 시간을 줄이면서, 모바일 사용 습관에 맞게 자주 로그인하지 않게 한다. |
| Policy | (ASSUMPTION-SEC-004) ① 사용 Credential 유효 기간(`expiresAt`) : **발급 후 1시간** ② 갱신 가능 기한(`renewableUntil`) : **마지막 갱신(또는 로그인) 후 30일** — 30일 동안 사용하지 않으면 다시 로그인 ③ 절대 최대 기간은 두지 않는다 (계속 쓰는 User는 다시 로그인하지 않음). 모든 시각 판정은 Server 시각(UTC) 기준이다. |
| Related | NFR-SEC-011 (TBD 해소), FR-AUTH-015, BR-AUTH-017, domain-model `expiresAt`·`renewableUntil` |
| Verification | TEST-SEC-017 (만료 사용 Credential 거부, 30일 경과 갱신 거부) |
| Status | Draft (값은 Q-46 확인 대기) |

### SEC-SESS-003 Login Session 갱신과 재사용 감지

| 항목 | 내용 |
|---|---|
| Purpose | 갱신 Credential 탈취·Replay를 감지하고 막는다. |
| Policy | ① 갱신은 User 조작 없이 S1 App이 수행한다 ② 갱신 Credential은 **1회용**이며 갱신 성공 시 새 값으로 바뀐다(Rotation) ③ 이미 사용된 갱신 Credential이 다시 제시되면 그 Login Session을 즉시 `REVOKED`로 바꾸고 보안 이벤트로 기록한다 (AUDIT-AUTH-006) ④ 같은 기기의 동시 갱신 요청은 하나만 성공하고 나머지는 실패로 처리하되, S1 App은 갱신 요청을 한 번에 하나만 보낸다 ⑤ 갱신 후 원래 요청 재전송은 **1회**만 한다 (FR-AUTH-015 TBD 결정). 재전송도 실패하면 로그인 화면으로 보낸다. ⑥ Account가 `ACTIVE`가 아니면 갱신하지 않는다. |
| Denied | 만료된 갱신 Credential, 사용된 갱신 Credential, `REVOKED` Login Session |
| Threats | TH-04, TH-03 |
| Related | FR-AUTH-015, BR-AUTH-017, aggregates.md (갱신 재사용 정책 TBD 해소), SCN-COM-AUTH-006, SCN-ERR-AUTH-011 |
| Verification | TEST-SEC-018 (사용된 갱신 Credential 재제시 → 거부 + Login Session 무효) |
| Status | Draft |

### SEC-SESS-004 Login Session 무효화

| 항목 | 내용 |
|---|---|
| Purpose | Logout·비밀번호 재설정·Account Deletion 후 남은 Credential이 쓰이지 않게 한다. |
| Policy ① Logout | ① Logout : 그 기기 Login Session만 `REVOKED (LOGOUT)` (BR-AUTH-018). Network 단절로 Server에 알리지 못하면 기기 측 정리만 하고 Server 측은 갱신되지 않아 `renewableUntil` 경과로 끝나며, 그 전까지 사용 Credential은 최대 1시간만 유효하다 — 이 잔여 위험을 수용한다 (FR-AUTH-013 TBD 결정). S1 App은 다음 실행 시 Logout 통지를 다시 보내지 않는다(기기에 값을 남기지 않기 위해). |
| Policy ② 비밀번호 재설정 | ② 비밀번호 재설정 : 해당 Account 모든 Login Session `REVOKED (PASSWORD_RESET)` (SEC-AUTHN-013) |
| Policy ③ Account Deletion | ③ Account Deletion 확인 : 모든 Login Session `REVOKED (ACCOUNT_DELETED)`, Account `DELETING` 전환과 같은 처리 단위 (FR-USER-004, BR-AUTH-019) |
| Policy ④ 재사용 감지 | ④ 갱신 Credential 재사용 감지 : 해당 Login Session `REVOKED` (SEC-SESS-003, revokedReason에 재사용 감지 코드 추가 — Database 설계 반영) |
| Policy ⑤ 긴급 무효화 | ⑤ Operator 긴급 무효화 : 유출 의심 시 Operator가 Script로 특정 Account 또는 전체 Login Session을 무효화할 수 있어야 한다 (Should, SEC-MON-003) |
| Denied | `REVOKED` Login Session의 요청·갱신 |
| Related | NFR-SEC-011, FR-AUTH-011, FR-AUTH-013, FR-USER-004, BR-AUTH-018, BR-AUTH-019, domain-model `revokedReason` |
| Verification | TEST-SEC-019 |
| Status | Draft |

### SEC-SESS-005 여러 기기 로그인

| 항목 | 내용 |
|---|---|
| Policy | 한 Account는 여러 기기에서 동시에 로그인할 수 있으며(WA-28) **기기 수 상한을 두지 않는다** (FR-AUTH-017 TBD 결정 — 초기 규모(WA-34)와 기기별 무효화로 충분). 기기별 Login Session을 따로 무효화할 수 있다. 비정상적으로 많은 동시 Login Session은 감시 대상이다 (SEC-MON-001). |
| Related | FR-AUTH-017, BR-AUTH-018, WA-28 |
| Verification | TEST-SEC-020 |
| Status | Draft |

### SEC-SESS-006 Server 측 Login Session 보관

| 항목 | 내용 |
|---|---|
| Purpose | Database·Backup 유출 시 Login Session을 바로 쓸 수 없게 하고, 끝난 기록을 오래 두지 않는다. |
| Policy | ① 갱신 Credential(및 무효화 확인에 쓰는 값)은 Server에 원문이 아닌 Hash로 저장한다 ② 끝난(`EXPIRED`·`REVOKED`) Login Session 기록은 종료 후 **30일 이내**에 삭제한다 (ASSUMPTION-SEC-011, domain-model 보존 기간 TBD 해소) — 보안 조사에 필요한 사실은 Audit(SEC-AUDIT-*)에 남는다 ③ Account Deletion 시 함께 삭제한다. |
| Related | domain-model.md 3절 Login Session 보존 기간 |
| Verification | TEST-SEC-021 |
| Status | Draft |

### SEC-SESS-007 삭제·삭제 중 Account의 Login Session 응답

| 항목 | 내용 |
|---|---|
| Policy | `DELETING`이거나 삭제된 Account의 Login Session 요청은 거부한다. 응답은 일반 "다시 로그인 필요"와 같은 종류로 주며 **Account 삭제 사실을 따로 표시하지 않는다** (FR-AUTH-016 TBD 결정 — 기기를 다른 사람이 들고 있을 수 있으므로 최소 노출). S1 App은 기기의 로그인 정보와 User 데이터를 지운다 (SEC-DEVICE-002). |
| Related | FR-AUTH-016, BR-AUTH-019, SCN-ERR-AUTH-012 |
| Verification | TEST-SEC-022 |
| Status | Draft |

### SEC-SESS-008 Credential 전달 방식

| 항목 | 내용 |
|---|---|
| Purpose | Credential이 URL·Log·중간 경로에 남지 않게 한다. |
| Policy | Login Session Credential은 요청 Header(또는 Body)로만 보내고 **URL Query·Path에 넣지 않는다**. Cookie 기반 인증은 쓰지 않는다(S1 App 전용 API, SEC-APP-004). 응답에 Credential을 담을 때는 캐시 금지 Header를 붙인다. Server·Reverse Proxy Log에 Authorization Header를 기록하지 않는다 (SEC-SECRET-008). |
| Threats | TH-03, TH-24 |
| Related | NFR-PRIV-002, NFR-SEC-010 |
| Verification | TEST-SEC-023 (Log에서 Credential 검색 결과 없음) |
| Status | Draft |

---

## 6. Credential Revocation / Account Recovery

| 항목 | 정책 |
|---|---|
| Login Session 폐기 | SEC-SESS-004 |
| Email Link 폐기 | SEC-AUTHN-010 ⑤ (`SUPERSEDED`), SEC-AUTHN-013 ② |
| 비밀번호 분실 | Email Link 기반 재설정만 제공 (SEC-AUTHN-010, 013). 고객센터 본인 확인·임시 비밀번호 발급은 제공하지 않는다 (임시·초기 비밀번호 없음). |
| SNS 계정 분실 | SNS Identity Provider의 계정 복구를 따른다. 밥심로그는 다른 Login Method로 이전하지 않는다 (WA-23). |
| 비밀번호 변경 (로그인 상태) | 요구사항에 없음 — 제공하지 않는다. 필요 시 재설정 흐름 사용. 추가하면 현재 비밀번호 확인 + SEC-AUTHN-013 처리를 적용한다 (Requirement Gap 아님, 기록만). |
| 외부 서비스 Credential 폐기 | [secrets-management.md](secrets-management.md) SEC-SECRET-007 |

## 7. Security Tests (요약)

TEST-SEC-001 ~ 023, 030 ~ 033 — 상세는 [security-traceability.md](security-traceability.md) 4절.

## 8. Open Questions

- OQ-SEC-001 : 이 문서 수치(비밀번호 길이, 실패 제한, 메일 제한, Session 기간, Link 기간, 재인증 유효 시간) 확인 (Q-46)
- OQ-SEC-002 : 가입 단계 Email 존재 비노출 방식 확인 (Q-47)
- OQ-SEC-006 : Pub Host 관리 접근·발송 Domain 등 운영 환경 정보 (Q-51)
- 상세 : [open-questions.md](open-questions.md)
