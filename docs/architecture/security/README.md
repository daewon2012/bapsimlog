# 보안 Architecture (밥심로그)

- 작성 : TASK-00000009 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/architecture-security.md`
- 목적 : [docs/security/](../../security/security-policy.md)의 보안 정책(SEC) 134개를 **어떤 통제(CTRL)로, 어디(Application·계층)에서 구현하고, 어떻게 검증하는지** 정한다. 정책·자산·Matrix는 다시 쓰지 않고 참조한다.
- 결정 우선순위 : `PLAN/reference/decisions.md` D-01 ~ D-04 > `PLAN/Require.md` > WA-02 ~ WA-65.

## 1. 요약

| 항목 | 결과 |
|---|---|
| 위협 | THR-001 ~ 050 (STRIDE), High 22 · Medium 18 · Low 10, High는 모두 통제 2개 이상 |
| 통제 | 115개 : NET 13, AUTH 25, AUTHZ 8, DATA 12, SECRET 11, APP 20, CLIENT 9, LOG 8, SUPPLY 9 |
| 정책 연결 | SEC 정책 134개 모두 CTRL 1개 이상 (Must 115 + Must Exception 1 포함) |
| 기능 배치 | 모든 CTRL에 구현 위치(backend / mobile / infra / 운영)와 기능 번호·계층(EBR / ABR / IA / FD) 표시 |
| 검증 | 모든 CTRL에 검증 방법, TEST-SEC-001 ~ 070 모두 담당 CTRL 있음 |
| Zone | 변경 없음 (`docs/architecture/diagrams/07-security-boundary.mmd`와 같은 Zone·배치) |

## 2. 문서 안내

| 순서 | 문서 | 내용 |
|---|---|---|
| 1 | [data-flow.md](data-flow.md) | 자산 저장 위치, 데이터 흐름 DF-01 ~ 22, Trust Boundary |
| 2 | [threat-analysis.md](threat-analysis.md) | STRIDE 위협 THR-001 ~ 050, 위험 평가, 잔여 위험 |
| 3 | [zone-design.md](zone-design.md) | Zone 배치, 경계 통제, 방화벽 규칙 FW, Caddyfile·Container 기준 |
| 4 | [identity-access-design.md](identity-access-design.md) | Credential 설계, 인증 흐름, 인가 검사 위치, Account 격리, Operator 접근 |
| 5 | [data-protection-design.md](data-protection-design.md) | 전송·저장 보호, Key, Masking, AI 최소화, 보관·파기, Backup |
| 6 | [secret-controls.md](secret-controls.md) | env 파일 관계, Secret(SI)별 주입·교체·유출 대응 |
| 7 | [entry-point-controls.md](entry-point-controls.md) | Rate Limit RL-01 ~ 11, REST 1 ~ 38, Web W1 ~ W7, `.well-known`, Job·운영 명령 통제 |
| 8 | [client-device-controls.md](client-device-controls.md) | S1 App 저장소, 권한, Deep Link, 릴리즈 빌드 |
| 9 | [monitoring-design.md](monitoring-design.md) | Audit 생성 위치, MON-01 ~ 17 탐지, 경보, 사고 대응 (TASK-00000012 입력) |
| 10 | [supply-chain-controls.md](supply-chain-controls.md) | 의존성, Image, Package 무결성, 배포 경로, 보안 회귀 Gate |
| 11 | [security-controls.md](security-controls.md) | **CTRL 115개 목록 + 기능 번호·계층별 배치 (TASK-00000015 입력)** + TEST-SEC 연결 |
| 12 | [control-traceability.md](control-traceability.md) | SEC → THR → CTRL → 구현 위치 → 기능 → 검증 → Diagram |
| - | [open-questions.md](open-questions.md) | OQ-SECARCH-001 ~ 010 |
| - | [diagrams/](diagrams/README.md) | Top-down Mermaid 다이어그램 14개 |

## 3. 주요 결정

- **Login Session** : 불투명 256bit Credential, HMAC-SHA256(SI-08, 이전 Key 병행) Hash만 저장, 사용 1시간, 갱신 30일 Sliding + Rotation + 재사용 감지 시 Session `REVOKED` (CTRL-AUTH-002 ~ 005).
- **SNS 로그인** : JWKS 서명(`RS256`)·`iss`·`aud`·`exp`·nonce 검증, credentialId 사용 기록으로 재사용 거부 (CTRL-AUTH-008). nonce는 App 생성 (OQ-SECARCH-006).
- **비밀번호** : Argon2id `t=3, m=64MiB, p=4`, Thread Pool + 동시 4건, 존재 비노출 `dummy_verify` (CTRL-AUTH-012, 013).
- **인가** : `RequesterContext` 단일 출처 + Repository `account_id` 필수 조건, 다른 Account는 404 + Audit (CTRL-AUTHZ-001 ~ 003). Database RLS는 쓰지 않는다.
- **비용 기능** : Recognition Limit·Daily AI Call Cap 예약·확정·반환 + `Idempotency-Key` (CTRL-AUTHZ-006, CTRL-APP-016). App 무결성 확인은 미도입, 도입 판단 기준 감시 (CTRL-CLIENT-008).
- **경계** : `edge`만 Port 게시, `back` Network `internal`, Container 비 Root·`cap_drop ALL`·`read_only`, Edge 경로 허용 목록·크기 상한 (CTRL-NET-001 ~ 011).
- **Secret** : `env.test.local`·`env.pub.local`(·`env.stage.local`)만, 환경 간 재사용 금지, Host에는 서비스별 `env_file`(디렉터리 700·파일 600), 산출물 Secret Scan (CTRL-SECRET-001 ~ 004).
- **데이터 보호** : Column 암호화 없음, Pub Disk 암호화 권장(OQ-SECARCH-002), Backup은 공개 Key 암호화 + 개인 Key Offline (CTRL-DATA-002, 007, CTRL-SECRET-010).
- **Audit·감시** : `platform.audit` INSERT·SELECT만 + 1년 하한 정리 함수, `ops security-report` 15분 경보 메일, 긴급 Session 무효화 관리 명령 (CTRL-LOG-001 ~ 008).
- **공급망** : Lock 파일, Digest 고정, 개발 PC 빌드 + `sha256sums`, Test Verification Record 없이는 Pub 배포 불가, 보안 회귀 Suite Gate (CTRL-SUPPLY-001 ~ 009).

## 4. Zone 구성

- 이 TASK에서 Zone 추가·삭제, 구성 요소 Zone 이동, 외부 노출 지점 변경은 **없다**. `docs/architecture/diagrams/07-security-boundary.mmd`와 `security-overview.md`는 수정하지 않았다.

## 5. 다음 TASK 입력

| TASK | 사용하는 문서 |
|---|---|
| TASK-00000010 Database 설계 | data-protection-design.md (등급·Hash·보관), monitoring-design.md (`platform.audit`), OQ-SECARCH-010 |
| TASK-00000011 배포 설계 | zone-design.md, secret-controls.md, supply-chain-controls.md, OQ-SECARCH-001, 002, 004 |
| TASK-00000012 운영 설계 | monitoring-design.md, data-protection-design.md (Backup·복원), OQ-SECARCH-003, 007 |
| TASK-00000013 테스트 설계 | security-controls.md 1·3절 검증 방법, CTRL-SUPPLY-007 |
| TASK-00000015 개발 TASK 생성 | security-controls.md 2절 (기능 번호·계층별 CTRL) |
