#!/usr/bin/env bash
# 정기 배포 (docs/deploy/release-runbook.md). 개발 PC Git Bash에서 실행한다.
# preflight → 패키지 확인 → (pub·stage) 승격 확인 → 잠금 → 전달 → 적재 → 설정 전달 → 확인 지점 → 교체 → Health → 확인 → 기록 → 정리
# 패키지는 Build하지 않는다 (build-package.ps1로 먼저 만든다). DB Migration은 하지 않는다 (운영 runbook-schema-migration.md).
set -Eeuo pipefail
# shellcheck source=lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"

usage() {
  cat <<'EOF'
사용법: release.sh --env <env 파일> <APP_VERSION> [--dry-run] [--yes] [--confirm-env <환경 이름>]
                   [--no-auto-rollback] [--skip-cleanup]
        release.sh --env <env 파일> --config-only [--dry-run] [--yes] [--confirm-env <환경 이름>]

하는 일:
  1. env 파일로 대상(DEPLOY_ENV, DEPLOY_HOST, DEPLOY_DIR)을 정하고 출력, pub·stage는 환경 이름 확인
  2. src/dist/<APP_VERSION>/ 패키지를 sha256sums.txt로 확인, IMAGE_PLATFORM 일치 확인
  3. env.pub / env.stage : Test Host의 Verification Record와 패키지 SHA-256 대조
  4. Secret 파일(env.<환경>.local) 필수 Key·환경 간 재사용 검사 (값 출력 안 함)
  5. Host 사전 점검 (Docker, Compose v1/v2, Disk), Host 잠금
  6. 패키지 전달(scp) → Host SHA-256 확인 → Image 적재 → Platform 확인
  7. .env(Application 영역)와 서비스별 Secret 파일 전달 (표준 입력)
  8. 확인 지점 → Container 교체 (서비스 영향 있음) → Health 대기 → 배포 후 확인
  9. 성공: current-version 갱신·기록, 보관 개수 초과 Release 정리
     실패: 직전 버전으로 자동 Rollback (종료 코드 4)

옵션:
  --config-only, --secrets-only  운영 중 버전 그대로 .env·Secret만 다시 배치하고 재기동 (설정 변경·Secret 교체)
  --no-auto-rollback             확인 실패 시 자동 Rollback하지 않는다 (진단용, Test Host에서만 권장)
  --skip-cleanup                 성공 후 Release 정리를 하지 않는다

예시:
  ./src/deploy/release.sh --env env.test 1.4.2
  ./src/deploy/release.sh --env env.pub 1.4.2                       # 환경 이름 pub 입력 요구
  ./src/deploy/release.sh --env env.pub 1.4.2 --yes --confirm-env pub
  ./src/deploy/release.sh --env env.test 1.4.2 --dry-run
  ./src/deploy/release.sh --env env.pub --config-only

EOF
  help_common
}

VERSION=""; CONFIG_ONLY=0; AUTO_ROLLBACK=1; SKIP_CLEANUP=0
while [[ $# -gt 0 ]]; do
  common_arg "$@"; if ((COMMON_SHIFT > 0)); then shift "$COMMON_SHIFT"; continue; fi
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --config-only|--secrets-only) CONFIG_ONLY=1; shift ;;
    --no-auto-rollback) AUTO_ROLLBACK=0; shift ;;
    --skip-cleanup) SKIP_CLEANUP=1; shift ;;
    -*) usage >&2; die "$EXIT_USAGE" "알 수 없는 옵션: $1" ;;
    *) [[ -z "$VERSION" ]] || die "$EXIT_USAGE" "버전은 하나만 지정한다"; VERSION="$1"; shift ;;
  esac
done

load_deploy_conf
load_target_env
if [[ "$CONFIG_ONLY" == 1 ]]; then
  [[ -z "$VERSION" ]] || die "$EXIT_USAGE" "--config-only는 버전을 받지 않는다 (운영 중 버전 사용)"
else
  require_version "$VERSION"
fi
require_local_tools sha256sum awk tar "$SSH_BIN" "$SCP_BIN"

step "배포 대상 ($([[ $CONFIG_ONLY == 1 ]] && echo 설정만 재배치 || echo 정기 배포))"
print_target "$VERSION"
confirm_env_selection
OPERATOR="$(operator_name)"

# ------------------------------------------------------------ 설정만 재배치
if [[ "$CONFIG_ONLY" == 1 ]]; then
  check_local_secrets
  check_secret_reuse
  host_preflight
  acquire_lock config -
  CURRENT="$(remote "$DEPLOY_HOST" "$DEPLOY_DIR" state | awk -F= '/current-version=/{print $2}')"
  [[ "$DRY_RUN" == 1 ]] && CURRENT="${CURRENT:-<current-version>}"
  [[ -n "$CURRENT" ]] || die "$EXIT_STATE" "운영 중인 버전이 없다. 먼저 release를 실행한다."
  push_config "$CURRENT"
  confirm_point "$DEPLOY_ENV($DEPLOY_HOST)의 설정·Secret을 교체하고 재기동한다 (서비스 영향 있음, 수십 초)."
  step "설정 교체·재기동 (서비스 영향 있음)"
  remote "$DEPLOY_HOST" "$DEPLOY_DIR" activate-config || die "$EXIT_VERIFY" "재기동 실패 — rollback.sh --env <파일> --config (rollback-runbook.md 4절)"
  remote "$DEPLOY_HOST" "$DEPLOY_DIR" wait-health "$HEALTH_TIMEOUT_SECONDS" "$HEALTH_INTERVAL_SECONDS" \
    && remote "$DEPLOY_HOST" "$DEPLOY_DIR" verify "$CURRENT" "$LOG_CHECK_MINUTES" \
    || { remote "$DEPLOY_HOST" "$DEPLOY_DIR" record-fail "$CURRENT" "$DEPLOY_ENV" "$OPERATOR" config VERIFICATION_FAILED || true
         die "$EXIT_VERIFY" "설정 변경 후 확인 실패 — rollback.sh --env <파일> --config 로 직전 설정을 복원한다 (rollback-runbook.md 4절)"; }
  remote "$DEPLOY_HOST" "$DEPLOY_DIR" commit "$CURRENT" "$DEPLOY_ENV" "$OPERATOR" config
  step "완료 : 설정 재배치 ($DEPLOY_ENV, $CURRENT)"
  exit "$EXIT_OK"
fi

# ------------------------------------------------------------ 정기 배포
step "Step 1. 배포할 버전 정보"
if [[ -f "$(dist_dir "$VERSION")/$(package_name "$VERSION")" ]]; then
  tar -xzOf "$(dist_dir "$VERSION")/$(package_name "$VERSION")" --wildcards '*/VERSION' 2>/dev/null | sed 's/^/  /' || warn "VERSION 파일을 읽지 못했다"
else
  log "(패키지 없음 — Step 2에서 확인)"
fi

step "Step 2. 패키지 확인 (sha256sums.txt, Platform $IMAGE_PLATFORM)"
check_local_package "$VERSION"

if [[ "$DEPLOY_ENV" == pub || "$DEPLOY_ENV" == stage ]]; then
  verify_promotion "$VERSION"
fi

step "Step 3. Secret 파일 확인"
check_local_secrets
check_secret_reuse

host_preflight
acquire_lock deploy "$VERSION"

step "Step 4. Host 상태 확인"
STATE="$(remote "$DEPLOY_HOST" "$DEPLOY_DIR" state || true)"
printf '%s\n' "$STATE"
CURRENT="$(printf '%s\n' "$STATE" | awk -F= '/current-version=/{print $2}' | tr -d '\r')"
[[ "$CURRENT" == "$VERSION" ]] && die "$EXIT_STATE" "VERSION_ALREADY_DEPLOYED: $VERSION 이(가) 이미 운영 중이다. 설정만 바꾸려면 --config-only."

transfer_package "$VERSION"

step "Step 5. Image 적재·Platform 확인 (서비스 영향 없음)"
remote "$DEPLOY_HOST" "$DEPLOY_DIR" install "$VERSION" "$(package_name "$VERSION")" "$IMAGE_PLATFORM" \
  || die "$EXIT_PACKAGE" "Host 설치 준비 실패 (무결성·Image·Platform). 서비스 영향 없음."

push_config "$VERSION"

step "Step 6. 확인 지점"
confirm_point "$DEPLOY_ENV($DEPLOY_HOST) Container를 ${CURRENT:-없음} → $VERSION 으로 교체한다 (서비스 영향 있음, 예상 중단 1분 이내)."

step "Step 7. Container 교체 (서비스 영향 있음)"
FAILED_REASON=""
remote "$DEPLOY_HOST" "$DEPLOY_DIR" activate "$VERSION" || FAILED_REASON="ACTIVATE_FAILED"

if [[ -z "$FAILED_REASON" ]]; then
  step "Step 8. Health 대기 (최대 ${HEALTH_TIMEOUT_SECONDS}s)"
  remote "$DEPLOY_HOST" "$DEPLOY_DIR" wait-health "$HEALTH_TIMEOUT_SECONDS" "$HEALTH_INTERVAL_SECONDS" || FAILED_REASON="HEALTH_TIMEOUT"
fi
if [[ -z "$FAILED_REASON" ]]; then
  step "Step 9. 배포 후 확인 (verification.md 자동 항목)"
  remote "$DEPLOY_HOST" "$DEPLOY_DIR" verify "$VERSION" "$LOG_CHECK_MINUTES" || FAILED_REASON="VERIFICATION_FAILED"
fi

if [[ -n "$FAILED_REASON" ]]; then
  remote "$DEPLOY_HOST" "$DEPLOY_DIR" record-fail "$VERSION" "$DEPLOY_ENV" "$OPERATOR" deploy "$FAILED_REASON" || true
  if [[ "$AUTO_ROLLBACK" == 1 ]]; then
    step "자동 Rollback : $VERSION → ${CURRENT:-없음}"
    if remote "$DEPLOY_HOST" "$DEPLOY_DIR" revert "$VERSION" \
       && remote "$DEPLOY_HOST" "$DEPLOY_DIR" wait-health "$HEALTH_TIMEOUT_SECONDS" "$HEALTH_INTERVAL_SECONDS"; then
      remote "$DEPLOY_HOST" "$DEPLOY_DIR" record-fail "$VERSION" "$DEPLOY_ENV" "$OPERATOR" auto-rollback "restored=$CURRENT" || true
      die "$EXIT_VERIFY" "$FAILED_REASON: 배포 실패, ${CURRENT} 으로 자동 Rollback 완료. verification.md로 $CURRENT 를 확인한다."
    fi
    die "$EXIT_VERIFY" "$FAILED_REASON: 배포 실패, 자동 Rollback도 실패 (최초 배포이거나 이전 버전 기동 실패). troubleshooting.md#health-check-실패, 운영 장애 대응."
  fi
  die "$EXIT_VERIFY" "$FAILED_REASON: 배포 실패 (자동 Rollback 안 함). rollback-runbook.md 를 수행한다."
fi

step "Step 10. 기록"
remote "$DEPLOY_HOST" "$DEPLOY_DIR" commit "$VERSION" "$DEPLOY_ENV" "$OPERATOR" deploy

if [[ "$SKIP_CLEANUP" == 0 ]]; then
  step "Step 11. 보관 개수(${KEEP_RELEASES}) 초과 Release 정리"
  remote "$DEPLOY_HOST" "$DEPLOY_DIR" cleanup "$KEEP_RELEASES" || warn "정리 실패 (배포에는 영향 없음). cleanup.sh로 다시 실행한다."
fi

step "완료 : $DEPLOY_ENV ← $VERSION (이전 ${CURRENT:-없음})"
if [[ "$DEPLOY_ENV" == test ]]; then
  log "다음 단계 : 대표 기능 확인 후 Verification Record 기록"
  log "  ./src/deploy/verify.sh --env $(basename "$ENV_PATH") $VERSION --record"
fi
exit "$EXIT_OK"
