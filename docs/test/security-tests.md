# 보안 통제(CTRL) 검증 테스트 계획

- 작성 : TASK-00000013 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/TEST.md` 2.1절 (security-tests.md)
- 입력 : [security-controls.md](../architecture/security/security-controls.md) 1절(CTRL 115개 "검증 방법")·2절(기능 번호 배치)·3절, [security-traceability.md](../security/security-traceability.md) 4.2절(TEST-SEC-001 ~ 070), [features/assumptions.md](../features/assumptions.md) AS-FEAT-021, [tables/identity.md](../database/tables/identity.md) `reauth_grant`, [migration-plan.md](../database/migration-plan.md) 3절, [verification.md](../deploy/verification.md)
- 사용처 : TASK-00000015는 3절 "담당" 열로 (1) 기능 개발 TASK 완료 조건에 넣을 보안 테스트, (2) 기능 TASK에 속하지 않는 **통합 보안 TASK**(6절 SEC-INT-*), (3) Platform·운영 TASK에 넣을 확인 항목을 나눈다.

## 1. 원칙

| 원칙 | 내용 | 근거 |
|---|---|---|
| 자동화 우선 | CTRL 115개 중 105개는 자동 테스트·검사(Unit·Contract·Integration·E2E·정적·빌드·Script·배포 후 점검)로 검증한다. 나머지 10개는 운영 점검·훈련·감시·수동 확인 (3절 표) | CTRL-SUPPLY-007 |
| `security` Tag | 자동 보안 테스트는 계층 Tag와 함께 `security` Tag, `sec("TEST-SEC-nnn", ctrl="CTRL-…")` Marker를 붙인다. Reporter가 CTRL·TEST-SEC 연결 수를 집계한다 | [reporter.md](reporter.md) 4절 |
| 회귀 포함 | Unit·Contract·정적·Script 보안 테스트는 `regression`에, Integration은 `integration`에, E2E는 `full`에 포함된다. **Release Gate(`full`) 통과 없이는 Release Package를 만들지 않는다** (OQ-TEST-001 : `build-package.ps1` 호출 Suite를 `full`로) | CTRL-SUPPLY-007 |
| 기능 TASK 소유 | 기능 번호가 있는 CTRL의 Unit·Contract·Integration 테스트는 그 기능의 개발 TASK가 작성한다 (security-controls.md 2절 배치) | TASK-00000015 규칙 |
| 통합 검증 분리 | 여러 기능에 걸친 검증(Route 전수, 교차 Account E2E, Log 금지 항목, Edge 구성, 정적·빌드 검사, 배포 후 점검, Script 보안)은 6절 통합 보안 TASK가 작성한다 | TASK-00000015 규칙 |
| 실제 Host | 배포 후 점검(`deployed`)은 `env.test`(Test Host)에서만. Pub의 TLS·외부 경로 확인은 사용자가 verification.md V-09로 수동 수행 (TEST.md 9절 : pub로 Suite 실행 금지) | AGENTS.md |
| 공격 Payload | SQL Injection·XSS·경로 문자·Prompt Injection Payload는 `src/tests/fixtures/security/payloads.json` 한 곳에서 관리 (실행 가능한 악성 코드는 넣지 않는다) | TEST-SEC-043, 044, 048, 049 |

## 2. 검증 종류 → Suite · 실행 환경

| CTRL 검증 방법 표기 | Suite (Tag) | 위치 | 실행 환경 | CTRL 수 |
|---|---|---|---|---|
| Unit | `ebr`·`abr`(·`ia` Settings·Processor) + `security` | Stack 관례 위치 | sandbox (Docker 불필요) | 36 |
| Contract | `ia` + `contract` + `security` | `src/tests/contract/ia/{domain}/`, `src/tests/contract/api/` | sandbox | 18 |
| Integration | `fd` + `security` | `src/tests/integration/fd/{persistence,external,storage,migration,web}/` | sandbox + testcontainers | 40 |
| E2E | `e2e` + `security` | `src/tests/e2e/security/` | sandbox Compose | 7 |
| 정적 검사 | `static` + `security` | `src/tests/static/` | 개발 PC | 13 |
| 빌드 검사 | `build_check` + `security` | `src/tests/build/` (`build-package.ps1`, `build-android.ps1`, `build-ios.sh`가 호출) | 개발 PC / 사용자 Mac (IPA) | 8 |
| 운영 Script 테스트 | `ops` + `security` | `src/tests/scripts/{deploy,operation}/` (가짜 env·Stub 명령) | 개발 PC (Git Bash) | 12 |
| 배포 후 점검 | `postdeploy` + `security` (`deployed` Suite) | `src/tests/postdeploy/` | **env.test** (Test Host) | 15 |
| 성능 측정 | `perf` | `src/tests/perf/` | sandbox | 1 |
| 수동 (기기·화면) | `hardware` 확인표 | [platform-hardware.md](platform-hardware.md) | 실제 기기 | 7 |
| 운영 점검·훈련·감시 | 운영 TASK (Major 81) 완료 조건 | `docs/operation/checklist.md`, backup-restore.md 훈련 | Test Host / 운영 | 17 |
| 설계 검토 | TASK-00000015·기능 TASK 검토 항목 | - | - | 2 |

- 한 CTRL이 여러 종류로 검증되므로 수의 합은 115보다 크다.

## 3. CTRL → 검증 테스트 (115 / 115)

"담당" 열 : `기능 TASK (기능 번호)` = 그 기능의 개발 TASK 완료 조건 / `SEC-INT-nn` = 6절 통합 보안 TASK / `HW` = Platform·실제 기기 TASK / `운영 TASK (81)` = 운영 TASK의 점검·훈련 / `PERF-01` = 성능 TASK ([test-strategy.md](test-strategy.md) 8절).

| CTRL | 기능 번호 · Feature | 검증 (Suite) | TEST-SEC | 담당 |
|---|---|---|---|---|
| CTRL-NET-001 | 80-02 · FD-OPS-002 | 정적 (`static`), 배포 후 점검 (`deployed`) | 035 | SEC-INT-05; SEC-INT-07 |
| CTRL-NET-002 | 80-02 · FD-OPS-002 | 정적 (`static`), 배포 후 점검 (`deployed`) | 034 | SEC-INT-05; SEC-INT-07 |
| CTRL-NET-003 | 80-02 · FD-OPS-002 (배포 설계) | 배포 후 점검 (`deployed`) | 035 | SEC-INT-07 |
| CTRL-NET-004 | 80-02 · FD-OPS-002 | 배포 후 점검 (`deployed`) | 035 | SEC-INT-07 |
| CTRL-NET-005 | 10-10 (Edge) · FD 공통 | 배포 후 점검 (`deployed`) | 036 | SEC-INT-07 |
| CTRL-NET-006 | 10-01 · CF-01 | Unit, 빌드 검사 (`build_check`) | - | 기능 TASK (10-01); SEC-INT-06 |
| CTRL-NET-007 | 10-06, 10-10 · FD 공통 | E2E (`e2e`) | 037 | SEC-INT-04 |
| CTRL-NET-008 | 10-10, 23-01 · FD 공통 | E2E (`e2e`) | 037, 053 | SEC-INT-04 |
| CTRL-NET-009 | 10-06, 10-10 · CF-08, CF-12 | E2E (`e2e`) | - | SEC-INT-04 |
| CTRL-NET-010 | 23-02, 21-01, 21-08 · IA-MEAL-010, IA-IDENTITY-014, 016, 019 | Contract (`ia`), 배포 후 점검 (`deployed`) | - | 기능 TASK (21-01, 21-08, 23-02); SEC-INT-07 |
| CTRL-NET-011 | 80-01, 80-02 · FD-OPS-001, 002 | 정적 (`static`), 배포 후 점검 (`deployed`) | - | SEC-INT-05; SEC-INT-07 |
| CTRL-NET-012 | 81 (운영) · FD-OPS-002 | 운영 점검·훈련 (운영 TASK) | - | 운영 TASK (81) |
| CTRL-NET-013 | 21-05 · FD-IDENTITY-003 | Contract (`ia`), 배포 후 점검 (`deployed`), 수동 (`hardware`) | 038 | 기능 TASK (21-05); SEC-INT-07; HW (platform-hardware.md) |
| CTRL-AUTH-001 | 10-04 · IA-IDENTITY-003, CF-04 | Contract (`ia`) | 001, 002, 024 | 기능 TASK (10-04) |
| CTRL-AUTH-002 | 21-01, 21-03, 21-06 | Unit, Integration (`fd`) | 016, 021 | 기능 TASK (21-01, 21-03, 21-06) |
| CTRL-AUTH-003 | 21-06, 10-04 | Unit, Integration (`fd`) | 017, 019, 022 | 기능 TASK (10-04, 21-06) |
| CTRL-AUTH-004 | 21-06 | Unit, Integration (`fd`) | 018 | 기능 TASK (21-06) |
| CTRL-AUTH-005 | 21-04, 21-07, 21-08, 81 | Integration (`fd`), Script (`ops`) | 013, 019 | 기능 TASK (21-04, 21-07, 21-08); SEC-INT-08 |
| CTRL-AUTH-006 | 21-06, 21-07 | Integration (`fd`) | 020 | 기능 TASK (21-06, 21-07) |
| CTRL-AUTH-007 | 10-04, 21-01 ~ 21-06 | Contract (`ia`), Integration (`fd`) | 023 | 기능 TASK (10-04, 21-01, 21-06) |
| CTRL-AUTH-008 | 21-01, 21-08, 21-11 | Unit, Contract (`ia`) | 003, 004 | 기능 TASK (21-01, 21-08, 21-11) |
| CTRL-AUTH-009 | 21-01 | Unit, Integration (`fd`) | - | 기능 TASK (21-01) |
| CTRL-AUTH-010 | 21-02, 21-03 | Unit, Integration (`fd`) | 005 | 기능 TASK (21-02, 21-03) |
| CTRL-AUTH-011 | 21-02, 21-04 | Unit | 006 | 기능 TASK (21-02, 21-04) |
| CTRL-AUTH-012 | 21-02, 21-03, 21-04, 21-08 | Integration (`fd`), 성능 (`perf`) | 007 | 기능 TASK (21-02, 21-03, 21-04, 21-08); PERF-01 |
| CTRL-AUTH-013 | 21-02, 21-03, 21-04 | Unit, Integration (`fd`) | 008 | 기능 TASK (21-02, 21-03, 21-04) |
| CTRL-AUTH-014 | 21-03, 21-08 | Unit, Integration (`fd`) | 009 | 기능 TASK (21-03, 21-08) |
| CTRL-AUTH-015 | 21-02, 21-04, 21-05 | Unit, Integration (`fd`) | 010 | 기능 TASK (21-02, 21-04, 21-05) |
| CTRL-AUTH-016 | 21-05 | Unit, 수동 (`hardware`) | 011 | 기능 TASK (21-05); HW (platform-hardware.md) |
| CTRL-AUTH-017 | 21-02, 21-04 | Unit, Integration (`fd`) | 012 | 기능 TASK (21-02, 21-04) |
| CTRL-AUTH-018 | 21-04 | Integration (`fd`) | 013 | 기능 TASK (21-04) |
| CTRL-AUTH-019 | 21-08 | Unit, Integration (`fd`) | 014 | 기능 TASK (21-08) |
| CTRL-AUTH-020 | 21-03, 21-09 | Unit, Integration (`fd`) | 015 | 기능 TASK (21-03, 21-09) |
| CTRL-AUTH-021 | 10-04, 80 | Contract (`ia`), 설계 검토 | 029 | 기능 TASK (10-04); 설계 검토 (TASK-00000015 검토 항목) |
| CTRL-AUTH-022 | 10-05, 80-02 · FD-OPS-002 | Integration (`fd`, migration), 배포 후 점검 (`deployed`) | 032 | 기능 TASK (10-05); SEC-INT-07 |
| CTRL-AUTH-023 | 21-01, 21-02, 21-08, 23-02 | Integration (`fd`), 정적 (`static`) | 033 | 기능 TASK (21-01, 21-02, 21-08, 23-02); SEC-INT-05 |
| CTRL-AUTH-024 | 21-02, 21-04 · FD-IDENTITY-002 | Unit, 배포 후 점검 (`deployed`) | - | 기능 TASK (21-02, 21-04); SEC-INT-07 |
| CTRL-AUTH-025 | 80-02, 81 · IA-OPS-002 | 배포 후 점검 (`deployed`), 운영 점검·훈련 (운영 TASK) | - | SEC-INT-07; 운영 TASK (81) |
| CTRL-AUTHZ-001 | 10-04 · CF-04, ABR-PROFILE-*, ABR-MEAL-*, ABR-QUOTA-003, ABR-INTAKE-* | Unit, Contract (`ia`) | 027 | 기능 TASK (10-04) |
| CTRL-AUTHZ-002 | 22-01, 23-01 ~ 23-09, 24-03, 25-01, 25-02 | Integration (`fd`) | 025 | 기능 TASK (22-01, 23-01, 23-09, 24-03, 25-01, 25-02) |
| CTRL-AUTHZ-003 | 23-01 ~ 23-08 | Integration (`fd`) | 025, 066 | 기능 TASK (23-01, 23-08) |
| CTRL-AUTHZ-004 | 21-06, 21-08 | Integration (`fd`) | 022 | 기능 TASK (21-06, 21-08) |
| CTRL-AUTHZ-005 | 23-06 | Integration (`fd`) | 026 | 기능 TASK (23-06) |
| CTRL-AUTHZ-006 | 24-01, 24-02, 24-04, 23-02, 23-07 | Unit, Integration (`fd`) | 028 | 기능 TASK (23-02, 23-07, 24-01, 24-02, 24-04) |
| CTRL-AUTHZ-007 | 81 · IA-OPS-002 | Script (`ops`), 운영 점검·훈련 (운영 TASK) | 040 | SEC-INT-08; 운영 TASK (81) |
| CTRL-AUTHZ-008 | 21-08, 21-11, 81 | Unit, Contract (`ia`), Script (`ops`) | 070 | 기능 TASK (21-08, 21-11); SEC-INT-08 |
| CTRL-DATA-001 | 20-01 ~ 25-02 (Table 정의) | 설계 검토 + 정적 (`static` : Table 정의 등급 주석 검사) | - | SEC-INT-05; 설계 검토 (TASK-00000015 검토 항목) |
| CTRL-DATA-002 | 21-xx, 80-02 | Integration (`fd`), 배포 후 점검 (`deployed`) | - | 기능 TASK (21-xx); SEC-INT-07 |
| CTRL-DATA-003 | 23-02, 23-03, 23-07 | Contract (`ia`) | 059 | 기능 TASK (23-02, 23-03, 23-07) |
| CTRL-DATA-004 | 10-07, 10-09, 21-09, 23-09, 24-04 | Integration (`fd`) | 060 | 기능 TASK (10-07, 10-09, 21-09, 23-09, 24-04) |
| CTRL-DATA-005 | 21-08, 22-02, 23-09, 24-04 | Unit, Integration (`fd`), E2E (`e2e`) | 061, 070 | 기능 TASK (21-08, 22-02, 23-09, 24-04); SEC-INT-09 |
| CTRL-DATA-006 | 21-11 | Integration (`fd`), E2E (`e2e`) | - | 기능 TASK (21-11); SEC-INT-09 |
| CTRL-DATA-007 | 81 | 운영 점검·훈련 (운영 TASK) | 058 | 운영 TASK (81) |
| CTRL-DATA-008 | 81 | 운영 점검·훈련 (운영 TASK) | - | 운영 TASK (81) |
| CTRL-DATA-009 | 81 | 운영 점검·훈련 (운영 TASK) | 062 | 운영 TASK (81) |
| CTRL-DATA-010 | 10-01, 81 | Unit, 운영 점검·훈련 (운영 TASK) | - | 기능 TASK (10-01); 운영 TASK (81) |
| CTRL-DATA-011 | 21-01, 21-02, 21-10, 21-12 | Unit, Integration (`fd`) | 068 | 기능 TASK (21-01, 21-02, 21-10, 21-12) |
| CTRL-DATA-012 | 21-10, 80-05 | 수동 (`hardware`) | 069 | HW (platform-hardware.md) |
| CTRL-SECRET-001 | 10-01, 80-01 | 정적 (`static`) | 039 | SEC-INT-05 |
| CTRL-SECRET-002 | 80-02 · FD-OPS-002 | 정적 (`static`), 배포 후 점검 (`deployed`) | - | SEC-INT-05; SEC-INT-07 |
| CTRL-SECRET-003 | 80-01 · FD-OPS-001 | 빌드 검사 (`build_check`) | 031 | SEC-INT-06 |
| CTRL-SECRET-004 | 10-01, 80-05 · FD-OPS-003 | 빌드 검사 (`build_check`) | 030 | SEC-INT-06 |
| CTRL-SECRET-005 | 10-01, 10-02, 80 | Unit, Script (`ops`) | 041 | 기능 TASK (10-01, 10-02); SEC-INT-08 |
| CTRL-SECRET-006 | 21-06, 81 | Unit, 운영 점검·훈련 (운영 TASK) | - | 기능 TASK (21-06); 운영 TASK (81) |
| CTRL-SECRET-007 | 81 | 운영 점검·훈련 (운영 TASK) | - | 운영 TASK (81) |
| CTRL-SECRET-008 | 80-02 | 배포 후 점검 (`deployed`), 운영 점검·훈련 (운영 TASK) | - | SEC-INT-07; 운영 TASK (81) |
| CTRL-SECRET-009 | 80-05 · FD-OPS-003 | 정적 (`static`), 운영 점검·훈련 (운영 TASK) | - | SEC-INT-05; 운영 TASK (81) |
| CTRL-SECRET-010 | 81 | 운영 점검·훈련 (운영 TASK) | - | 운영 TASK (81) |
| CTRL-SECRET-011 | 80-02, 81 | Script (`ops`) | - | SEC-INT-08 |
| CTRL-APP-001 | 10-03 · 모든 IA Controller | Contract (`ia`) | 042, 053 | 기능 TASK (10-03) |
| CTRL-APP-002 | 20-01, 22-01, 23-xx | Unit | - | 기능 TASK (20-01, 22-01, 23-xx) |
| CTRL-APP-003 | 23-02 ~ 23-07, 22-01 | Contract (`ia`) | 027 | 기능 TASK (22-01, 23-02, 23-07) |
| CTRL-APP-004 | 10-05, 80, 81 | Integration (`fd`), 정적 (`static`) | 043 | 기능 TASK (10-05); SEC-INT-05 |
| CTRL-APP-005 | 21-05, 21-08, 21-10, 23-xx (mobile) | Integration (`fd`), 수동 (`hardware`) | 044 | 기능 TASK (21-05, 21-08, 21-10, 23-xx); HW (platform-hardware.md) |
| CTRL-APP-006 | 21-05, 21-11 | Integration (`fd`) | 045 | 기능 TASK (21-05, 21-11) |
| CTRL-APP-007 | 10-03 | Contract (`ia`) | 055 | 기능 TASK (10-03) |
| CTRL-APP-008 | 10-10, 21-xx, 23-01, 23-02 | Integration (`fd`) | 046 | 기능 TASK (10-10, 21-xx, 23-01, 23-02) |
| CTRL-APP-009 | 10-03 | Contract (`ia`) | 047 | 기능 TASK (10-03) |
| CTRL-APP-010 | 23-02, 23-03, 23-07 | Unit, Contract (`ia`) | 048 | 기능 TASK (23-02, 23-03, 23-07) |
| CTRL-APP-011 | 23-01, 23-06, 23-09 | Unit, Contract (`ia`) | 049 | 기능 TASK (23-01, 23-06, 23-09) |
| CTRL-APP-012 | 23-01 | Integration (`fd`) | 050 | 기능 TASK (23-01) |
| CTRL-APP-013 | 23-01 | Integration (`fd`) | 051 | 기능 TASK (23-01) |
| CTRL-APP-014 | 23-01, 23-06 | 정적 (`static`), E2E (`e2e`, Container 안 권한) | - | SEC-INT-04; SEC-INT-05 |
| CTRL-APP-015 | 23-05, 23-09 | Integration (`fd`) | 052 | 기능 TASK (23-05, 23-09) |
| CTRL-APP-016 | 23-04, 23-07, 23-08, 24-01, 21-08 | Integration (`fd`) | 054 | 기능 TASK (21-08, 23-04, 23-07, 23-08, 24-01) |
| CTRL-APP-017 | 10-10 | Contract (`ia`) | 056 | 기능 TASK (10-10) |
| CTRL-APP-018 | 10-06 | Contract (`ia`) | 057 | 기능 TASK (10-06) |
| CTRL-APP-019 | 10-10, 21-05 | Contract (`ia`) | 037 | 기능 TASK (10-10, 21-05) |
| CTRL-APP-020 | 10-01 | Unit | - | 기능 TASK (10-01) |
| CTRL-CLIENT-001 | 21-06, 10-04 (mobile) · FD-IDENTITY-101-ANDROID / -IOS | Unit, 수동 (`hardware`) | 063 | 기능 TASK (10-04, 21-06); HW (platform-hardware.md) |
| CTRL-CLIENT-002 | 21-07, 21-08, 23-01 (mobile) | Unit, 수동 (`hardware`) | 064 | 기능 TASK (21-07, 21-08, 23-01); HW (platform-hardware.md) |
| CTRL-CLIENT-003 | 10-04 (mobile), 21-06 | Unit | - | 기능 TASK (10-04, 21-06) |
| CTRL-CLIENT-004 | 10-12, 80-05 · FD-OPS-003 | 빌드 검사 (`build_check`) | 036 | SEC-INT-06 |
| CTRL-CLIENT-005 | 23-01 (mobile) | 빌드 검사 (`build_check`) | 065 | SEC-INT-06 |
| CTRL-CLIENT-006 | 21-05 (mobile) | Unit, 수동 (`hardware`) | 038 | 기능 TASK (21-05); HW (platform-hardware.md) |
| CTRL-CLIENT-007 | 23-01 (mobile) | Unit | - | 기능 TASK (23-01) |
| CTRL-CLIENT-008 | 24-02, 81 | 감시·월간 검토 (운영 TASK) | - | 운영 TASK (81) |
| CTRL-CLIENT-009 | 10-02 (mobile) | Unit, 정적 (`static`) | - | 기능 TASK (10-02); SEC-INT-05 |
| CTRL-LOG-001 | 10-07, 21-xx, 23-xx, 24-01 | Integration (`fd`) | 066 | 기능 TASK (10-07, 21-xx, 23-xx, 24-01) |
| CTRL-LOG-002 | 10-07 | Integration (`fd`) | 067 | 기능 TASK (10-07) |
| CTRL-LOG-003 | 10-07 | Unit, Integration (`fd`) | 041 | 기능 TASK (10-07) |
| CTRL-LOG-004 | 10-02, 10-06 | Unit, E2E (`e2e`) | 041, 023 | 기능 TASK (10-02, 10-06); SEC-INT-03 |
| CTRL-LOG-005 | 80-01 ~ 80-05, 81 | Script (`ops`) | 040 | SEC-INT-08 |
| CTRL-LOG-006 | 81 | Script (`ops`) | - | SEC-INT-08 |
| CTRL-LOG-007 | 81 | 운영 점검·훈련 (운영 TASK) | - | 운영 TASK (81) |
| CTRL-LOG-008 | 81 | Script (`ops`), 운영 점검·훈련 (운영 TASK) | - | SEC-INT-08; 운영 TASK (81) |
| CTRL-SUPPLY-001 | 80-01 · FD-OPS-001 | 빌드 검사 (`build_check`) | - | SEC-INT-06 |
| CTRL-SUPPLY-002 | 80-01 | 정적 (`static`), 운영 점검·훈련 (운영 TASK) | - | SEC-INT-05; 운영 TASK (81) |
| CTRL-SUPPLY-003 | 80-01, 80-02 · ABR-OPS-001, 002, FD-OPS-001, 002 | Script (`ops`) | - | SEC-INT-08 |
| CTRL-SUPPLY-004 | 80-02, 80-04 | Script (`ops`) | - | SEC-INT-08 |
| CTRL-SUPPLY-005 | 80-02, 80-03 · IA-OPS-002, FD-OPS-002 | 정적 (`static`), Script (`ops`) | - | SEC-INT-05; SEC-INT-08 |
| CTRL-SUPPLY-006 | 01, 80 | 운영 점검·훈련 (운영 TASK) | - | 운영 TASK (81) |
| CTRL-SUPPLY-007 | 82, 80-01 | 빌드 검사 (`build_check` : Release Gate `full` 통과 확인) | - | SEC-INT-06 |
| CTRL-SUPPLY-008 | 10-01, 80-02 | Script (`ops`) | 040 | SEC-INT-08 |
| CTRL-SUPPLY-009 | 80-01, 80-02, 80-05 | 빌드 검사 (`build_check`), Integration (`fd`, migration), 배포 후 점검 (`deployed`) | 031, 032 | 기능 TASK (10-05 Migration); SEC-INT-06; SEC-INT-07 |

## 4. TEST-SEC → Suite · 위치 (70 / 70)

| TEST-SEC | 검증 내용 (요약) | Suite | 테스트 위치 (주) | env |
|---|---|---|---|---|
| 001, 002, 024 | Route 전수 : 허용 목록 밖 무인증 요청 401, 허용 목록만 무인증 동작 | `ia` contract | `src/tests/contract/api/test_route_inventory.py` (App Factory의 Route 목록 열거) | sandbox |
| 003 | 만료·변조·다른 App·재사용 SNS 인증 결과 거부, Account 변경 없음 | `ebr`, `ia` contract | `src/backend/tests/ebr/identity/`, `src/tests/contract/ia/identity/test_sns_token_verifier_contract.py` | sandbox |
| 004 | 같은 Email·다른 Login Method → 별도 Account | `fd` | `integration/fd/persistence/identity/` | sandbox |
| 005 | 대소문자만 다른 Email 중복, 255자 거부 | `ebr`, `fd` | ebr identity, persistence | sandbox |
| 006 | 비밀번호 7·8·64·65자, Email과 같음, 거부 목록 | `ebr` (backend·mobile) | `ebr/identity/` | sandbox |
| 007 | Database·Log에 비밀번호 원문 없음 | `fd` | `integration/fd/persistence/identity/test_password_storage.py` | sandbox |
| 008 | 실패 응답 동일 (없는 Email·틀린 비밀번호·미인증), 재설정·가입 응답 동일 | `abr`, `fd` | `abr/identity/`, `integration/fd/web/` | sandbox |
| 009 | 5회 실패 → 15분 거부, 성공 시 초기화, 출처 제한 | `ebr`, `fd` | FixedClock | sandbox |
| 010 | 만료·사용됨·대체됨·변조 Link 거부, 동시 처리 1회 성공 | `ebr`, `fd` | 동시 요청 2개 (asyncio.gather) | sandbox |
| 011 | 다른 Account 로그인 기기에서 Link 처리 → 로그인 Account 불변 | `abr`(mobile), `hardware` | `src/mobile/test/abr/identity/`, HW-AND-04 / HW-IOS-04 | sandbox / 기기 |
| 012 | 60초 안 재요청·시간당 6번째 → 미발송, 응답 동일 | `fd` | RecordingMailSender / Mailpit | sandbox |
| 013 | 재설정 후 다른 기기 Session 401 | `fd`, `e2e` | E2E-AUTH-02 | sandbox |
| 014 | 재인증 없음·5분 경과·다른 SNS·다른 Session 삭제 거부 | `fd` | FixedClock | sandbox |
| 015 | 미인증 로그인 불가, 7일 후 자동 삭제 | `fd` | worker Handler 직접 호출 + FixedClock | sandbox |
| 016 ~ 022 | Session 발급 조건·만료·Rotation 재사용·무효화·기기 독립·30일 정리·`DELETING` 거부 | `ebr`, `abr`, `fd` | `integration/fd/persistence/identity/test_login_session_*.py` | sandbox |
| 023 | URL·Log에 Credential 없음 | `ia` contract, `e2e` | Query Credential 거부 + E2E 후 Log 검색 (SEC-INT-03) | sandbox |
| 025 | User A → User B Meal Record·Photo·Draft 조회·수정·삭제 = 404 동일, 0건 변경 | `fd`, `e2e` | 기능별 Integration + `e2e/security/test_cross_account.py` (SEC-INT-02) | sandbox |
| 026 | Meal Photo 소유 확인, 삭제 사진 404 | `fd`, `e2e` | 같음 | sandbox |
| 027 | Body의 accountId·합계·Value Source·상태 → 422·무시 | `ia` contract | `contract/api/test_mass_assignment.py` | sandbox |
| 028 | 한도 도달 후 거부, 동시 31요청 → 30건 예약, 재전송 이중 차감 없음 | `ebr`, `fd` | `integration/fd/persistence/quota/test_concurrent_reservation.py` | sandbox |
| 029 | App API에 운영 기능 없음 | `ia` contract + 검토 | Route 목록에 `/admin` 등 없음 | sandbox |
| 030 | Android·iOS 결과물에 Server Secret 없음 | `build_check` | `src/tests/build/test_mobile_artifact_secrets.py` | 개발 PC / Mac |
| 031 | 저장소·Release Package·Image Secret 0건 | `static`, `build_check` | `static/secret_scan` + `build/test_package_secrets.py` | 개발 PC |
| 032 | Credential 없는 DB 접속 거부, `app_rw` 관리 권한 없음 | `fd` migration, `postdeploy` | migration 권한 테스트 + Test Host `db` 점검 | sandbox / env.test |
| 033 | 인증서 검증 실패 상대와 통신 거부 | `static`, `fd` | 자체 서명 TLS Mock 서버 | sandbox |
| 034 | Zone 사이 미허용 연결 불가 (edge→db, db Outbound) | `e2e`, `postdeploy` | sandbox Compose + Test Host `docker exec` 점검 | sandbox / env.test |
| 035 | 외부 Port 점검 : edge 외 열린 Port 없음 | `postdeploy` | `postdeploy/test_exposed_ports.py` (socket 연결 점검) | env.test |
| 036 | TLS·평문 API 거부, 릴리즈 App 평문 차단 | `build_check`, `postdeploy`(Test Host는 TLS off 예외 EXC-SEC-001 조건 확인), Pub은 V-09 수동 | `build/test_mobile_network_config.py` | 개발 PC / env.test |
| 037, 053 | 크기 상한(6MB·64KB → 413), 보안 Header, 내부 경로 404 | `e2e`, `ia` contract | `e2e/security/test_edge_limits.py` (SEC-INT-04) | sandbox |
| 038 | App Links·Universal Links 검증, 알 수 없는 Link 무시 | `ia` contract(연결 파일), `ebr`(URI Parser), `hardware` | HW-AND-03, HW-IOS-03 | sandbox / 기기 |
| 039 | env.example 값 없음, test·pub local 값 불일치(값 출력 없이) | `static` | `static/test_env_files.py` — local 파일은 **Hash 비교만** 하고 값을 읽어 출력하지 않는다. 파일이 없으면 Skip(사유 기록) | 개발 PC |
| 040 | 배포·설정 변경·복원 후 운영 기록 존재 | `ops` | `scripts/deploy/`, `scripts/operation/` (`--dry-run` + 임시 `--dir`) | 개발 PC |
| 041 | 대표 Scenario 후 Log·Audit·Script 출력 금지 항목 0건 | `e2e`, `ops` | `e2e/security/test_log_hygiene.py` (SEC-INT-03) | sandbox |
| 042 | App 우회 직접 요청 경계값·위반 값 → 저장 0건 | `ia` contract | 모든 Controller Parametrize | sandbox |
| 043 | SQL Injection Payload → 문자열 그대로 | `fd` | persistence | sandbox |
| 044 | XSS Payload → Web 페이지 Escape, App Text 표시 | `fd`(web), `hardware` | `integration/fd/web/` + HW 화면 확인 | sandbox / 기기 |
| 045 | Web Form Token 없음·재사용·다른 Origin → 거부 | `fd`(web) | `integration/fd/web/test_form_token.py` | sandbox |
| 046 | Rate Limit RL-01 ~ 11 초과 → 429 + Audit | `fd` | FixedClock | sandbox |
| 047 | 강제 내부 오류 → Body에 내부 정보 없음, errorId로 Log 연결 | `ia` contract | ASGITransport | sandbox |
| 048 | 지시문 사진·텍스트, Schema 밖·범위 밖 AI 응답 → 저장 0건 | `ebr`, `ia` contract | Anthropic Gateway + MockTransport 변조 응답 | sandbox |
| 049 | 경로 문자 포함 식별자 → 거부 | `ia` contract, `ebr` | Storage 경로 생성 | sandbox |
| 050 | 위장 형식·손상·Pixel Bomb·5MB 초과 거부, 임시 파일 잔존 없음 | `fd` | `integration/fd/storage/test_upload_validation.py` (Pillow 생성 Fixture) | sandbox |
| 051 | GPS EXIF 사진 → 저장본·AI 전송본에 위치 없음 | `fd` | 같음 + MockTransport 수신 Body 검사 | sandbox |
| 052 | 미저장 임시 사진 24시간 안 정리 | `fd` | worker Handler + FixedClock | sandbox |
| 054 | 저장 재전송 1건, 삭제 반복 동일 | `fd` | persistence meal | sandbox |
| 055 | 다른 Origin Preflight에 CORS 허용 Header 없음 | `ia` contract | ASGITransport | sandbox |
| 056 | 최소 버전 미만 → 426 | `ia` contract, `e2e` | E2E-SYS-01 | sandbox |
| 057 | 공개 Health에 상세·Secret 없음 | `ia` contract | `GET /health` Field 1개 | sandbox |
| 058 | Backup을 Key 없이 열 수 없음 | 운영 점검 | 운영 TASK (backup-restore.md 훈련) | env.test |
| 059 | AI 요청에 식별 정보·메타데이터 없음 | `ia` contract | MockTransport 수신 Body·Header 검사 | sandbox |
| 060 | 보관 기간 지난 기록 자동 정리 | `fd` | FixedClock + 정리 Handler | sandbox |
| 061 | Account Deletion 후 Account ID 검색 0건 (Deletion Record·Audit·미완료 Cleanup Task 제외 — OQ-DB-011) | `e2e` | `e2e/security/test_account_deletion_purge.py` (SEC-INT-09) | sandbox |
| 062 | 삭제 전 Backup 복원 → 재삭제, 로그인 불가 | 운영 훈련 | 운영 TASK (Test Host 복원 훈련) | env.test |
| 063, 064 | 기기 보안 저장, Logout·삭제 후 기기 데이터 없음 | `hardware` | HW-AND-05·06, HW-IOS-05·06 | 기기 |
| 065 | 권한 목록에 위치·불필요 권한 없음 | `build_check` | 병합 Manifest·Info.plist 허용 목록 대조 | 개발 PC / Mac |
| 066 | Catalog 이벤트 → 필수 Field 있는 Audit | `fd` | 기능별 persistence | sandbox |
| 067 | `app_rw`로 Audit 수정·삭제 불가, 정리 함수 365일 하한 | `fd` migration | `integration/fd/migration/test_audit_privileges.py` | sandbox |
| 068 | 동의 없이 Account 생성 불가, 동의 버전·시각 | `ebr`, `fd` | identity | sandbox |
| 069 | 로그인 전·후 처리 방침 열람 | `hardware` | HW-AND-07, HW-IOS-07 | 기기 |
| 070 | Account Deletion 시 SNS 연결 해제 요청, 실패 시 Cleanup Task | `abr`, `ia` contract, `e2e` | Fake Unlink 3종 + `fake-sns` 기록 | sandbox |

## 5. AS-FEAT-021 : SNS 연결 해제 Token 5분 암호화 보관 검증

대상 : Web SNS 본인 확인(21-11, EBR-IDENTITY-012 ⑤)에서 받은 연결 해제용 값(provider Token)을 Web 삭제 확인 결과(`identity.reauth_grant.encrypted_unlink_value`)에 **인증 암호화**로 최대 5분 보관하고, 삭제 확정 직후 연결 해제에 쓰고 지운다. 확인만 하고 떠나면 만료 시 지운다. 관련 : SEC-PRIV-007, CTRL-AUTH-008, CTRL-AUTHZ-008, CTRL-DATA-002·004·006, CTRL-LOG-003·004, CTRL-SECRET-005.

| ID | 검증 | 종류 (Suite) | 위치 | 판정 |
|---|---|---|---|---|
| SEC-UNLINK-01 | 확인 결과 발급 후 4분 59초에는 삭제 확정 가능, 5분 1초에는 `REAUTHENTICATION_REQUIRED` | Unit (`ebr`, FixedClock) | `src/backend/tests/ebr/identity/test_web_deletion_confirmation.py` | EBR-IDENTITY-012 AC ④ |
| SEC-UNLINK-02 | 저장된 `encrypted_unlink_value`에 원문 Token(바이트·Base64·Hex 표현)이 없고, 같은 Token을 두 번 암호화하면 결과가 다르다 (Nonce) | Integration (`fd`) | `integration/fd/persistence/identity/test_unlink_value_encryption.py` | 원문 검색 0건 |
| SEC-UNLINK-03 | 암호문 1 Byte 변조·다른 행의 암호문 교체(행 ID를 Associated Data로 묶음) → 복호화 실패, 연결 해제 요청을 보내지 않고 Cleanup Task 기록 | Integration (`fd`) + Contract (Fake Unlink 호출 0) | 같음 | 변조 시 Unlink 호출 0 |
| SEC-UNLINK-04 | 삭제 확정 후 같은 Transaction에서 `used_at` 기록 + 값 NULL (`ck_reauth_grant_used_clear`), 연결 해제는 복호화 값으로 1회 | Integration (`fd`) | 같음 | 사용 후 NULL, 제약 위반 시 `INTERNAL_ERROR` |
| SEC-UNLINK-05 | 확인만 하고 떠난 경우 : 만료 정리 Handler(FixedClock +5분 이후 주기)가 값을 NULL로, 1일 내 행 물리 삭제 (`identity.credential.purge`) | Integration (`fd`, worker Handler 직접 호출) | 같음 | 만료 후 값 0건 |
| SEC-UNLINK-06 | `UNLINK_VALUE_ENCRYPTION_KEY`가 없거나 길이 오류면 기동 실패(Fail Fast), 오류 메시지에 값 없음 | Unit (Settings) | `src/backend/tests/ia/platform/test_settings_validation.py` (CF-01) | CTRL-APP-020, CTRL-SECRET-005 |
| SEC-UNLINK-07 | Web SNS 삭제 E2E : `fake-sns` 본인 확인 → 확정 → `fake-sns`가 받은 연결 해제 요청의 값이 확인 때 발급한 값과 같고, 완료 후 Database에 값 없음 | E2E (`e2e`) | `src/tests/e2e/security/test_web_sns_deletion_unlink.py` (SEC-INT-09) | 요청 1회, 잔존 0 |
| SEC-UNLINK-08 | 위 흐름 전체의 Application Log·Audit·Web 응답·오류 Body에 연결 해제 값·ID Token·Authorization Code 없음 | E2E (`e2e`) | SEC-INT-03 Log 검색 규칙에 Pattern 추가 | 0건 |
| SEC-UNLINK-09 | `APP` Channel 재인증 결과에는 암호화 값이 저장되지 않는다 (`ck_reauth_grant_binding`) | Integration (`fd`) | 같음 | 제약 위반 |

- Key는 Secret 목록 등록 전(OQ-DB-005)이다. sandbox는 Runner가 실행마다 무작위 Key를 만든다 ([test-environment.md](test-environment.md) 2.1). Test Host용 값은 사용자가 `env.test.local`에 넣는다 (OQ-TEST-006).
- 담당 : SEC-UNLINK-01 ~ 06, 09는 기능 21-11(EBR·IA·FD) 개발 TASK 완료 조건, 07·08은 SEC-INT-09.

## 6. 통합 보안 TASK 후보 (기능 TASK에 속하지 않는 검증)

| ID | 이름 | 내용 (TEST-SEC / CTRL) | Suite | 의존 (선행) |
|---|---|---|---|---|
| SEC-INT-01 | Route 전수·운영 기능 부재 검사 | 모든 Route 열거 ↔ 인증 전 허용 목록(api-catalog.md 2절) 대조, 운영 기능 Route 없음 (001, 002, 024, 029 / CTRL-AUTH-001, 021) | `ia` contract | 모든 backend IA TASK |
| SEC-INT-02 | 교차 Account(Cross-Account) E2E | User A·B로 모든 User Resource API 조회·수정·삭제·목록·집계·사진 → 동일 404, 0건 변경, Audit (025, 026, 027 / CTRL-AUTHZ-002, 003, 005, CTRL-APP-003) | `e2e` | 22·23·24·25 기능 FD·IA TASK |
| SEC-INT-03 | Log·Audit 위생 E2E | 대표 Scenario(가입, 로그인 실패, 식사 기록, Account Deletion, Web SNS 삭제) 실행 후 Container Log·Audit·Runner 출력에서 금지 항목 Pattern 0건 (023, 041 / CTRL-LOG-003, 004, CTRL-SECRET-005) | `e2e` | 21·23 기능 TASK, 10-02 |
| SEC-INT-04 | Edge·Container 구성 E2E | `/docs`·`/openapi.json`·임의 경로 404, 6MB·64KB 초과 413, 보안 Header, 위조 `X-Forwarded-For` 무시, Container 안 파일 권한, edge→db 연결 실패 (034, 037, 053 / CTRL-NET-002, 007, 008, 009, CTRL-APP-014, 019) | `e2e` | 10-06, 10-10, 23-01, 테스트 기반(compose.sandbox) |
| SEC-INT-05 | 정적 보안 검사 | Compose `ports`·Network·`read_only`·`cap_drop`·Digest, Dockerfile 비 Root, `verify=False`·문자열 SQL 금지(Ruff `S`), ShellCheck·PSScriptAnalyzer, env 파일 규칙, 저장소 Secret Scan, Keystore 미포함, Table 정의 등급 주석 (031, 033, 039 / CTRL-NET-001, 002, 011, CTRL-SECRET-001, 002, 009, CTRL-SUPPLY-002, 005, CTRL-AUTH-023, CTRL-APP-004, 014, CTRL-DATA-001, CTRL-CLIENT-009) | `static` | 테스트 기반 구축, 개발 환경(도구 설치) |
| SEC-INT-06 | 빌드 결과물 보안 검사 | Release Package·Image Secret 0건·허용 목록·취약점 보고·Release Gate 통과 기록, AAB·IPA Secret·평문 통신 설정·권한 목록 (030, 031, 036, 065 / CTRL-SECRET-003, 004, CTRL-SUPPLY-001, 007, 009, CTRL-CLIENT-004, 005, CTRL-NET-006) | `build_check` | 80-01 Build TASK, 80-05 App Build TASK |
| SEC-INT-07 | 배포 후 보안 점검 (Test Host) | 외부 Port 점검, edge→db·db Outbound 실패, `docker inspect`(비 Root·Capability·read_only), `sshd` 설정, DB 계정 권한, TLS off 예외 조건, Secret 파일 권한, 연결 파일 형식 (032, 034, 035, 036 / CTRL-NET-001 ~ 005, 010, 011, 013, CTRL-AUTH-022, 024, 025, CTRL-SECRET-002, 008, CTRL-DATA-002) | `postdeploy` (`deployed`, env.test) | 첫 배포 TASK (80) |
| SEC-INT-08 | 배포·운영 Script 보안 테스트 | 비대화형 pub 거부, `--dry-run` 출력 Secret 0건, 운영 기록 생성, 변조 Package·같은 버전·Verification Record 없음 거부, 동시 실행 잠금, 목적 인자 없는 데이터 조회 거부 (040, 041 / CTRL-SECRET-005, 011, CTRL-SUPPLY-003, 004, 005, 008, CTRL-AUTHZ-007, 008, CTRL-AUTH-005, CTRL-LOG-005, 006, 008) | `ops` | 테스트 기반 구축 (Script는 이미 있음) |
| SEC-INT-09 | Account Deletion 완전 삭제 E2E | App·Web(Email·SNS) 삭제 후 Account ID 검색 0건(제외 목록 : Deletion Record·Audit·미완료 Cleanup Task), 연결 해제 요청, AS-FEAT-021 SEC-UNLINK-07·08 (061, 070 / CTRL-DATA-005, 006, CTRL-AUTHZ-008) | `e2e` | 21-08, 21-11, 22-02, 23-09, 24-04 |
| SEC-INT-10 | Backup·복원 보안 훈련 (참조) | Key 없이 열기 실패, 복원 후 재삭제·로그인 불가 (058, 062 / CTRL-DATA-007 ~ 009, CTRL-SECRET-010) | 운영 훈련 | 운영 TASK(81)에 포함 — 별도 테스트 TASK를 만들지 않는다 |

## 7. 수치 요약

| 항목 | 값 |
|---|---|
| CTRL | 115 / 115 검증 방법 연결 (자동 105, 운영·수동만 10 : CTRL-NET-012, CTRL-DATA-007, 008, 009, 012, CTRL-SECRET-007, 010, CTRL-CLIENT-008, CTRL-LOG-007, CTRL-SUPPLY-006) |
| CTRL 중 sandbox 자동 검증 포함 | 94 |
| CTRL 중 기능 TASK가 테스트를 소유 | 73 |
| TEST-SEC | 70 / 70 Suite 연결. 완전 자동 60개, 사람 확인·운영 훈련이 필요한 10개 : 011·038·044(자동 + 기기 확인), 029(자동 + 설계 검토), 036(Pub TLS는 사용자 V-09), 058·062(운영 훈련), 063·064·069(기기) |
| AS-FEAT-021 | 9개 검증 (Unit 2, Integration 5, E2E 2) |
| 통합 보안 TASK 후보 | 9개 (SEC-INT-01 ~ 09) + 운영 TASK 참조 1개 |
