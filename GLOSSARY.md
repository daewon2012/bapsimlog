EBR : Enterprise Business Rule
ABR : Application Business Rule
IA : Interface Adapters
FD : Frameworks & Drivers

---

# 밥심로그 공식 용어 (TASK-00000000 추가, 2026-12-12 서비스 이름 갱신)

> 이후 모든 문서(Requirements, Use Cases, Scenarios, Feature, API, Screen, Architecture, Test)는 아래 공식 용어를 우선 사용한다.

## 밥심로그 (BapsimLog)
Definition:
식사 사진으로 Calorie를 관리하는 본 서비스의 공식 이름 (사용자 결정 D-01).

Aliases:
SnapCalorie (프로젝트 폴더 이름), SnapCaroie (Require.md 표기)

Not Meaning:
SnapCalorie는 다른 회사(Perception Labs, Inc.)의 상용 앱 이름이므로 서비스 이름으로 쓰지 않는다.

Usage Rule:
모든 공식 문서에서는 밥심로그를 사용하고, 영문·코드 식별자에는 BapsimLog / bapsimlog를 사용한다.

## User (사용자)
Definition:
Mobile App에 로그인하여 음식 사진을 등록하고 자신의 식사 기록과 Calorie 현황을 확인하는 개인.

Aliases:
회원, 고객, Member

Not Meaning:
Operator, Administrator가 아니다. Client Application(앱 자체)을 의미하지 않는다.

Related Terms:
- Account
- Meal Record

## Operator (운영자)
Definition:
Server System을 빌드·배포하고 Host를 운영하는 사람. 현재 1인 개발자가 겸한다.

Not Meaning:
관리자 Web의 Administrator(미확정 개념)를 의미하지 않는다.

Related Terms:
- Test Host
- Stage Host
- Pub Host

## Account (계정)
Definition:
User를 식별하는 밥심로그 내부 계정. 하나 이상의 Login Method와 연결된다.

Related Terms:
- SNS Login
- Email Login

## SNS Login
Definition:
외부 SNS Identity Provider의 계정 인증으로 Account에 로그인하는 방식. 대상 SNS는 TBD.

Aliases:
소셜 로그인

Related Terms:
- SNS Identity Provider
- Account

## Email Login
Definition:
Email 주소를 식별자로 사용하여 Account에 로그인하는 방식. 세부 인증 방식은 TBD.

Related Terms:
- Account

## SNS Identity Provider
Definition:
SNS Login의 인증을 수행하는 외부 시스템.

Related Terms:
- SNS Login

## Meal (식사)
Definition:
User가 한 번에 먹는 음식의 단위. 하나의 Meal에는 하나 이상의 Food Item이 포함될 수 있다.

Not Meaning:
Meal Record(저장된 기록)와 구분한다.

Related Terms:
- Meal Record
- Food Item

## Meal Photo (음식 사진)
Definition:
User가 Meal을 기록하기 위해 촬영·등록한 사진.

Aliases:
식사 사진, Food Photo

Usage Rule:
모든 공식 문서에서는 Meal Photo를 사용한다.

Related Terms:
- Food Recognition
- Meal Record

## Food Recognition (음식 인식)
Definition:
AI가 Meal Photo에서 Food Item과 양을 식별하고 Calorie를 추정하는 처리.

Aliases:
AI 인식, 사진 인식, AI 분석

Related Terms:
- AI Food Recognition Service
- Recognition Result

## AI Food Recognition Service (AI 음식 인식 서비스)
Definition:
Food Recognition을 수행하는 외부 AI 시스템. 제공자·방식은 TBD.

Related Terms:
- Food Recognition

## Recognition Result (인식 결과)
Definition:
Food Recognition이 반환한 Food Item 목록, 추정 양, Calorie 값.

Related Terms:
- Food Item
- Meal Record

## Food Item (음식 항목)
Definition:
Meal을 구성하는 개별 음식 하나와 그 추정 양·Calorie.

Related Terms:
- Meal
- Calorie

## Calorie (칼로리)
Definition:
음식 섭취 에너지 양. 단위는 kcal를 사용한다.

Aliases:
Caroie (Require.md 표기, 오타), 열량

## Meal Record (식사 기록)
Definition:
하나의 Meal에 대해 저장된 기록. Meal Photo, 식사 일시, Recognition Result, 총 Calorie를 포함한다.

Aliases:
식단 기록, 식사 로그

Usage Rule:
모든 공식 문서에서는 Meal Record를 사용한다.

Related Terms:
- Meal
- Daily Intake

## Daily Intake (하루 섭취량)
Definition:
User의 하루(날짜 기준) Meal Record Calorie 합계. Require.md의 "하루의 식사량"을 의미한다.

Related Terms:
- Meal Record
- Monthly Eating Habit

## Monthly Eating Habit (한 달 식생활 습관)
Definition:
User가 한 달 동안의 Meal Record와 Daily Intake를 모아 확인하는 식생활 경향. 포함 내용은 TBD(Q-07).

Aliases:
월간 리포트, 식생활 습관

Related Terms:
- Daily Intake

## App Style
Definition:
기존 앱 분석 결과로 도출한 UI·UX Concept. 하나의 App에는 하나의 App Style만 일관되게 적용한다.

Not Meaning:
사용자가 App 안에서 전환하는 Theme(예: Dark Mode)를 의미하지 않는다.

Related Terms:
- App Variant

## App Variant (Style별 App)
Definition:
하나의 App Style을 적용해 별도로 배포하는 Mobile App. App Style이 2개 이상이면 App Variant도 2개 이상이 된다.

Notes:
S1 Camera-first Minimal, S2 Dashboard·Analytics, S3 Coach·Gamified 3종을 각각 별도 App으로 만든다. 본 프로젝트는 S1 App만 개발한다 (D-02).

Related Terms:
- App Style
- Mobile App

## Mobile App
Definition:
User가 사용하는 Android·iOS Client Application.

Aliases:
앱, Client Application

Not Meaning:
User(사람)를 의미하지 않는다. Client라는 단어를 단독으로 쓰지 않는다.

## Server System
Definition:
Mobile App의 요청을 처리하고 Account, Meal Record를 저장하며 AI Food Recognition Service와 연동하는 서버 측 시스템. Docker로 실행한다.

Aliases:
Backend, 서버

## Test Host / Stage Host / Pub Host
Definition:
Server System을 배포하는 대상 서버의 역할 이름. Test Host는 배포 테스트, Stage Host는 장기 안정성 테스트, Pub Host는 운영(Production) 서버이다.

Notes:
문서에는 실제 주소·계정 대신 역할 이름만 사용한다.

Related Terms:
- Operator

## Macro (주요 영양소)
Definition:
탄수화물·단백질·지방 3대 영양소. 단위는 g. Recognition Result와 Meal Record에 Calorie와 함께 표시한다 (D-03).

Related Terms:
- Recognition Result
- Daily Intake

## Daily Calorie Goal (하루 목표 Calorie)
Definition:
User가 설정하는 하루 섭취 Calorie 목표값. 기본값 2,000 kcal (작업 가정 WA-11).

Related Terms:
- Daily Intake

## Manual Entry (텍스트 대체 입력)
Definition:
사진 인식에 실패했거나 User가 원할 때 음식 이름·양을 텍스트로 입력하고, AI가 Calorie·Macro를 추정하는 입력 방식 (작업 가정 WA-08).

Related Terms:
- Food Recognition
- Recognition Result

---

# Use Case 정의에서 추가한 용어 (TASK-00000002, 2026-12-12)

## Login Session (로그인 상태)
Definition:
SNS Login 또는 Email Login 성공 후 Server System이 발급하여, User가 다시 로그인하지 않고 기능을 사용할 수 있게 하는 인증 상태. 발급·갱신·만료 방식은 보안 정책(TASK-00000006)에서 정의한다.

Aliases:
로그인 세션, Session

Related Terms:
- Account
- SNS Login
- Email Login

## Recognition Limit (하루 인식 횟수 제한)
Definition:
User별로 하루에 요청할 수 있는 Food Recognition 횟수의 상한. 기본 30회, 설정값 (작업 가정 WA-14).

Related Terms:
- Food Recognition
- AI Food Recognition Service

## Account Deletion (계정 삭제)
Definition:
User가 앱 안에서 Account와 자신의 Meal Record·Meal Photo·Daily Calorie Goal을 삭제하는 처리 (작업 가정 WA-13).

Not Meaning:
Logout(로그인 상태 종료)과 다르다. Account Deletion 후에는 데이터를 복구할 수 없다.

Related Terms:
- Account
- Meal Record

## Release Package (릴리즈 패키지)
Definition:
Operator가 개발 PC에서 Release마다 한 번 만드는 Server System 배포 묶음(Docker 이미지, 배포 구성 파일, 무결성 확인 값). Test Host·Pub Host·Stage Host에 같은 패키지를 설치한다.

Aliases:
배포 패키지

Related Terms:
- Operator
- Test Host / Stage Host / Pub Host

## App Distribution Platform
Definition:
Mobile App 빌드를 테스터·사용자에게 배포하는 외부 Platform. 1차 범위에서는 Google Play Console 내부 테스트 트랙과 TestFlight를 사용한다 (작업 가정 WA-10).

Aliases:
App Store, 앱 스토어

Related Terms:
- Mobile App
- App Variant

---

# Scenario 정의에서 추가한 용어 (TASK-00000003, 2026-12-12)

## 식사 기록 진행 (Meal Recording Draft)
Definition:
Meal Photo 확정 또는 Manual Entry 시작부터 Meal Record 저장 전까지의 작업 상태. Recognition Result 확인·수정이 이 상태에서 이루어지며, 저장되기 전에는 Meal Record가 아니다.

Not Meaning:
Offline 임시 저장(제공하지 않음, WA-05)을 의미하지 않는다. App 종료 후 복원 여부는 TBD (Q-23).

Related Terms:
- Meal Record
- Recognition Result
- Manual Entry

---

# 요구사항 정의에서 추가한 용어 (TASK-00000004, 2026-12-12)

## Web 안내 페이지 (Email Link Landing Page)
Definition:
S1 App이 설치되지 않은 기기에서 Email 인증·비밀번호 재설정 Link를 열었을 때 Server System이 제공하는 최소 페이지. App 설치 안내, Email 인증 결과 표시, 새 비밀번호 입력만 제공한다 (작업 가정 WA-26, FR-AUTH-012).

Not Meaning:
Web Client(OUT-01)가 아니다. 식사 기록·현황 조회 기능을 제공하지 않는다.

Related Terms:
- Email Login
- Account

## Test Host 확인 기록 (Verification Record)
Definition:
Release Package를 Test Host에 설치한 뒤 Service Health Verification의 모든 항목이 통과했음을 남긴 기록. Pub Host·Stage Host에 같은 Release Package를 설치할 수 있는 조건이다 (FR-OPS-004, NFR-AUDIT-001).

Related Terms:
- Release Package
- Test Host / Stage Host / Pub Host

## Direct Entry (직접 입력)
Definition:
Recognition Limit에 도달했거나 AI Food Recognition Service 장애일 때, User가 AI 없이 음식 이름·Calorie(필수)·Macro(선택)를 직접 입력해 Meal Record를 저장하는 방식. Recognition Limit에 포함되지 않는다 (작업 가정 WA-39, FR-MEAL-020).

Not Meaning:
Manual Entry가 아니다. Manual Entry는 텍스트를 AI가 추정하지만 Direct Entry는 AI를 호출하지 않으며 값은 추정값이 아닌 User 입력값이다.

Related Terms:
- Manual Entry
- Recognition Limit
- Meal Record

---

# 도메인 분석에서 추가한 용어 (TASK-00000005, 2026-12-12)

> 상세 정의·규칙은 `docs/domain/`을 따른다. Context마다 의미가 다른 용어는 Context를 함께 적었다 (`docs/domain/bounded-contexts.md` 4절).

## Login Method (로그인 방식)
Definition:
Account에 로그인하는 방식(Google / Apple / Kakao / Email)과 그 방식에서의 외부 식별자. Account마다 정확히 1개이다 (작업 가정 WA-23, BR-AUTH-004).

Aliases:
로그인 수단

Related Terms:
- Account
- SNS Login
- Email Login

## Account 상태 (Account Status)
Definition:
Account의 사용 가능 여부. `PENDING_VERIFICATION`(인증대기 : Email 인증 전), `ACTIVE`(사용가능), `DELETING`(삭제 처리 중 : Account Deletion 확정 후 정리 중) 세 가지다. 삭제가 끝난 Account는 상태로 남지 않고 제거된다.

Usage Rule:
문서에서는 영문 코드와 한글 이름(인증대기 / 사용가능 / 삭제 처리 중)을 함께 쓸 수 있다.

Related Terms:
- Account
- Account Deletion

## Consent (동의 기록)
Definition:
Account 생성 시 User가 동의한 문서(서비스 이용약관, 개인정보 처리 방침 — 외부 AI 전송 포함)의 종류·버전과 동의 시각.

Related Terms:
- Account

## Email Link (Email 인증·재설정 Link)
Definition:
Email 인증 또는 비밀번호 재설정을 위해 Email로 보내는 1회용 Link. 상태는 `ISSUED`, `USED`, `EXPIRED`, `SUPERSEDED`이다. 유효 기간은 보안 정책(TASK-00000006)에서 정한다.

Related Terms:
- Email Login
- Web 안내 페이지 (Email Link Landing Page)

## Account Deletion Record (삭제 기록)
Definition:
Account Deletion 후 남기는 유일한 기록. Account ID와 삭제 일시만 담으며, Backup 복구 후 삭제된 Account를 다시 지우는 기준이 된다 (작업 가정 WA-40).

Not Meaning:
감사 Log 전체나 삭제된 데이터의 사본이 아니다.

Related Terms:
- Account Deletion

## Cleanup Task (정리 작업)
Definition:
삭제·정리에 실패한 대상(Meal Photo 파일, SNS 연결 해제, Account Deletion 남은 데이터)을 Server System이 재시도하도록 남긴 작업. 재시도 상한에 도달하면 Operator 확인 대상이 된다 (작업 가정 WA-30).

Aliases:
정리 대상

Related Terms:
- Account Deletion
- Meal Photo
- Operator

## Goal Change (목표 변경 이력)
Definition:
Daily Calorie Goal 값과 그 값을 적용하기 시작한 날짜의 기록. 과거 날짜 판정에 그 날짜에 적용 중이던 목표를 쓰기 위해 보관한다 (도메인 가정 DA-01, 사용자 확인 대기).

Related Terms:
- Daily Calorie Goal
- Goal Achievement Day

## Entry Method (기록 방식)
Definition:
Meal Record를 어떤 방식으로 기록했는지 나타내는 값. `PHOTO_RECOGNITION`(사진 인식), `MANUAL_ENTRY`(텍스트 + AI 추정), `DIRECT_ENTRY`(AI 없는 직접 입력). Meal Photo 유무와는 별개다.

Related Terms:
- Food Recognition
- Manual Entry
- Direct Entry

## Value Source (값 출처)
Definition:
Food Item 값이 AI 추정(`AI_ESTIMATED`)인지 User 직접 입력(`USER_ENTERED`)인지 나타내는 값. 추정값 표시 여부를 정한다 (FR-MEAL-006, FR-MEAL-020).

Related Terms:
- Food Item
- Direct Entry

## Food Item Value (결과 항목 값)
Definition:
저장 전 Recognition Result 안에 있는 Food Item 한 개의 값(이름·양·Calorie·Macro·값 출처). 저장하면 Meal Record의 Food Item이 된다.

Not Meaning:
저장된 Meal Record의 Food Item(따로 수정되는 항목)과 구분한다.

Related Terms:
- Recognition Result
- Food Item

## Food Item (Context별 의미)
Notes:
Meal Recording Context에서 저장 전 값은 Food Item Value(값 객체)로, 저장된 Meal Record 안의 항목은 Food Item(따로 수정·제외되는 항목)으로 부른다. 기존 Food Item 정의를 바꾸지 않는다.

Related Terms:
- Food Item Value
- Meal Record

## 식사 일시 (Meal DateTime)
Definition:
식사한 시각. UTC 시각과 기록(또는 변경) 당시 User 기기 시간대를 함께 가진다 (작업 가정 WA-22).

Related Terms:
- Meal Date
- User Time Zone

## User Time Zone (사용자 시간대)
Definition:
User 기기의 지역 시간대 (기본 Asia/Seoul). 하루 경계와 현지 시각 계산에 쓴다.

Related Terms:
- 식사 일시 (Meal DateTime)
- Meal Date

## Meal Date (식사 날짜)
Definition:
Meal Record가 속하는 집계 날짜. 식사 일시를 그 Meal Record에 저장된 시간대로 본 현지 날짜이다 (도메인 가정 DA-02, 사용자 확인 대기).

Related Terms:
- Daily Intake
- 식사 일시 (Meal DateTime)

## 하루 (Day, Context별 의미)
Definition:
- Recognition Quota Context : 요청 시점 User 기기 시간대의 오늘 00:00 ~ 24:00. Recognition Limit 사용 수가 다시 시작하는 단위.
- Intake Analysis Context : Meal Record의 Meal Date.

Related Terms:
- Recognition Limit
- Daily Intake

## Daily Recognition Usage (하루 인식 사용 수)
Definition:
User별·날짜별로 AI Food Recognition Service를 실제 호출해 사용 수에 포함된 횟수. Recognition Limit을 넘지 않는다.

Related Terms:
- Recognition Limit

## Daily AI Call Cap (전체 하루 AI 호출 상한)
Definition:
모든 User의 AI 호출 합계에 대한 하루 상한 설정값. 기본 비활성이며, 도달하면 Recognition Limit 도달과 같이 처리한다 (작업 가정 WA-38).

Related Terms:
- Recognition Limit
- Direct Entry

## Goal Achievement Day (목표 달성일)
Definition:
Meal Record가 1건 이상이고 Daily Intake 총 Calorie가 그 날짜에 적용되는 Daily Calorie Goal 이하인 날. Meal Record가 없는 날은 판정하지 않는다 (작업 가정 WA-32).

Related Terms:
- Daily Calorie Goal
- Monthly Eating Habit

## Macro Ratio (Macro 비율)
Definition:
탄수화물·단백질·지방의 Calorie 비중 (4 / 4 / 9 kcal/g 환산, 작업 가정 WA-37).

Related Terms:
- Macro
- Monthly Eating Habit

## Meal Time Slot (식사 시간대)
Definition:
식사 일시의 현지 시각으로 정한 구간. 아침 05:00 ~ 10:00, 점심 10:00 ~ 15:00, 저녁 15:00 ~ 21:00, 야식 21:00 ~ 05:00. 경계 시각은 뒤 구간이다 (작업 가정 WA-37, AS-09).

Not Meaning:
User가 입력하는 식사 구분(아침·점심 선택)이 아니다. 식사 구분은 입력받지 않는다.

Related Terms:
- Monthly Eating Habit

## Deployment Run (배포 실행)
Definition:
Operator가 한 Host에 대해 실행한 배포 또는 되돌리기 1회와 그 결과(`IN_PROGRESS` / `SUCCEEDED` / `FAILED` / `CANCELLED`). 같은 Host에는 동시에 1개만 진행된다.

Related Terms:
- Release Package
- Test Host 확인 기록 (Verification Record)

---

# 보안 정책 용어 (TASK-00000006 추가, 2026-12-12)

## 재인증 (Re-authentication)
Definition:
로그인 상태의 User에게 되돌릴 수 없는 작업(Account Deletion) 직전에 다시 본인 확인을 받는 것. Email Login은 비밀번호 재입력, SNS Login은 같은 SNS 계정으로 다시 인증한다. 결과는 짧은 시간 1회만 유효하다 (SEC-AUTHN-014).

Not Meaning:
Login Session 만료 후의 일반 로그인이 아니다.

Related Terms:
- Account Deletion
- Login Session

## 사용 Credential / 갱신 Credential (Login Session 구성 값)
Definition:
Login Session을 이루는 두 값. 사용 Credential은 기능 요청에 붙이는 짧은 수명의 값이고, 갱신 Credential은 사용 Credential을 다시 받는 1회용 값이다. 갱신할 때마다 새 값으로 바뀌며 이미 쓴 갱신 Credential이 다시 오면 그 Login Session을 무효로 한다 (SEC-SESS-001 ~ 003). 구체 형식(Token 종류)은 Architecture에서 정한다.

Aliases:
Access Token / Refresh Token (구현 용어)

Related Terms:
- Login Session

## 인증 전 허용 요청
Definition:
Login Session 없이 처리하는 요청의 닫힌 목록 (로그인, 가입, 재발송, 재설정, Email Link 처리, Health Check 공개 부분, 약관·처리 방침 열람, 최소 App 버전 확인). 목록에 없는 요청은 모두 인증이 필요하다 (SEC-AUTHN-001).

Related Terms:
- Login Session
- Web 안내 페이지 (Email Link Landing Page)

## Audit 기록 (보안 감사 기록)
Definition:
누가 언제 어떤 보안상 중요한 행동을 했는지 남기는 기록 (로그인 성공·실패, Login Session 무효화, Account Deletion, 다른 Account 접근 거부, Operator 운영 작업 등). 오류 진단용 Application Log와 분리하며 1년 보관한다 (SEC-AUDIT-001 ~ 007).

Not Meaning:
Application Log(오류·동작 기록)가 아니다. Meal Record 변경 이력이 아니다.

Related Terms:
- Account Deletion Record (삭제 기록)
- Operator

## 처리위탁 (개인정보 처리 위탁)
Definition:
밥심로그 업무를 대신 처리하도록 외부 서비스(AI Food Recognition Service, Email 시스템, Hosting 제공자)에 개인정보를 맡기는 것. 수탁자는 받은 데이터를 자기 목적(모델 학습 등)으로 쓰지 않아야 하며, 수탁자와 위탁 업무를 개인정보 처리 방침에 공개한다 (SEC-PRIV-004).

Not Meaning:
제3자 제공(받는 쪽이 자기 목적으로 쓰는 것)이 아니다.

Related Terms:
- AI Food Recognition Service
- Consent (동의 기록)

---

# Architecture 설계에서 추가한 용어 (TASK-00000007, 2026-12-12)

> 상세는 `docs/architecture/`를 따른다.

## backend / mobile (Application 이름)
Definition:
Architecture 문서·코드·다이어그램에서 쓰는 Application 이름. backend = Server System의 구현 Application(Container `api`·`worker`), mobile = S1 App의 구현 Application(Flutter).

Not Meaning:
backend는 Database나 진입점(edge)을 포함하지 않는다.

Related Terms:
- Server System
- Mobile App

## edge / api / worker / db (Container 이름)
Definition:
Server System을 이루는 Docker Compose 서비스 이름. edge = HTTPS 진입점(Caddy), api = backend 요청 처리, worker = backend 배경 처리, db = Postgres.

Related Terms:
- Server System
- Release Package

## Recognition 예약 (Recognition Reservation)
Definition:
AI Food Recognition Service 호출 전에 Recognition Limit 1회를 잡아 두는 기록. 호출 결과에 따라 사용 수로 확정하거나 반환한다. 만료된 예약은 자동 반환된다 (ADR-009).

Not Meaning:
Daily Recognition Usage(확정된 사용 수)가 아니다.

Related Terms:
- Recognition Limit
- Daily Recognition Usage

## Background Job (배경 작업)
Definition:
요청과 분리해 worker가 처리하는 작업의 Database 기록 (Domain Event 후속 처리, 파일 정리 등). 같은 Transaction으로 기록되어 재시작 후에도 남는다 (ADR-013).

Not Meaning:
Cleanup Task(재시도 상한 후 Operator 확인이 필요한 정리 대상)와 같지 않다. Background Job이 상한에 도달하면 Cleanup Task로 남는다.

Related Terms:
- Cleanup Task

## SNS 가입 Ticket (SNS Registration Ticket)
Definition:
처음 쓰는 SNS 계정으로 로그인했을 때 Server가 발급하는 짧은 유효 기간(10분)·1회용 값. 약관 동의 화면 뒤 이 값으로 Account 등록을 완료한다 (AS-FEAT-004, docs/features/ebr/identity.md EBR-IDENTITY-011).

Not Meaning:
Login Session Credential이 아니다. 이 값으로는 어떤 API도 이용할 수 없고 Account 등록에만 쓴다.

Related Terms:
- SNS Login
- Login Session
- Consent

## 보안 통제 (Security Control, CTRL)
Definition:
보안 정책(SEC)을 실제로 구현하는 장치·규칙 하나. `CTRL-{영역}-{NNN}` ID, 구현 위치(Application·계층), 근거 정책·위협, 검증 방법을 가진다 (docs/architecture/security/security-controls.md, TASK-00000009 추가).

Aliases:
통제, Control

Not Meaning:
보안 정책(SEC-*)이 아니다. 정책은 "무엇을 지켜야 하는지", 통제는 "어디서 어떻게 지키는지"다.

Related Terms:
- 보안 위협 (THR)
- Security Test Catalog (TEST-SEC)

## Correction Preview (수정 재추정 결과)
Definition:
저장된 Meal Record 수정에서 AI 재추정이 필요한 변경이 있을 때, 저장을 누른 시점에 AI를 한 번 호출해 만든 결과. 확인 화면에 보여 주고 User가 확정하면 그 값 그대로 Meal Record에 반영한다. 유효 10분, 1회 사용 (WA-63, EBR-MEAL-009).

Not Meaning:
Meal Recording Draft(새 식사 기록 진행)가 아니다. 저장된 Meal Record를 바꾸지 않는다.

Related Terms:
- Meal Record
- Recognition Limit

## Release Gate (릴리즈 관문 테스트)
Definition:
Release Package를 만들기 전에 통과해야 하는 테스트 Suite. 본 프로젝트는 `test:full`(integration + e2e, 보안 테스트 포함)이다 (docs/test/suites.md, CTRL-SUPPLY-007).

Not Meaning:
배포 후 Test Host에서 하는 확인(`test:deployed`, Verification Record)이 아니다.

Related Terms:
- Regression Test (회귀 테스트)
- Verification Record

## 런타임 Fake AI Gateway (Fake Food Recognition Gateway)
Definition:
`AI_PROVIDER=fake`로 선택하는 backend의 AI Food Recognition Adapter. 실제 AI를 호출하지 않고 입력에 따라 항상 같은 Recognition Result를 돌려준다. sandbox 자동 테스트와 Stage 부하에 쓰며 Pub에서는 선택할 수 없다 (ADR-010, docs/test/test-environment.md 5절).

Not Meaning:
ABR 단위 테스트에서 쓰는 테스트 Fake(`src/tests/fakes/`)가 아니다.

Related Terms:
- AI Food Recognition Service
- Recognition Result
