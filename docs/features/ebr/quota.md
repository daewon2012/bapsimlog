# EBR — quota (Recognition Quota, BC-04)

- 작성 : TASK-00000008 (2026-12-12)
- 기준 : [aggregates.md](../../domain/aggregates.md) AG-10, AG-11, [business-rules.md](../../domain/business-rules.md) BR-MEAL-027 ~ 030, [data-architecture.md](../../architecture/data-architecture.md) 4.3절, ADR-009, WA-14, WA-25, WA-38, WA-49
- 위치 : backend `bapsimlog/domain/quota/` (mobile Module 없음)

## EBR-QUOTA-001 Recognition Limit · Daily Recognition Usage · Recognition 예약

| 항목 | 내용 |
|---|---|
| Layer | EBR |
| Application / Module | backend / quota |
| Description | User별 하루 AI 사용 수(AG-10)와 Recognition 예약(GLOSSARY) 규칙 : 호출 전 예약, 결과에 따라 확정·반환, 만료 회수. |
| Actor / Permission | User (본인), Server 내부(회수·삭제) |
| Input | Account ID, 요청 시점 현지 날짜(EBR-SHARED-003), Recognition Limit(설정값, 기본 30), Idempotency Key, 결과 종류, 현재 시각 |
| Output | 예약(ID, 만료 시각) 또는 한도 거부, 확정 후 사용 수, 남은 횟수, 다음 가능 시각(다음 날 00:00 현지) |
| Failure / Exception | `RECOGNITION_LIMIT_EXCEEDED` |
| Dependencies | EBR-SHARED-001, 003 |
| Rules | ① 예약 가능 조건 : 사용 수 + 예약 수 < Limit (BR-MEAL-027, ADR-009). 사용 수는 Limit을 넘지 않는다. ② 확정 : 결과 정상·음식 없음 → 사용 수 + 1, 예약 − 1. 서비스 오류·시간 초과 → 예약 − 1만 (BR-MEAL-028, WA-25). ③ 예약 만료 2분, 만료 예약은 반환(사용 수 미증가) (data-architecture.md 4.3절). ④ 하루 = 요청 시점 User 기기 시간대 00:00 ~ 24:00, 날짜가 바뀌면 0부터 (BR-MEAL-029, WA-22). ⑤ 같은 (Account, Idempotency Key)의 재요청은 새 예약을 만들지 않고 이전 예약·결과를 돌려준다 (SEC-API-004 ③). ⑥ AI를 부르지 않는 요청(조회, 삭제, 식사 일시만 수정, 저장, Direct Entry, 비례 재계산)은 대상이 아니다. ⑦ 남은 횟수 = Limit − 사용 수 − 예약 수 (0 미만이면 0). |
| States | 예약 : 활성 / 확정 / 반환 (상태 없는 사용 수는 증가만) |
| Events | RecognitionLimitReached(EV-14) |
| Related Requirements | FR-MEAL-012, FR-MEAL-020 |
| Related Use Cases | UC-MEAL-001 E5, UC-MEAL-003 E1 |
| Related Scenarios | SCN-ERR-MEAL-003 |
| Priority | Must |
| Acceptance Criteria | ① 사용 29 + 예약 1, Limit 30 → 예약 거부 `RECOGNITION_LIMIT_EXCEEDED`. ② 서비스 오류로 확정 → 사용 수 변화 없음. ③ 음식 없음으로 확정 → 사용 수 + 1. ④ 현지 날짜가 바뀌면 남은 횟수 30. ⑤ 같은 Idempotency Key 재예약 → 같은 예약 ID. |

## EBR-QUOTA-002 Daily AI Call Cap (전체 하루 AI 호출 상한)

| 항목 | 내용 |
|---|---|
| Layer | EBR |
| Application / Module | backend / quota |
| Description | 모든 User 합산 하루 AI 호출 수(AG-11)의 상한 판정. 기본 비활성. |
| Actor / Permission | Server 내부 (User 요청 처리 중) |
| Input | Asia/Seoul 날짜, 상한 설정값(0 = 비활성), 전체 사용 수 + 예약 수 |
| Output | 허용 / 거부, 전체 사용 수 |
| Failure / Exception | `AI_DAILY_CAP_REACHED` |
| Dependencies | EBR-QUOTA-001 |
| Rules | ① 상한 활성 시 전체 사용 수 + 예약 수 < 상한일 때만 허용 (BR-MEAL-030, WA-38). ② 비활성(0)이면 항상 허용하고 사용 수만 집계 (비용 확인, NFR-OPER-003). ③ 하루 기준 Asia/Seoul (WA-49). ④ 확정·반환 규칙은 EBR-QUOTA-001 ②③과 같다. ⑤ 도달 시 User 처리는 Recognition Limit 도달과 같다 (Direct Entry). |
| Events | DailyAICallCapReached(EV-15) |
| Related Requirements | FR-MEAL-012, FR-MEAL-020 |
| Related Use Cases | UC-MEAL-001 |
| Related Scenarios | SCN-ERR-MEAL-003 |
| Priority | Should |
| Acceptance Criteria | ① 상한 100, 전체 99 + 예약 1 → `AI_DAILY_CAP_REACHED`. ② 상한 0 → 항상 허용. |
