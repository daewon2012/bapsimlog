# 개발 환경 설계 Open Questions

- 작성 : TASK-00000014 (2026-12-12)
- 사용자 질문은 `TASKS/TASK-00000014/open-request.md` (Q-100, Q-101). 아래 "상태"의 가정으로 설계했다.

## 1. 사용자 확인 필요

### OQ-DEVENV-100 Flutter 3.32.0과 Xcode 26 (Q-100)

- 내용 : App Store Connect는 2026-04-28부터 iOS 26 SDK(Xcode 26 이상)로 만든 Build만 받는다. Flutter 3.32.0(TC-01 확정, 2025년 5월)은 Xcode 26 이전 버전이라 iOS Release Build·TestFlight 업로드가 되는지 확인되지 않았다.
- 영향 : iOS 내부 테스트 배포(WA-10), PLT-03·04. Android·Server에는 영향 없음.
- 가정 : Flutter 3.32.0을 유지하고, 사용자 Mac 준비 TASK(`05040101`)에서 골격 App으로 Simulator·Archive Build를 먼저 확인한다. 실패하면 사용자 결정으로 Flutter 버전을 올린다 (새 ADR, Package 버전 재확인).
- 상태 : Open → Q-100

### OQ-DEVENV-101 설치·OS 기능 변경 승인 범위 (Q-101)

- 내용 : Major 01·05 TASK는 개발 PC에 Software를 설치하고 사용자 환경 변수(PATH, `JAVA_HOME`, `ANDROID_HOME`)를 바꾼다. Emulator 가속(WHPX), WSL2는 관리자 권한·재부팅이 필요할 수 있다.
- 가정 : 사용자 단위 설치·사용자 환경 변수 변경은 Agent가 수행, 관리자 권한·OS 기능·재부팅은 사용자가 수행.
- 상태 : Open → Q-101

## 2. 다른 TASK에서 확인

| ID | 내용 | 가정 / 처리 | 확인 TASK |
|---|---|---|---|
| OQ-DEVENV-001 | 개발 PC Docker·Compose 버전 기록이 문서마다 다르다 (technology-stack.md 29.8.1 / 5.5.1, TASK-00000011 검증 5.7.0) | 요구 기준은 Engine Major 29·Compose 5.x(≥ 5.5.1). 점검 결과로 technology-stack.md·deployment-architecture.md의 개발 PC 값을 갱신 | 01010101, 05010101 |
| OQ-DEVENV-002 | Android `minSdk` : WA-03은 "Flutter 기본값"(3.32.0 = 21)이나 Plugin(flutter_secure_storage 11, camera CameraX)이 23 이상을 요구할 가능성 | 21로 시작, Build가 요구하면 그 값으로 올리고 NFR-COMP 문서·WA-03 비고 갱신 (사용자에게 결과 보고) | 01030301 |
| OQ-DEVENV-003 | AGP 8.9.1은 Flutter 3.32.0이 아는 최대(8.7.3)보다 높아 경고 발생 | 경고만이면 8.9.1 유지. Build 실패 시 AGP 8.7.3 + `android.suppressUnsupportedCompileSdk=36` | 01030301 |
| OQ-DEVENV-004 | `flutter create --org`에 쓸 역도메인이 Domain 미확정(WA-56) | 임시 값으로 만들고 Domain 확정 시 applicationId·Bundle ID 변경 (Store 등록 전에 확정해야 함 — 등록 후 변경 불가) | 01030301, 05050101 |
| OQ-DEVENV-005 | dev Local Server 비밀번호를 `src/.dev/dev.secrets.env`(Script 생성)에 두는 방식이 AGENTS.md "Secret은 *.local에만"과 표현상 다르다 | Local 전용 무작위 값으로 실제 서비스 Secret이 아니며, sandbox Runner 임시 Secret(test-environment.md 2.1)과 같은 원칙. 문제 시 매 `up`마다 새로 생성하는 방식으로 변경 | 05010201 |
| OQ-DEVENV-006 | 개발 PC가 arm64(Windows on ARM)인 경우 | x86_64 기준. arm64이면 buildx Emulation·arm64 System Image로 대체하고 성능 영향을 기록 | 01010101 |
| OQ-DEVENV-007 | Trivy 0.77.0·ShellCheck 0.12.0은 출시 2주 이내 버전 | 그대로 채택(검사 도구, 운영 동작 영향 없음). 설치 TASK에서 오류가 있으면 직전 Minor(Trivy 0.76.x, ShellCheck 0.11.0)로 내리고 문서 갱신 | 01050201 |
| OQ-SECARCH-004 / OQ-DEPLOY-003 (기존) | Trivy·ShellCheck·Secret Scanner 도구 | **해소 제안** : Trivy 0.77.0, ShellCheck 0.12.0, gitleaks 8.30.1 확정 (WA-73). 설치는 01050201. 각 문서의 상태 갱신은 해당 설치 TASK 완료 시 | 01050201 |
| OQ-TEST-009 (기존) | testcontainers는 Docker Linux Container Mode 필요 | check-plan C-13에 반영 | 01010101 |

## 3. 템플릿 제안

없음.

## 4. 버전 확인 출처 (2026-12-12 확인)

| 도구 | 확인한 곳 | 결과 |
|---|---|---|
| Trivy | GitHub `aquasecurity/trivy` Releases (Latest) | v0.77.0 (2026-12-01) |
| ShellCheck | GitHub `koalaman/shellcheck` Releases (Latest) | v0.12.0 (2026-12-02) |
| gitleaks | GitHub `gitleaks/gitleaks` Releases (Latest) | v8.30.1 |
| osv-scanner | GitHub `google/osv-scanner` Releases (Latest) | v2.7.1 |
| pytest-timeout | PyPI | 2.4.0 (2.5.0은 철회됨) |
| pip-audit | PyPI | 2.10.1 (2026-06-10, Python ≥ 3.10) |
| PSScriptAnalyzer | PowerShell Gallery | 1.25.0 (2026-03-20) |
| age | GitHub `FiloSottile/age` Releases (Latest) | v1.4.0 |
| Git for Windows | GitHub `git-for-windows/git` Releases (Latest) | 2.56.1.windows.2 |
| PowerShell | GitHub `PowerShell/PowerShell` Releases | 7.7.1 (Latest), 7.6.11 (LTS 계열) → LTS 채택 |
| Docker Desktop | Docker Desktop Release Notes | 4.93.0 = Engine 29.8.1, 4.99.0 = Engine 29.9.3 / Compose 5.7.0 |
| Flutter 3.32.0 Android 기본값 | Flutter Source Tag 3.32.0 (`gradle_utils.dart`, `FlutterExtension.kt`) | compile/target 35, min 21, AGP 8.7.3, Gradle 8.12, Kotlin 2.1.0, Java 17 (AGP 8) |
| App Store 업로드 조건 | Apple Developer "Upcoming Requirements" | 2026-04-28부터 Xcode 26 / iOS 26 SDK |
