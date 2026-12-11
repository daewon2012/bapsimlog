# 8단계 : Client·장비 통제

- 작성 : TASK-00000009 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/architecture-security.md` 13절
- 참조 (재정의하지 않음) : User 기기 보안 정책은 [device-security.md](../../security/device-security.md) (SEC-DEVICE-001 ~ 006), Platform 차이는 [platform-specific-features.md](../../features/platform-specific-features.md), mobile FD는 [fd/mobile.md](../../features/fd/mobile.md)
- 관리 대상 장비(IoT·매장 단말)는 없다 (security-policy.md 5절). 이 문서의 "Client"는 S1 App(`mobile`, Android·iOS)과 Web 안내 페이지를 여는 Browser다.

## 1. Credential·데이터 저장 보호

| 대상 | 저장 위치 | 구현 | Platform 차이 | CTRL |
|---|---|---|---|---|
| 사용·갱신 Credential | OS 보안 저장소만 | `SessionStorePort` 구현 = flutter_secure_storage 11.2.0. 일반 파일·SharedPreferences·UserDefaults·Log에 쓰지 않는다 | Android : Keystore 기반 암호화 저장 / iOS : Keychain `accessibility = unlocked_this_device` (잠금 해제 후 접근, 이 기기 전용 — 기기 이전·iCloud Keychain 제외) | CTRL-CLIENT-001 |
| Android 자동 Backup | 제외 | `AndroidManifest.xml`의 `android:allowBackup="false"` 또는 `dataExtractionRules`·`fullBackupContent`로 보안 저장소 파일 제외 (FD-IDENTITY-101-ANDROID) | Android만 | CTRL-CLIENT-001 |
| iOS 재설치 잔존 Keychain | 첫 실행 시 삭제 | App 영역(UserDefaults)에 "설치 후 첫 실행 완료" 표식이 없으면 Keychain 로그인 정보를 지우고 로그인 화면 (SEC-DEVICE-001 ④) | iOS만 (FD-IDENTITY-101-IOS) | CTRL-CLIENT-001 |
| 식사 데이터·Recognition Result | 메모리만 | Riverpod 상태. 로컬 Database 없음 (ADR-004). 사진 썸네일은 인증 Header로 받아 메모리 Image로만 (디스크 Cache 없는 Image 로딩, `no-store` 존중) | 공통 | CTRL-CLIENT-002 |
| 촬영·변환 임시 파일 | App 임시 디렉터리 | 업로드 완료·취소·App 종료 시 삭제, 기기 앨범에 저장하지 않음 | 공통 (FD-MEAL-101, 103) | CTRL-CLIENT-002 |
| Email Link 값 | 저장 안 함 | Deep Link URI에서 꺼낸 값은 Server 호출 인자로만 쓰고 Route 위치(History)·Log·상태 저장에 넣지 않음 | 공통 | CTRL-CLIENT-006 |

### 정리 계기 (SEC-DEVICE-002, CTRL-CLIENT-002)

| 계기 | 정리 대상 | 구현 위치 |
|---|---|---|
| Logout (ABR-IDENTITY-107) | 보안 저장소 Credential, Riverpod 상태 전체(`ProviderContainer` 재생성), 메모리 Image Cache, 임시 파일, SNS SDK Session(`sign_out`) | mobile ABR-IDENTITY-107, FD-IDENTITY-101 |
| Account Deletion 완료 (ABR-IDENTITY-108) | 같음 + 뒤로 가기 이력 제거 | mobile ABR-IDENTITY-108 |
| `AUTHENTICATION_REQUIRED` 수신, 갱신 실패 | 같음 → 로그인 화면 | CF-04 Dio Interceptor (CTRL-CLIENT-003) |

## 2. 통신·빌드 보안 (SEC-DEVICE-003)

| 항목 | Android | iOS | CTRL |
|---|---|---|---|
| 평문 통신 | 릴리즈(main) `network_security_config.xml` : `cleartextTrafficPermitted="false"`, 사용자 추가 CA 신뢰 안 함. 내부 테스트 Flavor(debug / internal)만 Test·Stage Domain에 평문 허용 Overlay | 릴리즈 `Info.plist` ATS 예외 없음. 내부 테스트 Build Configuration만 Test·Stage Domain 예외 | CTRL-CLIENT-004 |
| Debug 기능 | `kReleaseMode`에서 개발 메뉴·상세 Log·환경 전환 UI 제거 (Compile 시 분기) | 같음 | CTRL-CLIENT-004 |
| 난독화 | `flutter build appbundle --obfuscate --split-debug-info=<저장소 밖 경로>` (Should) | `flutter build ipa --obfuscate --split-debug-info=...` | CTRL-CLIENT-004 |
| 서명 | Upload Key(저장소 밖) + Google Play App Signing. 내부 테스트 트랙도 같은 서명 | Apple Distribution 인증서 (macOS 빌드 환경, WA-65) | CTRL-SECRET-009 |
| App 안 Secret | 없음. `--dart-define`은 API 주소·환경 이름·SNS Client ID(공개 값)만 | 같음 | CTRL-SECRET-004 |
| App Log | `print` 금지(Lint `avoid_print`), `AppLogger`는 Debug Build에서만 Console 출력, Credential·Email·식사 데이터 Field 금지 | 같음 | CTRL-CLIENT-009 |
| Server 인증서 | OS 기본 신뢰 저장소 + Dio 기본 검증 (검증 끄기 Callback 금지). Certificate Pinning은 하지 않는다 — ACME 인증서 자동 교체와 충돌, 1차 범위 위험 수준 대비 운영 부담 | 같음 | CTRL-CLIENT-004 |

- Test·Stage 평문 예외는 SEC-NET-006 ③ 조건(내부 테스트 빌드의 Test·Stage 주소에만)을 Build Flavor로 강제한다. 릴리즈 빌드 검사(CTRL-CLIENT-004 검증)가 이를 확인한다.

## 3. OS 권한 (SEC-DEVICE-004, platform-specific-features.md)

| 권한 | Android | iOS | 요청 시점 | CTRL |
|---|---|---|---|---|
| 카메라 | `CAMERA` | `NSCameraUsageDescription` (목적 문구 한국어) | 촬영 화면 진입 시 (FD-MEAL-101) | CTRL-CLIENT-005 |
| 사진 | 권한 없음 — Android Photo Picker (`image_picker` 1.2.4). `READ_MEDIA_IMAGES`·`READ_EXTERNAL_STORAGE` 미선언 | PHPicker (권한 없이 선택), `NSPhotoLibraryUsageDescription`은 Plugin 요구 시 목적 문구만 | 앨범 선택 시 | CTRL-CLIENT-005 |
| 마이크 | 미선언 — `camera` Plugin `enableAudio: false`, Plugin이 병합하는 `RECORD_AUDIO`는 Manifest `tools:node="remove"`로 제거 | `NSMicrophoneUsageDescription` 미포함 | - | CTRL-CLIENT-005 |
| 위치 | 미선언 (Plugin 병합 시 `tools:node="remove"`) | 미포함 | - | CTRL-CLIENT-005 |
| 연락처·광고 식별자 | 미선언, 광고 SDK 없음 | 미포함, App Tracking 없음 | - | CTRL-CLIENT-005 |
| 인터넷 | `INTERNET` | - | - | - |

- iOS Privacy Manifest(`PrivacyInfo.xcprivacy`)와 App Store App Privacy·Google Play Data safety 신고를 실제 수집과 맞춘다 (SEC-PRIV-006, CTRL-DATA-012).

## 4. 사진 메타데이터 (SEC-FILE-002 ①, SEC-PRIV-010)

| 단계 | 위치 | 구현 | CTRL |
|---|---|---|---|
| 촬영 일시 추출 | mobile IA-MEAL-105 / 106 | 변환 전에 EXIF 촬영 일시만 읽어 별도 입력 값(`capturedAt`)으로 보낸다 (WA-29) | CTRL-CLIENT-007 |
| 메타데이터 제거 | mobile FD-MEAL-103 | `flutter_image_compress`로 JPEG 변환 시 `keepExif: false` (위치·기기 정보 제거), 긴 변 1,600px | CTRL-CLIENT-007 |
| Server 재제거 | backend IA-MEAL-009 | App 처리와 관계없이 재인코딩 (CTRL-APP-013) | CTRL-APP-013 |

## 5. Client 갱신 파일 무결성

| 대상 | 방식 |
|---|---|
| S1 App 배포 | Store(Play 내부 테스트 트랙, TestFlight)가 서명 검증을 수행한다. App 자체 갱신 Download 기능은 없다 |
| 보안 결함 대응 | Server `MIN_SUPPORTED_APP_VERSION` 상향으로 이전 App을 426 `UNSUPPORTED_APP_VERSION`으로 거부 → 업데이트 안내 (CTRL-APP-017) |

## 6. 장비에서 받은 값의 검증 위치

| 값 | 받는 곳 | 검증 (최종 판정은 Server) |
|---|---|---|
| 기기 시간대 (`X-Time-Zone`) | backend FD Middleware → IA | IANA 이름 목록(`zoneinfo`)에 있는 값만, 없으면 422 `TIME_ZONE_REQUIRED` |
| App 버전·Platform (`X-App-Version`, `X-App-Platform`) | backend FD Middleware | 형식 검증, 권한 근거로 쓰지 않음 (Login Method OS 허용 판정에만) |
| 촬영 일시 | backend IA-MEAL-001 → EBR-MEAL-005 | RFC 3339, 미래 허용 오차 규칙 |
| 사진 Byte | backend IA-MEAL-009 | 파일 서명·Decode·픽셀 상한 (CTRL-APP-012) |
| SNS ID Token | backend IA-IDENTITY-016 / EBR-IDENTITY-002 | 서명·iss·aud·exp·nonce·재사용 (CTRL-AUTH-008) |

## 7. Root·Jailbreak·App 무결성 (SEC-DEVICE-006, SEC-API-009 ③)

- **도입하지 않는다** (Could, OQ-SEC-008 Closed — security-overview.md 5절). 기기 상태와 무관하게 Server 측 인증·소유·한도 통제가 동작한다.
- 도입 판단 기준 (CTRL-CLIENT-008, 감시는 CTRL-LOG-007) : ① Daily AI Call Cap 도달이 최근 7일 중 3일 이상 ② 한 출처·짧은 기간의 Account 생성 급증이 반복 ③ AI 비용이 설정 예산을 초과. 하나라도 충족하면 Play Integrity API / App Attest 도입을 새 ADR로 검토한다.

## 8. Browser (Web 안내 페이지)

| 항목 | 구현 | CTRL |
|---|---|---|
| Script | 페이지는 JavaScript 없이 HTML Form만 (CSP `script-src 'none'`) | CTRL-APP-005, 019 |
| Link 값 유출 | `Referrer-Policy: no-referrer`, `Cache-Control: no-store`, 외부 리소스(CDN·글꼴·분석) 없음 | CTRL-APP-019 |
| Frame | `frame-ancestors 'none'` + `X-Frame-Options: DENY` | CTRL-APP-019 |
