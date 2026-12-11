# Market Findings

- 작성 : TASK-00000001 / 조사일 : 2026-12-12
- 이 문서는 제품 정의 문서를 직접 수정하지 않는다. **A. 제품 정의 보완 제안**(사용자 결정 필요)과 **B. 요구사항 후보**(TASK-00000002 ~ 04 입력)를 구분한다.
- 근거 ID는 `sources.md`(S-xx), `feature-analysis.md`(G-xx), `competitor-matrix.md`(P-x)를 따른다.

## Target User Findings
- **Fact**: 조사 제품 모두 개인 사용자 대상 B2C Mobile App이며, 감량·식단 관리 목적 사용자를 주 대상으로 한다 (S-01, S-07, S-11, S-12).
- **Analysis**: 제품 정의의 User 정의와 일치한다. 추가 사용자 유형은 발견되지 않았다.

## Problem Findings
- **Fact**: 경쟁 제품은 "검색 없는 기록"(S-01), "사진 한 장"(S-04)을 내세운다. → 수동 기록 부담이 시장에서 공통 문제로 인식된다.
- **Fact**: 사진 기반 추정은 평균 250~345 kcal 과소 추정 (예비 연구, S-17). → "자동 계산"만으로는 정확한 관리가 어렵다는 새 문제가 있다.

## Value Proposition Findings
- 사진 → Calorie 자동 계산 자체는 **차별 가치가 아니다** (Direct 4개 + 국내 신규 앱 다수).
- 시장에서 비어 있는 부분: 기능을 늘린 다기능 앱이 대부분이라 **"한 달 식생활 습관"에 집중한 단순 앱**과 **한식 한 상 인식**은 차별 후보 (feature-analysis.md Differentiation).

## Core Capability Candidates
| 후보 | 근거 | 제품 정의 현황 |
|---|---|---|
| Recognition Result 수정 | G-01, S-01, S-08, S-17 | 미정 (Q-08) |
| 인식 실패 시 대체 입력(텍스트 검색) | G-04, 6/7 제품 | 미정 (Q-08) |
| 하루 목표 Calorie | G-02, 5/7 제품 | 미정 (Q-11) |
| Macro 표시 | G-03, 7/7 제품 | 정의 없음 |

## Scope Candidates
- 저장된 사진 가져오기 (G-05) — F-05 미확정 상태 해소 필요
- 다중 Food Item 인식 (G-06)
- 앱 내 계정 삭제 (S-15: 계정 생성을 지원하면 앱 내 삭제 제공 필요)

## Out-of-Scope Candidates (제외 유지 권장)
- 체중 기록, 건강 데이터 연동, 바코드 (OUT-07, OUT-08) — 시장 보급률은 높지만 제품 목적(Calorie 관리)과 거리가 있고 1인 개발 부담이 큼
- AI 코치 대화, 혈당·운동 — Reference(P7) 전용 가치
- Apple Watch·Web

## Integration Candidates
| 후보 | 근거 | 비고 |
|---|---|---|
| Sign in with Apple (또는 4.8 조건 충족 로그인) | S-15, S-16 | iOS에서 SNS 로그인 제공 시 필요 가능성 높음 |
| AI Food Recognition Service | 전 제품 | 제공자 TBD. 정확도·비용 비교는 Architecture 단계 |
| 음식 영양 정보 출처 | P5·P6 대형 DB, P1 500k+ foods | 대체 입력(G-04) 채택 시 필요 (Q-09) |

## Business Model Findings
- **Fact**: 전 제품 Freemium 구독. 가격대: 연 $5.99(P4) ~ $149(P1), 국내 P7 연 ₩66,900 이상 (competitor-matrix.md Pricing).
- **Fact**: 사진 인식을 유료로 잠그는 제품 3개(P2, P5, P6), 무료 제공 2개(P1, P4).
- **Analysis**: 결제는 현재 Out of Scope(OUT-09)이므로 사진 인식을 무료로 제공하게 되며, AI 호출 비용을 제한할 정책(사용 횟수 제한 등)이 필요할 수 있다.

## Differentiation Opportunities
| Opportunity | Evidence | Potential Value | Status |
|---|---|---|---|
| 한식 한 상(밥·국·반찬) 다중 인식 | 해외 Direct 제품은 한국어 미지원 또는 미확인 (P1 English only) | 국내 사용자 기록 부담 감소 | Product Definition에서 검토 (Q-12) |
| 월간 식생활 습관 리포트 집중 | 경쟁 제품은 체중·운동·코치로 다기능화 | 단순·명확한 사용 경험 | Product Definition에서 검토 |
| Style별 별도 App (S1 Camera-first, S2 Dashboard) | 조사 제품 모두 단일 App | 사용자 취향별 선택 | 사용자 결정 (Q-13) |

## Risks
| ID | Risk | Evidence | 영향 | 제안 |
|---|---|---|---|---|
| R-01 | **서비스 이름 "SnapCalorie"가 기존 상용 앱과 동일** | S-01, S-02 (Perception Labs, Inc., iOS·Android 출시, 동일 Concept) | 앱 스토어 등록 거절·혼동, 상표 분쟁 가능성 | 공식 이름 변경 검토 (Q-01 재질문). 상표 여부는 법률 확인 필요 (이 조사 범위 밖) |
| R-02 | AI 인식 정확도 한계 | S-17, S-19 | Daily Intake 신뢰도 저하 | 결과 수정·대체 입력 (G-01, G-04) |
| R-03 | AI 사용 비용 | 사진 인식 유료 제품 다수 | 무료 제공 시 운영비 증가 | 비용 한도(BC-04) 확정 |
| R-04 | 포화 시장 | 국내 신규 앱 다수 (S-13, S-14) | 차별성 부족 | Differentiation 검토 |
| R-05 | App Store 로그인·계정 삭제 정책 | S-15 | 심사 거절 | Sign in with Apple, 계정 삭제 요구사항 검토 |

## Open Questions
- 경쟁 제품 로그인 방식(대부분 Unknown) — 앱 설치 확인이 필요하다. 조사 범위를 넘기 때문에 Unknown으로 둔다.
- 경쟁 앱 Android(Google Play) 제공 여부 일부 미확인.
- App Style 분석은 설명·화면 분석 자료 기반이며 실제 화면 이미지 비교가 필요하다 (UI 이미지 디자인 추가 작업 시 수행).
- 결정이 필요한 항목은 `TASKS/TASK-00000001/open-request.md` Q-13 ~ Q-17 참조.

---

## A. Recommendations for Product Definition (사용자 결정 필요)
제품 정의 문서(`product-definition.md`, `scope.md`)는 이 단계에서 수정하지 않는다.

| ID | 제안 | 대상 항목 | 근거 | 결정 질문 |
|---|---|---|---|---|
| PD-01 | 서비스 공식 이름 재검토 | Service Name | R-01 | Q-01, Q-14 |
| PD-02 | App Style 2종(S1 Camera-first Minimal, S2 Dashboard·Analytics)을 App Variant로 확정, S3 Coach·Gamified는 Future | CAP-07, Future Scope | feature-analysis.md 8절 | Q-13 |
| PD-03 | Recognition Result 수정과 대체 입력을 Core Capability(CAP-03 하위)로 포함 | Core Capabilities | G-01, G-04, R-02 | Q-08 |
| PD-04 | 하루 목표 Calorie를 CAP-05에 포함 | Core Capabilities | G-02 | Q-11 |
| PD-05 | Macro 표시를 Recognition Result 범위에 포함 | Scope | G-03 | Q-15 |
| PD-06 | Sign in with Apple(또는 4.8 조건 충족 로그인)과 앱 내 계정 삭제를 In Scope에 추가 | CAP-01, External Systems | S-15, R-05 | Q-16 |
| PD-07 | 체중·건강 연동·바코드·AI 코치는 Out of Scope 유지 | Out of Scope | Out-of-Scope Candidates | (확인만) |
| PD-08 | AI 인식 무료 제공 시 사용 횟수 제한 정책 필요 여부 | Business Constraints | R-03 | Q-17 |

## B. Requirement Candidates (TASK-00000002 ~ 04 입력)
요구사항으로 확정하지 않는다. Use Case·Scenario·요구사항 작성 시 검토한다.

| ID | 분류 | 후보 | 관련 기능 | 근거 |
|---|---|---|---|---|
| RC-01 | Functional | Meal Photo를 촬영하거나 저장된 사진에서 선택해 등록한다 | F-04, F-05 | G-05 |
| RC-02 | Functional | 한 장의 Meal Photo에서 여러 Food Item을 인식한다 | F-06 | G-06 |
| RC-03 | Functional | Recognition Result의 Food Item 종류·양을 수정하면 Calorie를 다시 계산한다 | F-07 | G-01 |
| RC-04 | Functional | 인식 실패·음식 아닌 사진일 때 안내하고 대체 입력(텍스트) 또는 재촬영을 제공한다 | F-06 | G-04 |
| RC-05 | Functional | 하루 목표 Calorie 대비 Daily Intake를 표시한다 | F-10 | G-02 |
| RC-06 | Functional | 월간 화면에서 날짜별 Daily Intake 추이, 목표 달성 일수, Macro 균형, 식사 기록 달력을 제공한다 | F-11 | feature-analysis.md 상세 비교 2 |
| RC-07 | Functional | 앱 안에서 계정을 삭제할 수 있다 | 계정 관리 | S-15 |
| RC-08 | Functional | iOS에서 SNS 로그인 제공 시 App Store 4.8 조건을 충족하는 로그인을 함께 제공한다 | F-01 | S-15 |
| RC-09 | Non-Functional | Recognition Result는 추정값임을 User에게 표시한다 | F-06 | S-17 |
| RC-10 | Non-Functional | 사진 인식 응답 시간 기준 (값 TBD) | F-06 | 경쟁 제품 "instant" 표방 (S-01, S-07) |
| RC-11 | Constraint | 각 App Variant는 하나의 App Style만 적용한다 | CAP-07 | SRC-03 |
| RC-12 | Non-Functional | Meal Photo와 식사 정보는 개인정보로 보호한다 (외부 AI 전송 동의 포함) | F-06 | constraints.md 4절 |

## Glossary Candidates
| 용어 | 정의 후보 | 비고 |
|---|---|---|
| Daily Calorie Goal (하루 목표 Calorie) | User가 설정하는 하루 섭취 Calorie 목표값 | PD-04 채택 시 GLOSSARY.md에 추가 |
| Macro (주요 영양소) | 탄수화물·단백질·지방 | PD-05 채택 시 추가 |
| Manual Entry (수동 입력) | 사진 인식 대신 User가 직접 Food Item을 입력하는 방식 | PD-03 채택 시 추가 |

> 위 용어는 사용자 결정 전이므로 GLOSSARY.md에는 아직 추가하지 않았다. App Style 후보 이름(S1, S2, S3)은 GLOSSARY의 App Style 정의 안에서 사용하는 식별자이다.
