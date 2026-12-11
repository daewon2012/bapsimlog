# System Architecture Design 완료 (TASK-00000007)

- 작성 : 2026-12-12
- 지침서 : `.ai/templates/templates/app/docs/architecture.md`
- 결과 위치 : `docs/architecture/`

## Architecture Drivers
- 핵심 기능 Driver FD-01 ~ 09 (AI 인식 경로, 원자 저장, Recognition Limit, 조회 시 집계, 자체 인증, Web 안내 페이지, 배경 정리, 1인 배포, Flutter 동등).
- 품질 속성 QA-001 ~ 022 (High 15개, Medium 7개), 측정 기준·출처(NFR·WA) 포함.
- 제약 : TC-01 ~ 06, WA-04, WA-34, WA-05, WA-06, WA-15, WA-17/56, WA-18, BC-03/04, ENV.

## Application 구성
| Application | Platform | 포함 Context | 실행 단위 |
|---|---|---|---|
| backend | Linux Container | BC-01 ~ 05 (Module identity, profile, meal, quota, intake) | `api`, `worker` (같은 Image) |
| mobile | Android 16 / iOS 15+ | backend Client (같은 Module 이름) | Flutter App (S1) |
- BC-06 Release Operations는 배포 Script로 구현 (Application 아님).
- 4계층 배치, Module 의존 규칙(R-MOD-01 ~ 05, import-linter 검사), API 규칙(`/api/v1`, Problem Details, `X-App-Version`, Idempotency-Key, version 충돌) 정의.

## Technology Stack (요약)
| 계층 | 선택 |
|---|---|
| backend | Python 3.14.11, uv 0.13.14, FastAPI 0.167.0, Uvicorn 0.56.0, Pydantic 2.14.4, SQLAlchemy 2.1.10 + psycopg 3.3.10, Alembic 1.20.1 |
| Database | PostgreSQL 18.7 |
| 인증 | PyJWT 2.15.1(OIDC), argon2-cffi 25.1.0, 불투명 Credential |
| AI | Port + Adapter, 기본 후보 anthropic SDK 2.20.0 / `claude-opus-5-5` (설정값, Q-54) |
| mobile | Flutter 3.32.0, flutter_riverpod 3.5.0, go_router 18.2.0, dio 5.11.1, freezed 3.2.5, flutter_secure_storage 11.2.0, camera 0.12.2, image_picker 1.2.4 등 (Dart 3.8 호환 확인) |
| Infra | Docker Compose(v1 호환), Caddy 2.11.9, Mailpit v1.35.0(sandbox), Ubuntu 24.04, linux/amd64(가정) |
| 품질 | Ruff, mypy, import-linter, pytest, testcontainers, flutter_lints, mocktail |
- 버전은 2026-12-12 PyPI·pub.dev·Docker Hub에서 존재 확인. 최종 Lock은 TASK-00000014.

## ADR
ADR-001 ~ 018 (Accepted 16, Proposed 2 : ADR-010 AI 제공자·모델, ADR-012 메일 제공자 — 구조는 확정, 제공자만 사용자 확인).

## 도메인이 넘긴 결정 (OQ-DOMAIN-010)
1. Meal Record + Meal Photo 원자 저장 : Draft를 Server에 보관, 사진은 업로드 시 최종 위치에 `TEMPORARY`로 저장, 저장 요청은 한 Transaction에서 Meal Record INSERT(`source_draft_id` Unique) + Meal Photo `TEMPORARY → ATTACHED` 조건부 UPDATE + Draft `SAVED`. 정리 worker는 `SKIP LOCKED`로 경쟁 (ADR-008).
2. 동시 요청에서 Recognition Limit : 짧은 Transaction의 조건부 UPDATE(`used + reserved < limit`)로 예약 → AI 호출(Transaction 밖) → 결과로 확정/반환, 만료 예약 자동 반환, Idempotency-Key로 이중 차감 방지 (ADR-009).
- 그 밖 : Draft 보관 위치(Server), Event 전달(동기 Handler + DB Outbox), BC-05 결과 미저장, 임시 사진 정리 6시간(상한 24시간 이내), AI 재시도·Timeout 값.

## Data / Common Foundation / Security / Deployment / Observability / Repository
- Data : Postgres 1개·Module별 Schema, UUIDv7, Multi-Tenant 없음, 낙관적 잠금, Cache 없음, UTC 저장, 보존 기간.
- Common Foundation : CF-01 ~ 12 (Configuration, Logging, Error, 인증 기반, Validation, Transaction, Clock/ID, Observability, Audit, 국제화, Background Job, Rate Limit·App 버전) — 추상화 계층·구현 계층·공통 기능 TASK 후보(10-01 ~ 10-10) 포함.
- Security 개요 : Zone(Z-PUB ~ Z-BACKUP) ↔ Container, Network `front`/`back(internal)`, edge만 Port 게시, Secret 서비스별 주입, SEC 대응표.
- Deployment : sandbox/test/stage/pub 차이, Compose v1 호환 규칙, Image 포함 Release Package, 재시작 정책, 외부 연동 Timeout·재시도·Circuit Breaker.
- Observability : JSON Log, Log 기반 Metric, Health(공개 최소/상세 내부), 경보 후보.
- Repository : 단일 Repository, `src/backend/bapsimlog/{domain,application,adapters,infrastructure,main}`, `src/mobile/lib/...`, `src/shared/api-contract`, 테스트 위치·Suite Tag·명명·표준 명령.

## Diagrams
`docs/architecture/diagrams/` : 01, 02, 03, 04(backend, mobile), 05(UC-MEAL-001, UC-MEAL-003, UC-INTAKE-001, UC-INTAKE-002), 06, 07 + README. 상위·하위 요소 이름 일치 확인.

## Open Questions
- 사용자 질문 : Q-53 CPU Architecture, Q-54 AI 제공자·모델, Q-55 메일 발송 서비스 (`open-request.md`).
- 후속 TASK 결정 : OQ-ARCH-004 Meal Photo Backup(TASK-00000012), OQ-ARCH-005 Disk 암호화(TASK-00000011). OQ-ARCH-006(OQ-SEC-008 App 무결성) Closed — 초기 미도입.

## Assumptions
- Host CPU linux/amd64 (Q-53), AI 기본 `claude-opus-5-5` (Q-54), Pub Host는 Test Host와 같은 구성(WA-17), Kakao OIDC 활성화 가능, 재인코딩 사진 장당 0.3 ~ 0.5MB.
- Test·Stage Edge는 EXC-SEC-001 조건에서 HTTP (`EDGE_TLS_MODE=off`).

## Definition of Done (지침서 21절) 확인
| 항목 | 결과 |
|---|---|
| Deliverables 전부 작성 | 통과 (문서 14개 + diagrams 11개 + README) |
| 품질 속성 측정 가능 시나리오·우선순위 | 통과 (QA-001 ~ 022) |
| Application 책임·Platform·Context·4계층 | 통과 (backend, mobile) |
| 기술 선택 버전·대안·근거·ADR | 통과 (technology-stack.md, ADR 18개) |
| Database 종류·ID·Multi-Tenant·일관성 | 통과 |
| 공통 기반 기능 추상화·구현 계층 | 통과 (CF-01 ~ 12) |
| 보안 개요 (신뢰 경계, 인증, Secret, 외부 노출) | 통과 |
| 환경별 배포 구성, 관측 방식 | 통과 |
| Repository·`src/` 구조와 dev.md·TEST.md 일치 | 통과 (대응표 repository-architecture.md 3·4절) |
| Top-down Mermaid 파일, 이름 일치 | 통과 (Mermaid CLI 없음 — 문법은 수동 확인) |
| High QA·SEC 정책·Core Use Case Traceability | 통과 (SEC 전 정책 ID 연결) |
| 미결 사항 open-questions.md | 통과 |

## 검증
- 민감정보 검사 : `docs/architecture/`, `TASKS/TASK-00000007/`에서 IP 주소·SSH 계정·Secret 패턴 0건 (Host는 역할 이름만).
- 용어 : GLOSSARY 공식 용어 사용, 새 용어 4개 추가(backend/mobile, Container 이름, Recognition 예약, Background Job).
- 보안 정책 일치 : Zone 이름·SEC 정책 값(Session 1시간/30일, 임시 사진 상한 24시간 등)을 그대로 사용.
- 우선순위 : D > Require.md > WA 준수 (D-02 S1만, D-03 Macro, D-04 결제 제외).

## 하지 않은 것
- 상세 기능 설계, Table 설계, 배포·운영 Script, 보안 CTRL (이후 TASK).
- Mermaid 렌더링 도구 검증 (개발 PC에 Mermaid CLI 없음).
- Package 의존성 해석(`uv lock`, `flutter pub get`) — TASK-00000014.

## 생성/수정 파일
- 생성 : `docs/architecture/` 전체, `TASKS/TASK-00000007/TASK-00000007.md`, `report.md`, `open-request.md`
- 수정 : `GLOSSARY.md`(용어 추가), `TASKS.md`(TASK-00000007 상태)
