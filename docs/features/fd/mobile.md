# FD — mobile (S1 App)

- 작성 : TASK-00000008 (2026-12-12)
- 입력 : [technology-stack.md](../../architecture/technology-stack.md) 2절, ADR-004, ADR-006, [device-security.md](../../security/device-security.md)
- S1 App 하나만 설계한다 (D-02). App Variant는 Build 설정 차이이며 FD에서 기능 차이를 만들지 않는다.
- Platform별 차이는 [platform-specific-features.md](../platform-specific-features.md)에 `-ANDROID` / `-IOS` Feature로 정리했다.
- 대상 OS : Android compile/target SDK 36, iOS 15.0 이상 (WA-03).

| ID | 이름 | Type | Connected IA | Required Capabilities | Constraints | Platforms | Technology (ADR) | Related Requirements | Priority | Acceptance Criteria |
|---|---|---|---|---|---|---|---|---|---|---|
| FD-IDENTITY-101 | 인증 화면 · Session 보관 | UI + Persistence(Secure) | IA-IDENTITY-101 ~ 105, 107 | 로그인·가입·재설정·설정·삭제·재동의(WA-64) 화면, Login Session Credential 안전 저장(OS 보안 저장소), 인증 Redirect | Credential을 일반 저장소·Log에 두지 않음 (SEC-DEVICE-001), 화면 문구 한국어 리소스 | Android, iOS | Flutter 3.32.0, go_router 18.2.0, flutter_riverpod 3.5.0, dio 5.11.1, flutter_secure_storage 11.2.0 (ADR-004) | FR-AUTH 전체, FR-USER-003 ~ 005 | Must | 앱 삭제·재설치 후 Session 없음(iOS Keychain 잔존 값 첫 실행 시 삭제) |
| FD-IDENTITY-102 | SNS 로그인 SDK | OS / External SDK | IA-IDENTITY-106 | Provider별 로그인 UI 호출, nonce 포함 ID Token 획득, Apple authorization code 획득, Provider Session 정리 | Android는 Apple 미제공 (WA-27), Client ID는 Build 설정 | Android(-ANDROID : Google·Kakao), iOS(-IOS : Google·Apple·Kakao) | google_sign_in 7.2.0, sign_in_with_apple 8.2.0, kakao_flutter_sdk_user 2.1.0 (ADR-006) | FR-AUTH-001, 002 | Must | 취소 시 오류 화면 없이 로그인 화면 유지 |
| FD-IDENTITY-103 | Deep Link (Email Link) | OS / Device | IA-IDENTITY-103 | HTTPS 주소(`/web/...`)를 App으로 열기, 설치 안 된 경우 Browser | 연결 검증 파일은 FD-IDENTITY-003, Link 값 Log 금지 (SEC-DEVICE-005) | Android(-ANDROID : App Links), iOS(-IOS : Universal Links) | app_links 7.2.2, go_router (ADR-004) | FR-AUTH-012 | Must | 메일 앱에서 Link → App 화면 열림 |
| FD-PROFILE-101 | Goal 설정 화면 | UI | IA-PROFILE-101, 102 | 숫자 입력, 범위 안내, 기본값 복원 | 숫자 Keyboard | Android, iOS | Flutter, Riverpod, dio (ADR-004) | FR-USER-001, 002 | Must | 범위 밖 입력 시 저장 불가 |
| FD-MEAL-101 | 카메라 | OS / Device | IA-MEAL-101, 105 | Camera-first 촬영 화면, 미리보기, 촬영 시각 | 카메라 권한(거부·영구 거부 처리), 촬영 사진은 App 임시 영역, 업로드 후 삭제 | Android(-ANDROID : CAMERA 권한), iOS(-IOS : NSCameraUsageDescription) | camera 0.12.2 (ADR-004) | FR-MEAL-001, 003 | Must | 권한 거부 → 안내 + 설정 이동 |
| FD-MEAL-102 | 앨범 선택 | OS / Device | IA-MEAL-101, 105 | 사진 1장 선택 | 전체 사진 권한 요청 안 함 (SEC-DEVICE-004) | Android(-ANDROID : Photo Picker), iOS(-IOS : PHPicker, 제한 접근) | image_picker 1.2.4 (ADR-004) | FR-MEAL-002, 003 | Must | 사진 권한 없이 선택 가능 |
| FD-MEAL-103 | 이미지 변환 | OS / Native Library | IA-MEAL-106 | HEIC·PNG → JPEG, 긴 변 1,600px, 품질 조정, 방향 보정 | 결과 5MB 이하 확인, 변환은 Native(UI 멈춤 없음) | Android(-ANDROID), iOS(-IOS : HEIC 기본 형식) | flutter_image_compress 2.5.1 (ADR-004) | FR-MEAL-004 | Must | iPhone HEIC → JPEG 업로드 성공 |
| FD-MEAL-104 | 식사 기록 화면 · API 통신 | UI + Web Client | IA-MEAL-102 ~ 104, IA-QUOTA(남은 횟수 표시) | 인식 진행·결과·수정·Direct Entry·상세·수정·삭제 화면, Multipart 업로드, Timeout·재시도 | 결과는 메모리에만 (WA-24), 추정값 표시 문구 | Android, iOS | Flutter, Riverpod, dio, uuid 4.7.0, freezed·json_serializable (ADR-004) | FR-MEAL-005 ~ 020 | Must | 인식 중 Network 단절 → 재시도 안내 |
| FD-INTAKE-101 | 홈 화면 | UI | IA-INTAKE-101, 103 | 오늘 Daily Intake·Goal 대비·Meal Record 목록·날짜 이동·사진 썸네일 | 썸네일은 인증 Header 붙여 조회, 기기 Cache 금지 | Android, iOS | Flutter, Riverpod, dio, intl 0.20.3 (ADR-004) | FR-INTAKE-001 ~ 006 | Must | 기록 없는 날 빈 상태 표시 |
| FD-INTAKE-102 | 월간 화면 (Chart · 달력) | UI | IA-INTAKE-102 | 월간 추이 Chart, Macro 비율, 시간대 분포, 식사 기록 달력 | 기록 없음 상태 | Android, iOS | fl_chart 1.3.2, table_calendar 3.3.0 (ADR-004) | FR-INTAKE-007 ~ 013 | Must | 미래 월 이동 불가 |
| FD-INTAKE-103 | App Lifecycle · 기기 시간대 | OS / Device | IA-INTAKE-104 (및 CF-04 `X-Time-Zone`) | Foreground 복귀 감지, 기기 IANA 시간대 조회, 날짜 경계 감지 | 시간대 조회 실패 시 요청 보내지 않고 오류 표시 | Android(-ANDROID), iOS(-IOS) | Flutter `AppLifecycleListener`(SDK), 기기 시간대 조회 방법은 미정 (OQ-FEAT-004) | FR-INTAKE-006, FR-MEAL-013 | Must | 시간대 변경 후 복귀 → 새 날짜로 갱신 |

## 공통 FD (공통 기반)

| 외부 요소 | 담당 CF / 기능 번호 | 기술 |
|---|---|---|
| HTTP Client · Interceptor (Credential, 갱신 단일화, `X-App-Version`·`X-App-Platform`·`X-Time-Zone`) | CF-04, CF-12 / 10-04, 10-10 | dio 5.11.1, package_info_plus 9.0.1 |
| 지역화 문구 | CF-10 / 10-08 | flutter_localizations + intl, gen-l10n(ARB) |
| App Shell (Route, 인증 Redirect, 공통 Widget) | 10-12 (후보, OQ-FEAT-007) | go_router 18.2.0 |
