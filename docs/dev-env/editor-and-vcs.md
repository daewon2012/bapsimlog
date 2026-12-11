# Editor · 형상 관리 · Hook

- 작성 : TASK-00000014 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/dev-setup.md` 7.7절
- 입력 : [repository-architecture.md](../architecture/repository-architecture.md) 7절, [supply-chain-controls.md](../architecture/security/supply-chain-controls.md) 3·5절, [security-tests.md](../test/security-tests.md) (TEST-SEC-030), AGENTS.md "문서 작성 format"

## 1. Editor

| 항목 | 정의 | 필수 |
|---|---|---|
| 권장 Editor | Visual Studio Code (버전 무관, 아래 확장 기능 지원 버전) — Android Studio·다른 Editor도 허용 | N |
| 확장 기능 (`.vscode/extensions.json` 권장 목록) | `ms-python.python`, `charliermarsh.ruff`, `ms-python.mypy-type-checker`, `Dart-Code.dart-code`, `Dart-Code.flutter`, `ms-vscode.powershell`, `timonwong.shellcheck`, `EditorConfig.EditorConfig`, `bierner.markdown-mermaid`, `ms-azuretools.vscode-docker` | N (권장) |
| 공유 설정 (`.vscode/settings.json`) | Python Interpreter = `src/backend/.venv`, Ruff를 Formatter로, `dart.flutterSdkPath`는 **두지 않음**(개인 경로), `files.eol` = `\n`, `files.encoding` = `utf8`, Markdown Mermaid 미리보기 | N |
| 개인 경로 | Editor 설정에 사용자 이름이 들어간 절대 경로를 Commit 하지 않는다 | Y |

`.editorconfig` (저장소 루트, `01030101`이 작성) :

| 대상 | `indent_style` / `indent_size` | `end_of_line` | `charset` | 기타 |
|---|---|---|---|---|
| `*` | space / 4 | lf | utf-8 | `insert_final_newline = true`, `trim_trailing_whitespace = true` |
| `*.{dart,yaml,yml,json,arb}` | space / 2 | lf | utf-8 | - |
| `*.md` | space / 2 | lf | utf-8 | `trim_trailing_whitespace = false` |
| `*.{ps1,psm1,psd1}` | space / 4 | crlf | utf-8-bom | - |
| `*.{cmd,bat}` | space / 4 | crlf | utf-8 | - |
| `*.sh`, `Caddyfile*`, `*.caddy`, `compose*.yaml`, `env.*` | space / 2 ~ 4 | lf | utf-8 | Host에서 읽는 파일 |

## 2. 형상 관리

| 항목 | 규칙 |
|---|---|
| 도구 | Git for Windows 2.56.1 |
| Repository 단위 설정 (`git config --local`) | `core.autocrlf=false`, `core.longpaths=true`, `core.ignorecase`는 기본값 유지(대소문자만 다른 이름 금지 규칙으로 보완) |
| 사용자 설정 | `user.name`, `user.email`은 사용자가 설정한다 (값은 문서·보고서에 기록하지 않음) |
| 줄바꿈 (`.gitattributes`) | `* text=auto eol=lf` / `*.ps1 *.psm1 *.psd1 *.cmd *.bat text eol=crlf` / `*.sh text eol=lf` / Binary : `*.png *.jpg *.jpeg *.heic *.webp *.gif *.ico *.jar *.tar *.gz *.zip *.keystore *.jks binary` |
| 대용량 파일 | Git LFS를 쓰지 않는다. 100 KB 넘는 Fixture 사진은 소수만(platform-hardware.md 3절), Release Package·Image tar는 `src/dist/`(Git 제외) |
| 제외 목록 | [configuration.md](configuration.md) 4절 |
| 원격 저장소 | 사용 시 Operator 개인 계정 + 2단계 인증 (CTRL-SUPPLY-006, Should). 원격 설정은 사용자 결정 |
| Branch | 기본 Branch에서 작업, TASK 단위 Commit (Commit은 사용자 요청 시) |

## 3. Commit 전 자동 검사 (Hook)

| 검사 | 도구 | 적용 | 근거 |
|---|---|---|---|
| Secret Scan (Staged 변경) | `gitleaks git --staged --no-banner --redact` (8.30.1) | **적용** — `.githooks/pre-commit` | CTRL-SECRET-003, TEST-SEC-030 |
| Secret·생성물 파일 이름 | `Tools/check-secrets.ps1` | 적용 (같은 Hook에서 `pwsh` 호출) | Tools/ |
| Format 확인 | `ruff format --check` (변경된 `*.py`), `dart format --set-exit-if-changed` (변경된 `*.dart`) | 적용 (해당 파일이 있을 때만, 빠른 검사) | ADR-018 |
| Lint 전체·테스트 | `run.ps1 regression` | **Hook에 넣지 않음** (느림) — 작업 완료 전 Agent가 실행 (NFR-MAIN-006) | TEST.md |

- Hook 위치 : 저장소 `.githooks/pre-commit`(Bash, Git Bash가 실행) + `git config --local core.hooksPath .githooks`. 사용자 전역 설정은 바꾸지 않는다.
- Hook은 우회(`--no-verify`)하지 않는다. 오탐은 `.gitleaks.toml`의 `allowlist`(경로·규칙 단위, 사유 주석)로만 처리한다. Fake Secret(테스트 실행 시 생성)은 저장소에 두지 않으므로 예외가 거의 없어야 한다.
- Hook 설치·동작 확인은 `01050201` (가짜 Secret 문자열을 Scratch 파일에 넣어 Staged → Hook이 종료 코드 1로 막는지 확인 후 Unstage·삭제).
