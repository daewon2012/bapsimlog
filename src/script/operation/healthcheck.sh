#!/usr/bin/env bash
# 감시 항목 점검 (monitoring.md 2절) : 기준 초과 항목을 출력한다. 경고·위험이 있으면 종료 코드 4.
set -Eeuo pipefail
# shellcheck source=lib/ops-common.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib/ops-common.sh"

usage() {
  cat <<'EOF2'
사용법: healthcheck.sh --env <env 파일> [--alert] [--quiet] [--dry-run]

하는 일: Host에서 다음을 점검하고 LEVEL(OK/WARN/CRIT) ITEM VALUE CRITERIA 표를 출력한다.
  container.* (running/healthy), restart.* (하루 재시작 수), health.public (edge 경유 /health, 응답 ms),
  disk.deploy·disk.backup (%), backup.latest (나이·결과), backup.offsite, health.database, jobs.exhausted,
  jobs.pending_delayed, cleanup.needs_operator, data.orphan_rows (상세 Health), logs.errors, edge.5xx, tls.cert, deploy.lock
  --alert  위험(CRIT) 항목을 경보로 보낸다 (Host Cron이 5분마다 이 모드로 실행)
  --quiet  OK 항목은 출력하지 않는다
기준값은 src/script/operation/operation.conf. Host 밖 확인(공개 Health·인증서)은 external-check.sh.

예시:
  ./src/script/operation/healthcheck.sh --env env.test
  ./src/script/operation/healthcheck.sh --env env.pub --quiet

EOF2
  help_ops_common
}
ARGS=()
while [[ $# -gt 0 ]]; do
  common_arg "$@"; if ((COMMON_SHIFT > 0)); then shift "$COMMON_SHIFT"; continue; fi
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --alert|--quiet) ARGS+=("$1"); shift ;;
    *) usage >&2; die "$EXIT_USAGE" "알 수 없는 인자: $1" ;;
  esac
done
ops_prepare
check_ssh_reachable "$DEPLOY_HOST"
ops_install
step "점검 ($DEPLOY_ENV)"
rc=0; ops_remote healthcheck "${ARGS[@]}" || rc=$?
case "$rc" in
  0) log "점검 결과 : 모두 정상" ;;
  4) die "$EXIT_VERIFY" "경고·위험 항목 있음 — monitoring.md 2절 조치 문서로 이동" ;;
  *) die "$rc" "점검 실행 실패" ;;
esac
