# Actor 및 기능 목록 (발췌)

- 작성 : TASK-00000000 (2026-12-11)
- 용도 : Use Case(TASK-00000002), Scenario(TASK-00000003), 요구사항(TASK-00000004) 작성 입력
- 기준 : `product-definition.md`, `scope.md`, `source-requirements.md`

## 1. Actor 후보
| Actor | 구분 | 설명 | 근거 | 상태 |
|---|---|---|---|---|
| User | Primary (사람) | Mobile App으로 사진을 찍고 기록·현황을 확인 | SRC-01, SRC-02, SRC-12 | 확정 |
| Operator | Primary (사람) | Server 시스템 빌드·배포·운영 | SRC-14 ~ SRC-16 | 확정 |
| AI 음식 인식 서비스 | Secondary (외부 시스템) | 사진 인식·Calorie 추정 | SRC-04 | 확정 (제공자 TBD) |
| SNS Identity Provider | Secondary (외부 시스템) | SNS 로그인 인증 | SRC-12 | 확정 (종류 TBD) |
| Email 시스템 | Secondary (외부 시스템) | Email 로그인 관련 메일 발송 | SRC-12 | 확정 (방식 TBD) |
| Guest (비로그인 사용자) | Primary (사람) | 로그인 없이 기본 기록 사용 | [FLT] 추천만 | 미확정 (Q-05) |
| Administrator | Primary (사람) | 관리자 Web에서 사용자·데이터 관리 | [FLT] 추천만 | 미확정 (Q-06) |
| Scheduler (System Time) | Secondary | 하루·한 달 집계 기준 시각 | 집계 기능에서 필요 가능성 | 설계 단계에서 판단 |

## 2. 기능 목록 (Use Case 후보)
| 기능 ID | 기능 | Actor | Capability | 근거 | 상태 |
|---|---|---|---|---|---|
| F-01 | SNS 계정으로 가입·로그인 | User, SNS Identity Provider | CAP-01 | SRC-12 | 확정 |
| F-02 | Email로 가입·로그인 | User, Email 시스템 | CAP-01 | SRC-12 | 확정 |
| F-03 | 로그아웃 | User | CAP-01 | 로그인 기능에 수반 | 추론 (확인 필요) |
| F-04 | 음식 사진 촬영 | User | CAP-02 | SRC-01 | 확정 |
| F-05 | 기존 사진(앨범) 선택 등록 | User | CAP-02 | [FLT] image_picker 추천 | 미확정 |
| F-06 | AI 음식 인식·Calorie 자동 계산 | User, AI 음식 인식 서비스 | CAP-03 | SRC-04 | 확정 |
| F-07 | 인식 결과 확인·수정 | User | CAP-03 | - | 미확정 (Q-08) |
| F-08 | 식사 기록 저장 | User | CAP-04 | SRC-01 | 확정 |
| F-09 | 식사 기록 조회·삭제 | User | CAP-04 | SRC-01 (관리) | 조회 확정, 삭제 추론 (확인 필요) |
| F-10 | 하루 섭취 Calorie 확인 | User | CAP-05 | SRC-01 | 확정 |
| F-11 | 한 달 식생활 습관 확인 | User | CAP-06 | SRC-05 | 확정 (내용 Q-07) |
| F-12 | Server 이미지 빌드·패키지 생성 | Operator | CAP-08 | SRC-14 | 확정 |
| F-13 | Server 배포 (scp 복사, Compose 기동) | Operator | CAP-08 | SRC-15, SRC-16 | 확정 |

## 3. 주요 비즈니스 흐름 (Scenario 후보)
```mermaid
flowchart TB
    A["User 로그인<br/>(SNS / Email)"] --> B["식사 시 음식 사진 촬영"]
    B --> C["AI 음식 인식"]
    C -->|성공| D["Calorie 자동 계산"]
    C -->|실패| E["오류 안내 / 재촬영<br/>(수동 입력 여부 Q-08)"]
    D --> F["식사 기록 저장"]
    F --> G["하루 섭취 Calorie 확인"]
    G --> H["한 달 식생활 습관 확인"]
```

## 4. 예외 상황 후보 (Error Scenario 입력)
| 예외 | 관련 기능 |
|---|---|
| SNS 인증 취소·실패, Email 인증 실패 | F-01, F-02 |
| 카메라 권한 거부 | F-04 |
| 음식이 아닌 사진, 인식 실패, AI 서비스 응답 지연·장애 | F-06 |
| Network 단절 상태에서 촬영 | F-04, F-08 (Offline 지원 여부 Q-05 관련) |
| 기록이 없는 날·달 조회 | F-10, F-11 |
| 배포 중 Container 기동 실패 | F-13 |

## 5. Platform별 차이 후보
- Android / iOS의 카메라·사진 권한 요청 방식 차이
- iOS에서 SNS 로그인을 제공할 경우 Apple 로그인 제공 의무 가능성 (App Store 정책, 확인 필요)
- Style별 App 간 기능은 같고 UI Style만 다르다 (확인 필요)
