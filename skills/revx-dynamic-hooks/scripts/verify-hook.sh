#!/usr/bin/env bash
# verify-hook.sh - launch a target app and prove a hook fired from logcat/events.
# Usage:
#   verify-hook.sh <package> [activity] [--expect PATTERN]... [--timeout SEC]
#                  [--events PATH] [--out FILE]
# Defaults: expect HOOK_OK, timeout 20s, out ./verify-<package>.log
set -euo pipefail

usage() { sed -n '2,6p' "$0" | sed 's/^# \{0,1\}//' >&2; exit 2; }

PKG=
ACT=
TIMEOUT=20
OUT=
EVENTS=
EXPECT=(HOOK_OK)

while [[ $# -gt 0 ]]; do
  case $1 in
    --expect) EXPECT+=("${2:?}"); shift 2 ;;
    --timeout) TIMEOUT=${2:?}; shift 2 ;;
    --events) EVENTS=${2:?}; shift 2 ;;
    --out) OUT=${2:?}; shift 2 ;;
    --help|-h) usage ;;
    -*) echo "error: unknown option: $1" >&2; usage ;;
    *) if [[ -z $PKG ]]; then PKG=$1; elif [[ -z $ACT ]]; then ACT=$1; else usage; fi; shift ;;
  esac
done

[[ -n $PKG ]] || usage
[[ $PKG =~ ^[A-Za-z0-9._]+$ ]] || { echo "error: invalid package name: $PKG" >&2; exit 2; }
[[ -z $ACT || $ACT =~ ^[A-Za-z0-9._/]+$ ]] || { echo "error: invalid activity: $ACT" >&2; exit 2; }
[[ -z $EVENTS || $EVENTS =~ ^[A-Za-z0-9._/-]+$ ]] || { echo "error: invalid events path: $EVENTS" >&2; exit 2; }
command -v adb >/dev/null 2>&1 || { echo "error: adb not found" >&2; exit 2; }
adb get-state >/dev/null 2>&1 || { echo "error: no device (adb get-state failed)" >&2; exit 2; }

OUT=${OUT:-verify-$PKG.log}
: >"$OUT"

if [[ -z $ACT ]]; then
  ACT=$(adb shell cmd package resolve-activity --brief "$PKG" 2>/dev/null | tr -d '\r' | tail -1)
fi
[[ -n $ACT && $ACT == */* ]] || { echo "error: cannot resolve activity for $PKG" >&2; exit 2; }

{
  echo "# verify-hook $PKG $ACT $(date -u +%Y-%m-%dT%H:%M:%SZ)"
  echo "# expect: ${EXPECT[*]}"
} >>"$OUT"

adb shell am force-stop "$PKG" || true
adb logcat -c || true
adb shell am start -W -n "$ACT" >>"$OUT" 2>&1 || true

echo "waiting ${TIMEOUT}s for trigger..."
sleep "$TIMEOUT"

adb logcat -d -v time >"$OUT.raw" 2>&1 || true
grep -E "$PKG|Xposed|LSPosed|Vector|NPatch|AndroidRuntime|FATAL" "$OUT.raw" >>"$OUT" || true

STATUS=0
for pattern in "${EXPECT[@]}"; do
  if grep -q -- "$pattern" "$OUT"; then
    echo "PASS expect: $pattern"
  else
    echo "FAIL expect: $pattern"
    STATUS=1
  fi
done
if grep -qE 'RUNTIME_ERR|FATAL EXCEPTION' "$OUT"; then
  echo "FAIL runtime error detected"
  grep -E 'RUNTIME_ERR|FATAL EXCEPTION' "$OUT" | head -5
  STATUS=1
fi

if [[ -n $EVENTS ]]; then
  adb shell "run-as $PKG cat '$EVENTS'" >"$OUT.events" 2>/dev/null ||
    adb shell "su -c 'cat \"$EVENTS\"'" >"$OUT.events" 2>/dev/null || true
  if [[ -s $OUT.events ]]; then
    LAST_PID=$(grep -o '"pid":[0-9]*' "$OUT.events" | tail -1 | cut -d: -f2 || true)
    echo "events: $OUT.events (latest pid: ${LAST_PID:-unknown})"
    if [[ -n ${LAST_PID:-} ]] && grep "\"pid\":$LAST_PID" "$OUT.events" | grep -q RUNTIME_ERR; then
      echo "FAIL RUNTIME_ERR in latest pid events"
      STATUS=1
    fi
  else
    echo "WARN no events pulled from $EVENTS"
  fi
fi

echo "log: $OUT"
[[ $STATUS -eq 0 ]] && echo "RESULT: PASS" || echo "RESULT: FAIL"
exit $STATUS
