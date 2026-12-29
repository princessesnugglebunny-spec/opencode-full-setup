#!/usr/bin/env bash
# revx-doctor.sh - report the Android/Xposed toolchain available to RevXADev.
# Usage: revx-doctor.sh [--strict]
# Exit 0 unless --strict and a required tool is missing.
set -uo pipefail

STRICT=0
# Optional local toolchain config written by the RevXADev setup.
if [[ -f ~/.config/revxadev/env.sh ]]; then source ~/.config/revxadev/env.sh; fi
[[ ${1:-} == --strict ]] && STRICT=1
MISSING=0

# Honor the standard environment locations before PATH-based checks.
[[ -n ${JAVA_HOME:-} ]] && PATH="$JAVA_HOME/bin:$PATH"
[[ -n ${ANDROID_HOME:-} ]] && PATH="$ANDROID_HOME/platform-tools:$PATH"
[[ -n ${ANDROID_SDK_ROOT:-} ]] && PATH="$ANDROID_SDK_ROOT/platform-tools:$PATH"

row() { printf '%-14s %-8s %s\n' "$1" "$2" "$3"; }
check() {
  local bin=$1 hint=$2 path
  if path=$(command -v "$bin" 2>/dev/null); then
    row "$bin" OK "$path"
  else
    row "$bin" MISSING "$hint"
    MISSING=$((MISSING + 1))
  fi
}

echo "== host =="
row os OK "$(uname -srm)"
row python3 OK "$(command -v python3 || echo missing)"
row node OK "$(command -v node || echo missing)"

echo
echo "== core toolchain =="
check java "install a JDK 17+"
check javac "install a JDK, not just a JRE"
check adb "Android SDK platform-tools"
check aapt2 "Android SDK build-tools"
check apksigner "Android SDK build-tools"
check zipalign "Android SDK build-tools"
check keytool "JDK"

echo
echo "== reverse engineering =="
check apktool "https://apktool.org"
check jadx "https://github.com/skylot/jadx"
check frida "pip install frida-tools (+ frida-server on device)"
check rea "install REA or wire the rea-android MCP"

echo
echo "== build =="
check gradle "or use a project's ./gradlew"

echo
echo "== environment =="
if [[ -n ${ANDROID_HOME:-}${ANDROID_SDK_ROOT:-} ]]; then
  row ANDROID_HOME OK "${ANDROID_HOME:-$ANDROID_SDK_ROOT}"
else
  row ANDROID_HOME WARN "unset (set to your SDK path)"
fi
if [[ -n ${NPATCH_JAR:-} ]]; then row NPATCH_JAR OK "$NPATCH_JAR"; else row NPATCH_JAR WARN "unset (set to the NPatch release jar)"; fi
if [[ -n ${REVX_KEYSTORE:-} ]]; then row KEYSTORE OK "$REVX_KEYSTORE"; else row KEYSTORE WARN "unset (set to your signing keystore)"; fi

echo
echo "== device =="
if command -v adb >/dev/null 2>&1; then
  adb devices | sed -n '2,$p' | sed '/^$/d'
  if adb get-state >/dev/null 2>&1; then
    row device OK "$(adb get-state)"
  else
    row device MISSING "connect a device or start an emulator"
    MISSING=$((MISSING + 1))
  fi
else
  row device MISSING "adb not installed"
  MISSING=$((MISSING + 1))
fi

echo
if [[ $MISSING -eq 0 ]]; then
  echo "all checks present"
elif [[ $STRICT -eq 1 ]]; then
  echo "$MISSING missing item(s) (strict)"
  exit 1
else
  echo "$MISSING missing item(s); install what the current task needs"
fi
