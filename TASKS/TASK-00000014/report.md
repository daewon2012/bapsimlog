# 개발 환경 설계 완료 (TASK-00000014)

- 작성 : 2026-12-12 / 지침서 : `.ai/templates/templates/app/docs/dev-setup.md` / 결과 위치 : `docs/dev-env/`
- 계획만 수행했다. 현재 PC 점검 명령 실행, Software 설치, 시스템·환경 변수 변경은 하지 않았다 (dev-setup.md 11.1절 — 점검은 TASK-01010101). `*.local`, `Tools/setup-ssh/.env`, Key 파일은 열지 않았다.
- 버전 확인을 위해 공개 웹 페이지(GitHub Release, PyPI, PowerShell Gallery, Docker Desktop Release Notes, Flutter Source, Apple Developer)만 조회했다. 프로젝트 정보는 외부에 보내지 않았다.
- 이 보고서는 작업 Agent가 반환한 내용을 상위 작업자가 저장한 것이다 (Agent의 파일 쓰기가 막힘).

## 결과 요약
| 항목 | 결과 |
|---|---|
| 문서 | `docs/dev-env/` 13개 : README, environment-matrix, os-and-hardware, toolchain, local-services, platform-sdks, deploy-tools, configuration, editor-and-vcs, check-plan, verification, setup-tasks, open-questions |
| 확정 버전 (tooling.md TBD(01)) | pytest-timeout 2.4.0 (2.5.0 철회), ShellCheck 0.12.0, PSScriptAnalyzer 1.25.0, Trivy 0.77.0, pip-audit 2.10.1, osv-scanner 2.7.1, Secret Scanner = gitleaks 8.30.1 |
| 그 밖의 개발 PC 도구 | Git for Windows 2.56.1, PowerShell 7.6.11 LTS, uv 0.13.14 + Python 3.14.11, Docker Engine 29.x / Compose 5.x(≥ 5.5.1), JDK 17, Flutter 3.32.0, age 1.4.0 |
| Android | compile/target 36, minSdk 21 기준(Plugin 요구 시 상향, OQ-DEVENV-002), AGP 8.9.1 / Gradle 8.12 / Kotlin 2.1.0, platforms 36·build-tools 36.0.0, Emulator API 36·30 (x86_64), WHPX 가속(사용자 승인) |
| iOS (사용자 Mac) | macOS ≥ 15.6, Xcode 26.x (App Store 2026-04-28 iOS 26 SDK 의무), Flutter 3.32.0, CocoaPods 1.16.2 — Flutter 3.32.0 + Xcode 26 호환 미확인 (Q-100) |
| Local Server | dev = Compose Project `bapsimlog-dev`(Postgres 18.7 :15432, Mailpit :11025/:18025, `services.ps1 up/down/reset/status/seed`), sandbox·testcontainers와 분리. env.sandbox에 `DEV_*` Key 3개 추가 제안 |
| 점검 계획 | C-01 ~ C-40 (읽기 전용 명령, 판정 기준, 조치 TASK), 결과 형식 `TASKS/TASK-01010101/current-state.md` |
| TASK 후보 | 19개 : 01010101 점검 → 0102xxxx 기본 도구 → 0103xxxx Repository·Lock → 01040101 env 검사 → 0105xxxx 테스트·보안 도구 → 0501xxxx Docker·Local Server → 0502xxxx Android·Emulator → 0503xxxx 배포 도구·SSH(사용자) → 05040101 Mac(사용자) → 05050101 외부 Console(사용자) → 01090101 완료 검증 |
| 검증 | V-DEV-01 ~ 53, 통합 Script `Tools/dev-env/check-dev-env.ps1`, 판정 4단계(개발 시작 / Android / 배포 / iOS) |
| 다른 문서 수정 | `docs/test/tooling.md` 1.1·1.3절 TBD(01) → 확정 버전 |

## TASK-00000015 입력
- 개발 환경 TASK : `docs/dev-env/setup-tasks.md` 1절 후보(ID·선행·수행 주체·V-DEV 완료 기준), 2절 선행 Diagram, 3절 다른 Major와의 의존, 4절 사용자 체크리스트
- 첫 TASK는 TASK-01010101 (check-plan.md), 완료 조건에 verification.md V-DEV ID
- Category 제안 : `## 개발환경 (01)`, `## 외부 툴 설정 (05)`

## Assumptions
- Q-100 ① Flutter 3.32.0 유지, Mac에서 먼저 시험 / Q-101 ① 사용자 단위 설치는 Agent, 관리자 작업은 사용자
- 개발 PC는 x86_64 (arm64면 대체 절차, OQ-DEVENV-006)
- 이미 설치된 Docker Engine 29.x는 갱신하지 않는다 (OQ-DEVENV-001 : 문서 기록 버전 차이는 점검 후 갱신)
- dev Local Server 비밀번호는 Script가 만드는 Git 제외 파일 `src/.dev/dev.secrets.env` (OQ-DEVENV-005)
- 출시 2주 이내 검사 도구(Trivy 0.77.0, ShellCheck 0.12.0)를 채택, 문제 시 직전 Minor (OQ-DEVENV-007)

## Open Questions
- 사용자 : Q-100, Q-101 — open-request.md
- 다른 TASK : OQ-DEVENV-001 ~ 007, OQ-SECARCH-004·OQ-DEPLOY-003 해소 제안 (도구 확정) — docs/dev-env/open-questions.md

## 완료 조건 확인
| 조건 | 결과 |
|---|---|
| docs/dev-env/에 관련 문서 생성 | 통과 (dev-setup.md 4절 Deliverables 13/13) |
| check-plan.md, setup-tasks.md, verification.md 작성 | 통과 |
| dev-setup.md 15절 Checklist | 통과 — 버전·근거·확인 명령(8절 형식), 환경 비교·불일치 대응, Port·Data·초기화·dev/sandbox 분리, OS 간 차이, Key 목록·형상 관리, 점검 계획·결과 형식, 후보 순서·선행·완료 기준, 검증 기준, Open Questions |
| 표 열 수 검사 | 13개 문서 열 수 불일치 0 |
| 민감정보 | 사용자 이름 경로·IP·계정·Secret 없음 (검색 확인) |

## 하지 않은 것
- 현재 PC 점검 실행 (TASK-01010101에서 수행 — 이전 TASK 기록값만 check-plan.md 2.1절에 참고로 인용)
- 설치·설정·Lock 파일 생성, `Tools/dev-env/*.ps1` 작성 (해당 후보 TASK)
- technology-stack.md의 개발 PC Docker 버전 갱신 (점검 후 05010101)
