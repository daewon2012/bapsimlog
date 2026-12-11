# 결정 사항과 작업 가정 (Decisions & Working Assumptions)

- 작성 : 2026-12-12 (TASK-00000002 시작 전)
- 목적 : TASK-00000002 이후 모든 TASK가 같은 기준으로 작업하도록 사용자 결정과 미확정 항목의 작업 가정을 한 곳에 모은다.
- 우선순위 : **사용자 결정(D) > 원문 요구사항(PLAN/Require.md) > 작업 가정(WA)**
- 작업 가정(WA)은 사용자 답변 전까지 설계 기준으로만 사용한다. 답변이 다르면 해당 WA를 사용한 문서를 수정한다. 각 문서는 WA를 근거로 쓴 부분에 WA ID를 표시한다.

## 1. 사용자 결정 (확정)
| ID | 결정 | 출처 | 영향 |
|---|---|---|---|
| D-01 | 서비스·앱 공식 이름은 **밥심로그 (BapsimLog)** 이다. "SnapCalorie"는 프로젝트 폴더 이름으로만 남는다. | Q-14 답변 | 모든 문서·코드의 제품 이름, Package ID (`bapsimlog`) |
| D-02 | App Style 3종(S1 Camera-first Minimal, S2 Dashboard·Analytics, S3 Coach·Gamified)을 모두 별도 App으로 개발한다. **본 프로젝트는 S1만 개발한다.** | Q-13 답변 | 본 프로젝트의 Mobile App = S1 App Variant 1개. S2·S3는 다른 프로젝트 (Server System 공유 여부는 WA-15) |
| D-03 | Recognition Result에 Calorie와 함께 **Macro(탄수화물·단백질·지방)** 를 표시한다. | Q-15 답변 | Recognition Result, Meal Record, Daily Intake, 월간 화면 |
| D-04 | 결제(인앱 결제·구독)는 현재 Out of Scope(OUT-09)를 유지한다. 도입 참고 자료는 `docs/reference/in-app-payment-guide.md` | 사용자 요청으로 가이드만 작성 | 기능·DB 설계에 결제 미포함 |

## 2. 작업 가정 (사용자 확인 전 설계 기준)
| ID | 관련 질문 | 작업 가정 | 근거 |
|---|---|---|---|
| WA-01 | Q-01 | (D-01로 해소) | - |
| WA-02 | Q-02, Q-16 | SNS 로그인은 **Google, Apple(Sign in with Apple), Kakao** 3종 + Email 로그인. iOS 정책(4.8) 충족을 위해 Apple 로그인 포함 | market-findings R-05, 국내 출시 가정(WA-12) |
| WA-03 | Q-03 | Android: compile/target SDK 36 (Android 16). 최소 SDK는 Flutter 3.32 기본값을 따른다(개발 환경 설계에서 확정). iOS: 최소 지원 15.0, 검증 기기 15.8.6 | Require.md SRC-10 |
| WA-04 | Q-04 | 배포·운영 Script와 Compose 파일은 Host의 **Docker Compose 1.29.2(`docker-compose` v1)** 와 개발 PC의 v2(`docker compose`)에서 모두 동작하도록 작성한다. Compose 파일은 v1이 지원하는 문법만 사용한다 | constraints.md 2절 |
| WA-05 | Q-05 | 비로그인(Guest) 사용과 Offline 기록은 **제공하지 않는다**. 모든 기능은 로그인 후 사용하며, Network 단절 시 오류 안내 후 재시도 | scope 보수적 해석 |
| WA-06 | Q-06 | 관리자 Web은 **제공하지 않는다**. 운영 작업은 Operator가 Script·DB로 수행 | OUT-11 |
| WA-07 | Q-07 | 한 달 식생활 습관 화면: 날짜별 Daily Intake 추이, 하루 목표 Calorie 달성 일수, 월간 Macro 균형, 식사 기록 달력(날짜 선택 시 해당 일 Meal Record), 식사 시간대 분포 | market-findings RC-06 |
| WA-08 | Q-08 | Recognition Result의 Food Item 종류·양을 User가 **수정**할 수 있고(수정 시 Calorie·Macro 재계산), 인식 실패 시 **텍스트로 음식 이름·양을 입력하면 AI가 Calorie·Macro를 추정**하는 대체 입력을 제공한다. 결과는 추정값임을 표시한다 | G-01, G-04, RC-03/04/09 |
| WA-09 | Q-09 | Calorie·Macro는 외부 AI Food Recognition Service(Vision 지원 LLM API, 제공자는 Architecture 단계에서 후보 비교 후 Adapter로 교체 가능하게 설계) 결과를 사용한다. 별도 영양 DB는 도입하지 않는다 | REF-06, A-05 |
| WA-10 | Q-10 | 1차 범위는 **Server System 배포와 Mobile App 내부 테스트 배포**(Android 내부 테스트 트랙, iOS TestFlight)까지. 정식 스토어 출시 절차는 사용자가 수행 | Q-10 미답변 |
| WA-11 | Q-11 | **하루 목표 Calorie** 설정을 제공한다(기본값 2,000 kcal, User 수정 가능). 체중 기록은 제공하지 않는다 | G-02, OUT-07 |
| WA-12 | Q-12 | 1차 언어는 **한국어**, 출시 지역은 국내. 문자열은 다국어 확장이 가능하도록 리소스로 분리 | 국내 앱 경쟁 조사 |
| WA-13 | Q-16 | **앱 내 계정 삭제**를 제공한다(App Store 5.1.1(v)). 삭제 시 User의 Meal Record·Meal Photo를 삭제 | S-15 |
| WA-14 | Q-17 | AI 인식 요청은 User별 **하루 횟수 제한**(기본 30회, 설정값)을 둔다 | R-03 |
| WA-15 | - | Server System은 향후 S2·S3 App도 사용할 수 있도록 App Variant와 무관한 API로 설계한다. 단 본 프로젝트의 구현·테스트 범위는 S1 App + Server System | D-02 |
| WA-16 | - | Meal Photo 원본은 Server에 저장하며 보관 기간은 계정 삭제 시까지. 저장 위치(파일 Volume / Object Storage)는 Architecture 단계에서 결정 | 사진 보관 TBD |
| WA-17 | - | Production(Pub Host) 환경 정보가 없으므로 Test Host와 같은 구성(Ubuntu 24.04, Docker)으로 가정하고, 외부에서 접근 가능한 HTTPS 경로가 있다고 가정한다 (Mobile App·SNS 인증 Callback·외부 접근에 필요) | ENV-04 TBD |
| WA-18 | - | Test·Stage Host는 내부망이지만 외부 AI 서비스·SNS 인증 서버로 나가는 Outbound 통신은 가능하다고 가정한다 | constraints.md 2절 |

| WA-19 | Q-18 | Email Login은 Email + 비밀번호 방식. 가입 시 Email 인증 메일로 소유 확인, 비밀번호 재설정은 재설정 메일 Link로 수행 | UC-AUTH-002~004 |
| WA-20 | Q-19 | 저장된 Meal Record는 User가 수정(Food Item·양·식사 일시)과 삭제를 할 수 있다 | UC-MEAL-003/004 |
| WA-21 | Q-20 | 앨범(저장된 사진) 선택 등록을 허용하고, 식사 일시는 기본 촬영·등록 시각이며 User가 변경할 수 있다 | G-05 |
| WA-22 | Q-21 | 하루 경계는 User 기기 시간대 기준 00:00 ~ 24:00. Server는 UTC로 저장하고 User 시간대(기본 Asia/Seoul)를 함께 저장해 집계한다 | WA-12 |
| WA-23 | Q-22 | 같은 Email이라도 로그인 방식(Google/Apple/Kakao/Email)이 다르면 **자동 연결하지 않고** 별도 Account로 취급한다. Account 연결 기능은 제공하지 않는다 | 단순성 우선 |
| WA-24 | Q-23 | 저장하지 않은 Recognition Result는 App 종료 시 **버린다** (기기에 임시 저장하지 않음). 재촬영으로 다시 기록 | WA-05 단순성 |
| WA-25 | Q-24 | Recognition Limit에는 AI Food Recognition Service를 실제 호출한 요청(Meal Photo 인식, Manual Entry 추정)만 포함한다. AI 호출 실패(서비스 오류)는 차감하지 않는다 | WA-14 |
| WA-26 | Q-25 | App이 없는 기기에서 Email Link를 열면 웹 안내 페이지(앱 설치 안내 + 비밀번호 재설정 입력)를 Server가 제공한다 | WA-19 |
| WA-27 | Q-26 | Android에서는 Apple 로그인을 제공하지 않는다 (Google·Kakao·Email). iOS는 Google·Apple·Kakao·Email | WA-02 |
| WA-28 | Q-27 | 한 Account로 여러 기기에서 동시에 로그인할 수 있다 | 일반 앱 관행 |
| WA-29 | Q-28 | 앨범 사진의 기본 식사 일시는 사진의 촬영 일시(EXIF)가 있으면 그 값, 없으면 등록 시각. User가 변경 가능 | WA-21 |
| WA-30 | Q-29 | Account 삭제 중 일부 실패 시 Account는 삭제 상태로 전환해 로그인 불가로 만들고, 남은 데이터(Meal Photo 파일 등)는 Server가 재시도로 정리한다 | WA-13 |
| WA-31 | Q-30 | Daily Calorie Goal 허용 범위 1,000 ~ 5,000 kcal (정수) | 일반 성인 범위 |
| WA-32 | Q-31 | 목표 달성일 = 그날 Meal Record가 1건 이상이고 Daily Intake ≤ Daily Calorie Goal | 기록 없는 날 제외 |
| WA-33 | Q-32 | 응답 시간(p95): Food Recognition·Manual Entry 추정 ≤ 15초, 그 밖의 조회·저장 API ≤ 1초 (Server 측 측정) | 외부 LLM 응답 특성 |
| WA-34 | Q-33 | 초기 규모: 가입 User 1,000명, 동시 사용 50명. Host 1대(Docker Compose)로 운영 | 1인 개발 초기 |
| WA-35 | Q-34 | 가용성 월 99%. 배포 중 중단 5분 이내 허용. DB Backup 하루 1회, 보관 14일. RPO 24시간, RTO 4시간 | 단일 Host 운영 |
| WA-36 | Q-35 | Meal Photo: JPEG·PNG·HEIC, App이 긴 변 1,600px·JPEG로 변환 후 업로드, 업로드 최대 5MB. Food Item 양 0 초과 5,000g 이하. 텍스트 입력(Manual Entry) 최대 200자 | 일반 모바일 사진 크기 |
| WA-37 | Q-36 | 식사 시간대: 아침 05:00~10:00, 점심 10:00~15:00, 저녁 15:00~21:00, 야식 21:00~05:00 (식사 일시 기준). Macro 비율 = Calorie 비중 (탄수화물·단백질 4 kcal/g, 지방 9 kcal/g) | 일반 기준 |
| WA-38 | Q-37 | AI 비용 상한: User별 하루 Recognition Limit(WA-14) 외에 **전체 하루 AI 호출 상한**을 설정값으로 둔다(기본 비활성). 월 비용 금액은 사용자 결정 전까지 TBD | R-03 |
| WA-39 | (TASK-00000004 Gap) | Recognition Limit에 도달하거나 AI 서비스 장애일 때, User는 AI 없이 **음식 이름·Calorie(필수)·Macro(선택)를 직접 입력**해 Meal Record를 저장할 수 있다 (Direct Entry). Direct Entry는 Limit에 포함되지 않는다 | 기록 불가 상황 방지 |
| WA-40 | (NFR-PRIV-005 충돌) | 삭제된 User 데이터는 운영 DB에서 즉시 삭제하고, Backup에서는 보관 기간(14일, WA-35) 만료 시 함께 사라진다. 복구 시 삭제된 Account가 되살아나지 않도록 삭제 기록(Account ID와 삭제 일시만)을 남겨 복구 후 재삭제한다. 개인정보처리방침에 고지 | WA-13, WA-35 |
| WA-41 | (TASK-00000003 재작업) | Email 인증 Link는 App이 없는 기기의 Web 안내 페이지에서도 인증을 완료할 수 있다 (Link를 열면 인증 완료 표시 + App 설치 안내) | WA-26 |
| WA-42 | (TASK-00000003 재작업) | Direct Entry에서 비운 Macro는 합계 계산에서 0으로 더하고, Daily Intake·Monthly Eating Habit에 "Macro 일부 미입력" 표시를 한다 | WA-39 |
| WA-43 | Q-38 | Daily Calorie Goal 변경은 변경한 날부터 적용하고, 지난 날짜는 당시 목표를 유지한다 (DA-01 채택) | DA-01 |
| WA-44 | Q-39 | Meal Record의 날짜는 기록에 함께 저장한 시간대로 판정한다. 기기 시간대를 바꿔도 과거 기록의 날짜는 바뀌지 않는다 (DA-02 채택) | DA-02 |
| WA-45 | Q-40 | 미입력 Macro는 합계에서 제외(0과 같은 합계)하고 "Macro 일부 미입력"으로 표시한다 (WA-42, DA-03 같은 의미) | WA-42 |
| WA-46 | Q-41 | Direct Entry의 양(g)은 선택 입력이다. 저장 후에는 다른 Meal Record와 같이 수정·삭제 가능 (WA-20) | WA-20 |
| WA-47 | Q-42 | Email 인증을 마치지 않은 Account는 가입 후 7일이 지나면 자동 삭제한다 | DA-09 |
| WA-48 | Q-43 | Direct Entry 값 범위: Food Item당 Calorie 0 ~ 5,000 kcal, Macro 각 0 ~ 1,000 g, 음식 이름 1 ~ 50자 | WA-36 |
| WA-49 | Q-44 | 전체 하루 AI 호출 상한(WA-38)의 하루 경계는 Asia/Seoul 00:00 | WA-12 |
| WA-50 | Q-45 | Direct Entry는 WA-39대로 Recognition Limit 도달 또는 AI 서비스 장애 시에만 제공한다 | WA-39 |
| WA-51 | Q-46 | 보안 수치(비밀번호 8~64자, 로그인 5회 실패 시 15분 잠금, Access 1시간·Refresh 30일 회전, Audit 1년 보관 등)는 `docs/security/` 제안값을 그대로 사용한다 | NIST SP 800-63B, OWASP |
| WA-52 | Q-47 | 가입 시 이미 가입된 Email인지 노출하지 않는다 (같은 안내 문구 + 메일로 안내) | 계정 존재 노출 방지 |
| WA-53 | Q-48 | 만 14세 미만은 가입할 수 없다 (가입 시 만 14세 이상 확인) | 개인정보보호법 법정대리인 동의 회피 |
| WA-54 | Q-49 | AI 제공자는 입력 데이터를 학습에 쓰지 않는 조건(API 약관·설정)이어야 한다. 국외 처리는 허용하되 개인정보처리방침과 동의 화면에 국외 이전 사항을 고지한다 | PIPA 국외 이전 |
| WA-55 | Q-50 | 법률 검토(개인정보처리방침·약관)는 출시 전 사용자가 수행한다. 문서는 초안 기준만 제공 | 범위 밖 |
| WA-56 | Q-51 | Pub Host 도메인, SSH 접속 경로, Host 외부 Backup 위치, 메일 발송 도메인은 TBD. 설정값(env.pub / env.pub.local의 Key)으로만 두고 값은 사용자가 채운다 | ENV-04 |
| WA-57 | Q-52 | 앱 밖 계정 삭제 요청 경로로 Server가 Web 계정 삭제 요청 페이지를 제공한다 (로그인 후 삭제 요청, Google Play 정책) | Google Play 데이터 삭제 정책 |
| WA-58 | Q-53 | Host CPU Architecture는 linux/amd64 (x86_64). Docker 이미지는 amd64로 빌드한다 | Ubuntu Server 일반 구성 |
| WA-59 | Q-54 | AI 기본 제공자·Model은 ADR-010 제안(Anthropic `claude-opus-5-5`)을 사용하되 Model ID는 설정값이다. 비용 문제가 있으면 설정 변경으로 교체 | ADR-010 |
| WA-60 | Q-55 | 메일 발송은 표준 SMTP 연결(ADR-012)로 구현하고 발송 서비스·계정은 사용자가 env.*.local에 설정한다. Sandbox는 Mailpit | ADR-012 |
| WA-61 | Q-56 | Food Item의 양만 바꾸면 AI를 호출하지 않고 기존 값을 비례 계산한다 (AS-FEAT 제안 채택) | 비용·응답 시간 |
| WA-62 | Q-57 | Web 계정 삭제 페이지: Email Account는 로그인 후 즉시 삭제. SNS Account는 Web에서 해당 SNS 로그인으로 본인 확인 후 삭제 요청을 접수하고 Server가 처리한다 | WA-57, Google Play 정책 |
| WA-63 | Q-58 | 저장된 Meal Record 수정 시 AI 재추정은 저장 시점에 한 번 호출하고 결과를 저장 전 확인 화면에 표시한다 (AS-FEAT 제안 채택) | 비용 |
| WA-64 | Q-59 | 약관·개인정보처리방침의 중요한 변경 시 다음 App 실행 때 재동의를 받는다 (동의 전 기능 사용 제한) | PIPA |
| WA-65 | Q-60 | iOS 빌드·서명용 Mac(macOS + Xcode)은 사용자가 준비한다. Agent는 Windows 개발 PC에서 Server System과 Android를 빌드·검증하고, iOS 빌드는 절차 문서와 Script만 제공한다 | PLAN/Flutter_사양.md REF-10 |
| WA-66 | Q-61 | 1차 출시의 잔여 위험(MFA 없음, App 무결성 검사 없음, Edge 단 Rate Limit 없음, Pub Host 디스크 암호화 미확정)을 수용한다. 출시 후 재검토 | docs/architecture/security/ |
| WA-70 | Q-70 | Pub Host SSH 허용 출발지는 사용자가 정한다 (`<OPERATOR_CIDR>` 자리 표시자 유지) | WA-56 |
| WA-71 | Q-71 | 소스는 비공개(All rights reserved)로 두고, 사용한 Open Source 목록·License 고지(NOTICE)는 Release 패키지와 App 내 "오픈소스 라이선스" 화면으로 제공한다 | 일반 관행 |
| WA-72 | Q-72 | Test·Stage Host는 사용자가 `Tools/setup-ssh/`로 SSH Key 로그인을 설정하고, 배포 계정은 docker 실행 권한과 필요한 sudo 권한을 가진다 | AGENTS.md Tools |
| WA-73 | Q-73 | Trivy·ShellCheck는 개발 PC 도구로 설치한다 (개발 환경 설계·설치 TASK에 포함) | supply-chain-controls |
| WA-74 | (설계 불일치) | DB 계정 이름은 데이터베이스 설계(TASK-00000010)의 `migration_owner`, `app_rw`, `ops_readonly` 역할을 기준으로 하며, 배포 설계의 잠정 이름(bapsimlog_app / bapsimlog_migrator)은 이에 맞춘다 | docs/database/ |
| WA-75 | Q-80 | Meal Photo도 Backup 대상에 포함한다 (7일 전체 + 매일 증분, 14일 보관). Host Disk 사용량은 운영 감시로 추적한다 | docs/operation/backup-restore.md |
| WA-76 | Q-81 | Host 밖 가용성 확인은 개발 PC의 `external-check.sh`로 시작하고, 외부 Uptime 서비스는 사용자가 필요 시 추가한다 | docs/operation/monitoring.md |
| WA-77 | Q-90 | App Links·Universal Links 실제 동작은 Pub 도메인 준비 후 사용자가 실제 기기로 확인한다 (조회만). 자동 테스트는 Link 해석·연결 파일 형식·Emulator 화면 이동까지 | docs/test/open-questions.md |
| WA-78 | Q-91 | 실제 기기 확인은 사용자가 보유 기기로 확인표(HW-AND·HW-IOS)대로 진행한다. Agent는 Android Emulator 자동 테스트와 USB 연결 시 설치·Log 수집을 돕는다 | docs/test/platform-hardware.md |
| WA-79 | Q-92 | `ai-live` 정확도는 기록만 한다 (Schema 오류·15초 초과만 실패). 참조 음식 사진은 사용자가 준비하면 추가한다 | docs/test/open-questions.md |
| WA-80 | Q-100 | Flutter 3.32.0을 유지하고 사용자 Mac에서 Xcode 26 iOS Build를 먼저 시험한다. 실패하면 Flutter 버전 상향을 ADR 변경으로 처리한다 | docs/dev-env/open-questions.md |
| WA-81 | Q-101 | 개발 PC 설치는 사용자 단위 설치만 Agent가 하고, 관리자 권한·OS 기능(WHPX 등)·재부팅은 사용자가 한다. 설치 TASK마다 실행 전 사용자 확인을 받는다 | AGENTS.md 파괴적 명령 규칙 |
| WA-82 | Q-110 | AGENTS.md의 "Agent는 env.stage·env.pub를 사용하지 않는다" 규칙을 우선한다. Agent는 `build-package.ps1 -Env env.test`로만 Build하고, 릴리즈 패키지(`-Env env.test,env.pub`)는 사용자가 만든다 | AGENTS.md 114·116행 |
| WA-83 | Q-111 | Test Host의 sudo 단계는 Agent가 단계마다 사용자 확인을 받은 뒤 수행한다 (WA-72 권한 전제). Stage·Pub Host는 사용자가 수행한다 | WA-72, WA-81 |

## 3. 변경 이력
| 날짜 | 내용 |
|---|---|
| 2026-12-12 | 최초 작성 (D-01 ~ D-04, WA-02 ~ WA-18) |
| 2026-12-12 | TASK-00000002 질문 Q-18 ~ Q-22에 대한 WA-19 ~ WA-23 추가 |
| 2026-12-12 | TASK-00000003 질문 Q-23 ~ Q-29에 대한 WA-24 ~ WA-30 추가 |
| 2026-12-12 | TASK-00000004 질문 Q-30 ~ Q-37과 Gap 2건에 대한 WA-31 ~ WA-40 추가 |
