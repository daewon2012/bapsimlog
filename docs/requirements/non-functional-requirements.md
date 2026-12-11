# 밥심로그 Non-Functional Requirements

- 작성 : TASK-00000004 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/requirement.md` 9 ~ 22절, 33절
- 범위 : S1 App(Android·iOS) + Server System (D-02). 결제 제외 (D-04).
- 기준 우선순위 : 사용자 결정(D-xx) > `PLAN/Require.md`(SRC-xx) > 작업 가정(WA-xx)
- 관련 문서 : [functional-requirements.md](functional-requirements.md), [requirements-traceability.md](requirements-traceability.md), [assumptions.md](assumptions.md), [open-questions.md](open-questions.md)

---

## 1. Overview

이 문서는 밥심로그가 **어느 수준으로**(HOW WELL) 동작해야 하는지와 지켜야 하는 제약을 정의한다.

- 근거가 없는 수치는 만들지 않고 `TBD`로 둔다. 결정이 필요한 값은 [open-questions.md](open-questions.md)의 OQ ID로 연결한다.
- Framework·제품 선정은 하지 않는다 (지침서 22절). 단, 사용자가 이미 확정한 기술(아래 1.1)은 **Constraint**로 참조한다.
- **기반** 표기 : `확정` / `가정 기반 (WA-xx)` / `TBD`. 모든 요구사항의 Status는 `Draft`이다.
- 각 NFR은 Acceptance Criteria(AC)와 관련 Use Case·Scenario(있는 경우)를 가진다.

### 1.1 확정 제약 (Constraint 참조, 새 ID 없음)
| ID | 제약 | 출처 | 적용 NFR |
|---|---|---|---|
| TC-01 | Mobile App은 Flutter 3.32.0을 최대한 활용한다. | SRC-06, SRC-09 | NFR-COMP-001 |
| TC-02 | 대상 OS : Android 16 (API 36), iOS 15.8.6 | SRC-10 (해석 WA-03) | NFR-COMP-002, 003 |
| TC-03 | Server System은 Docker Container로 실행한다. | SRC-07 | NFR-DEPLOY-001 |
| TC-04 | 배포는 Docker Compose를 사용한다. | SRC-08, SRC-16 | NFR-DEPLOY-002, NFR-COMP-005 |
| TC-05 | Database는 Postgres를 사용한다. | SRC-13 | NFR-COMP-008 |
| TC-06 | Docker 이미지는 개발 PC에서 빌드하고, ssh로 Script를 실행하며 scp로 이미지를 Host에 복사한다. | SRC-14, SRC-15 | NFR-DEPLOY-003 |
| BC-01 | 하나의 App에는 하나의 App Style만 일관되게 적용한다 (본 프로젝트 S1). | SRC-03, RC-11, D-02 | 모든 Mobile 요구사항 |
| BC-03 | 1인 개발·운영 | [FLT], A-02 | NFR-OPER-004 |
| BC-04 | 개발 일정·운영 비용·AI 사용 비용 한도 TBD | - | NFR-OPER-003 |

---

## 2. Summary Table

| ID | Category | Requirement | Target | Priority | Basis | Status |
|---|---|---|---|---|---|---|
| NFR-PERF-001 | Performance | Food Recognition 응답 시간 | P95 ≤ 15초 | Must | 가정 기반 (WA-33) | Draft |
| NFR-PERF-002 | Performance | 조회·저장 API 응답 시간 | P95 ≤ 1초 | Should | 가정 기반 (WA-33) | Draft |
| NFR-PERF-003 | Performance | Meal Photo 전송 크기 제한·변환 | 긴 변 1,600px JPEG, 최대 5MB | Must | 가정 기반 (WA-36) | Draft |
| NFR-PERF-004 | Performance | 대기 중 진행 상태 표시 | Server 요청 진행 중 100% 표시 | Should | 확정 | Draft |
| NFR-PERF-005 | Performance | App 시작부터 홈 표시까지 시간 | TBD | Could | TBD | Draft |
| NFR-SEC-001 | Security | User 데이터 요청은 인증 필수 | 비인증 요청 거부 100% | Must | 가정 기반 (WA-05) | Draft |
| NFR-SEC-002 | Security | 본인 데이터만 접근 | 타 User 접근 0건 | Must | 확정 (A-04) | Draft |
| NFR-SEC-003 | Security | 전송 구간 암호화 | 모든 App·Server, Server·외부 통신 TLS | Must | 가정 기반 (WA-17) | Draft |
| NFR-SEC-004 | Security | 비밀번호 비가역 저장 | 평문·복호화 가능 저장 0건 | Must | 가정 기반 (WA-19) | Draft |
| NFR-SEC-005 | Security | 인증 실패·Account 존재 비노출 | 응답 구분 불가 | Must | 확정 | Draft |
| NFR-SEC-006 | Security | 로그인 반복 실패 제한 | 횟수·대기 시간 TBD | Must | TBD (TASK-00000006) | Draft |
| NFR-SEC-007 | Security | 메일 발송 요청 제한 | 간격·횟수 TBD | Must | TBD (TASK-00000006) | Draft |
| NFR-SEC-008 | Security | Secret 관리 | 문서·코드·Log·이미지 내 Secret 0건 | Must | 확정 (AGENTS.md) | Draft |
| NFR-SEC-009 | Security | 외부 서비스 Secret은 Server System에만 | App 패키지 내 0건 | Must | 확정 (A-05) | Draft |
| NFR-SEC-010 | Security | 기기 Login Session 보안 저장 | OS 보안 저장소 사용 | Must | 확정 | Draft |
| NFR-SEC-011 | Security | Login Session 만료·갱신·무효화 | 기간 TBD | Must | TBD (TASK-00000006) | Draft |
| NFR-SEC-012 | Security | Email Link 기한·재사용 제한 | 기한 TBD | Must | TBD (TASK-00000006) | Draft |
| NFR-SEC-013 | Security | Server 측 입력 최종 검증 | 우회 요청 거부 100% | Must | 확정 | Draft |
| NFR-SEC-014 | Security | 오류 응답 내부 정보 비노출 | Stack·경로·Secret 노출 0건 | Must | 확정 | Draft |
| NFR-PRIV-001 | Privacy | 약관·개인정보 처리 동의 (외부 AI 전송 포함) | 동의 없는 Account 0건 | Must | 확정 (RC-12, 항목 TBD) | Draft |
| NFR-PRIV-002 | Privacy | Log에 개인 식사 데이터 미기록 | Meal Photo·Food Item·Email 원문 0건 | Must | 확정 | Draft |
| NFR-PRIV-003 | Privacy | 외부 AI 전송 데이터 최소화 | User 식별 정보 전송 0건 | Should | 확정 (RC-12) | Draft |
| NFR-PRIV-004 | Privacy | Meal Photo 위치 메타데이터 처리 | TBD (TASK-00000006) | Should | TBD | Draft |
| NFR-PRIV-005 | Privacy | 삭제 데이터 미보관 | 운영 저장소 즉시 삭제, Backup 14일 내 소멸 | Must | 가정 기반 (WA-13, WA-16, WA-30, WA-40) | Draft |
| NFR-PRIV-006 | Privacy | 개인정보 처리 방침 접근·스토어 신고 | App 안에서 접근 가능 | Must | 확정 (R-05) | Draft |
| NFR-SCALE-001 | Scalability | User 수·동시 사용자 | 가입 1,000명, 동시 50명, Host 1대 | Should | 가정 기반 (WA-34) | Draft |
| NFR-SCALE-002 | Scalability | Meal Photo·Database 저장 용량 증가 | 산정 기준 WA-34·36, 기록 수·증설 기준 TBD | Should | 가정 기반 (WA-34, WA-36) | Draft |
| NFR-AVAIL-001 | Availability | Pub Host 서비스 가용성 목표 | 월 99% 이상 | Should | 가정 기반 (WA-35) | Draft |
| NFR-AVAIL-002 | Availability | 배포 중 서비스 중단 허용 시간 | 5분 이내 | Should | 가정 기반 (WA-35) | Draft |
| NFR-AVAIL-003 | Availability | Host 재부팅·Container 비정상 종료 후 자동 재기동 | Operator 조작 없이 재기동 | Should | 확정 (A-02) | Draft |
| NFR-AVAIL-004 | Availability | 외부 시스템 장애 격리 | 조회 기능 영향 0 | Should | 확정 | Draft |
| NFR-REL-001 | Reliability | Meal Record 저장 중복 방지 | 재시도 시 1건만 생성 | Must | 확정 | Draft |
| NFR-REL-002 | Reliability | 삭제·목표 저장·Account Deletion 멱등 | 반복 요청 결과 동일 | Must | 확정 | Draft |
| NFR-REL-003 | Reliability | 동시 생성 요청 시 하나만 생성 | Account 중복 0건 | Must | 확정 | Draft |
| NFR-REL-004 | Reliability | 요청 단위 원자성 | 부분 반영 0건 | Must | 확정 | Draft |
| NFR-REL-005 | Reliability | 외부 AI 자동 재시도 | Count·Interval TBD | Should | TBD | Draft |
| NFR-REL-006 | Reliability | 배경 정리 작업 재시도·지속성 | 재시작 후에도 정리 대상 유지 | Must | 가정 기반 (WA-30) | Draft |
| NFR-REL-007 | Reliability | 불완전 업로드 폐기 | 불완전 파일 잔존 0건 | Must | 확정 | Draft |
| NFR-REL-008 | Reliability | 외부 호출 시간 한도 | 모든 외부 호출에 한도 설정 (값 TBD) | Must | 확정 (값 TBD) | Draft |
| NFR-INTEG-001 | Data Integrity | 집계 일관성 | Daily·Monthly 합계 = Meal Record 합 | Must | 확정 | Draft |
| NFR-INTEG-002 | Data Integrity | 동시 수정 충돌 감지 | 나중 수정 거부 | Must | 가정 기반 (WA-28) | Draft |
| NFR-INTEG-003 | Data Integrity | 일시 저장 기준 | UTC + User 시간대 | Must | 가정 기반 (WA-22) | Draft |
| NFR-INTEG-004 | Data Integrity | 단위·합계 계산 | kcal, g, Server 계산 | Must | 확정 (CR-04) | Draft |
| NFR-MAIN-001 | Maintainability | AI 제공자 교체 가능 | Mobile App 변경 없이 교체 | Must | 가정 기반 (WA-09) | Draft |
| NFR-MAIN-002 | Maintainability | App Variant 무관 Server API | S1 전용 분기 0 | Should | 가정 기반 (WA-15) | Draft |
| NFR-MAIN-003 | Maintainability | 설정 외부화 | 환경 차이는 env 파일만 | Must | 확정 (AGENTS.md) | Draft |
| NFR-MAIN-004 | Maintainability | Database 구조 변경 버전 관리 | 모든 환경 같은 순서 적용 | Must | 확정 | Draft |
| NFR-MAIN-005 | Maintainability | App·Server 버전 호환 관리 | 최소 지원 App 버전 식별 | Must | 확정 | Draft |
| NFR-MAIN-006 | Maintainability | 회귀 테스트 | 코드 변경 시 통과 필수, Coverage TBD | Must | 확정 (AGENTS.md, TEST.md) | Draft |
| NFR-OBS-001 | Observability | Health Check와 버전 확인 | 제공 | Must | 확정 | Draft |
| NFR-OBS-002 | Observability | 오류 Log | 오류 식별자·요청 종류·시각 | Must | 확정 | Draft |
| NFR-OBS-003 | Observability | 외부 연동 호출 기록 | 응답 시간·결과 | Must | 확정 | Draft |
| NFR-OBS-004 | Observability | 저장 공간·Database 연결 상태 확인 | 확인 가능 | Should | 확정 | Draft |
| NFR-OBS-005 | Observability | Log 보관 기간·Alert | TBD | Could | TBD | Draft |
| NFR-OBS-006 | Observability | Mobile App 오류 수집 | TBD | Could | TBD | Draft |
| NFR-ACCESS-001 | Accessibility | OS 글자 크기 확대 대응 | 확대 배율 TBD | Should | TBD (배율) | Draft |
| NFR-ACCESS-002 | Accessibility | Screen Reader Label | 주요 조작 100% | Should | 확정 | Draft |
| NFR-ACCESS-003 | Accessibility | Touch Target 크기 | Android 48dp / iOS 44pt 이상 | Should | 확정 (Platform 지침) | Draft |
| NFR-ACCESS-004 | Accessibility | 색상만으로 정보 전달 금지, 대비 기준 | WCAG 적용 여부 TBD | Could | TBD | Draft |
| NFR-COMP-001 | Compatibility | Flutter 3.32.0 단일 Code Base | Android·iOS 공통 | Must | 확정 (TC-01) | Draft |
| NFR-COMP-002 | Compatibility | Android 지원 버전 | compile/target SDK 36 | Must | 가정 기반 (WA-03) | Draft |
| NFR-COMP-003 | Compatibility | iOS 지원 버전 | 최소 15.0, 15.8.6 검증 | Must | 가정 기반 (WA-03) | Draft |
| NFR-COMP-004 | Compatibility | Android·iOS 기능 동등 | 차이는 WA-27만 | Must | 확정 (A-03, CR-07) | Draft |
| NFR-COMP-005 | Compatibility | Docker Compose v1·v2 호환 | 1.29.2 및 개발 PC v2 | Must | 가정 기반 (WA-04) | Draft |
| NFR-COMP-006 | Compatibility | Host OS | Ubuntu 24.04 | Must | 확정 (Pub Host WA-17) | Draft |
| NFR-COMP-007 | Compatibility | 앨범 사진 형식 | JPEG·PNG·HEIC | Should | 가정 기반 (WA-36) | Draft |
| NFR-COMP-008 | Compatibility | Database 제약 | Postgres | Must | 확정 (TC-05) | Draft |
| NFR-L10N-001 | Localization | 한국어 UI·단위 표기 | 모든 화면 한국어 | Must | 가정 기반 (WA-12) | Draft |
| NFR-L10N-002 | Localization | 문자열 리소스 분리 | 코드 내 표시 문자열 0건 | Should | 가정 기반 (WA-12) | Draft |
| NFR-BACKUP-001 | Backup | Pub Host Database Backup | 하루 1회, 보관 14일 | Must | 가정 기반 (WA-35) | Draft |
| NFR-BACKUP-002 | Backup | Meal Photo Backup | TBD (WA-35는 DB Backup만 정함) | Should | TBD | Draft |
| NFR-BACKUP-003 | Backup | Backup 저장 위치·암호화 | TBD | Should | TBD | Draft |
| NFR-BACKUP-004 | Backup | Backup 안의 삭제 데이터 처리 | 보관 14일 만료 시 소멸, 복구 후 재삭제 | Must | 가정 기반 (WA-40, WA-35) | Draft |
| NFR-BACKUP-005 | Backup | Backup 복원 검증 | 주기 TBD | Should | TBD | Draft |
| NFR-RECOVERY-001 | Recovery | RPO / RTO | RPO 24시간, RTO 4시간 | Should | 가정 기반 (WA-35) | Draft |
| NFR-RECOVERY-002 | Recovery | 이전 버전으로 서비스 복구 | 이전 버전 1개 이상 유지 | Must | 확정 | Draft |
| NFR-RECOVERY-003 | Recovery | 설정 복구 | Secret 외 설정 재현 가능 | Must | 확정 | Draft |
| NFR-RECOVERY-004 | Recovery | Database 복원 절차 | Test Host에서 검증 | Should | 확정 | Draft |
| NFR-AUDIT-001 | Auditability | 배포·되돌리기·확인 기록 | 모든 실행 기록 | Must | 확정 | Draft |
| NFR-AUDIT-002 | Auditability | Account Deletion 처리 기록 | 개인 식사 데이터 제외, 삭제 기록은 Account ID·삭제 일시만 | Must | 가정 기반 (WA-13, WA-40) | Draft |
| NFR-AUDIT-003 | Auditability | 인증 보안 이벤트 기록 | 범위 TBD (TASK-00000006) | Should | TBD | Draft |
| NFR-DEPLOY-001 | Deployability | Server System Docker Container 실행 | 모든 구성 요소 Container | Must | 확정 (TC-03) | Draft |
| NFR-DEPLOY-002 | Deployability | Docker Compose 기동 | Compose로 생성·시작 | Must | 확정 (TC-04) | Draft |
| NFR-DEPLOY-003 | Deployability | 개발 PC 빌드 → scp 복사 → ssh 실행 | Host 빌드 0회 | Must | 확정 (TC-06) | Draft |
| NFR-DEPLOY-004 | Deployability | 한 Release 한 패키지 | 환경별 재빌드 0회 | Must | 확정 (AGENTS.md) | Draft |
| NFR-DEPLOY-005 | Deployability | 환경 지정 배포 | env.test / env.stage / env.pub | Must | 확정 (AGENTS.md) | Draft |
| NFR-DEPLOY-006 | Deployability | 배포 시 데이터 보존 | User 데이터 손실 0건 | Must | 확정 | Draft |
| NFR-DEPLOY-007 | Deployability | Mobile App 내부 테스트 배포 경로 | Play 내부 트랙 / TestFlight | Must | 가정 기반 (WA-10) | Draft |
| NFR-OPER-001 | Operability | 운영 작업은 Script·DB로 수행 | 관리자 Web 없음 | Must | 가정 기반 (WA-06) | Draft |
| NFR-OPER-002 | Operability | Recognition Limit 설정값 | 코드 변경 없이 변경 | Must | 가정 기반 (WA-14) | Draft |
| NFR-OPER-003 | Operability | AI 사용량 확인·전체 하루 AI 호출 상한 | 상한 설정값(기본 비활성), 월 금액 TBD | Should | 가정 기반 (WA-38) | Draft |
| NFR-OPER-004 | Operability | 1인 운영 가능한 단일 명령 | 배포·되돌리기·확인 각 1회 실행 | Must | 확정 (A-02) | Draft |
| NFR-OPER-005 | Operability | 정리 실패 건 확인 수단 | Operator 확인 가능 | Should | 가정 기반 (WA-30) | Draft |

| Category | 수 | Must | Should | Could |
|---|---|---|---|---|
| Performance | 5 | 2 | 2 | 1 |
| Security | 14 | 14 | 0 | 0 |
| Privacy | 6 | 4 | 2 | 0 |
| Scalability | 2 | 0 | 2 | 0 |
| Availability | 4 | 0 | 4 | 0 |
| Reliability | 8 | 7 | 1 | 0 |
| Data Integrity | 4 | 4 | 0 | 0 |
| Maintainability | 6 | 5 | 1 | 0 |
| Observability | 6 | 3 | 1 | 2 |
| Accessibility | 4 | 0 | 3 | 1 |
| Compatibility | 8 | 7 | 1 | 0 |
| Localization | 2 | 1 | 1 | 0 |
| Backup | 5 | 2 | 3 | 0 |
| Recovery | 4 | 2 | 2 | 0 |
| Auditability | 3 | 2 | 1 | 0 |
| Deployability | 7 | 7 | 0 | 0 |
| Operability | 5 | 3 | 2 | 0 |
| **합계** | **93** | **63** | **26** | **4** |

```mermaid
pie title NFR Category 분포 (93)
    "Security·Privacy" : 20
    "Reliability·Integrity" : 12
    "Compatibility·L10N" : 10
    "Deployability·Operability" : 12
    "Backup·Recovery" : 9
    "Maintainability" : 6
    "Observability·Audit" : 9
    "Performance·Scale·Avail" : 11
    "Accessibility" : 4
```

---

## 3. Performance

### NFR-PERF-001 Food Recognition 응답 시간
- Requirement : User가 Meal Photo 사용을 확정(또는 Manual Entry 입력)한 시점부터 Recognition Result 또는 실패 안내가 표시될 때까지의 시간이 목표 이내여야 한다. 이 한도 안에서 Server 자동 재시도(NFR-REL-005)를 수행한다.
- Target : **P95 ≤ 15초** (Server 측 측정, Meal Photo 인식·Manual Entry 추정). 최대 대기 한도는 TBD (Architecture 단계, P95 목표와 정합)
- Priority : Must / Basis : 가정 기반 (WA-33, RC-10)
- Related : UC-MEAL-001, UC-MEAL-003 / SCN-COM-MEAL-001, SCN-BACKEND-MEAL-001, SCN-ERR-MEAL-002
- Acceptance Criteria
  - AC-1 : 정해진 측정 조건에서 100회 요청의 P95가 목표 이하이다.
  - AC-2 : 최대 대기 한도를 넘으면 User에게 실패 안내가 표시된다 (무한 대기 없음).

### NFR-PERF-002 조회 응답 시간
- Requirement : Food Recognition·Manual Entry 추정을 제외한 조회·저장 API(Daily Intake, Monthly Eating Habit, Meal Record 상세·저장·수정·삭제, Daily Calorie Goal 등)는 정상 운영 조건에서 목표 시간 안에 응답해야 한다 (Meal Photo 이미지 전송 제외).
- Target : **P95 ≤ 1초** (Server 측 측정)
- Priority : Should / Basis : 가정 기반 (WA-33)
- Related : UC-INTAKE-001, UC-INTAKE-002, UC-MEAL-002 / SCN-COM-INTAKE-001, SCN-COM-INTAKE-002, SCN-COM-MEAL-004
- Acceptance Criteria
  - AC-1 : WA-34 규모(동시 사용 50명)에서 측정한 조회·저장 API의 Server 측 P95가 1초 이하이다.

### NFR-PERF-003 Meal Photo 전송 크기
- Requirement : S1 App은 확정한 Meal Photo를 Server System이 허용하는 최대 크기·형식 이하로 변환해 전송해야 하며, Server System은 그 기준으로 검증해야 한다 (FR-MEAL-004).
- Target : App 입력 JPEG·PNG·HEIC → **긴 변 1,600px JPEG**로 변환, 업로드 **최대 5MB**
- Priority : Must / Basis : 가정 기반 (WA-36)
- Related : UC-MEAL-001 / SCN-MOBILE-MEAL-001, SCN-MOBILE-MEAL-002, SCN-ERR-MEAL-005, SCN-ERR-NETWORK-003
- Acceptance Criteria
  - AC-1 : 기기 원본이 5MB를 넘는 사진도 변환 후 전송되어 거부되지 않는다.
  - AC-2 : 전송된 Meal Photo는 JPEG이고 긴 변이 1,600px 이하이다.

### NFR-PERF-004 진행 상태 표시
- Requirement : S1 App은 Server System 응답을 기다리는 동안(인식, 저장, 조회) 진행 중임을 표시하고, 같은 변경 요청을 중복으로 보내지 않도록 해야 한다.
- Target : 응답 대기 중 진행 표시 100%
- Priority : Should / Basis : 확정
- Related : UC-MEAL-001 / SCN-COM-MEAL-001, SCN-ERR-MEAL-007
- Acceptance Criteria
  - AC-1 : 인식 요청 중 진행 표시가 보이고, 저장 요청 중 저장 조작이 다시 실행되지 않는다.

### NFR-PERF-005 App 시작 시간
- Requirement : S1 App 실행부터 홈(Daily Intake) 표시까지의 시간 목표를 정한다.
- Target : **TBD** (측정 기기·조건 TBD)
- Priority : Could / Basis : TBD
- Related : UC-AUTH-010, UC-INTAKE-001 / SCN-MOBILE-AUTH-003
- Acceptance Criteria
  - AC-1 : 목표가 정해지면 검증 기기에서 Cold Start 시간을 측정해 목표 이하임을 확인한다.

---

## 4. Security

> 세부 정책(기간, 횟수, 알고리즘, 동의 항목)은 보안 정책(TASK-00000006)에서 확정한다. 여기서는 요구 수준과 검증 조건만 정한다.

### NFR-SEC-001 인증 필수
- Requirement : User 데이터를 조회·변경하는 모든 Server System 요청은 유효한 Login Session이 있어야 처리된다. 인증 없이 허용하는 요청은 로그인·가입·재설정·Email Link 처리·Health Check로 한정한다.
- Target : 비인증 요청 거부 100%
- Priority : Must / Basis : 가정 기반 (WA-05)
- Related : UC-AUTH-010 / SCN-COM-AUTH-006, SCN-ERR-AUTH-011
- Acceptance Criteria
  - AC-1 : 인증이 필요한 모든 요청을 Login Session 없이 보내면 모두 거부된다 (자동 테스트로 전수 확인).

### NFR-SEC-002 본인 데이터 접근 제어
- Requirement : User는 자신의 Account에 속한 데이터(Meal Record, Meal Photo, Daily Calorie Goal, Daily Intake)만 조회·변경할 수 있어야 하며, 다른 User 데이터 요청의 응답은 존재하지 않는 데이터와 구분되지 않아야 한다.
- Target : 타 User 데이터 접근 0건
- Priority : Must / Basis : 확정 (A-04, CR-02)
- Related : UC-AUTH-010, UC-MEAL-002 ~ 004 / SCN-ERR-AUTHZ-001
- Acceptance Criteria
  - AC-1 : User A의 Login Session으로 User B의 Meal Record·Meal Photo를 조회·수정·삭제하면 모두 거부된다.
  - AC-2 : Meal Photo도 Meal Record와 같은 권한 확인을 거쳐야 받을 수 있다 (주소만 알아서 받을 수 없음).

### NFR-SEC-003 전송 구간 암호화
- Requirement : S1 App ↔ Server System, Server System ↔ 외부 시스템, Email Link Web 안내 페이지 통신은 TLS로 암호화되어야 한다. Pub Host에는 외부에서 접근 가능한 HTTPS 경로가 있어야 한다.
- Target : 평문 HTTP 통신 0건 (Test Host 내부 통신 예외 여부 TBD, TASK-00000006)
- Priority : Must / Basis : 가정 기반 (WA-17)
- Related : UC-AUTH-001 ~ 004, UC-MEAL-001 / SCN-COM-AUTH-001, SCN-MOBILE-AUTH-002, SCN-COM-MEAL-001
- Acceptance Criteria
  - AC-1 : Pub Host에 평문 HTTP로 요청하면 처리되지 않는다 (거부 또는 HTTPS 전환).
  - AC-2 : S1 App 릴리즈 빌드는 평문 통신을 허용하지 않는다.

### NFR-SEC-004 비밀번호 저장
- Requirement : Email Login 비밀번호는 원래 값으로 되돌릴 수 없는 형태로만 저장되어야 하며, Log·응답에 포함되지 않아야 한다.
- Target : 평문·복호화 가능 형태 저장 0건
- Priority : Must / Basis : 가정 기반 (WA-19)
- Related : UC-AUTH-002 ~ 004 / SCN-COM-AUTH-002, SCN-COM-AUTH-004
- Acceptance Criteria
  - AC-1 : Database에서 비밀번호 원문을 찾을 수 없다.
  - AC-2 : 가입·로그인·재설정 요청의 Log에 비밀번호가 기록되지 않는다.

### NFR-SEC-005 인증 실패·Account 존재 비노출
- Requirement : Email Login 실패 안내는 Email·비밀번호 중 무엇이 틀렸는지 구분하지 않아야 하고, 비밀번호 재설정 요청 응답은 Account 존재 여부와 관계없이 같아야 한다. 가입 단계의 Email 중복 안내 노출 여부는 TASK-00000006에서 정한다.
- Target : 응답(문구·상태) 구분 불가
- Priority : Must / Basis : 확정 (UC-AUTH-003 E1, UC-AUTH-004 E1)
- Related : UC-AUTH-003, UC-AUTH-004 / SCN-ERR-AUTH-007, SCN-ERR-AUTH-013
- Acceptance Criteria
  - AC-1 : 없는 Email과 틀린 비밀번호의 로그인 실패 응답이 같다.
  - AC-2 : 등록·미등록 Email의 재설정 요청 응답이 같다.

### NFR-SEC-006 로그인 반복 실패 제한
- Requirement : 같은 Account 또는 같은 요청 출처의 Email Login 반복 실패를 제한해야 한다.
- Target : 허용 횟수 **TBD**, 대기 시간 **TBD** (TASK-00000006)
- Priority : Must / Basis : TBD
- Related : UC-AUTH-003 / SCN-ERR-AUTH-007
- Acceptance Criteria
  - AC-1 : 정해진 횟수를 넘겨 실패하면 대기 시간 동안 올바른 비밀번호로도 로그인되지 않는다.

### NFR-SEC-007 메일 발송 요청 제한
- Requirement : Email 인증 메일 재발송과 비밀번호 재설정 메일 요청은 간격·횟수 제한을 받아야 한다.
- Target : 최소 간격 **TBD**, 기간당 횟수 **TBD** (TASK-00000006)
- Priority : Must / Basis : TBD
- Related : UC-AUTH-002, UC-AUTH-004 / SCN-ERR-AUTH-014
- Acceptance Criteria
  - AC-1 : 제한을 넘는 요청은 메일을 발송하지 않는다.

### NFR-SEC-008 Secret 관리
- Requirement : Secret(Host 접속 정보, Database 비밀번호, 외부 서비스 API Key, 서명 Key 등)은 문서·코드·Log·Docker 이미지·Release Package에 포함되지 않아야 하며, env.test.local·env.pub.local(Stage 확정 시 env.stage.local)에만 두고 Git에서 제외해야 한다. 한 환경의 Secret을 다른 환경에 재사용하지 않는다.
- Target : 저장소·이미지·Log 내 Secret 0건
- Priority : Must / Basis : 확정 (AGENTS.md, constraints.md 4절)
- Related : UC-OPS-001 ~ 003 / SCN-COM-OPS-001, SCN-COM-OPS-002
- Acceptance Criteria
  - AC-1 : Git 저장소와 Release Package에서 Secret 값 검색 결과가 없다.
  - AC-2 : env.example에는 Key와 설명만 있고 실제 값이 없다.
  - AC-3 : env.test.local과 env.pub.local의 Secret 값이 서로 다르다.

### NFR-SEC-009 외부 서비스 Secret 위치
- Requirement : AI Food Recognition Service API Key 등 외부 서비스 Secret은 Server System에만 있어야 하며, S1 App 패키지에 포함되지 않아야 한다. S1 App은 AI Food Recognition Service를 직접 호출하지 않는다.
- Target : App 패키지 내 외부 서비스 Secret 0건
- Priority : Must / Basis : 확정 (A-05, WA-09)
- Related : UC-MEAL-001 / SCN-BACKEND-MEAL-001
- Acceptance Criteria
  - AC-1 : Android·iOS 빌드 결과물을 검사해 AI 서비스 Key가 없다.

### NFR-SEC-010 기기 Login Session 보안 저장
- Requirement : S1 App은 Login Session 정보를 OS 보안 저장소(Android Keystore 기반 저장소, iOS Keychain)에 저장해야 하고, 로그아웃·Account Deletion 시 삭제해야 한다. iOS 재설치 후 남은 Keychain 정보와 다른 기기로의 Backup 이전 처리는 TASK-00000006에서 정한다.
- Target : 일반 파일·설정 저장소에 Login Session 저장 0건
- Priority : Must / Basis : 확정
- Related : UC-AUTH-005, UC-AUTH-010 / SCN-MOBILE-AUTH-003, SCN-COM-AUTH-005
- Acceptance Criteria
  - AC-1 : App 데이터 영역의 일반 파일에서 Login Session 값을 찾을 수 없다.
  - AC-2 : 로그아웃 후 보안 저장소에 Login Session이 남지 않는다.

### NFR-SEC-011 Login Session 만료·갱신·무효화
- Requirement : Login Session은 유효 기간을 가지며, 갱신·무효화(로그아웃, 비밀번호 재설정, Account Deletion)가 가능해야 한다.
- Target : 유효 기간 **TBD**, 갱신 가능 기간 **TBD** (TASK-00000006)
- Priority : Must / Basis : TBD
- Related : UC-AUTH-004, UC-AUTH-005, UC-AUTH-010, UC-USER-002 / SCN-COM-AUTH-006, SCN-ERR-AUTH-011, SCN-ERR-AUTH-012
- Acceptance Criteria
  - AC-1 : 유효 기간이 지난 Login Session으로 보낸 요청은 거부된다.
  - AC-2 : 무효화된 Login Session은 갱신할 수 없다.

### NFR-SEC-012 Email Link 기한·재사용 제한
- Requirement : Email 인증 Link와 비밀번호 재설정 Link는 유효 기한을 가지며, 변조된 Link는 거부되어야 한다. 재사용 허용 여부는 TASK-00000006에서 정한다.
- Target : 유효 기한 **TBD**
- Priority : Must / Basis : TBD
- Related : UC-AUTH-002, UC-AUTH-004 / SCN-ERR-AUTH-009
- Acceptance Criteria
  - AC-1 : 기한이 지난 Link와 변조된 Link는 처리되지 않는다.

### NFR-SEC-013 Server 측 입력 검증
- Requirement : Server System은 S1 App의 검사와 관계없이 모든 입력(Email, 비밀번호, Daily Calorie Goal, 음식 이름·양, 식사 일시, Meal Photo)을 최종 검증해야 한다.
- Target : 규칙을 어긴 요청 거부 100%
- Priority : Must / Basis : 확정
- Related : UC-AUTH-002, UC-USER-001, UC-MEAL-001, UC-MEAL-003 / SCN-ERR-AUTH-006, SCN-ERR-USER-001, SCN-ERR-MEAL-004, SCN-ERR-MEAL-005
- Acceptance Criteria
  - AC-1 : App을 거치지 않고 규칙을 어긴 값을 직접 보내도 저장되지 않는다.

### NFR-SEC-014 오류 응답 내부 정보 비노출
- Requirement : User에게 보내는 오류 응답과 Web 안내 페이지에는 Stack 정보, 내부 경로, Query, Secret, 외부 서비스 오류 원문이 포함되지 않아야 한다.
- Target : 노출 0건
- Priority : Must / Basis : 확정
- Related : 모든 User Use Case / SCN-ERR-SYSTEM-001
- Acceptance Criteria
  - AC-1 : 강제로 내부 오류를 발생시킨 응답에 Stack·경로 정보가 없다.

---

## 5. Privacy

### NFR-PRIV-001 동의 획득
- Requirement : Account 생성(SNS 첫 로그인, Email Sign Up) 전에 서비스 이용약관과 개인정보 처리 방침(Meal Photo·식사 정보의 외부 AI 전송 포함) 동의를 받아야 하며, 동의 시각과 동의한 문서 버전을 기록해야 한다.
- Target : 동의 기록 없는 Account 0건 (동의 항목·필수/선택 구분 TBD, TASK-00000006)
- Priority : Must / Basis : 확정 (RC-12, constraints.md 4절)
- Related : UC-AUTH-001, UC-AUTH-002 / SCN-COM-AUTH-001, SCN-COM-AUTH-002, SCN-ERR-AUTH-004
- Acceptance Criteria
  - AC-1 : 동의 없이 Account가 생성되지 않는다.
  - AC-2 : 모든 Account에 동의 시각과 문서 버전이 남아 있다.

### NFR-PRIV-002 Log 개인정보 미기록
- Requirement : Server System Log에는 Meal Photo 내용, Food Item 이름·양, Email 주소 원문, 비밀번호, Login Session 값을 기록하지 않는다. User는 내부 식별자로만 기록한다.
- Target : 위 항목 Log 기록 0건
- Priority : Must / Basis : 확정 (SCN-BACKEND-MEAL-001, SCN-BACKEND-USER-001 Logging)
- Related : UC-MEAL-001, UC-USER-002 / SCN-BACKEND-MEAL-001, SCN-BACKEND-USER-001
- Acceptance Criteria
  - AC-1 : 가입·기록·삭제 Scenario를 수행한 뒤 Log를 검색해 위 항목이 없다.

### NFR-PRIV-003 외부 AI 전송 최소화
- Requirement : AI Food Recognition Service에는 인식에 필요한 Meal Photo 또는 음식 이름·양 텍스트만 보내고, Email·이름 등 User 식별 정보는 보내지 않는다.
- Target : 외부 AI 요청 내 User 식별 정보 0건
- Priority : Should / Basis : 확정 (RC-12)
- Related : UC-MEAL-001, UC-MEAL-003 / SCN-BACKEND-MEAL-001
- Acceptance Criteria
  - AC-1 : 외부 AI 요청 내용을 확인해 User 식별 정보가 없다.

### NFR-PRIV-004 Meal Photo 위치 메타데이터
- Requirement : Meal Photo의 촬영 위치 등 업무에 필요 없는 메타데이터를 전송·저장 전에 제거할지 정한다. 식사 일시 기본값에 쓰는 촬영 일시(FR-MEAL-013)는 사용한다.
- Target : TBD (TASK-00000006)
- Priority : Should / Basis : TBD
- Related : UC-MEAL-001 / SCN-MOBILE-MEAL-001, SCN-MOBILE-MEAL-002
- Acceptance Criteria
  - AC-1 : 정책이 "제거"로 정해지면, 위치 정보가 있는 사진을 기록한 뒤 저장된 Meal Photo에 위치 정보가 없다.

### NFR-PRIV-005 삭제 데이터 미보관
- Requirement : 삭제한 Meal Record의 Meal Photo, Account Deletion된 Account의 모든 데이터, 저장되지 않은 임시 Meal Photo는 정리 완료 후 운영 저장소(Database, Meal Photo 저장소)에 남지 않아야 한다. Meal Photo는 계정 삭제 전까지 보관한다.
- Target : 운영 저장소에서 즉시 삭제(정리 완료 후 잔존 0건). Backup 안 데이터는 보관 기간 14일 만료 시 소멸하고, Backup 복구 시 삭제 기록으로 재삭제 (NFR-BACKUP-004, WA-40)
- Priority : Must / Basis : 가정 기반 (WA-13, WA-16, WA-24, WA-30, WA-40)
- Related : UC-MEAL-004, UC-USER-002 / SCN-COM-MEAL-006, SCN-BACKEND-USER-001, SCN-ERR-MEAL-013, SCN-ERR-USER-002
- Acceptance Criteria
  - AC-1 : Account Deletion 완료 후 해당 Account 식별자로 Database와 Meal Photo 저장소를 검색해 결과가 없다.

### NFR-PRIV-006 개인정보 처리 방침 접근·스토어 신고
- Requirement : S1 App 안에서 서비스 이용약관과 개인정보 처리 방침을 언제든 열람할 수 있어야 하고, App Distribution Platform 제출 시 개인정보 수집 항목 신고와 iOS 카메라·사진 사용 목적 설명을 갖추어야 한다.
- Target : App 내 열람 가능, 신고 누락 0건
- Priority : Must / Basis : 확정 (R-05, SCN-MOBILE-OPS-001)
- Related : UC-OPS-005, UC-AUTH-001 / SCN-MOBILE-OPS-001, SCN-ERR-OPS-011
- Acceptance Criteria
  - AC-1 : 로그인 후 설정 영역에서 개인정보 처리 방침을 열 수 있다.
  - AC-2 : TestFlight 처리 시 개인정보 항목 누락으로 거절되지 않는다.

---

## 6. Scalability

### NFR-SCALE-001 User 수·동시 사용자
- Requirement : Server System은 목표 User 수와 동시 사용자 수를 처리할 수 있어야 한다.
- Target : 초기 가입 User **1,000명**, 동시 사용 **50명**, Host 1대(Docker Compose) 운영. 1년 후 규모·Peak 요청량 TBD
- Priority : Should / Basis : 가정 기반 (WA-34)
- Related : UC-MEAL-001, UC-INTAKE-001 / SCN-COM-MEAL-001, SCN-COM-INTAKE-001
- Acceptance Criteria
  - AC-1 : Test Host에서 동시 사용 50명 부하로 NFR-PERF-001·002를 만족함을 확인한다.

### NFR-SCALE-002 저장 용량 증가
- Requirement : Meal Photo와 Database는 User·기록 증가에 따라 늘어나므로, 저장 용량 산정 기준과 증설 판단 기준을 정하고 사용량을 확인할 수 있어야 한다 (NFR-OBS-004).
- Target : 산정 기준 = User 1,000명 × User당 하루 기록 수 × Meal Photo 최대 5MB (WA-34, WA-36). User당 하루 기록 수·증설 기준 사용률 **TBD**
- Priority : Should / Basis : 가정 기반 (WA-34, WA-36), 일부 TBD
- Related : UC-MEAL-001 / SCN-ERR-SYSTEM-002, SCN-ERR-OPS-012
- Acceptance Criteria
  - AC-1 : Operator가 Host의 Meal Photo·Database 저장 용량 사용량을 확인할 수 있다.

---

## 7. Availability

### NFR-AVAIL-001 서비스 가용성 목표
- Requirement : Pub Host Server System의 월간 가용성 목표, 측정 위치, 계획 점검 포함 여부를 정한다.
- Target : **월 99% 이상** (Health Check 기준). 계획 점검 포함 여부 TBD
- Priority : Should / Basis : 가정 기반 (WA-35)
- Related : UC-OPS-004 / SCN-COM-OPS-004
- Acceptance Criteria
  - AC-1 : 목표가 정해지면 Health Check 기록으로 월간 가용성을 계산할 수 있다.

### NFR-AVAIL-002 배포 중 서비스 중단
- Requirement : 배포·되돌리기 중 Server System을 사용할 수 없는 시간의 허용 한도와 점검 안내 여부를 정한다. 중단 중 User 요청은 FR-COM-001에 따라 처리된다.
- Target : 배포·되돌리기 1회당 중단 **5분 이내**
- Priority : Should / Basis : 가정 기반 (WA-35)
- Related : UC-OPS-002, UC-OPS-003 / SCN-ERR-SYSTEM-003
- Acceptance Criteria
  - AC-1 : Test Host 배포 중 측정한 중단 시간이 허용 한도 이하이다.

### NFR-AVAIL-003 자동 재기동
- Requirement : Host 재부팅 또는 Container 비정상 종료 후 Server System은 Operator 조작 없이 다시 기동되어야 한다.
- Target : 재부팅 후 Operator 조작 0회로 Health Check 정상
- Priority : Should / Basis : 확정 (A-02 1인 운영)
- Related : UC-OPS-004 / SCN-COM-OPS-004, SCN-ERR-OPS-005
- Acceptance Criteria
  - AC-1 : Test Host를 재부팅하면 Server System이 자동으로 기동되고 Health Check가 정상이 된다.

### NFR-AVAIL-004 외부 시스템 장애 격리
- Requirement : AI Food Recognition Service, SNS Identity Provider, Email 시스템 장애가 해당 외부 시스템을 쓰지 않는 기능(Daily Intake·Monthly 조회, Meal Record 상세·삭제, 기존 Login Session 사용)을 막지 않아야 한다.
- Target : 외부 장애 중 위 기능 정상
- Priority : Should / Basis : 확정
- Related : UC-MEAL-001, UC-INTAKE-001 / SCN-ERR-MEAL-002, SCN-ERR-AUTH-002, SCN-ERR-AUTH-010
- Acceptance Criteria
  - AC-1 : AI 서비스 연결을 차단한 상태에서 Daily Intake 조회와 Meal Record 삭제가 정상 동작한다.

---

## 8. Reliability

### NFR-REL-001 Meal Record 저장 중복 방지
- Requirement : 같은 식사 기록 진행의 저장 요청이 Timeout 재시도·연속 조작으로 여러 번 도착해도 Meal Record는 하나만 생성되고, 재요청에는 기존 결과를 반환해야 한다. 식별 방식은 Architecture 단계에서 정한다.
- Target : 중복 생성 0건
- Priority : Must / Basis : 확정
- Related : UC-MEAL-001 / SCN-ERR-MEAL-007, SCN-ERR-NETWORK-002
- Acceptance Criteria
  - AC-1 : 같은 저장 요청을 3번 보내면 Meal Record가 1건이고 세 응답이 같은 Meal Record를 가리킨다.

### NFR-REL-002 멱등 처리
- Requirement : Meal Record 삭제(이미 삭제됨 → 성공과 같은 결과), Daily Calorie Goal 저장(같은 값 → 같은 결과), Account Deletion(여러 요청 → 하나의 처리로 수렴)은 반복 요청에도 결과가 같아야 한다.
- Target : 반복 요청 결과 동일
- Priority : Must / Basis : 확정
- Related : UC-MEAL-004, UC-USER-001, UC-USER-002 / SCN-ERR-MEAL-008, SCN-ERR-USER-004, SCN-ERR-NETWORK-002
- Acceptance Criteria
  - AC-1 : 같은 삭제 요청을 두 번 보내도 오류가 나지 않고 결과가 같다.

### NFR-REL-003 동시 생성 요청
- Requirement : 같은 SNS 계정의 첫 로그인 요청, 같은 Email의 Email Sign Up 요청이 동시에 와도 Account는 하나만 생성되어야 한다.
- Target : 중복 Account 0건
- Priority : Must / Basis : 확정
- Related : UC-AUTH-001, UC-AUTH-002 / SCN-BACKEND-AUTH-001, SCN-ERR-AUTH-005
- Acceptance Criteria
  - AC-1 : 같은 SNS 계정의 첫 로그인 요청 10건을 동시에 보내도 Account는 1개이다.

### NFR-REL-004 요청 단위 원자성
- Requirement : 하나의 변경 요청은 모두 반영되거나 모두 반영되지 않아야 한다. Meal Record 저장에서 Meal Photo 저장과 Meal Record 저장 중 하나만 성공한 상태가 사용자에게 보이지 않아야 하며, 남은 파일은 정리 대상으로 기록된다.
- Target : 부분 반영 상태 노출 0건
- Priority : Must / Basis : 확정
- Related : UC-MEAL-001, UC-MEAL-003 / SCN-ERR-SYSTEM-001, SCN-ERR-SYSTEM-002, SCN-ERR-MEAL-006
- Acceptance Criteria
  - AC-1 : Meal Record 저장 중 Database 오류를 일으키면 Meal Record가 없고, 업로드된 Meal Photo는 정리 대상으로 기록된다.

### NFR-REL-005 외부 AI 자동 재시도
- Requirement : Server System은 AI Food Recognition Service의 재시도 가능한 오류(시간 초과, 일시 오류, 외부 요청 한도)를 NFR-PERF-001 한도 안에서 자동 재시도해야 한다. 음식 없음·입력 오류·Recognition Limit 초과는 재시도하지 않는다.
- Target : 재시도 Count **TBD**, Interval **TBD** (Architecture 단계)
- Priority : Should / Basis : TBD
- Related : UC-MEAL-001 / SCN-BACKEND-MEAL-001, SCN-ERR-MEAL-002
- Acceptance Criteria
  - AC-1 : 첫 호출만 실패하도록 만든 상태에서 User는 성공 결과를 받는다.
  - AC-2 : 음식 없음 응답은 재시도되지 않는다.

### NFR-REL-006 배경 정리 작업
- Requirement : 실패한 Meal Photo 삭제, 저장되지 않은 임시 Meal Photo, SNS 연결 해제 실패, Account Deletion 잔여 데이터는 정리 대상으로 기록되어 Server System이 재시도해야 하며, 정리 대상 기록은 Server System 재시작 후에도 유지되어야 한다.
- Target : 재시도 Count·Interval **TBD**, 재시작 후 정리 대상 유실 0건
- Priority : Must / Basis : 가정 기반 (WA-30, WA-16)
- Related : UC-MEAL-004, UC-USER-002 / SCN-ERR-MEAL-013, SCN-ERR-USER-002, SCN-ERR-USER-003, SCN-ERR-MEAL-012
- Acceptance Criteria
  - AC-1 : Meal Photo 삭제를 실패시킨 뒤 Server System을 재시작하고 원인을 제거하면 해당 파일이 정리된다.

### NFR-REL-007 불완전 업로드 폐기
- Requirement : 전송이 중단된 Meal Photo는 Server System에 저장·인식되지 않아야 하고, 받은 일부 데이터는 버려야 한다. 확정한 Meal Photo는 App 실행 중 유지되어 재전송할 수 있어야 한다.
- Target : 불완전 파일 잔존 0건
- Priority : Must / Basis : 확정
- Related : UC-MEAL-001 / SCN-ERR-NETWORK-003, SCN-MOBILE-MEAL-003
- Acceptance Criteria
  - AC-1 : 업로드 중 연결을 끊으면 Server System에 해당 파일이 남지 않고 Recognition Limit도 바뀌지 않는다.

### NFR-REL-008 외부 호출 시간 한도
- Requirement : Server System의 모든 외부 호출(AI Food Recognition Service, SNS Identity Provider, Email 시스템)과 S1 App의 Server System 호출은 응답 대기 시간 한도를 가져야 한다.
- Target : 호출 종류별 한도 **TBD** (Architecture 단계, Food Recognition은 P95 15초 목표 WA-33과 정합)
- Priority : Must / Basis : 확정 (값 TBD)
- Related : UC-AUTH-001, UC-AUTH-002, UC-MEAL-001 / SCN-ERR-AUTH-002, SCN-ERR-AUTH-010, SCN-ERR-MEAL-002, SCN-ERR-NETWORK-002
- Acceptance Criteria
  - AC-1 : 외부 시스템이 응답하지 않도록 만든 상태에서 요청이 한도 시간 후 실패로 끝난다.

---

## 9. Data Integrity

### NFR-INTEG-001 집계 일관성
- Requirement : Daily Intake의 Calorie·Macro 합계와 Monthly Eating Habit의 값은 조회 시점의 해당 기간 Meal Record 값의 합과 같아야 한다. Meal Record 저장·수정·삭제·식사 일시 변경 후 다음 조회에 반영된다.
- Target : 불일치 0건
- Priority : Must / Basis : 확정
- Related : UC-INTAKE-001, UC-INTAKE-002, UC-MEAL-001, UC-MEAL-003, UC-MEAL-004 / SCN-COM-INTAKE-001, SCN-COM-INTAKE-002, SCN-COM-MEAL-005, SCN-COM-MEAL-006
- Acceptance Criteria
  - AC-1 : 기록·수정·삭제를 섞은 Test 후 날짜별 합계와 Meal Record 합을 비교해 모두 같다.

### NFR-INTEG-002 동시 수정 충돌 감지
- Requirement : 같은 Meal Record를 여러 기기에서 수정·삭제할 때 Server System은 수정 기준 버전을 비교해 충돌을 감지하고 나중 요청을 거부해야 한다 (먼저 저장된 값 유지).
- Target : 덮어쓰기 손실 0건
- Priority : Must / Basis : 가정 기반 (WA-28)
- Related : UC-MEAL-003, UC-MEAL-004 / SCN-ERR-MEAL-009
- Acceptance Criteria
  - AC-1 : 같은 버전 기준으로 수정 요청 2건을 보내면 1건만 반영되고 다른 1건은 충돌로 거부된다.

### NFR-INTEG-003 일시 저장 기준
- Requirement : Meal Record 식사 일시는 UTC로 저장하고 기록 당시 User 시간대(기본 Asia/Seoul)를 함께 저장해야 한다. 날짜별 집계와 Recognition Limit의 하루는 User 시간대 기준 00:00 ~ 24:00이다.
- Target : 시간대 없는 일시 0건
- Priority : Must / Basis : 가정 기반 (WA-22)
- Related : UC-MEAL-001, UC-INTAKE-001 / SCN-ERR-INTAKE-002, SCN-COM-INTAKE-001
- Acceptance Criteria
  - AC-1 : 모든 Meal Record에 UTC 일시와 시간대가 있다.
  - AC-2 : 시간대를 바꾸기 전 저장한 Meal Record의 날짜 소속은 TASK-00000005에서 정한 규칙대로 계산된다.

### NFR-INTEG-004 단위·합계 계산
- Requirement : Calorie는 kcal, Macro는 g 단위로 저장·표시하고, Food Item 합계와 Daily Intake 합계는 Server System이 계산한다 (AI 응답의 합계를 그대로 쓰지 않음). 표시 반올림 규칙은 TBD (Screen 단계).
- Target : 단위 혼용 0건
- Priority : Must / Basis : 확정 (CR-04, D-03)
- Related : UC-MEAL-001, UC-INTAKE-001 / SCN-BACKEND-MEAL-001
- Acceptance Criteria
  - AC-1 : AI 응답의 합계 값이 Food Item 합과 다르게 들어와도 Server System 합계는 Food Item 합과 같다.

---

## 10. Maintainability

### NFR-MAIN-001 AI 제공자 교체
- Requirement : AI Food Recognition Service 제공자를 바꿔도 S1 App과 Recognition Result 형식은 바뀌지 않아야 한다 (Server System 내부 교체).
- Target : 제공자 교체 시 Mobile App 변경 0건
- Priority : Must / Basis : 가정 기반 (WA-09)
- Related : UC-MEAL-001 / SCN-BACKEND-MEAL-001
- Acceptance Criteria
  - AC-1 : Test용 대체 제공자 구현으로 바꿔도 S1 App 회귀 테스트가 통과한다.

### NFR-MAIN-002 App Variant 무관 Server API
- Requirement : Server System 기능은 App Variant(S1·S2·S3)와 무관하게 제공되어 향후 S2·S3 App이 같은 기능을 사용할 수 있어야 한다. 본 프로젝트의 구현·테스트 범위는 S1 App + Server System이다.
- Target : S1 전용 Server 분기 0건
- Priority : Should / Basis : 가정 기반 (WA-15, D-02)
- Related : 모든 User Use Case
- Acceptance Criteria
  - AC-1 : Server System 요청 형식에 App Style에 따른 분기가 없다 (설계 검토로 확인).

### NFR-MAIN-003 설정 외부화
- Requirement : 환경별로 다른 값(외부 서비스 주소, Recognition Limit, 저장 위치, Host 정보)은 코드가 아닌 env 파일(env.sandbox, env.test, env.stage, env.pub와 env.*.local)로 관리하고, env.example에 모든 Key와 설명을 둔다.
- Target : 환경 차이로 인한 코드 변경 0건
- Priority : Must / Basis : 확정 (AGENTS.md)
- Related : UC-OPS-001, UC-OPS-002 / SCN-COM-OPS-002
- Acceptance Criteria
  - AC-1 : 같은 Release Package를 env 파일만 바꿔 Test Host와 Pub Host에 설치할 수 있다.

### NFR-MAIN-004 Database 구조 변경 관리
- Requirement : Database 구조 변경은 버전으로 관리되어 모든 환경에 같은 순서로 적용되어야 하며, 각 변경의 이전 버전 호환 여부가 기록되어야 한다 (되돌리기 판단, FR-OPS-006).
- Target : 수동 구조 변경 0건
- Priority : Must / Basis : 확정
- Related : UC-OPS-002, UC-OPS-003 / SCN-COM-OPS-002, SCN-ERR-OPS-009
- Acceptance Criteria
  - AC-1 : 빈 Database에 모든 구조 변경을 순서대로 적용한 결과와 Test Host Database 구조가 같다.

### NFR-MAIN-005 App·Server 버전 호환 관리
- Requirement : Server System은 지원하는 최소 S1 App 버전을 식별할 수 있어야 하며, 요청 형식을 바꿀 때 지원 중인 App 버전과의 호환을 유지하거나 FR-COM-003으로 업데이트를 안내해야 한다.
- Target : 지원 범위 App의 비정상 동작 0건 (정책 TBD, 배포 설계)
- Priority : Must / Basis : 확정
- Related : UC-OPS-005 / SCN-ERR-SYSTEM-004
- Acceptance Criteria
  - AC-1 : 새 Server 버전 배포 후 지원 범위 안의 이전 App 버전이 회귀 테스트를 통과한다.

### NFR-MAIN-006 회귀 테스트
- Requirement : 코드를 생성·수정하는 작업은 `src/tests/`의 회귀 테스트를 env.sandbox에서 통과해야 완료된다. 테스트 범위와 방법은 `.ai/templates/templates/app/TEST.md`를 따른다.
- Target : 회귀 테스트 통과 100%, Coverage 목표 **TBD**
- Priority : Must / Basis : 확정 (AGENTS.md)
- Related : UC-OPS-001 / SCN-COM-OPS-001
- Acceptance Criteria
  - AC-1 : Release Package 생성 전 회귀 테스트 결과가 모두 통과이다.

---

## 11. Observability

### NFR-OBS-001 Health Check·버전 확인
- Requirement : Server System은 동작 상태와 동작 중인 버전을 확인할 수 있는 Health Check 기능을 제공해야 한다. Health Check 응답에는 Secret·내부 구성 상세를 포함하지 않는다.
- Target : 제공
- Priority : Must / Basis : 확정
- Related : UC-OPS-002, UC-OPS-004 / SCN-COM-OPS-004, SCN-ERR-OPS-005
- Acceptance Criteria
  - AC-1 : Health Check로 정상 여부와 버전을 확인할 수 있다.
  - AC-2 : Database 연결이 끊기면 Health Check가 비정상을 반환한다.

### NFR-OBS-002 오류 Log
- Requirement : Server System은 오류마다 오류 식별자, 요청 종류, 시각, 내부 User 식별자, 진단 정보(개인 데이터·Secret 제외)를 Log로 남겨야 하며, User에게 보인 오류와 Log를 오류 식별자로 연결할 수 있어야 한다.
- Target : 오류 응답의 Log 연결 100%
- Priority : Must / Basis : 확정
- Related : 모든 User Use Case / SCN-ERR-SYSTEM-001, SCN-ERR-SYSTEM-002
- Acceptance Criteria
  - AC-1 : 내부 오류 응답의 식별자로 해당 Log를 찾을 수 있다.

### NFR-OBS-003 외부 연동 호출 기록
- Requirement : AI Food Recognition Service, SNS Identity Provider, Email 시스템 호출마다 요청 종류, 응답 시간, 결과(성공 / 음식 없음 / 오류 / 시간 초과), 외부 오류 코드를 기록해 오류율과 응답 시간을 확인할 수 있어야 한다.
- Target : 외부 호출 기록 100%
- Priority : Must / Basis : 확정 (SCN-BACKEND-MEAL-001)
- Related : UC-MEAL-001, UC-AUTH-001, UC-OPS-004 / SCN-BACKEND-MEAL-001, SCN-COM-OPS-004
- Acceptance Criteria
  - AC-1 : 기간을 지정해 AI 호출 수, 실패 수, 응답 시간 분포를 Log에서 구할 수 있다.

### NFR-OBS-004 저장 공간·Database 상태 확인
- Requirement : Operator는 Host 저장 공간 사용량, Meal Photo 저장 용량, Database 연결 상태를 확인할 수 있어야 한다.
- Target : 확인 수단 제공
- Priority : Should / Basis : 확정
- Related : UC-OPS-004 / SCN-COM-OPS-004, SCN-ERR-SYSTEM-002, SCN-ERR-OPS-012
- Acceptance Criteria
  - AC-1 : Service Health Verification 결과에 저장 공간 사용량이 포함된다.

### NFR-OBS-005 Log 보관·Alert
- Requirement : Log 보관 기간과 장애 Alert(통보 방법·조건) 제공 여부를 정한다.
- Target : 보관 기간 **TBD**, Alert **TBD** (운영 설계)
- Priority : Could / Basis : TBD
- Related : UC-OPS-004
- Acceptance Criteria
  - AC-1 : 정해진 보관 기간이 지난 Log가 자동 정리된다 (정해진 경우).

### NFR-OBS-006 Mobile App 오류 수집
- Requirement : S1 App의 비정상 종료·오류 정보를 수집할지 정한다. 수집 시 개인 데이터는 제외한다 (외부 수집 서비스는 현재 연동 대상 아님, product-definition.md 6절).
- Target : **TBD**
- Priority : Could / Basis : TBD
- Related : UC-OPS-005
- Acceptance Criteria
  - AC-1 : 수집하기로 정하면, 강제 오류 후 수집 결과에 개인 데이터가 없다.

---

## 12. Accessibility

### NFR-ACCESS-001 글자 크기 확대
- Requirement : OS 글자 크기 설정을 키워도 홈·Recognition Result·Meal Record 상세의 Calorie·Macro 값이 잘리거나 겹치지 않아야 한다.
- Target : 지원 최대 배율 **TBD** (Screen 단계)
- Priority : Should / Basis : TBD (배율)
- Related : UC-INTAKE-001, UC-MEAL-001 / SCN-COM-INTAKE-001
- Acceptance Criteria
  - AC-1 : 정해진 최대 배율에서 주요 화면 값이 모두 읽힌다.

### NFR-ACCESS-002 Screen Reader
- Requirement : 촬영 시작, 저장, 날짜 이동 등 주요 조작과 Calorie·Macro 값은 TalkBack·VoiceOver로 읽을 수 있는 Label을 가져야 한다.
- Target : 주요 조작 Label 100%
- Priority : Should / Basis : 확정
- Related : UC-MEAL-001, UC-INTAKE-001
- Acceptance Criteria
  - AC-1 : TalkBack·VoiceOver로 촬영 시작부터 저장까지 진행할 수 있다.

### NFR-ACCESS-003 Touch Target
- Requirement : 조작 요소의 Touch 영역은 Android 48dp, iOS 44pt 이상이어야 한다 (각 Platform 설계 지침).
- Target : 기준 미달 요소 0건
- Priority : Should / Basis : 확정 (Platform 지침)
- Related : 모든 User Use Case
- Acceptance Criteria
  - AC-1 : 주요 화면 조작 요소 크기를 측정해 기준 이상이다.

### NFR-ACCESS-004 색상·대비
- Requirement : 목표 초과 등 상태는 색상만으로 전달하지 않아야 한다. 색상 대비 기준(WCAG 2.1 AA 등) 적용 여부는 UI 디자인 단계에서 정한다.
- Target : **TBD**
- Priority : Could / Basis : TBD
- Related : UC-INTAKE-001 / SCN-COM-INTAKE-001
- Acceptance Criteria
  - AC-1 : 목표 초과 상태가 색상 외 문자·기호로도 표시된다.

---

## 13. Compatibility

### NFR-COMP-001 Flutter 단일 Code Base
- Requirement : S1 App은 Flutter 3.32.0으로 Android·iOS를 하나의 Code Base로 제공한다.
- Target : Flutter 3.32.0
- Priority : Must / Basis : 확정 (TC-01)
- Related : 모든 User Use Case
- Acceptance Criteria
  - AC-1 : 같은 Source로 Android·iOS 빌드가 만들어진다.

### NFR-COMP-002 Android 지원 버전
- Requirement : Android compile/target SDK는 36(Android 16)이며, 최소 SDK는 Flutter 3.32.0 기본값을 따른다 (개발 환경 설계에서 확정).
- Target : target SDK 36
- Priority : Must / Basis : 가정 기반 (WA-03)
- Related : UC-OPS-005 / SCN-MOBILE-OPS-001
- Acceptance Criteria
  - AC-1 : Android 16 기기에서 모든 User Scenario가 동작한다.
  - AC-2 : 빌드 설정의 target SDK가 36이다.

### NFR-COMP-003 iOS 지원 버전
- Requirement : iOS 최소 지원 버전은 15.0이며, iOS 15.8.6 기기에서 검증한다.
- Target : iOS 15.0 이상
- Priority : Must / Basis : 가정 기반 (WA-03)
- Related : UC-OPS-005 / SCN-MOBILE-OPS-001
- Acceptance Criteria
  - AC-1 : iOS 15.8.6 기기에서 모든 User Scenario가 동작한다.

### NFR-COMP-004 Android·iOS 기능 동등
- Requirement : Android와 iOS S1 App은 같은 기능과 업무 흐름을 제공한다. 차이는 Platform 동작(권한, Deep Link, 보안 저장소, 뒤로 가기)과 Android Apple 로그인 미제공(WA-27)뿐이다.
- Target : 기능 차이 = WA-27만
- Priority : Must / Basis : 확정 (A-03, CR-07)
- Related : 모든 User Use Case / SCN-MOBILE-AUTH-001, SCN-MOBILE-MEAL-001, SCN-MOBILE-MEAL-003
- Acceptance Criteria
  - AC-1 : 같은 Test Scenario 목록을 Android·iOS 모두에서 통과한다 (Apple 로그인 항목 제외).

### NFR-COMP-005 Docker Compose 버전 호환
- Requirement : 배포·운영 Script와 Compose 파일은 Host의 Docker Compose 1.29.2(v1, `docker-compose`)와 개발 PC의 v2(`docker compose`)에서 모두 동작해야 하며, v1이 지원하는 문법만 사용한다.
- Target : 두 버전 모두 동작
- Priority : Must / Basis : 가정 기반 (WA-04)
- Related : UC-OPS-002, UC-OPS-003 / SCN-COM-OPS-002, SCN-COM-OPS-003
- Acceptance Criteria
  - AC-1 : 같은 Compose 파일로 Test Host(1.29.2)와 개발 PC에서 Container가 기동된다.

### NFR-COMP-006 Host OS
- Requirement : Server System은 Ubuntu 24.04 Host(Test·Stage)에서 동작해야 한다. Pub Host는 같은 구성으로 가정한다.
- Target : Ubuntu 24.04, Docker 29.x
- Priority : Must / Basis : 확정 (ENV-02, ENV-03), Pub Host는 가정 기반 (WA-17)
- Related : UC-OPS-002 / SCN-COM-OPS-002
- Acceptance Criteria
  - AC-1 : Test Host에서 배포·Health Verification이 통과한다.

### NFR-COMP-007 앨범 사진 형식
- Requirement : iOS의 HEIC를 포함해 기기 앨범의 일반 사진 형식을 선택할 수 있고, 업로드 전 Server System 지원 형식으로 변환해야 한다.
- Target : JPEG·PNG·HEIC
- Priority : Should / Basis : 가정 기반 (WA-36)
- Related : UC-MEAL-001 / SCN-MOBILE-MEAL-002, SCN-ERR-MEAL-005
- Acceptance Criteria
  - AC-1 : iPhone에서 찍은 HEIC 사진을 앨범에서 골라 기록할 수 있다.

### NFR-COMP-008 Database 제약
- Requirement : Server System Database는 Postgres를 사용한다 (Version은 Architecture 단계).
- Target : Postgres
- Priority : Must / Basis : 확정 (TC-05)
- Related : UC-OPS-002
- Acceptance Criteria
  - AC-1 : 배포 구성의 Database가 Postgres이다.

---

## 14. Localization

### NFR-L10N-001 한국어 UI
- Requirement : S1 App과 Web 안내 페이지, 메일 문구는 한국어로 제공하며, 단위는 kcal·g, 날짜는 한국어 표기를 사용한다. 출시 지역은 국내이다.
- Target : 모든 User 표시 문구 한국어
- Priority : Must / Basis : 가정 기반 (WA-12, CR-06)
- Related : 모든 User Use Case
- Acceptance Criteria
  - AC-1 : 모든 화면과 메일에 한국어 이외의 미번역 문구가 없다 (고유 명칭 제외).

### NFR-L10N-002 문자열 리소스 분리
- Requirement : 표시 문자열은 다국어 확장이 가능하도록 코드와 분리된 리소스로 관리한다.
- Target : 코드 내 표시 문자열 0건
- Priority : Should / Basis : 가정 기반 (WA-12)
- Related : 모든 User Use Case
- Acceptance Criteria
  - AC-1 : 정적 검사로 UI 코드 안 하드코딩 표시 문자열이 없다.

---

## 15. Backup

### NFR-BACKUP-001 Database Backup
- Requirement : Pub Host Database는 정기적으로 Backup되어야 한다.
- Target : Backup Frequency **하루 1회**, Retention Period **14일**
- Priority : Must / Basis : 가정 기반 (WA-35)
- Related : UC-OPS-003 / SCN-ERR-OPS-009
- Acceptance Criteria
  - AC-1 : 정해진 주기마다 Backup 파일이 생성되고 보관 기간이 지난 Backup은 정리된다.

### NFR-BACKUP-002 Meal Photo Backup
- Requirement : Meal Photo 저장소의 Backup 여부·주기·보관 기간을 정한다.
- Target : **TBD** — WA-35는 Database Backup만 정한다. Meal Photo Backup 여부는 사용자 확인 대기 (OQ-005)
- Priority : Should / Basis : TBD
- Related : UC-MEAL-001 / SCN-ERR-SYSTEM-002
- Acceptance Criteria
  - AC-1 : 정해지면 Backup에서 Meal Photo를 복원할 수 있음을 Test Host에서 확인한다.

### NFR-BACKUP-003 Backup 저장 위치·암호화
- Requirement : Backup은 운영 데이터와 다른 저장 위치에 두고, 개인 데이터를 포함하므로 보호(암호화·접근 제한)해야 한다.
- Target : 저장 위치 **TBD**, 암호화 방식 **TBD** (TASK-00000006, 운영 설계)
- Priority : Should / Basis : TBD
- Related : UC-OPS-003
- Acceptance Criteria
  - AC-1 : Backup 파일이 운영 Database와 같은 Disk에만 있지 않다.

### NFR-BACKUP-004 삭제 Account 데이터의 Backup 처리
- Requirement : 삭제된 User 데이터(Account Deletion, Meal Record 삭제)는 운영 저장소에서 즉시 삭제하고, Backup에서는 보관 기간(14일) 만료 시 함께 사라져야 한다. Backup으로 복구할 때 삭제된 Account가 되살아나지 않도록 삭제 기록(Account ID와 삭제 일시만)을 남겨 복구 후 다시 삭제해야 한다. 이 처리는 개인정보 처리 방침에 고지한다.
- Target : Backup 안 삭제 데이터 최대 보관 14일, 복구 후 삭제 Account 잔존 0건
- Priority : Must / Basis : 가정 기반 (WA-40, WA-35)
- Related : UC-USER-002, UC-MEAL-004 / SCN-COM-USER-002
- Acceptance Criteria
  - AC-1 : 삭제 후 14일이 지나면 삭제된 Account 데이터가 어느 Backup에도 남지 않는다.
  - AC-2 : 삭제 전에 만든 Backup을 Test Host에 복구하면 삭제 기록에 따라 해당 Account가 다시 삭제되어 로그인할 수 없다.
  - AC-3 : 삭제 기록에는 Account ID와 삭제 일시 외 정보가 없다.
  - AC-4 : 개인정보 처리 방침에 Backup 보관 기간 동안의 잔존이 고지되어 있다.

### NFR-BACKUP-005 Backup 복원 검증
- Requirement : Backup이 실제로 복원 가능한지 정기적으로 검증한다.
- Target : 검증 주기 **TBD**
- Priority : Should / Basis : TBD
- Related : UC-OPS-003
- Acceptance Criteria
  - AC-1 : 최근 Backup을 Test Host에 복원해 Health Verification이 통과한다.

---

## 16. Recovery

### NFR-RECOVERY-001 RPO / RTO
- Requirement : Pub Host 장애 시 허용 데이터 손실 시간(RPO)과 복구 목표 시간(RTO)을 정한다.
- Target : RPO **24시간**, RTO **4시간**
- Priority : Should / Basis : 가정 기반 (WA-35)
- Related : UC-OPS-003
- Acceptance Criteria
  - AC-1 : Test Host 복구 연습으로 가장 최근 Backup(24시간 이내) 기준 4시간 이내 복구를 확인한다.

### NFR-RECOVERY-002 이전 버전 복구
- Requirement : 각 Host는 되돌리기용 직전 정상 버전 이미지를 최소 1개 유지해야 하며, 새 버전 결함 시 FR-OPS-006으로 서비스를 복구할 수 있어야 한다.
- Target : 이전 버전 1개 이상 유지
- Priority : Must / Basis : 확정
- Related : UC-OPS-003 / SCN-COM-OPS-003, SCN-ERR-OPS-008, SCN-ERR-OPS-012
- Acceptance Criteria
  - AC-1 : 오래된 버전 정리 후에도 직전 버전 이미지가 Host에 남아 있다.

### NFR-RECOVERY-003 설정 복구
- Requirement : Secret을 제외한 Host 설정(env 파일, Compose 파일)은 저장소와 Release Package로 재현할 수 있어야 하고, Secret은 Operator가 보관한 env.*.local로 복구한다.
- Target : 새 Host에서 설정 재구성 가능
- Priority : Must / Basis : 확정
- Related : UC-OPS-002 / SCN-COM-OPS-002
- Acceptance Criteria
  - AC-1 : 빈 Host에 최초 배포 절차만으로 Server System을 재구성할 수 있다.

### NFR-RECOVERY-004 Database 복원 절차
- Requirement : Backup으로 Database를 복원하는 절차가 문서화되고 Test Host에서 검증되어야 한다 (되돌릴 수 없는 Database 변경 대응 포함).
- Target : 절차 문서 + Test Host 검증
- Priority : Should / Basis : 확정
- Related : UC-OPS-003 / SCN-ERR-OPS-009
- Acceptance Criteria
  - AC-1 : 문서 절차대로 Test Host Database를 Backup 시점으로 복원할 수 있다.

---

## 17. Auditability

### NFR-AUDIT-001 배포 기록
- Requirement : 배포·되돌리기·Service Health Verification 실행마다 대상 환경, 버전, 무결성 값, 시각, 결과를 기록해야 한다. Test Host 확인 기록은 Pub·Stage 배포 판단에 사용한다 (FR-OPS-004).
- Target : 실행 기록 100%
- Priority : Must / Basis : 확정
- Related : UC-OPS-002 ~ 004 / SCN-COM-OPS-002, SCN-COM-OPS-003, SCN-COM-OPS-004, SCN-ERR-OPS-006
- Acceptance Criteria
  - AC-1 : 각 Host의 배포 이력에서 현재·이전 버전과 실행 결과를 확인할 수 있다.

### NFR-AUDIT-002 Account Deletion 기록
- Requirement : Account Deletion의 요청·완료 시각과 단계별 결과, 실패 대상 수를 기록한다. 개인 식사 데이터는 기록하지 않는다. 삭제 후에는 Backup 복구 시 재삭제를 위한 삭제 기록(Account ID와 삭제 일시만)을 남긴다 (WA-40). 처리 Log의 보관 기간은 TASK-00000006에서 정한다.
- Target : 삭제 처리 기록 100%, 보관 기간 **TBD**
- Priority : Must / Basis : 가정 기반 (WA-13, WA-40)
- Related : UC-USER-002 / SCN-BACKEND-USER-001
- Acceptance Criteria
  - AC-1 : 삭제 처리 기록에서 단계별 결과를 확인할 수 있고 Meal Record 내용은 없다.

### NFR-AUDIT-003 인증 보안 이벤트 기록
- Requirement : 로그인 실패 반복, 인증 결과 검증 실패, 제한 초과 같은 보안 이벤트의 기록 범위를 정한다.
- Target : 범위 **TBD** (TASK-00000006)
- Priority : Should / Basis : TBD
- Related : UC-AUTH-001, UC-AUTH-003 / SCN-ERR-AUTH-003, SCN-ERR-AUTH-007
- Acceptance Criteria
  - AC-1 : 정해진 보안 이벤트 발생 시 기록이 생긴다.

---

## 18. Deployability

### NFR-DEPLOY-001 Container 실행
- Requirement : Server System(Database 포함)은 Docker Container로 실행한다.
- Target : 모든 Server 구성 요소 Container
- Priority : Must / Basis : 확정 (TC-03, SRC-07)
- Related : UC-OPS-002
- Acceptance Criteria
  - AC-1 : Host에서 Docker 외 별도 설치 없이 Server System이 동작한다 (Docker·Compose 제외).

### NFR-DEPLOY-002 Docker Compose 기동
- Requirement : Container 생성·시작은 Docker Compose로 수행한다.
- Target : Compose로 생성·시작
- Priority : Must / Basis : 확정 (TC-04, SRC-08, SRC-16)
- Related : UC-OPS-002, UC-OPS-003 / SCN-COM-OPS-002
- Acceptance Criteria
  - AC-1 : 배포 Script가 Compose 명령으로 Container를 기동한다.

### NFR-DEPLOY-003 빌드·전송 방식
- Requirement : Docker 이미지는 개발 PC에서 빌드하고, scp로 Host에 복사하며, ssh로 Host의 Script를 실행해 배포한다. Host에서 이미지를 빌드하지 않는다.
- Target : Host 빌드 0회
- Priority : Must / Basis : 확정 (TC-06, SRC-14, SRC-15)
- Related : UC-OPS-001, UC-OPS-002 / SCN-COM-OPS-001, SCN-COM-OPS-002
- Acceptance Criteria
  - AC-1 : 배포 과정에서 Host에서 이미지 빌드 명령이 실행되지 않는다.

### NFR-DEPLOY-004 한 Release 한 패키지
- Requirement : Release Package는 Release마다 한 번 만들고, Test Host → Pub Host → (필요 시) Stage Host에 같은 패키지를 설치한다.
- Target : 환경별 재빌드 0회
- Priority : Must / Basis : 확정 (AGENTS.md)
- Related : UC-OPS-001, UC-OPS-002 / SCN-COM-OPS-001, SCN-COM-OPS-002, SCN-ERR-OPS-006
- Acceptance Criteria
  - AC-1 : Test Host와 Pub Host에 설치된 이미지의 무결성 값이 같다.

### NFR-DEPLOY-005 환경 지정 배포
- Requirement : 배포·운영 Script는 `--env` 옵션으로 env.test, env.stage, env.pub 중 하나를 지정하며, 지정한 파일에 따라 대상 Host와 경로가 정해진다. Agent는 env.sandbox와 env.test만 사용한다.
- Target : 환경 지정 없는 배포 0회
- Priority : Must / Basis : 확정 (AGENTS.md)
- Related : UC-OPS-002 ~ 004 / SCN-COM-OPS-002
- Acceptance Criteria
  - AC-1 : `--env`를 지정하지 않으면 Script가 실행되지 않는다.

### NFR-DEPLOY-006 배포 시 데이터 보존
- Requirement : 배포·되돌리기 중 Postgres 데이터와 Meal Photo는 보존되어야 한다.
- Target : User 데이터 손실 0건
- Priority : Must / Basis : 확정
- Related : UC-OPS-002, UC-OPS-003 / SCN-COM-OPS-002, SCN-COM-OPS-003
- Acceptance Criteria
  - AC-1 : 배포 전후 Meal Record 수와 Meal Photo 수가 같다.

### NFR-DEPLOY-007 Mobile App 배포 경로
- Requirement : 1차 범위의 S1 App 배포는 Google Play Console 내부 테스트 트랙과 TestFlight까지이며, iOS 빌드·서명은 macOS 환경에서 수행한다. 정식 스토어 출시는 사용자가 수행한다.
- Target : 내부 테스트 배포
- Priority : Must / Basis : 가정 기반 (WA-10)
- Related : UC-OPS-005 / SCN-COM-OPS-005, SCN-MOBILE-OPS-001
- Acceptance Criteria
  - AC-1 : 두 Platform의 내부 테스트 빌드가 테스터에게 배포된다.

---

## 19. Operability

### NFR-OPER-001 Script 기반 운영
- Requirement : 관리자 Web은 제공하지 않으며, 운영 작업은 Operator가 Script와 Database 조작으로 수행한다.
- Target : 관리자 Web 0개
- Priority : Must / Basis : 가정 기반 (WA-06, OUT-11)
- Related : UC-OPS-001 ~ 004
- Acceptance Criteria
  - AC-1 : 운영 작업(배포, 되돌리기, 확인, 정리 실패 건 확인)이 Script로 가능하다.

### NFR-OPER-002 Recognition Limit 설정
- Requirement : Recognition Limit 값(기본 30)은 코드 변경 없이 환경 설정으로 바꿀 수 있어야 한다.
- Target : 설정 변경만으로 적용
- Priority : Must / Basis : 가정 기반 (WA-14)
- Related : UC-MEAL-001 / SCN-ERR-MEAL-003
- Acceptance Criteria
  - AC-1 : env 설정값을 바꾸고 재기동하면 새 한도가 적용된다.

### NFR-OPER-003 AI 사용량·비용 확인
- Requirement : Operator는 기간별 AI Food Recognition Service 호출 수(성공·실패 구분)를 확인할 수 있어야 하고, User별 Recognition Limit과 별도로 **전체 하루 AI 호출 상한**을 설정값으로 둘 수 있어야 한다 (기본 비활성). 상한에 도달하면 AI를 호출하지 않고 User에게 Direct Entry(FR-MEAL-020)를 제공한다.
- Target : 전체 하루 상한 설정 가능(기본 비활성). 월 비용 금액 한도 **TBD** (BC-04, 사용자 결정 대기)
- Priority : Should / Basis : 가정 기반 (WA-38)
- Related : UC-OPS-004 / SCN-BACKEND-MEAL-001
- Acceptance Criteria
  - AC-1 : 지정한 기간의 AI 호출 수를 Script로 확인할 수 있다.
  - AC-2 : 전체 하루 상한을 2로 설정하면 그날 세 번째 AI 호출 요청(다른 User 포함)은 AI를 호출하지 않고 Direct Entry가 제공된다.
  - AC-3 : 상한 설정이 비활성이면 User별 Recognition Limit만 적용된다.

### NFR-OPER-004 단일 명령 운영
- Requirement : 1인 Operator가 Release Package 생성, 배포, 되돌리기, Service Health Verification을 각각 한 번의 Script 실행(확인 입력 포함)으로 수행할 수 있어야 한다.
- Target : 작업별 Script 실행 1회
- Priority : Must / Basis : 확정 (A-02, product-definition.md 3절)
- Related : UC-OPS-001 ~ 004 / SCN-COM-OPS-001 ~ SCN-COM-OPS-004
- Acceptance Criteria
  - AC-1 : 각 작업이 하나의 Script 실행으로 끝까지 진행된다.

### NFR-OPER-005 정리 실패 건 확인
- Requirement : Operator는 재시도로도 정리되지 않은 대상(Meal Photo 삭제 실패, SNS 연결 해제 실패, Account Deletion 잔여 데이터)을 확인할 수 있어야 한다.
- Target : 확인 수단 제공
- Priority : Should / Basis : 가정 기반 (WA-30)
- Related : UC-USER-002, UC-MEAL-004 / SCN-ERR-USER-002, SCN-ERR-USER-003, SCN-ERR-MEAL-013
- Acceptance Criteria
  - AC-1 : 정리 실패 건 목록을 Script로 조회할 수 있다.

---

## 20. Open Issues

| 항목 | 관련 NFR | 결정 위치 |
|---|---|---|
| 응답 시간·규모·가용성·Backup·RPO/RTO·사진 형식·전체 AI 상한·Backup 내 삭제 데이터 | NFR-PERF-001 ~ 003, NFR-SCALE-001·002, NFR-AVAIL-001·002, NFR-BACKUP-001·004, NFR-RECOVERY-001, NFR-COMP-007, NFR-OPER-003, NFR-PRIV-005 | 작업 가정 WA-33 ~ WA-36, WA-38, WA-40 적용 (사용자 확인 대기) |
| 남은 TBD : 인식 최대 대기 한도, Meal Photo Backup, 월 AI 비용 금액, 1년 후 규모, 계획 점검 포함 여부 | NFR-PERF-001, NFR-BACKUP-002, NFR-OPER-003, NFR-SCALE-001, NFR-AVAIL-001 | OQ-003 ~ 005, OQ-009 |
| 로그인 실패 제한, 메일 요청 제한, Login Session 기간, Link 기한, 위치 메타데이터, 동의 항목, 보안 이벤트 | NFR-SEC-006, 007, 011, 012, NFR-PRIV-001, 004, NFR-BACKUP-004, NFR-AUDIT-003 | TASK-00000006 |
| 재시도 수치, 호출 시간 한도 | NFR-REL-005, 008 | TASK-00000007 |
| Log 보관·Alert, App 오류 수집, Coverage 목표, 접근성 배율·WCAG | NFR-OBS-005, 006, NFR-MAIN-006, NFR-ACCESS-001, 004 | 운영·Test·Screen 단계 |

상세 : [open-questions.md](open-questions.md)

---

## 변경 이력
| 날짜 | 내용 |
|---|---|
| 2026-12-12 | TASK-00000004 최초 작성 (NFR 93개, Status Draft) |
| 2026-12-12 | 재작업: WA-31 ~ WA-40 반영 — PERF-001·002·003, SCALE-001·002, AVAIL-001·002, BACKUP-001·002·004, RECOVERY-001, COMP-007, OPER-003, PRIV-005, AUDIT-002 갱신. NFR-BACKUP-004 Should → Must (WA-40으로 NFR-PRIV-005 충돌 해소) |
