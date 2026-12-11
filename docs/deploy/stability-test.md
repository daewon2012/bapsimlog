# 장기 안정성 테스트 (env.stage)

- 작성 : TASK-00000011 (2026-12-12)
- 지침서 : deploy.md 9.6절
- 관련 : [observability-architecture.md](../architecture/observability-architecture.md), NFR-AVAIL-001, NFR-PERF, WA-34
- `env.pub`에 릴리즈한 버전과 **같은 패키지**를 `env.stage`(Stage Host)에 설치하고 오래 실행하여, 짧은 배포 후 확인으로 드러나지 않는 문제(Memory 누수, Disk 증가, 재시작 반복)를 찾는다. 사용자가 필요할 때 수행하며, 수행 여부는 릴리즈 완료 조건이 아니다. Agent는 수행하지 않는다.

## 1. 정의

| 항목 | 정의 |
|---|---|
| 수행 조건 (권장) | Python·Postgres·Caddy·Base Image Minor 이상 갱신, 주요 Library Major 변경(FastAPI, SQLAlchemy, Pydantic), Database 저장 구조 변경(Migration 포함), worker Job·Scheduler 변경, 성능 관련 설정(`API_WORKERS`, Connection Pool) 변경 |
| 기간 | 기본 **3일** (72시간). 위험이 낮은 Patch는 1일, 저장 구조 변경은 7일까지 사용자가 조정 |
| 설치 | `release.sh --env env.stage <APP_VERSION>` (Verification Record 대조 통과 필요). Stage는 Test Data만 사용, 운영 데이터 복사 금지 |
| 부하 | 운영과 비슷한 요청량 : 동시 사용자 50명(WA-34)의 시간당 요청 패턴을 재현하는 부하 Script (조회 80%, 기록 저장 15%, 인식 5%). AI는 비용 때문에 Stage에서 `AI_PROVIDER=fake` 또는 낮은 비율로 실제 호출 — 부하 도구·Script는 테스트 설계(TASK-00000013)에서 정한다 (OQ-DEPLOY-010) |
| 측정 수단 | 기존 관측 수단만 : `docker stats --no-stream`(Container Memory·CPU), `docker inspect` RestartCount, `df -Pm`·`du -sm data/*`(Disk), 상세 Health(대기·`EXHAUSTED` Job), 구조화 Log(오류율·응답 시간 `duration_ms`). 운영 설계의 상태 점검 Script(TASK-00000012)로 1시간마다 기록 |

## 2. 측정 항목과 판정 기준

| 측정 항목 | 측정 방법 | Baseline | 판정 기준 (실패) |
|---|---|---|---|
| Memory 추세 (api, worker, db) | 1시간마다 `docker stats` | 직전 버전 Stage 결과 | 마지막 24시간 기울기가 Baseline의 1.5배 초과, 또는 Container Memory가 Host RAM의 70% 초과 |
| Disk 증가 | 1시간마다 `du -sm data/pgdata data/meal-photos`, Docker Log 크기 | 직전 버전 | 같은 부하에서 증가량이 Baseline의 1.5배 초과 |
| Container 재시작 | `docker inspect --format '{{.RestartCount}}'` | 0 | 1회 이상 (원인이 배포와 무관한 Host 재부팅이면 제외) |
| 오류율 | Log의 5xx 비율 | 직전 버전 | 0.5% 초과 또는 Baseline + 0.2%p 초과 |
| 응답 시간 | Log `duration_ms` p95 (조회·저장 API) | 직전 버전 | 1초 초과(WA-33) 또는 Baseline의 1.3배 초과 |
| Background Job | 상세 Health의 `EXHAUSTED`·대기 Job 수 | 0 | `EXHAUSTED` 1건 이상, 대기 Job이 계속 증가 |

- 첫 수행(Baseline 없음)은 절대 기준(RAM 70%, 재시작 0, 오류율 0.5%, p95 1초)만 적용하고 결과를 다음 Baseline으로 저장한다.

## 3. 절차

1. 사용자가 수행 여부를 정한다 (1절 수행 조건).
2. `./src/deploy/release.sh --env env.stage <APP_VERSION>` (환경 이름 `stage` 입력).
3. 부하 Script 시작, 측정 기록 시작 (1시간 간격).
4. 기간 종료 후 2절 기준으로 판정한다.
5. 결과를 `docs/deploy/stability-results/<APP_VERSION>.md`(버전, 기간, 부하, 측정값 요약, 판정, 판정자)로 남기고 다음 Baseline으로 사용한다.

## 4. 실패 시 조치

- 수정 버전을 [release-runbook.md](release-runbook.md) 릴리즈 순서 1단계부터 다시 릴리즈한다.
- 같은 문제가 운영(`env.pub`)에 영향을 주고 있거나 줄 가능성이 높으면(예 : Memory가 운영에서도 증가 중) [rollback-runbook.md](rollback-runbook.md)로 `env.pub`를 되돌린다.
- Stage Host는 `rollback.sh --env env.stage`로 이전 버전으로 돌려 다음 테스트를 준비한다.
