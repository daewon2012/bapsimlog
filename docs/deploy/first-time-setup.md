# 최초 준비 Runbook (배포 대상 Host)

- 목적: 배포 대상 Host에 처음 배포하기 전에 SSH 별칭, Host 점검, 배포 계정·디렉터리, env·Secret 파일, 방화벽, 인증서 조건을 준비한다. 배포 환경(test, stage, pub)마다 한 번씩 수행한다.
- 소요 시간(예상): 환경당 40분 (Pub은 DNS 반영 대기 시간 별도)
- 실행자 권한: Operator. 개발 PC 저장소 접근, Host 배포 계정 + **이 Runbook에서만** sudo
- 사전 조건: Host에 Ubuntu 24.04, Docker Engine, Docker Compose(v1 1.29.2 또는 v2), `curl` 설치 완료 ([environment.md](environment.md) 7절). Pub은 Domain 준비 (WA-56)
- 서비스 중단: 없음 (Container를 만들지 않는다)
- 되돌리기: 이 Runbook은 Host 디렉터리·방화벽 규칙만 만든다. 잘못 만든 경우 Step별 "실패 시"의 원복 명령을 따른다
- 다음 단계: [release-runbook.md](release-runbook.md) (최초 배포)

Shell : 개발 PC 단계는 **Git Bash**에서 저장소 루트(`SnapCalorie/`)를 현재 디렉터리로 두고 실행한다. Step 1만 PowerShell이다. Host 단계는 `ssh -t`로 Host Shell(bash)에 들어가 실행한다.

---

### Step 0. 대상 환경을 정한다

- 실행 위치: 개발 PC (Git Bash)
- 목적: 이후 모든 명령이 사용할 `ENV_FILE`을 정한다. Agent는 `env.test`만 사용한다.
- 명령:
  ```bash
  ENV_FILE=env.test        # Stage는 env.stage, 운영은 env.pub
  ```
- 예상 결과: 출력 없음
- 확인 방법:
  ```bash
  grep -E '^DEPLOY_(ENV|DIR)=|^IMAGE_PLATFORM=' "src/$ENV_FILE"
  ```
  `DEPLOY_ENV=test`(선택한 환경), `DEPLOY_DIR=/opt/bapsimlog`, `IMAGE_PLATFORM=linux/amd64`가 보인다.
- 실패 시: 파일이 없으면 `src/env.example`을 보고 같은 형식으로 만든다. `env.sandbox`는 배포 대상이 아니므로 쓰지 않는다.

### Step 1. 개발 PC에 SSH 별칭을 등록한다

- 실행 위치: 개발 PC (**PowerShell 7**, 저장소 루트)
- 목적: Host 주소·계정을 문서와 env 파일에 쓰지 않고 별칭으로만 접속하게 한다.
- 명령:
  ```powershell
  Copy-Item .\Tools\setup-ssh\env.example .\Tools\setup-ssh\.env   # address, id, ssh_name, port 를 Host 값으로 수정 (Git 제외 파일)
  .\Tools\setup-ssh\make-ssh.ps1 -EnvFile .\Tools\setup-ssh\.env -DryRun
  .\Tools\setup-ssh\make-ssh.ps1 -EnvFile .\Tools\setup-ssh\.env
  ```
  첫 접속 때 표시되는 Host Key Fingerprint를 Host 관리 화면(또는 Host Console의 `ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub`)과 비교한 뒤 승인한다 (CTRL-SUPPLY-005).
  이어서 `src/<ENV_FILE>`의 `DEPLOY_HOST=`에 `.env`의 `ssh_name` 값을 적는다.
- 예상 결과: `src/config/ssh_config`에 `Host <ssh_name>` 블록 추가, `src/config/<ssh_name>.key` 생성, 마지막 공개키 접속 확인 성공
- 확인 방법:
  ```powershell
  Select-String -Path .\src\config\ssh_config -Pattern '^Host '
  ```
- 실패 시: `Tools/setup-ssh/README.md` "기존 키가 있을 때" 표를 따른다. 비밀번호 전용 Host는 배포 Script가 지원하지 않는다 (OQ-DEPLOY-008) — Host 관리자에게 공개키 인증 허용을 요청한다. 이후 단계를 진행하지 않는다.

### Step 2. SSH 접속을 확인한다

- 실행 위치: 개발 PC (Git Bash)
- 목적: 배포 Script와 같은 조건(Key 인증, 비대화형, Host Key 고정)으로 접속되는지 확인한다.
- 명령:
  ```bash
  DEPLOY_HOST="$(grep '^DEPLOY_HOST=' "src/$ENV_FILE" | cut -d= -f2 | tr -d '\r')"
  /c/Windows/System32/OpenSSH/ssh.exe -F "$(cygpath -w src/config/ssh_config)" -o BatchMode=yes -o StrictHostKeyChecking=yes "$DEPLOY_HOST" 'echo ok; id -un'
  ```
- 예상 결과: `ok`와 배포 계정 이름 출력, 종료 코드 0
- 확인 방법: 비밀번호를 묻지 않았는지 확인한다.
- 실패 시: [troubleshooting.md](troubleshooting.md#ssh-접속-실패). 해결되지 않으면 이후 단계를 진행하지 않는다.

### Step 3. Host 사양과 도구를 점검한다

- 실행 위치: 개발 PC (Git Bash) → Host
- 목적: OS·CPU·Docker·Compose·Disk가 기준([environment.md](environment.md) 3절)에 맞는지 확인한다.
- 명령:
  ```bash
  /c/Windows/System32/OpenSSH/ssh.exe -F "$(cygpath -w src/config/ssh_config)" "$DEPLOY_HOST" \
    '. /etc/os-release; echo "os=$ID $VERSION_ID"; echo "arch=$(uname -m)"; nproc; free -m | awk "NR==2{print \"mem_mb=\"\$2}"; docker version --format "docker={{.Server.Version}}"; (docker compose version --short 2>/dev/null || docker-compose version --short); command -v curl sha256sum tar; df -Pm / /opt | awk "NR>1{print \$6, \"free_mb=\"\$4}"'
  ```
- 예상 결과: `os=ubuntu 24.04`, `arch=x86_64`, CPU 2 이상, `mem_mb` 3,800 이상, `docker=29.x`, Compose `1.29.2` 또는 `2.x`/`5.x`, `curl`·`sha256sum`·`tar` 경로 3줄, `/opt` 여유 5,120MB 이상
- 확인 방법: 위 기준과 출력값을 비교한다. `arch`가 `x86_64`가 아니면 `IMAGE_PLATFORM`(WA-58)이 틀린 것이다.
- 실패 시:
  - `docker: permission denied` → Step 4의 docker 그룹 추가 후 다시 실행
  - Docker·Compose·curl 없음, Disk 부족 → Host 준비(운영 설계 정기 점검 범위)를 먼저 완료한다. 이후 단계를 진행하지 않는다.
  - `arch`가 `aarch64` → `IMAGE_PLATFORM=linux/arm64`로 바꾸는 결정을 사용자에게 요청한다 (env.test와 env.pub를 함께 바꿔야 함). 진행 중단.

### Step 4. 배포 계정 권한과 `DEPLOY_DIR`을 만든다 (sudo)

- 실행 위치: Host (`ssh -t`로 접속한 배포 계정 Shell)
- 목적: 배포 계정이 sudo 없이 배포할 수 있도록 docker 그룹과 배포 디렉터리 소유권을 준비한다.
- 명령:
  ```bash
  # 개발 PC (Git Bash)
  /c/Windows/System32/OpenSSH/ssh.exe -t -F "$(cygpath -w src/config/ssh_config)" "$DEPLOY_HOST"
  # --- 여기부터 Host ---
  sudo usermod -aG docker "$USER"
  sudo install -d -o "$USER" -g "$USER" -m 750 /opt/bapsimlog
  exit
  ```
- 예상 결과: 오류 없이 종료. (docker 그룹은 다시 로그인해야 적용된다)
- 확인 방법:
  ```bash
  /c/Windows/System32/OpenSSH/ssh.exe -F "$(cygpath -w src/config/ssh_config)" "$DEPLOY_HOST" 'id -nG | tr " " "\n" | grep -x docker; stat -c "%U %a" /opt/bapsimlog; docker ps -q >/dev/null && echo docker-ok'
  ```
  `docker`, `<배포 계정> 750`, `docker-ok` 출력.
- 실패 시: sudo 권한이 없으면 Host 관리자에게 위 두 명령 실행을 요청한다. `DEPLOY_DIR`을 다른 경로로 써야 하면 `src/$ENV_FILE`의 `DEPLOY_DIR`을 같은 값으로 바꾼다. 원복 : `sudo rmdir /opt/bapsimlog`.

### Step 5. `DEPLOY_DIR` 하위 구조를 만들고 data 소유자를 지정한다

- 실행 위치: 개발 PC (Git Bash) → Host (sudo 1회)
- 목적: `releases/`, `logs/`, `verified/`, `secrets/`(700), `data/*`를 만들고 Container 실행 UID가 쓸 수 있게 한다.
- 명령:
  ```bash
  ./src/deploy/preflight.sh --env "$ENV_FILE" --init --dry-run
  ./src/deploy/preflight.sh --env "$ENV_FILE" --init
  /c/Windows/System32/OpenSSH/ssh.exe -t -F "$(cygpath -w src/config/ssh_config)" "$DEPLOY_HOST" \
    'cd /opt/bapsimlog && sudo chown 10001:10001 data/meal-photos && sudo chown 10002:10002 data/edge-data data/edge-config && sudo chmod 700 data/meal-photos data/edge-data data/edge-config'
  ```
  (`10001`·`10002`는 `deploy.conf`의 `APP_UID`·`EDGE_UID`. 값을 바꿨다면 같은 값으로 실행한다)
- 예상 결과: `디렉터리 구조 준비 완료`, `사전 점검 통과` 출력, 종료 코드 0. `check`에서 Disk·Docker·Compose 결과가 출력된다.
- 확인 방법:
  ```bash
  /c/Windows/System32/OpenSSH/ssh.exe -F "$(cygpath -w src/config/ssh_config)" "$DEPLOY_HOST" 'cd /opt/bapsimlog && stat -c "%n %U %a" secrets data/*'
  ```
  `secrets <계정> 700`, `data/meal-photos 10001 700`, `data/edge-data 10002 700`, `data/edge-config 10002 700`
- 실패 시: 종료 코드 1이면 출력의 `FAIL` 줄을 조치한다 (Step 3·4). 원복 : Host에서 `rm -rf /opt/bapsimlog/*` (아직 데이터 없음).

### Step 6. Secret 파일을 준비한다

- 실행 위치: 개발 PC (Git Bash)
- 목적: `src/<ENV_FILE>.local`에 이 환경 전용 Secret을 둔다 (다른 환경과 다른 값, Git 제외).
- 명령: 필수 Key가 없을 때만 새 값을 만든다. 값은 화면에 출력되지 않는다.
  ```bash
  LOCAL="src/$ENV_FILE.local"; touch "$LOCAL"
  for k in DB_PASSWORD DB_MIGRATION_PASSWORD SESSION_HASH_KEY LINK_HASH_KEY; do
    grep -q "^$k=." "$LOCAL" || printf '%s=%s\n' "$k" "$(openssl rand -hex 32)" >> "$LOCAL"
  done
  git check-ignore -q "$LOCAL" && echo "git-ignored"
  ```
  외부 서비스 Key(`AI_API_KEY`, `SMTP_PASSWORD`, `SNS_KAKAO_ADMIN_KEY`, `SNS_APPLE_PRIVATE_KEY_FILE` 등, `src/env.example` [Secret] 영역)는 각 제공자 Console에서 이 환경용으로 발급해 편집기로 직접 넣는다. 채팅·메일·TASK 문서로 옮기지 않는다.
- 예상 결과: `git-ignored` 출력
- 확인 방법 (값 출력 없이 Key 이름만):
  ```bash
  cut -d= -f1 "src/$ENV_FILE.local" | sort
  ```
- 실패 시: `git-ignored`가 나오지 않으면 즉시 중단하고 `.gitignore`에 `src/env.*.local`이 있는지 확인한다. Secret이 Commit되었다면 값을 모두 교체한다 (운영 설계 Secret 교체 절차).

### Step 7. env 파일의 Application 값을 확인한다

- 실행 위치: 개발 PC (Git Bash)
- 목적: Edge·외부 주소 등 환경별 설정 값을 채운다.
- 명령:
  ```bash
  grep -E '^(APP_ENV|PUBLIC_BASE_URL|EDGE_TLS_MODE|EDGE_SITE_ADDRESS|EDGE_HTTP_PORT|EDGE_HTTPS_BIND)=' "src/$ENV_FILE"
  ```
- 예상 결과:
  - test / stage : `EDGE_TLS_MODE=off`, `EDGE_HTTPS_BIND=127.0.0.1`, `PUBLIC_BASE_URL`은 내부망에서 Test Host에 접근하는 주소
  - pub : `EDGE_TLS_MODE=acme`, `EDGE_SITE_ADDRESS=<Pub Domain>`, `PUBLIC_BASE_URL=https://<Pub Domain>`
- 확인 방법: 빈 값이 없는지 본다 (test·stage의 `EDGE_SITE_ADDRESS`는 비워도 된다).
- 실패 시: 값을 채운다. Pub Domain이 없으면 Pub 최초 준비를 여기서 멈추고 사용자에게 요청한다 (WA-56).

### Step 8. 사전 점검을 실행한다

- 실행 위치: 개발 PC (Git Bash)
- 목적: 배포 Script 조건 전체(env 파일, SSH, Host 도구, Disk)를 한 번에 확인한다.
- 명령:
  ```bash
  ./src/deploy/preflight.sh --env "$ENV_FILE"
  ```
- 예상 결과: 대상 정보 출력 후 `사전 점검 통과`, 종료 코드 0
- 확인 방법: `echo $?` → `0`
- 실패 시: 종료 코드 5 → env 파일 값 (Step 0·1·7), 1 → 출력 `FAIL` 항목 (Step 3 ~ 5). [troubleshooting.md](troubleshooting.md).

### Step 9. 방화벽 규칙을 설정한다 (sudo)

- 실행 위치: Host (`ssh -t`)
- 목적: Default Deny + 허용 규칙만 연다 ([zone-design.md](../architecture/security/zone-design.md) 3절 FW-001 ~ 005).
- 명령 (Host, `<SSH_PORT>`는 `src/$ENV_FILE`의 `HOST_SSH_PORT`) :
  ```bash
  sudo ufw default deny incoming
  sudo ufw default allow outgoing
  # test / stage : SSH와 Edge HTTP를 내부망 출처에서만 (<INTERNAL_CIDR> = 사내망 대역)
  sudo ufw allow from <INTERNAL_CIDR> to any port <SSH_PORT> proto tcp
  sudo ufw allow from <INTERNAL_CIDR> to any port 80 proto tcp
  # pub : SSH는 허용 출처만(Q-70), 80·443은 인터넷 허용
  #   sudo ufw allow from <OPERATOR_CIDR> to any port <SSH_PORT> proto tcp
  #   sudo ufw allow 80/tcp ; sudo ufw allow 443/tcp
  sudo ufw --force enable
  sudo ufw status numbered
  ```
  **SSH 허용 규칙을 먼저 추가한 뒤 enable 한다** (접속 차단 방지). 규칙 명령의 `<…>` 값은 문서·Git에 남기지 않는다.
- 예상 결과: `Status: active`, 위 허용 규칙만 표시
- 확인 방법: 다른 터미널에서 Step 2 명령이 계속 `ok`를 출력한다.
- 실패 시: 접속이 끊기면 Host Console(관리 화면)에서 `sudo ufw disable` 후 규칙을 고친다. Docker 게시 Port는 `ufw`를 우회하므로 Compose의 게시 Port 제한과 배포 후 확인 V-06이 1차 통제다.

### Step 10. (pub만) 인증서 발급 조건을 확인한다

- 실행 위치: 개발 PC (Git Bash)
- 목적: Caddy ACME 자동 발급에 필요한 DNS·Port 조건을 확인한다. 인증서는 첫 배포 때 Caddy가 발급한다 (configuration.md 5절).
- 명령:
  ```bash
  SITE="$(grep '^EDGE_SITE_ADDRESS=' src/env.pub | cut -d= -f2 | tr -d '\r')"
  nslookup "$SITE"
  ```
- 예상 결과: Pub Host의 공인 주소가 응답된다 (주소는 기록하지 않는다)
- 확인 방법: 응답 주소가 Pub Host 관리 화면의 공인 주소와 같다.
- 실패 시: DNS 레코드를 수정하고 반영(TTL)을 기다린다. 반영 전에는 pub 배포를 진행하지 않는다 (서비스 영향 없음). test·stage는 이 Step을 건너뛴다.

### Step 11. 최초 배포를 수행한다

- 실행 위치: 개발 PC
- 목적: 준비된 Host에 첫 Release를 설치한다.
- 명령: [release-runbook.md](release-runbook.md)를 Step 0부터 수행한다. 최초 배포는 `previous-version`이 없으므로 실패 시 자동 Rollback 대신 Container를 남겨 두고 원인을 조치한 뒤 **새 버전**으로 다시 배포한다.
- 예상 결과: release-runbook.md 완료 조건 충족
- 확인 방법: `./src/deploy/status.sh --env "$ENV_FILE"`에 `current-version=<APP_VERSION>`
- 실패 시: [rollback-runbook.md](rollback-runbook.md) 3절 "되돌릴 버전이 없을 때".
