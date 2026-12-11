# 밥심로그 Security Open Questions · Conflict · Gap

- 작성 : TASK-00000006 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/security.md` 99 ~ 103절
- 사용자에게 묻는 질문은 `TASKS/TASK-00000006/open-request.md`(Q-46 ~ Q-52)에 '답변 : ' 칸과 함께 있다. 답변 전에는 [assumptions.md](assumptions.md)의 보안 가정으로 진행한다.

## 1. Open Questions 요약

| OQ | 질문 | 결정 주체 | 사용자 질문 | 현재 기준 | Status |
|---|---|---|---|---|---|
| OQ-SEC-001 | 인증·보관 수치 (비밀번호 길이, 로그인 실패 제한, 메일 제한, Login Session 기간, Email Link 기간, 재인증 유효 시간, 기록 보관 기간) | 사용자 | Q-46 | ASSUMPTION-SEC-001 ~ 007, 011, 012 | Open |
| OQ-SEC-002 | 가입 단계 Email 존재 비노출 (화면 안내 변경 + 이미 가입 안내 메일) | 사용자 | Q-47 | SEC-AUTHN-008 ④ 비노출 적용 | Open |
| OQ-SEC-003 | 만 14세 미만 가입 처리 | 사용자 | Q-48 | ASSUMPTION-SEC-013 (14세 이상 확인) | Open |
| OQ-SEC-004 | 외부 AI 제공자의 데이터 조건 (학습 미사용·보관) 과 국외 이전 허용 | 사용자 (+ Architecture 제공자 비교) | Q-49 | ASSUMPTION-SEC-009 (처리위탁 조건 충족 제공자만) | Open |
| OQ-SEC-005 | 법률 확인 (적용 법규, 건강 관련 정보의 민감정보 해당 여부, 보관·통지 의무) 수행 여부와 시점 | 사용자 | Q-50 | ASSUMPTION-SEC-007, 008 | Open |
| OQ-SEC-006 | Pub Host 운영 환경 : 공개 Domain, 관리 접근 방식(고정 출처·VPN 등), Backup 저장 위치, 메일 발송 Domain | 사용자 | Q-51 | ASSUMPTION-SEC-010, SEC-NET-004 원칙만 | Open |
| OQ-SEC-007 | Google Play용 App 밖(Web) 계정 삭제 요청 경로 제공 | 사용자 | Q-52 | Requirement Gap RG-01 | Open |
| OQ-SEC-008 | App 무결성 확인(Play Integrity, App Attest) 도입 시점 | Architecture (TASK-00000007/09) | - | 도입 안 함 (Could) | Open |

연결된 기존 질문 (새로 묻지 않음) : Meal Photo Backup 여부 OQ-005 (SEC-BACKUP-006), 미래 식사 일시 OQ-DOMAIN-011 (SEC-APP-001), Direct Entry Server 강제 OQ-DOMAIN-008 (보안 요구 아님, SEC-AUTHZ-008).

---

## OQ-SEC-001

### Question
이 단계에서 공개 보안 기준으로 정한 수치를 그대로 쓸 것인가?

### Impact
- Authentication (SEC-AUTHN-006, 009, 010, 012, 014), Session (SEC-SESS-002, 006), 보관 기간 (SEC-DATA-006, SEC-AUDIT-006), 임시 사진 정리 (SEC-FILE-004)

### Status
Open — ASSUMPTION-SEC-001 ~ 007, 011, 012 적용

## OQ-SEC-002

### Question
Email Sign Up에서 이미 가입된 Email이면 화면에서 바로 알려 주지 않고("인증 메일을 확인하세요" 동일 안내), 그 Email로 "이미 가입됨 — 로그인·비밀번호 재설정 안내" 메일을 보내는 방식으로 바꿔도 되는가?

### Impact
- SEC-AUTHN-008 ④, SCN-ERR-AUTH-005·UC-AUTH-002 E1 문구 (SPC-01), 메일 발송 종류 1개 추가 (RG-03)

### Status
Open — 보안 정책은 비노출 적용

## OQ-SEC-003

### Question
만 14세 미만 사용자의 가입을 어떻게 처리하는가? (① 가입 불가 — 14세 이상 확인 ② 법정대리인 동의 절차 제공)

### Impact
- SEC-PRIV-003 ⑤, 가입 화면, 동의 기록 (RG-02)

### Status
Open — ① 적용 (ASSUMPTION-SEC-013)

## OQ-SEC-004

### Question
외부 AI 제공자가 ① 받은 사진·텍스트를 모델 학습에 쓰지 않고 ② 보관하지 않거나 짧게 보관하는 조건을 필수로 하는가? 제공자가 국외에서 처리하는 것을 허용하는가?

### Impact
- AI 제공자 선정 조건 (Architecture, WA-09), 동의 화면·처리 방침 (SEC-PRIV-003, 004), RISK-SEC-004

### Status
Open — 조건 ① ② 필수, 국외 처리는 고지 후 허용으로 가정

## OQ-SEC-005

### Question
출시 전 법률 확인(개인정보 보호법 적용 범위, 식사 사진·기록의 민감정보 해당 여부, 보안 기록 보관 기간, 유출 통지 기한, 처리 방침 문구)을 누가 언제 하는가?

### Impact
- SEC-PRIV-001, 005, 008, 009, SEC-AUDIT-006, RISK-SEC-017

### Status
Open

## OQ-SEC-006

### Question
Pub Host의 공개 Domain, 관리 접근 방식(Operator 고정 출처 허용 / VPN / 기타), Backup을 둘 Host 밖 저장소, 메일 발송 Domain을 정할 수 있는가?

### Impact
- SEC-NET-002, 004, 005, 010, SEC-BACKUP-002, SEC-AUTHN-020, RISK-SEC-015, 배포 설계 (TASK-00000011)

### Status
Open — WA-17 (HTTPS 경로 있음) 가정

## OQ-SEC-007

### Question
Google Play 정책은 App 안 계정 삭제 외에 App 밖(Web 페이지 등)에서 계정 삭제를 요청할 수 있는 경로를 요구한다. 정식 Store 출시 범위에서 이를 제공하는가? (예 : Web 안내 페이지에 삭제 요청 방법 안내 + 본인 확인 후 Operator 처리)

### Impact
- 새 요구사항 (RG-01), Web 안내 페이지 범위 (WA-26), 운영 절차

### Status
Open

## OQ-SEC-008

### Question
AI 비용 남용 방지를 위해 App 무결성 확인을 언제 도입하는가?

### Impact
- SEC-API-009, SEC-DEVICE-006

### Status
Open — Architecture 검토 (초기 미도입)

---

## 2. Security Policy Conflict (지침서 101절)

| ID | Policy | 충돌 대상 | 내용 | 결정 |
|---|---|---|---|---|
| SPC-01 | SEC-AUTHN-008 ④ (가입 단계 Email 비노출) | SCN-ERR-AUTH-005, UC-AUTH-002 E1 ("이미 가입된 Email임을 알림") | 기존 Scenario는 존재를 알린다. NFR-SEC-005가 이 결정을 보안 정책으로 넘겼다. | 보안 정책 우선 적용, 사용자 확인 Q-47. 확인되면 Feature 설계(TASK-00000008)에서 Scenario 문구 반영 |
| SPC-02 | SEC-DATA-009 (Test 환경에 실제 개인정보 금지) | NFR-BACKUP-004 AC-2 ("삭제 전 Backup을 Test Host에 복구"), NFR-BACKUP-005, NFR-RECOVERY-001 | Pub Backup을 Test Host에 복원하면 실제 개인정보가 Test Host에 들어간다. | 기본은 Test Host 자신의 Backup으로 검증. Pub Backup 복원은 EXC-SEC-002 조건으로만 |

## 3. Requirement Gap (지침서 102절)

새 Product 요구사항으로 확정하지 않고 기록만 한다. 반영 여부는 사용자 확인 후 Feature 설계에서 결정한다.

| ID | Potential Missing Requirement | 근거 정책 | Recommended |
|---|---|---|---|
| RG-01 | App 밖(Web) 계정 삭제 요청 경로 | SEC-PRIV-007 ④, Google Play 계정 삭제 정책 | Q-52 확인 후 FR 추가 검토 |
| RG-02 | 가입 시 만 14세 이상 확인 | SEC-PRIV-003 ⑤ | Q-48 확인 후 FR-AUTH-003·005에 반영 |
| RG-03 | 이미 가입된 Email 안내 메일 | SEC-AUTHN-008 ④ | Q-47 확인 후 FR-AUTH-005에 반영 |
| RG-04 | 비밀번호 변경 알림 메일 (Should) | SEC-AUTHN-013 ④ | FR-AUTH-011 보완 검토 |
| RG-05 | 약관·처리 방침 중요 변경 시 재동의 흐름 | SEC-PRIV-003 ④ | FR 추가 검토 (Consent 재동의) |
| RG-06 | Operator 긴급 Login Session 무효화 수단 | SEC-SESS-004 ⑤, SEC-MON-003 | 운영 설계(TASK-00000012) Script로 반영 |

## 4. Architecture에서 결정할 Security 항목 (지침서 99·100절)

이 단계는 요구사항만 정하고 아래 기술 선택은 하지 않았다 (Authentication Mechanism : TBD during Architecture Design).

| 항목 | 이 단계의 요구 | 결정 단계 |
|---|---|---|
| Login Session Credential 형식 (서명 Token / 불투명 값), 서명 알고리즘 | SEC-SESS-001 ~ 008 | TASK-00000007, 09 |
| 비밀번호 Hash 알고리즘·비용 값 | SEC-AUTHN-007 | TASK-00000009 |
| SNS별 검증 방식·Library, 1회용 값 처리 | SEC-AUTHN-003 | TASK-00000007, 09 |
| 출처 단위 Rate Limit 값과 구현 위치 | SEC-APP-006 | TASK-00000009 |
| HTTPS 진입점(Reverse Proxy) 제품, TLS 설정 값, 인증서 발급 방식 | SEC-NET-005, 008, SEC-SECRET-009 | TASK-00000007, 11 |
| Container Network 구성·Port 번호·Host 방화벽 규칙 | SEC-NET-001 ~ 004, 009 | TASK-00000007, 11 |
| Secret 주입 방식 (환경 변수 / Secret File) | SEC-SECRET-002 | TASK-00000009, 11 |
| Meal Photo 저장 위치·임시 접근 주소 방식 | SEC-AUTHZ-004, SEC-FILE-003 (WA-16) | TASK-00000007 |
| Disk 암호화 가능 여부 | SEC-DATA-003 ② | TASK-00000007, 11 |
| Backup 도구·암호화 방식·저장 위치 | SEC-BACKUP-001, 002 | TASK-00000012 |
| Audit 저장 방식·Alert 도구 | SEC-AUDIT-003, SEC-MON-002 | TASK-00000009, 12 |
| AI 제공자 선정 (데이터 조건 포함) | SEC-DATA-005 ③, SEC-PRIV-004 | TASK-00000007 (OQ-SEC-004) |
| Email 발송 서비스 선정, 발신 인증 설정 | SEC-AUTHN-020 | TASK-00000007, 11 |
| Outbound 허용 목록 방식 | SEC-NET-007 | TASK-00000011 |
| App 무결성 확인 도입 | SEC-API-009 | TASK-00000007 (OQ-SEC-008) |
| Android 사진 선택 방식 (Photo Picker) | SEC-DEVICE-004 | TASK-00000007 |
