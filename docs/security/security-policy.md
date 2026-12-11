# 밥심로그 Security Policy

- 작성 : TASK-00000006 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/security.md` (108절 구조, 113절 Summary)
- 범위 : S1 App(Android·iOS) + Server System (D-02). 결제 제외 (D-04). 서비스 이름 밥심로그 (BapsimLog, D-01)
- 기준 : 사용자 결정(D) > `PLAN/Require.md` > 작업 가정(WA) > 보안 가정(ASSUMPTION-SEC, [assumptions.md](assumptions.md)). WA·가정을 쓴 곳에 ID를 표시했다.
- 이 단계는 **정책(무엇을 지키는가)** 만 정한다. 제품·Library·구성은 Architecture(TASK-00000007)와 보안 Architecture(TASK-00000009)에서 정하고, 이 문서의 자산·Actor·정책 ID는 이후 단계에서 재정의하지 않고 참조한다.
- 모든 정책의 Status는 `Draft`이다. Related Features는 Feature 설계(TASK-00000008) 후 [security-traceability.md](security-traceability.md)에서 연결한다.

## 문서 구성

| 문서 | 내용 | 정책 ID |
|---|---|---|
| security-policy.md (이 문서) | 목적, 범위, 원칙, 자산, Actor, Trust Boundary, Security Operations, 예외, 전체 Summary | SEC-OPS-001 ~ 007 |
| [threat-model.md](threat-model.md) | 위협 TH-01 ~ 30, 위험 RISK-SEC-001 ~ 017 | - |
| [authentication.md](authentication.md) | 인증, Login Session·Token | SEC-AUTHN-001 ~ 020, SEC-SESS-001 ~ 008 |
| [authorization.md](authorization.md) | 권한 모델, Permission Matrix | SEC-AUTHZ-001 ~ 008 |
| [network-security.md](network-security.md) | Zone, 노출, TLS, 관리 접근 | SEC-NET-001 ~ 010 |
| [application-security.md](application-security.md) | 입력 검증, Injection, XSS·CSRF, Rate Limit, AI 응답, File Upload | SEC-APP-001 ~ 010, SEC-FILE-001 ~ 005 |
| [api-security.md](api-security.md) | API 관점 통제, 외부 시스템 | SEC-API-001 ~ 009 |
| [secrets-management.md](secrets-management.md) | Secret Inventory, 보관·교체 | SEC-SECRET-001 ~ 011 |
| [data-security.md](data-security.md) | 등급, 개인 데이터 목록, 보관·파기, Backup | SEC-DATA-001 ~ 009, SEC-BACKUP-001 ~ 006 |
| [device-security.md](device-security.md) | User 기기(S1 App) 보안 | SEC-DEVICE-001 ~ 006 |
| [audit-policy.md](audit-policy.md) | Audit Event Catalog, Monitoring, 사고 대응 | SEC-AUDIT-001 ~ 007, SEC-MON-001 ~ 003 |
| [compliance.md](compliance.md) | 규정 후보, 동의, 위탁, 정보주체 권리 | SEC-PRIV-001 ~ 010 |
| [security-traceability.md](security-traceability.md) | NFR·FR·Domain 연결, Security Test, TBD 처리 | SEC-TEST-001 ~ 005, TEST-SEC-001 ~ 070 |
| [assumptions.md](assumptions.md) | 보안 가정 | ASSUMPTION-SEC-001 ~ 016 |
| [open-questions.md](open-questions.md) | Open Question, Conflict, Gap, Architecture 결정 항목 | OQ-SEC-001 ~ 008 |

---

## 1. Purpose

밥심로그가 다루는 개인 식생활 데이터(Meal Photo, Meal Record)와 Account를 보호하고, 외부 AI 서비스 사용과 1인 운영 환경에서 지켜야 할 보안·개인정보 보호 기준을 Architecture 설계 전에 확정한다.

## 2. Scope

| 포함 | 제외 |
|---|---|
| S1 App (Android·iOS), Server System (요청 처리, 배경 처리, Database, Meal Photo 저장소), Web 안내 페이지, Test·Stage·Pub Host, 개발 PC의 빌드·배포 경로, Backup, 외부 연동(AI, SNS, Email, App Distribution Platform) | 결제 (D-04), S2·S3 App (D-02, Server 공유 시 같은 정책 적용 — WA-15), 관리자 Web (WA-06), 관리 기기(IoT), 기기 OS·하드웨어 보안, Penetration Test 수행 |

## 3. Security Principles

| 원칙 | 밥심로그 적용 |
|---|---|
| Security by Design | 이 문서를 Architecture·Feature·Database 설계의 상위 기준으로 쓴다 |
| Least Privilege | Application Database 계정 최소 권한 (SEC-AUTHN-018), Container별 Secret (SEC-SECRET-002) |
| Default Deny | 허용 목록 밖 요청·Zone 간 통신·방화벽 Inbound 거부 (SEC-AUTHZ-001, SEC-NET-001, 009) |
| Defense in Depth | App과 Server 양쪽 메타데이터 제거 (SEC-FILE-002), 진입점과 Application 양쪽 제한 (SEC-APP-006) |
| Secure by Default | 릴리즈 빌드 평문 금지, Debug 끔 (SEC-DEVICE-003, SEC-OPS-001) |
| Explicit Trust Boundary | TB-01 ~ 10 (6절) |
| Separation of Duties | 1인 운영으로 적용 불가 → 기록·사후 검토로 보완 (SEC-AUTHZ-007, RISK-SEC-008) |
| Need-to-Know | Operator 개인 데이터 접근은 목적이 있을 때만, 기록 (SEC-AUTHZ-007) |
| Fail Securely | 권한 확인 오류 시 거부 (SEC-AUTHZ-001, SEC-APP-007) |
| Traceability | NFR → SEC → TEST 연결 ([security-traceability.md](security-traceability.md)) |
| Auditability | Audit Event Catalog (SEC-AUDIT-001) |

## 4. Protected Assets

| ID | Asset | 등급 (SEC-DATA-001) | 주요 정책 |
|---|---|---|---|
| ASSET-01 | Account (상태, Login Method, SNS 고유 식별자) | C | SEC-AUTHN-003, 004, SEC-AUTHZ-005 |
| ASSET-02 | Email Login Credential (Email 주소, 비밀번호 Hash) | C / R | SEC-AUTHN-005 ~ 009 |
| ASSET-03 | Login Session Credential (사용·갱신) | R | SEC-SESS-001 ~ 008, SEC-DEVICE-001 |
| ASSET-04 | Email Link (인증·재설정) | R | SEC-AUTHN-010 ~ 012 |
| ASSET-05 | Consent (동의 기록) | C | SEC-PRIV-003 |
| ASSET-06 | Meal Photo | R | SEC-AUTHZ-004, SEC-FILE-001 ~ 004 |
| ASSET-07 | Meal Record·Food Item·식사 일시 (식생활 정보) | C | SEC-AUTHZ-002, SEC-APP-005 |
| ASSET-08 | Daily Calorie Goal·Goal Change | C | SEC-AUTHZ-002 |
| ASSET-09 | Daily Intake·Monthly Eating Habit (계산 값) | C | SEC-AUTHZ-002 |
| ASSET-10 | Recognition Usage·AI 한도 설정 (비용 통제) | C / I | SEC-AUTHZ-008 |
| ASSET-11 | Account Deletion Record·Cleanup Task | C / I | SEC-DATA-006, 007 |
| ASSET-12 | Audit 기록 | C | SEC-AUDIT-001 ~ 007 |
| ASSET-13 | Application Log | I | SEC-DATA-004, SEC-SECRET-008 |
| ASSET-14 | Database·Meal Photo 저장소 (Server System 실행 환경) | R | SEC-NET-003, SEC-AUTHN-018 |
| ASSET-15 | Backup | R | SEC-BACKUP-001 ~ 006 |
| ASSET-16 | Secret (SI-01 ~ 16) | R | SEC-SECRET-001 ~ 011 |
| ASSET-17 | TLS 인증서·공개 Domain | R / P | SEC-SECRET-009, SEC-NET-010 |
| ASSET-18 | Source 저장소·Release Package·Docker Image | I | SEC-OPS-003, 004 |
| ASSET-19 | S1 App 결과물·서명 Key·Store 계정 | R | SEC-SECRET-010, SEC-DEVICE-003 |
| ASSET-20 | Host (Test·Stage·Pub)와 관리 접근 | R | SEC-AUTHN-017, SEC-NET-004, SEC-OPS-005 |
| ASSET-21 | Web 안내 페이지 | P (페이지) / R (Link 처리) | SEC-APP-003, 004, 010 |
| ASSET-22 | 운영 Script·env 파일 | I / R(local) | SEC-SECRET-001, 002, SEC-AUDIT-007 |

## 5. Actors (Security Actors)

GLOSSARY.md와 `docs/use-cases/overview.md` Actor를 우선 사용했다.

| ID | Security Actor | 대응 Use Case Actor | 신뢰 | 인증 |
|---|---|---|---|---|
| SA-01 | Anonymous (인증 전 요청자, Email Link 소지자) | User (로그인 전) | 불신 | 없음 (인증 전 허용 요청만) |
| SA-02 | User (Authenticated) | ACT-01 User | 본인 데이터만 | Login Session |
| SA-03 | Operator | ACT-02 Operator | 특권 (App 밖) | 개인 Host Credential |
| SA-04 | S1 App | (시스템 Client) | 불신 (변조 가능) | 권한 없음, User Login Session 전달 |
| SA-05 | Server System 요청 처리 | (System) | 신뢰 경계 안 | Database Credential |
| SA-06 | Server System 내부 배경 처리 (정리 작업, 미인증 Account 정리, Backup) | (System, Scheduler는 Actor로 채택 안 함) | 신뢰 경계 안 | Database Credential |
| SA-07 | AI Food Recognition Service | ACT-03 | 외부 (응답 불신) | 서버 API Credential |
| SA-08 | SNS Identity Provider | ACT-04 | 외부 (검증 후 신뢰) | Provider 검증 |
| SA-09 | Email 시스템 | ACT-05 | 외부 | 발송 Credential |
| SA-10 | App Distribution Platform | ACT-06 | 외부 | Console 계정 |
| SA-11 | Attacker (외부 공격자, 위협 Actor) | - | 적대 | - |

- Administrator, Installer, Device, Tenant 관리자, 외부 API Consumer는 **없다** (WA-06, 관리 기기 없음, Tenant 없음).

## 6. Trust Boundaries

```mermaid
flowchart TB
    subgraph UD["User 기기 (신뢰하지 않음)"]
        APP["S1 App"]
        BR["Browser (메일 Link)"]
    end
    subgraph DEV["개발 PC / 빌드 환경 (Operator)"]
        OPS["배포·운영 Script<br/>env.*.local"]
    end
    subgraph HOST["Host (Docker Compose 1대)"]
        EDGE["HTTPS 진입점"]
        APPZ["Server System<br/>요청 처리 · 배경 처리"]
        DATA[("Database · Meal Photo 저장소")]
    end
    EXT["외부 서비스<br/>AI · SNS · Email"]
    BAK[("Backup 저장소")]
    DIST["App Distribution Platform"]
    APP -- "TB-01 Internet / HTTPS" --> EDGE
    BR -- "TB-05 Email Link / HTTPS" --> EDGE
    EDGE -- "TB-02" --> APPZ
    APPZ -- "TB-03" --> DATA
    APPZ -- "TB-04 HTTPS Outbound" --> EXT
    OPS -- "TB-06 SSH / scp" --> HOST
    DATA -. "TB-07 암호화 Backup" .-> BAK
    DEV -- "TB-08 App 배포" --> DIST
```

| TB | 경계 | 통과 Traffic | 필요한 인증 | 암호화 | 허용 출처 | Port |
|---|---|---|---|---|---|---|
| TB-01 | User 기기(S1 App) ↔ Internet ↔ HTTPS 진입점 | API 요청, Meal Photo 업로드 | Login Session (인증 전 허용 요청 제외) | TLS (Pub 필수, SEC-NET-005) | 인터넷 전체 (Pub), 내부망 (Test·Stage) | HTTPS 진입점 하나 (번호 Architecture) |
| TB-02 | HTTPS 진입점 ↔ Application Zone | 검증된 요청 전달 | 요청별 인증 (Application) | Host 내부 — 필수 아님 | 진입점만 | 내부 Network |
| TB-03 | Application Zone ↔ Data Zone | Database Query, 사진 파일 | Database Credential | Host 내부 — 필수 아님 | Application Zone만 | 비공개 |
| TB-04 | Server System ↔ 외부 서비스 | AI 인식, SNS 검증·연결 해제, 메일 발송 | 서버 Credential | TLS + 인증서 검증 | Server System → 외부 (Outbound만) | 외부 HTTPS |
| TB-05 | Browser ↔ Web 안내 페이지 | Email Link 처리, 새 비밀번호 Form | Email Link 값 (1회용) + Form 보호 | TLS | 인터넷 (Pub) | HTTPS 진입점 |
| TB-06 | 개발 PC(Operator) ↔ Host 관리 | SSH Script 실행, Package 복사, Database 관리 | 개인 Host Credential | SSH | 허용 출처만 (SEC-NET-004) | 관리 Port (공개 금지) |
| TB-07 | Host ↔ Backup 저장소 | 암호화 Backup | 저장소 Credential | Backup 암호화 + 전송 암호화 | Host만 | 저장소 방식 (TBD) |
| TB-08 | 개발·빌드 환경 ↔ 외부 (App Distribution Platform, Dependency 출처) | App 빌드 업로드, Package 내려받기 | Console 계정·서명 | TLS | 개발 PC | - |
| TB-09 | Account 경계 (논리) | User 사이 데이터 | 소유 확인 (SEC-AUTHZ-002) | - | - | - |
| TB-10 | 환경 경계 (Sandbox·Test·Stage ↔ Pub) | Secret·데이터·Release Package | 환경별 Credential | - | - | - |

## 7. ~ 18. 영역별 정책

| 절 (지침서 108절) | 문서 |
|---|---|
| 7. Authentication Policy | [authentication.md](authentication.md) |
| 8. Authorization Policy | [authorization.md](authorization.md) |
| 9. Network Security Policy | [network-security.md](network-security.md) |
| 10. Application Security Policy | [application-security.md](application-security.md), [api-security.md](api-security.md) |
| 11. Secret Management Policy | [secrets-management.md](secrets-management.md) |
| 12. Data Security Policy | [data-security.md](data-security.md) |
| 13. Device Security Policy | [device-security.md](device-security.md) |
| 14. Audit Policy | [audit-policy.md](audit-policy.md) 1 ~ 3절 |
| 15. Logging & Monitoring | [audit-policy.md](audit-policy.md) 4절, [data-security.md](data-security.md) SEC-DATA-004 |
| 16. Backup Security | [data-security.md](data-security.md) 4절 |
| 17. Compliance & Privacy | [compliance.md](compliance.md) |
| 18. Security Testing | [security-traceability.md](security-traceability.md) 4절 |

## 19. Security Operations

### SEC-OPS-001 환경별 보안 설정

| 항목 | 내용 |
|---|---|
| Purpose | Pub 보안 설정을 개발 환경처럼 단순화하지 않는다 (지침서 88절). |
| Policy | ① 환경 차이는 env 파일로만 둔다 (NFR-MAIN-003, AGENTS.md) ② Pub : Debug·상세 오류 응답 끔, TLS 필수, 평문 예외 없음, 실제 외부 서비스 Key ③ Test·Stage : Pub과 같은 보안 설정을 기본으로 하되 SEC-NET-006 예외만 허용 ④ Sandbox : Mock·가짜 Secret 기본 ⑤ 보안 관련 설정값(Rate Limit, Recognition Limit, 최소 App 버전, 보관 기간)은 Server 기동 시 범위를 검증하고 잘못되면 기동하지 않는다 (Fail Securely). |
| Related | NFR-MAIN-003, AGENTS.md |
| Verification | 배포 설계 점검 |
| Status | Draft |

### SEC-OPS-002 기본·공용 계정 금지

| 항목 | 내용 |
|---|---|
| Policy | 공용 Operator 계정, 바꾸지 않은 기본 비밀번호(Database 관리 계정 포함), 저장소에 들어 있는 운영 Credential을 금지한다. App에 테스트용 고정 계정·우회 로그인 경로를 릴리즈 빌드에 넣지 않는다. Test Host용 테스트 계정은 Test 환경 Secret으로만 관리한다. |
| Related | 지침서 89절, SEC-AUTHN-017, 018 |
| Verification | TEST-SEC-031, 배포 점검 |
| Status | Draft |

### SEC-OPS-003 Dependency 보안

| 항목 | 내용 |
|---|---|
| Policy | ① Server·Flutter Dependency는 Lock File로 버전을 고정한다 ② 지원이 끝난 Runtime·Base Image·Package를 쓰지 않는다 ③ Release마다 알려진 취약점을 검사한다 (SEC-TEST-003) ④ Base Image는 공식 출처의 고정 버전(가능하면 Digest)을 쓴다 ⑤ 새 Dependency 추가 시 유지 관리 상태와 출처를 확인한다. |
| Threats | TH-26 |
| Related | 지침서 91절 |
| Verification | SEC-TEST-003 |
| Status | Draft |

### SEC-OPS-004 Build·Release Package 보안

| 항목 | 내용 |
|---|---|
| Policy | ① Docker Image는 개발 PC에서 빌드하고 Host에서 빌드하지 않는다 (TC-06) ② Build Log·Package·Image에 Secret이 없다 (SEC-SECRET-001) ③ Release Package는 무결성 값을 가지며 Host에서 확인 후 설치한다 (BR-OPS-002) ④ Pub·Stage 배포는 Test Host 확인 기록이 있는 Package만 (BR-OPS-003) ⑤ Source 저장소 접근은 Operator로 제한하고 2단계 인증을 사용한다 (Should) ⑥ CI/CD를 도입하면 Pub Credential을 일반 Build에서 쓸 수 없게 분리한다. |
| Threats | TH-18, TH-26 |
| Related | NFR-DEPLOY-003, 004, FR-OPS-001 ~ 004, BR-OPS-001 ~ 003, 지침서 92절 |
| Verification | TEST-SEC-031, SCN-ERR-OPS-004 |
| Status | Draft |

### SEC-OPS-005 Host 기본 보안

| 항목 | 내용 |
|---|---|
| Policy | ① Host OS(Ubuntu 24.04)·Docker 보안 업데이트를 정기 적용한다 (주기는 운영 설계) ② Host에는 Server System 운영에 필요한 서비스만 둔다 ③ Docker 관리 권한(그룹 포함)은 Operator만 ④ 개발 PC(Operator 환경)는 OS 업데이트·디스크 암호화·화면 잠금을 사용한다 (Should) — env.*.local·서명 Key가 있으므로. |
| Threats | TH-29, TH-20 |
| Related | NFR-COMP-006 |
| Verification | 운영 점검표 |
| Status | Draft |

### SEC-OPS-006 Container 실행 보안

| 항목 | 내용 |
|---|---|
| Policy | Container는 가능한 한 Root가 아닌 사용자로 실행하고, Privileged 모드·Docker Socket Mount·Host Network를 쓰지 않는다. 필요 없는 Linux 권한을 빼고, 쓰기가 필요 없는 파일 시스템은 읽기 전용으로 둔다 (Should). 예외가 필요하면 Architecture에서 근거를 기록한다. |
| Threats | TH-29, TH-13 |
| Related | NFR-DEPLOY-001 |
| Verification | 배포 설계 점검 |
| Status | Draft |

### SEC-OPS-007 운영 설정 변경 관리

| 항목 | 내용 |
|---|---|
| Policy | Recognition Limit, Daily AI Call Cap, 최소 App 버전, Rate Limit 값 같은 보안·비용 관련 설정 변경은 env 파일 변경 + 재배포(또는 정해진 Script)로만 하고, 변경 전·후 값을 기록한다 (AUDIT-OPS-002). Database 직접 수정으로 설정을 바꾸지 않는다. |
| Related | NFR-OPER-002, 003 |
| Verification | TEST-SEC-040 |
| Status | Draft |

## 20. Exceptions

| ID | 예외 | 조건 | 정책 |
|---|---|---|---|
| EXC-SEC-001 | Test·Stage Host 내부망 평문 HTTP | 내부망, Test 데이터만, 내부 테스트 빌드만, Outbound TLS 유지 | SEC-NET-006 |
| EXC-SEC-002 | Pub Backup의 Test Host 복원 검증 | Operator만, 외부 발송 끔, 검증 직후 삭제, 기록 | SEC-DATA-009 |

## 21. Open Questions

OQ-SEC-001 ~ 008 — [open-questions.md](open-questions.md). 사용자 질문 Q-46 ~ Q-52 (`TASKS/TASK-00000006/open-request.md`).

---

## 22. Security Policy Summary (지침서 113절)

Priority : Must / Should / Could / N/A(해당 없음 판단). Related Requirement는 대표 항목만 적었다 (전체는 각 정책 표). `-`는 직접 연결된 요구사항이 없고 지침서·위협 모델(threat-model.md)에서 도출한 정책이다.

| ID | Category | Policy | Priority | Related Requirement | 문서 | Status |
|---|---|---|---|---|---|---|
| SEC-AUTHN-001 | Authentication | 보호 기능 인증 필수 | Must | NFR-SEC-001, FR-AUTH-014, BR-AUTH-015 | [authentication.md](authentication.md) | Draft |
| SEC-AUTHN-002 | Authentication | Identity 유형 분리 | Must | NFR-SEC-008, NFR-SEC-009, WA-06 | [authentication.md](authentication.md) | Draft |
| SEC-AUTHN-003 | Authentication | SNS 인증 결과 검증 | Must | FR-AUTH-002, BR-AUTH-002, NFR-AUDIT-003 | [authentication.md](authentication.md) | Draft |
| SEC-AUTHN-004 | Authentication | SNS Account 식별 기준 | Must | FR-AUTH-004, BR-AUTH-003, BR-AUTH-004 | [authentication.md](authentication.md) | Draft |
| SEC-AUTHN-005 | Authentication | Email 주소 정규화·형식 | Must | BR-AUTH-005, BR-AUTH-006, NFR-SEC-013 | [authentication.md](authentication.md) | Draft |
| SEC-AUTHN-006 | Authentication | 비밀번호 규칙 | Must | BR-AUTH-007, FR-AUTH-005, FR-AUTH-011 | [authentication.md](authentication.md) | Draft (값은 Q-46 확인 대기) |
| SEC-AUTHN-007 | Authentication | 비밀번호 저장 | Must | NFR-SEC-004 | [authentication.md](authentication.md) | Draft |
| SEC-AUTHN-008 | Authentication | 인증 실패 응답과 Account 존재 비노출 | Must | NFR-SEC-005, FR-AUTH-008, BR-AUTH-012 | [authentication.md](authentication.md) | Draft — ④는 기존 Scenario(SCN-ERR-AUTH-005)와 다르다. Security Policy Conflict SPC-01 ([open-questions.md](open-questions.md)) |
| SEC-AUTHN-009 | Authentication | 로그인 반복 실패 제한 | Must | NFR-SEC-006, BR-AUTH-014 | [authentication.md](authentication.md) | Draft (값은 Q-46 확인 대기) |
| SEC-AUTHN-010 | Authentication | Email Link 발급·유효성·재사용 | Must | NFR-SEC-012, FR-AUTH-006, FR-AUTH-007 | [authentication.md](authentication.md) | Draft (기간은 Q-46 확인 대기) |
| SEC-AUTHN-011 | Authentication | Email Link 처리와 현재 로그인 상태 분리 | Must | FR-AUTH-012 | [authentication.md](authentication.md) | Draft |
| SEC-AUTHN-012 | Authentication | 메일 발송 요청 제한 | Must | NFR-SEC-007, BR-AUTH-011, FR-AUTH-007 | [authentication.md](authentication.md) | Draft (값은 Q-46 확인 대기) |
| SEC-AUTHN-013 | Authentication | 비밀번호 재설정 후 처리 | Must | FR-AUTH-011, BR-AUTH-021 | [authentication.md](authentication.md) | Draft |
| SEC-AUTHN-014 | Authentication | Account Deletion 재인증 | Must | FR-USER-003, BR-USER-004 | [authentication.md](authentication.md) | Draft |
| SEC-AUTHN-015 | Authentication | 미인증 Account 처리 | Must | FR-AUTH-009, BR-AUTH-009, BR-AUTH-020 | [authentication.md](authentication.md) | Draft |
| SEC-AUTHN-016 | Authentication | MFA | N/A | - | [authentication.md](authentication.md) | Draft (Not Required) |
| SEC-AUTHN-017 | Authentication | Operator 인증 (Host 관리 접근) | Must | NFR-SEC-008, NFR-DEPLOY-003 | [authentication.md](authentication.md) | Draft (키 방식 전환 여부 OQ-SEC-006) |
| SEC-AUTHN-018 | Authentication | Server 내부 구성 요소 인증 | Must | NFR-SEC-008 | [authentication.md](authentication.md) | Draft |
| SEC-AUTHN-019 | Authentication | 외부 시스템 호출 인증 | Must | NFR-SEC-009, NFR-SEC-003, NFR-REL-008 | [authentication.md](authentication.md) | Draft |
| SEC-AUTHN-020 | Authentication | 발송 메일 위조 방지 | Should | FR-AUTH-006, FR-AUTH-010 | [authentication.md](authentication.md) | Draft (발송 Domain TBD, OQ-SEC-006) |
| SEC-SESS-001 | Session/Token | Login Session 발급 | Must | FR-AUTH-015, BR-AUTH-015 | [authentication.md](authentication.md) | Draft |
| SEC-SESS-002 | Session/Token | Login Session 기간 | Must | NFR-SEC-011, FR-AUTH-015, BR-AUTH-017 | [authentication.md](authentication.md) | Draft (값은 Q-46 확인 대기) |
| SEC-SESS-003 | Session/Token | Login Session 갱신과 재사용 감지 | Must | FR-AUTH-015, BR-AUTH-017 | [authentication.md](authentication.md) | Draft |
| SEC-SESS-004 | Session/Token | Login Session 무효화 | Must | NFR-SEC-011, FR-AUTH-011, FR-AUTH-013 | [authentication.md](authentication.md) | Draft |
| SEC-SESS-005 | Session/Token | 여러 기기 로그인 | Should | FR-AUTH-017, BR-AUTH-018, WA-28 | [authentication.md](authentication.md) | Draft |
| SEC-SESS-006 | Session/Token | Server 측 Login Session 보관 | Must | - | [authentication.md](authentication.md) | Draft |
| SEC-SESS-007 | Session/Token | 삭제·삭제 중 Account의 Login Session 응답 | Must | FR-AUTH-016, BR-AUTH-019 | [authentication.md](authentication.md) | Draft |
| SEC-SESS-008 | Session/Token | Credential 전달 방식 | Must | NFR-PRIV-002, NFR-SEC-010 | [authentication.md](authentication.md) | Draft |
| SEC-AUTHZ-001 | Authorization | Default Deny | Must | NFR-SEC-001, NFR-SEC-002 | [authorization.md](authorization.md) | Draft |
| SEC-AUTHZ-002 | Authorization | Account 소유 기반 접근 | Must | NFR-SEC-002, FR-AUTH-014, BR-AUTH-016 | [authorization.md](authorization.md) | Draft |
| SEC-AUTHZ-003 | Authorization | 다른 Account 데이터의 존재 비노출 | Must | NFR-SEC-002, FR-AUTH-014 | [authorization.md](authorization.md) | Draft |
| SEC-AUTHZ-004 | Authorization | Meal Photo 접근 통제 | Must | NFR-SEC-002, FR-MEAL-017, WA-16 | [authorization.md](authorization.md) | Draft |
| SEC-AUTHZ-005 | Authorization | Account 상태 기반 접근 | Must | BR-AUTH-009, BR-AUTH-019, BR-USER-007 | [authorization.md](authorization.md) | Draft |
| SEC-AUTHZ-006 | Authorization | Server 측 판정과 Client 값 불신 | Must | NFR-SEC-013, NFR-INTEG-004, BR-MEAL-027 | [authorization.md](authorization.md) | Draft |
| SEC-AUTHZ-007 | Authorization | Operator 특권 접근 (Privileged Role) | Must | NFR-OPER-001, NFR-OPER-005, NFR-AUDIT-001 | [authorization.md](authorization.md) | Draft |
| SEC-AUTHZ-008 | Authorization | 비용 기능 사용 한도 | Must | FR-MEAL-012, BR-MEAL-027, WA-14 | [authorization.md](authorization.md) | Draft |
| SEC-NET-001 | Network | Network Zone과 Zone 사이 기본 거부 | Must | NFR-DEPLOY-001, NFR-DEPLOY-002 | [network-security.md](network-security.md) | Draft |
| SEC-NET-002 | Network | Public 노출 최소화 | Must | NFR-SEC-003, WA-17 | [network-security.md](network-security.md) | Draft |
| SEC-NET-003 | Network | Database·저장소 비공개 | Must | NFR-SEC-002 | [network-security.md](network-security.md) | Draft |
| SEC-NET-004 | Network | 관리 접근 (Management Access) | Must | WA-17, NFR-DEPLOY-003 | [network-security.md](network-security.md) | Draft (Pub Host 방식 OQ-SEC-006) |
| SEC-NET-005 | Network | 전송 구간 암호화 (TLS) | Must | NFR-SEC-003, WA-17 | [network-security.md](network-security.md) | Draft |
| SEC-NET-006 | Network | Test·Stage Host 내부망 예외 (EXC-SEC-001) | Must (Exception) | NFR-SEC-003, WA-18 | [network-security.md](network-security.md) | Draft (Exception) |
| SEC-NET-007 | Network | Outbound 통제 | Should | WA-18 | [network-security.md](network-security.md) | Draft |
| SEC-NET-008 | Network | HTTPS 진입점 (Reverse Proxy 역할) | Must | NFR-SEC-014, NFR-PERF-003 | [network-security.md](network-security.md) | Draft |
| SEC-NET-009 | Network | Host 방화벽 정책 | Must | - | [network-security.md](network-security.md) | Draft |
| SEC-NET-010 | Network | Email Link·App 연결 Domain | Must | FR-AUTH-012 | [network-security.md](network-security.md) | Draft (Pub Domain TBD, OQ-SEC-006) |
| SEC-APP-001 | Application | Server 측 입력 검증 | Must | NFR-SEC-013, FR-MEAL-014, FR-USER-001 | [application-security.md](application-security.md) | Draft |
| SEC-APP-002 | Application | Injection 방지 | Must | - | [application-security.md](application-security.md) | Draft |
| SEC-APP-003 | Application | 출력 Encoding (XSS) | Must | FR-AUTH-012, WA-26 | [application-security.md](application-security.md) | Draft |
| SEC-APP-004 | Application | CSRF | Must | FR-AUTH-006, FR-AUTH-012 | [application-security.md](application-security.md) | Draft |
| SEC-APP-005 | Application | Mass Assignment·Server 계산 값 | Must | NFR-INTEG-004, FR-MEAL-006, FR-MEAL-020 | [application-security.md](application-security.md) | Draft |
| SEC-APP-006 | Application | Rate Limiting | Must | NFR-SEC-006, NFR-SEC-007, FR-MEAL-012 | [application-security.md](application-security.md) | Draft (TBD 값은 보안 Architecture) |
| SEC-APP-007 | Application | 오류 처리와 내부 정보 비노출 | Must | NFR-SEC-014, NFR-OBS-002, FR-COM-002 | [application-security.md](application-security.md) | Draft |
| SEC-APP-008 | Application | 외부·AI 응답 불신 (Prompt Injection 대응) | Must | FR-MEAL-005, FR-MEAL-007, FR-MEAL-011 | [application-security.md](application-security.md) | Draft |
| SEC-APP-009 | Application | SSRF·Path Traversal | Must | - | [application-security.md](application-security.md) | Draft |
| SEC-APP-010 | Application | 보안 Header | Should | - | [application-security.md](application-security.md) | Draft |
| SEC-FILE-001 | File/Content | Meal Photo 업로드 검증 | Must | FR-MEAL-004, NFR-PERF-003, NFR-REL-007 | [application-security.md](application-security.md) | Draft |
| SEC-FILE-002 | File/Content | Meal Photo 메타데이터 제거 | Must | NFR-PRIV-004, NFR-PRIV-003, FR-MEAL-013 | [application-security.md](application-security.md) | Draft |
| SEC-FILE-003 | File/Content | Meal Photo 저장과 제공 | Must | WA-16, FR-MEAL-017, NFR-SEC-002 | [application-security.md](application-security.md) | Draft |
| SEC-FILE-004 | File/Content | 임시 Meal Photo 정리 | Must | FR-MEAL-016, NFR-PRIV-005, WA-24 | [application-security.md](application-security.md) | Draft |
| SEC-FILE-005 | File/Content | Malware 검사 | N/A | - | [application-security.md](application-security.md) | Draft (Not Required) |
| SEC-API-001 | API | API 인증과 Credential 전달 | Must | NFR-SEC-001, FR-AUTH-015 | [api-security.md](api-security.md) | Draft |
| SEC-API-002 | API | Object 단위 권한 (ID 기반 Resource) | Must | NFR-SEC-002 | [api-security.md](api-security.md) | Draft |
| SEC-API-003 | API | 요청 크기·형식 제한 | Must | NFR-PERF-003, WA-36 | [api-security.md](api-security.md) | Draft |
| SEC-API-004 | API | 중복·Replay와 멱등성 | Must | NFR-REL-001, NFR-REL-002 | [api-security.md](api-security.md) | Draft |
| SEC-API-005 | API | CORS | Must | FR-AUTH-012 | [api-security.md](api-security.md) | Draft |
| SEC-API-006 | API | App 버전 호환과 보안 업데이트 | Must | FR-COM-003, NFR-MAIN-005, BR-COM-001 | [api-security.md](api-security.md) | Draft |
| SEC-API-007 | API | Health Check 노출 | Must | NFR-OBS-001, NFR-OBS-004 | [api-security.md](api-security.md) | Draft |
| SEC-API-008 | API | Webhook | N/A | - | [api-security.md](api-security.md) | Draft (Not Applicable) |
| SEC-API-009 | API | API 남용·자동화 방지 | Should | WA-14, WA-38, NFR-OPER-003 | [api-security.md](api-security.md) | Draft |
| SEC-SECRET-001 | Secret | 저장소·산출물에 Secret 금지 | Must | NFR-SEC-008, NFR-DEPLOY-004 | [secrets-management.md](secrets-management.md) | Draft |
| SEC-SECRET-002 | Secret | Secret 저장 위치 | Must | NFR-SEC-008, NFR-RECOVERY-003 | [secrets-management.md](secrets-management.md) | Draft |
| SEC-SECRET-003 | Secret | 환경 분리 | Must | NFR-SEC-008 | [secrets-management.md](secrets-management.md) | Draft |
| SEC-SECRET-004 | Secret | S1 App 패키지에 Secret 금지 | Must | NFR-SEC-009 | [secrets-management.md](secrets-management.md) | Draft |
| SEC-SECRET-005 | Secret | Secret 접근 최소화 | Must | - | [secrets-management.md](secrets-management.md) | Draft |
| SEC-SECRET-006 | Secret | Rotation | Must | - | [secrets-management.md](secrets-management.md) | Draft |
| SEC-SECRET-007 | Secret | 폐기·유출 대응 | Must | - | [secrets-management.md](secrets-management.md) | Draft |
| SEC-SECRET-008 | Secret | Secret Log 기록 금지와 Masking | Must | NFR-SEC-008, NFR-PRIV-002, NFR-SEC-004 | [secrets-management.md](secrets-management.md) | Draft |
| SEC-SECRET-009 | Secret | 인증서 관리 | Must | NFR-SEC-003 | [secrets-management.md](secrets-management.md) | Draft |
| SEC-SECRET-010 | Secret | App 서명 Key·Store 계정 보호 | Must | NFR-DEPLOY-007 | [secrets-management.md](secrets-management.md) | Draft |
| SEC-SECRET-011 | Secret | Backup Key 분리 보관 | Must | NFR-BACKUP-003 | [secrets-management.md](secrets-management.md) | Draft |
| SEC-DATA-001 | Data | 데이터 등급 | Must | NFR-PRIV-002 | [data-security.md](data-security.md) | Draft |
| SEC-DATA-002 | Data | 전송 구간 암호화 | Must | NFR-SEC-003 | [data-security.md](data-security.md) | Draft |
| SEC-DATA-003 | Data | 저장 데이터 보호 (Encryption at Rest) | Must | NFR-SEC-004, NFR-BACKUP-003 | [data-security.md](data-security.md) | Draft |
| SEC-DATA-004 | Data | Log 개인정보 미기록과 Masking | Must | NFR-PRIV-002, NFR-OBS-002, NFR-OBS-003 | [data-security.md](data-security.md) | Draft |
| SEC-DATA-005 | Data | 외부 AI 전송 최소화 | Must | NFR-PRIV-003, WA-09 | [data-security.md](data-security.md) | Draft |
| SEC-DATA-006 | Data | 보관 기간과 파기 | Must | NFR-PRIV-005, NFR-BACKUP-004, NFR-AUDIT-002 | [data-security.md](data-security.md) | Draft |
| SEC-DATA-007 | Data | Account Deletion 데이터 파기 | Must | FR-USER-003, NFR-PRIV-005, NFR-BACKUP-004 | [data-security.md](data-security.md) | Draft |
| SEC-DATA-008 | Data | Data Export | Should | - | [data-security.md](data-security.md) | Draft |
| SEC-DATA-009 | Data | 개발·테스트 환경 데이터 | Must | NFR-BACKUP-004, NFR-BACKUP-005, NFR-RECOVERY-001 | [data-security.md](data-security.md) | Draft (Security Policy Conflict SPC-02 해소안) |
| SEC-BACKUP-001 | Backup | Backup 암호화 | Must | NFR-BACKUP-003 | [data-security.md](data-security.md) | Draft |
| SEC-BACKUP-002 | Backup | Backup 저장 위치 분리 | Should | NFR-BACKUP-003, NFR-RECOVERY-001 | [data-security.md](data-security.md) | Draft |
| SEC-BACKUP-003 | Backup | Backup 접근·복원 권한 | Must | NFR-RECOVERY-004 | [data-security.md](data-security.md) | Draft |
| SEC-BACKUP-004 | Backup | Backup 보관·삭제와 삭제 데이터 재삭제 | Must | NFR-BACKUP-001, NFR-BACKUP-004, WA-35 | [data-security.md](data-security.md) | Draft |
| SEC-BACKUP-005 | Backup | Backup 무결성 확인 | Must | NFR-BACKUP-005 | [data-security.md](data-security.md) | Draft |
| SEC-BACKUP-006 | Backup | Meal Photo Backup | TBD | NFR-BACKUP-002 | [data-security.md](data-security.md) | Draft (TBD) |
| SEC-DEVICE-001 | Device (User 기기) | Login Session 기기 보안 저장 | Must | NFR-SEC-010, FR-AUTH-015 | [device-security.md](device-security.md) | Draft |
| SEC-DEVICE-002 | Device (User 기기) | 기기 데이터 정리 | Must | FR-AUTH-013, FR-AUTH-016, FR-USER-004 | [device-security.md](device-security.md) | Draft |
| SEC-DEVICE-003 | Device (User 기기) | 릴리즈 빌드 보안 설정 | Must | NFR-SEC-003, NFR-SEC-009, NFR-DEPLOY-007 | [device-security.md](device-security.md) | Draft |
| SEC-DEVICE-004 | Device (User 기기) | OS 권한 최소화 | Must | FR-MEAL-001, NFR-PRIV-006 | [device-security.md](device-security.md) | Draft |
| SEC-DEVICE-005 | Device (User 기기) | Email Link(Deep Link) 처리 | Must | FR-AUTH-012 | [device-security.md](device-security.md) | Draft |
| SEC-DEVICE-006 | Device (User 기기) | Root·Jailbreak 기기와 App 무결성 | Could | - | [device-security.md](device-security.md) | Draft (Not Required) |
| SEC-AUDIT-001 | Audit | Audit 대상 이벤트 | Must | NFR-AUDIT-001, NFR-AUDIT-003 | [audit-policy.md](audit-policy.md) | Draft |
| SEC-AUDIT-002 | Audit | Audit 기록 형식 | Must | - | [audit-policy.md](audit-policy.md) | Draft |
| SEC-AUDIT-003 | Audit | Audit와 Application Log 분리 | Must | - | [audit-policy.md](audit-policy.md) | Draft |
| SEC-AUDIT-004 | Audit | Audit 기록 보호 | Must | - | [audit-policy.md](audit-policy.md) | Draft |
| SEC-AUDIT-005 | Audit | Audit 기록 내용 제한 | Must | NFR-PRIV-002, NFR-AUDIT-002 | [audit-policy.md](audit-policy.md) | Draft |
| SEC-AUDIT-006 | Audit | Audit 보관 기간 | Must | NFR-AUDIT-002, OQ-DOMAIN-009 | [audit-policy.md](audit-policy.md) | Draft (Q-46 확인 대기) |
| SEC-AUDIT-007 | Audit | Operator 운영 기록 | Must | NFR-AUDIT-001, NFR-OPER-001, NFR-OPER-005 | [audit-policy.md](audit-policy.md) | Draft |
| SEC-MON-001 | Monitoring | 보안 감시 대상 | Must | NFR-AUDIT-003, NFR-OBS-003, NFR-OBS-005 | [audit-policy.md](audit-policy.md) | Draft |
| SEC-MON-002 | Monitoring | Security Alert 후보 | Should | NFR-OBS-005 | [audit-policy.md](audit-policy.md) | Draft |
| SEC-MON-003 | Monitoring | 보안 사고 대응 | Must | NFR-OBS-002 | [audit-policy.md](audit-policy.md) | Draft |
| SEC-PRIV-001 | Compliance/Privacy | 적용 규정 관리 | Must | WA-10, WA-12 | [compliance.md](compliance.md) | Draft |
| SEC-PRIV-002 | Compliance/Privacy | 수집 최소화 | Must | NFR-PRIV-003, WA-11 | [compliance.md](compliance.md) | Draft |
| SEC-PRIV-003 | Compliance/Privacy | 동의 | Must | NFR-PRIV-001, FR-AUTH-003, FR-AUTH-005 | [compliance.md](compliance.md) | Draft |
| SEC-PRIV-004 | Compliance/Privacy | 처리위탁·국외 이전 | Must | NFR-PRIV-001, NFR-PRIV-003, NFR-MAIN-001 | [compliance.md](compliance.md) | Draft (OQ-SEC-004, OQ-SEC-005) |
| SEC-PRIV-005 | Compliance/Privacy | 식생활·건강 관련 정보 취급 | Should | - | [compliance.md](compliance.md) | Draft |
| SEC-PRIV-006 | Compliance/Privacy | 개인정보 처리 방침과 Store 고지 | Must | NFR-PRIV-006, NFR-BACKUP-004 | [compliance.md](compliance.md) | Draft |
| SEC-PRIV-007 | Compliance/Privacy | 정보주체 권리와 SNS 연결 해제 | Must | FR-USER-003, BR-USER-008, WA-13 | [compliance.md](compliance.md) | Draft |
| SEC-PRIV-008 | Compliance/Privacy | 파기 | Must | NFR-PRIV-005, WA-30, WA-40 | [compliance.md](compliance.md) | Draft |
| SEC-PRIV-009 | Compliance/Privacy | 개인정보 유출 통지 | Must | - | [compliance.md](compliance.md) | Draft |
| SEC-PRIV-010 | Compliance/Privacy | 위치 정보 미수집 | Must | NFR-PRIV-004, WA-22 | [compliance.md](compliance.md) | Draft |
| SEC-OPS-001 | Security Operations | 환경별 보안 설정 | Must | NFR-MAIN-003 | [security-policy.md](security-policy.md) | Draft |
| SEC-OPS-002 | Security Operations | 기본·공용 계정 금지 | Must | - | [security-policy.md](security-policy.md) | Draft |
| SEC-OPS-003 | Security Operations | Dependency 보안 | Should | - | [security-policy.md](security-policy.md) | Draft |
| SEC-OPS-004 | Security Operations | Build·Release Package 보안 | Must | NFR-DEPLOY-003, FR-OPS-001, BR-OPS-001 | [security-policy.md](security-policy.md) | Draft |
| SEC-OPS-005 | Security Operations | Host 기본 보안 | Should | NFR-COMP-006 | [security-policy.md](security-policy.md) | Draft |
| SEC-OPS-006 | Security Operations | Container 실행 보안 | Should | NFR-DEPLOY-001 | [security-policy.md](security-policy.md) | Draft |
| SEC-OPS-007 | Security Operations | 운영 설정 변경 관리 | Must | NFR-OPER-002 | [security-policy.md](security-policy.md) | Draft |
| SEC-TEST-001 | Security Testing | 보안 Negative Test의 회귀 테스트 포함 | Must | NFR-MAIN-006 | [security-traceability.md](security-traceability.md) | Draft |
| SEC-TEST-002 | Security Testing | Secret 검사 | Must | NFR-SEC-008 | [security-traceability.md](security-traceability.md) | Draft |
| SEC-TEST-003 | Security Testing | Dependency·Image 취약점 검사 | Should | - | [security-traceability.md](security-traceability.md) | Draft |
| SEC-TEST-004 | Security Testing | App 결과물 검사 | Must | - | [security-traceability.md](security-traceability.md) | Draft |
| SEC-TEST-005 | Security Testing | Log 검사 | Must | - | [security-traceability.md](security-traceability.md) | Draft |

| Category | 정책 수 |
|---|---|
| Authentication | 20 |
| Session/Token | 8 |
| Authorization | 8 |
| Network | 10 |
| Application | 10 |
| File/Content | 5 |
| API | 9 |
| Secret | 11 |
| Data | 9 |
| Backup | 6 |
| Device (User 기기) | 6 |
| Audit | 7 |
| Monitoring | 3 |
| Compliance/Privacy | 10 |
| Security Operations | 7 |
| Security Testing | 5 |
| **합계** | **134** |

```mermaid
pie title 정책 Priority 분포 (134개)
    "Must" : 116
    "N/A" : 3
    "Should" : 13
    "TBD" : 1
    "Could" : 1
```
