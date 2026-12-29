#!/usr/bin/env bash
# install-opencode-full.sh - Install complete opencode setup (profiles, skills, config, deps)
# Usage: ./install/install-opencode-full.sh [--skip-system] [--skip-playwright]
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONFIG_SRC="$SCRIPT_DIR/config"
AGENTS_SRC="$SCRIPT_DIR/agents"
SKILLS_SRC="$SCRIPT_DIR/skills"
OPENCODE_DIR="$HOME/.config/opencode"
AGENTS_DST="$OPENCODE_DIR/agents"
SKILLS_DST="$OPENCODE_DIR/skills"
SKIP_SYSTEM=0
SKIP_PLAYWRIGHT=0

for arg in "$@"; do
  case "$arg" in
    --skip-system) SKIP_SYSTEM=1 ;;
    --skip-playwright) SKIP_PLAYWRIGHT=1 ;;
    -h|--help)
      echo "Usage: $0 [--skip-system] [--skip-playwright]"
      echo "  --skip-system     Skip system package checks/installs (git, python3, node, etc.)"
      echo "  --skip-playwright Skip playwright browser install for rebrand UI fidelity (replica)"
      exit 0
      ;;
  esac
done

log() { printf '\n==> %s\n' "$*"; }
warn() { printf 'WARN: %s\n' "$*" >&2; }
have() { command -v "$1" >/dev/null 2>&1; }

backup_if_exists() {
  local path="$1"
  if [ -e "$path" ] || [ -L "$path" ]; then
    local bak="${path}.backup.$(date +%Y%m%d%H%M%S)"
    log "Backing up $path -> $bak"
    cp -a "$path" "$bak"
  fi
}

install_system_deps() {
  [ "$SKIP_SYSTEM" -eq 1 ] && { log "Skipping system dependency checks (--skip-system)"; return; }
  log "Checking system dependencies"
  local missing=()
  for cmd in git python3 pip3 node npm; do
    if have "$cmd"; then
      printf '  OK   %s -> %s\n' "$cmd" "$(command -v "$cmd")"
    else
      printf '  MISS %s\n' "$cmd"
      missing+=("$cmd")
    fi
  done

  # Optional but important tools
  for cmd in adb java javac apksigner aapt2 gortex rea qemu-aarch64-static qemu-x86_64; do
    if have "$cmd"; then
      printf '  OK   %s -> %s\n' "$cmd" "$(command -v "$cmd")"
    else
      printf '  OPT  %s (not found)\n' "$cmd"
    fi
  done

  if [ ${#missing[@]} -gt 0 ]; then
    warn "Missing required tools: ${missing[*]}"
    if have apt-get; then
      log "Installing missing system packages via apt-get (best effort)"
      sudo apt-get update -y || apt-get update -y || true
      # Map commands to packages
      local pkgs=()
      for m in "${missing[@]}"; do
        case "$m" in
          git) pkgs+=(git) ;;
          python3) pkgs+=(python3) ;;
          pip3) pkgs+=(python3-pip) ;;
          node|npm) pkgs+=(nodejs npm) ;;
        esac
      done
      if [ ${#pkgs[@]} -gt 0 ]; then
        (sudo apt-get install -y "${pkgs[@]}" || apt-get install -y "${pkgs[@]}") || warn "apt-get install failed; install manually: ${pkgs[*]}"
      fi
    elif have pkg; then
      log "Installing missing system packages via pkg (Termux/proot)"
      pkg install -y git python nodejs || warn "pkg install failed; install manually"
    else
      warn "No supported package manager found. Install manually: ${missing[*]}"
    fi
  fi
}

install_opencode() {
  log "Installing/upgrading opencode"
  if have pip3; then
    pip3 install --upgrade opencode || pip install --upgrade opencode || warn "Failed to install opencode via pip"
  elif have pip; then
    pip install --upgrade opencode || warn "Failed to install opencode via pip"
  else
    warn "pip not found; cannot install opencode automatically"
  fi
}

install_python_deps() {
  log "Installing Python dependencies for skills (best effort)"
  # rebrand uses only stdlib for runtime; dev deps optional
  if have pip3; then
    pip3 install --upgrade pyyaml >/dev/null 2>&1 || true
  fi
  # No requirements.txt in rebrand; nothing mandatory
  printf '  rebrand: no mandatory runtime pip deps (stdlib)\n'
}

install_node_deps() {
  log "Installing Node.js dependencies for skills"
  local replica="$SKILLS_DST/rebrand/vendor/replica/scripts"
  if [ -d "$replica" ] && [ -f "$replica/package.json" ]; then
    if have npm; then
      printf '  Installing replica (rebrand UI fidelity) deps...\n'
      (cd "$replica" && npm install) || warn "npm install failed in $replica"
      if [ "$SKIP_PLAYWRIGHT" -eq 0 ]; then
        printf '  Installing Playwright Chromium (for replica capture/compare)...\n'
        (cd "$replica" && npx playwright install chromium) || warn "Playwright browser install failed; run manually: (cd $replica && npx playwright install chromium)"
      else
        printf '  Skipping Playwright browser install (--skip-playwright)\n'
      fi
    else
      warn "npm not found; skipping replica deps. Install Node.js/npm then run: (cd $replica && npm install && npx playwright install chromium)"
    fi
  else
    printf '  replica scripts not found at %s (skipping)\n' "$replica"
  fi
}

install_configs() {
  log "Installing opencode configuration"
  mkdir -p "$OPENCODE_DIR"
  backup_if_exists "$OPENCODE_DIR/opencode.json"
  backup_if_exists "$OPENCODE_DIR/cli.json"
  cp "$CONFIG_SRC/opencode.json" "$OPENCODE_DIR/opencode.json"
  cp "$CONFIG_SRC/cli.json" "$OPENCODE_DIR/cli.json"
  printf '  Installed %s\n' "$OPENCODE_DIR/opencode.json"
  printf '  Installed %s\n' "$OPENCODE_DIR/cli.json"
}

install_agents() {
  log "Installing agent profiles"
  mkdir -p "$AGENTS_DST"
  local count=0
  for f in "$AGENTS_SRC"/*.md; do
    [ -f "$f" ] || continue
    local base
    base="$(basename "$f")"
    backup_if_exists "$AGENTS_DST/$base"
    cp "$f" "$AGENTS_DST/$base"
    printf '  Installed agent: %s\n' "$base"
    count=$((count+1))
  done
  printf '  Total agent profiles: %s\n' "$count"
}

install_skills() {
  log "Installing skills"
  mkdir -p "$SKILLS_DST"
  local count=0
  for d in "$SKILLS_SRC"/*; do
    [ -d "$d" ] || continue
    local name
    name="$(basename "$d")"
    local target="$SKILLS_DST/$name"
    # Remove existing symlink/dir to ensure clean install
    if [ -L "$target" ] || [ -d "$target" ]; then
      rm -rf "$target"
    fi
    cp -r "$d" "$target"
    printf '  Installed skill: %s\n' "$name"
    count=$((count+1))
  done
  printf '  Total skills: %s\n' "$count"
}

post_checks() {
  log "Post-install checks"
  if have opencode; then
    printf '  opencode: %s\n' "$(command -v opencode)"
    opencode --version 2>/dev/null || true
  else
    warn "opencode not found on PATH after install"
  fi

  echo
  echo "Required/optional external tools status:"
  echo "  gortex: $(command -v gortex 2>/dev/null || echo 'MISSING - install gortex binary for graph MCP')"
  echo "  rea:    $(command -v rea 2>/dev/null || echo 'MISSING - install REA for reverse-engineering MCP')"
  echo "  node:   $(command -v node 2>/dev/null || echo 'MISSING')"
  echo "  adb:    $(command -v adb 2>/dev/null || echo 'MISSING - needed for revx android workflows')"
  echo "  java:   $(command -v java 2>/dev/null || echo 'MISSING - needed for revx android builds')"

  echo
  echo "Notes:"
  echo "- gortex MCP expects binary at /root/.local/bin/gortex (edit config/opencode.json if different)"
  echo "- rea MCP expects binary at /usr/bin/rea (edit config/opencode.json if different)"
  echo "- rea-android MCP expects /usr/local/bin/node and /root/.local/share/revxadev/rea-android/scripts/rea.mjs"
  echo "- rebrand MCP server uses python3 and skills/rebrand/scripts/mcp-server.py (installed with skills)"
  echo "- For revx Android workflows install Android SDK + build-tools + platform-tools and set ANDROID_HOME"
  echo "- For replica UI capture/compare ensure Playwright Chromium is installed"
}

main() {
  log "opencode full setup installer"
  printf 'Source: %s\n' "$SCRIPT_DIR"
  printf 'Target: %s\n' "$OPENCODE_DIR"

  install_system_deps
  install_opencode
  install_configs
  install_agents
  install_skills
  install_python_deps
  install_node_deps
  post_checks

  log "Done"
  echo "Restart opencode to pick up new config/agents/skills."
}

main "$@"
