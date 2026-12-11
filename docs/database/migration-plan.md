# 초기 Migration 계획 (Alembic)

- 작성 : TASK-00000010 (2026-12-12)
- 지침서 14절. 실제 Migration 코드는 개발 TASK(공통 기반 10-05 및 Module별 IA/FD)가 작성한다. 운영 적용 절차(Backup → `migrate` 실행 → 확인)는 운영 설계 TASK-00000012의 Schema 변경 Runbook이 다룬다. 배포 Script에는 Migration을 넣지 않는다 (TASK-00000011 범위 밖).
- 도구 : Alembic 1.20.1 + SQLAlchemy 2.1.10 + psycopg 3.3.10 (ADR-003, technology-stack.md). 실행 주체 : `migrate` Container, `migration_owner` 계정(SI-02).

## 1. 원칙

| 원칙 | 내용 |
|---|---|
| Migration으로만 변경 | 모든 Schema·권한·정리 함수 변경은 Alembic Revision으로만 한다. Application 기동 시 자동 Migration 하지 않는다 (`api`는 `app_rw`라 DDL 불가) |
| Revision 하나 = 한 목적 | 아래 2절 순서. Module(Schema)별로 Revision을 나눠 Module 개발 TASK가 자기 Revision을 소유한다 |
| 이름 고정 | Table·Constraint·Index 이름은 [tables/](tables/) 정의 그대로. SQLAlchemy `MetaData(naming_convention=...)`는 이 문서의 이름 규칙(`pk_`, `fk_`, `uq_`, `ck_`, `ix_`)과 같게 설정하되, 30자 제한 때문에 Constraint 이름은 모델에 명시한다 |
| Version Table | `platform.alembic_version` (`version_table_schema='platform'`) |
| 하위 호환 | 되돌리기(BR-OPS-008 Database 호환 확인)를 위해 운영 중 변경은 Expand → Migrate → Contract 3단계로 나누고, 이전 Release Image가 새 Schema에서 동작해야 한다 (4절) |
| Downgrade | 초기 Revision은 Downgrade를 작성한다 (sandbox·Test 재생성용). 운영 Database에서 데이터 삭제를 일으키는 Downgrade는 실행하지 않는다 — 되돌리기는 Backup 복원 Runbook |
| 데이터 없는 Seed | 초기 Revision은 업무 데이터 Seed를 넣지 않는다 (Goal 기본값은 Account 생성 Use Case, 설정값은 env) |

## 2. 초기 Revision 순서

```mermaid
flowchart TB
    R1["0001 schemas_and_grants_base<br/>Schema 5개 · 기본 권한"]
    R2["0002 platform_tables<br/>background_job · audit_record · rate_limit_counter<br/>purge_expired_audit()"]
    R3["0003 identity_tables<br/>account 외 11개 · purge_expired_deletion_record()"]
    R4["0004 profile_tables<br/>daily_calorie_goal · goal_change"]
    R5["0005 meal_tables<br/>meal_photo · meal_record · draft 외"]
    R6["0006 quota_tables<br/>daily_ai_call_usage · daily_recognition_usage · recognition_reservation"]
    R7["0007 ops_readonly_grants<br/>운영 조회 계정 권한 (SI-17)"]
    R1 --> R2 --> R3 --> R4 --> R5 --> R6 --> R7
```

| Revision | 만드는 것 | 권한 | 담당 기능 (개발 TASK) |
|---|---|---|---|
| `0001_schemas_and_grants_base` | Schema `identity`, `profile`, `meal`, `quota`, `platform` (소유 `migration_owner`). `app_rw`에 Schema `USAGE`. `public` Schema의 `CREATE` 회수. `platform.alembic_version` 위치 지정 | 계정(Role) 생성·비밀번호는 `db` 초기화 Script(TASK-00000011)가 먼저 만든다. Migration은 권한만 준다 | 10-05 |
| `0002_platform_tables` | `background_job`, `audit_record`, `rate_limit_counter` + Index. 함수 `platform.purge_expired_audit()` (`SECURITY DEFINER`, `search_path` 고정, 하한 365일) | `app_rw` : `background_job`·`rate_limit_counter` DML, `audit_record` SELECT·INSERT, 함수 EXECUTE | 10-07, 10-09, 10-10 |
| `0003_identity_tables` | `account` → `account_consent`, `account_deletion_step` → `login_session` → `email_link`, `reauth_grant` → `web_sns_verification`, `sns_registration_ticket`, `used_sns_credential`, `web_form_token` → `identity_cleanup_task`, `account_deletion_record`. 함수 `identity.purge_expired_deletion_record()` (하한 365일) | `app_rw` : DML, `account_deletion_record` SELECT·INSERT, 함수 EXECUTE | 21-01 ~ 21-12 |
| `0004_profile_tables` | `daily_calorie_goal` → `goal_change` | `app_rw` : DML | 22-01, 22-02 |
| `0005_meal_tables` | `meal_photo` → `meal_record` (FK `fk_meal_record_meal_photo`) → `food_item` → `meal_recording_draft` → `draft_food_item` → `correction_preview` → `preview_food_item` → `meal_cleanup_task` → 마지막에 순환 FK `fk_meal_photo_meal_record` 추가 (`ALTER TABLE`) | `app_rw` : DML | 23-01 ~ 23-09 |
| `0006_quota_tables` | `daily_ai_call_usage` → `daily_recognition_usage` → `recognition_reservation` (복합 FK 2개) | `app_rw` : DML | 24-01 ~ 24-04 |
| `0007_ops_readonly_grants` | `ops_readonly`에 Schema `USAGE`, [data-classification.md](data-classification.md) 3절의 Table·열 단위 SELECT | `ops_readonly` 계정이 없는 환경(sandbox)에서는 건너뛴다 (조건 : 설정값 `DB_OPS_READONLY_ROLE` 존재) | 81 (운영 Script), OQ-SECARCH-010 |

- 의존 순서 : 개발 TASK 순서(dependencies.md 3절 : 10-xx → 21 → 22 → 24 → 23)와 다르게 meal(0005)을 quota(0006)보다 먼저 두어도 Schema 사이 FK가 없으므로 문제 없다. Revision 번호는 "생성 순서"이며 개발 TASK가 다른 순서로 만들면 `down_revision`만 맞춘다.
- 각 Revision은 Table 생성과 같은 Revision에서 `GRANT`까지 마친다 (권한 누락 기간 없음).

## 3. Revision별 확인 (Migration 테스트)

| 확인 | 방법 (TEST.md 종류 : Integration, testcontainers Postgres) |
|---|---|
| `upgrade head` → `downgrade base` → `upgrade head` 반복 성공 | sandbox·CI |
| 모든 Constraint·Index 이름이 tables/ 정의와 같다 | `information_schema`·Catalog 조회 결과를 문서 목록과 대조하는 테스트 |
| `app_rw`로 DDL·`audit_record` UPDATE/DELETE 실패 | TEST-SEC-032, TEST-SEC-067 |
| 정리 함수가 365일 미만 행을 지우지 않음 | TEST-SEC-067 |
| `ops_readonly`로 Hash Column SELECT 실패 | TEST-SEC-040 보강 |
| Alembic `autogenerate` 결과가 빈 Diff (모델 ↔ Migration 일치) | CI |

## 4. 운영 중 Schema 변경 규칙 (Expand / Contract)

| 변경 | 순서 | 비고 |
|---|---|---|
| NOT NULL Column 추가 | ① NULL 허용 Column 추가 (Release N) → ② Application이 값 기록 + Backfill Revision → ③ NOT NULL·CHECK 적용 (Release N+1) | 이전 Image가 Column을 몰라도 동작 |
| CHECK·UNIQUE 추가 | ① 기존 데이터 위반 조회 Query로 0건 확인 → ② 정리 Revision → ③ Constraint 추가 (PostgreSQL은 `NOT VALID` 추가 후 `VALIDATE` 가능 — 제품 의존) | |
| Column·Table 이름 변경 | 새 이름 추가 → 양쪽 쓰기 → 읽기 전환 → 이전 이름 삭제 (최소 2 Release) | `platform.audit` → `audit_record`처럼 출시 전 확정이 원칙 |
| Column 삭제 | Application이 읽지 않는 Release 배포 후 다음 Release에서 삭제 | 되돌리기 호환 (BR-OPS-008) |
| 허용 값(CHECK) 확장 | 값 추가는 바로 가능. 값 제거는 데이터 정리 후 | 상태 코드 |
| 큰 Table Index 추가 | 운영 Database에서는 잠금이 짧은 방식(PostgreSQL `CREATE INDEX CONCURRENTLY`, Transaction 밖 Revision)으로 | 제품 의존 |
| 암호화 도입 (2절 재검토 계기) | Expand : 암호문·Blind Index Column 추가 → Backfill Job → 읽기 전환 → Contract : 평문 Column 삭제 | data-classification.md 2절 |

- 운영 적용 전 Backup, 적용 후 Health·Smoke 확인, 실패 시 Backup 복원 판단은 TASK-00000012 Runbook.
- 되돌리기(이전 Image 기동) 가능 여부는 Release Package에 "최소 호환 Schema Revision"을 기록해 배포 Script가 확인한다 (BR-OPS-008, `ROLLBACK_INCOMPATIBLE`) — 기록 방식은 TASK-00000011.
