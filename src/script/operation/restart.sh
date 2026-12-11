#!/usr/bin/env bash
# 서비스 재시작 (전체 또는 서비스 지정). .env를 다시 읽지 않는다 (설정 변경은 release.sh --config-only).
set -Eeuo pipefail
# shellcheck source=lib/ops-common.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib/ops-common.sh"

usage() {
  cat <<'EOF2'
사용법: restart.sh --env <env 파일> [--service <edge|api|worker|db>]... [--dry-run] [--yes] [--confirm-env <환경 이름>]

하는 일: 배포 잠금 → 확인 지점 → 재시작 → Health 대기 → 기록.
  서비스 지정 : docker compose restart <서비스> (해당 서비스만 수 초 중단, db 재시작은 api·worker 요청 실패 수 초)
  전체        : edge → api·worker → db 순서로 중지 후 의존 순서로 기동 (중단 약 1분)

예시:
  ./src/script/operation/restart.sh --env env.test --service worker
  ./src/script/operation/restart.sh --env env.pub

EOF2
  help_ops_common
}
SERVICES=()
while [[ $# -gt 0 ]]; do
  common_arg "$@"; if ((COMMON_SHIFT > 0)); then shift "$COMMON_SHIFT"; continue; fi
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --service) [[ -n "${2:-}" ]] || die "$EXIT_USAGE" "--service 값 필요"; SERVICES+=("$2"); shift 2 ;;
    *) usage >&2; die "$EXIT_USAGE" "알 수 없는 인자: $1" ;;
  esac
done
((${#SERVICES[@]} == 0)) || valid_services "${SERVICES[@]}"
ops_prepare
confirm_env_selection
check_ssh_reachable "$DEPLOY_HOST"
ops_install
acquire_lock restart -
confirm_point "$DEPLOY_ENV($DEPLOY_HOST) 재시작 : ${SERVICES[*]:-전체} — 서비스 중단 있음."
ops_remote restart "${SERVICES[@]}"
ops_remote wait-health "$HEALTH_TIMEOUT_SECONDS" "$HEALTH_INTERVAL_SECONDS" \
  || { ops_local_record restart FAILED "${SERVICES[*]:-all}"; die "$EXIT_VERIFY" "Health 시간 초과 — incident-response.md#반복-재시작"; }
ops_local_record restart DONE "${SERVICES[*]:-all}"
step "완료 : 재시작 ($DEPLOY_ENV)"
