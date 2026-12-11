# Product Scope

- 작성 : TASK-00000000 (2026-12-11)
- 기준 : `PLAN/reference/product-definition.md`
- 출처 표기: **[REQ]** Require.md, **[RES]** Resource.md, **[FLT]** Flutter_사양.md (추천 자료)

---

## 1. Scope Overview
밥심로그(BapsimLog)는 User가 식사 때마다 음식 사진을 찍으면 AI가 음식을 인식해 Calorie를 자동 계산하고, 하루 섭취 Calorie와 한 달 식생활 습관을 Mobile App(Android·iOS)에서 확인하게 하는 서비스다. 서비스는 Mobile App과 Docker로 운영하는 Server 시스템으로 구성되며, 기존 앱 분석으로 도출된 Style(S1·S2·S3)마다 별도의 App을 제공하며, **본 프로젝트는 S1 App과 Server System을 개발한다** (D-02).

> 사용자 결정·작업 가정은 `PLAN/reference/decisions.md`를 따른다.

```mermaid
flowchart LR
    U["User"] --> APP["밥심로그 Mobile App<br/>(S1 App Variant)"]
    APP --> SRV["밥심로그 Server System"]
    SRV --> DB[("Postgres")]
    SRV --> AI["AI 음식 인식 서비스<br/>(외부, TBD)"]
    APP --> IDP["SNS Identity Provider<br/>(외부, TBD)"]
    SRV --> MAIL["Email 시스템<br/>(외부, TBD)"]
    OP["Operator"] --> DEP["배포 Script<br/>(Docker 이미지·Compose)"]
    DEP --> SRV
```

---

## 2. In Scope
| ID | 범위 | 근거 | 관련 Capability |
|---|---|---|---|
| IN-01 | SNS 계정 및 Email 로그인 (회원 가입 포함) | [REQ] | CAP-01 |
| IN-02 | Mobile App에서 음식 사진 촬영·등록 | [REQ] | CAP-02 |
| IN-03 | AI 음식 사진 인식과 Calorie 자동 계산 | [REQ] | CAP-03 |
| IN-04 | 식사 기록 저장·조회 | [REQ] | CAP-04 |
| IN-05 | 하루 섭취 Calorie 합계 확인 | [REQ] | CAP-05 |
| IN-06 | 한 달 식생활 습관 확인 (내용 상세는 Q-07) | [REQ] | CAP-06 |
| IN-07 | 기존 앱 분석에 따른 Style 도출과 Style별 별도 App 개발 (App 내 Style 혼합 금지). 본 프로젝트 구현 범위는 S1 App (D-02) | [REQ], D-02 | CAP-07 |
| IN-08 | Server 시스템의 Docker 기반 운영, Postgres 사용 | [REQ] | CAP-08 |
| IN-09 | 개발 PC 빌드 → ssh·scp 복사 → Docker Compose 기동 방식의 배포 | [REQ] | CAP-08 |
| IN-10 | Test·Stage·Production 환경 구분 운영 | [RES] | CAP-08 |

## 3. Out of Scope
| ID | 제외 범위 | 비고 |
|---|---|---|
| OUT-01 | Web·Desktop Client | Future Scope 참조 |
| OUT-02 | 하나의 App 안에서 여러 Style을 섞거나 Style을 전환하는 기능 | [REQ] Style 혼합 금지 |
| OUT-03 | 실제 UI 이미지(그래픽) 디자인 제작 | [REQ] "추가 작업"으로 분리 |
| OUT-04 | AI 음식 인식 Model 자체의 개발·학습 | 확인 필요: 외부 AI 서비스 사용을 전제(Q-09와 함께 확인) |
| OUT-05 | 의료 진단·치료·처방, 전문가 식단 상담 | 서비스 목적 밖 |
| OUT-06 | 사용자 간 공유, 친구, Community, Chat | 요구 없음 (A-04) |
| OUT-07 | 체중 기록, 운동 기록, 건강 데이터 연동(HealthKit·Health Connect) | [FLT]에만 언급 → Future Scope |
| OUT-08 | 식품 바코드 인식 | [FLT]에만 언급 → Future Scope |
| OUT-09 | 인앱 결제·프리미엄 구독, 사용자 행동 분석 | [FLT]에만 언급 → Future Scope |
| OUT-10 | Push 알림 | [FLT]에만 언급 → Future Scope |
| OUT-11 | 관리자 Web | [FLT]에만 언급, Q-06 확인 전까지 제외 |
| OUT-12 | Kubernetes, MSA 등 Docker Compose 외 배포 방식 | [REQ] Docker Compose 배포 |
| OUT-13 | 서버 Hardware·Network 회선 제공 | 서비스 책임 밖 |
| OUT-14 | S2 Dashboard·Analytics, S3 Coach·Gamified App 개발 | 별도 프로젝트에서 개발 (D-02) |

## 4. Platform Scope

### Web
- 제공하지 않는다.

### Mobile
- Android (Android 16, API 36)와 iOS (15.8.6)를 Flutter 3.32.0으로 제공한다. [REQ]
- 두 OS는 같은 기능을 제공한다 (A-03).
- Style이 2개 이상이면 Style마다 별도 App을 만든다. 각 App은 하나의 Style만 사용한다. [REQ]

### Desktop
- 제공하지 않는다.

### Device
- 별도 Device Application 없음.

### Server
- Docker Container로 실행하고 Docker Compose로 배포한다. Database는 Postgres. [REQ]
- 대상 Host: Test Host, Stage Host (내부망, Ubuntu 24.04), Pub Host (TBD) [RES]

## 5. External System Boundary
| External System | 밥심로그 책임 | 외부 책임 |
|---|---|---|
| AI 음식 인식 서비스 | 사진 전달, 결과 수신·저장, 실패 처리 | 음식 인식·추정의 정확도 |
| SNS Identity Provider | 로그인 요청·결과 처리, 계정 연결 | SNS 계정 인증 자체 |
| Email 시스템 | 발송 요청(인증·재설정 메일 등) | 실제 메일 전달 |
| App Store | 배포 규정 준수, 패키지 제출 | 심사·배포 |

## 6. Responsibility Boundary
| 주체 | 책임 |
|---|---|
| User | 사진 촬영, 기록 확인, 본인 계정 관리 |
| Operator | Docker 이미지 빌드, 배포 Script 실행, Host 운영, Secret 관리 |
| 밥심로그 시스템 | 인증, 사진 인식 요청, Calorie 계산·집계, 기록 저장, 하루·한 달 현황 제공 |
| 외부 시스템 | 위 5절 참조 |

## 7. Future Scope
[FLT]에 "향후" 또는 "단계별 개발 전략"으로 명시된 항목만 기록한다. 현재 범위가 아니다.

| 항목 | 출처 |
|---|---|
| Web·Desktop 확장 | [FLT] "향후 서비스 확장도 가능" |
| 체중 기록, 건강 데이터 연동 | [FLT] 1·2단계 |
| 알림 및 Backup, 서버 동기화 (Local-first) | [FLT] 2단계 |
| 식품 바코드 인식, 개인화된 건강 관리 리포트 | [FLT] 3단계 |
| 인앱 결제, 프리미엄 구독, 사용자 행동 분석, 앱스토어 출시 | [FLT] 4단계 (출시 여부는 Q-10) |
| 관리자 Web | [FLT] 기술 스택 |

## 8. TBD
- 지원 SNS 종류, AI 인식 서비스, 영양 정보 출처
- 한 달 식생활 습관의 구체 내용
- 인식 결과 수정·수동 입력 허용 여부
- Pub Host 환경, 사용자 규모, 트래픽

## 9. Open Questions
- `product-definition.md` 12절 Q-01 ~ Q-12를 따른다.
