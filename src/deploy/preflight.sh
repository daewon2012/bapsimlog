#!/usr/bin/env bash
# 배포 전 사전 점검 : 개발 PC 도구, SSH 설정·접속, Host Docker·Compose·Disk, (선택) 패키지.
# --init 은 최초 준비에서 {DEPLOY_DIR} 하위 구조를 만든다 (first-time-setup.md Step 5).
set -Eeuo pipefail
# shellcheck source=lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"

usage() {
  cat <<'EOF2'
사용법: preflight.sh --env <env 파일> [<APP_VERSION>] [--init] [--dry-run] [--yes] [--confirm-env <환경 이름>]

하는 일:
  1. 개발 PC 도구 (ssh, scp, sha256sum, tar), src/config/ssh_config, deploy.conf, env 파일 배포 대상 영역
  2. SSH 접속 (BatchMode, Host Key 고정)
  3. Host 점검 : OS, CPU, Docker 권한, Compose v1/v2, curl·sha256sum·tar, DEPLOY_DIR 쓰기, Disk 여유(MIN_FREE_DISK_MB)
  4. <APP_VERSION>을 주면 src/dist/<APP_VERSION>/ 패키지 무결성·Platform 확인
  --init : {DEPLOY_DIR}/ 아래 bin, releases, logs, verified, secrets(700), data/* 생성 (DEPLOY_DIR 자체는 미리 있어야 함)

예시:
  ./src/deploy/preflight.sh --env env.test
  ./src/deploy/preflight.sh --env env.test --init
  ./src/deploy/preflight.sh --env env.test 1.4.2 --dry-run

EOF2
  help_common
}
VERSION=""; INIT=0
while [[ $# -gt 0 ]]; do
  common_arg "$@"; if ((COMMON_SHIFT > 0)); then shift "$COMMON_SHIFT"; continue; fi
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --init) INIT=1; shift ;;
    -*) usage >&2; die "$EXIT_USAGE" "알 수 없는 옵션: $1" ;;
    *) VERSION="$1"; shift ;;
  esac
done
load_deploy_conf
load_target_env
[[ -z "$VERSION" ]] || require_version "$VERSION"
step "사전 점검"
print_target "$VERSION"
require_local_tools sha256sum awk tar "$SSH_BIN" "$SCP_BIN"
log "개발 PC 도구 OK (ssh=$SSH_BIN)"
[[ -f "$SSH_CONFIG" ]] || die "$EXIT_PRECHECK" "SSH 설정이 없다: $SSH_CONFIG"
check_ssh_reachable "$DEPLOY_HOST"
if [[ "$INIT" == 1 ]]; then
  confirm_env_selection
  step "DEPLOY_DIR 구조 생성"
  remote "$DEPLOY_HOST" "$DEPLOY_DIR" init || die "$EXIT_PRECHECK" "디렉터리 생성 실패 (DEPLOY_DIR 소유자·권한 확인, first-time-setup.md Step 4)"
fi
remote "$DEPLOY_HOST" "$DEPLOY_DIR" check "$MIN_FREE_DISK_MB" || die "$EXIT_PRECHECK" "Host 점검 실패"
if [[ -n "$VERSION" ]]; then check_local_package "$VERSION"; fi
step "사전 점검 통과"
