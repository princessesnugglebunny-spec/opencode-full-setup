#!/usr/bin/env bash
# install-opencode-full.sh - Install complete opencode setup (profiles, skills, config, deps)
# Usage: ./install/install-opencode-full.sh [--skip-system] [--skip-playwright]
# Designed to be self-healing: continues on optional failures, fixes paths, retries with fallbacks.
set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONFIG_SRC="$SCRIPT_DIR/config"
AGENTS_SRC="$SCRIPT_DIR/agents"
SKILLS_SRC="$SCRIPT_DIR/skills"
OPENCODE_DIR="${OPENCODE_DIR:-$HOME/.config/opencode}"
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
info() { printf '  %s\n' "$*"; }
have() { command -v "$1" >/dev/null 2>&1; }

SUDO=""
if [ "$(id -u)" -ne 0 ] && have sudo; then SUDO="sudo"; fi

backup_if_exists() {
  local path="$1"
  if [ -e "$path" ] || [ -L "$path" ]; then
    local bak="${path}.backup.$(date +%Y%m%d%H%M%S)"
    log "Backing up $path -> $bak"
    cp -a "$path" "$bak" || warn "backup failed for $path"
  fi
}

pkg_install() {
  # Install packages using available package manager. Args are generic command names.
  local pkgs=()
  for m in "$@"; do
    case "$m" in
      git) pkgs+=(git) ;;
      python3) pkgs+=(python3) ;;
      pip3)
        if have apt-get || have apt; then pkgs+=(python3-pip python3-venv); 
        elif have dnf; then pkgs+=(python3-pip);
        elif have yum; then pkgs+=(python3-pip);
        elif have pacman; then pkgs+=(python-pip);
        elif have zypper; then pkgs+=(python3-pip);
        elif have apk; then pkgs+=(py3-pip);
        elif have brew; then pkgs+=(python);
        elif have pkg; then pkgs+=(python);
        else pkgs+=(python3-pip); fi ;;
      node|npm)
        if have apt-get || have apt; then pkgs+=(nodejs npm);
        elif have dnf; then pkgs+=(nodejs npm);
        elif have yum; then pkgs+=(nodejs npm);
        elif have pacman; then pkgs+=(nodejs npm);
        elif have zypper; then pkgs+=(nodejs npm);
        elif have apk; then pkgs+=(nodejs npm);
        elif have brew; then pkgs+=(node);
        elif have pkg; then pkgs+=(nodejs);
        else pkgs+=(nodejs npm); fi ;;
      *) pkgs+=("$m") ;;
    esac
  done
  # de-dupe
  local uniq=()
  local seen=" "
  for p in "${pkgs[@]}"; do
    if [[ "$seen" != *" $p "* ]]; then uniq+=("$p"); seen="$seen$p "; fi
  done
  [ ${#uniq[@]} -eq 0 ] && return 0

  if have apt-get; then
    $SUDO apt-get update -y || true
    $SUDO apt-get install -y "${uniq[@]}" || return 1
  elif have apt; then
    $SUDO apt update -y || true
    $SUDO apt install -y "${uniq[@]}" || return 1
  elif have dnf; then
    $SUDO dnf install -y "${uniq[@]}" || return 1
  elif have yum; then
    $SUDO yum install -y "${uniq[@]}" || return 1
  elif have pacman; then
    $SUDO pacman -Sy --noconfirm "${uniq[@]}" || return 1
  elif have zypper; then
    $SUDO zypper --non-interactive install "${uniq[@]}" || return 1
  elif have apk; then
    $SUDO apk add --no-cache "${uniq[@]}" || return 1
  elif have brew; then
    brew install "${uniq[@]}" || return 1
  elif have pkg; then
    pkg install -y "${uniq[@]}" || return 1
  else
    warn "No supported package manager found. Install manually: ${uniq[*]}"
    return 1
  fi
}

ensure_pip() {
  if have pip3 || have pip || python3 -m pip --version >/dev/null 2>&1; then
    return 0
  fi
  log "pip not found; attempting to bootstrap"
  python3 -m ensurepip --upgrade >/dev/null 2>&1 || true
  if have pip3 || python3 -m pip --version >/dev/null 2>&1; then return 0; fi
  pkg_install pip3 || true
  python3 -m ensurepip --upgrade >/dev/null 2>&1 || true
  have pip3 || python3 -m pip --version >/dev/null 2>&1
}

pip_install() {
  # Usage: pip_install <args...>
  if have pip3; then pip3 install "$@" && return 0; fi
  if have pip; then pip install "$@" && return 0; fi
  if python3 -m pip --version >/dev/null 2>&1; then python3 -m pip install "$@" && return 0; fi
  if have python; then python -m pip install "$@" && return 0; fi
  return 1
}

install_system_deps() {
  [ "$SKIP_SYSTEM" -eq 1 ] && { log "Skipping system dependency checks (--skip-system)"; return; }
  log "Checking system dependencies"
  local missing=()
  for cmd in git python3 node npm; do
    if have "$cmd"; then
      info "OK   $cmd -> $(command -v "$cmd")"
    else
      info "MISS $cmd"
      missing+=("$cmd")
    fi
  done

  # pip special case
  if have pip3 || have pip || python3 -m pip --version >/dev/null 2>&1; then
    info "OK   pip -> $(command -v pip3 || command -v pip || echo python3 -m pip)"
  else
    info "MISS pip"
    missing+=(pip3)
  fi

  # Optional but important tools
  for cmd in adb java javac apksigner aapt2 zipalign gortex rea qemu-aarch64-static qemu-x86_64; do
    if have "$cmd"; then
      info "OK   $cmd -> $(command -v "$cmd") (optional)"
    else
      info "OPT  $cmd (not found)"
    fi
  done

  if [ ${#missing[@]} -gt 0 ]; then
    warn "Missing required tools: ${missing[*]}"
    log "Attempting to install missing system packages"
    pkg_install "${missing[@]}" || warn "Some system packages could not be installed automatically"
    # recheck pip
    ensure_pip || warn "pip is still unavailable; python package installs may fail"
  fi

  # ensure npm exists when node exists (some distros split them)
  if have node && ! have npm; then
    warn "node found but npm missing; attempting to install npm"
    pkg_install npm || true
  fi
}

install_opencode() {
  log "Installing/upgrading opencode"
  ensure_pip || true
  if pip_install --upgrade opencode; then
    info "opencode installed via pip"
    return 0
  fi
  warn "pip install opencode failed; trying fallbacks"
  # fallback: pipx
  if have pipx; then
    pipx install opencode || pipx upgrade opencode || true
  fi
  if have opencode; then return 0; fi
  # fallback: npm global (if package name exists in env) - best effort only
  if have npm; then
    npm install -g opencode-ai 2>/dev/null || npm install -g @opencode-ai/cli 2>/dev/null || true
  fi
  if have opencode; then return 0; fi
  warn "Could not auto-install opencode. Install manually, then rerun this script."
  return 1
}

install_python_deps() {
  log "Installing Python dependencies for skills (best effort)"
  ensure_pip || true
  pip_install --upgrade pyyaml >/dev/null 2>&1 || true
  # rebrand has no mandatory runtime pip deps (stdlib). Install dev deps only if requested.
  info "rebrand: no mandatory runtime pip deps (stdlib)"
}

install_node_deps() {
  log "Installing Node.js dependencies for skills"
  local replica="$SKILLS_DST/rebrand/vendor/replica/scripts"
  if [ -d "$replica" ] && [ -f "$replica/package.json" ]; then
    if have npm; then
      info "Installing replica (rebrand UI fidelity) deps..."
      (cd "$replica" && npm install --no-audit --no-fund) || \
        (cd "$replica" && npm install) || \
        warn "npm install failed in $replica"
      if [ "$SKIP_PLAYWRIGHT" -eq 0 ]; then
        info "Installing Playwright Chromium (for replica capture/compare)..."
        (cd "$replica" && npx --yes playwright install chromium) || \
          warn "Playwright browser install failed; retrying with deps"
        # best effort system deps for playwright on linux
        if [ "$(uname -s)" = "Linux" ]; then
          (cd "$replica" && npx --yes playwright install-deps chromium) >/dev/null 2>&1 || true
          (cd "$replica" && npx --yes playwright install chromium) >/dev/null 2>&1 || true
        fi
      else
        info "Skipping Playwright browser install (--skip-playwright)"
      fi
    else
      warn "npm not found; skipping replica deps. Install Node.js/npm then run: (cd $replica && npm install && npx playwright install chromium)"
    fi
  else
    info "replica scripts not found at $replica (skipping)"
  fi
}

install_configs() {
  log "Installing opencode configuration"
  mkdir -p "$OPENCODE_DIR" || { warn "Failed to create $OPENCODE_DIR"; return 1; }
  backup_if_exists "$OPENCODE_DIR/opencode.json"
  backup_if_exists "$OPENCODE_DIR/cli.json"
  cp "$CONFIG_SRC/opencode.json" "$OPENCODE_DIR/opencode.json" || { warn "Failed to copy opencode.json"; return 1; }
  cp "$CONFIG_SRC/cli.json" "$OPENCODE_DIR/cli.json" || { warn "Failed to copy cli.json"; return 1; }
  info "Installed $OPENCODE_DIR/opencode.json"
  info "Installed $OPENCODE_DIR/cli.json"
}

install_agents() {
  log "Installing agent profiles"
  mkdir -p "$AGENTS_DST" || { warn "Failed to create $AGENTS_DST"; return 1; }
  local count=0
  for f in "$AGENTS_SRC"/*.md; do
    [ -f "$f" ] || continue
    local base
    base="$(basename "$f")"
    cp "$f" "$AGENTS_DST/$base" || { warn "Failed to copy $base"; continue; }
    info "Installed agent: $base"
    count=$((count+1))
  done
  info "Total agent profiles: $count"
  [ "$count" -gt 0 ]
}

install_skills() {
  log "Installing skills"
  mkdir -p "$SKILLS_DST" || { warn "Failed to create $SKILLS_DST"; return 1; }
  local count=0
  for d in "$SKILLS_SRC"/*; do
    [ -d "$d" ] || continue
    local name target
    name="$(basename "$d")"
    target="$SKILLS_DST/$name"
    if [ -L "$target" ] || [ -d "$target" ]; then
      rm -rf "$target" || { warn "Failed to remove existing $target"; continue; }
    fi
    cp -r "$d" "$target" || { warn "Failed to copy skill $name"; continue; }
    info "Installed skill: $name"
    count=$((count+1))
  done
  info "Total skills: $count"
  [ "$count" -gt 0 ]
}

fix_paths_in_config() {
  log "Fixing machine-specific paths in opencode.json"
  local cfg="$OPENCODE_DIR/opencode.json"
  [ -f "$cfg" ] || { warn "No config found at $cfg"; return 0; }
  have python3 || { warn "python3 not available; cannot auto-fix config paths"; return 0; }

  python3 - "$cfg" "$SKILLS_DST" <<'PY'
import json, os, shutil, sys

cfg_path, skills_dst = sys.argv[1], sys.argv[2]
with open(cfg_path) as f:
    cfg = json.load(f)

changed = []
mcp = cfg.setdefault("mcp", {})

def which(name):
    return shutil.which(name)

def set_cmd(name, cmd, extra_env=None, disable_if_missing=True):
    if name not in mcp: return
    entry = mcp[name]
    if not isinstance(entry, dict): return
    old = entry.get("command")
    if isinstance(cmd, list):
        entry["command"] = cmd
    if extra_env:
        env = entry.setdefault("environment", {})
        env.update({k:v for k,v in extra_env.items() if v})
    # disable if required binary missing
    if disable_if_missing and isinstance(entry.get("command"), list) and entry["command"]:
        bin0 = entry["command"][0]
        if not (os.path.isabs(bin0) and os.path.exists(bin0)) and not which(bin0) and not which(os.path.basename(bin0)):
            entry["enabled"] = False
            changed.append(f"disabled mcp.{name} (binary not found: {bin0})")
            return
    if old != entry.get("command"):
        changed.append(f"updated mcp.{name}.command -> {entry.get('command')}")

# gortex
gortex = which("gortex") or ("/root/.local/bin/gortex" if os.path.exists("/root/.local/bin/gortex") else None)
if gortex:
    set_cmd("gortex", [gortex, "mcp"], disable_if_missing=False)
else:
    if "gortex" in mcp: mcp["gortex"]["enabled"] = False; changed.append("disabled mcp.gortex (gortex not found)")

# rea
rea = which("rea") or ("/usr/bin/rea" if os.path.exists("/usr/bin/rea") else None)
if rea:
    set_cmd("rea", [rea, "mcp"], disable_if_missing=False)
else:
    if "rea" in mcp: mcp["rea"]["enabled"] = False; changed.append("disabled mcp.rea (rea not found)")

# rea-android (requires node + script)
node = which("node") or which("nodejs")
rea_android_script = None
candidates = [
    os.path.expanduser("~/.local/share/revxadev/rea-android/scripts/rea.mjs"),
    "/root/.local/share/revxadev/rea-android/scripts/rea.mjs",
]
for c in candidates:
    if os.path.exists(c):
        rea_android_script = c
        break
if node and rea_android_script:
    env = mcp.get("rea-android", {}).get("environment", {}) if isinstance(mcp.get("rea-android"), dict) else {}
    set_cmd("rea-android", [node, rea_android_script], extra_env=env, disable_if_missing=False)
else:
    if "rea-android" in mcp:
        mcp["rea-android"]["enabled"] = False
        changed.append(f"disabled mcp.rea-android (node={bool(node)} script={bool(rea_android_script)})")

# rebrander - always point to installed skills path
py = which("python3") or which("python") or "python3"
rebrander_script = os.path.join(skills_dst, "rebrand", "scripts", "mcp-server.py")
if os.path.exists(rebrander_script):
    set_cmd("rebrander", [py, rebrander_script], disable_if_missing=False)
    if "rebrander" in mcp: mcp["rebrander"]["enabled"] = True
    changed.append(f"set mcp.rebrander -> {py} {rebrander_script}")
else:
    if "rebrander" in mcp:
        mcp["rebrander"]["enabled"] = False
        changed.append(f"disabled mcp.rebrander (script missing: {rebrander_script})")

with open(cfg_path, "w") as f:
    json.dump(cfg, f, indent=2)
    f.write("\n")

for c in changed:
    print(c)
PY
  local rc=$?
  if [ $rc -ne 0 ]; then
    warn "Config path fixup encountered an error (config still installed)."
  fi
}

post_checks() {
  log "Post-install checks"
  local ok=1
  if have opencode; then
    info "opencode: $(command -v opencode)"
    opencode --version 2>/dev/null || true
  else
    warn "opencode not found on PATH after install"
    ok=0
  fi

  [ -f "$OPENCODE_DIR/opencode.json" ] && info "config: $OPENCODE_DIR/opencode.json" || { warn "missing opencode.json"; ok=0; }
  [ -d "$AGENTS_DST" ] && info "agents: $(ls -1 "$AGENTS_DST"/*.md 2>/dev/null | wc -l) profiles" || { warn "missing agents dir"; ok=0; }
  [ -d "$SKILLS_DST" ] && info "skills: $(ls -1 "$SKILLS_DST" 2>/dev/null | wc -l) skills" || { warn "missing skills dir"; ok=0; }

  echo
  echo "External tool status (optional unless you use that MCP/skill):"
  echo "  gortex: $(command -v gortex 2>/dev/null || echo 'MISSING')"
  echo "  rea:    $(command -v rea 2>/dev/null || echo 'MISSING')"
  echo "  node:   $(command -v node 2>/dev/null || echo 'MISSING')"
  echo "  adb:    $(command -v adb 2>/dev/null || echo 'MISSING')"
  echo "  java:   $(command -v java 2>/dev/null || echo 'MISSING')"

  return $ok
}

main() {
  log "opencode full setup installer"
  info "Source: $SCRIPT_DIR"
  info "Target: $OPENCODE_DIR"
  info "OS: $(uname -srm 2>/dev/null || echo unknown)"

  install_system_deps
  install_opencode
  install_configs
  install_agents
  install_skills
  install_python_deps
  install_node_deps
  fix_paths_in_config

  if post_checks; then
    log "Done (core setup installed)"
    echo "Restart opencode to pick up new config/agents/skills."
    exit 0
  else
    warn "Core setup incomplete. Read errors above, install missing required tools, then rerun."
    warn "For agent-assisted install, see AGENTS.md in this repo."
    # exit 0 still? user asked "install always succeeds..." but we should be honest; 
    # exit 0 when core files are present is better than failing hard on optional deps.
    if [ -f "$OPENCODE_DIR/opencode.json" ] && [ -d "$AGENTS_DST" ] && [ -d "$SKILLS_DST" ]; then
      log "Done (config/agents/skills installed; some commands may still be missing)"
      exit 0
    fi
    exit 1
  fi
}

main "$@"
