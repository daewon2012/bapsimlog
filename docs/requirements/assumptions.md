# 밥심로그 Requirements Assumptions

- 작성 : TASK-00000004 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/requirement.md` 28절
- 원본 : 사용자 결정·작업 가정은 `PLAN/reference/decisions.md`, 제품 가정(A-xx)은 `PLAN/reference/product-definition.md` 10절에 있다. 이 문서는 **요구사항이 어느 가정에 기대는지**와 요구사항 단계에서 새로 둔 해석(AS-xx)을 기록한다.
- 모든 가정의 Status는 **Needs Validation**이다. 사용자 답변이 가정과 다르면 아래 "영향 요구사항"을 수정한다.

```mermaid
flowchart LR
    D["사용자 결정 D-xx<br/>(확정)"] --> REQ["Requirement"]
    SRC["Require.md SRC-xx<br/>(확정)"] --> REQ
    WA["작업 가정 WA-xx<br/>(Needs Validation)"] -.->|가정 기반 표시| REQ
    AS["요구사항 단계 해석 AS-xx<br/>(Needs Validation)"] -.-> REQ
    REQ --> CHK{"답변이<br/>가정과 다름?"}
    CHK -->|예| FIX["영향 요구사항 수정<br/>(ID 유지, 변경 이력)"]
```

---

## 1. 작업 가정(WA)별 영향 요구사항

| WA | 가정 요지 | 관련 질문 | 영향 요구사항 | Status |
|---|---|---|---|---|
| WA-02 | SNS Login은 Google·Apple·Kakao + Email | Q-02, Q-16 | FR-AUTH-001 | Needs Validation |
| WA-03 | Android target SDK 36, iOS 최소 15.0 (15.8.6 검증) | Q-03 | NFR-COMP-002, NFR-COMP-003 | Needs Validation |
| WA-04 | Compose 파일·Script는 v1 1.29.2와 v2 모두 호환 | Q-04 | FR-OPS-003, NFR-COMP-005 | Needs Validation |
| WA-05 | Guest·Offline 기록 없음, 단절 시 오류 안내 후 재시도 | Q-05 | FR-AUTH-014, FR-COM-001, FR-MEAL-016, NFR-SEC-001 | Needs Validation |
| WA-06 | 관리자 Web 없음, Script·DB로 운영 | Q-06 | NFR-OPER-001 | Needs Validation |
| WA-07 | 월간 화면 내용 (추이, 달성 일수, Macro 균형, 달력, 시간대 분포) | Q-07 | FR-INTAKE-007 ~ FR-INTAKE-012 | Needs Validation |
| WA-08 | Recognition Result 종류·양 수정, 인식 실패 시 Manual Entry | Q-08 | FR-MEAL-007 ~ FR-MEAL-011, FR-MEAL-018 | Needs Validation |
| WA-09 | 외부 AI(Vision LLM) 결과 사용, 별도 영양 DB 없음, 교체 가능 | Q-09 | FR-MEAL-005, NFR-MAIN-001, NFR-SEC-009 | Needs Validation |
| WA-10 | 1차 범위는 Server 배포 + App 내부 테스트 배포 | Q-10 | FR-OPS-009, NFR-DEPLOY-007 | Needs Validation |
| WA-11 | Daily Calorie Goal 제공 (기본 2,000 kcal), 체중 기록 없음 | Q-11 | FR-AUTH-003, FR-AUTH-005, FR-USER-001, FR-USER-002, FR-INTAKE-002 | Needs Validation |
| WA-12 | 한국어, 국내 출시, 문자열 리소스 분리 | Q-12 | NFR-L10N-001, NFR-L10N-002 | Needs Validation |
| WA-13 | 앱 내 계정 삭제, Meal Record·Meal Photo 삭제 | Q-16 | FR-AUTH-016, FR-USER-003 ~ FR-USER-005, NFR-AUDIT-002, NFR-PRIV-005 | Needs Validation |
| WA-14 | Recognition Limit 하루 30회, 설정값 | Q-17 | FR-MEAL-012, NFR-OPER-002 | Needs Validation |
| WA-15 | Server API는 App Variant 무관 | - | NFR-MAIN-002 | Needs Validation |
| WA-16 | Meal Photo는 Server 보관, 계정 삭제 시까지 | - | FR-MEAL-015, FR-MEAL-016, FR-MEAL-019, FR-USER-004, NFR-PRIV-005, NFR-REL-006 | Needs Validation |
| WA-17 | Pub Host = Test Host 구성, 외부 HTTPS 경로 있음 | - | FR-OPS-005, NFR-COMP-006, NFR-SEC-003 | Needs Validation |
| WA-18 | Test·Stage Host에서 외부 Outbound 통신 가능 | - | FR-MEAL-008, FR-OPS-005, FR-OPS-008 | Needs Validation |
| WA-19 | Email + 비밀번호, 가입 시 Email 인증, 메일 Link로 재설정 | Q-18 | FR-AUTH-005 ~ FR-AUTH-011, NFR-SEC-004 | Needs Validation |
| WA-20 | 저장된 Meal Record 수정(Food Item·양·일시)·삭제 허용 | Q-19 | FR-MEAL-010, FR-MEAL-018, FR-MEAL-019 | Needs Validation |
| WA-21 | 앨범 선택 허용, 식사 일시 변경 가능 | Q-20 | FR-MEAL-002, FR-MEAL-013 | Needs Validation |
| WA-22 | 하루 경계는 User 기기 시간대 00:00, UTC + 시간대 저장 | Q-21 | FR-INTAKE-001, FR-INTAKE-006, FR-MEAL-012, FR-MEAL-013, NFR-INTEG-003 | Needs Validation |
| WA-23 | Login Method가 다르면 별도 Account, 연결 기능 없음 | Q-22 | FR-AUTH-004, FR-AUTH-010 | Needs Validation |
| WA-24 | 저장 전 Recognition Result는 App 종료 시 버림 | Q-23 | FR-MEAL-016, NFR-PRIV-005 | Needs Validation |
| WA-25 | Recognition Limit은 AI 실제 호출 요청만 포함, AI 오류는 차감 안 함 | Q-24 | FR-MEAL-007, FR-MEAL-008, FR-MEAL-009, FR-MEAL-011, FR-MEAL-012 | Needs Validation |
| WA-26 | App 미설치 기기의 Email Link는 Server Web 안내 페이지 | Q-25 | FR-AUTH-012 | Needs Validation |
| WA-27 | Android는 Apple 로그인 미제공 | Q-26 | FR-AUTH-001, NFR-COMP-004 | Needs Validation |
| WA-28 | 여러 기기 동시 로그인 허용 | Q-27 | FR-AUTH-017, FR-INTAKE-006, NFR-INTEG-002 | Needs Validation |
| WA-29 | 앨범 사진 식사 일시 기본값 = EXIF 촬영 일시, 없으면 등록 시각 | Q-28 | FR-MEAL-002, FR-MEAL-013 | Needs Validation |
| WA-30 | 계정 삭제 부분 실패 시 삭제 상태 전환, Server 재시도 정리 | Q-29 | FR-AUTH-016, FR-USER-006, NFR-OPER-005, NFR-PRIV-005, NFR-REL-006 | Needs Validation |
| WA-31 | Daily Calorie Goal 허용 범위 1,000 ~ 5,000 kcal (정수) | Q-30 | FR-USER-001 | Needs Validation |
| WA-32 | 목표 달성일 = Meal Record 1건 이상이고 Daily Intake ≤ Goal | Q-31 | FR-INTAKE-008 | Needs Validation |
| WA-33 | P95 : Food Recognition·Manual Entry 추정 ≤ 15초, 그 밖의 조회·저장 API ≤ 1초 | Q-32 | NFR-PERF-001, NFR-PERF-002, NFR-REL-008, FR-MEAL-008 | Needs Validation |
| WA-34 | 초기 가입 1,000명, 동시 50명, Host 1대 | Q-33 | NFR-SCALE-001, NFR-SCALE-002, NFR-PERF-002 | Needs Validation |
| WA-35 | 가용성 월 99%, 배포 중단 5분 이내, DB Backup 하루 1회·14일 보관, RPO 24시간, RTO 4시간 | Q-34 | NFR-AVAIL-001, NFR-AVAIL-002, NFR-BACKUP-001, NFR-BACKUP-002, NFR-BACKUP-004, NFR-RECOVERY-001 | Needs Validation |
| WA-36 | Meal Photo JPEG·PNG·HEIC → 긴 변 1,600px JPEG, 최대 5MB. 양 0 초과 5,000 g 이하. 텍스트 최대 200자 | Q-35 | FR-MEAL-001, FR-MEAL-004, FR-MEAL-014, NFR-PERF-003, NFR-COMP-007, NFR-SCALE-002 | Needs Validation |
| WA-37 | 식사 시간대 아침 05~10, 점심 10~15, 저녁 15~21, 야식 21~05. Macro 비율 = Calorie 비중 (4/4/9 kcal/g) | Q-36 | FR-INTAKE-009, FR-INTAKE-011 | Needs Validation |
| WA-38 | 전체 하루 AI 호출 상한 설정값 (기본 비활성), 월 비용 금액 TBD | Q-37 | NFR-OPER-003, FR-MEAL-012 | Needs Validation |
| WA-39 | Recognition Limit 도달·AI 장애 시 Direct Entry (이름·Calorie 필수, Macro 선택), Limit 미포함 | TASK-00000004 Gap | FR-MEAL-020, FR-MEAL-006, FR-MEAL-007, FR-MEAL-008, FR-MEAL-012 | Needs Validation |
| WA-40 | 삭제 데이터 운영 DB 즉시 삭제, Backup은 14일 만료 시 소멸, 복구 후 삭제 기록으로 재삭제, 처리 방침 고지 | NFR-PRIV-005 충돌 | NFR-PRIV-005, NFR-BACKUP-004, NFR-AUDIT-002 | Needs Validation |

- 사용하지 않은 WA : WA-01 (D-01로 해소).
- 가정 기반 요구사항 수 : FR 46 / 68, NFR 31 / 93 (WA-31 ~ WA-40 반영 후) (각 문서 Summary Table의 Basis 열에 `가정 기반` 표시).

## 2. 제품 가정(A)별 영향 요구사항

| A | 가정 요지 | 영향 요구사항 | Status |
|---|---|---|---|
| A-01 | User는 현재 수동 기록 또는 기록하지 않음 | (요구사항 직접 영향 없음, 제품 가치 근거) | Needs Validation |
| A-02 | Operator는 1인 개발자가 겸함 | NFR-AVAIL-001, NFR-AVAIL-003, NFR-OPER-004 | Needs Validation |
| A-03 | Android·iOS 같은 기능 | NFR-COMP-004 | Needs Validation |
| A-04 | User 기록은 본인만 조회 (공유 없음) | FR-AUTH-014, NFR-SEC-002 | Needs Validation |
| A-05 | AI 인식은 Server를 거침 (App 직접 호출 없음) | FR-MEAL-005, NFR-SEC-009 | Needs Validation |

## 3. 요구사항 단계에서 둔 해석 (AS)

결정 문서에 명시되지 않아 요구사항 작성 중 해석한 항목이다. 사용자 결정이 아니며, 보안 정책·설계 단계에서 다시 확인한다.

| ID | 해석 | 근거 | 영향 요구사항 | Status |
|---|---|---|---|---|
| AS-01 | 인증 없이 허용하는 요청은 로그인·가입·재설정·Email Link 처리·Health Check로 한정한다. | WA-05, WA-26, UC-OPS-004 | NFR-SEC-001, NFR-OBS-001 | Needs Validation (TASK-00000006) |
| AS-02 | Recognition Result의 Food Item 종류 변경·추가에 따른 AI 재추정도 "AI 실제 호출 요청"으로 Recognition Limit에 포함한다. | WA-25 ("AI를 실제 호출한 요청") | FR-MEAL-009, FR-MEAL-010, FR-MEAL-012 | Needs Validation |
| AS-03 | Food Item 추가·제외를 허용할 경우 저장하려면 Food Item이 최소 1개 있어야 한다. | Meal Record 정의 (GLOSSARY) | FR-MEAL-010 | Needs Validation (Q-19) |
| AS-04 | Account 생성 시 동의 시각과 동의한 문서 버전을 기록한다. | RC-12, 동의 증빙 필요 | NFR-PRIV-001 | Needs Validation (TASK-00000006) |
| AS-05 | Manual Entry(사진 없음)의 식사 일시 기본값은 입력(등록) 시각이다. | WA-21 ("기본 촬영·등록 시각") | FR-MEAL-013 | Needs Validation |
| AS-06 | Account Deletion 처리 중에는 해당 Account의 다른 기능 요청을 거부한다. | SCN-ERR-USER-004 | FR-USER-003 | Needs Validation |
| AS-07 | Host 재부팅·Container 비정상 종료 후 자동 재기동을 요구한다. | A-02 (1인 운영) | NFR-AVAIL-003 | Needs Validation |
| AS-08 | 사진 흐름(인식 실패·장애·한도 도달)에서 Direct Entry로 넘어가면 해당 Meal Photo를 Meal Record에 함께 저장하고, Direct Entry 값은 AI 추정값이 아닌 직접 입력 값으로 구분 표시한다. 입력하지 않은 Macro는 "입력 없음"으로 둔다. | WA-39, FR-MEAL-011과의 일관성 | FR-MEAL-020, FR-MEAL-006 | Needs Validation |
| AS-09 | 식사 시간대 경계 시각은 뒤 구간에 포함한다 (예: 10:00은 점심). | WA-37 | FR-INTAKE-011 | Needs Validation |

## 변경 이력
| 날짜 | 내용 |
|---|---|
| 2026-12-12 | TASK-00000004 최초 작성 |
| 2026-12-12 | 재작업: WA-31 ~ WA-40 행 추가, AS-08·AS-09 추가, 가정 기반 수 갱신 |
