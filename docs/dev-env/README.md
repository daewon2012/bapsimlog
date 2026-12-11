# 밥심로그 개발 환경 설계 (Development Environment)

- 작성 : TASK-00000014 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/dev-setup.md`
- 입력 : docs/architecture/ (Technology Stack, Repository·Deployment Architecture, ADR, Security), docs/features/, docs/database/, docs/deploy/, docs/operation/, docs/test/, PLAN/reference/decisions.md (D-01 ~ 04, WA-02 ~ 79), AGENTS.md
- 이 단계는 **정의와 계획**만 했다. 현재 PC 점검·설치·설정은 [setup-tasks.md](setup-tasks.md)의 TASK(Major 01·05)가 수행한다.

## 1. 개요

| 구분 | 내용 |
|---|---|
| 개발 PC | Windows 11 x86_64, PowerShell 7.6 + Git Bash, Docker Desktop(Engine 29, Linux Container) |
| backend | Python 3.14.11 (uv 0.13.14 관리), `uv.lock` 고정, Ruff·mypy·import-linter, pytest 9.2 + pytest-timeout 2.4.0 + testcontainers |
| mobile | Flutter 3.32.0 / Dart 3.8.0, Android compile/target SDK 36, JDK 17, AGP 8.9.1 / Gradle 8.12, Emulator API 36·30 |
| iOS | 사용자 Mac (macOS ≥ 15.6, Xcode 26.x, CocoaPods 1.16.2) — Agent는 절차·Script만 (WA-65) |
| Local Server | dev : Compose Project `bapsimlog-dev`(PostgreSQL 18.7, Mailpit) / sandbox : 운영 Compose + Override / 테스트 : testcontainers — 서로 분리 |
| 검사 도구 | ShellCheck 0.12.0, PSScriptAnalyzer 1.25.0, Trivy 0.77.0, osv-scanner 2.7.1, pip-audit 2.10.1, gitleaks 8.30.1 (WA-73) |
| 배포 도구 | Docker buildx (`linux/amd64`, WA-58), Windows OpenSSH + `Tools/setup-ssh` (WA-72), age 1.4.0 |

## 2. 환경 준비 순서 (Quick Start)

새 개발 PC에서 같은 환경을 같은 순서로 만든다. 각 단계의 상세 명령은 해당 TASK와 문서에 있다.

| 단계 | 할 일 | 문서 | 후보 TASK |
|---|---|---|---|
| 0 | 읽기 전용 점검 → `current-state.md` | [check-plan.md](check-plan.md) | 01010101 |
| 1 | Git·Git Bash, PowerShell 7.6, uv·Python 3.14.11 | [toolchain.md](toolchain.md) 1·2절 | 01020101, 01020102, 01020201 |
| 2 | Docker Desktop 확인, 외부 Image Digest 고정 | [deploy-tools.md](deploy-tools.md) | 05010101 |
| 3 | JDK 17, Android SDK, Flutter 3.32.0 (License는 사용자 동의) | [platform-sdks.md](platform-sdks.md) 1절 | 05020101 |
| 4 | Repository 설정(`.editorconfig`, `.gitattributes`, `.gitignore`, `dev.ps1`) | [editor-and-vcs.md](editor-and-vcs.md) | 01030101 |
| 5 | backend `uv.lock`, mobile `pubspec.lock` 확정 | [toolchain.md](toolchain.md) 2·3절 | 01030201, 01030301 |
| 6 | env Key 검사, dev Local Server | [configuration.md](configuration.md), [local-services.md](local-services.md) | 01040101, 05010201 |
| 7 | 테스트·정적·보안 도구, Commit Hook | [toolchain.md](toolchain.md) 4절 | 01050101, 01050201 |
| 8 | Emulator (WHPX 사용자 승인) | [platform-sdks.md](platform-sdks.md) 1.2절 | 05020201 |
| 9 | 배포 도구 확인, (사용자) Test Host SSH | [deploy-tools.md](deploy-tools.md) | 05030101, 05030201 |
| 10 | (사용자) Mac·외부 Console·서명 Key | [setup-tasks.md](setup-tasks.md) 4절 | 05040101, 05050101 |
| 11 | 통합 검증 `pwsh Tools/dev-env/check-dev-env.ps1` | [verification.md](verification.md) | 01090101 |

```mermaid
flowchart LR
    A["점검"] --> B["기본 도구"] --> C["Repository·Lock"] --> D["Local Server·테스트 도구"] --> E["Emulator·배포 도구"] --> F["완료 검증"]
    U["사용자 : 승인·Mac·Console·SSH"] -.-> E
    U -.-> F
```

## 3. 문서 안내

| 문서 | 내용 |
|---|---|
| [environment-matrix.md](environment-matrix.md) | dev / sandbox / test / stage / pub 비교, 불일치 대응, Database 분리 |
| [os-and-hardware.md](os-and-hardware.md) | OS·Hardware·Shell, OS 간 차이(경로·줄바꿈·대소문자·Encoding·권한), OS 기능 |
| [toolchain.md](toolchain.md) | Runtime·Package·Lint·테스트·보안 도구 버전, 표준 실행 명령, 의존성 검사 |
| [local-services.md](local-services.md) | Local Server, Port 표, dev 기동·중지·초기화 명령 |
| [platform-sdks.md](platform-sdks.md) | Android SDK·Emulator·JDK·AGP, iOS(Mac·Xcode), 실제 장비, Browser |
| [deploy-tools.md](deploy-tools.md) | Docker·buildx·OpenSSH·age, Image Build 대상, SSH 설정 방식 |
| [configuration.md](configuration.md) | env 파일·Key·Secret 관리·Git 제외·설정 검사 Script |
| [editor-and-vcs.md](editor-and-vcs.md) | Editor 설정, `.editorconfig`, `.gitattributes`, Commit Hook |
| [check-plan.md](check-plan.md) | 현재 PC 점검 항목 C-01 ~ C-40, 결과 형식 |
| [setup-tasks.md](setup-tasks.md) | 환경 구축 TASK 후보, 선행 관계, 사용자 작업 체크리스트 |
| [verification.md](verification.md) | 완료 검증 V-DEV-01 ~ 53, 통합 점검 Script, 판정 |
| [open-questions.md](open-questions.md) | 미결 사항, 버전 확인 출처 |
