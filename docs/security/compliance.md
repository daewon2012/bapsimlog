# 밥심로그 Compliance & Privacy 정책

- 작성 : TASK-00000006 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/security.md` 82 ~ 86절
- 상위 문서 : [security-policy.md](security-policy.md). 데이터 등급·보관 기간 표는 [data-security.md](data-security.md)
- **주의** : 이 문서는 법률 자문이 아니다. 적용 법규는 서비스 조건(국내 출시, 한국어, WA-12)에서 식별한 **후보**이며, 특정 법령 "준수"를 선언하지 않는다 (지침서 82절). 법적 해석이 필요한 항목은 OQ-SEC-005로 남기고 출시 전 확인한다.
- Related Features : TBD (TASK-00000008). 모든 정책 Status `Draft`.

---

## 1. 적용 규정 후보

| 구분 | 대상 | 밥심로그 관련 내용 | 판단 |
|---|---|---|---|
| 법률 | 개인정보 보호법 (대한민국) | 국내 User의 Email·식사 사진·식사 기록 처리, 동의, 처리위탁·국외 이전, 파기, 유출 통지, 안전성 확보 조치 | 적용 대상으로 가정 (ASSUMPTION-SEC-008) |
| 법률 | 위치정보의 보호 및 이용 등에 관한 법률 | 사진 GPS 정보 | 위치 정보를 수집하지 않도록 설계 (SEC-PRIV-010) → 대상 아님으로 가정, 법률 확인 |
| 법률 | 의료 관련 법규 | Calorie 추정은 건강 관리 참고 정보이며 진단·치료 목적이 아님 | 대상 아님으로 가정. 화면에 "추정값" 표시 유지 (FR-MEAL-006) |
| Platform | Apple App Store Review Guidelines | 5.1.1(v) 앱 내 계정 삭제, 4.8 Sign in with Apple, 개인정보 처리 방침, App Privacy 항목·권한 목적 설명 | 적용 (WA-02, WA-13, NFR-PRIV-006) |
| Platform | Google Play 정책 (User Data, Data safety, 계정 삭제) | Data safety 신고, 앱 내 계정 삭제, **앱 밖(Web)에서의 계정 삭제 요청 경로** | 적용 — Web 삭제 요청 경로는 Requirement Gap RG-01 |
| 외부 약관 | Google·Apple·Kakao 로그인 개발자 약관, AI 제공자·Email 발송 서비스 약관 | 연결 해제 의무, 데이터 사용 조건 | Architecture에서 제공자 선정 시 확인 |
| 인증·인증제도 | ISMS-P 등 | 의무 대상 규모 아님으로 가정 (초기 1,000명, WA-34) | 해당 없음으로 가정 |

## 2. 개인정보 식별 (지침서 83절)

| 질문 | 답 |
|---|---|
| 어떤 개인정보를 수집하는가? | Email 주소(Email Login), SNS 고유 식별자, 비밀번호(Hash), 동의 기록, Daily Calorie Goal, Meal Photo, Meal Record(음식·양·Calorie·Macro·식사 일시·시간대), 요청 출처 IP(보안 기록), App 버전·Platform. 상세 [data-security.md](data-security.md) 2절 |
| 왜 수집하는가? | 로그인·Account 식별, 식사 기록·Calorie 계산, 섭취 현황 제공, 부정 이용 방지·보안 조사 |
| 어디에 저장하는가? | 환경별 Host의 Database·Meal Photo 저장소, Backup 저장소 (위치 TBD), User 기기 보안 저장소(Login Session만) |
| 얼마 동안 보관하는가? | Account Deletion까지 (기록·사진은 User 삭제 시까지), 보안 기록 1년, Backup 14일 — [data-security.md](data-security.md) SEC-DATA-006 |
| 누가 접근하는가? | User 본인, Operator(Need-to-Know, SEC-AUTHZ-007) |
| 외부로 전달하는가? | AI Food Recognition Service(사진·텍스트, 처리위탁), Email 시스템(Email 주소, 처리위탁), SNS Identity Provider(연결 해제 시 식별자), Hosting 제공자(Pub Host 환경에 따라) |

## 3. Compliance & Privacy 정책

### SEC-PRIV-001 적용 규정 관리

| 항목 | 내용 |
|---|---|
| Policy | 1절 표를 적용 규정 목록으로 관리하고, 출시 전(정식 Store 출시는 사용자 수행, WA-10) 법률 확인 결과로 갱신한다. 확인되지 않은 법령 준수를 문서·화면·Store 신고에 선언하지 않는다. |
| Related | constraints.md 4절, WA-10, WA-12 |
| Verification | 출시 전 검토 기록 |
| Status | Draft |

### SEC-PRIV-002 수집 최소화

| 항목 | 내용 |
|---|---|
| Purpose | 서비스 제공에 필요하지 않은 개인정보를 수집하지 않는다 (지침서 84절). |
| Policy | ① 2절 목록 외의 개인정보를 수집하지 않는다. 새 항목은 요구사항(FR) 근거와 등급(SEC-DATA-001)을 정한 뒤 추가한다 ② SNS Profile(이름, Email, 사진, 생년월일, 성별)은 요청·저장하지 않는다 (SEC-DATA-005 ④) ③ 위치 정보는 수집하지 않는다 (SEC-PRIV-010) ④ 체중·키·나이 등 신체 정보는 수집하지 않는다 (OUT-07) ⑤ 기기 광고 식별자·연락처를 수집하지 않는다 ⑥ 분석·광고 SDK는 현재 도입하지 않는다 — 도입하면 이 문서와 Store 신고를 먼저 갱신한다. |
| Related | NFR-PRIV-003, WA-11, OUT-07 |
| Verification | TEST-SEC-065, 처리 방침·Store 신고 대조 |
| Status | Draft |

### SEC-PRIV-003 동의

| 항목 | 내용 |
|---|---|
| Purpose | Account 생성 전에 처리 내용을 알리고 동의 증빙을 남긴다 (NFR-PRIV-001 동의 항목 TBD 해소). |
| Policy | ① **필수 동의 2개** : (1) 서비스 이용약관 (2) 개인정보 수집·이용 — 수집 항목, 목적, 보관 기간, **Meal Photo·식사 정보의 외부 AI 서비스 전송(처리위탁, 국외 이전이면 그 사실)** 포함. 선택 동의는 현재 없다 (마케팅 수신 등 없음) ② 동의는 SNS 첫 로그인·Email Sign Up에서 Account 생성 **전에** 받는다. 거부하면 Account를 만들지 않는다 (SCN-ERR-AUTH-004) ③ 동의 기록 : 동의 항목별 문서 버전과 동의 시각(UTC)을 Account에 남긴다 (Consent, AS-04) ④ 문서가 바뀌어 **수집 항목·목적·제3자 제공·국외 이전이 달라지면** 다음 App 사용 시 재동의를 받고, 거부하면 서비스 이용 제한과 Account Deletion을 안내한다 (문구 수정 등 경미한 변경은 고지만) ⑤ 만 14세 미만 가입 처리는 OQ-SEC-003 결정 대기 — 결정 전 기준 : 가입 화면에서 "만 14세 이상" 확인을 필수 동의와 함께 받는다 (ASSUMPTION-SEC-013) ⑥ 민감정보 해당으로 판단되면 별도 동의를 추가한다 (SEC-PRIV-005). |
| Denied | 동의 없는 Account 생성, 문서 버전 없는 동의 기록 |
| Related | NFR-PRIV-001, FR-AUTH-003, FR-AUTH-005, BR-AUTH-008, AS-04, value-objects.md Consent (재동의 정책 TBD 해소), UC-AUTH-001 6b |
| Verification | TEST-SEC-068 (동의 없이 Account 생성 불가, 모든 Account에 동의 버전·시각, NFR-PRIV-001 AC-1·2) |
| Status | Draft |

### SEC-PRIV-004 처리위탁·국외 이전

| 항목 | 내용 |
|---|---|
| Purpose | 외부 서비스로 개인정보를 보내는 근거와 고지를 갖춘다 (constraints.md 4절 "외부 AI 전송 동의·위탁 여부 확인"). |
| Policy | ① 외부 AI 서비스·Email 발송 서비스·Hosting 제공자는 밥심로그 업무를 대신 처리하는 **처리위탁**으로 다룬다. 이를 위해 제공자는 받은 데이터를 **자기 목적(모델 학습 등)으로 쓰지 않아야** 한다 (SEC-DATA-005 ③, ASSUMPTION-SEC-009) — 그렇지 않으면 제3자 제공이 되어 별도 동의가 필요하므로 사용자 결정 대상 (OQ-SEC-004) ② 수탁자 이름·위탁 업무를 개인정보 처리 방침에 공개한다 ③ 제공자가 **국외**에서 처리하면 이전 국가, 이전 항목, 이전 시기·방법, 수탁자, 이용 목적·보유 기간을 처리 방침에 공개하고 동의 화면에도 알린다 ④ SNS Identity Provider는 User가 직접 쓰는 로그인 수단으로, 밥심로그가 보내는 데이터는 연결 해제 요청뿐이다 (위탁 아님) ⑤ 제공자 변경(NFR-MAIN-001) 시 처리 방침을 먼저 갱신한다. |
| Related | NFR-PRIV-001, NFR-PRIV-003, NFR-MAIN-001, WA-09, RC-12 |
| Verification | 처리 방침 검토, 제공자 약관 확인 기록 (Architecture) |
| Status | Draft (OQ-SEC-004, OQ-SEC-005) |

### SEC-PRIV-005 식생활·건강 관련 정보 취급

| 항목 | 내용 |
|---|---|
| Policy | Meal Photo와 식사 기록은 개인의 식생활·건강과 관련된 정보로 보고 내부적으로 높은 등급(Meal Photo R, 식사 기록 C)으로 보호한다. 법률상 "민감정보(건강에 관한 정보)" 해당 여부는 판단하지 않고 OQ-SEC-005로 확인한다. 해당한다고 확인되면 ① 별도 동의 추가(SEC-PRIV-003 ⑥) ② 저장 데이터 암호화 수준 재검토(SEC-DATA-003) 를 한다. |
| Related | constraints.md 4절 |
| Status | Draft |

### SEC-PRIV-006 개인정보 처리 방침과 Store 고지

| 항목 | 내용 |
|---|---|
| Policy | ① S1 App 안(로그인 전 동의 화면, 로그인 후 설정)에서 서비스 이용약관과 개인정보 처리 방침을 언제든 볼 수 있다 (NFR-PRIV-006) ② 처리 방침에 포함할 항목 : 수집 항목·목적·보관 기간(SEC-DATA-006 표), 처리위탁·국외 이전(SEC-PRIV-004), **Backup에 최대 14일 남을 수 있음과 복구 시 재삭제**(WA-40, NFR-BACKUP-004 AC-4), Account Deletion Record·보안 기록 1년 보관, 정보주체 권리 행사 방법, 위치 정보 미수집, 담당 연락처 ③ Store 신고 : App Store App Privacy 항목·권한 사용 목적 설명(카메라, 사진), Google Play Data safety를 실제 처리와 일치시킨다 ④ 처리 방침 문서는 버전을 관리한다 (SEC-PRIV-003 ③ 동의 버전과 연결). 처리 방침 본문 작성은 출시 준비 작업에서 한다. |
| Related | NFR-PRIV-006, NFR-BACKUP-004 AC-4, SCN-MOBILE-OPS-001, SCN-ERR-OPS-011, UC-OPS-005 |
| Verification | TEST-SEC-069 (설정에서 처리 방침 열람), 제출 전 점검표 |
| Status | Draft |

### SEC-PRIV-007 정보주체 권리와 SNS 연결 해제

| 항목 | 내용 |
|---|---|
| Policy | ① 열람 : App 화면(Meal Record, 현황, 목표) ② 정정 : Meal Record 수정, 목표 변경 ③ 삭제·처리 정지 : Meal Record 삭제, Account Deletion (재인증, SEC-AUTHN-014) ④ App 밖 요청(Email 문의 등)은 본인 확인 후 Operator가 처리하고 기록한다 (AUDIT-OPS-006) — Google Play용 Web 삭제 요청 경로는 RG-01 ⑤ **SNS 연결 해제 범위** (FR-USER-005·BR-USER-008 TBD 결정) : Apple — Token 해지 **필수**(App Store 계정 삭제 요구) / Kakao — 연결 끊기 **필수** / Google — Token 해지 **권장**(Should). 해지에 필요한 값은 Account Deletion 재인증 때 받은 값을 우선 쓰고, SNS Token을 삭제 대비로 장기 보관하지 않는다 (ASSUMPTION-SEC-015, 방식은 Architecture). 실패해도 Account Deletion은 진행하고 Cleanup Task로 재시도한다 (BR-USER-008). |
| Related | FR-USER-003 ~ 006, BR-USER-008, UC-USER-002, WA-13, 지침서 85절 |
| Verification | TEST-SEC-070 (Mock Provider로 연결 해제 요청·실패 재시도 확인) |
| Status | Draft |

### SEC-PRIV-008 파기

| 항목 | 내용 |
|---|---|
| Policy | 보관 기간이 끝났거나 목적을 달성한 개인정보는 지체 없이 복구할 수 없게 파기한다 ([data-security.md](data-security.md) SEC-DATA-006, SEC-DATA-007). 파기 실패는 Cleanup Task로 재시도하고 상한 도달 시 Operator가 처리한다. 장기 미사용 Account 자동 파기(휴면) 정책은 두지 않는다 — 법적 의무 여부는 OQ-SEC-005에서 확인. |
| Related | NFR-PRIV-005, WA-30, WA-40 |
| Verification | TEST-SEC-060, TEST-SEC-061 |
| Status | Draft |

### SEC-PRIV-009 개인정보 유출 통지

| 항목 | 내용 |
|---|---|
| Policy | 유출(또는 유출 의심)을 알게 되면 SEC-MON-003 절차로 대응하고, 법정 기한 안에 해당 정보주체에게 통지하며 신고 대상이면 관계 기관에 신고한다. 기한·신고 기준은 출시 전 법률 확인으로 확정하고 운영 Runbook에 적는다 (OQ-SEC-005). 통지 연락 수단은 Account의 Email(Email Login)과 App 안 공지를 쓴다 — SNS Login User는 Email이 없으므로 App 공지·Store 공지에 의존한다 (위험 기록). |
| Related | SEC-MON-003 |
| Status | Draft |

### SEC-PRIV-010 위치 정보 미수집

| 항목 | 내용 |
|---|---|
| Policy | 밥심로그는 위치 정보를 수집·저장·전송하지 않는다 : 위치 권한 요청 없음 (SEC-DEVICE-004), 사진 위치 메타데이터 제거 (SEC-FILE-002), 시간대는 기기 설정의 시간대 이름만 쓰고 위치로 추정하지 않는다 (WA-22). |
| Related | NFR-PRIV-004, WA-22 |
| Verification | TEST-SEC-051, TEST-SEC-065 |
| Status | Draft |

## 4. Data Residency

- 국내 저장 의무는 식별되지 않았다. Pub Host 위치(국내/국외)는 TBD(WA-17)이며, 국외 Hosting이면 SEC-PRIV-004 ③ 고지를 적용한다.

## 5. Open Questions

- OQ-SEC-003 : 만 14세 미만 가입 처리 (Q-48)
- OQ-SEC-004 : 외부 AI 제공자 데이터 조건·국외 이전 허용 (Q-49)
- OQ-SEC-005 : 법률 확인 범위와 담당 (Q-50)
- OQ-SEC-007 : Google Play Web 계정 삭제 요청 경로 (Q-52, Requirement Gap RG-01)
