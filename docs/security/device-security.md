# 밥심로그 Device Security 정책 (S1 App · User 기기)

- 작성 : TASK-00000006 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/security.md` 21 ~ 22절, 77 ~ 79절
- 상위 문서 : [security-policy.md](security-policy.md)
- Related Features : TBD (TASK-00000008). 모든 정책 Status `Draft`.

---

## 1. 범위

| 항목 | 판단 |
|---|---|
| 관리 대상 Device (IoT, 매장 단말 등) | **Not Applicable** — 밥심로그에는 Server가 등록·제어하는 Device가 없다. Device Identity, Device Credential, Provisioning, Device Command, 원격 Firmware Update 정책은 해당 없음 (지침서 21·22·77·78절). |
| User 기기 (Android·iOS 휴대폰) | **적용** — S1 App이 Login Session을 보관하고 Meal Photo를 다룬다. User 기기는 밥심로그가 통제하지 못하는 **신뢰할 수 없는 환경**으로 보고, 기기 안에 꼭 필요한 값만 짧게 둔다. |
| 기기 물리 보안 (분실·도난, 저장소 추출) | 일부 적용 — OS 보안 저장소와 Server 측 무효화로 대응. 기기 잠금·암호화는 OS·User 책임 (지침서 79절, Scope 밖으로 기록). |

## 2. Device Security 정책

### SEC-DEVICE-001 Login Session 기기 보안 저장

| 항목 | 내용 |
|---|---|
| Purpose | 기기 저장소에서 Login Session을 꺼내 다른 곳에서 쓰는 것을 막는다. |
| Policy | ① Login Session Credential은 **OS 보안 저장소**(Android Keystore 기반 암호화 저장소, iOS Keychain)에만 저장한다. 일반 파일·SharedPreferences·UserDefaults·Database·로그에 두지 않는다 ② iOS Keychain 항목은 "기기 잠금 해제 후 접근 + 이 기기 전용(다른 기기로 이전 안 됨)" 수준으로 저장한다 ③ Android 자동 Backup·기기 이전 대상에서 Login Session 저장 위치를 제외한다 ④ **iOS 재설치 후 첫 실행에는 남아 있는 Keychain 로그인 정보를 지우고 로그인 진입 화면을 보여 준다** (NFR-SEC-010·SCN-MOBILE-AUTH-003 TBD 결정) ⑤ 기기 이전·Backup 복원으로 Login Session이 다른 기기로 옮겨지지 않는다 (NFR-SEC-010 TBD 결정). |
| Denied | 평문 저장, Backup 포함, 재설치 후 자동 로그인 |
| Threats | TH-03, TH-27 |
| Related | NFR-SEC-010, FR-AUTH-015, SCN-MOBILE-AUTH-003, constraints.md 4절 |
| Verification | TEST-SEC-063 (App 데이터 영역 일반 파일에서 Login Session 검색 0건, 재설치 후 로그인 화면, NFR-SEC-010 AC-1·2) |
| Status | Draft |

### SEC-DEVICE-002 기기 데이터 정리

| 항목 | 내용 |
|---|---|
| Purpose | 로그아웃·Account Deletion 후 기기에 이전 User 데이터가 남지 않게 한다 (공용·중고 기기 대비). |
| Policy | ① Logout, Account Deletion 완료, 다시 로그인 필요 응답(SEC-SESS-007), 갱신 실패 시 : 보안 저장소의 Login Session, 메모리·Cache의 User 데이터(Meal Record, Meal Photo Cache, Daily Intake)를 지운다 ② S1 App은 식사 데이터를 Offline 저장하지 않는다 (WA-05). 표시용 Cache를 두면 App 전용 영역에만 두고 위 계기에 삭제한다 ③ 저장하지 않은 Recognition Result는 App 종료 시 버린다 (WA-24) ④ 촬영·변환 중 만든 임시 사진 파일은 업로드 완료·취소 시 바로 삭제하고, 기기 사진 앨범(갤러리)에 저장하지 않는다 (User가 원하면 OS 기능으로 따로 저장) ⑤ 기기 화면 캡처 방지는 요구하지 않는다. |
| Threats | TH-27, TH-24 |
| Related | FR-AUTH-013, FR-AUTH-016, FR-USER-004, WA-05, WA-24 |
| Verification | TEST-SEC-064 |
| Status | Draft |

### SEC-DEVICE-003 릴리즈 빌드 보안 설정

| 항목 | 내용 |
|---|---|
| Policy | ① 릴리즈 빌드는 평문 HTTP를 허용하지 않는다 (Android Network Security Config, iOS ATS 예외 없음 — SEC-NET-005 ⑤). Test·Stage 평문 예외는 내부 테스트 빌드에만 (SEC-NET-006) ② 릴리즈 빌드에서 Debug 기능·개발용 메뉴·상세 로그를 끈다 ③ App 로그(콘솔)에 Login Session, Email, 식사 데이터를 쓰지 않는다 ④ Code 난독화·Symbol 분리를 권장한다 (Should) — Secret을 숨기는 수단이 아니다 (Secret은 처음부터 넣지 않음, SEC-SECRET-004) ⑤ 내부 테스트 배포(WA-10) 빌드도 같은 서명·보안 설정을 쓴다. |
| Threats | TH-19, TH-18, TH-24 |
| Related | NFR-SEC-003 AC-2, NFR-SEC-009, NFR-DEPLOY-007 |
| Verification | TEST-SEC-030, TEST-SEC-036 |
| Status | Draft |

### SEC-DEVICE-004 OS 권한 최소화

| 항목 | 내용 |
|---|---|
| Policy | ① 카메라 권한은 촬영할 때 요청한다 ② 앨범 선택은 OS 사진 선택기(Android Photo Picker, iOS PHPicker)를 우선 사용해 전체 사진 접근 권한을 요청하지 않는다 (SCN-ERR-AUTHZ-003 Note, 최종 결정은 Architecture) ③ **위치 권한을 요청하지 않는다** ④ 연락처·마이크 등 업무에 필요 없는 권한을 요청하지 않는다 ⑤ iOS 권한 사용 목적 설명과 App 개인정보 항목 신고를 실제 사용과 맞춘다 (SEC-PRIV-006). |
| Threats | TH-14 |
| Related | FR-MEAL-001 ~ 003, NFR-PRIV-006, SCN-MOBILE-OPS-001 |
| Verification | TEST-SEC-065 (Manifest·Info.plist 권한 목록 검사) |
| Status | Draft |

### SEC-DEVICE-005 Email Link(Deep Link) 처리

| 항목 | 내용 |
|---|---|
| Policy | ① S1 App은 검증된 App Links·Universal Links(SEC-NET-010)로 들어온 Link만 처리하고 정해진 경로(인증, 재설정)만 받아들인다 ② Link 값은 Server로 보내 처리하며 기기에 저장·로그 기록하지 않는다 ③ Link 처리로 자동 로그인·Account 전환을 하지 않는다 (SEC-AUTHN-011) ④ 알 수 없는 경로·형식의 Link는 무시한다. |
| Threats | TH-07 |
| Related | FR-AUTH-012, SCN-MOBILE-AUTH-002 |
| Verification | TEST-SEC-038 |
| Status | Draft |

### SEC-DEVICE-006 Root·Jailbreak 기기와 App 무결성

| 항목 | 내용 |
|---|---|
| Policy | Root·Jailbreak 기기 탐지와 차단은 **요구하지 않는다** (Could). Reason : 보호 대상이 User 본인 데이터이고, Server 측 권한·한도 통제(SEC-AUTHZ-*)가 기기 상태와 무관하게 동작한다. App 무결성 확인은 AI 비용 남용 관측 시 도입을 검토한다 (SEC-API-009, OQ-SEC-008). |
| Status | Draft (Not Required) |

## 3. Device Physical Risk (지침서 79절)

| 위험 | 대응 |
|---|---|
| 기기 분실·도난 (잠금 해제 상태) | Account Deletion 재인증 (SEC-AUTHN-014), 다른 기기에서 비밀번호 재설정 시 전체 Login Session 무효 (SEC-AUTHN-013) |
| 기기 분실 (잠금 상태) | OS 보안 저장소 + 기기 잠금 해제 후 접근 (SEC-DEVICE-001) |
| 저장소 추출·Backup 추출 | Backup 제외·기기 전용 저장 (SEC-DEVICE-001 ②③), Offline 데이터 없음 (SEC-DEVICE-002) |
| 공장 초기화·재설치 | 재설치 후 남은 로그인 정보 삭제 (SEC-DEVICE-001 ④) |
| 원격 로그아웃 (특정 기기만) | 제공하지 않음 — 비밀번호 재설정(Email Login) 또는 Operator 긴급 무효화(SEC-SESS-004 ⑤)로 대응. 기기 목록 관리 기능은 요구사항 없음 |
