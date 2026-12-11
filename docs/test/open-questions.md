# 테스트 설계 미결 사항 (Open Questions)

- 작성 : TASK-00000013 (2026-12-12)
- 상태 : `Open`(사용자 결정 필요) / `Assumed`(가정으로 설계) / `Closed`(이 TASK에서 결정) / `Handover`(다른 TASK로 넘김)
- 사용자 질문은 `TASKS/TASK-00000013/open-request.md`의 질문 번호(Q-90 ~)를 함께 적는다.

| ID | 질문 / 사항 | 현재 설계 (가정) | 영향 | 상태 |
|---|---|---|---|---|
| OQ-TEST-001 | `src/deploy/build-package.ps1` Step 3이 `run.ps1 regression`만 호출한다. CTRL-SUPPLY-007(보안 Integration·E2E 포함 회귀 통과 후 Build)과 deploy checklist("`test:integration` 이상")를 만족하려면 Release Gate Suite가 `full`이어야 한다 | 테스트 기반 구축 TASK(82-01-04)가 호출 인자를 `full`로 바꾸고 release-runbook.md Step 1 문구를 함께 고친다 | Release 시간 증가 (목표 30분) | Handover |
| OQ-TEST-002 | `src/deploy/compose.sandbox.yaml`이 아직 없다 (deployment-architecture.md·repository-architecture.md에서 이름만 정의) | 82-01-04가 mailpit·fake-sns·Image Tag `sandbox`로 작성, Compose v1 문법 | e2e·perf·device Suite 전제 | Handover |
| OQ-TEST-003 | mobile 공통 Fake(`src/tests/fakes/mobile/`)를 `src/mobile/test/`에서 상대 경로로 가져오는 방식이 `flutter analyze`·`flutter test`에서 문제없는지 | 상대 경로 Barrel(`fakes.dart`). 문제가 있으면 Path Package `bapsimlog_test_fakes`로 바꾸고 tooling.md 2.1절 갱신 | mobile 테스트 구성 | Assumed (82-01-01에서 확인) |
| OQ-TEST-004 | Test Host 대상 테스트(`deployed`, `remote_ok`, deploy-smoke S-02)용 Test 계정 Key가 env.example에 없다 | `env.test` : `TEST_ACCOUNT_EMAIL`, `TEST_ACCOUNT2_EMAIL` / `env.test.local` : `TEST_ACCOUNT_PASSWORD`, `TEST_ACCOUNT2_PASSWORD`. 82-06-01이 env.example에 Key·설명 추가, 계정 생성·값 입력은 사용자 (Test Host 첫 배포 후 App·Web으로 가입) | Test Host 자동 확인 | Handover |
| OQ-TEST-005 | `ai-live`의 인식 정확도(음식 이름 일치율, Calorie 허용 오차)를 합격 기준으로 쓸지 | 기록만 (Schema 위반·오류율·p95만 실패 판정). 참조 사진 세트 제공자는 Q-92 | AI 모델 선택(Q-54) 근거 | Open (Q-92) |
| OQ-TEST-006 | `UNLINK_VALUE_ENCRYPTION_KEY`(AS-FEAT-021 암호화 Key)가 Secret 목록·env.example에 없다 (OQ-DB-005) | sandbox는 Runner가 실행마다 무작위 생성. Test·Pub 값은 기능 21-11 FD TASK가 env.example `[Secret]`에 Key를 추가하고 사용자가 `env.<환경>.local`에 넣는다 | SEC-UNLINK-06 기동 검사 | Handover |
| OQ-TEST-007 | App Links(`autoVerify`)·Universal Links는 **HTTPS 공인 인증서와 Domain**이 있어야 실제 검증된다. Test Host는 내부망 HTTP(EXC-SEC-001)라 HW-AND-03·HW-IOS-03을 Test Host로 끝까지 확인할 수 없다 | 자동 : URI Parser Unit + 연결 파일 Contract + Emulator Intent 전달. 실제 OS 검증은 Q-90 답에 따름 | TEST-SEC-038, CTRL-CLIENT-006, CTRL-NET-013 | Open (Q-90) |
| OQ-TEST-008 | 실제 기기 보유 (Android 폰, iOS 15.8.6 기기 — WA-03의 검증 기기) | 둘 다 사용자가 보유하고 확인표를 수행한다고 가정 | PLT-02, PLT-04 | Open (Q-91) |
| OQ-TEST-009 | testcontainers는 개발 PC Docker가 Linux Container Mode여야 한다 | 개발 환경 TASK의 점검 항목에 추가 (`docker info` OSType = linux) | `fd`·`e2e` | Handover (TASK-00000014) |
| OQ-TEST-010 | 외부 발송 차단 Flag(CTRL-DATA-010)와 Fake AI 관련 설정 Key 이름(`AI_FAKE_LATENCY_MS`) | test-environment.md 2.2절 이름을 가정. 공통 기능 10-01이 확정하면 이 문서를 고친다 | env Key | Handover (10-01) |
| OQ-TEST-011 | TEST-SEC-061 "삭제 후 Account ID 검색 0건"의 제외 대상에 미완료 Cleanup Task(OQ-DB-011) 포함 여부 | 포함해 설계 (Deletion Record·Audit·미완료 Cleanup Task 제외) | SEC-INT-09 판정 | Assumed (보안 문서 갱신은 OQ-DB-011) |
| OQ-TEST-012 | Pub의 TLS·외부 경로 확인 | Suite로 실행하지 않고 verification.md V-09를 사용자가 수동 (TEST.md 9절) | TEST-SEC-036 Pub 부분 | Closed |
| OQ-TEST-013 | 성능 측정의 신뢰도 (개발 PC sandbox ≠ Host 사양) | sandbox 결과는 참고 판정, Test Host 측정은 조회·저장 Profile만 선택 실행 (AI 비용 제외) | NFR-PERF-001·002 | Assumed |
| OQ-TEST-014 | Stage 부하 시 AI 호출 | `stage_load` Profile 기본 `AI_PROVIDER=fake` 전제 (stability-test.md). 실제 호출 비율은 사용자가 정한다 | 비용 | Closed |
| OQ-TEST-015 | `full` 목표 시간 30분이 개발 PC에서 지켜지는지 | 넘으면 e2e를 병렬 Compose Project로 나누거나 E2E 범위를 하위 계층으로 옮긴다 | Release 시간 | Assumed |
