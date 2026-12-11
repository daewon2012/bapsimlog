#!/usr/bin/env bash
# 보관 개수(deploy.conf KEEP_RELEASES)를 넘는 Release 패키지·backend Image 정리.
# current-version, previous-version은 지우지 않는다.
set -Eeuo pipefail
# shellcheck source=lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"

usage() {
  cat <<'EOF2'
사용법: cleanup.sh --env <env 파일> [--keep <n>] [--local] [--dry-run] [--yes] [--confirm-env <환경 이름>]

하는 일:
  Host : {DEPLOY_DIR}/releases/ 중 최근 n개(기본 KEEP_RELEASES)와 current·previous를 남기고 삭제, 해당 backend Image 삭제
  --local : 개발 PC src/dist/ 중 최근 n개 버전(Semantic Version 순)만 남긴다 (Host는 건드리지 않음)

예시:
  ./src/deploy/cleanup.sh --env env.test
  ./src/deploy/cleanup.sh --env env.test --local --keep 5 --dry-run

EOF2
  help_common
}
KEEP=""; LOCAL=0
while [[ $# -gt 0 ]]; do
  common_arg "$@"; if ((COMMON_SHIFT > 0)); then shift "$COMMON_SHIFT"; continue; fi
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --keep) [[ "${2:-}" =~ ^[1-9][0-9]*$ ]] || die "$EXIT_USAGE" "--keep 1 이상 숫자"; KEEP="$2"; shift 2 ;;
    --local) LOCAL=1; shift ;;
    *) usage >&2; die "$EXIT_USAGE" "알 수 없는 인자: $1" ;;
  esac
done
load_deploy_conf
load_target_env
KEEP="${KEEP:-$KEEP_RELEASES}"
print_target

if [[ "$LOCAL" == 1 ]]; then
  step "개발 PC src/dist/ 정리 (최근 $KEEP개 유지)"
  [[ -d "$DIST_ROOT" ]] || { log "src/dist/ 없음"; exit 0; }
  mapfile -t versions < <(ls -1 "$DIST_ROOT" | grep -E '^[0-9]+\.[0-9]+\.[0-9]+' | sort -V -r)
  for ((i = KEEP; i < ${#versions[@]}; i++)); do run rm -rf "$DIST_ROOT/${versions[$i]}"; log "삭제 ${versions[$i]}"; done
  log "유지: ${versions[*]:0:$KEEP}"
  exit 0
fi

confirm_env_selection
check_ssh_reachable "$DEPLOY_HOST"
install_host_script "$DEPLOY_HOST" "$DEPLOY_DIR" || die "$EXIT_PRECHECK" "host-deploy.sh 설치 실패"
acquire_lock cleanup -
confirm_point "$DEPLOY_ENV($DEPLOY_HOST)의 오래된 Release를 정리한다 (서비스 영향 없음)."
remote "$DEPLOY_HOST" "$DEPLOY_DIR" cleanup "$KEEP"
