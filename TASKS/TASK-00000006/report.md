# Security & Compliance Design 완료 (TASK-00000006)

- 완료일 : 2026-12-12
- 지침서 : `.ai/templates/templates/app/docs/security.md`
- 범위 : S1 App(Android·iOS) + Server System (D-02), Docker Compose 단일 Host (WA-34). 결제 제외 (D-04)
- 기준 : 사용자 결정(D) > `PLAN/Require.md` > 작업 가정(WA) > 보안 가정(ASSUMPTION-SEC). 수치는 공개 보안 기준(NIST SP 800-63B, OWASP)을 근거로 한 가정으로 표시하고 사용자 확인 질문(Q-46)을 남겼다. 제품·Library·구성은 정하지 않았다 (Architecture 결정 항목은 `docs/security/open-questions.md` 4절).

## Security Context
- Protected Assets : 22개 (ASSET-01 ~ 22) — Account, Email Credential, Login Session, Email Link, Consent, Meal Photo(R 등급), Meal Record, Goal, 계산 현황, AI 사용량·한도, 삭제 기록·Cleanup Task, Audit, Log, Database·사진 저장소, Backup, Secret, 인증서, 저장소·Package, App·서명 Key, Host, Web 안내 페이지, 운영 Script
- Security Actors : 11개 (SA-01 ~ 11) — Anonymous, User, Operator, S1 App(불신), Server 요청 처리·배경 처리, AI·SNS·Email·App Distribution Platform, Attacker. Administrator·Device·Tenant 없음
- Trust Boundaries : 10개 (TB-01 ~ 10)
- Identified Risks : 위협 30개 (TH-01 ~ 30), 위험 17개 (RISK-SEC-001 ~ 017)

## Authentication
- Human Authentication : SNS(Google·Kakao, iOS는 Apple) Server 검증 + 인증 결과 재사용 불허, Email+비밀번호(8 ~ 64자, 적응형 Hash), 실패 응답·가입 단계 Email 존재 비노출, 5회/15분 실패 제한, Email Link 128bit 난수·Hash 저장·1회 처리
- Administrator Authentication : Not Applicable (관리자 Web 없음, WA-06)
- Device Authentication : Not Applicable (관리 기기 없음). User 기기 Login Session은 OS 보안 저장소 (SEC-DEVICE-001)
- Service Authentication : Database 최소 권한 계정·무인증 금지, 외부 호출은 서버 Credential + TLS 인증서 검증
- MFA : 적용하지 않음 (근거 기록, SEC-AUTHN-016). Account Deletion은 재인증 필수 (5분 1회)
- Session Policy : 기기별 Login Session, 기기 수 제한 없음, Logout·비밀번호 재설정·Account Deletion·재사용 감지 시 무효화, 삭제 Account 사실 비표시
- Token Policy : 사용 Credential 1시간 + 갱신 Credential 30일 Sliding, Rotation·재사용 감지, 재전송 1회, URL 전달 금지 (형식은 Architecture)

## Authorization
- Roles : App Role은 `User` 하나. Operator는 App 밖 특권 주체
- Permissions : Action 단위 Permission Matrix (authorization.md 4 ~ 5절)
- Resource Ownership : 모든 User 데이터는 Account 소유, Account 식별자는 Login Session에서만, 다른 Account 대상은 "없음"과 같은 응답
- Tenant Isolation : Not Applicable (Tenant 없음 → Account 경계 TB-09로 대체, App Variant는 권한 근거 아님)
- Privileged Roles : Operator — Need-to-Know, Script 수행, 운영 기록, 1인 운영 위험 수용(RISK-SEC-008)

## Network Security
- Public Components : Pub Host HTTPS 진입점 하나 (API + Web 안내 페이지 + 공개 문서), 공개 Health Check 최소 정보
- Private Components : Server 요청 처리·배경 처리, Database, Meal Photo 저장소, Health 상세, Docker 관리
- Firewall Policies : Host Inbound Default Deny, 진입점·SSH(허용 출처)만 허용, Port 게시 최소화
- TLS Requirements : Pub TLS 1.2+ 필수·HSTS, 외부 호출 TLS 필수, Host 내부 Container 통신은 필수 아님, Test·Stage 평문은 조건부 예외(EXC-SEC-001), 릴리즈 App 평문 금지
- Management Access : SSH만, Pub은 인터넷 전체 공개 금지 (방식은 Q-51)
- Port Exposure : 진입점만 게시, Database Port 게시 금지 (번호는 Architecture)

## Application Security
- Input Validation : Server 최종 검증, 허용 목록, 기존 범위(WA-31·36·48) 사용
- Injection Protection : Parameter Binding, Shell 실행 금지, Log Injection 방지
- XSS : Web 안내 페이지 자동 Escape + CSP, App은 Text 표시
- CSRF : API는 Header 인증이라 Not Required, Web 안내 페이지 Form은 보호 필요
- Rate Limiting : 대상 9종 표, 정해진 값(로그인·메일·AI 한도) 외 출처 단위 값은 보안 Architecture
- File Upload Security : JPEG만·5MB·파일 서명·Decode·픽셀 상한, 위치 메타데이터 제거(App + Server 재 Encoding), Server 생성 이름·비공개 저장, 임시 사진 24시간 상한, Malware 검사 불필요(근거 기록)
- Error Handling : 오류 코드 + 오류 식별자만, 내부 정보 비노출, Fail Securely
- 추가 : AI 응답 불신 (Prompt Injection 대응, Schema·범위 검증) SEC-APP-008

## Secrets
- Secret Types : 16종 Inventory (SI-01 ~ 16)
- Storage Policy : env.test.local / env.pub.local (Stage 확정 시 env.stage.local)만, Git·Image·Package·문서 금지, Container별 최소 주입, App 패키지 금지
- Rotation : 계기·분류 정의 (재기동 필요 / 병행 Key / Platform 절차), 주기는 운영 설계 (권장 연 1회)
- Revocation : 제공자 쪽 폐기 + 교체, 서명 Key 유출 시 전체 Login Session 무효화
- Logging Protection : 금지 목록 + Mask 규칙(`****ABCD`), Script `--dry-run` 출력 포함

## Data Security
- Sensitive Data : 4등급(R/C/I/P), 개인 데이터 목록 17항목 (수집하지 않는 SNS Profile 포함)
- Encryption in Transit : SEC-NET-005
- Encryption at Rest : 비밀번호 적응형 Hash·Credential Hash·Backup 암호화 필수, Disk 암호화 권장(Pub 환경 확인), Column 암호화 필수 아님(근거 기록)
- Masking : Email `ki***@example.com`, API Key, IP 규칙
- Backup Security : 생성 시 암호화, Key 분리 보관, Host 밖 저장 권장, Operator만 복원·기록, 복원 후 서비스 열기 전 삭제 Account 재삭제, Test Host 복원은 자체 Backup 기본(EXC-SEC-002)

## Audit
- Login : AUDIT-AUTH-001 ~ 003
- Permission Change : Not Applicable (Role 변경 기능 없음)
- Admin Action : AUDIT-OPS-001 ~ 007
- Data Modification : Meal Record·Goal 변경은 Audit 대상 아님 (개인정보 최소화 근거). Account Deletion은 AUDIT-USER-001 ~ 004
- Device Command : Not Applicable
- Audit Retention : 1년 (ASSUMPTION-SEC-007), 추가 전용·App에서 수정 불가

## Security Monitoring
- Monitoring Events : 11종 (SEC-MON-001)
- Alert Candidates : 10종 (도구·기준 수치는 운영 설계, NFR-OBS-005)

## Compliance
- Privacy Requirements : 개인정보 보호법 적용 가정, 필수 동의 2개(외부 AI 전송 포함)·문서 버전 기록·중요 변경 시 재동의, 처리위탁·국외 이전 고지, 14세 이상 확인(가정), 위치 정보 미수집
- Data Retention : SEC-DATA-006 표 (Account 삭제까지 / 미인증 7일 / 임시 사진 24시간 / Session 30일 / Link 7일 / 보안 기록·삭제 기록 1년 / Backup 14일)
- Data Deletion : SEC-DATA-007 (재인증 → DELETING + 전체 Session 무효 → 데이터·사진 삭제 → SNS 연결 해제(Apple·Kakao 필수, Google 권장) → Cleanup Task → Deletion Record)
- External Compliance : App Store 5.1.1(v)·4.8·App Privacy, Google Play Data safety·Web 계정 삭제 요청 경로(Gap RG-01). 특정 법령 준수 선언은 하지 않음 (법률 확인 Q-50)

## Security Testing
- Authentication Tests : TEST-SEC-001 ~ 023
- Authorization Tests : TEST-SEC-024 ~ 029
- Tenant Isolation Tests : Not Applicable → Account 경계 TEST-SEC-025, 026
- Application Security Tests : TEST-SEC-042 ~ 057
- Negative Tests : 모든 TEST-SEC에 거부 조건 포함. 회귀 테스트 포함 정책 SEC-TEST-001

## Traceability
- Security NFR Coverage : NFR-SEC 14/14, NFR-PRIV 6/6, NFR-BACKUP 5/5, NFR-AUDIT 3/3 (security-traceability.md 1절)
- Feature Coverage : Feature 설계 전 — FR·BR 연결 완료(2절), FEAT 열은 TASK-00000008에서
- Domain/Data Coverage : domain-model Entity·개념 12행 + 새 보안 저장 개념 4개 (3절)
- Missing Security Requirements : Requirement Gap 6개 (RG-01 ~ 06), Policy Conflict 2개 (SPC-01, SPC-02)

## 이전 단계에서 넘어온 TBD 처리
- requirements/open-questions.md 4절 보안 항목과 domain·FR 문서의 TASK-00000006 TBD 31건 결정 (security-traceability.md 5절)
- OQ-DOMAIN-009 삭제 기록 보관 기간 : Account Deletion Record와 삭제 처리 기록은 삭제 일시 후 1년 보관 후 파기. 어떤 경우에도 Backup 최대 보관 기간(현재 14일, WA-35)보다 먼저 지우지 않는다 (SEC-DATA-006, ASSUMPTION-SEC-007, Q-46 확인)
- OQ-DOMAIN-012 Email Link 재발송 : 재발송·재요청 시 같은 Account·같은 용도의 이전 `ISSUED` Link는 모두 `SUPERSEDED`(무효), Link는 1회만 처리(`USED` 후 재사용 불가), 무효 사유는 구분 없이 안내 (SEC-AUTHN-010)

## Open Questions
- 총 개수 : 8 (OQ-SEC-001 ~ 008) — 사용자 질문 7개 Q-46 ~ Q-52 (`open-request.md`), Architecture 검토 1개 (OQ-SEC-008)

## Assumptions
- 총 개수 : 16 (ASSUMPTION-SEC-001 ~ 016, 모두 Needs Validation)
- 사용한 작업 가정 : WA-02, 05, 06, 08 ~ 20, 22 ~ 31, 34 ~ 36, 38 ~ 41, 47, 48, 50 / 요구사항 해석 AS-01, AS-04

## Security Risks
- Critical : 1 (RISK-SEC-002 IDOR)
- High : 7 (RISK-SEC-001, 003, 004, 005, 006, 008, 015)
- Medium : 3 (RISK-SEC-007, 013, 017)
- Low/TBD : 6 (RISK-SEC-009, 010, 011, 012, 014, 016 — 수용)

## Definition of Done (지침서 120절) 확인

| 항목 | 결과 |
|---|---|
| Product Definition·Scope·Glossary·Use Cases·Scenarios·FR·NFR·Domain Model 검토 | 완료 |
| Functional Specification (docs/features/), Database Model (docs/database/) 검토 | 해당 없음 — 아직 없음 (TASK-00000008, 010) |
| Asset·Actor·Trust Boundary·Threat | 완료 |
| Human·Administrator·Device·Service Authentication | 완료 (Administrator·Device Not Applicable 근거 기록) |
| Credential·Password·MFA·Session·Token·Rotation/Revocation | 완료 |
| Authorization Model·Role·Permission Matrix·Ownership·Tenant·Default Deny | 완료 (Tenant Not Applicable) |
| Public Exposure·Private·Firewall·Port·TLS·Management Access | 완료 (Port 번호·제품은 Architecture) |
| Input Validation·SQL Injection·XSS·CSRF·Rate Limit·File Upload·Error Exposure | 완료 |
| Secret Inventory·Source Code 금지·Storage·Rotation·Logging | 완료 |
| Sensitive Data·Encryption in Transit·at Rest·Masking·Backup Encryption | 완료 |
| Audit Event (Login·Permission·Admin·Data Modification·Device Command)·보호·Retention | 완료 (해당 없음·제외 근거 기록) |
| Monitoring Event·Alert 후보 | 완료 |
| Privacy·Retention 일치·Deletion | 완료 (WA-13·35·40·47과 일치) |
| Security Test·Negative Test | 완료 (SEC-TEST 5, TEST-SEC 70) |
| NFR·Feature·Domain 연결 | 완료 (Feature 열은 TBD) |
| Architecture Decision 분리·제품 미선정·불명확 정책 미확정 | 완료 |
| TBD·Open Question·Assumption·Risk 기록 | 완료 |

## 검증
- 정책 ID 134개 (SEC-AUTHN 20, SESS 8, AUTHZ 8, NET 10, APP 10, FILE 5, API 9, SECRET 11, DATA 9, BACKUP 6, DEVICE 6, AUDIT 7, MON 3, PRIV 10, OPS 7, TEST 5) — 중복 0, 참조된 SEC ID 전부 정의됨 (Script 확인)
- TEST-SEC 70개, AUDIT Event 30개, ASSUMPTION-SEC 16개, TH 30개, RISK-SEC 17개 — 정의 중복 0, 미정의 참조 0
- 민감정보 : 산출물에 IP 주소·접속 계정·비밀번호·Token 없음 (grep 확인). Host는 역할 이름만 사용
- 용어 : GLOSSARY.md 공식 용어 사용. 새 용어 5개 추가, 기존 내용 유지 (추가 전 파일과 앞부분 동일 확인)
- Diagram : Mermaid 13개 (flowchart, sequenceDiagram, stateDiagram-v2, pie, quadrantChart), ASCII 그림 없음

## 하지 않은 것
- 기존 문서(`docs/requirements/`, `docs/domain/`, `docs/use-cases/`, `docs/scenarios/`) 수정 — 반영 목록은 security-traceability.md 6절
- 제품·Library·Token 형식·Port 번호 선정, Secret 생성, 실제 설정 (지침서 121절)

## 생성/수정 파일
- docs/security/ : security-policy.md, authentication.md, authorization.md, network-security.md, secrets-management.md, application-security.md, api-security.md, data-security.md, device-security.md, audit-policy.md, compliance.md, threat-model.md, security-traceability.md, assumptions.md, open-questions.md
- GLOSSARY.md (보안 정책 용어 5개 추가)
- TASKS/TASK-00000006/TASK-00000006.md, report.md, open-request.md
- TASKS.md (TASK-00000006 상태 TODO → PLAN → DONE)
