#!/usr/bin/env bash
# 서비스별 Log 조회 (시간 범위, 오류만, 문자열·Request ID 검색). 변경 없음.
set -Eeuo pipefail
# shellcheck source=lib/ops-common.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib/ops-common.sh"

usage() {
  cat <<'EOF2'
사용법: logs.sh --env <env 파일> [--service <edge|api|worker|db>]... [--since <기간|시각>] [--until <시각>]
               [--tail <줄 수>] [--errors] [--grep <문자열>] [--dry-run]

하는 일: Host에서 docker logs --timestamps 로 서비스별 Log를 출력한다 (Compose v1에 --since가 없어 docker logs 사용).
  --since    예: 30m, 2h, 2026-12-12T09:00:00 (Host 시각). 생략하고 --tail도 없으면 최근 1시간
  --errors   level error·critical, Traceback, 5xx 접근 Log, Postgres ERROR/FATAL만
  --grep     Request ID(X-Request-Id·errorId), Job ID, 이벤트 이름(예: external_call, job_run) 검색
서비스를 지정하지 않으면 edge, api, worker, db 전체. 결과에는 개인 데이터·Secret이 없어야 한다 (logging.md 5절).

예시:
  ./src/script/operation/logs.sh --env env.test --service api --since 30m --errors
  ./src/script/operation/logs.sh --env env.pub --grep 3f2a9c1e-... --since 24h

EOF2
  help_ops_common
}
ARGS=(); HAS_RANGE=0
while [[ $# -gt 0 ]]; do
  common_arg "$@"; if ((COMMON_SHIFT > 0)); then shift "$COMMON_SHIFT"; continue; fi
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --service) [[ -n "${2:-}" ]] || die "$EXIT_USAGE" "--service 값 필요"; valid_services "$2"; ARGS+=(--service "$2"); shift 2 ;;
    --since|--until) [[ "${2:-}" =~ ^[0-9]+[smhd]?$|^[0-9]{4}-[0-9]{2}-[0-9]{2}(T[0-9:]{5,8})?$ ]] || die "$EXIT_USAGE" "$1 형식 오류 (예: 30m, 2026-12-12T09:00:00)"; ARGS+=("$1" "$2"); HAS_RANGE=1; shift 2 ;;
    --tail) [[ "${2:-}" =~ ^[0-9]+$ ]] || die "$EXIT_USAGE" "--tail 숫자"; ARGS+=(--tail "$2"); HAS_RANGE=1; shift 2 ;;
    --errors) ARGS+=(--errors); shift ;;
    --grep) [[ -n "${2:-}" && ! "${2:-}" =~ [\'\"\`\$] ]] || die "$EXIT_USAGE" "--grep 값 필요 (따옴표·\$ 불가)"; ARGS+=(--grep "$2"); shift 2 ;;
    *) usage >&2; die "$EXIT_USAGE" "알 수 없는 인자: $1" ;;
  esac
done
[[ "$HAS_RANGE" == 1 ]] || ARGS+=(--since 1h)
ops_prepare
check_ssh_reachable "$DEPLOY_HOST"
ops_install
ops_remote logs "${ARGS[@]}"
