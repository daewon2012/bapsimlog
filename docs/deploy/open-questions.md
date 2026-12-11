# 배포 설계 미결 사항 (Open Questions)

- 작성 : TASK-00000011 (2026-12-12)
- 상태 : `Open`(결정 필요) / `Assumed`(가정으로 설계) / `Closed`(이 TASK에서 결정) / `Handover`(다른 TASK로 넘김)
- 사용자 질문은 `TASKS/TASK-00000011/open-request.md` 질문 번호를 함께 적는다.

| ID | 질문 / 사항 | 현재 설계 (가정) | 영향 | 상태 |
|---|---|---|---|---|
| OQ-DEPLOY-001 | Pub Host SSH 관리 접근 방식 (OQ-SECARCH-001). Operator 출처 IP가 고정인지 | 허용 출처 IP 제한(`ufw allow from <OPERATOR_CIDR>`) + SSH Key 전용 | 고정 IP가 없으면 Key 전용 + 접속 시도 제한(fail2ban, Should)을 필수로 올린다 (first-time-setup.md Step 9) | Assumed — Q-70 |
| OQ-DEPLOY-002 | Pub Host Disk 암호화 (OQ-SECARCH-002) | Q-61 ④(잔여 위험 수용)의 답변을 따른다. 배포 Script는 Disk 암호화에 의존하지 않는다 | Host 준비 절차에 LUKS 추가 여부 | Handover — Q-61 답변 대기 |
| OQ-DEPLOY-003 | Image 취약점 점검 도구(Trivy)·ShellCheck·Secret Scanner 설치 (OQ-SECARCH-004) | `build-package.ps1`은 `deploy.conf IMAGE_SCAN_TOOL=trivy`가 없으면 중단한다. 설치는 개발 환경 TASK(TASK-00000014) | 도구가 없으면 실제 패키지 Build 불가 | Open — Q-73 |
| OQ-DEPLOY-004 | 외부 Image Digest 값 (`EDGE_IMAGE_DIGEST`, `DB_IMAGE_DIGEST`) | 비워 두고, 첫 Build 전에 Operator가 `docker buildx imagetools inspect <image>`로 확인해 기록·Commit한다 | 비어 있으면 Build 중단 (CTRL-SUPPLY-002) | Handover — 배포 TASK(Major 80) 첫 작업 |
| OQ-DEPLOY-005 | Database 계정 이름과 초기화 방식 | (WA-74로 이름 확정, TASK-00000012에서 env 파일 반영) `DB_USER=app_rw`, `DB_MIGRATION_USER=migration_owner`(=`POSTGRES_USER`), `DB_OPS_READONLY_ROLE=ops_readonly`, `db.secrets.env`에 `POSTGRES_PASSWORD`(←`DB_MIGRATION_PASSWORD`)와 `DB_APP_PASSWORD`(←`DB_PASSWORD`). Application 계정 생성 Script(`docker-entrypoint-initdb.d` 또는 Migration)는 데이터베이스 설계에서 정한다 | 이름이 다르면 env 파일 값만 바꾼다. 초기화 Script를 Compose에 Mount해야 하면 `compose.yaml`·`PACKAGE_FILES`에 추가 | 이름 Closed (WA-74). `app_rw`·`ops_readonly` Role 생성 초기화 Script는 Handover — 공통 기반 개발 TASK (docs/operation/open-questions.md OQ-OPS-004) |
| OQ-DEPLOY-006 | 패키지에 넣을 `LICENSE`, `NOTICE` | 저장소 루트에 있으면 넣고, 없으면 경고만 하고 넣지 않는다 | 사내·비공개 License 문구, 제3자 License 고지(NOTICE) 필요 여부 | Open — Q-71 |
| OQ-DEPLOY-007 | Host 방화벽 제품 | Ubuntu 기본 `ufw`. Docker 게시 Port는 `ufw`를 우회하므로 Compose 게시 제한 + 배포 후 V-06 점검이 1차 통제 | 클라우드 보안 그룹을 쓰는 Pub이면 그 규칙도 같은 기준으로 | Assumed |
| OQ-DEPLOY-008 | 비밀번호 전용 SSH Host | 배포 Script는 `BatchMode=yes`(Key 인증만). Test·Stage Host도 `make-ssh.ps1`로 Key를 등록한다. `SSH_PASSWORD`는 사람이 대화형으로 접속할 때만 | Key 등록이 불가한 Host는 배포 불가 | Assumed — Q-72 |
| OQ-DEPLOY-009 | Pub Domain, `EDGE_SITE_ADDRESS`, `PUBLIC_BASE_URL`, 각 환경 `DEPLOY_HOST` 별칭 (WA-56) | 빈 값으로 두고 사용자가 채운다. 빈 `DEPLOY_HOST`는 Script가 종료 코드 5로 거부 | 값이 없으면 해당 환경 배포 불가 | Open (사용자 입력) |
| OQ-DEPLOY-010 | 대표 기능 자동 확인 Script(`src/tests/smoke/deploy-smoke.sh`)와 Stage 부하 Script | 인터페이스만 정의 (`--env`, `--version`, 종료 코드 0 = 통과). 작성 전에는 `--manual-smoke-ok` | 자동화 전까지 Operator 수동 확인 | Handover — TASK-00000013 |
| OQ-DEPLOY-011 | SI-06 Apple Key 파일 주입 방식 | secret-controls.md의 File Mount 대신 Base64 환경 변수 `SNS_APPLE_PRIVATE_KEY_B64` (비 Root Container 읽기 권한 문제). backend 설정 Loader가 이 Key를 Decode해야 한다 | secret-controls.md 2절 SI-06 행을 이 방식으로 갱신 필요 | Closed (설계 결정) — 보안 문서 갱신은 다음 보안 Architecture 갱신 때 |
| OQ-DEPLOY-012 | worker Health 명령, 상세 Health 명령 | `python -m bapsimlog.main.health --worker`, `--detail` (observability-architecture.md 4절)을 backend FD에서 구현한다고 가정 | 이름이 다르면 `compose.yaml` healthcheck 수정 | Handover — backend 공통 기능 TASK |
| OQ-DEPLOY-013 | Host Compose v1 1.29.2의 실제 동작 | `${VAR:?}` 필수 변수, `depends_on.condition`, `start_period`, `ipam`을 1.29.2가 지원한다고 판단 (Compose Specification 지원 버전). 개발 PC v2로만 검증함 | 첫 `env.test` 배포에서 `docker-compose config -q`로 확인, 다르면 문법 조정 | Handover — 배포 TASK |
| OQ-DEPLOY-014 | `src/backend/Dockerfile`의 `BUILD_DIR` Build Arg 규약, 비 Root UID 10001 | `build-package.ps1`이 `--build-arg BUILD_DIR=.build/linux-amd64/backend`, Context `src/`로 Build. Dockerfile은 그 wheel을 설치하고 UID 10001 사용자로 실행 | backend Dockerfile 작성 TASK가 따를 규약 | Handover — backend 공통 기능 TASK |
| OQ-DEPLOY-015 | App Store 업로드 도구 | Play Console 웹 업로드, iOS Transporter(수동). 자동 업로드(fastlane, Play Developer API)는 도입하지 않는다 (Technology Stack에 없음) | 수동 단계 유지 | Closed |
