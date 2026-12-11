#!/usr/bin/env bash
# 보안 운영·관리 명령 (security-operations.md) : 보안 감시 보고, Audit 조회, 긴급 Session 무효화, 정리 실패 건, 개인 데이터 조회, AI 사용량,
# 수동 운영 기록, 경보 시험. backend 관리 명령(python -m bapsimlog.main.admin)은 api Container 안에서만 실행한다 (API 없음).
set -Eeuo pipefail
# shellcheck source=lib/ops-common.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib/ops-common.sh"

usage() {
  cat <<'EOF2'
사용법: ops.sh --env <env 파일> <subcommand> [args] [--dry-run] [--yes] [--confirm-env <환경 이름>]

subcommand (조회 — 변경 없음):
  security-report [--daily]                          MON-01 ~ 17 탐지 결과 (15분 창 / --daily 24시간)
  audit-query --from <ISO> --to <ISO> [--event-id <ID>] [--actor-id <ID>] [--limit <n>] [--cursor <c>]
  cleanup-tasks                                      정리 실패 건 (NEEDS_OPERATOR, identity·meal, Provider·Task ID만)
  ai-usage --from <날짜> --to <날짜>                  AI 호출 수(성공·실패·시간 초과), Token, Cap 도달 (NFR-OPER-003)
  orphan-check                                       고아 행 수 (account 없는 profile·meal·quota 행)
  check                                              운영 준비 점검 (Host)
subcommand (변경 — 확인 지점, 운영 기록 AUDIT-OPS):
  revoke-sessions (--account <ACCOUNT_ID> | --all) --reason <사유>   긴급 Login Session 무효화 (AUDIT-AUTH-005, OPS-007)
  close-cleanup-task --task <TASK_ID> --kind identity|meal --reason <사유>   수동 처리 완료 MANUAL_CLOSED (CTRL-AUTHZ-008)
  data-access --account <ACCOUNT_ID> --purpose <목적>  개인 데이터 조회 (AUDIT-OPS-006, Email Mask)
  photo-reconcile [--delete-orphan-files]            Meal Photo 행·파일 대조 (파일 없는 행 수, 행 없는 파일 삭제)
  record <action> <내용>                             수동 작업 기록 (예: firewall-change, host-update)
  set-db-password --role app_rw|migration_owner|ops_readonly
                                                     env.<환경>.local의 새 값(DB_PASSWORD / DB_MIGRATION_PASSWORD / DB_OPS_READONLY_PASSWORD)으로
                                                     Database 계정 비밀번호 변경 (ssh 표준 입력, 값 출력 없음). 이어서 release.sh --config-only
  alert-test                                         경보 메일 시험 발송

예시:
  ./src/script/operation/ops.sh --env env.pub security-report --daily
  ./src/script/operation/ops.sh --env env.pub revoke-sessions --account 6f1c... --reason "refresh reuse MON-03"
  ./src/script/operation/ops.sh --env env.test record host-update "apt upgrade, reboot"

EOF2
  help_ops_common
}
SUB=""; ARGS=()
while [[ $# -gt 0 ]]; do
  common_arg "$@"; if ((COMMON_SHIFT > 0)); then shift "$COMMON_SHIFT"; continue; fi
  case "$1" in
    -h|--help) usage; exit 0 ;;
    *) if [[ -z "$SUB" ]]; then SUB="$1"; else ARGS+=("$1"); fi; shift ;;
  esac
done
[[ -n "$SUB" ]] || { usage >&2; die "$EXIT_USAGE" "subcommand가 필요하다"; }
for a in "${ARGS[@]}"; do [[ ! "$a" =~ [\`\$] ]] || die "$EXIT_USAGE" "인자에 \` 또는 \$ 를 쓸 수 없다"; done
case "$SUB" in
  security-report|audit-query|cleanup-tasks|ai-usage|orphan-check|check) CHANGE=0 ;;
  revoke-sessions|close-cleanup-task|data-access|photo-reconcile|record|alert-test|set-db-password) CHANGE=1 ;;
  *) usage >&2; die "$EXIT_USAGE" "알 수 없는 subcommand: $SUB" ;;
esac
# 필수 인자 검사 (backend 관리 명령이 다시 검사한다)
has() { local x; for x in "${ARGS[@]}"; do [[ "$x" == "$1" ]] && return 0; done; return 1; }
case "$SUB" in
  revoke-sessions) { has --account || has --all; } && has --reason || die "$EXIT_USAGE" "revoke-sessions는 --account <ID> 또는 --all, 그리고 --reason 필요" ;;
  close-cleanup-task) has --task && has --kind && has --reason || die "$EXIT_USAGE" "--task, --kind, --reason 필요" ;;
  data-access) has --account && has --purpose || die "$EXIT_USAGE" "--account, --purpose 필요 (CTRL-AUTHZ-007)" ;;
  audit-query) has --from && has --to || die "$EXIT_USAGE" "--from, --to 필요" ;;
  ai-usage) has --from && has --to || die "$EXIT_USAGE" "--from, --to 필요" ;;
  record) ((${#ARGS[@]} == 2)) || die "$EXIT_USAGE" "record <action> <내용>" ;;
  set-db-password) [[ "${ARGS[0]:-}" == --role && "${ARGS[1]:-}" =~ ^(app_rw|migration_owner|ops_readonly)$ && ${#ARGS[@]} -eq 2 ]] || die "$EXIT_USAGE" "set-db-password --role app_rw|migration_owner|ops_readonly" ;;
esac
ops_prepare
[[ "$CHANGE" == 1 ]] && confirm_env_selection
check_ssh_reachable "$DEPLOY_HOST"
ops_install
case "$SUB" in
  check) ops_remote check ;;
  security-report) ops_remote security-report "${ARGS[@]}" ;;
  record) ops_remote record "${ARGS[@]}"; ops_local_record "manual:${ARGS[0]}" DONE "${ARGS[1]}" ;;
  set-db-password)
    ROLE="${ARGS[1]}"
    case "$ROLE" in app_rw) KEY=DB_PASSWORD ;; migration_owner) KEY=DB_MIGRATION_PASSWORD ;; ops_readonly) KEY=DB_OPS_READONLY_PASSWORD ;; esac
    if [[ ! -f "$LOCAL_SECRET_PATH" || -z "$(kv_get "$LOCAL_SECRET_PATH" "$KEY")" ]]; then
      [[ "$DRY_RUN" == 1 ]] && warn "[dry-run] $(basename "$LOCAL_SECRET_PATH")에 $KEY 값이 없다 (실제 실행이면 종료 코드 1)" \
        || die "$EXIT_PRECHECK" "$(basename "$LOCAL_SECRET_PATH")에 $KEY 값이 없다 (값은 출력하지 않음)"
    fi
    confirm_point "$DEPLOY_ENV Database 계정 $ROLE 비밀번호를 $(basename "$LOCAL_SECRET_PATH") $KEY 값으로 변경 — 재배치 전까지 새 연결 실패 가능."
    if [[ "$DRY_RUN" == 1 ]]; then printf '[dry-run] (값 출력 안 함) | ssh %s bash %s/bin/host-ops.sh db-set-password %s\n' "$DEPLOY_HOST" "$DEPLOY_DIR" "$ROLE"
    else kv_get "$LOCAL_SECRET_PATH" "$KEY" | { IFS= read -r v; printf '%s\n' "$v"; } | ops_remote_stdin db-set-password "$ROLE" \
      || { ops_local_record set-db-password FAILED "$ROLE"; die "$EXIT_VERIFY" "비밀번호 변경 실패"; }; fi
    ops_local_record set-db-password DONE "$ROLE"
    log "다음 : ./src/deploy/release.sh --env $(basename "$ENV_PATH") --config-only (security-operations.md 2.2)" ;;
  alert-test) printf '경보 시험 (%s)\n' "$RUN_ID" | ops_remote_stdin send-alert "alert-test"; ops_local_record alert-test DONE - ;;
  *)
    if [[ "$CHANGE" == 1 ]]; then
      if has --all; then confirm_point "$DEPLOY_ENV 전체 User Login Session 무효화 (모든 User 재로그인 필요)."
      else confirm_point "$DEPLOY_ENV 관리 명령 $SUB ${ARGS[*]}"; fi
    fi
    rc=0; ops_remote admin "$SUB" "${ARGS[@]}" || rc=$?
    [[ "$CHANGE" == 1 ]] && ops_local_record "admin $SUB" "$([[ $rc == 0 ]] && echo DONE || echo FAILED)" "${ARGS[*]}"
    exit "$rc" ;;
esac
