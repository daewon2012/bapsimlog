# 변경 이력

템플릿 저장소의 배포 버전과 변경 내용을 기록한다. 각 프로젝트가 어떤 버전을 쓰는지는 `update-projects.ps1 -List`로 확인한다.

## 기록 규칙

- 템플릿을 고치면 Commit할 때 아래 **[Unreleased]**에 한 줄씩 적는다.
- 배포할 때 [Unreleased]를 버전 제목으로 바꾸고, 같은 이름의 태그를 붙인 뒤 `update-projects.ps1 -Version <태그>`로 프로젝트에 반영한다.
- 버전은 `vMAJOR.MINOR` 형식을 쓴다.
  - **MAJOR**: 프로젝트가 직접 손봐야 하는 변경. 예: 폴더 구조, `{TEMPLATE}` 규칙, 스크립트 옵션 변경
  - **MINOR**: 그 밖의 변경. 예: 지침서 내용 보완, 도구 수정
- 항목 앞에는 변경 종류를 붙인다: `추가`, `변경`, `수정`, `삭제`
  - 프로젝트에서 가져온 변경이면 끝에 `(from <프로젝트 이름>)`을 붙인다.

```text
## v1.1 - 2026-12-15
- 수정: Tools/setup-ssh/make-ssh.ps1 포트가 22가 아닐 때 known_hosts 정리 오류 (from my-project)
- 추가: templates/app/docs/dev.md 로그 규칙 절
```

## [Unreleased]

- 추가: `install-command.ps1` (PowerShell 프로필과 사용자 PATH에 `New-AIProject`, 별칭 `ai-init` 영구 등록. 어느 폴더·터미널에서나 프로젝트 생성)
- 변경: `init-project.ps1` 새 프로젝트는 이름을 항상 입력받아 `<현재 위치>\<이름>` 에 만든다. 템플릿은 `templates/` 폴더 목록 메뉴에서 고른다
- 삭제: `init-project.ps1 -RepoUrl` (템플릿 저장소는 스크립트가 있는 저장소의 origin, 프로젝트 복사본은 `.source.json`)
- 변경: 모든 템플릿의 env 파일을 `env.example`, `env.sandbox`, `env.test`, `env.stage`, `env.pub` 로 통일. `env.example`에 모든 env 파일의 Key를 둔다. `env.dev`(game은 `env.auto`도)의 역할은 `env.sandbox`로 옮겼다
- 추가: `src/env.test.local`, `src/env.pub.local` (Secret Key만: `SSH_PASSWORD`, `DB_PASSWORD`, install은 `AIRFLOW_ADMIN_PASSWORD` 추가). 프로젝트 `.gitignore`에 `src/env.*.local` 추가
- 변경: install `remote.profile()`이 env.test/env.pub의 Secret 형태 Key(PASSWORD, SECRET, TOKEN 등)를 모두 거부한다
- 삭제: `env.dev`, `env.auto`

## v1.0 - 2026-11-30

- 추가: 템플릿 `app`, `factory_automation`, `game`, `install`, `online_service`
- 추가: 공통 폴더 `templates/Tools/`(setup-ssh, check-secrets.ps1), `templates/src/`(config/ssh_config)
- 추가: `init-project.ps1` (Sparse checkout으로 선택한 템플릿만 `.ai/templates/`에 복사, `-Update`)
- 추가: `update-projects.ps1` (여러 프로젝트에 템플릿 배포), `upload-projects.ps1` (프로젝트의 변경을 템플릿으로 가져오기)
