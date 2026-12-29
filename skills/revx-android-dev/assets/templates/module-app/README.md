# RevX module settings app

A minimal module companion app:

- one toggle stored in the module's own `SharedPreferences`,
- pushed to the hooked process through libxposed `RemotePreferences`,
- framework status shown on screen.

## Build

```bash
./gradlew :app:assembleDebug
```

## Install

```bash
adb install -r app/build/outputs/apk/debug/app-debug.apk
```

The module APK and this settings app can be the same package or two packages.
If they are separate, point the hook module at the settings app's package and
use the same preferences group (`settings`).

## Wire into the hook module

The hook side reads:

```kotlin
val prefs = getRemotePreferences("settings")
if (prefs.getBoolean("enabled", true)) { /* hook body */ }
```

The settings side writes through [RemoteBridge.kt](app/src/main/kotlin/dev/revx/template/moduleapp/RemoteBridge.kt).

## Notes

- `XposedServiceHelper.registerListener` should be called once per process.
- The provider is Direct Boot aware: do not touch credential-protected storage
  before user unlock.
- On NPatch Local mode the remote store lives in the Manager; in Integrated
  mode it is host-local.
- Read preferences at use time in the hooked process, not once at boot.

## CI

- `.github/workflows/android.yml` builds and tests the debug APK on every push.
- `.github/workflows/android-release.yml` builds a signed release on `v*` tags.
  Set the repository secrets `REVX_KEYSTORE_BASE64`, `REVX_KEYSTORE_PASSWORD`,
  `REVX_KEY_ALIAS` and `REVX_KEY_PASSWORD` first.
