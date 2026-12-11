# Mobile Scenario — AUTH (Android / iOS)

- 작성 : TASK-00000003 (2026-12-12)
- 지침서 6절 : Platform Scenario는 Common Scenario의 비즈니스 의미를 바꾸지 않고, Android와 iOS에서 실제로 다른 부분만 기록한다.
- Platform : Mobile = S1 App (Android: compile/target SDK 36, iOS: 최소 15.0 — WA-03). Web Client 없음 (OUT-01).
- 구체적인 화면 배치·문구는 Screen Definition 단계에서 정한다. SDK·Library 선택은 Architecture 단계에서 정한다.

---

## SCN-MOBILE-AUTH-001 SNS Login (Android / iOS)

| 항목 | 내용 |
|---|---|
| Common Scenario | [SCN-COM-AUTH-001](../common/authentication.md#scn-com-auth-001-sns-login) SNS Login |
| Related Use Case | UC-AUTH-001 (A2 iOS, A3 Android) |
| Platform | Mobile (Android, iOS) |
| Actors | User, S1 App, OS 인증 화면 / SNS 앱, SNS Identity Provider |
| Entry Point | 로그인 진입 화면 (로그인 상태가 아닐 때 App 시작 시) |
| Platform Preconditions | Network 연결. SNS 앱 설치 여부는 무관 (미설치 시 브라우저 기반 인증). |

**Platform Flow**
1. User가 SNS Login 방식을 선택한다.
2. S1 App이 해당 SNS의 인증 화면을 연다.
   - Google: Android는 기기 Google 계정 선택 화면, iOS는 OS 인증 세션(브라우저 기반) 화면.
   - Kakao: 카카오톡 앱이 설치되어 있으면 앱 간 전환 인증, 없으면 카카오 계정 웹 인증 (Android·iOS 공통).
   - Apple: iOS는 OS의 Sign in with Apple 화면(Face ID·Touch ID·기기 암호). Android에서는 Apple 로그인을 제공하지 않는다 (WA-27).
3. User가 인증하고 정보 제공에 동의한다. 다른 앱·브라우저로 전환된 경우 인증 후 S1 App으로 돌아온다.
4. S1 App이 인증 결과를 Server System에 보낸다 (Common 5번 이후 동일).
5. 첫 로그인이면 약관·개인정보 동의를 받는다 (Common 7번).
6. 홈으로 이동하고 로그인 진입 화면은 뒤로 가기 대상에서 제외한다.

**User / System Interaction**
| 구분 | Android | iOS |
|---|---|---|
| SNS 방식 노출 | Google, Kakao (+Email). Apple 로그인 없음 (WA-27) | Apple, Google, Kakao — Apple 로그인을 다른 SNS Login과 함께 제공 (RC-08, App Store 4.8) |
| Apple 로그인 Email | 해당 없음 (WA-27) | User가 Email 가리기를 선택하면 Apple 중계 Email이 전달된다. WA-23에 따라 Email로 Account를 연결하지 않으므로 업무 흐름 영향 없음 |
| 이름 정보 | SNS별 제공 범위 | Apple은 최초 인증 시에만 이름을 전달한다 (이름 사용 여부 TBD) |
| 뒤로 가기 | 시스템 뒤로 가기로 인증 화면 닫기 → 취소로 처리 | 인증 화면 닫기·취소 → 취소로 처리 |

**Platform Validation** : 인증 결과는 반드시 Server System이 검증한다. S1 App은 결과를 신뢰해 로그인 상태를 만들지 않는다 ([SCN-BACKEND-AUTH-001](../backend/authentication.md)).

**Platform Result** : Login Session이 기기 보안 저장소에 저장되고 홈이 표시된다.

**Platform Constraints**
- iOS: SNS Login을 제공하면 Sign in with Apple(또는 App Store 4.8 조건 충족 로그인)을 함께 제공해야 한다 (R-05, WA-02).
- 인증 중 앱 전환으로 S1 App이 Background가 될 수 있다. Android에서 메모리 부족으로 App Process가 종료되면 인증 결과를 받지 못하고 로그인 진입 화면부터 다시 시작한다.

**Failure Scenario References** : [SCN-ERR-AUTH-001](../error/authentication.md) (취소·실패), SCN-ERR-AUTH-002 (SNS 장애), SCN-ERR-AUTH-003 (검증 실패), SCN-ERR-AUTH-004 (동의 거부), [SCN-ERR-NETWORK-001](../error/network.md)

---

## SCN-MOBILE-AUTH-002 Email 인증·비밀번호 재설정 Link 열기

| 항목 | 내용 |
|---|---|
| Common Scenario | [SCN-COM-AUTH-002](../common/authentication.md#scn-com-auth-002-email-sign-up) 9~10번, [SCN-COM-AUTH-004](../common/authentication.md#scn-com-auth-004-email-password-reset) 5~6번 |
| Related Use Case | UC-AUTH-002, UC-AUTH-004 |
| Platform | Mobile (Android, iOS) |
| Actors | User, 메일 앱, OS, S1 App |
| Entry Point | User의 메일 앱에서 인증·재설정 Link 선택 |
| Platform Preconditions | S1 App이 같은 기기에 설치되어 있다. |

**Platform Flow**
1. User가 메일 앱에서 Link를 선택한다.
2. OS가 Link를 S1 App에 연결한다.
   - Android: 검증된 App Link로 S1 App이 바로 열린다. 검증되지 않으면 앱 선택 화면이 나올 수 있다.
   - iOS: Universal Link로 S1 App이 바로 열린다. 일부 메일 앱 내부 브라우저에서는 앱으로 넘어가지 않을 수 있다.
3. S1 App이 Link 정보를 Server System에 보내 유효성을 확인한다.
4. Email 인증 Link이면 인증 완료를 알리고 Email Login으로 안내한다.
5. 재설정 Link이면 새 비밀번호 입력을 받고 제출한다.
6. 결과를 안내하고 Email Login으로 이동한다.

**Platform Validation** : 새 비밀번호 규칙 1차 검사는 App에서, 최종 검증은 Server System에서 수행한다 (규칙 TBD, TASK-00000006).

**Platform Constraints**
- S1 App이 설치되지 않은 기기(PC 메일 등)나 App으로 넘어가지 않는 환경에서 Link를 열면 처리할 Client가 없다 (Web Client 없음, OUT-01). 이 경우 Server System이 제공하는 웹 안내 페이지(앱 설치 안내 + 비밀번호 재설정 입력)가 열린다 (WA-26). Email 인증 Link를 웹 안내 페이지에서 바로 인증 완료할지는 WA-26에 명시되지 않아 TBD. 이 페이지는 Web Client(OUT-01)가 아니라 Link 처리용 안내 페이지다.
- 로그인 상태에서 다른 Account의 재설정 Link를 연 경우의 처리는 TBD (보안 정책).

**Failure Scenario References** : [SCN-ERR-AUTH-009](../error/authentication.md) (Link 만료·재사용), SCN-ERR-AUTH-006 (비밀번호 규칙), [SCN-ERR-NETWORK-001](../error/network.md)

---

## SCN-MOBILE-AUTH-003 App 실행·Foreground 복귀 시 Login Session 확인

| 항목 | 내용 |
|---|---|
| Common Scenario | [SCN-COM-AUTH-006](../common/authentication.md#scn-com-auth-006-authentication-check-login-session-확인갱신) Authentication Check |
| Related Use Case | UC-AUTH-010 |
| Platform | Mobile (Android, iOS) |
| Actors | User, OS, S1 App, Server System |
| Entry Point | App 아이콘 실행(Cold Start), 다른 앱에서 복귀(Foreground), Link로 실행 |

**Platform Flow**
1. S1 App이 시작되거나 Foreground로 돌아온다.
2. S1 App이 기기 보안 저장소(Android Keystore 기반 저장소 / iOS Keychain)에서 Login Session을 읽는다.
3. Login Session이 없으면 로그인 진입 화면을 보여 준다.
4. Login Session이 있으면 홈을 보여 주면서 Server System에 유효성을 확인한다 (필요 시 자동 갱신).
5. 무효로 판정되면 기기의 로그인 정보를 지우고 로그인 진입 화면으로 이동한다.

**Platform 차이**
| 구분 | Android | iOS |
|---|---|---|
| 보안 저장소 | Keystore 기반 암호화 저장. 앱 삭제 시 함께 삭제 | Keychain. **앱을 삭제해도 Keychain 항목이 남을 수 있다** |
| 재설치 후 첫 실행 | 로그인 정보 없음 → 로그인 진입 | 남은 Keychain 정보로 자동 로그인될 수 있음 → 재설치 첫 실행에는 남은 로그인 정보를 지우고 로그인 진입 화면을 보여 준다 (보안 정책 TASK-00000006에서 확정) |
| Background 종료 | 메모리 부족 시 OS가 Process를 종료할 수 있다 → 다음 실행은 Cold Start | 일정 시간 후 Suspend·종료될 수 있다 → 다음 실행은 Cold Start |
| 기기 Backup 복원 | 다른 기기로 복원 시 로그인 정보 이전 여부는 저장소 설정에 따름 (TBD) | Keychain 접근 설정에 따라 다른 기기로 이전되지 않도록 설정 (TBD) |

**Platform Result** : 유효한 Login Session이면 재로그인 없이 홈이 표시된다.

**Platform Constraints** : Login Session은 평문 저장소에 두지 않는다 (constraints.md 4절, 세부는 TASK-00000006).

**Failure Scenario References** : [SCN-ERR-AUTH-011](../error/authentication.md), SCN-ERR-AUTH-012, [SCN-ERR-NETWORK-001](../error/network.md) (확인 불가 시 처리), [SCN-ERR-SYSTEM-004](../error/system.md) (App 버전 비호환)
