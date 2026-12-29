#!/usr/bin/env bash
# apk-triage.sh - repeatable Android APK inventory.
# Usage: apk-triage.sh <apk> [outdir]
# Writes a report to <outdir>/TRIAGE.md and raw tool output beside it.
set -euo pipefail

usage() {
  echo "usage: $0 <apk> [outdir]" >&2
  exit 2
}

[[ $# -ge 1 && $# -le 2 ]] || usage
APK=$1
OUT=${2:-triage-$(basename "${APK%.apk}")}

[[ -f $APK ]] || { echo "error: APK not found: $APK" >&2; exit 1; }
mkdir -p "$OUT"
REPORT=$OUT/TRIAGE.md

have() { command -v "$1" >/dev/null 2>&1; }
missing() { echo "MISSING: $1 ($2)"; }

{
  echo "# APK triage: $(basename "$APK")"
  echo
  echo "Generated: $(date -u +%Y-%m-%dT%H:%M:%SZ)"
  echo
  echo "## Identity"
} >"$REPORT"

if have aapt2; then
  aapt2 dump badging "$APK" >"$OUT/badging.txt" 2>&1 || true
  aapt2 dump permissions "$APK" >"$OUT/permissions.txt" 2>&1 || true
  sed -n '1,12p' "$OUT/badging.txt" >>"$REPORT"
else
  missing aapt2 "Android SDK build-tools" >>"$REPORT"
fi

{
  echo
  echo "## Signing"
} >>"$REPORT"
if have apksigner; then
  apksigner verify --verbose --print-certs "$APK" >"$OUT/signing.txt" 2>&1 || true
  sed -n '1,20p' "$OUT/signing.txt" >>"$REPORT"
else
  missing apksigner "Android SDK build-tools" >>"$REPORT"
fi

{
  echo
  echo "## Archive"
  echo '```'
  unzip -l "$APK" | awk 'NR<=6 || /classes[0-9]*\.dex|lib\/|assets\/|META-INF\//' | head -80
  echo '```'
  echo
  echo "## DEX files"
} >>"$REPORT"
unzip -l "$APK" | awk '/classes[0-9]*\.dex$/ {printf "- %s (%s bytes)\n", $4, $1}' >>"$REPORT" || true

{
  echo
  echo "## Native libraries"
} >>"$REPORT"
unzip -l "$APK" | awk '/lib\// {printf "- %s (%s bytes)\n", $4, $1}' >>"$REPORT" || true

{
  echo
  echo "## Tool availability"
} >>"$REPORT"
for t in aapt2 apksigner zipalign adb apktool jadx frida; do
  if have "$t"; then echo "- $t: $(command -v "$t")" >>"$REPORT"; else echo "- $t: MISSING" >>"$REPORT"; fi
done

{
  echo
  echo "## Next"
  echo "- Decode resources/Smali: apktool d -f -o work $APK"
  echo "- Decompile Java: jadx -d jadx-out --show-bad-code $APK"
  echo "- Runtime: adb shell pm path <pkg>; adb logcat"
  echo "- REA: inspect_android_package, inspect_apk_signature"
} >>"$REPORT"

echo "wrote $REPORT"
