---
name: revx-rootless-patching
description: Patch Android apps with NPatch or LSPatch and deploy Xposed modules without root. Use when embedding a loader into an APK, choosing local (--manager) vs integrated (--embed) mode, signing a patched APK, handling signature bypass, troubleshooting a patched app that will not launch or hook, or checking which module format a framework will load.
---

# Rootless patching (NPatch / LSPatch)

Rootless patching injects an Xposed loader and a hooking core into the target
APK. The app carries its own runtime; no system modification or root is needed.
NPatch is a Vector-powered fork in the LSPatch lineage.

## Before touching anything

1. Confirm the device and package:
   ```bash
   adb devices
   adb shell pm path <pkg>
   adb shell dumpsys package <pkg> | grep -E 'versionName|versionCode|codePath'
   ```
2. Back up the APK and, when the operator agrees, the app data:
   ```bash
   adb pull "$(adb shell pm path <pkg> | sed 's/package://' | head -1)" backup/
   ```
3. Use only user apps. NPatch and LSPatch do not patch system apps or
   system_server.
4. Keep a rollback: the original APK, its data, and the manager's uninstall path.

## Choose the mode

| Mode | Flag | Modules and scope | Best for |
|---|---|---|---|
| Local | `--manager` | Managed by NPatch/LSPatch Manager; can change without re-patching | development, many modules |
| Integrated | `--embed` | Modules embedded in the APK; standalone | a fixed build for one device or sharing |

They are mutually exclusive. Local mode needs the manager for module changes.
Integrated mode cannot reconfigure at runtime.

## NPatch CLI

```bash
java -jar jar-v<ver>-<code>-release.jar [options] target.apk
```

| Flag | Meaning |
|---|---|
| `--manager` | local mode |
| `-m`, `--embed <modules...>` | integrated mode, module APKs |
| `-l`, `--sigbypasslv <0-4>` | signature bypass: 0 none, 1 basic (default), 2 high, 3 extreme, 4 seccomp |
| `--provider` | inject a provider for manager data files |
| `--installerSource <pkg>` | original installer source |
| `--useMicroG` | redirect GMS to MicroG |
| `--hidelibs` | sanitize ART and sensitive library visibility |
| `--cleartext` | force `usesCleartextTraffic=true` |
| `--name <label>` | override launcher label |
| `--extract-libs` | force `extractNativeLibs=true` |
| `--add-permission <perm>` | add a permission, repeatable |
| `-k`, `--keystore <path> <pass> <alias> <aliasPass>` | custom keystore |
| `-npa`, `--npatch-keystore` | built-in NPatch keystore |
| `-fpa`, `--fpa-keystore` | built-in FPA keystore |
| `--injectdex` | inject loader DEX into the main DEX sequence for sub-process loading |
| `-r`, `--allowdown` | allow downgrade by overriding versionCode |
| `--versioncode <n>` | versionCode used with `--allowdown` |
| `--override-target-sdk`, `--target-sdk <n>` | override target SDK |
| `-v`, `--verbose` | verbose output |

Output: `<original-name>-<NPatch versionCode>-npatched.apk`.

The patch tool embeds `libnpatch.so` for `arm64-v8a` and `x86_64`. A 32-bit-only
device is not supported. Android 9+ is required.

## What the patcher changes

1. Opens the APK with `apkzlib`.
2. Rewrites `AndroidManifest.xml`, replacing `appComponentFactory` with
   `top.nkbe.npatch.metaloader.LSPAppComponentFactoryStub`.
3. Injects `assets/npatch/metaloader.dex`.
4. Embeds the loader DEX and `libnpatch.so`.
5. At signature bypass ≥ basic, embeds the original APK as
   `assets/npatch/origin.apk` so the original signature can be read at runtime.
6. Re-signs with the selected keystore.

At runtime the stub bootstraps the Xposed environment, then delegates to the
original factory. A bootstrap failure is recorded in
`cache/npatch/bootstrap_state.json` and the app is allowed to continue.

## Module formats

NPatch uses one Vector runtime for both generations:

| Module declares | Loaded as |
|---|---|
| `META-INF/xposed/java_init.list` + `module.prop` with `min <= 102`, `target >= 101` | modern (101/102) |
| `assets/xposed_init` + `min <= 94` and no modern routing | legacy |
| both entrypoints, `min <= 102`, `target >= 101` | modern on NPatch (legacy entrypoint ignored) |
| neither, or versions out of range | unsupported |

Legacy modules also get `XSharedPreferences`. Modern modules use libxposed
remote preferences. API 102 modules with one Java entry and no native entry can
opt into hot reload.

Run `scripts/compat-check.py <module.apk>` to see the classification before
installing.

## Install and verify

```bash
adb install -r target-<code>-npatched.apk
adb shell am force-stop <pkg>
adb logcat -c
adb shell am start -n <pkg>/<activity>
adb logcat -v time | grep -iE 'NPatch|Xposed|Vector|AndroidRuntime|<pkg>'
```

Then:

- Open the patched app and exercise the modified path.
- Check the module's own log (NPatch manager log page or logcat tag).
- Check `cache/npatch/bootstrap_state.json` via root/run-as if the app starts
  but hooks do not.
- Verify the hook by its observable effect, not by "the module is enabled".

## Troubleshooting

| Symptom | Likely cause | Action |
|---|---|---|
| `INSTALL_FAILED_UPDATE_INCOMPATIBLE` | different signer than installed app | uninstall the old copy after backing up data, or use the same keystore |
| `INSTALL_FAILED_VERSION_DOWNGRADE` | lower versionCode | `--allowdown` |
| app installs but crashes at launch | manifest/bootstrap or ABI | `--hidelibs`, check `arm64-v8a`, read logcat |
| app launches, no hooks | module unsupported, scope missing, process filter | `compat-check.py`, manager scope, log |
| signature/integrity check fails | app verifies its signer | raise `--sigbypasslv`, try `--hidelibs`, accept that some apps cannot be patched |
| GMS login fails | signature/GMS checks | `--useMicroG` only if the operator wants it |
| split APK | patcher expects a single APK | merge splits or use the base + required splits carefully |
| hardened/packed app | dex encryption or packer | usually not patchable; stop and report |
| boot loop or system instability | system app or system_server was patched | restore from backup; never patch system apps |

Banking apps, strong Play Integrity checks and some games are not good
candidates. Say so early.

## LSPatch compatibility

NPatch is a Vector-powered fork in the LSPatch lineage, and its manager can
recognize LSPatch-patched apps (`assets/lspatch/config.json`,
`assets/lspatch/loader.bin`, `assets/lspatch/origin.apk`). For original LSPatch:

- Treat the **legacy** module entrypoint as the safe baseline.
- Modern libxposed support depends on the exact LSPatch build; verify it on
  that build before promising it.
- LSPatch local/embedded modes have their own manager; do not mix managers on
  the same patched app.
- A module patched by NPatch is not automatically managed by LSPatch, and vice
  versa.

If the operator needs both, build separate flavors and test each on its own
manager.

## Deliverable checklist

- [ ] Target package, version and signer recorded.
- [ ] Backup path recorded.
- [ ] Mode chosen and justified.
- [ ] Module format checked with `compat-check.py`.
- [ ] Exact patch command recorded.
- [ ] Patched APK installed and launched.
- [ ] Hook verified by observable effect + log excerpt.
- [ ] Rollback command recorded.
- [ ] Limitations stated (ABI, Android version, integrity checks).

See `references/npatch-modes.md` and `references/lspatch-compat.md`, and run
`scripts/compat-check.py` / `scripts/patch-apk.sh` from this skill.
