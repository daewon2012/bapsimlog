#!/usr/bin/env bash
# Backup 복원 (backup-restore.md 4절). 데이터 변경·서비스 중단 있음. 확인 지점 필수.
# 복호화는 개발 PC에서만 한다 : 개인 Key(SI-11)는 Host로 보내지 않고, 복호화한 Stream만 ssh 표준 입력으로 보낸다.
set -Eeuo pipefail
# shellcheck source=lib/ops-common.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib/ops-common.sh"

usage() {
  cat <<'EOF2'
사용법: restore.sh --env <env 파일> --backup <BACKUP_ID> --identity <age 개인 Key 파일>
                  [--photos missing-only|replace|skip] [--photos-from <BACKUP_ID>] [--deleted-ids-file <파일>] [--skip-pre-backup]
                  [--allow-cross-env] [--dry-run] [--yes] [--confirm-env <환경 이름>]

하는 일 (순서):
  1. 개발 PC 사본 확인 (없으면 Host에서 복사) → SHA-256 → manifest 확인 → 개인 Key로 복호화 시험 (서비스 영향 없음)
  2. 배포 잠금 → 확인 지점 (데이터 변경·서비스 중단)
  3. 현재 상태 Backup (label pre-restore, --skip-pre-backup이면 생략 : Database가 손상되어 Dump가 불가할 때만)
  4. Backup 시점 이후 삭제된 Account ID 수집 (현재 Database) + --deleted-ids-file 추가 (ID만)
  5. 서비스 닫기 (edge, api, worker 중지) → Database 교체 (dropdb → createdb → pg_restore)
  6. Meal Photo 복원 (Backup에 있을 때, 기본 missing-only = 없는 파일만). 사진은 주 1회 전체 + 매일 증분이므로
     --photos-from(기본 = --backup)의 전체 → 증분 묶음을 순서대로 적용한다 (Host backup-chain). 기준 전체가 만료되었으면 더 최근 Backup 지정
  7. Schema를 현재 운영 버전에 맞춤 (migrate upgrade, 이미 같으면 변경 없음)
  8. api·worker만 기동 (edge 닫힘) → 재삭제 (Account Deletion Record + 4의 ID) → 잔존 0 확인 → 고아 사진 정리
  9. edge 개방 → Health → verify → 기록 (AUDIT-OPS-005)
  --allow-cross-env  다른 환경의 Backup을 복원 (Pub Backup → Test Host 복원 검증, EXC-SEC-002 조건에서만)

예시:
  ./src/script/operation/restore.sh --env env.test --backup 20261212T183000Z-daily --identity /path/backup-test.agekey

EOF2
  help_ops_common
}
BACKUP_ID=""; IDENTITY=""; PHOTOS_MODE=""; PHOTOS_FROM=""; IDS_FILE=""; SKIP_PRE=0; CROSS=0
while [[ $# -gt 0 ]]; do
  common_arg "$@"; if ((COMMON_SHIFT > 0)); then shift "$COMMON_SHIFT"; continue; fi
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --backup) BACKUP_ID="${2:-}"; shift 2 ;;
    --identity) IDENTITY="${2:-}"; shift 2 ;;
    --photos) [[ "${2:-}" =~ ^(missing-only|replace|skip)$ ]] || die "$EXIT_USAGE" "--photos missing-only|replace|skip"; PHOTOS_MODE="$2"; shift 2 ;;
    --photos-from) PHOTOS_FROM="${2:-}"; shift 2 ;;
    --deleted-ids-file) IDS_FILE="${2:-}"; shift 2 ;;
    --skip-pre-backup) SKIP_PRE=1; shift ;;
    --allow-cross-env) CROSS=1; shift ;;
    *) usage >&2; die "$EXIT_USAGE" "알 수 없는 인자: $1" ;;
  esac
done
[[ "$BACKUP_ID" =~ ^[0-9]{8}T[0-9]{6}Z-(daily|manual|pre-migrate|pre-restore)$ ]] || die "$EXIT_USAGE" "--backup <BACKUP_ID> 필요 (backup.sh --list로 확인)"
PHOTOS_FROM="${PHOTOS_FROM:-$BACKUP_ID}"
[[ "$PHOTOS_FROM" =~ ^[0-9]{8}T[0-9]{6}Z-(daily|manual|pre-migrate|pre-restore)$ ]] || die "$EXIT_USAGE" "--photos-from BACKUP_ID 형식 오류"
[[ -z "$IDS_FILE" || -f "$IDS_FILE" ]] || die "$EXIT_USAGE" "--deleted-ids-file 파일이 없다"
ops_prepare
confirm_env_selection
require_local_tools sha256sum "$SSH_BIN" "$SCP_BIN"
if [[ "$DRY_RUN" != 1 ]]; then
  require_local_tools age
  [[ -n "$IDENTITY" && -f "$IDENTITY" ]] || die "$EXIT_PRECHECK" "--identity 개인 Key 파일이 없다 (Offline 보관본을 연결, 내용은 출력하지 않음)"
fi
LOCAL="$OPS_LOCAL_BACKUP_DIR/$BACKUP_ID"

# ensure_local <ID> : 개발 PC 사본이 없으면 Host에서 복사하고 SHA-256 확인 (암호화된 채로)
ensure_local() {
  local id="$1" dir="$OPS_LOCAL_BACKUP_DIR/$1"
  if [[ ! -f "$dir/manifest.txt" ]]; then
    log "개발 PC에 $id 사본이 없다 → Host에서 복사"
    if [[ "$DRY_RUN" == 1 ]]; then printf '[dry-run] scp -r %s:%s/%s %s/\n' "$DEPLOY_HOST" "$OPS_BACKUP_DIR" "$id" "$OPS_LOCAL_BACKUP_DIR"; return 0; fi
    mkdir -p "$OPS_LOCAL_BACKUP_DIR"
    "$SCP_BIN" -F "$(native_path "$SSH_CONFIG")" "${SSH_OPTS[@]}" -r "$DEPLOY_HOST:$OPS_BACKUP_DIR/$id" "$(native_path "$OPS_LOCAL_BACKUP_DIR")/" \
      || die "$EXIT_TRANSFER" "Backup 복사 실패 ($id). Host 밖 저장소 사본을 $dir 에 두고 다시 실행한다"
  fi
  [[ "$DRY_RUN" == 1 && ! -f "$dir/manifest.txt" ]] && return 0
  (cd "$dir" && sha256sum -c --quiet sha256sums.txt) || die "$EXIT_PACKAGE" "BACKUP_INTEGRITY_MISMATCH: $id"
}

step "Step 1. Backup 사본 확인 (개발 PC $LOCAL)"
check_ssh_reachable "$DEPLOY_HOST"
ensure_local "$BACKUP_ID"
if [[ "$DRY_RUN" == 1 && ! -f "$LOCAL/manifest.txt" ]]; then
  warn "[dry-run] 사본이 없어 manifest 확인 생략"; CREATED_AT="2000-01-01T00:00:00Z"; INCLUDES="db"; BENV="$DEPLOY_ENV"
else
  CREATED_AT="$(kv_get "$LOCAL/manifest.txt" CreatedAt)"; INCLUDES="$(kv_get "$LOCAL/manifest.txt" Includes)"; BENV="$(kv_get "$LOCAL/manifest.txt" Env)"
  log "manifest : CreatedAt=$CREATED_AT Env=$BENV Includes=$INCLUDES AppVersion=$(kv_get "$LOCAL/manifest.txt" AppVersion) Revision=$(kv_get "$LOCAL/manifest.txt" MigrationRevision)"
fi
if [[ "$BENV" != "$DEPLOY_ENV" ]]; then
  [[ "$CROSS" == 1 ]] || die "$EXIT_ENV" "Backup 환경($BENV)과 대상($DEPLOY_ENV)이 다르다. Pub Backup 복원 검증은 --allow-cross-env + EXC-SEC-002 조건 (backup-restore.md 6절)"
  [[ "$DEPLOY_ENV" == pub ]] && die "$EXIT_ENV" "다른 환경 Backup을 Pub에 복원하지 않는다"
  warn "다른 환경($BENV) Backup을 $DEPLOY_ENV 에 복원한다 : EXTERNAL_SENDING_DISABLED=true 확인, 검증 직후 삭제 (EXC-SEC-002)"
fi
[[ -n "$PHOTOS_MODE" ]] || { [[ ",$INCLUDES," == *",photos,"* ]] && PHOTOS_MODE=missing-only || PHOTOS_MODE=skip; }
[[ "$PHOTOS_MODE" == skip || ",$INCLUDES," == *",photos,"* ]] || die "$EXIT_USAGE" "이 Backup에는 Meal Photo가 없다 (--photos skip)"

step "Step 2. 개인 Key 복호화 시험 (서비스 영향 없음)"
if [[ "$DRY_RUN" == 1 ]]; then printf '[dry-run] age -d -i <identity> %s/db.dump.age | head -c 5  → PGDMP\n' "$LOCAL"
else
  magic="$(age -d -i "$IDENTITY" "$LOCAL/db.dump.age" 2>/dev/null | head -c 5 || true)"
  [[ "$magic" == PGDMP ]] || die "$EXIT_PRECHECK" "복호화 실패 또는 Dump 형식 아님 : 이 Backup을 암호화한 공개 Key의 개인 Key인지 확인 (security-operations.md SI-11)"
  log "복호화 시험 OK"
fi

CHAIN=()
if [[ "$PHOTOS_MODE" != skip ]]; then
  step "Step 2-1. 사진 Backup 묶음 확인 ($PHOTOS_FROM, 서비스 영향 없음)"
  ops_install
  if [[ "$DRY_RUN" == 1 ]]; then ops_remote backup-chain "$PHOTOS_FROM"; CHAIN=("$PHOTOS_FROM")
  else mapfile -t CHAIN < <(ops_remote backup-chain "$PHOTOS_FROM" | tr -d '\r' | grep -E '^[0-9]{8}T[0-9]{6}Z-' || true)
    ((${#CHAIN[@]} > 0)) || die "$EXIT_STATE" "사진 Backup 묶음을 찾지 못했다 (PHOTO_CHAIN_BROKEN이면 --photos-from <더 최근 Backup>, 또는 --photos skip). 변경 없음"; fi
  for PID in "${CHAIN[@]}"; do ensure_local "$PID"; done
  log "사진 묶음 : ${CHAIN[*]}"
fi

step "Step 3. 잠금·확인 지점"
ops_install
acquire_lock restore "$BACKUP_ID"
STATE="$(remote "$DEPLOY_HOST" "$DEPLOY_DIR" state || true)"
CURRENT="$(printf '%s\n' "$STATE" | awk -F= '/current-version=/{print $2}' | tr -d '\r')"
[[ "$DRY_RUN" == 1 ]] && CURRENT="${CURRENT:-<current-version>}"
confirm_point "$DEPLOY_ENV($DEPLOY_HOST) Database를 $BACKUP_ID($CREATED_AT) 시점으로 복원 (photos=$PHOTOS_MODE). 이후 데이터는 사라진다 — 데이터 변경·서비스 중단 (예상 30분 ~ 2시간)."

if [[ "$SKIP_PRE" == 1 ]]; then warn "현재 상태 Backup 생략 (--skip-pre-backup)"
else step "Step 4. 현재 상태 Backup (pre-restore)"; ops_remote backup --label pre-restore --photos no || die "$EXIT_VERIFY" "현재 상태 Backup 실패. Database 손상이 원인이면 --skip-pre-backup으로 다시 실행 (backup-restore.md 4.2)"; fi

step "Step 5. Backup 이후 삭제된 Account 수집 (ID만)"
ops_remote restore-prepare "$CREATED_AT"
[[ -n "$IDS_FILE" ]] && ops_remote_stdin restore-add-ids < "$IDS_FILE"

step "Step 6. 서비스 닫기 (서비스 중단 시작)"
ops_remote restore-close
ops_local_record restore-start DONE "$BACKUP_ID photos=$PHOTOS_MODE"

step "Step 7. Database 복원 (데이터 변경)"
if [[ "$DRY_RUN" == 1 ]]; then printf '[dry-run] age -d -i <identity> %s/db.dump.age | ' "$LOCAL"; ops_remote_stdin restore-db-load < /dev/null
else age -d -i "$IDENTITY" "$LOCAL/db.dump.age" | ops_remote_stdin restore-db-load \
  || { ops_local_record restore FAILED "db-load $BACKUP_ID"; die "$EXIT_VERIFY" "Database 복원 실패. 서비스는 닫힌 상태 — backup-restore.md 4.4 (pre-restore Backup으로 복원)"; }; fi

if [[ "$PHOTOS_MODE" != skip ]]; then
  step "Step 8. Meal Photo 복원 ($PHOTOS_MODE, 기준 $PHOTOS_FROM : 전체 → 증분 순서)"
  MODE="$PHOTOS_MODE"
  for PID in "${CHAIN[@]}"; do
    log "사진 적용 : $PID ($MODE)"
    if [[ "$DRY_RUN" == 1 ]]; then printf '[dry-run] age -d -i <identity> %s/%s/photos.tar.age | ' "$OPS_LOCAL_BACKUP_DIR" "$PID"; ops_remote_stdin restore-photos-load "$MODE" < /dev/null
    else age -d -i "$IDENTITY" "$OPS_LOCAL_BACKUP_DIR/$PID/photos.tar.age" | ops_remote_stdin restore-photos-load "$MODE" \
      || { ops_local_record restore FAILED "photos $PID"; die "$EXIT_VERIFY" "Meal Photo 복원 실패 ($PID) — backup-restore.md 4.4"; }; fi
    MODE=missing-only   # 증분은 없는 파일만
  done
fi

step "Step 9. Schema를 운영 버전($CURRENT)에 맞춤"
if [[ "$DRY_RUN" == 1 ]]; then ops_remote migrate-status; printf '[dry-run] ssh %s ... host-ops.sh migrate-apply %s\n' "$DEPLOY_HOST" "$CURRENT"
else [[ -n "$CURRENT" ]] || die "$EXIT_STATE" "current-version 없음"; ops_remote migrate-apply "$CURRENT" \
  || die "$EXIT_VERIFY" "Migration 실패. 서비스는 닫힌 상태 — runbook-schema-migration.md 실패 시"; fi

step "Step 10. 재삭제 (WA-40, edge 닫힌 상태)"
ops_remote restore-redelete || { ops_local_record restore FAILED "redelete $BACKUP_ID"; die "$EXIT_VERIFY" "재삭제 실패 — edge를 열지 않는다 (backup-restore.md 4.4)"; }

step "Step 11. 서비스 개방·확인"
ops_remote restore-open
remote "$DEPLOY_HOST" "$DEPLOY_DIR" verify "$CURRENT" "$LOG_CHECK_MINUTES" || { ops_local_record restore FAILED "verify $BACKUP_ID"; die "$EXIT_VERIFY" "복원 후 확인 실패 — incident-response.md"; }
ops_local_record restore DONE "$BACKUP_ID created=$CREATED_AT photos=$PHOTOS_MODE"
step "완료 : 복원 ($DEPLOY_ENV ← $BACKUP_ID). backup-restore.md 4.3 기록 양식을 작성한다"
