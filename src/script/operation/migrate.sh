#!/usr/bin/env bash
# 운영 Database Schema 변경(Migration) 적용 (runbook-schema-migration.md). 배포(release.sh) 전에 실행한다.
set -Eeuo pipefail
# shellcheck source=lib/ops-common.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib/ops-common.sh"

usage() {
  cat <<'EOF2'
사용법: migrate.sh --env <env 파일> --status [<APP_VERSION>] [--dry-run]
        migrate.sh --env <env 파일> <APP_VERSION> [--stop-services | --initial] [--dry-run] [--yes] [--confirm-env <환경 이름>]
        migrate.sh --env <env 파일> <APP_VERSION> --downgrade <REVISION> [--yes] [--confirm-env <환경 이름>]

하는 일 (적용):
  1. 패키지 확인·전달(transfer, 이미 있으면 생략) → Host에서 Image 적재(install, 서비스 영향 없음)
  2. 현재 Revision과 대상 버전의 Head 출력
  3. 배포 잠금 → 직전 Backup (label pre-migrate, Database만) 성공 확인
  4. 확인 지점 (데이터 변경)
  5. (--stop-services) 이전 버전과 호환되지 않는 변경 : edge·api·worker 중지 (서비스 중단) — 다음 release.sh가 새 버전으로 기동
  6. 대상 버전 Image의 migrate 1회 실행 Container (compose.migrate.yaml, migration_owner 계정) : alembic upgrade head
  7. 적용 결과 Revision 출력·기록. 다음 단계 : release.sh --env <파일> <APP_VERSION>
  --initial    새 Host 최초 Schema 생성 (빈 Database) : 설정·Secret 전달(release.sh와 같은 방식) → db만 기동 → Migration.
               직전 Backup을 생략하며, 운영 중인 버전이나 Schema가 있으면 Host가 거부한다 (종료 코드 7). 다음 : release.sh 첫 배포
  --status     현재 Revision (+ 버전을 주면 그 버전 Image의 Head). 변경 없음
  --downgrade  Down Migration이 있는 경우에만. 없거나 실패하면 pre-migrate Backup 복원 (restore.sh)
Database Migration은 Expand / Contract로 작성한다 (runbook-schema-migration.md 3절).

예시:
  ./src/script/operation/migrate.sh --env env.test --status 1.5.0
  ./src/script/operation/migrate.sh --env env.test 1.5.0
  ./src/script/operation/migrate.sh --env env.pub 1.5.0 --yes --confirm-env pub

EOF2
  help_ops_common
}
VERSION=""; STATUS=0; STOP=0; DOWNGRADE=""; INITIAL=()
while [[ $# -gt 0 ]]; do
  common_arg "$@"; if ((COMMON_SHIFT > 0)); then shift "$COMMON_SHIFT"; continue; fi
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --status) STATUS=1; shift ;;
    --stop-services) STOP=1; shift ;;
    --initial) INITIAL=(--initial); shift ;;
    --downgrade) [[ "${2:-}" =~ ^[A-Za-z0-9_]+$ ]] || die "$EXIT_USAGE" "--downgrade <REVISION> (영문·숫자·_)"; DOWNGRADE="$2"; shift 2 ;;
    -*) usage >&2; die "$EXIT_USAGE" "알 수 없는 옵션: $1" ;;
    *) VERSION="$1"; shift ;;
  esac
done
((STOP == 0 || ${#INITIAL[@]} == 0)) || die "$EXIT_USAGE" "--stop-services와 --initial은 함께 쓰지 않는다"
if [[ "$STATUS" == 1 ]]; then [[ -z "$VERSION" ]] || require_version "$VERSION"; else require_version "$VERSION"; fi
ops_prepare "$VERSION"
check_ssh_reachable "$DEPLOY_HOST"
ops_install

if [[ "$STATUS" == 1 ]]; then
  step "Migration 상태"
  if [[ -n "$VERSION" ]]; then ops_remote migrate-status "$VERSION"; else ops_remote migrate-status; fi
  exit 0
fi

confirm_env_selection
if [[ -n "$DOWNGRADE" ]]; then
  acquire_lock migrate-downgrade "$VERSION"
  confirm_point "$DEPLOY_ENV Database Schema를 $DOWNGRADE 로 되돌린다 ($VERSION Image의 Down Migration) — 데이터 변경."
  ops_remote migrate-downgrade "$VERSION" "$DOWNGRADE" || { ops_local_record migrate-downgrade FAILED "$VERSION $DOWNGRADE"; die "$EXIT_VERIFY" "되돌리기 실패 → pre-migrate Backup 복원 (backup-restore.md 4.2)"; }
  ops_local_record migrate-downgrade DONE "$VERSION to=$DOWNGRADE"
  exit 0
fi

step "Step 1. 패키지 전달·Image 적재 ($VERSION, 서비스 영향 없음)"
require_local_tools sha256sum "$SSH_BIN" "$SCP_BIN"
check_local_package "$VERSION"
transfer_package "$VERSION"
remote "$DEPLOY_HOST" "$DEPLOY_DIR" install "$VERSION" "$(package_name "$VERSION")" "$IMAGE_PLATFORM" || die "$EXIT_PACKAGE" "Image 적재 실패"

if ((${#INITIAL[@]} > 0)); then
  step "Step 2. (새 Host) 잠금·설정 전달·db 기동"
  check_local_secrets
  check_secret_reuse
  install_host_script "$DEPLOY_HOST" "$DEPLOY_DIR" || die "$EXIT_PRECHECK" "host-deploy.sh 설치 실패"
  acquire_lock migrate "$VERSION"
  push_config "$VERSION"
  ops_remote bootstrap-db "$VERSION" || die "$EXIT_STATE" "db 기동 실패 — runbook-schema-migration.md 4.1"
  ops_remote migrate-status "$VERSION"
  step "Step 3. 직전 Backup"
else
  step "Step 2. 현재 Revision / 대상 Head"
  ops_remote migrate-status "$VERSION"
  step "Step 3. 잠금·직전 Backup"
  acquire_lock migrate "$VERSION"
fi
if ((${#INITIAL[@]} > 0)); then warn "최초 Schema 생성 : 직전 Backup 생략 (빈 Database)"
else ops_remote backup --label pre-migrate --photos no || die "$EXIT_VERIFY" "직전 Backup 실패 — Migration을 진행하지 않는다 (incident-response.md#backup-실패)"; fi

step "Step 4. 확인 지점"
confirm_point "$DEPLOY_ENV($DEPLOY_HOST) Database에 $VERSION Migration 적용$([[ $STOP == 1 ]] && echo ' + 서비스 중지(비호환 변경)') — 데이터 변경."

if [[ "$STOP" == 1 ]]; then
  step "Step 5. 서비스 중지 (비호환 변경, 서비스 중단 시작)"
  ops_remote stop edge api worker
fi

step "Step 6. Migration 적용"
ops_remote migrate-apply "$VERSION" "${INITIAL[@]}" || { ops_local_record migrate FAILED "$VERSION"; die "$EXIT_VERIFY" "MIGRATION_FAILED — runbook-schema-migration.md 5절 (실패 시)"; }
ops_local_record migrate DONE "$VERSION stop=$STOP"

step "완료 : Migration ($DEPLOY_ENV, $VERSION)"
log "다음 : ./src/deploy/release.sh --env $(basename "$ENV_PATH") $VERSION   (runbook-schema-migration.md Step 8)"
[[ "$STOP" == 1 ]] && warn "서비스가 중지된 상태다. release.sh가 새 버전으로 기동한다. 배포를 하지 않을 경우 start.sh로 이전 버전을 기동할 수 있는지 runbook-schema-migration.md 5절 확인"
exit 0
