# 2단계 : 위협 분석 (STRIDE)

- 작성 : TASK-00000009 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/architecture-security.md` 7절
- 입력 : 위협 후보 TH-01 ~ 30, 위험 RISK-SEC-001 ~ 017 ([threat-model.md](../../security/threat-model.md)), 데이터 흐름 DF-01 ~ 22 ([data-flow.md](data-flow.md))
- 통제 상세는 [security-controls.md](security-controls.md)

## 1. 평가 기준

| 항목 | 기준 |
|---|---|
| 가능성 | High : 공개 진입점에서 자동화 가능 / Medium : 인증 후 또는 조건이 필요 / Low : 내부 접근·특수 조건 필요 |
| 영향 | High : 다수 User 데이터, Account 탈취, 비용, Secret / Medium : 한 User 데이터, 서비스 일부 / Low : 정보 노출이 작음 |
| 위험 | 가능성 × 영향. High×High, High×Medium, Medium×High = **High** / Medium×Medium, High×Low, Low×High = Medium / 나머지 Low. 정책 단계 Risk Register(RISK-SEC) 등급이 더 높으면 그 등급을 따른다 |
| 잔여 위험 | 대응 통제를 구현한 뒤의 위험. Medium 이상 잔여 위험은 4절에 수용 근거를 쓴다 |

## 2. 위협 목록

| ID | 대상 요소 (DF / 구성 요소) | STRIDE | 위협 | 위협 후보 | 가능성 | 영향 | 위험 | 대응 통제 | 잔여 위험 |
|---|---|---|---|---|---|---|---|---|---|
| THR-001 | Email Login API (DF-02, `api` IA-IDENTITY-002) | S | 비밀번호 무차별 대입·Credential Stuffing | TH-01, TH-02 (RISK-SEC-001) | High | High | **High** | CTRL-AUTH-011, 012, 014, CTRL-APP-008, CTRL-LOG-007 | Medium |
| THR-002 | Email Sign Up·재설정 요청·Login API | I | 가입 Email 존재 확인 (Account Enumeration), 응답 시간 차이 | TH-06 | High | Medium | **High** | CTRL-AUTH-013, 017 | Low |
| THR-003 | SNS Login API (DF-02) | S | 위조 ID Token, 다른 App용 Token 사용 | TH-05 | Medium | High | **High** | CTRL-AUTH-008, 023 | Low |
| THR-004 | SNS Login·재인증 API | S | 같은 ID Token 재사용 (Replay) | TH-04 | Medium | High | **High** | CTRL-AUTH-008, 009, 019 | Low |
| THR-005 | Login Session 전달 (DF-03, DF-19) | I | URL·Log·Cache를 통한 Credential 유출 | TH-03, TH-24 | Medium | High | **High** | CTRL-AUTH-007, CTRL-LOG-004, CTRL-NET-005 | Low |
| THR-006 | Login Session 갱신 API | S | 탈취한 갱신 Credential 사용 | TH-03, TH-04 | Medium | High | **High** | CTRL-AUTH-004, CTRL-LOG-007 | Low |
| THR-007 | `mobile` 보안 저장소 | I | 기기 분실·재설치 후 남은 로그인 정보, Backup으로 다른 기기 이전 | TH-27 | Medium | Medium | Medium | CTRL-CLIENT-001, 002, CTRL-AUTH-019 | Low |
| THR-008 | Email Link (DF-11, DF-12) | S | Link 추측·가로채기·재사용, Referer 유출 | TH-07 | Medium | High | **High** | CTRL-AUTH-015, 016, CTRL-APP-019 | Low |
| THR-009 | 메일 발송 요청 API | D | 메일 폭탄·발송 비용·발송 평판 남용 | TH-08 | High | Medium | **High** | CTRL-AUTH-017, CTRL-APP-008, CTRL-LOG-007 | Low |
| THR-010 | 메일 발송 Domain | S | 밥심로그를 사칭한 위조 메일 (Phishing) | TH-01, TH-07 | Medium | Medium | Medium | CTRL-AUTH-024 | Low (발송 Domain 확정 전 Medium) |
| THR-011 | Meal Record·Meal Photo·Draft API (DF-04 ~ 06) | E / I | 식별자 변경으로 다른 Account 데이터 접근 (IDOR) | TH-09 (RISK-SEC-002 Critical) | Medium | High | **High** | CTRL-AUTHZ-001, 002, 003, 005 | Low |
| THR-012 | 식사 기록 API | T | Account 식별자·합계·Value Source·상태 값 조작 (Mass Assignment) | TH-10 | Medium | Medium | Medium | CTRL-APP-003, CTRL-AUTHZ-001 | Low |
| THR-013 | Food Recognition·Manual Entry API | D | AI 비용 남용 (Denial of Wallet), 다중 Account 자동화 | TH-17 (RISK-SEC-003) | High | High | **High** | CTRL-AUTHZ-006, CTRL-APP-008, CTRL-AUTH-017, CTRL-LOG-007, CTRL-CLIENT-008 | Medium |
| THR-014 | `api` → `db` (DF-14) | T / I | SQL·Command·Log Injection | TH-11 | Low | High | Medium | CTRL-APP-001, 004, CTRL-LOG-004 | Low |
| THR-015 | Web 안내 페이지 | T | XSS (Template·메일 본문) | TH-12 | Low | Medium | Low | CTRL-APP-005, 019 | Low |
| THR-016 | Web 안내 페이지 Form (재설정, Web 삭제 요청) | T | CSRF로 비밀번호 변경·삭제 요청 | TH-12 | Medium | High | **High** | CTRL-APP-006, 019 | Low |
| THR-017 | Meal Photo 업로드 (DF-05) | D / T | 위장 형식·Decompression Bomb·손상 파일 | TH-13 | Medium | Medium | Medium | CTRL-NET-008, CTRL-APP-012, 013, 014 | Low |
| THR-018 | Meal Photo 저장·AI 전송 (DF-05, DF-07) | I | 사진 위치·기기 메타데이터 노출 | TH-14 | High | Medium | **High** | CTRL-CLIENT-007, CTRL-APP-013, CTRL-DATA-003 | Low |
| THR-019 | AI 응답 (DF-08) | T | Prompt Injection, 구조·범위 밖 응답 | TH-15 (RISK-SEC-013) | Medium | Medium | Medium | CTRL-APP-010 | Medium |
| THR-020 | AI 전송 (DF-07) | I | 제공자 과다 전송·학습 사용·국외 처리 | TH-16 (RISK-SEC-004) | Medium | High | **High** | CTRL-DATA-003, 012 | Medium |
| THR-021 | Secret (env.*.local, Image, Package, 개발 PC) | I | Secret 유출 | TH-18 (RISK-SEC-005) | Medium | High | **High** | CTRL-SECRET-001 ~ 005, 011, CTRL-SUPPLY-006 | Medium |
| THR-022 | TB-01, TB-04 전송 구간 | I / T | 도청·중간자 | TH-19 | Low | High | Medium | CTRL-NET-005, CTRL-AUTH-023, CTRL-CLIENT-004 | Low |
| THR-023 | Host Port (`db`, `api`, Docker) | I / E | Database·관리 Port 노출, 내부 Network 무조건 신뢰 | TH-20 | Medium | High | **High** | CTRL-NET-001, 002, 003, CTRL-AUTH-022 | Low |
| THR-024 | Backup (DF-16) | I | 암호화 안 된 Backup·같은 Disk 보관 유출 | TH-21 (RISK-SEC-006) | Low | High | **High** | CTRL-DATA-007, 008, 009, CTRL-SECRET-010 | Low |
| THR-025 | Backup 복원 | T | 삭제 Account 데이터 부활 | TH-22 | Medium | Medium | Medium | CTRL-DATA-009 | Low (RISK-SEC-010 수용) |
| THR-026 | Audit 기록 (DF-20) | R / T | Audit 변조·누락, 행위 부인 | TH-23 (RISK-SEC-009) | Low | Medium | Low | CTRL-LOG-001, 002, 005 | Low (Operator 자신 변조는 수용) |
| THR-027 | Log·오류 응답 (DF-19) | I | 개인정보·Secret이 Log·오류 응답에 노출 | TH-24 | Medium | High | **High** | CTRL-LOG-003, 004, CTRL-APP-009, CTRL-SECRET-005 | Low |
| THR-028 | `edge`, `api` | D | 요청 폭주·큰 요청·느린 요청 | TH-25 | Medium | Medium | Medium | CTRL-NET-008, CTRL-APP-008, CTRL-NET-011 | Medium |
| THR-029 | Dependency·Base Image·Release Package | T | 취약 Dependency, 변조 Image·Package | TH-26 | Medium | High | **High** | CTRL-SUPPLY-001 ~ 005 | Medium |
| THR-030 | Meal Photo 저장 경로 | I / E | Path Traversal | TH-28 | Low | High | Medium | CTRL-APP-011 | Low |
| THR-031 | Operator 환경 (Z-MGMT) | E | 특권 오용, 개발 PC 침해 → 전체 영향 | TH-29 (RISK-SEC-008) | Low | High | **High** | CTRL-AUTHZ-007, CTRL-AUTH-025, CTRL-NET-012, CTRL-LOG-005 | Medium |
| THR-032 | Test·Stage Host | I | 보호 수준이 낮은 환경의 실제 개인정보 | TH-30 | Low | High | Medium | CTRL-DATA-010, CTRL-NET-006, CTRL-SECRET-001 | Low |
| THR-033 | Pub Host SSH (TB-06) | E | 관리 접근 경로 미확정 상태의 SSH 노출 | TH-20 (RISK-SEC-015) | Medium | High | **High** | CTRL-NET-003, 004, CTRL-AUTH-025 | Medium (OQ-SECARCH-001) |
| THR-034 | `edge` → `api` 출처 정보 | S | `X-Forwarded-For` 위조로 출처 단위 제한 우회 | TH-25, TH-02 | Medium | Medium | Medium | CTRL-NET-009 | Low |
| THR-035 | Account Deletion | R | 삭제 요청·완료 부인, 삭제 불완전 | TH-23 | Low | Medium | Low | CTRL-DATA-005, CTRL-LOG-001 | Low |
| THR-036 | Account Deletion API | E | 탈취한 Login Session으로 재인증 없이 삭제 | TH-03 | Medium | High | **High** | CTRL-AUTH-019, 005 | Low |
| THR-037 | `DELETING`·삭제 Account | E | 삭제 중 Account의 Login Session 계속 사용 | TH-03 | Low | Medium | Low | CTRL-AUTHZ-004, CTRL-AUTH-003 | Low |
| THR-038 | Web 계정 삭제 요청 Form | S | Form을 통한 비밀번호 대입 | TH-02 | Medium | High | **High** | CTRL-AUTH-014, CTRL-APP-006, 008 | Low |
| THR-039 | 공개 Health·문서 경로 | I | 내부 구성·버전 정보 노출 | TH-20, TH-24 | Medium | Low | Low | CTRL-APP-018, CTRL-NET-007, CTRL-APP-009 | Low |
| THR-040 | S1 App 릴리즈 결과물 | I / T | 평문 통신 허용, Debug 기능, App 안 Secret | TH-18, TH-19 | Low | High | Medium | CTRL-CLIENT-004, CTRL-SECRET-004 | Low |
| THR-041 | Email Link Deep Link (DF-13) | S | 다른 App이 Link를 가로챔 (Custom Scheme 하이재킹) | TH-07 | Low | High | Medium | CTRL-CLIENT-006, CTRL-NET-013 | Low |
| THR-042 | 갱신 동시 요청 | T | 경쟁 조건으로 Login Session 중복 발급 | TH-04 | Low | Medium | Low | CTRL-AUTH-004, CTRL-CLIENT-003 | Low |
| THR-043 | Recognition Limit 동시 요청 | T | 경쟁 조건으로 한도 초과 | TH-17 | Medium | Medium | Medium | CTRL-AUTHZ-006, CTRL-APP-016 | Low |
| THR-044 | Container (`api`, `worker`, `edge`) | E | Container 침해 후 Host·다른 Container로 확산 | TH-29, TH-13 | Low | High | Medium | CTRL-NET-011, 002, CTRL-SECRET-002 | Low |
| THR-045 | SNS 연결 해제 실패 (DF-10) | I | Account 삭제 후 SNS 연결 정보 잔존 | (정책 SEC-PRIV-007) | Medium | Low | Low | CTRL-AUTHZ-008, CTRL-DATA-005 | Low |
| THR-046 | Operator의 개인 데이터 조회 | I | Need-to-Know 위반 조회·추출 | TH-29 | Low | High | Medium | CTRL-AUTHZ-007, CTRL-LOG-005 | Medium |
| THR-047 | Database 계정 | E | Application 계정 탈취 시 Schema 변경·다른 권한 사용 | TH-20 | Low | High | Medium | CTRL-AUTH-022, CTRL-NET-002 | Low |
| THR-048 | TLS 인증서 | D | 인증서 만료로 서비스 중단·평문 우회 유도 | TH-19 | Low | Medium | Low | CTRL-SECRET-008, CTRL-LOG-007 | Low |
| THR-049 | 월간·목록 조회 API | I / D | 탈취 Session으로 대량 수집, 임의 기간 대량 조회 | TH-25, TH-03 | Low | Medium | Low | CTRL-APP-001, 008, CTRL-AUTHZ-002 | Low |
| THR-050 | 구버전 App | T | 보안 결함이 있는 이전 App 계속 사용 | (SEC-API-006) | Low | Medium | Low | CTRL-APP-017 | Low |

## 3. 위험 분포

| 위험 | 수 | THR |
|---|---|---|
| High | 22 | THR-001 ~ 006, 008, 009, 011, 013, 016, 018, 020, 021, 023, 024, 027, 029, 031, 033, 036, 038 |
| Medium | 18 | THR-007, 010, 012, 014, 017, 019, 022, 025, 028, 030, 032, 034, 040, 041, 043, 044, 046, 047 |
| Low | 10 | THR-015, 026, 035, 037, 039, 042, 045, 048, 049, 050 |

```mermaid
pie title 위협 위험 분포 (THR 50개)
    "High" : 22
    "Medium" : 18
    "Low" : 10
```

```mermaid
quadrantChart
    title 주요 위협 (가능성 vs 영향, 통제 전)
    x-axis "가능성 낮음" --> "가능성 높음"
    y-axis "영향 낮음" --> "영향 높음"
    quadrant-1 "우선 통제"
    quadrant-2 "예방·대비"
    quadrant-3 "수용·관찰"
    quadrant-4 "운영 통제"
    THR-001 Stuffing: [0.85, 0.85]
    THR-011 IDOR: [0.55, 0.95]
    THR-013 AI cost: [0.85, 0.8]
    THR-009 Mail bomb: [0.85, 0.5]
    THR-018 Photo GPS: [0.8, 0.55]
    THR-021 Secret leak: [0.5, 0.88]
    THR-024 Backup leak: [0.2, 0.85]
    THR-031 Operator: [0.2, 0.92]
    THR-033 SSH path: [0.5, 0.8]
    THR-019 Prompt inj: [0.5, 0.45]
    THR-028 Flood: [0.55, 0.5]
    THR-015 XSS: [0.2, 0.4]
```

## 4. 수용하는 잔여 위험 (Medium 이상)

모든 High 위험은 대응 통제를 가진다. 통제 후에도 Medium으로 남는 위험은 아래 근거로 수용하고, 사용자 확인을 [open-questions.md](open-questions.md) OQ-SECARCH-008 (Q-61)로 요청한다.

| THR | 잔여 위험 | 수용 근거 | 재검토 계기 |
|---|---|---|---|
| THR-001 | 다른 서비스에서 유출된 같은 비밀번호로 한 번에 로그인 (Stuffing 중 성공 건) | MFA 미적용(SEC-AUTHN-016, N/A 정책), 거부 목록·실패 제한·출처 제한·급증 감시로 규모를 제한. 결제·관리자 기능 없음 | 로그인 실패 급증 Alert 반복, 결제 도입 |
| THR-013 | 여러 Account를 만든 AI 비용 남용 | Account당 한도 + 전체 상한(Daily AI Call Cap) + 가입 출처 제한. App 무결성 확인은 Could (CTRL-CLIENT-008 도입 기준) | Daily AI Call Cap 도달이 7일 중 3일 이상 |
| THR-019 | 범위 안이지만 틀린 추정값 | "추정값" 표시와 User 수정 (FR-MEAL-006, 009), 구조·범위 검증으로 위험 상한 (RISK-SEC-013) | User 신고·이상값 관측 |
| THR-020 | 제공자 측 처리 (국외, 짧은 보관) | WA-54 : 학습 미사용 조건 필수, 국외 처리는 고지 후 허용. 전송 최소화 | 제공자·약관 변경 (NFR-MAIN-001) |
| THR-021 | 개발 PC 침해 시 local 파일 유출 | 1인 운영. 개발 PC 보호(SEC-OPS-005 ④), 환경별 Secret 분리로 피해 범위 제한, 교체 절차 | Operator 추가, 유출 의심 |
| THR-028 | Edge 단 Rate Limit 없음 (ADR-011), 단일 Host 용량 | 출처 단위 제한을 `api` Middleware가 수행, 요청 크기·시간 상한. 대규모 DDoS는 단일 Host 범위 밖 | 요청 폭주 관측 → Edge Rate Limit·외부 보호 서비스 ADR |
| THR-029 | 공개 전 취약점(0-day), 검사 도구 오탐·미탐 | Release마다 검사, Digest 고정, 정기 갱신 | 심각 취약점 공지 |
| THR-031 | 1인 운영에서 직무 분리 불가 (RISK-SEC-008 Accepted) | 운영 기록·사후 점검으로 보완 | Operator 2명 이상 |
| THR-033 | Pub Host 관리 접근 방식 미정 | WA-56 : 사용자가 설정값으로 채움. 결정 전 원칙(인터넷 전체 공개 금지)을 배포 전 점검으로 강제 | OQ-SEC-006 / WA-56 값 확정 |
| THR-046 | Operator 자신의 목적 외 조회 | 기록·사후 검토 (Need-to-Know, SEC-AUTHZ-007) | Operator 추가 |
