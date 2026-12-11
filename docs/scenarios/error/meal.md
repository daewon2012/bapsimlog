# Failure Scenario — MEAL (식사 기록)

- 작성 : TASK-00000003 (2026-12-12)
- 공통 : 실패 시 Meal Record는 만들어지지 않거나 기존 상태를 유지한다 (UC-MEAL-001 ~ 004 Postconditions). Offline 저장 없음 (WA-05).

---

## SCN-ERR-MEAL-001 음식이 아닌 사진·인식 실패

| 항목 | 내용 |
|---|---|
| Related Scenario / Use Case | SCN-COM-MEAL-001 5번, SCN-BACKEND-MEAL-001 6번 / UC-MEAL-001 E2 |
| Failure Type | External API Failure (업무 실패), Invalid Input |
| Condition | AI Food Recognition Service가 음식을 찾지 못함, 또는 응답 값이 비정상(필수 값 누락·음수) |
| Detection | Server System 정규화 단계 |
| Expected Behavior | Recognition Result를 만들지 않는다 |
| User Notification | 음식을 인식하지 못했음, 다시 촬영 또는 Manual Entry 선택 안내 |
| System Action | 확정한 Meal Photo는 Manual Entry 전환에 대비해 임시 보관 유지 (WA-08 A4) |
| Retry | User 수동 (다시 촬영 → 새 인식 요청) |
| Recognition Limit | AI를 실제 호출했으므로 포함한다 (WA-25). 이 요청으로 Limit에 도달하면 Direct Entry를 제공한다 (FR-MEAL-020) |
| Logging | 결과 종류(음식 없음 / 비정상 값), 응답 시간 |
| Final State | Meal Record 없음 (진행 상태: 인식실패) |

## SCN-ERR-MEAL-002 AI Food Recognition Service 오류·응답 지연

| 항목 | 내용 |
|---|---|
| Related Scenario / Use Case | SCN-COM-MEAL-001 5번, SCN-COM-MEAL-003 4번, SCN-BACKEND-MEAL-001 5번 / UC-MEAL-001 E3 |
| Failure Type | External API Failure, Timeout, Retry, Dependency Failure |
| Condition | 외부 서비스 오류 응답, 응답 시간 한도(TBD, RC-10) 초과, 외부 서비스 요청 한도·비용 한도 초과, Host Outbound 불가 (WA-18) |
| Detection | Server System의 외부 요청 결과 |
| Expected Behavior | 재시도 가능한 오류는 Server System이 자동 재시도(Count·Interval TBD) 후 실패 응답 |
| User Notification | 일시적 오류, 다시 시도 또는 **Direct Entry**(AI 없이 직접 입력) 안내. Manual Entry도 같은 외부 서비스를 쓰므로 장애 중에는 Direct Entry를 우선 안내한다 (WA-39, FR-MEAL-020) |
| System Action | Recognition Result·Meal Record 생성 없음. 확정한 Meal Photo는 Direct Entry 저장에 대비해 임시 보관 유지 (AS-08) |
| Alternative | Direct Entry로 저장 → [SCN-COM-MEAL-007](../common/meal.md#scn-com-meal-007-direct-entry로-식사-기록) |
| Retry | Server 자동 (TBD) → User 수동 |
| Recognition Limit | AI 호출 실패는 차감하지 않는다 (WA-25) |
| Logging / Monitoring | 외부 오류 코드·응답 시간. 오류율·지연은 운영 확인 대상 (SCN-COM-OPS-004 5번) |
| Recovery Condition | 외부 서비스 정상화 |
| Final State | Meal Record 없음 |

## SCN-ERR-MEAL-003 Recognition Limit 초과

| 항목 | 내용 |
|---|---|
| Related Scenario / Use Case | SCN-COM-MEAL-001·002·003, SCN-COM-MEAL-005 3번, SCN-BACKEND-MEAL-001 3번 / UC-MEAL-001 E5, UC-MEAL-003 E1 |
| Failure Type | Rate Limit |
| Condition | User의 오늘(User 시간대 기준, WA-22) 요청 수가 Recognition Limit(기본 30, WA-14)에 도달 |
| Detection | Server System 요청 수 확인 |
| Expected Behavior | AI Food Recognition Service를 호출하지 않는다 |
| User Notification | 오늘 AI 인식 가능 횟수를 모두 사용했음, 다음 날(00:00 이후) 다시 가능 안내와 함께 **Direct Entry** 제공 (WA-39, FR-MEAL-020). Manual Entry·종류 변경 재추정도 AI를 호출하므로 같은 제한을 적용한다 (WA-25) |
| Alternative | Direct Entry로 저장 (Limit에 포함하지 않음) → [SCN-COM-MEAL-007](../common/meal.md#scn-com-meal-007-direct-entry로-식사-기록) |
| System Action | 저장된 Meal Record 조회·수정(값 직접 변경이 없는 일시 변경 등)·삭제는 계속 사용 가능 |
| Retry | 다음 날 |
| Monitoring | 제한 도달 User 수 (설정값 조정 근거) |
| Final State | 데이터 변경 없음 |

## SCN-ERR-MEAL-004 잘못된 입력 (Manual Entry·수정·식사 일시)

| 항목 | 내용 |
|---|---|
| Related Scenario / Use Case | SCN-COM-MEAL-002·003·005·007 / UC-MEAL-001 E6·A9, UC-MEAL-003 E3 / FR-MEAL-014, FR-MEAL-020 |
| Failure Type | Invalid Input, Missing Input |
| Condition | 빈 음식 이름, 0 이하·범위 밖 양(0 초과 5,000g 이하, WA-36), 텍스트 200자 초과(WA-36), 비정상 식사 일시(미래 일시 허용 여부 TBD). Direct Entry: Calorie 누락·숫자 아님·음수, 입력한 Macro가 숫자 아님·음수 (Macro 누락은 오류 아님) |
| Detection | S1 App 1차 검사, Server System 최종 검증 |
| Expected Behavior | 요청 거부, 잘못된 항목 표시 |
| User Notification | 항목별 오류 |
| Retry | User 수정 후 재제출 |
| Final State | 데이터 변경 없음 |

## SCN-ERR-MEAL-005 Meal Photo 형식·크기 거부

| 항목 | 내용 |
|---|---|
| Related Scenario / Use Case | SCN-MOBILE-MEAL-001·002, SCN-BACKEND-MEAL-001 2번 / UC-MEAL-001 TBD(크기·형식 제한) |
| Failure Type | Invalid Input |
| Condition | 지원하지 않는 형식, 허용 크기 초과(기준 TBD), 손상된 파일 |
| Detection | S1 App 변환 단계 또는 Server System 검증 |
| Expected Behavior | S1 App이 먼저 변환·축소한다. 그래도 맞지 않으면 거부 |
| User Notification | 사용할 수 없는 사진, 다른 사진 또는 다시 촬영 안내 |
| Recognition Limit | 증가 없음 (인식 요청 전 거부) |
| Final State | 데이터 변경 없음 |

## SCN-ERR-MEAL-006 Meal Record 저장 실패

| 항목 | 내용 |
|---|---|
| Related Scenario / Use Case | SCN-COM-MEAL-001 9번, SCN-COM-MEAL-003, SCN-COM-MEAL-005 6번 / UC-MEAL-001 E7, UC-MEAL-003 E4 |
| Failure Type | Server Error, Storage Failure |
| Condition | 저장소 오류 (SCN-ERR-SYSTEM-002) |
| Expected Behavior | Meal Record를 만들지 않음(신규) / 기존 값 유지(수정). Recognition Result는 App 실행 중 유지 |
| User Notification | 저장 실패, 저장 다시 시도 안내 |
| Retry | User 수동 저장 재시도. **Food Recognition을 다시 요청하지 않는다** (Recognition Limit 증가 없음) |
| Final State | Meal Record 없음 / 수정 전 상태 |

## SCN-ERR-MEAL-007 중복 저장 요청

| 항목 | 내용 |
|---|---|
| Related Scenario / Use Case | SCN-COM-MEAL-001 8~9번, SCN-COM-MEAL-003, SCN-ERR-NETWORK-002, SCN-MOBILE-MEAL-003 / UC-MEAL-001 |
| Failure Type | Duplicate Request, Concurrent Request (Idempotency) |
| Condition | 저장 요청을 빠르게 두 번 보냄, 응답을 받지 못해 재시도, 저장 요청 후 App 종료 |
| Detection | Server System이 저장 요청의 식별 정보(같은 식사 기록 진행에 하나)를 확인 |
| Expected Behavior | **기존 결과 반환** — 같은 식별 정보의 두 번째 요청은 새 Meal Record를 만들지 않고 첫 저장 결과를 돌려준다 (식별 방식은 Architecture 단계) |
| User Notification | 정상 저장 완료와 같음 |
| Notes | User가 같은 음식을 의도적으로 두 번 기록하는 것(새 식사 기록 진행)은 중복이 아니다. App 종료 후 저장 여부를 모르는 경우 User는 Daily Intake 목록에서 확인하고, 중복이면 삭제한다 (SCN-COM-MEAL-006) |
| Final State | Meal Record 1건 |

## SCN-ERR-MEAL-008 대상 Meal Record 없음

| 항목 | 내용 |
|---|---|
| Related Scenario / Use Case | SCN-COM-MEAL-004·005·006 / UC-MEAL-002 E1, UC-MEAL-004 E1 |
| Failure Type | Resource Not Found |
| Condition | 다른 기기·화면에서 이미 삭제됨, Account Deletion 진행 |
| Expected Behavior | 조회·수정: 거부 / 삭제: 이미 삭제된 것으로 보고 성공과 같게 처리 (멱등) |
| User Notification | 기록을 찾을 수 없음 (삭제는 삭제 완료) |
| System Action | S1 App이 이전 목록·현황을 새로 고친다 |
| Final State | 변경 없음 |

## SCN-ERR-MEAL-009 수정·삭제 동시 충돌

| 항목 | 내용 |
|---|---|
| Related Scenario / Use Case | SCN-COM-MEAL-005 5번, SCN-COM-MEAL-006 / UC-MEAL-003 E2 |
| Failure Type | Concurrent Request, State Conflict |
| Condition | User가 수정을 시작한 뒤 다른 기기(또는 다른 요청)에서 같은 Meal Record가 수정·삭제됨 (한 Account의 여러 기기 동시 로그인 허용, WA-28) |
| Detection | Server System이 수정 시작 시점의 Meal Record 버전과 현재 버전을 비교 |
| Expected Behavior | 이번 수정은 저장하지 않는다 (나중 요청이 앞 요청을 덮어쓰지 않음) |
| User Notification | 다른 곳에서 변경되었음, 최신 내용을 다시 불러와 수정하도록 안내. 삭제된 경우 SCN-ERR-MEAL-008 |
| Retry | User가 최신 내용 기준으로 다시 수정 |
| Final State | 먼저 반영된 상태 유지 |

## SCN-ERR-MEAL-010 수정 중 재계산 실패

| 항목 | 내용 |
|---|---|
| Related Scenario / Use Case | SCN-COM-MEAL-002, SCN-COM-MEAL-005 3번 / UC-MEAL-003 E1 |
| Failure Type | External API Failure, Timeout, Rate Limit |
| Condition | 종류 변경 재추정 시 AI 오류(SCN-ERR-MEAL-002) 또는 Recognition Limit 초과(SCN-ERR-MEAL-003) |
| Expected Behavior | 해당 Food Item은 수정 전 값 유지. 저장된 Meal Record 변경 없음 |
| User Notification | 다시 계산하지 못했음, 재시도 또는 수정 취소 안내 |
| Retry | User 수동 |
| Final State | 수정 전 값 |

## SCN-ERR-MEAL-011 Meal Photo 불러오기 실패 (부분 실패)

| 항목 | 내용 |
|---|---|
| Related Scenario / Use Case | SCN-COM-MEAL-004 3번, SCN-COM-INTAKE-001 5번 / UC-MEAL-002 E3 |
| Failure Type | Partial Failure, Network Failure, Storage Failure |
| Condition | Meal Record 값은 받았지만 Meal Photo(상세 또는 목록 미리보기 일부)를 받지 못함 |
| Expected Behavior | 전체를 실패로 처리하지 않는다. 받은 값은 표시하고 사진 자리만 불러오기 실패 표시 |
| User Notification | 사진 자리의 실패 표시, 사진만 다시 불러오기 |
| Retry | User 수동 (사진만) |
| Final State | 데이터 변경 없음 |

## SCN-ERR-MEAL-012 저장 전 취소·이탈

| 항목 | 내용 |
|---|---|
| Related Scenario / Use Case | SCN-COM-MEAL-001 3a~8a, SCN-MOBILE-MEAL-003 / UC-MEAL-001 A6 |
| Failure Type | Cancelled Operation |
| Condition | User 취소, 뒤로 가기 확인, App 종료, Login Session 만료 |
| Expected Behavior | Meal Record를 만들지 않는다 |
| System Action | Server System에 이미 보낸 임시 Meal Photo는 정리한다 (즉시 / 일정 시간 후 — 설계 단계, UC-MEAL-001 A6) |
| Recognition Limit | AI가 응답한 인식 요청은 사용 수에 남는다 (취소로 되돌리지 않음, WA-25) |
| Notes | 저장하지 않은 Recognition Result는 App 종료 시 버린다 (WA-24) |
| Rollback | 임시 Meal Photo 정리 (Compensation) |
| Final State | Meal Record 없음 |

## SCN-ERR-MEAL-013 Meal Record 삭제 시 Meal Photo 삭제 부분 실패

| 항목 | 내용 |
|---|---|
| Related Scenario / Use Case | SCN-COM-MEAL-006 3번 / UC-MEAL-004 E2 |
| Failure Type | Partial Failure, Storage Failure |
| Condition | Meal Record 삭제는 가능하지만 Meal Photo 저장소 삭제 실패 |
| Expected Behavior | User 관점의 결과는 삭제 완료 (Meal Record와 Daily Intake에서 제외). 남은 Meal Photo는 다른 요청으로 접근할 수 없게 한다 |
| System Action | 삭제하지 못한 Meal Photo를 정리 대상으로 기록하고 Server System이 나중에 다시 삭제 (재시도 Count·Interval TBD) |
| Monitoring | 정리 대상 잔여 수는 운영 확인 대상 |
| Final State | Meal Record 없음. Meal Photo는 정리 대기 → 삭제 |
