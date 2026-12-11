# 밥심로그 Domain Events (4단계 : 행위 분석)

- 작성 : TASK-00000005 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/domain.md` 9절
- Event는 다른 Context나 Actor가 **반응해야 하는** 사건만 과거형으로 정의한다. 전달 방식(동기 / 비동기, Message Broker)은 Architecture에서 정한다.
- 포함 정보에는 식별자·수치만 두고 Meal Photo·음식 이름·Email 원문 같은 개인 식사 데이터는 넣지 않는다 (NFR-PRIV-002). 필요한 쪽이 식별자로 조회한다.

## 1. 행위 분류 (Use Case 동사 추출)

### 1.1 Command (상태를 바꾸는 행위)

| Command | Actor | 사전 조건 | 결과 (상태 변화) | Event | 출처 |
|---|---|---|---|---|---|
| SNS Login (첫 등록 포함) | User | SNS 인증 성공 (BR-AUTH-002) | 첫 로그인이면 Account `ACTIVE` 생성, Login Session `ACTIVE` | AccountRegistered (첫 등록) | UC-AUTH-001 |
| Email Sign Up | User | 필수 동의, Email 미등록 | Account `PENDING_VERIFICATION`, Email Link 발급 | AccountRegistered, EmailVerificationRequested | UC-AUTH-002 |
| 인증 메일 재발송 | User | `PENDING_VERIFICATION`, 발송 제한 안 | 새 Email Link `ISSUED` | EmailVerificationRequested | UC-AUTH-002 A1 |
| Email 인증 | User | 유효한 Link (BR-AUTH-010) | Account `ACTIVE`, Link `USED` | EmailVerified | UC-AUTH-002 |
| Email Login | User | `ACTIVE`, 비밀번호 일치 | Login Session `ACTIVE` | - | UC-AUTH-003 |
| 비밀번호 재설정 요청 | User | Email Login Account 있음 (없으면 응답만 같음) | Email Link `ISSUED` | PasswordResetRequested | UC-AUTH-004 |
| 새 비밀번호 설정 | User | 유효한 Link, 비밀번호 규칙 | Password Credential 교체, Link `USED` | PasswordChanged | UC-AUTH-004 |
| Login Session 갱신 | Mobile App (자동) | renewableUntil 전 | Login Session `ACTIVE` 연장 | - | UC-AUTH-010 A1 |
| Logout | User | 로그인 상태 | 그 기기 Login Session `REVOKED` | - | UC-AUTH-005 |
| Daily Calorie Goal 변경 / 기본값 복원 | User | `ACTIVE` Account | currentValue 교체, Goal Change 추가 | DailyCalorieGoalChanged | UC-USER-001 |
| Account Deletion 확정 | User | 최종 확인 (BR-USER-004) | Account `DELETING`, Deletion Record 생성, Login Session 전부 `REVOKED` | AccountDeletionRequested | UC-USER-002 |
| Account 데이터 삭제 | Server System (각 Context) | AccountDeletionRequested | 해당 Context의 Account 데이터 삭제, 실패분 Cleanup Task | AccountDataPurged | UC-USER-002 |
| Account 제거 | Server System | 모든 Context 삭제 완료 | Account 제거 | AccountDeleted | UC-USER-002 |
| Meal Photo 등록 (촬영 확정 / 앨범 선택) | User | 로그인, 형식·크기 통과 | Meal Photo `TEMPORARY`, Draft 시작 | - | UC-MEAL-001 |
| Food Recognition 요청 | User → Server System | 한도 안 (BR-MEAL-027, 030) | Draft `RECOGNIZING` → `RESULT_READY` / `RECOGNITION_FAILED` / `AI_UNAVAILABLE`, 사용 수 반영 | FoodRecognized / FoodRecognitionFailed / FoodRecognitionUnavailable | UC-MEAL-001 |
| Manual Entry 추정 요청 | User | 입력 검증, 한도 안 | Food Recognition 요청과 같음 (Entry Method `MANUAL_ENTRY`) | 같음 | UC-MEAL-001 A4·A5 |
| Recognition Result 수정 (종류·양·추가·제외) | User | `RESULT_READY` | 새 Recognition Result (재계산 실패 시 유지) | FoodRecognized (AI 재추정 시) | UC-MEAL-001 A2·A3 |
| Direct Entry 저장 | User | 제공 조건 (BR-MEAL-025) | Meal Record 생성, Draft `SAVED` | MealRecordSaved | UC-MEAL-001 A9 |
| Meal Record 저장 | User | `RESULT_READY` | Meal Record 생성, Meal Photo `ATTACHED`, Draft `SAVED` | MealRecordSaved | UC-MEAL-001 |
| 식사 기록 취소 / 이탈 | User | 저장 전 | Draft `DISCARDED`, Meal Photo `DISCARD_PENDING` | MealRecordingDraftDiscarded | UC-MEAL-001 A6 |
| Meal Record 수정 | User | 본인, version 일치 | Food Item·식사 일시 교체, version + 1 | MealRecordCorrected | UC-MEAL-003 |
| Meal Record 삭제 | User | 본인, 확인 | Meal Record 제거, Meal Photo 삭제 또는 `DISCARD_PENDING` | MealRecordDeleted | UC-MEAL-004 |
| 정리 재시도 | Server System | Cleanup Task `PENDING` | `DONE` 또는 시도 횟수 + 1 / `NEEDS_OPERATOR` | CleanupTaskExhausted (상한 도달) | UC-USER-002 E2, UC-MEAL-004 |
| Release Package 생성 | Operator | 새 버전 | Release Package `BUILT` | ReleasePackageBuilt | UC-OPS-001 |
| Service Health Verification (Test Host) | Operator | Test Host 설치 | 모든 항목 통과 시 Verification Record, Package `VERIFIED` | ReleasePackageVerified | UC-OPS-004 |
| Server System 배포 | Operator | BR-OPS-002 ~ 005 | Deployment Run `IN_PROGRESS` → `SUCCEEDED` / `FAILED` / `CANCELLED` | ServerSystemDeployed / DeploymentFailed | UC-OPS-002 |
| Deployment Rollback | Operator | BR-OPS-005, 006, 008 | Deployment Run(`ROLLBACK`) 종료 | DeploymentRolledBack / DeploymentFailed | UC-OPS-003 |

### 1.2 계산 / 판정 (상태를 바꾸지 않음 → Business Rule)

| 계산·판정 | Rule |
|---|---|
| Recognition Result 정상성, 합계 계산, 값 출처 | BR-MEAL-005, 006, 007 |
| 식사 일시 기본값, Meal Date 계산 | BR-MEAL-013, 016 |
| Recognition Limit·전체 상한 허용 판정, 사용 수 포함 판정, 하루 경계 | BR-MEAL-027 ~ 030 |
| Direct Entry 제공 조건 | BR-MEAL-025 |
| 날짜별 적용 Goal | BR-USER-003, BR-INTAKE-004 |
| Daily Intake, Macro 입력 없음 집계, 남은 양·초과량, 달성일, 월간 기간, Macro 비율, 식사 시간대, 기록 있는 날 | BR-INTAKE-001 ~ 011 |
| Login Method 제공 종류, 로그인 실패 응답 | BR-AUTH-001, 013 |

### 1.3 조회 (도메인 모델 대상 아님 → 기능 설계)
Meal Record 상세 조회(UC-MEAL-002), 날짜별 Meal Record 목록·Daily Intake 조회(UC-INTAKE-001), Monthly Eating Habit 조회(UC-INTAKE-002), Daily Calorie Goal 조회, 남은 인식 횟수 조회, 배포 상태 확인 결과 보고.

## 2. Event 흐름

```mermaid
sequenceDiagram
    participant ID as BC-01 Identity & Account
    participant UP as BC-02 User Profile
    participant MR as BC-03 Meal Recording
    participant RQ as BC-04 Recognition Quota
    participant IA as BC-05 Intake Analysis
    participant OP as Operator
    ID-)UP: AccountRegistered
    UP->>UP: 기본 Daily Calorie Goal 2,000 kcal
    MR->>RQ: 허용 확인 (BR-MEAL-027, 030)
    MR-)RQ: FoodRecognized / FoodRecognitionFailed
    RQ->>RQ: 사용 수 + 1 (BR-MEAL-028)
    RQ-)MR: RecognitionLimitReached → Direct Entry 제공
    MR-)IA: MealRecordSaved / MealRecordCorrected / MealRecordDeleted
    UP-)IA: DailyCalorieGoalChanged
    ID-)UP: AccountDeletionRequested
    ID-)MR: AccountDeletionRequested
    ID-)RQ: AccountDeletionRequested
    UP-)ID: AccountDataPurged
    MR-)ID: AccountDataPurged
    RQ-)ID: AccountDataPurged
    ID->>ID: Account 제거
    ID-)OP: AccountDeleted (감사 기록)
    MR-)OP: CleanupTaskExhausted
```

## 3. Event 목록

| # | Event | 발행 Context | 관심 대상 | 출처 |
|---|---|---|---|---|
| EV-01 | AccountRegistered | BC-01 | BC-02 | UC-AUTH-001, 002 |
| EV-02 | EmailVerificationRequested | BC-01 | Email 시스템 | UC-AUTH-002 |
| EV-03 | EmailVerified | BC-01 | Mobile App / Web 안내 페이지 | UC-AUTH-002 |
| EV-04 | PasswordResetRequested | BC-01 | Email 시스템 | UC-AUTH-004 |
| EV-05 | PasswordChanged | BC-01 | Login Session 처리 정책 (TBD), 보안 이벤트 기록 | UC-AUTH-004 |
| EV-06 | AccountDeletionRequested | BC-01 | BC-02, BC-03, BC-04, SNS Identity Provider | UC-USER-002 |
| EV-07 | AccountDataPurged | BC-02, BC-03, BC-04 | BC-01 | UC-USER-002 |
| EV-08 | AccountDeleted | BC-01 | 감사 기록 (NFR-AUDIT-002) | UC-USER-002 |
| EV-09 | UnverifiedAccountExpired | BC-01 | 감사 기록 | FR-AUTH-006 (TBD) |
| EV-10 | DailyCalorieGoalChanged | BC-02 | BC-05 | UC-USER-001 |
| EV-11 | FoodRecognized | BC-03 | BC-04 | UC-MEAL-001 |
| EV-12 | FoodRecognitionFailed | BC-03 | BC-04 | UC-MEAL-001 E2 |
| EV-13 | FoodRecognitionUnavailable | BC-03 | Mobile App (Direct Entry 제공), 운영 확인 (NFR-OBS-003) | UC-MEAL-001 E3 |
| EV-14 | RecognitionLimitReached | BC-04 | BC-03, Mobile App | UC-MEAL-001 E5 |
| EV-15 | DailyAICallCapReached | BC-04 | BC-03, Operator | NFR-OPER-003 |
| EV-16 | MealRecordSaved | BC-03 | BC-05 | UC-MEAL-001 |
| EV-17 | MealRecordCorrected | BC-03 | BC-05 | UC-MEAL-003 |
| EV-18 | MealRecordDeleted | BC-03 | BC-05, Meal Photo 정리 | UC-MEAL-004 |
| EV-19 | MealRecordingDraftDiscarded | BC-03 | Meal Photo 정리 | UC-MEAL-001 A6 |
| EV-20 | CleanupTaskExhausted | BC-01, BC-03 | Operator | UC-USER-002 E2 |
| EV-21 | ReleasePackageBuilt | BC-06 | Operator | UC-OPS-001 |
| EV-22 | ReleasePackageVerified | BC-06 | Pub·Stage 배포 | UC-OPS-004 |
| EV-23 | ServerSystemDeployed | BC-06 | 배포 기록 (NFR-AUDIT-001) | UC-OPS-002 |
| EV-24 | DeploymentFailed | BC-06 | Operator (되돌리기 판단) | UC-OPS-002 E |
| EV-25 | DeploymentRolledBack | BC-06 | 배포 기록 | UC-OPS-003 |

---

## 4. Event 상세

### EV-01 AccountRegistered
| 항목 | 내용 |
|---|---|
| 의미 | 새 Account가 등록되었다. |
| 발생 조건 | SNS 첫 로그인 동의 성공 또는 Email Sign Up 성공 (BR-AUTH-003 ~ 008 만족) |
| 포함 정보 | Account ID, Login Method provider, 초기 상태, 등록 시각, 등록 시점 User 시간대 |
| 관심 대상 | BC-02 : 기본 Daily Calorie Goal 2,000 kcal 생성 (BR-USER-002) |
| 출처 | UC-AUTH-001 A1, UC-AUTH-002, FR-AUTH-003, 005 |

### EV-02 EmailVerificationRequested
| 항목 | 내용 |
|---|---|
| 의미 | Email 인증 메일을 보내야 한다. |
| 발생 조건 | Email Sign Up 성공, 재발송 요청이 제한 안 (BR-AUTH-011) |
| 포함 정보 | Account ID, Email Link ID, 만료 시각 (Email 주소는 BC-01에서 조회) |
| 관심 대상 | Email 시스템 (메일 발송). 발송 실패해도 Account는 유지 (FR-AUTH-006) |
| 출처 | UC-AUTH-002, FR-AUTH-006, 007 |

### EV-03 EmailVerified
| 항목 | 내용 |
|---|---|
| 의미 | Email 소유 확인이 끝나 Account가 사용 가능해졌다. |
| 발생 조건 | 유효한 인증 Link 처리 (BR-AUTH-010) |
| 포함 정보 | Account ID, 인증 시각 |
| 관심 대상 | Mobile App·Web 안내 페이지 : Email Login 안내 (자동 로그인 없음, WA-19) |
| 출처 | UC-AUTH-002, FR-AUTH-006, 012 |

### EV-04 PasswordResetRequested
| 항목 | 내용 |
|---|---|
| 의미 | 비밀번호 재설정 메일을 보내야 한다. |
| 발생 조건 | Email Login Account가 있는 Email로 요청, 제한 안 (BR-AUTH-011, 012) |
| 포함 정보 | Account ID, Email Link ID, 만료 시각 |
| 관심 대상 | Email 시스템 |
| 출처 | UC-AUTH-004, FR-AUTH-010 |

### EV-05 PasswordChanged
| 항목 | 내용 |
|---|---|
| 의미 | Email Login 비밀번호가 바뀌었다. |
| 발생 조건 | 유효한 재설정 Link로 새 비밀번호 저장 (BR-AUTH-007, 010, 021) |
| 포함 정보 | Account ID, 변경 시각 |
| 관심 대상 | 기존 Login Session 처리 정책 (무효화 여부 TBD, TASK-00000006), 인증 보안 이벤트 기록 (NFR-AUDIT-003) |
| 출처 | UC-AUTH-004, FR-AUTH-011 |

### EV-06 AccountDeletionRequested
| 항목 | 내용 |
|---|---|
| 의미 | User가 Account Deletion을 최종 확인했다. 각 Context는 이 Account의 데이터를 지워야 한다. |
| 발생 조건 | `ACTIVE` → `DELETING` (BR-USER-004, 006) |
| 포함 정보 | Account ID, 삭제 확정 시각, SNS Login 여부 (연결 해제 대상 판단) |
| 관심 대상 | BC-02 (Goal 삭제), BC-03 (Meal Record·Meal Photo·Draft 삭제), BC-04 (사용 수 삭제), BC-01 (Login Session 무효, SNS 연결 해제 BR-USER-008) |
| 출처 | UC-USER-002, FR-USER-003 ~ 005, WA-13 |

### EV-07 AccountDataPurged
| 항목 | 내용 |
|---|---|
| 의미 | 한 Context가 삭제 대상 Account의 데이터를 모두 지웠다 (실패분은 Cleanup Task로 넘김). |
| 발생 조건 | AccountDeletionRequested 처리 완료 |
| 포함 정보 | Account ID, Context 이름, 남은 Cleanup Task 수 |
| 관심 대상 | BC-01 : 모든 Context 완료 + 남은 Cleanup Task 없음 → Account 제거 (BR-USER-005) |
| 출처 | FR-USER-004, 006, WA-30 |

### EV-08 AccountDeleted
| 항목 | 내용 |
|---|---|
| 의미 | Account가 운영 저장소에서 제거되었다. |
| 발생 조건 | 모든 Context의 AccountDataPurged 수신, 남은 정리 없음 |
| 포함 정보 | Account ID, 삭제 일시 (Account Deletion Record와 같은 값) |
| 관심 대상 | 감사 기록 (NFR-AUDIT-002, 개인 식사 데이터 제외), Backup 복구 후 재삭제 기준 (WA-40) |
| 출처 | UC-USER-002, NFR-AUDIT-002 |

### EV-09 UnverifiedAccountExpired
| 항목 | 내용 |
|---|---|
| 의미 | 정리 기간 동안 인증되지 않은 Account가 제거되었다. |
| 발생 조건 | BR-AUTH-020 (기간 TBD, 결정 전에는 발생하지 않음 — DA-09) |
| 포함 정보 | Account ID, 제거 시각 |
| 관심 대상 | 감사 기록 |
| 출처 | FR-AUTH-006 (TBD → TASK-00000005), OQ-DOMAIN-005 |

### EV-10 DailyCalorieGoalChanged
| 항목 | 내용 |
|---|---|
| 의미 | Daily Calorie Goal이 바뀌었다. |
| 발생 조건 | 변경 또는 기본값 복원 성공 (BR-USER-001 ~ 003). 같은 값 재저장은 발생하지 않는다 |
| 포함 정보 | Account ID, 새 값, 적용 시작 날짜 |
| 관심 대상 | BC-05 : Daily Intake·달성 판정 갱신 (FR-INTAKE-006) |
| 출처 | UC-USER-001, FR-USER-001, 002 |

### EV-11 FoodRecognized
| 항목 | 내용 |
|---|---|
| 의미 | AI 호출로 정상 Recognition Result(또는 재추정 값)를 얻었다. |
| 발생 조건 | AI 응답이 BR-MEAL-005를 만족 (사진 인식, Manual Entry 추정, 종류 변경·추가 재추정) |
| 포함 정보 | Account ID, Draft ID, Entry Method, 요청 시점 User 시간대, Food Item 수 |
| 관심 대상 | BC-04 : 사용 수 + 1 (BR-MEAL-028), 전체 사용 수 + 1 |
| 출처 | UC-MEAL-001, FR-MEAL-005, 009, 011 |

### EV-12 FoodRecognitionFailed
| 항목 | 내용 |
|---|---|
| 의미 | AI가 응답했지만 음식을 찾지 못했거나 응답이 비정상이었다. |
| 발생 조건 | BR-MEAL-005 위반 응답 |
| 포함 정보 | Account ID, Draft ID, 요청 시점 User 시간대 |
| 관심 대상 | BC-04 : 사용 수 + 1 (WA-25). Mobile App : 다시 촬영·Manual Entry 제공 |
| 출처 | UC-MEAL-001 E2, FR-MEAL-007 |

### EV-13 FoodRecognitionUnavailable
| 항목 | 내용 |
|---|---|
| 의미 | AI 서비스 오류·시간 초과로 인식·추정을 하지 못했다. |
| 발생 조건 | 자동 재시도 후에도 실패 (BR-MEAL-031) |
| 포함 정보 | Draft ID, 실패 분류 (오류 / 시간 초과), 발생 시각 |
| 관심 대상 | Mobile App : 재시도·Direct Entry 제공. 운영 : 외부 연동 기록 (NFR-OBS-003). 사용 수 변화 없음 |
| 출처 | UC-MEAL-001 E3, FR-MEAL-008 |

### EV-14 RecognitionLimitReached
| 항목 | 내용 |
|---|---|
| 의미 | User의 오늘 사용 수가 Recognition Limit에 도달했다. |
| 발생 조건 | 사용 수 반영 후 사용 수 = Limit, 또는 한도 거부 (BR-MEAL-027) |
| 포함 정보 | Account ID, 사용 날짜, Limit 값 |
| 관심 대상 | BC-03·Mobile App : 다음 날 00:00 이후 가능 안내, Direct Entry 제공 (BR-MEAL-025) |
| 출처 | UC-MEAL-001 E5, FR-MEAL-012, 020 |

### EV-15 DailyAICallCapReached
| 항목 | 내용 |
|---|---|
| 의미 | 전체 하루 AI 호출 상한에 도달했다. |
| 발생 조건 | 상한 활성, 전체 사용 수 = 상한 (BR-MEAL-030) |
| 포함 정보 | 날짜, 상한 값 |
| 관심 대상 | BC-03 : 모든 User에게 Direct Entry 제공. Operator : AI 사용량 확인 (NFR-OPER-003) |
| 출처 | WA-38, NFR-OPER-003 |

### EV-16 MealRecordSaved
| 항목 | 내용 |
|---|---|
| 의미 | 새 Meal Record가 저장되었다. |
| 발생 조건 | 저장 또는 Direct Entry 저장 성공 (BR-MEAL-012, 014 ~ 018). 중복 저장 요청은 다시 발생하지 않는다 (BR-MEAL-017) |
| 포함 정보 | Account ID, Meal Record ID, Meal Date, Entry Method, 총 Calorie |
| 관심 대상 | BC-05 : 해당 날짜 Daily Intake·해당 월 Monthly Eating Habit 갱신 |
| 출처 | UC-MEAL-001, FR-MEAL-015, 020 |

### EV-17 MealRecordCorrected
| 항목 | 내용 |
|---|---|
| 의미 | Meal Record의 Food Item 또는 식사 일시가 바뀌었다. |
| 발생 조건 | 수정 성공 (BR-MEAL-021, version 증가) |
| 포함 정보 | Account ID, Meal Record ID, 이전 Meal Date, 새 Meal Date, 새 version |
| 관심 대상 | BC-05 : 이전·새 날짜 모두 갱신 (FR-MEAL-013 AC-4) |
| 출처 | UC-MEAL-003, FR-MEAL-018 |

### EV-18 MealRecordDeleted
| 항목 | 내용 |
|---|---|
| 의미 | Meal Record가 삭제되었다. |
| 발생 조건 | 삭제 성공 (이미 삭제된 경우 다시 발생하지 않음, BR-MEAL-022) |
| 포함 정보 | Account ID, Meal Record ID, Meal Date, Meal Photo ID (있으면) |
| 관심 대상 | BC-05 갱신, Meal Photo 삭제·정리 (BR-MEAL-023) |
| 출처 | UC-MEAL-004, FR-MEAL-019 |

### EV-19 MealRecordingDraftDiscarded
| 항목 | 내용 |
|---|---|
| 의미 | 저장하지 않은 식사 기록 진행이 폐기되었다. |
| 발생 조건 | 취소·이탈·App 종료 (BR-MEAL-019) 또는 정리 기준 시간 경과 |
| 포함 정보 | Draft ID, Meal Photo ID (있으면) |
| 관심 대상 | Meal Photo 정리 (`DISCARD_PENDING` → 제거) |
| 출처 | UC-MEAL-001 A6, FR-MEAL-016 |

### EV-20 CleanupTaskExhausted
| 항목 | 내용 |
|---|---|
| 의미 | 정리 작업이 재시도 상한에 도달해 Operator 확인이 필요하다. |
| 발생 조건 | BR-USER-009 (`NEEDS_OPERATOR`) |
| 포함 정보 | Cleanup Task ID, 종류, 대상 식별자, 시도 횟수, 실패 원인 분류 (개인 데이터 제외) |
| 관심 대상 | Operator (NFR-OPER-005) |
| 출처 | UC-USER-002 E2, FR-USER-005, 006 |

### EV-21 ReleasePackageBuilt
| 항목 | 내용 |
|---|---|
| 의미 | 새 Release Package가 만들어졌다. |
| 발생 조건 | BR-OPS-001 만족, 빌드 성공 |
| 포함 정보 | Release 버전, 무결성 값, 생성 시각 |
| 관심 대상 | Operator (위치·버전 보고) |
| 출처 | UC-OPS-001, FR-OPS-001 |

### EV-22 ReleasePackageVerified
| 항목 | 내용 |
|---|---|
| 의미 | Release Package가 Test Host 확인을 통과했다. |
| 발생 조건 | BR-OPS-007 |
| 포함 정보 | Release 버전, 무결성 값, 확인 시각 |
| 관심 대상 | Pub Host·Stage Host 배포 허용 (BR-OPS-003) |
| 출처 | UC-OPS-004, FR-OPS-004, 008 |

### EV-23 ServerSystemDeployed
| 항목 | 내용 |
|---|---|
| 의미 | 대상 Host에 Release Package가 설치되어 정상 기동했다. |
| 발생 조건 | Deployment Run(`DEPLOY`) `SUCCEEDED` |
| 포함 정보 | Host 역할, Release 버전, 이전 버전, 완료 시각 |
| 관심 대상 | 배포 기록 (NFR-AUDIT-001), 되돌리기 대상 기록 (BR-OPS-006) |
| 출처 | UC-OPS-002, FR-OPS-003 |

### EV-24 DeploymentFailed
| 항목 | 내용 |
|---|---|
| 의미 | 배포 또는 되돌리기가 실패했다. |
| 발생 조건 | Container 기동 실패, Health Check 시간 초과 등 |
| 포함 정보 | Host 역할, 실행 종류, Release 버전, 실패 단계 |
| 관심 대상 | Operator : 되돌리기(FR-OPS-006) 또는 장애 대응 (TBD) |
| 출처 | UC-OPS-002, 003 |

### EV-25 DeploymentRolledBack
| 항목 | 내용 |
|---|---|
| 의미 | 대상 Host가 직전 정상 버전으로 되돌아갔다. |
| 발생 조건 | Deployment Run(`ROLLBACK`) `SUCCEEDED` |
| 포함 정보 | Host 역할, 되돌린 버전, 되돌리기 전 버전, 완료 시각 |
| 관심 대상 | 배포 기록 (NFR-AUDIT-001) |
| 출처 | UC-OPS-003, FR-OPS-006 |
