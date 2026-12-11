# 밥심로그 Audit · Security Monitoring 정책

- 작성 : TASK-00000006 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/security.md` 68 ~ 73절, 80 ~ 81절, 118절
- 상위 문서 : [security-policy.md](security-policy.md)
- 저장 방식(Table, 파일, Log 수집 도구)·Alert 도구는 Architecture·운영 설계에서 정한다. 이 문서는 **무엇을, 어떤 내용으로, 얼마 동안** 남기는가를 정한다.
- Related Features : TBD (TASK-00000008). 모든 정책 Status `Draft`.

---

## 1. Audit 정책

### SEC-AUDIT-001 Audit 대상 이벤트

| 항목 | 내용 |
|---|---|
| Purpose | 누가 언제 어떤 중요한 행동을 했는지, 공격 시도가 있었는지 나중에 확인할 수 있게 한다. |
| Policy | 2절 Audit Event Catalog의 이벤트를 성공·실패 모두 기록한다. **Meal Record 생성·수정·삭제, Daily Calorie Goal 변경, 조회는 Audit 대상이 아니다** — Reason : User 본인 데이터에 대한 본인 행동이며, 식생활 이력을 별도 기록으로 남기면 개인정보 최소화(SEC-PRIV-002)에 어긋난다. 이 처리들은 오류 Log·운영 지표(내용 없는 건수)만 남긴다. |
| Related | NFR-AUDIT-001 ~ 003 (NFR-AUDIT-003 범위 TBD 해소), 지침서 68절 |
| Verification | TEST-SEC-066 (각 이벤트 발생 → 기록 생성 확인, NFR-AUDIT-003 AC-1) |
| Status | Draft |

### SEC-AUDIT-002 Audit 기록 형식

| 항목 | 내용 |
|---|---|
| Policy | 모든 Audit 기록은 다음 Field를 가진다 (해당 없으면 비움) : ① Timestamp (UTC, Server 시각) ② Event ID (2절) ③ Actor Type (`USER` / `ANONYMOUS` / `OPERATOR` / `SYSTEM`) ④ Actor ID (Account 식별자, Operator는 Operator 식별 이름, SYSTEM은 처리 이름) ⑤ Resource Type·Resource ID (내부 식별자) ⑥ Result (`SUCCESS` / `FAILURE` / `DENIED`) ⑦ Reason Code (실패 사유 코드, 오류 코드) ⑧ Source (요청 출처 IP, App Platform·App 버전) ⑨ Request / Correlation ID (오류 식별자와 연결, NFR-OBS-002) ⑩ 환경 (Test / Stage / Pub). Tenant ID는 없다 (Tenant 없음). 인증 전 요청(없는 Email 등)은 Email 원문 대신 **정규화 Email의 Keyed Hash**를 식별자로 쓴다 (SI-09). |
| Related | 지침서 69절 |
| Verification | TEST-SEC-066 |
| Status | Draft |

### SEC-AUDIT-003 Audit와 Application Log 분리

| 항목 | 내용 |
|---|---|
| Policy | Audit 기록은 Debug·오류 Log와 **다른 저장 단위**(별도 Table 또는 별도 Log 흐름)로 남긴다. Application Log 수준 설정(Debug 끄기 등)이 Audit 기록에 영향을 주지 않는다. Audit 기록 실패는 오류로 기록하고 감시한다 (Audit 실패로 로그인 등 User 요청을 막지는 않는다 — 단 Account Deletion 처리 기록은 처리와 함께 남긴다). |
| Related | 지침서 71절 |
| Verification | 설계 검토 |
| Status | Draft |

### SEC-AUDIT-004 Audit 기록 보호

| 항목 | 내용 |
|---|---|
| Policy | ① Application은 Audit 기록을 **추가만** 한다 — 수정·삭제 기능·API가 없다 ② 보관 기간이 지난 기록의 정리는 정해진 배경 처리만 한다 ③ Audit 조회는 Operator만 (App에서 조회 기능 없음) ④ Operator의 Database 직접 수정 대상에서 Audit을 제외한다 (예외 없음) ⑤ Host 시각은 표준 시각과 동기화한다 (Clock Consistency) ⑥ Audit 기록은 Database Backup에 포함되어 14일간 Backup 보호를 받는다 ⑦ 1인 운영이라 Operator 자신의 변조를 완전히 막을 수 없으므로 위험으로 기록한다 (RISK-SEC-009). Host 밖 Log 전송(Write-once 저장)은 운영 설계에서 검토한다 (Could). |
| Threats | TH-23 |
| Related | 지침서 72절 |
| Verification | TEST-SEC-067 (Application 권한으로 Audit 수정·삭제 불가) |
| Status | Draft |

### SEC-AUDIT-005 Audit 기록 내용 제한

| 항목 | 내용 |
|---|---|
| Policy | Audit에 다음을 기록하지 않는다 : 비밀번호, Login Session·갱신 Credential 원문, Email Link 값, SNS 인증 결과 원문, API Key·Private Key, Email 원문(Keyed Hash·Mask 값만), Meal Photo, Food Item·Calorie 값, Manual Entry 텍스트. Account Deletion Record에는 Account ID·삭제 일시만 둔다 (BR-USER-010). |
| Threats | TH-24, TH-18 |
| Related | NFR-PRIV-002, NFR-AUDIT-002, 지침서 73절 |
| Verification | TEST-SEC-041 |
| Status | Draft |

### SEC-AUDIT-006 Audit 보관 기간

| 항목 | 내용 |
|---|---|
| Policy | (ASSUMPTION-SEC-007) ① 보안 이벤트·운영 기록·Account Deletion 처리 기록 : **1년** 후 자동 파기 ② Account Deletion Record : 삭제 일시 후 1년 (Backup 최대 보관 기간보다 먼저 지우지 않음, SEC-DATA-006) ③ 삭제된 Account의 식별자가 들어 있는 Audit 기록도 같은 기간 후 파기하며, 이 보관을 개인정보 처리 방침에 고지한다 (SEC-PRIV-006). Reason : 보안 사고 조사·부정 이용 확인 기간, 개인정보 처리 시스템 접속 기록을 1년 이상 보관하는 국내 기준 관행 (법적 적용 범위는 OQ-SEC-005에서 확인). |
| Related | NFR-AUDIT-002 (보관 기간 TBD 해소), OQ-DOMAIN-009 |
| Verification | TEST-SEC-060 |
| Status | Draft (Q-46 확인 대기) |

### SEC-AUDIT-007 Operator 운영 기록

| 항목 | 내용 |
|---|---|
| Purpose | App 밖에서 이루어지는 특권 작업(SEC-AUTHZ-007)을 추적한다. |
| Policy | 배포·되돌리기·확인(NFR-AUDIT-001), 운영 설정 변경, Secret 교체, Backup 복원, 긴급 Login Session 무효화, 개인 데이터 조회·추출·직접 수정, 정리 실패 건 처리는 **Script가 자동 기록**하거나(Script로 수행하는 작업), Operator가 운영 기록에 남긴다(수동 작업). 기록에는 2절 형식에 작업 목적을 더한다. 배포 기록은 Host별로 남기고 Test Host 확인 기록은 Pub·Stage 배포 판단에 쓴다 (FR-OPS-004). |
| Related | NFR-AUDIT-001, NFR-OPER-001, NFR-OPER-005, FR-OPS-003 ~ 008 |
| Verification | TEST-SEC-040 |
| Status | Draft |

## 2. Audit Event Catalog

| Event ID | Event | Actor | Resource | Result | 주요 Reason Code / 추가 내용 | 관련 |
|---|---|---|---|---|---|---|
| AUDIT-AUTH-001 | 로그인 성공 | User | Account | SUCCESS | Login Method | FR-AUTH-001, 008 |
| AUDIT-AUTH-002 | 로그인 실패 | Anonymous | Account(있으면) / Email Keyed Hash | FAILURE | 비밀번호 불일치, 없는 Email, 미인증, SNS 검증 실패(만료·변조·Audience·재사용), Login Method 불일치 | NFR-AUDIT-003, SEC-AUTHN-003, 008 |
| AUDIT-AUTH-003 | 로그인 대기 시작 (반복 실패 제한) | System | Email Keyed Hash / 출처 | DENIED | Email 기준 / 출처 기준 | SEC-AUTHN-009 |
| AUDIT-AUTH-004 | Logout | User | Login Session | SUCCESS | - | FR-AUTH-013 |
| AUDIT-AUTH-005 | Login Session 일괄 무효화 | User / Operator / System | Account | SUCCESS | PASSWORD_RESET, ACCOUNT_DELETED, 긴급 무효화(Operator) | SEC-SESS-004 |
| AUDIT-AUTH-006 | 갱신 Credential 재사용 감지 | System | Login Session | DENIED | 재사용 감지 → Login Session REVOKED | SEC-SESS-003 |
| AUDIT-AUTH-007 | Account 생성 | Anonymous → User | Account | SUCCESS / FAILURE | Login Method, 동의 문서 버전 (Consent) | FR-AUTH-003, 005, NFR-PRIV-001 |
| AUDIT-AUTH-008 | 메일 발송 요청 | Anonymous / System | Email Keyed Hash | SUCCESS / DENIED / FAILURE | 용도(인증·재설정·이미 가입 안내), 제한 초과, 발송 실패 | SEC-AUTHN-012, NFR-SEC-007 |
| AUDIT-AUTH-009 | Email 인증 완료 | Anonymous (Link) | Account | SUCCESS | - | FR-AUTH-006 |
| AUDIT-AUTH-010 | 비밀번호 재설정 완료 | Anonymous (Link) | Account | SUCCESS / FAILURE | 규칙 위반 | FR-AUTH-011, SEC-AUTHN-013 |
| AUDIT-AUTH-011 | Email Link 처리 거부 | Anonymous | Email Link | DENIED | 만료, 사용됨, 대체됨, 변조, 용도 불일치 | SEC-AUTHN-010 |
| AUDIT-AUTH-012 | 재인증 | User | Account | SUCCESS / FAILURE | 비밀번호 불일치, SNS 계정 불일치 | SEC-AUTHN-014 |
| AUDIT-AUTH-013 | 미인증 Account 자동 삭제 | System | Account | SUCCESS | 7일 경과 | WA-47 |
| AUDIT-AUTHZ-001 | 다른 Account 데이터 접근 거부 | User | 요청 대상 Resource | DENIED | 대상 Type·식별자 | SEC-AUTHZ-002, SCN-ERR-AUTHZ-001 |
| AUDIT-AUTHZ-002 | 비활성 Account 요청 거부 | User | Account | DENIED | DELETING, 삭제됨 | SEC-AUTHZ-005 |
| AUDIT-USER-001 | Account Deletion 확인 (삭제 시작) | User | Account | SUCCESS / FAILURE | 재인증 결과 | FR-USER-003, NFR-AUDIT-002 |
| AUDIT-USER-002 | Account Deletion 단계 결과·완료 | System | Account | SUCCESS / FAILURE | 단계(데이터, 사진, SNS, Account), 실패 대상 **수** | FR-USER-004, 006, NFR-AUDIT-002 |
| AUDIT-USER-003 | 정리 실패 재시도 상한 도달 | System | Cleanup Task | FAILURE | 대상 종류 | WA-30, NFR-OPER-005 |
| AUDIT-USER-004 | SNS 연결 해제 결과 | System | Account (Login Method) | SUCCESS / FAILURE | Provider, 외부 오류 코드 | FR-USER-005, SEC-PRIV-007 |
| AUDIT-USER-005 | 약관·처리 방침 재동의 | User | Consent | SUCCESS | 문서 버전 | SEC-PRIV-003 |
| AUDIT-SEC-001 | Recognition Limit·Daily AI Call Cap 도달 | System | Account / 전체 | DENIED | User 한도 / 전체 상한 | SEC-AUTHZ-008, WA-14, WA-38 |
| AUDIT-SEC-002 | Rate Limit 초과 | Anonymous / User | 요청 종류 | DENIED | 기준(Account·출처) | SEC-APP-006 |
| AUDIT-SEC-003 | 비정상 파일 업로드 거부 | User | Meal Photo | DENIED | 형식 서명 불일치, Decode 실패, 픽셀 상한 | SEC-FILE-001 |
| AUDIT-OPS-001 | 배포·되돌리기·확인 실행 | Operator | Host / Release | SUCCESS / FAILURE | 대상 환경, 버전, 무결성 값 | NFR-AUDIT-001 |
| AUDIT-OPS-002 | 운영 설정 변경 | Operator | 설정 항목 | SUCCESS | 변경 전·후 값 (Recognition Limit, AI Cap, 최소 App 버전 등) | NFR-OPER-002, 003 |
| AUDIT-OPS-003 | Host 관리 접속 | Operator | Host | SUCCESS / FAILURE | OS 접속 기록 활용 | SEC-AUTHN-017 |
| AUDIT-OPS-004 | Secret 교체·폐기 | Operator | Secret 종류 (값 없음) | SUCCESS | 계기 | SEC-SECRET-006, 007 |
| AUDIT-OPS-005 | Backup 생성·복원 | System / Operator | Backup | SUCCESS / FAILURE | Backup 시점, 복원 대상 환경, 재삭제 적용 수 | SEC-BACKUP-003 ~ 005 |
| AUDIT-OPS-006 | 개인 데이터 조회·추출·직접 수정 | Operator | Account | SUCCESS | 목적 | SEC-AUTHZ-007, SEC-DATA-008 |
| AUDIT-OPS-007 | 정리 실패 건 수동 처리 | Operator | Cleanup Task | SUCCESS / FAILURE | 처리 방법 | NFR-OPER-005 |

## 3. Audit Matrix (지침서 118절)

| Event | Actor | Resource | Result | Audit Required |
|---|---|---|---|---|
| Login | User / Anonymous | Account | Success / Fail | Yes (AUDIT-AUTH-001 ~ 003) |
| Logout | User | Login Session | Success | Yes (AUDIT-AUTH-004) |
| Password Change (재설정) | Link 소지자 | Account | Success / Fail | Yes (AUDIT-AUTH-010) |
| Permission / Role Change | - | - | - | Not Applicable (App Role 변경 기능 없음) |
| Administrator Action | Operator | Host·Data | Success / Fail | Yes (AUDIT-OPS-*) |
| Data Modification (Meal Record, Goal) | User | 본인 Resource | Success / Fail | **No** (SEC-AUDIT-001 Reason) — 오류 Log만 |
| Sensitive Data Access (Operator) | Operator | Account 데이터 | Success | Yes (AUDIT-OPS-006) |
| Cross-Account Access Attempt | User | 다른 Account Resource | Denied | Yes (AUDIT-AUTHZ-001) |
| Account Deletion | User / System | Account | Success / Fail | Yes (AUDIT-USER-001 ~ 004) |
| Device Registration / Ownership / Command | - | - | - | Not Applicable (Device 없음) |
| Security Configuration Change | Operator | 설정 | Success | Yes (AUDIT-OPS-002) |
| Secret Change | Operator | Secret | Success / Fail | Yes (AUDIT-OPS-004) |
| Data Export | Operator | Account 데이터 | Success | Yes (AUDIT-OPS-006) |
| Deployment / Rollback | Operator | Host | Success / Fail | Yes (AUDIT-OPS-001) |

## 4. Security Logging & Monitoring

### SEC-MON-001 보안 감시 대상

| 항목 | 내용 |
|---|---|
| Policy | Operator가 다음을 정기적으로(또는 Alert로) 확인할 수 있어야 한다 : ① 로그인 실패·대기 시작 급증 (AUDIT-AUTH-002, 003) ② SNS 검증 실패 반복 ③ 갱신 Credential 재사용 감지 (AUDIT-AUTH-006) ④ 다른 Account 접근 거부 반복 (같은 Account 또는 출처) ⑤ Rate Limit 초과 급증 ⑥ 메일 발송 요청 급증·발송 실패 ⑦ AI 호출 수·비용 급증, Daily AI Call Cap 근접 (NFR-OPER-003) ⑧ 한 Account의 비정상적으로 많은 Login Session·가입 급증 ⑨ 비정상 파일 업로드 거부 반복 ⑩ 정리 실패 상한 도달 (AUDIT-USER-003) ⑪ 예상하지 않은 운영 작업 (기록에 없는 배포·설정 변경). 확인 방법(조회 Script, 대시보드)은 운영 설계에서 정한다. |
| Related | NFR-AUDIT-003, NFR-OBS-003, NFR-OBS-005, NFR-OPER-003, 지침서 80절 |
| Verification | 운영 설계 점검, TEST-SEC-066 |
| Status | Draft |

### SEC-MON-002 Security Alert 후보

| 항목 | 내용 |
|---|---|
| Policy | 다음은 Alert 후보이다. Alert 제공 여부·도구·통보 방법은 운영 설계에서 정한다 (NFR-OBS-005 TBD). 기준 수치는 운영 데이터를 보고 정한다. |
| Related | NFR-OBS-005, 지침서 81절 |
| Status | Draft |

| Alert 후보 | 계기 | 우선순위 |
|---|---|---|
| 로그인 실패 급증 (Credential Stuffing 의심) | 짧은 시간 실패 수가 평소보다 크게 증가 | High |
| 갱신 Credential 재사용 감지 | 1건 이상 | High |
| Daily AI Call Cap 근접·도달, AI 비용 급증 | 상한의 일정 비율 도달 | High |
| 다른 Account 접근 거부 반복 | 같은 Account·출처 반복 | Medium |
| 메일 발송 급증·발송 실패 지속 | 평소 대비 급증 / 연속 실패 | Medium |
| TLS 인증서 만료 임박 | 만료 전 일정 기간 | High |
| Backup 실패·누락 | 하루 Backup 미생성 | High |
| 정리 실패 상한 도달 | 1건 이상 | Medium |
| 저장 공간 부족 | 사용률 기준 (NFR-OBS-004) | Medium |
| 대량 Account Deletion | 짧은 시간 다수 | Low |

### SEC-MON-003 보안 사고 대응

| 항목 | 내용 |
|---|---|
| Purpose | 보안 사고·개인정보 유출 의심 시 필요한 정보와 첫 대응을 미리 정한다. |
| Policy | ① **필요 정보** : Audit 기록(1년), 오류 Log, 배포 기록, Backup 시점, Secret 교체 이력 ② **첫 대응 순서** : 확인 → 차단(관련 Login Session 긴급 무효화, 외부 Key 폐기, 필요 시 서비스 일시 중단) → Secret 교체(SEC-SECRET-007) → 영향 범위 확인(어떤 User·어떤 데이터) → 복구 → 기록 ③ **개인정보 유출 시** : 법정 기한 안에 정보주체 통지와 관계 기관 신고 필요 여부를 판단한다 (SEC-PRIV-009) ④ 대응 Runbook은 운영 설계(TASK-00000012)에서 작성한다. |
| Related | 지침서 112절 13항, NFR-OBS-002 |
| Verification | 운영 Runbook 검토 |
| Status | Draft |

## 5. Open Questions

- OQ-SEC-005 : 법적 보관·통지 의무 확인 (Q-50)
- Audit 보관 기간 1년 확인 : Q-46
