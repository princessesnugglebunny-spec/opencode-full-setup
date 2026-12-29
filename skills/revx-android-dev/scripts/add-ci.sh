#!/usr/bin/env bash
# add-ci.sh - install Android GitHub Actions workflows into a project.
# Usage: add-ci.sh <project-dir> [--release] [--force]
#   --release  also install android-release.yml (signed APK on v* tags)
#   --force    replace existing workflow files
set -euo pipefail

usage() { echo "usage: $0 <project-dir> [--release] [--force]" >&2; exit 2; }

[[ $# -ge 1 ]] || usage
PROJECT=$1
shift
RELEASE=0
FORCE=0
for arg in "$@"; do
  case $arg in
    --release) RELEASE=1 ;;
    --force) FORCE=1 ;;
    *) usage ;;
  esac
done
[[ -d $PROJECT ]] || { echo "error: not a directory: $PROJECT" >&2; exit 1; }

ASSETS=$(cd "$(dirname "$0")/../assets/workflows" && pwd)
install_one() {
  local name=$1 source=$ASSETS/$1 dest=$PROJECT/.github/workflows/$1
  [[ -f $source ]] || { echo "error: canonical workflow missing: $source" >&2; exit 1; }
  if [[ -e $dest && $FORCE -eq 0 ]]; then
    echo "error: $dest exists (use --force to replace)" >&2
    return 1
  fi
  mkdir -p "$(dirname "$dest")"
  cp "$source" "$dest"
  echo "installed $dest"
}

install_one android.yml
if [[ $RELEASE -eq 1 ]]; then
  install_one android-release.yml
fi

echo "next: git add .github/workflows && git commit && git push"
if [[ $RELEASE -eq 1 ]]; then
  echo "release secrets: REVX_KEYSTORE_BASE64 REVX_KEYSTORE_PASSWORD REVX_KEY_ALIAS REVX_KEY_PASSWORD"
fi
