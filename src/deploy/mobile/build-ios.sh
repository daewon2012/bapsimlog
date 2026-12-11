#!/usr/bin/env bash
# S1 App iOS IPA 릴리즈 Build와 결과물 검사 (macOS + Xcode 전용, WA-65). docs/deploy/client-distribution.md 4절.
# 사용자가 준비한 Mac에서 저장소를 받아 실행한다. 업로드는 Transporter 또는 Xcode Organizer로 수동 수행한다.
set -Eeuo pipefail

usage() {
  cat <<'EOF2'
사용법: build-ios.sh --env <env.test|env.pub> --build-name <x.y.z> --build-number <n> [--export-options <plist>] [--dry-run]

하는 일:
  1. env 파일의 공개 값(APP_ENV, PUBLIC_BASE_URL, SNS 공개 Client ID)만 --dart-define 으로 넣는다 (CTRL-SECRET-004)
  2. flutter build ipa --release --obfuscate --split-debug-info (서명은 Xcode 자동 서명 또는 --export-options)
  3. IPA 압축 해제 후 Secret 의심 문자열, Info.plist ATS 예외(NSAllowsArbitraryLoads) 검사 (CTRL-CLIENT-004, 005)
  4. IPA 경로와 SHA-256 출력 → Transporter로 App Store Connect 업로드 → TestFlight 내부 테스터

종료 코드: 0 성공 / 1 사전 확인 실패 / 2 Build·검사 실패 / 5 환경 선택 오류 / 9 사용법 오류
예시:
  ./src/deploy/mobile/build-ios.sh --env env.test --build-name 1.0.0 --build-number 1 --dry-run
EOF2
}
ENV_FILE=""; NAME=""; NUMBER=""; EXPORT=""; DRY=0
while [[ $# -gt 0 ]]; do
  case "$1" in
    --env) ENV_FILE="${2:-}"; shift 2 ;;
    --build-name) NAME="${2:-}"; shift 2 ;;
    --build-number) NUMBER="${2:-}"; shift 2 ;;
    --export-options) EXPORT="${2:-}"; shift 2 ;;
    --dry-run) DRY=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) usage >&2; echo "ERROR(9): 알 수 없는 인자 $1" >&2; exit 9 ;;
  esac
done
SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
[[ -n "$ENV_FILE" ]] || { echo "ERROR(5): --env 필요 (기본값 없음)" >&2; exit 5; }
[[ -f "$ENV_FILE" ]] || ENV_FILE="$SRC_DIR/$ENV_FILE"
[[ -f "$ENV_FILE" && "$ENV_FILE" != *.local ]] || { echo "ERROR(5): env 파일 오류" >&2; exit 5; }
[[ "$NAME" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ && "$NUMBER" =~ ^[1-9][0-9]*$ ]] || { echo "ERROR(9): --build-name x.y.z --build-number n 필요" >&2; exit 9; }
val() { awk -F= -v k="$1" '$1==k {sub(/^[^=]*=/,""); v=$0} END {printf "%s", v}' "$ENV_FILE" | tr -d '\r'; }
[[ -n "$(val DEPLOY_ENV)" ]] || { echo "ERROR(5): 배포 대상 env 파일이 아니다" >&2; exit 5; }
DEFINES=()
for k in APP_ENV PUBLIC_BASE_URL SNS_GOOGLE_CLIENT_IDS SNS_APPLE_SERVICE_ID SNS_KAKAO_APP_KEY_PUBLIC; do
  v="$(val "$k")"; [[ -n "$v" ]] && DEFINES+=("--dart-define=$k=$v")
done
ARGS=(build ipa --release --obfuscate "--split-debug-info=$SRC_DIR/.build/mobile/ios-$NAME+$NUMBER/symbols" "--build-name=$NAME" "--build-number=$NUMBER" "${DEFINES[@]}")
[[ -n "$EXPORT" ]] && ARGS+=("--export-options-plist=$EXPORT")
echo "대상 Server 환경 : $(val DEPLOY_ENV), App $NAME+$NUMBER"
if [[ "$DRY" == 1 ]]; then
  printf '[dry-run] (cd src/mobile) flutter'; printf ' %q' "${ARGS[@]}"; printf '\n'
  echo "[dry-run] IPA 압축 해제 → Secret·ATS 검사 → SHA-256 → Transporter 업로드 안내"
  exit 0
fi
[[ "$(uname -s)" == Darwin ]] || { echo "ERROR(1): macOS에서만 실행한다 (WA-65)" >&2; exit 1; }
command -v flutter >/dev/null && command -v xcodebuild >/dev/null || { echo "ERROR(1): flutter, Xcode 필요" >&2; exit 1; }
[[ -n "$(val PUBLIC_BASE_URL)" ]] || { echo "ERROR(1): PUBLIC_BASE_URL 없음" >&2; exit 1; }
(cd "$SRC_DIR/mobile" && flutter "${ARGS[@]}") || { echo "ERROR(2): flutter build ipa 실패" >&2; exit 2; }
IPA="$(ls -1 "$SRC_DIR"/mobile/build/ios/ipa/*.ipa | head -n1)"
SCAN="$SRC_DIR/.build/mobile/ios-scan"; rm -rf "$SCAN"; mkdir -p "$SCAN"; unzip -q "$IPA" -d "$SCAN"
if grep -rEl -e '-----BEGIN [A-Z ]*PRIVATE KEY-----' -e 'sk-ant-[A-Za-z0-9_-]{10,}' "$SCAN" >/dev/null 2>&1; then echo "ERROR(2): IPA에 Secret 의심 문자열" >&2; exit 2; fi
PLIST="$(find "$SCAN" -name Info.plist -path '*.app/Info.plist' | head -n1)"
if /usr/libexec/PlistBuddy -c 'Print :NSAppTransportSecurity:NSAllowsArbitraryLoads' "$PLIST" 2>/dev/null | grep -q true; then echo "ERROR(2): ATS 예외(NSAllowsArbitraryLoads=true)" >&2; exit 2; fi
echo "IPA : $IPA"
echo "SHA-256 : $(shasum -a 256 "$IPA" | awk '{print $1}')"
echo "다음 : Transporter로 업로드 → App Store Connect > TestFlight > 내부 테스트 그룹 (client-distribution.md 4절)"
