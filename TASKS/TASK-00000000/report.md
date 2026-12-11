# Product Definition 완료 (TASK-00000000)

- 완료일 : 2026-12-11

## 생성/수정 파일
- `PLAN/reference/product-definition.md` (신규)
- `PLAN/reference/scope.md` (신규)
- `PLAN/reference/actors-and-capabilities.md` (신규, Use Case·Scenario 입력용 Actor·기능·예외 후보)
- `PLAN/reference/source-requirements.md` (신규, 요구사항 추적용 원문 발췌 SRC-01~16, ENV-01~04, REF-01~10)
- `PLAN/reference/constraints.md` (신규, 기술·환경·비즈니스·보안 제약)
- `GLOSSARY.md` (기존 4줄 유지, 공식 용어 추가)
- `TASKS/TASK-00000000/` 계획, report.md, open-request.md

## 정의된 주요 사용자
- User : 음식 사진으로 식사를 기록하고 하루·한 달 현황을 확인
- Operator : Server System 빌드·배포·운영 (1인 개발자 겸임 가정)

## 정의된 핵심 기능
- CAP-01 사용자 인증 (SNS·Email) / CAP-02 음식 사진 촬영·등록 / CAP-03 AI 음식 인식·Calorie 자동 계산
- CAP-04 식사 기록 관리 / CAP-05 하루 섭취 Calorie 관리 / CAP-06 한 달 식생활 습관 확인
- CAP-07 Style별 App 제공 / CAP-08 Server 배포·운영

## In Scope
- IN-01 ~ IN-10 (`scope.md` 2절)

## Out of Scope
- Web·Desktop, App 내 Style 혼합, 실제 UI 그래픽 제작, AI Model 자체 개발, 의료 진단, 공유·Community
- `Flutter_사양.md`에만 있는 체중·건강 데이터 연동, 바코드, 결제·구독, Push 알림, 관리자 Web → Future Scope로 분리

## 정의된 주요 용어
SnapCalorie, User, Operator, Account, SNS Login, Email Login, SNS Identity Provider, Meal, Meal Photo, Food Recognition, AI Food Recognition Service, Recognition Result, Food Item, Calorie, Meal Record, Daily Intake, Monthly Eating Habit, App Style, App Variant, Mobile App, Server System, Test/Stage/Pub Host

## 판단 기준
- `Flutter_사양.md`는 추천 자료로 판단하여 확정 요구사항으로 쓰지 않았다. Require.md에서 사용자가 확정한 기술(Flutter 3.32.0, Docker, Docker Compose, Postgres)만 기록했다.
- `Resource.md`의 Host 주소·SSH 계정 ID는 옮기지 않고 Test Host / Stage Host / Pub Host 역할 이름만 사용했다. (IP·계정 패턴 검색 결과 0건)

## TBD
- 공식 이름 표기, SNS 종류, AI 인식 서비스·영양 정보 출처, 사용자 규모·트래픽, Pub Host 환경, 사진 보관 정책, 일정·비용, App Style 수

## 확인 필요 사항
- `open-request.md` Q-01 ~ Q-12
- 주요 충돌: 이름 표기(SnapCaroie/SnapCalorie), Docker Compose 버전 계열 차이(개발 PC 5.5.1 / 서버 1.29.2), AI 사진 인식 개발 단계(Require.md 핵심 목표 vs Flutter_사양.md 3단계)

## 문서 간 일관성 검증
| 항목 | 결과 |
|---|---|
| Product ↔ Scope | CAP-01~08 모두 IN-01~10에 대응 |
| Scope ↔ Out of Scope | 중복 없음 |
| Product ↔ Glossary | 주요 용어 등록 완료 |
| Terminology | 사진·인식·기록 용어를 Meal Photo / Food Recognition / Meal Record로 통일 |
| User Coverage | User, Operator 모두 Value Proposition에 포함 |
| Boundary | `scope.md` 5·6절에 외부 시스템 책임 경계 기록 |

## Product Definition Exit Criteria
**PASS** — 모든 항목이 정의되었거나 TBD/Open Questions로 분리되어 있다. 미확정 항목은 사용자 답변 후 갱신이 필요하다.
