# 밥심로그 API Security 정책

- 작성 : TASK-00000006 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/security.md` 74 ~ 76절, 86 ~ 87절
- 상위 문서 : [security-policy.md](security-policy.md). 인증·권한·입력 검증 본문은 [authentication.md](authentication.md), [authorization.md](authorization.md), [application-security.md](application-security.md)에 있고 이 문서는 API 관점에서 연결·보완한다.
- API Endpoint·형식은 Architecture·Feature 설계에서 정한다. API는 App Variant와 무관하게 설계한다 (WA-15).
- Related Features : TBD (TASK-00000008). 모든 정책 Status `Draft`.

---

## 1. API 범위

| API 묶음 | 호출자 | 인증 |
|---|---|---|
| 인증 (SNS Login, Email Sign Up·Login, 재발송, 재설정, Link 처리) | S1 App, Web 안내 페이지 | 인증 전 허용 (SEC-AUTHN-001) |
| Login Session (갱신, Logout) | S1 App | 갱신 Credential / Login Session |
| User (Daily Calorie Goal, Account Deletion) | S1 App | Login Session (+ 재인증) |
| Meal (Meal Photo 업로드, Food Recognition, Manual Entry, Direct Entry, Meal Record CRUD, Meal Photo 조회) | S1 App | Login Session |
| Intake (Daily Intake, Monthly Eating Habit) | S1 App | Login Session |
| 공통 (최소 지원 App 버전, 공개 문서) | S1 App | 인증 전 허용 |
| Health Check | Operator, 배포 Script | 공개 부분 / 상세는 Host 내부 (SEC-API-007) |
| 외부 공개 API, 관리 API, Webhook 수신 | - | 없음 (Not Applicable) |

## 2. API Security 정책

### SEC-API-001 API 인증과 Credential 전달

| 항목 | 내용 |
|---|---|
| Policy | 1절 인증 열에 따라 모든 API를 보호한다 (SEC-AUTHN-001). Credential은 Header로만 전달하고 URL에 넣지 않는다 (SEC-SESS-008). 인증 실패 응답은 "인증 필요" 하나로 통일하고 실패 사유(만료·무효·삭제)를 구분해 노출하지 않는다 — 단 S1 App이 갱신을 시도할 수 있도록 "사용 Credential 만료"와 "다시 로그인 필요" 두 가지만 구분한다. |
| Threats | TH-03, TH-06 |
| Related | NFR-SEC-001, FR-AUTH-015 |
| Verification | TEST-SEC-001, TEST-SEC-017 |
| Status | Draft |

### SEC-API-002 Object 단위 권한 (ID 기반 Resource)

| 항목 | 내용 |
|---|---|
| Policy | Meal Record, Meal Photo, 식사 기록 진행 등 식별자로 접근하는 모든 API는 **대상 존재 확인 + 소유 확인**을 한다 (SEC-AUTHZ-002, 003). 목록 API는 Login Session Account로 범위를 먼저 정한다. 한 요청에 여러 식별자가 있으면 모두 확인한다. |
| Threats | TH-09 |
| Related | NFR-SEC-002 |
| Verification | TEST-SEC-025 |
| Status | Draft |

### SEC-API-003 요청 크기·형식 제한

| 항목 | 내용 |
|---|---|
| Policy | ① Content-Type은 API별 허용 형식(JSON, Meal Photo 업로드의 Image·Multipart)만 받는다 ② 요청 크기 상한 : Meal Photo 업로드 5MB + 전송 여유, 그 밖의 API는 작은 상한(값은 Architecture) ③ 목록·월간 조회는 범위(한 달, 한 날짜)를 Server가 제한한다 — 임의 기간·대량 조회 API를 두지 않는다 ④ 배열 Field(Food Item 등)는 개수 상한을 둔다 (Architecture) ⑤ 응답에 필요 없는 내부 Field(소유 Account 식별자, 저장 경로, 내부 상태)를 넣지 않는다. |
| Threats | TH-25, TH-13 |
| Related | NFR-PERF-003, WA-36 |
| Verification | TEST-SEC-053 |
| Status | Draft |

### SEC-API-004 중복·Replay와 멱등성

| 항목 | 내용 |
|---|---|
| Policy | ① Meal Record 저장은 식사 기록 진행 식별자로 중복을 막는다 (NFR-REL-001) ② 삭제·목표 저장·Account Deletion은 멱등이다 (NFR-REL-002) ③ Food Recognition 요청 재전송이 사용 수를 두 번 차감하지 않게 한다 (Architecture, OQ-DOMAIN-010) ④ 보안 관점의 Replay 방지는 Credential 수준에서 한다 : SNS 인증 결과 1회 사용(SEC-AUTHN-003), 갱신 Credential 1회 사용(SEC-SESS-003), Email Link 1회 처리(SEC-AUTHN-010), 재인증 결과 1회 사용(SEC-AUTHN-014). 일반 API 요청 서명·Nonce는 요구하지 않는다 (TLS + 짧은 사용 Credential로 충분). |
| Threats | TH-04, TH-17 |
| Related | NFR-REL-001, NFR-REL-002 |
| Verification | TEST-SEC-018, TEST-SEC-054 |
| Status | Draft |

### SEC-API-005 CORS

| 항목 | 내용 |
|---|---|
| Policy | Browser용 Web Client가 없으므로(OUT-01) API는 **다른 Origin의 Browser 요청을 허용하지 않는다** (CORS 허용 Header를 보내지 않음, Wildcard 금지). Web 안내 페이지는 같은 Origin의 Server 렌더링 페이지로 제공해 CORS가 필요 없게 한다. Web Client를 추가하면 허용 Origin 목록 방식으로 다시 정한다. |
| Threats | TH-12 |
| Related | 지침서 76절, FR-AUTH-012 |
| Verification | TEST-SEC-055 |
| Status | Draft |

### SEC-API-006 App 버전 호환과 보안 업데이트

| 항목 | 내용 |
|---|---|
| Purpose | 보안 결함이 있는 이전 App 버전을 계속 쓰지 못하게 할 수 있게 한다. |
| Policy | Server System은 최소 지원 App 버전을 설정값으로 갖고(BR-COM-001), 보안 결함 수정 시 최소 버전을 올려 이전 App의 요청을 "업데이트 필요"로 거부할 수 있어야 한다 (FR-COM-003). App이 보내는 버전 값은 Client 값이므로 **권한 근거가 아니라 안내 목적**으로만 쓴다. |
| Related | FR-COM-003, NFR-MAIN-005, BR-COM-001, SCN-ERR-SYSTEM-004 |
| Verification | TEST-SEC-056 |
| Status | Draft |

### SEC-API-007 Health Check 노출

| 항목 | 내용 |
|---|---|
| Policy | 공개 Health Check는 정상 여부와 버전만 반환한다 (NFR-OBS-001). Database 상태·저장 공간·외부 연동 상태 등 상세는 Host 내부(또는 진입점에서 차단된 경로)에서만 제공한다. 어떤 Health 응답에도 Secret, 환경 변수, 내부 주소, 계정 정보를 넣지 않는다. |
| Threats | TH-24, TH-20 |
| Related | NFR-OBS-001, NFR-OBS-004, UC-OPS-004 |
| Verification | TEST-SEC-057 |
| Status | Draft |

### SEC-API-008 Webhook

| 항목 | 내용 |
|---|---|
| Policy | **Not Applicable** — 현재 외부 시스템이 밥심로그를 호출하는 Webhook이 없다. Reason : Email 발송 결과 통지, SNS 계정 상태 통지(예 : Apple 계정 삭제 알림), 결제 통지(D-04 제외)를 받지 않는다. 도입하면 서명 검증, Secret, Timestamp·Replay 방지, 출처 검증, 멱등 처리를 필수로 한다 (지침서 87절). Apple 서버 측 계정 변경 알림 수신 여부는 Architecture에서 검토할 수 있다. |
| Status | Draft (Not Applicable) |

### SEC-API-009 API 남용·자동화 방지

| 항목 | 내용 |
|---|---|
| Purpose | 정상 App이 아닌 Script가 API를 직접 호출해 AI 비용을 쓰거나 Account를 대량 생성하는 것을 줄인다. |
| Policy | ① Account 단위 한도(SEC-AUTHZ-008)와 Rate Limit(SEC-APP-006)을 1차 통제로 한다 ② Account 대량 생성은 SNS·Email 소유 확인으로 비용을 높이고, 출처별 가입 제한을 둔다 ③ App 무결성 확인(Play Integrity, App Attest 등) 도입은 **Could** — 초기 규모(WA-34)에서는 필수로 하지 않고, AI 비용 남용이 관측되면 도입한다 (Architecture 검토 항목, OQ-SEC-008). |
| Threats | TH-17, TH-25 |
| Related | WA-14, WA-38, NFR-OPER-003 |
| Verification | TEST-SEC-028, TEST-SEC-046 |
| Status | Draft |

## 3. Third-Party (외부 시스템) Security

| 대상 | Authentication | Credential Storage | Data Sent | Data Received | Timeout / Failure | Audit·기록 |
|---|---|---|---|---|---|---|
| AI Food Recognition Service | API Key (SI-03) | env.*.local | Meal Photo(메타데이터 제거), Manual Entry 텍스트. User 식별 정보 없음 (SEC-DATA-005) | Food Item·양·Calorie·Macro 추정 (불신, SEC-APP-008) | 시간 한도 (NFR-REL-008), 실패 시 사용 수 미차감 (WA-25) | 호출 결과·시간 기록 (NFR-OBS-003), 내용은 기록 안 함 |
| SNS Identity Provider | Provider 검증 방식, 연결 해제 Credential (SI-05 ~ 07) | env.*.local | 검증 요청, 연결 해제 요청 | 검증 결과 (서명 확인) | 시간 한도, 실패 시 로그인 실패 / 연결 해제는 Cleanup Task | 검증 실패 Audit (AUDIT-AUTH-002), 연결 해제 결과 (AUDIT-USER-004) |
| Email 시스템 | 발송 Credential (SI-04) | env.*.local | 수신 Email 주소, 메일 본문(Link) | 발송 접수 결과 | 시간 한도, 실패 시 재시도 안내 | 발송 요청 수·결과 (Email 원문 기록 안 함) |
| App Distribution Platform | Console 계정·배포 Credential (SI-15, 16) | 저장소 밖 | App Build | 처리 결과 | Operator 수동 대응 | 배포 기록 (AUDIT-OPS-001) |

## 4. Open Questions

- OQ-SEC-008 : App 무결성 확인 도입 시점 (Architecture 검토, 사용자 질문 아님)
