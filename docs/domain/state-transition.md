# 밥심로그 상태 전이 (6단계)

- 작성 : TASK-00000005 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/domain.md` 11절
- 이전 단계(Use Case·Scenario)가 이 단계로 넘긴 "상태 이름"을 여기서 확정한다. 한글 이름은 기존 문서 표기(`인증대기`, `사용가능`, `삭제 처리 중`)를 그대로 쓴다.
- 조건 열의 Rule ID는 [business-rules.md](business-rules.md), Event는 [domain-events.md](domain-events.md)를 따른다.

## 0. 상태를 가지는 Entity

| # | Entity | 상태 | 초기 | 종료 |
|---|---|---|---|---|
| 1 | Account | `PENDING_VERIFICATION`, `ACTIVE`, `DELETING` | `PENDING_VERIFICATION`(Email) / `ACTIVE`(SNS) | 제거 |
| 2 | Login Session | `ACTIVE`, `EXPIRED`, `REVOKED` | `ACTIVE` | `REVOKED`, 갱신 불가 `EXPIRED` |
| 3 | Email Link | `ISSUED`, `USED`, `EXPIRED`, `SUPERSEDED` | `ISSUED` | `USED`, `EXPIRED`, `SUPERSEDED` |
| 4 | Meal Recording Draft | `RECOGNIZING`, `RESULT_READY`, `RECOGNITION_FAILED`, `AI_UNAVAILABLE`, `LIMIT_REACHED`, `SAVED`, `DISCARDED` | `RECOGNIZING` / `LIMIT_REACHED` | `SAVED`, `DISCARDED` |
| 5 | Meal Photo | `TEMPORARY`, `ATTACHED`, `DISCARD_PENDING` | `TEMPORARY` | 제거 |
| 6 | Meal Record | `SAVED` | `SAVED` | 제거 (삭제) |
| 7 | Cleanup Task | `PENDING`, `NEEDS_OPERATOR`, `DONE` | `PENDING` | `DONE` |
| 8 | Deployment Run | `IN_PROGRESS`, `SUCCEEDED`, `FAILED`, `CANCELLED` | `IN_PROGRESS` | `SUCCEEDED`, `FAILED`, `CANCELLED` |
| 9 | Release Package | `BUILT`, `VERIFIED` | `BUILT` | (보관 정책 TBD) |

상태가 없는 Entity : Daily Calorie Goal(값과 이력만), Daily Recognition Usage·Daily AI Call Usage(사용 수만 증가), Account Deletion Record·Verification Record(생성 후 불변), Food Item(Meal Record를 따름).

---

## 1. Account

| 상태 | 한글 | 의미 |
|---|---|---|
| `PENDING_VERIFICATION` | 인증대기 | Email Sign Up 직후. Email 인증 전이라 로그인할 수 없다 |
| `ACTIVE` | 사용가능 | 로그인과 모든 기능 사용 가능 |
| `DELETING` | 삭제 처리 중 | Account Deletion 최종 확인 후. 로그인·기능 요청 거부, 데이터 삭제·정리 중 |
| (제거) | - | 운영 저장소에서 사라짐. Account Deletion Record만 남음 |

| 현재 상태 | Command | 조건 | 다음 상태 | Event |
|---|---|---|---|---|
| (없음) | Email Sign Up | BR-AUTH-005 ~ 008 | `PENDING_VERIFICATION` | AccountRegistered, EmailVerificationRequested |
| (없음) | SNS 첫 로그인 동의 | BR-AUTH-001 ~ 004, 008 | `ACTIVE` | AccountRegistered |
| `PENDING_VERIFICATION` | 인증 메일 재발송 | BR-AUTH-011 | `PENDING_VERIFICATION` | EmailVerificationRequested |
| `PENDING_VERIFICATION` | Email 인증 | BR-AUTH-010 | `ACTIVE` | EmailVerified |
| `PENDING_VERIFICATION` | 미인증 정리 | BR-AUTH-020 (기간 TBD, DA-09) | (제거) | UnverifiedAccountExpired |
| `ACTIVE` | 새 비밀번호 설정 | BR-AUTH-007, 010, 021 | `ACTIVE` | PasswordChanged |
| `ACTIVE` | Account Deletion 확정 | BR-USER-004, 006 | `DELETING` | AccountDeletionRequested |
| `DELETING` | Account Deletion 확정 (중복) | BR-USER-006 | `DELETING` (진행 상태 응답) | - |
| `DELETING` | Account 제거 | BR-USER-005 (모든 Context 삭제 완료, 남은 Cleanup Task 없음) | (제거) | AccountDeleted |

허용되지 않는 전이

| 전이 | 오류 코드 |
|---|---|
| `DELETING` → `ACTIVE` / `PENDING_VERIFICATION` (삭제 취소) | `ACCOUNT_DELETION_IN_PROGRESS` (BR-USER-007) |
| `DELETING` 상태의 로그인·기능 요청 | `ACCOUNT_DELETED` (BR-AUTH-019) |
| `PENDING_VERIFICATION` → `DELETING` (로그인할 수 없어 앱 안 삭제 요청 불가) | `EMAIL_NOT_VERIFIED` (BR-AUTH-009) |
| `ACTIVE` → `PENDING_VERIFICATION` | 전이 없음 (Command 없음) |
| (제거) → 모든 상태 | `ACCOUNT_DELETED` (재가입은 새 Account, BR-USER-011) |

```mermaid
stateDiagram-v2
    [*] --> PENDING_VERIFICATION : Email Sign Up
    [*] --> ACTIVE : SNS 첫 로그인 동의
    PENDING_VERIFICATION --> PENDING_VERIFICATION : 인증 메일 재발송
    PENDING_VERIFICATION --> ACTIVE : Email 인증 [BR-AUTH-010]
    PENDING_VERIFICATION --> [*] : 미인증 정리 [기간 TBD]
    ACTIVE --> DELETING : Account Deletion 확정 [BR-USER-004]
    DELETING --> [*] : 모든 데이터 삭제 완료
```

## 2. Login Session

| 상태 | 의미 |
|---|---|
| `ACTIVE` | 요청에 쓸 수 있다 (expiresAt 전) |
| `EXPIRED` | expiresAt이 지났다. renewableUntil 전이면 갱신할 수 있다 |
| `REVOKED` | Logout·Account Deletion 등으로 무효화되었다 |

| 현재 상태 | Command | 조건 | 다음 상태 | Event |
|---|---|---|---|---|
| (없음) | 로그인 성공 | Account `ACTIVE` (BR-AUTH-009, 019) | `ACTIVE` | - |
| `ACTIVE` | 시간 경과 | expiresAt 도달 (BR-AUTH-017) | `EXPIRED` | - |
| `ACTIVE` / `EXPIRED` | 갱신 | renewableUntil 전 (BR-AUTH-017) | `ACTIVE` | - |
| `ACTIVE` / `EXPIRED` | Logout | 그 기기 Login Session (BR-AUTH-018) | `REVOKED` | - |
| `ACTIVE` / `EXPIRED` | Account Deletion 확정 | 같은 Account의 모든 Login Session (FR-USER-004) | `REVOKED` | - |
| `ACTIVE` / `EXPIRED` | 새 비밀번호 설정 | 무효화 정책 TBD (TASK-00000006) | `REVOKED` (정책 확정 시) | - |

허용되지 않는 전이

| 전이 | 오류 코드 |
|---|---|
| `EXPIRED` → `ACTIVE` (renewableUntil 이후 갱신) | `SESSION_EXPIRED` (BR-AUTH-017) |
| `REVOKED` → 모든 상태 (요청·갱신) | `SESSION_REVOKED` (BR-AUTH-018) |

```mermaid
stateDiagram-v2
    [*] --> ACTIVE : 로그인 성공
    ACTIVE --> EXPIRED : expiresAt 도달
    EXPIRED --> ACTIVE : 갱신 [renewableUntil 전]
    ACTIVE --> REVOKED : Logout / Account Deletion
    EXPIRED --> REVOKED : Logout / Account Deletion
    EXPIRED --> [*] : renewableUntil 경과 (재로그인 필요)
    REVOKED --> [*]
```

## 3. Email Link

| 상태 | 의미 |
|---|---|
| `ISSUED` | 발급됨, 사용 가능 |
| `USED` | 인증 또는 새 비밀번호 설정에 사용됨 |
| `EXPIRED` | 기한이 지남 |
| `SUPERSEDED` | 같은 용도의 새 Link 발급으로 무효 (적용 여부 TBD, TASK-00000006) |

| 현재 상태 | Command | 조건 | 다음 상태 | Event |
|---|---|---|---|---|
| (없음) | 인증 메일 발송·재발송 / 재설정 요청 | BR-AUTH-011, 012 | `ISSUED` | EmailVerificationRequested / PasswordResetRequested |
| `ISSUED` | Email 인증 / 새 비밀번호 설정 | BR-AUTH-010 | `USED` | EmailVerified / PasswordChanged |
| `ISSUED` | 시간 경과 | expiresAt 도달 | `EXPIRED` | - |
| `ISSUED` | 같은 용도 새 Link 발급 | 정책 TBD | `SUPERSEDED` | - |

허용되지 않는 전이 : `USED` / `EXPIRED` / `SUPERSEDED` → `USED` (`EMAIL_LINK_INVALID`, BR-AUTH-010)

```mermaid
stateDiagram-v2
    [*] --> ISSUED : 발급
    ISSUED --> USED : 인증 / 비밀번호 설정 [BR-AUTH-010]
    ISSUED --> EXPIRED : 기한 경과
    ISSUED --> SUPERSEDED : 새 Link 발급 [정책 TBD]
    USED --> [*]
    EXPIRED --> [*]
    SUPERSEDED --> [*]
```

## 4. Meal Recording Draft (식사 기록 진행)

Use Case 상태도(UC-MEAL-001의 촬영됨 → 인식중 → 결과확인 / 인식실패 → 저장됨)를 Direct Entry(FR-MEAL-020)와 한도 도달(FR-MEAL-012)까지 포함해 확정한다.

| 상태 | 한글 | 의미 |
|---|---|---|
| `RECOGNIZING` | 인식 중 | Meal Photo 또는 Manual Entry 텍스트로 AI 인식·추정 중 |
| `RESULT_READY` | 결과 확인 | Recognition Result가 있고 수정·저장할 수 있다 |
| `RECOGNITION_FAILED` | 인식 실패 | AI가 음식을 찾지 못함 (사용 수 포함) |
| `AI_UNAVAILABLE` | AI 장애 | AI 오류·시간 초과 (사용 수 제외) |
| `LIMIT_REACHED` | 한도 도달 | Recognition Limit 또는 전체 상한에 도달해 AI를 호출할 수 없다 |
| `SAVED` | 저장됨 | Meal Record 1건이 만들어짐 (종료) |
| `DISCARDED` | 폐기 | 취소·이탈·App 종료 (종료) |

Direct Entry 입력은 별도 상태를 두지 않는다. `AI_UNAVAILABLE`·`LIMIT_REACHED`에서 "Direct Entry 저장" Command로 바로 `SAVED`가 된다. 한도 도달 상태로 기록을 시작한 경우(사진 없이 Direct Entry 시작 포함) Draft는 `LIMIT_REACHED`에서 시작한다.

| 현재 상태 | Command | 조건 | 다음 상태 | Event |
|---|---|---|---|---|
| (없음) | Meal Photo 확정 / Manual Entry 요청 | BR-MEAL-001 ~ 004, 008, 009, 027, 030 (한도 안) | `RECOGNIZING` | - |
| (없음) | Meal Photo 확정 / Manual Entry 요청 / Direct Entry 시작 | 한도 도달 (BR-MEAL-027, 030) | `LIMIT_REACHED` | RecognitionLimitReached / DailyAICallCapReached |
| `RECOGNIZING` | AI 응답 수신 | BR-MEAL-005 만족 | `RESULT_READY` | FoodRecognized |
| `RECOGNIZING` | AI 응답 수신 | BR-MEAL-005 위반 (음식 없음·비정상) | `RECOGNITION_FAILED` | FoodRecognitionFailed |
| `RECOGNIZING` | AI 호출 실패 | BR-MEAL-031 (오류·시간 초과) | `AI_UNAVAILABLE` | FoodRecognitionUnavailable |
| `RECOGNITION_FAILED` | 다시 촬영 | 한도 안 | `RECOGNIZING` (Meal Photo 교체, BR-MEAL-004) | - |
| `RECOGNITION_FAILED` | Manual Entry 요청 (사진 유지) | 한도 안 | `RECOGNIZING` | - |
| `RECOGNITION_FAILED` | 다시 촬영 / Manual Entry 요청 | 한도 도달 | `LIMIT_REACHED` | RecognitionLimitReached |
| `AI_UNAVAILABLE` | 재시도 | 한도 안 | `RECOGNIZING` | - |
| `AI_UNAVAILABLE` / `LIMIT_REACHED` | Direct Entry 저장 | BR-MEAL-008, 010 ~ 012, 014, 015, 025, 026 | `SAVED` (Entry Method `DIRECT_ENTRY`, 사진 흐름이면 Meal Photo 함께) | MealRecordSaved |
| `RESULT_READY` | Food Item 수정·추가·제외 | BR-MEAL-008, 009, 012, 024, 027 | `RESULT_READY` (실패 시 이전 값 유지) | FoodRecognized (AI 재추정 시) |
| `RESULT_READY` | 식사 일시 변경 | BR-MEAL-014, 015 | `RESULT_READY` | - |
| `RESULT_READY` | 저장 | BR-MEAL-012, 014 ~ 018 | `SAVED` | MealRecordSaved |
| `SAVED` | 저장 (중복 요청) | BR-MEAL-017 | `SAVED` (기존 Meal Record 응답) | - |
| `RECOGNIZING` / `RESULT_READY` / `RECOGNITION_FAILED` / `AI_UNAVAILABLE` / `LIMIT_REACHED` | 취소·이탈·App 종료 | BR-MEAL-019 | `DISCARDED` | MealRecordingDraftDiscarded |

허용되지 않는 전이

| 전이 | 오류 코드 |
|---|---|
| `RECOGNIZING` / `RECOGNITION_FAILED` → `SAVED` (Recognition Result 없이 일반 저장) | `RECOGNITION_RESULT_REQUIRED` |
| `RESULT_READY` / `RECOGNIZING` / `RECOGNITION_FAILED` → Direct Entry 저장 (제공 조건 밖) | `DIRECT_ENTRY_NOT_AVAILABLE` (BR-MEAL-025, Server 강제 여부 OQ-DOMAIN-008) |
| `LIMIT_REACHED` → `RECOGNIZING` (같은 하루 안 AI 재시도) | `RECOGNITION_LIMIT_EXCEEDED` / `AI_DAILY_CAP_REACHED` |
| `SAVED` → `RESULT_READY` (저장 후 진행 수정) | `MEAL_RECORD_ALREADY_SAVED` (이후 수정은 Meal Record 수정, 6절) |
| `DISCARDED` → 모든 상태 | `DRAFT_DISCARDED` (BR-MEAL-019) |

```mermaid
stateDiagram-v2
    [*] --> RECOGNIZING : Meal Photo 확정 / Manual Entry [한도 안]
    [*] --> LIMIT_REACHED : 기록 시작 [한도 도달]
    RECOGNIZING --> RESULT_READY : 정상 결과 [BR-MEAL-005]
    RECOGNIZING --> RECOGNITION_FAILED : 음식 없음·비정상
    RECOGNIZING --> AI_UNAVAILABLE : AI 오류·시간 초과
    RECOGNITION_FAILED --> RECOGNIZING : 다시 촬영 / Manual Entry
    RECOGNITION_FAILED --> LIMIT_REACHED : 재요청 [한도 도달]
    AI_UNAVAILABLE --> RECOGNIZING : 재시도
    AI_UNAVAILABLE --> SAVED : Direct Entry 저장
    LIMIT_REACHED --> SAVED : Direct Entry 저장
    RESULT_READY --> RESULT_READY : Food Item 수정·재계산
    RESULT_READY --> SAVED : 저장
    RECOGNIZING --> DISCARDED : 취소·이탈
    RESULT_READY --> DISCARDED : 취소·이탈
    RECOGNITION_FAILED --> DISCARDED : 취소·이탈
    AI_UNAVAILABLE --> DISCARDED : 취소·이탈
    LIMIT_REACHED --> DISCARDED : 취소·이탈
    SAVED --> [*]
    DISCARDED --> [*]
```

## 5. Meal Photo

| 상태 | 의미 |
|---|---|
| `TEMPORARY` | 업로드되어 식사 기록 진행에서 쓰는 중. 아직 Meal Record가 아니다 |
| `ATTACHED` | Meal Record에 연결됨 |
| `DISCARD_PENDING` | 정리 대상 (폐기된 진행, 다시 촬영으로 교체됨, 삭제된 Meal Record, 삭제 실패) |
| (제거) | 운영 저장소에서 사라짐 |

| 현재 상태 | Command | 조건 | 다음 상태 | Event |
|---|---|---|---|---|
| (없음) | Meal Photo 등록 | BR-MEAL-001 ~ 003 | `TEMPORARY` | - |
| `TEMPORARY` | Meal Record 저장 / Direct Entry 저장 | BR-MEAL-018 | `ATTACHED` | MealRecordSaved |
| `TEMPORARY` | Draft 폐기 / 다시 촬영 / 정리 기준 시간 경과 | BR-MEAL-004, 019 | `DISCARD_PENDING` | MealRecordingDraftDiscarded |
| `ATTACHED` | Meal Record 삭제 / Account Deletion | BR-MEAL-023, BR-USER-005 | (제거) 또는 실패 시 `DISCARD_PENDING` | MealRecordDeleted |
| `DISCARD_PENDING` | 정리 | Cleanup Task 성공 | (제거) | - |

허용되지 않는 전이

| 전이 | 오류 코드 |
|---|---|
| `ATTACHED` → `TEMPORARY` / 다른 Meal Record에 연결 | `MEAL_PHOTO_IMMUTABLE` (BR-MEAL-018, 020) |
| `DISCARD_PENDING` → `ATTACHED` | `MEAL_PHOTO_UNAVAILABLE` (BR-MEAL-018) |

```mermaid
stateDiagram-v2
    [*] --> TEMPORARY : 등록 [BR-MEAL-001~003]
    TEMPORARY --> ATTACHED : 저장
    TEMPORARY --> DISCARD_PENDING : 폐기 / 다시 촬영 / 기준 시간 경과
    ATTACHED --> [*] : Meal Record 삭제 (성공)
    ATTACHED --> DISCARD_PENDING : 삭제 실패
    DISCARD_PENDING --> [*] : 정리 성공
```

## 6. Meal Record

Meal Record는 저장 후 하나의 상태(`SAVED`)만 가지며 수정마다 version이 1 오른다. 삭제는 복구할 수 없는 제거이다 (WA-20).

| 현재 상태 | Command | 조건 | 다음 상태 | Event |
|---|---|---|---|---|
| (없음) | 저장 / Direct Entry 저장 | 4절 | `SAVED` (version 1) | MealRecordSaved |
| `SAVED` | 수정 (Food Item·식사 일시) | BR-MEAL-008, 009, 012, 014, 015, 020, 021, 024 | `SAVED` (version + 1) | MealRecordCorrected |
| `SAVED` | 삭제 | BR-MEAL-022, 023 (User 확인) | (제거) | MealRecordDeleted |
| `SAVED` | Account Deletion | BR-USER-005 | (제거) | AccountDataPurged |
| (제거) | 삭제 (중복) | BR-MEAL-022 | (제거, 성공 응답) | - |

허용되지 않는 전이

| 전이 | 오류 코드 |
|---|---|
| `SAVED` 수정, 기준 version ≠ 현재 version | `MEAL_RECORD_CONFLICT` (BR-MEAL-021) |
| (제거) → 조회·수정 | `MEAL_RECORD_NOT_FOUND` (BR-MEAL-022) |
| `SAVED` Meal Photo 교체 | `MEAL_PHOTO_IMMUTABLE` (BR-MEAL-020) |

```mermaid
stateDiagram-v2
    [*] --> SAVED : 저장 (version 1)
    SAVED --> SAVED : 수정 [version 일치] / version + 1
    SAVED --> [*] : 삭제 / Account Deletion
```

## 7. Cleanup Task (정리 작업)

| 현재 상태 | Command | 조건 | 다음 상태 | Event |
|---|---|---|---|---|
| (없음) | 삭제 실패 기록 / 임시 Meal Photo 폐기 | BR-USER-008, 009, BR-MEAL-019, 023 | `PENDING` | - |
| `PENDING` | 재시도 성공 | - | `DONE` | - |
| `PENDING` | 재시도 실패 | 시도 횟수 < 상한 (TBD) | `PENDING` (attemptCount + 1) | - |
| `PENDING` | 재시도 실패 | 시도 횟수 = 상한 (BR-USER-009) | `NEEDS_OPERATOR` | CleanupTaskExhausted |
| `NEEDS_OPERATOR` | Operator 처리 완료 | Operator 확인 | `DONE` | - |

허용되지 않는 전이 : `DONE` → 모든 상태 (같은 대상의 새 실패는 새 Cleanup Task로 기록). Operator 전용 처리라 User 오류 코드는 없다.

```mermaid
stateDiagram-v2
    [*] --> PENDING : 삭제 실패 기록
    PENDING --> PENDING : 재시도 실패 [상한 미만]
    PENDING --> DONE : 재시도 성공
    PENDING --> NEEDS_OPERATOR : 재시도 상한 도달
    NEEDS_OPERATOR --> DONE : Operator 처리
    DONE --> [*]
```

## 8. Deployment Run (배포 실행)

| 현재 상태 | Command | 조건 | 다음 상태 | Event |
|---|---|---|---|---|
| (없음) | 배포 시작 | BR-OPS-002 ~ 005 | `IN_PROGRESS` | - |
| (없음) | 되돌리기 시작 | BR-OPS-005, 006, 008 | `IN_PROGRESS` | - |
| `IN_PROGRESS` | 기동·Health Check 성공 | - | `SUCCEEDED` | ServerSystemDeployed / DeploymentRolledBack |
| `IN_PROGRESS` | 기동 실패·Health Check 시간 초과 | - | `FAILED` | DeploymentFailed |
| `IN_PROGRESS` | Operator가 확인 지점에서 중단 | Container 변경 전 | `CANCELLED` | - |

허용되지 않는 전이 : `SUCCEEDED` / `FAILED` / `CANCELLED` → 모든 상태 (`DEPLOYMENT_ALREADY_ENDED`). 같은 Host의 두 번째 `IN_PROGRESS` 생성 (`DEPLOYMENT_IN_PROGRESS`, BR-OPS-005).

```mermaid
stateDiagram-v2
    [*] --> IN_PROGRESS : 배포 / 되돌리기 시작
    IN_PROGRESS --> SUCCEEDED : Health Check 통과
    IN_PROGRESS --> FAILED : 기동 실패 / 시간 초과
    IN_PROGRESS --> CANCELLED : Operator 중단
    SUCCEEDED --> [*]
    FAILED --> [*]
    CANCELLED --> [*]
```

## 9. Release Package

| 현재 상태 | Command | 조건 | 다음 상태 | Event |
|---|---|---|---|---|
| (없음) | Release Package 생성 | BR-OPS-001 | `BUILT` | ReleasePackageBuilt |
| `BUILT` | Test Host 확인 통과 | BR-OPS-007 | `VERIFIED` | ReleasePackageVerified |
| `VERIFIED` | Test Host 재확인 | - | `VERIFIED` | - |

허용되지 않는 전이 : `VERIFIED` → `BUILT` (전이 없음). `BUILT` 패키지의 Pub·Stage 설치 (`VERIFICATION_RECORD_REQUIRED`, BR-OPS-003).

```mermaid
stateDiagram-v2
    [*] --> BUILT : 생성 [버전 유일]
    BUILT --> VERIFIED : Test Host 확인 통과
```
