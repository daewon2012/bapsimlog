#!/usr/bin/env bash
# 되돌리기 (docs/deploy/rollback-runbook.md). Host의 previous-version으로 Container를 교체한다.
# Database는 되돌리지 않는다. 현재 버전 패키지가 RollbackCompatible=no 이면 중단한다 (ROLLBACK_INCOMPATIBLE).
set -Eeuo pipefail
# shellcheck source=lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"

usage() {
  cat <<'EOF2'
사용법: rollback.sh --env <env 파일> [--config] [--dry-run] [--yes] [--confirm-env <환경 이름>]

하는 일:
  1. env 파일로 대상 결정·출력, pub·stage는 환경 이름 확인
  2. Host 접속·잠금
  3. 되돌릴 버전 확인 : previous-version 존재, Host에 Release 보관, Database 호환(RollbackCompatible)
  4. 확인 지점 → previous-version Image로 Container 교체 (서비스 영향 있음)
  5. Health 대기 → 배포 후 확인 → current-version 갱신, 되돌리기 기록
  Secret·.env는 바꾸지 않는다 (APP_VERSION만 변경).
  --config : 버전은 그대로 두고 직전 설정(.env.prev, secrets/*.prev)으로 되돌린 뒤 재기동한다
             (release.sh --config-only 실패 시, rollback-runbook.md 4절 R-설정).

예시:
  ./src/deploy/rollback.sh --env env.test
  ./src/deploy/rollback.sh --env env.pub                          # 환경 이름 pub 입력 요구
  ./src/deploy/rollback.sh --env env.pub --yes --confirm-env pub
  ./src/deploy/rollback.sh --env env.test --dry-run
  ./src/deploy/rollback.sh --env env.test --config

EOF2
  help_common
}

CONFIG_MODE=0
while [[ $# -gt 0 ]]; do
  common_arg "$@"; if ((COMMON_SHIFT > 0)); then shift "$COMMON_SHIFT"; continue; fi
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --config) CONFIG_MODE=1; shift ;;
    *) usage >&2; die "$EXIT_USAGE" "알 수 없는 인자: $1 (되돌릴 버전은 Host의 previous-version으로 정해진다)" ;;
  esac
done

load_deploy_conf
load_target_env
require_local_tools "$SSH_BIN"
step "되돌리기 대상"
print_target
confirm_env_selection
OPERATOR="$(operator_name)"

step "Step 1. Host 접속 확인"
check_ssh_reachable "$DEPLOY_HOST"
install_host_script "$DEPLOY_HOST" "$DEPLOY_DIR" || die "$EXIT_PRECHECK" "host-deploy.sh 설치 실패"
acquire_lock rollback -

if [[ "$CONFIG_MODE" == 1 ]]; then
  CURRENT="$(remote "$DEPLOY_HOST" "$DEPLOY_DIR" state | awk -F= '/current-version=/{print $2}' | tr -d '\r')"
  [[ "$DRY_RUN" == 1 ]] && CURRENT="${CURRENT:-<current-version>}"
  confirm_point "$DEPLOY_ENV($DEPLOY_HOST)의 설정·Secret을 직전 값(.env.prev, *.prev)으로 되돌리고 재기동한다 (서비스 영향 있음)."
  step "설정 되돌리기 (서비스 영향 있음)"
  remote "$DEPLOY_HOST" "$DEPLOY_DIR" restore-config \
    && remote "$DEPLOY_HOST" "$DEPLOY_DIR" wait-health "$HEALTH_TIMEOUT_SECONDS" "$HEALTH_INTERVAL_SECONDS" \
    && remote "$DEPLOY_HOST" "$DEPLOY_DIR" verify "$CURRENT" "$LOG_CHECK_MINUTES" \
    || { remote "$DEPLOY_HOST" "$DEPLOY_DIR" record-fail "$CURRENT" "$DEPLOY_ENV" "$OPERATOR" config-rollback FAILED || true
         die "$EXIT_VERIFY" "설정 되돌리기 실패. 운영 장애 대응 절차로 넘긴다."; }
  remote "$DEPLOY_HOST" "$DEPLOY_DIR" commit "$CURRENT" "$DEPLOY_ENV" "$OPERATOR" config-rollback
  step "완료 : $DEPLOY_ENV 설정 되돌리기 ($CURRENT)"
  exit "$EXIT_OK"
fi

step "Step 2. 되돌릴 버전 확인"
CHECK="$(remote "$DEPLOY_HOST" "$DEPLOY_DIR" rollback-check)" || { printf '%s\n' "$CHECK"; die "$EXIT_STATE" "되돌릴 수 없다 (NO_PREVIOUS_VERSION 또는 ROLLBACK_INCOMPATIBLE). 아무것도 바꾸지 않았다."; }
printf '%s\n' "$CHECK"
TARGET="$(printf '%s\n' "$CHECK" | awk -F= '/ROLLBACK_TARGET=/{print $2}' | tr -d '\r')"
CURRENT="$(printf '%s\n' "$CHECK" | sed -n 's/.*current-version=\([^ ]*\).*/\1/p' | tr -d '\r')"
if [[ "$DRY_RUN" == 1 ]]; then TARGET="${TARGET:-<previous-version>}"; CURRENT="${CURRENT:-<current-version>}"; fi

step "Step 3. 확인 지점"
confirm_point "$DEPLOY_ENV($DEPLOY_HOST)를 $CURRENT → $TARGET 으로 되돌린다 (서비스 영향 있음, Database는 그대로)."

step "Step 4. Container 교체 (서비스 영향 있음)"
FAILED=""
remote "$DEPLOY_HOST" "$DEPLOY_DIR" rollback || FAILED="ROLLBACK_SWITCH_FAILED"
[[ -n "$FAILED" ]] || remote "$DEPLOY_HOST" "$DEPLOY_DIR" wait-health "$HEALTH_TIMEOUT_SECONDS" "$HEALTH_INTERVAL_SECONDS" || FAILED="HEALTH_TIMEOUT"
[[ -n "$FAILED" ]] || remote "$DEPLOY_HOST" "$DEPLOY_DIR" verify "$TARGET" "$LOG_CHECK_MINUTES" || FAILED="VERIFICATION_FAILED"
if [[ -n "$FAILED" ]]; then
  remote "$DEPLOY_HOST" "$DEPLOY_DIR" record-fail "$TARGET" "$DEPLOY_ENV" "$OPERATOR" rollback "$FAILED" || true
  die "$EXIT_VERIFY" "$FAILED: 되돌리기 실패. 운영 장애 대응 절차로 넘긴다 (rollback-runbook.md '되돌리기 실패')."
fi

step "Step 5. 기록"
remote "$DEPLOY_HOST" "$DEPLOY_DIR" commit "$TARGET" "$DEPLOY_ENV" "$OPERATOR" rollback
step "완료 : $DEPLOY_ENV $CURRENT → $TARGET 되돌리기"
exit "$EXIT_OK"
