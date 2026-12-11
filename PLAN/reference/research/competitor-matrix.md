# Competitor Matrix

- 작성 : TASK-00000001 / 조사일 : 2026-12-12
- 상태 값 : Yes / No / Limited / Optional / Paid / Unknown
- 출처 : `sources.md` (App Store 개발사 설명·공식 사이트 우선. 리뷰·블로그만 근거인 항목은 Unknown으로 둔다)

## Product Overview Matrix
| ID | Product | Company | Category | 핵심 가치 |
|---|---|---|---|---|
| P1 | SnapCalorie | Perception Labs, Inc. | Direct | 사진·음성으로 검색 없는 기록 |
| P2 | Cal AI | Viral Development LLC | Direct | 사진 한 장 Calorie 추정 |
| P3 | Foodvisor | Foodvisor | Direct | 사진 인식 + 상세 영양 분석 |
| P4 | DietCamera AI | DoingLAB Inc. | Direct (국내) | 다중 음식 인식, 개별 수정, 장기 추이 |
| P5 | MyFitnessPal | MyFitnessPal, Inc. | Indirect | 대형 식품 DB 기반 기록 |
| P6 | Lose It! | FitNow, Inc. | Indirect | 감량 계획·Calorie Budget |
| P7 | 필라이즈 | (주)필라이즈 | Reference (국내) | AI 코치 중심 관리 |
| P8 | 범용 AI Chatbot / 수기 기록 | - | Alternative | 즉석 질의 / 직접 기록 |

## Platform Matrix
| Platform | P1 | P2 | P3 | P4 | P5 | P6 | P7 |
|---|---|---|---|---|---|---|---|
| iOS | Yes (17.0+) | Yes (18.0+) | Yes (17.0+) | Yes (16.0+) | Yes | Yes (18.0+) | Yes (15.0+) |
| Android | Yes | Unknown | Unknown | Unknown | Yes | Unknown | Unknown |
| Apple Watch | No | Yes | Yes | No | Unknown | Yes | Yes |
| Web | Unknown | Unknown | Unknown | Unknown | Yes | Unknown | Unknown |
| 한국어 | No | Unknown | Unknown | Yes | Unknown | Unknown | Yes |

> Android "Unknown"은 이 조사에서 Google Play 페이지를 확인하지 않았다는 뜻이며 미지원을 의미하지 않는다.

## Feature Matrix
Capability는 GLOSSARY 공식 용어로 정규화했다.

| Capability (정규화) | P1 | P2 | P3 | P4 | P5 | P6 | P7 |
|---|---|---|---|---|---|---|---|
| Meal Photo 촬영 기록 | Yes | Paid | Yes | Yes | Paid | Paid | Yes |
| 저장된 사진 가져오기 | Unknown | Unknown | Unknown | Yes | Unknown | Unknown | Unknown |
| 한 사진 다중 Food Item 인식 | Unknown | Unknown | Yes | Yes | Unknown | Unknown | Unknown |
| Recognition Result 수정 | Yes | Unknown | Unknown | Yes | Unknown | Unknown | Unknown |
| 텍스트 검색 기록 | Limited | Unknown | Yes | Unknown | Yes | Yes | Yes |
| 음성 기록 | Yes | Unknown | Yes | Unknown | Paid | Paid | Unknown |
| 바코드 / 영양성분표 | Yes (성분표) | Unknown | Yes | Unknown | Paid | Paid | Unknown |
| 하루 목표 Calorie | Yes | Unknown | Unknown | Yes | Yes | Yes | Yes |
| Daily Intake 표시 | Yes | Yes (Secondary) | Yes | Yes | Yes | Yes | Yes |
| 기간 추이 (주·월 이상) | Limited (Timeline) | Unknown | Yes | Yes (1주~1년) | Paid (Report) | Yes | Yes (주·월) |
| Macro(탄단지) | Yes | Yes | Yes | Yes | Yes | Paid | Yes |
| 체중 기록 | Unknown | Unknown | Yes | Yes | Unknown | Yes | Yes |
| 건강 데이터 연동 | Yes (HealthKit) | Unknown | Yes (Apple Health) | Yes (Health Connect) | Unknown | Paid (HealthKit, Google Fit) | Yes (Apple 건강, 삼성헬스) |
| AI 코치 / 리포트 | Unknown | Unknown | Limited | Limited (무료 1회/일) | No | No | Yes |
| 연속 기록(Streak) | Unknown | Yes | Unknown | Unknown | Unknown | Unknown | Unknown |

## Deployment Matrix
| 항목 | 전 제품 공통 |
|---|---|
| 형태 | Mobile App + 사업자 Cloud (SaaS). Self-hosted / On-Premise 제공 제품 없음 |
| Offline 지원 | 공식 설명에서 확인 불가 (Unknown) |
| Multi Tenant | 해당 없음 (개인 사용자 대상) |

## Integration Matrix
| Integration | P1 | P3 | P4 | P6 | P7 |
|---|---|---|---|---|---|
| Apple HealthKit | Yes | Yes | Unknown | Paid | Yes |
| Google Health Connect / Fit | Unknown | Unknown | Yes | Paid (Google Fit) | Unknown |
| 삼성헬스 | Unknown | Unknown | Unknown | Unknown | Yes |
| SNS 로그인 | Unknown | Unknown | Yes (Google) | Unknown | Unknown |

> 로그인 방식은 App Store 설명에 거의 기재되지 않아 대부분 Unknown이다. 앱 설치 확인이 필요하다 (market-findings.md Open Questions).

## Pricing Matrix
조사일 2026-12-12, App Store US/KR 표기 기준. 지역·시점·A/B 테스트에 따라 달라진다.

| Product | Free Plan | 유료 Plan | Pricing Unit | Free Trial | 사진 인식 무료 여부 |
|---|---|---|---|---|---|
| P1 SnapCalorie | Yes ("Core features are completely free") | Premium: Monthly $19.99, Annual $149.00 외 | Per User 구독 | Unknown | Yes |
| P2 Cal AI | 다운로드만 무료 | IAP $2.99 ~ $39.99 (등급명 미표기) | Per User 구독 | Unknown | No (구독 필요) |
| P3 Foodvisor | Yes | Premium $14.99 ~ $89.99 (기간별) | Per User 구독 | Yes (Trial 상품) | Limited (Secondary) |
| P4 DietCamera | Yes | Premium 1개월 $1.99, 1년 $5.99 | Per User 구독 | Unknown | Yes |
| P5 MyFitnessPal | Yes (기본 기록) | Premium $79.99/년, Premium+ $99.99/년 · $24.99/월 | Per User 구독 | 7일 | No (Premium) |
| P6 Lose It! | Yes (Basic) | Premium 연 $39.99 등, Lifetime 상품 | 구독 + Lifetime | Unknown | No (Premium) |
| P7 필라이즈 | Yes | 플러스 월 ₩15,900, 연 ₩66,900 ~ ₩83,500 | Per User 구독 | Unknown | Unknown |
