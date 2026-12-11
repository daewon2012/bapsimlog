# EBR — ops (Release Operations, BC-06)

- 작성 : TASK-00000008 (2026-12-12)
- 기준 : [aggregates.md](../../domain/aggregates.md) AG-12, AG-13, [business-rules.md](../../domain/business-rules.md) BR-OPS-001 ~ 008, [state-transition.md](../../domain/state-transition.md) 8, 9절
- BC-06은 Application이 아니라 배포·운영 Script(`src/deploy/`, `src/script/operation/`)로 구현한다 ([application-architecture.md](../../architecture/application-architecture.md) 1절). 아래 규칙은 Script의 사전 점검 함수로 구현하고 상세는 배포 설계(TASK-00000011)에서 정한다. TASK ID는 Major 80 / 81 (README 3.3절).

## EBR-OPS-001 Release Package 규칙

| 항목 | 내용 |
|---|---|
| Layer | EBR |
| Application / Module | Operator CLI / ops |
| Description | Release Package(AG-12)의 버전 유일성, 무결성 일치, Verification Record 생성 조건. |
| Actor / Permission | Operator |
| Input | Release 버전, 기존 Package 목록, 무결성 값(생성 시 / 복사 후), 확인 항목 결과 |
| Output | 생성 허용, 설치 허용, Verification Record 생성 여부, 상태 `BUILT` / `VERIFIED` |
| Failure / Exception | `RELEASE_VERSION_ALREADY_EXISTS`, `PACKAGE_INTEGRITY_MISMATCH`, `VERIFICATION_FAILED` |
| Dependencies | 없음 |
| Rules | ① 같은 버전 재생성 금지, 한 Release는 패키지 하나 (BR-OPS-001). ② 복사 후 무결성 값이 같을 때만 설치 (BR-OPS-002). ③ Test Host 확인 모든 항목 통과 시에만 Verification Record (BR-OPS-007). |
| States | `BUILT`, `VERIFIED` |
| Events | ReleasePackageBuilt(EV-21), ReleasePackageVerified(EV-22) |
| Related Requirements | FR-OPS-001, FR-OPS-002, FR-OPS-008 |
| Related Use Cases | UC-OPS-001, UC-OPS-004 |
| Related Scenarios | SCN-COM-OPS-001, SCN-ERR-OPS-002, SCN-ERR-OPS-004 |
| Priority | Must |
| Acceptance Criteria | ① 있는 버전으로 Build → `RELEASE_VERSION_ALREADY_EXISTS`. ② 무결성 값 1 byte 다름 → 설치 중단. |

## EBR-OPS-002 Deployment Run 규칙

| 항목 | 내용 |
|---|---|
| Layer | EBR |
| Application / Module | Operator CLI / ops |
| Description | Deployment Run(AG-13)의 시작 조건과 상태 전이 (배포·되돌리기). |
| Actor / Permission | Operator |
| Input | 대상 Host 역할(test / stage / pub), 설치할 버전, 운영 중 버전, Verification Record, 진행 중 Run 여부, 직전 정상 버전, Database 호환 정보 |
| Output | Run 시작 허용, 상태 `IN_PROGRESS` / `SUCCEEDED` / `FAILED` / `CANCELLED` |
| Failure / Exception | `VERIFICATION_RECORD_REQUIRED`, `VERSION_ALREADY_DEPLOYED`, `DEPLOYMENT_IN_PROGRESS`, `NO_PREVIOUS_VERSION`, `ROLLBACK_INCOMPATIBLE`, `DEPLOYMENT_ALREADY_ENDED` |
| Dependencies | EBR-OPS-001 |
| Rules | ① Pub·Stage는 `VERIFIED` Package만 (BR-OPS-003). ② 같은 버전 운영 중이면 중단 (BR-OPS-004). ③ Host별 `IN_PROGRESS` 최대 1개 (BR-OPS-005). ④ 되돌리기는 직전 `SUCCEEDED` 버전이 있을 때만 (BR-OPS-006), Database 비호환이면 중단 (BR-OPS-008). ⑤ 끝난 Run은 바뀌지 않는다. |
| States | `IN_PROGRESS`, `SUCCEEDED`, `FAILED`, `CANCELLED` |
| Events | ServerSystemDeployed(EV-23), DeploymentFailed(EV-24), DeploymentRolledBack(EV-25) |
| Related Requirements | FR-OPS-003 ~ 007 |
| Related Use Cases | UC-OPS-002, UC-OPS-003 |
| Related Scenarios | SCN-COM-OPS-002, SCN-COM-OPS-003, SCN-ERR-OPS-003 |
| Priority | Must |
| Acceptance Criteria | ① `BUILT` Package를 Pub에 배포 → `VERIFICATION_RECORD_REQUIRED`. ② 같은 Host에 동시 실행 → 두 번째 `DEPLOYMENT_IN_PROGRESS`. ③ 직전 정상 기록 없음 → `NO_PREVIOUS_VERSION`. |
