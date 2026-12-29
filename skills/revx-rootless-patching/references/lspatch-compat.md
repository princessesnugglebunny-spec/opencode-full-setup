# LSPatch compatibility reference

## What LSPatch is

LSPatch is the rootless Xposed project in the LSPosed family. It patches a
loader into a target APK and runs modules without root. NPatch is a
Vector-powered fork in that lineage, and its Manager can detect LSPatch-patched
apps.

## What is verified here

- NPatch is described as "Neo LSPatch Framework" and is a fork in the LSPatch
  line (NPatch README).
- NPatch Manager recognizes LSPatch patched apps by `assets/lspatch/config.json`,
  `assets/lspatch/loader.bin` or `assets/lspatch/origin.apk`, and also checks
  manifest metadata and the app component factory (NPatch source).
- NPatch's module loader supports both legacy and modern entrypoints; original
  LSPatch's modern support is **Unknown** in this research and must be tested
  against the exact build.

## Compatibility baseline

For a module that must run on LSPatch:

- Ship the **legacy** entrypoint (`assets/xposed_init`, `IXposedHookLoadPackage`).
- Keep `xposedminversion` at the API the LSPatch build implements (commonly 82
  or 93).
- Use `XSharedPreferences` or the LSPatch manager's settings mechanism for
  configuration.
- Avoid libxposed classes in the legacy entry path; if the module shares a core,
  isolate the modern API behind an adapter that is never loaded on LSPatch.

Do not claim modern API support on LSPatch without a device test that shows the
module loading and a hook firing.

## Identifying the patcher

| Marker | Patcher |
|---|---|
| `assets/lspatch/config.json` | LSPatch |
| `assets/lspatch/loader.bin` | LSPatch |
| `assets/lspatch/origin.apk` | LSPatch (embedded original) |
| `assets/npatch/loader.bin` | NPatch |
| `assets/npatch/origin.apk` | NPatch (signature bypass) |
| `assets/npatch/modules/` | NPatch integrated mode |
| `top.nkbe.npatch` classes / provider | NPatch |
| `org.lsposed.lspatch` classes / factory | LSPatch |

The Manager of one project does not manage apps patched by the other.

## Don't mix managers

- Install the module APK normally, then add it to the manager that owns the
  patched app.
- Do not point LSPatch Manager at an NPatch-patched app or vice versa.
- Do not stack patchers on an already patched APK. Extract the clean original
  first.

## Migration path

1. If the patched APK embeds the original (`assets/<patcher>/origin.apk`),
   extract it.
2. Verify it is the clean original: package name, version, signer.
3. Back up the patched app's data if the operator needs it.
4. Uninstall the patched app (this may delete its data).
5. Re-patch the clean original with the chosen patcher.
6. Install, scope the module, verify.

If no original is embedded (signature bypass level 0), ask the operator for the
original APK. Do not patch the outer APK.

## Test matrix

For a module claiming both:

| Framework | Entry expected | Must prove |
|---|---|---|
| LSPatch (exact build) | legacy | module loads, hook fires, settings readable |
| NPatch local | modern (if `target >= 101`) or legacy | same |
| NPatch integrated | same | same, without Manager |
| LSPosed/Vector (root) | modern or legacy | same |

Record the framework version and the Android version for each row. A pass on
one framework says nothing about another.

## Practical recommendation

Treat LSPatch as a legacy target until proven otherwise. Build two flavors from
one shared core:

- `legacy` for LSPatch and classic Xposed.
- `modern` for NPatch/Vector/LSPosed, with hot reload.

A dual-entry APK is useful for testing but is not a compatibility guarantee:
NPatch routes it to modern, LSPatch ignores `module.prop` and uses
`assets/xposed_init`, and hot reload depends on which pipeline is loaded.
