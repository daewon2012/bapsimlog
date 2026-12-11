# 12단계 : 통제 추적표 (Control Traceability)

- 작성 : TASK-00000009 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/architecture-security.md` 15.2절 (`SEC Policy → Threat → Control → 구현 위치 → Feature → 검증 → Diagram`)
- 입력 : [security-policy.md](../../security/security-policy.md) 정책 134개, [threat-analysis.md](threat-analysis.md) THR-001 ~ 050, [security-controls.md](security-controls.md) CTRL 115개
- 구현 위치·Feature·검증의 자세한 값은 security-controls.md 1절 각 CTRL 행에 있다. 이 문서는 연결과 누락 확인에 집중한다.
- Diagram 열은 [diagrams/](diagrams/README.md)의 파일 이름이다 (`05-sequence-authn-*` = 05번 Sequence 4개).

## 1. 정책 → 위협 → 통제 → 구현 → 검증

### SEC-AUTHN

| 정책 | 이름 | 우선순위 | 위협 (THR) | 통제 (CTRL) | 구현 위치 | 기능 번호 | 검증 | Diagram |
|---|---|---|---|---|---|---|---|---|
| SEC-AUTHN-001 | 보호 기능 인증 필수 | Must | THR-011 | AUTH-001 | backend | 10-04 | Contract | 05-sequence-authn-* |
| SEC-AUTHN-002 | Identity 유형 분리 | Must | THR-031 | AUTH-021 | backend·운영 | 10-04, 80 | Contract, 설계 검토 | 05-sequence-authn-* |
| SEC-AUTHN-003 | SNS 인증 결과 검증 | Must | THR-003, THR-004 | AUTH-008, AUTH-009 | backend | 21-01, 21-08, 21-11; 21-01 | Contract, Integration, Unit | 05-sequence-authn-* |
| SEC-AUTHN-004 | SNS Account 식별 기준 | Must | THR-003, THR-004 | AUTH-008 | backend | 21-01, 21-08, 21-11 | Contract, Unit | 05-sequence-authn-* |
| SEC-AUTHN-005 | Email 주소 정규화·형식 | Must | THR-002 | AUTH-010 | backend·mobile | 21-02, 21-03 | Integration, Unit | 05-sequence-authn-* |
| SEC-AUTHN-006 | 비밀번호 규칙 | Must | THR-001 | AUTH-011 | backend·mobile | 21-02, 21-04 | Unit | 05-sequence-authn-* |
| SEC-AUTHN-007 | 비밀번호 저장 | Must | THR-001 | AUTH-012 | backend | 21-02, 21-03, 21-04, 21-08 | Integration, 성능 측정 | 05-sequence-authn-* |
| SEC-AUTHN-008 | 인증 실패 응답과 Account 존재 비노출 | Must | THR-002 | AUTH-013 | backend | 21-02, 21-03, 21-04 | Integration, Unit | 05-sequence-authn-* |
| SEC-AUTHN-009 | 로그인 반복 실패 제한 | Must | THR-001, THR-038 | AUTH-014 | backend | 21-03, 21-08 | Integration, Unit | 05-sequence-authn-* |
| SEC-AUTHN-010 | Email Link 발급·유효성·재사용 | Must | THR-008 | AUTH-015 | backend | 21-02, 21-04, 21-05 | Integration, Unit | 05-sequence-authn-* |
| SEC-AUTHN-011 | Email Link 처리와 현재 로그인 상태 분리 | Must | THR-008 | AUTH-016 | backend·mobile | 21-05 | Unit, 수동 | 05-sequence-authn-* |
| SEC-AUTHN-012 | 메일 발송 요청 제한 | Must | THR-009, THR-013 | AUTH-017 | backend | 21-02, 21-04 | Integration, Unit | 05-sequence-authn-* |
| SEC-AUTHN-013 | 비밀번호 재설정 후 처리 | Must | THR-005 | AUTH-018 | backend | 21-04 | Integration | 05-sequence-authn-* |
| SEC-AUTHN-014 | Account Deletion 재인증 | Must | THR-004, THR-036 | AUTH-019 | backend·mobile | 21-08 | Integration, Unit | 05-sequence-authn-* |
| SEC-AUTHN-015 | 미인증 Account 처리 | Must | THR-013 | AUTH-020 | backend | 21-03, 21-09 | Integration, Unit | 05-sequence-authn-* |
| SEC-AUTHN-016 | MFA | N/A | THR-031 | AUTH-021 | backend·운영 | 10-04, 80 | Contract, 설계 검토 | 05-sequence-authn-* |
| SEC-AUTHN-017 | Operator 인증 (Host 관리 접근) | Must | THR-031, THR-033 | AUTH-025, NET-004 | infra / infra·운영 | 80-02, 81; 80-02 | 배포 후 점검, 운영 점검 | 02-security-zones, 05-sequence-authn-* |
| SEC-AUTHN-018 | Server 내부 구성 요소 인증 | Must | THR-023, THR-044, THR-047 | AUTH-022, NET-002 | backend·infra / infra | 10-05, 80-02; 80-02 | Integration, 배포 후 점검, 정적 검사 | 02-security-zones, 05-sequence-authn-* |
| SEC-AUTHN-019 | 외부 시스템 호출 인증 | Must | THR-003, THR-022 | AUTH-023 | backend | 21-01, 21-02, 21-08, 23-02 | Integration, 정적 검사 | 05-sequence-authn-* |
| SEC-AUTHN-020 | 발송 메일 위조 방지 | Should | THR-010 | AUTH-024 | backend·infra | 21-02, 21-04 | Unit, 배포 후 점검 | 05-sequence-authn-* |

### SEC-SESS

| 정책 | 이름 | 우선순위 | 위협 (THR) | 통제 (CTRL) | 구현 위치 | 기능 번호 | 검증 | Diagram |
|---|---|---|---|---|---|---|---|---|
| SEC-SESS-001 | Login Session 발급 | Must | THR-005, THR-006 | AUTH-002 | backend | 21-01, 21-03, 21-06 | Integration, Unit | 05-sequence-authn-* |
| SEC-SESS-002 | Login Session 기간 | Must | THR-005, THR-006, THR-037, THR-042 | AUTH-003, AUTH-004 | backend | 21-06, 10-04; 21-06 | Integration, Unit | 05-sequence-authn-* |
| SEC-SESS-003 | Login Session 갱신과 재사용 감지 | Must | THR-006, THR-042 | AUTH-004, CLIENT-003 | backend / mobile | 21-06; 10-04 (mobile), 21-06 | Integration, Unit | 04-identity-access, 05-sequence-authn-* |
| SEC-SESS-004 | Login Session 무효화 | Must | THR-005, THR-036 | AUTH-005 | backend·운영 | 21-04, 21-07, 21-08, 81 | Integration | 05-sequence-authn-* |
| SEC-SESS-005 | 여러 기기 로그인 | Should | THR-005 | AUTH-006 | backend | 21-06, 21-07 | Integration | 05-sequence-authn-* |
| SEC-SESS-006 | Server 측 Login Session 보관 | Must | THR-005, THR-006, THR-032 | AUTH-002, DATA-004 | backend | 21-01, 21-03, 21-06; 10-07, 10-09, 21-09, 23-09, 24-04 | Integration, Unit | 05-sequence-authn-*, 07-data-protection |
| SEC-SESS-007 | 삭제·삭제 중 Account의 Login Session 응답 | Must | THR-005, THR-007, THR-037 | AUTH-003, CLIENT-002 | backend / mobile | 21-06, 10-04; 21-07, 21-08, 23-01 (mobile) | Integration, Unit, 수동 | 04-identity-access, 05-sequence-authn-* |
| SEC-SESS-008 | Credential 전달 방식 | Must | THR-005 | AUTH-007 | backend·infra | 10-04, 21-01 ~ 21-06 | Contract, Integration | 05-sequence-authn-* |

### SEC-AUTHZ

| 정책 | 이름 | 우선순위 | 위협 (THR) | 통제 (CTRL) | 구현 위치 | 기능 번호 | 검증 | Diagram |
|---|---|---|---|---|---|---|---|---|
| SEC-AUTHZ-001 | Default Deny | Must | THR-011, THR-027, THR-039 | AUTH-001, APP-009 | backend | 10-04; 10-03 | Contract | 03-data-flow, 05-sequence-authn-* |
| SEC-AUTHZ-002 | Account 소유 기반 접근 | Must | THR-011, THR-012, THR-049 | AUTHZ-001, AUTHZ-002 | backend | 10-04; 22-01, 23-01 ~ 23-09, 24-03, 25-01, 25-02 | Contract, Integration, Unit | 06-sequence-authz-* |
| SEC-AUTHZ-003 | 다른 Account 데이터의 존재 비노출 | Must | THR-011 | AUTHZ-003 | backend | 23-01 ~ 23-08 | Integration | 06-sequence-authz-* |
| SEC-AUTHZ-004 | Meal Photo 접근 통제 | Must | THR-011 | AUTHZ-005 | backend·infra | 23-06 | Integration | 06-sequence-authz-* |
| SEC-AUTHZ-005 | Account 상태 기반 접근 | Must | THR-037 | AUTHZ-004 | backend | 21-06, 21-08 | Integration | 06-sequence-authz-* |
| SEC-AUTHZ-006 | Server 측 판정과 Client 값 불신 | Must | THR-011, THR-012 | AUTHZ-001, APP-003 | backend | 10-04; 23-02 ~ 23-07, 22-01 | Contract, Unit | 03-data-flow, 06-sequence-authz-* |
| SEC-AUTHZ-007 | Operator 특권 접근 (Privileged Role) | Must | THR-026, THR-031, THR-046 | AUTHZ-007, LOG-005 | infra·운영 / 운영 | 81; 80-01 ~ 80-05, 81 | 운영 Script 테스트, 운영 점검 | 06-sequence-authz-*, 08-monitoring |
| SEC-AUTHZ-008 | 비용 기능 사용 한도 | Must | THR-013, THR-043 | AUTHZ-006 | backend | 24-01, 24-02, 24-04, 23-02, 23-07 | Integration, Unit | 06-sequence-authz-* |

### SEC-NET

| 정책 | 이름 | 우선순위 | 위협 (THR) | 통제 (CTRL) | 구현 위치 | 기능 번호 | 검증 | Diagram |
|---|---|---|---|---|---|---|---|---|
| SEC-NET-001 | Network Zone과 Zone 사이 기본 거부 | Must | THR-023, THR-028, THR-044, THR-047 | NET-002, NET-011 | backend·infra / infra | 80-02; 80-01, 80-02 | 배포 후 점검, 정적 검사 | 02-security-zones |
| SEC-NET-002 | Public 노출 최소화 | Must | THR-005, THR-022, THR-023 | NET-001, NET-005 | infra | 80-02; 10-10 (Edge) | 배포 후 점검, 정적 검사 | 02-security-zones |
| SEC-NET-003 | Database·저장소 비공개 | Must | THR-023, THR-044, THR-047 | NET-001, NET-002 | infra | 80-02; 80-02 | 배포 후 점검, 정적 검사 | 02-security-zones |
| SEC-NET-004 | 관리 접근 (Management Access) | Must | THR-031, THR-033 | NET-004 | infra | 80-02 | 배포 후 점검 | 02-security-zones |
| SEC-NET-005 | 전송 구간 암호화 (TLS) | Must | THR-005, THR-022 | NET-005 | infra | 10-10 (Edge) | 배포 후 점검 | 02-security-zones |
| SEC-NET-006 | Test·Stage Host 내부망 예외 (EXC-SEC-001) | Must (Exception) | THR-032 | NET-006 | backend·mobile·infra | 10-01 | Unit, 빌드 검사 | 02-security-zones |
| SEC-NET-007 | Outbound 통제 | Should | THR-023, THR-044 | NET-010 | backend·infra | 23-02, 21-01, 21-08 | Contract, 배포 후 점검 | 02-security-zones |
| SEC-NET-008 | HTTPS 진입점 (Reverse Proxy 역할) | Must | THR-001, THR-009, THR-013, THR-017, THR-028, THR-034, THR-038, THR-039 | NET-007, NET-008, NET-009, APP-008 | backend / backend·infra / infra | 10-06, 10-10; 10-10, 23-01; 10-06, 10-10; 10-10, 21-xx, 23-01, 23-02 | E2E, Integration | 02-security-zones, 03-data-flow |
| SEC-NET-009 | Host 방화벽 정책 | Must | THR-023, THR-033 | NET-003 | infra | 80-02 | 배포 후 점검 | 02-security-zones |
| SEC-NET-010 | Email Link·App 연결 Domain | Must | THR-008, THR-041 | NET-013, CLIENT-006 | backend / mobile | 21-05; 21-05 (mobile) | Contract, Unit, 배포 후 점검, 수동 | 02-security-zones, 04-identity-access |

### SEC-APP

| 정책 | 이름 | 우선순위 | 위협 (THR) | 통제 (CTRL) | 구현 위치 | 기능 번호 | 검증 | Diagram |
|---|---|---|---|---|---|---|---|---|
| SEC-APP-001 | Server 측 입력 검증 | Must | THR-012, THR-014, THR-049 | APP-001, APP-002 | backend / backend·mobile | 10-03; 20-01, 22-01, 23-xx | Contract, Unit | 03-data-flow |
| SEC-APP-002 | Injection 방지 | Must | THR-014 | APP-004 | backend·운영 | 10-05, 80, 81 | Integration, 정적 검사 | 03-data-flow |
| SEC-APP-003 | 출력 Encoding (XSS) | Must | THR-015 | APP-005 | backend·mobile | 21-05, 21-08, 21-10, 23-xx (mobile) | Integration, 수동 | 03-data-flow |
| SEC-APP-004 | CSRF | Must | THR-016, THR-038 | APP-006 | backend | 21-05, 21-11 | Integration | 03-data-flow |
| SEC-APP-005 | Mass Assignment·Server 계산 값 | Must | THR-012 | APP-003 | backend | 23-02 ~ 23-07, 22-01 | Contract | 03-data-flow |
| SEC-APP-006 | Rate Limiting | Must | THR-001, THR-009, THR-013, THR-028, THR-038 | APP-008, AUTH-014, AUTH-017 | backend | 10-10, 21-xx, 23-01, 23-02; 21-03, 21-08; 21-02, 21-04 | Integration, Unit | 03-data-flow, 05-sequence-authn-* |
| SEC-APP-007 | 오류 처리와 내부 정보 비노출 | Must | THR-027, THR-039 | APP-009 | backend | 10-03 | Contract | 03-data-flow |
| SEC-APP-008 | 외부·AI 응답 불신 (Prompt Injection 대응) | Must | THR-019 | APP-010 | backend | 23-02, 23-03, 23-07 | Contract, Unit | 03-data-flow |
| SEC-APP-009 | SSRF·Path Traversal | Must | THR-030 | APP-011 | backend | 23-01, 23-06, 23-09 | Contract, Unit | 03-data-flow |
| SEC-APP-010 | 보안 Header | Should | THR-008, THR-015, THR-016 | APP-019 | backend·infra | 10-10, 21-05 | Contract | 03-data-flow |

### SEC-FILE

| 정책 | 이름 | 우선순위 | 위협 (THR) | 통제 (CTRL) | 구현 위치 | 기능 번호 | 검증 | Diagram |
|---|---|---|---|---|---|---|---|---|
| SEC-FILE-001 | Meal Photo 업로드 검증 | Must | THR-017 | APP-012 | backend | 23-01 | Integration | 03-data-flow |
| SEC-FILE-002 | Meal Photo 메타데이터 제거 | Must | THR-017, THR-018 | APP-013, CLIENT-007 | backend / mobile | 23-01; 23-01 (mobile) | Integration, Unit | 03-data-flow, 04-identity-access |
| SEC-FILE-003 | Meal Photo 저장과 제공 | Must | THR-011, THR-017, THR-030 | AUTHZ-005, APP-014 | backend·infra | 23-06; 23-01, 23-06 | Integration, 정적 검사 | 03-data-flow, 06-sequence-authz-* |
| SEC-FILE-004 | 임시 Meal Photo 정리 | Must | THR-018 | APP-015 | backend | 23-05, 23-09 | Integration | 03-data-flow |
| SEC-FILE-005 | Malware 검사 | N/A | THR-017, THR-018 | APP-013 | backend | 23-01 | Integration | 03-data-flow |

### SEC-API

| 정책 | 이름 | 우선순위 | 위협 (THR) | 통제 (CTRL) | 구현 위치 | 기능 번호 | 검증 | Diagram |
|---|---|---|---|---|---|---|---|---|
| SEC-API-001 | API 인증과 Credential 전달 | Must | THR-005, THR-011 | AUTH-001, AUTH-007 | backend / backend·infra | 10-04; 10-04, 21-01 ~ 21-06 | Contract, Integration | 05-sequence-authn-* |
| SEC-API-002 | Object 단위 권한 (ID 기반 Resource) | Must | THR-011, THR-049 | AUTHZ-002 | backend | 22-01, 23-01 ~ 23-09, 24-03, 25-01, 25-02 | Integration | 06-sequence-authz-* |
| SEC-API-003 | 요청 크기·형식 제한 | Must | THR-014, THR-017, THR-028, THR-049 | NET-008, APP-001 | backend / infra | 10-10, 23-01; 10-03 | Contract, E2E | 02-security-zones, 03-data-flow |
| SEC-API-004 | 중복·Replay와 멱등성 | Must | THR-006, THR-042, THR-043 | APP-016, AUTH-004 | backend | 23-04, 23-07, 23-08, 24-01, 21-08; 21-06 | Integration, Unit | 03-data-flow, 05-sequence-authn-* |
| SEC-API-005 | CORS | Must | THR-016 | APP-007 | backend·infra | 10-03 | Contract | 03-data-flow |
| SEC-API-006 | App 버전 호환과 보안 업데이트 | Must | THR-050 | APP-017 | backend·mobile | 10-10 | Contract | 03-data-flow |
| SEC-API-007 | Health Check 노출 | Must | THR-039 | APP-018, NET-007 | backend / backend·infra | 10-06; 10-06, 10-10 | Contract, E2E | 02-security-zones, 03-data-flow |
| SEC-API-008 | Webhook | N/A | THR-011 | AUTH-001 | backend | 10-04 | Contract | 05-sequence-authn-* |
| SEC-API-009 | API 남용·자동화 방지 | Should | THR-001, THR-009, THR-013, THR-028, THR-038, THR-043 | APP-008, AUTHZ-006, CLIENT-008 | backend / 설계 | 10-10, 21-xx, 23-01, 23-02; 24-01, 24-02, 24-04, 23-02, 23-07; 24-02, 81 | Integration, Unit, 감시 | 03-data-flow, 04-identity-access, 06-sequence-authz-* |

### SEC-SECRET

| 정책 | 이름 | 우선순위 | 위협 (THR) | 통제 (CTRL) | 구현 위치 | 기능 번호 | 검증 | Diagram |
|---|---|---|---|---|---|---|---|---|
| SEC-SECRET-001 | 저장소·산출물에 Secret 금지 | Must | THR-021, THR-032 | SECRET-001, SECRET-003 | backend·운영 / infra | 10-01, 80-01; 80-01 | 빌드 검사, 정적 검사 | 09-supply-chain |
| SEC-SECRET-002 | Secret 저장 위치 | Must | THR-021, THR-044 | SECRET-002 | infra·운영 | 80-02 | 배포 후 점검, 정적 검사 | 09-supply-chain |
| SEC-SECRET-003 | 환경 분리 | Must | THR-021, THR-032 | SECRET-001 | infra | 10-01, 80-01 | 정적 검사 | 09-supply-chain |
| SEC-SECRET-004 | S1 App 패키지에 Secret 금지 | Must | THR-040 | SECRET-004 | mobile·운영 | 10-01, 80-05 | 빌드 검사 | 09-supply-chain |
| SEC-SECRET-005 | Secret 접근 최소화 | Must | THR-021, THR-044 | SECRET-002, SECRET-011 | infra·운영 / 운영 | 80-02; 80-02, 81 | 배포 후 점검, 운영 Script 테스트, 정적 검사 | 09-supply-chain |
| SEC-SECRET-006 | Rotation | Must | THR-021 | SECRET-006 | backend·운영 | 21-06, 81 | Unit, 운영 점검 | 09-supply-chain |
| SEC-SECRET-007 | 폐기·유출 대응 | Must | THR-021 | SECRET-007 | 운영 | 81 | 운영 연습 | 09-supply-chain |
| SEC-SECRET-008 | Secret Log 기록 금지와 Masking | Must | THR-005, THR-021, THR-027 | SECRET-005, LOG-004 | backend·infra / backend·운영 | 10-01, 10-02, 80; 10-02, 10-06 | E2E, Unit, 운영 Script 테스트 | 08-monitoring, 09-supply-chain |
| SEC-SECRET-009 | 인증서 관리 | Must | THR-048 | SECRET-008 | infra | 80-02 | 감시, 배포 후 점검 | 09-supply-chain |
| SEC-SECRET-010 | App 서명 Key·Store 계정 보호 | Must | THR-029, THR-040 | SECRET-009 | 운영 | 80-05 | 운영 점검, 정적 검사 | 09-supply-chain |
| SEC-SECRET-011 | Backup Key 분리 보관 | Must | THR-024 | SECRET-010 | 운영 | 81 | 운영 점검 | 09-supply-chain |

### SEC-DATA

| 정책 | 이름 | 우선순위 | 위협 (THR) | 통제 (CTRL) | 구현 위치 | 기능 번호 | 검증 | Diagram |
|---|---|---|---|---|---|---|---|---|
| SEC-DATA-001 | 데이터 등급 | Must | THR-020 | DATA-001 | 설계 | 20-01 ~ 25-02 (Table 정의) | 설계 검토 | 07-data-protection |
| SEC-DATA-002 | 전송 구간 암호화 | Must | THR-003, THR-005, THR-022 | NET-005, AUTH-023 | backend / infra | 10-10 (Edge); 21-01, 21-02, 21-08, 23-02 | Integration, 배포 후 점검, 정적 검사 | 02-security-zones, 05-sequence-authn-* |
| SEC-DATA-003 | 저장 데이터 보호 (Encryption at Rest) | Must | THR-024 | DATA-002 | backend·infra | 21-xx, 80-02 | Integration, 배포 후 점검 | 07-data-protection |
| SEC-DATA-004 | Log 개인정보 미기록과 Masking | Must | THR-005, THR-027 | LOG-004 | backend·infra | 10-02, 10-06 | E2E, Unit | 08-monitoring |
| SEC-DATA-005 | 외부 AI 전송 최소화 | Must | THR-018, THR-020 | DATA-003 | backend | 23-02, 23-03, 23-07 | Contract | 07-data-protection |
| SEC-DATA-006 | 보관 기간과 파기 | Must | THR-032 | DATA-004 | backend | 10-07, 10-09, 21-09, 23-09, 24-04 | Integration | 07-data-protection |
| SEC-DATA-007 | Account Deletion 데이터 파기 | Must | THR-035, THR-045 | DATA-005 | backend | 21-08, 22-02, 23-09, 24-04 | E2E | 07-data-protection |
| SEC-DATA-008 | Data Export | Should | THR-031, THR-046 | AUTHZ-007 | infra·운영 | 81 | 운영 Script 테스트, 운영 점검 | 06-sequence-authz-* |
| SEC-DATA-009 | 개발·테스트 환경 데이터 | Must | THR-032 | DATA-010 | backend·운영 | 10-01, 81 | Unit, 운영 점검 | 07-data-protection |

### SEC-BACKUP

| 정책 | 이름 | 우선순위 | 위협 (THR) | 통제 (CTRL) | 구현 위치 | 기능 번호 | 검증 | Diagram |
|---|---|---|---|---|---|---|---|---|
| SEC-BACKUP-001 | Backup 암호화 | Must | THR-024 | DATA-007 | 운영 | 81 | 운영 점검 | 07-data-protection |
| SEC-BACKUP-002 | Backup 저장 위치 분리 | Should | THR-024 | DATA-008 | infra·운영 | 81 | 운영 점검 | 07-data-protection |
| SEC-BACKUP-003 | Backup 접근·복원 권한 | Must | THR-024, THR-025 | DATA-009 | backend·운영 | 81 | Test Host 연습 | 07-data-protection |
| SEC-BACKUP-004 | Backup 보관·삭제와 삭제 데이터 재삭제 | Must | THR-024, THR-025 | DATA-008, DATA-009 | backend·운영 / infra·운영 | 81; 81 | Test Host 연습, 운영 점검 | 07-data-protection |
| SEC-BACKUP-005 | Backup 무결성 확인 | Must | THR-024 | DATA-008 | infra·운영 | 81 | 운영 점검 | 07-data-protection |
| SEC-BACKUP-006 | Meal Photo Backup | TBD | THR-024 | DATA-007 | 운영 | 81 | 운영 점검 | 07-data-protection |

### SEC-DEVICE

| 정책 | 이름 | 우선순위 | 위협 (THR) | 통제 (CTRL) | 구현 위치 | 기능 번호 | 검증 | Diagram |
|---|---|---|---|---|---|---|---|---|
| SEC-DEVICE-001 | Login Session 기기 보안 저장 | Must | THR-007 | CLIENT-001 | mobile | 21-06, 10-04 (mobile) | Unit, 수동 | 04-identity-access |
| SEC-DEVICE-002 | 기기 데이터 정리 | Must | THR-007 | CLIENT-002 | mobile | 21-07, 21-08, 23-01 (mobile) | Unit, 수동 | 04-identity-access |
| SEC-DEVICE-003 | 릴리즈 빌드 보안 설정 | Must | THR-022, THR-027, THR-040 | CLIENT-004, CLIENT-009 | mobile / mobile·운영 | 10-12, 80-05; 10-02 (mobile) | Unit, 빌드 검사, 정적 검사 | 04-identity-access |
| SEC-DEVICE-004 | OS 권한 최소화 | Must | THR-018 | CLIENT-005 | mobile | 23-01 (mobile) | 빌드 검사 | 04-identity-access |
| SEC-DEVICE-005 | Email Link(Deep Link) 처리 | Must | THR-008, THR-041 | CLIENT-006 | mobile | 21-05 (mobile) | Unit, 수동 | 04-identity-access |
| SEC-DEVICE-006 | Root·Jailbreak 기기와 App 무결성 | Could | THR-013 | CLIENT-008 | 설계 | 24-02, 81 | 감시 | 04-identity-access |

### SEC-AUDIT

| 정책 | 이름 | 우선순위 | 위협 (THR) | 통제 (CTRL) | 구현 위치 | 기능 번호 | 검증 | Diagram |
|---|---|---|---|---|---|---|---|---|
| SEC-AUDIT-001 | Audit 대상 이벤트 | Must | THR-026, THR-035 | LOG-001 | backend | 10-07, 21-xx, 23-xx, 24-01 | Integration | 08-monitoring |
| SEC-AUDIT-002 | Audit 기록 형식 | Must | THR-026, THR-035 | LOG-001 | backend | 10-07, 21-xx, 23-xx, 24-01 | Integration | 08-monitoring |
| SEC-AUDIT-003 | Audit와 Application Log 분리 | Must | THR-026 | LOG-002 | backend·infra·설계 | 10-07 | Integration | 08-monitoring |
| SEC-AUDIT-004 | Audit 기록 보호 | Must | THR-026 | LOG-002 | backend·infra·설계 | 10-07 | Integration | 08-monitoring |
| SEC-AUDIT-005 | Audit 기록 내용 제한 | Must | THR-027 | LOG-003 | backend | 10-07 | Integration, Unit | 08-monitoring |
| SEC-AUDIT-006 | Audit 보관 기간 | Must | THR-026, THR-032 | LOG-002, DATA-004 | backend / backend·infra·설계 | 10-07; 10-07, 10-09, 21-09, 23-09, 24-04 | Integration | 07-data-protection, 08-monitoring |
| SEC-AUDIT-007 | Operator 운영 기록 | Must | THR-026, THR-031, THR-046 | LOG-005 | 운영 | 80-01 ~ 80-05, 81 | 운영 Script 테스트 | 08-monitoring |

### SEC-MON

| 정책 | 이름 | 우선순위 | 위협 (THR) | 통제 (CTRL) | 구현 위치 | 기능 번호 | 검증 | Diagram |
|---|---|---|---|---|---|---|---|---|
| SEC-MON-001 | 보안 감시 대상 | Must | THR-001, THR-013 | LOG-006 | 운영 | 81 | 운영 Script 테스트 | 08-monitoring |
| SEC-MON-002 | Security Alert 후보 | Should | THR-001, THR-006, THR-009, THR-013, THR-048 | LOG-007 | 운영 | 81 | 운영 점검 | 08-monitoring |
| SEC-MON-003 | 보안 사고 대응 | Must | THR-021, THR-031 | LOG-008 | backend·운영 | 81 | 운영 Script `--dry-run` + 사고 대응 연습 (운영 TASK) | 08-monitoring |

### SEC-PRIV

| 정책 | 이름 | 우선순위 | 위협 (THR) | 통제 (CTRL) | 구현 위치 | 기능 번호 | 검증 | Diagram |
|---|---|---|---|---|---|---|---|---|
| SEC-PRIV-001 | 적용 규정 관리 | Must | THR-020 | DATA-012 | backend·운영 | 21-10, 80-05 | 수동 | 07-data-protection |
| SEC-PRIV-002 | 수집 최소화 | Must | THR-018, THR-020 | DATA-011, CLIENT-005 | backend·mobile / mobile | 21-01, 21-02, 21-10; 23-01 (mobile) | Integration, Unit, 빌드 검사 | 04-identity-access, 07-data-protection |
| SEC-PRIV-003 | 동의 | Must | THR-020 | DATA-011 | backend·mobile | 21-01, 21-02, 21-10, 21-12 | Integration, Unit | 07-data-protection |
| SEC-PRIV-004 | 처리위탁·국외 이전 | Must | THR-018, THR-020 | DATA-003, DATA-012 | backend / backend·운영 | 23-02, 23-03, 23-07; 21-10, 80-05 | Contract, 수동 | 07-data-protection |
| SEC-PRIV-005 | 식생활·건강 관련 정보 취급 | Should | THR-020, THR-024 | DATA-002, DATA-012 | backend·infra / backend·운영 | 21-xx, 80-02; 21-10, 80-05 | Integration, 배포 후 점검, 수동 | 07-data-protection |
| SEC-PRIV-006 | 개인정보 처리 방침과 Store 고지 | Must | THR-020 | DATA-012 | backend·운영 | 21-10, 80-05 | 수동 | 07-data-protection |
| SEC-PRIV-007 | 정보주체 권리와 SNS 연결 해제 | Must | THR-035, THR-038, THR-045 | DATA-005, DATA-006, AUTHZ-008 | backend / backend·운영 | 21-08, 22-02, 23-09, 24-04; 21-11; 21-08, 21-11, 81 | Contract, E2E, Unit | 06-sequence-authz-*, 07-data-protection |
| SEC-PRIV-008 | 파기 | Must | THR-032, THR-035, THR-045 | DATA-004, DATA-005 | backend | 10-07, 10-09, 21-09, 23-09, 24-04; 21-08, 22-02, 23-09, 24-04 | E2E, Integration | 07-data-protection |
| SEC-PRIV-009 | 개인정보 유출 통지 | Must | THR-021, THR-031 | LOG-008 | backend·운영 | 81 | 운영 Script `--dry-run` + 사고 대응 연습 (운영 TASK) | 08-monitoring |
| SEC-PRIV-010 | 위치 정보 미수집 | Must | THR-017, THR-018 | APP-013, CLIENT-005 | backend / mobile | 23-01; 23-01 (mobile) | Integration, 빌드 검사 | 03-data-flow, 04-identity-access |

### SEC-OPS

| 정책 | 이름 | 우선순위 | 위협 (THR) | 통제 (CTRL) | 구현 위치 | 기능 번호 | 검증 | Diagram |
|---|---|---|---|---|---|---|---|---|
| SEC-OPS-001 | 환경별 보안 설정 | Must | THR-013, THR-032, THR-040 | APP-020, SUPPLY-008 | backend / backend·운영 | 10-01; 10-01, 80-02 | Unit, 운영 Script 테스트 | 03-data-flow, 09-supply-chain |
| SEC-OPS-002 | 기본·공용 계정 금지 | Must | THR-023, THR-031, THR-047 | SUPPLY-009, AUTH-022 | backend·infra / mobile·infra·운영 | 80-01, 80-02, 80-05; 10-05, 80-02 | Integration, 빌드 검사 | 05-sequence-authn-*, 09-supply-chain |
| SEC-OPS-003 | Dependency 보안 | Should | THR-029 | SUPPLY-001, SUPPLY-002 | backend·infra / 운영 | 80-01; 80-01 | 빌드 검사, 운영 점검, 정적 검사 | 09-supply-chain |
| SEC-OPS-004 | Build·Release Package 보안 | Must | THR-021, THR-029, THR-031 | SUPPLY-003, SUPPLY-004, SUPPLY-005, SUPPLY-006 | infra·운영 / 운영 | 80-01, 80-02; 80-02, 80-04; 80-02, 80-03; 01, 80 | 운영 Script 테스트, 운영 점검, 정적 검사 | 09-supply-chain |
| SEC-OPS-005 | Host 기본 보안 | Should | THR-031, THR-044 | NET-012 | infra | 81 (운영) | 운영 점검 | 02-security-zones |
| SEC-OPS-006 | Container 실행 보안 | Should | THR-028, THR-044 | NET-011 | backend·infra | 80-01, 80-02 | 배포 후 점검, 정적 검사 | 02-security-zones |
| SEC-OPS-007 | 운영 설정 변경 관리 | Must | THR-013 | SUPPLY-008 | backend·운영 | 10-01, 80-02 | 운영 Script 테스트 | 09-supply-chain |

### SEC-TEST

| 정책 | 이름 | 우선순위 | 위협 (THR) | 통제 (CTRL) | 구현 위치 | 기능 번호 | 검증 | Diagram |
|---|---|---|---|---|---|---|---|---|
| SEC-TEST-001 | 보안 Negative Test의 회귀 테스트 포함 | Must | THR-001, THR-011 | SUPPLY-007 | 설계·테스트 | 82, 80-01 | 빌드 검사 | 09-supply-chain |
| SEC-TEST-002 | Secret 검사 | Must | THR-021 | SECRET-003 | backend·운영 | 80-01 | 빌드 검사 | 09-supply-chain |
| SEC-TEST-003 | Dependency·Image 취약점 검사 | Should | THR-029 | SUPPLY-001 | 운영 | 80-01 | 빌드 검사 | 09-supply-chain |
| SEC-TEST-004 | App 결과물 검사 | Must | THR-022, THR-040 | CLIENT-004, SECRET-004 | mobile·운영 | 10-12, 80-05; 10-01, 80-05 | 빌드 검사 | 04-identity-access, 09-supply-chain |
| SEC-TEST-005 | Log 검사 | Must | THR-005, THR-027 | LOG-004 | backend·infra | 10-02, 10-06 | E2E, Unit | 08-monitoring |

## 2. 정책 Coverage

| 우선순위 | 정책 수 | CTRL 연결 | 비고 |
|---|---|---|---|
| Must | 115 | 115 | 모두 CTRL 1개 이상 |
| N/A | 3 | 3 | 적용하지 않는 이유와 재검토 계기를 CTRL에 기록 |
| Should | 13 | 13 | 모두 CTRL 연결 (구현 여부는 CTRL 행에 표시) |
| Must (Exception) | 1 | 1 | 예외 조건을 지키게 하는 CTRL |
| TBD | 1 | 1 | 조건부 CTRL (결정 후 적용) |
| Could | 1 | 1 | 미도입 결정 + 도입 판단 감시 CTRL |
| **합계** | **134** | **134** | |

Must·Should 밖 정책 처리

| 정책 | 우선순위 | 처리 | CTRL |
|---|---|---|---|
| SEC-AUTHN-016 | N/A | MFA | AUTH-021 |
| SEC-NET-006 | Must (Exception) | Test·Stage Host 내부망 예외 (EXC-SEC-001) | NET-006 |
| SEC-FILE-005 | N/A | Malware 검사 | APP-013 |
| SEC-API-008 | N/A | Webhook | AUTH-001 |
| SEC-BACKUP-006 | TBD | Meal Photo Backup | DATA-007 |
| SEC-DEVICE-006 | Could | Root·Jailbreak 기기와 App 무결성 | CLIENT-008 |

## 3. 위협 → 통제 (THR-001 ~ 050)

| THR | 위험 | 위협 | 통제 (CTRL) | 통제 수 |
|---|---|---|---|---|
| THR-001 | High | 비밀번호 무차별 대입·Credential Stuffing | AUTH-011, AUTH-012, AUTH-014, APP-008, LOG-007 | 5 |
| THR-002 | High | 가입 Email 존재 확인 (Account Enumeration), 응답 시간 차이 | AUTH-013, AUTH-017 | 2 |
| THR-003 | High | 위조 ID Token, 다른 App용 Token 사용 | AUTH-008, AUTH-023 | 2 |
| THR-004 | High | 같은 ID Token 재사용 (Replay) | AUTH-008, AUTH-009, AUTH-019 | 3 |
| THR-005 | High | URL·Log·Cache를 통한 Credential 유출 | AUTH-007, LOG-004, NET-005 | 3 |
| THR-006 | High | 탈취한 갱신 Credential 사용 | AUTH-004, LOG-007 | 2 |
| THR-007 | Medium | 기기 분실·재설치 후 남은 로그인 정보, Backup으로 다른 기기 이전 | CLIENT-001, CLIENT-002, AUTH-019 | 3 |
| THR-008 | High | Link 추측·가로채기·재사용, Referer 유출 | AUTH-015, AUTH-016, APP-019 | 3 |
| THR-009 | High | 메일 폭탄·발송 비용·발송 평판 남용 | AUTH-017, APP-008, LOG-007 | 3 |
| THR-010 | Medium | 밥심로그를 사칭한 위조 메일 (Phishing) | AUTH-024 | 1 |
| THR-011 | High | 식별자 변경으로 다른 Account 데이터 접근 (IDOR) | AUTHZ-001, AUTHZ-002, AUTHZ-003, AUTHZ-005 | 4 |
| THR-012 | Medium | Account 식별자·합계·Value Source·상태 값 조작 (Mass Assignment) | APP-003, AUTHZ-001 | 2 |
| THR-013 | High | AI 비용 남용 (Denial of Wallet), 다중 Account 자동화 | AUTHZ-006, APP-008, AUTH-017, LOG-007, CLIENT-008 | 5 |
| THR-014 | Medium | SQL·Command·Log Injection | APP-001, APP-004, LOG-004 | 3 |
| THR-015 | Low | XSS (Template·메일 본문) | APP-005, APP-019 | 2 |
| THR-016 | High | CSRF로 비밀번호 변경·삭제 요청 | APP-006, APP-019 | 2 |
| THR-017 | Medium | 위장 형식·Decompression Bomb·손상 파일 | NET-008, APP-012, APP-013, APP-014 | 4 |
| THR-018 | High | 사진 위치·기기 메타데이터 노출 | CLIENT-007, APP-013, DATA-003 | 3 |
| THR-019 | Medium | Prompt Injection, 구조·범위 밖 응답 | APP-010 | 1 |
| THR-020 | High | 제공자 과다 전송·학습 사용·국외 처리 | DATA-003, DATA-012 | 2 |
| THR-021 | High | Secret 유출 | SECRET-001, SECRET-002, SECRET-003, SECRET-004, SECRET-005, SECRET-011, SUPPLY-006 | 7 |
| THR-022 | Medium | 도청·중간자 | NET-005, AUTH-023, CLIENT-004 | 3 |
| THR-023 | High | Database·관리 Port 노출, 내부 Network 무조건 신뢰 | NET-001, NET-002, NET-003, AUTH-022 | 4 |
| THR-024 | High | 암호화 안 된 Backup·같은 Disk 보관 유출 | DATA-007, DATA-008, DATA-009, SECRET-010 | 4 |
| THR-025 | Medium | 삭제 Account 데이터 부활 | DATA-009 | 1 |
| THR-026 | Low | Audit 변조·누락, 행위 부인 | LOG-001, LOG-002, LOG-005 | 3 |
| THR-027 | High | 개인정보·Secret이 Log·오류 응답에 노출 | LOG-003, LOG-004, APP-009, SECRET-005 | 4 |
| THR-028 | Medium | 요청 폭주·큰 요청·느린 요청 | NET-008, APP-008, NET-011 | 3 |
| THR-029 | High | 취약 Dependency, 변조 Image·Package | SUPPLY-001, SUPPLY-002, SUPPLY-003, SUPPLY-004, SUPPLY-005 | 5 |
| THR-030 | Medium | Path Traversal | APP-011 | 1 |
| THR-031 | High | 특권 오용, 개발 PC 침해 → 전체 영향 | AUTHZ-007, AUTH-025, NET-012, LOG-005 | 4 |
| THR-032 | Medium | 보호 수준이 낮은 환경의 실제 개인정보 | DATA-010, NET-006, SECRET-001 | 3 |
| THR-033 | High | 관리 접근 경로 미확정 상태의 SSH 노출 | NET-003, NET-004, AUTH-025 | 3 |
| THR-034 | Medium | `X-Forwarded-For` 위조로 출처 단위 제한 우회 | NET-009 | 1 |
| THR-035 | Low | 삭제 요청·완료 부인, 삭제 불완전 | DATA-005, LOG-001 | 2 |
| THR-036 | High | 탈취한 Login Session으로 재인증 없이 삭제 | AUTH-019, AUTH-005 | 2 |
| THR-037 | Low | 삭제 중 Account의 Login Session 계속 사용 | AUTHZ-004, AUTH-003 | 2 |
| THR-038 | High | Form을 통한 비밀번호 대입 | AUTH-014, APP-006, APP-008 | 3 |
| THR-039 | Low | 내부 구성·버전 정보 노출 | APP-018, NET-007, APP-009 | 3 |
| THR-040 | Medium | 평문 통신 허용, Debug 기능, App 안 Secret | CLIENT-004, SECRET-004 | 2 |
| THR-041 | Medium | 다른 App이 Link를 가로챔 (Custom Scheme 하이재킹) | CLIENT-006, NET-013 | 2 |
| THR-042 | Low | 경쟁 조건으로 Login Session 중복 발급 | AUTH-004, CLIENT-003 | 2 |
| THR-043 | Medium | 경쟁 조건으로 한도 초과 | AUTHZ-006, APP-016 | 2 |
| THR-044 | Medium | Container 침해 후 Host·다른 Container로 확산 | NET-011, NET-002, SECRET-002 | 3 |
| THR-045 | Low | Account 삭제 후 SNS 연결 정보 잔존 | AUTHZ-008, DATA-005 | 2 |
| THR-046 | Medium | Need-to-Know 위반 조회·추출 | AUTHZ-007, LOG-005 | 2 |
| THR-047 | Medium | Application 계정 탈취 시 Schema 변경·다른 권한 사용 | AUTH-022, NET-002 | 2 |
| THR-048 | Low | 인증서 만료로 서비스 중단·평문 우회 유도 | SECRET-008, LOG-007 | 2 |
| THR-049 | Low | 탈취 Session으로 대량 수집, 임의 기간 대량 조회 | APP-001, APP-008, AUTHZ-002 | 3 |
| THR-050 | Low | 보안 결함이 있는 이전 App 계속 사용 | APP-017 | 1 |

- High 위협 22개 모두 통제 2개 이상 연결 : 예
- 통제가 없는 위협 : 없음

## 4. 통제 → 정책 역방향 확인

| 영역 | CTRL 수 | 정책 연결 | 기능 번호·계층 표시 | 검증 방법 표시 |
|---|---|---|---|---|
| NET | 13 | 13 | 13 | 13 |
| AUTH | 25 | 25 | 25 | 25 |
| AUTHZ | 8 | 8 | 8 | 8 |
| DATA | 12 | 12 | 12 | 12 |
| SECRET | 11 | 11 | 11 | 11 |
| APP | 20 | 20 | 20 | 20 |
| CLIENT | 9 | 9 | 9 | 9 |
| LOG | 8 | 8 | 8 | 8 |
| SUPPLY | 9 | 9 | 9 | 9 |
| **합계** | **115** | **115** | **115** | **115** |

- 정책 표에 직접 나오지 않는 CTRL : 없음 (모든 CTRL이 정책 1개 이상과 연결)

## 5. Entry Point 완결성

- REST API 1 ~ 38, Web W1 ~ W7, `.well-known` 2개, Background Job, 운영 명령의 Entry Point별 통제는 [entry-point-controls.md](entry-point-controls.md) 3 ~ 5절에 있고, 같은 문서 6절에서 모든 Entry Point에 인증·인가·입력 검증·Rate Limit·Audit 통제가 정해졌는지 확인했다.
- 인증 없이 열리는 Entry Point는 CTRL-AUTH-001의 닫힌 허용 목록만이며, 목록 밖 Route는 Contract Test(TEST-SEC-001, 002, 024)로 확인한다.

## 6. 추적 흐름

```mermaid
flowchart LR
    P["SEC 정책 134개<br/>(security-policy.md)"] --> T["THR-001 ~ 050<br/>(threat-analysis.md)"]
    T --> C["CTRL 115개<br/>(security-controls.md)"]
    P --> C
    C --> L["구현 위치<br/>backend · mobile · infra · 운영"]
    L --> F["기능 번호 · 계층<br/>(security-controls.md 2절)"]
    F --> V["검증<br/>TEST-SEC-001 ~ 070 · 점검"]
    C --> D["Diagram<br/>(diagrams/)"]
    F --> K["TASK-00000015<br/>개발 TASK 목표·완료 조건"]
```
