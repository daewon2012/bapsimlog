# 데이터베이스 설계 완료 (TASK-00000010)

- 작성 : 2026-12-12
- 지침서 : `.ai/templates/templates/app/docs/database.md`
- 결과 위치 : `docs/database/`

## 결과 요약

| 항목 | 결과 |
|---|---|
| Schema | Module별 5개 : identity 12, profile 2, meal 8, quota 3, platform 3 = Table 28개, Column 255개 (intake는 Table 없음 — 읽기 전용 Gateway) |
| Constraint·Index | 이름 붙은 객체 222개 (모두 30자 이하), FK 16개, Index 72개 — 모든 UNIQUE·FK·CHECK에 위반 시 처리·오류 코드 (constraints.md) |
| Access Pattern | AP 96개 (ID 37, PRO 4, INT 4, MEAL 42, QUO 13, PLT 22, OPS 6). Index가 참조하는 AP 82개, 나머지 14개는 PK·INSERT 패턴 (traceability.md 3절) |
| ERD | 전체 + Schema별 `erDiagram` 6개, Domain 관계 대응표 (erd.md) |
| 데이터 보호 | 모든 Column에 등급(R/C/I/P), 계정별 권한 행렬(`migration_owner` / `app_rw` / `ops_readonly`), 보존·파기 표 (data-classification.md) |
| Migration | Alembic Revision 0001 ~ 0007 계획, Migration Test, Expand/Contract 규칙 (migration-plan.md, 코드 없음) |
| 추적 | Domain→Table, BR→Constraint, Port→AP→Table, Index→AP, 보안 결정→DB (traceability.md) |

## 문서

README, erd, tables/(identity, profile, meal, quota, platform), constraints, access-patterns, data-classification, migration-plan, traceability, open-questions

## 주요 결정
- PostgreSQL 단일 Database, Module별 Schema, Schema 간 FK 없음 (Module 경계, Account 삭제 순서 — README 7절 예외 기록)
- ID UUIDv7, `public_id` 없음, Soft Delete(`deleted_at`) 없음. 시각은 UTC `TIMESTAMP WITH TIME ZONE`, 식사 날짜는 `meal_at` + `meal_time_zone` + `meal_on`(기록 지역 날짜), 사용량 날짜는 Asia/Seoul `usage_on` (WA-22, WA-44)
- 원자적 저장 : `uq_meal_record_source_draft` + Meal Photo `TEMPORARY → ATTACHED` 조건부 변경, 한 Transaction (ADR-008)
- 사용량 : `recog_usage` 조건부 UPDATE(`used + reserved < limit`), 예약 `recog_resv` (ADR-009), 일일 AI Call Cap `ai_call_usage`
- Credential : Session·Link·Ticket은 HMAC-SHA256 `BINARY(32)`만 저장 (SI-08, SI-09), 비밀번호 Argon2id, 해제 값만 앱 암호화(`encrypted_unlink_value`). C 등급 Column은 Database 암호화 없음, Masking은 Database 밖
- Audit : `platform.audit_record` (예약어 회피) — `app_rw`는 INSERT·SELECT만, 삭제는 365일 하한 고정 SECURITY DEFINER 정리 함수만
- **OQ-FEAT-006 Closed** : 범용 Idempotency Table 없음 → `uq_recog_resv_idem_key`, `uq_corr_preview_idem_key` + Domain Key 멱등
- OQ-SECARCH-010 Database 부분 : `ops_readonly` 열 단위 SELECT(Hash·Credential 제외), `revoked_reason = 'OPERATOR_REVOKED'`
- 보존 : 끝난 Draft 약 24시간, 예약 2일, Recognition Usage 90일, AI Call 사용량 1년, Job `DONE` 7일·`EXHAUSTED` 30일, Cleanup Task 완료 후 30일, Email Link 생성 후 8일, Audit·Deletion Record 1년 (WA-13, WA-40, WA-47)
- Account 삭제 : profile → meal → quota 단계(`acct_del_step`) 후 identity 삭제, 고아 검사 (data-classification.md 5절)

## Assumptions
- `DRAFT_TTL_HOURS`는 설정값(기본 6, 상한 24)
- 운영자 Cleanup Task 종료·세션 폐기는 backend 관리 명령(`app_rw`)으로 수행, Database 직접 수정 없음
- SNS nonce는 원문 대신 Hash 저장 (OQ-DB-007)
- 제품 고유 기능(SKIP LOCKED, ON CONFLICT, SECURITY DEFINER, 열 단위 권한, jsonb, NULLS DISTINCT)은 README 제품 의존 목록에 기록하고 사용

## Open Questions (open-questions.md)
- 사용자에게 새로 물을 질문 없음 → open-request.md 작성하지 않음
- OQ-DB-001 ~ 011 : 다른 문서·TASK 동기화 (audit_record 이름, IA-IDENTITY-008 Mapping, 보존 정리 Port Method, Web Form Token Port, SI-17·SI-18 Secret, MANUAL_CLOSED 쓰기 경로, nonce Hash, data-architecture Idempotency 항목, worker Heartbeat, Meal Photo Backup 복원, TEST-SEC-061 제외 대상)

## 완료 조건 (지침서 21절) 확인
- [x] `docs/database/`에 Deliverables 문서 모두 작성
- [x] 모든 Aggregate·Entity가 Table에 매핑, ERD가 Domain 모델과 일치 (erd.md 대응표, traceability.md 1절)
- [x] 모든 Table에 PK, 같은 Schema 참조는 FK와 삭제 동작. Schema 간 참조는 FK 없음을 예외로 기록하고 Application 보장
- [x] Domain 유일성·필수·범위 규칙 → Constraint 또는 Application 보장 (traceability.md 2절, constraints.md 4절)
- [x] 모든 UNIQUE·FK·CHECK에 오류 코드 (누락 0)
- [x] 모든 Port Method·IA 목록 조건 → Access Pattern, 모든 Index → Access Pattern (참조 누락 0)
- [x] Constraint 오류 코드·입력 값이 api-catalog·EBR·IA와 일치
- [x] 목록 Access Pattern마다 Paging·정렬 키 (access-patterns.md 1절)
- [x] 공유 입력 검증 값을 Table 정의에 기록
- [x] 민감정보 분류, Tenant(Account) 격리, 감사, 보존·파기 반영
- [x] 제품 고유 타입·문법 : 논리 타입 사용, 불가피한 제품 기능은 의존 목록으로 기록
- [x] 미결 사항을 `open-questions.md`에 기록

## 검증
- Script 검사 : Table 28, Column 255, 이름 객체 222 — 30자 초과 0, 등급 없는 Column 0, 오류 코드 없는 Constraint 0, 정의 안 된 AP 참조 0, Table에 없는 Index 참조 0, 정의 안 된 이름 참조 0 (수정 이력 언급 1건 제외)
- 모든 다이어그램은 `mermaid` Code Block
- 민감정보 검사 : IP·Host·Email 주소·Key·비밀번호·Token 값 없음 (이름·논리 Key 이름만 사용)
- 템플릿(`.ai/templates/`) 수정 없음, 코드 작성 없음
