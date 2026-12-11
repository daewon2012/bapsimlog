# 밥심로그 Data Security 정책 (Backup Security 포함)

- 작성 : TASK-00000006 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/security.md` 60 ~ 67절, 85절
- 상위 문서 : [security-policy.md](security-policy.md). 개인정보 법적 측면은 [compliance.md](compliance.md)
- 데이터 개념은 `docs/domain/domain-model.md`의 Entity·속성을 기준으로 한다. 저장 형식·Table·암호화 구현 위치는 Database 설계(TASK-00000010)·보안 Architecture(TASK-00000009)에서 정한다.
- Related Features : TBD (TASK-00000008). 모든 정책 Status `Draft`.

---

## 1. Data Classification

### SEC-DATA-001 데이터 등급

| 항목 | 내용 |
|---|---|
| Purpose | 데이터마다 보호 수준을 정해 암호화·Log·접근·보관 규칙의 기준으로 쓴다. |
| Policy | 모든 데이터는 아래 4등급 중 하나로 분류한다. 새 데이터 항목을 추가할 때(Database 설계 등) 등급을 함께 정한다. 등급이 다른 데이터가 섞이면 높은 등급을 따른다. |
| Related | NFR-PRIV-002, constraints.md 4절 |
| Verification | Database 설계 검토 (모든 Column에 등급 표시) |
| Status | Draft |

| 등급 | 의미 | 예 | 기본 통제 |
|---|---|---|---|
| **R (Restricted)** | 유출 시 Account 탈취·대규모 피해, 또는 가장 민감한 개인 데이터 | 비밀번호 Hash, Login Session Credential(Hash), Email Link 값(Hash), Secret 전체, Backup 파일, **Meal Photo** (얼굴·장소·생활이 찍힐 수 있음) | 원문 저장 금지(Credential류), 소유 확인 후만 제공, Log 금지, Backup 암호화 |
| **C (Confidential)** | User 개인정보, 식생활·건강 관련 정보 | Email 주소, SNS 고유 식별자, Account 상태·시각, Consent, Daily Calorie Goal·이력, Meal Record·Food Item·Nutrition, Daily Intake·Monthly Eating Habit(계산 값), Recognition Usage, 요청 출처(IP), Audit 기록 | 본인·Need-to-Know만, Log에 원문 금지(Account 식별자로 대체), 전송 암호화 |
| **I (Internal)** | 운영 정보, 공개하면 공격에 도움이 될 수 있음 | 설정값(Recognition Limit 등), 버전·배포 기록, 오류 Log(개인 데이터 제외), 집계 운영 지표, 내부 구성 정보 | Operator만, 오류 응답에 노출 금지 |
| **P (Public)** | 공개 정보 | 서비스 이용약관·개인정보 처리 방침 본문, 공개 Health 상태, App Store 공개 정보 | 무결성(변조 방지)만 |

```mermaid
pie title 2절 데이터 목록의 등급 분포 (수집하는 16개 항목)
    "R Restricted" : 5
    "C Confidential" : 10
    "I Internal" : 1
```

## 2. Sensitive Data 목록 (Personal Data Inventory)

| 데이터 (domain 개념) | 등급 | 수집 목적 | 저장 위치 | 보관 기간 (SEC-DATA-006) | 접근 주체 | 외부 전달 |
|---|---|---|---|---|---|---|
| Email 주소 (Email Login) | C | 로그인 식별, 인증·재설정 메일 | Database | Account 삭제까지 (미인증 7일) | 본인, Operator(조사) | Email 시스템 (발송) |
| 비밀번호 | R | Email Login | Database (Hash만) | Account 삭제까지 | 없음 (검증만) | 없음 |
| SNS 고유 식별자 | C | SNS Login 식별 | Database | Account 삭제까지 | Server | SNS Identity Provider (연결 해제) |
| SNS 제공 Email·이름 | C | **수집하지 않음** (식별에 필요 없음, SEC-DATA-005) | - | - | - | - |
| Login Session | R | 로그인 유지 | Database (Hash), User 기기 보안 저장소 | 종료 후 30일 | Server | 없음 |
| Email Link | R | 소유 확인·재설정 | Database (Hash) | 종료 후 7일 | Server | 메일 본문으로 User에게 |
| Consent (동의 시각·문서 버전) | C | 동의 증빙 (NFR-PRIV-001) | Database | Account 삭제까지 | Operator(조사) | 없음 |
| Daily Calorie Goal·Goal Change | C | 목표 비교 | Database | Account 삭제까지 | 본인 | 없음 |
| Meal Photo | R | Food Recognition, 기록 확인 | Meal Photo 저장소 (메타데이터 제거본) | Meal Record 삭제·Account 삭제까지, 임시는 24시간 상한 | 본인 | AI Food Recognition Service (인식 시) |
| Meal Record·Food Item·Nutrition·식사 일시·User 시간대 | C | 식사 기록·집계 | Database | Meal Record 삭제·Account 삭제까지 | 본인 | Manual Entry 텍스트·수정 재계산 값은 AI 서비스로 |
| Daily Intake·Monthly Eating Habit | C | 현황 표시 | 계산 값 (저장 여부 Architecture) | 원천과 같음 | 본인 | 없음 |
| Recognition Usage | C | 한도 관리 | Database | 집계 날짜 후 TBD (Database 설계, 기본 90일 이내 권장) | Server, Operator | 없음 |
| 요청 출처 정보 (IP 등) | C | Rate Limit·보안 조사 | Audit (보안 이벤트), Rate Limit 저장소(단기) | Audit 1년 / Rate Limit 창 길이 | Operator(조사) | 없음 |
| Account Deletion Record | C (식별 불가 수준) | Backup 복구 후 재삭제, 삭제 이행 증빙 | Database | 삭제 일시 후 1년 | Operator | 없음 |
| Audit 기록 | C | 보안 조사·이행 증빙 | Audit 저장소 | 1년 | Operator | 없음 |
| Application Log | I | 오류 진단 | Host Log | TBD (NFR-OBS-005, 운영 설계 — 상한 권장 90일) | Operator | 없음 |
| Backup | R | 복구 | Backup 저장소 | 14일 (WA-35) | Operator | 없음 |

## 3. Data Security 정책

### SEC-DATA-002 전송 구간 암호화

| 항목 | 내용 |
|---|---|
| Policy | C·R 등급 데이터가 Host 밖으로 오가는 모든 통신은 암호화한다. 상세는 SEC-NET-005 (예외 SEC-NET-006). |
| Related | NFR-SEC-003 |
| Verification | TEST-SEC-036 |
| Status | Draft |

### SEC-DATA-003 저장 데이터 보호 (Encryption at Rest)

| 항목 | 내용 |
|---|---|
| Purpose | Disk·Database·Backup 파일이 Host 밖으로 유출될 때 피해를 줄인다. 모든 데이터를 Application에서 직접 암호화한다고 가정하지 않는다 (지침서 64절). |
| Policy | ① **필수 (Must)** : 비밀번호는 적응형 Hash (SEC-AUTHN-007), Login Session·Email Link 값은 Hash 저장 (SEC-SESS-006, SEC-AUTHN-010), Backup은 암호화 (SEC-BACKUP-001), Secret은 SEC-SECRET 정책 ② **권장 (Should)** : Database·Meal Photo 저장소가 있는 Disk(Volume)의 암호화 — Pub Host 환경(TBD, WA-17)에서 가능한지 Architecture·배포 설계에서 확인하고, 불가하면 위험 수용으로 기록 (RISK-SEC-007) ③ Email·Meal Record의 Column 단위 Application 암호화는 **필수로 하지 않는다** — Reason : 단일 Host에서 Key와 데이터가 같은 곳에 있어 효과가 작고, Email은 검색(로그인)에 쓰인다. 보안 Architecture에서 재검토 가능 ④ Application Log에는 C·R 데이터를 쓰지 않으므로 Log 암호화는 요구하지 않는다. |
| Threats | TH-21, TH-01 |
| Related | NFR-SEC-004, NFR-BACKUP-003 |
| Verification | TEST-SEC-007, TEST-SEC-058 (Backup 파일을 Key 없이 열 수 없음) |
| Status | Draft |

### SEC-DATA-004 Log 개인정보 미기록과 Masking

| 항목 | 내용 |
|---|---|
| Purpose | Log가 개인정보·식생활 정보의 두 번째 저장소가 되는 것을 막는다. |
| Policy | ① Application Log·오류 Log·외부 연동 기록에 다음을 쓰지 않는다 : Meal Photo 내용·파일, Food Item 이름·양, Manual Entry 텍스트, Calorie·Macro 값, Email 주소 원문, 비밀번호, Login Session·Email Link 값, SNS 인증 결과 원문, AI 요청·응답 본문 (NFR-PRIV-002) ② User는 **내부 Account 식별자**로만 기록한다 ③ 화면·운영 도구·Audit 조회에 Email을 표시해야 하면 Masking 규칙을 쓴다 (아래 표) ④ 오류 진단에 필요한 값은 Field 이름·길이·형식 위반 종류만 기록한다 ⑤ Mobile App 오류 수집을 도입하면(NFR-OBS-006) 같은 규칙을 적용한다. |
| Threats | TH-24 |
| Related | NFR-PRIV-002, NFR-OBS-002, NFR-OBS-003, NFR-OBS-006 |
| Verification | TEST-SEC-041 (가입·기록·삭제 Scenario 실행 후 Log 검색 0건) |
| Status | Draft |

| 데이터 | Masking 규칙 | 사용 위치 |
|---|---|---|
| Email 주소 | 로컬부 앞 2자 + `***` + `@` + 도메인 (예 : `ki***@example.com`), 로컬부 2자 이하면 1자 + `***` | Web 안내 페이지, Operator 조회, 이미 가입 안내 메일 제외(본인 수신) |
| API Key | `****` + 끝 4자리 | 운영 확인 출력 |
| 요청 출처 IP | Audit에는 원문, Application Log에는 기록하지 않거나 마지막 부분 Mask | Audit / Log |
| Account 식별자 | Mask 없음 (내부 식별자, 개인 식별 불가 값으로 생성) | Log·Audit |

### SEC-DATA-005 외부 AI 전송 최소화

| 항목 | 내용 |
|---|---|
| Purpose | 외부 AI 제공자에게 필요 이상의 개인정보가 넘어가지 않게 하고, 넘어간 데이터가 제공자 쪽에서 다른 목적에 쓰이지 않게 한다. |
| Policy | ① AI Food Recognition Service에는 인식에 필요한 **Meal Photo(메타데이터 제거본) 또는 음식 이름·양 텍스트만** 보낸다. Email, 이름, Account 식별자, 기기 정보, 위치, 식사 일시는 보내지 않는다 (NFR-PRIV-003) ② 제공자 요청 추적이 필요하면 Account와 연결할 수 없는 1회성 요청 식별자만 쓴다 ③ **제공자 선정 조건 (Architecture 입력)** : 보낸 데이터를 모델 학습에 쓰지 않음, 보관 기간이 짧거나 보관하지 않음(제공자 정책·계약으로 확인), 전송 TLS, 국외 처리 시 국가 확인 — 조건을 만족하지 않으면 사용자 결정 필요 (OQ-SEC-004) ④ SNS Login 때 SNS가 주는 Email·이름·Profile은 요청·저장하지 않는다 (식별에 고유 식별자만 필요, SEC-AUTHN-004) — Provider 동의 화면에 Email 범위가 필수인 경우에도 저장하지 않는다. |
| Threats | TH-16, TH-14 |
| Related | NFR-PRIV-003, WA-09, RC-12, constraints.md 4절 |
| Verification | TEST-SEC-059 (AI 요청 내용 검사 — 식별 정보·메타데이터 없음) |
| Status | Draft |

### SEC-DATA-006 보관 기간과 파기

| 항목 | 내용 |
|---|---|
| Purpose | 목적이 끝난 데이터를 남기지 않는다 (Data Minimization, 지침서 84·85절). |
| Policy | 아래 표의 기간이 지나면 자동으로 파기한다. Backup 안의 데이터는 Backup 보관 기간(14일)이 끝날 때 함께 사라진다 (WA-40). 파기는 복구할 수 없는 삭제(Database 행 삭제, 파일 삭제)로 하고, 실패하면 Cleanup Task로 재시도한다 (WA-30). |
| Related | NFR-PRIV-005, NFR-BACKUP-004, NFR-AUDIT-002, WA-13, WA-16, WA-35, WA-40, WA-47, OQ-DOMAIN-009 |
| Verification | TEST-SEC-060 |
| Status | Draft |

| 데이터 | 보관 기간 | 파기 계기 | 근거 |
|---|---|---|---|
| Account·Email·비밀번호 Hash·SNS 식별자·Consent·Goal | Account Deletion까지 | Account Deletion | WA-13 |
| 미인증 Account (`PENDING_VERIFICATION`) | 가입 후 7일 | 자동 삭제 | WA-47 |
| Meal Record·Food Item | User 삭제 또는 Account Deletion까지 | 삭제 | WA-20, WA-13 |
| Meal Photo (`ATTACHED`) | Meal Record 삭제 또는 Account Deletion까지 | 삭제 | WA-16 |
| Meal Photo (`TEMPORARY`) | 업로드 후 최대 24시간 | 자동 정리 | ASSUMPTION-SEC-012 |
| Login Session 기록 | 종료(`EXPIRED`·`REVOKED`) 후 30일 | 자동 정리 | ASSUMPTION-SEC-011 |
| Email Link 기록 | 종료(`USED`·`EXPIRED`·`SUPERSEDED`) 후 7일 | 자동 정리 | ASSUMPTION-SEC-011 |
| Rate Limit 카운터 | 제한 창(최대 24시간) 종료 시 | 자동 만료 | SEC-AUTHN-009, 012 |
| **Account Deletion Record** (Account ID·삭제 일시) | **삭제 일시 후 1년.** 단, 어떤 경우에도 Backup 최대 보관 기간(현재 14일)보다 먼저 지우지 않는다 | 자동 정리 | **OQ-DOMAIN-009 결정**, ASSUMPTION-SEC-007 |
| Account Deletion 처리 기록 (단계별 결과) | 1년 | 자동 정리 | NFR-AUDIT-002 TBD 결정, ASSUMPTION-SEC-007 |
| Audit 기록 (보안 이벤트, 운영 기록) | 1년 | 자동 정리 | SEC-AUDIT-006 |
| Cleanup Task | 완료 후 30일 (실패 확인용) | 자동 정리 | Database 설계에서 확정 |
| Application Log | 운영 설계에서 확정 (권장 상한 90일) | 자동 정리 | NFR-OBS-005 |
| Backup | 14일 | 자동 정리 | WA-35 |

### SEC-DATA-007 Account Deletion 데이터 파기

| 항목 | 내용 |
|---|---|
| Purpose | Account Deletion 후 User 데이터가 운영 저장소에 남거나 Backup 복구로 되살아나지 않게 한다. |
| Policy | ① 재인증(SEC-AUTHN-014) 후 최종 확인 시 Account를 `DELETING`으로 바꾸고 모든 Login Session을 무효화한다 (같은 처리 단위) ② Meal Record·Meal Photo·Goal·Consent·Recognition Usage·Login Session·Email Link·Draft를 운영 저장소에서 삭제한다 ③ SNS 연결 해제를 요청한다 (SEC-PRIV-007) ④ 실패한 대상은 Cleanup Task로 재시도하고, 재시도 상한 도달 시 Operator 확인 대상이 된다 (WA-30) ⑤ 모두 끝나면 Account를 제거하고 Account Deletion Record(Account ID·삭제 일시만, BR-USER-010)를 남긴다 ⑥ Backup 복원 후에는 Account Deletion Record로 해당 Account를 다시 삭제한다 (SEC-BACKUP-004) ⑦ Audit 기록에는 Account 식별자가 남을 수 있으며 SEC-AUDIT-006 보관 기간 후 파기한다 — 처리 방침에 고지 (SEC-PRIV-006). |
| Threats | TH-22 |
| Related | FR-USER-003 ~ 006, NFR-PRIV-005, NFR-BACKUP-004, NFR-AUDIT-002, BR-USER-005 ~ 010, WA-13, WA-30, WA-40 |
| Verification | TEST-SEC-061 (삭제 후 Account 식별자로 Database·저장소 검색 0건, NFR-PRIV-005 AC-1) |
| Status | Draft |

```mermaid
sequenceDiagram
    participant U as User (S1 App)
    participant S as Server System
    participant DB as Database / Meal Photo 저장소
    participant IDP as SNS Identity Provider
    participant BK as Backup (14일)
    U->>S: Account Deletion 요청 + 재인증
    S->>DB: Account DELETING + 모든 Login Session REVOKED (한 처리 단위)
    S-->>U: 삭제 접수 안내 (기기 정보 삭제)
    S->>DB: Meal Record·Meal Photo·Goal 등 삭제
    S->>IDP: 연결 해제 요청
    alt 일부 실패
        S->>DB: Cleanup Task 등록 (재시도, 상한 시 Operator 확인)
    end
    S->>DB: Account 제거 + Account Deletion Record (ID·일시만, 1년)
    Note over BK: 삭제 전 Backup은 14일 후 자연 소멸
    Note over BK,DB: Backup 복원 시 Account Deletion Record로 다시 삭제
```

### SEC-DATA-008 Data Export

| 항목 | 내용 |
|---|---|
| Policy | ① User용 데이터 내보내기(Export) 기능은 없다 (요구사항 없음). 개인정보 열람 요구는 App 화면과 SEC-PRIV-007 절차로 대응한다 ② Operator가 User 개인 데이터를 파일로 추출하는 것은 법적 요구·User 요청·장애 조사로 한정하고, 추출 사실을 기록하며(AUDIT-OPS-006), 추출 파일은 암호화해 목적 달성 후 즉시 삭제한다 ③ 개발·테스트를 위해 Pub 데이터를 내보내지 않는다 (SEC-DATA-009). |
| Threats | TH-29, TH-30 |
| Related | 지침서 66절 |
| Verification | 운영 절차 점검 |
| Status | Draft |

### SEC-DATA-009 개발·테스트 환경 데이터

| 항목 | 내용 |
|---|---|
| Purpose | 보호 수준이 낮은 개발 PC·Test·Stage에 실제 User 개인정보가 들어가는 것을 막는다. |
| Policy | ① env.sandbox, Test Host, Stage Host에는 **Test 데이터만** 둔다 (내부 테스터가 실제 SNS 계정으로 가입하는 경우도 Test 데이터로 보고 Pub 데이터와 섞지 않음) ② Pub Database·Meal Photo를 다른 환경에 복사하지 않는다 ③ **예외 EXC-SEC-002** : Backup 복원 검증(NFR-BACKUP-004 AC-2, NFR-BACKUP-005, NFR-RECOVERY-001)은 기본으로 **Test Host 자신의 Backup**으로 수행한다. Pub Backup의 복원 확인이 꼭 필요하면 ⓐ Operator만 수행 ⓑ 복원한 환경의 외부 발송(Email·AI·SNS 연결 해제) 기능을 끈 상태 ⓒ 검증 직후 복원 데이터 삭제 ⓓ 수행 기록(AUDIT-OPS-005) 조건을 모두 지킨다. |
| Threats | TH-30 |
| Related | NFR-BACKUP-004, NFR-BACKUP-005, NFR-RECOVERY-001, NFR-RECOVERY-004, SEC-NET-006 |
| Verification | 운영 절차 점검 |
| Status | Draft (Security Policy Conflict SPC-02 해소안) |

## 4. Backup Security

### SEC-BACKUP-001 Backup 암호화

| 항목 | 내용 |
|---|---|
| Policy | Backup(Database Dump, Meal Photo Backup을 하는 경우 포함)은 **생성 시점에 암호화**한 뒤 저장·이동한다. 암호화 Key는 Backup과 다른 곳에 둔다 (SEC-SECRET-011). 방식은 보안 Architecture·운영 설계에서 정한다. |
| Threats | TH-21 |
| Related | NFR-BACKUP-003 (암호화 TBD 해소 : 필수) |
| Verification | TEST-SEC-058 |
| Status | Draft |

### SEC-BACKUP-002 Backup 저장 위치 분리

| 항목 | 내용 |
|---|---|
| Policy | Backup은 운영 Database와 같은 Disk에만 두지 않는다 (NFR-BACKUP-003 AC-1). Host 장애·침해에도 남도록 **Host 밖 저장소**를 권장한다 (Should). 저장 위치는 Pub Host 환경 확인 후 운영 설계에서 정한다 (OQ-SEC-006). |
| Threats | TH-21 |
| Related | NFR-BACKUP-003, NFR-RECOVERY-001 |
| Verification | 운영 설계 점검 |
| Status | Draft |

### SEC-BACKUP-003 Backup 접근·복원 권한

| 항목 | 내용 |
|---|---|
| Policy | Backup 읽기·복원·삭제는 Operator만 할 수 있다. 복원은 대상 환경·Backup 시점·사유를 기록한다 (AUDIT-OPS-005). Pub 복원은 데이터 손실·재삭제 처리를 포함하는 Runbook으로만 한다 (운영 설계). |
| Threats | TH-21, TH-29 |
| Related | NFR-RECOVERY-004 |
| Verification | 운영 Runbook 검토 |
| Status | Draft |

### SEC-BACKUP-004 Backup 보관·삭제와 삭제 데이터 재삭제

| 항목 | 내용 |
|---|---|
| Policy | Backup 보관 기간은 14일이며 지난 Backup은 자동 삭제한다 (WA-35). 삭제된 User 데이터는 Backup에서 따로 지우지 않고 14일 만료로 사라진다 (WA-40). Backup을 복원하면 **서비스를 열기 전에** Account Deletion Record의 모든 Account를 다시 삭제하고, 복원 시점 이후 삭제된 Meal Record는 복구될 수 있음을 Runbook·처리 방침에 반영한다 (Meal Record 개별 삭제 기록은 두지 않음 — RISK-SEC-010). |
| Threats | TH-22 |
| Related | NFR-BACKUP-001, NFR-BACKUP-004, WA-35, WA-40 |
| Verification | TEST-SEC-062 (삭제 전 Backup 복원 → 삭제 Account 로그인 불가, NFR-BACKUP-004 AC-2) |
| Status | Draft |

### SEC-BACKUP-005 Backup 무결성 확인

| 항목 | 내용 |
|---|---|
| Policy | Backup마다 무결성 값을 기록하고 복원 전에 확인한다. 복원 가능 여부를 정기적으로 확인한다 (주기 TBD, NFR-BACKUP-005, 운영 설계). Backup 실패는 감시 대상이다 (SEC-MON-002). |
| Related | NFR-BACKUP-005 |
| Verification | 복원 연습 |
| Status | Draft |

### SEC-BACKUP-006 Meal Photo Backup

| 항목 | 내용 |
|---|---|
| Policy | Meal Photo Backup 여부는 사용자 결정 대기다 (NFR-BACKUP-002, OQ-005). 하기로 정하면 SEC-BACKUP-001 ~ 005를 똑같이 적용한다 (보관 14일, 암호화, 삭제 Account 재삭제 포함). |
| Related | NFR-BACKUP-002 |
| Status | Draft (TBD) |

## 5. Open Questions

- OQ-SEC-004 : 외부 AI 제공자의 학습 미사용·보관·국외 처리 조건 (Q-49)
- OQ-SEC-006 : Backup 저장 위치 (Q-51)
- 보관 기간 값(1년, 30일, 7일, 24시간) 확인 : Q-46
