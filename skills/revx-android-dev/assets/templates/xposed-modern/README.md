# RevX modern Xposed template (libxposed 102)

A minimal modern module: one entry class, `module.prop`, `java_init.list`,
`scope.list`, guarded hook, remote-preferences toggle.

## Requirements

- JDK 17+
- Android SDK with the platform used by `compileSdk` (37 for libxposed 102)

## Build

```bash
./gradlew :app:assembleDebug
```

The APK is `app/build/outputs/apk/debug/app-debug.apk`.

## Install and verify

```bash
adb install -r app/build/outputs/apk/debug/app-debug.apk
# enable the module in LSPosed/Vector or NPatch, scope com.example.target
adb shell am force-stop com.example.target
adb logcat -c && adb shell am start -n com.example.target/.MainActivity
adb logcat -v time | grep -E 'RevXModern|Xposed|LSPosed|Vector|AndroidRuntime'
```

Expected: `onCreate before` and `onCreate after` in the log.

## Uninstall / disable

Disable the module in the manager and force-stop the target. Uninstall with
`adb uninstall dev.revx.template.modern`.

## Customize

1. Replace `TARGET_PACKAGE`, `TARGET_ACTIVITY` and the hooked method.
2. Keep the `runCatching` around installation and every callback.
3. Add settings through a module app using `io.github.libxposed:service`.
4. Keep `META-INF/xposed/*` in `packaging.resources.merges`.

## CI

- `.github/workflows/android.yml` builds and tests the debug APK on every push.
- `.github/workflows/android-release.yml` builds a signed release on `v*` tags.
  Set the repository secrets `REVX_KEYSTORE_BASE64`, `REVX_KEYSTORE_PASSWORD`,
  `REVX_KEY_ALIAS` and `REVX_KEY_PASSWORD` first.
