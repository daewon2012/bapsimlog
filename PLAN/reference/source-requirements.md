# 원문 요구사항 발췌 (Source Requirements)

- 작성 : TASK-00000000 (2026-12-11)
- 용도 : 요구사항 정의(TASK-00000004)의 추적 출처. 원문 의미를 바꾸지 않고 한 문장 단위로 나눈다.
- 민감정보(Host 주소, 계정 ID 등)는 옮기지 않는다.

## 1. 확정 요구사항 (`PLAN/Require.md`)
| ID | 구분 | 원문 요지 | 관련 |
|---|---|---|---|
| SRC-01 | 용도 | 식사 때마다 음식 사진을 찍어서 하루의 식사량을 Calorie로 관리한다. | CAP-02, CAP-04, CAP-05 |
| SRC-02 | 용도 | 기존 앱을 분석한 결과에 따라 여러 Style의 앱을 개발한다. | CAP-07 |
| SRC-03 | 용도 | 서로 다른 Concept을 섞지 않고 하나의 Style을 앱 전체에 일관되게 적용한다. 2가지 이상 Style이 분석되면 섞지 않고 각각 별도 앱으로 개발한다. | CAP-07 |
| SRC-04 | 목표 | AI로 사진을 인식해서 Calorie를 자동 계산한다. | CAP-03 |
| SRC-05 | 목표 | 사용자가 한 달 동안 자신의 식생활 습관을 확인한다. | CAP-06 |
| SRC-06 | 목표 | Flutter를 최대한 활용한다. | 기술 제약 |
| SRC-07 | 목표 | 시스템은 Docker를 사용한다. | 기술 제약 |
| SRC-08 | 목표 | Deploy는 Docker Compose를 사용한다. | 기술 제약 |
| SRC-09 | 개발 시스템 | Flutter 3.32.0 | 기술 제약 |
| SRC-10 | 개발 시스템 | Android 16, API 36 / iOS 15.8.6 | 기술 제약 (Q-03) |
| SRC-11 | UI | 기존 앱 분석 결과를 기준으로 디자인하고, 실제 UI 이미지 디자인은 추가 작업한다. | CAP-07 |
| SRC-12 | Login | 여러 SNS와 Email 시스템으로 로그인한다. | CAP-01 |
| SRC-13 | Database | Postgres를 사용한다. | 기술 제약 |
| SRC-14 | 배포 | 개발 서버에서 Docker 이미지를 빌드한다. | CAP-08 |
| SRC-15 | 배포 | ssh로 Script를 실행해서 배포한다. scp로 Docker 이미지를 복사한다. | CAP-08 |
| SRC-16 | 배포 | Docker Compose로 Container를 생성하고 시작한다. | CAP-08 |


## 2. 환경 요구사항 (`PLAN/Resource.md`, 비민감 항목만)
| ID | 환경 | 내용 |
|---|---|---|
| ENV-01 | Development | 사용, Windows, Docker 29.8.1, Docker Compose 5.5.1 |
| ENV-02 | Test (Test Host) | 사용, Ubuntu 24.04, Docker 29.4.2, Docker Compose 1.29.2, 내부망, ssh 접속 |
| ENV-03 | Stage (Stage Host) | 사용, Ubuntu 24.04, Docker 29.4.2, Docker Compose 1.29.2, 내부망, ssh 접속 |
| ENV-04 | Production (Pub Host) | 사용, 상세 정보 미정 (TBD) |

## 3. 참고 자료 (`PLAN/Flutter_사양.md`) — 확정 아님
아래는 추천 내용이며, 요구사항으로 사용하려면 사용자 확인이 필요하다. 기술 후보는 Architecture 단계(TASK-00000007)에서 검토한다.

| ID | 추천 내용 |
|---|---|
| REF-01 | Flutter + Dart로 Android·iOS 동시 개발 |
| REF-02 | Backend 후보: FastAPI + Python, SQLAlchemy, Alembic (선택지 B 추천) |
| REF-03 | App 후보 패키지: Riverpod, GoRouter, Drift(SQLite), Dio, freezed, fl_chart, table_calendar, camera, image_picker 등 |
| REF-04 | Local-first: SQLite 우선 저장 후 서버 동기화, 비로그인 기본 기능 |
| REF-05 | 인증·결제 등은 외부 서비스 활용 권장 (Supabase/Firebase Auth, RevenueCat) |
| REF-06 | 이미지 저장 후보: S3 호환 Storage / MinIO, AI 분석: LLM API |
| REF-07 | 초기에는 Kubernetes, MSA, Redis, Celery 등을 도입하지 않고 단일 Backend + Postgres로 시작 |
| REF-08 | Feature-first 디렉터리 구조 |
| REF-09 | 단계별 개발: MVP → 온라인 서비스 → AI 기능 → 수익화 |
| REF-10 | iOS 빌드는 Mac(Xcode) 필요, 개발 도구로 VS Code, Android Studio 사용 |

```text
확인 필요:
- REF-09는 AI 사진 인식을 3단계로 두지만, Require.md는 AI 사진 인식을 핵심 목표(SRC-04)로 둔다.
- 개발 단계 순서는 Require.md를 우선하고, 단계 구분은 TASK 생성(TASK-00000015) 시 확인한다.
```
