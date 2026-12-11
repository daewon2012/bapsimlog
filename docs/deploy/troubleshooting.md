# 배포 Troubleshooting

- 작성 : TASK-00000011 (2026-12-12)
- 지침서 : deploy.md 12.1절
- 배포 TASK에서 발생한 새로운 문제는 이 표와 아래 절에 추가한다. 명령은 Git Bash(개발 PC) 또는 Host Shell 기준이다. `SSH="/c/Windows/System32/OpenSSH/ssh.exe -F $(cygpath -w src/config/ssh_config)"`로 두고 쓴다.

## 증상별 표

| 증상 | 가능한 원인 | 확인 명령 | 조치 |
|---|---|---|---|
| 종료 코드 5, `--env … 필수` / `배포 대상이 아니다` / `값이 비어 있다` | `--env` 누락, `env.sandbox`·`*.local` 지정, `DEPLOY_HOST` 등 빈 값 | `grep -E '^(DEPLOY_|IMAGE_)' src/env.test` | [variables.md](variables.md) 2절대로 env 파일 수정 |
| SSH 접속 실패 (`HOST_UNREACHABLE`) | 별칭 미등록, Key 권한, Host Key 변경, Network·방화벽 | 아래 "SSH 접속 실패" | 아래 "SSH 접속 실패" |
| Image Architecture 불일치 (`Image Platform 불일치`) | `IMAGE_PLATFORM` 오류, 다른 Platform으로 Build | Host : `docker image inspect --format '{{.Os}}/{{.Architecture}}' bapsimlog-backend:<ver>`, `uname -m` | env 파일 `IMAGE_PLATFORM` 수정 후 **새 버전**으로 Build |
| Disk 부족 (`Disk 여유 부족`) | 이전 Image·Release 누적, Docker Log | Host : `df -Pm /opt/bapsimlog; docker system df` | `./src/deploy/cleanup.sh --env <파일>`, 그래도 부족하면 `docker image prune -a` 검토 (사용 중 Image 제외 확인) |
| Health Check 실패 (`Health 시간 초과`) | 설정 누락(필수 env·Secret), db 미기동, Migration 미적용, 외부 의존 | 아래 "Health Check 실패" | 원인 조치 또는 Rollback (release는 자동) |
| 전달 실패 (종료 코드 3) | Network 끊김, Host Disk, 권한 | `$SSH "$DEPLOY_HOST" 'df -Pm /opt/bapsimlog; ls -l /opt/bapsimlog/releases'` | 아래 "전달 실패" |
| 잠금이 남아 있음 (`DEPLOYMENT_IN_PROGRESS`) | 다른 배포 진행 중, 이전 실행 강제 종료 | 아래 "잠금이 남아 있음" | 아래 "잠금이 남아 있음" |
| `VERSION_ALREADY_DEPLOYED` | 같은 버전 재배포 | `./src/deploy/status.sh --env <파일>` | 설정만 바꾸려면 `--config-only`, 코드 변경이면 새 버전 |
| `VERIFICATION_RECORD_REQUIRED` (종료 코드 6) | Test Host 확인 기록 없음, 패키지를 다시 Build함 | `cat src/dist/<ver>/verification-test.txt; sha256sum src/dist/<ver>/*.tar.gz` | env.test 설치·확인(`verify.sh --record`)을 먼저. 다시 Build했다면 새 패키지로 env.test부터 |
| `RELEASE_VERSION_ALREADY_EXISTS` | 같은 버전 재Build | `ls src/dist/` | 새 버전 번호 사용 (기존 패키지 보존) |
| 패키지 Build 실패 | 아래 "패키지 Build 실패" | - | 아래 "패키지 Build 실패" |
| 인증서 발급 실패 (Pub) | DNS 미반영, 80/443 차단, `EDGE_SITE_ADDRESS` 오류, ACME 발급 한도 | 아래 "인증서 발급 실패" | 아래 "인증서 발급 실패" |
| Secret 재사용 검사 실패 | 다른 환경과 같은 Secret 값 | `release.sh` 출력의 Key 이름 | 해당 환경 값을 새로 발급 (값은 비교 결과에 나오지 않는다) |
| `docker-compose` `config` 오류 (Host v1) | v1이 지원하지 않는 문법 | Host : `cd /opt/bapsimlog && docker-compose -p bapsimlog -f compose.yaml config -q` | 오류 문법을 1.29.2 지원 문법으로 바꾼 새 버전 (configuration.md 1절 규칙) |

## SSH 접속 실패

1. `$SSH -v "$DEPLOY_HOST" exit 2>&1 | tail -20` 로 단계 확인.
2. `Could not resolve hostname <별칭>` → `src/config/ssh_config`에 `Host <별칭>`이 없다 → first-time-setup.md Step 1.
3. `Permission denied (publickey)` → Host `~/.ssh/authorized_keys`, 로컬 Key ACL → `Tools/setup-ssh/README.md`.
4. `REMOTE HOST IDENTIFICATION HAS CHANGED` / `Host key verification failed` → Host 재설치 등으로 Key가 바뀌었는지 Host 관리자에게 확인한 뒤에만 `ssh-keygen -f src/config/known_hosts -R <주소>` 후 다시 등록 (중간자 공격 가능성 — 확인 없이 지우지 않는다).
5. `Connection timed out` → 내부망 접속(VPN 등), Host `ufw` 규칙(first-time-setup.md Step 9) 확인.

## 전달 실패

- 같은 `release.sh`(또는 `transfer.sh`) 명령을 다시 실행한다. Host에 SHA-256이 맞는 파일이 있으면 다시 보내지 않고, 손상된 파일은 덮어쓴다.
- 반복 실패하면 Host Disk(`df`), `releases/<ver>` 쓰기 권한(소유자 = 배포 계정)을 확인한다. 서비스 영향 없음.

## Health Check 실패

```bash
$SSH "$DEPLOY_HOST" 'cd /opt/bapsimlog && (docker compose version >/dev/null 2>&1 && C="docker compose" || C=docker-compose; $C -p bapsimlog -f compose.yaml ps; $C -p bapsimlog -f compose.yaml logs --no-color --tail 100 api worker db edge)'
```

| Log 증상 | 원인 | 조치 |
|---|---|---|
| `api` 설정 오류(Key 이름만 표시) | 필수 env·Secret 누락 | `src/env.<환경>`·`.local` 보완 → 새 배포 또는 `--config-only` |
| `db` 인증 실패, Table 없음 | Migration 미적용, DB 계정 불일치 | 운영 `runbook-schema-migration.md` 먼저, `DB_*` 값 확인 |
| `edge` 재시작 반복 | Caddyfile 오류, data 디렉터리 권한(EDGE_UID) | `logs edge`, first-time-setup.md Step 5 소유자 |
| `api` `Permission denied /data/meal-photos` | data 디렉터리 소유자 | first-time-setup.md Step 5 |
| worker unhealthy | Heartbeat 없음 (Scheduler 오류) | `logs worker` |

## 잠금이 남아 있음

1. `./src/deploy/status.sh --env <파일>` → `lock=<시각> <동작> <버전>` 확인.
2. 그 시각에 다른 사람·다른 터미널이 배포 중인지 확인한다. 진행 중이면 끝날 때까지 기다린다.
3. 진행 중인 배포가 없고(이전 실행이 강제 종료됨) Container 상태가 정상이면 Host에서 강제 해제한다 (기록이 남는다) :
   ```bash
   $SSH "$DEPLOY_HOST" 'bash /opt/bapsimlog/bin/host-deploy.sh --dir /opt/bapsimlog --app bapsimlog force-unlock'
   ```
4. `pending-version`이 남아 있으면 교체 도중 중단된 것이다 → `status.sh`로 Container 버전을 확인하고, 이상하면 `rollback.sh` 또는 같은 버전 `release.sh` 재실행.

## 패키지 Build 실패

| 메시지 | 조치 |
|---|---|
| `도구 없음: trivy` 등 | 개발 환경 TASK의 도구 설치 (OQ-DEPLOY-003) |
| `*_IMAGE_DIGEST 가 비어 있거나` | `docker buildx imagetools inspect caddy:2.11.9-alpine` 등으로 Digest 확인 후 `deploy.conf`에 기록하고 Commit |
| `Commit 되지 않은 변경` | Commit 후 다시 실행 |
| 취약점 점검 실패 | 수정판이 있는 Base Image·Library로 갱신. 즉시 갱신할 수 없으면 사유·만료일을 `src/deploy/vuln-waivers`에 기록(검토 후) |
| `compose config` / `caddy validate` 실패 | 오류 줄을 고친 뒤 새 버전으로 Build |
| `회귀 테스트 실행기가 없다` | 테스트 기반 TASK 완료 전에는 실제 Build를 하지 않는다 |

## 인증서 발급 실패

1. Host : `docker-compose -p bapsimlog -f compose.yaml logs --tail 100 edge` 에서 ACME 오류 확인.
2. DNS : 개발 PC `nslookup <Pub Domain>`이 Pub Host 공인 주소인지.
3. Port : 외부에서 80·443 도달 가능한지 (`ufw status`, 클라우드 보안 그룹).
4. `EDGE_SITE_ADDRESS`가 Domain만(스킴·Port 없이) 들어 있는지.
5. 반복 실패로 ACME 발급 한도에 걸렸으면 수 시간 기다린다. 그동안 Rollback은 효과가 없다(인증서는 버전과 무관).
