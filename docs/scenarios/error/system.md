# Failure Scenario — SYSTEM (Server System 공통)

- 작성 : TASK-00000003 (2026-12-12)

---

## SCN-ERR-SYSTEM-001 Server System 내부 오류

| 항목 | 내용 |
|---|---|
| Related Scenario / Use Case | 모든 User Common Scenario / CR-03 |
| Failure Type | Server Error |
| Condition | 예상하지 못한 처리 오류 |
| Detection | Server System 오류 응답 |
| Expected Behavior | 처리 중이던 변경은 반영하지 않는다 (한 요청의 변경은 모두 반영 또는 모두 미반영) |
| User Notification | 일시적 오류, 잠시 후 다시 시도 안내. 내부 오류 상세는 표시하지 않음 |
| Retry | User 수동 |
| Logging / Monitoring | 오류 식별자, 요청 종류, 시각, Stack 정보(개인 데이터·Secret 제외). 오류율은 운영 확인 대상 (SCN-COM-OPS-004 6번) |
| Recovery Condition | 원인 수정 후 새 버전 배포 또는 Rollback (SCN-COM-OPS-002·003) |
| Final State | 데이터 변경 없음 |

## SCN-ERR-SYSTEM-002 Database·저장소 장애

| 항목 | 내용 |
|---|---|
| Related Scenario / Use Case | 저장·조회 Scenario 전체 / UC-MEAL-001 E7, UC-USER-002 E2 |
| Failure Type | Dependency Failure, Storage Failure |
| Condition | Postgres 연결 불가, Meal Photo 저장소 쓰기 실패, 저장 공간 부족 |
| Detection | Server System의 저장소 오류 |
| Expected Behavior | SCN-ERR-SYSTEM-001과 같이 처리. Meal Record 저장 시 Meal Photo 저장과 Meal Record 저장 중 하나만 성공한 상태를 남기지 않는다 |
| System Action | 정리되지 않은 Meal Photo는 정리 대상으로 기록 (정리 방식 TBD) |
| Retry | User 수동. Server 내부 재시도 Count·Interval: TBD |
| Monitoring | 저장 공간 사용량·DB 연결 상태는 운영 확인 대상 |
| Final State | 데이터 변경 없음 (또는 정리 대상만 남음) |

## SCN-ERR-SYSTEM-003 배포·점검 중 일시 사용 불가

| 항목 | 내용 |
|---|---|
| Related Scenario / Use Case | SCN-COM-OPS-002·003 진행 중의 User 요청 / UC-OPS-002 |
| Failure Type | Dependency Failure, Timeout |
| Condition | Container 교체 중 Server System이 요청을 받지 못함 |
| Expected Behavior | User 요청은 SCN-ERR-NETWORK-002와 같이 처리 |
| User Notification | 일시적 오류, 잠시 후 다시 시도 |
| Notes | 배포 중 서비스 중단 허용 시간·점검 안내 여부는 TBD (배포 설계) |
| Final State | 데이터 변경 없음 또는 1회 반영 |

## SCN-ERR-SYSTEM-004 Mobile App·Server System 버전 비호환

| 항목 | 내용 |
|---|---|
| Related Scenario / Use Case | SCN-MOBILE-AUTH-003, SCN-COM-OPS-005 / UC-OPS-005 E3 |
| Failure Type | State Conflict, Invalid Input |
| Condition | 설치된 S1 App 버전이 Server System이 더 이상 지원하지 않는 요청 형식을 사용, 또는 App이 요구하는 Server 기능이 대상 환경에 없음 |
| Detection | Server System이 App 버전 또는 요청 형식을 확인 |
| Expected Behavior | 처리 거부 |
| User Notification | App 업데이트 필요 안내 (강제 업데이트 정책·문구는 TBD, 배포 설계 client-distribution) |
| Retry | 업데이트 후 재시도 |
| Final State | 데이터 변경 없음 |
