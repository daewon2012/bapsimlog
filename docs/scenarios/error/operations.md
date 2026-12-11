# Failure Scenario — OPS (배포·운영)

- 작성 : TASK-00000003 (2026-12-12)
- 배포 대상 Host는 역할 이름(Test Host, Stage Host, Pub Host)으로만 쓴다. 접속 정보·Secret은 Log·보고·문서에 남기지 않는다.
- 공통 : Operator Script는 실패 시 원인과 다음 조치를 출력하고 중단한다. 자동 재시도는 하지 않는다 (Operator 수동).

---

## SCN-ERR-OPS-001 Release Package 빌드 실패

| 항목 | 내용 |
|---|---|
| Related Scenario / Use Case | SCN-COM-OPS-001 3번 / UC-OPS-001 E1 |
| Failure Type | Server Error(빌드), External Dependency Failure, Network Failure |
| Condition | Source 오류, 의존성·Base 이미지 다운로드 실패 |
| Expected Behavior | 중단. 패키지를 만들지 않음 |
| Retry | 원인 수정 후 Operator 수동 |
| Final State | 해당 버전 패키지 없음 |

## SCN-ERR-OPS-002 같은 버전 Release Package 존재

| 항목 | 내용 |
|---|---|
| Related Scenario / Use Case | SCN-COM-OPS-001 2번 / UC-OPS-001 E2 |
| Failure Type | Duplicate Request |
| Expected Behavior | 중단, 새 버전 사용 안내 (같은 Tag 재사용 금지) |
| Final State | 기존 패키지 유지 |

## SCN-ERR-OPS-003 Host 접속 실패·패키지 복사 중단

| 항목 | 내용 |
|---|---|
| Related Scenario / Use Case | SCN-COM-OPS-002 3번, SCN-COM-OPS-003, SCN-COM-OPS-004 / UC-OPS-002 E1, UC-OPS-004 E3 |
| Failure Type | Network Failure, Authentication Failure, Permission Denied, Partial Failure, Connection Lost |
| Condition | 접속 불가, Host 인증 실패, 권한 부족, 복사 중 끊김 |
| Expected Behavior | 중단. 서비스 영향 없음. 불완전하게 복사된 파일은 사용하지 않는다 (다음 단계 무결성 확인에서 차단) |
| Retry | Operator 수동 (처음부터) |
| Final State | 기존 운영 버전 유지 |

## SCN-ERR-OPS-004 무결성 불일치

| 항목 | 내용 |
|---|---|
| Related Scenario / Use Case | SCN-COM-OPS-002 2·4번 / UC-OPS-002 E2 |
| Failure Type | Invalid Input |
| Expected Behavior | 중단. 이미지 적재·Container 교체 안 함 |
| Final State | 기존 운영 버전 유지 |

## SCN-ERR-OPS-005 Container 기동 실패·Health Check 시간 초과

| 항목 | 내용 |
|---|---|
| Related Scenario / Use Case | SCN-COM-OPS-002 7~8번, SCN-COM-OPS-003 4번, SCN-COM-OPS-004 / UC-OPS-002 E3, UC-OPS-003 E3, UC-OPS-004 E1 |
| Failure Type | Server Error, Timeout |
| Detection | Health Check 대기 시간(TBD) 초과, Container 비정상 종료 |
| Expected Behavior | 실패 보고. 배포 중이면 Operator가 SCN-COM-OPS-003으로 되돌린다. 되돌리기 중 이전 버전도 실패하면 장애 대응 절차 (TBD, 운영 설계) |
| User 영향 | SCN-ERR-SYSTEM-003 |
| Logging | Container Log 요약, 실패 항목 |
| Final State | 되돌리기 전: 서비스 중단 가능 / 되돌리기 후: 이전 버전 |

## SCN-ERR-OPS-006 Test Host 확인 기록 없음·불일치

| 항목 | 내용 |
|---|---|
| Related Scenario / Use Case | SCN-COM-OPS-002 2번 / UC-OPS-002 E4 |
| Failure Type | State Conflict, Duplicate Request |
| Condition | Pub·Stage Host 설치 요청 패키지가 Test Host 확인을 통과하지 않았거나 무결성 값이 다름 / 같은 버전이 이미 운영 중 |
| Expected Behavior | 중단. 서비스 영향 없음 |
| Final State | 기존 운영 버전 유지 |

## SCN-ERR-OPS-007 Host 외부 통신 불가

| 항목 | 내용 |
|---|---|
| Related Scenario / Use Case | SCN-COM-OPS-004 5번 / UC-OPS-002 E5, UC-OPS-004 E2 |
| Failure Type | External API Failure, Dependency Failure |
| Condition | Host에서 AI Food Recognition Service·SNS Identity Provider·Email 시스템으로 나가는 통신 불가 (WA-18 가정이 틀린 경우 포함) 또는 외부 서비스 장애 |
| Expected Behavior | 실패 항목 보고, 확인 기록 남기지 않음 |
| User 영향 | SCN-ERR-MEAL-002, SCN-ERR-AUTH-002, SCN-ERR-AUTH-010 |
| Notes | 원인(외부 장애 / Host Network) 판단 기준은 운영 설계 |
| Final State | Test Host: Pub Host 설치 불가 상태 |

## SCN-ERR-OPS-008 되돌릴 이전 버전 없음

| 항목 | 내용 |
|---|---|
| Related Scenario / Use Case | SCN-COM-OPS-003 2번 / UC-OPS-003 E1 |
| Failure Type | Resource Not Found |
| Expected Behavior | 중단. 원인 수정 후 새 버전 배포 안내 |
| Final State | 현재 상태 유지 |

## SCN-ERR-OPS-009 되돌릴 수 없는 Database 변경

| 항목 | 내용 |
|---|---|
| Related Scenario / Use Case | SCN-COM-OPS-003 3번 / UC-OPS-003 E2 |
| Failure Type | State Conflict |
| Expected Behavior | 중단. 조치(Backup 복구 등)는 배포·운영 설계에서 정의 (TBD) |
| Final State | 현재 버전 유지 (장애 대응 필요 가능) |

## SCN-ERR-OPS-010 동시 배포·되돌리기 실행

| 항목 | 내용 |
|---|---|
| Related Scenario / Use Case | SCN-COM-OPS-002, SCN-COM-OPS-003 / UC-OPS-002 |
| Failure Type | Concurrent Request |
| Condition | 같은 대상 Host에 배포·되돌리기가 동시에 실행됨 |
| Expected Behavior | 먼저 시작한 작업만 진행하고 나중 작업은 중단 (잠금 방식은 배포 설계) |
| Final State | 먼저 시작한 작업의 결과 |

## SCN-ERR-OPS-011 Mobile App 빌드·서명 실패, App Distribution Platform 거절

| 항목 | 내용 |
|---|---|
| Related Scenario / Use Case | SCN-COM-OPS-005, SCN-MOBILE-OPS-001 / UC-OPS-005 E1, E2 |
| Failure Type | External API Failure, Authentication Failure(개발자 계정), Invalid Input, Partial Failure |
| Condition | 빌드·서명 실패, Platform 처리 거절(빌드 번호 중복, 개인정보 항목 누락 등), 개발자 계정 문제 |
| Expected Behavior | 실패한 플랫폼만 수정 후 새 빌드 번호로 다시 올린다. 다른 플랫폼 결과는 유지 |
| Final State | 실패 플랫폼은 이전 내부 테스트 빌드 유지 |

## SCN-ERR-OPS-012 개발 PC·Host 저장 공간 부족

| 항목 | 내용 |
|---|---|
| Related Scenario / Use Case | SCN-COM-OPS-001 4번, SCN-COM-OPS-002 3~4번 / UC-OPS-001 E3 |
| Failure Type | Storage Failure, Partial Failure |
| Expected Behavior | 중단. 불완전한 패키지·이미지를 남기지 않음. 오래된 버전 정리 정책은 배포 설계 (이전 버전 1개는 되돌리기용으로 유지) |
| Final State | 기존 상태 유지 |
