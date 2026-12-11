#!/usr/bin/env bash
# Host의 현재 버전, 이전 버전, 잠금, Container 상태, 최근 배포 기록 조회 (변경 없음)
set -Eeuo pipefail
# shellcheck source=lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"

usage() {
  cat <<'EOF2'
사용법: status.sh --env <env 파일> [--history <n>] [--dry-run]

하는 일: current-version, previous-version, pending-version, 잠금, Compose ps, 배포 기록 마지막 n줄(기본 10) 출력.
         Host를 바꾸지 않으므로 확인 지점이 없다.

예시:
  ./src/deploy/status.sh --env env.test
  ./src/deploy/status.sh --env env.pub --history 30

EOF2
  help_common
}
HISTORY=10
while [[ $# -gt 0 ]]; do
  common_arg "$@"; if ((COMMON_SHIFT > 0)); then shift "$COMMON_SHIFT"; continue; fi
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --history) [[ "${2:-}" =~ ^[0-9]+$ ]] || die "$EXIT_USAGE" "--history 숫자 필요"; HISTORY="$2"; shift 2 ;;
    *) usage >&2; die "$EXIT_USAGE" "알 수 없는 인자: $1" ;;
  esac
done
load_deploy_conf
load_target_env
print_target
check_ssh_reachable "$DEPLOY_HOST"
step "상태"
remote "$DEPLOY_HOST" "$DEPLOY_DIR" state
step "배포 기록 (time run action env version result operator detail)"
remote "$DEPLOY_HOST" "$DEPLOY_DIR" history "$HISTORY"
