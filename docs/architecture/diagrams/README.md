# 밥심로그 Architecture 다이어그램 (Top-down)

- 작성 : TASK-00000007 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/architecture.md` 16절
- 상위 다이어그램의 요소 이름(예 : `backend`, `api`, `worker`, `edge`, `db`, `meal-photos`, `mobile`)은 하위 다이어그램에서 같은 이름으로 다시 나타난다. Host는 역할 이름만 쓰고 주소·계정·Secret은 넣지 않는다.

| 순서 | 파일 | 수준 | 설명 |
|---|---|---|---|
| 1 | [01-system-context.mmd](01-system-context.mmd) | 시스템 전체 | 밥심로그를 하나의 상자로 두고 User·Operator·Browser와 외부 시스템(AI, SNS, Email, App Distribution Platform, OS, Backup) 관계 |
| 2 | [02-containers.mmd](02-containers.mmd) | Application | mobile, edge, backend(api·worker), db, meal-photos와 외부 시스템, 통신 방식 |
| 3 | [03-context-map.mmd](03-context-map.mmd) | Domain | backend Module(identity·profile·meal·quota·intake)과 Context 관계, Event·Port, ACL |
| 4 | [04-components-backend.mmd](04-components-backend.mmd) | Application 내부 | backend의 EBR / ABR / IA / FD 계층, 주요 Port·Gateway |
| 4 | [04-components-mobile.mmd](04-components-mobile.mmd) | Application 내부 | mobile의 EBR / ABR / IA / FD 계층, Port·Gateway |
| 5 | [05-sequence-uc-meal-001.mmd](05-sequence-uc-meal-001.mmd) | 동작 | UC-MEAL-001 Meal Recording : 업로드 → 한도 예약 → AI 인식 → 확정 → 원자 저장 |
| 5 | [05-sequence-uc-meal-003.mmd](05-sequence-uc-meal-003.mmd) | 동작 | UC-MEAL-003 Meal Record Correction : 소유 확인, AI 재계산, version 충돌 판정 |
| 5 | [05-sequence-uc-intake-001.mmd](05-sequence-uc-intake-001.mmd) | 동작 | UC-INTAKE-001 Daily Intake Review : 조회 시 계산 |
| 5 | [05-sequence-uc-intake-002.mmd](05-sequence-uc-intake-002.mmd) | 동작 | UC-INTAKE-002 Monthly Eating Habit Review |
| 6 | [06-deployment.mmd](06-deployment.mmd) | 배포 | 개발 PC Build → Test Host → Pub Host (→ Stage Host), Host별 Container·Port·Backup |
| 7 | [07-security-boundary.mmd](07-security-boundary.mmd) | 보안 개요 | Zone(Z-PUB / Z-EDGE / Z-APP / Z-DATA / Z-EXT / Z-MGMT / Z-BACKUP)별 구성 요소와 외부 진입 지점 |

- Core Subdomain(SD-01 식사 기록, SD-02 섭취 분석)의 핵심 Use Case마다 5번 다이어그램을 하나씩 두었다. UC-MEAL-002(상세 조회), UC-MEAL-004(삭제)는 UC-INTAKE-001과 같은 조회 / 삭제 + 정리 Job 흐름이라 별도 파일을 두지 않았다.
- 7번은 개요다. 인증 흐름·Port 번호·CTRL·데이터 등급은 보안 Architecture(TASK-00000009, `docs/architecture/security/diagrams/`)에서 그리며, Zone 구성이 바뀌면 그 TASK에서 7번도 수정한다.
