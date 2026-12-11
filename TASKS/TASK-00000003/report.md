# Scenario Definition Result (TASK-00000003)

- 완료일 : 2026-12-12
- 지침서 : `.ai/templates/templates/app/docs/scenario.md`
- 범위 : S1 Camera-first Minimal App Variant(Android·iOS) + Server System (D-02), 결제 제외 (D-04), Web Client 없음 (OUT-01)

## Summary

Common Scenarios: 22
Web Scenarios: 0 (Web Client 없음, OUT-01)
Mobile Scenarios: 8 (Android / iOS 차이를 한 Scenario 안에서 비교)
Device Scenarios: 0 (IoT Device 없음)
Backend Scenarios: 3
Failure Scenarios: 55
Total: 88

| 분류 | ID |
|---|---|
| Common | SCN-COM-AUTH-001 ~ 006, SCN-COM-USER-001 ~ 002, SCN-COM-MEAL-001 ~ 007, SCN-COM-INTAKE-001 ~ 002, SCN-COM-OPS-001 ~ 005 |
| Mobile | SCN-MOBILE-AUTH-001 ~ 003, SCN-MOBILE-MEAL-001 ~ 003, SCN-MOBILE-INTAKE-001, SCN-MOBILE-OPS-001 |
| Backend | SCN-BACKEND-AUTH-001, SCN-BACKEND-MEAL-001, SCN-BACKEND-USER-001 |
| Failure | SCN-ERR-AUTH-001 ~ 014, SCN-ERR-AUTHZ-001 ~ 003, SCN-ERR-NETWORK-001 ~ 003, SCN-ERR-SYSTEM-001 ~ 004, SCN-ERR-MEAL-001 ~ 013, SCN-ERR-USER-001 ~ 004, SCN-ERR-INTAKE-001 ~ 002, SCN-ERR-OPS-001 ~ 012 |

## Scenario Coverage

Use Cases: 19
Scenario Defined: 19
Coverage: 100%

- Use Case → Scenario 추적표와 Use Case Exception Flow → Failure Scenario 대응표 : `docs/scenarios/README.md` 3절

## Failure Coverage

Network Failure: Covered
Authentication Failure: Covered
Permission Failure: Covered
Invalid Input: Covered
Duplicate Request: Covered
Timeout: Covered (수치 TBD)
Retry: Covered (수치 TBD)
Partial Failure: Covered
External Dependency Failure: Covered
Concurrent Request / State Conflict: Covered
Rate Limit / Storage Failure / Cancelled Operation: Covered
Device 항목: N/A (IoT Device 없음)

## Platform 차이로 정의한 항목 (Android / iOS)
- SNS Login 방식 (Sign in with Apple, Kakao 앱 전환, Android의 Apple 로그인 Q-26)
- Email Link 열기 (App Links / Universal Links, App 미설치 기기 Q-25)
- Login Session 보안 저장소 (Keystore / Keychain — iOS 재설치 후 잔존 처리)
- 카메라 권한 (Android 2회 거부·일회성 허용 / iOS 1회 거부·사용 목적 문구)
- 앨범 선택 (Photo Picker / PHPicker, HEIC, 클라우드 사진)
- Background 전환·뒤로 가기 (시스템 뒤로 가기 / Swipe Back, iOS Suspend)
- 내부 테스트 배포 (Play Console 내부 트랙 / TestFlight, macOS 빌드 환경)

## Open Questions

1. Q-23 저장 전 Recognition Result를 App 종료 후 복원할지
2. Q-24 Recognition Limit에 포함하는 요청 종류
3. Q-25 Email Link를 App 미설치 기기에서 열 때 처리
4. Q-26 Android에서 Apple 로그인 제공 여부
5. Q-27 여러 기기 동시 로그인 허용 여부
6. Q-28 앨범 사진의 식사 일시 기본값
7. Q-29 Account Deletion 부분 실패 시 처리

(질문 원문과 '답변 : ' 칸 : `TASKS/TASK-00000003/open-request.md`)

## Created Files

docs/scenarios/README.md
docs/scenarios/common/authentication.md
docs/scenarios/common/account.md
docs/scenarios/common/meal.md
docs/scenarios/common/intake.md
docs/scenarios/common/operations.md
docs/scenarios/mobile/authentication.md
docs/scenarios/mobile/meal.md
docs/scenarios/mobile/intake.md
docs/scenarios/mobile/operations.md
docs/scenarios/backend/authentication.md
docs/scenarios/backend/meal.md
docs/scenarios/backend/account.md
docs/scenarios/error/authentication.md
docs/scenarios/error/authorization.md
docs/scenarios/error/network.md
docs/scenarios/error/system.md
docs/scenarios/error/meal.md
docs/scenarios/error/account.md
docs/scenarios/error/intake.md
docs/scenarios/error/operations.md
TASKS/TASK-00000003/TASK-00000003.md
TASKS/TASK-00000003/report.md
TASKS/TASK-00000003/open-request.md

수정 파일:
- GLOSSARY.md (추가: 식사 기록 진행 (Meal Recording Draft). 기존 내용 유지)
- TASKS.md (TASK-00000003 상태)

## 완료 조건 점검

| 조건 | 결과 |
|---|---|
| TASKS.md 완료 조건 1 : `docs/scenarios/`에 Scenario 문서 저장 | PASS |
| 지침서 22절 Completion Criteria (19개 항목) | PASS — `docs/scenarios/README.md` 9절 |
| 결정·가정 표시 (D > Require > WA, WA ID 표기) | PASS — README 7절 |

## 검증
- Scenario ID : 88개 고유, 문서 안 모든 참조 ID가 정의되어 있음 (스크립트로 정의·참조 비교)
- 용어 : GLOSSARY 공식 용어 사용 (밥심로그, Meal Record, Meal Photo, Food Recognition, Recognition Result, Food Item, Daily Intake, Monthly Eating Habit, Macro, Daily Calorie Goal, Manual Entry, Login Session, Recognition Limit, Account Deletion, Release Package, App Distribution Platform). "SnapCalorie" 표기 없음
- 민감정보 : IP 주소 패턴, Email 주소, 계정 ID, 비밀번호·Token·Key 값 검색 결과 없음. Host는 역할 이름(Test Host, Stage Host, Pub Host)만 사용

## 참고·후속 제안
- Use Case 문서는 Q-18 ~ Q-22를 "확인 필요"로 표시하지만 `decisions.md`에 WA-19 ~ WA-23이 추가되었으므로, Scenario는 WA를 기준으로 작성했다. Use Case 문서의 표시를 WA ID로 갱신하는 것을 제안한다 (UC-AUTH-001 E4는 WA-23에 따라 오류가 아닌 별도 Account 생성).
- Retry 횟수·간격, 응답 시간 한도, 중복 요청 식별 방식 등 수치·방식은 TBD로 두었다 → 요구사항(TASK-00000004)·Architecture(TASK-00000007)에서 확정.

## 재작업 (2026-12-12, 상태 변경 없음)
- Q-23 ~ Q-29 → WA-24 ~ WA-30 반영: Scenario 본문의 TBD·Open Question 표시를 해당 WA로 교체, README 8절·open-request.md에 처리 상태 표시
- WA-39 Direct Entry 반영 (FR-MEAL-020, AS-08): SCN-COM-MEAL-007 추가, SCN-COM-MEAL-001·003, SCN-ERR-MEAL-002·003·004·012, SCN-BACKEND-MEAL-001, README Index·추적표·Retry 표 갱신
- Use Case 갱신: docs/use-cases/UC-MEAL.md UC-MEAL-001 A9 Direct Entry(E3·E5에서 진입), E2·E5 WA-25 반영, E6 입력 항목 / docs/use-cases/overview.md CR-04 예외와 변경 이력
- GLOSSARY.md : Direct Entry는 이미 있어 추가하지 않음
- 검증 : Scenario ID 88개 고유, 모든 참조 ID 정의됨, 민감정보 없음
