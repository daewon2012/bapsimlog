# Use Case Definition 완료 (TASK-00000002)

- 완료일 : 2026-12-12
- 지침서 : `.ai/templates/templates/app/docs/use-cases.md`
- 범위 : S1 Camera-first Minimal App Variant(Android·iOS) + Server System (D-02), 결제 제외 (D-04)

생성/수정 파일:
- docs/use-cases/overview.md (Actor, 전체 Use Case 목록, 공통 규칙 CR-01 ~ CR-07, 검토 결과, 사용한 D/WA)
- docs/use-cases/UC-AUTH.md
- docs/use-cases/UC-USER.md
- docs/use-cases/UC-MEAL.md
- docs/use-cases/UC-INTAKE.md
- docs/use-cases/UC-OPS.md
- GLOSSARY.md (추가: Login Session, Recognition Limit, Account Deletion, Release Package, App Distribution Platform)
- TASKS/TASK-00000002/TASK-00000002.md, report.md, open-request.md
- TASKS.md (TASK-00000002 상태)

Actor:
- Primary: ACT-01 User, ACT-02 Operator
- Secondary: ACT-03 AI Food Recognition Service, ACT-04 SNS Identity Provider (Google·Apple·Kakao, WA-02), ACT-05 Email 시스템, ACT-06 App Distribution Platform
- 채택하지 않음: Guest (WA-05), Administrator (WA-06), Scheduler (Batch 목표 없음), Payment Provider (D-04)

Use Case 수:
- AUTH: 6 (UC-AUTH-001 SNS Login, 002 Email Sign Up, 003 Email Login, 004 Email Password Reset, 005 Logout, 010 Authentication Check 공통)
- USER: 2 (UC-USER-001 Daily Calorie Goal Setting, 002 Account Deletion)
- MEAL: 4 (UC-MEAL-001 Meal Recording, 002 Meal Record Detail View, 003 Meal Record Correction, 004 Meal Record Deletion)
- INTAKE: 2 (UC-INTAKE-001 Daily Intake Review, 002 Monthly Eating Habit Review)
- OPS: 5 (UC-OPS-001 Release Package Build, 002 Server System Deployment, 003 Deployment Rollback, 004 Service Health Verification, 005 Mobile App Internal Test Distribution)
- 합계: 19
- 지침서 예시의 DEVICE·CONTENT·SCHEDULE Domain은 본 서비스에 해당 기능이 없어 만들지 않았다.

완료 조건 점검 (지침서 13절):
| 조건 | 결과 |
|---|---|
| 주요 Actor 식별 | PASS |
| Actor별 주요 목표의 Use Case 정의 (CAP-01 ~ CAP-08, F-01 ~ F-13 대응) | PASS |
| 모든 Use Case 고유 ID | PASS |
| Goal / Preconditions / Trigger / Main Flow / Alternative Flow / Exception Flow / Postconditions | PASS (19건 모두 작성) |
| Related Requirement 연결 또는 TBD | PASS (REQ ID는 TBD, 근거 SRC·RC·WA 표시) |
| API·Screen 임의 생성 없이 TBD | PASS |
| Domain별 문서 `docs/use-cases/` | PASS |
| 중복 Use Case 없음 | PASS (overview.md 4절 Duplication) |
| TASKS.md 완료 조건 1 (`docs/use-cases/`에 기능 문서) | PASS |

검증:
- 용어: GLOSSARY.md 공식 용어 사용 (Meal Record, Meal Photo, Food Recognition, Recognition Result, Food Item, Daily Intake, Monthly Eating Habit, Macro, Daily Calorie Goal, Manual Entry 등)
- 민감정보: 산출물에서 IP 주소 패턴, Host 주소, 계정 ID, 비밀번호·Token·Key 값 검색 결과 없음. Host는 역할 이름(Test Host, Stage Host, Pub Host)만 사용

추가 확인 필요 사항 (open-request.md):
- Q-18 Email Login 방식 (비밀번호 + Email 인증 + 재설정 메일)
- Q-19 저장된 Meal Record 수정·삭제, 저장 전 Food Item 추가·삭제 허용
- Q-20 앨범 사진 선택 등록, 식사 일시 지정
- Q-21 하루 경계 시간대
- Q-22 같은 Email의 SNS·Email Account 연결 정책
- 기존 미답변 Q-16, Q-17 (WA-13, WA-14로 진행)

TBD 항목:
- 모든 Related Requirements(REQ ID) → TASK-00000004
- 모든 Related APIs → TASK-00000008 IA 설계 / Related Screens → Screen Definition 단계
- 약관·개인정보(외부 AI 전송) 동의 항목, 비밀번호 규칙, 로그인 상태 갱신·만료, 로그인 실패 제한, 계정 삭제 시 SNS 연결 해제·Backup 삭제 → 보안 정책 TASK-00000006
- 인식 응답 시간 기준(RC-10), Daily Calorie Goal 허용 범위, 목표 달성 판정 기준, Manual Entry의 Recognition Limit 적용 여부
- Daily Calorie Goal 변경 이력 보관 여부 → 도메인 분석 TASK-00000005
- 되돌릴 수 없는 Database 변경 시 조치, 외부 연동 확인 방법 → 배포·운영 설계

후속 제안:
- Q-18 ~ Q-22 답변 후 `PLAN/reference/decisions.md`에 D 또는 WA로 반영하고, 영향 Use Case(overview.md 6절)를 수정한다.
