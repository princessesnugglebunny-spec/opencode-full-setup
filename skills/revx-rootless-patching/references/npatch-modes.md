# NPatch modes reference

NPatch is a rootless Xposed framework in the LSPatch lineage, powered by a
Vector core. It patches a loader and native core into the target APK.

## Local vs integrated

| Item | Local (`--manager`) | Integrated (`--embed <module.apk>`) |
|---|---|---|
| Manager required | Yes for configuration and sync; cached runtime fallback exists | No |
| Module source | NPatch Manager on device | `assets/npatch/modules/<pkg>.apk` inside the APK |
| Dynamic module switching | Yes, via Manager | No, re-patch needed |
| Standalone distribution | Not recommended | Yes |
| Patched APK size | Smaller | Larger |
| Max signature bypass | Seccomp (4) | High (2) |
| CLI | `--manager` | `-m` / `--embed`, repeatable |

They are mutually exclusive on the CLI. On one device you can have app A in
local mode and app B in integrated mode; the Manager only tracks local apps.

## Local mode runtime lookup

1. Bind to the NPatch Manager service (`top.nkbe.npatch`).
2. If the Binder is unavailable, query the Manager `ConfigProvider`.
3. If both are unavailable, reuse the target app's last successfully
   synchronized module cache.

The Manager does not need to be foreground, but it must be installed and
reachable to add/remove modules or sync configuration. A very old Manager may
not understand a new patch.

## Integrated mode

- Module APKs are bundled at patch time.
- The loader reads modules from assets; no Manager list or scope query.
- Remote data is stored per target app, so the same module embedded in two apps
  has isolated preferences, files and native cache.
- The manifest gains legacy Xposed metadata (`xposedmodule`,
  `xposeddescription`, `xposedminversion`).
- Modules cannot be individually disabled at runtime.
- Signature bypass is capped at High (2).

## What the patched APK contains

Observed from a real NPatch 1.1.0 patch of a 6.1 MB APK (`--manager --sigbypasslv 1`):

```text
assets/npatch.key
assets/npatch/config.json
assets/npatch/loader.bin
assets/npatch/metaloader.dex
assets/npatch/libnpatch.so
assets/npatch/libshadowhook_nothing.so
assets/npatch/origin.apk
```

The manifest kept the host `appComponentFactory`
(`androidx.core.app.CoreComponentFactory`) and the bootstrap shim was injected as
`classes2.dex`; the patcher log reported "Entry-hook: kept host
appComponentFactory ... shim injected as classes2.dex". Older documentation says
the factory attribute is replaced. Treat the exact mechanism as version-specific:
inspect the output APK instead of assuming.

The output is re-signed with the selected keystore (the built-in NPatch key in
the observed run) using V2 + V3.

Integrated mode adds `assets/npatch/modules/<package>.apk` per module.

## Signature bypass

| Level | Name | Notes |
|---|---|---|
| 0 | None | original signature checks will fail |
| 1 | Basic | default; embeds origin APK |
| 2 | High | max for integrated mode |
| 3 | Extreme | local mode only |
| 4 | Seccomp | local mode only |

The CLI in this checkout validates `0..4`; some docs mention `0..5`. Trust the
jar's `--help` for the exact build and prefer the lowest level that works.
Bypass is not a guarantee: Play Integrity, hardware attestation and server-side
checks can still fail.

## Other options

| Flag | Effect |
|---|---|
| `--useMicroG` | redirect GMS to MicroG, adds fake-signature metadata and permission |
| `--injectdex` | inject loader DEX into the main DEX sequence for isolated/sub-processes |
| `--provider` | inject an MT Manager file picker provider for data-dir access without root |
| `--debuggable` | mark the patched app debuggable |
| `-r`, `--allowdown` | output versionCode 1 so a downgrade install is allowed |
| `--hidelibs` | sanitize ART and sensitive library visibility |
| `--cleartext` | allow plain HTTP |
| `--extract-libs` | force `extractNativeLibs=true` |
| `--add-permission` | add a manifest permission, repeatable |
| `-k` | custom keystore (path, password, alias, alias password) |
| `-npa` / `-fpa` | built-in NPatch / FPA keystore |
| `--override-target-sdk` + `--target-sdk` | override target SDK |
| `-v` | verbose |

## Manager vs jar

| | jar | Manager |
|---|---|---|
| Runs on | PC / Java | device |
| Batch/automation | strong | weaker |
| Scope management | manual | graphical |
| Install/uninstall | manual adb | integrated; Shizuku improves it |
| Patch engine | same `top.nkbe.npatch.patch.NPatch` logic | same |

Shizuku is optional. It enables listing restricted packages, installing,
uninstalling, force-stopping and dexopt from the Manager. Patching and running
modules work without it.

## Remote API

- **Local mode:** one Remote Store in the Manager. The `top.nkbe.npatch.remote`
  provider validates caller UID, module package and scope. The module app gets a
  writable `IXposedService`; scoped targets get a read-only injected Binder.
- **Integrated mode:** host-local store, no Manager endpoint.
- Legacy `XSharedPreferences` is not silently redirected to the modern remote
  store; legacy modules must adopt NPatch Remote Client explicitly.

## Decision guide

- Personal device, changing modules: **local**.
- Distribute to others, fixed modules: **integrated**.
- Strong signature verification needing Extreme/Seccomp: **local only**.
- No Manager on the device: **integrated**.
- Frequent module updates: **local** (integrated requires re-patching).
