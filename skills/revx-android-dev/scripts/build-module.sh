#!/usr/bin/env bash
# build-module.sh - build an Android module/app project and locate its APK.
# Usage: build-module.sh <project-dir> [gradle-task]
# Env:   ANDROID_HOME, JAVA_HOME (optional)
set -euo pipefail

[[ $# -ge 1 && $# -le 2 ]] || { echo "usage: $0 <project-dir> [gradle-task]" >&2; exit 2; }
PROJECT=$1
TASK=${2:-assembleDebug}
[[ -d $PROJECT ]] || { echo "error: not a directory: $PROJECT" >&2; exit 1; }
cd "$PROJECT"

if [[ -x ./gradlew ]]; then
  GRADLE=(./gradlew)
elif command -v gradle >/dev/null 2>&1; then
  GRADLE=(gradle)
else
  echo "error: no ./gradlew and no gradle on PATH" >&2
  exit 1
fi

echo "== building $PROJECT ($TASK)"
"${GRADLE[@]}" "$TASK"

echo "== locating APKs"
mapfile -t APKS < <(find . -path '*/build/outputs/apk/*' -name '*.apk' -newermt '-10 minutes' 2>/dev/null | sort)
if [[ ${#APKS[@]} -eq 0 ]]; then
  APKS=($(find . -path '*/build/outputs/apk/*' -name '*.apk' 2>/dev/null | sort))
fi
[[ ${#APKS[@]} -gt 0 ]] || { echo "error: no APK under build/outputs/apk" >&2; exit 1; }

for apk in "${APKS[@]}"; do
  echo "apk: $apk"
  if command -v apksigner >/dev/null 2>&1; then
    apksigner verify --print-certs "$apk" | head -4 || echo "warn: unsigned or unverified"
  fi
done

echo "== install hint"
echo "adb install -r '${APKS[-1]}'"
