# Failure Scenario — NETWORK (통신)

- 작성 : TASK-00000003 (2026-12-12)
- 공통 규칙 CR-03 : Network 단절·Server System 응답 없음 시 오류를 안내하고 재시도를 제공한다. Offline 저장은 하지 않는다 (WA-05).
- 대상 : S1 App ↔ Server System 통신. Server System ↔ 외부 시스템 통신 실패는 각 Domain Failure Scenario(SCN-ERR-AUTH-002, SCN-ERR-MEAL-002 등)에서 다룬다.

---

## SCN-ERR-NETWORK-001 요청 전 Network 단절

| 항목 | 내용 |
|---|---|
| Related Scenario / Use Case | 모든 User Common Scenario (AUTH, USER, MEAL, INTAKE) / CR-03, UC-INTAKE-001 E1, UC-INTAKE-002 E2, UC-USER-002 E3 |
| Failure Type | Network Failure |
| Failure Point | 요청 전송 시점 |
| Condition | 기기가 Network에 연결되어 있지 않음 (비행기 모드, 신호 없음) |
| Detection | S1 App의 연결 실패 |
| Expected Behavior | 요청을 보내지 못했으므로 Server 데이터는 바뀌지 않는다. 입력 중인 화면 내용은 App이 실행 중인 동안 유지한다 |
| User Notification | Network 연결 확인과 다시 시도 안내 |
| System Action | Offline 저장·자동 전송 Queue 없음 (WA-05) |
| Retry | User 수동. 자동 재시도 없음 |
| Recovery Condition | Network 연결 복구 후 User 재시도 |
| Final State | Server 데이터 변경 없음 |

## SCN-ERR-NETWORK-002 요청 중 Timeout·연결 끊김 (결과 불명)

| 항목 | 내용 |
|---|---|
| Related Scenario / Use Case | 데이터를 바꾸는 모든 Scenario (SCN-COM-AUTH-002, SCN-COM-USER-001·002, SCN-COM-MEAL-001·003·005·006), 조회 Scenario / CR-03 |
| Failure Type | Timeout, Connection Lost, Retry, Duplicate Request |
| Failure Point | 요청을 보낸 뒤 응답을 받기 전 |
| Condition | 응답 대기 시간 초과(한도 TBD) 또는 연결 끊김. Server System은 처리를 완료했을 수도, 하지 않았을 수도 있다 |
| Detection | S1 App의 응답 대기 시간 초과·연결 오류 |
| Expected Behavior | 조회: 그대로 재요청 / 변경: **같은 요청으로 재시도해도 결과가 한 번만 반영**되어야 한다 (Meal Record 저장: SCN-ERR-MEAL-007, 삭제: 멱등, 목표 설정: 같은 값, Account Deletion: 하나의 처리로 수렴) |
| User Notification | 처리 결과를 확인하지 못했음, 다시 시도 안내 |
| System Action | S1 App은 재시도 시 원래 요청과 같은 요청임을 알 수 있는 식별 정보를 함께 보낸다 (방식은 Architecture 단계) |
| Retry | User 수동 (변경 요청). 조회 요청의 자동 재시도 Count·Interval: TBD |
| Rollback | Server에서 이미 처리된 변경은 되돌리지 않는다. 재시도 응답으로 최종 결과를 확인한다 |
| Final State | Server 데이터는 정확히 0회 또는 1회 반영된 상태 |

## SCN-ERR-NETWORK-003 Meal Photo 업로드 중단

| 항목 | 내용 |
|---|---|
| Related Scenario / Use Case | SCN-COM-MEAL-001 4번, SCN-MOBILE-MEAL-001·003 / UC-MEAL-001 E4 |
| Failure Type | Network Failure, Connection Lost, Timeout |
| Condition | 큰 사진 전송 중 Network 변경(Wi-Fi ↔ 이동통신)·끊김·Background 전환 |
| Detection | S1 App 전송 오류 |
| Expected Behavior | Food Recognition은 시작되지 않는다. 확정한 Meal Photo는 App 실행 중 유지되어 다시 촬영하지 않고 재전송할 수 있다 |
| User Notification | 전송 실패, 다시 시도 안내 |
| System Action | Server System은 불완전하게 받은 사진을 버린다 |
| Retry | User 수동 재전송. 이어 보내기(재개) 지원 여부는 설계 단계 |
| Recognition Limit | 인식 요청 전이므로 사용 수 증가 없음 |
| Final State | Meal Record 없음, Recognition Limit 변화 없음 |
