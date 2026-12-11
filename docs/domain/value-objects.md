# 밥심로그 Value Objects

- 작성 : TASK-00000005 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/domain.md` 8.2, 12.3절
- Value Object는 값이 같으면 같고, 바꿀 때는 새 값으로 교체한다. 생명주기는 소유 Entity를 따른다 (소유자와 함께 생성·교체·삭제). 계산 결과 Value Object(BC-05)는 저장 대상이 아니라 Meal Record와 Daily Calorie Goal에서 매번 계산한다.
- 구성 값의 종류는 비즈니스 수준으로만 적는다.

## 목록

| # | Value Object | Context | 사용처 |
|---|---|---|---|
| V-01 | Login Method | BC-01 | Account |
| V-02 | Email Address | BC-01 | Account (Email Credential) |
| V-03 | Password Credential | BC-01 | Account (Email Credential) |
| V-04 | Consent | BC-01 | Account |
| V-05 | Calorie Goal Value | BC-02 | Daily Calorie Goal, Goal Change |
| V-06 | Goal Change | BC-02 | Daily Calorie Goal |
| V-07 | Calorie | Shared Kernel | Nutrition |
| V-08 | Macro | Shared Kernel | Nutrition |
| V-09 | Nutrition | Shared Kernel | Food Item, Food Item Value, Recognition Result, Meal Record, Daily Intake |
| V-10 | Food Name | BC-03 | Food Item, Food Item Value |
| V-11 | Food Quantity | BC-03 | Food Item, Food Item Value |
| V-12 | Value Source | BC-03 | Food Item, Food Item Value |
| V-13 | Entry Method | BC-03 | Meal Recording Draft, Meal Record |
| V-14 | Food Item Value | BC-03 | Recognition Result |
| V-15 | Recognition Result | BC-03 | Meal Recording Draft |
| V-16 | Meal DateTime | BC-03 | Meal Recording Draft, Meal Record |
| V-17 | User Time Zone | Shared Kernel | Meal DateTime, Daily Recognition Usage, Goal Change |
| V-18 | Meal Date | BC-03 / BC-05 | Meal Record, Daily Intake |
| V-19 | Photo Attributes | BC-03 | Meal Photo |
| V-20 | Recognition Limit | BC-04 | Daily Recognition Usage 판정 |
| V-21 | Daily AI Call Cap | BC-04 | Daily AI Call Usage 판정 |
| V-22 | Daily Intake | BC-05 | (계산 결과) |
| V-23 | Goal Comparison | BC-05 | Daily Intake |
| V-24 | Year Month | BC-05 | Monthly Eating Habit |
| V-25 | Monthly Eating Habit | BC-05 | (계산 결과) |
| V-26 | Macro Ratio | BC-05 | Monthly Eating Habit |
| V-27 | Meal Time Slot | BC-05 | Monthly Eating Habit |
| V-28 | Release Version | BC-06 | Release Package, Verification Record, Deployment Run |
| V-29 | Integrity Value | BC-06 | Release Package, Verification Record |
| V-30 | Host Role | BC-06 | Verification Record, Deployment Run |
| V-31 | App Version | 공통 | 모든 요청 (BR-COM-001) |

---

## V-01 Login Method

| 항목 | 내용 |
|---|---|
| 의미 | Account에 로그인하는 방식과 그 방식에서의 외부 식별자 |
| 구성 값 | provider (코드 : `GOOGLE` / `APPLE` / `KAKAO` / `EMAIL`), providerSubject (문자열 : SNS 계정 식별자, Email이면 Email Address) |
| 규칙 | BR-AUTH-001 (OS별 제공 종류), BR-AUTH-003 (Login Method 하나에 Account 하나), BR-AUTH-004 (Account당 1개) |
| 행위 | 같은 Login Method인지 비교 (provider와 providerSubject가 모두 같으면 같음) |
| 사용처 | Account.loginMethod |
| 생명주기 | Account 등록 시 생성, 변경 없음, Account와 함께 삭제 |

## V-02 Email Address

| 항목 | 내용 |
|---|---|
| 의미 | Email Login 식별자이자 인증·재설정 메일 수신 주소 |
| 구성 값 | 문자열 |
| 규칙 | BR-AUTH-006 (형식), BR-AUTH-005 (Email Login Account 사이 유일) |
| 행위 | 같은 Email인지 비교 (대소문자 처리 TBD, TASK-00000006) |
| 사용처 | Account.emailCredential, Login Method(EMAIL) |
| 생명주기 | Email Sign Up 시 생성, 변경 기능 없음, Account와 함께 삭제 |

## V-03 Password Credential

| 항목 | 내용 |
|---|---|
| 의미 | Email Login 비밀번호를 되돌릴 수 없는 형태로 보관한 값 |
| 구성 값 | 비가역 변환 값 (방식은 TASK-00000006) |
| 규칙 | BR-AUTH-007 (비밀번호 규칙), BR-AUTH-021 (새 비밀번호 설정 시 교체), NFR-SEC-004 |
| 행위 | 입력한 비밀번호가 맞는지 확인 |
| 사용처 | Account.emailCredential |
| 생명주기 | 가입 시 생성, 비밀번호 재설정 시 새 값으로 교체, Account와 함께 삭제 |

## V-04 Consent

| 항목 | 내용 |
|---|---|
| 의미 | User가 동의한 문서와 동의 시각 (동의 증빙) |
| 구성 값 | documentType (코드 : `TERMS_OF_SERVICE` / `PRIVACY_POLICY`, 세부 항목 TBD), documentVersion (문자열), agreedAt (시각, UTC) |
| 규칙 | BR-AUTH-008 (필수 동의 후 Account 생성), AS-04 |
| 행위 | 필수 동의가 모두 있는지 판정 |
| 사용처 | Account.consents |
| 생명주기 | Account 등록 시 생성, 문서 개정 시 재동의 정책 TBD (TASK-00000006), Account와 함께 삭제 |

## V-05 Calorie Goal Value

| 항목 | 내용 |
|---|---|
| 의미 | 하루 목표 Calorie 값 |
| 구성 값 | value (정수, kcal) |
| 규칙 | BR-USER-001 (1,000 ~ 5,000 정수), BR-USER-002 (기본 2,000) |
| 행위 | 섭취량과 비교 (BR-INTAKE-003, 005) |
| 사용처 | Daily Calorie Goal.currentValue, Goal Change |
| 생명주기 | 변경 시 새 값으로 교체 |

## V-06 Goal Change

| 항목 | 내용 |
|---|---|
| 의미 | 어느 날짜부터 어떤 목표 값을 적용하는지 나타내는 이력 한 줄 |
| 구성 값 | value (Calorie Goal Value), effectiveFrom (날짜 : 변경 시점 User 시간대의 날짜), changedAt (시각, UTC) |
| 규칙 | BR-USER-003 (적용 날짜, 같은 날 여러 번 바꾸면 마지막 값) |
| 행위 | 날짜 D에 적용되는 값 찾기 : effectiveFrom ≤ D인 것 중 가장 늦은 것, 없으면 첫 이력 |
| 사용처 | Daily Calorie Goal.changeHistory |
| 생명주기 | Goal 변경 시 추가(같은 날이면 교체), Account Deletion 시 삭제 |

## V-07 Calorie

| 항목 | 내용 |
|---|---|
| 의미 | 섭취 에너지 양 |
| 구성 값 | value (소수 허용, kcal) |
| 규칙 | BR-MEAL-010 (0 이상, 상한 TBD) |
| 행위 | 더하기 (BR-MEAL-006, BR-INTAKE-001) |
| 사용처 | Nutrition |
| 생명주기 | 소유자를 따른다 |

## V-08 Macro

| 항목 | 내용 |
|---|---|
| 의미 | 탄수화물·단백질·지방 양 (D-03) |
| 구성 값 | carbohydrate, protein, fat (각각 소수 허용, g, 또는 "입력 없음") |
| 규칙 | BR-MEAL-011 (0 이상, Direct Entry에서 선택), BR-MEAL-005 (AI 추정은 세 값 필수) |
| 행위 | 더하기 — "입력 없음" 처리 (BR-INTAKE-002), Calorie 환산 (BR-INTAKE-007 : 4 / 4 / 9 kcal/g) |
| 사용처 | Nutrition |
| 생명주기 | 소유자를 따른다 |

## V-09 Nutrition

| 항목 | 내용 |
|---|---|
| 의미 | Calorie와 Macro를 묶은 영양 값 |
| 구성 값 | calorie (Calorie), macro (Macro), macroPartiallyMissing (참/거짓 : 합계에 "입력 없음"이 섞였는지) |
| 규칙 | BR-MEAL-006 (합계), BR-INTAKE-002 (입력 없음 집계), NFR-INTEG-004 (kcal, g) |
| 행위 | 두 Nutrition 더하기 |
| 사용처 | Food Item, Food Item Value, Recognition Result 합계, Meal Record.total, Daily Intake |
| 생명주기 | 소유자를 따른다 |

## V-10 Food Name

| 항목 | 내용 |
|---|---|
| 의미 | 음식 이름 (종류) |
| 구성 값 | 문자열 |
| 규칙 | BR-MEAL-008 (공백 제외 1 ~ 200자) |
| 행위 | 변경 시 재계산 필요 판정 (BR-MEAL-024) |
| 사용처 | Food Item.name, Food Item Value.name, Manual Entry 입력 |
| 생명주기 | 소유자를 따른다 |

## V-11 Food Quantity

| 항목 | 내용 |
|---|---|
| 의미 | 음식 양 |
| 구성 값 | value (소수 허용, g) |
| 규칙 | BR-MEAL-009 (0 초과 5,000 이하) |
| 행위 | 변경 시 재계산 (BR-MEAL-024) |
| 사용처 | Food Item.quantity (Direct Entry는 없음, DA-05), Food Item Value.quantity, Manual Entry 입력 |
| 생명주기 | 소유자를 따른다 |

## V-12 Value Source

| 항목 | 내용 |
|---|---|
| 의미 | Food Item 값의 출처 |
| 구성 값 | 코드 : `AI_ESTIMATED`(AI 추정) / `USER_ENTERED`(직접 입력) |
| 규칙 | BR-MEAL-007 |
| 행위 | 추정값 표시 여부 판정 |
| 사용처 | Food Item, Food Item Value |
| 생명주기 | 재계산 시 `AI_ESTIMATED`로 교체 |

## V-13 Entry Method

| 항목 | 내용 |
|---|---|
| 의미 | 식사를 어떤 방식으로 기록했는지 |
| 구성 값 | 코드 : `PHOTO_RECOGNITION`(사진 인식) / `MANUAL_ENTRY`(텍스트 + AI 추정) / `DIRECT_ENTRY`(AI 없는 직접 입력) |
| 규칙 | BR-MEAL-025, 026 (Direct Entry 조건·AI 미호출) |
| 행위 | AI 호출·사용 수 포함 여부 판정 (BR-MEAL-028) |
| 사용처 | Meal Recording Draft, Meal Record |
| 생명주기 | Draft에서 전환 가능 (사진 인식 → Manual Entry / Direct Entry), Meal Record 저장 후 변경 없음 |

Meal Photo 유무는 Entry Method와 별개다. 예 : 인식 실패 후 Manual Entry = `MANUAL_ENTRY` + Meal Photo 있음 (FR-MEAL-011).

## V-14 Food Item Value

| 항목 | 내용 |
|---|---|
| 의미 | 저장 전 Recognition Result 안의 Food Item 한 개 값 |
| 구성 값 | name (Food Name), quantity (Food Quantity), nutrition (Nutrition), valueSource (Value Source) |
| 규칙 | BR-MEAL-005 (정상성), BR-MEAL-008, 009 |
| 행위 | 저장 시 Meal Record의 Food Item(Entity)이 된다 |
| 사용처 | Recognition Result |
| 생명주기 | 수정·재계산 시 새 Recognition Result로 교체 |

## V-15 Recognition Result

| 항목 | 내용 |
|---|---|
| 의미 | Food Recognition(또는 Manual Entry 추정)이 만든 저장 전 결과 |
| 구성 값 | foodItems (Food Item Value 목록, 1개 이상), total (Nutrition, Server 계산), recognizedAt (시각) |
| 규칙 | BR-MEAL-005, 006, 012 |
| 행위 | Food Item 수정·추가·제외 → 새 Recognition Result (BR-MEAL-024), 합계 계산 |
| 사용처 | Meal Recording Draft.recognitionResult |
| 생명주기 | Draft와 함께 생성, 저장 시 Meal Record로 옮겨지고 Draft 종료 후 사라짐 (WA-24) |

## V-16 Meal DateTime

| 항목 | 내용 |
|---|---|
| 의미 | 식사한 일시 |
| 구성 값 | instant (시각, UTC), timeZone (User Time Zone) |
| 규칙 | BR-MEAL-013 (기본값), 014 (허용 범위), 015 (UTC + 시간대) |
| 행위 | Meal Date 계산 (BR-MEAL-016), 현지 시각 계산 (BR-INTAKE-008) |
| 사용처 | Meal Recording Draft, Meal Record |
| 생명주기 | 변경 시 그 시점 시간대로 새 값 교체 |

## V-17 User Time Zone

| 항목 | 내용 |
|---|---|
| 의미 | User 기기의 시간대 |
| 구성 값 | 지역 시간대 이름 (문자열, 예 : Asia/Seoul) |
| 규칙 | 기본값 Asia/Seoul (WA-22), BR-MEAL-015 |
| 행위 | UTC 시각 → 현지 날짜·시각 변환 |
| 사용처 | Meal DateTime, Daily Recognition Usage (요청 시점), Goal Change (변경 날짜), 진행 중인 달 판단 (BR-INTAKE-006) |
| 생명주기 | 요청마다 기기에서 전달되는 값 |

## V-18 Meal Date

| 항목 | 내용 |
|---|---|
| 의미 | Meal Record가 속한 집계 날짜 |
| 구성 값 | 날짜 |
| 규칙 | BR-MEAL-016 (저장된 시간대 기준 현지 날짜, DA-02) |
| 행위 | 같은 날짜 Meal Record 모으기 (BR-INTAKE-001), 월 소속 판단 (BR-INTAKE-006) |
| 사용처 | Meal Record.mealDate, Daily Intake |
| 생명주기 | 식사 일시가 바뀌면 다시 계산 |

## V-19 Photo Attributes

| 항목 | 내용 |
|---|---|
| 의미 | Meal Photo 파일의 형식·크기와 촬영 정보 |
| 구성 값 | format (코드 : `JPEG`), size (정수, byte), capturedAt (시각, 촬영 일시 메타데이터, 없을 수 있음) |
| 규칙 | BR-MEAL-001 ~ 003. 위치 메타데이터 처리는 TBD (NFR-PRIV-004) |
| 행위 | 식사 일시 기본값 제공 (BR-MEAL-013) |
| 사용처 | Meal Photo.attributes |
| 생명주기 | Meal Photo와 같음 |

## V-20 Recognition Limit

| 항목 | 내용 |
|---|---|
| 의미 | User별 하루 AI 호출 허용 횟수 |
| 구성 값 | value (정수, 회) |
| 규칙 | BR-MEAL-027 (기본 30, 설정값, Volatile) |
| 행위 | 사용 수와 비교해 허용 여부 판정 |
| 사용처 | Daily Recognition Usage |
| 생명주기 | 운영 설정값 (NFR-OPER-002) |

## V-21 Daily AI Call Cap

| 항목 | 내용 |
|---|---|
| 의미 | 전체 User 합산 하루 AI 호출 상한 |
| 구성 값 | enabled (참/거짓, 기본 거짓), value (정수, 회) |
| 규칙 | BR-MEAL-030 (WA-38) |
| 행위 | 전체 사용 수와 비교해 허용 여부 판정 |
| 사용처 | Daily AI Call Usage |
| 생명주기 | 운영 설정값 (NFR-OPER-003) |

## V-22 Daily Intake

| 항목 | 내용 |
|---|---|
| 의미 | User의 하루 섭취 현황 (계산 결과) |
| 구성 값 | mealDate (Meal Date), total (Nutrition), recordCount (정수), goalComparison (Goal Comparison) |
| 규칙 | BR-INTAKE-001, 002, 003, 004, 009, 011 |
| 행위 | Goal 대비 판정, 달성일 판정 (BR-INTAKE-005) |
| 사용처 | 홈·날짜별 현황, Monthly Eating Habit |
| 생명주기 | 조회 시 계산 (저장 여부는 Architecture) |

## V-23 Goal Comparison

| 항목 | 내용 |
|---|---|
| 의미 | 그 날짜 Goal 대비 남은 양 또는 초과량 |
| 구성 값 | appliedGoal (Calorie Goal Value), remaining (kcal, I ≤ G일 때), excess (kcal, I > G일 때) |
| 규칙 | BR-INTAKE-003, 004 |
| 행위 | - |
| 사용처 | Daily Intake |
| 생명주기 | 계산 결과 |

## V-24 Year Month

| 항목 | 내용 |
|---|---|
| 의미 | 월간 집계 대상 달 |
| 구성 값 | year (정수), month (정수 1 ~ 12) |
| 규칙 | BR-INTAKE-006 (1일 ~ 말일, 진행 중인 달은 오늘까지) |
| 행위 | 집계 날짜 범위 계산 |
| 사용처 | Monthly Eating Habit |
| 생명주기 | 조회 요청 값 |

## V-25 Monthly Eating Habit

| 항목 | 내용 |
|---|---|
| 의미 | 한 달 식생활 습관 (계산 결과, WA-07) |
| 구성 값 | yearMonth (Year Month), dailyTrend (날짜별 총 Calorie 목록), achievementDays (정수), recordedDays (정수), macroTotal (Nutrition), macroRatio (Macro Ratio), recordedDates (날짜 목록), timeSlotDistribution (Meal Time Slot별 Meal Record 수·총 Calorie) |
| 규칙 | BR-INTAKE-005 ~ 011 |
| 행위 | - |
| 사용처 | 월간 화면 |
| 생명주기 | 조회 시 계산 |

## V-26 Macro Ratio

| 항목 | 내용 |
|---|---|
| 의미 | 탄수화물·단백질·지방의 Calorie 비중 |
| 구성 값 | carbohydratePercent, proteinPercent, fatPercent (소수, %) 또는 "없음" |
| 규칙 | BR-INTAKE-007 (4 / 4 / 9 kcal/g, 합 0이면 없음) |
| 행위 | - |
| 사용처 | Monthly Eating Habit |
| 생명주기 | 계산 결과 |

## V-27 Meal Time Slot

| 항목 | 내용 |
|---|---|
| 의미 | 식사 일시 현지 시각으로 정한 식사 시간대 |
| 구성 값 | 코드 : `BREAKFAST`(아침) / `LUNCH`(점심) / `DINNER`(저녁) / `LATE_NIGHT`(야식) |
| 규칙 | BR-INTAKE-008 (05 / 10 / 15 / 21시 경계, 경계는 뒤 구간) |
| 행위 | 식사 일시 → 시간대 판정 |
| 사용처 | Monthly Eating Habit.timeSlotDistribution |
| 생명주기 | 계산 결과 |

## V-28 Release Version

| 항목 | 내용 |
|---|---|
| 의미 | Server System Release 버전 |
| 구성 값 | 문자열 (형식은 배포 설계) |
| 규칙 | BR-OPS-001 (유일, 재사용 금지), BR-OPS-004 |
| 행위 | 같은 버전 비교 |
| 사용처 | Release Package, Verification Record, Deployment Run |
| 생명주기 | Release Package 생성 시 |

## V-29 Integrity Value

| 항목 | 내용 |
|---|---|
| 의미 | Release Package가 바뀌지 않았음을 확인하는 값 |
| 구성 값 | 문자열 (방식은 배포 설계) |
| 규칙 | BR-OPS-002, BR-OPS-003 |
| 행위 | 일치 비교 |
| 사용처 | Release Package, Verification Record |
| 생명주기 | Release Package 생성 시 |

## V-30 Host Role

| 항목 | 내용 |
|---|---|
| 의미 | 배포 대상 Host 역할 |
| 구성 값 | 코드 : `TEST` / `STAGE` / `PUB` (실제 주소·계정은 포함하지 않는다) |
| 규칙 | BR-OPS-003 (`PUB`·`STAGE`는 확인 기록 필요), BR-OPS-007 (확인 기록은 `TEST`만) |
| 행위 | - |
| 사용처 | Verification Record, Deployment Run |
| 생명주기 | 고정 코드 |

## V-31 App Version

| 항목 | 내용 |
|---|---|
| 의미 | 요청을 보낸 Mobile App 빌드 버전 (App Variant 구분 포함 가능, WA-15) |
| 구성 값 | 문자열 (형식은 배포 설계) |
| 규칙 | BR-COM-001 (최소 지원 App 버전 이상) |
| 행위 | 최소 지원 버전과 크기 비교 |
| 사용처 | 모든 요청 |
| 생명주기 | 요청마다 전달 |
