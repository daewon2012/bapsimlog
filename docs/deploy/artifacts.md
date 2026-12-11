# 배포 산출물과 버전

- 작성 : TASK-00000011 (2026-12-12)
- 지침서 : deploy.md 7.2절, 11.5절
- 관련 : [supply-chain-controls.md](../architecture/security/supply-chain-controls.md) 1 ~ 3절, FR-OPS-001·002, EBR-OPS-001

## 1. 산출물 규칙

| 항목 | 규칙 |
|---|---|
| 패키지 이름 | `{APP_NAME}-{APP_VERSION}.{os}-{arch}.tar.gz` — 예 : `bapsimlog-1.4.2.linux-amd64.tar.gz` |
| 위치 (개발 PC) | `src/dist/{APP_VERSION}/` (Git 제외) |
| 위치 (Host) | `{DEPLOY_DIR}/releases/{APP_VERSION}/` + 압축 해제본 `pkg/` |
| 패키지 무결성 | 같은 폴더의 `sha256sums.txt` (`sha256sum -c` 형식, 소문자 Hash + 공백 2칸 + 파일 이름) |
| Image 이름 | backend : `bapsimlog-backend` / 외부 : `caddy:2.11.9-alpine`, `postgres:18.7-trixie` |
| Image Tag | backend는 정확한 버전(`1.4.2`). Label `org.opencontainers.image.version`, `org.opencontainers.image.revision`(Commit ID) |
| 외부 Image 고정 | `deploy.conf`의 `*_IMAGE_DIGEST`로 Pull (Tag + Digest). 패키지 `images.list`에 ref·Image ID·Digest 기록, Host는 적재 후 Image ID 대조 |
| 버전 형식 | Semantic Version `MAJOR.MINOR.PATCH[-pre]` (예 : `1.5.0-rc.1`). 형식이 틀리면 실행 전 거부 |
| 금지 | `latest` Tag 배포, 같은 Tag에 다른 내용 덮어쓰기, 같은 Release 패키지 재생성 (`RELEASE_VERSION_ALREADY_EXISTS`, 종료 코드 1) |
| 한 Release 한 패키지 | `env.test`에서 검증한 패키지를 `env.pub`·`env.stage`에 그대로 설치 (NFR-DEPLOY-004). 다시 Build하면 SHA-256이 달라져 승격 확인에서 중단된다 |

## 2. 패키지 구조

```text
src/dist/{APP_VERSION}/
├── sha256sums.txt
├── verification-test.txt                       # (Test Host 확인 통과 후) Verification Record 사본
└── bapsimlog-{APP_VERSION}.linux-amd64.tar.gz
    └── bapsimlog-{APP_VERSION}.linux-amd64/
        ├── images/backend.tar                  # bapsimlog-backend:{APP_VERSION}
        ├── images/edge.tar                     # caddy:2.11.9-alpine (Digest 고정)
        ├── images/db.tar                       # postgres:18.7-trixie (Digest 고정)
        ├── images.list                         # ref <TAB> Image ID <TAB> source digest
        ├── compose.yaml, compose.migrate.yaml
        ├── edge/common.caddy, edge/Caddyfile.{acme,off,internal}
        ├── VERSION                             # Release, Revision, Branch, BuildUser, BuildDate, Platform, RollbackCompatible
        ├── LICENSE, NOTICE                     # 저장소에 있으면 (OQ-DEPLOY-006)
```

- 넣는 파일은 `deploy.conf`의 `PACKAGE_FILES`, `PACKAGE_OPTIONAL_FILES` **허용 목록**으로만 정한다. env 파일·Secret·SSH 설정은 넣지 않는다 (CTRL-SECRET-003). Build 마지막에 `env.*`, `.env*`, `*.local`, `*.key`, `*.p8` 파일과 `Tools/check-secrets.ps1` 검사로 확인한다.
- `RollbackCompatible=no`는 `build-package.ps1 -RollbackIncompatible`로 표시한다. 직전 Release와 호환되지 않는 Database 변경이 있는 Release에만 쓴다 ([rollback-runbook.md](rollback-runbook.md) 1절).

## 3. Build 처리 순서 (`build-package.ps1`)

```mermaid
flowchart TB
    A["1. 사전 확인<br/>버전 형식 · 도구 · Commit 안 된 변경 · 같은 Release 존재 · Digest"] --> B["2. -Env 파일의 배포 대상 영역<br/>IMAGE_PLATFORM 수집 (test = pub)"]
    B --> C["3. 회귀 테스트<br/>src/tests/suites/run.ps1 regression"]
    C --> D["4-1. uv build → src/.build/linux-amd64/backend/"]
    D --> E["4-2. docker build --platform (Dockerfile은 .build 결과물 복사)"]
    E --> F["4-3. caddy · postgres Digest Pull + Tag"]
    F --> G["4-4. Trivy : High·Critical (수정판 있음) = 중단"]
    G --> H["4-5. docker save → images/*.tar, images.list, VERSION, 설정 파일"]
    H --> I["4-6. compose config 검증 · caddy validate (off/internal/acme)"]
    I --> J["4-7. Secret 파일 검사"]
    J --> K["4-8. tar.gz → 5. sha256sums.txt"]
```

| Prometheus (`promu`) | 이 프로젝트 |
|---|---|
| `.promu.yml` `crossbuild.platforms` | `-Env` 파일의 `IMAGE_PLATFORM` |
| `.promu.yml` `tarball.files` | `deploy.conf` `PACKAGE_FILES` |
| `-ldflags` Version·Revision·Branch·BuildUser·BuildDate | 패키지 `VERSION` 파일 |
| `.build/{OS}-{ARCH}/` 결과물을 복사하는 Dockerfile | `src/backend/Dockerfile` (`BUILD_DIR` Build Arg, backend 개발 TASK에서 작성) |
| `prometheus-{version}.{os}-{arch}.tar.gz`, `sha256sums.txt` | 같음 |
| Image를 패키지 밖 Registry로 배포 | **Image를 패키지 안에 넣는다** (Host Registry 접근 불필요, SSH 전달) |

## 4. 보관·삭제

| 위치 | 보관 | 삭제 방법 | 지우지 않는 것 |
|---|---|---|---|
| Host `releases/` + backend Image | 최근 `KEEP_RELEASES`(3)개 | `release.sh` 성공 후 자동, 또는 `cleanup.sh --env <파일>` | `current-version`, `previous-version` |
| Host 외부 Image (caddy, postgres) | 사용 중인 것 | `cleanup`의 `docker image prune -f` (Dangling만) | 사용 중 Image |
| 개발 PC `src/dist/` | 최근 3개 버전 + `env.pub`에 운영 중인 버전 | `cleanup.sh --env env.test --local [--keep n]` | 운영 중 버전의 패키지 (Stage 설치·재배포용) |
| 개발 PC `src/.build/` | Build 중간물 | Build마다 덮어씀. 필요 시 수동 삭제 | - |
| Host `verified/` | 삭제하지 않음 (수 KB) | - | - |

## 5. 기록

| 기록 | 위치 | 내용 |
|---|---|---|
| 배포 기록 | Host `logs/deploy-history.tsv` | 일시(UTC), `RUN_ID`, 동작(deploy / rollback / config / auto-rollback / verify / force-unlock), 환경, 버전, 결과(SUCCEEDED / FAILED / VERIFIED), 배포자(개발 PC 사용자 이름), 상세(이전 버전·실패 사유·SHA-256) |
| 설정 변경 | Host `logs/config-changes.log` | 변경된 Key 이름만 (추가·변경·삭제). 값 없음 (AUDIT-OPS-002) |
| Verification Record | Test Host `verified/{APP_VERSION}`, 개발 PC `src/dist/{APP_VERSION}/verification-test.txt` | `Release`, `PackageSha256`, `VerifiedAt`, `RunId` |
| 콘솔 출력 | 개발 PC | 단계별 시각·결과. 필요하면 `release.sh … 2>&1 \| tee src/dist/{APP_VERSION}/release-<env>.log` |
