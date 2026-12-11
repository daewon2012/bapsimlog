#!/usr/bin/env bash
# 서비스 기동 (전체 또는 서비스 지정). 이미 실행 중인 Container는 바꾸지 않는다 (up -d --no-recreate).
set -Eeuo pipefail
# shellcheck source=lib/ops-common.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib/ops-common.sh"

usage() {
  cat <<'EOF2'
사용법: start.sh --env <env 파일> [--service <edge|api|worker|db>]... [--dry-run] [--yes] [--confirm-env <환경 이름>]

하는 일: 배포 잠금 획득 → docker compose up -d --no-recreate [서비스] (의존 순서 db → api·worker → edge)
         → Health 대기(HEALTH_TIMEOUT_SECONDS) → 기록. 서비스를 지정하지 않으면 전체.
         설정(.env)을 바꾼 뒤 적용하려면 이 Script가 아니라 release.sh --config-only (runbook-config-change.md).

예시:
  ./src/script/operation/start.sh --env env.test
  ./src/script/operation/start.sh --env env.pub --service edge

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
acquire_lock start -
step "기동 : ${SERVICES[*]:-전체}"
ops_remote start "${SERVICES[@]}"
step "Health 대기 (최대 ${HEALTH_TIMEOUT_SECONDS}s)"
ops_remote wait-health "$HEALTH_TIMEOUT_SECONDS" "$HEALTH_INTERVAL_SECONDS" "${SERVICES[@]}" \
  || { ops_local_record start FAILED "${SERVICES[*]:-all} health timeout"; die "$EXIT_VERIFY" "Health 시간 초과 — incident-response.md#서비스-기동-실패"; }
ops_local_record start DONE "${SERVICES[*]:-all}"
step "완료 : 기동 ($DEPLOY_ENV)"
