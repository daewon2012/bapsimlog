# IA — ops (Operator CLI)

- 작성 : TASK-00000008 (2026-12-12)
- 입력 : [abr/ops.md](../abr/ops.md), [repository-architecture.md](../../architecture/repository-architecture.md)
- Operator CLI는 Script다. IA는 "Script 입력(명령·인자) ↔ 단계"와 "외부 도구 호출 형식"의 경계로만 정의하고, 상세는 배포 설계(TASK-00000011)·운영 설계(TASK-00000012)가 확정한다.
- 접속 정보(Host 주소·계정·Key)는 설정 파일(Repository 밖, Commit 금지)에서 읽고 문서·Log에 쓰지 않는다.

| 항목 | IA-OPS-001 CLI · 개발 PC Adapter | IA-OPS-002 Host Access Adapter |
|---|---|---|
| Layer | IA | IA |
| Application / Module | Operator CLI / ops | Operator CLI / ops |
| Direction / Type | Inbound / Controller (명령 인자 → 단계) + Outbound / Gateway | Outbound / Gateway |
| Description | `build`, `deploy`, `rollback`, `verify`, `distribute` 명령 인자를 해석하고, 개발 PC의 Package 저장·Image Build·App 배포 도구 호출을 맡는다. | 대상 Host로 파일 복사·명령 실행, 배포 기록·잠금 파일 읽기·쓰기 |
| Calls ABR / Implements Port | Calls ABR-OPS-001 ~ 005 / Implements `PackageStore`, `ImageBuilder`, `AppDistribution` | Implements `HostAccess`, `DeploymentLog` |
| Input | 명령 이름, `--version` (Semantic Version), `--target`(설정의 환경 이름), `--yes`(확인 생략 금지 대상 제외) | 환경 이름 → 설정 파일의 접속 정보 |
| Data Mapping | Release Package = `src/dist/{version}/` (Image 파일, Compose 파일, 무결성 값, Verification Record) | 배포 기록 = 버전, 시작·종료 시각, 결과, 이전 버전 |
| Error Mapping | 도구 종료 코드 ≠ 0 → api-catalog.md 4.5절 코드 + 종료 코드 | 접속 실패·Timeout → `HOST_UNREACHABLE`(Script 메시지), 잠금 존재 → `DEPLOYMENT_IN_PROGRESS` |
| FD | FD-OPS-001, FD-OPS-003 | FD-OPS-002 |
| Dependencies | 설정 파일 (CF-01 원칙 준용) | 같음 |
| Related Requirements | FR-OPS-001 ~ 009 | FR-OPS-003 ~ 008 |
| Related Use Cases | UC-OPS-001 ~ 005 | UC-OPS-002 ~ 004 |
| Priority | Must | Must |
| Acceptance Criteria | ① 잘못된 버전 형식 → 실행 전 거부. ② 출력에 접속 정보가 없다. | ① 접속 정보가 Log에 남지 않는다. |
