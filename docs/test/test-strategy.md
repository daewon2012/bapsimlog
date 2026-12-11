# 테스트 전략 (계층별 종류·범위와 추적)

- 작성 : TASK-00000013 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/TEST.md` 3절, 5절, 7절, 13절
- 입력 : [features/README.md](../features/README.md)(기능 번호, Feature 수), [feature-traceability.md](../features/feature-traceability.md), [scenarios/README.md](../scenarios/README.md)(88 SCN), [non-functional-requirements.md](../requirements/non-functional-requirements.md)(93 NFR), [security-tests.md](security-tests.md), PLAN/reference/decisions.md
- 범위 : S1 App(Android·iOS) + Server System(backend `api`·`worker`) + Operator CLI(배포·운영 Script) (D-02, D-04 결제 제외)

## 1. 계층별 테스트 기준 (TEST.md 5절 적용)

| 계층 | 테스트 종류 | backend 검증 대상 | mobile 검증 대상 | 외부 의존 | Suite |
|---|---|---|---|---|---|
| EBR | Unit | 업무 규칙·불변 조건·상태 전이·계산 (Nutrition 합계, Recognition Limit 판정, Session·Link 상태, 시간대 날짜) — Rule마다 정상 1 + 위반 1 이상, **경계값 필수** (예 : Goal 999·1,000·5,000·5,001 / 양 0·0.1·5,000·5,000.1g / 이름 0·1·50·51자 / 비밀번호 7·8·64·65자) | 입력 사전 검사 EBR(-101), 날짜 이동 | 없음 | `ebr` |
| ABR | Unit | Use Case Main 1 + Alternative·Exception마다 1 이상, 실패 시 상태 불변(Fake UoW Rollback), Domain Event·Job·Audit 발행 | 화면 흐름 Use Case(-101 ~ 109), 오류 코드 → 상태, Session 갱신 단일화 | Port Fake | `abr` |
| IA | Unit / Contract | Controller 입력 변환·오류 Mapping(Problem Details), DTO 형식 검증(`extra="forbid"`), Gateway Port 계약(Fake ↔ 실제 Gateway + 녹화 응답), Job Payload 검증 | API Gateway DTO ↔ openapi.json, Presenter(View State), 오류 코드 → 문구 | ABR·FD 대체 | `ia` |
| FD | Integration | Persistence(실제 Postgres·제약·조건부 UPDATE·`SKIP LOCKED`·권한), Migration, Storage(실제 파일), External(Mock 서버·TLS), Web 안내 페이지(Jinja2 Escape·Form Token), Settings Fail Fast, Argon2 | Widget(화면 상태·접근성), integration_test(카메라·Picker·변환·Deep Link·Secure Storage — Emulator) | testcontainers / Emulator | `fd`, `device` |
| 전체 | E2E | sandbox Compose : 핵심 Scenario Main·주요 Exception (5절) | App E2E 4개 (Emulator → sandbox API) | sandbox 전체 | `e2e`, `device` |
| Operator CLI | Script 테스트 | 배포·운영 Script : 문법·`--help`·`--dry-run`·거부 사례 종료 코드·운영 기록·Secret 미출력 (가짜 env·Stub 명령) | - | 없음 | `ops` |

- 세부 분기는 하위 계층에서, E2E는 핵심 흐름만 (TEST.md 5.5).
- mobile `ui/`(Widget)는 FD이지만 기기가 필요 없으므로 `fd`+`widget`으로 `integration` Suite에서 실행한다.
- Composition Root(`bapsimlog/main/`, `lib/main.dart`, `lib/app/`)는 E2E·Smoke로만 검증하고 Coverage에서 제외한다.

## 2. 테스트 피라미드 (목표 비율)

```mermaid
pie title 자동 테스트 수 목표 비율 (backend + mobile)
    "EBR Unit" : 30
    "ABR Unit" : 32
    "IA Unit·Contract" : 20
    "FD Integration·Widget" : 13
    "E2E·Script·정적" : 5
```

## 3. 품질 목표 (TEST.md 13절)

| 대상 | 기준 | 측정 |
|---|---|---|
| Priority `Must` Feature의 Acceptance Criteria | **100% 테스트 연결** | Reporter AC 연결률 (`feature` Marker의 `ac` 번호 ↔ `docs/features` AC 목록) |
| `Should`·`Could` Feature AC | 연결 권장 (미연결은 Report 경고) | 같음 |
| EBR·ABR Line Coverage | 90% 이상 (backend `bapsimlog/domain`·`application`, mobile `lib/domain`·`lib/application`) | pytest-cov / lcov |
| 전체 Line Coverage | 80% 이상 | 같음 |
| 실패 경로 | Feature의 Failure / Exception 항목마다 1개 이상 | 리뷰 (Coverage보다 우선) |
| 보안 | 자동 검증 CTRL 105개 모두 테스트·검사 연결 | Reporter 보안 통제 연결 ([security-tests.md](security-tests.md)) |
| 회귀 시간 | `smoke` 1분, `regression` 5분 | Reporter 목표 시간 경고 |

Feature 규모 (features/README.md 6절) : EBR 37, ABR 79, IA 69, FD 27 (+ Platform-Specific 14), REST API 40, Web 안내 페이지 11.

## 4. 테스트 계획을 개발 TASK에 적용하는 규칙

| 개발 TASK (계층) | 테스트 작성 범위 (완료 조건) |
|---|---|
| 공통 기능 10-xx | 해당 CF Unit·Contract, Port Fake(`src/tests/fakes/`), 해당 CTRL 테스트 ([security-tests.md](security-tests.md) 3절), `smoke` 대표 1개 |
| EBR (01) | Rule·AC마다 테스트, 경계값, 허용되지 않은 상태 전이 실패 |
| ABR (02) | Main·Alternative·Exception, Port Fake 작성(Port 정의 TASK), Transaction 경계 |
| IA (03) | Controller 변환·오류 Mapping, Gateway 계약 테스트(Fake·실제 공통), API 계약 갱신 (`openapi.json`) |
| FD (04) | `fd` Integration (Persistence·Migration·Storage·External·Web), mobile Widget·integration_test(`device`) |
| 모든 개발 TASK | Baseline `regression` → 변경 → `regression` 전체 통과, Schema·외부 연동·설정 변경 시 `integration`, Report 경로를 report.md에 기록 (TEST.md 10절) |

## 5. E2E 범위

### 5.1 API·Web E2E (`src/tests/e2e/`, sandbox Compose, edge 경유)

| ID | 흐름 | Scenario | 비고 |
|---|---|---|---|
| E2E-AUTH-01 | Email Sign Up(동의·만 14세) → Mailpit 인증 Link → Web 안내 페이지 인증 → Email Login → 내 Account | SCN-COM-AUTH-002, 003, SCN-MOBILE-AUTH-002(Web 부분) | |
| E2E-AUTH-02 | 2개 Session 로그인 → 재설정 요청 → Link로 새 비밀번호 → 다른 Session 401, 같은 Link 재사용 거부 | SCN-COM-AUTH-004, SCN-ERR-AUTH-009 | TEST-SEC-013 |
| E2E-AUTH-03 | 로그인 → 사용 Credential 갱신(Rotation) → 이전 갱신 Credential 재사용 거부 → Logout → 401 | SCN-COM-AUTH-005, 006, SCN-ERR-AUTH-011 | `remote_ok` |
| E2E-AUTH-04 | SNS(fake-sns) 첫 로그인 → 가입 Ticket → 동의 → Account 생성 → 재로그인. `X-App-Platform: android` + Apple → `UNSUPPORTED_LOGIN_METHOD` | SCN-COM-AUTH-001, SCN-BACKEND-AUTH-001 | WA-27 |
| E2E-AUTH-05 | 약관 버전 상향(설정) → 다음 요청 재동의 필요 → 재동의 후 기능 사용 | WA-64 (21-12) | |
| E2E-USER-01 | Goal 조회(기본 2,000) → 변경 → 홈 Goal 반영 → 기본값 복원 | SCN-COM-USER-001 | `remote_ok` (원래 값 복원) |
| E2E-USER-02 | App 경로 Account Deletion : 재인증 → 확정 → worker 정리 완료 → 로그인 불가 → Account ID 검색 0건 | SCN-COM-USER-002, SCN-BACKEND-USER-001, SCN-ERR-AUTH-012 | SEC-INT-09와 공유 |
| E2E-USER-03 | Web 계정 삭제 : Email Account(비밀번호 + Form Token), SNS Account(fake-sns 본인 확인 → 연결 해제) | WA-57, WA-62, AS-FEAT-021 | SEC-UNLINK-07 |
| E2E-MEAL-01 | Meal Photo 업로드 → 인식(Fake) → Food Item 수정·추가·제외 → 저장 → 상세 → 사진 조회 → 홈 Daily Intake 반영 | SCN-COM-MEAL-001, 002, 004 | |
| E2E-MEAL-02 | Manual Entry 텍스트 추정 → 저장 | SCN-COM-MEAL-003 | |
| E2E-MEAL-03 | Recognition Limit(Override 3) 소진 → `RECOGNITION_LIMIT_REACHED` + Direct Entry 저장 (차감 없음) | SCN-ERR-MEAL-003, SCN-COM-MEAL-007 | |
| E2E-MEAL-04 | 흰 사진 → 음식 없음(차감 1), 검은 사진 → AI 장애 → Direct Entry 안내(차감 없음) | SCN-ERR-MEAL-001, 002 | WA-25, WA-39 |
| E2E-MEAL-05 | 저장된 기록 양만 수정(비례 계산, AI 호출 0) → Food Item 변경 수정(재추정 1회 + 확인 화면 값) → 저장 | SCN-COM-MEAL-005 | WA-61, WA-63 |
| E2E-MEAL-06 | 삭제 → 다시 삭제(같은 결과) → 상세 404 → 사진 정리 | SCN-COM-MEAL-006, SCN-ERR-MEAL-008 | |
| E2E-MEAL-07 | 같은 Draft 저장 2회(재전송) → Meal Record 1건 | SCN-ERR-MEAL-007 | |
| E2E-INTAKE-01 | 여러 시간대(`X-Time-Zone`) 기록 → 날짜 경계·Goal 대비·목록 | SCN-COM-INTAKE-001, SCN-ERR-INTAKE-002 | `remote_ok`(조회만) |
| E2E-INTAKE-02 | 월간 : 추이·달성 일수·Macro 균형·달력·시간대 분포·기록 없는 달 | SCN-COM-INTAKE-002 | `remote_ok`(조회만) |
| E2E-SYS-01 | `X-App-Version` 최소 미만 → 426, `app-compatibility` 조회 | SCN-ERR-SYSTEM-004 | `remote_ok` |

보안 E2E(SEC-INT-02 ~ 04, 09)는 [security-tests.md](security-tests.md) 6절.

### 5.2 App E2E (`src/mobile/integration_test/e2e/`, `device`, Emulator → sandbox API)

| ID | 흐름 | Scenario |
|---|---|---|
| APP-E2E-01 | Email Login → 홈 → App 재시작 후 Session 유지 | SCN-COM-AUTH-003, SCN-MOBILE-AUTH-003 |
| APP-E2E-02 | 앨범(Fixture 사진) 선택 → 변환 → 인식(Fake) → 저장 → 홈 반영 | SCN-COM-MEAL-001, SCN-MOBILE-MEAL-002 |
| APP-E2E-03 | 홈 날짜 이동 → 월간 화면 → 달력에서 날짜 선택 | SCN-COM-INTAKE-001, 002 |
| APP-E2E-04 | Logout → 로그인 화면, 기기 저장 정리 | SCN-COM-AUTH-005 |

## 6. Scenario → 테스트 추적 (88 / 88)

표기 : `abr`(ABR Unit), `ia`(IA·Contract), `fd`(Integration), `widget`, `device`, `ops`, E2E·HW ID. 주 검증을 먼저 적는다.

| Scenario | 주 검증 | 보조 |
|---|---|---|
| SCN-COM-AUTH-001 | `abr` ABR-IDENTITY-001·002, `ia` SNS 계약 | E2E-AUTH-04, HW-AND-02, HW-IOS-02 |
| SCN-COM-AUTH-002 | `abr` ABR-IDENTITY-003 ~ 005, `fd` Mail | E2E-AUTH-01 |
| SCN-COM-AUTH-003 | `abr` ABR-IDENTITY-006·103 | E2E-AUTH-01, APP-E2E-01 |
| SCN-COM-AUTH-004 | `abr` ABR-IDENTITY-007·008 | E2E-AUTH-02 |
| SCN-COM-AUTH-005 | `abr` ABR-IDENTITY-012·107 | E2E-AUTH-03, APP-E2E-04 |
| SCN-COM-AUTH-006 | `abr` ABR-IDENTITY-010·011·106 | E2E-AUTH-03 |
| SCN-MOBILE-AUTH-001 | `ebr` Platform별 Login Method (WA-27), mobile `abr` 101 | HW-AND-02, HW-IOS-02 |
| SCN-MOBILE-AUTH-002 | mobile `ia` IA-IDENTITY-103 URI Parser, `fd` web | HW-AND-03, HW-IOS-03, HW-WEB-01·02 |
| SCN-MOBILE-AUTH-003 | mobile `abr` 106 (`FakeAppLifecycle`) | APP-E2E-01, HW-AND-05, HW-IOS-05 |
| SCN-BACKEND-AUTH-001 | `fd` persistence (동시 첫 로그인 → Account 1개) | E2E-AUTH-04 |
| SCN-ERR-AUTH-001 | mobile `abr` 101 (`FakeSnsSignIn` 취소·실패) | - |
| SCN-ERR-AUTH-002 | `ia` 계약 (JWKS Timeout·5xx) | `abr` 001 |
| SCN-ERR-AUTH-003 | `ebr` EBR-IDENTITY-002, `ia` 계약 (TEST-SEC-003) | - |
| SCN-ERR-AUTH-004 | `ebr` EBR-IDENTITY-004, `abr` 002·003 | - |
| SCN-ERR-AUTH-005 | `abr` 003 + `fd` 응답 동일 (WA-52, TEST-SEC-008) | - |
| SCN-ERR-AUTH-006 | `ebr` EBR-IDENTITY-003·101, `ia` DTO | - |
| SCN-ERR-AUTH-007 | `ebr` EBR-IDENTITY-008, `fd` (TEST-SEC-009) | - |
| SCN-ERR-AUTH-008 | `abr` 006, `fd` | - |
| SCN-ERR-AUTH-009 | `ebr` EBR-IDENTITY-007, `fd` (TEST-SEC-010) | E2E-AUTH-02 |
| SCN-ERR-AUTH-010 | `abr` (`RecordingMailSender` 실패), `fd` (SMTP 연결 실패 → `MAIL_SEND_FAILED`) | - |
| SCN-ERR-AUTH-011 | `abr` 010, mobile `fd` Interceptor (CTRL-CLIENT-003) | E2E-AUTH-03 |
| SCN-ERR-AUTH-012 | `fd` (TEST-SEC-022) | E2E-USER-02 |
| SCN-ERR-AUTH-013 | `abr` 007 (응답 동일) | - |
| SCN-ERR-AUTH-014 | `ebr` EBR-IDENTITY-008, `fd` (TEST-SEC-012) | - |
| SCN-ERR-AUTHZ-001 | `fd` (TEST-SEC-025) | SEC-INT-02 |
| SCN-COM-USER-001 | `abr` ABR-PROFILE-001 ~ 003 | E2E-USER-01 |
| SCN-COM-USER-002 | `abr` ABR-IDENTITY-014 ~ 017 | E2E-USER-02, 03 |
| SCN-BACKEND-USER-001 | `abr` Job Handler (identity·profile·meal·quota), `fd` | SEC-INT-09 |
| SCN-ERR-USER-001 | `ebr` EBR-PROFILE-001·101 경계값 | - |
| SCN-ERR-USER-002 | `abr` ABR-IDENTITY-016 + `fd` (삭제 실패 → Cleanup Task 재시도) | - |
| SCN-ERR-USER-003 | `abr` 017 + `ia` Unlink 계약 3종 (TEST-SEC-070) | E2E-USER-03 |
| SCN-ERR-USER-004 | `ebr` EBR-IDENTITY-009, `fd` (중복 요청 수렴) | - |
| SCN-COM-MEAL-001 | `abr` ABR-MEAL-001 ~ 003·008 | E2E-MEAL-01, APP-E2E-02 |
| SCN-COM-MEAL-002 | `ebr` EBR-MEAL-002·003·006, `abr` 005 ~ 007 | E2E-MEAL-01 |
| SCN-COM-MEAL-003 | `abr` ABR-MEAL-004 | E2E-MEAL-02 |
| SCN-COM-MEAL-004 | `abr` ABR-MEAL-012·013 | E2E-MEAL-01 |
| SCN-COM-MEAL-005 | `abr` ABR-MEAL-014·019 | E2E-MEAL-05 |
| SCN-COM-MEAL-006 | `abr` ABR-MEAL-015 | E2E-MEAL-06 |
| SCN-COM-MEAL-007 | `abr` ABR-MEAL-009 | E2E-MEAL-03 |
| SCN-MOBILE-MEAL-001 | mobile `abr` 101, `device` (Emulator 카메라) | HW-AND-08, HW-IOS-08 |
| SCN-MOBILE-MEAL-002 | `device` (Photo Picker + Fixture) | APP-E2E-02, HW-AND-09, HW-IOS-09 |
| SCN-MOBILE-MEAL-003 | mobile `abr` (`FakeAppLifecycle`, WA-24) | HW-AND-10, HW-IOS-10 |
| SCN-BACKEND-MEAL-001 | `abr` 003, `ia` IA-MEAL-010 계약, `fd` quota | ai-live, deploy-smoke S-03 |
| SCN-ERR-AUTHZ-002 | mobile `abr` 101 (`FakePhotoSource` 거부) | HW-AND-01, HW-IOS-01 |
| SCN-ERR-AUTHZ-003 | mobile `abr` 101 | HW-IOS-09 |
| SCN-ERR-MEAL-001 | `abr` 003 (음식 없음 차감) | E2E-MEAL-04 |
| SCN-ERR-MEAL-002 | `abr` 003, `ia` 계약 (재시도·Circuit Breaker) | E2E-MEAL-04 |
| SCN-ERR-MEAL-003 | `ebr` EBR-QUOTA-001, `fd` (TEST-SEC-028) | E2E-MEAL-03 |
| SCN-ERR-MEAL-004 | `ebr` EBR-MEAL-002·005·101, `ia` DTO | - |
| SCN-ERR-MEAL-005 | `fd` storage (TEST-SEC-050) | SEC-INT-04 (413) |
| SCN-ERR-MEAL-006 | `abr` 008 (UoW 실패 Rollback), `fd` | - |
| SCN-ERR-MEAL-007 | `fd` (TEST-SEC-054) | E2E-MEAL-07 |
| SCN-ERR-MEAL-008 | `abr` 012·015, `fd` | E2E-MEAL-06 |
| SCN-ERR-MEAL-009 | `ebr` EBR-MEAL-007 version, `fd` 동시 수정 | - |
| SCN-ERR-MEAL-010 | `abr` 014·019, `ia` 계약 | - |
| SCN-ERR-MEAL-011 | mobile `widget` (사진 자리 표시, 값 유지) | - |
| SCN-ERR-MEAL-012 | `abr` 010, `fd` (TEST-SEC-052) | - |
| SCN-ERR-MEAL-013 | `abr` 015·016, `fd` storage 삭제 실패 | - |
| SCN-COM-INTAKE-001 | `ebr` EBR-INTAKE-001, `abr` 001 | E2E-INTAKE-01, APP-E2E-03 |
| SCN-COM-INTAKE-002 | `ebr` EBR-INTAKE-002 | E2E-INTAKE-02, APP-E2E-03 |
| SCN-MOBILE-INTAKE-001 | mobile `abr` ABR-INTAKE-101 | HW-AND-10, HW-IOS-10 |
| SCN-ERR-INTAKE-001 | mobile `abr`·`widget` (갱신·오래된 표시) | - |
| SCN-ERR-INTAKE-002 | `ebr` EBR-SHARED-003, `abr` | E2E-INTAKE-01 |
| SCN-ERR-NETWORK-001 | mobile `ia` Gateway `NetworkError`, `widget` 오류 표시 | - |
| SCN-ERR-NETWORK-002 | mobile `abr` (결과 불명 → 조회로 확인, 재시도 1회) | - |
| SCN-ERR-NETWORK-003 | mobile `abr`, backend `fd` (불완전 업로드 폐기, NFR-REL-007) | - |
| SCN-ERR-SYSTEM-001 | `ia` 계약 (TEST-SEC-047) | - |
| SCN-ERR-SYSTEM-002 | `fd` (Postgres Container 정지 → 503, 상세 Health) | - |
| SCN-ERR-SYSTEM-003 | mobile `abr` (연결 오류 안내) | 배포 TASK (중단 시간 측정) |
| SCN-ERR-SYSTEM-004 | `ia` 계약 426 | E2E-SYS-01, HW-AND-12 |
| SCN-COM-OPS-001 | `ops` (`build-package.ps1 -DryRun`) | 배포 TASK |
| SCN-COM-OPS-002 | `ops` (`release.sh --dry-run`) | 배포 TASK (Test Host) |
| SCN-COM-OPS-003 | `ops` (`rollback.sh --dry-run`) | 배포 TASK |
| SCN-COM-OPS-004 | `ops` (`verify.sh --dry-run`) | `deployed` |
| SCN-COM-OPS-005 | `ops` (`build-android.ps1 -DryRun`, `build-ios.sh --dry-run`) | 배포 TASK (Client), PLT-03 |
| SCN-MOBILE-OPS-001 | `build_check` (Manifest·Info.plist·권한) | PLT-02 ~ 04 |
| SCN-ERR-OPS-001 | `ops` (Build 실패 → 종료 코드 2) | - |
| SCN-ERR-OPS-002 | `ops` (`RELEASE_VERSION_ALREADY_EXISTS` → 1) | - |
| SCN-ERR-OPS-003 | `ops` (Host 접속 실패 Stub → 1 / 전달 실패 → 3) | - |
| SCN-ERR-OPS-004 | `ops` (`PACKAGE_INTEGRITY_MISMATCH` → 2·3) | - |
| SCN-ERR-OPS-005 | `ops` (Host Script `--dir` 단위 : Health 시간 초과 → 4) | 배포 TASK |
| SCN-ERR-OPS-006 | `ops` (`VERIFICATION_RECORD_REQUIRED` → 6) | - |
| SCN-ERR-OPS-007 | 배포 TASK (Test Host Outbound 확인, V-08) | - |
| SCN-ERR-OPS-008 | `ops` (`NO_PREVIOUS_VERSION` → 7) | - |
| SCN-ERR-OPS-009 | `ops` (`ROLLBACK_INCOMPATIBLE` → 7) | - |
| SCN-ERR-OPS-010 | `ops` (잠금 → `DEPLOYMENT_IN_PROGRESS` 7) | - |
| SCN-ERR-OPS-011 | `ops` (App Build 실패 종료 코드) | PLT-02 ~ 04 |
| SCN-ERR-OPS-012 | `ops` (`preflight.sh` Disk 부족 Stub → 1) | - |

## 7. FR → 테스트 추적 (68 / 68)

모든 FR은 기능 번호의 계층별 Feature 테스트(AC 연결)로 검증되고, 핵심 흐름은 E2E로도 확인한다.

| FR | 이름 | 기능 번호 | 계층 테스트 | E2E · 기타 |
|---|---|---|---|---|
| FR-AUTH-001 | SNS Login | 21-01 | EBR · ABR · IA · FD | E2E-AUTH-04 |
| FR-AUTH-002 | SNS 인증 결과 검증 | 21-01 | EBR · ABR · IA · FD | E2E-AUTH-04 |
| FR-AUTH-003 | SNS 첫 로그인 Account 등록 (+ 재동의 WA-64) | 21-01, 21-10, 21-12 | EBR · ABR · IA · FD | E2E-AUTH-04 / E2E-AUTH-01, 04 / E2E-AUTH-05 |
| FR-AUTH-004 | Login Method별 Account 분리 | 21-01, 21-02 | EBR · ABR · IA · FD | E2E-AUTH-04 / E2E-AUTH-01 |
| FR-AUTH-005 | Email Sign Up | 21-02 | EBR · ABR · IA · FD | E2E-AUTH-01 |
| FR-AUTH-006 | Email 인증 | 21-02, 21-05, 21-09 | EBR · ABR · IA · FD | E2E-AUTH-01 / E2E-AUTH-01, 02, HW-AND-03, HW-IOS-03 / (Integration : worker Handler + FixedClock) |
| FR-AUTH-007 | 인증 메일 재발송 | 21-02 | EBR · ABR · IA · FD | E2E-AUTH-01 |
| FR-AUTH-008 | Email Login | 21-03 | EBR · ABR · IA · FD | E2E-AUTH-01, APP-E2E-01 |
| FR-AUTH-009 | 미인증 Account 로그인 처리 | 21-03 | EBR · ABR · IA | E2E-AUTH-01, APP-E2E-01 |
| FR-AUTH-010 | 비밀번호 재설정 요청 | 21-04 | EBR · ABR · IA · FD | E2E-AUTH-02 |
| FR-AUTH-011 | 새 비밀번호 설정 | 21-04 | EBR · ABR · IA · FD | E2E-AUTH-02 |
| FR-AUTH-012 | Email Link 열기 처리 | 21-05 | EBR · ABR · IA · FD | E2E-AUTH-01, 02, HW-AND-03, HW-IOS-03 |
| FR-AUTH-013 | Logout | 21-07 | EBR · ABR · IA · FD | E2E-AUTH-03, APP-E2E-04 |
| FR-AUTH-014 | 인증·본인 데이터 확인 | 21-06, 10-04 | EBR · ABR · IA · FD | E2E-AUTH-03 |
| FR-AUTH-015 | Login Session 유지·갱신·만료 | 21-06 | EBR · ABR · IA · FD | E2E-AUTH-03 |
| FR-AUTH-016 | 삭제된 Account Session 처리 | 21-06, 21-08 | EBR · ABR · IA | E2E-AUTH-03 / E2E-USER-02, SEC-INT-09 |
| FR-AUTH-017 | 여러 기기 동시 로그인 | 21-06 | EBR · ABR · IA | E2E-AUTH-03 |
| FR-USER-001 | Goal 조회·변경 | 22-01 | EBR · ABR · IA · FD | E2E-USER-01 |
| FR-USER-002 | Goal 기본값 복원 | 22-01, 22-02 | EBR · ABR · IA · FD | E2E-USER-01 / E2E-USER-01, 02 |
| FR-USER-003 | Account Deletion 요청·확인 | 21-08, 21-11 | EBR · ABR · IA · FD | E2E-USER-02, SEC-INT-09 / E2E-USER-03, SEC-INT-09 |
| FR-USER-004 | Account Deletion 데이터 삭제 | 21-08, 22-02, 23-09, 24-04 | EBR · ABR · IA · FD | E2E-USER-02, SEC-INT-09 / E2E-USER-01, 02 / SEC-INT-09 |
| FR-USER-005 | SNS Login 연결 해제 | 21-08, 21-11 | EBR · ABR · IA · FD | E2E-USER-02, SEC-INT-09 / E2E-USER-03, SEC-INT-09 |
| FR-USER-006 | Account Deletion 부분 실패 | 21-08, 23-09 | EBR · ABR · IA | E2E-USER-02, SEC-INT-09 / SEC-INT-09 |
| FR-MEAL-001 | 카메라 촬영 | 23-01 | EBR · ABR · IA · FD | E2E-MEAL-01, APP-E2E-02, HW-*-01·08·09 |
| FR-MEAL-002 | 앨범 선택 | 23-01 | EBR · ABR · IA · FD | E2E-MEAL-01, APP-E2E-02, HW-*-01·08·09 |
| FR-MEAL-003 | 권한 거부 처리 | 23-01 | ABR · IA · FD | E2E-MEAL-01, APP-E2E-02, HW-*-01·08·09 |
| FR-MEAL-004 | 사진 형식·크기 검증 | 23-01 | EBR · ABR · IA · FD | E2E-MEAL-01, APP-E2E-02, HW-*-01·08·09 |
| FR-MEAL-005 | Food Recognition · Recognition Result | 23-02 | EBR · ABR · IA · FD | E2E-MEAL-01, 02, 04, ai-live |
| FR-MEAL-006 | 추정값 표시 | 23-02, 23-06 | EBR · ABR · IA · FD | E2E-MEAL-01, 02, 04, ai-live / E2E-MEAL-01 |
| FR-MEAL-007 | 인식 실패 처리 | 23-02 | EBR · ABR · IA | E2E-MEAL-01, 02, 04, ai-live |
| FR-MEAL-008 | AI 오류·지연 처리 | 23-02 | EBR · ABR · IA · FD | E2E-MEAL-01, 02, 04, ai-live |
| FR-MEAL-009 | Recognition Result 수정 | 23-03 | EBR · ABR · IA | E2E-MEAL-01 |
| FR-MEAL-010 | Food Item 추가·제외 | 23-03 | EBR · ABR · IA | E2E-MEAL-01 |
| FR-MEAL-011 | Manual Entry | 23-02 | EBR · ABR · IA · FD | E2E-MEAL-01, 02, 04, ai-live |
| FR-MEAL-012 | Recognition Limit | 24-01, 24-02, 24-03 | EBR · ABR · IA · FD | E2E-MEAL-03 / (Integration : Cap 활성 설정) |
| FR-MEAL-013 | 식사 일시 기본값·변경 | 23-01, 23-04 | EBR · ABR · IA · FD | E2E-MEAL-01, APP-E2E-02, HW-*-01·08·09 / E2E-MEAL-01, 03, 07 |
| FR-MEAL-014 | 식사 입력 검증 | 23-03, 23-04 | EBR · ABR · IA | E2E-MEAL-01 / E2E-MEAL-01, 03, 07 |
| FR-MEAL-015 | Meal Record 저장 | 23-04 | EBR · ABR · IA · FD | E2E-MEAL-01, 03, 07 |
| FR-MEAL-016 | 저장 전 취소·이탈 | 23-05, 23-09 | EBR · ABR · IA | (ABR + Integration) / SEC-INT-09 |
| FR-MEAL-017 | Meal Record 상세 조회 | 23-06 | EBR · ABR · IA · FD | E2E-MEAL-01 |
| FR-MEAL-018 | Meal Record 수정 (WA-61, WA-63) | 23-07 | EBR · ABR · IA · FD | E2E-MEAL-05 |
| FR-MEAL-019 | Meal Record 삭제 | 23-08 | EBR · ABR · IA · FD | E2E-MEAL-06 |
| FR-MEAL-020 | Direct Entry | 23-04 | EBR · ABR · IA | E2E-MEAL-01, 03, 07 |
| FR-INTAKE-001 | Daily Intake 조회 | 25-01 | EBR · ABR · IA · FD | E2E-INTAKE-01, APP-E2E-03 |
| FR-INTAKE-002 | Goal 대비 표시 | 25-01 | EBR · ABR · IA · FD | E2E-INTAKE-01, APP-E2E-03 |
| FR-INTAKE-003 | 날짜별 Meal Record 목록 | 25-01 | EBR · ABR · IA · FD | E2E-INTAKE-01, APP-E2E-03 |
| FR-INTAKE-004 | 날짜 이동 | 25-01 | EBR · ABR · IA · FD | E2E-INTAKE-01, APP-E2E-03 |
| FR-INTAKE-005 | 기록 없는 날 | 25-01 | EBR · ABR · IA | E2E-INTAKE-01, APP-E2E-03 |
| FR-INTAKE-006 | 현황 최신화 | 25-01 | EBR · ABR · IA · FD | E2E-INTAKE-01, APP-E2E-03 |
| FR-INTAKE-007 | 월간 Daily Intake 추이 | 25-02 | EBR · ABR · IA · FD | E2E-INTAKE-02 |
| FR-INTAKE-008 | Goal 달성 일수 | 25-02 | EBR · ABR · IA · FD | E2E-INTAKE-02 |
| FR-INTAKE-009 | 월간 Macro 균형 | 25-02 | EBR · ABR · IA · FD | E2E-INTAKE-02 |
| FR-INTAKE-010 | 식사 기록 달력 | 25-02 | EBR · ABR · IA · FD | E2E-INTAKE-02 |
| FR-INTAKE-011 | 식사 시간대 분포 | 25-02 | EBR · ABR · IA · FD | E2E-INTAKE-02 |
| FR-INTAKE-012 | 월 선택·진행 중인 달 | 25-02 | EBR · ABR · IA | E2E-INTAKE-02 |
| FR-INTAKE-013 | 기록 없는 달 | 25-02 | EBR · ABR · IA | E2E-INTAKE-02 |
| FR-OPS-001 | Release Package 생성 | 80-01 | EBR · ABR · IA · FD | ops Script 테스트 + 배포 TASK |
| FR-OPS-002 | 같은 버전 패키지 거부 | 80-01 | EBR · ABR · IA · FD | ops Script 테스트 + 배포 TASK |
| FR-OPS-003 | Server System 배포 | 80-02 | EBR · ABR · IA · FD | ops + 배포 TASK (`deployed`) |
| FR-OPS-004 | 배포 순서 확인 | 80-02 | EBR · ABR · IA · FD | ops + 배포 TASK (`deployed`) |
| FR-OPS-005 | 최초 배포 준비 | 80-02 | EBR · ABR · IA · FD | ops + 배포 TASK (`deployed`) |
| FR-OPS-006 | Deployment Rollback | 80-03 | EBR · ABR · IA · FD | ops + 배포 TASK (되돌리기) |
| FR-OPS-007 | 동시 배포·되돌리기 방지 | 80-02, 80-03 | EBR · ABR · IA · FD | ops + 배포 TASK (`deployed`) / ops + 배포 TASK (되돌리기) |
| FR-OPS-008 | Service Health Verification | 80-04, 10-06 | EBR · ABR · IA · FD | ops + `deployed` / deploy-smoke S-01 |
| FR-OPS-009 | Mobile App 내부 테스트 배포 | 80-05 | ABR · IA · FD | build_check + PLT-02 ~ 04 |
| FR-COM-001 | 통신 오류 처리 | 10-03 (mobile 공통) | ABR · IA · FD | E2E-SYS-01, 공통 오류 Contract |
| FR-COM-002 | Server 오류 처리 | 10-03 | ABR · IA · FD | E2E-SYS-01, 공통 오류 Contract |
| FR-COM-003 | App·Server 버전 비호환 | 10-10 | ABR · IA · FD | E2E-SYS-01 |

## 8. NFR → 테스트 추적 (93 / 93)

| NFR | 이름 | Priority | 검증 방법 (Suite) | 담당 |
|---|---|---|---|---|
| NFR-PERF-001 | Food Recognition 응답 시간 | Must | `perf` (Fake 지연으로 Server 부가 시간) + `ai-live` p95 ≤ 15초 (Test Host) | PERF-01, ai-live |
| NFR-PERF-002 | 조회·저장 API 응답 시간 | Should | `perf` : 동시 50명 혼합 부하, 조회·저장 API p95 ≤ 1초 (Server 측 `duration_ms`) | PERF-01 |
| NFR-PERF-003 | Meal Photo 전송 크기 제한·변환 | Must | `ebr`(mobile EBR-MEAL-101) + `device`(변환 결과 ≤ 5MB·1,600px) + `fd`(Server 5MB 거부) | PLT-01, TEST-SEC-050 |
| NFR-PERF-004 | 대기 중 진행 상태 표시 | Should | `fd` widget : 요청 중 진행 표시 (Fake API 지연) | mobile FD TASK |
| NFR-PERF-005 | App 시작부터 홈 표시까지 시간 | Could | 측정만 (`device` : 시작 → 홈 표시 시간 기록, 기준 TBD) | PLT-01 |
| NFR-SEC-001 | User 데이터 요청은 인증 필수 | Must | 보안 테스트 — [security-tests.md](security-tests.md) 4절 TEST-SEC | 기능 TASK / SEC-INT |
| NFR-SEC-002 | 본인 데이터만 접근 | Must | 보안 테스트 — [security-tests.md](security-tests.md) 4절 TEST-SEC | 기능 TASK / SEC-INT |
| NFR-SEC-003 | 전송 구간 암호화 | Must | 보안 테스트 — [security-tests.md](security-tests.md) 4절 TEST-SEC | 기능 TASK / SEC-INT |
| NFR-SEC-004 | 비밀번호 비가역 저장 | Must | 보안 테스트 — [security-tests.md](security-tests.md) 4절 TEST-SEC | 기능 TASK / SEC-INT |
| NFR-SEC-005 | 인증 실패·Account 존재 비노출 | Must | 보안 테스트 — [security-tests.md](security-tests.md) 4절 TEST-SEC | 기능 TASK / SEC-INT |
| NFR-SEC-006 | 로그인 반복 실패 제한 | Must | 보안 테스트 — [security-tests.md](security-tests.md) 4절 TEST-SEC | 기능 TASK / SEC-INT |
| NFR-SEC-007 | 메일 발송 요청 제한 | Must | 보안 테스트 — [security-tests.md](security-tests.md) 4절 TEST-SEC | 기능 TASK / SEC-INT |
| NFR-SEC-008 | Secret 관리 | Must | 보안 테스트 — [security-tests.md](security-tests.md) 4절 TEST-SEC | 기능 TASK / SEC-INT |
| NFR-SEC-009 | 외부 서비스 Secret은 Server System에만 | Must | 보안 테스트 — [security-tests.md](security-tests.md) 4절 TEST-SEC | 기능 TASK / SEC-INT |
| NFR-SEC-010 | 기기 Login Session 보안 저장 | Must | 보안 테스트 — [security-tests.md](security-tests.md) 4절 TEST-SEC | 기능 TASK / SEC-INT |
| NFR-SEC-011 | Login Session 만료·갱신·무효화 | Must | 보안 테스트 — [security-tests.md](security-tests.md) 4절 TEST-SEC | 기능 TASK / SEC-INT |
| NFR-SEC-012 | Email Link 기한·재사용 제한 | Must | 보안 테스트 — [security-tests.md](security-tests.md) 4절 TEST-SEC | 기능 TASK / SEC-INT |
| NFR-SEC-013 | Server 측 입력 최종 검증 | Must | 보안 테스트 — [security-tests.md](security-tests.md) 4절 TEST-SEC | 기능 TASK / SEC-INT |
| NFR-SEC-014 | 오류 응답 내부 정보 비노출 | Must | 보안 테스트 — [security-tests.md](security-tests.md) 4절 TEST-SEC | 기능 TASK / SEC-INT |
| NFR-PRIV-001 | 약관·개인정보 처리 동의 (외부 AI 전송 포함) | Must | 보안 테스트 — [security-tests.md](security-tests.md) 4절 TEST-SEC | 기능 TASK / SEC-INT |
| NFR-PRIV-002 | Log에 개인 식사 데이터 미기록 | Must | 보안 테스트 — [security-tests.md](security-tests.md) 4절 TEST-SEC | 기능 TASK / SEC-INT |
| NFR-PRIV-003 | 외부 AI 전송 데이터 최소화 | Should | 보안 테스트 — [security-tests.md](security-tests.md) 4절 TEST-SEC | 기능 TASK / SEC-INT |
| NFR-PRIV-004 | Meal Photo 위치 메타데이터 처리 | Should | 보안 테스트 — [security-tests.md](security-tests.md) 4절 TEST-SEC | 기능 TASK / SEC-INT |
| NFR-PRIV-005 | 삭제 데이터 미보관 | Must | 보안 테스트 — [security-tests.md](security-tests.md) 4절 TEST-SEC | 기능 TASK / SEC-INT |
| NFR-PRIV-006 | 개인정보 처리 방침 접근·스토어 신고 | Must | 보안 테스트 — [security-tests.md](security-tests.md) 4절 TEST-SEC | 기능 TASK / SEC-INT |
| NFR-SCALE-001 | User 수·동시 사용자 | Should | `perf` : 1,000명 Seed + 동시 50명 | PERF-01 |
| NFR-SCALE-002 | Meal Photo·Database 저장 용량 증가 | Should | `perf` : Seed 후 Database·Volume 크기 측정 → capacity.md 대조 | PERF-01 |
| NFR-AVAIL-001 | Pub Host 서비스 가용성 목표 | Should | 측정 대상 아님 (운영 감시 MON-17, external-check) | 운영 TASK |
| NFR-AVAIL-002 | 배포 중 서비스 중단 허용 시간 | Should | 배포 TASK : release 중 `/health` 중단 시간 측정 (≤ 5분) | 배포 TASK |
| NFR-AVAIL-003 | Host 재부팅·Container 비정상 종료 후 자동 재기동 | Should | 운영 TASK : 재부팅·Container 강제 종료 후 자동 기동 (runbook-start-stop.md) | 운영 TASK |
| NFR-AVAIL-004 | 외부 시스템 장애 격리 | Should | `fd` : AI·SNS·Mail Mock 장애 중 조회·Session API 정상 + E2E-MEAL-04 | 기능 TASK |
| NFR-REL-001 | Meal Record 저장 중복 방지 | Must | `fd` TEST-SEC-054 + E2E-MEAL-07 | 23-04 |
| NFR-REL-002 | 삭제·목표 저장·Account Deletion 멱등 | Must | `fd` 반복 요청 동일 결과 (삭제·Goal·Account Deletion) | 22-01, 23-08, 21-08 |
| NFR-REL-003 | 동시 생성 요청 시 하나만 생성 | Must | `fd` 동시 첫 SNS 로그인·같은 Email 가입 → 1건 | 21-01, 21-02 |
| NFR-REL-004 | 요청 단위 원자성 | Must | `abr` UoW Rollback + `fd` 실패 주입 시 부분 반영 0 | 10-05, 기능 TASK |
| NFR-REL-005 | 외부 AI 자동 재시도 | Should | `ia` contract : 재시도 가능 오류만 1회, 남은 시간 8초 조건, Circuit Breaker | 23-02 |
| NFR-REL-006 | 배경 정리 작업 재시도·지속성 | Must | `fd` : worker 재시작 후 Job 유지·재실행 (Job Table) | 10-09 |
| NFR-REL-007 | 불완전 업로드 폐기 | Must | `fd` : 업로드 중단 → 불완전 파일 0 | 23-01 |
| NFR-REL-008 | 외부 호출 시간 한도 | Must | `ia` contract : 모든 외부 Gateway Timeout 설정 (MockTransport 지연) | 기능 TASK |
| NFR-INTEG-001 | 집계 일관성 | Must | `ebr` 합계 + `fd` 집계 = Meal Record 합 (Seed 비교) | 25-01, 25-02 |
| NFR-INTEG-002 | 동시 수정 충돌 감지 | Must | `ebr` version + `fd` 동시 수정 → 나중 요청 409 | 23-07 |
| NFR-INTEG-003 | 일시 저장 기준 | Must | `ebr` Time Zone + `fd` UTC 저장 확인 | 20-01 |
| NFR-INTEG-004 | 단위·합계 계산 | Must | `ia` contract : Client 합계 무시(TEST-SEC-027) + `ebr` 계산 | 23-xx |
| NFR-MAIN-001 | AI 제공자 교체 가능 | Must | `ia` contract : 같은 계약을 Fake·Anthropic Gateway가 통과 + `AI_PROVIDER` 전환 Unit | 23-02 |
| NFR-MAIN-002 | App Variant 무관 Server API | Should | Contract 검토 : API에 App Variant 분기 없음 (openapi 검사) | 10-11 |
| NFR-MAIN-003 | 설정 외부화 | Must | `static` env 규칙 + `ops` (같은 Package, env만 다름) | SEC-INT-05 |
| NFR-MAIN-004 | Database 구조 변경 버전 관리 | Must | `fd` migration (upgrade·downgrade 반복, 직전 Release Schema) | 10-05, 기능 TASK |
| NFR-MAIN-005 | App·Server 버전 호환 관리 | Must | `ia` contract 426 + `contract/api` openapi ↔ mobile DTO | 10-10, 10-11 |
| NFR-MAIN-006 | 회귀 테스트 | Must | 이 테스트 설계 전체 (`regression` 필수, Release Gate `full`) | 82 기반 |
| NFR-OBS-001 | Health Check와 버전 확인 | Must | `ia` contract (`/health`) + `fd`(상세 Health 명령) + deploy-smoke S-01 | 10-06 |
| NFR-OBS-002 | 오류 Log | Must | `ia` contract : 오류 응답 errorId ↔ Log 연결 (TEST-SEC-047) | 10-03 |
| NFR-OBS-003 | 외부 연동 호출 기록 | Must | `fd` : ExternalCallRecorder 기록 Field (대상·결과·시간·모델·Token) | 10-06 |
| NFR-OBS-004 | 저장 공간·Database 연결 상태 확인 | Should | `fd` : 상세 Health의 Volume 사용률·DB 연결 | 10-06 |
| NFR-OBS-005 | Log 보관 기간·Alert | Could | 운영 설계 검증 (운영 TASK) | 운영 TASK |
| NFR-OBS-006 | Mobile App 오류 수집 | Could | 해당 없음 (미도입, ADR-017) | - |
| NFR-ACCESS-001 | OS 글자 크기 확대 대응 | Should | HW-AND-11, HW-IOS-11 | PLT-02, 04 |
| NFR-ACCESS-002 | Screen Reader Label | Should | `fd` widget : Semantics Label + HW | mobile FD TASK |
| NFR-ACCESS-003 | Touch Target 크기 | Should | `fd` widget : `meetsGuideline(androidTapTargetGuideline / iOSTapTargetGuideline)` | mobile FD TASK |
| NFR-ACCESS-004 | 색상만으로 정보 전달 금지, 대비 기준 | Could | `fd` widget : `textContrastGuideline` (기준 TBD) | mobile FD TASK |
| NFR-COMP-001 | Flutter 3.32.0 단일 Code Base | Must | `static` : 한 Code Base `flutter analyze`, Platform 분기는 FD만 (import 규칙) | SEC-INT-05 |
| NFR-COMP-002 | Android 지원 버전 | Must | `build_check` : targetSdk 36 + `device` API 36 Emulator | PLT-01 |
| NFR-COMP-003 | iOS 지원 버전 | Must | `build_check`(Deployment Target 15.0) + HW-IOS-12 (15.8.6) | PLT-03, 04 |
| NFR-COMP-004 | Android·iOS 기능 동등 | Must | `ebr` Login Method 허용 목록(WA-27) + HW 양 Platform 대표 흐름 | 21-01, PLT |
| NFR-COMP-005 | Docker Compose v1·v2 호환 | Must | `static`(Compose v1 허용 문법 검사) + 배포 TASK(Host 1.29.2 실제 기동) | SEC-INT-05, 배포 TASK |
| NFR-COMP-006 | Host OS | Must | 배포 TASK (Test Host Ubuntu 24.04) | 배포 TASK |
| NFR-COMP-007 | 앨범 사진 형식 | Should | `device`/HW : JPEG·PNG·HEIC 변환 | PLT-01, 04 |
| NFR-COMP-008 | Database 제약 | Must | `fd` : testcontainers `postgres:18.7-trixie` (운영 Image) | 10-05 |
| NFR-L10N-001 | 한국어 UI·단위 표기 | Must | `fd` widget : ko 문자열, 단위 kcal·g | mobile FD TASK |
| NFR-L10N-002 | 문자열 리소스 분리 | Should | `static` : Dart 코드 하드코딩 문자열 검사(ARB 외 한글 Literal 0건) | SEC-INT-05 |
| NFR-BACKUP-001 | Pub Host Database Backup | Must | 운영 TASK (backup 실행·Cron) | 운영 TASK |
| NFR-BACKUP-002 | Meal Photo Backup | Should | 운영 TASK (사진 Backup, WA-75) | 운영 TASK |
| NFR-BACKUP-003 | Backup 저장 위치·암호화 | Should | 운영 TASK (TEST-SEC-058) | 운영 TASK |
| NFR-BACKUP-004 | Backup 안의 삭제 데이터 처리 | Must | 운영 TASK 복원 훈련 (TEST-SEC-062) | 운영 TASK |
| NFR-BACKUP-005 | Backup 복원 검증 | Should | 운영 TASK 복원 훈련 | 운영 TASK |
| NFR-RECOVERY-001 | RPO / RTO | Should | 운영 TASK 복원 훈련 시간 측정 (RTO 4시간) | 운영 TASK |
| NFR-RECOVERY-002 | 이전 버전으로 서비스 복구 | Must | `ops`(rollback --dry-run) + 배포 TASK 되돌리기 검증 | 배포 TASK |
| NFR-RECOVERY-003 | 설정 복구 | Must | `static` env·설정 재현 + 운영 TASK | 운영 TASK |
| NFR-RECOVERY-004 | Database 복원 절차 | Should | 운영 TASK (Test Host 복원 훈련) | 운영 TASK |
| NFR-AUDIT-001 | 배포·되돌리기·확인 기록 | Must | `ops` TEST-SEC-040 | SEC-INT-08 |
| NFR-AUDIT-002 | Account Deletion 처리 기록 | Must | `fd` TEST-SEC-066 + SEC-INT-09 | 21-08 |
| NFR-AUDIT-003 | 인증 보안 이벤트 기록 | Should | `fd` TEST-SEC-066 | 21-xx |
| NFR-DEPLOY-001 | Server System Docker Container 실행 | Must | `static` Compose 검사 + 배포 TASK | 배포 TASK |
| NFR-DEPLOY-002 | Docker Compose 기동 | Must | `static` + 배포 TASK | 배포 TASK |
| NFR-DEPLOY-003 | 개발 PC 빌드 → scp 복사 → ssh 실행 | Must | `ops` (Host Build 명령 없음) + 배포 TASK | SEC-INT-08 |
| NFR-DEPLOY-004 | 한 Release 한 패키지 | Must | `ops`·`build_check` (Package 1개, env별 재Build 없음) | SEC-INT-06 |
| NFR-DEPLOY-005 | 환경 지정 배포 | Must | `ops` (`--env` 규칙, 종료 코드 5) | SEC-INT-08 |
| NFR-DEPLOY-006 | 배포 시 데이터 보존 | Must | 배포 TASK : 재배포 전후 Seed 데이터 유지 확인 | 배포 TASK |
| NFR-DEPLOY-007 | Mobile App 내부 테스트 배포 경로 | Must | PLT-02, 04 + 배포 TASK (Client) | 배포 TASK |
| NFR-OPER-001 | 운영 작업은 Script·DB로 수행 | Must | `ops` (운영 Script --dry-run) | SEC-INT-08 |
| NFR-OPER-002 | Recognition Limit 설정값 | Must | `ebr` Limit 설정값 + `fd` 설정 변경 후 반영 | 24-01 |
| NFR-OPER-003 | AI 사용량 확인·전체 하루 AI 호출 상한 | Should | `ebr` Cap + `fd` 사용량 기록 | 24-02 |
| NFR-OPER-004 | 1인 운영 가능한 단일 명령 | Must | `ops` : 배포·되돌리기·확인 각 명령 1개 | SEC-INT-08 |
| NFR-OPER-005 | 정리 실패 건 확인 수단 | Should | `ops`·`fd` : Cleanup Task 조회 명령 | 운영 TASK |

### 8.1 성능·규모 테스트 (PERF-01, WA-33, WA-34)

| 항목 | 정의 |
|---|---|
| 환경 | sandbox Compose (개발 PC). 결과는 **참고 기준** — 개발 PC와 Host 사양 차이를 Report에 기록. Test Host 측정은 조회·저장 위주 선택 실행(`perf -Env env.test -Profile read-write`, 인식 제외 — AI 비용) |
| 데이터 | `seed_scale.py` : User 1,000명, User당 90일 × 3식 (WA-34, capacity.md) |
| 부하 | 동시 사용자 50명 (WA-34), 시간당 요청 패턴 : 조회 80% (홈·월간·상세·사진), 저장 15% (기록·수정·삭제·Goal), 인식 5% (Fake, `AI_FAKE_LATENCY_MS` = 0 및 8,000) — 10분 유지 |
| 판정 (실패) | 조회·저장 API Server 측 p95(`duration_ms`) > 1초 (WA-33), 인식 요청의 Server 부가 시간(전체 − Fake 지연) p95 > 1초, 오류율 > 0.5%, 월간 화면 API p95 > 1초 |
| 추가 측정 | Argon2id 검증 시간 ≤ 500ms (CTRL-AUTH-012), Recognition Limit 동시 예약 정확성 (TEST-SEC-028 부하판), Database·Volume 크기 (NFR-SCALE-002) |
| 도구 | `src/tests/perf/load.py` (asyncio + httpx), 결과는 Reporter 형식(`layer: PERF`) |
| Stage 부하 Script | 같은 `load.py`를 `stage_load` Profile(72시간, 낮은 강도, AI Fake 권장)로 **사용자가** 실행 (stability-test.md 1절, OQ-DEPLOY-010). Agent는 실행하지 않는다 |

## 9. 테스트 TASK 후보 (TASK-00000015 입력, Major 82)

ID는 후보다. TASK-00000015가 AGENTS.md 체계로 최종 번호를 붙인다. 모든 테스트 TASK의 목표에 기준 문서(docs/test/의 해당 파일)를 명시한다.

### 9.1 테스트 기반 구축 (기능 개발 TASK보다 먼저)

| 후보 | 내용 | 기준 문서 | 선행 | 완료 조건 |
|---|---|---|---|---|
| 82-01-01 테스트 Runner·Suite·Reporter | `src/tests/` 골격, pytest·Flutter 설정(Marker·Tag), `suites/run.ps1`·`run.sh`·`suites.toml`(env 거부·종료 코드), Reporter(pytest Plugin, Flutter 변환기, 집계·Baseline·Coverage·AC 연결률), `src/tests/README.md`, `.gitignore` | tooling.md, suites.md, reporter.md | 개발 환경 TASK(Major 01 : uv·Python·Flutter·Docker·Git Bash 설치) | `test:smoke` 실행 + Reporter 상세 결과·전체 통계 출력, Reporter 자체 테스트 통과, `src/tests/README.md` 작성 |
| 82-01-02 공통 Fake·Fixture·Helper | `FixedClock`, `SequenceIdGenerator`, Builder 기반, 이미지 Fixture 생성기(Pillow), 공격 Payload 목록, Fake JWKS Key 생성 Helper | test-environment.md 4·7절 | 82-01-01 | `smoke`에 Helper 자체 테스트 포함·통과 |
| 82-01-03 정적 검사·Script 테스트 단계 | `static` 단계(Ruff·mypy·import-linter·flutter analyze·ShellCheck·PSScriptAnalyzer·Compose·env·Secret 검사), `ops` Script 테스트 기반(가짜 env·Stub 명령)과 기존 배포·운영 Script 테스트 이관 (SEC-INT-05, 08 일부) | suites.md, security-tests.md 6절 | 82-01-01, 개발 환경(ShellCheck·PSScriptAnalyzer·Secret Scanner) | `test:regression`에 static·ops 포함 통과 |
| 82-01-04 sandbox E2E 기반 | `src/deploy/compose.sandbox.yaml`(mailpit, fake-sns), `fake_sns` 서버, Runner의 Compose 수명 주기·임시 Secret, E2E Helper(API Client, Mailpit Link 추출), env.sandbox 테스트 Key, Release Gate 변경(`build-package.ps1` → `full`, OQ-TEST-001) | test-environment.md 2·4절 | 82-01-01, 공통 기능 10-01·10-06 (설정·Health) | `test:e2e`가 `/health` E2E 1개로 동작, `compose config` v1 문법 검사 통과 |

### 9.2 E2E TASK (관련 Use Case의 기능 TASK가 모두 끝난 뒤)

| 후보 | E2E | 관련 Use Case | 선행 기능 번호 (backend + mobile) |
|---|---|---|---|
| 82-02-01 E2E 인증 | E2E-AUTH-01 ~ 05 | UC-AUTH-001 ~ 005, 010 | 21-01 ~ 21-07, 21-10, 21-12, 22-02, 82-01-04 |
| 82-02-02 E2E Account | E2E-USER-01 ~ 03 | UC-USER-001, 002 | 21-08, 21-11, 22-01, 22-02, 23-09, 24-04 |
| 82-02-03 E2E 식사 기록 | E2E-MEAL-01 ~ 07 | UC-MEAL-001 ~ 004 | 23-01 ~ 23-09, 24-01 ~ 24-04 |
| 82-02-04 E2E 현황 | E2E-INTAKE-01, 02 | UC-INTAKE-001, 002 | 25-01, 25-02 (+ 22-01, 23-04) |
| 82-02-05 E2E 공통 | E2E-SYS-01 | (공통) FR-COM-003 | 10-10 |
| 82-02-06 App E2E (Android Emulator) | APP-E2E-01 ~ 04 | UC-AUTH-003, 005, UC-MEAL-001, UC-INTAKE-001, 002 | mobile FD 전체 = PLT-01과 같은 TASK로 묶어도 된다 |

### 9.3 그 밖의 테스트 TASK

| 후보 | 내용 | 기준 문서 | 선행 |
|---|---|---|---|
| 82-03-xx Platform·실제 장비 | PLT-01 ~ 05 | platform-hardware.md 5절 | 해당 Platform mobile FD TASK, 첫 Test Host 배포 |
| 82-04-xx 통합 보안 | SEC-INT-01 ~ 09 | security-tests.md 6절 | 표의 선행 |
| 82-05-01 성능·규모 (PERF-01) | 8.1절, 규모 Seed, `perf` Suite | test-strategy.md 8.1 | 모든 backend 기능 FD TASK, 82-01-04 |
| 82-05-02 Stage 부하 Script | `stage_load` Profile 작성·`--dry-run` (실행은 사용자) | test-strategy.md 8.1, stability-test.md | 82-05-01 |
| 82-06-01 배포 후 대표 기능 확인 Script | `src/tests/smoke/deploy-smoke.sh` (S-01 ~ S-06, `--env`, `--version`, 종료 코드 0 = 통과), `deployed` Suite 구성, `ai-live` Suite(참조 사진 세트) | verification.md 3절, test-environment.md 5.3절 | 82-01-01, 23-04, 25-01 / **첫 배포 TASK보다 먼저** (verify.sh가 호출) |
