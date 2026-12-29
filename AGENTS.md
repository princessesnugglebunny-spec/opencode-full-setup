# Agent install instructions (for OpenCode / coding agents)

If a user asks to install this repo, your goal is: **working OpenCode setup** (config + agents + skills loaded) even when dependencies are missing. Do not stop at the first error. Fix issues and continue.

## Success criteria (must be true)
- `~/.config/opencode/opencode.json` exists and is valid JSON.
- `~/.config/opencode/cli.json` exists.
- `~/.config/opencode/agents/` contains the agent `.md` profiles from `agents/`.
- `~/.config/opencode/skills/` contains the skill folders from `skills/`.
- `opencode` command is installed (or the user has a clear, working way to run it).

## Install procedure (do this in order)

1. **Run the installer first.**
   ```bash
   ./install/install-opencode-full.sh
   ```
   If it fails due to permissions, rerun appropriately (use `sudo` only for system package installs, not for copying into `$HOME`).

2. **If system packages are missing, install them.** Detect package manager and install:
   - Required: `git python3 python3-pip nodejs npm`
   - Useful: `curl unzip jq ripgrep`
   - RevX optional: `adb` (platform-tools), `java`/JDK 17+ (prefer 21), Android SDK build-tools (`aapt2 apksigner zipalign`)
   Examples:
   - Debian/Ubuntu/Kali: `sudo apt-get update && sudo apt-get install -y git python3 python3-pip python3-venv nodejs npm`
   - Termux/proot: `pkg install -y git python nodejs`
   - Fedora: `sudo dnf install -y git python3 python3-pip nodejs npm`
   - Arch: `sudo pacman -Sy --noconfirm git python python-pip nodejs npm`
   - Alpine: `sudo apk add --no-cache git python3 py3-pip nodejs npm`
   - macOS: `brew install git python node`

3. **If pip/opencode install fails, try fallbacks in order.**
   - `python3 -m ensurepip --upgrade`
   - `python3 -m pip install --upgrade pip`
   - `python3 -m pip install --upgrade opencode`
   - If PEP 668 blocks system pip: `python3 -m pip install --user --upgrade opencode` and ensure `~/.local/bin` is on PATH.
   - As last resort use a venv and expose `opencode` on PATH.

4. **Fix absolute paths in `~/.config/opencode/opencode.json`.** The shipped config may contain machine-specific absolute paths (e.g. `/root/...`). Update them to real local paths:
   - `mcp.gortex.command[0]` -> actual `gortex` binary (`command -v gortex`)
   - `mcp.rea.command[0]` -> actual `rea` binary
   - `mcp.rea-android.command[0]` -> actual `node`
   - `mcp.rea-android.command[1]` -> actual `rea.mjs` path if present
   - `mcp.rebrander.command` -> `["python3", "<HOME>/.config/opencode/skills/rebrand/scripts/mcp-server.py"]`
   - If a binary/script does not exist, set that MCP entry `"enabled": false` (do not leave a broken required path). Tell the user what was disabled and how to enable later.

5. **Install skill-specific deps.**
   - `rebrand/vendor/replica/scripts`: run `npm install` and `npx playwright install chromium` (best effort). If Playwright browser install fails, still keep skills/config installed and report the exact retry command.
   - If a skill has `package.json`/`requirements.txt`/`pyproject.toml`, install its deps when safe.

6. **Handle common failures automatically.**
   - `EACCES` writing to system dirs: don’t use sudo for `$HOME`; fix ownership/permissions.
   - `node`/`npm` missing: install Node.js.
   - `pip` missing: bootstrap with ensurepip or OS package.
   - Playwright deps missing on Linux: `npx playwright install-deps chromium` (may need sudo), then retry browser install.
   - Missing `gortex`/`rea`: do not fail the whole setup; disable those MCP entries and report.

7. **Verify and report.** Run:
   ```bash
   ls ~/.config/opencode/opencode.json ~/.config/opencode/cli.json
   ls ~/.config/opencode/agents
   ls ~/.config/opencode/skills | wc -l
   command -v opencode && opencode --version || true
   ```
   Report: what installed, what was fixed, what optional deps remain missing, and exact commands to install optional deps.

## Rules
- Never claim success unless the success criteria are met.
- Never delete unrelated user files. Backups are OK.
- Prefer safe, idempotent actions; rerunning install must be safe.
- Do extra work to make install succeed (install deps, fix paths, retry with fallbacks).
- Keep changes scoped to OpenCode setup and required dependencies.
