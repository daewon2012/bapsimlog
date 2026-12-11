#!/usr/bin/env bash
# 배포 후 확인 (docs/deploy/verification.md, UC-OPS-004). Test Host 통과 시 --record로 Verification Record를 남긴다.
set -Eeuo pipefail
# shellcheck source=lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"

usage() {
  cat <<'EOF2'
사용법: verify.sh --env <env 파일> <APP_VERSION> [--record] [--manual-smoke-ok] [--dry-run]

하는 일:
  1. Container 상태·Health, 동작 버전, /health(edge 경유), 게시 Port(edge만), 최근 Log 오류 확인 (Host)
  2. 대표 기능 확인 : src/tests/smoke/deploy-smoke.sh 가 있으면 실행 (테스트 설계 TASK-00000013에서 작성)
     없으면 verification.md 3절 수동 확인 후 --manual-smoke-ok 로 결과를 알린다
  3. --record (env.test만) : 모든 항목 통과 시 Test Host {DEPLOY_DIR}/verified/<APP_VERSION>에
     버전·패키지 SHA-256·확인 일시를 기록하고 src/dist/<APP_VERSION>/verification-test.txt 사본을 남긴다

예시:
  ./src/deploy/verify.sh --env env.test 1.4.2
  ./src/deploy/verify.sh --env env.test 1.4.2 --record --manual-smoke-ok
  ./src/deploy/verify.sh --env env.pub 1.4.2

EOF2
  help_common
}

VERSION=""; RECORD=0; MANUAL_SMOKE=0
while [[ $# -gt 0 ]]; do
  common_arg "$@"; if ((COMMON_SHIFT > 0)); then shift "$COMMON_SHIFT"; continue; fi
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --record) RECORD=1; shift ;;
    --manual-smoke-ok) MANUAL_SMOKE=1; shift ;;
    -*) usage >&2; die "$EXIT_USAGE" "알 수 없는 옵션: $1" ;;
    *) [[ -z "$VERSION" ]] || die "$EXIT_USAGE" "버전은 하나만 지정한다"; VERSION="$1"; shift ;;
  esac
done

load_deploy_conf
load_target_env
require_version "$VERSION"
[[ "$RECORD" == 0 || "$DEPLOY_ENV" == test ]] || die "$EXIT_ENV" "--record는 env.test(Test Host)에서만 쓴다."
step "배포 후 확인"
print_target "$VERSION"

check_ssh_reachable "$DEPLOY_HOST"
step "1. 자동 확인 (Host)"
remote "$DEPLOY_HOST" "$DEPLOY_DIR" verify "$VERSION" "$LOG_CHECK_MINUTES" || die "$EXIT_VERIFY" "VERIFICATION_FAILED: 실패 항목을 verification.md 기준으로 조치한다 (배포 직후이면 rollback-runbook.md)."

step "2. 대표 기능 확인"
SMOKE="$SRC_DIR/tests/smoke/deploy-smoke.sh"
SMOKE_OK=0
if [[ -f "$SMOKE" ]]; then
  if run bash "$SMOKE" --env "$ENV_PATH" --version "$VERSION"; then SMOKE_OK=1; else die "$EXIT_VERIFY" "VERIFICATION_FAILED: 대표 기능 확인 실패"; fi
elif [[ "$MANUAL_SMOKE" == 1 ]]; then
  log "대표 기능 : Operator 수동 확인 통과 (--manual-smoke-ok)"; SMOKE_OK=1
else
  warn "대표 기능 자동 확인 Script가 없다 ($SMOKE). verification.md 3절을 수동으로 확인한다."
fi

if [[ "$RECORD" == 1 ]]; then
  step "3. Verification Record 기록 (Test Host)"
  [[ "$SMOKE_OK" == 1 ]] || die "$EXIT_VERIFY" "대표 기능 확인 결과가 없어 기록하지 않는다 (--manual-smoke-ok 또는 smoke Script)."
  check_local_package "$VERSION"
  OUT="$(dist_dir "$VERSION")/verification-test.txt"
  if [[ "$DRY_RUN" == 1 ]]; then
    remote "$DEPLOY_HOST" "$DEPLOY_DIR" record-verified "$VERSION" "<package-sha256>"
    log "[dry-run] 사본 저장: $OUT"
  else
    remote "$DEPLOY_HOST" "$DEPLOY_DIR" record-verified "$VERSION" "$PACKAGE_SHA" > "$OUT.tmp" || die "$EXIT_STATE" "기록 실패"
    grep -v '^\[host' "$OUT.tmp" > "$OUT"; rm -f "$OUT.tmp"
    log "Verification Record 기록 완료 ($OUT)"
  fi
fi
step "확인 완료 : $DEPLOY_ENV $VERSION"
exit "$EXIT_OK"
