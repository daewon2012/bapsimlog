# 밥심로그 Observability Architecture (8단계)

- 작성 : TASK-00000007 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/architecture.md` 13.2절
- 공통 구현 : [common-foundation.md](common-foundation.md) CF-02(Logging), CF-08(Observability), CF-09(Audit)
- 관련 ADR : ADR-017
- 원칙 : 1인 운영(BC-03)과 규모(WA-34)에 맞춰 **별도 수집·Monitoring Stack 없이** 구조화 Log + Health Check + 운영 Script로 시작한다. 수집 Stack·Alert 도구는 운영 설계(TASK-00000012)에서 재검토한다.

## 1. Log 수집·보관

| Log | 생성 | 위치 | 보관 | 비고 |
|---|---|---|---|---|
| Application Log (api, worker) | structlog JSON → stdout | Docker `json-file` Driver (Host) | 회전 50MB × 10 (서비스별) — 기간 기준은 운영 설계 (NFR-OBS-005) | 개인 데이터·Secret 금지 (CF-02) |
| Edge Access Log | Caddy JSON → stdout | 같음 | 같음 | Query·Authorization 미기록 |
| Database Log | Postgres stderr | 같음 | 같음 | 느린 Query(1초 초과) 기록 설정 |
| Audit 기록 | `AuditRecorder` | `platform.audit` Table (Database Backup에 포함) | 1년 | Application Log와 분리 (SEC-AUDIT-003) |
| 배포·운영 기록 | 배포·운영 Script | Host `{DEPLOY_DIR}/logs/` + 개발 PC 기록 | 운영 설계 | NFR-AUDIT-001, SEC-AUDIT-007 |

운영 Script(TASK-00000012)가 `docker-compose logs`와 JSON 필터로 기간·이벤트별 조회를 제공한다.

## 2. Metric (품질 속성과 연결)

별도 Metric 저장소 없이 **Log에서 계산**한다. 운영 점검 Script가 아래 값을 산출한다.

| Metric | 원천 Log 이벤트 | 연결 QA / NFR | 기준 |
|---|---|---|---|
| Food Recognition 응답 시간 P95 (Server 측) | `http_request` (Route = 인식·Manual Entry) | QA-001, NFR-PERF-001 | ≤ 15초 |
| 조회·저장 API 응답 시간 P95 | `http_request` (그 밖의 Route) | QA-002, NFR-PERF-002 | ≤ 1초 |
| AI 호출 수·실패 수·시간 초과 수·응답 시간 분포·Token 사용량 | `external_call` (target=ai) | QA-018, NFR-OBS-003, NFR-OPER-003 | 기간별 산출 |
| SNS·메일 외부 호출 결과 | `external_call` | NFR-OBS-003 | 실패율 |
| 5xx 비율, 오류 코드 분포 | `http_request` | NFR-OBS-002 | - |
| Recognition Limit 도달 수, Daily AI Call Cap 도달 | `quota_limit_reached` | NFR-OPER-003 | - |
| `EXHAUSTED` Cleanup Task 수 | 상세 Health | NFR-OPER-005 | 0 |
| Meal Photo Volume·Database 용량, Host Disk 사용률 | 상세 Health / Host 명령 | NFR-OBS-004, NFR-SCALE-002 | 증설 기준 TBD |
| 월 가용성 | 외부 Health 확인 기록 (운영 설계) | QA-015, NFR-AVAIL-001 | ≥ 99% |

## 3. 추적 (Tracing)

- 분산 Tracing 도구는 쓰지 않는다 (단일 Process 요청).
- `X-Request-Id`(Correlation ID)로 Edge Log → api Log → 외부 호출 Log → 오류 응답 `errorId`를 연결한다. Background Job은 Job ID와 원 요청 ID를 함께 기록한다.
- S1 App은 요청마다 `X-Request-Id`를 만들어 보내므로 User 문의 시 화면의 오류 식별자로 Server Log를 찾을 수 있다.

## 4. Health Check

| 종류 | 경로 / 명령 | 노출 | 내용 |
|---|---|---|---|
| 공개 Health | `GET /health` (Edge 통과) | 인터넷 (최소 정보) | `{"status":"ok"}` 또는 503. Database 연결 확인 포함 (NFR-OBS-001 AC-2) |
| 상세 Health | `docker-compose exec api python -m bapsimlog.main.health --detail` | Host 안 (Operator) | Release 버전, Database 연결·Migration 버전, Meal Photo Volume 사용률, worker 마지막 주기 실행 시각, 대기·`EXHAUSTED` Job 수 |
| Container healthcheck | Compose `healthcheck` | Docker 내부 | `api` : `/health`, `db` : `pg_isready`, `worker` : 마지막 Heartbeat 파일 시각 |

## 5. 경보 기준 (후보)

Alert 수단(메일, 메신저 등)과 실행 방식은 운영 설계(TASK-00000012)에서 정한다. 아래는 조건 후보다.

| 조건 | 수준 | 근거 |
|---|---|---|
| 공개 Health 5분 연속 실패 | Critical | NFR-AVAIL-001 |
| 5xx 비율 5% 초과 (15분) | Warning | NFR-OBS-002 |
| AI 실패율 30% 초과 (15분) 또는 Circuit Breaker 열림 반복 | Warning | NFR-AVAIL-004 |
| Daily AI Call Cap 도달 | Warning | NFR-OPER-003 |
| Disk 사용률 80% 초과 | Warning | NFR-OBS-004 |
| `EXHAUSTED` Cleanup Task 발생 | Warning | NFR-OPER-005 |
| 갱신 Credential 재사용 감지·로그인 실패 급증 | Warning | SEC-MON-002 |
| TLS 인증서 만료 14일 전 (Caddy 갱신 실패) | Warning | SEC-SECRET-009 |
| Backup 실패 | Critical | NFR-BACKUP-001 |

## 6. 운영 설계에서 상세화할 항목

- Log 보관 기간, 외부 수집 여부 (NFR-OBS-005)
- Alert 수단·실행 주기, 월 가용성 측정 방식 (외부 Health 확인 위치)
- 점검 Script의 Metric 산출 명령, 정기 점검 항목
- Mobile App 오류 수집 도입 여부 (NFR-OBS-006 Could — 현재 미도입)
