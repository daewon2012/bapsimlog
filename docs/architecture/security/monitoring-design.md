# 9단계 : 감시 설계 (보안 Log·감사·경보)

- 작성 : TASK-00000009 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/architecture-security.md` 14절
- 참조 (재정의하지 않음) : 감사 대상·Audit Event Catalog(AUDIT-*)·Audit Matrix·Monitoring·Alert 후보는 [audit-policy.md](../../security/audit-policy.md) (SEC-AUDIT-001 ~ 007, SEC-MON-001 ~ 003), 관측 구조는 [observability-architecture.md](../observability-architecture.md), CF-02·08·09 ([common-foundation.md](../common-foundation.md))
- 사용처 : 운영 설계(TASK-00000012)는 이 문서의 수집 경로·탐지 조건·대응 수단을 Runbook·운영 Script로 구체화한다. 절차 상세(누가·언제·명령)는 운영 설계에서 쓴다.
- 다이어그램 : [diagrams/08-monitoring.mmd](diagrams/08-monitoring.mmd)

## 1. 보안 기록의 종류와 흐름

| 기록 | 생성 위치 (Application / 계층 / 구성 요소) | 수집 경로 | 저장소 | 보관 | 변경 불가 방식 | CTRL |
|---|---|---|---|---|---|---|
| Audit 기록 (AUDIT-AUTH·AUTHZ·USER·SEC) | backend / ABR가 `AuditRecorder` Port 호출 → IA Audit Gateway → FD | 같은 Transaction(보안 상태 변경) 또는 독립 Insert(로그인 실패 등) | `db` `platform.audit` Table | 1년 | Application 계정 `INSERT`·`SELECT`만, 1년 초과 행 삭제는 정리 함수만 (2절) | CTRL-LOG-001, 002, 003 |
| 운영 기록 (AUDIT-OPS-001 ~ 007) | 배포·운영 Script (Operator CLI, 80·81) | Script가 자동 Append + 수동 작업은 `ops record` Script | Host `{DEPLOY_DIR}/logs/operations.jsonl` + 개발 PC `logs/` 사본 | 1년 | Append 전용 파일 (`chattr +a` 가능 시 적용, 운영 설계 판단), 개발 PC 사본과 대조 | CTRL-LOG-005 |
| Host 접속 기록 (AUDIT-OPS-003) | Host OS `sshd` | OS 인증 Log (`/var/log/auth.log` 계열) | Host | OS 회전 설정 + 운영 점검 시 요약 보관 | OS 권한 | CTRL-LOG-005 |
| Application Log | backend / FD structlog (CF-02), `edge` Access Log | stdout → Docker `json-file` | Host (서비스별 50MB × 10) | 운영 설계 (상한 90일 권장) | 해당 없음 (보안 증빙은 Audit) | CTRL-LOG-004 |
| 외부 호출 기록 (`external_call`) | backend / ABR `ExternalCallRecorder` → FD Log | Application Log | 같음 | 같음 | - | CTRL-LOG-004 |
| 상세 Health | backend `python -m bapsimlog.main.health --detail` | Host 내부 명령 | 출력만 | - | - | CTRL-APP-018 |

- Host 시각 동기화 : Host OS NTP(systemd-timesyncd) 사용, Container는 Host 시각을 쓴다 (SEC-AUDIT-004 ⑤, CTRL-NET-012).
- Correlation : 모든 기록에 `request_id`(`X-Request-Id`) 또는 Job ID를 넣어 Edge Log → Application Log → Audit → 오류 응답 `errorId`를 연결한다 (CF-08).

## 2. Audit 저장 구현 (Database 설계 입력)

| 항목 | 결정 |
|---|---|
| Table | `platform.audit` (Schema `platform`). Field는 SEC-AUDIT-002 ① ~ ⑩ 그대로 + `request_id` |
| 권한 | Application 계정 : `INSERT`, `SELECT`. `UPDATE`·`DELETE`·`TRUNCATE` 권한 없음 |
| 정리 | Migration 계정 소유 `SECURITY DEFINER` 함수 `platform.purge_expired_audit()` — **1년(365일)보다 오래된 행만** 지우도록 함수 안에 하한을 고정. Application 계정은 이 함수 `EXECUTE`만 가진다. worker 주기 작업(1일)이 호출 |
| Account Deletion Record | `identity` Schema, 같은 방식(1년 하한 함수 + Backup 14일 이전 삭제 금지 조건) |
| 실패 처리 | Audit 기록 실패는 ERROR Log `audit_write_failed` + 경보 후보. 로그인 등 User 요청은 막지 않는다. 단 Account Deletion 확정은 같은 Transaction이므로 Audit 실패 시 전체 Rollback (SEC-AUDIT-003) |
| 조회 | Operator만, 운영 Script(`ops audit-query`)로 기간·Event ID·Actor 기준 조회. 결과에 Email 원문 없음 (Keyed Hash) |
| Host 밖 전송 | Could (SEC-AUDIT-004). 1차 범위는 Database Backup(14일)에 포함되는 것으로 하고 Write-once 외부 저장은 운영 설계에서 재검토 |

### 2.1 Audit 이벤트 생성 위치 (dependencies.md 4.3절 기준)

| Audit 이벤트 | 생성 계층 / Feature | 기능 번호 |
|---|---|---|
| AUDIT-AUTH-001, 002 로그인 성공·실패 | ABR-IDENTITY-001, 002, 006 | 21-01, 21-03 |
| AUDIT-AUTH-003 로그인 대기 시작 | ABR-IDENTITY-006, 014, 020 | 21-03, 21-08 |
| AUDIT-AUTH-004 Logout | ABR-IDENTITY-012 | 21-07 |
| AUDIT-AUTH-005 Session 일괄 무효화 | ABR-IDENTITY-008, 015, 운영 긴급 무효화 Script | 21-04, 21-08, 81 |
| AUDIT-AUTH-006 갱신 Credential 재사용 | ABR-IDENTITY-011 | 21-06 |
| AUDIT-AUTH-007 Account 생성 | ABR-IDENTITY-002, 003 | 21-01, 21-02 |
| AUDIT-AUTH-008 메일 발송 요청 | ABR-IDENTITY-003, 004, 007 | 21-02, 21-04 |
| AUDIT-AUTH-009 ~ 011 Email 인증·재설정·Link 거부 | ABR-IDENTITY-005, 008, 009 | 21-02, 21-04, 21-05 |
| AUDIT-AUTH-012 재인증 | ABR-IDENTITY-014 | 21-08 |
| AUDIT-AUTH-013 미인증 Account 자동 삭제 | ABR-IDENTITY-018 | 21-09 |
| AUDIT-AUTHZ-001 다른 Account 접근 거부 | ABR-MEAL-002, 005 ~ 015 | 23-01 ~ 23-08 |
| AUDIT-AUTHZ-002 비활성 Account 요청 거부 | ABR-IDENTITY-010 | 21-06 |
| AUDIT-USER-001 ~ 004 Account Deletion | ABR-IDENTITY-015, 016, 017, 020, ABR-MEAL-016 | 21-08, 23-09 |
| AUDIT-USER-005 재동의 | 재동의 기능 (WA-64, 기능 21-12) | 21-12 |
| AUDIT-SEC-001 한도 도달 | ABR-QUOTA-001 | 24-01, 24-02 |
| AUDIT-SEC-002 Rate Limit 초과 | FD Rate Limit Middleware (CF-12), ABR 카운터 | 10-10 |
| AUDIT-SEC-003 비정상 파일 거부 | ABR-MEAL-001, 002 | 23-01 |
| AUDIT-OPS-001 ~ 007 | Operator CLI·운영 Script | 80-01 ~ 80-05, 81 |

## 3. 탐지 조건 (SEC-MON-001 감시 대상 → 조건)

감시는 운영 Script `ops security-report`(Host에서 실행, Audit Table·Application Log 조회)로 한다. 별도 Monitoring Stack은 도입하지 않는다 (ADR-017). 아래 기준 수치는 **초기값**이며 운영 데이터로 조정한다 (SEC-MON-002 "기준 수치는 운영 데이터를 보고").

| MON | 감시 대상 (SEC-MON-001) | 원천 | 탐지 조건 (초기값) | 수준 | 경보 | 대응 수단 |
|---|---|---|---|---|---|---|
| MON-01 | 로그인 실패·대기 급증 | AUDIT-AUTH-002, 003 | 15분 실패 100건 초과 또는 대기 시작 20건 초과 | High | Alert | 출처 제한 값 하향(설정), 해당 출처 방화벽 차단(Operator) |
| MON-02 | SNS 검증 실패 반복 | AUDIT-AUTH-002 (Reason SNS) | 15분 50건 초과 | Medium | 일일 보고 | 원인 확인 (Client ID·Key 교체 여부) |
| MON-03 | 갱신 Credential 재사용 | AUDIT-AUTH-006 | 1건 이상 | High | Alert | 해당 Account 긴급 무효화 검토 |
| MON-04 | 다른 Account 접근 거부 반복 | AUDIT-AUTHZ-001 | 같은 Account 또는 출처 1시간 10건 이상 | Medium | Alert | 해당 Account Session 무효화, 출처 차단 |
| MON-05 | Rate Limit 초과 급증 | AUDIT-SEC-002 | 15분 200건 초과 | Medium | 일일 보고 | 값 조정, 출처 차단 |
| MON-06 | 메일 발송 급증·실패 | AUDIT-AUTH-008, `external_call`(mail) | 1시간 발송 300건 초과 또는 연속 실패 10건 | Medium | Alert | 발송 제한 값 하향, 제공자 상태 확인 |
| MON-07 | AI 호출·비용 급증, Daily AI Call Cap 근접 | `external_call`(ai), AUDIT-SEC-001 | Cap의 80% 도달, 또는 하루 호출 수가 직전 7일 평균의 3배 | High | Alert | Cap 활성·하향(설정), 제공자 사용량 상한 확인, CTRL-CLIENT-008 판단 |
| MON-08 | 한 Account 과다 Session, 가입 급증 | Login Session 조회, AUDIT-AUTH-007 | Account당 활성 Session 20개 초과 / 1시간 가입 50건 초과 | Medium | 일일 보고 | 해당 Account 조사, RL-03 하향 |
| MON-09 | 비정상 파일 업로드 거부 반복 | AUDIT-SEC-003 | 같은 Account 1시간 10건 이상 | Medium | 일일 보고 | Account 조사 |
| MON-10 | 정리 실패 상한 도달 | AUDIT-USER-003, 상세 Health `EXHAUSTED` 수 | 1건 이상 | Medium | Alert | Cleanup Task 처리 절차 (CTRL-AUTHZ-008) |
| MON-11 | 예상하지 않은 운영 작업 | 운영 기록, Host 접속 기록, Container 시작 시각 | 운영 기록에 없는 배포·재기동·접속 | High | Alert | 사고 대응 (6절) |
| MON-12 | TLS 인증서 만료 임박 | `edge` 인증서 만료일 (외부 확인) | 만료 14일 전 | High | Alert | Caddy 갱신 실패 원인 확인 |
| MON-13 | Backup 실패·누락 | Backup Script 결과, AUDIT-OPS-005 | 하루 Backup 미생성 또는 무결성 불일치 | High | Alert | 재실행, 저장소 확인 |
| MON-14 | 저장 공간 부족 | 상세 Health, Host Disk | 사용률 80% 초과 | Medium | Alert | 정리·증설 |
| MON-15 | 대량 Account Deletion | AUDIT-USER-001 | 1시간 20건 초과 | Low | 일일 보고 | Session 탈취 여부 조사 |
| MON-16 | Audit 기록 실패 | Log `audit_write_failed` | 1건 이상 | Medium | Alert | Database 상태 확인 |
| MON-17 | 공개 Health 실패 | 외부 Health 확인 | 5분 연속 실패 | Critical | Alert | 장애 대응 (운영 설계) |

## 4. 경보 도구·수신자 (초기 결정)

| 항목 | 결정 | 근거 |
|---|---|---|
| 실행 | Host Cron(또는 systemd timer)이 `ops security-report --alert`를 15분마다, 일일 보고를 하루 1회 실행 | ADR-017 (별도 Stack 없음), 1인 운영 |
| 외부 확인 | 공개 Health·인증서 만료는 Host 밖(개발 PC 또는 외부 무료 Uptime 확인 서비스 — 운영 설계에서 선택)에서 확인 | Host 자체 장애 시 경보 불가 방지 |
| 통보 | 메일 : 밥심로그 SMTP 발송 경로(SI-04)로 Operator 주소(설정값 `ALERT_MAIL_TO`, env 파일)에 발송. 메일 본문에는 집계 수·Event ID·시각만 (개인 데이터·Secret 없음) | 추가 Secret 없음 |
| 수신자 | Operator (1명, ASSUMPTION-SEC-016) | SEC-AUTHZ-007 |
| 경보 폭주 방지 | 같은 MON 조건은 1시간에 1회만 통보 | - |
| 최종 확정 | 수단·주기·외부 확인 서비스는 운영 설계(TASK-00000012)가 확정한다 | SEC-MON-002 |

## 5. 대응 수단 구현 (절차 상세는 운영 설계)

| 대응 | 구현 수단 | 위치 | 기록 | CTRL |
|---|---|---|---|---|
| 특정 Account Login Session 긴급 무효화 | `ops revoke-sessions --account <id> --reason <text>` → Session `REVOKED(OPERATOR_EMERGENCY)` | 운영 Script (81) + backend 관리 명령(`python -m bapsimlog.main.admin revoke-sessions`, Container 내부 실행, API 없음) | AUDIT-AUTH-005, AUDIT-OPS-007 | CTRL-LOG-008, CTRL-AUTH-005 |
| 전체 Login Session 무효화 | SI-08 이전 Key 없이 교체 + 재기동 (또는 `revoke-sessions --all`) | 운영 Script | AUDIT-OPS-004 | CTRL-SECRET-007 |
| 계정 잠금 | Email 단위 15분 자동 대기 (CTRL-AUTH-014). 영구 잠금 기능은 두지 않는다 (SEC-AUTHN-009 ④) | backend ABR | AUDIT-AUTH-003 | CTRL-AUTH-014 |
| 출처 차단 | Host 방화벽 임시 거부 규칙 (Operator) | Host | AUDIT-OPS-002 | CTRL-NET-003 |
| AI 비용 차단 | `AI_DAILY_CAP` 활성·하향 → 재기동, 제공자 Console 사용량 상한, 필요 시 SI-03 폐기 | env + 운영 Script | AUDIT-OPS-002, 004 | CTRL-AUTHZ-006 |
| Secret 긴급 교체 | secret-controls.md 4절 | 운영 Script | AUDIT-OPS-004 | CTRL-SECRET-007 |
| 서비스 일시 중단 | `edge` 유지보수 모드(정적 안내, `/health` 503) 또는 `api` 중지 | 운영 Script | AUDIT-OPS-001 | CTRL-LOG-008 |

## 6. 보안 사고 대응 흐름 (SEC-MON-003, SEC-PRIV-009)

```mermaid
flowchart TB
    detect[탐지 : MON 경보·User 신고·외부 통보]
    confirm[확인 : Audit·Log·운영 기록 조회<br/>ops audit-query]
    contain[차단 : 긴급 무효화·출처 차단·Key 폐기·서비스 중단]
    rotate[Secret 교체<br/>CTRL-SECRET-007]
    scope[영향 범위 : 대상 Account·데이터 종류]
    privacy{개인정보 유출?}
    notify[정보주체 통지·관계 기관 신고 판단<br/>법정 기한 - 운영 Runbook]
    recover[복구 : 수정 배포·Backup 복원 Runbook]
    record[사고 기록·재발 방지]
    detect --> confirm --> contain --> rotate --> scope --> privacy
    privacy -->|예| notify --> recover
    privacy -->|아니오| recover
    recover --> record
```

- 통지 수단 : Email Login User는 Account Email, SNS Login User는 App 안 공지·Store 공지 (SEC-PRIV-009, RISK-SEC-016).
- 대응 Runbook과 연락 체계는 운영 설계(TASK-00000012)에서 작성한다.

## 7. 검증

| 대상 | 방법 | 시점 |
|---|---|---|
| Audit 생성 (Catalog 이벤트별 필수 Field) | Integration 테스트 (TEST-SEC-066) | 회귀 |
| Audit 변경 불가 | Integration 테스트 : Application 계정으로 `UPDATE`·`DELETE` 실패, 정리 함수가 1년 미만 행을 지우지 않음 (TEST-SEC-067) | 회귀 |
| Log 금지 항목 | 대표 Scenario 실행 후 Log·Audit 검색 0건 (TEST-SEC-041) | 회귀 |
| 운영 기록 | 운영 Script `--dry-run` 시 기록 형식 확인, 실제 실행 후 기록 존재 (TEST-SEC-040) | 배포 설계·운영 TASK |
| 경보 | 조건을 인위로 만들어 통보 수신 확인 | 운영 TASK (TASK-00000015가 생성) |
