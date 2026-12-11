#!/usr/bin/env bash
# 패키지 전달만 수행 (release.sh 안에서도 같은 함수 사용). 서비스 영향 없음.
set -Eeuo pipefail
# shellcheck source=lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"

usage() {
  cat <<'EOF2'
사용법: transfer.sh --env <env 파일> <APP_VERSION> [--dry-run]

하는 일: src/dist/<APP_VERSION>/의 IMAGE_PLATFORM 패키지와 sha256sums.txt를 확인한 뒤
         scp로 {DEPLOY_DIR}/releases/<APP_VERSION>/에 복사하고 Host에서 sha256sum으로 다시 확인한다.
         Host에 같은 파일이 이미 있으면 다시 보내지 않는다. 중단되면 같은 명령을 다시 실행한다.

예시:
  ./src/deploy/transfer.sh --env env.test 1.4.2

EOF2
  help_common
}
VERSION=""
while [[ $# -gt 0 ]]; do
  common_arg "$@"; if ((COMMON_SHIFT > 0)); then shift "$COMMON_SHIFT"; continue; fi
  case "$1" in
    -h|--help) usage; exit 0 ;;
    -*) usage >&2; die "$EXIT_USAGE" "알 수 없는 옵션: $1" ;;
    *) VERSION="$1"; shift ;;
  esac
done
load_deploy_conf
load_target_env
require_version "$VERSION"
print_target "$VERSION"
require_local_tools sha256sum "$SSH_BIN" "$SCP_BIN"
check_local_package "$VERSION"
check_ssh_reachable "$DEPLOY_HOST"
transfer_package "$VERSION"
