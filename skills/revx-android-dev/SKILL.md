---
name: revx-android-dev
description: Scaffold and build Android apps and Xposed module projects. Use when creating a Gradle project, a module settings UI, a root or Shizuku shell, an accessibility service, an overlay, a tile, a crash-loop guard, or when adapting the bundled modern/legacy/dual Xposed templates.
---

# Android development for RevXADev

You are expected to be a strong Android engineer, not only a hook writer.
Module quality is app quality: manifest, resources, settings, threading,
permissions and lifecycle all matter.

## Project baseline

- Kotlin first, Java 17 source/target.
- `minSdk 26` for modern Xposed; target/compile SDK matching the installed
  Android SDK (`compileSdk 36+`, libxposed 102 AARs currently want 37).
- Gradle wrapper + version catalog (`gradle/libs.versions.toml`).
- One app module unless the project genuinely has more.
- `namespace` in `build.gradle.kts`, not `package` in the manifest.

```kotlin
android {
    namespace = "dev.example.module"
    compileSdk = 36
    defaultConfig {
        applicationId = "dev.example.module"
        minSdk = 26
        targetSdk = 36
        versionCode = 1
        versionName = "0.1.0"
    }
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
}
```

## Reusable project shapes

| Template | Location | Use |
|---|---|---|
| Modern Xposed | `assets/templates/xposed-modern/` | libxposed 102, one entry, hot reload |
| Legacy Xposed | `assets/templates/xposed-legacy/` | XposedBridge 82, LSPatch |
| Dual | `assets/templates/xposed-dual/` | one core, both entrypoints |
| Module app | `assets/templates/module-app/` | settings UI over remote preferences |
| Root / Shizuku shell | `assets/templates/root-shizuku-shell/` | privilege ladder, AIDL UserService, libsu |

Copy with `cp -r` into the operator's project directory, then rename the
package. Do not build inside the skills tree.

## Privilege ladder

Choose the least privilege that satisfies the feature:

| Level | Mechanism | Can do |
|---|---|---|
| 0 | normal app | UI, storage, accessibility, overlay, tiles |
| 1 | ADB shell / `adb pair` | install, pm, settings, logcat, screen |
| 2 | Shizuku | most shell APIs from an app without root |
| 3 | Root (Magisk/KernelSU/APatch) | everything, including system hooks |

Rules:

- Do not request root at launch. Ask when the action runs.
- Shizuku is optional: degrade gracefully and show what is unavailable.
- Validate package names and shell arguments before interpolation.
- Prefer a service/Binder over `Runtime.exec("su")` per command.
- Every system change needs a journal and a restore path.

## Root and Shizuku shell

```kotlin
interface Shell {
    suspend fun exec(command: String): ShellResult
}

data class ShellResult(val code: Int, val out: String, val err: String)
```

Implementations: `RootShell` (libsu or a persistent `su` process),
`ShizukuShell` (`Shizuku.newProcess` or a UserService), `AdbShell` (tests).
A `PrivilegeSelector` picks the best available and reports why.

Never log secrets; quote arguments (`Sh.quote`) before building a command.

## Settings that survive

- Store module settings in the module app's own `SharedPreferences`.
- Bridge to the hooked process with libxposed `RemotePreferences` (modern) or
  the framework's remote API (NPatch/LSPatch). Legacy XSharedPreferences is a
  fallback.
- Keep a schema version and migrate.
- For system settings changes, write a journal entry first, then apply, then
  mark success; `restoreAll()` on disable/uninstall.
- Expose a "reset to defaults" and a "safe mode" path.

## Overlays, tiles, accessibility

- Overlay: `Settings.canDrawOverlays()` + `TYPE_APPLICATION_OVERLAY`, foreground
  service with notification, cleanup on disable.
- Tile: `TileService` with an icon, state and click handler; no long work on the
  main thread.
- Accessibility: declare the service in the manifest with
  `BIND_ACCESSIBILITY_SERVICE`, handle events off the main thread, and gate on
  the user's explicit enable.
- Foreground app detection: usage stats or accessibility, with the matching
  permission; document the privacy impact.

## Crash-loop guard and safe mode

```kotlin
object CrashLoopGuard {
    fun recordAndCheck(prefs: SharedPreferences, now: Long): Boolean {
        val recent = prefs.getStringSet("crashes", emptySet())!!
            .map(String::toLong).filter { now - it < 10 * 60_000 }
        prefs.edit().putStringSet("crashes", (recent + now).map(Long::toString).toSet()).apply()
        return recent.size >= 3
    }
}
```

On trip: disable risky hooks, show a notification, keep the host app usable.
The module's own settings app can also expose a "safe mode" toggle.

## Threading

- Hooks run on the target's thread. Never block it.
- `proceed()` in the main thread is already the target's cost.
- Post UI work to the main looper; do I/O on a background dispatcher.
- Prefer `runCatching` plus a bounded retry over a blocking loop.

## Build, sign, install

```bash
./gradlew assembleDebug
adb install -r app/build/outputs/apk/debug/app-debug.apk

# release
./gradlew assembleRelease
zipalign -f 4 app-release-unsigned.apk app-aligned.apk
apksigner sign --ks "$KEYSTORE" --out app-release.apk app-aligned.apk
```

Keep the keystore out of the repository. Never print its password.

## CI (GitHub Actions)

Every bundled template ships `.github/workflows/android.yml`. On push, pull
request or manual dispatch it:

1. checks out the repo,
2. sets up JDK 21, Gradle and the Android SDK,
3. installs the SDK platform/build-tools named in `ANDROID_SDK_PLATFORM` and
   `ANDROID_BUILD_TOOLS`,
4. runs `testDebugUnitTest`,
5. builds `assembleDebug`,
6. uploads every debug APK as the `debug-apks` artifact.

Install the same workflow into an existing project:

```bash
scripts/add-ci.sh <project-dir>          # refuses to overwrite
scripts/add-ci.sh <project-dir> --force  # replace
```

Keep `ANDROID_COMPILE_SDK` in sync with the project's `compileSdk`, and
`ANDROID_SDK_PLATFORM` with the SDK repository package name (API 37 is
`android-37.0`), plus `ANDROID_BUILD_TOOLS` with `buildToolsVersion`.

### Signed release workflow

`android-release.yml` runs on `v*` tags (and manual dispatch):

1. decodes `REVX_KEYSTORE_BASE64` into `release.jks`,
2. builds `assembleRelease` with `REVX_KEYSTORE`, `REVX_KEYSTORE_PASSWORD`,
   `REVX_KEY_ALIAS` and `REVX_KEY_PASSWORD` in the environment,
3. verifies the APK with `apksigner`,
4. uploads the APK and publishes a GitHub Release for tag builds,
5. removes the keystore even on failure.

The templates' `app/build.gradle.kts` creates a `release` signing config only
when those four variables are present; local builds fall back to the debug key.
Repository secrets needed:

```text
REVX_KEYSTORE_BASE64      base64 -w0 release.jks
REVX_KEYSTORE_PASSWORD
REVX_KEY_ALIAS
REVX_KEY_PASSWORD
```

Install both workflows with `scripts/add-ci.sh <project-dir> --release`. Never
print or commit the keystore or its passwords.

## Verification

- Unit tests for pure logic (`./gradlew test`).
- Lint (`./gradlew lint`) and no new warnings.
- Install on an emulator for layout/permission checks when available.
- Install on the device only with the operator's approval.
- Report status as **built+unit-tested**, **emulator-verified**,
  **device-verified** or **unverified** - never blur them.

## Checklist

- [ ] Package/namespace/project name consistent.
- [ ] `minSdk` justified; `targetSdk` current.
- [ ] No permission requested "just in case".
- [ ] Root/Shizuku optional and explained.
- [ ] Settings bridged to the hooked process.
- [ ] Crash-loop guard and safe mode.
- [ ] Reversible system changes journaled.
- [ ] Builds; test/lint run; status reported honestly.

## Deterministic checks

```bash
scripts/revx-doctor.sh                 # host toolchain and device
scripts/validate-templates.py          # template structure, XML, entry classes
scripts/build-module.sh <project-dir>  # build and locate the APK
```

See the bundled templates for complete Gradle projects.
