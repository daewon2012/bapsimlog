# Android·iOS 인앱 결제 도입 가이드 — 밥심로그 (BapsimLog)

- 작성일 : 2026-12-12 (수수료·정책은 이 날짜 기준. 자주 바뀌므로 도입 시점에 공식 문서로 다시 확인한다)
- 대상 : 밥심로그 Mobile App (Flutter 3.32.0, Android·iOS) + Server System
- 성격 : 참고 문서. **결제는 현재 Out of Scope(OUT-09)** 이다. 도입을 결정하면 제품 정의·요구사항 단계에 반영한다.

---

## 1. 한눈에 보기

| 항목 | 요약 |
|---|---|
| 무엇을 파나 | 디지털 기능(프리미엄 구독)이므로 **스토어 인앱 결제(IAP)가 원칙**이다. 카드 결제 화면을 직접 붙일 수 없다 (예외는 4절). |
| 상품 형태 | 밥심로그에는 **자동 갱신 구독(월·연)** 이 적합하다. |
| 수수료 | Apple 15% (Small Business Program) / Google 구독 10% + 청구 수수료(지역별). 한국은 2026년 말 개편 중 (3절). |
| 구현 선택 | ① Flutter 공식 `in_app_purchase` + 자체 Server 검증 ② **RevenueCat**(`purchases_flutter`) — 1인 개발에는 ② 권장 (6절). |
| 꼭 필요한 Server 작업 | 영수증 검증, 스토어 알림 수신, User별 권한(Entitlement) 저장 (8절). |
| 가장 놓치기 쉬운 것 | iOS **구매 복원 버튼**, 구독 조건 고지, Android **구매 승인(acknowledge) 3일 규칙**, Flutter 3.32 버전 호환 (7·9절). |

---

## 2. 상품 유형

| 유형 | Apple 명칭 | Google 명칭 | 밥심로그 예 | 적합성 |
|---|---|---|---|---|
| 소모성 | Consumable | Consumable (일회성) | AI 인식 추가 10회권 | 가능 (Q-17 횟수 제한과 연계) |
| 비소모성 | Non-Consumable | Non-consumable (일회성) | 광고 제거 평생권 | 가능 |
| 자동 갱신 구독 | Auto-Renewable Subscription | Subscription (Base plan + Offer) | 프리미엄 월/연 구독 | **권장** |
| 비갱신 구독 | Non-Renewing Subscription | (해당 없음, 일회성으로 구현) | 3개월 이용권 | 비권장 (만료 관리를 직접 해야 함) |

- 조사한 경쟁 앱은 모두 **Freemium + 자동 갱신 구독** 모델이다 (`PLAN/reference/research/competitor-matrix.md` Pricing Matrix).
- Google은 구독을 **구독 → Base plan(월·연) → Offer(무료 체험·할인)** 3단 구조로 만든다. Apple은 **구독 그룹** 안에 월·연 상품을 두고, 그룹 안에서는 한 번에 하나만 구독된다.

---

## 3. 수수료 (2026-12-12 기준)

### 3.1 Apple App Store
| 조건 | 수수료 | 근거 |
|---|---|---|
| 표준 | 30%, 구독은 2년 차부터 15% | Apple |
| **App Store Small Business Program** (연 매출 100만 달러 이하, 가입 신청 필요) | **15%** (구독 첫해 포함) | S-P03 |
| 한국 제3자 결제 사용 시 | 26% (2022년 발표 수치) | S-P07 — 현재 요율은 재확인 필요 |

- 1인 개발자는 **Small Business Program에 반드시 가입**한다 (App Store Connect에서 신청, 자동 적용 아님).
- EU는 2026년 8월 별도 체계가 발표되었으나 출시 지역과 관계없으면 무시해도 된다.

### 3.2 Google Play
2026년 3월 Google이 **서비스 수수료와 청구 수수료(billing fee)를 분리**하는 개편을 발표했고 지역별로 순차 적용 중이다.

| 구분 | 새 체계 (적용 지역) | 기존 체계 (미적용 지역) |
|---|---|---|
| 자동 갱신 구독 | 서비스 수수료 10% + Google 결제 사용 시 청구 수수료 | 15% |
| 연 매출 첫 100만 달러 | 10% | 15% |
| 청구 수수료 | 미국·영국·EEA 5% (호주·일본 포함 표기도 있음). **한국 요율은 공식 미공개** | 없음 |
| 대체 결제·외부 웹 링크 | 청구 수수료 미적용 | 한국: 대체 결제 시 서비스 수수료 4%p 감면 |

- **한국 적용 시점**: Google 한국 블로그 "12월 31일까지: 한국, 일본" (2026-03-24 게시). 조사일 현재 Help Center에는 아직 한국이 새 체계로 표기되지 않았다 → **출시 직전에 Play Console 수수료 페이지로 확인**.
- 2026-10-28 방송미디어통신위원회가 구글·애플에 외부결제 허용과 수수료 체계 개선을 명령하고 과징금을 부과했다 (S-P08). 한국 규정은 계속 바뀌는 중이다.

### 3.3 실제 수령액 예시 (월 4,900원 구독, 부가세·환율 무시한 단순 계산)
| 스토어 | 수수료 가정 | 개발자 수령 |
|---|---|---|
| Apple (Small Business) | 15% | 약 4,165원 |
| Google (새 체계, 청구 수수료 5% 가정) | 10% + 5% | 약 4,165원 |
| Google (기존 체계) | 15% | 약 4,165원 |
| RevenueCat 사용 시 (월 추적 매출 $2,500 초과분부터) | 추가 1% | 약 4,116원 |

> 실제로는 스토어가 국가별 부가가치세를 먼저 처리하므로 수령액이 더 적다. 세무 처리는 10절 참조.

### 3.4 Apple·Google 외 결제 서비스 비교
**결론**: 한국에서 앱 안에 다른 결제 서비스(대체 결제)를 붙여도 **스토어 수수료(4%p 감면)와 결제 업체 수수료를 모두** 내므로 비용이 줄지 않는다. 수수료를 실제로 줄이는 방법은 앱 밖 **웹 결제**뿐이다.

#### 국내 PG사 (카드 결제 대행)
| 업체 | 카드 수수료 | 가입비·관리비 | 비고 |
|---|---|---|---|
| 토스페이먼츠 | 일반 3.4% | 가입비 22만 원, 연관리비 11만 원 | 공식 요금표 (S-P13). 개발 편의성 높다는 평가 |
| NHN KCP | 1.8 ~ 3.4% (부가세 별도) | 연관리비 면제 사례 있음 | 해외 카드에 강점. 게시 시점 불명확 (S-P15) |
| 나이스페이먼츠 | 약 3.2% | 연관리비 면제 사례 있음 | PG 중개사 블로그 기준 (S-P14) |
| KG이니시스 | 공개 요율 미확인 | 가입비 평균 약 22만 원 | 직접 문의 필요 |

- 신규 사업자는 **일반 등급** 요율로 시작하고, 연 매출 30억 원 이하이면 6개월 단위 심사 후 영세·중소 우대 수수료가 적용될 수 있다.
- 정기결제(구독) 전용 요율은 공개 자료가 없다 → 계약 시 확인.

#### 해외 결제 서비스
| 업체 | 수수료 | 특징 |
|---|---|---|
| Paddle | 5% + 50¢ (국가별 추가 요금 없음) | 판매자 역할 대행(Merchant of Record): 각국 세금 신고·환불 처리 포함. 웹 판매용 (S-P16) |
| Lemon Squeezy | 5% + 50¢ (해외 거래 +1.5% 자료 있음, 미검증) | Stripe 인수 후 서비스 지속 여부 불확실 보도 (S-P17) |
| Stripe | 한국 요율 미확인 | 한국 법인 없이 국내 카드·간편결제 수납 가능 (S-P18) |

#### 앱 안 결제 실제 비용 (한국 대체 결제 기준)
| 방식 | 스토어 수수료 | 결제 업체 수수료 | 합계 (대략) |
|---|---|---|---|
| Apple 인앱 결제 (Small Business Program) | 15% | - | **15%** |
| Apple + 국내 PG (대체 결제) | 26% (표준 30% − 4%p) | 약 3.4% | **약 29%** |
| Google 인앱 결제 (기존 체계) | 15% | - | **15%** |
| Google + 국내 PG (대체 결제) | 11% (15% − 4%p) | 약 3.4% | **약 14%** |
| 웹사이트 결제 (앱 밖) | - | PG 3.4% 또는 Paddle 5% + 50¢ | **약 3.4 ~ 10%** |

- Apple 26%는 2022년 발표 수치다 (S-P07, S-P19). 2026-10 방송미디어통신위원회가 대체 결제 26% 부과를 문제 삼아 시정을 명령했으므로 **요율이 바뀔 수 있다** (S-P08, S-P20). Small Business Program 가입자의 대체 결제 요율은 확인하지 못했다.
- Apple은 대체 결제 구매에 대해 환불·구매 내역·구독 관리를 지원하지 않는다 → 모두 직접 처리해야 한다 (S-P19).
- 앱 안에서 웹 결제로 안내하는 링크는 국가별 정책 제한이 있고, 한국은 시정명령 이후 허용 범위가 바뀌는 중이다.

**권장**: 앱 안 결제는 스토어 결제로 시작한다. 웹 결제는 매출이 생긴 뒤 정책 변화를 보고 추가로 검토한다 (PAY-08).

---

## 4. 반드시 지켜야 할 스토어 정책

| 정책 | 내용 | 밥심로그 영향 |
|---|---|---|
| 디지털 상품은 인앱 결제 | Apple 3.1.1, Google Payments 정책. 앱 안의 기능·구독 판매는 스토어 결제 사용 | 직접 PG(카드 결제) 화면 불가 |
| 예외: 한국 대체·외부 결제 | 한국 법(2021 전기통신사업법 개정)에 따라 대체 결제·외부 링크 허용. 별도 신청·고지 화면·수수료 조건 있음 | 1인 개발에는 실익 적음 (PG 계약·정산 부담). **스토어 결제만 사용 권장** |
| 구독 조건 고지 (Apple 3.1.2) | 구매 화면에 가격, 기간, 자동 갱신 여부, 해지 방법, 이용약관·개인정보처리방침 링크 표시 | Paywall 화면 설계에 포함 |
| 구매 복원 | iOS는 "구매 복원" 버튼 필수 | 설정 또는 Paywall 화면 |
| 계정 삭제 | 계정 삭제해도 구독은 스토어에서 계속 결제됨 → 해지 방법 안내 필요 | Q-16과 연계 |
| 무료 체험 표시 | 체험 종료 후 결제 금액·시점 명확히 고지 | Paywall 문구 |

---

## 5. 전체 구조

```mermaid
sequenceDiagram
    actor U as User
    participant A as 밥심로그 App
    participant S as App Store / Google Play
    participant B as 밥심로그 Server
    participant D as Postgres

    U->>A: 프리미엄 구독 선택
    A->>S: 상품 조회·구매 요청 (Account ID 연결값 포함)
    S-->>U: 스토어 결제 화면 (Face ID / Google 결제)
    S-->>A: 구매 결과 (Transaction / Purchase Token)
    A->>B: 구매 정보 전달
    B->>S: 영수증 검증 (App Store Server API / Play Developer API)
    S-->>B: 구독 상태·만료일
    B->>D: Entitlement 저장 (User, 상품, 만료일, 상태)
    B-->>A: 프리미엄 활성화
    A->>S: (Android) 구매 승인 acknowledge / (iOS) finishTransaction
    Note over S,B: 이후 갱신·해지·환불은 스토어가 Server로 알림
    S->>B: App Store Server Notifications V2 / Play RTDN(Pub/Sub)
    B->>D: Entitlement 갱신
```

**핵심 원칙**
- 프리미엄 여부의 **최종 판단은 Server의 Entitlement** 로 한다. App이 받은 구매 결과만 믿지 않는다 (위변조 방지).
- 구매 시 스토어에 우리 **Account 식별값**을 함께 넘긴다 — Apple `appAccountToken`(UUID), Google `obfuscatedAccountId`. 그래야 스토어 알림이 어느 User의 것인지 연결된다.
- App은 실행 시 Server에 Entitlement를 조회해 화면을 결정한다.

---

## 6. 구현 방식 선택

| 항목 | A. `in_app_purchase` (Flutter 공식) + 자체 Server | B. RevenueCat (`purchases_flutter`) |
|---|---|---|
| App 코드 | 플랫폼별 차이 처리 필요 (StoreKit 2 / Play Billing) | 공통 API 하나 |
| Server 검증 | **직접 구현** (Apple JWT 검증, Google API, 알림 수신) | RevenueCat이 처리. 우리 Server는 Webhook만 수신 |
| 구독 상태 관리 | 갱신·유예·보류·환불 상태 전이 직접 구현 | 제공 |
| Paywall·가격 실험 | 직접 구현 | 원격 Paywall·실험 기능 제공 |
| 비용 | 무료 | 월 추적 매출 $2,500까지 무료, 초과 시 매출의 1% |
| 외부 의존 | 없음 | RevenueCat 서비스 (장애·정책 변경 영향) |
| 개발 기간 (추정) | 길다 (Server 작업이 대부분) | 짧다 |

**권장: B. RevenueCat**
- 1인 개발에서 가장 어렵고 실수가 잦은 부분(영수증 검증, 구독 상태 전이, 두 스토어 알림 처리)을 맡길 수 있다.
- 매출이 작을 때는 무료이고, 커지면 1%만 낸다.
- `PLAN/Flutter_사양.md`도 인앱 결제에 RevenueCat을 추천했다.
- 나중에 A로 옮길 수 있도록 **Server Entitlement 테이블은 우리 DB에 유지**한다 (RevenueCat Webhook으로 동기화).

### 6.1 Flutter 3.32.0 호환 주의
- Flutter 공식 `in_app_purchase_storekit` 0.4.9부터 **Flutter 3.38 이상**이 필요하다 (pub.dev changelog). 프로젝트는 Flutter 3.32.0이므로 **0.4.8 이하로 고정**하거나 Flutter 업그레이드를 검토해야 한다.
- `purchases_flutter`의 최소 Flutter 버전도 도입 시 pub.dev에서 확인한다 (이 문서 작성 시 미확인).

---

## 7. 플랫폼별 준비 작업

### 7.1 iOS (App Store Connect)
| 순서 | 작업 | 비고 |
|---|---|---|
| 1 | Apple Developer Program 가입 (연회비) | 개인 또는 법인 |
| 2 | **Paid Apps Agreement** 서명, 세금·은행 정보 입력 | 완료 전에는 상품 조회가 안 됨 (가장 흔한 막힘) |
| 3 | **Small Business Program** 신청 | 15% 적용 |
| 4 | 구독 그룹 생성 → 월·연 상품 등록 (Product ID, 가격, 현지화 이름·설명, 심사용 스크린샷) | Product ID는 바꿀 수 없으니 규칙을 정한다 (예: `bapsimlog.premium.monthly`) |
| 5 | 무료 체험(Introductory Offer) 설정 | 선택 |
| 6 | In-App Purchase Key(.p8) 발급 | Server의 App Store Server API 호출용. **Secret으로 관리** |
| 7 | App Store Server Notifications V2 URL 등록 (Production·Sandbox) | RevenueCat 사용 시 RevenueCat URL |
| 8 | Xcode: In-App Purchase Capability 추가, StoreKit Configuration 파일로 로컬 테스트 | iOS 빌드에는 macOS 필요 (constraints.md) |
| 9 | Sandbox 테스터 계정으로 실제 결제 흐름 테스트, TestFlight 테스트 | Sandbox에서는 구독 주기가 몇 분 단위로 짧아짐 |
| 10 | 첫 상품은 **앱 버전과 함께 심사 제출** | 상품만 따로 승인받을 수 없음 (첫 회) |

### 7.2 Android (Google Play Console)
| 순서 | 작업 | 비고 |
|---|---|---|
| 1 | Google Play 개발자 계정 (일회성 등록비) | 개인 계정은 비공개 테스트 요건 확인 필요 |
| 2 | **결제 프로필(판매자 계정)** 생성, 세금·은행 정보 | 없으면 상품 생성 불가 |
| 3 | 앱에 Billing 권한 포함된 빌드를 **테스트 트랙(내부 테스트)에 업로드** | 업로드 전에는 상품 생성·테스트 불가 |
| 4 | 구독 생성 → Base plan(월·연) → Offer(무료 체험) | 가격은 국가별 자동 환산 가능 |
| 5 | **Play Billing Library 버전 확인** | 공식 FAQ: PBL 7은 2026-08-31(연장 2026-11-01), PBL 8은 2027-08-31 기한. 신규 앱·업데이트는 지원 버전 이상 필수 (문서 간 표기 차이 있음 → 도입 시 재확인) |
| 6 | Google Cloud 프로젝트에 **서비스 계정** 생성 → Play Console 권한 부여 | Server의 Play Developer API 호출용. **Secret(JSON 키) 관리** |
| 7 | **Real-time developer notifications** 설정 (Cloud Pub/Sub Topic) | RevenueCat 사용 시 RevenueCat 안내대로 연결 |
| 8 | 라이선스 테스터 등록 → 실제 카드 청구 없이 테스트 | 테스트 구독은 갱신 주기가 짧음 |
| 9 | **구매 승인(acknowledge)**: 구매 후 3일 안에 승인하지 않으면 자동 환불 | `in_app_purchase` 직접 사용 시 반드시 구현 |

---

## 8. Server 측 작업 (자체 구현 또는 RevenueCat Webhook 수신)

### 8.1 필요한 기능
| 기능 | 설명 |
|---|---|
| 구매 검증 | App이 보낸 Transaction(iOS) / Purchase Token(Android)을 스토어 API로 확인 |
| Entitlement 관리 | User별 프리미엄 여부, 상품, 시작·만료일, 상태, 스토어 구분 저장 |
| 알림 수신 Endpoint | 스토어(또는 RevenueCat) 알림 수신 → 서명 검증 → 상태 갱신. 중복 알림에 안전하게(멱등) 처리 |
| 상태 조회 API | App이 프리미엄 여부를 묻는 API |
| 기능 제한 | 프리미엄 기능(예: AI 인식 무제한) 요청 시 Server가 Entitlement 확인 |

### 8.2 구독 상태 (Server가 처리해야 하는 경우)
```mermaid
stateDiagram-v2
    [*] --> Trial: 무료 체험 시작
    [*] --> Active: 구매
    Trial --> Active: 체험 종료 후 첫 결제
    Trial --> Expired: 체험 중 해지
    Active --> Active: 자동 갱신
    Active --> GracePeriod: 갱신 결제 실패
    GracePeriod --> Active: 결제 수단 복구
    GracePeriod --> OnHold: 유예 기간 종료 (Google 계정 보류 / Apple Billing Retry)
    OnHold --> Active: 복구
    OnHold --> Expired: 복구 기간 종료
    Active --> Canceled: 사용자 해지 (기간 끝까지 이용 가능)
    Canceled --> Active: 재구독
    Canceled --> Expired: 기간 종료
    Active --> Revoked: 환불
    Expired --> [*]
    Revoked --> [*]
```
- **GracePeriod 동안은 프리미엄 유지**, OnHold부터 제한한다 (스토어 권장 방식).
- 환불(Revoked)은 즉시 제한한다.

### 8.3 Secret 관리
- Apple In-App Purchase Key(.p8), Google 서비스 계정 JSON, RevenueCat Secret API Key, Webhook 인증값은 **`env.test.local`, `env.pub.local`에만 둔다** (AGENTS.md 규칙). 코드·문서·로그에 남기지 않는다.
- Test Host는 Sandbox, Pub Host는 Production 설정을 사용한다.
- 스토어 알림은 외부에서 Server로 들어오므로 **Server에 외부 HTTPS 접근 경로가 필요**하다. Test·Stage Host는 내부망이므로 알림 수신 테스트 방법을 별도로 정해야 한다 (확인 필요).

---

## 9. 테스트 계획 요약

| 단계 | iOS | Android |
|---|---|---|
| 로컬 | StoreKit Configuration 파일 (Xcode, 네트워크 없이) | - |
| 실제 스토어 Sandbox | Sandbox 테스터 계정 | 라이선스 테스터 + 내부 테스트 트랙 |
| 베타 | TestFlight | 비공개 테스트 트랙 |

**필수 시나리오**
1. 신규 구매 → 프리미엄 활성화
2. 앱 재설치·기기 변경 후 **구매 복원**
3. 자동 갱신 (Sandbox 단축 주기)
4. 해지 → 기간 끝까지 유지 → 만료
5. 갱신 결제 실패 → 유예 기간 → 복구 / 만료
6. 환불 → 즉시 제한
7. 결제 중 취소, 네트워크 끊김, 결제 대기(Pending — Android 현금 결제 등)
8. 같은 스토어 계정에 다른 밥심로그 Account로 로그인했을 때 처리
9. 계정 삭제 시 구독 해지 안내 표시

---

## 10. 한국 법·세무 체크리스트 (전문가 확인 필요)

| 항목 | 내용 | 상태 |
|---|---|---|
| 사업자 등록 | 유료 판매 시 개인사업자 등록 필요 여부 | 세무사 확인 필요 |
| 통신판매업 신고 | 앱 마켓을 통한 판매에 신고가 필요한지 | 확인 필요 |
| 부가가치세 | 스토어가 한국 소비자 거래의 부가세를 처리하는 범위, 개발자 신고 의무 | 세무사 확인 필요 |
| 해외 수입 신고 | Apple·Google 정산금(외화) 수입 처리 | 세무사 확인 필요 |
| 전자상거래법 | 청약 철회, 구독 해지 방법 고지, 무료 체험 후 유료 전환 사전 고지 | 확인 필요 |
| 이용약관·개인정보처리방침 | 유료 서비스 조항, 결제 정보 처리 위탁(스토어·RevenueCat) 기재 | 작성 필요 |

---

## 11. 밥심로그 적용 시 결정할 사항

| ID | 결정 사항 | 관련 |
|---|---|---|
| PAY-01 | 결제를 1차 출시 범위에 포함하는가? (현재 OUT-09) | Q-10, Future Scope |
| PAY-02 | 무료·프리미엄 경계 (예: 무료 하루 AI 인식 N회, 프리미엄 무제한 + 월간 상세 리포트) | Q-17 |
| PAY-03 | 가격 (월·연), 무료 체험 기간 | 경쟁 앱: 연 $5.99 ~ $149, 국내 필라이즈 연 ₩66,900 이상 |
| PAY-04 | 구현 방식: RevenueCat(권장) / 자체 구현 | 6절 |
| PAY-05 | 판매 국가 (한국만 / 전 세계) | Q-12 |
| PAY-06 | Style별 App(S1·S2·S3) 간 구독 공유 여부 — 앱이 다르면 스토어 상품도 별도이므로 공유하려면 Server Entitlement 기준 설계 필요 | Q-13 답변 (3개 앱 개발) |
| PAY-07 | 스토어 알림 수신을 위한 외부 접근 경로 (Pub Host 공개 HTTPS) | 배포 설계 |
| PAY-08 | 웹 결제(앱 밖 구독) 추가 여부와 시점 | 3.4절 |

---

## 12. 도입 작업 순서 (TASK 후보)

결제를 범위에 넣기로 결정하면 아래 순서로 TASK를 만든다. (지금 TASKS.md에는 추가하지 않았다)

```mermaid
flowchart TB
    A["1. 사업·세무 준비<br/>사업자등록, 스토어 계약·결제 프로필"] --> B["2. 스토어 상품 등록<br/>구독 그룹 / Base plan, 테스터"]
    B --> C["3. Server Entitlement<br/>저장·조회 API"]
    C --> D["4. 결제 연동<br/>RevenueCat Webhook 또는 스토어 알림"]
    D --> E["5. App Paywall·구매·복원<br/>(구독 고지 문구 포함)"]
    E --> F["6. 프리미엄 기능 제한 적용<br/>(AI 인식 횟수 등)"]
    F --> G["7. Sandbox 시나리오 테스트<br/>(9절 1~9)"]
    G --> H["8. 심사 제출<br/>(앱 버전 + 첫 상품)"]
```

---

## 13. 출처 (Accessed 2026-12-12)

| ID | 자료 | URL |
|---|---|---|
| S-P01 | Google Play 서비스 수수료 (Play Console Help) | https://support.google.com/googleplay/android-developer/answer/112622 |
| S-P02 | Google 한국 블로그 — 선택과 개방성을 위한 새로운 정책 (2026-03-24) | https://blog.google/intl/ko-kr/products/android-play-hardware/a-new-era-for-choice-and-openness-kr/ |
| S-P03 | App Store Small Business Program | https://developer.apple.com/app-store/small-business-program/ |
| S-P04 | Android Developers Blog — Expanded billing choice and lower fees (2026-06-24) | https://developer.android.com/blog/posts/expanded-billing-choice-and-lower-fees-on-google-play |
| S-P05 | Play Billing Library deprecation FAQ | https://developer.android.com/google/play/billing/deprecation-faq |
| S-P06 | App Review Guidelines (3.1.1, 3.1.2, 4.8, 5.1.1) | https://developer.apple.com/app-store/review/guidelines/ |
| S-P07 | 애플 제3자 결제 허용, 수수료 26% (이코노미스트, 2022) | https://economist.co.kr/article/view/ecn202207030017 |
| S-P08 | 방미통위 구글·애플 제재 보도 (경향신문, 2026-10-28) | https://khan.co.kr/article/202610281631001 |
| S-P09 | 구글 플레이 12월부터 국내 수수료 인하 보도 (2026-06-29) | https://v.daum.net/v/20260629170503806 |
| S-P10 | RevenueCat Pricing | https://www.revenuecat.com/pricing |
| S-P11 | in_app_purchase_storekit changelog (Flutter 3.38 요구) | https://pub.dev/packages/in_app_purchase_storekit/changelog |
| S-P12 | in_app_purchase README | https://flutter.googlesource.com/mirrors/packages/+/HEAD/packages/in_app_purchase/in_app_purchase/README.md |
| S-P13 | 토스페이먼츠 이용요금 | https://www.tosspayments.com/about/service/fee |
| S-P14 | 포트원 2026 PG사 비교 | https://blog.portone.io/opi_pg-comparison2026/ |
| S-P15 | 고도몰 PG 정산 안내 | https://www.godo.co.kr/main/blog/23/payment-gateway-calculate-sattlement-1091 |
| S-P16 | Paddle Pricing | https://www.paddle.com/pricing |
| S-P17 | Paddle vs Lemon Squeezy (Rework, 2026) | https://resources.rework.com/tools/billing-revenue/paddle-vs-lemon-squeezy |
| S-P18 | Stripe – South Korean payment methods | https://docs.stripe.com/payments/countries/korea |
| S-P19 | Apple – Distributing apps using a third-party payment provider in South Korea | https://developer.apple.com/support/storekit-external-entitlement-kr |
| S-P20 | MacRumors – South Korea rules against Apple (2026-10-28) | https://macrumors.com/2026/10/28/south-korea-rules-against-apple/ |
