# TASK-00000014 추가 질문 (개발 환경 설계)

개발 환경을 설계하면서 새로 생긴 질문입니다. 답변 전에는 "상태"의 가정으로 설계했고, 다르게 답변하시면 해당 부분만 고칩니다.
질문 번호는 앞 TASK와 겹치지 않도록 Q-100부터 사용합니다.

상세 배경 : `docs/dev-env/open-questions.md`

100. (Q-100) iOS 앱을 TestFlight에 올리려면 **Xcode 26**이 필요한데, 확정된 **Flutter 3.32.0**이 Xcode 26에서 문제없이 Build되는지 확인되지 않았습니다. 어떻게 할까요?
    - Apple은 2026년 4월 28일부터 Xcode 26(iOS 26 SDK)으로 만든 App만 App Store Connect(TestFlight 포함)에 받습니다.
    - Flutter 3.32.0은 2025년 5월 버전이라 Xcode 26보다 먼저 나왔습니다. Android와 Server에는 영향이 없습니다.
    - ① Flutter 3.32.0을 유지하고, Mac 준비 단계에서 빈 App으로 iOS Build를 먼저 시험한 뒤 안 되면 그때 Flutter 버전 변경을 결정
    - ② 지금 Flutter 버전을 올리기로 결정 (Xcode 26을 지원하는 버전, 사용할 Package 버전도 다시 확인 — 설계 문서 수정 필요)
    - ③ iOS 배포는 나중으로 미루고 Android·Server 먼저 진행
    - 관련: TC-01, ADR-004, WA-65, docs/dev-env/platform-sdks.md 2절, setup-tasks.md TASK-05040101
    - 상태: ① 로 가정
답변 : 

101. (Q-101) 개발 환경 설치 작업에서 **Agent가 직접 해도 되는 범위**를 정해 주세요.
    - 설치 TASK는 개발 PC에 프로그램(uv, Python, Flutter, Android SDK, JDK, ShellCheck, Trivy, gitleaks 등)을 설치하고, 사용자 환경 변수(PATH, JAVA_HOME, ANDROID_HOME)를 바꿉니다.
    - Android Emulator를 빠르게 돌리려면 Windows 기능 "Windows 하이퍼바이저 플랫폼"을 켜야 하는데, 관리자 권한과 재부팅이 필요할 수 있습니다. Docker Desktop 설치·변경도 관리자 권한이 필요합니다.
    - ① 관리자 권한이 필요 없는 설치(사용자 폴더 설치, 사용자 환경 변수)는 Agent가 하고, 관리자 권한·Windows 기능·재부팅·License 동의는 사용자가 직접
    - ② 관리자 권한 작업까지 Agent가 명령을 실행 (사용자는 권한 확인 창만 승인)
    - ③ 모든 설치를 사용자가 직접 하고 Agent는 명령 안내와 확인만
    - 관련: docs/dev-env/setup-tasks.md 공통 규칙·4절, os-and-hardware.md 5절
    - 상태: ① 로 가정
답변 : 
