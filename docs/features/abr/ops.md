# ABR — ops (Operator CLI, Major 80)

- 작성 : TASK-00000008 (2026-12-12)
- 입력 : [ebr/ops.md](../ebr/ops.md), [UC-OPS.md](../../use-cases/UC-OPS.md), [deployment-architecture.md](../../architecture/deployment-architecture.md)
- Script 흐름 단위 설계다. 상세 단계·명령·옵션은 배포 설계(TASK-00000011)·운영 설계(TASK-00000012)에서 정한다. 공통 항목 : Layer = ABR, Application / Module = Operator CLI / ops, Actor = Operator, Transaction Boundary = 없음(Host 단위 잠금 파일), Dependencies = Host 운영 기록 파일(SEC-AUDIT-007).

| ID | Use Case | Flow 요약 | EBR Used | Ports Required (역할) | Failure / Exception | Events | Related Requirements | Related Use Cases / Scenarios | Priority | Acceptance Criteria |
|---|---|---|---|---|---|---|---|---|---|---|
| ABR-OPS-001 | Release Package Build | 버전 유일 확인 → backend Image·mobile 정보 Build → 무결성 값 생성 → Package 저장 | EBR-OPS-001 | `PackageStore`, `ImageBuilder` | `RELEASE_VERSION_ALREADY_EXISTS`, Build 실패 | ReleasePackageBuilt | FR-OPS-001, 002 | UC-OPS-001 / SCN-COM-OPS-001, SCN-ERR-OPS-001, 002 | Must | ① 같은 버전 재실행 → 중단, 기존 Package 보존. |
| ABR-OPS-002 | Server System Deployment | 대상 env 선택 → 잠금 → 사전 점검(최초 배포 포함) → 복사 → 무결성 확인 → Pub·Stage는 Verification Record 확인 → 설치·기동 → Health 확인 → 기록 | EBR-OPS-001, 002 | `HostAccess`, `DeploymentLog` | `PACKAGE_INTEGRITY_MISMATCH`, `VERIFICATION_RECORD_REQUIRED`, `VERSION_ALREADY_DEPLOYED`, `DEPLOYMENT_IN_PROGRESS`, Health 시간 초과 | ServerSystemDeployed, DeploymentFailed | FR-OPS-003 ~ 005, 007 | UC-OPS-002 / SCN-COM-OPS-002, SCN-ERR-OPS-003, 004 | Must | ① `--dry-run`은 Host를 바꾸지 않는다. ② 실패 시 이전 Container 유지 또는 되돌리기 안내. |
| ABR-OPS-003 | Deployment Rollback | 잠금 → 직전 정상 버전 확인 → Database 호환 확인 → 이전 Image 기동 → Health → 기록 | EBR-OPS-002 | `HostAccess`, `DeploymentLog` | `NO_PREVIOUS_VERSION`, `ROLLBACK_INCOMPATIBLE`, `DEPLOYMENT_IN_PROGRESS` | DeploymentRolledBack | FR-OPS-006, 007 | UC-OPS-003 / SCN-COM-OPS-003 | Must | ① 직전 정상 기록 없으면 아무것도 바꾸지 않는다. |
| ABR-OPS-004 | Service Health Verification | Container·`/health`·상세 Health(내부 명령)·버전 일치·대표 기능(Smoke)·외부 연동·최근 Log 오류 확인 → Test Host 모두 통과 시 Verification Record | EBR-OPS-001 | `HostAccess`, `PackageStore` | `VERIFICATION_FAILED` | ReleasePackageVerified | FR-OPS-008 | UC-OPS-004 / SCN-COM-OPS-004 | Must | ① 한 항목 실패 → 기록 없음, 실패 항목 보고. |
| ABR-OPS-005 | Mobile App Internal Test Distribution | Release 버전으로 Android AAB·iOS IPA Build(서명) → Play Console 내부 테스트 / TestFlight 업로드 → 결과 기록 | - | `AppDistribution` | 서명·업로드 실패 → Operator 수동 대응 | - | FR-OPS-009, FR-COM-003 | UC-OPS-005 / SCN-COM-OPS-005, SCN-MOBILE-OPS-001 | Must | ① 최소 지원 App 버전 변경 시 `MIN_SUPPORTED_APP_VERSION` 갱신 절차가 함께 안내된다. |

## Port (역할) 정의

| Port | 역할 | 구현 (IA) |
|---|---|---|
| `PackageStore` | 개발 PC `src/dist/`의 Release Package·무결성 값·Verification Record 읽기·쓰기 | IA-OPS-001 |
| `ImageBuilder` | backend Image Build·저장 | IA-OPS-001 |
| `HostAccess` | 대상 Host 복사·명령 실행 (ssh) | IA-OPS-002 |
| `DeploymentLog` | Host 배포 기록·잠금 파일 | IA-OPS-002 |
| `AppDistribution` | Play Console / App Store Connect 업로드 | IA-OPS-001 (CLI 도구 호출) |
