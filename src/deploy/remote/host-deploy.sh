#!/usr/bin/env bash
# 배포 대상 Host(Ubuntu 24.04)에서 실행되는 배포 작업. 개발 PC의 release.sh 등이 ssh로 호출한다.
#   ssh <DEPLOY_HOST> bash -s -- --dir <DEPLOY_DIR> --app <APP_NAME> <subcommand> [args] < host-deploy.sh
# Docker Compose v2(docker compose)와 v1 1.29.2(docker-compose)를 모두 지원한다 (WA-04).
# Secret 값을 출력하지 않는다. 표준 입력으로 받은 값은 파일(600)로만 쓴다.
set -Eeuo pipefail
umask 077

usage() {
  cat <<'EOF'
사용법: host-deploy.sh --dir <DEPLOY_DIR> --app <APP_NAME> [--run-id <ID>] [--dry-run] <subcommand> [args]

subcommand:
  check [min_free_mb]         Host 사전 점검 (OS, CPU, Docker, Compose, curl, Disk, 디렉터리)
  init                        DEPLOY_DIR 디렉터리 구조 생성 (최초 준비)
  lock <action> <version>     배포 잠금 획득 (이미 있으면 종료 코드 7)
  unlock                      배포 잠금 해제 (자기 run-id만)
  force-unlock                남은 잠금 강제 해제 (troubleshooting 절차에서만)
  state                       current-version, previous-version, 잠금, Compose 상태 출력
  receive-check <ver> <pkg>   releases/<ver>/의 패키지 SHA-256 확인
  install <ver> <pkg> <platform>  패키지 무결성 확인, 압축 해제, Image 적재·Platform 확인
  put-env                     표준 입력 → .env.next
  put-secret <service>        표준 입력 → secrets/<service>.secrets.env.next (600)
  activate <ver>              previous-version 기록, 설정 교체, Container 교체 (서비스 영향 있음)
  activate-config             현재 버전 그대로 설정·Secret만 교체하고 재기동
  wait-health <timeout> <interval>  모든 서비스 healthy 대기
  verify <ver> <log_minutes>  배포 후 확인 (Container, 버전, Health, 게시 Port, Log)
  commit <ver> <env> <operator> <action>  성공 기록 (current-version 갱신, logs/)
  revert <ver>                실패한 배포를 이전 설정·버전으로 되돌림 (release 자동 Rollback)
  rollback-check              되돌리기 가능 여부 (NO_PREVIOUS_VERSION, ROLLBACK_INCOMPATIBLE)
  rollback                    previous-version으로 Container 교체
  restore-config              .env.prev·secrets/*.prev로 설정을 되돌리고 재기동 (현재 버전 유지)
  record-verified <ver> <sha256>  (Test Host) Verification Record 기록
  get-verified <ver>          Verification Record 출력
  record-fail <ver> <env> <operator> <action> <reason>  실패 기록
  cleanup <keep>              보관 개수를 넘는 Release·Image 정리
  history [n]                 배포 기록 마지막 n줄

종료 코드: 0 성공 / 1 사전 확인 실패 / 2 패키지 확인 실패 / 4 확인 실패 / 7 상태 충돌 / 9 사용법 오류
EOF
}

DIR=""; APP=""; RUN_ID="manual"; DRY_RUN=0
while [[ $# -gt 0 ]]; do
  case "$1" in
    --dir) DIR="$2"; shift 2 ;;
    --app) APP="$2"; shift 2 ;;
    --run-id) RUN_ID="$2"; shift 2 ;;
    --dry-run) DRY_RUN=1; shift ;;
    -h|--help) usage; exit 0 ;;
    --) shift ;;
    -*) echo "ERROR: 알 수 없는 옵션 $1" >&2; exit 9 ;;
    *) break ;;
  esac
done
CMD="${1:-}"; [[ $# -gt 0 ]] && shift
[[ -n "$CMD" ]] || { usage; exit 9; }
[[ "$DIR" =~ ^/[A-Za-z0-9._/-]+$ && "$DIR" != "/" ]] || { echo "ERROR: --dir 절대 경로 필요" >&2; exit 9; }
[[ "$APP" =~ ^[a-z][a-z0-9-]*$ ]] || { echo "ERROR: --app 형식 오류" >&2; exit 9; }

LOCK_DIR="$DIR/.deploy.lock"
SERVICES="edge api worker db"

say()  { printf '[host %s] %s\n' "$(date '+%H:%M:%S')" "$*"; }
fail() { local c="$1"; shift; printf '[host %s] ERROR(%s): %s\n' "$(date '+%H:%M:%S')" "$c" "$*" >&2; exit "$c"; }
run()  { if [[ "$DRY_RUN" == 1 ]]; then printf '[dry-run host] %s\n' "$*"; else "$@"; fi; }
valid_version() { [[ "$1" =~ ^[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z.]+)?$ ]]; }
need_version() { valid_version "${1:-}" || fail 9 "버전 형식 오류: '${1:-}'"; }
read_file() { [[ -f "$1" ]] && tr -d '\r\n' < "$1" || true; }

compose_cmd() {
  if docker compose version >/dev/null 2>&1; then COMPOSE=(docker compose)
  elif command -v docker-compose >/dev/null 2>&1; then COMPOSE=(docker-compose)
  else fail 1 "docker compose / docker-compose가 없다"; fi
}
compose() { compose_cmd; (cd "$DIR" && run "${COMPOSE[@]}" -p "$APP" -f compose.yaml "$@"); }
compose_ro() { compose_cmd; (cd "$DIR" && "${COMPOSE[@]}" -p "$APP" -f compose.yaml "$@"); }

require_lock_owner() {
  [[ -d "$LOCK_DIR" ]] || fail 7 "잠금 없이 변경할 수 없다 (lock 먼저)"
  local owner; owner="$(read_file "$LOCK_DIR/run-id")"
  [[ "$owner" == "$RUN_ID" ]] || fail 7 "DEPLOYMENT_IN_PROGRESS: 잠금 소유자가 다르다 ($owner)"
}

log_line() { # ts run action env version result operator detail
  mkdir -p "$DIR/logs"
  printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$(date -u '+%Y-%m-%dT%H:%M:%SZ')" "$RUN_ID" "$@" >> "$DIR/logs/deploy-history.tsv"
}

# ---------------------------------------------------------------- subcommands
cmd_check() {
  local min_free="${1:-0}" os arch free docker_v compose_v ok=1
  os="$( . /etc/os-release 2>/dev/null && printf '%s %s' "${ID:-?}" "${VERSION_ID:-?}")"
  arch="$(uname -m)"
  say "os=$os"
  say "arch=$arch (linux/amd64 = x86_64)"
  if command -v docker >/dev/null 2>&1; then docker_v="$(docker version --format '{{.Server.Version}}' 2>/dev/null || echo 'no-permission')"; else docker_v="missing"; ok=0; fi
  say "docker=$docker_v"
  [[ "$docker_v" == no-permission ]] && { say "FAIL docker 실행 권한 없음 (배포 계정을 docker 그룹에)"; ok=0; }
  if docker compose version >/dev/null 2>&1; then compose_v="v2 $(docker compose version --short 2>/dev/null)"
  elif command -v docker-compose >/dev/null 2>&1; then compose_v="v1 $(docker-compose version --short 2>/dev/null)"
  else compose_v="missing"; ok=0; fi
  say "compose=$compose_v"
  local t; for t in curl sha256sum tar awk; do command -v "$t" >/dev/null 2>&1 && say "$t=ok" || { say "FAIL $t 없음"; ok=0; }; done
  if [[ -d "$DIR" ]]; then
    [[ -w "$DIR" ]] && say "deploy_dir=ok" || { say "FAIL $DIR 쓰기 권한 없음"; ok=0; }
    free="$(df -Pm "$DIR" | awk 'NR==2{print $4}')"
  else
    say "deploy_dir=missing (first-time-setup Step 5 init 필요)"; ok=0
    free="$(df -Pm / | awk 'NR==2{print $4}')"
  fi
  say "free_mb=$free"
  if [[ "$free" -lt "$min_free" ]]; then say "FAIL Disk 여유 부족 ($free < $min_free MB)"; ok=0; fi
  [[ "$ok" == 1 ]] || fail 1 "Host 사전 점검 실패"
  say "check OK"
}

cmd_init() {
  local d
  for d in "$DIR" "$DIR/bin" "$DIR/releases" "$DIR/logs" "$DIR/verified" "$DIR/data" "$DIR/data/pgdata" "$DIR/data/meal-photos" "$DIR/data/edge-data" "$DIR/data/edge-config"; do
    run mkdir -p "$d"
  done
  run mkdir -p "$DIR/secrets"
  run chmod 700 "$DIR/secrets"
  run chmod 750 "$DIR"
  say "디렉터리 구조 준비 완료: $DIR"
  say "다음: data/meal-photos 소유자 APP_UID, data/edge-* 소유자 EDGE_UID 지정 (first-time-setup Step 5, sudo 필요)"
}

cmd_lock() {
  local action="${1:-deploy}" version="${2:--}"
  [[ -d "$DIR" ]] || fail 1 "$DIR 없음 (최초 준비 필요)"
  if [[ "$DRY_RUN" == 1 ]]; then say "[dry-run] lock $action $version"; return 0; fi
  if mkdir "$LOCK_DIR" 2>/dev/null; then
    printf '%s' "$RUN_ID" > "$LOCK_DIR/run-id"
    printf '%s %s %s\n' "$(date -u '+%Y-%m-%dT%H:%M:%SZ')" "$action" "$version" > "$LOCK_DIR/info"
    say "잠금 획득 ($action $version)"
  else
    say "DEPLOYMENT_IN_PROGRESS: $(cat "$LOCK_DIR/info" 2>/dev/null || echo '정보 없음')"
    exit 7
  fi
}
cmd_unlock() {
  [[ -d "$LOCK_DIR" ]] || return 0
  [[ "$(read_file "$LOCK_DIR/run-id")" == "$RUN_ID" ]] || fail 7 "다른 실행의 잠금이다. force-unlock은 troubleshooting 절차를 따른다."
  run rm -rf "$LOCK_DIR"
}
cmd_force_unlock() { run rm -rf "$LOCK_DIR"; say "잠금 강제 해제"; log_line force-unlock - - done - "operator"; }

cmd_state() {
  say "current-version=$(read_file "$DIR/current-version")"
  say "previous-version=$(read_file "$DIR/previous-version")"
  say "pending-version=$(read_file "$DIR/pending-version")"
  if [[ -d "$LOCK_DIR" ]]; then say "lock=$(cat "$LOCK_DIR/info" 2>/dev/null)"; else say "lock=none"; fi
  if [[ -f "$DIR/compose.yaml" ]]; then compose_ro ps || true; fi
}

pkg_path() { printf '%s/releases/%s/%s' "$DIR" "$1" "$2"; }
cmd_receive_check() {
  local ver="$1" pkg="$2"; need_version "$ver"
  [[ "$pkg" =~ ^[A-Za-z0-9._-]+\.tar\.gz$ ]] || fail 9 "패키지 이름 오류"
  (cd "$DIR/releases/$ver" && grep -F "$pkg" sha256sums.txt | sha256sum -c -) >/dev/null 2>&1 \
    || fail 2 "PACKAGE_INTEGRITY_MISMATCH: $pkg"
  say "PACKAGE_OK $pkg"
}

cmd_install() {
  local ver="$1" pkg="$2" platform="$3" rel img ref plat
  need_version "$ver"; rel="$DIR/releases/$ver"
  cmd_receive_check "$ver" "$pkg"
  if [[ -f "$rel/pkg/.extracted" ]]; then
    say "이미 압축 해제됨 (같은 결과): $rel/pkg"
  else
    run rm -rf "$rel/pkg"; run mkdir -p "$rel/pkg"
    run tar -xzf "$rel/$pkg" -C "$rel/pkg" --strip-components=1
    run touch "$rel/pkg/.extracted"
  fi
  [[ "$DRY_RUN" == 1 ]] && { say "[dry-run] docker load / Platform 확인 생략"; return 0; }
  [[ -f "$rel/pkg/images.list" && -f "$rel/pkg/compose.yaml" && -f "$rel/pkg/VERSION" ]] || fail 2 "패키지 구성 파일 누락 (images.list, compose.yaml, VERSION)"
  grep -q "^Release=$ver\$" "$rel/pkg/VERSION" || fail 2 "VERSION 파일의 Release가 $ver 가 아니다"
  for img in "$rel"/pkg/images/*.tar; do
    say "docker load $(basename "$img")"
    docker load -i "$img" >/dev/null
  done
  # images.list : <ref>\t<image id>\t<source digest> (build-package.ps1 생성)
  local want_id got_id
  while IFS=$'\t' read -r ref want_id _; do
    [[ -z "$ref" || "$ref" == \#* ]] && continue
    docker image inspect "$ref" >/dev/null 2>&1 || fail 2 "Image 적재 확인 실패: $ref"
    plat="$(docker image inspect --format '{{.Os}}/{{.Architecture}}' "$ref")"
    [[ "$plat" == "$platform" ]] || fail 2 "Image Platform 불일치: $ref ($plat != $platform)"
    got_id="$(docker image inspect --format '{{.Id}}' "$ref")"
    [[ -z "$want_id" || "$got_id" == "$want_id" ]] || fail 2 "Image ID 불일치: $ref"
    say "IMAGE_OK $ref $plat"
  done < "$rel/pkg/images.list"
}

cmd_put_env() {
  [[ "$DRY_RUN" == 1 ]] && { cat >/dev/null; say "[dry-run] .env.next 저장 생략"; return 0; }
  require_lock_owner
  umask 027; cat > "$DIR/.env.next.tmp"; mv "$DIR/.env.next.tmp" "$DIR/.env.next"
  say ".env.next 저장 ($(grep -c '=' "$DIR/.env.next") Key)"
}
cmd_put_secret() {
  local svc="$1"; [[ "$svc" =~ ^(api|worker|db|migrate)$ ]] || fail 9 "service 이름 오류"
  [[ "$DRY_RUN" == 1 ]] && { cat >/dev/null; say "[dry-run] secrets/$svc.secrets.env.next 저장 생략"; return 0; }
  require_lock_owner
  mkdir -p "$DIR/secrets"; chmod 700 "$DIR/secrets"
  umask 077; cat > "$DIR/secrets/$svc.secrets.env.next"; chmod 600 "$DIR/secrets/$svc.secrets.env.next"
  say "secrets/$svc.secrets.env.next 저장 ($(grep -c '=' "$DIR/secrets/$svc.secrets.env.next" || true) Key, 값 출력 안 함)"
}

# 설정 Key 단위 차이만 출력 (값은 출력하지 않음, CTRL-SUPPLY-008)
key_diff() {
  local old="$1" new="$2" label="$3"
  [[ -f "$new" ]] || return 0
  [[ -f "$old" ]] || { say "$label: 새 파일"; return 0; }
  awk -F= -v label="$label" '
    FNR==NR { if ($0 !~ /^#/ && NF>1) { k=$1; sub(/^[^=]*=/,""); o[k]=$0 } next }
    $0 !~ /^#/ && NF>1 { k=$1; sub(/^[^=]*=/,""); n[k]=$0 }
    END {
      for (k in n) { if (!(k in o)) print "[host] " label " 추가: " k; else if (o[k]!=n[k]) print "[host] " label " 변경: " k }
      for (k in o) if (!(k in n)) print "[host] " label " 삭제: " k
    }' "$old" "$new"
}

# 설정 변경 기록 (AUDIT-OPS-002). Key 이름만 기록한다.
change_log() {
  if [[ "$DRY_RUN" == 1 ]]; then cat; return 0; fi
  mkdir -p "$DIR/logs"
  sed "s/^/$(date -u '+%Y-%m-%dT%H:%M:%SZ') $RUN_ID /" | tee -a "$DIR/logs/config-changes.log"
}

apply_next_config() {
  local f base
  if [[ -f "$DIR/.env.next" ]]; then
    key_diff "$DIR/.env" "$DIR/.env.next" ".env" | change_log
    [[ -f "$DIR/.env" ]] && run cp -p "$DIR/.env" "$DIR/.env.prev"
    run mv "$DIR/.env.next" "$DIR/.env"
  fi
  for f in "$DIR"/secrets/*.next; do
    [[ -e "$f" ]] || continue
    base="${f%.next}"
    key_diff "$base" "$f" "secrets/$(basename "$base")" | change_log
    [[ -f "$base" ]] && run cp -p "$base" "$base.prev"
    run mv "$f" "$base"
  done
  [[ -f "$DIR/.env" ]] || fail 1 ".env 없음 (설정 전달 실패)"
}

set_env_version() {
  local ver="$1"
  if [[ "$DRY_RUN" == 1 ]]; then say "[dry-run] .env APP_VERSION=$ver"; return 0; fi
  if grep -q '^APP_VERSION=' "$DIR/.env"; then sed -i "s/^APP_VERSION=.*/APP_VERSION=$ver/" "$DIR/.env"; else echo "APP_VERSION=$ver" >> "$DIR/.env"; fi
}

use_release_files() {
  local ver="$1" rel="$DIR/releases/$1/pkg"
  [[ -f "$rel/compose.yaml" || "$DRY_RUN" == 1 ]] || fail 2 "releases/$ver/pkg/compose.yaml 없음"
  run cp -p "$rel/compose.yaml" "$DIR/compose.yaml"
  [[ -f "$rel/compose.migrate.yaml" ]] && run cp -p "$rel/compose.migrate.yaml" "$DIR/compose.migrate.yaml"
  run rm -rf "$DIR/edge"; run cp -rp "$rel/edge" "$DIR/edge"
}

compose_up() {
  compose config -q
  compose up -d --remove-orphans
}

cmd_activate() {
  local ver="$1" cur; need_version "$ver"; require_lock_owner
  cur="$(read_file "$DIR/current-version")"
  [[ "$cur" == "$ver" ]] && fail 7 "VERSION_ALREADY_DEPLOYED: $ver 운영 중 (설정만 바꾸려면 release.sh --config-only)"
  [[ -f "$DIR/releases/$ver/pkg/.extracted" || "$DRY_RUN" == 1 ]] || fail 2 "install이 끝나지 않았다: $ver"
  if [[ -n "$cur" ]]; then run sh -c "printf '%s\n' '$cur' > '$DIR/previous-version'"; fi
  run sh -c "printf '%s\n' '$ver' > '$DIR/pending-version'"
  apply_next_config
  set_env_version "$ver"
  use_release_files "$ver"
  say "Container 교체 시작 ($cur → $ver) — 서비스 영향 있음"
  compose_up
}

cmd_activate_config() {
  require_lock_owner
  local cur; cur="$(read_file "$DIR/current-version")"
  [[ -n "$cur" ]] || fail 7 "운영 중인 버전이 없다 (release 먼저)"
  apply_next_config
  set_env_version "$cur"
  say "설정 변경 재기동 ($cur) — 서비스 영향 있음"
  compose_up
}

service_health() { # 출력: service status health
  local svc id st hl
  for svc in $SERVICES; do
    id="$(compose_ro ps -q "$svc" 2>/dev/null | head -n1)"
    if [[ -z "$id" ]]; then printf '%s missing -\n' "$svc"; continue; fi
    st="$(docker inspect --format '{{.State.Status}}' "$id")"
    hl="$(docker inspect --format '{{if .State.Health}}{{.State.Health.Status}}{{else}}none{{end}}' "$id")"
    printf '%s %s %s\n' "$svc" "$st" "$hl"
  done
}

cmd_wait_health() {
  local timeout="${1:-180}" interval="${2:-5}" waited=0 bad
  [[ "$DRY_RUN" == 1 ]] && { say "[dry-run] Health 대기 생략 (최대 ${timeout}s)"; return 0; }
  while :; do
    bad="$(service_health | awk '$2!="running" || ($3!="healthy" && $3!="none")')"
    if [[ -z "$bad" ]]; then say "모든 서비스 healthy (${waited}s)"; return 0; fi
    if (( waited >= timeout )); then
      say "Health 시간 초과 (${timeout}s):"; printf '%s\n' "$bad"
      exit 4
    fi
    sleep "$interval"; waited=$((waited + interval))
  done
}

edge_health() {
  local mode site http https
  mode="$(grep -E '^EDGE_TLS_MODE=' "$DIR/.env" | tail -n1 | cut -d= -f2-)"
  site="$(grep -E '^EDGE_SITE_ADDRESS=' "$DIR/.env" | tail -n1 | cut -d= -f2-)"
  http="$(grep -E '^EDGE_HTTP_PORT=' "$DIR/.env" | tail -n1 | cut -d= -f2-)"; http="${http:-80}"
  https="$(grep -E '^EDGE_HTTPS_PORT=' "$DIR/.env" | tail -n1 | cut -d= -f2-)"; https="${https:-443}"
  local opts=(-fsS --max-time 10)
  if [[ "$mode" == off ]]; then
    curl "${opts[@]}" "http://127.0.0.1:$http/health"
  else
    [[ "$mode" == internal ]] && opts+=(-k)   # Caddy 내부 CA (Test·Stage 선택)
    curl "${opts[@]}" --resolve "$site:$https:127.0.0.1" "https://$site:$https/health"
  fi
}

cmd_verify() {
  local ver="$1" minutes="${2:-10}" fails=0 svc st hl s id img published errs
  need_version "$ver"
  [[ "$DRY_RUN" == 1 ]] && { say "[dry-run] verify 생략"; return 0; }
  # 1. Container 상태
  while read -r svc st hl; do
    if [[ "$st" == running && ( "$hl" == healthy || "$hl" == none ) ]]; then say "PASS container $svc ($st/$hl)"; else say "FAIL container $svc ($st/$hl)"; fails=$((fails+1)); fi
  done < <(service_health)
  # 2. 버전 (api·worker Image Tag)
  for s in api worker; do
    img="$(docker inspect --format '{{.Config.Image}}' "$(compose_ro ps -q "$s" | head -n1)" 2>/dev/null || true)"
    if [[ "$img" == *":$ver" ]]; then say "PASS version $s $img"; else say "FAIL version $s '$img' (기대 :$ver)"; fails=$((fails+1)); fi
  done
  [[ "$(read_file "$DIR/pending-version")" == "$ver" || "$(read_file "$DIR/current-version")" == "$ver" ]] \
    && say "PASS record pending/current=$ver" || { say "FAIL record 버전 기록 불일치"; fails=$((fails+1)); }
  # 3. Health (edge 경유)
  if edge_health >/dev/null 2>&1; then say "PASS health /health 200 (edge 경유)"; else say "FAIL health /health"; fails=$((fails+1)); fi
  # 4. 게시 Port : edge만 (CTRL-NET-001)
  published="$(for s in api worker db; do id="$(compose_ro ps -q "$s" | head -n1)"; [[ -n "$id" ]] && docker port "$id" 2>/dev/null | sed "s/^/$s /"; done || true)"
  if [[ -z "$published" ]]; then say "PASS ports edge 외 게시 Port 없음"; else say "FAIL ports 게시 Port 발견: $published"; fails=$((fails+1)); fi
  # 5. Log 오류 (최근 N분, api·worker)
  errs="$(compose_ro logs --no-color --since "${minutes}m" api worker 2>/dev/null | grep -Eci '"level" *: *"(error|critical)"|Traceback' || true)"
  if [[ "${errs:-0}" -eq 0 ]]; then say "PASS logs 최근 ${minutes}분 오류 0건"; else say "FAIL logs 최근 ${minutes}분 오류 ${errs}건 (docker-compose logs로 확인)"; fails=$((fails+1)); fi
  (( fails == 0 )) || fail 4 "VERIFICATION_FAILED: 실패 ${fails}건"
  say "verify OK ($ver)"
}

cmd_commit() {
  local ver="$1" env="$2" operator="$3" action="${4:-deploy}" prev
  need_version "$ver"; require_lock_owner
  prev="$(read_file "$DIR/current-version")"
  run sh -c "printf '%s\n' '$ver' > '$DIR/current-version'"
  run rm -f "$DIR/pending-version"
  [[ "$DRY_RUN" == 1 ]] || log_line "$action" "$env" "$ver" SUCCEEDED "$operator" "from=${prev:-none}"
  say "기록 완료: current-version=$ver (이전 ${prev:-none})"
}

cmd_record_fail() {
  local ver="$1" env="$2" operator="$3" action="$4" reason="$5"
  [[ "$DRY_RUN" == 1 ]] || log_line "$action" "$env" "$ver" FAILED "$operator" "$reason"
}

switch_to() {
  local ver="$1"
  [[ -f "$DIR/releases/$ver/pkg/.extracted" || "$DRY_RUN" == 1 ]] || fail 7 "releases/$ver 가 Host에 없다"
  # Image가 정리되었으면 패키지에서 다시 적재
  if [[ "$DRY_RUN" != 1 ]] && ! docker image inspect "$(awk -F'\t' '$1 !~ /^#/ && NF {print $1; exit}' "$DIR/releases/$ver/pkg/images.list")" >/dev/null 2>&1; then
    local img; for img in "$DIR/releases/$ver"/pkg/images/*.tar; do docker load -i "$img" >/dev/null; done
  fi
  set_env_version "$ver"
  use_release_files "$ver"
  compose_up
}

cmd_revert() {
  local failed="$1" prev f; require_lock_owner
  prev="$(read_file "$DIR/current-version")"
  [[ -n "$prev" ]] || fail 7 "NO_PREVIOUS_VERSION: 최초 배포라 되돌릴 버전이 없다 ($failed Container는 진단을 위해 그대로 둔다)"
  say "자동 Rollback : $failed → $prev"
  [[ -f "$DIR/.env.prev" ]] && run cp -p "$DIR/.env.prev" "$DIR/.env"
  for f in "$DIR"/secrets/*.prev; do [[ -e "$f" ]] && run cp -p "$f" "${f%.prev}"; done
  run rm -f "$DIR/pending-version"
  # previous-version은 activate 전 상태로 되돌린다 (current는 바뀌지 않았다)
  switch_to "$prev"
}

rollback_compatible() { # 현재 버전 패키지의 VERSION에 RollbackCompatible=no 이면 불가
  local cur="$1" v="$DIR/releases/$1/pkg/VERSION"
  [[ -f "$v" ]] || return 0
  ! grep -q '^RollbackCompatible=no' "$v"
}
cmd_rollback_check() {
  local cur prev
  cur="$(read_file "$DIR/current-version")"; prev="$(read_file "$DIR/previous-version")"
  say "current-version=$cur previous-version=$prev"
  [[ -n "$prev" && "$prev" != "$cur" ]] || fail 7 "NO_PREVIOUS_VERSION"
  [[ -f "$DIR/releases/$prev/pkg/.extracted" ]] || fail 7 "NO_PREVIOUS_VERSION: releases/$prev 가 Host에 없다"
  rollback_compatible "$cur" || fail 7 "ROLLBACK_INCOMPATIBLE: $cur 의 Database 변경이 $prev 와 호환되지 않는다 (운영 Backup 복구 절차)"
  say "ROLLBACK_TARGET=$prev"
}
cmd_rollback() {
  local cur prev; require_lock_owner
  cmd_rollback_check
  cur="$(read_file "$DIR/current-version")"; prev="$(read_file "$DIR/previous-version")"
  run sh -c "printf '%s\n' '$prev' > '$DIR/pending-version'"
  say "Container 교체 ($cur → $prev) — 서비스 영향 있음"
  switch_to "$prev"
  # 되돌린 뒤 previous-version은 비운다 (같은 Rollback 반복 방지, 기록은 logs/)
  run sh -c "printf '%s\n' '$cur' > '$DIR/rolled-back-from'"
  run rm -f "$DIR/previous-version"
}

cmd_restore_config() {
  local cur f; require_lock_owner
  cur="$(read_file "$DIR/current-version")"
  [[ -n "$cur" ]] || fail 7 "운영 중인 버전이 없다"
  [[ -f "$DIR/.env.prev" ]] || fail 7 "NO_PREVIOUS_VERSION: .env.prev 없음 (되돌릴 설정 없음)"
  key_diff "$DIR/.env" "$DIR/.env.prev" ".env(restore)" | change_log
  run cp -p "$DIR/.env.prev" "$DIR/.env"
  for f in "$DIR"/secrets/*.prev; do [[ -e "$f" ]] && run cp -p "$f" "${f%.prev}"; done
  set_env_version "$cur"
  run sh -c "printf '%s\n' '$cur' > '$DIR/pending-version'"
  say "설정 되돌리기 재기동 ($cur) — 서비스 영향 있음"
  compose_up
}

cmd_record_verified() {
  local ver="$1" sha="$2"; need_version "$ver"
  [[ "$sha" =~ ^[0-9a-f]{64}$ ]] || fail 9 "sha256 형식 오류"
  [[ "$(read_file "$DIR/current-version")" == "$ver" ]] || fail 7 "현재 버전이 $ver 가 아니다"
  run mkdir -p "$DIR/verified"
  if [[ "$DRY_RUN" == 1 ]]; then say "[dry-run] verified/$ver 기록"; return 0; fi
  printf 'Release=%s\nPackageSha256=%s\nVerifiedAt=%s\nRunId=%s\n' "$ver" "$sha" "$(date -u '+%Y-%m-%dT%H:%M:%SZ')" "$RUN_ID" > "$DIR/verified/$ver"
  log_line verify test "$ver" VERIFIED - "sha256=$sha"
  cat "$DIR/verified/$ver"
}
cmd_get_verified() { local ver="$1"; need_version "$ver"; [[ -f "$DIR/verified/$ver" ]] || fail 7 "VERIFICATION_RECORD_REQUIRED: verified/$ver 없음"; cat "$DIR/verified/$ver"; }

cmd_cleanup() {
  local keep="${1:-3}" cur prev v n=0 img
  cur="$(read_file "$DIR/current-version")"; prev="$(read_file "$DIR/previous-version")"
  [[ -d "$DIR/releases" ]] || return 0
  while read -r v; do
    [[ -z "$v" ]] && continue
    n=$((n+1))
    if [[ "$v" == "$cur" || "$v" == "$prev" || $n -le $keep ]]; then say "keep $v"; continue; fi
    say "remove release $v"
    if [[ -f "$DIR/releases/$v/pkg/images.list" ]]; then
      while IFS=$'\t' read -r img _; do
        [[ "$img" == *":$v" ]] && { run docker image rm "$img" >/dev/null 2>&1 || true; }
      done < "$DIR/releases/$v/pkg/images.list"
    fi
    run rm -rf "$DIR/releases/$v"
  done < <(ls -1t "$DIR/releases" 2>/dev/null)
  [[ "$DRY_RUN" == 1 ]] || run docker image prune -f >/dev/null
  say "cleanup 완료 (보관 $keep, current=$cur, previous=$prev)"
}

cmd_history() { local n="${1:-20}"; [[ -f "$DIR/logs/deploy-history.tsv" ]] && tail -n "$n" "$DIR/logs/deploy-history.tsv" || say "기록 없음"; }

case "$CMD" in
  check) cmd_check "$@" ;;
  init) cmd_init ;;
  lock) cmd_lock "$@" ;;
  unlock) cmd_unlock ;;
  force-unlock) cmd_force_unlock ;;
  state) cmd_state ;;
  receive-check) cmd_receive_check "$@" ;;
  install) cmd_install "$@" ;;
  put-env) cmd_put_env ;;
  put-secret) cmd_put_secret "$@" ;;
  activate) cmd_activate "$@" ;;
  activate-config) cmd_activate_config ;;
  wait-health) cmd_wait_health "$@" ;;
  verify) cmd_verify "$@" ;;
  commit) cmd_commit "$@" ;;
  record-fail) cmd_record_fail "$@" ;;
  revert) cmd_revert "$@" ;;
  rollback-check) cmd_rollback_check ;;
  rollback) cmd_rollback ;;
  restore-config) cmd_restore_config ;;
  record-verified) cmd_record_verified "$@" ;;
  get-verified) cmd_get_verified "$@" ;;
  cleanup) cmd_cleanup "$@" ;;
  history) cmd_history "$@" ;;
  help) usage ;;
  *) usage; exit 9 ;;
esac
