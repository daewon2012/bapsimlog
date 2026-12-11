# Platform SDK · Emulator · 실제 장비

- 작성 : TASK-00000014 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/dev-setup.md` 7.4절
- 입력 : [fd/mobile.md](../features/fd/mobile.md), [platform-specific-features.md](../features/platform-specific-features.md), [platform-hardware.md](../test/platform-hardware.md), [client-distribution.md](../deploy/client-distribution.md), ADR-004, WA-03, WA-27, WA-65, WA-78
- 호환 확인 출처 : Flutter 3.32.0 Source의 `gradle_utils.dart`, `FlutterExtension.kt`(Tag `3.32.0`), Apple Developer "Upcoming Requirements" (2026-04-28 iOS 26 SDK 의무) — [open-questions.md](open-questions.md) 4절

## 1. Android (개발 PC, Agent)

### 1.1 Flutter 3.32.0 기본값과 이 프로젝트 값

| 항목 | Flutter 3.32.0 기본값 (Template) | 이 프로젝트 | 이유 |
|---|---|---|---|
| `compileSdk` | 35 (`flutter.compileSdkVersion`) | **36** (명시) | WA-03, Google Play 대상 API 요구 |
| `targetSdk` | 35 | **36** (명시) | WA-03 |
| `minSdk` | 21 (`flutter.minSdkVersion`) | **21 기준, Plugin 요구가 더 높으면 그 값** (예상 23 : flutter_secure_storage 11, camera(CameraX)) — `01030301`에서 `flutter build apk` 결과로 확정 | WA-03 "Flutter 기본값", OQ-DEVENV-002 |
| Android Gradle Plugin (AGP) | 8.7.3 (Flutter가 아는 최대) | **8.9.1** | API 36 `compileSdk`를 공식 지원하는 첫 AGP 계열. Flutter 3.32.0은 8.7.3보다 높은 AGP에 **경고만** 낸다 → 샘플 Build로 확인. 실패 시 대안 : AGP 8.7.3 + `android.suppressUnsupportedCompileSdk=36` (OQ-DEVENV-003) |
| Gradle Wrapper | 8.12 | **8.12** (AGP 8.9.1 최소 8.11.1 충족) | Flutter Template 일치 |
| Kotlin Gradle Plugin | 2.1.0 | **2.1.0** | Template 일치 |
| NDK | 26.3.11579264 (`flutter.ndkVersion`) | 기본값 사용 (Plugin이 요구하면 그 버전, Gradle이 자동 설치) | - |
| JDK | AGP 8.x → Java 17 필수, Flutter 3.32.0은 Java 24 이상에 경고 | **Java 17** | 아래 표 |

### 1.2 SDK · 도구

| 도구 | 용도 | 버전 | 필수 | 대상 OS | 근거 | 설치 방식 | 확인 명령 |
|---|---|---|---|---|---|---|---|
| JDK (Eclipse Temurin) | Gradle·AGP 실행 | **17** (17.0.x — 설치 시점 최신 Patch를 current-state에 기록, Major 17 고정) | Y | Windows | AGP 8.x Java 17 요구 | `winget install --id EclipseAdoptium.Temurin.17.JDK -e`, 사용자 환경 변수 `JAVA_HOME` 또는 `flutter config --jdk-dir` | `java -version`, `flutter doctor -v`의 Java 줄 |
| Android SDK Command-line Tools | `sdkmanager`, `avdmanager` | 설치 시 `sdkmanager --list`의 최신 안정판 1개 (번호를 current-state에 기록, 이후 고정) | Y | Windows | Flutter Android 개발 | 공식 `commandlinetools-win-*_latest.zip` → `%LOCALAPPDATA%\Android\Sdk\cmdline-tools\latest`, 사용자 환경 변수 `ANDROID_HOME` | `sdkmanager --version` |
| Android SDK Platform | Compile 대상 | `platforms;android-36` | Y | Windows | WA-03 | `sdkmanager "platforms;android-36"` | `sdkmanager --list_installed` |
| Build-Tools | `aapt2`, `apksigner` (빌드 검사 — tooling.md 1.3) | `build-tools;36.0.0` | Y | Windows | tooling.md 1.3 Mobile 결과물 검사 | `sdkmanager "build-tools;36.0.0"` | 같음 |
| Platform-Tools | `adb` (Emulator·실제 기기 설치, `adb reverse`, Log) | `platform-tools` 36.0.x | Y | Windows | WA-78 | `sdkmanager "platform-tools"` | `adb version` |
| Emulator | `device` Suite | `emulator` 36.x | Y | Windows | platform-hardware.md 1절 | `sdkmanager "emulator"` | `emulator -version`, `emulator -accel-check` |
| System Image API 36 | 기본 Emulator (Android 16) | `system-images;android-36;google_apis;x86_64` | Y | Windows (x86_64) | platform-hardware.md 1절 | `sdkmanager` | `sdkmanager --list_installed` |
| System Image API 30 | Photo Picker Backport·이전 권한 동작 (Android 11) | `system-images;android-30;google_apis;x86_64` | Y | Windows (x86_64) | platform-hardware.md 1절 | `sdkmanager` | 같음 |
| AVD | Emulator 정의 | `bapsimlog-api36` (Pixel 6 Profile, 2 GB RAM, 8 GB Data), `bapsimlog-api30` (Pixel 4 Profile) | Y | Windows | PLT-01 | `avdmanager create avd -n bapsimlog-api36 -k "system-images;android-36;google_apis;x86_64" -d pixel_6` | `emulator -list-avds` |
| Android Studio | IDE·SDK Manager GUI | 선택 (버전 무관) | N | Windows | - | 사용자 선택 | - |
| Android SDK License | Build 조건 | 모든 License 동의 | Y | Windows | - | `flutter doctor --android-licenses` (**사용자가 내용을 읽고 동의** — Agent가 자동 `y` 입력하지 않음) | `flutter doctor` Android 항목 `[✓]` |

- 가속 : Emulator는 Windows Hypervisor Platform(WHPX)을 쓴다 (Docker Desktop의 Hyper-V·WSL2와 공존). 켜려면 관리자 권한과 재부팅이 필요할 수 있어 **사용자 승인** 후 수행한다 (Q-101). 가속이 없으면 `device` Suite는 실행 준비 실패(종료 코드 2)로 보고한다.
- Emulator가 sandbox API(`127.0.0.1:8080`)에 접속할 때는 `adb reverse tcp:8080 tcp:8080`을 쓴다. 그래서 env.sandbox의 `PUBLIC_BASE_URL`을 Emulator용으로 따로 두지 않는다. sandbox·내부 테스트 Flavor만 평문 HTTP를 허용한다 (CTRL-CLIENT-004).
- Google 계정 로그인은 Emulator에서 하지 않는다 (SNS는 `FakeSnsSignIn`·fake-sns). 실제 SNS 로그인은 실제 기기 확인표 HW-AND-02.

### 1.3 Android 서명 Key (SI-14)

| 항목 | 내용 | 주체 |
|---|---|---|
| Debug Key | Flutter·AGP가 `%USERPROFILE%\.android\debug.keystore`를 자동 생성. Kakao 키 해시·Google OAuth Android Client(SHA-1) 등록에 사용 | 자동 (등록은 사용자) |
| Upload Key | `keytool -genkeypair`로 생성, **저장소 밖** 보호 경로 + Offline 암호화 Backup, `src/mobile/android/key.properties`(Git 제외)에 경로만. Play App Signing 사용 | **사용자** (SEC-SECRET-010) |
| 확인 | `git check-ignore -q src/mobile/android/key.properties` 종료 코드 0, `*.jks`·`*.keystore` Git 제외 (`.gitignore`에 이미 있음) | Agent |

## 2. iOS (사용자 Mac, WA-65)

Agent는 Mac이 없으므로 iOS Build·Simulator·기기 테스트를 실행하지 않는다. 사용자가 아래를 준비하고 확인 명령 출력(버전 줄만)을 TASK 폴더에 남긴다.

| 도구 | 용도 | 버전 | 필수 | 근거 | 설치 방식 | 확인 명령 |
|---|---|---|---|---|---|---|
| macOS | Xcode 실행 | 15.6 이상 | Y | Xcode 26 실행 조건 | - | `sw_vers -productVersion` |
| Xcode | iOS Build·서명·업로드 | **26.x** (App Store Connect 업로드 조건 : 2026-04-28부터 iOS 26 SDK 필수). 정확한 Minor는 설치 시 기록 | Y | Apple Upcoming Requirements, client-distribution.md | Mac App Store 또는 Apple Developer 다운로드 | `xcodebuild -version` |
| Xcode Command Line Tools / iOS Simulator Runtime | Simulator `device` Suite | Xcode 26 동봉 iOS 26 Runtime (+ 가능하면 iOS 15 계열 Runtime) | Y | platform-hardware.md PLT-03 | Xcode Settings → Components | `xcrun simctl list runtimes` |
| Flutter SDK | iOS Build | **3.32.0** (Windows와 같음) | Y | ADR-004 | 공식 Archive (macOS arm64/x64) | `flutter --version` |
| CocoaPods | Plugin Native 의존성 | 1.16.2 | Y | Flutter iOS Plugin | `brew install cocoapods` 또는 `gem install cocoapods -v 1.16.2` | `pod --version` |
| Transporter | IPA 업로드 | Mac App Store 최신 | N (Xcode Organizer로 대체 가능) | client-distribution.md 4절 | Mac App Store | - |
| Apple 서명 자료 (SI-15, 16) | Distribution 인증서·Provisioning Profile | - | Y | SEC-SECRET-010 | Xcode 자동 서명 | Xcode Signing 화면 |

- **위험 (Q-100)** : Flutter 3.32.0(2025년 5월)은 Xcode 26이 나오기 전 버전이다. Xcode 26으로 iOS Release Build·업로드가 되는지 확인되지 않았다. 사용자 Mac 준비 TASK(`05040101`)의 첫 확인 항목으로 `flutter build ipa`(빈 골격)를 수행하고, 실패하면 Flutter 버전 변경(TC-01 변경 → 새 ADR)을 사용자에게 결정 요청한다.
- iOS Deployment Target 15.0(WA-03)은 Xcode 26에서 지원된다 (App Store 최소 iOS 13 요구 충족).

## 3. 실제 장비

| 장비 | 수량 | 용도 | 연결 | 주체 | 근거 |
|---|---|---|---|---|---|
| Android 폰 (사용자 보유, Android 버전 기록) | 1대 이상 | `hardware` HW-AND-01 ~ 12, Fixture 수집 | USB 디버깅(개발자 옵션) + Test Host와 같은 내부망 Wi-Fi, 또는 Play 내부 테스트 설치 | 사용자 (Agent는 adb 설치·Log 보조) | WA-78, Q-91 |
| iPhone (iOS 15.8.6) | 1대 | HW-IOS-01 ~ 12 (WA-03 검증 기기) | TestFlight 또는 Xcode 설치 | 사용자 | WA-03 |
| iPhone (최신 iOS) | 가능하면 1대 | 최신 iOS 동작 | 같음 | 사용자 | platform-hardware.md |
| USB Driver | Android 기기 제조사 Driver (Google USB Driver 또는 제조사 제공) | - | Windows | 사용자 | `adb devices`에 `device` 상태 |

## 4. Browser

| 대상 | 버전 | 용도 | 주체 |
|---|---|---|---|
| Android Chrome (실제 기기 기본 버전) | 기기 버전 기록 | HW-WEB-01 ~ 03 | 사용자 |
| iOS Safari (iOS 15.8.6 기기) | iOS 동봉 | HW-WEB-01 ~ 03 | 사용자 |
| 개발 PC Browser | 버전 무관 | Mailpit UI(`127.0.0.1:8025`/`18025`) 확인용 (선택) | Agent·사용자 |

- Web 안내 페이지의 자동 검사는 Browser 없이 HTML 검사(`fd` web Integration)로 한다. Playwright 등 Browser 자동화 도구는 도입하지 않는다 (tooling.md 1.4 — 도구 최소화).

## 5. 개발 PC에서 Build할 수 없는 Platform

| Platform | 제약 | 대응 |
|---|---|---|
| iOS (IPA, Simulator, 기기) | Windows에서 Xcode 실행 불가 | 사용자 Mac에서 `src/deploy/mobile/build-ios.sh`, `run.sh device -Platform ios`. 결과 Report JSON을 `src/tests/reports/`에 반입 (PLT-03) |
| Android x86_64 Emulator on arm64 PC | x86_64 System Image 실행 불가 | arm64-v8a System Image로 대체 (OQ-DEVENV-006) |
