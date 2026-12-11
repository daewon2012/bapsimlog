# Database 설계 Open Questions

- 작성 : TASK-00000010 (2026-12-12)
- 사용자에게 새로 물을 질문은 없다 (모두 설계 결정 또는 다른 문서·TASK의 동기화 항목). 기능 설계·보안 문서를 이 TASK에서 고치지 않고 여기 기록한다 (지침서 2절).

## 1. 이 TASK에서 결정한 질문

| ID | 질문 | 결정 | 반영 위치 | Status |
|---|---|---|---|---|
| OQ-FEAT-006 | 범용 Idempotency 저장소(Table)가 필요한가 | **두지 않는다.** `Idempotency-Key`를 받는 API(22 ~ 25, 39)는 모두 AI 호출을 거치며, 재전송 수렴은 `quota.recognition_reservation`의 `uq_recog_resv_idem_key`(예약·결과 반환)와 `meal.correction_preview`의 `uq_corr_preview_idem_key`(이전 Preview 반환)로 충분하다. 그 밖의 쓰기는 Domain Key로 멱등이다 : 저장 `uq_meal_record_source_draft`, 삭제(없으면 성공), Goal(같은 값 재저장), Account 등록(UNIQUE 수렴), Job(Handler 멱등). 응답 본문 Cache가 필요한 새 API가 생기면 그때 `platform` Table을 ADR로 추가한다 | README 2절, tables/quota.md, tables/meal.md, constraints.md 1절 | Closed |
| OQ-SECARCH-010 (Database 부분) | 운영 조회용 읽기 전용 계정(SI-17)과 관리 명령 `revoke-sessions`의 Database 지원 | `ops_readonly` 권한 확정 : 지정 Table·열 단위 SELECT, Credential Table·Hash Column 제외 (data-classification.md 3절, migration-plan.md `0007`). `revoke-sessions`는 `login_session` `revoked_reason = 'OPERATOR_REVOKED'` + `ix_login_session_acct_status`(AP-OPS-006). 남은 일 : SI-17 Secret 목록 등록(OQ-DB-005), 관리 명령 Feature 추가(TASK-00000015 / 기능 설계 보완) | data-classification.md 3절, tables/identity.md | Database 부분 Closed |
| OQ-DOMAIN-009 | Account Deletion Record 보관 기간 | 보안 정책 결정(1년, Backup 14일 이전 삭제 금지)을 하한 고정 정리 함수로 구현 | tables/identity.md, data-classification.md 3·4절 | Closed (반영) |
| features 4.2절 `DRAFT_TTL_HOURS` | 상수로 둘지 설정으로 둘지 | 설정값(기본 6, 상한 24 — 기동 시 검사). Database는 `meal_recording_draft.expires_at`에 계산 결과만 저장 | tables/meal.md | Closed |
| data-protection-design.md 7절 | Recognition Usage 일별 행 보관 | 90일 | tables/quota.md | Closed |
| SEC-DATA-006 | Cleanup Task 보관 | 완료 후 30일 | tables/identity.md, tables/meal.md | Closed |

## 2. 남은 질문 · 동기화 요청

| ID | 질문 / 요청 | 결정 주체 | 현재 처리 | 영향 | Status |
|---|---|---|---|---|---|
| OQ-DB-001 | monitoring-design.md·security-controls.md(CTRL-LOG-002)·common-foundation.md의 `platform.audit` 이름을 `platform.audit_record`로 맞출지 (`AUDIT`은 일부 Database의 예약어 — 지침서 7절) | 보안 아키텍처 문서 갱신 (TASK-00000015 또는 후속) | Database 설계는 `audit_record` 사용 | 문서 동기화만 | Open |
| OQ-DB-002 | IA-IDENTITY-008 Data Mapping에 Account Deletion 진행 기록(`account_deletion_step`, ABR-IDENTITY-016 Flow 2 "완료 Context 기록")을 추가 | 기능 설계 보완 (TASK-00000015) | Account Aggregate 내부 하위 Table로 설계 | IA Gateway 구현 | Open |
| OQ-DB-003 | 보존 정리용 Port Method가 기능 설계에 없다 : `MealRecordingDraftRepository.delete_ended_before`(끝난 Draft, 약 24시간), `IdentityCleanupTaskRepository`·`MealCleanupTaskRepository.delete_completed_before`(30일), `RecognitionUsageRepository.delete_usage_before`(90일)·`delete_settled_reservations_before`(2일), `AiCallUsageRepository.delete_before`(1년), CF-11 Job 정리(`DONE` 7일·`EXHAUSTED` 30일), CF-12 카운터 정리. 이 설계에서 정한 보존 값(끝난 Draft 24시간, 예약 2일, AI 사용 1년, Job 7일·30일)을 data-protection-design.md 7절에 추가 | 기능 설계 보완 + 보안 문서 갱신 (TASK-00000015) | Access Pattern(AP-MEAL-004, AP-ID-035, AP-MEAL-042, AP-QUO-006, 007, 013, AP-PLT-003, 022)과 Index는 준비됨. 주기 작업은 기존 `meal.cleanup`, `identity.credential.purge`, `quota.reservation.reclaim`, CF 1일 작업에 붙이는 것을 권장 | 개발 TASK 완료 조건 | Open |
| OQ-DB-004 | Web Form Token(identity-access-design.md 2절 : Hash + 용도 + 대상, 30분, 1회)의 Repository Port가 기능 설계에 없다 | 기능 설계 보완 (IA-IDENTITY-006, ABR-IDENTITY-019 정리) | `identity.web_form_token` Table, AP-ID-030·031 | 21-04, 21-05, 21-11 Web 페이지 | Open |
| OQ-DB-005 | Secret 목록 갱신 : SI-17 운영 조회 계정 비밀번호(제안 상태), `UNLINK_VALUE_ENCRYPTION_KEY`(features dependencies.md 4.2절 추가 후보, `reauth_grant.encrypted_unlink_value` 암호화 Key — SI 번호 없음, SI-18 제안) | 보안 문서 갱신 (secrets-management.md, secret-controls.md), 배포 설계(TASK-00000011)가 env Key 이름 반영 | Database 설계는 논리 이름만 사용 | Secret 주입·교체 절차 | Open |
| OQ-DB-006 | Operator가 Cleanup Task를 `MANUAL_CLOSED`로 바꾸는 쓰기 경로 : CTRL-AUTHZ-008은 identity Task만 정의. meal Task에도 같은 상태·절차를 쓸지, 그리고 쓰기는 backend 관리 명령(`app_rw`)으로 할지 (Database 직접 수정 금지, CTRL-AUTHZ-007) | 운영 설계 TASK-00000012 + 기능 설계 보완 | 두 Task Table 모두 `MANUAL_CLOSED` 허용, 쓰기는 관리 명령 가정 | 운영 Script, AUDIT-OPS-007 | Open |
| OQ-DB-007 | IA-IDENTITY-022 Data Mapping의 `nonce` 원문을 저장하지 않고 `nonce_hash`로 저장해도 되는지 (ID Token의 nonce를 같은 Key로 Hash해 비교) | 기능 설계 확인 (개발 시) | `nonce_hash` (수집 최소화) | IA-IDENTITY-022 구현 | Open |
| OQ-DB-008 | data-architecture.md 1.1절 `platform` Schema의 "Idempotency 기록"을 OQ-FEAT-006 결정에 맞춰 삭제 | Architecture 문서 갱신 | 범용 Table 없음 | 문서 동기화만 | Open |
| OQ-DB-009 | 상세 Health의 "worker 마지막 실행 시각"(common-foundation.md 8절) 저장 위치 — Database Table(heartbeat)로 둘지 Log·Process 상태로 볼지 | 운영 설계 TASK-00000012 | Table 만들지 않음 (근거 Access Pattern 없음) | Health 상세 | Open |
| OQ-DB-010 | Meal Photo Backup 미결(SEC-BACKUP-006) 상태에서 Database만 복원하면 `ATTACHED` 행이 없는 파일을 가리킬 수 있다. 복원 Runbook에서 파일 없는 행 처리(목록·표시 방식) 필요 | 사용자 결정(SEC-BACKUP-006) → 운영 설계 TASK-00000012 | AP-MEAL-015(저장 Key 존재 확인) 재사용 가능 | 복원 절차 | Open |
| OQ-DB-011 | TEST-SEC-061 / CTRL-DATA-005 "삭제 후 Account ID 검색 0건"의 제외 대상에 미완료 Cleanup Task(`account_id`, 완료 후 30일)를 추가 | 보안 문서 갱신 | data-classification.md 5절에 제외 대상 3개 Table 명시 | 테스트 설계 TASK-00000013 | Open |

## 상세

### OQ-FEAT-006

#### Question
범용 Idempotency 저장소(Table)가 필요한지 (features/open-questions.md).

#### Decision
필요 없다. AI 호출 경로는 예약·Preview Table의 (Account, Idempotency Key) UNIQUE가 응답 재생(예약 결과·Preview)을 겸한다. 비AI 쓰기는 Domain Key·조건부 변경으로 멱등이다. 장점 : 응답 본문(C 등급 식사 데이터) 복제 저장이 없고 보존·삭제 대상이 늘지 않는다.

#### Status
Closed

### OQ-DB-003

#### Question
보존 기간 정리를 수행할 Repository Method가 기능 설계에 없다. 정리를 Port 없이 Gateway 내부 작업으로 둘지, Port Method를 추가할지.

#### Recommendation
ABR 정리 Use Case(ABR-IDENTITY-019, ABR-MEAL-016, ABR-QUOTA-004)의 Port에 Method를 추가해 Test에서 FixedClock으로 검증한다 (TEST-SEC-060).

#### Status
Open → TASK-00000015 (개발 TASK 완료 조건에 포함)
