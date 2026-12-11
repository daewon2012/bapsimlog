# 제약사항 정리 (발췌)

- 작성 : TASK-00000000 (2026-12-11)
- 용도 : 요구사항(Non-Functional), 보안·Architecture·배포 설계 입력
- 민감정보(Host 주소, 계정 ID, 비밀번호 등)는 포함하지 않는다. Host는 역할 이름으로만 표기한다.

## 1. 기술 제약 (사용자 확정)
| ID | 제약 | 출처 |
|---|---|---|
| TC-01 | Mobile App은 Flutter 3.32.0을 최대한 활용한다. | SRC-06, SRC-09 |
| TC-02 | 대상 OS: Android 16 (API 36), iOS 15.8.6 (최소/Target 여부 Q-03) | SRC-10 |
| TC-03 | Server 시스템은 Docker Container로 실행한다. | SRC-07 |
| TC-04 | 배포는 Docker Compose를 사용한다. | SRC-08, SRC-16 |
| TC-05 | Database는 Postgres를 사용한다. | SRC-13 |
| TC-06 | Docker 이미지는 개발 PC에서 빌드하고, ssh로 Script를 실행하며 scp로 이미지를 Host에 복사한다. | SRC-14, SRC-15 |

## 2. 환경 제약
| 환경 | 역할 이름 | OS | Docker | Docker Compose | Network |
|---|---|---|---|---|---|
| Development | 개발 PC | Windows | 29.8.1 | 5.5.1 | - |
| Test | Test Host | Ubuntu 24.04 | 29.4.2 | 1.29.2 | 내부망 |
| Stage | Stage Host | Ubuntu 24.04 | 29.4.2 | 1.29.2 | 내부망 |
| Production | Pub Host | TBD | TBD | TBD | TBD |

- 개발 PC와 서버의 Docker Compose 버전 계열이 다르다 (5.x vs 1.29.x) → Q-04
- 개발 PC가 Windows이므로 iOS 빌드·서명에 별도 macOS 환경이 필요하다 ([FLT] REF-10) → 개발 환경 설계(TASK-00000014)에서 확인
- Test·Stage Host가 내부망이므로 외부 AI 서비스·SNS 인증 연동 시 외부 통신 가능 여부 확인 필요

## 3. 비즈니스·제품 제약
| ID | 제약 | 출처 |
|---|---|---|
| BC-01 | 하나의 App에는 하나의 Style만 일관되게 적용한다. Style이 2개 이상이면 별도 App으로 개발한다. | SRC-03 |
| BC-02 | UI는 기존 앱 분석 결과를 기준으로 하며, 실제 UI 이미지 디자인은 별도 추가 작업이다. | SRC-11 |
| BC-03 | 1인 개발, AI 개발 도구 적극 활용 | [FLT] |
| BC-04 | 개발 일정·운영 비용·AI 사용 비용 한도 TBD | - |

## 4. 보안·개인정보 관련 고려 (보안 정책 단계 입력)
- 음식 사진, 식사 시간, 섭취 Calorie는 개인의 식생활·건강 관련 정보가 될 수 있다.
- SNS·Email 로그인 정보, 인증 Token은 보호 대상이다.
- 외부 AI 서비스로 사진을 전송할 때의 개인정보 처리 동의·위탁 여부 확인 필요.
- Secret(Host 접속 정보, DB 비밀번호, API Key)은 문서·코드에 남기지 않는다 (AGENTS.md).
- App Store 정책(계정 삭제 제공, 개인정보 처리방침 등) 준수 필요 가능성 → 확인 필요.
