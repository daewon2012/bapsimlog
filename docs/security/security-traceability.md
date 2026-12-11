# 밥심로그 Security Traceability · Security Testing

- 작성 : TASK-00000006 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/security.md` 93 ~ 98절
- 관계 : `Security NFR → Security Policy (SEC) → Feature / Domain → Architecture Control (CTRL, TASK-00000009) → Implementation → Security Test (TEST-SEC)`
- Feature(FEAT)·Control(CTRL) 열은 이후 단계(TASK-00000008, TASK-00000009)에서 채운다. 지금은 `TBD`.

---

## 1. Security NFR → Policy

| NFR | 요구 | Security Policy | Test | 이 단계에서 정한 TBD |
|---|---|---|---|---|
| NFR-SEC-001 | User 데이터 요청 인증 필수 | SEC-AUTHN-001, SEC-AUTHZ-001, SEC-API-001 | TEST-SEC-001, 024 | 인증 전 허용 목록 확정 (AS-01) |
| NFR-SEC-002 | 본인 데이터만 | SEC-AUTHZ-002 ~ 004, SEC-API-002 | TEST-SEC-025, 026 | - |
| NFR-SEC-003 | 전송 구간 암호화 | SEC-NET-005, 006, SEC-DATA-002, SEC-DEVICE-003 | TEST-SEC-036 | Test Host 내부 예외 조건 (EXC-SEC-001) |
| NFR-SEC-004 | 비밀번호 비가역 저장 | SEC-AUTHN-007 | TEST-SEC-007 | - |
| NFR-SEC-005 | 인증 실패·Account 존재 비노출 | SEC-AUTHN-008 | TEST-SEC-008 | 가입 단계 비노출, 미인증 안내 조건 |
| NFR-SEC-006 | 로그인 반복 실패 제한 | SEC-AUTHN-009 | TEST-SEC-009 | 5회 / 15분 |
| NFR-SEC-007 | 메일 발송 제한 | SEC-AUTHN-012 | TEST-SEC-012 | 60초, 5회/시간, 10회/일 |
| NFR-SEC-008 | Secret 관리 | SEC-SECRET-001 ~ 003, 005 ~ 008 | TEST-SEC-031, 039, 041 | Secret Inventory |
| NFR-SEC-009 | 외부 Secret은 Server에만 | SEC-SECRET-004, SEC-AUTHN-019 | TEST-SEC-030 | - |
| NFR-SEC-010 | 기기 Login Session 보안 저장 | SEC-DEVICE-001, 002 | TEST-SEC-063, 064 | iOS 재설치·기기 이전 처리 |
| NFR-SEC-011 | Login Session 만료·갱신·무효화 | SEC-SESS-001 ~ 008 | TEST-SEC-016 ~ 023 | 1시간 / 30일, Rotation, 재전송 1회 |
| NFR-SEC-012 | Email Link 기한·재사용 | SEC-AUTHN-010, 011 | TEST-SEC-010, 011 | 24시간 / 1시간, 1회 처리, 재발송 시 이전 Link 무효 |
| NFR-SEC-013 | Server 입력 최종 검증 | SEC-APP-001, 005, SEC-FILE-001 | TEST-SEC-042, 027, 050 | - |
| NFR-SEC-014 | 오류 내부 정보 비노출 | SEC-APP-007, SEC-API-007 | TEST-SEC-047, 057 | - |
| NFR-PRIV-001 | 동의 | SEC-PRIV-003 | TEST-SEC-068 | 동의 항목 2개, 재동의 기준 |
| NFR-PRIV-002 | Log 개인정보 미기록 | SEC-DATA-004, SEC-AUDIT-005, SEC-SECRET-008 | TEST-SEC-041 | Masking 규칙 |
| NFR-PRIV-003 | 외부 AI 전송 최소화 | SEC-DATA-005, SEC-PRIV-004 | TEST-SEC-059 | 제공자 조건 |
| NFR-PRIV-004 | 위치 메타데이터 | SEC-FILE-002, SEC-PRIV-010 | TEST-SEC-051 | **제거**로 결정 |
| NFR-PRIV-005 | 삭제 데이터 미보관 | SEC-DATA-006, 007, SEC-FILE-004 | TEST-SEC-060, 061, 052 | 보관 기간 표 |
| NFR-PRIV-006 | 처리 방침·Store 신고 | SEC-PRIV-006, SEC-DEVICE-004 | TEST-SEC-069, 065 | 처리 방침 포함 항목 |
| NFR-BACKUP-001 | DB Backup 14일 | SEC-BACKUP-004 | - (운영) | - |
| NFR-BACKUP-002 | Meal Photo Backup | SEC-BACKUP-006 | - | TBD 유지 (OQ-005) |
| NFR-BACKUP-003 | 저장 위치·암호화 | SEC-BACKUP-001, 002, SEC-SECRET-011 | TEST-SEC-058 | 암호화 필수, Host 밖 권장 |
| NFR-BACKUP-004 | 삭제 데이터 Backup 처리 | SEC-BACKUP-004, SEC-DATA-007, SEC-DATA-009 | TEST-SEC-062 | Pub Backup 복원 예외 조건 |
| NFR-BACKUP-005 | 복원 검증 | SEC-BACKUP-005, SEC-DATA-009 | - (운영) | 주기 TBD 유지 |
| NFR-AUDIT-001 | 배포 기록 | SEC-AUDIT-007 (AUDIT-OPS-001) | TEST-SEC-040 | - |
| NFR-AUDIT-002 | Account Deletion 기록 | SEC-AUDIT-001, 006, SEC-DATA-006 | TEST-SEC-066, 060 | 보관 1년, Deletion Record 1년 |
| NFR-AUDIT-003 | 인증 보안 이벤트 | SEC-AUDIT-001, 002 (AUDIT-AUTH-*) | TEST-SEC-066 | 기록 범위 확정 |
| NFR-OBS-001 | Health Check | SEC-API-007 | TEST-SEC-057 | 공개·상세 분리 |
| NFR-OBS-002 | 오류 Log | SEC-APP-007, SEC-DATA-004 | TEST-SEC-047 | - |
| NFR-OBS-005 | Log 보관·Alert | SEC-MON-001, 002, SEC-DATA-006 | - | Alert 후보 (도구 TBD) |
| NFR-OBS-006 | App 오류 수집 | SEC-DATA-004 ⑤ | - | 도입 시 규칙만 |
| NFR-MAIN-003 | 설정 외부화 | SEC-OPS-001, SEC-APP-006 | - | - |
| NFR-RECOVERY-003 | 설정 복구 | SEC-SECRET-002 ⑤ | - | - |
| NFR-DEPLOY-003, 004 | 빌드·패키지 | SEC-OPS-004, SEC-SECRET-001 | TEST-SEC-031 | - |
| NFR-OPER-001 | Script 운영 | SEC-AUTHZ-007, SEC-AUDIT-007 | TEST-SEC-040 | - |
| NFR-OPER-002, 003 | 한도·AI 상한 설정 | SEC-AUTHZ-008, AUDIT-OPS-002 | TEST-SEC-028 | - |

Security NFR(SEC 14개, PRIV 6개) 20개 전부와 Backup·Audit NFR 8개가 정책에 연결되었다.

## 2. Functional Requirement·Business Rule → Policy (Authorization 포함)

| FR / BR | 개념 | Security Policy |
|---|---|---|
| FR-AUTH-001, BR-AUTH-001 | SNS Login, OS별 Login Method | SEC-AUTHN-003, 2.1절 |
| FR-AUTH-002, BR-AUTH-002 | SNS 인증 결과 검증 | SEC-AUTHN-003 (재사용 불허) |
| FR-AUTH-003, 005, BR-AUTH-008 | Account 생성·동의 | SEC-PRIV-003, SEC-AUTHN-008 |
| FR-AUTH-004, BR-AUTH-003, 004 | Login Method별 Account | SEC-AUTHN-004 |
| BR-AUTH-005, 006 | Email 유일성·형식 | SEC-AUTHN-005 (대소문자 무시, 254자) |
| BR-AUTH-007, FR-AUTH-011 | 비밀번호 규칙 | SEC-AUTHN-006 |
| FR-AUTH-006, 007, BR-AUTH-010, 011, 012 | Email 인증·재발송·Link | SEC-AUTHN-010, 012 |
| FR-AUTH-008, BR-AUTH-013 | Email Login·실패 응답 | SEC-AUTHN-008 |
| FR-AUTH-009, BR-AUTH-009 | 미인증 로그인 | SEC-AUTHN-008 ②, 015 |
| FR-AUTH-010 | 재설정 요청 | SEC-AUTHN-008 ③, 012 |
| BR-AUTH-014 | 로그인 반복 실패 | SEC-AUTHN-009 |
| FR-AUTH-011, BR-AUTH-021 | 새 비밀번호 후 처리 | SEC-AUTHN-013 |
| FR-AUTH-012 | Email Link 열기 | SEC-AUTHN-011, SEC-NET-010, SEC-DEVICE-005, SEC-APP-003, 004 |
| FR-AUTH-013, BR-AUTH-018 | Logout | SEC-SESS-004 ①, SEC-DEVICE-002 |
| FR-AUTH-014, BR-AUTH-015, 016 | 인증·본인 데이터 | SEC-AUTHN-001, SEC-AUTHZ-002, 003 |
| FR-AUTH-015, BR-AUTH-017 | Login Session 유지·갱신 | SEC-SESS-001 ~ 003, SEC-DEVICE-001 |
| FR-AUTH-016, BR-AUTH-019 | 삭제 Account Session | SEC-SESS-007, SEC-AUTHZ-005 |
| FR-AUTH-017 | 여러 기기 | SEC-SESS-005 |
| BR-AUTH-020 | 미인증 Account 정리 | SEC-AUTHN-015 |
| FR-USER-001, 002, BR-USER-001 ~ 003 | Daily Calorie Goal | SEC-AUTHZ-002, SEC-APP-001 |
| FR-USER-003, BR-USER-004 | Account Deletion 확인 | SEC-AUTHN-014 (재인증 필수) |
| FR-USER-004, BR-USER-005 ~ 007, 010, 011 | 삭제 범위·처리 | SEC-DATA-007, SEC-SESS-004 ③ |
| FR-USER-005, BR-USER-008 | SNS 연결 해제 | SEC-PRIV-007 ⑤ |
| FR-USER-006, BR-USER-009 | 부분 실패 | SEC-DATA-007 ④, AUDIT-USER-003 |
| FR-MEAL-001 ~ 004, BR-MEAL-001 ~ 003 | Meal Photo 획득·검증 | SEC-FILE-001, 002, SEC-DEVICE-004 |
| FR-MEAL-005 ~ 011 | 인식·수정·Manual Entry | SEC-APP-008, SEC-APP-005, SEC-DATA-005 |
| FR-MEAL-012, BR-MEAL-027 ~ 030 | Recognition Limit·AI Cap | SEC-AUTHZ-008, SEC-APP-006 |
| FR-MEAL-013, 014 | 식사 일시·입력 검증 | SEC-APP-001, SEC-FILE-002 ① |
| FR-MEAL-015 ~ 019 | 저장·조회·수정·삭제 | SEC-AUTHZ-002 ~ 004, SEC-API-004, SEC-FILE-003, 004 |
| FR-MEAL-020, BR-MEAL-025, 026 | Direct Entry | SEC-APP-001, SEC-APP-005, SEC-AUTHZ-008 |
| FR-INTAKE-001 ~ 013 | 현황 조회 | SEC-AUTHZ-002, SEC-API-003 ③ |
| FR-OPS-001 ~ 009, BR-OPS-001 ~ 008 | 배포·운영 | SEC-OPS-004, SEC-AUTHN-017, SEC-AUDIT-007, SEC-SECRET-001, 010 |
| FR-COM-001 ~ 003, BR-COM-001 | 오류·버전 | SEC-APP-007, SEC-API-006 |

## 3. Domain / Data → Policy

| Entity / 개념 (domain-model.md) | 등급 | Security Policy | Database 설계 반영 사항 |
|---|---|---|---|
| Account (`status`, `loginMethod`, `emailCredential`) | C / R(비밀번호) | SEC-AUTHN-004 ~ 007, SEC-AUTHZ-005 | Email 정규화 값 Unique, 비밀번호 Hash Column |
| Consent | C | SEC-PRIV-003 | 문서 버전·동의 시각, 재동의 이력 |
| Login Session (`expiresAt`, `renewableUntil`, `revokedReason`) | R | SEC-SESS-001 ~ 006 | 갱신 Credential Hash, revokedReason에 재사용 감지 코드 추가, 종료 후 30일 정리 |
| Email Link (`linkId`, `status`) | R | SEC-AUTHN-010 | Link 값 Hash 저장, `SUPERSEDED` 사용 확정, 종료 후 7일 정리 |
| Account Deletion Record | C | SEC-DATA-006, 007 | 1년 보관, Backup 보관 기간보다 먼저 삭제 금지 |
| Daily Calorie Goal, Goal Change | C | SEC-AUTHZ-002 | 소유 Account |
| 식사 기록 진행 (Draft) | C | SEC-AUTHZ-002, SEC-API-004 | 소유 Account |
| Meal Photo (`status`, `attributes`) | R | SEC-AUTHZ-004, SEC-FILE-001 ~ 004 | 메타데이터 제거본만, Server 생성 이름, TEMPORARY 24시간 상한 |
| Meal Record, Food Item, Value Source | C | SEC-AUTHZ-002, SEC-APP-005 | Value Source는 Server 결정 |
| Cleanup Task | I | SEC-DATA-007 | 완료 후 정리 |
| Daily Recognition Usage, Daily AI Call Usage | C / I | SEC-AUTHZ-008 | 원자적 증가 |
| Release Package, Deployment Run, Verification Record | I | SEC-OPS-004, SEC-AUDIT-007 | 기록 보관 1년 |
| (새 개념) Audit 기록, 로그인 실패 카운터, 메일 발송 카운터, 사용한 SNS 인증 결과 식별 값 | C | SEC-AUDIT-*, SEC-AUTHN-003, 009, 012 | 도메인 모델에 없음 → 보안 Architecture·Database 설계에서 저장 구조 정의 |

## 4. Security Testing

### SEC-TEST-001 보안 Negative Test의 회귀 테스트 포함

| 항목 | 내용 |
|---|---|
| Policy | 4.2절 TEST-SEC 중 자동화 가능한 항목(인증·권한·입력·Session·Link·Upload)은 회귀 테스트(`src/tests/`, TEST.md)에 포함해 코드 변경 시 항상 실행한다. 정상 동작뿐 아니라 거부되어야 하는 요청(Negative)을 반드시 포함한다. |
| Related | NFR-MAIN-006, 지침서 93·94절 |
| Status | Draft |

### SEC-TEST-002 Secret 검사

| 항목 | 내용 |
|---|---|
| Policy | Release Package 생성 전 저장소·Package·Docker Image에서 Secret 값을 검색해 0건이어야 한다 (TEST-SEC-031). 검사 도구는 개발 환경 설계에서 정한다. |
| Related | NFR-SEC-008, SEC-SECRET-001 |
| Status | Draft |

### SEC-TEST-003 Dependency·Image 취약점 검사

| 항목 | 내용 |
|---|---|
| Policy | Release마다 Server Dependency·Base Image·Flutter Package의 알려진 취약점을 검사하고, 심각도 높음 이상은 해소하거나 사유를 기록한 뒤 배포한다 (SEC-OPS-003). |
| Status | Draft |

### SEC-TEST-004 App 결과물 검사

| 항목 | 내용 |
|---|---|
| Policy | Android·iOS 릴리즈 결과물에서 Secret 문자열 부재, 평문 통신 허용 설정 부재, 권한 목록을 확인한다 (TEST-SEC-030, 036, 065). |
| Status | Draft |

### SEC-TEST-005 Log 검사

| 항목 | 내용 |
|---|---|
| Policy | 대표 Scenario(가입, 로그인 실패, 식사 기록, Account Deletion) 실행 후 Application Log·Audit에서 금지 항목(SEC-DATA-004, SEC-SECRET-008)을 검색해 0건이어야 한다 (TEST-SEC-041). |
| Status | Draft |

### 4.1 Penetration Test
- 이 단계에서 수행하지 않는다 (지침서 121절). 정식 Store 출시 전 외부 점검 여부는 사용자 결정 사항이다.

### 4.2 Security Test Catalog (Acceptance Criteria)

| TEST | 대상 정책 | 확인 내용 (Negative 포함) | 자동화 |
|---|---|---|---|
| TEST-SEC-001 | SEC-AUTHN-001, SEC-API-001 | 인증이 필요한 모든 요청을 Login Session 없이 보내면 거부 | 자동 |
| TEST-SEC-002 | SEC-AUTHN-001 | 인증 전 허용 목록의 요청만 Login Session 없이 동작 | 자동 |
| TEST-SEC-003 | SEC-AUTHN-003 | 만료·변조·다른 App용·이미 사용한 SNS 인증 결과 → 거부, Account 변경 없음 | 자동 (Mock Provider) |
| TEST-SEC-004 | SEC-AUTHN-004 | 같은 Email의 다른 Login Method 로그인 → 별도 Account | 자동 |
| TEST-SEC-005 | SEC-AUTHN-005 | 대소문자만 다른 Email 가입 → 중복 처리, 255자 Email 거부 | 자동 |
| TEST-SEC-006 | SEC-AUTHN-006 | 7자·65자·Email과 같은 비밀번호·거부 목록 비밀번호 → 거부, 8자·64자 → 허용 | 자동 |
| TEST-SEC-007 | SEC-AUTHN-007 | Database에 비밀번호 원문 없음, Log에 비밀번호 없음 | 자동 |
| TEST-SEC-008 | SEC-AUTHN-008 | 없는 Email·틀린 비밀번호·미인증(틀린 비밀번호) 응답 동일, 재설정·가입 응답 동일 | 자동 |
| TEST-SEC-009 | SEC-AUTHN-009 | 5회 실패 후 15분간 올바른 비밀번호도 거부, 성공 시 카운터 초기화, 출처 단위 제한 | 자동 (시각 조작) |
| TEST-SEC-010 | SEC-AUTHN-010 | 만료·사용됨·대체됨·변조 Link 거부, 같은 Link 동시 처리 1회만 성공, 재발송 후 이전 Link 거부 | 자동 |
| TEST-SEC-011 | SEC-AUTHN-011 | 다른 Account로 로그인한 기기에서 Link 처리 → 대상 Account에만 적용, 로그인 Account 변화 없음 | 수동 + 자동 |
| TEST-SEC-012 | SEC-AUTHN-012 | 60초 안 재요청·시간당 6번째 요청 → 발송 안 함, 응답 동일 | 자동 |
| TEST-SEC-013 | SEC-AUTHN-013 | 재설정 후 다른 기기 Login Session 요청 거부 | 자동 |
| TEST-SEC-014 | SEC-AUTHN-014 | 재인증 없이·5분 경과 후·다른 SNS 계정 재인증으로 삭제 요청 → 거부 | 자동 |
| TEST-SEC-015 | SEC-AUTHN-015 | 미인증 Account 로그인 불가, 7일 후 자동 삭제 | 자동 |
| TEST-SEC-016 | SEC-SESS-001 | `PENDING_VERIFICATION`·`DELETING` Account에 Login Session 미발급, 로그인마다 새 값 | 자동 |
| TEST-SEC-017 | SEC-SESS-002, SEC-API-001 | 만료 사용 Credential 거부(갱신 안내), 30일 미사용 갱신 거부 | 자동 (시각 조작) |
| TEST-SEC-018 | SEC-SESS-003, SEC-API-004 | 사용한 갱신 Credential 재제시 → 거부 + Login Session REVOKED + Audit | 자동 |
| TEST-SEC-019 | SEC-SESS-004 | Logout·재설정·Account Deletion 후 이전 Login Session 거부 | 자동 |
| TEST-SEC-020 | SEC-SESS-005 | 기기 A 로그아웃 후 기기 B 사용 가능 | 자동 |
| TEST-SEC-021 | SEC-SESS-006 | 종료 30일 후 Login Session 기록 삭제, 갱신 Credential 원문 미저장 | 자동 |
| TEST-SEC-022 | SEC-SESS-007, SEC-AUTHZ-005 | `DELETING` Account Login Session 요청 거부, 응답에 삭제 사실 없음 | 자동 |
| TEST-SEC-023 | SEC-SESS-008, SEC-SECRET-008 | URL·Log에 Credential 없음 | 자동 |
| TEST-SEC-024 | SEC-AUTHZ-001 | Server 요청 목록 전수와 허용 목록 대조 (목록 밖 요청 거부) | 자동 |
| TEST-SEC-025 | SEC-AUTHZ-002, 003, SEC-API-002 | User A로 User B의 Meal Record·Meal Photo·Draft 조회·수정·삭제 → "없음"과 같은 응답, 식별자 변경 포함 | 자동 |
| TEST-SEC-026 | SEC-AUTHZ-004, SEC-FILE-003 | Meal Photo를 소유 확인 없이 받을 수 없음, 임시 주소 기한 경과 거부 | 자동 |
| TEST-SEC-027 | SEC-AUTHZ-006, SEC-APP-005 | 요청에 Account 식별자·합계·Value Source·상태 값을 넣어도 무시 | 자동 |
| TEST-SEC-028 | SEC-AUTHZ-008 | 한도 도달 후 AI 요청 거부, 동시 요청 시 한도 초과 0건 | 자동 |
| TEST-SEC-029 | SEC-AUTHN-002 | App API에 운영 기능 없음, User Login Session으로 운영 작업 불가 | 검토 |
| TEST-SEC-030 | SEC-SECRET-004, SEC-DEVICE-003 | Android·iOS 결과물에 Server Secret 없음 | 자동 (빌드 후 검사) |
| TEST-SEC-031 | SEC-SECRET-001, SEC-TEST-002 | 저장소·Release Package·Image Secret 검색 0건 | 자동 |
| TEST-SEC-032 | SEC-AUTHN-018 | Credential 없는 Database 접속 거부, Application 계정 관리 권한 없음 | 자동 (Test Host) |
| TEST-SEC-033 | SEC-AUTHN-019 | 인증서 검증 실패 상대와 외부 통신 거부 | 자동 (Mock) |
| TEST-SEC-034 | SEC-NET-001 | Zone 사이 허용되지 않은 연결 불가 (예 : 진입점 → Database) | 배포 후 점검 |
| TEST-SEC-035 | SEC-NET-002 ~ 004, 009 | 외부 Port Scan : 진입점 외 열린 Port 없음, Database 외부 접속 불가 | 배포 후 점검 |
| TEST-SEC-036 | SEC-NET-005, 006, SEC-DEVICE-003 | TLS 버전·인증서, 평문 API 거부, 릴리즈 App 평문 차단 | 배포 후 점검 + 빌드 검사 |
| TEST-SEC-037 | SEC-NET-008, SEC-APP-010 | 크기 상한, 보안 Header, 내부 경로 차단 | 자동 |
| TEST-SEC-038 | SEC-NET-010, SEC-DEVICE-005 | App Links·Universal Links 검증, 알 수 없는 Link 무시 | 수동 |
| TEST-SEC-039 | SEC-SECRET-001, 003 | env.example 값 없음, env.test.local·env.pub.local 값 불일치(값 출력 없이) | 자동 |
| TEST-SEC-040 | SEC-AUTHZ-007, SEC-AUDIT-007 | 배포·설정 변경·복원 실행 후 운영 기록 존재 | 자동 (Script) |
| TEST-SEC-041 | SEC-DATA-004, SEC-AUDIT-005, SEC-SECRET-008, SEC-TEST-005 | 대표 Scenario 실행 후 Log·Audit·Script 출력에 금지 항목 0건 | 자동 |
| TEST-SEC-042 | SEC-APP-001 | App 우회 직접 요청의 경계값·위반 값 → 저장 0건 | 자동 |
| TEST-SEC-043 | SEC-APP-002 | SQL Injection Payload → 거부 또는 문자열 그대로 저장 | 자동 |
| TEST-SEC-044 | SEC-APP-003 | XSS Payload 음식 이름·Manual Entry → App·Web 안내 페이지에서 Text로 표시 | 자동 + 수동 |
| TEST-SEC-045 | SEC-APP-004 | Web 안내 페이지 Form을 다른 Origin·Form 값 없이 제출 → 거부 | 자동 |
| TEST-SEC-046 | SEC-APP-006, SEC-API-009 | 각 Rate Limit 초과 → 일반 안내 + Audit | 자동 |
| TEST-SEC-047 | SEC-APP-007 | 강제 내부 오류 응답에 Stack·경로·Query 없음, 오류 식별자로 Log 연결 | 자동 |
| TEST-SEC-048 | SEC-APP-008 | 지시문 사진·텍스트, 구조 밖·범위 밖 Mock AI 응답 → 저장 안 함 | 자동 (Mock) |
| TEST-SEC-049 | SEC-APP-009, SEC-FILE-003 | 경로 문자 포함 식별자·파일 이름 → 거부 | 자동 |
| TEST-SEC-050 | SEC-FILE-001 | 위장 형식·손상·큰 픽셀·5MB 초과 파일 거부 | 자동 |
| TEST-SEC-051 | SEC-FILE-002, SEC-PRIV-010 | GPS 메타데이터 사진 기록 → 저장본·AI 전송본에 위치 없음 | 자동 |
| TEST-SEC-052 | SEC-FILE-004 | 미저장 임시 사진 24시간 안 정리 | 자동 (시각 조작) |
| TEST-SEC-053 | SEC-API-003 | 허용 외 Content-Type, 크기·배열 상한 초과 거부 | 자동 |
| TEST-SEC-054 | SEC-API-004 | 저장 재전송 1건만 생성, 삭제 반복 결과 동일 | 자동 |
| TEST-SEC-055 | SEC-API-005 | 다른 Origin Browser 요청에 CORS 허용 Header 없음 | 자동 |
| TEST-SEC-056 | SEC-API-006 | 최소 버전 미만 App 요청 → 업데이트 필요 | 자동 |
| TEST-SEC-057 | SEC-API-007 | 공개 Health Check에 상세·Secret 없음 | 자동 |
| TEST-SEC-058 | SEC-BACKUP-001, SEC-DATA-003 | Backup 파일을 Key 없이 열 수 없음 | 운영 점검 |
| TEST-SEC-059 | SEC-DATA-005 | AI 요청 내용에 식별 정보·메타데이터 없음 | 자동 (Mock 수신 검사) |
| TEST-SEC-060 | SEC-DATA-006, SEC-AUDIT-006, SEC-PRIV-008 | 보관 기간 지난 기록 자동 정리 | 자동 (시각 조작) |
| TEST-SEC-061 | SEC-DATA-007 | Account Deletion 후 Account 식별자로 Database·저장소 검색 0건 (Deletion Record·Audit 제외) | 자동 |
| TEST-SEC-062 | SEC-BACKUP-004 | 삭제 전 Backup 복원 → 삭제 Account 재삭제, 로그인 불가 | Test Host 연습 |
| TEST-SEC-063 | SEC-DEVICE-001 | 일반 파일에 Login Session 없음, 재설치 후 로그인 화면, Backup 제외 | 수동 (기기) |
| TEST-SEC-064 | SEC-DEVICE-002 | Logout·삭제 후 기기에 User 데이터·임시 사진 없음 | 수동 (기기) |
| TEST-SEC-065 | SEC-DEVICE-004, SEC-PRIV-002 | 권한 목록에 위치·불필요 권한 없음 | 자동 (Manifest 검사) |
| TEST-SEC-066 | SEC-AUDIT-001, 002, SEC-MON-001 | Catalog 이벤트 발생 → 필수 Field 있는 기록 생성 | 자동 |
| TEST-SEC-067 | SEC-AUDIT-004 | Application 권한으로 Audit 수정·삭제 불가 | 자동 |
| TEST-SEC-068 | SEC-PRIV-003 | 동의 없이 Account 생성 불가, 모든 Account에 동의 버전·시각 | 자동 |
| TEST-SEC-069 | SEC-PRIV-006 | 로그인 전·후 처리 방침 열람 | 수동 |
| TEST-SEC-070 | SEC-PRIV-007 | Account Deletion 시 SNS 연결 해제 요청, 실패 시 Cleanup Task | 자동 (Mock) |

## 5. 이전 단계에서 넘어온 TBD 처리

| TBD (출처) | 결정 | 정책 |
|---|---|---|
| 약관·동의 항목 (NFR-PRIV-001, FR-AUTH-003, BR-AUTH-008) | 필수 2개(이용약관, 개인정보 수집·이용 + 외부 AI 전송), 선택 없음, 중요 변경 시 재동의 | SEC-PRIV-003 |
| 비밀번호 규칙 (BR-AUTH-007) | 8 ~ 64자, 조합 강제 없음, 거부 목록 | SEC-AUTHN-006 |
| 로그인 실패 제한 (NFR-SEC-006, BR-AUTH-014) | 5회 / 15분, 출처 제한 병행 | SEC-AUTHN-009 |
| 메일 요청 제한 (NFR-SEC-007, BR-AUTH-011) | 60초, 5회/시간, 10회/일 | SEC-AUTHN-012 |
| Login Session 기간·갱신·재전송 (NFR-SEC-011, FR-AUTH-015, BR-AUTH-017) | 1시간 / 30일 Sliding, Rotation·재사용 감지, 재전송 1회 | SEC-SESS-002, 003 |
| 기기 수 상한 (FR-AUTH-017, BR-AUTH-018) | 상한 없음 | SEC-SESS-005 |
| Email Link 기한·재사용 (NFR-SEC-012, BR-AUTH-010) | 24시간 / 1시간, 1회 처리 | SEC-AUTHN-010 |
| **Email Link 재발송 시 이전 Link (OQ-DOMAIN-012, FR-AUTH-007)** | **재발송·재요청 시 같은 용도의 이전 Link는 `SUPERSEDED`(무효). Link는 1회만 처리** | SEC-AUTHN-010 ④⑤ |
| Link `linkId` 방식 (domain-model) | 128bit 이상 난수, Hash 저장 | SEC-AUTHN-010 ① |
| 재설정 후 기존 Login Session (FR-AUTH-011, BR-AUTH-021, UC-AUTH-004) | 모두 무효화 | SEC-AUTHN-013 |
| 로그인 상태에서 다른 Account Link (FR-AUTH-012) | Link 대상에만 적용, 자동 전환 없음 | SEC-AUTHN-011 |
| Offline Logout 처리 (FR-AUTH-013) | 기기 정리, Server는 자연 만료 (잔여 위험 수용) | SEC-SESS-004 ① |
| 삭제 Account 사실 표시 (FR-AUTH-016) | 표시하지 않음 | SEC-SESS-007 |
| SNS 인증 결과 재사용 (FR-AUTH-002, BR-AUTH-002) | 불허 | SEC-AUTHN-003 |
| 미인증 Account의 인증 필요 안내 조건 (FR-AUTH-009) | 비밀번호가 맞을 때만 | SEC-AUTHN-008 ② |
| 가입 단계 Email 존재 노출 (NFR-SEC-005, SCN-ERR-AUTH-005) | 노출하지 않음 (Q-47 확인) | SEC-AUTHN-008 ④ |
| Email 대소문자·최대 길이 (BR-AUTH-005, 006) | 대소문자 무시, 254자 | SEC-AUTHN-005 |
| Account Deletion 재인증 (FR-USER-003, BR-USER-004) | 필수, 5분 1회 | SEC-AUTHN-014 |
| SNS 연결 해제 범위 (FR-USER-005, BR-USER-008) | Apple·Kakao 필수, Google 권장 | SEC-PRIV-007 ⑤ |
| 위치 메타데이터 (NFR-PRIV-004) | 제거 | SEC-FILE-002 |
| iOS Keychain 재설치·기기 이전 (NFR-SEC-010, SCN-MOBILE-AUTH-003) | 재설치 시 삭제, 기기 이전·Backup 제외 | SEC-DEVICE-001 |
| Backup 내 삭제 데이터 (NFR-BACKUP-004) | WA-40 유지 + 복원 후 서비스 열기 전 재삭제 | SEC-BACKUP-004 |
| Backup 암호화·위치 (NFR-BACKUP-003) | 암호화 필수, Host 밖 권장 (위치 Q-51) | SEC-BACKUP-001, 002 |
| 인증 보안 이벤트 기록 범위 (NFR-AUDIT-003) | Audit Event Catalog | SEC-AUDIT-001 |
| **삭제 후 최소 기록 보관 기간 (OQ-DOMAIN-009, NFR-AUDIT-002)** | **Account Deletion Record·처리 기록 1년 (Backup 최대 보관 기간보다 먼저 삭제 금지)** | SEC-DATA-006, SEC-AUDIT-006 |
| Login Session·Email Link 보존 기간 (domain-model 3절) | 30일 / 7일 | SEC-SESS-006, SEC-DATA-006 |
| 갱신 재사용 정책 (aggregates.md) | 1회용 + 재사용 감지 시 무효 | SEC-SESS-003 |
| Test Host 내부 통신 예외 (NFR-SEC-003) | 조건부 허용 (EXC-SEC-001) | SEC-NET-006 |
| iOS 권한 설명·개인정보 신고 (SCN-MOBILE-OPS-001) | 실제 사용과 일치, 위치 권한 없음 | SEC-PRIV-006, SEC-DEVICE-004 |
| 외부 AI 전송 동의·위탁 (constraints.md 4절, RC-12) | 처리위탁 조건 + 동의 화면 고지 (Q-49) | SEC-PRIV-004, SEC-DATA-005 |
| 법적 보관 의무 (UC-USER-002, SCN-COM-USER-002) | 식별된 의무 없음, 법률 확인 (Q-50) | SEC-PRIV-008, OQ-SEC-005 |

## 6. 후속 반영 필요 (다른 단계 문서)

이 단계에서는 기존 문서를 고치지 않았다. 아래는 해당 단계(또는 재작업)에서 반영한다.

| 대상 문서 | 반영 내용 | 근거 |
|---|---|---|
| docs/domain/domain-model.md, state-transition.md | Email Link `SUPERSEDED` 사용 확정, Login Session `revokedReason`에 재사용 감지 코드 추가, 보존 기간 | SEC-AUTHN-010, SEC-SESS-003, 006 |
| docs/domain/business-rules.md | BR-AUTH-005·006·007·010·011·014·017·018·021, BR-USER-004·008의 TBD 값 | 5절 |
| docs/domain/open-questions.md | OQ-DOMAIN-009, 012 → 결정됨 (SEC-DATA-006, SEC-AUTHN-010) | 5절 |
| docs/requirements/non-functional-requirements.md | NFR-SEC-005 ~ 007, 010 ~ 012, NFR-PRIV-001·004, NFR-BACKUP-003, NFR-AUDIT-002·003 Target 값 | 1절 |
| docs/scenarios/error/authentication.md (SCN-ERR-AUTH-005) | 가입 단계 안내 문구 (Q-47 확인 후) | SPC-01 |
| Feature 설계 (TASK-00000008) | RG-01 ~ 06 반영 검토, FEAT 열 채우기 | open-questions.md 3절 |
| 보안 Architecture (TASK-00000009) | CTRL 정의, 4절 TEST-SEC를 통제 검증으로 연결 | 이 문서 |
