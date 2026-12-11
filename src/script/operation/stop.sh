#!/usr/bin/env bash
# 서비스 중지 (전체 또는 서비스 지정). 서비스 중단이 있으므로 확인 지점이 있다.
set -Eeuo pipefail
# shellcheck source=lib/ops-common.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib/ops-common.sh"

usage() {
  cat <<'EOF2'
사용법: stop.sh --env <env 파일> [--service <edge|api|worker|db>]... [--down] [--dry-run] [--yes] [--confirm-env <환경 이름>]

하는 일: 배포 잠금 획득 → 확인 지점 → 중지. 전체 중지 순서 : edge(외부 차단) → api·worker → db.
  --service  지정한 서비스만 중지 (예: --service edge = 외부 접속만 차단, 점검 공지용)
  --down     전체 중지 후 Container·Network 삭제 (data/ 영속 데이터는 유지). Host 이전·Docker 갱신 전
--yes 없이 비대화형으로 실행하면 확인 지점에서 중단한다 (종료 코드 8).

예시:
  ./src/script/operation/stop.sh --env env.test
  ./src/script/operation/stop.sh --env env.pub --service edge

EOF2
  help_ops_common
}
SERVICES=(); DOWN=()
while [[ $# -gt 0 ]]; do
  common_arg "$@"; if ((COMMON_SHIFT > 0)); then shift "$COMMON_SHIFT"; continue; fi
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --service) [[ -n "${2:-}" ]] || die "$EXIT_USAGE" "--service 값 필요"; SERVICES+=("$2"); shift 2 ;;
    --down) DOWN=(--down); shift ;;
    *) usage >&2; die "$EXIT_USAGE" "알 수 없는 인자: $1" ;;
  esac
done
((${#SERVICES[@]} == 0)) || valid_services "${SERVICES[@]}"
((${#SERVICES[@]} == 0 || ${#DOWN[@]} == 0)) || die "$EXIT_USAGE" "--down은 전체 중지에서만 쓴다"
ops_prepare
confirm_env_selection
check_ssh_reachable "$DEPLOY_HOST"
ops_install
acquire_lock stop -
confirm_point "$DEPLOY_ENV($DEPLOY_HOST) 서비스 중지 : ${SERVICES[*]:-전체}${DOWN[*]:+ (down)} — 서비스 중단."
ops_remote stop "${DOWN[@]}" "${SERVICES[@]}"
ops_local_record stop DONE "${SERVICES[*]:-all}${DOWN[*]:+ down}"
step "완료 : 중지 ($DEPLOY_ENV). 다시 열려면 start.sh"
