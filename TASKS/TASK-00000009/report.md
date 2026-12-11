# 보안 Architecture 설계 완료 (TASK-00000009)

- 작성 : 2026-12-12
- 지침서 : `.ai/templates/templates/app/docs/architecture-security.md`
- 결과 위치 : `docs/architecture/security/`

## 결과 요약

| 항목 | 결과 |
|---|---|
| 데이터 흐름 | DF-01 ~ 22, 자산 저장 위치, Trust Boundary (data-flow.md) |
| 위협 | THR-001 ~ 050 (STRIDE), High 22 · Medium 18 · Low 10 (threat-analysis.md) |
| 통제 | 115개 : NET 001 ~ 013, AUTH 001 ~ 025, AUTHZ 001 ~ 008, DATA 001 ~ 012, SECRET 001 ~ 011, APP 001 ~ 020, CLIENT 001 ~ 009, LOG 001 ~ 008, SUPPLY 001 ~ 009 (security-controls.md) |
| 정책 연결 | SEC 정책 134 / 134 → CTRL 1개 이상 (Must 115, Must Exception 1, Should 13, N/A 3, TBD 1, Could 1) |
| 위협 연결 | THR 50 / 50 → CTRL, High 22개는 모두 CTRL 2개 이상 |
| 기능·계층 배치 | CTRL 115 / 115에 구현 위치(backend / mobile / infra / 운영)·기능 번호·계층 표시, 기능 번호별 표 (security-controls.md 2절, TASK-00000015 입력) |
| 검증 | CTRL 115 / 115에 검증 방법, TEST-SEC-001 ~ 070 모두 담당 CTRL (security-controls.md 3절) |
| 다이어그램 | Top-down 14개 (01 ~ 04, 05 인증 4, 06 인가 3, 07 ~ 09) + diagrams/README.md |
| Zone | 변경 없음 (07-security-boundary.mmd와 같은 Zone·배치) |

## 문서

README, data-flow, threat-analysis, zone-design, identity-access-design, data-protection-design, secret-controls, entry-point-controls, client-device-controls, monitoring-design, supply-chain-controls, security-controls, control-traceability, open-questions, diagrams/ (15 파일)

## 주요 결정
- Login Session : 불투명 256bit + HMAC(SI-08) 저장, 갱신 Rotation·재사용 감지 → `REVOKED`
- SNS : JWKS·`RS256`·`iss`·`aud`·`exp`·nonce + credentialId 재사용 거부, nonce는 App 생성 (OQ-SECARCH-006 Closed)
- 비밀번호 Argon2id (`t=3, m=64MiB, p=4`), 존재 비노출 `dummy_verify`
- 인가 : `RequesterContext` + Repository `account_id` 필수, 다른 Account 404 + Audit
- 비용 : Recognition Limit·Daily AI Call Cap 예약 + Idempotency-Key, App 무결성 확인 미도입(도입 기준 감시)
- Rate Limit RL-01 ~ 11 (FD Bucket + Database 카운터), Edge Rate Limit 없음 (OQ-SECARCH-009 Closed)
- SNS 연결 해제 실패 : Cleanup Task `NEEDS_OPERATOR` → Operator 확인·종료 (OQ-FEAT-010 → CTRL-AUTHZ-008)
- Backup : `pg_dump` → 공개 Key 암호화, 개인 Key Offline, 14일, 복원 후 재삭제
- Audit : `platform.audit` INSERT·SELECT만, 1년 하한 정리 함수, `ops security-report` 15분 경보

## Assumptions
- Pub SSH는 허용 출처 + SSH Key 전용 (OQ-SECARCH-001)
- 잔여 위험(MFA 없음, App 무결성 미도입, Edge Rate Limit 없음, Disk 암호화 불가 시) 수용 가정 (Q-61)
- 운영 조회용 읽기 전용 Database 계정 SI-17, backend 관리 명령 `revoke-sessions` 추가 가정 (OQ-SECARCH-010)
- Technology Stack 밖 보안 도구(pip-audit, osv-scanner, Trivy, Secret Scanner, ShellCheck·PSScriptAnalyzer, fail2ban)는 후보 (OQ-SECARCH-004)

## Open Questions (OQ-SECARCH-001 ~ 010)
- 사용자 질문 : Q-61 잔여 위험 수용 (open-request.md)
- 다른 TASK로 넘김 : SSH 방식(001)·Disk 암호화(002)·도구(004) → TASK-00000011, Backup 도구·위치(003)·NEEDS_OPERATOR Runbook(007) → TASK-00000012, SI-17·관리 명령(010) → TASK-00000010, WA-62·64 기능 반영(005) → 기능 설계 보완 / TASK-00000015

## 완료 조건 (지침서 21절) 확인
- [x] Deliverables 문서 모두 작성
- [x] `docs/security/` 정책·자산·Matrix는 참조만
- [x] 데이터 흐름 + 자산 분류 + Trust Boundary
- [x] STRIDE 위협, High 모두 통제 (+ 잔여 위험 수용 근거·확인 요청)
- [x] Zone 배치·경계 통제·Port·방화벽 규칙
- [x] 인증 구현, 인가 검사 위치 FD / IA / ABR
- [x] 데이터 보호·Key·Secret 환경별 정의 (Secret은 env.test.local·env.pub.local(·env.stage.local)만, 환경 간 재사용 금지)
- [x] 모든 외부 진입점 통제 (entry-point-controls.md 6절)
- [x] 감시·공급망 통제
- [x] 모든 통제에 ID·구현 위치·근거·검증, 모든 SEC 정책 연결
- [x] diagrams/ Top-down 파일, 시스템 Architecture 이름과 일치
- [x] 2번 Zone = 07-security-boundary.mmd (변경 없음)
- [x] 미결 사항 open-questions.md 기록

## 검증
- Script 검사 : 정책 134개 모두 매핑, 정의된 CTRL 115개, 모든 문서·다이어그램의 CTRL 참조(범위 표기 포함)가 정의됨, 상대 Link 깨짐 0
- THR 50개 모두 CTRL 연결, High 22개 통제 2개 이상 (THR-036에 CTRL-AUTH-005 보강)
- 다이어그램 API 경로를 api-catalog.md와 대조해 일치
- 민감정보 검사 : IP·Host 주소·Email 주소·계정·Key·Token 값 없음 (Host는 역할 이름만)
- 용어 : GLOSSARY에 "보안 통제 (Security Control, CTRL)" 1개 추가
- `.ai/templates/` 수정 없음, Git Commit 없음
