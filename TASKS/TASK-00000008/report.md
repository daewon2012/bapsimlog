# Functional Specification 완료 (TASK-00000008)

- 작성 : 2026-12-12
- 지침서 : `.ai/templates/templates/app/docs/features.md` (계층별 `dev.md`, `dev-ebr/abr/ia/fd.md`와 맞춤)
- 결과 위치 : `docs/features/`

## 결과 요약

| 계층 | backend | mobile | Operator CLI | 합계 |
|---|---|---|---|---|
| EBR | 27 | 5 | 2 | 34 |
| ABR | 51 | 17 | 5 | 73 |
| IA | 44 | 18 | 2 | 64 |
| FD | 12 | 11 (+ Platform-Specific 12) | 3 (+ 2) | 26 (+14) |

- API (IA 단계, `docs/features/api-catalog.md`) : REST 38개(Domain 36 + 공통 2), Web 안내 페이지 7개, App Link 연결 파일 2개. 공통 Header, 인증 전 허용 요청 목록, 오류 코드 확정표(HTTP 대응·`details`), mobile 화면 동작까지 정의. `openapi.json`은 코드 단계에서 작성.
- 오류 코드 : business-rules.md 8절 Domain 코드를 기준으로 common-foundation.md 3.1절 예시 코드 8개를 통일 (AS-FEAT-009).

## 기능 번호 (TASK ID Major·Middle, TASK-00000015 입력)

| 구분 | 기능 번호 |
|---|---|
| 공통 기반 (Major 10) | 10-01 설정, 10-02 Log, 10-03 오류·입력, 10-04 인증 기반, 10-05 Transaction·Clock/ID, 10-06 관측·Health, 10-07 Audit, 10-08 국제화, 10-09 Background Job, 10-10 Rate Limit·App 버전, 10-11·10-12 후보 (OQ-FEAT-007) |
| Domain | 20-01 shared_kernel / 21-01 ~ 21-10 identity / 22-01 ~ 22-02 profile / 23-01 ~ 23-09 meal / 24-01 ~ 24-04 quota / 25-01 ~ 25-02 intake |
| 배포·운영 | 80-01 ~ 80-05 |

- 구현 순서 : 10 → 20 → 21 → 22 → 24 → 23 → 25 (dependencies.md 3절). mobile Feature는 같은 기능 번호의 backend API 다음.

## 추적성
- FR 68 / 68 → 기능 번호·Feature (feature-traceability.md 1절)
- UC 19 / 19 → ABR (2절), SCN 묶음 → 기능 번호 (3절)
- 보안 정책(SEC-*) → 기능·계층 (4절, TASK-00000009 입력), NFR → FD·CF (5절)
- Port 전체 : ABR 정의 → IA 구현 → FD (dependencies.md 2절), 구현 없는 Port 없음

## Assumptions (AS-FEAT-001 ~ 020)
주요 : Module 이름을 DOMAIN으로 사용(001), 양만 변경 시 비례 계산(002), 수정 AI 재추정은 1회로 묶어 저장과 함께(003), SNS 가입 Ticket 10분(004), `X-Time-Zone` 필수(005), Food Item 최대 20개(008), 오류 코드 통일(009), Draft 6시간 만료(010), 미래 날짜 조회 거부(012), Web 삭제는 Email Account만(013), 메일은 요청 안 Commit 후 발송(020).

## Open Questions (OQ-FEAT-001 ~ 011)
- 사용자 질문 (open-request.md Q-56 ~ Q-60) : 양 변경 재계산 방식, SNS Account Web 삭제, 수정 결과 확인 순서, 재동의 기능, iOS Build용 Mac.
- 다른 TASK로 넘김 : 기기 IANA 시간대 조회 방법(004, 개발), Architecture 오류 코드 예시 동기화(005), Idempotency 저장소(006, TASK-00000010), 공통 기반 후보 번호(007, TASK-00000015), Apple·Google 연결 해제 Operator 절차(010, TASK-00000009/12), iOS 배포 환경(011, TASK-00000011).
- 기존 질문 재사용 : 미래 식사 일시(002 = OQ-DOMAIN-011, Q-35).

## Definition of Done (지침서 22절) 확인
- [x] 0 ~ 4단계 완료 조건 : Module·Platform·UC 배정(README 1 ~ 2절), EBR Rules·AC, ABR Flow·Port·Transaction, IA Data/Error Mapping·입력 필드 형식·목록 조건, FD Capability·Constraint·Technology
- [x] Deliverables : README, ebr/(7), abr/(6), ia/(6), fd/backend·mobile·operator-cli, platform-specific-features, feature-traceability, dependencies, assumptions, open-questions (+ api-catalog). Web·Desktop Client 없음(OUT-01) → fd/web.md·desktop.md 미작성
- [x] 모든 Feature가 한 계층으로 분류, ID 규칙(`{LAYER}-{MODULE}-{NNN}`, mobile 101번대, Platform `-ANDROID`/`-IOS`)
- [x] 의존 규칙 위반 없음 (안쪽 계층에 HTTP·SQL·화면 용어 없음, Module 간은 Port·Event만)
- [x] 모든 Port가 ABR → IA → FD 연결
- [x] 모든 FR이 1개 이상 Feature와 연결
- [x] CF 사용(설정 키·Audit 이벤트·Job), 미정 기술이 dependencies.md에 정리
- [x] 미결 사항이 open-questions.md에 기록

## 검증
- FR 68개·UC 19개 전부 추적표에 있음 (grep 비교, 누락 0)
- 모든 UC ID가 ABR 문서에 등장
- 계층별 Feature 수를 ID grep으로 집계해 README 6절과 일치
- 문서 내 상대 Link 깨짐 0
- 민감정보 검사 : IP·Host 주소·계정·Key·Token 값 없음 (예시 Email `user@example.com`만 있음)
- 용어 : GLOSSARY 용어 사용, 새 용어 "SNS 가입 Ticket (SNS Registration Ticket)" 1개 추가

## 하지 않은 것
- 소스 코드, `openapi.json`, Table·Column, 보안 통제(CTRL) 상세, 화면 Layout (지침서·계획 범위 밖)
- Architecture·Domain·Security 문서 수정 (충돌은 OQ-FEAT-005 등으로 기록)
- 개발 TASK 생성 (TASK-00000015)

## 생성/수정 파일
- 생성 : `docs/features/` 아래 README.md, api-catalog.md, ebr/(shared-kernel, identity, profile, meal, quota, intake, ops).md, abr/(identity, profile, meal, quota, intake, ops).md, ia/(identity, profile, meal, quota, intake, ops).md, fd/(backend, mobile, operator-cli).md, platform-specific-features.md, feature-traceability.md, dependencies.md, assumptions.md, open-questions.md
- 생성 : `TASKS/TASK-00000008/TASK-00000008.md`, `report.md`, `open-request.md`
- 수정 : `GLOSSARY.md` (용어 1개 추가), `TASKS.md` (TASK-00000008 상태)

## 변경 이력

| 일자 | 내용 |
|---|---|
| 2026-12-12 | 최초 작성 |
| 2026-12-12 | 후속 보완 : WA-61 ~ WA-65(Q-56 ~ Q-60 답) 반영, TASK-00000009 OQ-SECARCH-005 해소. **새 기능 번호** 21-11 App 밖(Web) Account Deletion(WA-62, ABR-IDENTITY-020을 21-08에서 이동 + SNS Web 본인 확인 ABR-IDENTITY-022 ~ 024), 21-12 약관·처리방침 재동의(WA-64). 23-07 확장 : WA-63에 맞춰 Correction Preview(EBR-MEAL-009, ABR-MEAL-019, IA-MEAL-013) 추가 — AS-FEAT-003(저장과 함께 반영)과 달리 "저장 시 1회 재추정 → 확인 화면 → 확정"이므로 설계를 바꿈. WA-61은 AS-FEAT-002와 같아 확정 표시만. **새 Feature** EBR-IDENTITY-012, 013, EBR-MEAL-009, ABR-IDENTITY-022 ~ 025, 109, ABR-MEAL-019, IA-IDENTITY-021 ~ 023, 107, IA-MEAL-013, FD-IDENTITY-006. **새 API** `POST /api/v1/meal-records/{id}/correction-previews`(39), `POST /api/v1/accounts/me/consents`(40), Web W8 ~ W11(SNS 본인 확인 시작·Callback GET/POST·최종 확인). 새 오류 코드 `CONSENT_RENEWAL_REQUIRED`(403), `CORRECTION_PREVIEW_REQUIRED`(409), `WEB_VERIFICATION_INVALID`(Web 전용). 수치 : EBR 37, ABR 79, IA 69, FD 27(+14), REST 40, Web 11. 가정 AS-FEAT-021 ~ 024 추가, AS-FEAT-002·003·013·018 Closed. OQ-FEAT-001, 003, 008, 009, 010, 011 Closed. 보안 문서는 security-controls.md(CTRL-DATA-006, 011, AUTH-008, AUTHZ-006, 008, APP-006, 016의 구현 위치·기능 번호, 2.2절 21-11·21-12 행), control-traceability.md(기능 번호 열), open-questions.md(OQ-SECARCH-005 Resolved)만 수정. GLOSSARY에 Correction Preview 추가 |
