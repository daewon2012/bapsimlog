#!/usr/bin/env bash
# Host 밖(개발 PC)에서 공개 Health·TLS 인증서 만료 확인 (MON-12, MON-17). SSH를 쓰지 않는다.
# Host 전체 장애 시 Host Cron 경보가 동작하지 않으므로 외부 확인이 필요하다 (monitoring-design.md 4절).
set -Eeuo pipefail
# shellcheck source=lib/ops-common.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib/ops-common.sh"

usage() {
  cat <<'EOF2'
사용법: external-check.sh --env <env 파일> [--record] [--dry-run]
        external-check.sh --env <env 파일> --report <YYYY-MM>

하는 일:
  PUBLIC_BASE_URL/health 응답(200, 응답 시간)과 HTTPS이면 인증서 남은 일수를 확인한다. 실패·위험이면 종료 코드 4.
  --record  결과를 src/.ops-log/availability-<환경>.tsv 에 추가 (월 가용성 계산용, Windows 작업 스케줄러로 5분마다 실행 가능)
  --report  기록에서 해당 월 가용성(%) = 성공 / 전체 확인 수 를 계산한다 (NFR-AVAIL-001 목표 99%)
외부 Uptime 확인 서비스(Q-81)를 쓰면 그 서비스의 월 가용성 값을 우선한다.

예시:
  ./src/script/operation/external-check.sh --env env.pub
  ./src/script/operation/external-check.sh --env env.pub --report 2026-12

EOF2
  help_ops_common
}
RECORD=0; REPORT=""
while [[ $# -gt 0 ]]; do
  common_arg "$@"; if ((COMMON_SHIFT > 0)); then shift "$COMMON_SHIFT"; continue; fi
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --record) RECORD=1; shift ;;
    --report) [[ "${2:-}" =~ ^[0-9]{4}-[0-9]{2}$ ]] || die "$EXIT_USAGE" "--report YYYY-MM"; REPORT="$2"; shift 2 ;;
    *) usage >&2; die "$EXIT_USAGE" "알 수 없는 인자: $1" ;;
  esac
done
ops_prepare
AVAIL="$OPS_LOCAL_LOG_DIR/availability-$DEPLOY_ENV.tsv"
if [[ -n "$REPORT" ]]; then
  [[ -f "$AVAIL" ]] || die "$EXIT_STATE" "기록이 없다: $AVAIL"
  awk -F'\t' -v m="$REPORT" 'index($1,m)==1 {n++; if ($2=="OK" || $2=="WARN") ok++} END { if (n==0) {print "기록 0건"; exit 1}; printf "%s 가용성 %.3f%% (%d/%d), 목표 99%%\n", m, ok*100/n, ok, n }' "$AVAIL"
  exit 0
fi
if [[ -z "$PUBLIC_BASE_URL" ]]; then
  [[ "$DRY_RUN" == 1 ]] && { warn "[dry-run] PUBLIC_BASE_URL이 비어 있다 (실제 실행이면 종료 코드 5)"; PUBLIC_BASE_URL="https://example.invalid"; } \
    || die "$EXIT_ENV" "$(basename "$ENV_PATH")의 PUBLIC_BASE_URL이 비어 있다 (WA-56, 사용자 기입)"
fi
[[ "$PUBLIC_BASE_URL" =~ ^https?://[A-Za-z0-9.-]+(:[0-9]+)?/?$ ]] || die "$EXIT_ENV" "PUBLIC_BASE_URL 형식 오류"
URL="${PUBLIC_BASE_URL%/}/health"
if [[ "$DRY_RUN" == 1 ]]; then
  printf '[dry-run] curl -fsS --max-time 10 -w %%{time_total} %s\n' "$URL"
  [[ "$URL" == https://* ]] && printf '[dry-run] openssl s_client -connect <host>:443 -servername <host> | openssl x509 -noout -enddate\n'
  [[ "$RECORD" == 1 ]] && printf '[dry-run] 기록 추가 : %s\n' "$AVAIL"
  exit 0
fi
require_local_tools curl
LEVEL=OK; DETAIL=""
if t="$(curl -fsS -o /dev/null --max-time 10 -w '%{time_total}' "$URL" 2>/dev/null)"; then
  MS="$(awk -v t="$t" 'BEGIN{printf "%d", t*1000}')"; DETAIL="health 200 ${MS}ms"
  ((MS < HEALTH_SLOW_MS)) || LEVEL=WARN
else LEVEL=CRIT; DETAIL="health 응답 없음"; fi
if [[ "$URL" == https://* ]] && command -v openssl >/dev/null 2>&1; then
  HP="${PUBLIC_BASE_URL#https://}"; HP="${HP%/}"; H="${HP%%:*}"; P=443; [[ "$HP" == *:* ]] && P="${HP##*:}"
  END="$(echo | openssl s_client -connect "$H:$P" -servername "$H" 2>/dev/null | openssl x509 -noout -enddate 2>/dev/null | cut -d= -f2 || true)"
  if [[ -n "$END" ]]; then
    DAYS=$(( ($(date -d "$END" +%s) - $(date +%s)) / 86400 )); DETAIL+=", cert ${DAYS}d"
    if ((DAYS < CERT_CRIT_DAYS)); then LEVEL=CRIT; elif ((DAYS < CERT_WARN_DAYS)) && [[ "$LEVEL" == OK ]]; then LEVEL=WARN; fi
  else DETAIL+=", cert 조회 실패"; [[ "$LEVEL" == OK ]] && LEVEL=WARN; fi
fi
log "external-check $DEPLOY_ENV : $LEVEL ($DETAIL)"
if [[ "$RECORD" == 1 ]]; then mkdir -p "$OPS_LOCAL_LOG_DIR"; printf '%s\t%s\t%s\n' "$(date -u '+%Y-%m-%dT%H:%M:%SZ')" "$LEVEL" "$DETAIL" >> "$AVAIL"; fi
[[ "$LEVEL" == OK ]] || exit "$EXIT_VERIFY"
