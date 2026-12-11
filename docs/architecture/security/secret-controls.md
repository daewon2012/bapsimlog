# 6단계 : Secret 통제

- 작성 : TASK-00000009 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/architecture-security.md` 11절
- 참조 (재정의하지 않음) : Secret 유형·Inventory(SI-01 ~ 16)·저장·교체·Logging 정책은 [secrets-management.md](../../security/secrets-management.md) (SEC-SECRET-001 ~ 011), env 파일 규칙은 `AGENTS.md` "실행에 필요한 정보"
- 이 문서에는 Secret **값**, Host 주소, 계정 이름을 쓰지 않는다.

## 1. env 파일과 Secret 저장소의 관계

| 파일 (`src/`) | 내용 | Git | 사용 주체 | Secret |
|---|---|---|---|---|
| `env.example` | 모든 env 파일의 Key와 설명, 값은 비움·가짜 예시 | 포함 | 모두 | 없음 |
| `env.sandbox` | Agent 회귀 테스트 설정 + **가짜 Secret 값**(Mock·Fake 전용, 실제 서비스에 통하지 않는 값) | 포함 | Agent 전용 | 실제 Secret 없음 |
| `env.test` / `env.stage` / `env.pub` | 환경별 설정값 (Domain, Port, 한도 등) | 포함 | 사용자·배포 Script | 없음 |
| `env.test.local` / `env.pub.local` (Stage 확정 시 `env.stage.local`) | 해당 환경 Secret만 | **제외** (`.gitignore` : `env.*.local`) | Operator, Agent는 `env.test.local`만 | 있음 |

- Secret 저장소 제품(Vault, Cloud Secret Manager)은 도입하지 않는다 : 1인 운영·단일 Host (ADR-014). 개발 PC의 `env.<환경>.local`이 원본이고 Operator가 저장소 밖 Backup을 유지한다 (SEC-SECRET-002 ⑤).

```mermaid
flowchart TB
    subgraph DEV[개발 PC - Z-MGMT]
        LOC[env.test.local / env.pub.local<br/>Git 제외]
        CFG[env.test / env.pub<br/>설정값]
    end
    subgraph HOST[Test / Pub Host]
        SF[DEPLOY_DIR/secrets/<br/>서비스별 Secret 파일 600]
        ENVF[DEPLOY_DIR/.env<br/>설정값]
        subgraph CT[Container]
            api[api · worker]
            db[(db)]
            mig[migrate]
            edge[edge]
        end
    end
    LOC -->|배포 Script SSH 기록<br/>CTRL-SECRET-002| SF
    CFG -->|배포 Script| ENVF
    SF -->|env_file api.secrets.env| api
    SF -->|env_file db.secrets.env| db
    SF -->|env_file migrate.secrets.env| mig
    ENVF --> api
    ENVF --> edge
```

## 2. Secret별 저장·주입·교체

| Secret (SI) | sandbox 저장 / 주입 | test 저장 / 주입 | stage 저장 / 주입 | pub 저장 / 주입 | 주입 대상 Container | 교체 방식 | 근거 정책 |
|---|---|---|---|---|---|---|---|
| SI-01 Database Application 계정 비밀번호 | `env.sandbox` 가짜 값 → Local Compose | `env.test.local` → `api.secrets.env` | `env.stage.local` → 같음 | `env.pub.local` → 같음 | `api`, `worker` | 수동 : 새 값으로 계정 변경 Script → 재기동 | SEC-SECRET-002, 003, 006 |
| SI-02 Database Migration(관리) 계정 비밀번호 | 가짜 값 | `env.test.local` → `migrate.secrets.env`, `db.secrets.env`(초기화) | 같음 | 같음 | `migrate`, `db`(최초 초기화만) | 수동, 재기동 | SEC-AUTHN-018, SEC-OPS-002 |
| SI-03 AI API Key | 미사용 (`AI_PROVIDER=fake`) — 필요 시 Test 전용 Key를 `env.test.local`에만 | `env.test.local` (Test 전용 Key) | `env.stage.local` | `env.pub.local` | `api` (`worker`는 AI 호출 없음 → 주입 안 함) | 수동, 재기동. 제공자 Console에서 사용량 상한 설정 | SEC-AUTHN-019 ③, SEC-SECRET-006 |
| SI-04 SMTP 발송 Credential | Mailpit (Credential 없음) | `env.test.local` | `env.stage.local` | `env.pub.local` | `api` | 수동, 재기동 | SEC-SECRET-006 |
| SI-05 Kakao Admin Key | 가짜 값 (Fake Unlink Gateway) | `env.test.local` (Test App) | `env.stage.local` | `env.pub.local` | `api`, `worker` | 수동, 재기동 | SEC-PRIV-007 |
| SI-06 Apple Sign in with Apple Key (.p8) | 미사용 | Key 파일 → Host `secrets/apple-signin.p8` (600) Read-only File Mount, 경로는 설정값 | 같음 | 같음 | `api`, `worker` | Apple 정책 재발급, 재기동 | SEC-SECRET-002 |
| SI-07 Google Server Credential (필요 시) | 미사용 | `env.test.local` | `env.stage.local` | `env.pub.local` | `api`, `worker` | 수동 | SEC-PRIV-007 |
| SI-08 `SESSION_HASH_KEY` (+ `_PREVIOUS`) | 고정 가짜 값 | `env.test.local` | `env.stage.local` | `env.pub.local` | `api`, `worker` | 이전 Key 병행 무중단 교체 / 유출 시 즉시 교체 (전체 재로그인) | SEC-SECRET-006 ②, 007 ② |
| SI-09 `LINK_HASH_KEY` | 고정 가짜 값 | `env.test.local` | `env.stage.local` | `env.pub.local` | `api`, `worker` | 교체 시 진행 중 Link 무효 허용 | SEC-SECRET-006 ② |
| SI-10 TLS Private Key | 없음 (TLS off) | 없음 (`EDGE_TLS_MODE=off`) 또는 Caddy 내부 CA(`internal`) | 같음 | Caddy ACME 자동 발급 → `edge-data` | `edge` | 자동 갱신 | SEC-SECRET-009 |
| SI-11 Backup 개인 Key | 없음 | Host에는 **공개 Key만** (`secrets/backup-recipient.pub`), 개인 Key는 Operator Offline | 같음 | 같음 | 운영 Backup Script | 연 1회 새 Key 쌍 | SEC-SECRET-011 |
| SI-12 Backup 저장소 Credential | 없음 | `env.test.local` (위치 확정 시) | `env.stage.local` | `env.pub.local` | 운영 Backup Script (Container 주입 없음) | 수동 | SEC-BACKUP-002 |
| SI-13 Host 접속 Credential | 없음 | `env.test.local`(비밀번호 방식일 때) 또는 개발 PC SSH Key 보호 경로 | `env.stage.local` / Key | 개발 PC SSH Key (Pub은 Key 인증 기본, CTRL-AUTH-025) | 배포·운영 Script (개발 PC) | Operator 변경·유출 의심 시 | SEC-AUTHN-017 |
| SI-14 ~ 16 App 서명·Store 배포 Credential | 없음 | 해당 없음 (App 빌드 환경) | - | - | 개발 PC / macOS 빌드 환경 | Platform 절차 | SEC-SECRET-010 |
| (제안) SI-17 운영 조회 Database 계정 비밀번호 | 가짜 값 | `env.test.local` | `env.stage.local` | `env.pub.local` | 운영 Script만 (Container 주입 없음) | 수동 | SEC-AUTHZ-007 (OQ-SECARCH-010) |

- Secret 주입 방식 결정 (security-overview.md 3절이 넘긴 항목) : **Compose `env_file`(환경 변수) 방식을 유지**하고, 파일 형태 Secret(SI-06 Key 파일, SI-11 공개 Key)만 Read-only Bind Mount로 준다. Compose `secrets`(파일 Mount) 전환은 하지 않는다 — Host Compose v1(1.29.2) 호환 규칙(deployment-architecture.md 4.1절)과 단순성. 환경 변수 노출 위험은 다음으로 줄인다 : ① `docker inspect`·`docker exec` 권한 = Docker 그룹 = Operator만 (CTRL-NET-012) ② 오류·Health·Log에 환경 변수 미출력 (CTRL-SECRET-005) ③ Container별 필요한 Secret만 (CTRL-SECRET-002).
- 환경 분리 (SEC-SECRET-003) : test ≠ stage ≠ pub 값. 외부 서비스 Key는 제공자가 허용하면 환경별로 따로 발급한다. 배포 Script는 `env.test.local`과 `env.pub.local`에 같은 값이 있는지 **값을 출력하지 않고 Hash 비교**로 검사해 같으면 중단한다 (TEST-SEC-039).

## 3. 유출 방지 구현

| 위치 | 통제 | CTRL |
|---|---|---|
| Git 저장소 | `.gitignore`에 `env.*.local`, `*.p8`, `*.jks`, `*.keystore`, `key.properties`, `secrets/`. Secret Scan을 회귀 테스트 전 단계에 실행 (도구 OQ-SECARCH-004) | CTRL-SECRET-001, 003 |
| Docker Image | Dockerfile에 Secret `ARG`·`ENV`·`COPY` 금지, `.dockerignore`에 `env.*`·`secrets/`, Build 후 `docker save` 결과를 Secret Scan | CTRL-SECRET-003 |
| Release Package | `build-package.ps1`이 `env.*.local`을 넣지 않음(허용 목록 방식으로 파일 선택), 생성 후 Secret Scan | CTRL-SECRET-003 |
| S1 App 결과물 | `--dart-define`은 공개 값만(API 주소, 환경 이름, SNS Client ID). 빌드 후 AAB·IPA 문자열 Scan | CTRL-SECRET-004 |
| Application | pydantic-settings `SecretStr`로 읽어 `repr`·Log에 값이 나오지 않음. 설정 오류 메시지에 Key 이름만 | CTRL-SECRET-005 |
| Log Masking | structlog 금지 Key Processor (CTRL-LOG-004) | CTRL-LOG-004 |
| 배포·운영 Script | Secret을 명령 인자로 넘기지 않음(Process 목록 노출) — 파일·표준 입력으로만. `--dry-run`·오류 출력에서 값 대신 `****` | CTRL-SECRET-005 |
| Host 파일 | `{DEPLOY_DIR}/secrets/` 700, 파일 600, 소유자 Operator 배포 계정 | CTRL-SECRET-002 |

## 4. 교체·폐기 (Runbook은 운영 설계 TASK-00000012)

| 계기 | 대상 | 처리 | 기록 |
|---|---|---|---|
| 정기 (연 1회 권장) | SI-01 ~ 09, 11 ~ 13 | 새 값 생성 → `env.<환경>.local` 갱신 → 배포 Script `--secrets-only` 재배치 → 재기동 → 확인 | AUDIT-OPS-004 |
| SI-08 정기 교체 | Session Hash Key | 현재 값을 `_PREVIOUS`로 옮기고 새 값 설정 → 30일 뒤 `_PREVIOUS` 제거 | AUDIT-OPS-004 |
| 유출 의심 | 해당 Secret | 제공자 쪽 폐기(Revoke) → 교체 → SI-08이면 병행 없이 교체 + 긴급 무효화 Script, SI-01·02면 Database 접근 기록 확인, SI-03이면 제공자 사용량 확인·상한 하향 → 영향 범위·개인정보 유출 판단 (CTRL-LOG-008) | AUDIT-OPS-004, 사고 기록 |
| Operator 변경 | SI-13, Console 계정, 모든 Server Secret | 회수·교체 | AUDIT-OPS-004 |

## 5. 접근 최소화 (SEC-SECRET-005)

- Secret을 읽을 수 있는 사람 : Operator. Agent는 `env.sandbox`, `env.test`, `env.test.local`만 사용한다.
- 배포·운영 Script는 `--env env.pub`(및 `env.stage`) 실행 시 대화형 확인(대상 환경 이름 재입력)을 요구하고, 비대화형 실행에서는 `--confirm-env pub` 인자가 없으면 거부한다 (Agent 실수 방지, CTRL-SECRET-011).
- 외부 서비스 Console 계정(AI, Email, SNS 개발자, Play Console, App Store Connect)은 개인 계정 + 2단계 인증 (Should, CTRL-SECRET-009).
- Secret을 채팅·메일·Issue·TASK 문서로 전달하지 않는다.
