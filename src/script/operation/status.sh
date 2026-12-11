#!/usr/bin/env bash
# 서비스 상태 조회 : 버전, 잠금, Container 상태·Health·재시작 수, 자원 사용량, Disk, 데이터 용량, Migration Revision, 최근 Backup (변경 없음)
set -Eeuo pipefail
# shellcheck source=lib/ops-common.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib/ops-common.sh"

usage() {
  cat <<'EOF2'
사용법: status.sh --env <env 파일> [--check] [--dry-run]

하는 일: Host의 current-version·previous-version, 잠금, Compose 서비스별 상태(STATUS·HEALTH·RESTARTS),
         CPU·Memory, Disk 사용률(DEPLOY_DIR·OPS_BACKUP_DIR), Database·Meal Photo 용량, Migration Revision, 최근 Backup.
  --check   운영 준비 점검도 함께 한다 (age·openssl·crontab, Backup 디렉터리, 공개 Key, Cron 설치 여부)
Host를 바꾸지 않는다 (host-ops.sh·ops.env 사본 갱신만).

예시:
  ./src/script/operation/status.sh --env env.test
  ./src/script/operation/status.sh --env env.pub --check

EOF2
  help_ops_common
}
CHECK=0
while [[ $# -gt 0 ]]; do
  common_arg "$@"; if ((COMMON_SHIFT > 0)); then shift "$COMMON_SHIFT"; continue; fi
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --check) CHECK=1; shift ;;
    *) usage >&2; die "$EXIT_USAGE" "알 수 없는 인자: $1" ;;
  esac
done
ops_prepare
check_ssh_reachable "$DEPLOY_HOST"
ops_install
step "상태 ($DEPLOY_ENV)"
ops_remote status
if [[ "$CHECK" == 1 ]]; then step "운영 준비 점검"; ops_remote check; fi
