# 배포 설계 완료 (TASK-00000011)
- 작성 : 2026-12-12 / 지침서 : `.ai/templates/templates/app/docs/deploy.md` / 결과 위치 : `docs/deploy/`, `src/deploy/`, `src/env.*`, `src/.dockerignore`, `.gitignore`
- 실제 Host 배포 : 하지 않음. 실제 설치 검증은 TASK-00000015가 생성하는 배포 TASK(Major 80)에서 `env.test`로 수행한다.
- 이 보고서는 작업 Agent가 반환한 내용을 그대로 저장한 것이다 (Agent의 report 파일 쓰기가 막혀 상위 작업자가 저장).

## 결과 요약
| 항목 | 결과 |
|---|---|
| 설계 문서 | `docs/deploy/` 15개 : README, variables, environment, artifacts, configuration, first-time-setup, release-runbook, rollback-runbook, verification, stability-test, client-distribution, troubleshooting, checklist, scripts, open-questions |
| Runbook | 최초 준비(Step 0~11), 정기 배포(Step 0~11 + 릴리즈 순서 + `--config-only`), 되돌리기(Step 0~5 + 최초 배포 실패 + R-설정 + 되돌릴 수 없는 경우). 모든 Step에 실행 위치·목적·명령·예상 결과·확인 방법·실패 시 |
| 다이어그램 | README : 배포 흐름, 배포 구성, 되돌리기 흐름, 릴리즈 순서 (mermaid) |
| 배포 Script | `src/deploy/` : build-package.ps1, preflight.sh, transfer.sh, release.sh, rollback.sh, verify.sh, status.sh, cleanup.sh, lib/common.sh, remote/host-deploy.sh, deploy.conf, compose.yaml, compose.migrate.yaml, edge/*, vuln-waivers, mobile/build-android.ps1, mobile/build-ios.sh |
| env 파일 | env.example [배포 대상] HOST_SSH_PORT, [Application] APP_ENV, PUBLIC_BASE_URL, EDGE_TLS_MODE, EDGE_SITE_ADDRESS, EDGE_HTTP_PORT, EDGE_HTTPS_PORT, EDGE_HTTP_BIND, EDGE_HTTPS_BIND, FRONT_SUBNET, API_WORKERS, DB_NAME, DB_USER, DB_MIGRATION_USER, [Secret] 설명 키 추가. env.test·stage·pub·sandbox에 비 Secret 값. `env.*.local` 미열람·미변경 |
| Git 제외 | `.gitignore`에 src/.build/, src/dist/, *.p8, *.jks, *.keystore, key.properties. `src/.dockerignore`(허용 목록) |

## 배포 흐름
1. `build-package.ps1 -Release $release -Env env.test,env.pub` : 사전 확인 → Platform 수집(test = pub) → 회귀 테스트 → uv build → docker build → 외부 Image Digest Pull → Trivy → docker save + images.list + VERSION → compose config·caddy validate → Secret 파일 검사 → tar.gz + sha256sums.txt
2. `release.sh --env <env> <ver>` : 대상 출력·(pub·stage) 환경 이름 확인 → 패키지 SHA-256 → (pub·stage) Test Host Verification Record 대조 → Secret 필수 Key·환경 간 Hash 비교 → Host check → 잠금 → scp → Host sha256sum·docker load·Platform·Image ID → .env·Secret 파일 ssh 표준 입력 → 확인 지점 → activate → Health 대기 → verify → commit·cleanup. 실패 시 자동 Rollback(종료 코드 4)
3. `verify.sh --env env.test <ver> --record` : Test Host `verified/<ver>` + `src/dist/<ver>/verification-test.txt`
4. Compose v1/v2 : `docker compose` 우선, 없으면 `docker-compose`, 항상 `-p bapsimlog -f compose.yaml`. migrate는 별도 파일

## 되돌리기 방식
- release.sh 실패 시 자동 : `.env.prev`·`secrets/*.prev` 복원 + 직전 버전으로 `up -d`
- 배포 후 : `rollback.sh --env <env>` → previous-version·보관·RollbackCompatible 확인 → 확인 지점 → 교체 → Health → verify → 기록
- 설정만 : `rollback.sh --env <env> --config`
- Database는 되돌리지 않는다. 비호환 Release는 `-RollbackIncompatible` → `ROLLBACK_INCOMPATIBLE` 중단 후 Fix Forward / Backup 복구

## 검증 결과 (가짜 env·Secret·패키지 Fixture, `DIST_ROOT`로 위치 변경. 실제 Host·Secret 미사용)
| Script | 문법 검사 | --help | --dry-run |
|---|---|---|---|
| build-package.ps1 | Parser 0, PSScriptAnalyzer 0 (PSAvoidUsingWriteHost 제외) | 0 | 0 (도구·Digest·Dockerfile·Commit 부재 WARN) |
| mobile/build-android.ps1 | Parser 0, PSScriptAnalyzer 0 | 0 | 0 |
| release.sh | bash -n 통과 | 0 | test 0, pub(--yes --confirm-env pub) 0, --config-only 0, 패키지 없음 WARN 후 0 |
| rollback.sh | 통과 | 0 | 0 (--config 포함) |
| verify.sh | 통과 | 0 | --record --manual-smoke-ok 0 |
| preflight.sh / transfer.sh / status.sh | 통과 | 0 | 0 (--init 포함) |
| cleanup.sh | 통과 | 0 | Host 0, --local 0 |
| remote/host-deploy.sh | 통과 | 0 | 임시 디렉터리 단위 동작 확인 |
| mobile/build-ios.sh | 통과 | 0 | 0 |
| lib/common.sh | 통과 | - | - |
| ShellCheck | 미설치로 미실행 (Q-73) | | |

거부 사례 : --env 생략 5 / env.sandbox 5 / 실제 env.test(DEPLOY_HOST 빈 값) 5 / *.local 지정 5 / 버전 `1.0` 9 / pub --yes만 5 / pub 비대화형 5 / test·pub 같은 LINK_HASH_KEY 1(값 미출력) / verify --record on pub 5 / 알 수 없는 옵션 9.
host-deploy.sh : init 0, 두 번째 lock 7(DEPLOYMENT_IN_PROGRESS), receive-check 0 / 손상 후 2(PACKAGE_INTEGRITY_MISMATCH), put-env·put-secret 0, rollback-check 이전 없음 7 / 있음 0 / RollbackCompatible=no 7, record-verified 0, get-verified 없는 버전 7.
Compose : docker compose v2 `-f compose.yaml -f compose.migrate.yaml config --quiet` 통과(가짜 .env). Host v1·caddy validate는 배포 TASK에서 수행.

## 사용자가 채울 값
| 파일 | Key |
|---|---|
| src/env.test, env.stage, env.pub | DEPLOY_HOST(SSH 별칭), PUBLIC_BASE_URL |
| src/env.pub | EDGE_SITE_ADDRESS |
| src/env.<환경>.local | DB_PASSWORD, DB_MIGRATION_PASSWORD, SESSION_HASH_KEY, LINK_HASH_KEY + 외부 서비스 Key (first-time-setup Step 6) |
| src/deploy/deploy.conf | EDGE_IMAGE_DIGEST, DB_IMAGE_DIGEST |
| 방화벽 명령 | <INTERNAL_CIDR>, <OPERATOR_CIDR>, <SSH_PORT> (실행 시에만 입력) |

## Assumptions
- 개발 PC Script는 Git Bash(build-package·Android만 PowerShell 7), Windows OpenSSH, Key 인증만(BatchMode=yes)
- DEPLOY_DIR=/opt/bapsimlog, UID api·worker 10001 / edge 10002, data는 Bind Mount
- edge 비 Root 8080/8443 + Host 80/443, HTTP는 /web/*·/.well-known/*만 308
- Host는 Tag 참조 + Image ID 대조, Digest 고정은 Build 시점
- Apple Key는 Base64 환경 변수 (OQ-DEPLOY-011)
- DB 계정 bapsimlog_app / bapsimlog_migrator 잠정 (OQ-DEPLOY-005) — TASK-00000010은 app_rw / migration_owner / ops_readonly로 설계함. 운영 설계·개발 TASK에서 이름 통일 필요
- Smoke는 src/tests/smoke/deploy-smoke.sh 인터페이스만 정의 (TASK-00000013)
- build-package dry-run 1회에서 실제 src/env.pub [배포 대상] 영역(빈 값)만 읽음. *.local 미열람

## Open Questions
- 사용자 : Q-70 ~ Q-73 (open-request.md)
- 다른 TASK : OQ-DEPLOY-002, 004, 005, 010, 012, 013, 014

## TASK-00000015 입력 (배포 TASK 후보)
1. Digest 기록 + Dockerfile 확인 → 첫 build-package.ps1 (artifacts.md)
2. Test Host 최초 준비 (first-time-setup.md)
3. Test Host 최초 배포·Verification Record, Compose v1·Caddy 확인 (release-runbook.md, verification.md)
4. Test Host 되돌리기 훈련 (rollback-runbook.md 2·4절)
5. Android 내부 테스트 배포, iOS 절차 안내 (client-distribution.md)
- Pub·Stage 배포는 사용자 수행 항목

## 완료 조건 (지침서 16절)
- [x] Deliverables 문서 모두 작성 / [x] Runbook 단계별 위치·명령·예상 결과·확인·실패 조치 / [x] 변수 정의, 실제 주소·Secret 없음 / [x] 최초 준비·정기 배포·되돌리기 Runbook / [x] 확인 항목·판정 기준 / [x] 릴리즈 순서·같은 패키지 규칙 / [x] build-package가 tar.gz·sha256sums 생성(설계·dry-run) / [x] 장기 안정성 테스트 / [x] Script 문법·--help·--dry-run (ShellCheck 제외) / [x] Image Tag·보관 정책 / [x] --env 선택 규칙 / [x] 보안 통제 반영 / [x] DB Migration 관계 / [x] 미결 사항 기록
- TASK 완료 조건 1·2 충족

## 하지 않은 것
- 실제 Host 배포, caddy validate·Host Compose v1 검증, ShellCheck 실행
- compose.sandbox.yaml, src/backend/Dockerfile, Smoke Script, DB 초기화 Script (다른 TASK)
- secret-controls.md SI-06 문구 갱신 (OQ-DEPLOY-011)
