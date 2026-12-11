# FD — Operator CLI (배포·운영)

- 작성 : TASK-00000008 (2026-12-12)
- 입력 : [deployment-architecture.md](../../architecture/deployment-architecture.md), ADR-014, [technology-stack.md](../../architecture/technology-stack.md) 3절
- 상세(Script 이름·인자·순서)는 TASK-00000011(배포), TASK-00000012(운영)에서 확정한다. Host 주소·계정·Key는 문서에 쓰지 않는다.

| 항목 | FD-OPS-001 개발 PC Build 환경 | FD-OPS-002 대상 Host | FD-OPS-003 App 배포 Platform |
|---|---|---|---|
| Layer / Type | FD / Web·Server (CLI 실행 환경) | FD / Server (Container Host) | FD / External System |
| Connected IA | IA-OPS-001 | IA-OPS-002 | IA-OPS-001 |
| Required Capabilities | backend Image Build·저장(`docker save`), Release Package·무결성 값 생성, Flutter App Build(AAB / IPA) | Image Load, Compose 기동·중지, Health Check 호출, 배포 기록·잠금 파일 | 내부 테스트 Track 업로드(Play Console 내부 테스트, TestFlight) |
| Constraints | 외부 CI 없음 (TC-06). Windows PowerShell 7 / Bash | Docker Compose v1 문법 호환 (Host 1.29.2), 단일 Host, 동시 배포 금지 | iOS Build·업로드는 macOS 필요 — 사용자가 Mac을 준비하고 Agent는 절차 문서·Script만 제공 (WA-65), 상세 TASK-00000011 |
| Platforms | 개발 PC (Windows) | Ubuntu 24.04 LTS, linux/amd64(가정) | Android(-ANDROID : Google Play Console), iOS(-IOS : App Store Connect / TestFlight) |
| Technology | Docker Engine 29.8.1, Docker Compose 5.5.1, PowerShell 7 (ADR-014) | Docker Engine 29.4.2, Docker Compose 1.29.2, Caddy, PostgreSQL 18.7 (ADR-014, ADR-011) | 업로드 도구는 미정 (TASK-00000011) |
| Related Requirements | FR-OPS-001, 002, 009 | FR-OPS-003 ~ 008 | FR-OPS-009 |
| Priority | Must | Must | Must |
| Acceptance Criteria | 같은 버전 재Build → 거부 | 배포 후 `/health` 200 확인 | 내부 테스트 사용자가 설치 가능 |
