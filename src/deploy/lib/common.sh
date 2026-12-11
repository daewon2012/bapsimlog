#!/usr/bin/env bash
# 배포 Script 공통 함수 (개발 PC, Git Bash). 직접 실행하지 않고 source 한다.
# 규칙: docs/deploy/scripts.md, docs/deploy/variables.md
#  - --env는 필수, 기본값 없음. 배포 대상 영역이 없는 파일(env.sandbox)은 거부한다.
#  - Secret 값은 인자·출력·Log에 남기지 않는다. ssh 표준 입력으로만 전달한다.
#  - --dry-run은 Host에 접속하지 않고 실행할 명령만 출력한다.

# ---------------------------------------------------------------- 종료 코드 (docs/deploy/scripts.md)
readonly EXIT_OK=0
readonly EXIT_PRECHECK=1      # 사전 확인 실패 (도구, 접속 HOST_UNREACHABLE, Disk, Secret 파일)
readonly EXIT_PACKAGE=2       # 패키지 확인 실패 (PACKAGE_INTEGRITY_MISMATCH, Platform 불일치, 패키지 없음)
readonly EXIT_TRANSFER=3      # 전달 실패
readonly EXIT_VERIFY=4        # 배포 후 확인 실패 (VERIFICATION_FAILED, release는 Rollback 수행)
readonly EXIT_ENV=5           # 환경 선택 오류 (--env 누락·파일 없음·배포 대상 영역 없음·확인 불일치)
readonly EXIT_PROMOTION=6     # 승격 확인 실패 (VERIFICATION_RECORD_REQUIRED)
readonly EXIT_STATE=7         # 상태 충돌 (DEPLOYMENT_IN_PROGRESS, VERSION_ALREADY_DEPLOYED, NO_PREVIOUS_VERSION, ROLLBACK_INCOMPATIBLE)
readonly EXIT_CANCELLED=8     # 확인 지점에서 중단 (변경 없음)
readonly EXIT_USAGE=9         # 사용법 오류

DEPLOY_SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC_DIR="$(cd "$DEPLOY_SCRIPT_DIR/.." && pwd)"
REPO_DIR="$(cd "$SRC_DIR/.." && pwd)"
HOST_SCRIPT="$DEPLOY_SCRIPT_DIR/remote/host-deploy.sh"

DRY_RUN=0
ASSUME_YES=0
CONFIRM_ENV=""
ENV_FILE=""
RUN_ID="$(date -u +%Y%m%dT%H%M%SZ)-$$"

# ---------------------------------------------------------------- 출력
log()  { printf '[%s] %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$*"; }
step() { printf '\n[%s] ==== %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$*"; }
warn() { printf '[%s] WARN: %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$*" >&2; }
die()  { local code="$1"; shift; printf '[%s] ERROR(%s): %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$code" "$*" >&2; exit "$code"; }

# 명령을 실행하거나 --dry-run이면 출력만 한다. 인자는 배열로 받는다 (문자열 결합 금지).
run() {
  if [[ "$DRY_RUN" == 1 ]]; then
    printf '[dry-run] %s\n' "$(quote_cmd "$@")"
    return 0
  fi
  "$@"
}
quote_cmd() { local out="" a; for a in "$@"; do out+="$(printf '%q' "$a") "; done; printf '%s' "${out% }"; }

# ---------------------------------------------------------------- 공통 인자
# 각 Script는 parse 단계에서 common_arg를 먼저 호출한다. 처리했으면 소비한 인자 수를 COMMON_SHIFT에 둔다.
COMMON_SHIFT=0
common_arg() {
  COMMON_SHIFT=0
  case "$1" in
    --env)         [[ $# -ge 2 && -n "$2" ]] || die "$EXIT_ENV" "--env 값이 없다 (예: --env env.test)"; ENV_FILE="$2"; COMMON_SHIFT=2 ;;
    --env=*)       ENV_FILE="${1#--env=}"; COMMON_SHIFT=1 ;;
    --dry-run)     DRY_RUN=1; COMMON_SHIFT=1 ;;
    --yes|-y)      ASSUME_YES=1; COMMON_SHIFT=1 ;;
    --confirm-env) [[ $# -ge 2 ]] || die "$EXIT_USAGE" "--confirm-env 값이 없다"; CONFIRM_ENV="$2"; COMMON_SHIFT=2 ;;
    --confirm-env=*) CONFIRM_ENV="${1#--confirm-env=}"; COMMON_SHIFT=1 ;;
  esac
}

valid_version() { [[ "$1" =~ ^[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z.]+)?$ ]]; }
require_version() {
  [[ -n "${1:-}" ]] || die "$EXIT_USAGE" "APP_VERSION 인자가 없다 (예: 1.4.2)"
  valid_version "$1" || die "$EXIT_USAGE" "버전 형식이 틀리다: '$1' (Semantic Version, 예: 1.4.2, 1.5.0-rc.1)"
}

# ---------------------------------------------------------------- KEY=value 파일 읽기 (source 하지 않음)
# kv_get <file> <key> : 마지막 값을 출력. 따옴표 한 겹은 벗긴다.
kv_get() {
  local file="$1" key="$2" line val=""
  [[ -f "$file" ]] || return 1
  while IFS= read -r line || [[ -n "$line" ]]; do
    line="${line%$'\r'}"
    [[ "$line" =~ ^[[:space:]]*# || -z "${line// }" ]] && continue
    if [[ "$line" == "$key="* ]]; then
      val="${line#"$key="}"
      if [[ "$val" =~ ^\"(.*)\"$ || "$val" =~ ^\'(.*)\'$ ]]; then val="${BASH_REMATCH[1]}"; fi
    fi
  done < "$file"
  printf '%s' "$val"
}
# kv_keys <file> : Key 이름 목록 (값은 출력하지 않음)
kv_keys() {
  local file="$1" line
  while IFS= read -r line || [[ -n "$line" ]]; do
    line="${line%$'\r'}"
    [[ "$line" =~ ^[[:space:]]*([A-Za-z_][A-Za-z0-9_]*)= ]] && printf '%s\n' "${BASH_REMATCH[1]}"
  done < "$file" | awk '!seen[$0]++'
}

# ---------------------------------------------------------------- deploy.conf
load_deploy_conf() {
  local conf="$DEPLOY_SCRIPT_DIR/deploy.conf" k
  [[ -f "$conf" ]] || die "$EXIT_PRECHECK" "deploy.conf가 없다: $conf"
  for k in APP_NAME BACKEND_IMAGE KEEP_RELEASES HEALTH_TIMEOUT_SECONDS HEALTH_INTERVAL_SECONDS MIN_FREE_DISK_MB LOG_CHECK_MINUTES APP_UID EDGE_UID; do
    printf -v "$k" '%s' "$(kv_get "$conf" "$k")"
    [[ -n "${!k}" ]] || die "$EXIT_PRECHECK" "deploy.conf에 $k 값이 없다"
  done
  [[ "$APP_NAME" =~ ^[a-z][a-z0-9-]*$ ]] || die "$EXIT_PRECHECK" "APP_NAME 형식 오류"
}

# ---------------------------------------------------------------- env 파일 (6.1절)
# 배포 대상 영역 Key. Host의 .env로 보내지 않는다.
readonly DEPLOY_AREA_KEYS="DEPLOY_ENV DEPLOY_HOST DEPLOY_DIR IMAGE_PLATFORM HOST_SSH_PORT"

resolve_env_path() {
  local f="$1"
  if [[ -f "$f" ]]; then printf '%s' "$f"; return 0; fi
  if [[ "$f" != */* && -f "$SRC_DIR/$f" ]]; then printf '%s' "$SRC_DIR/$f"; return 0; fi
  return 1
}

# load_target_env : ENV_FILE 검사 후 DEPLOY_ENV, DEPLOY_HOST, DEPLOY_DIR, IMAGE_PLATFORM, PLATFORM_TAG 설정
load_target_env() {
  [[ -n "$ENV_FILE" ]] || die "$EXIT_ENV" "--env <env 파일>은 필수다 (env.test / env.stage / env.pub). 기본값은 없다."
  local path base
  path="$(resolve_env_path "$ENV_FILE")" || die "$EXIT_ENV" "env 파일이 없다: $ENV_FILE"
  ENV_PATH="$(cd "$(dirname "$path")" && pwd)/$(basename "$path")"
  base="$(basename "$ENV_PATH")"
  case "$base" in
    *.local) die "$EXIT_ENV" "Secret 파일(*.local)은 --env로 지정하지 않는다. env.test / env.stage / env.pub를 지정한다." ;;
    env.sandbox|env.example) die "$EXIT_ENV" "$base 는 배포 대상이 아니다 (배포 대상 영역 없음)." ;;
  esac
  DEPLOY_ENV="$(kv_get "$ENV_PATH" DEPLOY_ENV)"
  DEPLOY_HOST="$(kv_get "$ENV_PATH" DEPLOY_HOST)"
  DEPLOY_DIR="$(kv_get "$ENV_PATH" DEPLOY_DIR)"
  IMAGE_PLATFORM="$(kv_get "$ENV_PATH" IMAGE_PLATFORM)"
  [[ -n "$DEPLOY_ENV" ]] || die "$EXIT_ENV" "$base 에 배포 대상 영역(DEPLOY_ENV)이 없다. 배포 대상이 아닌 파일이다."
  case "$DEPLOY_ENV" in test|stage|pub) ;; *) die "$EXIT_ENV" "DEPLOY_ENV는 test / stage / pub 중 하나여야 한다: '$DEPLOY_ENV'" ;; esac
  if [[ "$base" == env.* && "$base" != "env.$DEPLOY_ENV" ]]; then
    die "$EXIT_ENV" "파일 이름($base)과 DEPLOY_ENV($DEPLOY_ENV)가 다르다."
  fi
  local k
  for k in DEPLOY_HOST DEPLOY_DIR IMAGE_PLATFORM; do
    [[ -n "${!k}" ]] || die "$EXIT_ENV" "$base 의 배포 대상 영역 $k 값이 비어 있다. (docs/deploy/first-time-setup.md Step 1)"
  done
  [[ "$DEPLOY_HOST" =~ ^[A-Za-z0-9._-]+$ ]] || die "$EXIT_ENV" "DEPLOY_HOST는 SSH 별칭만 쓴다 (영문·숫자·.-_): '$DEPLOY_HOST'"
  [[ "$DEPLOY_DIR" =~ ^/[A-Za-z0-9._/-]+$ && "$DEPLOY_DIR" != "/" ]] || die "$EXIT_ENV" "DEPLOY_DIR는 절대 경로여야 한다: '$DEPLOY_DIR'"
  [[ "$IMAGE_PLATFORM" =~ ^[a-z0-9]+/[a-z0-9]+$ ]] || die "$EXIT_ENV" "IMAGE_PLATFORM 형식 오류 (예: linux/amd64): '$IMAGE_PLATFORM'"
  PLATFORM_TAG="${IMAGE_PLATFORM/\//-}"
  LOCAL_SECRET_PATH="$ENV_PATH.local"
  # env.test와 env.pub의 Platform은 같아야 한다 (6.1절)
  local dir other op
  dir="$(dirname "$ENV_PATH")"
  for other in env.test env.pub; do
    [[ -f "$dir/$other" && "$dir/$other" != "$ENV_PATH" ]] || continue
    op="$(kv_get "$dir/$other" IMAGE_PLATFORM)"
    if [[ -n "$op" && "$op" != "$IMAGE_PLATFORM" && ( "$DEPLOY_ENV" == test || "$DEPLOY_ENV" == pub ) ]]; then
      die "$EXIT_ENV" "env.test와 env.pub의 IMAGE_PLATFORM이 다르다 ($IMAGE_PLATFORM / $op)."
    fi
  done
}

print_target() {
  local version="${1:-}"
  log "선택한 env 파일 : $ENV_PATH"
  log "DEPLOY_ENV      : $DEPLOY_ENV"
  log "DEPLOY_HOST     : $DEPLOY_HOST (SSH 별칭)"
  log "DEPLOY_DIR      : $DEPLOY_DIR"
  log "IMAGE_PLATFORM  : $IMAGE_PLATFORM"
  [[ -n "$version" ]] && log "APP_VERSION     : $version"
  [[ "$DRY_RUN" == 1 ]] && log "모드            : DRY-RUN (Host 접속·변경 없음)"
  return 0
}

# 환경 선택 확인 (CTRL-SECRET-011). pub·stage는 환경 이름 직접 입력 또는 --yes --confirm-env <이름>
confirm_env_selection() {
  case "$DEPLOY_ENV" in
    pub|stage)
      if [[ "$ASSUME_YES" == 1 ]]; then
        [[ "$CONFIRM_ENV" == "$DEPLOY_ENV" ]] || die "$EXIT_ENV" "$DEPLOY_ENV 환경 자동 실행은 --yes --confirm-env $DEPLOY_ENV 가 필요하다."
        log "환경 확인 : --confirm-env $CONFIRM_ENV 일치"
        return 0
      fi
      [[ "$DRY_RUN" == 1 ]] && { log "[dry-run] 환경 확인 질문 생략 (실제 실행 시 '$DEPLOY_ENV' 입력 필요)"; return 0; }
      [[ -t 0 ]] || die "$EXIT_ENV" "비대화형 실행에서는 --yes --confirm-env $DEPLOY_ENV 가 필요하다."
      local answer
      read -r -p "대상 환경 이름을 입력하세요 ($DEPLOY_ENV): " answer
      [[ "$answer" == "$DEPLOY_ENV" ]] || die "$EXIT_ENV" "입력한 환경 이름이 다르다. 중단한다 (변경 없음)."
      ;;
    test)
      [[ -n "$CONFIRM_ENV" && "$CONFIRM_ENV" != test ]] && die "$EXIT_ENV" "--confirm-env($CONFIRM_ENV)와 DEPLOY_ENV(test)가 다르다."
      ;;
  esac
  return 0
}

# 확인 지점 (서비스 영향 단계 직전)
confirm_point() {
  local message="$1"
  if [[ "$DRY_RUN" == 1 ]]; then log "[dry-run] 확인 지점: $message (실제 실행 시 y 입력 또는 --yes)"; return 0; fi
  if [[ "$ASSUME_YES" == 1 ]]; then log "확인 지점: $message → --yes로 진행"; return 0; fi
  [[ -t 0 ]] || die "$EXIT_CANCELLED" "비대화형 실행에서는 --yes가 필요하다. 중단한다 (변경 없음)."
  local answer
  read -r -p "확인 지점: $message 진행합니까? [y/N] " answer
  [[ "$answer" == y || "$answer" == Y ]] || die "$EXIT_CANCELLED" "Operator가 중단했다. Container는 바뀌지 않았다."
}

# ---------------------------------------------------------------- SSH (src/config/ssh_config 별칭만 사용)
pick_bin() {
  local name="$1" win="/c/WINDOWS/System32/OpenSSH/$1.exe"
  if [[ -x "$win" ]]; then printf '%s' "$win"; else command -v "$name" 2>/dev/null || printf '%s' "$name"; fi
}
SSH_BIN="${SSH_BIN:-$(pick_bin ssh)}"
SCP_BIN="${SCP_BIN:-$(pick_bin scp)}"
SSH_CONFIG="${SSH_CONFIG:-$SRC_DIR/config/ssh_config}"
native_path() { if command -v cygpath >/dev/null 2>&1 && [[ "$SSH_BIN" == *.exe ]]; then cygpath -w "$1"; else printf '%s' "$1"; fi; }
SSH_OPTS=(-o BatchMode=yes -o StrictHostKeyChecking=yes -o ConnectTimeout=15)

ssh_host() {
  local host="$1"; shift
  "$SSH_BIN" -F "$(native_path "$SSH_CONFIG")" "${SSH_OPTS[@]}" "$host" "$@"
}

# remote <host> <dir> <subcommand> [args...] : host-deploy.sh를 표준 입력으로 보내 실행
remote() {
  local host="$1" dir="$2"; shift 2
  local args=(--dir "$dir" --app "$APP_NAME" --run-id "$RUN_ID" "$@")
  if [[ "$DRY_RUN" == 1 ]]; then
    printf '[dry-run] ssh %s bash -s -- %s < remote/host-deploy.sh\n' "$host" "$(quote_cmd "${args[@]}")"
    return 0
  fi
  ssh_host "$host" "bash -s -- $(quote_cmd "${args[@]}")" < "$HOST_SCRIPT"
}

# remote_stdin <host> <dir> <subcommand> [args...] : host-deploy.sh를 Host에 먼저 올린 뒤 표준 입력을 데이터로 사용
# (Secret·.env 전달용. 데이터는 인자가 아니라 표준 입력으로만 간다)
remote_stdin() {
  local host="$1" dir="$2"; shift 2
  local args=(--dir "$dir" --app "$APP_NAME" --run-id "$RUN_ID" "$@")
  if [[ "$DRY_RUN" == 1 ]]; then
    printf '[dry-run] ssh %s bash %s/bin/host-deploy.sh %s < (표준 입력 데이터, 값 출력 안 함)\n' "$host" "$dir" "$(quote_cmd "${args[@]}")"
    cat > /dev/null
    return 0
  fi
  ssh_host "$host" "bash $(quote_cmd "$dir/bin/host-deploy.sh") $(quote_cmd "${args[@]}")"
}

# Host에 host-deploy.sh 사본 설치 (remote_stdin용)
install_host_script() {
  local host="$1" dir="$2"
  if [[ "$DRY_RUN" == 1 ]]; then
    printf '[dry-run] ssh %s "mkdir -p %s/bin && cat > %s/bin/host-deploy.sh" < remote/host-deploy.sh\n' "$host" "$dir" "$dir"
    return 0
  fi
  ssh_host "$host" "mkdir -p $(quote_cmd "$dir/bin") && umask 022 && cat > $(quote_cmd "$dir/bin/host-deploy.sh.tmp") && mv $(quote_cmd "$dir/bin/host-deploy.sh.tmp") $(quote_cmd "$dir/bin/host-deploy.sh")" < "$HOST_SCRIPT"
}

check_ssh_reachable() {
  local host="$1"
  [[ -f "$SSH_CONFIG" ]] || die "$EXIT_PRECHECK" "SSH 설정이 없다: $SSH_CONFIG (Tools/setup-ssh/README.md)"
  if [[ "$DRY_RUN" == 1 ]]; then printf '[dry-run] ssh -F src/config/ssh_config %s true\n' "$host"; return 0; fi
  ssh_host "$host" true || die "$EXIT_PRECHECK" "HOST_UNREACHABLE: SSH 별칭 '$host' 접속 실패 (docs/deploy/troubleshooting.md#ssh-접속-실패)"
}

# ---------------------------------------------------------------- 로컬 도구
require_local_tools() {
  local t missing=()
  for t in "$@"; do command -v "$t" >/dev/null 2>&1 || [[ -x "$t" ]] || missing+=("$t"); done
  ((${#missing[@]} == 0)) || die "$EXIT_PRECHECK" "개발 PC에 필요한 도구가 없다: ${missing[*]}"
}

# ---------------------------------------------------------------- 패키지 (src/dist/{APP_VERSION}/)
package_name() { printf '%s-%s.%s.tar.gz' "$APP_NAME" "$1" "$PLATFORM_TAG"; }
DIST_ROOT="${DIST_ROOT:-$SRC_DIR/dist}"   # 테스트에서만 바꾼다
dist_dir() { printf "%s/%s" "$DIST_ROOT" "$1"; }

# check_local_package <version> : PACKAGE_FILE, PACKAGE_SHA 설정
check_local_package() {
  local version="$1" d name expected actual
  d="$(dist_dir "$version")"; name="$(package_name "$version")"
  PACKAGE_FILE="$d/$name"
  if [[ "$DRY_RUN" == 1 && ! -f "$PACKAGE_FILE" ]]; then
    warn "[dry-run] 패키지가 없다: $PACKAGE_FILE (실제 실행이면 종료 코드 $EXIT_PACKAGE). build-package.ps1 -Release $version 를 먼저 실행한다."
    PACKAGE_SHA="<dry-run: 패키지 없음>"
    return 0
  fi
  [[ -f "$PACKAGE_FILE" ]] || die "$EXIT_PACKAGE" "패키지가 없다: $PACKAGE_FILE (IMAGE_PLATFORM=$IMAGE_PLATFORM에 맞는 패키지 필요. build-package.ps1 실행)"
  [[ -f "$d/sha256sums.txt" ]] || die "$EXIT_PACKAGE" "sha256sums.txt가 없다: $d"
  expected="$(awk -v n="$name" '{f=$2; sub(/^\*/,"",f)} f==n {print tolower($1)}' "$d/sha256sums.txt" | tr -d '\r')"
  [[ -n "$expected" ]] || die "$EXIT_PACKAGE" "sha256sums.txt에 $name 항목이 없다"
  actual="$(sha256sum "$PACKAGE_FILE" | awk '{print $1}')"
  [[ "$expected" == "$actual" ]] || die "$EXIT_PACKAGE" "PACKAGE_INTEGRITY_MISMATCH: $name"
  PACKAGE_SHA="$actual"
  log "패키지 확인 OK : $name sha256=$PACKAGE_SHA"
}

# ---------------------------------------------------------------- .env (Application 영역만)
# 배포 대상 영역 Key를 뺀 env 파일 내용 + 배포 Script가 정하는 값
render_app_env() {
  local version="$1" line key
  printf '# generated by release.sh %s from %s (Application 영역). 직접 수정하지 않는다.\n' "$RUN_ID" "$(basename "$ENV_PATH")"
  printf 'COMPOSE_PROJECT_NAME=%s\nAPP_NAME=%s\nAPP_VERSION=%s\nBACKEND_IMAGE=%s\nAPP_UID=%s\nEDGE_UID=%s\n' \
    "$APP_NAME" "$APP_NAME" "$version" "$BACKEND_IMAGE" "$APP_UID" "$EDGE_UID"
  printf 'EDGE_IMAGE=%s\nDB_IMAGE=%s\n' "$(image_ref EDGE)" "$(image_ref DB)"
  while IFS= read -r line || [[ -n "$line" ]]; do
    line="${line%$'\r'}"
    [[ "$line" =~ ^[[:space:]]*([A-Za-z_][A-Za-z0-9_]*)= ]] || continue
    key="${BASH_REMATCH[1]}"
    [[ " $DEPLOY_AREA_KEYS COMPOSE_PROJECT_NAME APP_NAME APP_VERSION BACKEND_IMAGE EDGE_IMAGE DB_IMAGE APP_UID EDGE_UID " == *" $key "* ]] && continue
    [[ "$key" == OPS_* ]] && continue   # [운영] 영역은 운영 Script가 ops.env로 보낸다 (docs/operation/variables.md)
    printf '%s\n' "$line"
  done < "$ENV_PATH"
}
# Host에는 Registry 접근이 없으므로 Tag로 참조한다. Digest 고정은 Build 시점(build-package.ps1)에 확인하고,
# Host는 images.list의 Image ID와 적재된 Image ID를 대조한다 (CTRL-SUPPLY-002).
image_ref() { kv_get "$DEPLOY_SCRIPT_DIR/deploy.conf" "${1}_IMAGE"; }

# ---------------------------------------------------------------- Secret (secret-controls.md 2절)
# deploy.conf SECRETS_<SERVICE> = "대상KEY[:원본KEY] ..." 원본은 env.<환경>.local
secret_spec() { kv_get "$DEPLOY_SCRIPT_DIR/deploy.conf" "SECRETS_$1"; }

# render_secret_file <SERVICE> : 표준 출력으로 KEY=value (파이프로 ssh에만 전달)
render_secret_file() {
  local service="$1" item target source val
  for item in $(secret_spec "$service"); do
    target="${item%%:*}"; source="${item#*:}"
    val="$(kv_get "$LOCAL_SECRET_PATH" "$source")"
    [[ -n "$val" ]] && printf '%s=%s\n' "$target" "$val"
  done
  # SI-06 Apple Key 파일 : 비 Root Container가 읽을 수 있도록 파일 Mount 대신 Base64 환경 변수로 전달 (configuration.md 4절)
  if [[ "$service" == API || "$service" == WORKER ]]; then
    local p8; p8="$(kv_get "$LOCAL_SECRET_PATH" SNS_APPLE_PRIVATE_KEY_FILE)"
    if [[ -n "$p8" ]]; then
      [[ -f "$p8" ]] || die "$EXIT_PRECHECK" "SNS_APPLE_PRIVATE_KEY_FILE 경로의 파일이 없다 (경로·값 출력 안 함)"
      printf 'SNS_APPLE_PRIVATE_KEY_B64=%s\n' "$(base64 -w0 < "$p8")"
    fi
  fi
  return 0
}

check_local_secrets() {
  local base k missing=()
  base="$(basename "$LOCAL_SECRET_PATH")"
  if [[ ! -f "$LOCAL_SECRET_PATH" ]]; then
    [[ "$DRY_RUN" == 1 ]] && { warn "[dry-run] Secret 파일이 없다: $base (실제 실행이면 종료 코드 $EXIT_PRECHECK)"; return 0; }
    die "$EXIT_PRECHECK" "Secret 파일이 없다: $base (docs/deploy/first-time-setup.md Step 6)"
  fi
  for k in $(kv_get "$DEPLOY_SCRIPT_DIR/deploy.conf" SECRETS_REQUIRED); do
    [[ -n "$(kv_get "$LOCAL_SECRET_PATH" "$k")" ]] || missing+=("$k")
  done
  if ((${#missing[@]} > 0)); then
    [[ "$DRY_RUN" == 1 ]] && { warn "[dry-run] $base 필수 Secret Key 비어 있음: ${missing[*]}"; return 0; }
    die "$EXIT_PRECHECK" "$base 필수 Secret Key가 비어 있다: ${missing[*]} (값은 출력하지 않음)"
  fi
  log "Secret 파일 확인 OK : $base (Key $(kv_keys "$LOCAL_SECRET_PATH" | wc -l | tr -d ' ')개, 값 출력 안 함)"
}

# 다른 환경 Secret과 같은 값이 있으면 중단 (SEC-SECRET-003, TEST-SEC-039). Hash로만 비교.
check_secret_reuse() {
  [[ -f "$LOCAL_SECRET_PATH" ]] || return 0
  local dir other k v1 v2 dup=()
  dir="$(dirname "$LOCAL_SECRET_PATH")"
  for other in "$dir"/env.test.local "$dir"/env.stage.local "$dir"/env.pub.local; do
    [[ -f "$other" && "$other" != "$LOCAL_SECRET_PATH" ]] || continue
    for k in $(kv_keys "$LOCAL_SECRET_PATH"); do
      [[ "$k" == SSH_* ]] && continue
      v1="$(kv_get "$LOCAL_SECRET_PATH" "$k" | sha256sum | awk '{print $1}')"
      v2="$(kv_get "$other" "$k" | sha256sum | awk '{print $1}')"
      [[ -n "$(kv_get "$other" "$k")" && "$v1" == "$v2" ]] && dup+=("$k($(basename "$other"))")
    done
  done
  ((${#dup[@]} == 0)) || die "$EXIT_PRECHECK" "다른 환경과 같은 Secret 값이 있다: ${dup[*]} (값은 출력하지 않음, 환경별로 다른 값 사용)"
  log "Secret 환경 간 재사용 검사 OK"
}

# Secret·.env를 Host에 배치 (.next로 두고 activate에서 교체)
push_config() {
  local version="$1" svc
  step "설정 전달 : .env (Application 영역) + 서비스별 Secret 파일 (표준 입력)"
  render_app_env "$version" | remote_stdin "$DEPLOY_HOST" "$DEPLOY_DIR" put-env
  for svc in api worker db migrate; do
    render_secret_file "${svc^^}" | remote_stdin "$DEPLOY_HOST" "$DEPLOY_DIR" put-secret "$svc"
  done
}

# ---------------------------------------------------------------- 잠금 (FR-OPS-007)
LOCK_HELD=0
acquire_lock() {
  local action="$1" version="${2:--}" rc=0
  step "Host 잠금 획득 ($action)"
  remote "$DEPLOY_HOST" "$DEPLOY_DIR" lock "$action" "$version" || rc=$?
  ((rc == 0)) || die "$EXIT_STATE" "DEPLOYMENT_IN_PROGRESS: 다른 배포·되돌리기가 진행 중이거나 잠금이 남아 있다 (troubleshooting.md#잠금이-남아-있음)"
  LOCK_HELD=1
  trap release_lock EXIT
}
release_lock() {
  if [[ "$LOCK_HELD" == 1 ]]; then
    LOCK_HELD=0
    remote "$DEPLOY_HOST" "$DEPLOY_DIR" unlock >/dev/null 2>&1 || warn "잠금 해제 실패. status.sh로 확인한다."
  fi
}

operator_name() { printf '%s' "${USERNAME:-${USER:-unknown}}"; }

# ---------------------------------------------------------------- 전달 (scp, CTRL-SUPPLY-005)
# transfer_package <version> : 패키지와 sha256sums.txt를 {DEPLOY_DIR}/releases/<version>/에 복사 후 Host에서 SHA-256 확인
# 이미 같은 파일이 있으면 다시 보내지 않는다 (재실행 = 이어서 진행).
transfer_package() {
  local version="$1" name rdir d
  name="$(package_name "$version")"; d="$(dist_dir "$version")"
  rdir="$DEPLOY_DIR/releases/$version"
  step "패키지 전달 : $name → $DEPLOY_HOST:$rdir/"
  if [[ "$DRY_RUN" == 1 ]]; then
    printf '[dry-run] ssh %s mkdir -p %s\n' "$DEPLOY_HOST" "$rdir"
    printf '[dry-run] scp %s %s %s:%s/\n' "$d/sha256sums.txt" "$d/$name" "$DEPLOY_HOST" "$rdir"
    remote "$DEPLOY_HOST" "$DEPLOY_DIR" receive-check "$version" "$name"
    return 0
  fi
  if remote "$DEPLOY_HOST" "$DEPLOY_DIR" receive-check "$version" "$name" >/dev/null 2>&1; then
    log "Host에 같은 패키지가 이미 있다 (SHA-256 일치). 전달 생략."
    return 0
  fi
  ssh_host "$DEPLOY_HOST" "mkdir -p $(quote_cmd "$rdir")" || die "$EXIT_TRANSFER" "Host 디렉터리 생성 실패: $rdir"
  "$SCP_BIN" -F "$(native_path "$SSH_CONFIG")" "${SSH_OPTS[@]}" "$(native_path "$d/sha256sums.txt")" "$(native_path "$d/$name")" "$DEPLOY_HOST:$rdir/" \
    || die "$EXIT_TRANSFER" "scp 전달 실패. 같은 명령을 다시 실행한다 (troubleshooting.md#전달-실패)"
  remote "$DEPLOY_HOST" "$DEPLOY_DIR" receive-check "$version" "$name" \
    || die "$EXIT_TRANSFER" "PACKAGE_INTEGRITY_MISMATCH (전달 후). 다시 전달한다 (troubleshooting.md#전달-실패)"
  log "Transferred $name"
}

# ---------------------------------------------------------------- Host 사전 점검
host_preflight() {
  step "Host 사전 점검 ($DEPLOY_HOST)"
  check_ssh_reachable "$DEPLOY_HOST"
  remote "$DEPLOY_HOST" "$DEPLOY_DIR" check "$MIN_FREE_DISK_MB" || die "$EXIT_PRECHECK" "Host 사전 점검 실패 (first-time-setup.md Step 3)"
  install_host_script "$DEPLOY_HOST" "$DEPLOY_DIR" || die "$EXIT_PRECHECK" "host-deploy.sh 설치 실패"
}

# ---------------------------------------------------------------- 승격 확인 (9.5절, FR-OPS-004)
# Test Host의 verified/<version> 기록의 SHA-256과 배포할 패키지 SHA-256 대조
verify_promotion() {
  local version="$1" test_env test_host test_dir record sha
  step "승격 확인 : Test Host Verification Record 대조 ($DEPLOY_ENV)"
  test_env="$(dirname "$ENV_PATH")/env.test"
  [[ -f "$test_env" ]] || die "$EXIT_PROMOTION" "VERIFICATION_RECORD_REQUIRED: env.test가 없어 Test Host 기록을 확인할 수 없다"
  test_host="$(kv_get "$test_env" DEPLOY_HOST)"; test_dir="$(kv_get "$test_env" DEPLOY_DIR)"
  [[ -n "$test_host" && -n "$test_dir" ]] || die "$EXIT_PROMOTION" "VERIFICATION_RECORD_REQUIRED: env.test의 DEPLOY_HOST / DEPLOY_DIR가 비어 있다"
  if [[ "$DRY_RUN" == 1 ]]; then
    remote "$test_host" "$test_dir" get-verified "$version"
    log "[dry-run] 기록의 PackageSha256 = 패키지 SHA-256 ($PACKAGE_SHA) 인지 비교"
    return 0
  fi
  record="$(remote "$test_host" "$test_dir" get-verified "$version" 2>/dev/null)" \
    || die "$EXIT_PROMOTION" "VERIFICATION_RECORD_REQUIRED: Test Host에 $version 확인 통과 기록이 없다 (release-runbook.md 릴리즈 순서 2단계)"
  sha="$(printf '%s\n' "$record" | awk -F= '$1=="PackageSha256"{print $2}' | tr -d '\r')"
  [[ "$sha" == "$PACKAGE_SHA" ]] || die "$EXIT_PROMOTION" "VERIFICATION_RECORD_REQUIRED: Test Host 기록의 SHA-256($sha)과 패키지($PACKAGE_SHA)가 다르다. 다시 Build한 패키지는 배포할 수 없다."
  log "승격 확인 OK : Test Host 기록과 패키지 SHA-256 일치"
}

# 공통 도움말 꼬리
help_common() {
  cat <<'EOF2'
공통 옵션:
  --env <env 파일>        필수. env.test / env.stage / env.pub (src/ 기준 또는 경로). 기본값 없음.
  --dry-run               Host에 접속하지 않고 실행할 명령만 출력한다.
  --yes, -y               확인 지점을 자동 승인한다.
  --confirm-env <이름>    pub·stage 자동 실행 시 환경 이름 (--yes와 함께 필수).
  -h, --help              도움말

종료 코드: 0 성공 / 1 사전 확인 실패 / 2 패키지 확인 실패 / 3 전달 실패 / 4 확인 실패(release는 Rollback 수행)
           5 환경 선택 오류 / 6 승격 확인 실패 / 7 상태 충돌 / 8 확인 지점 중단 / 9 사용법 오류
EOF2
}
