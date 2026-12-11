# Feature Analysis

- 작성 : TASK-00000001 / 조사일 : 2026-12-12
- 기준 : `competitor-matrix.md` (P1 ~ P7), 제품 정의 CAP-01 ~ CAP-08
- 모든 후보는 **Candidate**이며 Requirement로 확정하지 않는다. 확정은 요구사항 정의(TASK-00000004)와 사용자 결정에서 한다.

## Common Capabilities
대부분(과반) 제품이 제공하는 기능.

| Capability | Coverage | 우리 제품 대응 |
|---|---|---|
| Meal Photo 촬영 기록 | 7/7 (일부 유료) | CAP-02 |
| Food Recognition 후 Calorie 표시 | 7/7 | CAP-03 |
| Daily Intake 표시 | 7/7 | CAP-05 |
| Macro(탄수화물·단백질·지방) 표시 | 7/7 (P6 유료) | 정의 없음 → Gap G-03 |
| 하루 목표 Calorie | 5/7 명시 | 정의 없음 → Gap G-02 |
| 사진 외 대체 입력(검색·음성·바코드 중 1개 이상) | 6/7 | 정의 없음 → Gap G-04 |
| 기간 추이 (주·월) | 5/7 | CAP-06 |
| Freemium 구독 모델 | 7/7 | Out of Scope (OUT-09) |

## Advanced Capabilities
상위 제품이 제공하는 고급 기능.
- 한 장의 사진에서 여러 Food Item 동시 인식 (P3, P4)
- Food Item별 종류·양 수정과 영양 자동 재계산 (P4, P1 "Edit any prediction")
- 영양성분표 사진 인식 (P1)
- 장기 추이(3개월·6개월·1년) (P4)
- 건강 데이터 연동 (P1, P3, P4, P6, P7)

## Product-Specific Capabilities
- 연속 기록(Streak)과 Streak 복구 유료 상품 (P2)
- 물 섭취 목표 (P4)
- 혈당·심박 연동 (P7)
- 요일별 Calorie Schedule (P6)

## Emerging Capabilities
- AI 코치·AI 일일 리포트(대화형 피드백) (P4, P7, 국내 신규 앱 다수)
- 음성으로 식사 설명 기록 (P1, P3, P5, P6)
- AI가 사용자 식습관에 맞춰 정확도를 높이는 개인화 (P1 개발사 주장)

---

## 상세 비교

### 1. Meal Photo → Calorie 흐름 (RQ-01)
| 단계 | P1 SnapCalorie | P4 DietCamera | P2 Cal AI |
|---|---|---|---|
| 시작 | 사진 촬영 또는 음성 | 식사 전 사진 1장 또는 저장된 사진 | 사진 촬영 |
| 인식 | 음식·양 추정 | 여러 음식 동시 인식 | 음식·Calorie 추정 |
| 결과 수정 | "Edit any prediction instantly" | 음식 종류·양 개별 수정, 재료 수정 시 자동 재계산 | 개발사 설명 없음 (리뷰상 Macro 조정) |
| 제한 | 기름 추정 어려움 (개발사) | - | 결과 보기에 구독 필요 |

- **Fact**: 2026-07 NIH 연구진 예비 발표 — 사진 기반 앱 4종(MyFitnessPal, Lose It!, Cal AI 등)이 식사당 평균 약 250~345 kcal 과소 추정, 고지방 음식 오차 큼. 연구진은 양을 조정하지 않고 사진 결과만 쓰면 주의하라고 권고.
- **Analysis**: 사진 인식만으로는 정확도 한계가 분명하므로, 결과 수정과 인식 실패 시 대체 입력이 사실상 표준이다.
- **Recommendation**: Q-08(결과 수정·수동 입력)을 **Include 후보**로 사용자 확인.

### 2. 기간별 식생활 습관 (RQ-03)
| 제품 | 제공 형태 |
|---|---|
| P4 | Trends: 1주·1개월·3개월·6개월·1년, Calorie·물·체중, 영양 균형, 식사 기록 목록 |
| P3 | 주별 체중 추이, "실제 습관을 이해하는 상세 리포트" |
| P7 | 주간·월간 체중 변화 통계 |
| P5 | Progress report 다운로드 (유료) |
| P1 | Visual Timeline, 공식 사이트 "Smart Insights - Track trends" |

- **Analysis**: "한 달 식생활 습관"(CAP-06)은 시장에서 **월간 Calorie 추이 + 목표 대비 달성 + 영양(Macro) 균형 + 식사 기록 달력** 조합으로 제공된다. 체중을 함께 보여주는 제품이 많지만 우리 Scope에서는 제외(OUT-07)되어 있다.

### 3. 로그인 방식 (RQ-04)
- **Fact**: 조사한 App Store 페이지 대부분이 로그인 방식을 기재하지 않는다. P4만 "Google Sign-In" 추가를 Release Note에 명시.
- **Analysis**: 설치 없이는 경쟁 제품 로그인 방식을 확정할 수 없다 → Unknown.
- **Recommendation**: iOS App에서 제3자 SNS 로그인을 제공하면 App Store 심사 지침(4.8 Login Services)에 따른 추가 로그인 옵션(예: Sign in with Apple) 의무가 생길 수 있으므로, Q-02 결정 시 함께 확인한다 (출처: sources.md S-15).

### 4. 수익 모델 (RQ-06)
- **Fact**: 전 제품 Freemium 구독. 사진 인식을 유료로 잠그는 그룹(P2, P5, P6)과 무료로 여는 그룹(P1, P4)이 있다.
- **Analysis**: AI 인식은 호출당 비용이 들기 때문에 무료 제공 시 운영 비용 한도(BC-04, TBD)와 직결된다.

---

## Feature Gaps
| ID | Capability | Market Observation | Our Product | Importance | Recommendation | Reason |
|---|---|---|---|---|---|---|
| G-01 | Recognition Result 수정 | 수정 명시 2/4 Direct, 정확도 연구상 필요 | 정의 없음 (Q-08) | High | Requirement 후보로 검토 | 인식 오차가 크므로 Daily Intake 신뢰도에 직접 영향 |
| G-02 | 하루 목표 Calorie | 5/7 | 정의 없음 (Q-11) | High | Requirement 후보로 검토 | "하루 식사량 관리"에 기준값이 필요 |
| G-03 | Macro 표시 | 7/7 | 정의 없음 | Medium | 제품 정의 보완 제안 | 대부분 Calorie와 함께 제공, AI 결과에 포함 가능 |
| G-04 | 사진 인식 실패 시 대체 입력 | 6/7 | 정의 없음 (Q-08) | High | Requirement 후보로 검토 | 인식 실패·음식 아닌 사진 Error Scenario 대응 |
| G-05 | 저장된 사진 가져오기 | 1/7 명시 | 미확정 (F-05) | Medium | Requirement 후보로 검토 | 식사 후 기록하는 사용 습관 대응 |
| G-06 | 다중 Food Item 인식 | 2/7 명시 | Glossary상 Meal에 복수 Food Item 포함 | Medium | 요구사항에서 명시 | 한식(밥·국·반찬) 한 상 사진에 필수적일 가능성 |
| G-07 | 체중 기록·건강 연동 | 5/7 | Out of Scope | Low (현 범위) | Future 유지 | 제품 목적(Calorie 관리)과 거리 있음 |

## Differentiation Candidates
| Candidate | Competitor Coverage | Potential User Value | Complexity | Decision |
|---|---|---|---|---|
| 한식 한 상(여러 반찬) 인식 정확도 | 국내 앱 일부 주장, 검증 자료 없음 | 국내 사용자 기록 부담 감소 | TBD (AI 서비스 선택에 좌우) | Product Definition에서 검토 (Q-12 출시 지역과 연계) |
| 한 달 식생활 습관 리포트에 집중 (체중·운동 등 부가 기능 배제) | 대부분 다기능화 | 단순·명확한 사용 경험 | Low | Product Definition에서 검토 |
| Style별 별도 App (Camera-first / Dashboard) | 0/7 (단일 App 단일 Style) | 사용자 취향별 선택 | Medium (App 2개 유지보수) | 사용자 결정 (Require.md 확정 방침) |
| 사진 인식 무료 제공 | 2/7 | 진입 장벽 낮음 | AI 비용 증가 | 비용 한도 확정 후 검토 |

---

## 8. App Style 분석 (RQ-05)
Require.md SRC-02/03에 따라 기존 앱 UI를 Style 단위로 분류한다. 근거는 App Store 설명과 화면 분석 자료(screensdesign, Secondary)이며 **실제 화면 이미지 비교는 하지 않았다** (UI 이미지 디자인은 추가 작업, SRC-11).

| Style 후보 | 대표 제품 | 특징 (Analysis) | 우리 Scope 적합성 |
|---|---|---|---|
| **S1. Camera-first Minimal** | P1 SnapCalorie, P2 Cal AI | 홈 화면의 핵심 동작이 촬영 버튼. 빈 화면이 첫 식사 촬영으로 유도. 하루 Calorie 링 + 식사 Timeline 위주의 단순 구성 | High — CAP-02~05와 직접 일치 |
| **S2. Dashboard·Analytics** | P3 Foodvisor, P4 DietCamera, P5 MyFitnessPal | 하루 목표 대비 진행, Macro 차트, 기간별(주·월·년) Trend 화면이 중심. 정보 밀도 높음 | High — CAP-05, CAP-06과 일치 |
| **S3. Coach·Gamified** | P7 필라이즈, Ate It, Cal AI Streak, Yazio(Secondary) | AI 코치 대화, 연속 기록·보상, 친근한 캐릭터·문구 | Low — AI 코치·Streak 등 Scope 밖 기능이 Style의 핵심 |

- **Analysis**: S1과 S2는 현재 Scope 기능만으로 각각 일관된 App을 만들 수 있다. S3는 Scope 밖 기능(코칭, 보상)이 있어야 Style이 성립한다.
- **Recommendation**: Require.md 방침(2개 이상이면 Style별 별도 App)에 따라 **S1, S2 두 App Variant**를 후보로 제안하고, S3는 Future로 둔다. 최종 결정은 사용자에게 확인한다 (open-request.md Q-13).

---

## Must Have Candidates
- Meal Photo 촬영 기록 (CAP-02)
- Food Recognition과 Calorie 계산 (CAP-03)
- Recognition Result 확인·수정 (G-01)
- 인식 실패 시 대체 입력 (G-04)
- Daily Intake 표시 (CAP-05)
- 월간 추이 확인 (CAP-06)
- SNS·Email 로그인 (CAP-01)

## Should Have Candidates
- 하루 목표 Calorie 설정 (G-02)
- Macro 표시 (G-03)
- 저장된 사진 가져오기 (G-05)
- 다중 Food Item 인식 (G-06)
- 계정 탈퇴·데이터 삭제 (앱 스토어 정책 대응, 보안 정책 단계에서 확인)

## Could Have Candidates
- 음성 기록, 영양성분표 인식
- 주·연 단위 추이
- 연속 기록(Streak) 표시

## Not Planned Candidates
- 체중 기록, 건강 데이터 연동, 바코드 (OUT-07, OUT-08 유지)
- AI 코치 대화, 혈당·운동 기록
- 구독 결제 (OUT-09 유지)
- Apple Watch·Web App (OUT-01 유지)
