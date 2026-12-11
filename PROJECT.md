# SnapCalorie

## 프로젝트 정보
| 항목 | 값 |
|---|---|
| 프로젝트 이름 | SnapCalorie |
| 사용 템플릿 | `app` |
| 템플릿 위치 (`{TEMPLATE}`) | `.ai/templates/templates/app` |
| 템플릿 저장소 | `git@ssh.bitbucket.org:gpjigi/template.git` |
| 초기화 시점 템플릿 Commit | `d7e6c1b` |
| 초기화 일자 | 2026-12-10 |

## 프로젝트 개요
- (프로젝트 목적, 범위를 작성한다. 상세 요구사항은 `PLAN/Require.md`에 작성한다.)

## 폴더 구조와 경로 규칙
문서에 적힌 경로는 `{TEMPLATE}/`로 시작하는 경우만 템플릿 폴더(`.ai/templates/templates/app`) 기준이고, 그 밖의 모든 경로는 프로젝트 루트 기준이다.

| 위치 | 용도 | 비고 |
|---|---|---|
| `AGENTS.md` | AI 진입점 (CLAUDE.md, GEMINI.md는 AGENTS.md를 참조) | 템플릿에서 복사 |
| `TASKS.md` | 프로젝트 작업 목록. 프로젝트 수행 시 이 파일만 사용한다. | 템플릿에서 복사 |
| `TASKS/{TASK 이름}/` | TASK 수행 결과 (계획, report.md, open-request.md, 기타 파일) | |
| `docs/` | 프로젝트에서 생성하는 모든 문서 | |
| `src/` | 소스 코드, 테스트(`src/tests/`), 설정·env 파일 | 초기 골격은 템플릿에서 복사 |
| `PLAN/` | 요구사항·Resource 입력, `PLAN/reference/` 정리 결과 | 템플릿에서 복사 |
| `GLOSSARY.md` | 프로젝트 용어집 | 템플릿에서 복사 |
| `Tools/` | 개발 PC 설정 도구 (`.env`는 복사하지 않음) | 공통 폴더(`templates/Tools`)에서 복사 |
| `.ai/templates/templates/app/docs/`, `.ai/templates/templates/app/TEST.md` | 작업 지침서 | 템플릿 복사본, 읽기 전용 |
| `.ai/templates/common/` | 공통 규칙 | 템플릿 복사본, 읽기 전용 |
| `.ai/templates/.source.json` | 받아 온 템플릿 저장소·Branch·Commit 기록 | 스크립트가 관리 |

## 템플릿 갱신
`.ai/templates/`는 Submodule이 아니라 선택한 템플릿만 들어 있는 복사본이며, 프로젝트 저장소에 일반 파일로 Commit 한다.
```powershell
.\.ai\templates\init-project.ps1 -Update                     # 템플릿 최신화 (.ai/templates/ 만 교체)
.\.ai\templates\init-project.ps1 -Update -UpdateEntryFiles   # + AGENTS/CLAUDE/GEMINI.md 갱신
```
- 변경 내용은 `git diff .ai/templates`로 확인한 뒤 Commit 한다.