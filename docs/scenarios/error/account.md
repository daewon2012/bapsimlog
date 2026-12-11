# Failure Scenario — USER (Account 관리)

- 작성 : TASK-00000003 (2026-12-12)

---

## SCN-ERR-USER-001 Daily Calorie Goal 잘못된 입력

| 항목 | 내용 |
|---|---|
| Related Scenario / Use Case | SCN-COM-USER-001 4번 / UC-USER-001 E1 |
| Failure Type | Invalid Input, Missing Input |
| Condition | 숫자가 아님, 빈 값, 허용 범위 밖 (범위 TBD, TASK-00000004) |
| Detection | S1 App 1차 검사, Server System 최종 검증 |
| Expected Behavior | 저장 거부 |
| User Notification | 허용 범위 안내 |
| Retry | User 수정 후 재제출 |
| Final State | 기존 Daily Calorie Goal 유지 |

## SCN-ERR-USER-002 Account Deletion 데이터 삭제 부분 실패

| 항목 | 내용 |
|---|---|
| Related Scenario / Use Case | SCN-COM-USER-002 4번, SCN-BACKEND-USER-001 4번 / UC-USER-002 E2 |
| Failure Type | Partial Failure, Storage Failure |
| Condition | Meal Record·Meal Photo 일부 삭제 실패 |
| Detection | Server System 단계별 결과 |
| Expected Behavior | Account는 삭제 상태로 전환해 로그인할 수 없게 하고, 남은 데이터(Meal Photo 파일 등)는 Server System이 재시도로 정리한다 (WA-30) |
| User Notification | 삭제 완료 안내 (남은 데이터 정리는 Server 내부 처리). 안내 문구 세부는 Screen 단계 |
| System Action | 실패 대상 목록 기록, 모든 Login Session 무효화 |
| Retry | Server 자동 재시도 (Count·Interval TBD). 최종 실패 시 Operator 확인 (방식 TBD) |
| Rollback | 이미 삭제한 데이터는 복구하지 않는다. Account를 다시 사용 가능 상태로 되돌리지 않는다 (WA-30) |
| Monitoring | 삭제 처리 중으로 오래 남은 Account 수 |
| Final State | Account 삭제 상태(로그인 불가), 남은 데이터 정리 대기 → 정리 완료 |

## SCN-ERR-USER-003 SNS 연결 해제 실패

| 항목 | 내용 |
|---|---|
| Related Scenario / Use Case | SCN-BACKEND-USER-001 5번 / UC-USER-002 E1 |
| Failure Type | External API Failure, Timeout |
| Condition | SNS Identity Provider 연결 해제(Apple 로그인 Token 해지 등) 요청 실패 |
| Expected Behavior | Account 삭제는 계속 진행 (UC-USER-002 E1) |
| User Notification | 없음 (삭제 완료 안내). SNS 측 연결 앱 목록에 남을 수 있음 안내 여부는 TBD |
| System Action | 실패를 기록해 다시 시도하거나 Operator가 확인 (방식 TBD) |
| Retry | Server 자동 Count·Interval: TBD |
| Final State | Account 없음. SNS 측 연결 해제 대기 |

## SCN-ERR-USER-004 Account Deletion 재인증 실패·중복 요청

| 항목 | 내용 |
|---|---|
| Related Scenario / Use Case | SCN-COM-USER-002 3번, SCN-BACKEND-USER-001 1~2번 / UC-USER-002 A2 |
| Failure Type | Authentication Failure, Duplicate Request, Concurrent Request, State Conflict |
| Condition | 재인증(정책 TBD) 실패·취소 / 삭제 요청을 여러 번 또는 여러 기기에서 동시에 보냄 / 삭제 처리 중 다른 기능 요청 |
| Expected Behavior | 재인증 실패: 삭제를 시작하지 않음 / 중복: 하나의 삭제 처리로 수렴, 진행 상태 반환 / 처리 중 다른 요청: 거부 |
| User Notification | 재인증 실패 안내 / 삭제 진행 중 안내 |
| Final State | 재인증 실패: 변경 없음 / 중복: 하나의 삭제 결과 |
