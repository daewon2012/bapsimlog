# Product Research

- 작성 : TASK-00000001
- 지침서 : `.ai/templates/templates/app/docs/research.md`
- 용어 : `GLOSSARY.md` 공식 용어 사용 (경쟁 제품 용어는 제품별 명칭으로만 기록)

> 표기 규칙 — **Fact**: 공식 자료(App Store 개발사 설명, 공식 사이트)에서 확인한 사실 / **Analysis**: 조사자의 해석 / **Recommendation**: 우리 제품에 대한 제안.
> App Store 사용자 리뷰·경쟁사 블로그 내용은 "User Feedback" 또는 "Secondary"로 별도 표시한다.

## Research Objective
제품 정의(`PLAN/reference/product-definition.md`)의 Core Capability(CAP-01 ~ CAP-08)를 시장 제품이 어떻게 제공하는지 확인하여 Use Case·Scenario·요구사항의 근거를 만들고, 미확정 항목(Q-01 ~ Q-12)의 판단 자료를 제공한다.

### 조사 질문
| ID | 조사 질문 | 제품 정의 근거 | 답변 위치 |
|---|---|---|---|
| RQ-01 | 음식 사진 인식·Calorie 계산의 흐름은? 결과 수정·수동 입력을 허용하는가? | CAP-02, CAP-03, Q-08 | feature-analysis.md 상세 비교 1 |
| RQ-02 | 하루 Calorie 관리에 목표 Calorie를 사용하는가? | CAP-05, Q-11 | competitor-matrix.md Feature Matrix |
| RQ-03 | 한 달(기간) 식생활 습관으로 무엇을 보여주는가? | CAP-06, Q-07 | feature-analysis.md 상세 비교 2 |
| RQ-04 | 어떤 로그인 방식을 제공하는가? | CAP-01, Q-02, Q-05 | feature-analysis.md 상세 비교 3 |
| RQ-05 | 경쟁 앱의 UI Style은 어떤 유형으로 나뉘는가? | CAP-07, SRC-02/03 | feature-analysis.md 8절, market-findings.md |
| RQ-06 | 가격·수익 모델은? | Business Constraint | competitor-matrix.md Pricing Matrix |
| RQ-07 | "SnapCalorie"와 같은 이름의 제품이 있는가? | Q-01 | 본 문서 Summary Findings |

## Research Scope
| 구분 | 내용 | 근거 |
|---|---|---|
| 포함 | 사진 기록, AI 인식, 결과 수정, 하루 Calorie, 기간별 추이, 로그인, 가격, UI Style | scope.md IN-01 ~ IN-07 |
| 참고만 (제외 유지 / 재검토 제안) | 체중 기록, 건강 데이터 연동, 바코드, 음성 기록, AI 코치, 구독 결제 | scope.md OUT-07 ~ OUT-10 |
| 조사하지 않음 | 경쟁 제품 내부 Architecture, 매출·사용자 수 | research.md 36절 |

## Research Date
```text
Research Date: 2026-12-12
Information Verified: 2026-12-12 기준 App Store 페이지·공식 사이트 (App Store 가격은 지역·시점별로 다름)
```

## Product Selection Criteria
- **Direct**: 음식 사진 AI 인식을 핵심 기록 방식으로 내세우는 Mobile App (Target User·CAP-03 동일)
- **Indirect**: 범용 Calorie 기록 앱으로, 사진 인식이 여러 기록 방식 중 하나인 앱
- **Alternative**: 같은 문제(섭취 Calorie 파악)를 다른 방식으로 해결 (범용 AI Chatbot 사진 질의, 수기 기록)
- **Reference**: 특정 UX(코치형·국내 시장)를 참고할 가치가 있는 앱
- 국내 출시 가능성(Q-12)에 대비하여 국내 개발사 앱 2개 포함

## Products

### P1. SnapCalorie AI Calorie Counter — Direct Competitor
| 항목 | 내용 |
|---|---|
| Company | Perception Labs, Inc. |
| Product Type | Mobile App (iOS·Android) |
| Target Users | 사진으로 간편하게 식단·Macro를 기록하려는 개인 |
| Primary Use Case | 식사 사진 촬영 → AI가 음식·양 추정 → Calorie·Macro 기록 |
| Deployment | SaaS (Mobile App + Cloud) |
| Platforms | iPhone, iPad, Apple Vision (iOS 17.0+), Android (공식 사이트 "Available on iOS and Android") |
| Pricing | Free + In-App Purchase "SnapCalorie Premium" (Monthly $19.99, Annual $149.00 등 표기, 2026-12-12 US) |
| Language | English |

- **Fact**: 사진, 음성 메모, 영양성분표 사진으로 기록. "Edit any prediction instantly". Custom Goals(Calorie·Macro). Apple HealthKit 연동. "Visual Timeline". 공식 사이트 "Core features are completely free".
- **Fact**: 개발사는 사진 Calorie 추정이 눈대중보다 약 2배 정확하다고 주장하며, 기름(oil)은 추정이 어렵다고 스스로 밝힌다 (Vendor claim).
- **Analysis**: 우리 서비스와 **이름이 완전히 같은 기존 상용 제품**이다. 기능 Concept(사진 → Calorie)도 동일하다.

### P2. Cal AI — Direct Competitor
| 항목 | 내용 |
|---|---|
| Company | Viral Development LLC (Secondary: 2026년 MyFitnessPal 인수 보도, 미검증) |
| Platforms | iPhone (iOS 18.0+), Apple Watch, Mac, Apple Vision; Android 여부 이 조사에서 미확인 |
| Pricing | Free 다운로드, "FOOD SCANNING ANALYSIS RESULTS REQUIRE A SUBSCRIPTION". IAP $2.99 ~ $39.99, "Streak Restore" $0.99 |
| Language | English 외 14개 |

- **Fact**: 사진 촬영 기록이 핵심. 사진 분석 결과는 구독 필요. Streak(연속 기록) 개념 존재(Streak Restore 상품).
- **Secondary**: 화면 분석 자료(screensdesign)에 따르면 온보딩 질문 → 개인화 계획 → Paywall, 빈 Dashboard가 첫 식사 촬영으로 유도.
- **User Feedback**: Macro를 조정할 수 있다는 리뷰가 있음 (개발사 설명 없음).

### P3. Foodvisor — Direct Competitor
| 항목 | 내용 |
|---|---|
| Company | Foodvisor (프랑스) |
| Platforms | iPhone, iPad, Mac, Apple Vision, Apple Watch (iOS 17.0+) |
| Pricing | Free + Premium (월·3개월 등 다수 IAP, $14.99 ~ $89.99) |

- **Fact**: 사진(AI가 여러 음식 식별), 음성, 텍스트 검색, 바코드 기록. 체중 주간 추이, "Detailed reports to understand your real habits". Apple Health 동기화. Premium: 미량영양소 분석, 광고 제거.
- **Secondary**: 무료 사용자는 월간 사진 분석 횟수 제한이 있다는 비교 자료가 있음 (경쟁사 블로그, 미검증).

### P4. DietCamera AI (다이어트 카메라 AI) — Direct Competitor (국내)
| 항목 | 내용 |
|---|---|
| Company | DoingLAB Inc. |
| Platforms | iPhone only (iOS 16.0+) 및 Health Connect 언급으로 Android 앱 존재 추정 (Android 미확인) |
| Pricing | Premium 1개월 $1.99, 1년 $5.99 (US 페이지) |
| Language | English, Japanese, Korean |

- **Fact**: 한 장의 사진에서 여러 음식 동시 인식, 저장된 사진 가져오기 가능. **음식 종류·양을 개별 수정**, 재료 수정 시 영양 정보 자동 재계산. 하루 Calorie·물 목표(기본 권장값, 수정 가능). Trends: 1주·1개월·3개월·6개월·1년 단위 Calorie·물·체중. AI Daily Report(무료 하루 1회). Google 로그인 추가(3.2.7).

### P5. MyFitnessPal — Indirect Competitor
| 항목 | 내용 |
|---|---|
| Company | MyFitnessPal, Inc. |
| Pricing | Premium $79.99/년, Premium+ $99.99/년 또는 $24.99/월, 7일 무료 체험 (공식 페이지, 2026-12-12) |

- **Fact**: Meal Scan(사진 기록), Barcode, Voice logging은 Premium 이상. Custom macros and goals, Progress report 다운로드.
- **Analysis**: 대형 식품 Database 기반 수동 기록이 중심이고 사진 인식은 유료 부가 기능.

### P6. Lose It! — Indirect Competitor
| 항목 | 내용 |
|---|---|
| Company | FitNow, Inc. |
| Pricing | 무료 Basic + Premium (연 $39.99 등, 지역별 상이) |

- **Fact**: 무료 Basic(Calorie 기록, 감량 계획) / Premium(사진·음성·바코드 기록, 상세 추적, Fitness 앱 동기화 — HealthKit, Google Fit). 개인화된 하루 Calorie Budget.

### P7. 필라이즈 (Pillyze) — Reference Product (국내, 코치형)
| 항목 | 내용 |
|---|---|
| Company | (주)필라이즈 |
| Platforms | iPhone, iPad, Apple Watch (iOS 15.0+) |
| Pricing | 무료 + "플러스" 구독 (월 ₩15,900, 연 ₩66,900 ~ ₩83,500) |

- **Fact**: 음식 사진 AI 기록, AI 코치가 목표 Calorie·탄단지 비율 설정, 주간·월간 체중 변화 통계, 애플 건강·삼성헬스 연동, 혈당·운동 기록.
- **Analysis**: 기록보다 **코칭(조언)** 을 중심 가치로 둔다. 우리 Scope 밖 기능(코치, 혈당)이 많아 UI·UX 참고용으로 분류.

### P8. 범용 AI Chatbot 사진 질의 / 수기 기록 — Alternative Solution
- **Analysis**: 사용자가 ChatGPT 등 범용 AI에 음식 사진을 올려 Calorie를 묻거나, 메모·수기로 기록하는 방식. 하루·한 달 누적 관리가 되지 않는다는 점이 우리 제품의 차별 지점(CAP-05, CAP-06)이다. 개별 제품의 기능은 조사하지 않았다.

### 참고: 국내 신규 사진 기반 앱 (목록만, 상세 미조사)
칼로리 AI, 다이어트 다이어리(AI요정), Nutrilogy AI, Ate It, Foodllama, 칼로리노트, CalPix, WiseMeal — App Store 검색 결과 기준. 2025~2026년 사이 다수 등장하여 **사진 기반 Calorie 기록은 이미 포화 시장**임을 보여준다 (Analysis).

## Summary Findings
1. **(RQ-07, 중요) Fact**: "SnapCalorie"는 Perception Labs, Inc.가 iOS·Android에 출시해 운영 중인 **동일 Concept 앱의 이름**이다. 유사 이름(SnapCal, SnapKal, Snap Diet 등)도 다수 존재한다. → **Recommendation**: 서비스 공식 이름 재검토 필요 (market-findings.md Risk R-01).
2. **(RQ-01) Fact**: 조사한 Direct 제품 모두 사진 인식을 제공하며, 결과 **수정 가능**을 명시한 제품이 다수(SnapCalorie, DietCamera). 대부분 사진 외 **대체 입력(검색·음성·바코드)** 을 함께 제공한다.
3. **(RQ-02) Fact**: 하루 목표 Calorie(또는 Budget)를 7개 중 5개 제품이 명시한다 (Cal AI, Foodvisor는 개발사 설명에 명시 없음).
4. **(RQ-03) Fact**: 기간 추이는 주간·월간·장기(최대 1년) 차트 형태이며 Calorie와 함께 체중을 같이 보여주는 경우가 많다.
5. **(RQ-04)** App Store 페이지에는 로그인 방식이 거의 명시되지 않는다. DietCamera만 Google 로그인을 명시. → Unknown, 추가 조사 필요.
6. **(RQ-05) Analysis**: UI Style은 ① Camera-first Minimal ② Dashboard·Analytics ③ Coach·Gamified 세 유형으로 나뉜다 (feature-analysis.md 8절).
7. **(RQ-06) Fact**: 시장 표준은 Freemium + 구독. 사진 인식을 유료로 잠그는 제품(Cal AI, MyFitnessPal, Lose It!)과 무료로 여는 제품(SnapCalorie, DietCamera)으로 나뉜다.
8. **Fact (정확도)**: 2026년 7월 Nutrition 2026 발표(NIH 연구진, 예비 결과)에서 사진 기반 앱 4종이 식사당 평균 약 250~345 kcal를 **과소 추정**했다. 고지방 음식에서 오차가 컸다. → 결과 수정 기능의 근거.
