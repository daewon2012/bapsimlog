# 보안 Architecture 미결 사항 (Open Questions)

- 작성 : TASK-00000009 (2026-12-12)
- 정책이 없거나 모호해 통제를 확정할 수 없는 사항, Technology Stack에 없는 보안 도구(ADR 후보), 수용하는 잔여 위험을 기록한다 (지침서 4·8·17절).
- 사용자 확인이 필요한 항목은 `TASKS/TASK-00000009/open-request.md` 질문 번호를 함께 적는다.
- 상태 : `Open`(결정 필요) / `Assumed`(가정으로 설계, 확인 필요) / `Closed`(이 TASK에서 결정)

## OQ-SECARCH-001 Pub Host SSH 접근 방식

- 질문 : Pub Host SSH 관리 접근을 "허용 출처 IP 제한"으로 할지, VPN·Bastion 같은 다른 방식으로 할지. Operator 출처 IP가 고정인지.
- 관련 : SEC-NET-004, SEC-AUTHN-017 / THR-033, 031 / CTRL-NET-003, 004, CTRL-AUTH-025, FW-규칙 (zone-design.md 3절) / OQ-SEC-006, WA-56
- 영향 : 출처 IP가 고정이 아니면 방화벽 허용 규칙 대신 SSH Key 전용 + 접속 시도 제한(CTRL-NET-004 Should)을 필수로 올려야 한다.
- 상태 : Assumed (허용 출처 제한 + SSH Key 전용으로 설계, 배포 설계 TASK-00000011에서 확정)

답변 : 

## OQ-SECARCH-002 Pub Host Disk 암호화

- 질문 : Pub Host(VPS 또는 자체 Server)에 Disk 전체 암호화(LUKS 등)를 적용할 수 있는지. 불가하면 RISK-SEC-007을 수용할지.
- 관련 : SEC-DATA-003, SEC-PRIV-005 / THR-024 / CTRL-DATA-002
- 영향 : 불가 시 Host 물리 탈취·Disk 반출 때 Database·사진 원문이 노출된다. Column 암호화를 하지 않는 결정(data-protection-design.md)의 전제다.
- 상태 : Open → TASK-00000011 (배포 설계)

답변 : 

## OQ-SECARCH-003 Backup 암호화 도구와 Backup 위치

- 질문 : Backup 공개 Key 암호화 도구를 age와 GnuPG 중 무엇으로 할지, Backup을 Host 밖 어디(다른 Host, Object Storage, Operator 저장 장치)에 둘지.
- 관련 : SEC-BACKUP-001, 002, SEC-SECRET-011 / THR-024, 025 / CTRL-DATA-007, 008, CTRL-SECRET-010 / WA-56
- 영향 : Backup Script 구현, 개인 Key 보관 방식, 복원 Runbook.
- 상태 : Open → TASK-00000012 (운영 설계). 통제(공개 Key 방식, 개인 Key Offline, SHA-256, 14일)는 도구와 무관하게 확정.

답변 : 

## OQ-SECARCH-004 Technology Stack에 없는 보안 도구 (ADR 후보)

- 질문 : 다음 도구를 Technology Stack에 추가할지 (새 ADR 필요).
  - Python 의존성 취약점 검사 : pip-audit
  - Dart·다중 생태계 검사 : osv-scanner
  - Container Image 검사 : Trivy
  - 저장소·Image·Package Secret Scan : gitleaks 계열
  - Script 정적 검사 : ShellCheck, PSScriptAnalyzer
  - SSH 접속 시도 제한 : fail2ban (Should)
- 관련 : SEC-OPS-003, SEC-TEST-002, 003, SEC-NET-004 / THR-029, 021, 033 / CTRL-SUPPLY-001, CTRL-SECRET-003, CTRL-APP-004, CTRL-NET-004
- 영향 : 도구가 없으면 해당 CTRL의 검증을 수동 점검으로 대신해야 한다.
- 상태 : Open → TASK-00000014 (개발 환경) / TASK-00000011

답변 : 

## OQ-SECARCH-005 기능 설계에 아직 없는 WA-62·WA-64 반영

- 질문 : WA-62(SNS Account의 Web Account Deletion 본인 확인)와 WA-64(중요 변경 시 재동의, AUDIT-USER-005)가 `docs/features/`에 아직 반영되지 않았다. 기능 설계 보완을 어느 TASK에서 할지.
- 관련 : SEC-PRIV-003, 007 / THR-038, 020 / CTRL-DATA-006, 011
- 영향 : 해당 CTRL은 설계 수준으로 정했지만 Feature ID(ABR·IA)가 없어 개발 TASK 생성(TASK-00000015) 때 누락될 수 있다.
- 결정 : TASK-00000008 후속 보완(2026-12-12)으로 반영. WA-62 → 기능 21-11 (EBR-IDENTITY-012, ABR-IDENTITY-020, 022 ~ 024, IA-IDENTITY-021 ~ 023, FD-IDENTITY-006, Web W8 ~ W11). WA-64 → 기능 21-12 (EBR-IDENTITY-013, ABR-IDENTITY-010, 013, 025, 109, IA-IDENTITY-003, 004, 107, `POST /api/v1/accounts/me/consents`, `CONSENT_RENEWAL_REQUIRED`). CTRL-DATA-006·011 Feature ID 채움 (security-controls.md, control-traceability.md).
- 상태 : Resolved

답변 : 

## OQ-SECARCH-006 SNS nonce 생성 주체 표현 불일치

- 질문 : ADR-006 본문은 nonce를 Server가 발급하는 것처럼 읽히고, 기능 설계(FD-IDENTITY-102, ABR-IDENTITY-001)는 App이 생성해 ID Token의 nonce와 요청 값을 비교한다.
- 관련 : SEC-AUTHN-003 / THR-003, 004 / CTRL-AUTH-008
- 결정 : 기능 설계 방식(App 생성 + 서명된 ID Token 안 nonce 일치 + credentialId 재사용 기록)을 채택한다. 재사용 방지는 Server의 사용 기록으로 보장하므로 보안 수준은 같다. ADR-006 문구 정정은 다음 Architecture 갱신 때 한다.
- 상태 : Closed (설계 결정), ADR 문구 정정만 남음

답변 : 

## OQ-SECARCH-007 SNS 연결 해제 실패 처리 (OQ-FEAT-010)

- 질문 : Apple·Google 연결 해제가 영구 실패하거나 재료가 없을 때 처리.
- 관련 : SEC-PRIV-007 / THR-045 / CTRL-AUTHZ-008
- 결정 : Kakao는 자동 재시도, Apple·Google은 Cleanup Task `NEEDS_OPERATOR` → Operator가 운영 Script로 확인 후 `MANUAL_CLOSED` + 사유(AUDIT-OPS-007). SNS Token은 저장하지 않는다.
- 상태 : Closed (설계 결정), Runbook은 TASK-00000012

답변 : 

## OQ-SECARCH-008 잔여 위험 수용

- 질문 : 다음 잔여 위험을 출시 범위에서 수용할지 (threat-analysis.md 4절).
  - THR-001 : MFA 없이 비밀번호 재사용(Stuffing) 성공 건
  - THR-013 : 여러 Account를 만든 AI 비용 남용 (App 무결성 확인 미도입, CTRL-CLIENT-008)
  - THR-028 : Edge 단 Rate Limit 없음 (Process별 Bucket만)
  - THR-024 : Pub Disk 암호화 불가 시 (OQ-SECARCH-002)
  - THR-021, 029 : Secret 유출·공급망 위험의 잔여분
- 관련 : SEC-AUTHN-016, SEC-DEVICE-006, SEC-API-009 / CTRL-AUTH-014, CTRL-APP-008, CTRL-AUTHZ-006, CTRL-LOG-007
- 영향 : 수용하지 않으면 MFA, App Attest·Play Integrity, Edge Rate Limit 모듈 도입 ADR이 필요하다.
- 상태 : Open → open-request.md Q-61

답변 : 

## OQ-SECARCH-009 Edge 단 Rate Limit

- 질문 : Caddy 기본 빌드에는 Rate Limit 모듈이 없다. Edge Rate Limit을 둘지.
- 관련 : SEC-NET-008, SEC-APP-006 / THR-028 / CTRL-APP-008, CTRL-NET-008
- 결정 : 출시 범위에서는 `api` FD Middleware Bucket(Process별, 실효 ×2 Worker) + Database 카운터로 한다. 감시 MON에서 대량 요청이 반복되면 Caddy 확장 빌드(새 ADR)를 검토한다.
- 상태 : Closed

답변 : 

## OQ-SECARCH-010 새 Secret SI-17과 관리 명령

- 질문 : 다음 두 가지를 Database 설계·기능 설계에 추가해야 한다.
  - 운영 조회용 읽기 전용 Database 계정 Secret(SI-17 제안, secrets-management.md 갱신 필요)
  - backend 관리 명령 `python -m bapsimlog.main.admin revoke-sessions`(API 없음, RG-06)
- 관련 : SEC-AUTHZ-007, SEC-DATA-008, SEC-MON-003 / THR-031, 046 / CTRL-AUTHZ-007, CTRL-AUTH-005, CTRL-LOG-008
- 영향 : 없으면 Operator가 Application 계정으로 개인 데이터를 조회하게 되고, 긴급 무효화를 SQL 직접 실행으로 해야 한다.
- 상태 : Open → TASK-00000010 (Database 설계), 기능 설계 보완

답변 : 
