# RevX dual-entry template

One shared core, two thin adapters:

- `ModernEntry : XposedModule` for libxposed 101/102.
- `LegacyEntry : IXposedHookLoadPackage` for XposedBridge.

Metadata ships both entrypoints:

```text
META-INF/xposed/java_init.list   dev.revx.template.dual.ModernEntry
META-INF/xposed/module.prop      minApiVersion=93 targetApiVersion=102
assets/xposed_init              dev.revx.template.dual.LegacyEntry
```

## Routing

| Framework | Loaded entry | Why |
|---|---|---|
| NPatch / Vector / LSPosed | modern | `targetApiVersion >= 101` and a modern entry exists |
| LSPatch (original) | legacy | reads `assets/xposed_init` |
| Classic Xposed | legacy | legacy only |

Hot reload depends on the loaded pipeline: one modern Java entry and no native
entry is hot-reloadable on a modern framework. A legacy-only framework has no
hot reload.

## Why two flavors are still recommended

A dual APK is great for testing, but it carries both APIs and both metadata
paths. For distribution, build:

- `modern` - one entry, hot reload, NPatch/Vector/LSPosed.
- `legacy` - `assets/xposed_init`, LSPatch/classic.

Share the core (`HookPlan`, target resolution, policy) and keep only the
adapters separate.

## Build

```bash
./gradlew :app:assembleDebug
```

## Verify

```bash
adb install -r app/build/outputs/apk/debug/app-debug.apk
# scope com.example.target in the manager
adb shell am force-stop com.example.target
adb logcat -c && adb shell am start -n com.example.target/.MainActivity
adb logcat -v time | grep -E 'RevXDual|Xposed|LSPosed|Vector|NPatch|AndroidRuntime'
```

Expected on NPatch/Vector: `RevXDual modern before` / `modern after`.
Expected on LSPatch: `RevXDual legacy before` / `legacy after`.

Run the compatibility classifier against the built APK:

```bash
python3 ../../../revx-rootless-patching/scripts/compat-check.py app/build/outputs/apk/debug/app-debug.apk
```

## CI

- `.github/workflows/android.yml` builds and tests the debug APK on every push.
- `.github/workflows/android-release.yml` builds a signed release on `v*` tags.
  Set the repository secrets `REVX_KEYSTORE_BASE64`, `REVX_KEYSTORE_PASSWORD`,
  `REVX_KEY_ALIAS` and `REVX_KEY_PASSWORD` first.
