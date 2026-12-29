#!/usr/bin/env bash
# patch-apk.sh - wrapper around the NPatch jar for repeatable rootless patching.
# Usage:
#   patch-apk.sh [--mode manager|embed] [--module M.apk]... [--sig 0-4]
#                [--keystore PATH PASS ALIAS ALIAS_PASS | --npatch-keystore]
#                [--install] [--] target.apk
# Environment:
#   NPATCH_JAR   path to jar-v<ver>-<code>-release.jar (required unless --help)
set -euo pipefail

usage() {
  sed -n '2,9p' "$0" | sed 's/^# \{0,1\}//' >&2
  exit 2
}

MODE=manager
SIG=1
MODULES=()
KEYSTORE=()
INSTALL=0
TARGET=

while [[ $# -gt 0 ]]; do
  case $1 in
    --mode) MODE=${2:?}; shift 2 ;;
    --module) MODULES+=("${2:?}"); shift 2 ;;
    --sig) SIG=${2:?}; shift 2 ;;
    --keystore)
      [[ $# -ge 5 ]] || usage
      KEYSTORE=(--keystore "$2" "$3" "$4" "$5"); shift 5 ;;
    --npatch-keystore) KEYSTORE=(--npatch-keystore); shift ;;
    --install) INSTALL=1; shift ;;
    --help|-h) usage ;;
    --) shift; TARGET=${1:-}; shift || true; break ;;
    -*) echo "error: unknown option: $1" >&2; usage ;;
    *) TARGET=$1; shift ;;
  esac
done

[[ -n $TARGET ]] || usage
[[ -f $TARGET ]] || { echo "error: target not found: $TARGET" >&2; exit 1; }
[[ -n ${NPATCH_JAR:-} ]] || { echo "error: set NPATCH_JAR to the NPatch release jar" >&2; exit 1; }
[[ -f $NPATCH_JAR ]] || { echo "error: jar not found: $NPATCH_JAR" >&2; exit 1; }
[[ $SIG =~ ^[0-4]$ ]] || { echo "error: --sig must be 0..4" >&2; exit 1; }
if ! command -v java >/dev/null 2>&1; then
  echo "error: java not found on PATH" >&2
  exit 1
fi

CMD=(java -jar "$NPATCH_JAR")
case $MODE in
  manager) CMD+=(--manager) ;;
  embed)
    [[ ${#MODULES[@]} -gt 0 ]] || { echo "error: --mode embed needs at least one --module" >&2; exit 1; }
    for m in "${MODULES[@]}"; do
      [[ -f $m ]] || { echo "error: module not found: $m" >&2; exit 1; }
      CMD+=(--embed "$m")
    done
    ;;
  *) echo "error: --mode must be manager or embed" >&2; exit 1 ;;
esac
CMD+=("--sigbypasslv" "$SIG")
if [[ ${#KEYSTORE[@]} -gt 0 ]]; then CMD+=("${KEYSTORE[@]}"); fi
CMD+=("$TARGET")

printf 'running:'; printf ' %q' "${CMD[@]}"; echo
"${CMD[@]}"

OUT=$(find "$(dirname "$TARGET")" -maxdepth 1 -name '*-npatched.apk' -newer "$TARGET" -print | sort | tail -1 || true)
if [[ -z $OUT ]]; then
  echo "warning: no *-npatched.apk newer than the target; check the jar output" >&2
  exit 1
fi
echo "output: $OUT"

if [[ $INSTALL -eq 1 ]]; then
  if ! command -v adb >/dev/null 2>&1; then
    echo "error: --install needs adb" >&2
    exit 1
  fi
  adb install -r "$OUT"
fi
