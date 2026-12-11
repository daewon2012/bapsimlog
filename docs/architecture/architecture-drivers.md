# 밥심로그 Architecture Drivers (1단계)

- 작성 : TASK-00000007 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/architecture.md` 6절
- 기준 우선순위 : 사용자 결정(D-xx) > `PLAN/Require.md`(SRC-xx) > 작업 가정(WA-xx) ([decisions.md](../../PLAN/reference/decisions.md))
- 범위 : S1 App(Android·iOS) + Server System (D-02, WA-15). 결제 제외 (D-04).

---

## 1. 핵심 기능 Driver

구조에 큰 영향을 주는 기능만 고른다. Core Subdomain은 SD-01 식사 기록, SD-02 섭취 분석이다 ([subdomains.md](../domain/subdomains.md)).

| ID | 기능 Driver | 구조에 주는 영향 | 출처 |
|---|---|---|---|
| FD-01 | Meal Photo 촬영·업로드 → 외부 AI로 Food Recognition → Recognition Result 확인·수정 → Meal Record 저장 | 외부 AI 호출(수 초 ~ 15초)을 요청 경로에 둔다 → 비동기 I/O Server, 호출 시간 한도·재시도, AI Adapter(ACL) 필요. 업로드 파일 저장소 필요 | UC-MEAL-001, FR-MEAL-001 ~ 017, SRC-04, WA-09 |
| FD-02 | Meal Record 저장 시 Meal Photo 연결과 원자성, 저장 중복 방지 | Draft·Meal Photo·Meal Record가 같은 Database Transaction에 들어가야 한다 → 단일 Database, 단일 배포 단위 | BR-MEAL-017, 018, NFR-REL-001, 004, OQ-DOMAIN-010 |
| FD-03 | User별 하루 Recognition Limit·전체 하루 AI 호출 상한 (비용 통제) | 여러 기기 동시 요청에서도 사용 수가 한도를 넘지 않는 원자적 판정 → Database 수준 조건부 갱신 | BR-MEAL-027 ~ 030, SEC-AUTHZ-008, WA-14, WA-38 |
| FD-04 | Daily Intake·Monthly Eating Habit 조회 (항상 Meal Record 합과 일치) | 저장된 집계를 두지 않고 조회 시 계산 → Cache·집계 Table 불필요, Index 설계 중요 | UC-INTAKE-001, 002, NFR-INTEG-001, WA-07 |
| FD-05 | SNS(Google·Apple·Kakao)·Email 로그인, Login Session 발급·갱신·즉시 무효화 | 자체 인증 Module, 외부 IdP 검증 Adapter, Server 측 Session 저장 | UC-AUTH-001 ~ 005, 010, SEC-AUTHN-*, SEC-SESS-*, WA-02, WA-27 |
| FD-06 | Email Link 처리용 Web 안내 페이지, Web 계정 삭제 요청 페이지 | Server System이 최소 HTML 페이지를 제공 (Web Client 아님) | FR-AUTH-012, WA-26, WA-41, WA-57 |
| FD-07 | Account Deletion과 실패한 정리의 재시도 (Cleanup Task), 임시 Meal Photo 정리 | 요청과 분리된 배경 처리, 재시작 후에도 유지되는 작업 기록 | UC-USER-002, NFR-REL-006, WA-30, SEC-FILE-004 |
| FD-08 | Release Package 빌드·Host 배포·되돌리기·확인 (1인 Operator) | Server System 전체가 Docker Compose 1회 기동으로 뜨는 구성, 모든 Image를 패키지에 포함 | UC-OPS-001 ~ 004, TC-03, TC-04, TC-06 |
| FD-09 | Flutter 단일 Code Base로 Android·iOS 동등 기능 | Mobile App은 1개 Application, Platform 차이는 WA-27(Apple 로그인)만 | UC-OPS-005, NFR-COMP-001, 004 |

Offline 기록·비로그인 사용은 제공하지 않으므로(WA-05) Mobile 로컬 Database와 동기화 구조는 Driver가 아니다.

---

## 2. 품질 속성 (Quality Attribute)

우선순위 : High = 구조 결정을 좌우하며 위반 시 출시 불가, Medium = 구조에 반영하되 측정으로 확인, Low = 운영 중 개선.

| ID | 품질 속성 | 시나리오 | 측정 기준 | 우선순위 | 출처 |
|---|---|---|---|---|---|
| QA-001 | 성능 | User가 Meal Photo 사용을 확정(또는 Manual Entry 입력)하면 | Server 측 P95 ≤ 15초 안에 Recognition Result 또는 실패 안내. 최대 대기 30초 후 실패 응답 (무한 대기 없음) | High | NFR-PERF-001, WA-33 |
| QA-002 | 성능 | 동시 사용 50명 조건에서 User가 홈·월간 화면을 열거나 Meal Record를 저장·수정·삭제하면 | Server 측 P95 ≤ 1초 (Meal Photo 전송 시간 제외) | Medium | NFR-PERF-002, NFR-SCALE-001, WA-33, WA-34 |
| QA-003 | 보안 | Login Session 없이, 또는 다른 Account의 ID로 데이터를 요청하면 | 거부 100%, 다른 Account 데이터 노출 0건, 대상 존재 여부 비노출 | High | NFR-SEC-001, 002, SEC-AUTHZ-001 ~ 003 |
| QA-004 | 보안 | Account Deletion 확정·Logout·비밀번호 재설정 직후 기존 사용 Credential로 요청하면 | 즉시(다음 요청부터) 거부 | High | SEC-SESS-004, 007, FR-USER-004 |
| QA-005 | 보안 | 저장소·Release Package·S1 App 패키지·Log를 검사하면 | Secret 0건 | High | NFR-SEC-008, 009, SEC-SECRET-001, 004 |
| QA-006 | 개인정보 | 오류·외부 호출이 Log에 기록되거나 AI에 사진을 보낼 때 | Log에 Meal Photo·Food Item·Email 원문 0건, AI 전송 데이터에 User 식별 정보 0건 | High | NFR-PRIV-002, 003, SEC-DATA-004, 005 |
| QA-007 | 신뢰성 | 같은 저장 요청이 Timeout 재시도로 3번 도착하면 | Meal Record 1건, 세 응답이 같은 Meal Record | High | NFR-REL-001, SEC-API-004 |
| QA-008 | 신뢰성 | Meal Record 저장 중 Database 오류가 나면 | Meal Record 없음, Meal Photo는 연결되지 않은 상태로 남아 정리 대상. 부분 반영 노출 0건 | High | NFR-REL-004, BR-MEAL-018 |
| QA-009 | 신뢰성 | 남은 인식 횟수가 1회일 때 두 기기가 동시에 Food Recognition을 요청하면 | 1건만 AI 호출, 사용 수 ≤ Recognition Limit 100% | High | BR-MEAL-027, SEC-AUTHZ-008, OQ-DOMAIN-010 |
| QA-010 | 무결성 | 기록·수정·삭제를 섞은 뒤 Daily Intake·Monthly Eating Habit을 조회하면 | 날짜별 합계 = Meal Record 합, 불일치 0건 | High | NFR-INTEG-001, 004 |
| QA-011 | 무결성 | 두 기기가 같은 버전의 Meal Record를 동시에 수정하면 | 1건 반영, 1건 충돌 거부 (덮어쓰기 손실 0건) | High | NFR-INTEG-002, BR-MEAL-021 |
| QA-012 | 유지보수성 | AI 제공자를 바꾸면 | S1 App 변경 0건, Server의 Adapter 1개 추가와 설정 변경만 | High | NFR-MAIN-001, WA-09 |
| QA-013 | 가용성 | Host 재부팅 또는 Container 비정상 종료 후 | Operator 조작 0회로 Health Check 정상 | Medium | NFR-AVAIL-003 |
| QA-014 | 가용성 | AI·SNS·Email 외부 시스템이 장애일 때 | Daily Intake·월간 조회, Meal Record 상세·삭제, 기존 Login Session 사용 정상. AI 장애 시 Direct Entry 가능 | Medium | NFR-AVAIL-004, WA-39 |
| QA-015 | 가용성 | 정기 배포·되돌리기 1회 | 서비스 중단 ≤ 5분, Pub 월 가용성 ≥ 99% | Medium | NFR-AVAIL-001, 002, WA-35 |
| QA-016 | 운영성 | Operator가 배포·되돌리기·상태 확인을 할 때 | 각각 명령 1회, Host에서 빌드 0회 | High | NFR-OPER-004, NFR-DEPLOY-003 |
| QA-017 | 호환성 | 같은 Compose 정의를 Host(Compose 1.29.2)와 개발 PC(Compose v2)에서 실행하면 | 두 환경 모두 기동 성공 | High | NFR-COMP-005, WA-04 |
| QA-018 | 관측 가능성 | User가 내부 오류 응답을 받으면 / Operator가 기간별 AI 호출 결과를 찾으면 | 오류 식별자로 Log 1건 이상 검색 100%, AI 호출 수·실패 수·응답 시간 분포 산출 가능 | High | NFR-OBS-001 ~ 003 |
| QA-019 | 복구 가능성 | Pub Host Database가 손상되면 / 새 Release에 결함이 있으면 | RPO 24시간·RTO 4시간 / 직전 Release로 되돌리기 가능 | Medium | NFR-RECOVERY-001, 002, WA-35 |
| QA-020 | 개인정보 | User가 Meal Record 삭제·Account Deletion을 하면 | 운영 Database·Meal Photo 저장소에서 즉시 삭제(실패분은 재시도), Backup은 14일 내 소멸 | High | NFR-PRIV-005, WA-13, WA-40 |
| QA-021 | 이식성 | 같은 기능을 Android 16·iOS 15 이상에서 사용하면 | 기능 차이는 Apple 로그인(WA-27)뿐 | High | NFR-COMP-001 ~ 004, WA-03 |
| QA-022 | 유지보수성 | 1인 개발자가 기능을 추가·수정하면 | 계층 의존성 위반 자동 검사 0건, 회귀 테스트 env.sandbox 통과 | Medium | NFR-MAIN-006, BC-03 |

```mermaid
quadrantChart
    title 품질 속성 우선순위 (구조 영향 vs 위반 시 영향)
    x-axis 구조 영향 낮음 --> 구조 영향 높음
    y-axis 위반 영향 낮음 --> 위반 영향 높음
    quadrant-1 핵심 Driver
    quadrant-2 측정으로 관리
    quadrant-3 운영 개선
    quadrant-4 설계 반영
    QA-001 Recognition 15s: [0.80, 0.80]
    QA-003 접근 통제: [0.75, 0.95]
    QA-009 Limit 동시성: [0.85, 0.75]
    QA-008 원자성: [0.85, 0.85]
    QA-012 AI 교체: [0.70, 0.60]
    QA-017 Compose v1: [0.65, 0.85]
    QA-002 조회 1s: [0.40, 0.55]
    QA-015 가용성 99%: [0.35, 0.50]
    QA-013 자동 재기동: [0.30, 0.45]
```

---

## 3. 제약 (Constraint)

| ID | 제약 | 구조에 주는 영향 | 출처 |
|---|---|---|---|
| TC-01 | Mobile App은 Flutter 3.32.0 (Dart 3.8) | Flutter Package는 Dart 3.8 / Flutter 3.32.0 SDK 제약을 만족하는 버전만 | SRC-06, SRC-09 |
| TC-02 | Android 16 (compile/target SDK 36), iOS 최소 15.0 (검증 15.8.6) | Plugin은 iOS 15 지원 필요 | SRC-10, WA-03 |
| TC-03 | Server System은 Docker Container로 실행 | 모든 Server 구성 요소(진입점, Application, Database)가 Container | SRC-07 |
| TC-04 | 배포는 Docker Compose | Orchestrator(Kubernetes 등) 미사용 | SRC-08, SRC-16 |
| TC-05 | Database는 Postgres | 다른 Database 제품 미도입 | SRC-13 |
| TC-06 | 개발 PC(Windows)에서 Image 빌드 → scp 복사 → ssh로 Script 실행 | Host에 Build 도구 불필요, Image를 Release Package에 포함 (`src/deploy/build-package.ps1`) | SRC-14, SRC-15, AGENTS.md |
| WA-04 | Host Compose 1.29.2(`docker-compose` v1)와 개발 PC v2(`docker compose`) 모두 동작 | Compose 파일은 v1이 지원하는 문법만, Script는 두 명령을 모두 지원 | Q-04 |
| WA-34 | 환경마다 Host 1대, 가입 1,000명·동시 50명 | 수평 확장·Load Balancer 불필요, 단일 Database | Q-33 |
| WA-05 | Offline·Guest 미제공 | Mobile 로컬 Database·동기화 없음 | Q-05 |
| WA-06 | 관리자 Web 미제공 | 운영 작업은 Script·Database로 수행 | Q-06 |
| WA-15 | Server API는 App Variant 무관 | API에 App Style 분기 없음 | D-02 |
| WA-17, WA-56 | Pub Host는 Test Host와 같은 구성(Ubuntu 24.04, Docker)으로 가정, 도메인·메일 발송 도메인 TBD | Domain·인증서·메일 설정은 env 값으로만 | ENV-04 |
| WA-18 | Test·Stage Host는 내부망이나 Outbound 가능 | 외부 AI·SNS·Email 연동 가능 | constraints.md 2절 |
| BC-03 | 1인 개발·운영, AI 개발 도구 활용 | 개발자 경험 기술(Python, FastAPI, PostgreSQL, Flutter) 우선, 운영 구성 요소 최소화 | PLAN/Flutter_사양.md |
| BC-04 | 운영·AI 비용 한도 TBD | AI 모델·호출 상한을 설정값으로 | WA-38 |
| SEC | 보안 정책 전체 (Zone 분리, Secret 위치, TLS) | [security-overview.md](security-overview.md) | docs/security/ |
| ENV | 개발 PC Windows, Docker 29.8.1 / Compose 5.5.1, Host Ubuntu 24.04, Docker 29.4.2 / Compose 1.29.2 | 개발 PC에서 Linux Image Cross Build. iOS 빌드는 macOS 환경 필요 (TASK-00000014) | ENV-01 ~ 04 |

---

## 4. Driver → 구조 결정 요약

| Driver | 결정 | ADR |
|---|---|---|
| FD-02, QA-008, WA-34, BC-03 | Server System은 **Modular Monolith 1개(backend)** + Postgres 1개. Microservice·Message Broker 미도입 | ADR-001 |
| BC-03, FD-01, QA-001 | Python 3.14 + FastAPI (비동기 I/O) | ADR-002 |
| FD-01, FD-02, QA-007, QA-008 | 식사 기록 진행(Draft)을 Server에 두고, 저장은 한 Transaction | ADR-008 |
| FD-03, QA-009 | Recognition Limit 예약 → 확정 방식 | ADR-009 |
| QA-012, WA-09 | AI Food Recognition Port + Adapter, 기본 제공자는 설정값 | ADR-010 |
| QA-004, FD-05 | 불투명 Credential + Server 측 Login Session 저장 | ADR-005 |
| QA-016, QA-017, TC-06 | Compose v1 호환 정의, 모든 Image를 Release Package에 포함 | ADR-014 |
