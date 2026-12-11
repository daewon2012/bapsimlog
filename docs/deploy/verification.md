# 배포 후 확인 (Verification)

- 작성 : TASK-00000011 (2026-12-12)
- 지침서 : deploy.md 9.4절, 9.5절
- 관련 : UC-OPS-004, FR-OPS-008, ABR-OPS-004, [observability-architecture.md](../architecture/observability-architecture.md) 4절
- Container 기동만으로 완료로 보지 않는다. 1절의 자동 항목과 3절의 대표 기능을 모두 통과해야 배포 완료다.

## 1. 확인 항목과 판정 기준

| ID | 확인 항목 | 확인 방법 (명령) | 판정 기준 | 실패 시 | 자동 |
|---|---|---|---|---|---|
| V-01 | Container 상태 | `host-deploy.sh verify` : 서비스별 `docker inspect` State·Health (`edge`, `api`, `worker`, `db`) | 모두 `running`, Health `healthy` | Rollback (release는 자동) | release·verify.sh |
| V-02 | 대상 환경 | `release.sh`·`verify.sh` 시작 출력의 `DEPLOY_ENV`, `DEPLOY_HOST`와 Host `logs/deploy-history.tsv` 마지막 줄의 환경 | 의도한 env 파일의 환경과 일치 | 즉시 중단, 잘못 배포된 Host를 `rollback.sh --env <그 Host의 env 파일>` | 출력 확인 (Operator) |
| V-03 | 버전 | `api`·`worker` Container의 Image Tag(`…:{APP_VERSION}`), Host `pending-version`/`current-version`. 상세 Health(`docker-compose exec api python -m bapsimlog.main.health --detail`)의 Release 버전 | 배포한 `APP_VERSION`과 일치 | Rollback | release·verify.sh (Image Tag·기록) |
| V-04 | Health Check | Host에서 Edge 경유 `GET /health` (TLS off : `http://127.0.0.1:EDGE_HTTP_PORT/health`, acme : `--resolve`로 `https://EDGE_SITE_ADDRESS/health`) | HTTP 200 `{"status":"ok"}` | Rollback | release·verify.sh |
| V-05 | 핵심 기능 | 3절 대표 Scenario (`src/tests/smoke/deploy-smoke.sh` 또는 수동) | 모두 정상 | Rollback | verify.sh (Smoke Script가 있으면) |
| V-06 | 외부 노출 | `edge` 외 서비스(`api`, `worker`, `db`)의 `docker port` 결과 | 게시 Port 없음 (`edge`만, zone-design.md 3절) | 즉시 조치 : Compose 수정 새 버전, 그동안 방화벽으로 차단 | release·verify.sh |
| V-07 | Log | 최근 `LOG_CHECK_MINUTES`(10)분 `api`·`worker` Log의 `"level":"error"`/`critical`, `Traceback` 수 | 0건 (기동 오류 없음) | 원인 확인 : 기동·설정 오류면 Rollback, 외부 연동 일시 오류(아래 V-08)면 판단 기준표 | release·verify.sh |
| V-08 | 외부 연동 | 상세 Health 결과 및 3절 S-03(AI)·S-05(SNS 로그인) | AI·SNS·Email 연결 가능 | 외부 장애(제공자 상태 페이지 확인)면 Rollback하지 않고 운영 감시, Host Outbound 차단(WA-18)이면 방화벽·Network 조치 | 수동 |
| V-09 | 외부 경로 (Pub) | 개발 PC에서 `curl -sS -o /dev/null -w '%{http_code}\n' https://<Pub Domain>/health`, `curl -sS -o /dev/null -w '%{http_code}\n' http://<Pub Domain>/api/v1/` | `200`, `400` (평문 API 거부) | 인증서·방화벽 조치 ([troubleshooting.md](troubleshooting.md#인증서-발급-실패)) | 수동 (Pub) |

- 자동 항목(V-01, 03, 04, 06, 07)은 `release.sh` Step 9와 `verify.sh`가 같은 Host 함수(`host-deploy.sh verify`)로 확인하고 항목마다 `PASS`/`FAIL`을 출력한다. 하나라도 `FAIL`이면 종료 코드 4 (`VERIFICATION_FAILED`).
- V-07 판단 기준 : 같은 오류가 배포 전에는 없었고 배포 후 새로 생겼으면 Rollback. 외부 서비스 Timeout처럼 배포와 무관한 오류는 V-08로 판단한다.

## 2. Verification Record (Test Host)

| 항목 | 내용 |
|---|---|
| 조건 | `env.test`에서 V-01 ~ V-08 모두 통과 (V-05는 Smoke Script 통과 또는 Operator 수동 확인 `--manual-smoke-ok`) |
| 명령 | `./src/deploy/verify.sh --env env.test <APP_VERSION> --record [--manual-smoke-ok]` |
| 기록 위치 | Test Host `{DEPLOY_DIR}/verified/<APP_VERSION>` + 개발 PC `src/dist/<APP_VERSION>/verification-test.txt` |
| 내용 | `Release`, `PackageSha256`(개발 PC 패키지 기준), `VerifiedAt`(UTC), `RunId` |
| 사용 | `release.sh --env env.pub`·`env.stage`가 패키지 SHA-256과 대조 (같은 패키지 사용 규칙) |
| 기록하지 않는 경우 | 한 항목이라도 실패, 현재 버전이 `<APP_VERSION>`이 아님, `env.test`가 아님 (FR-OPS-008, BR-OPS-007) |

## 3. 대표 기능 Scenario (V-05)

| ID | Scenario | Test Host | Pub·Stage | 판정 |
|---|---|---|---|---|
| S-01 | `GET /health` 응답 시간 | O | O | 1초 이내 200 |
| S-02 | Email 로그인 (Test 계정, `env.test.local`) → Daily Intake 조회 | O (Test 계정) | O (Operator 본인 계정, 조회만) | 로그인 성공, 오늘 Daily Intake 표시 |
| S-03 | Meal Photo 인식 1회 → 결과 확인 → Meal Record 저장 → 삭제 | O (데이터 변경) | X (AI 비용·데이터 변경 없음) | 15초 이내 결과, 저장·삭제 성공 |
| S-04 | Web 안내 페이지 `GET /web/…` 표시 | O | O | 200, 보안 Header(`X-Content-Type-Options` 등) 있음, `Server` Header 없음 |
| S-05 | SNS 로그인 1종 (Google 또는 Kakao, Test App) | O | X | 로그인 성공 |
| S-06 | 허용 목록 밖 경로 `GET /docs`, `GET /openapi.json` | O | O | 404 |

- 자동화 Script `src/tests/smoke/deploy-smoke.sh`(인자 `--env <env 파일> --version <APP_VERSION>`, 종료 코드 0 = 통과)는 테스트 설계(TASK-00000013)에서 정의하고 테스트 TASK에서 작성한다. 그 전에는 S1 App·`curl`로 수동 확인한다.
- 운영 서버(Pub)는 조회 위주(S-01, S-02 조회, S-04, S-06)로만 확인하고 데이터를 바꾸지 않는다.
