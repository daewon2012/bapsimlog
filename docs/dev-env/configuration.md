# 설정 파일과 Secret (개발 환경 관점)

- 작성 : TASK-00000014 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/dev-setup.md` 7.6절
- 입력 : AGENTS.md "실행에 필요한 정보", [secret-controls.md](../architecture/security/secret-controls.md), [docs/deploy/configuration.md](../deploy/configuration.md) 2·4절, [docs/operation/variables.md](../operation/variables.md), [test-environment.md](../test/test-environment.md) 2절, `src/env.example`(Key 이름만 확인)
- 이 문서는 Key 이름·출처만 적는다. 값(특히 Secret)은 적지 않는다. `*.local` 파일은 이 TASK에서 열지 않았다.

## 1. env 파일 구성

| 파일 (`src/`) | 용도 | 형상 관리 | Agent 사용 | 현재 상태 (파일 목록 기준) |
|---|---|---|---|---|
| `env.example` | 모든 env 파일(`*.local` 포함)의 Key와 설명, 값은 비움·가짜 | 포함 | 읽기·수정 | 있음 ([배포 대상]·[Application]·[운영]·[Secret] 영역) |
| `env.sandbox` | Agent 개발 PC 실행·회귀 테스트·dev Local Server | 포함 (Secret 없음) | 사용 | 있음 |
| `env.test` | Test Host 배포 설정 | 포함 (Secret 없음) | 사용 | 있음 |
| `env.stage` | Stage Host 배포 설정 | 포함 (Secret 없음) | **사용 안 함** | 있음 |
| `env.pub` | Pub Host 배포 설정 | 포함 (Secret 없음) | **사용 안 함** | 있음 |
| `env.test.local` | Test Host Secret ([Secret] 영역 Key만) | **제외** | 사용 (값 출력 금지) | 있음 (내용 미확인) |
| `env.pub.local` | Pub Host Secret | **제외** | **사용 안 함** | 있음 (내용 미확인) |
| `env.stage.local` | Stage Host 확정 시 | 제외 | 사용 안 함 | 없음 |
| `src/.dev/dev.secrets.env` | dev Local Server 무작위 비밀번호 (Script 생성) | **제외** | 사용 (생성만, 값 출력 금지) | 없음 → `05010201`이 생성 |
| `src/tests/reports/.run/<run-id>/sandbox.secrets.env` | sandbox Runner 임시 Secret | 제외 | Runner 자동 | 82-01-01·04 |
| `Tools/setup-ssh/.env` | SSH 설정 도구 입력 (주소·계정) | 제외 | **열람 안 함** | 사용자 작성 |

- env.sandbox에는 Secret을 넣지 않고 `env.sandbox.local`도 만들지 않는다. sandbox·dev에 필요한 비밀번호 성격 값은 Script가 무작위로 만들어 Git 제외 파일로 넘긴다 (test-environment.md 2.1).

## 2. 설정 Key 목록 (개발 환경이 추가·사용하는 것)

기존 Key(배포·운영 설계)는 `src/env.example`이 기준이다. 개발 환경 설계가 **추가 제안**하는 Key와 개발 PC가 사용하는 Key만 적는다.

| Key | 파일 | 설명 | 필수 | 값의 출처 | 비고 |
|---|---|---|---|---|---|
| `DEV_DB_PORT` | env.sandbox | dev PostgreSQL 게시 Port (`127.0.0.1`) | Y (dev) | 직접 입력 `15432` | **추가** — local-services.md 2절 |
| `DEV_MAILPIT_SMTP_PORT` | env.sandbox | dev Mailpit SMTP Port | Y (dev) | 직접 입력 `11025` | **추가** |
| `DEV_MAILPIT_UI_PORT` | env.sandbox | dev Mailpit UI·API Port | Y (dev) | 직접 입력 `18025` | **추가** |
| `DB_NAME`, `DB_USER`, `DB_MIGRATION_USER` | env.sandbox (기존) | dev·sandbox Database·계정 이름 | Y | 직접 입력 | WA-74 |
| `EDGE_HTTP_PORT`, `EDGE_HTTPS_PORT`, `EDGE_*_BIND` | env.sandbox (기존) | sandbox edge 게시 | Y | 직접 입력 | 8080 / 8443, `127.0.0.1` |
| `APP_ENV`, `PUBLIC_BASE_URL` | env.sandbox·env.test (기존) | 실행 환경, 공개 주소 (Mobile `--dart-define` 공개 값) | Y | 직접 입력 | Emulator는 `adb reverse`로 같은 값 사용 |
| `AI_PROVIDER` 등 test-environment.md 2.2절 Key | env.sandbox | Fake AI·fake-sns·Mailpit 연결 | Y | 직접 입력 | 공통 기능 10-01이 Key 이름 확정 |
| `SNS_GOOGLE_CLIENT_IDS`, `SNS_APPLE_SERVICE_ID`, `SNS_KAKAO_APP_KEY_PUBLIC` (이름은 10-01 확정) | env.test·env.pub | Mobile Build `--dart-define`과 Server `aud` 검증에 쓰는 **공개** 값 | Y (test 배포·App Build 전) | **사용자** : Google Cloud Console·Apple Developer·Kakao Developers에서 발급 | setup-tasks.md `05050101` |
| `DEPLOY_HOST` | env.test (기존) | Test Host SSH 별칭 | Y (배포 TASK 전) | 사용자 (`Tools/setup-ssh` `ssh_name`) | 값은 별칭만 |
| `OPS_BACKUP_RECIPIENT_FILE` | env.test (기존) | age 공개 Key 파일 | Y (운영 TASK 전) | 사용자 Key 생성 후 `src/config/backup-recipient.test.pub` | backup-restore.md 3.2 |
| [Secret] 영역 (`DB_PASSWORD`, `DB_MIGRATION_PASSWORD`, `SESSION_HASH_KEY`, `LINK_HASH_KEY`, `AI_API_KEY`, `SMTP_PASSWORD`, `SNS_KAKAO_ADMIN_KEY`, `SNS_GOOGLE_SERVER_CREDENTIAL`, `SNS_APPLE_PRIVATE_KEY_FILE`, `SESSION_HASH_KEY_PREVIOUS`, `DB_OPS_READONLY_PASSWORD`, `SSH_PASSWORD`) | env.test.local / env.pub.local | 환경별 Secret | 필수 4개 (`SECRETS_REQUIRED`) | 무작위 생성 값(Hash Key·DB) / **사용자** 외부 서비스 발급(AI·SMTP·SNS) | 환경 간 재사용 금지 (Hash 비교 검사) |

- 추가 Key 3개는 `05010201`에서 `env.example`([Application] 영역 설명 "sandbox 전용")과 `env.sandbox`에 함께 넣는다. 배포 Script는 env.sandbox를 거부하므로 배포에 영향이 없다. Host `.env`에 들어가지 않도록 env.test·env.stage·env.pub에는 넣지 않는다 (Key 검사 Script의 "sandbox 전용" 목록).
- Mobile sandbox 실행용 `--dart-define-from-file` JSON은 `dev.ps1`이 env.sandbox의 공개 Key(`APP_ENV`, `PUBLIC_BASE_URL`)로 `src/.dev/mobile-sandbox.json`에 생성한다 (Git 제외).

## 3. Secret 관리 (개발 PC)

| 대상 | 보관 위치 | 규칙 | 근거 |
|---|---|---|---|
| Test·Pub Server Secret | `src/env.test.local`, `src/env.pub.local` | 사용자가 값을 넣는다. 무작위 값(DB·Hash Key)은 `pwsh -c "[Convert]::ToBase64String([Security.Cryptography.RandomNumberGenerator]::GetBytes(32))"`처럼 화면 출력 없이 파일로 쓰는 방법을 사용자에게 안내. 저장소 밖 Offline 암호화 Backup | SEC-SECRET-002 ⑤ |
| SSH Key | `src/config/*.key` (Git 제외) | `make-ssh.ps1`이 생성·ACL 제한 | WA-72 |
| Android Upload Key | 저장소 밖 보호 경로 + `src/mobile/android/key.properties`(Git 제외) | 사용자 생성, Offline Backup | SEC-SECRET-010 |
| Apple 서명·Sign in with Apple Key(.p8) | 사용자 Mac Keychain / 저장소 밖 → `env.test.local`의 `SNS_APPLE_PRIVATE_KEY_FILE`이 가리키는 경로 | `*.p8` Git 제외 | SI-06, SI-15, 16 |
| Backup 개인 Key (`*.agekey`) | Offline 매체만 | 개발 PC Disk에 상시 두지 않음 | SEC-SECRET-011 |
| dev·sandbox 임시 비밀번호 | `src/.dev/`, `src/tests/reports/.run/` | Script 생성, 출력 금지 | test-environment.md 2.1 |

- Agent는 Secret 값을 화면·Log·문서·TASK 보고서에 쓰지 않는다. 존재 확인은 Key 이름과 "값 있음/없음"으로만 한다.
- 개발 PC 보호 : BitLocker, 화면 잠금, OS 업데이트 (Should, CTRL-SUPPLY-006) — 사용자 확인 항목.

## 4. 형상 관리 제외 대상

| 대상 | `.gitignore` 상태 | 조치 |
|---|---|---|
| `src/env.*.local` | 있음 (루트) | - |
| `src/config/*.key*`, `ssh_config.backup-*`, `Tools/setup-ssh/.env` | 있음 | - |
| `src/.build/`, `src/dist/` | 있음 | - |
| `*.p8`, `*.jks`, `*.keystore`, `key.properties`, `*.agekey`, `src/.ops-log/` | 있음 | - |
| `src/.dev/` (dev Local Server 비밀번호·Meal Photo·Mobile define) | **없음** | `05010201`에서 추가 |
| `.venv/`, `src/backend/.venv/`, `.dart_tool/`, `src/mobile/build/`, `src/mobile/.flutter-plugins*`, `src/mobile/android/local.properties`, `src/mobile/android/.gradle/`, `src/mobile/ios/Pods/` | **없음** (repository-architecture.md 7절 요구) | `01030101`에서 추가 |
| `src/tests/reports/`, `src/backend/.coverage*`, `src/mobile/coverage/` | 없음 | 82-01-01 (tooling.md 4절) |
| `secrets/` | 없음 (secret-controls.md 3절 요구) | `01030101`에서 추가 |

## 5. 설정 검증 Script

`Tools/dev-env/check-env-keys.ps1` (PowerShell 7) — 작성 : `01040101`.

| 항목 | 정의 |
|---|---|
| 입력 | `src/env.example`의 영역별 Key 목록 (주석 처리된 [Secret] Key 포함) |
| 검사 | ① env.sandbox : [Application] Key 전부 + sandbox 전용 Key 존재, [배포 대상]·[Secret] Key 없음 ② env.test(·stage·pub) : [배포 대상]·[Application]·[운영] Key 존재, [Secret] Key 없음, sandbox 전용 Key 없음 ③ `*.local` : [Secret] 영역 Key만 존재, `SECRETS_REQUIRED` 4개 값 있음 ④ `*.local`이 `git check-ignore`로 제외되는지 |
| 대상 선택 | 기본 = Agent 범위(`env.sandbox`, `env.test`, `env.test.local`). `-IncludeUserEnv` = `env.stage`, `env.pub`, `env.pub.local` (**사용자가 실행**) |
| 출력 | `파일 \| Key \| OK/MISSING/FORBIDDEN/EMPTY` — 값은 절대 출력하지 않는다 |
| 종료 코드 | 0 통과 / 1 위반 있음 / 5 Agent가 사용자 범위 파일을 지정 |
