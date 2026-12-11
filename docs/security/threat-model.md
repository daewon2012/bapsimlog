# 밥심로그 Threat Model (간단 검토)

- 작성 : TASK-00000006 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/security.md` 11절, 105절
- 상위 문서 : [security-policy.md](security-policy.md) (ASSET, SA, TB 정의)
- 위험 등급은 근거 없이 세밀하게 계산하지 않고 Critical / High / Medium / Low 4단계로만 둔다 (지침서 105절). 기준 : 영향 = User 다수 데이터·Account 탈취·비용이면 High 이상, 발생 가능성 = 공개 진입점에서 자동화 공격이 가능하면 높음.

---

## 1. 위협 목록

지침서 11절 필수 위협과 밥심로그 특성(외부 Vision LLM, Meal Photo, 1인 운영, 단일 Host)에서 나온 위협이다.

| TH | Threat | 주요 Asset | 경계 | 대응 정책 |
|---|---|---|---|---|
| TH-01 | Credential Theft (비밀번호 추측·Phishing·유출 재사용) | ASSET-02 | TB-01, TB-05 | SEC-AUTHN-006, 007, 020, SEC-DATA-003 |
| TH-02 | Account Takeover — Brute Force·Credential Stuffing | ASSET-01, 02 | TB-01 | SEC-AUTHN-009, SEC-APP-006, SEC-MON-001 |
| TH-03 | Session Hijacking·Token Theft (기기·Log·전송 구간) | ASSET-03 | TB-01 | SEC-SESS-001 ~ 008, SEC-DEVICE-001 |
| TH-04 | Replay (SNS 인증 결과·갱신 Credential·재인증 결과 재사용) | ASSET-03 | TB-01 | SEC-AUTHN-003, 014, SEC-SESS-003, SEC-API-004 |
| TH-05 | SNS 인증 결과 위조·다른 App용 Token 사용 | ASSET-01 | TB-01, TB-04 | SEC-AUTHN-003, 004 |
| TH-06 | Account Enumeration (가입 Email 확인) | ASSET-01 | TB-01, TB-05 | SEC-AUTHN-008, 012, SEC-API-001 |
| TH-07 | Email Link 추측·가로채기·재사용·가짜 Domain | ASSET-04 | TB-05 | SEC-AUTHN-010, 011, 020, SEC-NET-010, SEC-DEVICE-005 |
| TH-08 | 메일 폭탄·발송 비용 남용 | ASSET-04, 발송 평판 | TB-01 | SEC-AUTHN-012 |
| TH-09 | Unauthorized Resource Access (IDOR, 다른 User Meal Record·Meal Photo) | ASSET-06, 07 | TB-09 | SEC-AUTHZ-002 ~ 004, SEC-API-002 |
| TH-10 | Privilege Escalation·Mass Assignment (Account 식별자·Value Source·합계 조작) | ASSET-07, 10 | TB-01 | SEC-AUTHZ-006, SEC-APP-005 |
| TH-11 | Injection (SQL, Command, Log) | ASSET-14 | TB-02 | SEC-APP-001, 002 |
| TH-12 | XSS·CSRF (Web 안내 페이지) | ASSET-21 | TB-05 | SEC-APP-003, 004, 010, SEC-API-005 |
| TH-13 | Malicious File Upload (위장 형식, 압축 폭탄, 손상 파일) | ASSET-14 | TB-01 | SEC-FILE-001, 003, 005, SEC-API-003 |
| TH-14 | 사진 메타데이터(위치)·사진 내용 노출 | ASSET-06 | TB-01, TB-04 | SEC-FILE-002, SEC-AUTHZ-004, SEC-PRIV-010 |
| TH-15 | Prompt Injection·신뢰할 수 없는 AI 응답 | ASSET-07 | TB-04 | SEC-APP-008 |
| TH-16 | 외부 AI 제공자로의 개인정보 과다 전송·학습 사용·국외 처리 | ASSET-06, 07 | TB-04 | SEC-DATA-005, SEC-PRIV-004 |
| TH-17 | AI 비용 남용 (Denial of Wallet)·API 자동화 남용 | ASSET-10 | TB-01 | SEC-AUTHZ-008, SEC-APP-006, SEC-API-009 |
| TH-18 | Secret Leakage (저장소, Image, Log, App 파일) | ASSET-16 | TB-06 | SEC-SECRET-001 ~ 011 |
| TH-19 | Network Eavesdropping·중간자 | ASSET-03, 06 | TB-01, TB-04 | SEC-NET-005, SEC-AUTHN-019, SEC-DEVICE-003 |
| TH-20 | Database·관리 Port 노출, 내부 Network 무조건 신뢰 | ASSET-14, 20 | TB-02, TB-03, TB-06 | SEC-NET-001 ~ 004, 009, SEC-AUTHN-018 |
| TH-21 | Backup Leakage (암호화 안 된 Backup, 같은 Disk 보관) | ASSET-15 | TB-07 | SEC-BACKUP-001 ~ 003, SEC-SECRET-011 |
| TH-22 | 삭제 데이터 부활 (Backup 복원) | ASSET-06, 07, 11 | TB-07 | SEC-BACKUP-004, SEC-DATA-007 |
| TH-23 | Audit Log Tampering·기록 누락 | ASSET-12 | TB-06 | SEC-AUDIT-003, 004, 007 |
| TH-24 | 개인정보·Secret의 Log·오류 응답 노출 | ASSET-13 | TB-01, TB-02 | SEC-DATA-004, SEC-SECRET-008, SEC-APP-007, SEC-AUDIT-005 |
| TH-25 | Denial of Service (요청 폭주, 큰 요청) | ASSET-14, 20 | TB-01 | SEC-NET-008, SEC-APP-006, SEC-API-003 |
| TH-26 | Supply Chain (Dependency·Base Image·서명 Key) | ASSET-18, 19 | TB-08 | SEC-OPS-003, 004, SEC-SECRET-010 |
| TH-27 | 기기 분실·도난, 재설치 후 남은 로그인 정보 | ASSET-03 | User 기기 | SEC-DEVICE-001, 002, SEC-AUTHN-014 |
| TH-28 | Path Traversal | ASSET-14 | TB-02 | SEC-APP-009, SEC-FILE-003 |
| TH-29 | 특권 오용·Operator 환경(개발 PC) 침해 | ASSET-14 ~ 20 | TB-06 | SEC-AUTHZ-007, SEC-AUTHN-017, SEC-AUDIT-007, SEC-OPS-005 |
| TH-30 | 보호 수준이 낮은 Test·Stage·개발 환경의 실제 개인정보 | ASSET-06, 07 | TB-10 | SEC-DATA-009, SEC-NET-006, SEC-SECRET-003 |

- 지침서 11절 항목 중 **Tenant Data Leakage**는 Tenant가 없어 Account 사이 유출(TH-09)로 대체했다. **Device Impersonation**은 관리 기기가 없어 Not Applicable이다.

## 2. Security Risk Register

| Risk | Asset | Threat | Impact | Likelihood | Level | Control | Status |
|---|---|---|---|---|---|---|---|
| RISK-SEC-001 | Email Login Account | TH-02 Credential Stuffing | High | 높음 | High | SEC-AUTHN-006, 009, SEC-MON-002 | Draft (값 Q-46) |
| RISK-SEC-002 | Meal Record·Meal Photo | TH-09 IDOR | Critical | 중간 | Critical | SEC-AUTHZ-002 ~ 004, TEST-SEC-025 | Draft |
| RISK-SEC-003 | AI 비용 | TH-17 비용 남용 | High | 높음 | High | SEC-AUTHZ-008, SEC-APP-006 | Draft |
| RISK-SEC-004 | Meal Photo·식사 기록 | TH-16 외부 AI 제공자 데이터 사용·국외 처리 | High | 중간 | High | SEC-DATA-005, SEC-PRIV-004 | Open (OQ-SEC-004) |
| RISK-SEC-005 | Secret 전체 | TH-18 local 파일·개발 PC 유출 | High | 중간 | High | SEC-SECRET-001 ~ 007 | Draft |
| RISK-SEC-006 | Backup | TH-21 Backup 유출 | High | 낮음 | High | SEC-BACKUP-001 ~ 003 | Draft |
| RISK-SEC-007 | Database·Meal Photo Disk | 저장소 암호화 불가 시 Disk 유출 | Medium | 낮음 | Medium | SEC-DATA-003 ② | Open (Pub Host 환경 TBD) |
| RISK-SEC-008 | 전체 | TH-29 1인 운영 — 직무 분리 불가, Operator 환경 침해 시 전체 영향 | High | 낮음 | High | SEC-AUTHZ-007, SEC-AUTHN-017, SEC-OPS-005 | Accepted (기록·점검으로 보완) |
| RISK-SEC-009 | Audit 기록 | TH-23 Operator 자신의 기록 변조 | Medium | 낮음 | Low | SEC-AUDIT-004 | Accepted |
| RISK-SEC-010 | 삭제된 Meal Record | TH-22 Backup 복원 시 개별 삭제 Meal Record 부활 (Account 단위만 재삭제) | Low | 낮음 | Low | SEC-BACKUP-004, Runbook 고지 | Accepted |
| RISK-SEC-011 | Email 인증 | 메일 보안 검사기의 자동 Link 열기로 인증 완료 | Low | 중간 | Low | SEC-APP-004 ③ | Accepted |
| RISK-SEC-012 | Login Session | Network 단절 Logout 시 Server 갱신 Credential 잔존 (최대 30일, 기기에서는 삭제됨) | Low | 낮음 | Low | SEC-SESS-004 ① | Accepted |
| RISK-SEC-013 | 식사 기록 값 | TH-15 Prompt Injection으로 잘못된 추정값 | Medium | 중간 | Medium | SEC-APP-008, 추정값 표시·User 수정 | Draft |
| RISK-SEC-014 | Test·Stage 통신 | 내부망 평문 예외 | Low | 낮음 | Low | SEC-NET-006 조건 | Accepted (Exception) |
| RISK-SEC-015 | Pub Host | TH-20 관리 접근 경로 미확정 | High | 중간 | High | SEC-NET-004 | Open (OQ-SEC-006) |
| RISK-SEC-016 | 유출 통지 | SNS Login User는 Email 연락처가 없어 개별 통지 어려움 | Low | 낮음 | Low | SEC-PRIV-009 (App 공지) | Accepted |
| RISK-SEC-017 | 규정 준수 | 건강 관련 정보의 법적 분류·국외 이전 요건 불명확 | Medium | 중간 | Medium | SEC-PRIV-005, SEC-PRIV-004 | Open (OQ-SEC-005) |

```mermaid
quadrantChart
    title 보안 위험 (영향 vs 발생 가능성)
    x-axis "발생 가능성 낮음" --> "발생 가능성 높음"
    y-axis "영향 낮음" --> "영향 높음"
    quadrant-1 "우선 통제"
    quadrant-2 "예방·대비"
    quadrant-3 "수용·관찰"
    quadrant-4 "운영 통제"
    R01 Credential Stuffing: [0.8, 0.75]
    R02 IDOR: [0.55, 0.95]
    R03 AI cost abuse: [0.8, 0.7]
    R04 AI data use: [0.5, 0.72]
    R05 Secret leak: [0.45, 0.8]
    R06 Backup leak: [0.25, 0.78]
    R07 Disk at rest: [0.25, 0.5]
    R08 Single operator: [0.3, 0.85]
    R13 Prompt injection: [0.55, 0.45]
    R15 Mgmt access: [0.5, 0.82]
    R17 Legal: [0.5, 0.5]
    R11 Link scanner: [0.55, 0.15]
```

| 등급 | 수 | Risk |
|---|---|---|
| Critical | 1 | RISK-SEC-002 |
| High | 7 | RISK-SEC-001, 003, 004, 005, 006, 008, 015 |
| Medium | 3 | RISK-SEC-007, 013, 017 |
| Low | 6 | RISK-SEC-009, 010, 011, 012, 014, 016 |
