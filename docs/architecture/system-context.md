# 밥심로그 System Context (2단계)

- 작성 : TASK-00000007 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/architecture.md` 7절
- 다이어그램 : [diagrams/01-system-context.mmd](diagrams/01-system-context.mmd)
- Host는 역할 이름(개발 PC, Test Host, Stage Host, Pub Host)으로만 적는다.

## 1. 시스템 경계

밥심로그 시스템 = **S1 App(Mobile App, App Variant S1)** + **Server System(backend)**. 두 Application은 이 프로젝트에서 개발·배포한다 (D-02, WA-15).

```mermaid
flowchart TB
    user([User])
    operator([Operator])
    browser([Browser - Email Link·Web 계정 삭제 요청])
    subgraph system[밥심로그]
        mobile[S1 App]
        backend[Server System]
    end
    ai[[AI Food Recognition Service]]
    idp[[SNS Identity Provider<br/>Google·Apple·Kakao]]
    mail[[Email 시스템]]
    adp[[App Distribution Platform]]
    os[[기기 OS 기능<br/>카메라·사진 선택기·보안 저장소]]

    user -->|촬영·기록·현황 확인| mobile
    user -->|Email Link 열기| browser
    browser -->|HTTPS| backend
    mobile -->|REST / HTTPS| backend
    mobile -->|SNS 로그인 SDK| idp
    mobile -->|Platform API| os
    backend -->|인식 요청 HTTPS| ai
    backend -->|ID Token 검증·연결 해제 HTTPS| idp
    backend -->|SMTP over TLS| mail
    mail -->|인증·재설정 메일| user
    operator -->|SSH / scp 배포·운영| backend
    operator -->|내부 테스트 빌드 업로드| adp
    adp -->|App 설치| mobile
```

## 2. Actor

| Actor | 설명 | 사용하는 Application | 출처 |
|---|---|---|---|
| User | Mobile App에 로그인해 식사를 기록하고 현황을 보는 개인 (만 14세 이상, WA-53) | S1 App, Web 안내 페이지(Browser) | UC-AUTH, UC-USER, UC-MEAL, UC-INTAKE |
| Operator | Server System 빌드·배포·운영, 내부 테스트 App 배포 (1인 개발자 겸임) | 개발 PC의 Script, Host SSH | UC-OPS, WA-06 |

## 3. 외부 시스템·장비·OS 기능

| 외부 요소 | 방향 | 목적 | 주고받는 데이터 | 연동 방식 (개략) | 출처 |
|---|---|---|---|---|---|
| AI Food Recognition Service | Server System → 외부 | Food Recognition, Manual Entry 추정 | 보냄 : 메타데이터 제거한 Meal Photo(JPEG) 또는 음식 이름·양 텍스트, 고정 지시문 / 받음 : 구조화된 Food Item 목록(이름·양·Calorie·Macro) | HTTPS API, Vendor Adapter 뒤 (ADR-010). User 식별 정보 전송 금지 | WA-09, SEC-DATA-005 |
| SNS Identity Provider (Google, Apple, Kakao) | S1 App → IdP (로그인), Server System → IdP (검증 Key 조회, 연결 해제) | SNS Login, Account Deletion 시 연결 해제 | S1 App이 받은 ID Token(+ nonce) → Server가 서명·Audience·만료 검증 / 연결 해제 요청 | 각 SNS Native SDK (App), OIDC JWKS 검증 (Server, ADR-006) | WA-02, WA-27, SEC-AUTHN-003 |
| Email 시스템 (외부 메일 발송 서비스) | Server System → 외부 | Email 인증·비밀번호 재설정 Link 발송 | 수신 Email, 1회용 Link | SMTP Submission(TLS), 발송 Domain SPF·DKIM·DMARC (ADR-012). 제공자 TBD (Q-55) | WA-19, SEC-AUTHN-020 |
| App Distribution Platform (Google Play Console 내부 테스트, TestFlight) | Operator → 외부 | S1 App 내부 테스트 배포 | 서명된 App Build | Console 업로드 (Server System과 무관) | WA-10, UC-OPS-005 |
| 기기 OS 기능 | S1 App → OS | 촬영, 앨범 선택, Login Session 보안 저장, Email Link(App Link / Universal Link) 수신 | 사진, Credential | Flutter Plugin (camera, image_picker, flutter_secure_storage, app_links) | SEC-DEVICE-001, 004, 005 |
| Backup 저장소 (위치 TBD) | Host → 외부 | 암호화 Backup 보관 | 암호화된 Database Dump | 운영 설계(TASK-00000012) | NFR-BACKUP-001, SEC-BACKUP-002 |

## 4. 책임 범위

| 구분 | 내용 | 근거 |
|---|---|---|
| 범위 안 | Account·Login Session, Daily Calorie Goal, Meal Photo 업로드·Food Recognition·Meal Record, Recognition Limit, Daily Intake·Monthly Eating Habit, Account Deletion, Web 안내 페이지·Web 계정 삭제 요청 페이지, Health Check, Release Package 배포·되돌리기 Script | FR-*, WA-26, WA-57 |
| 범위 밖 | 결제·구독 (D-04, OUT-09), Web Client (OUT-01), 관리자 Web (WA-06), Offline 기록·Guest (WA-05), 자체 영양 Database (WA-09), 체중 기록 (WA-11), S2·S3 App (D-02), Mobile App 오류 수집 서비스 (NFR-OBS-006 Could, 미도입), Push 알림 | scope.md, decisions.md |
| 외부 위임 | 사진 속 음식 식별·영양 추정 (AI 제공자), SNS 계정 인증 (IdP), 메일 전달 (메일 발송 서비스), App 배포 (Store) | WA-09, WA-02 |
