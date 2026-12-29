# opencode-full-setup

Complete, portable snapshot of my OpenCode setup: agent profiles, skills, config, and an installer.

## What's included

### Agent profiles (`agents/`)
Selectable OpenCode agent profiles:
- `abliterated.md` — primary uncensored engineer (fused plan+build)
- `desiigna.md` — design agent profile
- `rebrander.md` — rebranding/white-label profile
- `revxadev.md` — RevX Android reverse-engineering/dev profile
- `senior-engineer.md` — senior engineer profile
- `thinktank.md` — planning/research profile

### Config (`config/`)
- `opencode.json` — full OpenCode config (model, permissions, MCP servers, references)
- `cli.json` — CLI/TUI preferences

### Skills (`skills/`)
All skills from this setup, including:
- Gortex skills (`gortex-*`) for graph-grounded code navigation/review/refactor
- Desiigna skills (`desiigna*`) for design workflows
- RevX Android skills (`revx-*`) for APK recon, hooks, patching, Xposed, native/ART work
- `godfather` (relay/guard scripts)
- `rebrand` (rebranding toolkit + vendored replica UI fidelity engine)

## For OpenCode / coding agents (make install succeed)

If you are an AI coding agent installing this repo for a user, read and follow [`AGENTS.md`](./AGENTS.md). It contains explicit instructions to keep going through missing dependencies, fix machine-specific paths, disable broken optional MCPs safely, and verify success criteria.

## Install

```bash
git clone <YOUR_REPO_URL> opencode-full-setup
cd opencode-full-setup
./install/install-opencode-full.sh
```

Options:
- `--skip-system` — skip system package checks/installs
- `--skip-playwright` — skip Playwright Chromium install for replica UI capture/compare

The installer:
1. Backs up existing `~/.config/opencode` files (timestamped `.backup.*`)
2. Installs/upgrades `opencode` via pip
3. Copies `config/opencode.json` and `config/cli.json` to `~/.config/opencode/`
4. Installs agent profiles to `~/.config/opencode/agents/`
5. Installs skills to `~/.config/opencode/skills/`
6. Installs skill dependencies (Playwright for `rebrand/vendor/replica`)

## Dependencies

### Required (for basic OpenCode + this pack)
- Python 3 + pip
- Node.js + npm (for rea-android MCP and replica tooling)
- git

### MCP / tool dependencies referenced by config
These are external binaries/tools used by configured MCP servers or workflows. Install them and/or adjust paths in `config/opencode.json`:
- `gortex` MCP: `/root/.local/bin/gortex mcp`
- `rea` MCP: `/usr/bin/rea mcp`
- `rea-android` MCP: `/usr/local/bin/node /root/.local/share/revxadev/rea-android/scripts/rea.mjs` (and `JAVA_HOME`, `REA_JADX_MCP_JAR` as configured)
- `rebrander` MCP: `python3 <skills>/rebrand/scripts/mcp-server.py`

### RevX Android workflows (optional but needed for revx skills)
- adb (Android platform-tools)
- Java JDK 17+ (JDK 21 recommended for current setup)
- Android SDK build-tools (`aapt2`, `apksigner`, `zipalign`)
- apktool/jadx/frida as needed (see `skills/revx-android-dev/scripts/revx-doctor.sh`)

### Rebrand UI fidelity (optional)
- `skills/rebrand/vendor/replica/scripts`: `npm install && npx playwright install chromium`

## Notes
- This repo intentionally excludes sovereign-agent framework content.
- `config/opencode.json` contains machine-specific absolute paths from the original environment. The installer auto-fixes known paths and disables optional MCPs whose binaries/scripts are missing; review `~/.config/opencode/opencode.json` after install.
- The installer is best-effort and idempotent: rerun it after installing missing tools.
- After install, restart OpenCode / reload config.
