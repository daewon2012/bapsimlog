# 템플릿 저장소 등록부터 프로젝트 저장소 등록까지

이 문서는 다음 세 단계를 순서대로 설명한다.

1. **템플릿 저장소 등록**: 이 폴더(`Template2/`)를 Git 서버에 올린다. 처음 한 번만 한다.
2. **새 프로젝트 만들기**: 템플릿 저장소에서 템플릿 하나를 골라 프로젝트를 초기화한다. 프로젝트마다 한다.
3. **프로젝트 저장소 등록**: 초기화한 프로젝트를 Git 서버의 프로젝트 저장소에 올린다. 프로젝트마다 한다.

```text
 Git 서버
 ├── ai-templates.git   ← 1. 템플릿 원본만 (common/, templates/, init-project.ps1)
 └── my-project.git     ← 3. 프로젝트 전체 (프로젝트 파일 + .ai/templates/ 복사본)
          ▲
          │ 2. init-project.ps1 이 템플릿 저장소에서 선택한 템플릿만 받아 복사
```

- 두 저장소는 Git 이력을 공유하지 않는다. 프로젝트 저장소의 remote는 `origin` 하나만 둔다.
- 템플릿을 프로젝트로 옮기는 일은 `init-project.ps1`만 한다. 처음 만들 때와 `-Update`로 갱신할 때다.
- 운영 중 템플릿 수정·배포는 4절을 따른다. 프로젝트의 변경은 `upload-projects.ps1`로 템플릿에 가져오고, 여러 프로젝트에는 `update-projects.ps1`로 배포한다.
- 이 문서의 명령은 PowerShell 기준이다. 저장소 이름 `ai-templates`, `my-project`와 URL은 예시이므로 실제 값으로 바꾼다.

---

## 0. 사전 준비

| 항목 | 조건 | 확인 방법 |
|---|---|---|
| Git | 2.28 이상 (`clone --sparse`, `init -b` 사용) | `git --version` |
| PowerShell | Windows PowerShell 5.1 또는 PowerShell 7 | `$PSVersionTable.PSVersion` |
| Git 서버 계정 | 저장소를 만들 수 있는 권한 | 웹 화면 로그인 |
| 인증 수단 | HTTPS면 Access Token, SSH면 서버에 등록한 공개키 | `git ls-remote <URL>`이 오류 없이 끝나면 된다 |

Git 사용자 정보가 없으면 먼저 설정한다.

```powershell
git config --global user.name  "<이름>"
git config --global user.email "<메일 주소>"
```

---

## 1. 템플릿 저장소 등록 (처음 한 번)

### 1-1. Git 서버에 빈 저장소 만들기

1. Git 서버 웹 화면(GitHub, GitLab, Gitea 등)에서 새 저장소를 만든다. 예: `ai-templates`
2. **Private**으로 만든다. 내부 개발 지침이 들어 있다.
3. **README, .gitignore, License를 추가하지 않는다.** 빈 저장소여야 첫 Push가 충돌 없이 끝난다.
4. 기본 브랜치 이름을 정하는 항목이 있으면 `main`으로 둔다. 이 문서는 `main`을 기준으로 한다.
5. 저장소 URL을 복사해 둔다.
   - HTTPS 예: `https://git.example.com/team/ai-templates.git`
   - SSH 예: `git@git.example.com:team/ai-templates.git`

### 1-2. 올리기 전 점검

Secret이나 실제 서버 정보가 들어가면 이력에 남아서 지우기 어렵다. Commit 전에 반드시 확인한다.

```powershell
cd D:\Projects\Gpjigi\AI\Template2

# 결과가 없어야 한다: Secret, 백업, 생성물 ("OK"가 나오면 통과, 찾은 항목이 있으면 목록을 보여 준다)
.\templates\Tools\check-secrets.ps1
```

`check-secrets.ps1`은 아래 두 명령을 실행한다. 스크립트 없이 직접 실행해도 된다.

```powershell
Get-ChildItem -Recurse -Force -Include .env,*.bak,*.pyc,*.key | Select-Object FullName
Get-ChildItem -Recurse -Force -Directory -Filter __pycache__ | Select-Object FullName
```

- 템플릿 파일에는 예시 값만 둔다. 실제 서버 주소, 계정, 비밀번호는 각 프로젝트의 `PLAN/`과 `src/env.*`에만 적는다.
- `templates/` 아래에 폴더를 만들 때는 다음 규칙을 따른다.
  - `AGENTS.md`가 있는 폴더는 **템플릿**이다. 프로젝트를 만들 때 목록에 나온다.
  - `AGENTS.md`가 없는 폴더(`Tools/`, `src/`)는 **공통 폴더**다. 모든 프로젝트의 루트로 복사된다.

### 1-3. 로컬 저장소 만들고 Push

```powershell
cd D:\Projects\Gpjigi\AI\Template2
git init -b main

git add -A
git status                                                       # 올라갈 파일 목록 확인
git ls-files | Select-String '(^|/)\.env$|\.bak$|__pycache__|\.key$'   # 결과가 없어야 한다

git commit -m "AI 프로젝트 템플릿 초기 등록"

git remote add origin <템플릿 저장소 URL>
git push -u origin main

git tag v1.0                      # 첫 배포 버전 (CHANGELOG.md 의 v1.0)
git push origin v1.0
```

- `git add` 때 나오는 `LF will be replaced by CRLF` 같은 경고는 `.gitattributes`가 줄바꿈을 맞추면서 나오는 정상 메시지다.
- 상위 폴더(`D:/Projects/Gpjigi/AI`)도 Git 저장소다. 그래서 상위 저장소의 `.gitignore`에 `Template2/`를 넣어 두었다. 상위 저장소에서 `git add`를 해도 이 폴더는 들어가지 않는다.
- 빈 폴더는 Git에 올라가지 않는다. 지금 비어 있는 `common/`은 파일을 넣은 뒤에 저장소에 나타난다.

### 1-4. 확인

```powershell
git ls-remote origin                     # main 브랜치가 보이면 된다
git ls-tree -d --name-only HEAD templates/
```

웹 화면에서도 `templates/`에 템플릿 폴더와 `Tools/`, `src/`가 보이는지 확인한다.

---

## 2. 새 프로젝트 만들기 (프로젝트마다)

### 2-1. 명령 등록 (PC마다 처음 한 번)

템플릿 저장소 Clone에서 `install-command.ps1`을 실행하면 어느 폴더에서나 `New-AIProject`(별칭 `ai-init`)로 프로젝트를 만들 수 있다.

```powershell
cd D:\Projects\Gpjigi\AI\Template2
.\install-command.ps1            # PowerShell 프로필 + 사용자 PATH에 등록. 지금 창에서도 바로 쓸 수 있다
```

- 프로필(`Documents\PowerShell\profile.ps1`, `Documents\WindowsPowerShell\profile.ps1`)에 `# >>> ai-templates >>>` 블록을 추가한다. 다시 실행하면 블록을 새로 고친다. (템플릿 저장소 폴더를 옮겼으면 다시 실행한다)
- `%LOCALAPPDATA%\ai-templates\bin`에 `New-AIProject.cmd`, `ai-init.cmd`를 만들고 그 폴더를 **사용자 PATH**(레지스트리)에 등록한다. 창을 닫거나 재부팅해도 유지되고, cmd·`-NoProfile` 창에서도 쓸 수 있다. (PowerShell 7이 있으면 `pwsh`, 없으면 `powershell`로 실행한다)
  - Git Bash에서는 확장자까지 `ai-init.cmd`로 입력한다.
  - 등록 전에 이미 열려 있던 터미널(VS Code 포함)은 새로 열어야 PATH가 반영된다.
- 지우려면 `.\install-command.ps1 -Uninstall`. (프로필 블록, 사용자 PATH 항목, `bin` 폴더를 모두 지운다)
- 실행 정책이 `Restricted`면 프로필이 실행되지 않는다. `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned`를 한 번 실행한다.
- 템플릿 저장소를 로컬에 둔 적이 없는 PC에서는 먼저 아무 폴더에나 Clone하고 그 안에서 등록한다.
  ```powershell
  git clone <템플릿 저장소 URL> D:\Tools\ai-templates
  D:\Tools\ai-templates\install-command.ps1
  ```

### 2-2. 프로젝트 만들기

프로젝트를 만들 **상위 폴더**로 이동해 실행한다. 이름을 입력받아 `<현재 위치>\<이름>` 폴더를 만들고, `templates/` 폴더 목록 메뉴에서 템플릿을 고른다.

```powershell
cd D:\Projects
New-AIProject                    # 이름 입력 → 템플릿 메뉴에서 선택 → D:\Projects\<이름> 생성
New-AIProject -Template app      # 템플릿 지정 (이름은 항상 입력받는다)
```

- 등록하지 않았다면 `pwsh D:\Projects\Gpjigi\AI\Template2\init-project.ps1`로 실행해도 같다. (PowerShell 7이 없으면 `powershell -ExecutionPolicy Bypass -File ...`)
- 이름은 항상 입력받는다. 입력한 이름은 폴더 이름과 `PROJECT.md`의 프로젝트 이름으로 쓴다.
- 같은 이름의 폴더가 이미 있으면 그 폴더를 쓰고, 기존 파일은 덮어쓰지 않는다. 그 폴더가 자체 Git 저장소가 아니면 `git init`을 실행한다. (상위 폴더가 Git 저장소여도 새 저장소를 만든다)
- 템플릿 메뉴는 로컬 템플릿 저장소의 `templates/` 아래에서 `AGENTS.md`가 있는 폴더 목록이다.
- 템플릿 저장소는 스크립트가 있는 저장소의 `origin` URL을 쓴다. (`origin`이 없으면 그 폴더) 파일은 **Git 서버**에서 받으므로 **아직 Push하지 않은 변경은 반영되지 않는다.** 템플릿을 고쳤다면 먼저 Push한다.

실행 화면 예:

```text
==> 새 프로젝트 (위치: D:\Projects)
    프로젝트 이름: my-project
==> 템플릿 선택
     1) app
     2) factory_automation
     3) game
     4) install
     5) online_service
    번호 또는 이름 (1-5): 1
==> 프로젝트 루트: D:\Projects\my-project
    Git 저장소가 아니므로 git init을 실행한다.
==> 템플릿 저장소 받기 (Sparse): https://git.example.com/team/ai-templates.git
==> Sparse checkout: common/, templates/Tools/, templates/src/, templates/app/
==> .ai/templates 에 복사 (.git 제외)
...
==> 완료
```

### 2-3. 결과 확인

```text
my-project/
├── AGENTS.md, CLAUDE.md, GEMINI.md   ← AI 진입점
├── PROJECT.md                        ← 프로젝트 정보·경로 규칙 (생성)
├── TASKS.md, GLOSSARY.md
├── PLAN/            ← 요구사항·Resource 입력
├── docs/            ← 프로젝트 산출 문서
├── TASKS/           ← TASK 수행 결과
├── src/             ← 소스 코드 (템플릿 골격 + 공통 src/config/ssh_config)
├── Tools/setup-ssh/ ← 공통 도구
├── .gitignore       ← Secret·SSH 키 제외 규칙이 추가됨
└── .ai/templates/   ← 선택한 템플릿의 읽기 전용 복사본 (.source.json에 출처 기록)
```

```powershell
Get-Content .ai\templates\.source.json   # repo가 Git 서버 URL인지 확인
```

### 2-4. 프로젝트 정보 작성

1. `PROJECT.md`의 **프로젝트 개요**를 작성한다.
2. `PLAN/Require.md`에 요구사항, `PLAN/Resource.md`에 개발·테스트·운영 환경 정보를 작성한다.
3. SSH 도구를 쓸 경우 `Tools/setup-ssh/env.example`을 `Tools/setup-ssh/.env`로 복사해서 수정한다. 이 파일은 Commit하지 않는다. `.gitignore`가 이미 제외하고 있다.

`.ai/templates/` 아래 파일은 고치지 않는다. 템플릿 변경이 필요하면 템플릿 저장소에서 고치고 Push한 뒤 4절의 방법으로 받는다.

---

## 3. 프로젝트 저장소 등록 (프로젝트마다)

### 3-1. Git 서버에 빈 저장소 만들기

1-1과 같은 방법으로 만든다. 예: `my-project`. 역시 README 등은 추가하지 않는다.

### 3-2. Commit하고 Push

```powershell
cd D:\Projects\my-project

.\Tools\check-secrets.ps1                  # 나온 파일은 모두 아래처럼 Commit에서 제외되는지 확인한다
git check-ignore -v Tools/setup-ssh/.env   # .gitignore 규칙이 출력되면 제외된 것이다
git add -A
git status                                 # .ai/templates/ 가 포함되어야 한다
git ls-files | Select-String '(^|/)\.env$|\.local$|\.key$'   # 결과가 없어야 한다

git commit -m "프로젝트 초기화 (템플릿: app)"
git branch -M main                         # 기본 브랜치 이름을 main으로 맞춘다
git remote add origin <프로젝트 저장소 URL>
git push -u origin main
```

- `.ai/templates/`는 Submodule이 아닌 **일반 파일**로 Commit한다. 그래서 AI Agent가 언제나 지침서를 읽을 수 있다.
- 프로젝트 저장소에는 템플릿 저장소를 remote로 추가하지 않는다.

### 3-3. 다른 PC에서 받기

```powershell
git clone <프로젝트 저장소 URL>
```

이것으로 끝이다. 템플릿 복사본도 함께 받아진다. `Tools/setup-ssh/.env`처럼 Commit하지 않은 Secret 파일은 그 PC에서 다시 만든다.

---

## 4. 이후 운영: 템플릿 수정과 배포

```text
 프로젝트 작업 중 템플릿 개선점 발견
   │  AI는 TASKS/<TASK>/open-request.md 에 기록 (.ai/templates 는 수정하지 않는다)
   │  사람이 프로젝트의 Tools/, AGENTS.md 등을 고쳐서 써 볼 수 있다
   ▼
 4-1  upload-projects.ps1 로 프로젝트의 변경을 템플릿 저장소로 가져오기
      (또는 템플릿 저장소에서 직접 수정)
   ▼
 4-2  CHANGELOG.md 기록 → Commit → 태그(v1.3) → Push
   ▼
 4-3  update-projects.ps1 로 여러 프로젝트에 한 번에 배포
```

템플릿 수정은 항상 **템플릿 저장소 Clone**(`D:\Projects\Gpjigi\AI\Template2`)에서 Commit 한다. `upload-projects.ps1`과 `update-projects.ps1`은 이 Clone의 루트에서 실행한다. 프로젝트의 `.ai/templates/` 안에 있는 복사본으로는 실행되지 않는다.

### 4-1. 프로젝트의 변경을 템플릿으로 가져오기 (`upload-projects.ps1`)

```powershell
cd D:\Projects\Gpjigi\AI\Template2
git pull                                                              # 템플릿 저장소를 최신으로

.\upload-projects.ps1 -ProjectDir D:\Projects\my-project -Info         # 변경된 부분 확인 (파일 목록 + diff)
.\upload-projects.ps1 -ProjectDir D:\Projects\my-project               # 템플릿 저장소로 가져오기
git diff                                                              # 가져온 내용 확인
```

| 옵션 | 설명 |
|---|---|
| `-ProjectDir` | 개발 프로젝트 폴더. 여러 개는 `-ProjectDir D:\a, D:\b` (순서대로 가져온다) |
| `-Info` | 가져오지 않고 변경된 부분(목록과 diff)만 보여 준다 |

**무엇을 비교하나**: 프로젝트가 받아 간 템플릿 Commit(`.ai/templates/.source.json`)을 기준으로 3-way 비교한다. 그래서 프로젝트가 바꾼 부분만 가져온다. 그사이 템플릿 저장소에서 바뀐 내용은 되돌리지 않는다.

| 구분 | 프로젝트 파일 | 템플릿 저장소 파일 |
|---|---|---|
| 템플릿 복사본 | `.ai/templates/**` | 같은 경로 |
| 진입 파일 | `AGENTS.md`, `CLAUDE.md`, `GEMINI.md` | `templates/<템플릿>/<파일>` |
| 공통 폴더 | `Tools/**` (템플릿에 있던 파일) | `templates/Tools/**` |

- **가져오지 않는 것**: `src/`, `PLAN/`, `docs/`, `TASKS/`, `TASKS.md`, `GLOSSARY.md`, `PROJECT.md`(프로젝트 데이터)와 `.env`, `*.local`, `*.key`, `*.bak`, `__pycache__`
  - `src/config/ssh_config`도 가져오지 않는다. 프로젝트 서버 별칭이 들어 있기 때문이다.
- **새로 만든 도구**: `Tools/`에 프로젝트가 새로 만든 파일은 `새 파일`로 목록에만 보여 준다. 필요하면 `templates/Tools/`에 직접 복사한다.
- **{TEMPLATE} 경로**: Markdown에 실제 경로(`.ai/templates/templates/app/...`)로 적힌 부분은 `{TEMPLATE}/...`로 되돌려 가져온다.

| 상태 | 뜻 | 할 일 |
|---|---|---|
| 수정 / 추가 | 그대로 가져왔다 | `git diff`로 확인 |
| 병합 | 양쪽이 서로 다른 곳을 바꿔서 합쳤다 | `git diff`로 확인 |
| 충돌 | 양쪽이 같은 곳을 바꿨다. `<<<<<<<` 표시를 넣어 가져왔다 | 표시를 정리한다 |
| 반영됨 | 템플릿에 이미 같은 내용이 있다 | 없음 |
| 수동 반영 | 자동으로 가져올 수 없다 | `-Info`의 diff를 보고 직접 고친다 |
| 새 파일 | 공통 폴더에 프로젝트가 새로 만든 파일 | 필요하면 직접 복사 |

스크립트는 파일만 쓰고 Commit하지 않는다. 확인 후 4-2로 진행한다.

### 4-2. 기록하고 버전 붙이기

```powershell
cd D:\Projects\Gpjigi\AI\Template2
# CHANGELOG.md 의 [Unreleased] 에 변경 내용을 적는다. (프로젝트에서 가져온 것은 "(from my-project)")
.\templates\Tools\check-secrets.ps1
git add -A
git commit -m "<변경 내용>"
git push

# 배포할 때: CHANGELOG.md 의 [Unreleased] 를 버전 제목으로 바꾸고 태그를 붙인다
git commit -am "v1.3"
git tag v1.3
git push origin main --tags
```

- 고칠 때마다 배포하지 않아도 된다. 여러 변경을 모아 태그 하나로 배포한다.
- 버전 규칙(`vMAJOR.MINOR`)은 [CHANGELOG.md](CHANGELOG.md) 맨 위에 있다.

### 4-3. 여러 프로젝트에 배포하기 (`update-projects.ps1`)

```powershell
cd D:\Projects\Gpjigi\AI\Template2
.\update-projects.ps1 -ProjectDir D:\Projects -List                # 프로젝트별 버전과 최신 여부
.\update-projects.ps1 -ProjectDir D:\Projects -Version v1.3        # v1.3 으로 갱신하고 Commit
.\update-projects.ps1 -ProjectDir D:\Projects -Version v1.3 -Push  # Push 까지
```

| 옵션 | 설명 |
|---|---|
| `-ProjectDir` | 프로젝트 폴더, 또는 프로젝트들이 들어 있는 상위 폴더(3단계 아래까지 찾는다). 여러 개는 `D:\a, D:\b`. 목록 파일은 `-ProjectDir (Get-Content .\projects.txt)` |
| `-List` | 갱신하지 않고 현재 버전 / 대상 버전 / 상태(최신, 갱신 필요, 작업 중 변경 있음)만 보여 준다 |
| `-Version` | 반영할 태그 또는 Branch. 생략하면 프로젝트에 기록된 Branch(또는 태그)의 최신 |
| `-SkipEntryFiles` | `AGENTS.md`, `CLAUDE.md`, `GEMINI.md`는 갱신하지 않는다 |
| `-Push` | Commit 후 Push 한다 |

프로젝트마다 하는 일:
1. Commit하지 않은 변경이 있으면 **건너뛴다.** 템플릿 갱신이 작업 중인 변경과 섞이지 않게 하기 위해서다.
2. 이 Clone의 `init-project.ps1 -Update -UpdateEntryFiles`를 실행한다.
   - `.ai/templates/`를 교체한다.
   - `AGENTS.md`, `CLAUDE.md`, `GEMINI.md`를 갱신한다.
   - 공통 폴더 `Tools/`를 갱신한다. 프로젝트가 고치지 않은 파일은 새 버전으로 바꾸고, 고친 파일은 3-way 병합한다. 병합이 충돌하면 그 파일은 그대로 두고 결과에 `충돌로 유지`로 표시한다.
3. 바뀐 것이 있으면 `템플릿 갱신: v1.3 (<Commit>)`으로 Commit한다. `-Push`를 주면 Push까지 한다.

- `TASKS.md`, `PLAN/`, `src/`, `docs/`, `TASKS/`, `PROJECT.md`는 건드리지 않는다.
- **진입 파일을 직접 고친 프로젝트**: `AGENTS.md` 등은 템플릿 버전으로 덮어써진다. 먼저 4-1의 `-Info`로 확인하고 필요한 변경을 템플릿에 반영한다. 반영하지 않을 거라면 `-SkipEntryFiles`를 쓴다.
- **버전 고정**: `-Version v1.3`으로 갱신하면 `.source.json`에 태그가 기록되어 그 버전에 고정된다. 다음 버전으로 옮길 때 `-Version`을 다시 준다.
- **템플릿 저장소의 미반영 변경**: 템플릿은 Git 서버에서 받는다. 그래서 템플릿 저장소에서 Push하지 않은 변경은 반영되지 않는다.

### 4-4. 프로젝트 하나만 직접 갱신하기

```powershell
cd D:\Projects\my-project
.\.ai\templates\init-project.ps1 -Update -UpdateEntryFiles [-Branch v1.3]
git diff --stat
git add -A
git commit -m "템플릿 갱신: v1.3"
git push
```

- 다른 템플릿으로 바꾸려면 `-Update -Template <이름> -UpdateEntryFiles`로 실행한다. 그다음 `PROJECT.md`의 템플릿 정보를 직접 고친다.
- 템플릿 Commit과 버전은 `.ai/templates/.source.json`에 있다.

---

## 5. 문제 해결

| 증상 | 원인과 해결 |
|---|---|
| `detected dubious ownership in repository` | 폴더 소유자가 현재 사용자와 다르다. 메시지에 나온 대로 `git config --global --add safe.directory <경로>`를 실행한다. |
| `running scripts is disabled on this system` | 실행 정책 때문이다. `powershell -ExecutionPolicy Bypass -File <스크립트>`로 실행하거나, 스크립트를 검토한 뒤 `Set-ExecutionPolicy -Scope Process RemoteSigned`를 실행한다. |
| Push할 때 비밀번호를 거부한다 | HTTPS에서는 계정 비밀번호 대신 Access Token을 입력한다. |
| `filtering not recognized by server, ignoring` | Git 서버가 부분 Clone을 지원하지 않는다는 경고다. 전체를 받아서 계속 진행하므로 무시해도 된다. |
| `템플릿을 선택하지 않았다` / 선택 화면에서 입력할 수 없다 | 입력을 받을 수 없는 환경(CI, `-NonInteractive` 등)이다. `-Template <이름>`을 지정한다. |
| `.ai/templates 에는 'x' 템플릿만 있다` | 이미 다른 템플릿으로 초기화한 프로젝트다. 바꾸려면 `-Update -Template <이름>`으로 실행한다. |
| 템플릿 수정이 프로젝트에 반영되지 않는다 | 템플릿 저장소에서 Push했는지 확인한다. 스크립트는 로컬 폴더가 아니라 Git 서버에서 받는다. |
| `ls-tree ... HEAD templates/ 실패` / `remote HEAD refers to nonexistent ref` | 템플릿 저장소의 기본 브랜치가 Push한 브랜치와 다르다(예: 기본 `master`, Push는 `main`). 서버 저장소 설정에서 기본 브랜치를 `main`으로 바꾸거나, `-Branch main`을 지정해서 실행한다. |
| `템플릿 저장소 Clone의 루트에서 실행한다` | `upload-projects.ps1`, `update-projects.ps1`을 프로젝트의 `.ai/templates/` 복사본에서 실행했다. 템플릿 저장소 Clone에서 실행한다. |
| `템플릿 저장소에 기준 Commit ... 이 없다` | 프로젝트가 다른 템플릿 저장소에서 받았거나, 받아 간 Commit이 아직 Push되지 않았다. 템플릿 저장소에서 `git fetch`·Push 상태를 확인한다. |
| `update-projects` 결과가 `건너뜀: Commit 하지 않은 변경이 있다` | 그 프로젝트에서 작업 중인 변경을 먼저 Commit하거나 정리한 뒤 다시 실행한다. |
| 결과에 `충돌로 유지(확인 필요): Tools/...` | 프로젝트가 고친 부분과 템플릿 변경이 겹쳤다. 그 파일은 그대로 남아 있다. 프로젝트의 변경을 템플릿에 넣으려면 4-1, 템플릿 버전으로 바꾸려면 그 파일을 지우고 `-Update`를 다시 실행한다. |
| `rejected ... fetch first` (첫 Push) | 서버 저장소를 README 등과 함께 만들었다. 빈 저장소로 다시 만들거나, `git pull --rebase origin main` 후 Push한다. |
