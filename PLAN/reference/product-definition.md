# Product Definition

- 작성 : TASK-00000000 (2026-12-11)
- 입력 : `PLAN/Require.md`(확정 요구사항), `PLAN/Resource.md`(환경), `PLAN/Flutter_사양.md`(기술·개발 단계 추천 자료, 확정 아님)
- 용어 : `GLOSSARY.md`의 공식 용어를 사용한다.

> 사용자 결정·작업 가정은 `PLAN/reference/decisions.md`(D-xx, WA-xx)를 따른다. 이 문서와 다르면 decisions.md가 우선한다.

> 출처 표기: **[REQ]** Require.md, **[RES]** Resource.md, **[FLT]** Flutter_사양.md (추천 자료이므로 확정 근거가 아님)

---

## 1. Product Overview

### Service Name
**밥심로그 (BapsimLog)** — 사용자 결정 D-01 (2026-12-12, `PLAN/reference/decisions.md`)

- 프로젝트 폴더 이름 "SnapCalorie"는 동일 이름의 기존 상용 앱(Perception Labs, Inc.)이 있어 서비스 이름으로 사용하지 않는다.

```text
확인 필요:
- Require.md에서는 "SnapCaroie"로 표기되어 있다.
- PROJECT.md와 프로젝트 폴더 이름은 "SnapCalorie"이다.
- → D-01로 해소: 공식 이름은 밥심로그 (BapsimLog)
```

### Service Purpose
사용자가 식사 때마다 음식 사진을 찍는 것만으로 **하루 동안 섭취한 Calorie를 관리**하고, **한 달 동안의 식생활 습관을 스스로 확인**할 수 있게 한다. [REQ]

### Problem Statement
| 관점 | 내용 |
|---|---|
| 현재 문제 | 하루 섭취 Calorie를 관리하려면 먹은 음식과 양을 매번 기록하고 Calorie를 찾아 계산해야 한다. |
| 현재 해결 방식 | 음식 이름을 검색해 수동 입력하거나, 메모·수기로 기록한다. (일반적 방식, 구체적 사용자 조사 자료는 없음 → Assumption A-01) |
| 기존 방식의 문제 | 입력이 번거로워 기록을 지속하기 어렵고, 기록이 끊기면 한 달 단위 습관을 파악할 수 없다. |
| 개선 내용 | AI가 음식 사진을 인식하여 Calorie를 **자동 계산**하므로 기록 부담이 줄고 [REQ], 누적 기록으로 **한 달 식생활 습관**을 확인할 수 있다. [REQ] |

---

## 2. Target Users

### Target Users
- 자신의 하루 섭취 Calorie를 관리하려는 개인 (다이어트 목적 포함) [REQ, FLT]
- 서비스를 배포·운영하는 개발·운영 담당자 (1인 개발자) [REQ 배포 방식, FLT]

### User Types
| 사용자 유형 (공식 용어) | 역할과 책임 |
|---|---|
| **User** (사용자) | Mobile App에 로그인하여 음식 사진을 촬영하고, 식사 기록과 하루·한 달 Calorie 현황을 확인하는 개인. |
| **Operator** (운영자) | Server 시스템을 Docker 이미지로 빌드·배포하고 운영 상태를 관리하는 사람. 1인 개발자가 겸한다(Assumption A-02). |

- 권한 세부사항은 이 단계에서 정의하지 않는다.
- 비로그인 사용자(Guest), 관리자 Web 사용자(Administrator)는 확정되지 않았다 → Open Questions Q-05, Q-06

---

## 3. Value Proposition
| 대상 | 핵심 가치 (결과 중심) |
|---|---|
| User | 음식 이름과 양을 일일이 입력하지 않아도 사진 한 장으로 식사의 Calorie를 알 수 있다. |
| User | 하루 동안 얼마나 먹었는지 Calorie로 한눈에 파악할 수 있다. |
| User | 한 달 동안의 식생활 습관(언제·얼마나·무엇을 먹는지)을 돌아보고 개선할 수 있다. |
| User | 사용하던 SNS 계정이나 Email로 간편하게 로그인하고 자신의 기록을 유지할 수 있다. |
| Operator | 개발 PC에서 만든 이미지를 Script 한 번으로 서버에 배포·교체할 수 있다. |

---

## 4. Core Capabilities
| ID | Capability | 설명 | 근거 |
|---|---|---|---|
| CAP-01 | 사용자 인증 | 여러 SNS 계정과 Email 방식으로 로그인 | [REQ] Login 화면 |
| CAP-02 | 음식 사진 촬영·등록 | 식사 때마다 음식 사진을 찍어 등록 | [REQ] 용도 |
| CAP-03 | AI 음식 인식·Calorie 자동 계산 | 사진에서 음식을 인식하고 Calorie와 Macro(탄수화물·단백질·지방)를 자동 계산 | [REQ] 목표, D-03 |
| CAP-04 | 식사 기록 관리 | 식사별 기록(사진, 인식 결과, Calorie) 보관·조회 | [REQ] 용도 (하루 식사량 관리) |
| CAP-05 | 하루 섭취 Calorie 관리 | 하루 식사량을 Calorie 합계로 확인 | [REQ] 용도 |
| CAP-06 | 한 달 식생활 습관 확인 | 한 달 동안의 식사 기록을 모아 습관을 확인 | [REQ] 목표 |
| CAP-07 | Style별 App 제공 | 기존 앱 분석 결과 도출된 Style(S1·S2·S3)마다 일관된 별도 App 제공. **본 프로젝트는 S1 Camera-first Minimal만 개발** (D-02) | [REQ] 용도, D-02 |
| CAP-08 | Server 배포·운영 | Docker 이미지 빌드, ssh·scp로 복사, Docker Compose로 기동 | [REQ] deploy 방식 |

- 인식 결과를 User가 수정할 수 있는지는 확정되지 않았다 → Q-08
- 상세 기능 정의는 기능 설계 단계(TASK-00000008)에서 수행한다.

---

## 5. Platforms
| Platform | 제공 여부 | 설명 |
|---|---|---|
| Web | No | 요구사항 없음. [FLT]에서 향후 확장 가능성만 언급 (Future Scope) |
| Mobile | Yes | Android(Android 16, API 36), iOS(15.8.6) — Flutter 3.32.0 [REQ] |
| Desktop | No | 요구사항 없음. [FLT]에서 향후 확장 가능성만 언급 (Future Scope) |
| Device Application | No | 별도 장비 없음 |
| Server API | Yes | 사진 분석·기록 저장을 위한 Server 시스템. Docker로 운영, Postgres 사용 [REQ] |

- Android·iOS는 동일한 기능을 제공한다 (Assumption A-03, Flutter 단일 코드 기준).
- iOS "15.8.6"이 최소 지원 버전인지 검증 기기 버전인지 확인 필요 → Q-03
- Style이 2개 이상 도출되면 Style별로 **별도의 Mobile App**을 만든다 [REQ] → D-02: Style 3종(S1·S2·S3) 모두 별도 App으로 개발하며, **본 프로젝트는 S1 App만 개발**한다

---

## 6. External Systems
| System | Purpose | Direction | Required / Optional | Status |
|---|---|---|---|---|
| AI Food Recognition Service (AI 음식 인식 서비스) | 음식 사진 인식·Calorie 산출 | Outbound (Server → AI) | Required | 필요 확정, 제공자·방식 TBD (외부 LLM API / 자체 Model 등) [REQ, FLT] |
| SNS Identity Provider (복수) | SNS 계정 로그인 | Bidirectional | Required | 필요 확정, 대상 SNS 종류 TBD [REQ] |
| Email 시스템 | Email 로그인(가입 확인·비밀번호 재설정 메일 등) | Outbound | Required | 필요 확정, 발송 서비스·인증 방식 TBD [REQ] |
| 음식 영양 정보 출처 (Food Nutrition Data) | 음식별 Calorie 기준값 | Inbound | TBD | 미확정. [FLT]에서 "식품 데이터베이스 확보"를 위험 요소로 언급 → Q-09 |
| Apple / Google App Store | Mobile App 배포 | Outbound | Required (출시 시) | 출시 방식 TBD → Q-10 |

- [FLT]가 추천한 HealthKit, Health Connect, Firebase Cloud Messaging, RevenueCat, Sentry, 이미지 Storage 등은 Require.md에 없으므로 현재 연동 대상이 아니다 (Future Scope / Potential Requirement).

---

## 7. Expected Scale

### Users
```text
Initial Users: TBD
Expected Users: TBD
Concurrent Users: TBD
```

### Traffic
- 주요 트래픽 특성:
  - 식사 때마다 발생하는 음식 사진 Upload 및 AI 인식 요청 (하루 수 회/User)
  - 식사 기록·하루 Calorie·한 달 현황 조회
  - 로그인·인증 요청
```text
Expected Request Rate: TBD
Expected Concurrent Connections: TBD
Expected Data Transfer: TBD (사진 크기·보관 정책에 따라 결정)
```

### Devices
- 별도 관리 Device 없음. User의 스마트폰(Android / iOS)만 사용한다.

---

## 8. Operating Environment
| 환경 | 용도 | 확인된 사항 (비민감 항목만) |
|---|---|---|
| Development (개발 PC) | 개발·Docker 이미지 빌드 | Windows, Docker 29.8.1, Docker Compose 5.5.1 [RES] |
| Test (Test Host) | 배포 테스트 서버 | Ubuntu 24.04, Docker 29.4.2, Docker Compose 1.29.2, 내부망 [RES] |
| Stage (Stage Host) | 장기 안정성 테스트 서버 | Ubuntu 24.04, Docker 29.4.2, Docker Compose 1.29.2, 내부망 [RES] |
| Production (Pub Host) | 운영 서버 | 사용 True, 상세 정보 모두 TBD [RES] |

```text
Hosting: On-Premise(내부망 Test·Stage) 확인, Production은 TBD
Region: TBD
Availability Requirement: TBD
Backup Requirement: TBD
Database: Postgres [REQ]
배포: Docker 이미지 빌드 → ssh·scp 복사 → Docker Compose 기동 [REQ]
```

```text
확인 필요:
- 개발 PC는 Docker Compose 5.5.1(v2 이상 Plugin 계열), Test·Stage Host는 1.29.2(v1 계열)이다.
- Compose 파일 문법·명령(docker compose / docker-compose) 호환 범위를 어느 버전에 맞출지 확인 필요
```

---

## 9. Business Constraints

### Business Constraints
- 개발 인원: 1인 개발자 [FLT]
- AI 개발 도구(Claude Code, Codex 등)를 적극 활용한다 [FLT]
- 기존 앱 분석 결과를 기준으로 UI를 디자인하고, 실제 UI 이미지 디자인은 추가 작업한다 [REQ]
- 하나의 App에는 하나의 Style만 일관되게 적용하며, Style을 섞지 않는다. 2개 이상의 Style이 분석되면 Style별로 별도 App을 개발한다 [REQ]
- 개발 일정: TBD ([FLT]의 7~13주는 추정치이며 확정 아님)
- 운영 비용·AI API 사용 비용 한도: TBD
- 음식 사진·식생활 정보는 개인정보·건강 관련 정보로 취급될 수 있다 → 보안 정책(TASK-00000006)에서 확인

### Technical Constraints (사용자 확정)
- Flutter 3.32.0을 최대한 활용한다 [REQ]
- Android 16 (API 36), iOS 15.8.6 [REQ]
- Server 시스템은 Docker를 사용하고, 배포는 Docker Compose를 사용한다 [REQ]
- Database는 Postgres를 사용한다 [REQ]
- 개발 서버(개발 PC)에서 Docker 이미지를 빌드하고 ssh로 Script를 실행해 배포한다 (scp로 이미지 복사, Docker Compose로 Container 생성·시작) [REQ]

---

## 10. Assumptions
| ID | Assumption | Validation Required |
|---|---|---|
| A-01 | 대상 User는 현재 수동 입력 방식으로 Calorie를 기록하거나 기록하지 않는다. | 관련 제품 조사(TASK-00000001)에서 확인 |
| A-02 | Operator는 1인 개발자가 겸한다. | 사용자 확인 |
| A-03 | Android와 iOS App은 같은 기능을 제공한다. | 사용자 확인 |
| A-04 | 한 User의 기록은 본인만 조회한다 (공유·친구 기능 없음). | 사용자 확인 |
| A-05 | AI 음식 인식은 Server를 거쳐 수행한다 (App이 AI 서비스를 직접 호출하지 않는다). | Architecture 단계(TASK-00000007)에서 확정 |

---

## 11. TBD
- 지원할 SNS 로그인 종류
- AI 음식 인식 서비스 제공자·방식, 인식 정확도 기준
- 음식 영양 정보(Calorie 기준값) 출처
- 예상 User 수, 동시 접속 수, 요청량
- Production(Pub Host) 환경 전체 (OS, Docker 버전, Network)
- 사진 보관 여부·기간
- 출시 지역·언어
- 개발 일정, 운영 비용 한도

## 12. Open Questions
1. (Q-01) 공식 이름은 SnapCalorie가 맞는가? (Require.md의 "SnapCaroie"는 오타인가?)
2. (Q-02) 로그인에 사용할 SNS는 무엇인가? (예: Google, Apple, Kakao, Naver 등)
3. (Q-03) iOS 15.8.6은 최소 지원 버전인가, 검증용 기기 버전인가? Android도 API 36이 최소 버전인가, Target 버전인가?
4. (Q-04) Docker Compose 버전 차이(개발 PC 5.5.1, 서버 1.29.2)는 서버를 업그레이드할 예정인가, v1 호환으로 작성해야 하는가?
5. (Q-05) 로그인하지 않은 상태에서도 기본 기능(사진 기록)을 사용할 수 있어야 하는가? ([FLT]는 Local-first·비로그인 사용을 추천)
6. (Q-06) 관리자 Web(사용자·데이터 관리)이 필요한가? ([FLT]에서만 언급)
7. (Q-07) "한 달 식생활 습관 확인"에 포함할 내용은 무엇인가? (Calorie 추이, 식사 시간대, 자주 먹는 음식 등)
8. (Q-08) AI 인식 결과(음식 종류·양·Calorie)를 User가 수정할 수 있어야 하는가? 인식 실패 시 수동 입력을 허용하는가?
9. (Q-09) 음식 Calorie 기준값은 AI 결과를 그대로 쓰는가, 별도 영양 Database를 쓰는가?
10. (Q-10) 앱 스토어(Google Play / App Store) 정식 출시가 1차 범위에 포함되는가?
11. (Q-11) 목표 Calorie(하루 권장량) 설정, 체중 기록 등이 필요한가? ([FLT] MVP 항목에 체중 기록이 있으나 Require.md에는 없음)
12. (Q-12) 사용 언어·지역은 한국어/국내 대상인가?

### Potential Requirements (범위에 넣지 않음, 확인 필요)
| Potential Requirement | Reason | Status |
|---|---|---|
| Offline(Local-first) 기록 | [FLT]가 인터넷 연결과 무관한 기본 기록을 추천 | 확인 필요 |
| 하루 목표 Calorie 설정 | 하루 식사량 "관리"에는 기준값이 필요할 가능성 | 확인 필요 |
| 계정 탈퇴·데이터 삭제 | 앱 스토어 심사·개인정보 규정상 필요할 가능성 | 확인 필요 (보안 정책 단계에서 검토) |
| 체중 기록, 건강 데이터 연동, 바코드, Push 알림, 구독 결제 | [FLT] 단계별 개발 전략에 언급 | Future Scope로만 기록 |
