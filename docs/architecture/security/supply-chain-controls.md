# 10단계 : 공급망 통제 (의존성·빌드·배포)

- 작성 : TASK-00000009 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/architecture-security.md` 15.1절
- 참조 (재정의하지 않음) : Dependency·Build·Release 정책은 [security-policy.md](../../security/security-policy.md) 19절 (SEC-OPS-001 ~ 007), Security Testing 정책은 [security-traceability.md](../../security/security-traceability.md) 4절 (SEC-TEST-001 ~ 005), 배포 방식은 [deployment-architecture.md](../deployment-architecture.md) 4절 (ADR-014, ADR-018)
- 다이어그램 : [diagrams/09-supply-chain.mmd](diagrams/09-supply-chain.mmd)
- 검사 도구 중 Technology Stack에 없는 것은 **ADR 후보**로 [open-questions.md](open-questions.md) OQ-SECARCH-004에 기록했다. 도구 설치·버전 확정은 개발 환경 설계(TASK-00000014), Script 반영은 배포 설계(TASK-00000011)에서 한다.

## 1. 의존성 관리와 취약점 점검

| 대상 | 고정 방식 | 점검 도구 (후보) | 실행 시점 | 차단 기준 | CTRL |
|---|---|---|---|---|---|
| backend Python Package | `pyproject.toml` + `uv.lock` (Hash 포함), 설치는 `uv sync --locked` | pip-audit (PyPA, OSV DB) | 개발 : 의존성 변경 시 / 빌드 : `build-package.ps1` 매 Release | High·Critical 취약점 = 빌드 중단. 예외는 사유·만료일을 `src/deploy/vuln-waivers` 파일에 기록 | CTRL-SUPPLY-001 |
| mobile Flutter Package | `pubspec.yaml` + `pubspec.lock` | osv-scanner (`pubspec.lock` 지원) | 같음 + App 빌드 전 | 같음 | CTRL-SUPPLY-001 |
| Container Image (`bapsimlog-backend`, `caddy`, `postgres`) | Tag + **Digest** 고정 (`image@sha256:...`) | Trivy (Image Scan) | `build-package.ps1`이 `docker save` 전에 | OS·Library High·Critical 중 수정판 있는 것 = 빌드 중단 | CTRL-SUPPLY-001, 002 |
| 새 Dependency 추가 | 유지 관리 상태(최근 Release·Issue 응답), 출처(공식 Registry), License 확인 후 추가. Major 변경은 새 ADR | 검토 (개발 TASK 계획) | 추가 시 | - | CTRL-SUPPLY-001 |
| 지원 종료 Runtime | Python 3.14, Postgres 18, Flutter 3.32 지원 기간 확인 | 운영 점검 | 분기 1회 | 지원 종료 6개월 전 갱신 계획 | CTRL-SUPPLY-002 |

## 2. Container Base Image와 갱신 주기

| Image | 기준 | 갱신 주기 | CTRL |
|---|---|---|---|
| `python:3.14.11-slim-trixie` (backend Base) | 공식 Docker Hub Image, Digest 고정, Multi-stage Build(Build 도구는 최종 Image에 없음), 최종 Image는 비 Root 사용자 | 월 1회 Patch 갱신 + 심각 취약점 공지 시 즉시 | CTRL-SUPPLY-002 |
| `caddy:2.11.9-alpine` | 공식 Image, Digest 고정 | 같음 | CTRL-SUPPLY-002 |
| `postgres:18.7-trixie` | 공식 Image, Digest 고정 (Minor 갱신은 회귀 테스트 + Test Host 확인 후) | 같음 | CTRL-SUPPLY-002 |
| `axllent/mailpit` (sandbox 전용) | 배포 Package에 포함하지 않음 | 필요 시 | - |

- 갱신은 회귀 테스트 통과 후 반영한다 (technology-stack.md 5절). Digest 기록 위치는 배포 설계에서 정한다.

## 3. 빌드 결과물 무결성

| 단계 | 통제 | 실패 시 | CTRL |
|---|---|---|---|
| 1. 빌드 전 | 작업 트리 Clean 확인(Commit 안 된 변경 없음), 회귀 테스트(보안 Negative Test 포함, `security` Marker) 통과, Secret Scan(저장소) 0건 | 중단 | CTRL-SUPPLY-007, CTRL-SECRET-003 |
| 2. Image Build | 개발 PC에서만 (Host Build 금지, TC-06). Dockerfile에 Secret 없음, `.dockerignore` | 중단 | CTRL-SUPPLY-003 |
| 3. Image 검사 | Trivy 취약점 + `docker save` 결과 Secret Scan | 중단 | CTRL-SUPPLY-001, CTRL-SECRET-003 |
| 4. Package 생성 | 파일 허용 목록으로 구성(`env.*.local` 제외), `VERSION`, `sha256sums.txt`(모든 파일), 같은 버전 재생성 거부(`RELEASE_VERSION_ALREADY_EXISTS`) | 중단 | CTRL-SUPPLY-003 |
| 5. 전달 | scp → Host `releases/` | - | CTRL-SUPPLY-005 |
| 6. 설치 전 확인 | Host에서 `sha256sum -c` (불일치 → `PACKAGE_INTEGRITY_MISMATCH`), Pub·Stage는 같은 Package Hash의 Test Host Verification Record 필요 (`VERIFICATION_RECORD_REQUIRED`) | 중단 | CTRL-SUPPLY-003, 004 |
| 7. 기록 | 배포 결과·Package Hash·대상 환경을 운영 기록(AUDIT-OPS-001)에 | - | CTRL-LOG-005 |

- 서명 방식(GPG·cosign 등 Package 서명)은 도입하지 않는다 : 빌드·배포 주체가 같은 Operator이고 전달 경로가 SSH로 인증되므로 SHA-256 무결성 + SSH 경로 인증으로 충분하다 (SEC-OPS-004 ③ "무결성 값"). CI/CD 도입이나 빌드 주체 분리 시 재검토.

## 4. 배포 경로 접근 통제

| 항목 | 구현 | CTRL |
|---|---|---|
| 배포 계정 | Host마다 Operator 개인 계정 (공용 계정 금지). `{DEPLOY_DIR}` 소유자 = 해당 계정, Docker 그룹 = Operator만 | CTRL-SUPPLY-005, CTRL-NET-012 |
| 접속 인증 | Pub : SSH Key 인증 (Key는 개발 PC 보호 경로, Passphrase + ssh-agent). Test·Stage : Key 권장, 비밀번호 방식이면 `env.<환경>.local`에서만 읽고 명령 인자·출력에 노출하지 않음 | CTRL-AUTH-025, CTRL-SECRET-005 |
| Host Key 확인 | 첫 접속 Host Key Fingerprint를 Operator가 확인해 `known_hosts`에 고정, 이후 `StrictHostKeyChecking=yes` (중간자 방지) | CTRL-SUPPLY-005 |
| 접속 출처 | Pub은 허용 출처만 (CTRL-NET-004) | CTRL-NET-004 |
| 동시 배포 방지 | Host 잠금 파일 (`DEPLOYMENT_IN_PROGRESS`) | CTRL-SUPPLY-005 |
| 환경 선택 확인 | `--env env.pub`·`env.stage`는 대화형 확인 또는 `--confirm-env` 필요 (Agent 실수 방지) | CTRL-SECRET-011 |
| Script 품질 | 인자는 배열로 전달(문자열 결합 금지), PowerShell : PSScriptAnalyzer, Bash : ShellCheck (도구 OQ-SECARCH-004), `--dry-run`·오류 출력에 Secret 없음 | CTRL-APP-004, CTRL-SECRET-005 |

## 5. Source 저장소와 개발 환경

| 항목 | 구현 | CTRL |
|---|---|---|
| 저장소 접근 | Operator만. 원격 저장소를 쓰면 개인 계정 + 2단계 인증 (Should), Branch 보호는 선택 | CTRL-SUPPLY-006 |
| CI/CD | 현재 없음 (TC-06). 도입 시 Pub Credential은 일반 Build Job에서 쓸 수 없게 분리된 Environment Secret으로 | CTRL-SUPPLY-006 |
| 개발 PC | OS 업데이트, Disk 암호화(BitLocker), 화면 잠금 (Should, SEC-OPS-005 ④) — `env.*.local`·서명 Key가 있으므로 | CTRL-SUPPLY-006 |
| 기본·공용 계정 금지 | Database 초기 계정 비밀번호는 `env.<환경>.local` 값으로만 (Image 기본값 금지), 릴리즈 App에 테스트 계정·우회 로그인 없음(Compile 시 제외 확인), Test 계정은 `env.test.local`만 | CTRL-SUPPLY-009 |

## 6. 운영 설정 변경 관리 (SEC-OPS-001, 007)

| 항목 | 구현 | CTRL |
|---|---|---|
| 환경 차이 | env 파일로만 (같은 Release Package, NFR-DEPLOY-004) | CTRL-SUPPLY-008 |
| 보안 설정 변경 | Recognition Limit, AI Cap, 최소 App 버전, Rate Limit 값은 `env.<환경>` 변경 → 배포 Script `--config-only` 재기동으로만. Database 직접 수정 금지(설정은 Database에 없음) | CTRL-SUPPLY-008 |
| 변경 기록 | 배포 Script가 이전·새 `env.<환경>`의 **설정 Key 단위 차이**(Secret 제외)를 AUDIT-OPS-002로 기록 | CTRL-SUPPLY-008, CTRL-LOG-005 |
| 기동 검증 | 보안 설정 값 범위·Pub 금지 조합 검사 실패 시 기동 안 함 (CTRL-APP-020) | CTRL-APP-020 |

## 7. App 결과물 (S1 App)

| 단계 | 통제 | CTRL |
|---|---|---|
| 빌드 | `flutter build` 릴리즈 + 난독화(Should), `--dart-define` 공개 값만 | CTRL-CLIENT-004, CTRL-SECRET-004 |
| 결과물 검사 (SEC-TEST-004) | ① AAB·IPA 압축 해제 후 Secret 문자열 Scan ② Android Manifest·Network Security Config에서 평문 허용·권한 목록 확인 ③ iOS `Info.plist` ATS 예외·권한 문구 확인 — 빌드 Script 단계로 자동화 | CTRL-CLIENT-004, 005, CTRL-SECRET-004 |
| 배포 | Play 내부 테스트 트랙 / TestFlight, 서명 Key 보호 (CTRL-SECRET-009) | CTRL-SECRET-009 |
