#!/usr/bin/env bash
# Backup 실행·확인·목록·Host 밖(개발 PC) 복사·만료 정리 (backup-restore.md)
set -Eeuo pipefail
# shellcheck source=lib/ops-common.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib/ops-common.sh"

usage() {
  cat <<'EOF2'
사용법: backup.sh --env <env 파일> [--label manual|pre-migrate|pre-restore] [--photos yes|no] [--dry-run] [--yes] [--confirm-env <이름>]
        backup.sh --env <env 파일> --list
        backup.sh --env <env 파일> --verify <BACKUP_ID>
        backup.sh --env <env 파일> --pull <BACKUP_ID|latest>
        backup.sh --env <env 파일> --prune

하는 일:
  (기본)  Host에서 pg_dump(custom) → age 공개 Key 암호화 → OPS_BACKUP_DIR/<BACKUP_ID>/db.dump.age
          OPS_BACKUP_PHOTOS=yes(또는 --photos yes)면 Meal Photo tar → photos.tar.age.
          manifest.txt(버전·Migration Revision·포함 대상) + sha256sums.txt, 성공 확인, OPS_BACKUP_OFFSITE 복사, 보관 14일 초과분 삭제.
          서비스 중단 없음 (pg_dump는 일관된 Snapshot). 평문 Dump 파일을 만들지 않는다.
  --list    Host Backup 목록 (결과, 포함 대상, 버전, Revision, 크기)
  --verify  Host에서 SHA-256 대조
  --pull    Host Backup을 개발 PC OPS_LOCAL_BACKUP_DIR/<BACKUP_ID>/로 복사하고 SHA-256 확인 (암호화된 채로, Host 밖 보관)
  --prune   BACKUP_RETENTION_DAYS(14일) 초과분 삭제 (최근 1개는 항상 유지), 개발 PC 사본도 같은 기준으로 삭제
BACKUP_ID 형식 : 20261212T183000Z-daily (UTC 시각-label)

예시:
  ./src/script/operation/backup.sh --env env.test --label manual
  ./src/script/operation/backup.sh --env env.pub --pull latest

EOF2
  help_ops_common
}
MODE=run; LABEL=manual; PHOTOS=""; TARGET=""
while [[ $# -gt 0 ]]; do
  common_arg "$@"; if ((COMMON_SHIFT > 0)); then shift "$COMMON_SHIFT"; continue; fi
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --label) [[ "${2:-}" =~ ^(manual|pre-migrate|pre-restore)$ ]] || die "$EXIT_USAGE" "--label manual|pre-migrate|pre-restore"; LABEL="$2"; shift 2 ;;
    --photos) [[ "${2:-}" =~ ^(yes|no)$ ]] || die "$EXIT_USAGE" "--photos yes|no"; PHOTOS="$2"; shift 2 ;;
    --list) MODE=list; shift ;;
    --prune) MODE=prune; shift ;;
    --verify|--pull) MODE="${1#--}"; [[ -n "${2:-}" ]] || die "$EXIT_USAGE" "$1 값 필요"; TARGET="$2"; shift 2 ;;
    *) usage >&2; die "$EXIT_USAGE" "알 수 없는 인자: $1" ;;
  esac
done
if [[ -n "$TARGET" && "$TARGET" != latest ]]; then
  [[ "$TARGET" =~ ^[0-9]{8}T[0-9]{6}Z-(daily|manual|pre-migrate|pre-restore)$ ]] || die "$EXIT_USAGE" "BACKUP_ID 형식 오류: $TARGET"
fi
[[ "$MODE" == verify && "$TARGET" == latest ]] && die "$EXIT_USAGE" "--verify는 BACKUP_ID를 지정한다 (--list로 확인)"
ops_prepare
check_ssh_reachable "$DEPLOY_HOST"
ops_install

local_prune() {
  local d id ts epoch now; now="$(date +%s)"
  [[ -d "$OPS_LOCAL_BACKUP_DIR" ]] || return 0
  for d in "$OPS_LOCAL_BACKUP_DIR"/*/; do
    id="$(basename "$d")"; [[ "$id" =~ ^([0-9]{8})T([0-9]{2})([0-9]{2})([0-9]{2})Z- ]] || continue
    ts="${BASH_REMATCH[1]:0:4}-${BASH_REMATCH[1]:4:2}-${BASH_REMATCH[1]:6:2} ${BASH_REMATCH[2]}:${BASH_REMATCH[3]}:${BASH_REMATCH[4]} UTC"
    epoch="$(date -d "$ts" +%s)"
    if (( now - epoch > BACKUP_RETENTION_DAYS * 86400 )); then run rm -rf "${d%/}"; log "개발 PC 사본 삭제 (보관 ${BACKUP_RETENTION_DAYS}일 초과) $id"; fi
  done
}

case "$MODE" in
  list) ops_remote backup-list ;;
  verify) ops_remote backup-verify "$TARGET" ;;
  prune)
    confirm_env_selection
    confirm_point "$DEPLOY_ENV Backup 중 보관 ${BACKUP_RETENTION_DAYS}일 초과분 삭제 (Host + 개발 PC 사본)."
    ops_remote backup-prune "$BACKUP_RETENTION_DAYS"; local_prune
    ops_local_record backup-prune DONE "days=$BACKUP_RETENTION_DAYS" ;;
  pull)
    require_local_tools sha256sum "$SCP_BIN"
    if [[ "$TARGET" == latest ]]; then
      if [[ "$DRY_RUN" == 1 ]]; then TARGET="<latest>"; printf '[dry-run] ssh %s ls %s (최근 완료 Backup ID)\n' "$DEPLOY_HOST" "$OPS_BACKUP_DIR"
      else TARGET="$(ssh_host "$DEPLOY_HOST" "ls -1 $(quote_cmd "$OPS_BACKUP_DIR") | grep -E '^[0-9]{8}T[0-9]{6}Z-[a-z-]+\$' | sort | tail -n1")" || true
        [[ -n "$TARGET" ]] || die "$EXIT_STATE" "Host에 완료된 Backup이 없다"; fi
    fi
    step "Backup 복사 : $DEPLOY_HOST:$OPS_BACKUP_DIR/$TARGET → $OPS_LOCAL_BACKUP_DIR/$TARGET (암호화된 파일)"
    run mkdir -p "$OPS_LOCAL_BACKUP_DIR"
    if [[ "$DRY_RUN" == 1 ]]; then
      printf '[dry-run] scp -r %s:%s/%s %s/\n' "$DEPLOY_HOST" "$OPS_BACKUP_DIR" "$TARGET" "$OPS_LOCAL_BACKUP_DIR"
      printf '[dry-run] (cd %s/%s && sha256sum -c sha256sums.txt)\n' "$OPS_LOCAL_BACKUP_DIR" "$TARGET"
    else
      "$SCP_BIN" -F "$(native_path "$SSH_CONFIG")" "${SSH_OPTS[@]}" -r "$DEPLOY_HOST:$OPS_BACKUP_DIR/$TARGET" "$(native_path "$OPS_LOCAL_BACKUP_DIR")/" \
        || die "$EXIT_TRANSFER" "Backup 복사 실패. 같은 명령을 다시 실행한다"
      (cd "$OPS_LOCAL_BACKUP_DIR/$TARGET" && sha256sum -c sha256sums.txt) || die "$EXIT_PACKAGE" "BACKUP_INTEGRITY_MISMATCH (개발 PC 사본) : $TARGET"
    fi
    local_prune
    ops_local_record backup-pull DONE "$TARGET" ;;
  run)
    confirm_env_selection
    step "Backup 실행 ($DEPLOY_ENV, label=$LABEL, photos=${PHOTOS:-$OPS_BACKUP_PHOTOS}) — 서비스 영향 없음"
    ARGS=(--label "$LABEL" --photos "${PHOTOS:-$OPS_BACKUP_PHOTOS}")
    ops_remote backup "${ARGS[@]}" || { ops_local_record backup FAILED "$LABEL"; die "$EXIT_VERIFY" "Backup 실패 — incident-response.md#backup-실패"; }
    ops_local_record backup DONE "$LABEL"
    [[ -n "$OPS_BACKUP_OFFSITE" ]] || log "OPS_BACKUP_OFFSITE 미설정 : Host 밖 보관을 위해 backup.sh --env $(basename "$ENV_PATH") --pull latest 를 실행한다" ;;
esac
