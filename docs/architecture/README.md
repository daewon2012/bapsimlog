# 밥심로그 System Architecture

- 작성 : TASK-00000007 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/architecture.md`
- 입력 : `docs/use-cases/`, `docs/scenarios/`, `docs/requirements/`, `docs/domain/`, `docs/security/`, `PLAN/reference/` (decisions.md D-01 ~ D-04, WA-02 ~ WA-57), `PLAN/Flutter_사양.md` (추천, REF-01 ~ 10)
- 기준 우선순위 : 사용자 결정(D) > `PLAN/Require.md` > 작업 가정(WA)

## 1. 설계 요약

```mermaid
flowchart TB
    user([User]) --> mobile[mobile<br/>S1 App · Flutter 3.32.0]
    mobile -->|REST / HTTPS| edge[edge · Caddy]
    subgraph host[Host 1대 · Docker Compose]
        edge --> api[api · backend]
        api --> db[(db · PostgreSQL 18.7)]
        worker[worker · backend] --> db
        api --> photos[(meal-photos)]
    end
    api -->|Adapter| ai[[AI Food Recognition Service]]
    api --> idp[[SNS Identity Provider]]
    api --> mail[[Email 시스템]]
```

| 항목 | 결정 |
|---|---|
| 구조 | **Modular Monolith** backend 1개(Module : identity, profile, meal, quota, intake) + PostgreSQL 1개 + Flutter S1 App. Microservice·Broker·Cache 미도입 (ADR-001) |
| backend | Python 3.14.11, FastAPI 0.167.0(비동기), SQLAlchemy 2.1.10 + psycopg 3.3.10, Alembic 1.20.1 (ADR-002, ADR-003) |
| mobile | Flutter 3.32.0, Riverpod 3.5.0, go_router 18.2.0, dio 5.11.1, 로컬 Database 없음 (ADR-004) |
| 인증 | 자체 인증 : SNS OIDC ID Token Server 검증, Email Argon2id, 불투명 Credential + Server Session (ADR-005, ADR-006) |
| 사진 | Host 파일 Volume, 업로드 시 저장(`TEMPORARY`) → 저장 Transaction에서 `ATTACHED` (ADR-007, ADR-008) |
| Recognition Limit | 예약 → 확정 조건부 UPDATE (ADR-009) |
| AI | `FoodRecognitionPort` + Adapter, 기본 후보 Anthropic `claude-opus-5-5`(설정값, 사용자 확인 Q-54) (ADR-010) |
| 진입점 | Caddy 2.11.9 (자동 TLS) (ADR-011) |
| 메일 | SMTP Adapter + 외부 발송 서비스(제공자 Q-55), sandbox Mailpit (ADR-012) |
| 배경 처리 | 같은 Image `worker` + Postgres Job Table(SKIP LOCKED) (ADR-013) |
| 배포 | Docker Compose(v1 1.29.2 호환) 단일 Host, 모든 Image를 Release Package에 포함, `build-package.ps1` → scp → ssh (ADR-014) |
| 관측 | 구조화 JSON Log, Audit Table, Health Check, 별도 Monitoring Stack 없음 (ADR-017) |
| 저장소 | 단일 Repository : `src/backend`, `src/mobile`, `src/shared/api-contract`, `src/deploy`, `src/script/operation`, `src/tests` (ADR-018) |

## 2. 문서 안내

| 문서 | 단계 | 내용 |
|---|---|---|
| [architecture-drivers.md](architecture-drivers.md) | 1 | 핵심 기능 Driver, 품질 속성 QA-001 ~ 022, 제약 |
| [system-context.md](system-context.md) | 2 | Actor, 외부 시스템, 책임 범위 |
| [application-architecture.md](application-architecture.md) | 3 | Application·Module, 4계층 구성, 통신 방식, API 규칙 |
| [technology-stack.md](technology-stack.md) | 4 | 기술과 정확한 버전, 대안, 근거 |
| [data-architecture.md](data-architecture.md) | 5 | 저장소, ID, 일관성(OQ-DOMAIN-010 해결), 동시성, 보존 |
| [common-foundation.md](common-foundation.md) | 6 | 공통 기반 기능 CF-01 ~ 12 (공통 기능 TASK 입력) |
| [security-overview.md](security-overview.md) | 7 | Zone, 인증, Secret 주입, 외부 노출 지점, SEC 대응 |
| [deployment-architecture.md](deployment-architecture.md) | 8 | 환경, 실행 단위, Topology, Compose v1 규칙, 장애 대응 |
| [observability-architecture.md](observability-architecture.md) | 8 | Log, Metric, Health, 경보 후보 |
| [repository-architecture.md](repository-architecture.md) | 9 | `src/` 구조, 테스트 위치, 명명, 표준 명령 |
| [adr.md](adr.md) | - | ADR-001 ~ 018 |
| [architecture-traceability.md](architecture-traceability.md) | - | QA / Use Case / SEC ↔ 결정·다이어그램 |
| [open-questions.md](open-questions.md) | - | OQ-ARCH-001 ~ 006 |
| [diagrams/README.md](diagrams/README.md) | 16절 | Top-down Mermaid 다이어그램 01 ~ 07 |

## 3. 다음 단계에 넘기는 것

| 단계 | 사용할 내용 |
|---|---|
| 기능 설계 (TASK-00000008) | Module 이름(`{domain}`), 4계층 구성, Port 후보, API 규칙·오류 형식, 공통 기반 기능 |
| 보안 Architecture (TASK-00000009) | Zone·Network 구성, 인증·Session 방식, Secret 주입, SEC 대응표, Rate Limit 구현 위치 |
| Database 설계 (TASK-00000010) | Schema 소유, UUIDv7, 일관성·동시성 방식, 보존 기간 |
| 배포 설계 (TASK-00000011) | Compose 서비스·Network·Volume, v1 호환 규칙, Release Package 구성, Caddy |
| 운영 설계 (TASK-00000012) | worker 주기 작업, Health·Log·경보 후보, Migration(Expand / Contract), Backup 대상 |
| 테스트 설계 (TASK-00000013) | Test Framework, 테스트 위치, Suite Tag, Fake AI·Mailpit |
| 개발 환경 설계 (TASK-00000014) | Python 3.14·uv, Flutter 3.32.0, Docker, macOS(iOS Build), Lock 파일 확정 |
| TASK 생성 (TASK-00000015) | [common-foundation.md](common-foundation.md)의 공통 기능 TASK 후보(10-01 ~ 10-10) |
