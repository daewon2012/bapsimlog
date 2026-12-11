# 테스트 설계 완료 (TASK-00000013)
- 작성 : 2026-12-12 / 지침서 : `.ai/templates/templates/app/TEST.md` 2.1절 / 결과 위치 : `docs/test/`
- 테스트 코드·Runner·Reporter는 작성하지 않음 (테스트 기반 구축·개발 TASK). 실제 Host 실행 없음. `*.local` 미열람, Secret·Host 주소 미기록.
- 이 보고서와 `docs/test/reporter.md`는 작업 Agent가 반환한 내용을 상위 작업자가 저장한 것이다 (Agent의 파일 쓰기가 막힘).

## 결과 요약
| 항목 | 결과 |
|---|---|
| 설계 문서 | `docs/test/` 9개 : README, test-strategy, tooling, suites, test-environment, platform-hardware, reporter, security-tests, open-questions |
| 도구 | backend pytest 9.2.0 + pytest-asyncio 1.5.0 + pytest-cov 7.1.0 + testcontainers 4.15.0(`postgres:18.7-trixie`) + httpx MockTransport / mobile flutter_test·integration_test·mocktail 1.0.5 / 추가 후보 pytest-timeout, ShellCheck, PSScriptAnalyzer, Trivy, pip-audit, osv-scanner, Secret Scanner (버전은 TASK-00000014) |
| Suite | 계층 `ebr`·`abr`·`ia`·`fd` / 전체 `smoke`(1분)·`regression`(5분, 기본 : static + ebr + abr + ia + bug + ops)·`integration`·`e2e`·`full`(Release Gate) / 보조 `security`·`device`·`perf`·`hardware` / env.test `deployed`·`ai-live`. 명령 `pwsh src/tests/suites/run.ps1 <suite>`·`bash run.sh <suite>`, env.stage·env.pub·*.local은 종료 코드 5로 거부 |
| 환경 | env.sandbox : 자동 Suite 전부, AI = 런타임 Fake Gateway(`AI_PROVIDER=fake`, 결정적 규칙), SNS = fake-sns, Mail = Mailpit, sandbox Secret은 Runner가 실행마다 무작위 생성 / env.test : Test Host 설치본 대상 `deployed`(deploy-smoke S-01 ~ 06 + 배포 후 보안 점검 + remote_ok E2E), `ai-live` |
| 실제 AI | 자동 Suite 호출 0. Test Host에서만 : 매 배포 Smoke S-03 1회 + `ai-live`(AI_PROVIDER·AI_MODEL·SDK·Prompt/Schema 변경, 첫 Pub 릴리즈 전, 최대 20회) |
| Reporter | pytest Plugin + Flutter `--machine` 변환 + 단계 결과 → 공통 JSONL → 집계 (계층·Domain·실패·느린 10개·Coverage·Must AC 연결률·CTRL 연결·Baseline 비교), Console + `src/tests/reports/{시각}-{suite}.md/.json`, 실패 시 종료 코드 1 |
| 보안 | CTRL 115/115 연결(자동 105, sandbox 자동 94, 기능 TASK 소유 73), TEST-SEC 70/70, AS-FEAT-021 검증 9개(SEC-UNLINK-01 ~ 09), 통합 보안 TASK 후보 SEC-INT-01 ~ 09 |
| Platform | Windows : backend·Android Emulator(API 36·30) / 사용자 Mac : iOS Build·Simulator·기기(WA-65) / 확인표 HW-AND-01 ~ 12, HW-IOS-01 ~ 12, HW-WEB-01 ~ 03, TASK 후보 PLT-01 ~ 05 |
| 추적 | Use Case 19/19, Scenario 88/88, FR 68/68, NFR 93/93, Platform-Specific FD 14/14 |
| 기타 | GLOSSARY.md에 "Release Gate", "런타임 Fake AI Gateway" 추가 |

## TASK-00000015 입력
- 테스트 기반 구축 : 82-01-01 Runner·Suite·Reporter(완료 조건 test:smoke + Reporter 출력 + src/tests/README.md), 82-01-02 공통 Fake·Fixture, 82-01-03 static·ops 단계, 82-01-04 sandbox E2E 기반(compose.sandbox.yaml, fake-sns, Release Gate `full` 변경) — test-strategy.md 9.1
- E2E : 82-02-01 인증, 02 Account, 03 식사 기록, 04 현황, 05 공통, 06 App E2E — test-strategy.md 9.2
- Platform : PLT-01 ~ 05 — platform-hardware.md 5절 / 통합 보안 : SEC-INT-01 ~ 09 — security-tests.md 6절
- 성능 82-05-01, Stage 부하 Script 82-05-02, 배포 후 확인 Script 82-06-01(첫 배포 TASK보다 먼저)

## Assumptions
- Release Gate는 `full` (build-package.ps1 호출 변경은 82-01-04, OQ-TEST-001)
- mobile 공통 Fake는 상대 경로 Barrel로 가져온다 (OQ-TEST-003)
- Test Host Test 계정 Key `TEST_ACCOUNT_*` 추가 (OQ-TEST-004), `UNLINK_VALUE_ENCRYPTION_KEY` 등록은 21-11 TASK (OQ-TEST-006)
- 성능 판정은 sandbox 참고 판정 (OQ-TEST-013), Q-90 ①, Q-91 ①, Q-92 기록만

## Open Questions
- 사용자 : Q-90(App Links·Universal Links 실제 확인 위치), Q-91(실제 기기 보유), Q-92(참조 음식 사진·정확도 기준) — open-request.md
- 다른 TASK : OQ-TEST-001, 002, 004, 006, 009, 010 (Handover)

## 완료 조건 확인
| 조건 | 결과 |
|---|---|
| docs/test/에 TEST.md 2.1절 테스트 설계 문서 생성 | 통과 (9/9, reporter.md는 상위 작업자 저장) |
| 표 열 수·문서 링크 확인 | 통과 (reporter.md 저장 후 깨진 링크 0) |
| 민감정보 미포함 (IP·계정·Secret) | 통과 |
