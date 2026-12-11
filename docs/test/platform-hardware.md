# Platform · 실제 장비 테스트 계획

- 작성 : TASK-00000013 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/TEST.md` 6.3절, 8.2절 (`hardware` Tag는 자동 Suite에 넣지 않는다)
- 입력 : [platform-specific-features.md](../features/platform-specific-features.md) (Platform-Specific FD 14개), [fd/mobile.md](../features/fd/mobile.md), [client-device-controls.md](../architecture/security/client-device-controls.md), [client-distribution.md](../deploy/client-distribution.md), WA-03, WA-27, WA-65, NFR-COMP-001 ~ 007, NFR-ACCESS-001 ~ 003
- 사용처 : TASK-00000015는 5절 계획마다 TASK를 만든다 (해당 Platform의 mobile FD TASK 이후).

## 1. 실행 Platform과 담당

| Platform | 장비 | 준비 | 실행 주체 | 실행하는 테스트 |
|---|---|---|---|---|
| 개발 PC (Windows) | Docker, uv, Flutter, Android SDK | 개발 환경 TASK | Agent | backend 전체 Suite, Flutter `ebr`·`abr`·`ia`·`fd`(widget) — Dart 코드는 Platform 무관 |
| Android Emulator | 개발 PC의 Emulator : **API 36 (Android 16, x86_64)** 기본 + **API 30 (Android 11)** 1개 (Photo Picker Backport·이전 권한 동작) | 개발 환경 TASK (System Image 설치) | Agent | `device` Suite (integration_test, App E2E against sandbox) |
| Android 실제 기기 | 사용자 보유 Android 폰 1대 이상 (Android 버전 기록) | USB 디버깅 또는 내부 테스트 트랙 설치, Test Host와 같은 내부망 Wi-Fi | 사용자 (Agent는 adb 연결 시 설치·Log 수집 보조) | `hardware` 확인표 HW-AND-* |
| iOS Simulator | **사용자 Mac** (macOS + Xcode, WA-65) | 사용자 | 사용자 (Agent는 Script·절차만 제공) | `device` Suite iOS (`run.sh device -Platform ios`) |
| iOS 실제 기기 | **iOS 15.8.6 기기** (WA-03 검증 기기) + 가능하면 최신 iOS 기기 1대 | TestFlight 또는 Xcode 설치, 내부망 Wi-Fi | 사용자 | `hardware` 확인표 HW-IOS-* |
| Browser (Web 안내 페이지) | Android Chrome, iOS Safari (App 미설치 상태) | - | 사용자 | HW-WEB-* (자동 HTML 검사는 `fd` web Integration) |
| Server Platform | Test Host (Ubuntu 24.04, Docker 29.4.2, Compose 1.29.2, linux/amd64 가정) | 배포 TASK | Agent | Compose v1·v2 호환(NFR-COMP-005, QA-017)과 Image Platform 확인은 **배포 TASK**의 첫 배포에서 (`deployed` Suite 포함) |

- Agent는 Mac이 없으므로 iOS Build·Simulator·기기 테스트를 실행하지 않는다 (WA-65). iOS 결과는 사용자가 `run.sh`로 만든 Report JSON을 `src/tests/reports/`에 복사해 통합한다.
- 실제 기기용 App Build의 API 주소는 Test Host(`env.test`의 `PUBLIC_BASE_URL`)다. Test Host는 내부망 HTTP(EXC-SEC-001)이므로 내부 테스트 Flavor만 평문을 허용하고, 릴리즈 Flavor는 평문 차단을 빌드 검사로 확인한다 (CTRL-CLIENT-004).

## 2. 자동화 가능한 것과 실제 장비가 필요한 것 (TEST.md 6.3 적용)

| 대상 | 자동 (Fake·Fixture·Emulator) | 실제 장비 필요 |
|---|---|---|
| 카메라 (FD-MEAL-101) | 권한 거부·영구 거부 분기 : ABR + `FakePhotoSource` / Emulator 가상 카메라로 촬영 흐름 | 실제 촬영 품질, 방향(EXIF Orientation), iOS 최초 권한 Dialog 문구 |
| 앨범 (FD-MEAL-102) | Emulator에 `adb push`한 Fixture 사진으로 Photo Picker 선택 | iOS PHPicker 제한 접근 상태 |
| 이미지 변환 (FD-MEAL-103) | 변환기 계약 : JPEG·PNG Fixture → 긴 변 1,600px·5MB 이하·EXIF 없음 (Emulator `device`) | **iOS HEIC** 기본 형식 변환, 기기 카메라 원본 (수집한 원본은 Fixture로 저장 — 3절) |
| SNS 로그인 SDK (FD-IDENTITY-102) | `FakeSnsSignIn` (ABR·IA), Server 검증은 Contract | 실제 Google·Kakao(Android·iOS), **Apple(iOS만)** 로그인 |
| Deep Link (FD-IDENTITY-103) | URI Parser Unit, `adb shell am start` App Link Intent (Emulator, 검증 없이 Intent 전달) | App Links `autoVerify` 성공, Universal Links (Associated Domains — Test Host Domain 필요, OQ-TEST-007) |
| Session 보안 저장 (FD-IDENTITY-101) | `InMemorySessionStore` (ABR) | Keystore·Keychain 저장, 재설치 후 로그인 화면, Backup 제외 |
| App Lifecycle·시간대 (FD-INTAKE-103) | `FakeAppLifecycle` (ABR), Emulator에서 `adb shell` 시간대 변경 | iOS 시간대 변경 Notification |
| 접근성 | Widget 테스트 : Semantics Label 존재, Touch Target 48dp 이상 (`meetsGuideline`) | 큰 글자(OS 글자 크기 최대), TalkBack·VoiceOver 실제 읽기 |

## 3. 실제 장비 응답의 Fixture화 (TEST.md 6.3 ① ②)

| 수집 대상 | 방법 | 저장 위치 | 민감정보 처리 |
|---|---|---|---|
| iPhone HEIC 원본 (음식만 촬영) | HW-IOS-08에서 사용자가 3장 촬영해 전달 | `src/tests/fixtures/images/device/ios-heic-*.heic` | GPS·기기 일련번호 EXIF 제거 (촬영 일시만 유지), 사람·장소 식별 요소 없는 사진만 |
| Android 카메라 JPEG (Orientation 90·270) | HW-AND-08 | `src/tests/fixtures/images/device/android-orient-*.jpg` | 같음 |
| SNS SDK 결과 형식 (ID Token Header·Claim 이름만) | HW-*-02 진행 중 Debug Build Log를 사람이 확인해 **구조만** 기록 | `src/tests/fixtures/sns/claims-shape.json` | Token 값·`sub`·Email 저장 금지 — Field 이름·형식만 |
| 각 Fixture의 출처 | `src/tests/fixtures/images/device/README.md` | 수집 일시, 기기 종류(모델명만), 처리 내역 | - |

수집한 Fixture로 Parsing·변환·검증 로직을 IA·ABR·FD 테스트에서 자동 검증하고 (TEST.md 6.3 ②), 실제 기기 확인은 아래 확인표로만 한다.

## 4. 실제 기기 확인표 (`hardware`)

각 항목은 `src/tests/hardware/{android,ios,web}.md` 확인표(테스트 기반 구축 TASK가 이 표를 옮겨 작성)에 결과·일시·기기·App 버전·실행자를 기록하고, Reporter 형식 JSON(`outcome`, `layer: FD`, `tags: [hardware]`)으로도 남긴다.

### 4.1 Android (HW-AND)

| ID | 확인 | Feature / CTRL / TEST-SEC | 판정 |
|---|---|---|---|
| HW-AND-01 | 카메라 권한 : 허용 → 촬영, 거부 → 안내 + 앨범·Manual Entry 경로, 영구 거부 → 설정 이동 | FD-MEAL-101-ANDROID, SCN-ERR-AUTHZ-002, CTRL-CLIENT-005 | 경로마다 기능 계속 사용 가능 |
| HW-AND-02 | SNS 로그인 실제 : Google, Kakao 성공 / **Apple 버튼 없음** (WA-27) | FD-IDENTITY-102-ANDROID, SCN-MOBILE-AUTH-001 | 2종 로그인 성공, Apple 미표시 |
| HW-AND-03 | App Links : 메일 Link 탭 → App 열림(`autoVerify`), App 삭제 상태 → Browser Web 안내 페이지, 알 수 없는 경로 무시 | FD-IDENTITY-103-ANDROID, CTRL-CLIENT-006, CTRL-NET-013, TEST-SEC-038 | App/Browser 분기 정상, Route에 token 미노출 |
| HW-AND-04 | Account A 로그인 상태에서 Account B의 인증 Link 처리 → B만 인증, 화면은 A 유지 | CTRL-AUTH-016, TEST-SEC-011 | 로그인 Account 불변 |
| HW-AND-05 | Session 보안 저장 : 앱 데이터 폴더 일반 파일에 Credential 없음(`run-as` 검색, Debug Build), 재설치 후 로그인 화면, Backup 제외(`allowBackup` 설정) | CTRL-CLIENT-001, TEST-SEC-063 | 3항목 통과 |
| HW-AND-06 | Logout·Account Deletion 후 기기에 Credential·사진 임시 파일·화면 Cache 없음 | CTRL-CLIENT-002, TEST-SEC-064 | 잔존 0 |
| HW-AND-07 | 로그인 전·후 약관·처리 방침 열람, 오픈소스 라이선스 화면 (WA-71) | CTRL-DATA-012, TEST-SEC-069 | 열람 가능 |
| HW-AND-08 | 실제 촬영 → 인식(Test Host 실제 AI) → 저장 → 홈 반영, Orientation 사진 방향 정상 | SCN-MOBILE-MEAL-001, FD-MEAL-103-ANDROID, NFR-PERF-001 | 15초 이내 결과, 방향 정상 |
| HW-AND-09 | Photo Picker로 앨범 사진 선택 (저장소 권한 요청 없음), EXIF 촬영 일시 기본값 | FD-MEAL-102-ANDROID, WA-29, CTRL-CLIENT-005 | 권한 Dialog 없음 |
| HW-AND-10 | 기록 중 Background 전환·복귀, 기기 시간대 변경 후 홈 날짜 경계 | SCN-MOBILE-MEAL-003, SCN-MOBILE-INTAKE-001, FD-INTAKE-103-ANDROID | WA-24 (결과 버림), 날짜 갱신 |
| HW-AND-11 | 접근성 : 글자 크기 최대, TalkBack으로 주요 조작(촬영·저장·홈) | NFR-ACCESS-001 ~ 003 | 잘림·조작 불가 없음 |
| HW-AND-12 | 최소 지원 버전 미만 App → 업데이트 안내 화면 (Test Host `MIN_SUPPORTED_APP_VERSION` 임시 상향은 하지 않고 낮은 versionCode Build로) | CTRL-APP-017, SCN-ERR-SYSTEM-004 | 426 → 안내 화면 |

### 4.2 iOS (HW-IOS, 사용자 Mac·기기)

| ID | 확인 | Feature / CTRL / TEST-SEC | 판정 |
|---|---|---|---|
| HW-IOS-01 | 카메라 권한 Dialog 문구(한국어 `NSCameraUsageDescription`), 거부 후 설정 이동 | FD-MEAL-101-IOS | 문구·경로 정상 |
| HW-IOS-02 | SNS 로그인 실제 : Google, Kakao, **Apple** 성공, Apple 연결 해제 값(authorization code) 전달 | FD-IDENTITY-102-IOS, WA-02, SEC-PRIV-007 | 3종 성공 |
| HW-IOS-03 | Universal Links : 메일 Link → App, 미설치 → Safari Web 안내 페이지 | FD-IDENTITY-103-IOS, TEST-SEC-038 | 분기 정상 |
| HW-IOS-04 | HW-AND-04와 같음 | CTRL-AUTH-016, TEST-SEC-011 | 같음 |
| HW-IOS-05 | Keychain `unlocked_this_device`, 재설치 후 로그인 화면(첫 실행 정리), 기기 이전·Backup 제외 | CTRL-CLIENT-001, TEST-SEC-063 | 통과 |
| HW-IOS-06 | HW-AND-06과 같음 | CTRL-CLIENT-002, TEST-SEC-064 | 같음 |
| HW-IOS-07 | HW-AND-07과 같음 | CTRL-DATA-012, TEST-SEC-069 | 같음 |
| HW-IOS-08 | **HEIC** 촬영 → JPEG 변환(긴 변 1,600px, 5MB 이하, EXIF 없음) → 인식·저장 | FD-MEAL-103-IOS, WA-36, CTRL-CLIENT-007 | 업로드 성공, Server 저장본 위치 없음 |
| HW-IOS-09 | PHPicker 제한 접근(일부 사진만 허용) 상태에서 선택 | FD-MEAL-102-IOS | 선택 가능 |
| HW-IOS-10 | Background·시간대 변경 (HW-AND-10과 같음) | FD-INTAKE-103-IOS | 같음 |
| HW-IOS-11 | 접근성 : Dynamic Type 최대, VoiceOver, Touch Target 44pt | NFR-ACCESS-001 ~ 003 | 같음 |
| HW-IOS-12 | iOS 15.8.6 기기에서 전체 대표 흐름 (가입·로그인·기록·홈·월간·삭제) | NFR-COMP-003, WA-03 | 모두 동작 |

### 4.3 Browser (HW-WEB)

| ID | 확인 | 근거 | 판정 |
|---|---|---|---|
| HW-WEB-01 | App 없는 기기에서 Email 인증 Link → 인증 완료 표시 + 설치 안내 | WA-26, WA-41 | 표시 정상 |
| HW-WEB-02 | 비밀번호 재설정 Web Form 제출 | WA-26 | 재설정 성공 |
| HW-WEB-03 | Web 계정 삭제 : Email Account 로그인 삭제, SNS Account(Google·Kakao, iOS Safari에서 Apple) 본인 확인 후 삭제 요청 | WA-57, WA-62, AS-FEAT-021 | 삭제 접수, 로그인 불가 |

## 5. Platform·실제 장비 테스트 TASK 후보 (TASK-00000015 입력)

| 후보 | 내용 | 실행 주체 | 선행 |
|---|---|---|---|
| PLT-01 Android Emulator `device` Suite | integration_test 구성(`src/mobile/integration_test/`), Emulator 기동 Script, Fixture 사진 `adb push`, App E2E(APP-E2E-01 ~ 04, [test-strategy.md](test-strategy.md) 5.2)를 sandbox API로 실행, Reporter 연결 | Agent | 모든 mobile FD TASK, 테스트 기반 구축(sandbox Compose) |
| PLT-02 Android 실제 기기 확인 | HW-AND-01 ~ 12 확인표 작성·수행 보조, 기기 Fixture 수집(3절) | 사용자 + Agent(adb 보조) | PLT-01, 첫 Test Host 배포, Android 내부 테스트 Build (80-05) |
| PLT-03 iOS Simulator·Build 검증 (Mac) | `run.sh device -Platform ios` 절차·Script, `build-ios.sh` 결과물 빌드 검사, 결과 JSON 반입 절차 | 사용자 (Agent는 Script·문서) | 모든 mobile FD TASK |
| PLT-04 iOS 실제 기기 확인 | HW-IOS-01 ~ 12, HEIC Fixture 수집 | 사용자 | PLT-03, 첫 Test Host 배포, TestFlight Build |
| PLT-05 Web 안내 페이지 Browser 확인 | HW-WEB-01 ~ 03 | 사용자 | 21-05, 21-11 FD TASK, 첫 Test Host 배포 |

## 6. 일정 위치

```mermaid
flowchart LR
    MFD["mobile FD TASK 완료"] --> PLT1["PLT-01 Android Emulator device"]
    MFD --> PLT3["PLT-03 iOS Simulator (사용자 Mac)"]
    DEP["첫 Test Host 배포 (80)"] --> PLT2["PLT-02 Android 실제 기기"]
    APPB["App 내부 테스트 Build (80-05)"] --> PLT2
    PLT1 --> PLT2
    PLT3 --> PLT4["PLT-04 iOS 실제 기기"]
    DEP --> PLT4
    DEP --> PLT5["PLT-05 Browser Web 안내 페이지"]
    PLT2 --> REL["App 내부 테스트 배포 완료 판단"]
    PLT4 --> REL
```
