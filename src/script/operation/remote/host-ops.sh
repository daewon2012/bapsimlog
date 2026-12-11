#!/usr/bin/env bash
# 배포 대상 Host(Ubuntu 24.04)에서 실행되는 운영 작업. 개발 PC 운영 Script가 {DEPLOY_DIR}/bin/host-ops.sh로 설치해 ssh로 호출하고,
# Host Cron(schedule)도 같은 사본을 실행한다.
#   ssh <DEPLOY_HOST> bash <DEPLOY_DIR>/bin/host-ops.sh --dir <DEPLOY_DIR> [--run-id ID] [--operator NAME] <subcommand> [args]
# Docker Compose v2(docker compose)와 v1 1.29.2(docker-compose)를 모두 지원한다 (WA-04). 항상 -p <APP_NAME> -f compose.yaml.
# Secret 값을 출력하지 않는다. Backup은 공개 Key로만 암호화한다 (개인 Key는 Host에 두지 않는다, SEC-SECRET-011).
set -Eeuo pipefail
umask 077

usage() {
  cat <<'EOF'
사용법: host-ops.sh --dir <DEPLOY_DIR> [--run-id <ID>] [--operator <이름>] [--dry-run] <subcommand> [args]

조회 (변경 없음):
  check                         운영 도구·디렉터리·Backup 공개 Key·Cron 확인
  status                        버전, 잠금, Container 상태·Health·자원, Disk, 데이터 용량, 최근 Backup
  logs [--service S]... [--since 1h] [--until T] [--tail N] [--errors] [--grep TEXT]
  healthcheck [--alert] [--quiet]  감시 항목 점검 (monitoring.md). 경고·위험 있으면 종료 코드 4
  security-report [--alert] [--daily]  보안 감시 MON-01 ~ 17 (backend 관리 명령 + Host 항목)
  backup-list | backup-verify <ID> | backup-chain <ID>  (사진 복원에 필요한 전체·증분 Backup 목록)
  migrate-status [APP_VERSION]  현재 Migration Revision (+ 대상 버전 Head)
서비스 (영향 있음):
  start [S...] | stop [--down] [S...] | restart [S...] | wait-health <timeout> <interval> [S...]
데이터 (변경 있음):
  backup [--label daily|manual|pre-migrate|pre-restore] [--photos yes|no] [--alert]
  backup-prune [days]
  bootstrap-db <APP_VERSION>    (새 Host) 전달된 설정으로 db만 기동 — 최초 Schema 생성 전
  migrate-apply <APP_VERSION> [--initial] | migrate-downgrade <APP_VERSION> <REVISION>
  restore-prepare <BACKUP_CREATED_AT> | restore-add-ids (표준 입력) | restore-close
  restore-db-load (표준 입력 : pg_dump custom) | restore-photos-load <replace|missing-only> (표준 입력 : tar)
  restore-redelete | restore-open
운영 보조:
  admin <관리 명령> [args]      backend 관리 명령 (허용 목록, docs/operation/security-operations.md)
  record <action> <detail>      수동 운영 기록 (AUDIT-OPS)
  db-set-password <role>        Database 계정 비밀번호 변경 (표준 입력 한 줄)
  send-alert <subject>          경보 발송 (본문 표준 입력)
  cleanup [--backups] [--images] [--logs]
  schedule <install|remove|show>  Host Cron 등록·삭제·표시

종료 코드: 0 성공 / 1 사전 확인 실패 / 4 점검·확인 실패 / 7 상태 충돌 / 9 사용법 오류
EOF
}

DIR=""; RUN_ID="manual"; OPERATOR="host"; DRY_RUN=0
while [[ $# -gt 0 ]]; do
  case "$1" in
    --dir) DIR="${2:-}"; shift 2 ;;
    --run-id) RUN_ID="${2:-}"; shift 2 ;;
    --operator) OPERATOR="${2:-}"; shift 2 ;;
    --dry-run) DRY_RUN=1; shift ;;
    -h|--help) usage; exit 0 ;;
    --) shift ;;
    -*) echo "ERROR: 알 수 없는 옵션 $1" >&2; exit 9 ;;
    *) break ;;
  esac
done
CMD="${1:-}"; [[ $# -gt 0 ]] && shift
[[ -n "$CMD" ]] || { usage; exit 9; }
[[ "$CMD" == help ]] && { usage; exit 0; }
[[ "$DIR" =~ ^/[A-Za-z0-9._/-]+$ && "$DIR" != "/" ]] || { echo "ERROR: --dir 절대 경로 필요" >&2; exit 9; }
[[ "$RUN_ID" =~ ^[A-Za-z0-9._-]+$ ]] || { echo "ERROR: --run-id 형식 오류" >&2; exit 9; }
OPERATOR="${OPERATOR//[^A-Za-z0-9._@-]/_}"

say()  { printf '[host %s] %s\n' "$(date '+%H:%M:%S')" "$*"; }
fail() { local c="$1"; shift; printf '[host %s] ERROR(%s): %s\n' "$(date '+%H:%M:%S')" "$c" "$*" >&2; exit "$c"; }
run()  { if [[ "$DRY_RUN" == 1 ]]; then printf '[dry-run host] %s\n' "$*"; else "$@"; fi; }
read_file() { [[ -f "$1" ]] && tr -d '\r\n' < "$1" || true; }

# KEY=value 파일에서 마지막 값 (따옴표 한 겹 제거, source 하지 않음)
kv() {
  local file="$1" key="$2" line val=""
  [[ -f "$file" ]] || return 0
  while IFS= read -r line || [[ -n "$line" ]]; do
    line="${line%$'\r'}"
    [[ "$line" == "$key="* ]] || continue
    val="${line#"$key="}"
    if [[ "$val" =~ ^\"(.*)\"$ || "$val" =~ ^\'(.*)\'$ ]]; then val="${BASH_REMATCH[1]}"; fi
  done < "$file"
  printf '%s' "$val"
}
OPS_ENV="$DIR/ops.env"
cfg()  { local v; v="$(kv "$OPS_ENV" "$1")"; printf '%s' "${v:-${2:-}}"; }
envv() { local v; v="$(kv "$DIR/.env" "$1")"; printf '%s' "${v:-${2:-}}"; }

APP="$(cfg APP_NAME "$(envv APP_NAME bapsimlog)")"
[[ "$APP" =~ ^[a-z][a-z0-9-]*$ ]] || fail 9 "APP_NAME 형식 오류"
ENV_NAME="$(cfg DEPLOY_ENV unknown)"
BACKUP_DIR="$(cfg OPS_BACKUP_DIR "/var/backups/$APP")"
RECIPIENT="$DIR/ops/backup-recipient.pub"
LOG_DIR="$DIR/logs"
STATE_DIR="$LOG_DIR/alert-state"
SERVICES="edge api worker db"
DB_NAME="$(envv DB_NAME bapsimlog)"
MIG_USER="$(envv DB_MIGRATION_USER migration_owner)"

# ---------------------------------------------------------------- Compose (v2 우선, 없으면 v1)
compose_cmd() {
  if docker compose version >/dev/null 2>&1; then COMPOSE=(docker compose)
  elif command -v docker-compose >/dev/null 2>&1; then COMPOSE=(docker-compose)
  else fail 1 "docker compose / docker-compose가 없다"; fi
}
need_compose_file() { [[ -f "$DIR/compose.yaml" ]] || fail 1 "$DIR/compose.yaml 없음 (배포 전 Host이거나 DEPLOY_DIR 오류)"; }
compose()    { compose_cmd; (cd "$DIR" && run "${COMPOSE[@]}" -p "$APP" -f compose.yaml "$@"); }
compose_ro() { compose_cmd; (cd "$DIR" && "${COMPOSE[@]}" -p "$APP" -f compose.yaml "$@"); }
cid() { compose_ro ps -q "$1" 2>/dev/null | head -n1 || true; }
exec_api()   { compose_ro exec -T api "$@"; }
exec_db()    { compose_ro exec -T db "$@"; }
psql_db()    { exec_db psql -U "$MIG_USER" -d "$DB_NAME" -v ON_ERROR_STOP=1 -Atc "$1"; }

# ---------------------------------------------------------------- 운영 기록 (AUDIT-OPS-001 ~ 007, CTRL-LOG-005)
json_escape() { local s="$1"; s="${s//\\/\\\\}"; s="${s//\"/\\\"}"; s="${s//$'\n'/ }"; s="${s//$'\r'/}"; printf '%s' "$s"; }
ops_log() { # action result detail
  local line
  line="$(printf '{"ts":"%s","run_id":"%s","env":"%s","action":"%s","result":"%s","operator":"%s","detail":"%s","source":"host"}' \
    "$(date -u '+%Y-%m-%dT%H:%M:%SZ')" "$RUN_ID" "$ENV_NAME" "$(json_escape "$1")" "$(json_escape "$2")" "$OPERATOR" "$(json_escape "${3:-}")")"
  if [[ "$DRY_RUN" == 1 ]]; then printf '[dry-run host] 운영 기록 : %s\n' "$line"; return 0; fi
  mkdir -p "$LOG_DIR"
  printf '%s\n' "$line" >> "$LOG_DIR/operations.jsonl"
}

# ---------------------------------------------------------------- 경보 (monitoring.md 4절)
# 항상 logs/alerts.log에 남기고, OPS_ALERT_MAIL_TO가 있으면 backend 관리 명령으로 메일 발송 (SI-04 경로, 추가 Secret 없음).
# 같은 key는 ALERT_SUPPRESS_MINUTES 안에 다시 보내지 않는다.
send_alert() { # key subject (본문 표준 입력)
  local key="$1" subject="$2" body to suppress stamp
  body="$(cat)"
  suppress="$(cfg ALERT_SUPPRESS_MINUTES 60)"
  stamp="$STATE_DIR/alert-${key//[^A-Za-z0-9_-]/_}"
  if [[ "$DRY_RUN" == 1 ]]; then say "[dry-run] 경보 '$subject'"; return 0; fi
  mkdir -p "$STATE_DIR"
  if [[ -f "$stamp" && -n "$(find "$stamp" -mmin "-$suppress" 2>/dev/null)" ]]; then say "경보 생략 (${suppress}분 내 같은 경보): $key"; return 0; fi
  touch "$stamp"
  printf '%s\t%s\t%s\t%s\n' "$(date -u '+%Y-%m-%dT%H:%M:%SZ')" "$ENV_NAME" "$subject" "${body//$'\n'/ | }" >> "$LOG_DIR/alerts.log"
  to="$(cfg OPS_ALERT_MAIL_TO)"
  if [[ -z "$to" ]]; then say "OPS_ALERT_MAIL_TO 없음 : logs/alerts.log에만 기록"; return 0; fi
  if printf '%s\n' "$body" | exec_api python -m bapsimlog.main.admin send-alert --to "$to" --subject "[$APP/$ENV_NAME] $subject" >/dev/null 2>&1; then
    say "경보 발송 : $subject"
  else
    say "WARN 경보 메일 발송 실패 (api 중단 가능). logs/alerts.log 기록, 외부 확인으로 감지 (monitoring.md 4절)"
  fi
}

# ---------------------------------------------------------------- 조회
service_health() { # 출력: service status health restarts
  local svc id st hl rc
  for svc in $SERVICES; do
    id="$(cid "$svc")"
    if [[ -z "$id" ]]; then printf '%s missing - 0\n' "$svc"; continue; fi
    st="$(docker inspect --format '{{.State.Status}}' "$id")"
    hl="$(docker inspect --format '{{if .State.Health}}{{.State.Health.Status}}{{else}}none{{end}}' "$id")"
    rc="$(docker inspect --format '{{.RestartCount}}' "$id")"
    printf '%s %s %s %s\n' "$svc" "$st" "$hl" "$rc"
  done
}

latest_backup() { # 가장 최근 완료 Backup ID
  [[ -d "$BACKUP_DIR" ]] || return 0
  find "$BACKUP_DIR" -mindepth 2 -maxdepth 2 -name manifest.txt -printf '%h\n' 2>/dev/null | grep -v '\.partial$' | xargs -r -n1 basename | sort | tail -n1
}

cmd_check() {
  local ok=1 t
  for t in docker curl sha256sum tar awk find crontab openssl age; do
    if command -v "$t" >/dev/null 2>&1; then say "$t=ok"; else say "FAIL $t 없음"; ok=0; fi
  done
  if docker compose version >/dev/null 2>&1; then say "compose=v2"; elif command -v docker-compose >/dev/null 2>&1; then say "compose=v1"; else say "FAIL compose 없음"; ok=0; fi
  [[ -f "$DIR/compose.yaml" ]] && say "compose.yaml=ok" || { say "FAIL compose.yaml 없음 (배포 먼저)"; ok=0; }
  [[ -f "$OPS_ENV" ]] && say "ops.env=ok" || { say "FAIL ops.env 없음"; ok=0; }
  if [[ -d "$BACKUP_DIR" && -w "$BACKUP_DIR" ]]; then say "backup_dir=ok ($BACKUP_DIR)"; else say "FAIL Backup 디렉터리 없음·쓰기 불가: $BACKUP_DIR (backup-restore.md 3.1 준비)"; ok=0; fi
  if [[ -d "$BACKUP_DIR" ]] && [[ "$(df -P "$BACKUP_DIR" | awk 'NR==2{print $1}')" == "$(df -P "$DIR" | awk 'NR==2{print $1}')" ]]; then
    say "WARN Backup 디렉터리가 운영 데이터와 같은 파일 시스템이다 (Host 밖 복사 OPS_BACKUP_OFFSITE 또는 개발 PC Pull 필수)"
  fi
  [[ -s "$RECIPIENT" ]] && say "backup_recipient=ok (sha256 $(sha256sum "$RECIPIENT" | cut -c1-16))" || { say "FAIL Backup 공개 Key 없음: $RECIPIENT"; ok=0; }
  if crontab -l 2>/dev/null | grep -q "# BEGIN $APP-ops"; then say "schedule=installed"; else say "WARN schedule 미설치 (schedule.sh --install)"; fi
  [[ "$ok" == 1 ]] || fail 1 "운영 사전 점검 실패"
  say "check OK"
}

cmd_status() {
  local id ids=() svc st hl rc b
  say "env=$ENV_NAME current-version=$(read_file "$DIR/current-version") previous-version=$(read_file "$DIR/previous-version") pending-version=$(read_file "$DIR/pending-version")"
  if [[ -d "$DIR/.deploy.lock" ]]; then say "lock=$(cat "$DIR/.deploy.lock/info" 2>/dev/null)"; else say "lock=none"; fi
  need_compose_file
  printf '%-8s %-10s %-10s %s\n' SERVICE STATUS HEALTH RESTARTS
  while read -r svc st hl rc; do printf '%-8s %-10s %-10s %s\n' "$svc" "$st" "$hl" "$rc"; done < <(service_health)
  for svc in $SERVICES; do id="$(cid "$svc")"; [[ -n "$id" ]] && ids+=("$id"); done
  if ((${#ids[@]} > 0)); then docker stats --no-stream --format 'table {{.Name}}\t{{.CPUPerc}}\t{{.MemUsage}}\t{{.MemPerc}}' "${ids[@]}" || true; fi
  say "disk (DEPLOY_DIR) : $(df -Pm "$DIR" | awk 'NR==2{print $5" used, free "$4" MB"}')"
  [[ -d "$BACKUP_DIR" ]] && say "disk (BACKUP_DIR) : $(df -Pm "$BACKUP_DIR" | awk 'NR==2{print $5" used, free "$4" MB"}')"
  say "database_size_mb=$(psql_db "select pg_database_size(current_database())/1048576" 2>/dev/null || echo '?')"
  say "meal_photos_mb=$(exec_api du -sm /data/meal-photos 2>/dev/null | awk '{print $1}' || echo '?')"
  say "migration_revision=$(psql_db 'select version_num from platform.alembic_version' 2>/dev/null || echo '?')"
  b="$(latest_backup)"; say "latest_backup=${b:-none}"
}

cmd_logs() {
  local svcs=() since="" until="" tail="" errors=0 grep_text="" svc id args
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --service) svcs+=("${2:-}"); shift 2 ;;
      --since) since="${2:-}"; shift 2 ;;
      --until) until="${2:-}"; shift 2 ;;
      --tail) tail="${2:-}"; shift 2 ;;
      --errors) errors=1; shift ;;
      --grep) grep_text="${2:-}"; shift 2 ;;
      *) fail 9 "logs 인자 오류: $1" ;;
    esac
  done
  ((${#svcs[@]} > 0)) || svcs=(edge api worker db)
  need_compose_file
  for svc in "${svcs[@]}"; do
    [[ " $SERVICES " == *" $svc "* ]] || fail 9 "서비스 이름 오류: $svc"
    id="$(cid "$svc")"; [[ -n "$id" ]] || { say "$svc : Container 없음"; continue; }
    # docker logs 사용 : Compose v1 logs에는 --since가 없다
    args=(--timestamps); [[ -n "$since" ]] && args+=(--since "$since"); [[ -n "$until" ]] && args+=(--until "$until"); [[ -n "$tail" ]] && args+=(--tail "$tail")
    docker logs "${args[@]}" "$id" 2>&1 \
      | { if [[ "$errors" == 1 ]]; then grep -Ei '"level" *: *"(error|critical)"|Traceback|"status" *: *5[0-9][0-9]| (ERROR|FATAL|PANIC):' || true; else cat; fi; } \
      | { if [[ -n "$grep_text" ]]; then grep -F -- "$grep_text" || true; else cat; fi; } \
      | sed "s/^/$svc | /"
  done
}

edge_url() { # 출력: curl 옵션과 URL (공개 Health를 Host 안에서 edge 경유로 확인)
  local mode site http https
  mode="$(envv EDGE_TLS_MODE off)"; site="$(envv EDGE_SITE_ADDRESS)"
  http="$(envv EDGE_HTTP_PORT 80)"; https="$(envv EDGE_HTTPS_PORT 443)"
  if [[ "$mode" == off ]]; then printf 'http://127.0.0.1:%s/health\n' "$http"
  else printf -- '--resolve\n%s:%s:127.0.0.1\nhttps://%s:%s/health\n' "$site" "$https" "$site" "$https"; fi
}

# ---------------------------------------------------------------- 점검 (monitoring.md 2절)
RESULTS=()
add_result() { RESULTS+=("$1"$'\t'"$2"$'\t'"$3"$'\t'"$4"); }   # level item value criteria

check_containers() {
  local svc st hl rc base delta f day
  day="$(date +%F)"; mkdir -p "$STATE_DIR"
  while read -r svc st hl rc; do
    if [[ "$st" != running || "$hl" == unhealthy ]]; then add_result CRIT "container.$svc" "$st/$hl" "running/healthy"
    elif [[ "$hl" == starting ]]; then add_result WARN "container.$svc" "$st/$hl" "running/healthy"
    else add_result OK "container.$svc" "$st/$hl" "running/healthy"; fi
    f="$STATE_DIR/restart-$svc-$day"
    [[ -f "$f" ]] || { [[ "$DRY_RUN" == 1 ]] || printf '%s' "$rc" > "$f"; }
    base="$(read_file "$f")"; delta=$(( rc - ${base:-$rc} )); ((delta < 0)) && delta=0
    if ((delta >= $(cfg RESTART_CRIT_PER_DAY 3))); then add_result CRIT "restart.$svc" "$delta/day" "<$(cfg RESTART_WARN_PER_DAY 1)"
    elif ((delta >= $(cfg RESTART_WARN_PER_DAY 1))); then add_result WARN "restart.$svc" "$delta/day" "<$(cfg RESTART_WARN_PER_DAY 1)"
    else add_result OK "restart.$svc" "$delta/day" "<$(cfg RESTART_WARN_PER_DAY 1)"; fi
  done < <(service_health)
}

check_public_health() {
  local opts=() t ms mode
  mapfile -t opts < <(edge_url)
  mode="$(envv EDGE_TLS_MODE off)"
  local extra=(); [[ "$mode" == internal ]] && extra=(-k)
  if t="$(curl -fsS -o /dev/null --max-time 10 -w '%{time_total}' "${extra[@]}" "${opts[@]}" 2>/dev/null)"; then
    ms="$(awk -v t="$t" 'BEGIN{printf "%d", t*1000}')"
    if ((ms >= $(cfg HEALTH_SLOW_MS 1000))); then add_result WARN health.public "${ms}ms" "<$(cfg HEALTH_SLOW_MS 1000)ms"
    else add_result OK health.public "${ms}ms" "<$(cfg HEALTH_SLOW_MS 1000)ms"; fi
  else add_result CRIT health.public "no-response" "200"; fi
}

check_disk() {
  local label path pct w c
  w="$(cfg DISK_WARN_PCT 70)"; c="$(cfg DISK_CRIT_PCT 80)"
  for label in deploy backup; do
    path="$DIR"; [[ "$label" == backup ]] && path="$BACKUP_DIR"
    [[ -d "$path" ]] || { add_result WARN "disk.$label" "missing" "<$w%"; continue; }
    pct="$(df -P "$path" | awk 'NR==2{gsub("%","",$5); print $5}')"
    if ((pct >= c)); then add_result CRIT "disk.$label" "$pct%" "<$w%"
    elif ((pct >= w)); then add_result WARN "disk.$label" "$pct%" "<$w%"
    else add_result OK "disk.$label" "$pct%" "<$w%"; fi
  done
}

check_backup() {
  local b epoch age_h max result
  max="$(cfg BACKUP_MAX_AGE_HOURS 26)"
  b="$(latest_backup)"
  if [[ -z "$b" ]]; then add_result CRIT backup.latest none "<${max}h"; return; fi
  epoch="$(kv "$BACKUP_DIR/$b/manifest.txt" CreatedEpoch)"; epoch="${epoch:-0}"
  age_h=$(( ($(date +%s) - epoch) / 3600 ))
  result="$(kv "$BACKUP_DIR/$b/status" Result)"
  if [[ "$result" != OK ]]; then add_result CRIT backup.latest "$b result=${result:-?}" "OK"
  elif ((age_h >= max)); then add_result CRIT backup.latest "${age_h}h ($b)" "<${max}h"
  else add_result OK backup.latest "${age_h}h ($b)" "<${max}h"; fi
  if [[ -n "$(cfg OPS_BACKUP_OFFSITE)" ]]; then
    [[ "$(kv "$BACKUP_DIR/$b/status" Offsite)" == OK ]] && add_result OK backup.offsite OK OK || add_result CRIT backup.offsite "$(kv "$BACKUP_DIR/$b/status" Offsite)" OK
  fi
}

check_detail_health() {
  local out k v
  compose_cmd
  if ! out="$(cd "$DIR" && timeout 40 "${COMPOSE[@]}" -p "$APP" -f compose.yaml exec -T api python -m bapsimlog.main.health --detail --format kv 2>/dev/null)"; then
    add_result WARN health.detail unavailable "command ok"; return
  fi
  while IFS='=' read -r k v; do
    case "$k" in
      database) [[ "$v" == ok ]] && add_result OK health.database "$v" ok || add_result CRIT health.database "$v" ok ;;
      exhausted_jobs) ((v > 0)) && add_result CRIT jobs.exhausted "$v" 0 || add_result OK jobs.exhausted "$v" 0 ;;
      pending_delayed_jobs) ((v > 0)) && add_result WARN jobs.pending_delayed "$v" 0 || add_result OK jobs.pending_delayed "$v" 0 ;;
      needs_operator_tasks) ((v > 0)) && add_result CRIT cleanup.needs_operator "$v" 0 || add_result OK cleanup.needs_operator "$v" 0 ;;
      orphan_rows) ((v > 0)) && add_result WARN data.orphan_rows "$v" 0 || add_result OK data.orphan_rows "$v" 0 ;;
    esac
  done <<< "$out"
}

check_error_logs() {
  local win id errs total s5 pct
  win="$(cfg ERROR_WINDOW_MINUTES 15)"
  errs=0
  for s in api worker; do
    id="$(cid "$s")"; [[ -n "$id" ]] || continue
    errs=$(( errs + $(docker logs --since "${win}m" "$id" 2>&1 | grep -Eci '"level" *: *"(error|critical)"|Traceback' || true) ))
  done
  if ((errs >= $(cfg ERROR_WARN_COUNT 10))); then add_result WARN "logs.errors" "$errs/${win}m" "<$(cfg ERROR_WARN_COUNT 10)"
  else add_result OK "logs.errors" "$errs/${win}m" "<$(cfg ERROR_WARN_COUNT 10)"; fi
  id="$(cid edge)"; [[ -n "$id" ]] || return 0
  total="$(docker logs --since "${win}m" "$id" 2>&1 | grep -c '"status":' || true)"
  s5="$(docker logs --since "${win}m" "$id" 2>&1 | grep -Ec '"status": ?5[0-9][0-9]' || true)"
  if ((total >= 20)); then
    pct=$(( s5 * 100 / total ))
    if ((pct >= $(cfg ERROR_5XX_WARN_PCT 5))); then add_result WARN edge.5xx "$pct% ($s5/$total)" "<$(cfg ERROR_5XX_WARN_PCT 5)%"
    else add_result OK edge.5xx "$pct% ($s5/$total)" "<$(cfg ERROR_5XX_WARN_PCT 5)%"; fi
  else add_result OK edge.5xx "요청 $total건 (20건 미만 판정 생략)" "<$(cfg ERROR_5XX_WARN_PCT 5)%"; fi
}

check_cert() {
  local mode site port end days
  mode="$(envv EDGE_TLS_MODE off)"
  [[ "$mode" == acme ]] || { add_result OK tls.cert "mode=$mode (해당 없음)" "-"; return; }
  site="$(envv EDGE_SITE_ADDRESS)"; port="$(envv EDGE_HTTPS_PORT 443)"
  end="$(echo | timeout 15 openssl s_client -connect "127.0.0.1:$port" -servername "$site" 2>/dev/null | openssl x509 -noout -enddate 2>/dev/null | cut -d= -f2 || true)"
  if [[ -z "$end" ]]; then add_result CRIT tls.cert "조회 실패" ">$(cfg CERT_WARN_DAYS 30)d"; return; fi
  days=$(( ($(date -d "$end" +%s) - $(date +%s)) / 86400 ))
  if ((days < $(cfg CERT_CRIT_DAYS 14))); then add_result CRIT tls.cert "${days}d" ">$(cfg CERT_WARN_DAYS 30)d"
  elif ((days < $(cfg CERT_WARN_DAYS 30))); then add_result WARN tls.cert "${days}d" ">$(cfg CERT_WARN_DAYS 30)d"
  else add_result OK tls.cert "${days}d" ">$(cfg CERT_WARN_DAYS 30)d"; fi
}

check_lock() {
  if [[ -d "$DIR/.deploy.lock" ]] && [[ -n "$(find "$DIR/.deploy.lock" -maxdepth 0 -mmin "+$(cfg LOCK_STALE_MINUTES 120)" 2>/dev/null)" ]]; then
    add_result WARN deploy.lock "stale: $(cat "$DIR/.deploy.lock/info" 2>/dev/null)" "none"
  else add_result OK deploy.lock "$([[ -d "$DIR/.deploy.lock" ]] && echo active || echo none)" "none"; fi
}

cmd_healthcheck() {
  local alert=0 quiet=0 r level item value crit nwarn=0 ncrit=0 body=""
  while [[ $# -gt 0 ]]; do case "$1" in --alert) alert=1; shift ;; --quiet) quiet=1; shift ;; *) fail 9 "healthcheck 인자 오류: $1" ;; esac; done
  if [[ "$DRY_RUN" == 1 ]]; then say "[dry-run] healthcheck 항목 : container, restart, health.public, disk, backup, health.detail, logs.errors, edge.5xx, tls.cert, deploy.lock"; return 0; fi
  need_compose_file
  check_containers; check_public_health; check_disk; check_backup; check_detail_health; check_error_logs; check_cert; check_lock
  [[ "$quiet" == 1 ]] || printf '%-5s %-26s %-34s %s\n' LEVEL ITEM VALUE CRITERIA
  for r in "${RESULTS[@]}"; do
    IFS=$'\t' read -r level item value crit <<< "$r"
    [[ "$level" == WARN ]] && nwarn=$((nwarn+1))
    if [[ "$level" == CRIT ]]; then ncrit=$((ncrit+1)); body+="$item = $value (기준 $crit)"$'\n'; fi
    if [[ "$quiet" == 0 || "$level" != OK ]]; then printf '%-5s %-26s %-34s %s\n' "$level" "$item" "$value" "$crit"; fi
  done
  say "healthcheck : 위험 $ncrit / 경고 $nwarn / 전체 ${#RESULTS[@]}"
  if [[ "$alert" == 1 && "$ncrit" -gt 0 ]]; then
    printf '%s' "$body" | send_alert "healthcheck-$(printf '%s' "$body" | sha256sum | cut -c1-12)" "운영 점검 위험 ${ncrit}건"
  fi
  ((ncrit + nwarn == 0)) || exit 4
}

# ---------------------------------------------------------------- 보안 감시 (monitoring-design.md 3절)
cmd_security_report() {
  local alert=0 daily=0 out line mon level count crit win started recent id svc alerts="" all=""
  while [[ $# -gt 0 ]]; do case "$1" in --alert) alert=1; shift ;; --daily) daily=1; shift ;; *) fail 9 "security-report 인자 오류: $1" ;; esac; done
  if [[ "$DRY_RUN" == 1 ]]; then say "[dry-run] exec api python -m bapsimlog.main.admin security-report --window-minutes 15 $([[ $daily == 1 ]] && echo --daily) + Host MON-11"; return 0; fi
  need_compose_file
  win=15; ((daily == 1)) && win=1440
  # backend 관리 명령 출력 형식 : MON-ID<TAB>ALERT|DAILY|OK<TAB>count<TAB>기준
  if ! out="$(exec_api python -m bapsimlog.main.admin security-report --window-minutes "$win" 2>/dev/null)"; then
    out="MON-00"$'\t'"ALERT"$'\t'"-"$'\t'"security-report 관리 명령 실패 (api 상태 확인)"
  fi
  # MON-11 : 최근 창 안에 시작한 Container가 있는데 운영·배포 기록이 없으면 경보
  recent=0
  for svc in $SERVICES; do
    id="$(cid "$svc")"; [[ -n "$id" ]] || continue
    started="$(date -d "$(docker inspect --format '{{.State.StartedAt}}' "$id")" +%s 2>/dev/null || echo 0)"
    (( $(date +%s) - started < win * 60 )) && recent=1
  done
  if ((recent == 1)); then
    if find "$LOG_DIR" -maxdepth 1 \( -name operations.jsonl -o -name deploy-history.tsv \) -mmin "-$((win + 5))" 2>/dev/null | grep -q .; then
      out+=$'\n'"MON-11"$'\t'"OK"$'\t'"0"$'\t'"재기동에 운영 기록 있음"
    else
      out+=$'\n'"MON-11"$'\t'"ALERT"$'\t'"1"$'\t'"최근 ${win}분 Container 시작, 운영·배포 기록 없음"
    fi
  fi
  printf '%-7s %-6s %-8s %s\n' MON LEVEL COUNT CRITERIA
  while IFS=$'\t' read -r mon level count crit; do
    [[ -n "$mon" ]] || continue
    printf '%-7s %-6s %-8s %s\n' "$mon" "$level" "$count" "$crit"
    [[ "$level" == ALERT ]] && alerts+="$mon $count ($crit)"$'\n'
    [[ "$level" != OK ]] && all+="$mon $level $count ($crit)"$'\n'
  done <<< "$out"
  if [[ "$alert" == 1 && -n "$alerts" ]]; then
    while IFS= read -r line; do [[ -n "$line" ]] && printf '%s\n' "$line" | send_alert "${line%% *}" "보안 경보 ${line%% *}"; done <<< "$alerts"
  fi
  if [[ "$daily" == 1 ]]; then
    { printf '일일 보고 (%s)\n\n[보안 감시]\n%s\n[운영 점검]\n' "$(date '+%Y-%m-%d')" "${all:-이상 없음}"
      (cmd_healthcheck --quiet 2>&1 || true) | grep -v '^\[host' || true
      printf '\n[최근 Backup] %s\n' "$(latest_backup)"; } | send_alert "daily-$(date +%F)" "일일 보고"
  fi
  return 0
}

# ---------------------------------------------------------------- 서비스 기동·중지 (runbook-start-stop.md)
cmd_start() {
  need_compose_file
  say "기동 : ${*:-전체} (순서 db → api·worker → edge, depends_on healthy)"
  compose up -d --no-recreate "$@"
  ops_log start DONE "${*:-all}"
}
cmd_stop() {
  local down=0
  [[ "${1:-}" == --down ]] && { down=1; shift; }
  need_compose_file
  if [[ $# -eq 0 ]]; then
    say "전체 중지 (순서 edge → api·worker → db) — 서비스 중단"
    compose stop edge; compose stop api worker; compose stop db
    [[ "$down" == 1 ]] && compose down
  else
    [[ " $* " == *" db "* && " $* " != *" api "* ]] && say "WARN db만 중지하면 api·worker가 비정상이 된다"
    compose stop "$@"
  fi
  ops_log stop DONE "${*:-all}$([[ $down == 1 ]] && echo ' down')"
}
cmd_restart() {
  need_compose_file
  if [[ $# -eq 0 ]]; then
    say "전체 재시작 (중지 후 순서대로 기동) — 서비스 중단"
    compose stop edge; compose stop api worker; compose stop db
    compose up -d --no-recreate
  else
    compose restart "$@"
  fi
  ops_log restart DONE "${*:-all}"
}
cmd_wait_health() {
  local timeout="${1:-180}" interval="${2:-5}" waited=0 bad svc st hl rc want
  shift 2 || true
  want=" ${*:-$SERVICES} "
  [[ "$DRY_RUN" == 1 ]] && { say "[dry-run] Health 대기 생략 (최대 ${timeout}s)"; return 0; }
  while :; do
    bad=""
    while read -r svc st hl rc; do
      [[ "$want" == *" $svc "* ]] || continue
      [[ "$st" == running && ( "$hl" == healthy || "$hl" == none ) ]] || bad+="$svc $st/$hl; "
    done < <(service_health)
    if [[ -z "$bad" ]]; then say "healthy : ${want} (${waited}s)"; return 0; fi
    if (( waited >= timeout )); then say "Health 시간 초과 (${timeout}s): $bad"; exit 4; fi
    sleep "$interval"; waited=$((waited + interval))
  done
}

# ---------------------------------------------------------------- Backup (backup-restore.md)
BACKUP_PARTIAL=""
backup_fail() {
  local reason="$1" alert="$2"
  [[ -n "$BACKUP_PARTIAL" && -d "$BACKUP_PARTIAL" ]] && rm -rf "$BACKUP_PARTIAL"
  ops_log backup FAILED "$reason"
  [[ "$alert" == 1 ]] && printf 'Backup 실패 : %s\n' "$reason" | send_alert backup-failed "Backup 실패 (MON-13)"
  fail 4 "BACKUP_FAILED: $reason"
}

cmd_backup() {
  local label=manual photos alert=0 id d rev ver size includes=db min
  photos="$(cfg OPS_BACKUP_PHOTOS yes)"
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --label) label="${2:-}"; shift 2 ;;
      --photos) photos="${2:-}"; shift 2 ;;
      --alert) alert=1; shift ;;
      *) fail 9 "backup 인자 오류: $1" ;;
    esac
  done
  [[ "$label" =~ ^(daily|manual|pre-migrate|pre-restore)$ ]] || fail 9 "--label 값 오류: $label"
  [[ "$photos" =~ ^(yes|no)$ ]] || fail 9 "--photos yes|no"
  id="$(date -u +%Y%m%dT%H%M%SZ)-$label"; d="$BACKUP_DIR/$id"
  if [[ "$DRY_RUN" == 1 ]]; then
    say "[dry-run] Backup $id → $d (photos=$photos)"
    say "[dry-run] exec -T db pg_dump -U $MIG_USER -d $DB_NAME -Fc | age -R $RECIPIENT -o $d.partial/db.dump.age"
    [[ "$photos" == yes ]] && say "[dry-run] exec -T api tar -C /data [--newer-mtime <직전 사진 Backup>] -cf - meal-photos (BACKUP_PHOTOS_FULL_DAYS마다 전체) | age -R $RECIPIENT -o $d.partial/photos.tar.age"
    say "[dry-run] manifest.txt, sha256sums.txt, status 작성 → mv $d.partial $d → prune $(cfg BACKUP_RETENTION_DAYS 14)일"
    return 0
  fi
  need_compose_file
  command -v age >/dev/null 2>&1 || backup_fail "age 없음 (Host 준비 backup-restore.md 3.1)" "$alert"
  [[ -s "$RECIPIENT" ]] || backup_fail "Backup 공개 Key 없음 ($RECIPIENT)" "$alert"
  [[ -d "$BACKUP_DIR" && -w "$BACKUP_DIR" ]] || backup_fail "Backup 디렉터리 없음·쓰기 불가 ($BACKUP_DIR)" "$alert"
  [[ -n "$(cid db)" ]] || backup_fail "db Container 없음" "$alert"
  BACKUP_PARTIAL="$d.partial"; mkdir -p "$BACKUP_PARTIAL"
  say "Database Dump (pg_dump custom → age 공개 Key 암호화, 평문 파일 없음)"
  exec_db pg_dump -U "$MIG_USER" -d "$DB_NAME" -Fc | age -R "$RECIPIENT" -o "$BACKUP_PARTIAL/db.dump.age" \
    || backup_fail "pg_dump 또는 암호화 실패" "$alert"
  size="$(stat -c %s "$BACKUP_PARTIAL/db.dump.age")"; min="$(cfg BACKUP_MIN_DB_BYTES 1024)"
  ((size >= min)) || backup_fail "Dump 크기 비정상 ($size < $min Byte)" "$alert"
  local pmode="" pbase="" psince="" tar_opts=()
  if [[ "$photos" == yes ]]; then
    photo_plan "$id"   # PHOTO_MODE, PHOTO_BASE, PHOTO_SINCE
    pmode="$PHOTO_MODE"; pbase="$PHOTO_BASE"; psince="$PHOTO_SINCE"
    [[ "$pmode" == incremental ]] && tar_opts=(--newer-mtime "$psince")
    say "Meal Photo 묶음 ($pmode${psince:+, since $psince}) (tar → age)"
    { exec_api tar -C /data "${tar_opts[@]}" -cf - meal-photos 2>/dev/null || compose_ro run --rm --no-deps -T --entrypoint tar api -C /data "${tar_opts[@]}" -cf - meal-photos; } \
      | age -R "$RECIPIENT" -o "$BACKUP_PARTIAL/photos.tar.age" || backup_fail "Meal Photo 묶음 실패" "$alert"
    includes="db,photos"
  fi
  for f in "$BACKUP_PARTIAL"/*.age; do [[ "$(head -c 21 "$f")" == "age-encryption.org/v1" ]] || backup_fail "암호화 Header 불일치 $(basename "$f")" "$alert"; done
  rev="$(psql_db 'select version_num from platform.alembic_version' 2>/dev/null || echo unknown)"
  ver="$(read_file "$DIR/current-version")"
  {
    printf 'BackupId=%s\nLabel=%s\nEnv=%s\nCreatedAt=%s\nCreatedEpoch=%s\n' "$id" "$label" "$ENV_NAME" "$(date -u '+%Y-%m-%dT%H:%M:%SZ')" "$(date +%s)"
    printf 'AppVersion=%s\nMigrationRevision=%s\nIncludes=%s\nEncryption=age\nRecipientSha256=%s\n' "${ver:-none}" "${rev//$'\n'/,}" "$includes" "$(sha256sum "$RECIPIENT" | awk '{print $1}')"
    [[ -n "$pmode" ]] && printf 'PhotosMode=%s\nPhotosBase=%s\nPhotosSince=%s\n' "$pmode" "$pbase" "$psince"
  } > "$BACKUP_PARTIAL/manifest.txt"
  (cd "$BACKUP_PARTIAL" && sha256sum ./*.age manifest.txt > sha256sums.txt && sha256sum -c --quiet sha256sums.txt) || backup_fail "SHA-256 확인 실패" "$alert"
  mv "$BACKUP_PARTIAL" "$d"; BACKUP_PARTIAL=""
  printf 'Result=OK\nOffsite=%s\n' "$([[ -n "$(cfg OPS_BACKUP_OFFSITE)" ]] && echo PENDING || echo NONE)" > "$d/status"
  say "Backup 완료 : $id ($(du -sm "$d" | awk '{print $1}') MB, $includes, revision ${rev:-?})"
  offsite_copy "$id" "$alert"
  ops_log backup DONE "$id $includes revision=$rev"
  cmd_backup_prune "$(cfg BACKUP_RETENTION_DAYS 14)"
}

# Host 밖 저장소 복사 (OPS_BACKUP_OFFSITE=<SSH 별칭>:<경로>, Host의 ~/.ssh/config 별칭 사용. SI-12)
offsite_copy() {
  local id="$1" alert="$2" target alias path
  target="$(cfg OPS_BACKUP_OFFSITE)"; [[ -n "$target" ]] || { say "OPS_BACKUP_OFFSITE 미설정 : 개발 PC Pull(backup.sh --pull)로 Host 밖 보관"; return 0; }
  alias="${target%%:*}"; path="${target#*:}"
  if scp -q -o BatchMode=yes -r "$BACKUP_DIR/$id" "$alias:$path/" \
     && ssh -o BatchMode=yes "$alias" "cd '$path/$id' && sha256sum -c --quiet sha256sums.txt"; then
    sed -i 's/^Offsite=.*/Offsite=OK/' "$BACKUP_DIR/$id/status"; say "Host 밖 복사 OK : $alias"
  else
    sed -i 's/^Offsite=.*/Offsite=FAILED/' "$BACKUP_DIR/$id/status"
    ops_log backup-offsite FAILED "$id"
    [[ "$alert" == 1 ]] && printf 'Host 밖 복사 실패 : %s\n' "$id" | send_alert backup-offsite "Backup Host 밖 복사 실패 (MON-13)"
    fail 4 "BACKUP_OFFSITE_FAILED: $id (Host 안 Backup은 정상)"
  fi
}

# Meal Photo : BACKUP_PHOTOS_FULL_DAYS(7일)마다 전체, 그 사이에는 직전 사진 Backup 이후 바뀐 파일만 (증분). 사진 파일은 만들어진 뒤 바뀌지 않는다.
photo_plan() {
  local id="$1" d last_full="" last_photo="" e full_days now
  full_days="$(cfg BACKUP_PHOTOS_FULL_DAYS 7)"; now="$(date +%s)"
  PHOTO_MODE=full; PHOTO_BASE="$id"; PHOTO_SINCE=""
  for d in $(find "$BACKUP_DIR" -mindepth 2 -maxdepth 2 -name photos.tar.age -printf '%h\n' 2>/dev/null | grep -v '\.partial$' | sort); do
    [[ "$(kv "$d/status" Result)" == OK ]] || continue
    last_photo="$d"
    [[ "$(kv "$d/manifest.txt" PhotosMode)" == full ]] && last_full="$d"
  done
  [[ -n "$last_full" && -n "$last_photo" ]] || return 0
  e="$(kv "$last_full/manifest.txt" CreatedEpoch)"
  (( now - ${e:-0} < full_days * 86400 )) || return 0
  PHOTO_MODE=incremental; PHOTO_BASE="$(basename "$last_full")"
  # 직전 사진 Backup 시작 10분 전부터 (시각 차이 여유, 중복 파일은 복원 시 건너뛴다)
  e="$(kv "$last_photo/manifest.txt" CreatedEpoch)"
  PHOTO_SINCE="$(date -u -d "@$(( ${e:-0} - 600 ))" '+%Y-%m-%d %H:%M:%S UTC')"
}

# backup-chain <ID> : 그 Backup의 사진을 복원하는 데 필요한 Backup ID 목록 (전체 → 증분 순서)
cmd_backup_chain() {
  local id="${1:-}" base d mode b
  valid_backup_id "$id"
  [[ -f "$BACKUP_DIR/$id/manifest.txt" ]] || fail 7 "Backup 없음: $id"
  mode="$(kv "$BACKUP_DIR/$id/manifest.txt" PhotosMode)"
  [[ -n "$mode" ]] || fail 7 "Meal Photo가 없는 Backup이다: $id"
  base="$(kv "$BACKUP_DIR/$id/manifest.txt" PhotosBase)"
  [[ -f "$BACKUP_DIR/$base/manifest.txt" ]] || fail 7 "PHOTO_CHAIN_BROKEN: 기준 전체 Backup $base 가 보관 기간 만료로 없다. 더 최근 Backup을 --photos-from으로 지정한다"
  for d in "$BACKUP_DIR"/*/; do
    b="$(basename "$d")"
    [[ -f "$d/photos.tar.age" && ( "$b" == "$base" || "$(kv "$d/manifest.txt" PhotosBase)" == "$base" ) ]] || continue
    [[ "$b" < "$id" || "$b" == "$id" ]] && printf '%s\n' "$b"
  done | sort
}

cmd_backup_list() {
  local d id
  [[ -d "$BACKUP_DIR" ]] || { say "Backup 디렉터리 없음: $BACKUP_DIR"; return 0; }
  printf '%-34s %-8s %-10s %-12s %-12s %-14s %s\n' BACKUP_ID RESULT INCLUDES PHOTOS APP_VERSION REVISION SIZE_MB
  for d in "$BACKUP_DIR"/*/; do
    [[ -f "$d/manifest.txt" ]] || continue
    id="$(basename "$d")"
    printf '%-34s %-8s %-10s %-12s %-12s %-14s %s\n' "$id" "$(kv "$d/status" Result)" "$(kv "$d/manifest.txt" Includes)" "$(kv "$d/manifest.txt" PhotosMode)" "$(kv "$d/manifest.txt" AppVersion)" "$(kv "$d/manifest.txt" MigrationRevision)" "$(du -sm "$d" | awk '{print $1}')"
  done
}
valid_backup_id() { [[ "$1" =~ ^[0-9]{8}T[0-9]{6}Z-(daily|manual|pre-migrate|pre-restore)$ ]] || fail 9 "Backup ID 형식 오류: '$1'"; }
cmd_backup_verify() {
  local id="${1:-}"; valid_backup_id "$id"
  [[ -d "$BACKUP_DIR/$id" ]] || fail 7 "Backup 없음: $id"
  (cd "$BACKUP_DIR/$id" && sha256sum -c sha256sums.txt) || fail 4 "BACKUP_INTEGRITY_MISMATCH: $id"
  cat "$BACKUP_DIR/$id/manifest.txt"
}
cmd_backup_prune() {
  local days="${1:-$(cfg BACKUP_RETENTION_DAYS 14)}" now d epoch newest n=0
  [[ "$days" =~ ^[0-9]+$ && "$days" -ge 1 ]] || fail 9 "보관 일수 오류: $days"
  [[ -d "$BACKUP_DIR" ]] || return 0
  now="$(date +%s)"; newest="$(latest_backup)"
  for d in "$BACKUP_DIR"/*/; do
    d="${d%/}"
    if [[ "$d" == *.partial ]]; then [[ -n "$(find "$d" -maxdepth 0 -mmin +1440)" ]] && { run rm -rf "$d"; say "삭제 (중단된 Backup) $(basename "$d")"; }; continue; fi
    [[ -f "$d/manifest.txt" ]] || continue
    epoch="$(kv "$d/manifest.txt" CreatedEpoch)"
    [[ "$(basename "$d")" == "$newest" ]] && continue          # 최근 1개는 항상 유지
    if (( now - ${epoch:-$now} > days * 86400 )); then run rm -rf "$d"; say "삭제 (보관 ${days}일 초과) $(basename "$d")"; n=$((n+1)); fi
  done
  ops_log backup-prune DONE "removed=$n days=$days"
}

# ---------------------------------------------------------------- Schema 변경 (runbook-schema-migration.md)
migrate_file() { local v="$1"; if [[ -f "$DIR/releases/$v/pkg/compose.migrate.yaml" ]]; then printf 'releases/%s/pkg/compose.migrate.yaml' "$v"; else printf 'compose.migrate.yaml'; fi; }
need_version() { [[ "${1:-}" =~ ^[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z.]+)?$ ]] || fail 9 "버전 형식 오류: '${1:-}'"; }
need_image() { local img; img="$(cfg BACKEND_IMAGE "$(envv BACKEND_IMAGE bapsimlog-backend)"):$1"; docker image inspect "$img" >/dev/null 2>&1 || fail 1 "Image 없음: $img (transfer.sh 후 migrate.sh가 install 수행)"; }
migrate_run() { # version args...
  local v="$1"; shift; compose_cmd
  # 대상 버전 Image로 실행 : Shell 환경 변수 APP_VERSION이 .env 값보다 우선한다 (Compose v1·v2 공통)
  (cd "$DIR" && export APP_VERSION="$v" && run "${COMPOSE[@]}" -p "$APP" -f compose.yaml -f "$(migrate_file "$v")" run --rm --no-deps -T migrate "$@")
}
cmd_migrate_status() {
  local v="${1:-}"
  need_compose_file
  say "current_revision=$(psql_db 'select version_num from platform.alembic_version' 2>/dev/null || echo 'none (Schema 없음)')"
  if [[ -n "$v" ]]; then
    need_version "$v"; need_image "$v"
    say "target_version=$v"
    DRY_RUN=0 migrate_run "$v" python -m bapsimlog.main.migrate heads | sed 's/^/[host] target_head=/'
  fi
}
# 새 Host 최초 Schema 생성 전 : 배포 Script가 보낸 .env.next·secrets/*.next와 대상 패키지 Compose 파일로 db만 기동한다.
# 이후 migrate-apply --initial → release.sh(첫 배포)가 나머지 서비스를 기동한다.
cmd_bootstrap_db() {
  local v="${1:-}" rel f base
  need_version "$v"; rel="$DIR/releases/$v/pkg"
  [[ -z "$(read_file "$DIR/current-version")" ]] || fail 7 "운영 중인 버전이 있다 ($(read_file "$DIR/current-version")). bootstrap-db는 새 Host에서만"
  [[ -f "$rel/.extracted" || "$DRY_RUN" == 1 ]] || fail 1 "releases/$v 설치 안 됨 (install 먼저)"
  if [[ ! -f "$DIR/.env" ]]; then [[ -f "$DIR/.env.next" || "$DRY_RUN" == 1 ]] || fail 1 ".env.next 없음 (설정 전달 먼저)"; run cp -p "$DIR/.env.next" "$DIR/.env"; fi
  for f in "$DIR"/secrets/*.next; do [[ -e "$f" ]] || continue; base="${f%.next}"; [[ -f "$base" ]] || run cp -p "$f" "$base"; done
  if [[ "$DRY_RUN" != 1 ]]; then
    if grep -q '^APP_VERSION=' "$DIR/.env"; then sed -i "s/^APP_VERSION=.*/APP_VERSION=$v/" "$DIR/.env"; else echo "APP_VERSION=$v" >> "$DIR/.env"; fi
  fi
  run cp -p "$rel/compose.yaml" "$DIR/compose.yaml"
  [[ -f "$rel/compose.migrate.yaml" || "$DRY_RUN" == 1 ]] && run cp -p "$rel/compose.migrate.yaml" "$DIR/compose.migrate.yaml"
  run rm -rf "$DIR/edge"; run cp -rp "$rel/edge" "$DIR/edge"
  say "db만 기동 (Database 초기화 : migration_owner, 초기화 Script가 app_rw·ops_readonly Role 생성)"
  compose_cmd; (cd "$DIR" && run "${COMPOSE[@]}" -p "$APP" -f compose.yaml up -d --no-recreate db)
  cmd_wait_health 180 5 db
  ops_log bootstrap-db DONE "$v"
}

cmd_migrate_apply() {
  local v="${1:-}" initial="${2:-}" before after
  need_version "$v"; need_compose_file
  [[ -f "$DIR/secrets/migrate.secrets.env" ]] || fail 1 "secrets/migrate.secrets.env 없음 (release.sh가 배치)"
  [[ "$DRY_RUN" == 1 ]] || need_image "$v"
  before="$(psql_db 'select version_num from platform.alembic_version' 2>/dev/null || echo none)"
  # --initial : 최초 Schema 생성 (직전 Backup 생략 허용). Schema가 이미 있으면 거부한다.
  [[ "$initial" != --initial || "$before" == none || "$DRY_RUN" == 1 ]] || fail 7 "Schema가 이미 있다 (revision $before). --initial 없이 직전 Backup 후 적용한다"
  say "Migration 적용 ($v, 이전 revision $before) — 데이터 변경 있음"
  if ! migrate_run "$v" python -m bapsimlog.main.migrate upgrade; then
    ops_log migrate FAILED "$v from=$before"; fail 4 "MIGRATION_FAILED: $v (runbook-schema-migration.md 실패 시)"
  fi
  after="$(psql_db 'select version_num from platform.alembic_version' 2>/dev/null || echo '?')"
  say "Migration 완료 : $before → $after"
  ops_log migrate DONE "$v from=$before to=$after"
}
cmd_migrate_downgrade() {
  local v="${1:-}" rev="${2:-}"
  need_version "$v"; [[ "$rev" =~ ^[A-Za-z0-9_]+$ ]] || fail 9 "REVISION 형식 오류"
  need_compose_file; [[ "$DRY_RUN" == 1 ]] || need_image "$v"
  say "Migration 되돌리기 ($v → $rev) — 데이터 변경 있음"
  migrate_run "$v" python -m bapsimlog.main.migrate downgrade "$rev" || { ops_log migrate-downgrade FAILED "$v to=$rev"; fail 4 "DOWNGRADE_FAILED"; }
  ops_log migrate-downgrade DONE "$v to=$rev"
}

# ---------------------------------------------------------------- 복원 (backup-restore.md 4절, WA-40 재삭제)
RESTORE_DIR="$DIR/restore/$RUN_ID"
cmd_restore_prepare() {
  local since="${1:-}"
  [[ "$since" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9:]{8}Z$ ]] || fail 9 "BACKUP_CREATED_AT 형식 오류 (예: 2026-12-12T03:30:00Z)"
  need_compose_file
  run mkdir -p "$RESTORE_DIR"; run chmod 700 "$RESTORE_DIR"
  if [[ "$DRY_RUN" == 1 ]]; then say "[dry-run] admin export-deleted-accounts --since $since > restore/$RUN_ID/deleted-accounts.txt"; return 0; fi
  # Backup 이후 삭제된 Account ID (현재 운영 Database의 Deletion Record + AUDIT-USER-002). Account ID만, 개인 데이터 없음.
  if exec_api python -m bapsimlog.main.admin export-deleted-accounts --since "$since" > "$RESTORE_DIR/deleted-accounts.txt" 2>/dev/null; then
    say "Backup 이후 삭제 Account $(grep -c . "$RESTORE_DIR/deleted-accounts.txt" || true)건 수집 (ID만)"
  else
    : > "$RESTORE_DIR/deleted-accounts.txt"
    say "WARN 현재 Database에서 삭제 목록을 가져오지 못했다 (Database 손상 가능). 복원본 Deletion Record만 쓴다 → backup-restore.md 4.2 Step 5 수동 목록 확인"
  fi
  chmod 600 "$RESTORE_DIR/deleted-accounts.txt"
  ops_log restore-prepare DONE "since=$since"
}
cmd_restore_add_ids() {
  local n
  [[ "$DRY_RUN" == 1 ]] && { cat >/dev/null; say "[dry-run] 추가 ID 저장 생략"; return 0; }
  [[ -d "$RESTORE_DIR" ]] || fail 7 "restore-prepare 먼저"
  grep -E '^[0-9A-Za-z-]{8,64}$' >> "$RESTORE_DIR/deleted-accounts.txt" || true
  n="$(sort -u "$RESTORE_DIR/deleted-accounts.txt" | grep -c . || true)"; say "삭제 대상 ID 합계 ${n}건"
}
cmd_restore_close() {
  need_compose_file
  say "서비스 닫기 : edge → api·worker 중지 (db 유지) — 서비스 중단"
  compose stop edge; compose stop api worker
  ops_log restore-close DONE "edge api worker stopped"
}
cmd_restore_db_load() {
  need_compose_file
  if [[ "$DRY_RUN" == 1 ]]; then cat >/dev/null; say "[dry-run] exec -T db : dropdb --force $DB_NAME → createdb -O $MIG_USER → pg_restore --exit-on-error (표준 입력)"; return 0; fi
  [[ -z "$(compose_ro ps -q api 2>/dev/null | xargs -r docker inspect --format '{{.State.Running}}' | grep true || true)" ]] || fail 7 "api가 실행 중이다. restore-close 먼저"
  compose up -d --no-recreate db; cmd_wait_health 120 5 db
  say "Database 교체 (데이터 변경 있음) : $DB_NAME"
  exec_db sh -c 'dropdb -U "$1" --if-exists --force "$2" && createdb -U "$1" -O "$1" "$2" && pg_restore -U "$1" -d "$2" --exit-on-error' sh "$MIG_USER" "$DB_NAME" \
    || { ops_log restore-db FAILED "$DB_NAME"; fail 4 "RESTORE_DB_FAILED (pre-restore Backup으로 다시 복원 가능)"; }
  say "restored_revision=$(psql_db 'select version_num from platform.alembic_version' 2>/dev/null || echo '?')"
  ops_log restore-db DONE "$DB_NAME"
}
cmd_restore_photos_load() {
  local mode="${1:-}" opt=()
  case "$mode" in replace) ;; missing-only) opt=(--skip-old-files) ;; *) fail 9 "mode: replace | missing-only" ;; esac
  need_compose_file
  if [[ "$DRY_RUN" == 1 ]]; then cat >/dev/null; say "[dry-run] run --rm --no-deps -T --entrypoint tar api -C /data -xf - ${opt[*]}"; return 0; fi
  compose_ro run --rm --no-deps -T --entrypoint tar api -C /data -xf - "${opt[@]}" || { ops_log restore-photos FAILED "$mode"; fail 4 "RESTORE_PHOTOS_FAILED"; }
  ops_log restore-photos DONE "$mode"
}
cmd_restore_redelete() {
  local out remaining
  need_compose_file
  if [[ "$DRY_RUN" == 1 ]]; then say "[dry-run] up -d db api worker (edge 닫힘) → admin redelete-accounts --ids-stdin → admin photo-reconcile --delete-orphan-files"; return 0; fi
  compose up -d --no-recreate db api worker; cmd_wait_health 180 5 db api worker
  [[ -f "$RESTORE_DIR/deleted-accounts.txt" ]] || : > "$RESTORE_DIR/deleted-accounts.txt"
  # 복원본 account_deletion_record 전체 + 표준 입력 ID 목록을 재삭제한다 (AP-OPS-005, data-classification.md 6절)
  out="$(sort -u "$RESTORE_DIR/deleted-accounts.txt" | exec_api python -m bapsimlog.main.admin redelete-accounts --ids-stdin)" \
    || { ops_log restore-redelete FAILED -; fail 4 "REDELETE_FAILED : edge를 열지 않는다"; }
  printf '%s\n' "$out" | sed 's/^/[host] /'
  remaining="$(printf '%s\n' "$out" | awk -F= '$1=="remaining_deleted_accounts"{print $2}')"
  [[ "${remaining:-1}" == 0 ]] || { ops_log restore-redelete FAILED "remaining=${remaining:-?}"; fail 4 "삭제 Account 잔존 ${remaining:-?}건 : edge를 열지 않는다 (NFR-BACKUP-004)"; }
  exec_api python -m bapsimlog.main.admin photo-reconcile --delete-orphan-files | sed 's/^/[host] /' || say "WARN photo-reconcile 실패 (서비스 개방 후 다시 실행)"
  ops_log restore-redelete DONE "remaining=0"
}
cmd_restore_open() {
  need_compose_file
  compose up -d --no-recreate; cmd_wait_health 180 5
  [[ -d "$RESTORE_DIR" ]] && run rm -rf "$RESTORE_DIR"
  say "서비스 개방 (edge 기동)"
  ops_log restore-open DONE "service opened"
}

# ---------------------------------------------------------------- backend 관리 명령 (허용 목록)
ADMIN_ALLOWED="security-report audit-query revoke-sessions cleanup-tasks close-cleanup-task data-access ai-usage export-deleted-accounts redelete-accounts photo-reconcile orphan-check send-alert"
ADMIN_RECORDED="revoke-sessions close-cleanup-task data-access redelete-accounts photo-reconcile"
cmd_admin() {
  local sub="${1:-}" rc=0
  [[ " $ADMIN_ALLOWED " == *" $sub "* ]] || fail 9 "허용하지 않는 관리 명령: '$sub' (허용: $ADMIN_ALLOWED)"
  need_compose_file
  if [[ "$DRY_RUN" == 1 ]]; then say "[dry-run] exec -T api python -m bapsimlog.main.admin $*"; return 0; fi
  exec_api python -m bapsimlog.main.admin "$@" || rc=$?
  if [[ " $ADMIN_RECORDED " == *" $sub "* ]]; then ops_log "admin $sub" "$([[ $rc == 0 ]] && echo DONE || echo FAILED)" "${*:2}"; fi
  return "$rc"
}

# Database 계정 비밀번호 변경 (security-operations.md 2.2). 비밀번호는 표준 입력 한 줄로만 받는다 (인자·출력·Log 없음).
cmd_db_set_password() {
  local role="${1:-}" pw
  [[ "$role" =~ ^(app_rw|migration_owner|ops_readonly)$ ]] || fail 9 "role: app_rw | migration_owner | ops_readonly"
  IFS= read -r pw || true
  [[ ${#pw} -ge 24 && "$pw" =~ ^[A-Za-z0-9_.~+/=-]+$ ]] || fail 9 "비밀번호 형식 : 24자 이상, 영문·숫자·_.~+/=- 만 (값은 출력하지 않음)"
  need_compose_file
  if [[ "$DRY_RUN" == 1 ]]; then say "[dry-run] exec -T db psql -f - : ALTER ROLE $role PASSWORD (표준 입력, 값 출력 안 함)"; return 0; fi
  printf "\\set pw '%s'\nALTER ROLE %s PASSWORD :'pw';\n" "$pw" "$role" | exec_db psql -U "$MIG_USER" -d "$DB_NAME" -v ON_ERROR_STOP=1 -q -f - >/dev/null \
    || { ops_log db-set-password FAILED "$role"; fail 4 "ALTER ROLE 실패 ($role)"; }
  unset pw
  say "비밀번호 변경 완료 : $role (다음 : release.sh --config-only 로 Container Secret 갱신)"
  ops_log db-set-password DONE "$role"
}

cmd_record() {
  local action="${1:-}" detail="${2:-}"
  [[ "$action" =~ ^[a-z][a-z0-9-]{1,40}$ ]] || fail 9 "action 형식 오류 (예: firewall-change)"
  ops_log "manual:$action" DONE "$detail"
  say "기록 : $action"
}

cmd_send_alert() { local subject="${1:-}"; [[ -n "$subject" ]] || fail 9 "subject 필요"; send_alert "manual-$(date +%s)" "$subject"; }

# ---------------------------------------------------------------- 정리 (maintenance.md)
rotate_file() { local f="$1"; [[ -f "$f" && "$(stat -c %s "$f")" -gt 10485760 ]] && { run mv "$f" "$f.1"; say "회전 $(basename "$f")"; }; return 0; }
cmd_cleanup() {
  local do_b=0 do_i=0 do_l=0
  [[ $# -eq 0 ]] && { do_b=1; do_i=1; do_l=1; }
  while [[ $# -gt 0 ]]; do case "$1" in --backups) do_b=1 ;; --images) do_i=1 ;; --logs) do_l=1 ;; *) fail 9 "cleanup 인자 오류: $1" ;; esac; shift; done
  [[ "$do_b" == 1 ]] && cmd_backup_prune "$(cfg BACKUP_RETENTION_DAYS 14)"
  if [[ "$do_i" == 1 ]]; then say "사용하지 않는 Image(dangling) 정리 — Release Image는 src/deploy/cleanup.sh가 정리"; run docker image prune -f; fi
  if [[ "$do_l" == 1 ]]; then
    [[ -d "$STATE_DIR" ]] && run find "$STATE_DIR" -type f -mtime +2 -delete
    rotate_file "$LOG_DIR/ops-cron.log"; rotate_file "$LOG_DIR/alerts.log"
    [[ -d "$DIR/restore" ]] && run find "$DIR/restore" -mindepth 1 -maxdepth 1 -type d -mtime +1 -exec rm -rf {} +
  fi
  ops_log cleanup DONE "backups=$do_b images=$do_i logs=$do_l"
}

# ---------------------------------------------------------------- Host Cron (schedule.sh)
cron_block() {
  local base="PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin bash $DIR/bin/host-ops.sh --dir $DIR --run-id cron --operator cron"
  local out=">> $DIR/logs/ops-cron.log 2>&1"
  printf '# BEGIN %s-ops (schedule.sh가 관리, 직접 수정하지 않는다)\n' "$APP"
  printf '%s %s healthcheck --alert --quiet %s\n' "$(cfg CRON_HEALTHCHECK '*/5 * * * *')" "$base" "$out"
  printf '%s %s security-report --alert %s\n' "$(cfg CRON_SECURITY_REPORT '*/15 * * * *')" "$base" "$out"
  printf '%s %s security-report --daily %s\n' "$(cfg CRON_DAILY_REPORT '0 9 * * *')" "$base" "$out"
  printf '%s %s backup --label daily --alert %s\n' "$(cfg CRON_BACKUP '30 3 * * *')" "$base" "$out"
  printf '%s %s cleanup %s\n' "$(cfg CRON_CLEANUP '0 4 * * 0')" "$base" "$out"
  printf '# END %s-ops\n' "$APP"
}
cmd_schedule() {
  local action="${1:-show}" current
  current="$(crontab -l 2>/dev/null || true)"
  current="$(printf '%s\n' "$current" | sed "/^# BEGIN $APP-ops/,/^# END $APP-ops/d")"
  case "$action" in
    show) crontab -l 2>/dev/null | sed -n "/^# BEGIN $APP-ops/,/^# END $APP-ops/p"; say "설치될 내용 :"; cron_block ;;
    install)
      if [[ "$DRY_RUN" == 1 ]]; then say "[dry-run] crontab 설치 :"; cron_block; return 0; fi
      mkdir -p "$LOG_DIR"
      { [[ -n "${current//[$'\n' ]/}" ]] && printf '%s\n' "$current"; cron_block; } | crontab -
      say "Cron 설치 완료 (시간대 $(date +%Z))"; ops_log schedule-install DONE "-" ;;
    remove)
      if [[ "$DRY_RUN" == 1 ]]; then say "[dry-run] crontab에서 $APP-ops 블록 삭제"; return 0; fi
      printf '%s\n' "$current" | crontab -; say "Cron 삭제 완료"; ops_log schedule-remove DONE "-" ;;
    *) fail 9 "schedule install|remove|show" ;;
  esac
}

case "$CMD" in
  check) cmd_check ;;
  status) cmd_status ;;
  logs) cmd_logs "$@" ;;
  healthcheck) cmd_healthcheck "$@" ;;
  security-report) cmd_security_report "$@" ;;
  start) cmd_start "$@" ;;
  stop) cmd_stop "$@" ;;
  restart) cmd_restart "$@" ;;
  wait-health) cmd_wait_health "$@" ;;
  backup) cmd_backup "$@" ;;
  backup-list) cmd_backup_list ;;
  backup-verify) cmd_backup_verify "$@" ;;
  backup-chain) cmd_backup_chain "$@" ;;
  backup-prune) cmd_backup_prune "$@" ;;
  migrate-status) cmd_migrate_status "$@" ;;
  bootstrap-db) cmd_bootstrap_db "$@" ;;
  migrate-apply) cmd_migrate_apply "$@" ;;
  migrate-downgrade) cmd_migrate_downgrade "$@" ;;
  restore-prepare) cmd_restore_prepare "$@" ;;
  restore-add-ids) cmd_restore_add_ids ;;
  restore-close) cmd_restore_close ;;
  restore-db-load) cmd_restore_db_load ;;
  restore-photos-load) cmd_restore_photos_load "$@" ;;
  restore-redelete) cmd_restore_redelete ;;
  restore-open) cmd_restore_open ;;
  admin) cmd_admin "$@" ;;
  record) cmd_record "$@" ;;
  db-set-password) cmd_db_set_password "$@" ;;
  send-alert) cmd_send_alert "$@" ;;
  cleanup) cmd_cleanup "$@" ;;
  schedule) cmd_schedule "$@" ;;
  *) usage >&2; exit 9 ;;
esac
