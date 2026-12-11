# Failure Scenario — AUTH (인증)

- 작성 : TASK-00000003 (2026-12-12)
- 지침서 7절 항목을 표로 기록한다. 수치(기한·횟수·간격)는 확정 전이면 TBD로 둔다 (지침서 8절).
- 공통 : 모든 사용자 안내는 한국어 (WA-12). Log에는 비밀번호·인증 Token·인증 Link 원문을 남기지 않는다.

---

## SCN-ERR-AUTH-001 SNS 인증 취소·실패

| 항목 | 내용 |
|---|---|
| Related Scenario / Use Case | SCN-COM-AUTH-001, SCN-MOBILE-AUTH-001 / UC-AUTH-001 E1 |
| Failure Type | Cancelled Operation, Authentication Failure |
| Failure Point | SNS Identity Provider 인증 단계 (Common 3~4번) |
| Condition | User가 SNS 인증 화면을 닫거나 취소, 또는 SNS 인증에 실패 |
| Detection | S1 App이 SNS 인증 화면에서 취소·실패 결과를 받음 |
| Expected Behavior | 로그인하지 않고 로그인 진입 상태로 돌아간다 |
| User Notification | 취소: 별도 오류 없이 복귀 / 실패: 로그인되지 않았음과 다시 시도 안내 |
| System Action | Server System 요청 없음. Account·Login Session 생성 없음 |
| Retry | User 수동, 즉시 가능 |
| Rollback | 해당 없음 (변경 없음) |
| Logging / Monitoring | App 측 실패 사유 코드(선택, 수집 여부 TBD) |
| Final State | 로그인 상태 아님. 데이터 변경 없음 |

## SCN-ERR-AUTH-002 SNS Identity Provider 장애·응답 없음

| 항목 | 내용 |
|---|---|
| Related Scenario / Use Case | SCN-COM-AUTH-001, SCN-BACKEND-AUTH-001 / UC-AUTH-001 E2 |
| Failure Type | External API Failure, Timeout |
| Failure Point | 인증 화면 표시 또는 Server System의 인증 결과 확인 (Common 2~5번) |
| Detection | S1 App: 인증 화면 오류·응답 없음 / Server System: 확인 요청 오류·시간 초과 (한도 TBD) |
| Expected Behavior | 로그인 실패로 처리하고 다른 Login Method 또는 잠시 후 재시도를 안내 |
| User Notification | "{SNS} 로그인이 일시적으로 원활하지 않음, 잠시 후 다시 시도 또는 다른 방법으로 로그인" |
| System Action | Account·Login Session 생성 없음 |
| Retry | User 수동. Server 자동 재시도 Count·Interval: TBD |
| Logging / Monitoring | Provider별 실패 수·응답 시간. 연속 실패는 운영 확인 대상 (SCN-COM-OPS-004) |
| Recovery Condition | SNS Identity Provider 정상화 |
| Final State | 데이터 변경 없음 |

## SCN-ERR-AUTH-003 SNS 인증 결과 검증 실패

| 항목 | 내용 |
|---|---|
| Related Scenario / Use Case | SCN-BACKEND-AUTH-001 / UC-AUTH-001 E3 |
| Failure Type | Authentication Failure, Invalid Input |
| Failure Point | Server System 검증 (Common 5번) |
| Condition | 위조·만료·다른 App용으로 발급된 인증 결과 |
| Detection | Server System 검증 실패 |
| Expected Behavior | 요청 거부 |
| User Notification | 로그인 실패, 다시 시도 안내 (상세 사유는 표시하지 않음) |
| System Action | Account·Login Session 생성 없음 |
| Retry | User 수동 (새 인증으로). 같은 인증 결과 재전송은 같은 결과 |
| Logging / Monitoring | 실패 사유 코드, 요청 출처 정보(보안 정책 범위). 비정상 반복은 보안 감시 대상 (TBD, TASK-00000006) |
| Final State | 데이터 변경 없음 |

## SCN-ERR-AUTH-004 약관·개인정보 동의 거부

| 항목 | 내용 |
|---|---|
| Related Scenario / Use Case | SCN-COM-AUTH-001 7번, SCN-COM-AUTH-002 3번 / UC-AUTH-001 E5, UC-AUTH-002 E2 |
| Failure Type | Cancelled Operation, Missing Input |
| Failure Point | 첫 로그인·가입 동의 단계 |
| Expected Behavior | Account를 만들지 않고 로그인 진입 상태로 돌아간다 |
| User Notification | 필수 동의 없이는 서비스를 사용할 수 없음 안내 |
| System Action | Account·Login Session 생성 없음. SNS 인증 결과는 보관하지 않음 |
| Retry | User가 다시 로그인·가입하면 동의 단계부터 다시 진행 |
| Final State | Account 없음 |

## SCN-ERR-AUTH-005 이미 가입된 Email로 Email Sign Up

| 항목 | 내용 |
|---|---|
| Related Scenario / Use Case | SCN-COM-AUTH-002 5번 / UC-AUTH-002 E1 |
| Failure Type | Duplicate Request, Conflict |
| Condition | 같은 Email의 Email Login Account가 이미 있다 (`인증대기` 또는 `사용가능`). SNS Login Account의 Email과 같은 경우는 해당하지 않는다 (WA-23) |
| Detection | Server System의 Email 중복 확인 |
| Expected Behavior | 새 Account를 만들지 않는다 |
| User Notification | 이미 가입된 Email임을 알리고 Email Login 또는 비밀번호 재설정 제안. 기존 Account가 `인증대기`이면 인증 메일 재발송 제안 |
| System Action | 기존 Account 변경 없음 |
| Retry | 같은 Email로 재시도해도 결과 같음 |
| Concurrent | 같은 Email 가입 요청이 동시에 오면 하나만 성공한다 |
| Final State | 기존 Account 상태 유지 |

> 보안 정책에서 가입 단계의 Email 존재 노출을 막기로 정하면(UC-AUTH-004 E1과 같은 방식) 안내 문구를 바꾼다 (TBD, TASK-00000006).

## SCN-ERR-AUTH-006 Email·비밀번호 입력 오류

| 항목 | 내용 |
|---|---|
| Related Scenario / Use Case | SCN-COM-AUTH-002 4번, SCN-COM-AUTH-004 6번, SCN-MOBILE-AUTH-002 / UC-AUTH-002 E2, UC-AUTH-004 E3 |
| Failure Type | Invalid Input, Missing Input |
| Condition | Email 형식 오류, 비밀번호 규칙 위반(규칙 TBD), 필수 항목 누락 |
| Detection | S1 App 1차 검사, Server System 최종 검증 |
| Expected Behavior | 요청 거부, 잘못된 항목 표시 |
| User Notification | 항목별 오류와 규칙 안내 |
| Retry | User가 수정 후 재제출 |
| Final State | 데이터 변경 없음 |

## SCN-ERR-AUTH-007 Email Login 인증 실패

| 항목 | 내용 |
|---|---|
| Related Scenario / Use Case | SCN-COM-AUTH-003, SCN-BACKEND-AUTH-001 / UC-AUTH-003 E1 |
| Failure Type | Authentication Failure, Resource Not Found, Rate Limit |
| Condition | Email이 없거나 비밀번호가 틀림 |
| Detection | Server System 검증 |
| Expected Behavior | 로그인 거부. Email·비밀번호 중 무엇이 틀렸는지 구분하지 않음 |
| User Notification | "Email 또는 비밀번호가 올바르지 않음", 비밀번호 재설정 안내 |
| Retry | User 수동. 반복 실패 시 제한(횟수·대기 시간): TBD (TASK-00000006) |
| Logging / Monitoring | 실패 횟수(Account·요청 출처별). 대량 실패는 보안 감시 대상 |
| Final State | Login Session 없음 |

## SCN-ERR-AUTH-008 Email 인증 미완료 Account 로그인

| 항목 | 내용 |
|---|---|
| Related Scenario / Use Case | SCN-COM-AUTH-003 3번 / UC-AUTH-003 E2 |
| Failure Type | State Conflict |
| Condition | Account가 `인증대기` |
| Expected Behavior | 로그인 거부 (WA-19) |
| User Notification | Email 인증 필요 안내, 인증 메일 재발송 제공 |
| System Action | 재발송 요청 시 SCN-COM-AUTH-002 8a |
| Final State | Account `인증대기` 유지 |

## SCN-ERR-AUTH-009 Email 인증·재설정 Link 만료·재사용·무효

| 항목 | 내용 |
|---|---|
| Related Scenario / Use Case | SCN-COM-AUTH-002 10번, SCN-COM-AUTH-004 6번, SCN-MOBILE-AUTH-002 / UC-AUTH-002 E4, UC-AUTH-004 E2 |
| Failure Type | Invalid Input, State Conflict, Duplicate Request |
| Condition | 기한(TBD) 경과, 이미 사용한 Link(재사용 허용 여부 TBD), 변조된 Link, 이미 `사용가능`인 Account의 인증 Link |
| Detection | Server System의 Link 확인 |
| Expected Behavior | 만료·무효: 처리 거부 / 이미 인증된 Account의 인증 Link: 인증 완료로 안내 (결과 동일, 멱등) |
| User Notification | 만료·무효임을 알리고 재발송·재요청 제공 |
| System Action | 비밀번호·Account 상태 변경 없음 |
| Retry | User가 새 Link 요청 |
| Final State | 기존 상태 유지 |

## SCN-ERR-AUTH-010 Email 시스템 발송 실패

| 항목 | 내용 |
|---|---|
| Related Scenario / Use Case | SCN-COM-AUTH-002 7번, SCN-COM-AUTH-004 3번 / UC-AUTH-002 E3, UC-AUTH-004 E4 |
| Failure Type | External API Failure, Partial Failure |
| Condition | Email 시스템 오류·시간 초과. 발송 요청은 성공했지만 메일이 도착하지 않는 경우(스팸 분류 등)도 포함 |
| Detection | 발송 요청 오류 응답 (도착 실패는 Server System이 알 수 없음) |
| Expected Behavior | 가입: `인증대기` Account는 유지하고 재발송 제공 (Account 생성 성공 + 메일 실패 = Partial Failure) / 재설정: 잠시 후 재요청 안내 |
| User Notification | 메일 발송 실패, 재발송 안내. 도착하지 않으면 스팸함 확인 안내 |
| Retry | Server 자동 재시도 Count·Interval: TBD. User 수동 재발송 (간격 제한 TBD) |
| Logging / Monitoring | 발송 실패 수. 연속 실패는 운영 확인 대상 |
| Recovery Condition | Email 시스템 정상화 후 재발송 |
| Final State | Account `인증대기` 유지 / 비밀번호 변경 없음 |

## SCN-ERR-AUTH-011 Login Session 만료·무효 (갱신 실패 포함)

| 항목 | 내용 |
|---|---|
| Related Scenario / Use Case | SCN-COM-AUTH-006, SCN-MOBILE-AUTH-003 / UC-AUTH-010 E1 |
| Failure Type | Authentication Failure, State Conflict |
| Condition | Login Session 없음·만료(갱신 불가)·무효(Logout, 비밀번호 재설정, 보안 조치) |
| Detection | Server System의 요청별 Login Session 확인 |
| Expected Behavior | 요청을 처리하지 않는다. 갱신 가능하면 자동 갱신 후 원래 요청을 다시 보낸다 (SCN-COM-AUTH-006 2a) |
| User Notification | 다시 로그인 필요 안내 후 로그인 진입 |
| System Action | 기기의 로그인 정보 삭제. 저장 전 입력(예: Recognition Result 확인 중)은 보존하지 않음 (WA-05) |
| Retry | 자동 갱신 (횟수 TBD) → 실패 시 User 재로그인 |
| Final State | 로그인 상태 아님. Server 데이터 변경 없음 |

## SCN-ERR-AUTH-012 삭제된 Account의 Login Session

| 항목 | 내용 |
|---|---|
| Related Scenario / Use Case | SCN-COM-AUTH-006 / UC-AUTH-010 E3 |
| Failure Type | Resource Not Found |
| Condition | 다른 기기에서 Account Deletion이 완료된 뒤 이 기기에서 요청 |
| Expected Behavior | SCN-ERR-AUTH-011과 같이 처리 (Login Session 무효) |
| User Notification | 로그인 필요 안내 (Account 삭제 사실 표시 여부는 TBD) |
| Final State | 기기 로그인 정보 삭제 |

## SCN-ERR-AUTH-013 비밀번호 재설정 대상 Account 없음

| 항목 | 내용 |
|---|---|
| Related Scenario / Use Case | SCN-COM-AUTH-004 2번 / UC-AUTH-004 E1, A1 |
| Failure Type | Resource Not Found |
| Condition | 해당 Email의 Email Login Account가 없음 (SNS Login Account만 있는 경우 포함, WA-23) |
| Expected Behavior | 메일을 보내지 않음 |
| User Notification | Account가 있을 때와 **같은 문구** (존재 여부 노출 방지) |
| Logging | 요청 수만 기록 (Email 원문 기록 여부는 TASK-00000006) |
| Final State | 데이터 변경 없음 |

## SCN-ERR-AUTH-014 인증 메일 재발송·재설정 요청 반복

| 항목 | 내용 |
|---|---|
| Related Scenario / Use Case | SCN-COM-AUTH-002 8a, SCN-COM-AUTH-004 1번 / UC-AUTH-002 A1 |
| Failure Type | Duplicate Request, Rate Limit |
| Condition | 짧은 간격의 반복 요청 |
| Expected Behavior | 간격·횟수 제한(TBD) 안의 요청만 발송. 초과 요청은 발송하지 않음 |
| User Notification | 잠시 후 다시 요청 안내 (재설정은 Account 존재 노출이 없도록 같은 문구) |
| Final State | 이미 보낸 메일·Link는 유효 여부 TBD |
