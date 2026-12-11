# Client Application 배포 (S1 App 내부 테스트)

- 작성 : TASK-00000011 (2026-12-12)
- 지침서 : deploy.md 13.3절
- 관련 : UC-OPS-005, FR-OPS-009, NFR-DEPLOY-007, WA-10, WA-65, ABR-OPS-005, FD-OPS-003, [client-device-controls.md](../architecture/security/client-device-controls.md), [supply-chain-controls.md](../architecture/security/supply-chain-controls.md) 7절
- 범위 : Android **Play Console 내부 테스트 트랙**, iOS **TestFlight 내부 테스트**까지. 정식 Store 출시는 사용자가 수행한다 (WA-10).
- iOS Build·서명·업로드는 사용자가 준비한 Mac(macOS + Xcode)에서 수행한다. Agent는 Windows 개발 PC에서 Android만 Build·검증하고, iOS는 이 절차와 Script만 제공한다 (WA-65).

## 1. 산출물과 Build

| Platform | 산출물 | Build 위치 | Script | 서명 |
|---|---|---|---|---|
| Android | AAB (`app-release.aab`) | 개발 PC (Windows, PowerShell 7) | `src/deploy/mobile/build-android.ps1` | Upload Key (`*.jks`) + `key.properties` — `src/mobile/android/`, Git 제외 (SI-14). Play App Signing 사용 |
| iOS | IPA | 사용자 Mac (Bash) | `src/deploy/mobile/build-ios.sh` | Apple Distribution 인증서 + Provisioning Profile (Xcode 자동 서명 또는 `--export-options`) (SI-15, 16) |

| 항목 | 규칙 |
|---|---|
| 버전 | `--build-name`(=`-BuildName`) : App 버전 `x.y.z` (Server 버전과 별개). `--build-number` : Store 업로드마다 1씩 증가 (같은 번호 재업로드 불가) |
| 연결 Server | `--env env.test`(Test Host) 또는 `--env env.pub`(Pub Host)의 **공개 값만** `--dart-define`으로 넣는다 : `APP_ENV`, `PUBLIC_BASE_URL`, SNS 공개 Client ID. Secret은 넣지 않는다 (CTRL-SECRET-004) |
| 난독화 | `--obfuscate --split-debug-info=src/.build/mobile/<platform>-<버전>+<번호>/symbols` (Symbol 파일은 Crash 분석용으로 보관, Git 제외) |
| 결과물 검사 | Build 후 압축 해제 → Private Key·API Key 패턴, Android 평문 통신 허용(`usesCleartextTraffic="true"`), iOS ATS 예외(`NSAllowsArbitraryLoads`) 검사 → 발견 시 종료 코드 2 (CTRL-CLIENT-004, 005) |
| 무결성 | Script가 산출물 SHA-256을 출력한다. Store 업로드 후에는 Store 서명이 무결성을 보장한다 |

## 2. 사전 준비 (사용자)

| 항목 | Android | iOS |
|---|---|---|
| 개발자 계정 | Google Play Console (개인 계정 + 2단계 인증, CTRL-SECRET-009) | Apple Developer Program, App Store Connect |
| App 등록 | Package 이름 `bapsimlog` 포함 역도메인 (Domain 확정 후, WA-56) | Bundle ID 같음 |
| 서명 Key | Upload Key 생성(`keytool`), 개발 PC 보호 경로 + 별도 Backup | Distribution 인증서·Profile |
| 내부 테스터 | 내부 테스트 트랙 테스터 Email 목록 (최대 100명) | TestFlight 내부 테스트 그룹 (App Store Connect 사용자) |
| 도구 | Flutter 3.32.0, Android SDK 36 (개발 환경 TASK) | Mac + Xcode, Flutter 3.32.0, Transporter |

## 3. Android 내부 테스트 배포 절차

1. Server 확인 : 연결할 환경(`env.test` 또는 `env.pub`)에 App이 요구하는 Server 버전이 배포·확인되어 있다 (4절 호환 정책).
2. Dry-run : `pwsh -File src/deploy/mobile/build-android.ps1 -Env env.test -BuildName 1.0.0 -BuildNumber 1 -DryRun` → 실행할 `flutter build` 명령 확인.
3. Build : 같은 명령에서 `-DryRun`을 뺀다 → `AAB : …app-release.aab`, `SHA-256 : …` 출력, 종료 코드 0.
4. 업로드 : Play Console → 앱 → 테스트 → 내부 테스트 → 새 버전 만들기 → AAB 업로드 → 출시 노트 → 검토 후 출시.
5. 확인 : 내부 테스터 기기에서 테스트 링크로 설치 → 로그인 → Daily Intake 조회.
6. 기록 : App 버전·Build 번호·연결 환경·SHA-256·업로드 일시를 Release 기록(TASK report)에 남긴다.
- 실패 시 : 서명·Build 실패 → 원인 수정 후 다시 Build (업로드 전이므로 영향 없음). Play Console 거절 → 사유 수정 후 Build 번호를 올려 다시 업로드 (UC-OPS-005 E2).

## 4. iOS TestFlight 배포 절차 (사용자 Mac)

1. Mac에서 저장소를 받고 `src/env.test`(또는 `env.pub`)가 최신인지 확인한다 (`.local` 파일은 필요 없다 — Secret을 쓰지 않는다).
2. Dry-run : `./src/deploy/mobile/build-ios.sh --env env.test --build-name 1.0.0 --build-number 1 --dry-run`
3. Build : `--dry-run`을 빼고 실행 → `IPA : …`, `SHA-256 : …`
4. 업로드 : Transporter 앱으로 IPA 업로드 (또는 Xcode Organizer → Distribute App → App Store Connect).
5. App Store Connect → TestFlight → 처리 완료 대기 → 수출 규정 답변 → 내부 테스트 그룹에 Build 추가.
6. 확인 : 내부 테스터 기기의 TestFlight 앱에서 설치 → 로그인 → Daily Intake 조회.
- 외부 테스터 배포는 Apple Beta App Review가 필요하다 (범위 밖, 사용자 판단).

## 5. Server와의 버전 호환 정책

| 규칙 | 내용 |
|---|---|
| API 버전 | App은 `/api/v1`만 사용한다. Server는 `/api/v1`에서 하위 호환을 유지한다 (필드 추가만, 삭제·의미 변경 금지). 호환되지 않는 변경은 `/api/v2` + 새 App |
| 배포 순서 | **Server 먼저, App 나중.** 새 API를 쓰는 App은 그 API가 있는 Server 버전이 `env.test`·`env.pub`에 배포된 뒤 Build·배포한다 (UC-OPS-005 E3) |
| 최소 App 버전 | Server 설정 `MIN_SUPPORTED_APP_VERSION`보다 낮은 App(`X-App-Version` Header)은 426 → 업데이트 안내 (CF-12). 올릴 때는 새 App이 내부 테스터에게 배포·설치된 뒤 `src/env.<환경>` 수정 → `release.sh --env <파일> --config-only` (ABR-OPS-005 ①) |
| Server Rollback 시 | 되돌린 Server가 최신 App의 새 API를 모르면 App 일부 기능이 오류가 날 수 있다 → API는 Expand 방식으로 추가하고, 새 API를 쓰는 App 배포는 Server 버전이 안정된 뒤(Test 확인 + Pub 배포 후)에 한다 |
