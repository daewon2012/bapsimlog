# make-ssh

Windows 11의 PowerShell 5.1 또는 7에서 실행하는 SSH 키 설정 도구다. 소스는 `Tools/setup-ssh/make-ssh.ps1`에 있다.

서버에 보관한 로그인 키(`server_key`, 기본 `~/.ssh/shared_login_ed25519`)를 가져와 프로젝트 SSH 설정(src/config/ssh_config)에 등록한다. 서버에 키가 있으면 그대로 쓰고, 없을 때만 서버에서 한 번 만든다. 키는 서버에 남겨 다른 프로젝트도 같은 키를 가져가 쓸 수 있다. 개발 PC의 ~/.ssh(config, 키, known_hosts)는 읽거나 바꾸지 않는다.

## 준비

- Windows OpenSSH Client의 ssh.exe, scp.exe, ssh-keygen.exe가 PATH에 있어야 한다.
- 대상 서버는 POSIX 셸, ssh-keygen, base64, SCP/SFTP를 지원하고 공개키 인증을 허용해야 한다.
- env.example을 .env로 복사해 수정한다. 형식은 `address=...`, `id=...`, `ssh_name=...`, `port=22`, `server_key=...`다.
  - address, id, ssh_name은 필수다. port 기본값은 22, server_key 기본값은 `~/.ssh/shared_login_ed25519`다.
  - server_key는 `~/` 또는 `/`로 시작하는 경로만 받는다. 다른 프로젝트와 같은 값으로 두면 같은 키를 쓴다.
  - 콜론 구분자, `ssh name`, `SSH_HOST=`, `SSH_USER=`, `SSH_NAME=`, `SSH_PORT=` 형식도 호환용으로 지원한다.
- 비밀번호는 파일에 넣지 않는다. 최초 접속과 전송 시 ssh/scp가 묻는다.

## 사용

프로젝트 루트에서 실행한다. `-EnvFile`은 필수다.

```powershell
.\Tools\setup-ssh\make-ssh.ps1 -EnvFile .\Tools\setup-ssh\.env -DryRun   # 대상 config·키·known_hosts·서버 키 경로 확인(접속·변경 없음)
.\Tools\setup-ssh\make-ssh.ps1 -EnvFile .\Tools\setup-ssh\.env
ssh -F .\src\config\ssh_config <ssh_name>                                  # 완료 후 사용
```

`-SshConfig <경로>`로 대상 설정 파일을 바꿀 수 있다(기본 src/config/ssh_config). 실행 정책으로 차단되면 스크립트를 검토한 뒤 현재 프로세스에 한해 `Set-ExecutionPolicy -Scope Process RemoteSigned`를 적용한다.

## 동작

1. src/config/known_hosts에서 address와 `[address]:port` 행을 `ssh-keygen -R`로 지운다. 접속할 때 서버 지문을 다시 확인하고 승인한다.
2. 비밀번호로 접속한다. `-F none`, 공개키 인증 없이 접속해 ~/.ssh/config와 ~/.ssh의 키가 끼어들지 않게 한다.
3. 서버의 `server_key`를 확인한다. 있으면 그대로 쓰고, 없을 때만 ed25519 키(암호 없음)를 만든다. `.pub`은 개인키에서 다시 만들어 둘이 항상 짝이 맞게 한다.
4. 공개키를 서버 ~/.ssh/authorized_keys에 추가한다. 이미 있으면 추가하지 않는다.
5. 키 쌍을 src/config/`<ssh_name>.key`, `.key.pub`로 가져와 짝이 맞는지 확인하고, 개인키 ACL을 현재 사용자로 제한한다.
6. src/config/ssh_config를 `ssh_config.backup-<guid>`로 백업한 뒤 별칭을 등록한다.
   - 별칭이 없으면 블록을 끝에 추가한다.
   - 별칭이 있으면 HostName·User·Port가 env 파일과 같을 때만 IdentityFile·UserKnownHostsFile·IdentitiesOnly 줄을 바꾼다. 다르면 중단한다.
7. 별칭으로 공개키 인증만 사용해 접속을 확인한다.

키 파일과 설정 백업은 git에서 제외된다(src/.gitignore).

## 기존 키가 있을 때

| 상황 | 결과 |
|---|---|
| 서버에 `server_key`가 있다 | 새로 만들지 않고 가져온다. authorized_keys에 없으면 추가한다. |
| 로컬 `<ssh_name>.key`가 이미 있다 | 아무것도 바꾸지 않고 중단한다. 다시 가져오려면 로컬 키를 옮긴 뒤 실행한다. |
| 서버 주소(HostName·Port)를 바꿨다 | ssh_config의 별칭도 같이 고친다. 다르면 중단한다. |
| 서버가 키 인증을 쓰지 않는다(비밀번호 전용) | src/config/ssh_config의 Host 블록에 `PubkeyAuthentication no`, `IdentityFile none`을 둔다. make-ssh.ps1은 접속하지 않고 중단한다. 예시는 ssh_config의 주석에 있다. |

## 주의

- 개인키가 서버에 남는다. 그 서버 계정에 접근할 수 있는 사람은 이 키를 복사할 수 있다. 이 키는 해당 서버 로그인 용도로만 쓴다.
- 키를 교체하려면 서버의 `server_key`와 `.pub`을 다른 이름으로 옮기고 다시 실행한다. authorized_keys의 이전 공개키는 수동으로 지운다. 이 키를 쓰는 모든 프로젝트에서 다시 가져와야 한다.
- IdentityFile과 UserKnownHostsFile은 이 PC의 절대 경로로 기록된다. 다른 PC에서는 다시 실행한다.
- 등록 후 인증에 실패하면 키·설정·백업을 그대로 두므로 원인을 확인하고 필요하면 수동으로 복구한다.
