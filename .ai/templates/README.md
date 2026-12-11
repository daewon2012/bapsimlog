# AI 프로젝트 템플릿

AI Agent(Claude, Gemini, Codex 등)로 프로젝트를 수행하기 위한 작업 지침서 템플릿 모음이다.
초기화 스크립트가 이 저장소를 **Sparse checkout**으로 받아, 선택한 템플릿만 프로젝트의 `.ai/templates/` 에 복사한다. (Git Submodule을 사용하지 않는다)

> 처음 사용한다면 [GUIDE.md](GUIDE.md)를 먼저 읽는다. 템플릿 저장소 등록 → 새 프로젝트 만들기 → 프로젝트 저장소 등록 순서로 설명한다.

## 구성

| 경로 | 내용 |
|---|---|
| `common/` | 모든 템플릿에 공통으로 적용하는 규칙 (AI가 `.ai/templates/common/`에서 읽음) |
| `templates/<이름>/` | 프로젝트 종류별 템플릿 (`app`, `factory_automation`, `game`, `install`, `online_service`). **`AGENTS.md`가 있는 폴더만 템플릿**으로 목록에 나온다. |
| `templates/Tools/`, `templates/src/` | 모든 프로젝트 공통 폴더 (`AGENTS.md` 없음). 프로젝트 루트(프룩)의 같은 이름 폴더로 복사한다. (예: `Tools/setup-ssh/`, `src/config/ssh_config`) |
| `init-project.ps1` | 프로젝트 초기화·갱신(`-Update`) 스크립트 |
| `install-command.ps1` | `init-project.ps1` 을 어느 폴더에서나 `New-AIProject`(별칭 `ai-init`)로 쓰도록 PowerShell 프로필과 사용자 PATH에 영구 등록 (`-Uninstall`: 해제) |
| `upload-projects.ps1` | 개발 프로젝트에서 바뀐 템플릿 파일을 이 저장소로 가져온다 (`-Info`: 확인만) |
| `update-projects.ps1` | 템플릿을 여러 프로젝트에 한 번에 반영한다 (`-List`: 버전 현황, `-Version`: 태그 지정) |
| `GUIDE.md` | 템플릿 저장소 등록 → 프로젝트 생성·등록 → 템플릿 수정·배포까지의 작업 순서 |
| `CHANGELOG.md` | 배포 버전(태그)과 변경 내용 |

## 프로젝트 초기화

```powershell
# 0) PC마다 처음 한 번: 어느 폴더에서나 쓸 수 있게 명령 등록 (New-AIProject, 별칭 ai-init. PowerShell 프로필 + 사용자 PATH)
.\install-command.ps1            # 해제: .\install-command.ps1 -Uninstall

# 1) 프로젝트를 만들 상위 폴더에서 실행 → 이름 입력 → templates/ 폴더 메뉴에서 선택 → <현재 위치>\<이름> 생성
cd D:\Projects
New-AIProject
New-AIProject -Template app      # 템플릿 지정 (이름은 항상 입력받는다)

# 2) 초기화한 프로젝트에서 템플릿 최신화 (+ AGENTS/CLAUDE/GEMINI.md 갱신)
.\.ai\templates\init-project.ps1 -Update -UpdateEntryFiles
```

동작 순서:
0. 프로젝트 이름을 입력받아 `<현재 위치>\<이름>` 폴더를 만든다. `-Template` 이 없으면 로컬 `templates/` 아래 `AGENTS.md`가 있는 폴더 목록을 메뉴로 보여 주고 고르게 한다. 템플릿 저장소는 스크립트가 있는 저장소의 `origin` URL(없으면 그 폴더)을 쓴다.
1. 임시 폴더에 `git clone --sparse --filter=blob:none --depth 1` 로 받는다. (루트 파일만 Checkout, 파일 내용은 필요한 것만 받음)
2. Checkout 없이 `git ls-tree` 로 `templates/` 아래 폴더를 읽는다. `AGENTS.md`가 있는 폴더는 템플릿, 없는 폴더는 공통 폴더로 나눈다. → `AGENTS.md`가 있는 폴더를 추가하면 자동으로 템플릿 목록에 나오고, 없는 폴더를 추가하면 모든 프로젝트에 복사된다.
3. 받은 저장소에 선택한 템플릿이 있는지 확인한다. (로컬에만 있고 Push하지 않은 템플릿이면 오류)
4. `git sparse-checkout set --cone common templates/<공통 폴더>... templates/<선택>` 으로 선택한 템플릿과 공통 폴더만 받는다.
5. `.git` 과 Secret·생성물(`.env`, `*.bak`, `__pycache__`)을 제외하고 `.ai/templates/` 로 복사한 뒤 임시 폴더를 지운다. 받아 온 저장소·Branch·템플릿·Commit은 `.ai/templates/.source.json` 에 기록한다.
6. 템플릿 파일(`AGENTS.md`, `TASKS.md`, `PLAN/`, `src/` 등)을 프로젝트 루트로 복사하고, 이어서 공통 폴더(`templates/Tools/` → `Tools/`, `templates/src/` → `src/`)를 복사한다. 같은 경로의 파일이 둘 다 있으면 **템플릿 파일이 우선**한다.

`.ai/templates/` 는 일반 파일로 프로젝트에 Commit 한다. 다른 PC에서는 프로젝트를 Clone만 하면 된다.

Windows PowerShell 5.1과 PowerShell 7(Windows/Linux/macOS) 모두에서 동작한다.

| 옵션 | 설명 |
|---|---|
| `-Template` | 사용할 템플릿 이름. 생략하면 `.source.json` 값, 없으면 `templates/` 폴더 메뉴에서 선택 |
| `-ProjectDir` | `-Update` 전용. 갱신할 프로젝트 루트 (기본: 현재 폴더, `.ai/templates/` 안에서 실행하면 그 프로젝트). 새 프로젝트는 항상 `<현재 위치>\<입력한 이름>` 에 만든다 |
| `-Branch` | 템플릿 저장소 Branch (기본: `.source.json` 값, 없으면 기본 Branch) |
| `-Update` | `.ai/templates/` 를 최신 내용으로 교체하고, 공통 폴더 `Tools/` 를 갱신한다(프로젝트가 고친 파일은 3-way 병합, 충돌하면 유지). `-Template` 과 함께 쓰면 다른 템플릿으로 바꾼다. 그 밖의 프로젝트 파일은 건드리지 않는다. |
| `-UpdateEntryFiles` | `AGENTS.md`, `CLAUDE.md`, `GEMINI.md`만 템플릿 기준으로 다시 복사한다 |

실행 결과:

```text
<project>/
├── src/            ← 소스 코드 (템플릿 src/ 골격 + templates/src/ 공통 파일 복사)
├── TASKS/          ← TASK 수행 결과
├── docs/           ← 프로젝트 산출 문서
├── PLAN/           ← 요구사항·Resource 입력 (복사)
├── Tools/          ← 개발 PC 도구 (templates/Tools/에서 복사, .env 제외)
├── TASKS.md        ← 프로젝트 작업 목록 (복사)
├── GLOSSARY.md     ← (복사)
├── PROJECT.md      ← 프로젝트 정보·경로 규칙 (생성)
├── AGENTS.md       ← AI 진입점 (복사)
├── CLAUDE.md
├── GEMINI.md
└── .ai/templates/  ← 이 저장소의 복사본 (읽기 전용, .git 없음)
    ├── README.md, init-project.ps1, .source.json
    ├── common/
    └── templates/
        ├── Tools/, src/            ← 공통 폴더
        └── <선택한 Template>/      ← 선택한 템플릿만 있다
```

- 이미 있는 파일은 덮어쓰지 않는다. 몇 번을 다시 실행해도 프로젝트 데이터(`TASKS.md`, `PLAN/`, `GLOSSARY.md`, `src/`, `docs/`, `TASKS/`, `PROJECT.md`)는 바뀌지 않는다.
- `-Update` 후에는 `git diff .ai/templates` 로 템플릿 변경 내용을 확인할 수 있다.
- Commit은 하지 않는다. `git status`로 확인한 뒤 직접 Commit 한다.

## 경로 규칙 (템플릿 작성 시)

템플릿 문서는 프로젝트 루트에서 읽힌다는 전제로 작성한다.

- `{TEMPLATE}` = `.ai/templates/templates/<선택한 Template>`
- **지침서**(템플릿에 남는 읽기 전용 파일)는 `{TEMPLATE}/docs/dev.md`, `{TEMPLATE}/TEST.md`처럼 `{TEMPLATE}/`를 붙여 쓴다. (game 템플릿은 `{TEMPLATE}/SOP/`)
- 그 밖의 모든 경로는 **프로젝트 루트 기준**이다.
  - 코드 → `src/`, 프로젝트 문서 → `docs/`, TASK 수행 결과 → `TASKS/{TASK 이름}/`, 작업 목록 → `TASKS.md`
- 루트로 복사되는 Markdown(`AGENTS.md`, `TASKS.md`, `PLAN/`, `Tools/`, `src/` 등)의 `{TEMPLATE}` 는 초기화 스크립트가 실제 경로로 바꾼다. (정의 줄은 유지)
- 템플릿에 남는 지침서 안의 `{TEMPLATE}` 는 그대로 두며, 루트 `AGENTS.md`의 정의로 해석한다.
