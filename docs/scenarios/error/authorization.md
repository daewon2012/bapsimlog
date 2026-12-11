# Failure Scenario — AUTHZ (권한)

- 작성 : TASK-00000003 (2026-12-12)
- 서비스 권한 (다른 User 데이터)과 OS 권한 (카메라·사진)을 다룬다. 역할 기반 권한(관리자 등)은 없다 (WA-06).

---

## SCN-ERR-AUTHZ-001 다른 User 데이터 접근

| 항목 | 내용 |
|---|---|
| Related Scenario / Use Case | SCN-COM-AUTH-006, SCN-COM-MEAL-004 ~ 006, SCN-COM-USER-001, SCN-COM-INTAKE-001·002 / UC-AUTH-010 E2, UC-MEAL-002 E2 |
| Failure Type | Authorization / Permission Denied |
| Failure Point | Server System의 소유 확인 (SCN-COM-AUTH-006 3번) |
| Condition | 요청한 Meal Record·Meal Photo·현황이 Login Session의 Account 소유가 아님 |
| Detection | Server System이 요청 대상의 소유 Account와 Login Session Account를 비교 |
| Expected Behavior | 요청 거부. 대상이 존재하지 않는 경우와 같은 결과 반환 (존재 여부 비노출) |
| User Notification | "기록을 찾을 수 없음" (SCN-ERR-MEAL-008과 같은 안내) |
| System Action | 데이터 변경·반환 없음 |
| Retry | 재시도해도 결과 같음 |
| Logging / Monitoring | 요청 Account, 대상 식별자, 시각. 반복 시 보안 감시 대상 (TASK-00000006) |
| Final State | 데이터 변경 없음 |

## SCN-ERR-AUTHZ-002 카메라 권한 거부

| 항목 | 내용 |
|---|---|
| Related Scenario / Use Case | SCN-COM-MEAL-001 2번, SCN-MOBILE-MEAL-001 / UC-MEAL-001 E1 |
| Failure Type | Permission Denied (OS) |
| Condition | User가 OS 카메라 권한을 거부했거나 설정에서 껐다. Android: 두 번 거부 후 OS가 더 묻지 않음 / iOS: 한 번 거부 후 OS가 더 묻지 않음 |
| Detection | S1 App의 권한 상태 확인 |
| Expected Behavior | 카메라를 열지 않는다 |
| User Notification | 카메라가 필요한 이유, 설정에서 허용하는 방법, 대안(앨범 선택, Manual Entry) 안내 |
| System Action | Server System 요청 없음 |
| Retry | User가 설정에서 허용 후 다시 시작. App이 다시 요청할 수 있는 상태(Android 1회 거부)면 다시 요청 |
| Recovery Condition | 권한 허용 |
| Final State | 데이터 변경 없음 |

## SCN-ERR-AUTHZ-003 사진(앨범) 접근 제한·거부

| 항목 | 내용 |
|---|---|
| Related Scenario / Use Case | SCN-MOBILE-MEAL-002 / UC-MEAL-001 A1 |
| Failure Type | Permission Denied (OS) |
| Condition | OS 사진 선택기를 쓰지 않는 구현에서 사진 권한 거부, 또는 iOS "선택한 사진만 허용"으로 원하는 사진이 보이지 않음 |
| Expected Behavior | 접근 가능한 사진만 보여 주거나 선택을 시작하지 않음 |
| User Notification | 사진 접근 권한 설정 방법과 대안(촬영, Manual Entry) 안내 |
| Retry | 설정 변경 후 다시 시작 |
| Notes | OS 사진 선택기(Android Photo Picker, iOS PHPicker)를 사용하면 이 Scenario는 발생하지 않는다 (Architecture 단계 결정) |
| Final State | 데이터 변경 없음 |
