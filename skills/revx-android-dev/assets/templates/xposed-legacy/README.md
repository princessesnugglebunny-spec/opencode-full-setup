# RevX legacy Xposed template (XposedBridge 82)

A minimal legacy module for LSPatch, classic Xposed and the legacy pipeline of
LSPosed/Vector/NPatch.

## Build

```bash
./gradlew :app:assembleDebug
```

The legacy API comes from `https://api.xposed.info/`; keep that repository
declared.

## Install and verify

```bash
adb install -r app/build/outputs/apk/debug/app-debug.apk
# enable in the manager, scope com.example.target
adb shell am force-stop com.example.target
adb logcat -c && adb shell am start -n com.example.target/.MainActivity
adb logcat -v time | grep -E 'RevXLegacy|Xposed|LSPosed|NPatch|AndroidRuntime'
```

Expected: `onCreate before` and `onCreate after`.

## Customize

1. Replace `TARGET` and `TARGET_ACTIVITY`.
2. Keep `hookAllMethods` when the signature may drift.
3. Wrap every hook; log failures with `XposedBridge.log`.
4. Keep `assets/xposed_init` in sync with the entry class.
5. Keep the entry class out of R8 with the bundled ProGuard rule.

## CI

- `.github/workflows/android.yml` builds and tests the debug APK on every push.
- `.github/workflows/android-release.yml` builds a signed release on `v*` tags.
  Set the repository secrets `REVX_KEYSTORE_BASE64`, `REVX_KEYSTORE_PASSWORD`,
  `REVX_KEY_ALIAS` and `REVX_KEY_PASSWORD` first.
