#!/usr/bin/env bash
# Host Cron 등록·삭제·표시 : 점검 5분, 보안 감시 15분, 일일 보고, 매일 Backup, 주간 정리 (monitoring.md 4절)
set -Eeuo pipefail
# shellcheck source=lib/ops-common.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib/ops-common.sh"

usage() {
  cat <<'EOF2'
사용법: schedule.sh --env <env 파일> (--install | --remove | --show) [--dry-run] [--yes] [--confirm-env <환경 이름>]

하는 일: 배포 계정의 crontab에 "# BEGIN bapsimlog-ops" ~ "# END" 블록을 관리한다 (다른 줄은 유지).
  --install  운영 준비 점검(check) 통과 후 등록 : healthcheck --alert(CRON_HEALTHCHECK), security-report --alert(CRON_SECURITY_REPORT),
             security-report --daily(CRON_DAILY_REPORT), backup --label daily --alert(CRON_BACKUP), cleanup(CRON_CLEANUP)
  --remove   블록 삭제 (Host 이전·폐기, 장기 점검 시)
  --show     현재 블록과 설치될 내용 출력
주기는 src/script/operation/operation.conf. 시각은 Host 시간대 기준이다 (timedatectl로 확인).

예시:
  ./src/script/operation/schedule.sh --env env.test --install
  ./src/script/operation/schedule.sh --env env.pub --show

EOF2
  help_ops_common
}
ACTION=""
while [[ $# -gt 0 ]]; do
  common_arg "$@"; if ((COMMON_SHIFT > 0)); then shift "$COMMON_SHIFT"; continue; fi
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --install|--remove|--show) ACTION="${1#--}"; shift ;;
    *) usage >&2; die "$EXIT_USAGE" "알 수 없는 인자: $1" ;;
  esac
done
[[ -n "$ACTION" ]] || { usage >&2; die "$EXIT_USAGE" "--install, --remove, --show 중 하나"; }
ops_prepare
[[ "$ACTION" == show ]] || confirm_env_selection
check_ssh_reachable "$DEPLOY_HOST"
ops_install
case "$ACTION" in
  show) ops_remote schedule show ;;
  install)
    step "운영 준비 점검"; ops_remote check || die "$EXIT_PRECHECK" "운영 준비 점검 실패 — backup-restore.md 3.1 (Host 준비)"
    confirm_point "$DEPLOY_ENV($DEPLOY_HOST) crontab에 운영 작업 등록."
    ops_remote schedule install; ops_local_record schedule-install DONE - ;;
  remove)
    confirm_point "$DEPLOY_ENV($DEPLOY_HOST) crontab 운영 작업 삭제 — 자동 점검·Backup이 멈춘다."
    ops_remote schedule remove; ops_local_record schedule-remove DONE - ;;
esac
