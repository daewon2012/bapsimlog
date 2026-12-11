# Platform-Specific Features

- 작성 : TASK-00000008 (2026-12-12)
- 원칙 : Platform 차이는 FD(필요 시 IA Gateway)에서만 생긴다. EBR·ABR은 Platform과 무관하다. 예외는 EBR-IDENTITY-001 ①(OS별 Login Method 허용 목록)인데, 이것은 Platform 기술 차이가 아니라 업무 규칙(WA-27)이므로 EBR에 둔다.
- 미지원 시 처리 : 아래 "미지원·거부 시" 열. 공통으로 기능을 숨기거나 대체 경로를 보여 주고, 오류 화면으로 끝내지 않는다.

| Platform-Specific ID | 상위 FD | Platform | 차이 | 권한 / 설정 | 미지원·거부 시 | 근거 |
|---|---|---|---|---|---|---|
| FD-IDENTITY-102-ANDROID | SNS 로그인 SDK | Android | Google, Kakao만. Apple 로그인 없음 | Google Client ID, Kakao Native App Key, Kakao 키 해시 등록 | Apple 버튼 미표시, Server도 `UNSUPPORTED_LOGIN_METHOD` | WA-27, BR-AUTH-001 |
| FD-IDENTITY-102-IOS | SNS 로그인 SDK | iOS | Google, Apple, Kakao. Apple은 authorization code로 연결 해제 값 제공 | Sign in with Apple Capability, URL Scheme(Google·Kakao), `LSApplicationQueriesSchemes`(Kakao) | SDK 오류 → 재시도 안내 | App Store 심사 기준(SNS 로그인 제공 시 Apple 로그인), SEC-PRIV-007 |
| FD-IDENTITY-103-ANDROID | Deep Link | Android | App Links (`autoVerify`) | Intent Filter + `assetlinks.json` (FD-IDENTITY-003) | 검증 실패 → Browser로 Web 안내 페이지 (같은 기능) | WA-26, SEC-DEVICE-005 |
| FD-IDENTITY-103-IOS | Deep Link | iOS | Universal Links | Associated Domains + `apple-app-site-association` | 같음 | WA-26, SEC-DEVICE-005 |
| FD-MEAL-101-ANDROID | 카메라 | Android | 런타임 CAMERA 권한 | `CAMERA` | 거부 → 안내 + 설정 이동, 앨범 선택·Manual Entry 경로 제공 | FR-MEAL-003 |
| FD-MEAL-101-IOS | 카메라 | iOS | 최초 사용 시 권한 Dialog, 이후 설정에서만 변경 | `NSCameraUsageDescription` (한국어 사유) | 같음 | FR-MEAL-003 |
| FD-MEAL-102-ANDROID | 앨범 선택 | Android | Photo Picker (Android 13 이상 시스템, 이하 Backport) — 저장소 권한 없음 | 없음 | Picker 없음 → image_picker 기본 동작 | SEC-DEVICE-004 |
| FD-MEAL-102-IOS | 앨범 선택 | iOS | PHPicker — 제한 접근 상태에서도 선택 가능 | `NSPhotoLibraryUsageDescription`(Plugin 요구 시) | 같음 | SEC-DEVICE-004 |
| FD-MEAL-103-ANDROID | 이미지 변환 | Android | 입력 주로 JPEG·PNG·WebP, HEIC는 기기에 따라 | 없음 | 변환 실패 → "다른 사진 선택" 안내 | FR-MEAL-004, WA-36 |
| FD-MEAL-103-IOS | 이미지 변환 | iOS | 기본 촬영 형식 HEIC → JPEG 변환 필수 | 없음 | 같음 | FR-MEAL-004, WA-36 |
| FD-INTAKE-103-ANDROID | App Lifecycle · 시간대 | Android | 시간대 변경 Broadcast, Foreground 복귀 | 없음 | 시간대 조회 실패 → 날짜 의존 요청 중단 + 오류 표시 | FR-INTAKE-006, WA-22 |
| FD-INTAKE-103-IOS | App Lifecycle · 시간대 | iOS | 시간대 변경 Notification, Foreground 복귀 | 없음 | 같음 | FR-INTAKE-006, WA-22 |
| FD-OPS-003-ANDROID | App 배포 Platform | Android | Google Play Console 내부 테스트 (AAB, 업로드 Key 서명) | 서명 Key는 Repository 밖 | 업로드 실패 → 배포 기록 실패 | FR-OPS-009 |
| FD-OPS-003-IOS | App 배포 Platform | iOS | App Store Connect TestFlight (IPA, macOS Build 필요) | 인증서·Profile은 Repository 밖 | Mac은 사용자가 준비, Agent는 절차 문서·Script만 (WA-65) | FR-OPS-009 |

## 요약

| 구분 | 수 |
|---|---|
| mobile Platform-Specific | 12 (상위 FD 6개 × 2) |
| Operator CLI Platform-Specific | 2 (FD-OPS-003 × 2) |
| Platform에 따라 EBR / ABR이 달라지는 경우 | 없음 (EBR-IDENTITY-001은 업무 규칙) |
