1인 개발자가 다이어트 앱을 개발한다면 **Flutter + Dart를 기반으로 Android와 iOS를 동시에 개발하는 방식**을 가장 추천합니다.

이미 Flutter, Python, PostgreSQL, FastAPI 개발 경험이 있으므로 새로운 기술을 도입하기보다는 기존 기술을 최대한 활용하는 것이 개발 비용과 장기적인 유지보수 측면에서 유리합니다.

특히 Claude Code, Codex 같은 AI 개발 도구를 적극적으로 활용한다는 전제에서 비교하겠습니다.

## **1. 모바일 앱 개발 플랫폼 비교**

| 플랫폼                  | 개발 언어      | Android | iOS    | 개발 효율 | 추천도   |
| -------------------- | ---------- | ------- | ------ | ----- | ----- |
| Flutter              | Dart       | 지원      | 지원     | 매우 높음 | ★★★★★ |
| React Native         | TypeScript | 지원      | 지원     | 매우 높음 | ★★★★☆ |
| Kotlin Multiplatform | Kotlin     | 지원      | 지원     | 높음    | ★★★★☆ |
| Android Native       | Kotlin     | 지원      | 미지원    | 보통    | ★★★☆☆ |
| iOS Native           | Swift      | 미지원     | 지원     | 보통    | ★★★☆☆ |
| .NET MAUI            | C#         | 지원      | 지원     | 높음    | ★★★☆☆ |
| Ionic / Capacitor    | TypeScript | 지원      | 지원     | 높음    | ★★★☆☆ |
| PWA                  | TypeScript | 지원      | 제한적 지원 | 매우 높음 | ★★☆☆☆ |

다이어트 앱은 일반적인 업무용 앱과 달리 카메라, 건강 데이터, 푸시 알림, 위젯, 오프라인 저장소 등 모바일 OS의 기능을 활용할 가능성이 높습니다. 따라서 웹 기반 앱보다는 모바일 앱 개발 프레임워크를 추천합니다.

## **2. Flutter와 React Native 비교**

실질적으로 1인 개발자라면 이 두 가지 플랫폼을 중심으로 선택하는 것이 좋습니다.

| 비교 항목               | Flutter          | React Native + Expo |
| ------------------- | ---------------- | ------------------- |
| 언어                  | Dart             | TypeScript          |
| UI 렌더링              | 자체 렌더링 엔진        | 네이티브 UI 기반          |
| 디자인 자유도             | 매우 높음            | 높음                  |
| Android/iOS 디자인 일관성 | 매우 높음            | 높음                  |
| 그래프 및 애니메이션         | 매우 우수            | 우수                  |
| AI 코드 생성            | 우수               | 매우 우수               |
| 라이브러리 생태계           | 풍부               | 매우 풍부               |
| 웹 서비스 코드 재사용        | 제한적              | 상대적으로 유리            |
| 네이티브 기능 연동          | Platform Channel | Native Module       |
| 장기 유지보수             | 우수               | 우수                  |
| 기존 개발 경험 활용         | 매우 높음            | 높음                  |

### **Flutter를 추천하는 이유**

다이어트 앱은 데이터 입력 기능뿐만 아니라 사용자에게 데이터를 시각적으로 전달하는 기능이 중요합니다.

[Weight Tracker by Taras Dymnov on Dribbble](https://images.openai.com/static-rsc-4/LUOlHraG7AL67wARyeOD0TXNSiZWz5vD-LuRy7jP7z8JDGtUx-WTX8zviXhF2KiM26JgKzE7JCwhxV_TAn9GLBV-7JvYUUezAyhr0Wloc3QXthOdDu9-KB7FFbiv-VMm2wFGndpjxQeH1kVcbR3vf-wVd9_lwYsNMsQh24yLCJs?purpose=inline)

체중 변화 추적

[Health Diet App Mobile UI/UX by Ailsa Salsabila for Orenji Studio on Dribbble](https://images.openai.com/static-rsc-4/YxAr1aVIViuG0SHmxMI_ZDKtSsv1xddaxJZDvzBbl2k92NUp8QZoqoeuly2OEEg0_sq3QKAeGZ8RBEHX4UKpUpiwLV-fNFYRK9QFPyK4RwvX_e2bSkKhswkp_Faq_Gw8_MPAXXKOcMueIe4B4di2cxeIkCX7_P-OnOi5aqlHEXg?purpose=inline)

식사 및 영양 관리

[Diet App designs, themes, templates and downloadable graphic elements on Dribbble](https://images.openai.com/static-rsc-4/EPdr6BYjXEtJtFEqlexPboaBige4Jb873T2Q0sZ7l9dTeD6Hjf5Vgmwnoqx36OGUFyACjFwc6LpCQmJ3asWlPzj6-44_p2Ws1-XxisjsddGS3eO7GVeptFifLey7SO6YKJG8y2SSn5oRkc56TbTHutC6AMxAspsHh7bi3eEV-Ag?purpose=inline)

건강 통계 및 활동 관리

Flutter는 다음과 같은 기능을 구현하는 데 유리합니다.

- 체중 변화 그래프
- 영양소별 원형 차트
- 캘린더 기반 기록
- 목표 달성 현황
- 커스텀 UI 컴포넌트
- 화면 전환 및 애니메이션
- Android와 iOS의 일관된 디자인

공식적으로 Android, iOS뿐 아니라 웹과 데스크톱도 지원하므로 향후 서비스 확장도 가능합니다.&#x20;

[image](https://www.google.com/s2/favicons?domain=https://docs.flutter.dev\&sz=32)

docs.flutter.dev



반면 웹 서비스와 모바일 앱을 모두 TypeScript 중심으로 개발하려는 경우라면 React Native + Expo도 좋은 선택입니다.

## **3. 전체 기술 스택 추천**

단순히 모바일 앱만이 아니라 유료 구독 서비스까지 운영한다는 전제로 구성했습니다.

| 구분           | 추천 기술                                 |
| ------------ | ------------------------------------- |
| 모바일 앱        | Flutter                               |
| 모바일 개발 언어    | Dart                                  |
| 상태 관리        | Riverpod                              |
| 화면 이동        | GoRouter                              |
| 로컬 데이터베이스    | SQLite + Drift                        |
| HTTP Client  | Dio                                   |
| 그래프          | FL Chart                              |
| 백엔드          | FastAPI                               |
| 백엔드 언어       | Python                                |
| ORM          | SQLAlchemy                            |
| DB Migration | Alembic                               |
| 서버 데이터베이스    | PostgreSQL                            |
| 사용자 인증       | Supabase Auth 또는 Firebase Auth        |
| 푸시 알림        | Firebase Cloud Messaging              |
| 이미지 저장       | S3 호환 스토리지 / MinIO                    |
| AI 분석        | LLM API                               |
| 인앱 결제        | RevenueCat                            |
| 오류 추적        | Sentry 또는 Firebase Crashlytics        |
| 관리자 웹        | Next.js + Ant Design Pro              |
| 서버 배포        | Docker Compose                        |
| CI/CD        | Bitbucket Pipelines 또는 GitHub Actions |

이미 사용하고 있는 기술이 대부분이기 때문에 새로운 개발 환경에 적응하는 비용을 최소화할 수 있습니다.

## **4. 권장 시스템 아키텍처**

```mermaid
flowchart TD
    A["Flutter 앱"]
    B["SQLite / Drift"]
    C["FastAPI"]
    D["PostgreSQL"]
    E["AI 분석 서비스"]
    F["이미지 스토리지"]
    G["관리자 웹"]
    H["HealthKit"]
    I["Health Connect"]

    A <--> B
    A <--> C
    H <--> A
    I <--> A
    G <--> C
    C <--> D
    C <--> E
    C <--> F
```

### **Local-first 방식 추천**

다이어트 앱은 기본적인 기록 기능이 인터넷 연결 여부와 관계없이 동작해야 합니다.

- SQLite에 사용자 기록을 우선 저장
- 인터넷 연결 시 서버에 동기화
- 스마트폰 변경 시 데이터 복원
- 여러 기기에서 동일한 계정 사용
- 로그인하지 않고도 기본 기능 이용

이렇게 구성하면 초기 서버의 부하도 줄일 수 있습니다.

## **5. 백엔드 플랫폼 비교**

1인 개발자에게는 서버 개발뿐만 아니라 운영 비용도 중요합니다.

| 항목         | Firebase | Supabase | FastAPI + PostgreSQL |
| ---------- | -------- | -------- | -------------------- |
| 초기 개발 속도   | 매우 빠름    | 매우 빠름    | 보통                   |
| 서버 운영 편의성  | 매우 높음    | 높음       | 보통                   |
| 관계형 데이터베이스 | 제한적      | 지원       | 지원                   |
| 복잡한 통계 처리  | 보통       | 우수       | 매우 우수                |
| Python 활용  | 제한적      | 가능       | 매우 우수                |
| AI 기능 확장   | 우수       | 우수       | 매우 우수                |
| 자체 서버 운영   | 제한적      | 가능       | 가능                   |
| 서비스 제어권    | 낮음       | 높음       | 매우 높음                |
| 추천도        | ★★★★☆    | ★★★★★    | ★★★★★                |

### **선택지 A. 가장 빠른 서비스 출시**

```mermaid
flowchart LR
    A["Flutter"] <--> B["Supabase"]
    B <--> C["PostgreSQL"]
    B --> D["인증 및 파일 저장"]
```

Supabase에서 인증, 데이터베이스, API, 파일 저장 등의 기능을 제공받는 방식입니다.

별도의 백엔드 개발을 최소화할 수 있습니다.

### **선택지 B. 장기적인 사업 확장**

```mermaid
flowchart LR
    A["Flutter"] <--> B["FastAPI"]
    B <--> C["PostgreSQL"]
    B <--> D["AI 서비스"]
```


독자적인 분석 알고리즘, AI 식단 분석, 영양 데이터베이스, 개인화 기능 등을 구현할 수 있습니다.

**개인적으로는 기존 Python과 PostgreSQL 개발 경험을 고려할 때 B 방식이 더 적합하다고 생각합니다.**

다만 인증과 인앱 결제처럼 직접 개발하는 실익이 적은 부분은 외부 서비스를 활용하는 것이 좋습니다.

## **6. 건강 데이터 연동**

다이어트 앱에서는 스마트폰 및 스마트워치의 건강 데이터 연동도 중요합니다.

[How to Track Your Weight with Apple's Health App on iPhone](https://images.openai.com/static-rsc-4/n-CiWVzzmbKthMiMCfkpi6AX7foraOcX3fRA2LAw5htC4qPq5VSqAVItY8BtvoWHq-V1iSCQ2FI1k26adz7qVjnHcsCXZ8WG5U-nf5yNKNBp7IfRU7EB9OwTkI22IWAeX1UBvRBTXVcK3izhTdHd4dNxni7vxTcVw5fDveSsTeU?purpose=inline)

**Apple HealthKit**

iPhone 및 Apple Watch 건강 데이터 연동

[Google lanza 'Salud conectada' para sincronizar tus datos de actividad física con Google Fit, Fitbit, Samsung Health y más](https://images.openai.com/static-rsc-4/G4o2FzkX_Cn3w35IPM_7Dsz3JauZ5pzhNPLi479m5-SPJKMIWNibxGtBaHlIdk5yLstQeStah69bLvIVYHsMIW9g-nq5T6uchD3JsYTfgcwbKhyW8dzwuffTtPhIsdCVODATtcXUxid7jSKAbhMTrL8AEfKa155_WyJ5aGpscy8?purpose=inline)

**Android Health Connect**

Android 건강 및 피트니스 앱 데이터 연동

| 데이터 항목 | HealthKit | Health Connect |
| ------ | --------- | -------------- |
| 체중     | 지원        | 지원             |
| 걸음 수   | 지원        | 지원             |
| 활동 에너지 | 지원        | 지원             |
| 운동 기록  | 지원        | 지원             |
| 심박수    | 지원        | 지원             |
| 수면     | 지원        | 지원             |
| 체지방률   | 지원        | 지원             |
| 영양 정보  | 지원        | 지원             |

실제 데이터는 사용자 권한과 연결된 기기 및 앱에 따라 달라집니다.

Apple은 HealthKit을, Android는 Health Connect를 공식 건강 데이터 연동 플랫폼으로 제공합니다.&#x20;

[image](https://www.google.com/s2/favicons?domain=https://developer.android.com\&sz=32)

developer.android.com+1



Flutter에서는 `health` 패키지를 우선 검토하고, 지원되지 않는 기능에 대해서만 Swift 또는 Kotlin 코드를 추가하는 방식을 추천합니다.

## **7. Flutter 추천 패키지**

| 패키지                                                                                                        | 용도          |
| ---------------------------------------------------------------------------------------------------------- | ----------- |
| [flutter_riverpod](https://pub.dev/packages/flutter_riverpod?utm_source=chatgpt.com)                       | 상태 관리       |
| [go_router](https://pub.dev/packages/go_router?utm_source=chatgpt.com)                                     | 화면 이동       |
| [drift](https://pub.dev/packages/drift?utm_source=chatgpt.com)                                             | SQLite ORM  |
| [dio](https://pub.dev/packages/dio?utm_source=chatgpt.com)                                                 | REST API 통신 |
| [freezed](https://pub.dev/packages/freezed?utm_source=chatgpt.com)                                         | 데이터 모델      |
| [json_serializable](https://pub.dev/packages/json_serializable?utm_source=chatgpt.com)                     | JSON 변환     |
| [fl_chart](https://pub.dev/packages/fl_chart?utm_source=chatgpt.com)                                       | 그래프         |
| [table_calendar](https://pub.dev/packages/table_calendar?utm_source=chatgpt.com)                           | 캘린더         |
| [health](https://pub.dev/packages/health?utm_source=chatgpt.com)                                           | 건강 데이터 연동   |
| [camera](https://pub.dev/packages/camera?utm_source=chatgpt.com)                                           | 음식 사진 촬영    |
| [image_picker](https://pub.dev/packages/image_picker?utm_source=chatgpt.com)                               | 이미지 선택      |
| [mobile_scanner](https://pub.dev/packages/mobile_scanner?utm_source=chatgpt.com)                           | 식품 바코드 인식   |
| [flutter_local_notifications](https://pub.dev/packages/flutter_local_notifications?utm_source=chatgpt.com) | 로컬 알림       |
| [firebase_messaging](https://pub.dev/packages/firebase_messaging?utm_source=chatgpt.com)                   | 푸시 알림       |
| [flutter_secure_storage](https://pub.dev/packages/flutter_secure_storage?utm_source=chatgpt.com)           | 인증 정보 보관    |
| [purchases_flutter](https://pub.dev/packages/purchases_flutter?utm_source=chatgpt.com)                     | 인앱 결제       |

## **8. AI 개발 도구를 활용한 개발 환경**

최근 사용하고 있는 Claude Code, Codex 등의 AI 개발 도구를 활용한다면 다음과 같이 구성하는 것을 추천합니다.

| 개발 환경               | 역할                      |
| ------------------- | ----------------------- |
| VS Code             | 주 개발 IDE                |
| Claude Code / Codex | 설계, 코드 작성, 리뷰, 테스트      |
| Flutter CLI         | 프로젝트 생성 및 빌드            |
| Android Studio      | Android SDK, 에뮬레이터, 디버깅 |
| Xcode               | iOS 빌드, 서명, 시뮬레이터       |
| Windows + WSL       | 선택적으로 백엔드 개발            |
| Mac mini            | Flutter iOS 개발 및 빌드     |
| Ubuntu Server       | 백엔드 운영                  |
| Git                 | 소스 및 버전 관리              |

Flutter 프로젝트의 초기 구조는 AI에게 직접 생성하게 하기보다는 공식 CLI를 사용하는 것이 좋습니다.

```
flutter create \
    --org kr.amitek \
    --platforms=android,ios \
    diet_app
```

그 이후의 아키텍처 구성, 비즈니스 로직, UI, 테스트 코드 등은 AI에게 맡기면 됩니다.

## **9. 추천 프로젝트 디렉터리 구조**

기능 단위로 분리하는 Feature-first 구조를 추천합니다.

```
diet_app/
├── lib/
│   ├── app/
│   ├── core/
│   │   ├── database/
│   │   ├── network/
│   │   ├── theme/
│   │   └── utils/
│   ├── features/
│   │   ├── auth/
│   │   ├── dashboard/
│   │   ├── nutrition/
│   │   ├── meal/
│   │   ├── weight/
│   │   ├── exercise/
│   │   ├── health/
│   │   ├── statistics/
│   │   ├── ai_coach/
│   │   ├── subscription/
│   │   └── settings/
│   ├── shared/
│   └── main.dart
├── android/
├── ios/
├── assets/
├── test/
├── integration_test/
├── docs/
├── AGENTS.md
├── CLAUDE.md
└── pubspec.yaml
```

기능별 디렉터리를 분리하면 여러 AI 에이전트가 서로 다른 기능을 병렬로 개발하기에도 좋습니다.

## **10. 단계별 개발 전략**

**1단계 — MVP**

예상 개발 기간: 2\~4주

- 식사 및 체중 기록
- 영양 정보 표시
- 통계 그래프
- SQLite 로컬 저장

**2단계 — 온라인 서비스**

예상 개발 기간: 2\~3주

- 회원 가입 및 로그인
- 서버 데이터 동기화
- 건강 데이터 연동
- 알림 및 백업

**3단계 — AI 기능**

예상 개발 기간: 2\~4주

- 음식 사진 인식
- 식품 바코드 인식
- 영양 분석
- 개인화된 건강 관리 리포트

**4단계 — 수익화**

예상 개발 기간: 1\~2주

- 인앱 결제
- 프리미엄 구독
- 사용자 행동 분석
- 앱스토어 출시

전체적으로 기존 개발 경험과 AI 개발 도구를 활용한다면 약 7\~13주의 개발 일정을 가정할 수 있습니다. 다만 식품 데이터베이스 확보, 디자인 완성도, 건강정보 보호, 앱스토어 심사 등에 따라 달라질 수 있습니다.

## **11. 최종 추천**

1인 개발자 최적 추천 구성

[Google Dev Library | What will you build?](https://images.openai.com/static-rsc-4/Wl2z4qOoFRyGO4YC_MLcqRSVZ1qzrUfbDnbCuj2xKKjFNV1iGGshcodA-KRxQewzfGkrEYeNR4EPSvFVQSHcmZkf1D4UTDf6Ji1H-8Ti5KxcvRGWLoocCNDMcj5KBDh9Xs3HbWiG6MA1gp0Lv6KLRA-fRG0mNwQ7_kusb_TZPBo?purpose=inline)

**Flutter + Dart**

Android / iOS 모바일 앱

[Fastapi Icon & Logo | Dashboard Icons & Logos](https://images.openai.com/static-rsc-4/A-bFeoTW5Lb-BjpbQmZqGnP5_9VzbT8fAJCN_lfo2NcYm9rhgnBgJJjnjA6sMlzcFceYmRy0xups7OFlrnFvSKq_gjeA-ldzqef4RlSdgpyVCJ8MrRwpfz1ZxLB_00ZP3S1r0SBn4NS_J3jAK7Gwg2jxBimkvnEEq6XRoSqNJGM?purpose=inline)

**Python + FastAPI**

비즈니스 로직 / AI 분석 / REST API

[File:Postgresql elephant.svg - Wikimedia Commons](https://images.openai.com/static-rsc-4/uytvgyqphcI77ahNOXqLViqsssZnvIS76XkynqmHgqj0mO-RZO1xg69qhYE7ZtSo9ooflJm4yrM9gVMmgRplcQY9Wa-AMj1gqxR5mFRpLdOfq50O2mAnuk1M6pSXCuKo3dcNLc8A98y4ELY5tM5BFgTqdvTi9fE8exb8PrRtT0E?purpose=inline)

**PostgreSQL + SQLAlchemy**

사용자 데이터 / 영양 정보 / 통계

[File:Sqlite-square-icon.svg - Wikimedia Commons](https://images.openai.com/static-rsc-4/h1CK-VvW5MIYiWsBG8hUzfa6XRpNKo9fTJxopX9ctR1QREKchSxkBETtmgAEFvzzAGdipH89URhfwQwYYHNm6AqcOKhLufDejo0fQthWe2xY-uHHRzwE9YLa0k170eUK1LpXgv3RJIdi4SSPmycljCRTTpV4cF0-KO-ztzj6e-I?purpose=inline)

**SQLite + Drift**

오프라인 데이터 관리

[docker Logo PNG Vector (SVG) Free Download](https://images.openai.com/static-rsc-4/R3tE02yQDDdrIl6Y80p2egXN6vwiSR9hKiNlew9xJDHhHCd8CZixMDiOe_pHIFhQZOscJaB4FYXNP06W9P60nxIT5jsSVnyIMRI3Gj2fry6bJ-Z1UcJzVLjvbHqfUZXJNpiT7V7Yl9VplHUBGs4QsgfSbR35dVUxWHcDx7_FPyg?purpose=inline)

**Docker Compose**

서버 배포 및 운영

1인 개발자에게 가장 중요한 것은 최신 기술을 도입하는 것이 아니라 **개발해야 하는 코드의 양과 지속적으로 관리해야 하는 시스템의 수를 줄이는 것**입니다.

초기에는 Kubernetes, MSA, Redis, Celery, Airflow 등을 도입하지 않고 단일 FastAPI 애플리케이션과 PostgreSQL로 시작하는 것이 좋습니다.

특히 기존 개발 경험을 고려하면 새로운 모바일 플랫폼을 학습하는 것보다 **Flutter를 그대로 활용하고, 절약된 개발 시간을 앱의 차별화된 기능과 사용자 경험에 투자하는 것이 가장 좋은 선택**이라고 판단합니다.

&#x20;추천 기술 스택 Markdown 복사