#!/usr/bin/env bash
# 보관 정책에 따른 정리 : 만료 Backup, 사용하지 않는 Image(dangling), 운영 Log 회전 (maintenance.md)
set -Eeuo pipefail
# shellcheck source=lib/ops-common.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib/ops-common.sh"

usage() {
  cat <<'EOF2'
사용법: cleanup.sh --env <env 파일> [--backups] [--images] [--logs] [--dry-run] [--yes] [--confirm-env <환경 이름>]

하는 일 (옵션이 없으면 모두):
  --backups  BACKUP_RETENTION_DAYS(14일) 초과 Backup 삭제 (최근 1개 유지), 중단된 *.partial 삭제
  --images   dangling Image 삭제 (docker image prune -f). Release Image·패키지 정리는 src/deploy/cleanup.sh
  --logs     경보 상태 파일(2일), ops-cron.log·alerts.log 회전(10MB), 남은 복원 작업 디렉터리 삭제
서비스 영향 없음. Container Log는 Docker json-file 회전(10MB × 5)이 자동 정리한다.

예시:
  ./src/script/operation/cleanup.sh --env env.test --dry-run
  ./src/script/operation/cleanup.sh --env env.pub --backups

EOF2
  help_ops_common
}
ARGS=()
while [[ $# -gt 0 ]]; do
  common_arg "$@"; if ((COMMON_SHIFT > 0)); then shift "$COMMON_SHIFT"; continue; fi
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --backups|--images|--logs) ARGS+=("$1"); shift ;;
    *) usage >&2; die "$EXIT_USAGE" "알 수 없는 인자: $1" ;;
  esac
done
ops_prepare
confirm_env_selection
check_ssh_reachable "$DEPLOY_HOST"
ops_install
confirm_point "$DEPLOY_ENV($DEPLOY_HOST) 정리 : ${ARGS[*]:-전체} (서비스 영향 없음)."
ops_remote cleanup "${ARGS[@]}"
ops_local_record cleanup DONE "${ARGS[*]:-all}"
