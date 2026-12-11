# 밥심로그 Scenario Index

- 작성 : TASK-00000003 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/scenario.md`
- 입력 : `docs/use-cases/` (19 Use Case), `PLAN/reference/` (decisions.md 포함), `PLAN/reference/research/market-findings.md`, `GLOSSARY.md`
- 범위 : **S1 Camera-first Minimal App Variant(Android·iOS) + Server System** (D-02). 결제 제외 (D-04). Web·Desktop Client 없음 (OUT-01), 관리자 Web 없음 (WA-06).
- 기준 우선순위 : 사용자 결정(D-xx) > `PLAN/Require.md` > 작업 가정(WA-xx). WA를 근거로 쓴 부분은 WA ID를 표시했다. WA 답변이 바뀌면 해당 Scenario를 수정한다.

## 1. 구성

| 분류 | 폴더 | 파일 | 수 |
|---|---|---|---|
| Common | `common/` | [authentication.md](common/authentication.md), [account.md](common/account.md), [meal.md](common/meal.md), [intake.md](common/intake.md), [operations.md](common/operations.md) | 22 |
| Platform — Mobile (Android / iOS) | `mobile/` | [authentication.md](mobile/authentication.md), [meal.md](mobile/meal.md), [intake.md](mobile/intake.md), [operations.md](mobile/operations.md) | 8 |
| Platform — Backend (Server System) | `backend/` | [authentication.md](backend/authentication.md), [meal.md](backend/meal.md), [account.md](backend/account.md) | 3 |
| Failure / Exception | `error/` | [authentication.md](error/authentication.md), [authorization.md](error/authorization.md), [network.md](error/network.md), [system.md](error/system.md), [meal.md](error/meal.md), [account.md](error/account.md), [intake.md](error/intake.md), [operations.md](error/operations.md) | 55 |
| 합계 | | | **88** |

- Platform Scenario 원칙 : Android·iOS는 같은 업무 흐름을 제공하므로(CR-07) 별도 문서로 복사하지 않고, 하나의 `SCN-MOBILE-*` 안에서 실제로 다른 부분만 Android / iOS로 나누어 기록했다 (지침서 19절).
- Web, Device, Admin 플랫폼 폴더는 서비스에 없으므로 만들지 않았다.
- ID 규칙 : `SCN-{TYPE}-{DOMAIN}-{NNN}` (TYPE: COM, MOBILE, BACKEND, ERR). 오류 Domain은 AUTH, AUTHZ(권한), NETWORK, SYSTEM, MEAL, USER, INTAKE, OPS.

```mermaid
flowchart LR
    UC["Use Case<br/>(docs/use-cases)"] --> COM["Common Scenario<br/>비즈니스 흐름"]
    COM --> MOB["Mobile Scenario<br/>Android / iOS 차이"]
    COM --> BE["Backend Scenario<br/>Server System 처리"]
    COM --> ERR["Failure Scenario<br/>예외 처리"]
    MOB --> ERR
    BE --> ERR
    COM -.-> NEXT["Requirement (TASK-00000004)<br/>→ Domain → Feature·API·Screen → Test"]
```

---

## 2. Scenario Index

### AUTH (인증)
| ID | Scenario | Type | Platform | Use Case |
|---|---|---|---|---|
| SCN-COM-AUTH-001 | SNS Login | Common | All | UC-AUTH-001 |
| SCN-COM-AUTH-002 | Email Sign Up | Common | All | UC-AUTH-002 |
| SCN-COM-AUTH-003 | Email Login | Common | All | UC-AUTH-003 |
| SCN-COM-AUTH-004 | Email Password Reset | Common | All | UC-AUTH-004 |
| SCN-COM-AUTH-005 | Logout | Common | All | UC-AUTH-005 |
| SCN-COM-AUTH-006 | Authentication Check (Login Session 확인·갱신) | Common | All | UC-AUTH-010 |
| SCN-MOBILE-AUTH-001 | SNS Login (Android / iOS) | Platform | Mobile | UC-AUTH-001 |
| SCN-MOBILE-AUTH-002 | Email 인증·비밀번호 재설정 Link 열기 | Platform | Mobile | UC-AUTH-002, 004 |
| SCN-MOBILE-AUTH-003 | App 실행·Foreground 복귀 시 Login Session 확인 | Platform | Mobile | UC-AUTH-010 |
| SCN-BACKEND-AUTH-001 | 로그인 인증 결과 검증과 Account 식별·생성 | Platform | Backend | UC-AUTH-001, 003 |
| SCN-ERR-AUTH-001 | SNS 인증 취소·실패 | Error | All | UC-AUTH-001 |
| SCN-ERR-AUTH-002 | SNS Identity Provider 장애·응답 없음 | Error | All | UC-AUTH-001 |
| SCN-ERR-AUTH-003 | SNS 인증 결과 검증 실패 | Error | Backend | UC-AUTH-001 |
| SCN-ERR-AUTH-004 | 약관·개인정보 동의 거부 | Error | All | UC-AUTH-001, 002 |
| SCN-ERR-AUTH-005 | 이미 가입된 Email로 Email Sign Up | Error | All | UC-AUTH-002 |
| SCN-ERR-AUTH-006 | Email·비밀번호 입력 오류 | Error | All | UC-AUTH-002, 004 |
| SCN-ERR-AUTH-007 | Email Login 인증 실패 | Error | All | UC-AUTH-003 |
| SCN-ERR-AUTH-008 | Email 인증 미완료 Account 로그인 | Error | All | UC-AUTH-003 |
| SCN-ERR-AUTH-009 | Email 인증·재설정 Link 만료·재사용·무효 | Error | All | UC-AUTH-002, 004 |
| SCN-ERR-AUTH-010 | Email 시스템 발송 실패 | Error | Backend | UC-AUTH-002, 004 |
| SCN-ERR-AUTH-011 | Login Session 만료·무효 | Error | All | UC-AUTH-010 |
| SCN-ERR-AUTH-012 | 삭제된 Account의 Login Session | Error | All | UC-AUTH-010 |
| SCN-ERR-AUTH-013 | 비밀번호 재설정 대상 Account 없음 | Error | All | UC-AUTH-004 |
| SCN-ERR-AUTH-014 | 인증 메일 재발송·재설정 요청 반복 | Error | All | UC-AUTH-002, 004 |
| SCN-ERR-AUTHZ-001 | 다른 User 데이터 접근 | Error | Backend | UC-AUTH-010, UC-MEAL-002 |

### USER (Account 관리)
| ID | Scenario | Type | Platform | Use Case |
|---|---|---|---|---|
| SCN-COM-USER-001 | Daily Calorie Goal Setting | Common | All | UC-USER-001 |
| SCN-COM-USER-002 | Account Deletion | Common | All | UC-USER-002 |
| SCN-BACKEND-USER-001 | Account Deletion 처리 | Platform | Backend | UC-USER-002 |
| SCN-ERR-USER-001 | Daily Calorie Goal 잘못된 입력 | Error | All | UC-USER-001 |
| SCN-ERR-USER-002 | Account Deletion 데이터 삭제 부분 실패 | Error | Backend | UC-USER-002 |
| SCN-ERR-USER-003 | SNS 연결 해제 실패 | Error | Backend | UC-USER-002 |
| SCN-ERR-USER-004 | Account Deletion 재인증 실패·중복 요청 | Error | All | UC-USER-002 |

### MEAL (식사 기록)
| ID | Scenario | Type | Platform | Use Case |
|---|---|---|---|---|
| SCN-COM-MEAL-001 | Meal Photo로 식사 기록 | Common | All | UC-MEAL-001 |
| SCN-COM-MEAL-002 | Recognition Result 수정 (저장 전) | Common | All | UC-MEAL-001 |
| SCN-COM-MEAL-003 | Manual Entry로 식사 기록 | Common | All | UC-MEAL-001 |
| SCN-COM-MEAL-004 | Meal Record 상세 확인 | Common | All | UC-MEAL-002 |
| SCN-COM-MEAL-005 | Meal Record 수정 | Common | All | UC-MEAL-003 |
| SCN-COM-MEAL-006 | Meal Record 삭제 | Common | All | UC-MEAL-004 |
| SCN-COM-MEAL-007 | Direct Entry로 식사 기록 (AI 없이 직접 입력, FR-MEAL-020) | Common | All | UC-MEAL-001 A9 |
| SCN-MOBILE-MEAL-001 | 카메라로 Meal Photo 촬영 | Platform | Mobile | UC-MEAL-001 |
| SCN-MOBILE-MEAL-002 | 앨범에서 Meal Photo 선택 | Platform | Mobile | UC-MEAL-001 |
| SCN-MOBILE-MEAL-003 | 식사 기록 중 Background 전환·이탈 | Platform | Mobile | UC-MEAL-001 |
| SCN-BACKEND-MEAL-001 | Food Recognition 요청 처리 | Platform | Backend | UC-MEAL-001, 003 |
| SCN-ERR-AUTHZ-002 | 카메라 권한 거부 | Error | Mobile | UC-MEAL-001 |
| SCN-ERR-AUTHZ-003 | 사진(앨범) 접근 제한·거부 | Error | Mobile | UC-MEAL-001 |
| SCN-ERR-MEAL-001 | 음식이 아닌 사진·인식 실패 | Error | All | UC-MEAL-001 |
| SCN-ERR-MEAL-002 | AI Food Recognition Service 오류·응답 지연 | Error | All | UC-MEAL-001 |
| SCN-ERR-MEAL-003 | Recognition Limit 초과 | Error | All | UC-MEAL-001, 003 |
| SCN-ERR-MEAL-004 | 잘못된 입력 (Manual Entry·수정·식사 일시) | Error | All | UC-MEAL-001, 003 |
| SCN-ERR-MEAL-005 | Meal Photo 형식·크기 거부 | Error | All | UC-MEAL-001 |
| SCN-ERR-MEAL-006 | Meal Record 저장 실패 | Error | All | UC-MEAL-001, 003 |
| SCN-ERR-MEAL-007 | 중복 저장 요청 | Error | All | UC-MEAL-001 |
| SCN-ERR-MEAL-008 | 대상 Meal Record 없음 | Error | All | UC-MEAL-002, 004 |
| SCN-ERR-MEAL-009 | 수정·삭제 동시 충돌 | Error | All | UC-MEAL-003, 004 |
| SCN-ERR-MEAL-010 | 수정 중 재계산 실패 | Error | All | UC-MEAL-001, 003 |
| SCN-ERR-MEAL-011 | Meal Photo 불러오기 실패 (부분 실패) | Error | All | UC-MEAL-002, UC-INTAKE-001 |
| SCN-ERR-MEAL-012 | 저장 전 취소·이탈 | Error | All | UC-MEAL-001 |
| SCN-ERR-MEAL-013 | Meal Record 삭제 시 Meal Photo 삭제 부분 실패 | Error | Backend | UC-MEAL-004 |

### INTAKE (하루·한 달 현황)
| ID | Scenario | Type | Platform | Use Case |
|---|---|---|---|---|
| SCN-COM-INTAKE-001 | Daily Intake 확인 (홈) | Common | All | UC-INTAKE-001 |
| SCN-COM-INTAKE-002 | Monthly Eating Habit 확인 | Common | All | UC-INTAKE-002 |
| SCN-MOBILE-INTAKE-001 | Foreground 복귀 시 날짜 경계·현황 갱신 | Platform | Mobile | UC-INTAKE-001 |
| SCN-ERR-INTAKE-001 | 오래된 현황 표시 | Error | All | UC-INTAKE-001, 002 |
| SCN-ERR-INTAKE-002 | 기기 시간대 변경 | Error | All | UC-INTAKE-001, UC-MEAL-001 |

### 공통 Failure (NETWORK · SYSTEM)
| ID | Scenario | Type | Platform | Use Case |
|---|---|---|---|---|
| SCN-ERR-NETWORK-001 | 요청 전 Network 단절 | Error | Mobile | 모든 User Use Case (CR-03) |
| SCN-ERR-NETWORK-002 | 요청 중 Timeout·연결 끊김 (결과 불명) | Error | Mobile | 모든 User Use Case (CR-03) |
| SCN-ERR-NETWORK-003 | Meal Photo 업로드 중단 | Error | Mobile | UC-MEAL-001 |
| SCN-ERR-SYSTEM-001 | Server System 내부 오류 | Error | Backend | 모든 User Use Case (CR-03) |
| SCN-ERR-SYSTEM-002 | Database·저장소 장애 | Error | Backend | UC-MEAL-001, UC-USER-002 외 |
| SCN-ERR-SYSTEM-003 | 배포·점검 중 일시 사용 불가 | Error | All | UC-OPS-002 (User 영향) |
| SCN-ERR-SYSTEM-004 | Mobile App·Server System 버전 비호환 | Error | All | UC-OPS-005, UC-AUTH-010 |

### OPS (배포·운영)
| ID | Scenario | Type | Platform | Use Case |
|---|---|---|---|---|
| SCN-COM-OPS-001 | Release Package Build | Common | Operator CLI | UC-OPS-001 |
| SCN-COM-OPS-002 | Server System Deployment | Common | Operator CLI | UC-OPS-002 |
| SCN-COM-OPS-003 | Deployment Rollback | Common | Operator CLI | UC-OPS-003 |
| SCN-COM-OPS-004 | Service Health Verification | Common | Operator CLI | UC-OPS-004 |
| SCN-COM-OPS-005 | Mobile App Internal Test Distribution | Common | Operator | UC-OPS-005 |
| SCN-MOBILE-OPS-001 | Android / iOS 내부 테스트 빌드 배포 | Platform | Mobile (Android / iOS) | UC-OPS-005 |
| SCN-ERR-OPS-001 | Release Package 빌드 실패 | Error | Operator CLI | UC-OPS-001 |
| SCN-ERR-OPS-002 | 같은 버전 Release Package 존재 | Error | Operator CLI | UC-OPS-001 |
| SCN-ERR-OPS-003 | Host 접속 실패·패키지 복사 중단 | Error | Operator CLI | UC-OPS-002, 004 |
| SCN-ERR-OPS-004 | 무결성 불일치 | Error | Operator CLI | UC-OPS-002 |
| SCN-ERR-OPS-005 | Container 기동 실패·Health Check 시간 초과 | Error | Operator CLI | UC-OPS-002, 003, 004 |
| SCN-ERR-OPS-006 | Test Host 확인 기록 없음·불일치 | Error | Operator CLI | UC-OPS-002 |
| SCN-ERR-OPS-007 | Host 외부 통신 불가 | Error | Operator CLI | UC-OPS-002, 004 |
| SCN-ERR-OPS-008 | 되돌릴 이전 버전 없음 | Error | Operator CLI | UC-OPS-003 |
| SCN-ERR-OPS-009 | 되돌릴 수 없는 Database 변경 | Error | Operator CLI | UC-OPS-003 |
| SCN-ERR-OPS-010 | 동시 배포·되돌리기 실행 | Error | Operator CLI | UC-OPS-002, 003 |
| SCN-ERR-OPS-011 | Mobile App 빌드·서명 실패, Platform 거절 | Error | Operator | UC-OPS-005 |
| SCN-ERR-OPS-012 | 개발 PC·Host 저장 공간 부족 | Error | Operator CLI | UC-OPS-001, 002 |

---

## 3. Traceability (Use Case → Scenario)

| Use Case | Common | Platform (Mobile / Backend) | Failure |
|---|---|---|---|
| UC-AUTH-001 SNS Login | SCN-COM-AUTH-001 | SCN-MOBILE-AUTH-001, SCN-BACKEND-AUTH-001 | ERR-AUTH-001 ~ 004, NETWORK-001·002, SYSTEM-001 |
| UC-AUTH-002 Email Sign Up | SCN-COM-AUTH-002 | SCN-MOBILE-AUTH-002 | ERR-AUTH-004·005·006·009·010·014 |
| UC-AUTH-003 Email Login | SCN-COM-AUTH-003 | SCN-BACKEND-AUTH-001 | ERR-AUTH-007·008 |
| UC-AUTH-004 Email Password Reset | SCN-COM-AUTH-004 | SCN-MOBILE-AUTH-002 | ERR-AUTH-006·009·010·013·014 |
| UC-AUTH-005 Logout | SCN-COM-AUTH-005 | - (플랫폼 차이 없음) | NETWORK-001 |
| UC-AUTH-010 Authentication Check | SCN-COM-AUTH-006 | SCN-MOBILE-AUTH-003 | ERR-AUTH-011·012, ERR-AUTHZ-001, SYSTEM-004 |
| UC-USER-001 Daily Calorie Goal Setting | SCN-COM-USER-001 | - (플랫폼 차이 없음) | ERR-USER-001 |
| UC-USER-002 Account Deletion | SCN-COM-USER-002 | SCN-BACKEND-USER-001 | ERR-USER-002 ~ 004, AUTH-012 |
| UC-MEAL-001 Meal Recording | SCN-COM-MEAL-001·002·003·007 (007: FR-MEAL-020) | SCN-MOBILE-MEAL-001·002·003, SCN-BACKEND-MEAL-001 | ERR-AUTHZ-002·003, ERR-MEAL-001 ~ 007·010·012, NETWORK-003, INTAKE-002 |
| UC-MEAL-002 Meal Record Detail View | SCN-COM-MEAL-004 | - | ERR-MEAL-008·011, ERR-AUTHZ-001 |
| UC-MEAL-003 Meal Record Correction | SCN-COM-MEAL-005 | SCN-BACKEND-MEAL-001 | ERR-MEAL-003·004·006·008·009·010 |
| UC-MEAL-004 Meal Record Deletion | SCN-COM-MEAL-006 | - | ERR-MEAL-008·009·013 |
| UC-INTAKE-001 Daily Intake Review | SCN-COM-INTAKE-001 | SCN-MOBILE-INTAKE-001 | ERR-INTAKE-001·002, ERR-MEAL-011 |
| UC-INTAKE-002 Monthly Eating Habit Review | SCN-COM-INTAKE-002 | - | ERR-INTAKE-001·002 |
| UC-OPS-001 Release Package Build | SCN-COM-OPS-001 | - | ERR-OPS-001·002·012 |
| UC-OPS-002 Server System Deployment | SCN-COM-OPS-002 | - | ERR-OPS-003 ~ 007·010·012, SYSTEM-003 |
| UC-OPS-003 Deployment Rollback | SCN-COM-OPS-003 | - | ERR-OPS-005·008·009·010 |
| UC-OPS-004 Service Health Verification | SCN-COM-OPS-004 | - | ERR-OPS-003·005·007 |
| UC-OPS-005 Mobile App Internal Test Distribution | SCN-COM-OPS-005 | SCN-MOBILE-OPS-001 | ERR-OPS-011, SYSTEM-004 |

- Use Case 19 / Common Scenario 정의 19 → **Coverage 100%**. (Common Scenario 22개) ("ERR-"는 `SCN-ERR-` 생략)
- 플랫폼 차이가 없는 Use Case(Logout, Goal Setting, Detail View, Deletion, Monthly, OPS-001 ~ 004)는 Platform Scenario를 만들지 않았다.

### Use Case Exception Flow → Failure Scenario 대응
| Use Case Exception | Failure Scenario |
|---|---|
| UC-AUTH-001 E1 / E2 / E3 / E4 / E5 / E6 | ERR-AUTH-001 / 002 / 003 / (WA-23: 별도 Account, 오류 아님) / 004 / NETWORK-001 |
| UC-AUTH-002 E1 / E2 / E3 / E4 / E5 | ERR-AUTH-005 / 006 / 010 / 009 / NETWORK-001 |
| UC-AUTH-003 E1 / E2 / E3 | ERR-AUTH-007 / 008 / NETWORK-001 |
| UC-AUTH-004 E1 / E2 / E3 / E4 | ERR-AUTH-013 / 009 / 006 / 010 |
| UC-AUTH-005 E1 | SCN-COM-AUTH-005 3a |
| UC-AUTH-010 E1 / E2 / E3 | ERR-AUTH-011 / ERR-AUTHZ-001 / ERR-AUTH-012 |
| UC-USER-001 E1 / E2 | ERR-USER-001 / NETWORK-001·002, SYSTEM-002 |
| UC-USER-002 E1 / E2 / E3 | ERR-USER-003 / 002 / NETWORK-001 |
| UC-MEAL-001 E1 ~ E7 | ERR-AUTHZ-002 / ERR-MEAL-001 / 002 (→ A9 Direct Entry: SCN-COM-MEAL-007) / NETWORK-003 / ERR-MEAL-003 (→ A9 Direct Entry) / 004 / 006 |
| UC-MEAL-002 E1 / E2 / E3 / E4 | ERR-MEAL-008 / ERR-AUTHZ-001 / ERR-MEAL-011 / NETWORK-001 |
| UC-MEAL-003 E1 / E2 / E3 / E4 | ERR-MEAL-010 / 009 / 004 / 006 |
| UC-MEAL-004 E1 / E2 | ERR-MEAL-008 / 013, NETWORK-002 |
| UC-INTAKE-001 E1, UC-INTAKE-002 E1 / E2 | NETWORK-001, SYSTEM-001 / SCN-COM-INTAKE-002 2b / NETWORK-001 |
| UC-OPS-001 E1 / E2 / E3 | ERR-OPS-001 / 002 / 012 |
| UC-OPS-002 E1 ~ E5 | ERR-OPS-003 / 004 / 005 / 006 / 007 |
| UC-OPS-003 E1 / E2 / E3 | ERR-OPS-008 / 009 / 005 |
| UC-OPS-004 E1 / E2 / E3 | ERR-OPS-005 / 007 / 003 |
| UC-OPS-005 E1 / E2 / E3 | ERR-OPS-011 / 011 / SYSTEM-004 |

---

## 4. 상태 모델 요약 (Before / After)

| Entity | 상태 | 정의 위치 |
|---|---|---|
| Account | 인증대기 → 사용가능 → (삭제 처리 중) → 없음 | [common/authentication.md](common/authentication.md), [backend/account.md](backend/account.md) |
| Login Session | 유효 ↔ 만료(갱신) → 무효 | [common/authentication.md](common/authentication.md) |
| 식사 기록 진행 (저장 전) | 사진확정 / 텍스트입력 → 인식중 → 결과확인 / 인식실패 → 저장됨 / 취소됨 | [common/meal.md](common/meal.md) |
| Meal Record | 저장됨 → (수정) 저장됨 → 삭제됨 | [common/meal.md](common/meal.md) |
| Release | 패키지생성 → Test설치 → Test확인통과 → Pub운영중 → (Stage설치) / 되돌림 | [common/operations.md](common/operations.md) |

각 Common Scenario에 Before State / Action / After State 표를 두었다. 상태 이름·저장 방식의 확정은 도메인 분석(TASK-00000005)에서 한다.

---

## 5. Retry · Idempotency · Partial Failure 정책 요약

### Retry (지침서 8절)
| 대상 | 누가 | 자동/수동 | 횟수·간격 | 재시도 불가 오류 | 최종 실패 |
|---|---|---|---|---|---|
| S1 App → Server System 변경 요청 | User | 수동 (WA-05: Offline Queue 없음) | - | 입력 오류, 권한 거부, Recognition Limit | 오류 안내, 데이터 변경 없음 |
| S1 App → Server System 조회 | S1 App / User | 자동 TBD / 수동 | TBD | 인증 실패, 권한 거부 | 오류 안내 |
| Login Session 갱신 | S1 App | 자동 | TBD | 갱신 불가 | 재로그인 (ERR-AUTH-011) |
| Server → AI Food Recognition Service | Server System | 자동 후 User 수동 | Count TBD, Interval TBD (WA-33 p95 15초 안) | 음식 없음, 입력 오류 | 재시도·Direct Entry 안내 (ERR-MEAL-002, SCN-COM-MEAL-007) |
| Server → SNS Identity Provider | Server System | 자동 TBD | TBD | 검증 실패 | 로그인 실패 (ERR-AUTH-002) |
| Server → Email 시스템 | Server System / User | 자동 TBD / 수동 재발송 | TBD, 재발송 간격 제한 TBD | - | 재발송 안내 (ERR-AUTH-010) |
| SNS 연결 해제, Meal Photo 정리, Account 삭제 후 남은 데이터 (WA-30) | Server System | 자동 (배경 처리) | TBD | - | Operator 확인 (방식 TBD) |
| 배포·운영 Script | Operator | 수동 | - | 무결성 불일치, 확인 기록 없음 | 중단·되돌리기 |

### Idempotency / Duplicate Request (지침서 10절)
| 요청 | 처리 |
|---|---|
| Meal Record 저장 | 같은 식사 기록 진행의 재요청은 기존 결과 반환 (ERR-MEAL-007). 식별 방식은 Architecture 단계 |
| Meal Record 삭제 | 이미 삭제됨 → 성공과 같은 결과 (ERR-MEAL-008) |
| Meal Record 수정 | 버전 비교로 충돌 감지, 나중 요청 거부 (ERR-MEAL-009) |
| Daily Calorie Goal 저장 | 같은 값 재저장 결과 동일 |
| Account Deletion | 하나의 삭제 처리로 수렴 (ERR-USER-004) |
| SNS 첫 로그인 동시 요청 | Account 하나만 생성 (SCN-BACKEND-AUTH-001) |
| Email Sign Up 동일 Email | 하나만 성공 (ERR-AUTH-005) |
| 인증 메일 재발송·재설정 요청 | 간격·횟수 제한 TBD (ERR-AUTH-014) |
| Release Package 같은 버전 / 같은 버전 재배포 | 중단 (ERR-OPS-002, 006) |

### Partial Failure (지침서 9절)
| 기능 | 개별 결과 | 전체 결과 / 사용자 표시 |
|---|---|---|
| Daily Intake 목록 Meal Photo 미리보기 | 사진별 성공·실패 | 값은 표시, 실패한 사진 자리만 표시 (ERR-MEAL-011) |
| Meal Record 삭제 | Meal Record 삭제 성공, Meal Photo 삭제 실패 | 삭제 완료로 표시, 사진은 정리 대기 (ERR-MEAL-013) |
| Account Deletion | 단계별(Meal Record·Meal Photo·SNS 해제·Account) | Account는 삭제 상태(로그인 불가), 남은 데이터는 Server 재시도 정리 (WA-30, ERR-USER-002), SNS 해제 실패는 계속 진행 (ERR-USER-003) |
| Email Sign Up | Account 생성 성공, 메일 발송 실패 | 인증대기 유지·재발송 (ERR-AUTH-010) |
| Service Health Verification | 항목별 성공·실패 | 항목별 결과 보고, 하나라도 실패면 확인 기록 없음 (SCN-COM-OPS-004) |
| Mobile App 내부 테스트 배포 | Android / iOS 개별 | 실패 플랫폼만 재시도 (ERR-OPS-011) |

---

## 6. Failure Coverage (지침서 7.2 · 20절)

| 유형 | 결과 | 대표 Scenario |
|---|---|---|
| Network Failure | Covered | ERR-NETWORK-001, 003, ERR-OPS-003 |
| Authentication Failure | Covered | ERR-AUTH-001, 003, 007, 011, 012 |
| Authorization / Permission Denied | Covered | ERR-AUTHZ-001 ~ 003 |
| Invalid Input / Missing Input | Covered | ERR-AUTH-006, ERR-MEAL-004, 005, ERR-USER-001 |
| Duplicate Request | Covered | ERR-MEAL-007, ERR-AUTH-005, 014, ERR-USER-004, ERR-OPS-002 |
| Conflict / State Conflict | Covered | ERR-MEAL-009, ERR-AUTH-008, 009, ERR-OPS-006, 009 |
| Resource Not Found | Covered | ERR-MEAL-008, ERR-AUTH-012, 013, ERR-OPS-008 |
| Server Error | Covered | ERR-SYSTEM-001, ERR-OPS-005 |
| External API Failure | Covered | ERR-MEAL-001, 002, ERR-AUTH-002, 010, ERR-USER-003, ERR-OPS-007, 011 |
| Timeout | Covered | ERR-NETWORK-002, ERR-MEAL-002, ERR-OPS-005 |
| Retry | Covered | 5절 Retry 표 |
| Partial Failure | Covered | 5절 Partial Failure 표 |
| Concurrent Request | Covered | ERR-MEAL-009, ERR-USER-004, ERR-OPS-010, SCN-BACKEND-AUTH-001 |
| Connection Lost | Covered | ERR-NETWORK-002, 003 |
| Dependency Failure | Covered | ERR-SYSTEM-002, 003, ERR-OPS-007 |
| Rate Limit | Covered | ERR-MEAL-003 (→ Direct Entry SCN-COM-MEAL-007), ERR-AUTH-007, 014 |
| Storage Failure | Covered | ERR-SYSTEM-002, ERR-MEAL-013, ERR-OPS-012 |
| Cancelled Operation | Covered | ERR-AUTH-001, 004, ERR-MEAL-012 |
| Device 관련 항목 (Device Offline 등) | N/A | IoT Device 없음. Mobile 기기의 Offline·Background·권한은 NETWORK / MOBILE / AUTHZ에서 다룸 |

Common Scenario별 상세 Checklist는 각 `common/*.md` 마지막 "Failure Checklist" 표에 있다.

---

## 7. 사용한 결정·작업 가정

| ID | 사용 위치 |
|---|---|
| D-02 | 범위 (S1 App + Server System), Platform = Android / iOS / Backend |
| D-03 | MEAL·INTAKE (Calorie와 Macro) |
| D-04 | 결제 Scenario 없음 |
| WA-02 | SCN-COM-AUTH-001, SCN-MOBILE-AUTH-001 (Google·Apple·Kakao) |
| WA-03 | Mobile 플랫폼 버전 |
| WA-04, WA-17, WA-18 | SCN-COM-OPS-002, ERR-OPS-007, ERR-MEAL-002 |
| WA-05 | Offline 저장 없음, 수동 재시도 (ERR-NETWORK-*, SCN-MOBILE-MEAL-003) |
| WA-06 | 관리자 Web 없음 (Admin Platform 없음) |
| WA-07 | SCN-COM-INTAKE-002 |
| WA-08 | SCN-COM-MEAL-002, 003 (수정·Manual Entry) |
| WA-09 | SCN-BACKEND-MEAL-001 (외부 AI, Adapter) |
| WA-10 | SCN-COM-OPS-005, SCN-MOBILE-OPS-001 |
| WA-11 | 기본 Daily Calorie Goal 2,000 kcal |
| WA-12 | 한국어 안내 |
| WA-13 | SCN-COM-USER-002, SCN-BACKEND-USER-001 |
| WA-14 | Recognition Limit (ERR-MEAL-003) |
| WA-15 | Backend Scenario는 App Variant와 무관하게 기술 |
| WA-16 | Meal Photo 보관·삭제 |
| WA-19 | Email Login 방식 (SCN-COM-AUTH-002 ~ 004) |
| WA-20 | Meal Record 수정·삭제 (SCN-COM-MEAL-005, 006) |
| WA-21 | 앨범 선택, 식사 일시 변경 (SCN-COM-MEAL-001, SCN-MOBILE-MEAL-002) |
| WA-22 | 하루 경계·시간대 (SCN-COM-INTAKE-001, ERR-INTAKE-002) |
| WA-23 | Login Method별 별도 Account (SCN-BACKEND-AUTH-001, ERR-AUTH-005, 013) |
| WA-24 | 저장 전 Recognition Result는 App 종료 시 버림 (SCN-MOBILE-MEAL-003, ERR-MEAL-012) |
| WA-25 | Recognition Limit 포함 기준: AI 실제 호출만, AI 호출 실패 미차감 (SCN-BACKEND-MEAL-001, ERR-MEAL-001 ~ 003, 012) |
| WA-26 | App 없는 기기의 Email Link → Server 웹 안내 페이지 (SCN-COM-AUTH-004, SCN-MOBILE-AUTH-002) |
| WA-27 | Android는 Apple 로그인 없음 (SCN-COM-AUTH-001, SCN-MOBILE-AUTH-001) |
| WA-28 | 여러 기기 동시 로그인 허용 (SCN-COM-AUTH-006, ERR-MEAL-009, ERR-INTAKE-001) |
| WA-29 | 앨범 사진 식사 일시 기본값 EXIF / 등록 시각 (SCN-COM-MEAL-001, SCN-MOBILE-MEAL-002) |
| WA-30 | Account 삭제 부분 실패 시 삭제 상태 전환 + Server 재시도 정리 (SCN-COM-USER-002, SCN-BACKEND-USER-001, ERR-USER-002) |
| WA-33, WA-36 | 응답 시간·입력 범위 (ERR-MEAL-004, Retry 표) |
| WA-39 | Direct Entry (SCN-COM-MEAL-007, ERR-MEAL-002·003·004, SCN-BACKEND-MEAL-001) — FR-MEAL-020, AS-08 |

> Use Case 문서는 Q-18 ~ Q-22를 "확인 필요"로 표시했지만, 이후 `decisions.md`에 WA-19 ~ WA-23이 추가되어 Scenario는 WA를 기준으로 작성했다. Use Case 문서의 해당 표시는 다음 Use Case 갱신 때 WA ID로 바꾸는 것을 제안한다.

---

## 8. Open Questions (TASK-00000003에서 제기 — 작업 가정으로 처리됨)

| ID | 질문 | 처리 | 영향 Scenario |
|---|---|---|---|
| Q-23 | 저장 전 Recognition Result를 App 종료 후 복원할지 | WA-24 (버린다) — 답변 대기 | SCN-MOBILE-MEAL-003, ERR-MEAL-012 |
| Q-24 | Recognition Limit에 포함하는 요청 종류 | WA-25 (AI 실제 호출만, 호출 실패 미차감) — 답변 대기 | SCN-BACKEND-MEAL-001, ERR-MEAL-001 ~ 003, 012 |
| Q-25 | App 없는 기기에서 Email Link 처리 | WA-26 (Server 웹 안내 페이지) — 답변 대기 | SCN-MOBILE-AUTH-002, SCN-COM-AUTH-004 |
| Q-26 | Android Apple 로그인 제공 여부 | WA-27 (제공하지 않음) — 답변 대기 | SCN-MOBILE-AUTH-001, SCN-COM-AUTH-001 |
| Q-27 | 여러 기기 동시 로그인 허용 | WA-28 (허용) — 답변 대기 | SCN-COM-AUTH-006, ERR-MEAL-009, ERR-INTAKE-001 |
| Q-28 | 앨범 사진의 식사 일시 기본값 | WA-29 (EXIF 촬영 일시, 없으면 등록 시각) — 답변 대기 | SCN-COM-MEAL-001 2a, SCN-MOBILE-MEAL-002 |
| Q-29 | Account Deletion 부분 실패 처리 | WA-30 (삭제 상태 전환 + Server 재시도 정리) — 답변 대기 | SCN-COM-USER-002, SCN-BACKEND-USER-001, ERR-USER-002 |

- 남은 미결정 : Email 인증 Link를 웹 안내 페이지에서 바로 인증 완료할지 (WA-26에 미명시), Direct Entry에서 입력하지 않은 Macro의 합계 표시 방식.

### 다른 단계로 넘기는 TBD (요약)
- 보안 정책(TASK-00000006) : 약관·동의 항목, 비밀번호 규칙, 로그인 실패 제한, Login Session 기간·갱신, Link 기한·재사용, 재인증, 사진 위치 메타데이터 제거, iOS Keychain 재설치 처리, 삭제 후 감사 기록·Backup
- 요구사항(TASK-00000004) : 인식 응답 시간(RC-10), Daily Calorie Goal 허용 범위, 목표 달성 판정, Meal Photo 크기·형식, 양 상한
- 도메인(TASK-00000005) : 상태 이름, Daily Calorie Goal 이력, 시간대 변경 시 과거 기록 집계 기준, 미인증 Account 정리
- Architecture(TASK-00000007) : Retry 수치, 중복 요청 식별 방식, 집계 시점, 사진 선택기 방식, AI 제공자
- 배포 설계 : Health Check 대기 시간, 배포 중 중단 허용, 동시 배포 잠금, 강제 업데이트 정책

---

## 9. 완료 조건 검토 (지침서 22절)

| 조건 | 결과 |
|---|---|
| 모든 주요 Use Case에 Common Scenario 존재 | PASS (19/19) |
| Common Scenario에 플랫폼 종속 UI 표현 없음 | PASS (UI 요소는 mobile/ 에만 기술) |
| 플랫폼별 UX가 다른 경우 Platform Scenario 정의 | PASS (카메라·사진 권한, Sign in with Apple, Deep Link, Keychain/Keystore, Background, 뒤로 가기, 내부 테스트 배포) |
| 차이 없는 기능 중복 정의 없음 | PASS (Android / iOS를 한 Scenario 안에서 비교) |
| 주요 정상 흐름의 Failure 검토 | PASS (Common별 Failure Checklist) |
| Authentication Failure / Permission Denied / Invalid Input / Duplicate Request / Network Failure | PASS (6절) |
| Timeout과 Retry 정책 | PASS (수치는 TBD, 5절) |
| External Dependency Failure | PASS |
| 여러 대상 작업의 Partial Failure | PASS (5절) |
| 상태 Entity Before/After State | PASS (4절, Common별 표) |
| Scenario ID 중복 없음 | PASS (88개 고유) |
| Common / Platform / Failure 상호 연결 | PASS (Related Scenarios, Failure Scenario References) |
| 모든 Scenario가 Use Case 참조 | PASS (2절 Use Case 열) |
| 미결정 정책 TBD / Open Question | PASS (8절) |
| README.md 전체 Index | PASS |

---

## 변경 이력
| 날짜 | 내용 |
|---|---|
| 2026-12-12 | TASK-00000003 최초 작성 (87 Scenario) |
| 2026-12-12 | 재작업: WA-24 ~ WA-30(Q-23 ~ Q-29) 반영, WA-39 Direct Entry 반영 — SCN-COM-MEAL-007 추가, SCN-ERR-MEAL-002·003·004, SCN-BACKEND-MEAL-001 갱신, FR-MEAL-020 연결 (88 Scenario) |
