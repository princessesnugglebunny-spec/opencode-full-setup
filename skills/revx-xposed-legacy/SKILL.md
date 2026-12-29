---
name: revx-xposed-legacy
description: Write and debug legacy XposedBridge modules (API 82/93) for LSPatch, classic Xposed, and the legacy pipeline of Vector/LSPosed/NPatch. Use when a module uses assets/xposed_init, IXposedHookLoadPackage, XC_MethodHook, XposedHelpers, XSharedPreferences or resource hooks, or when modern API compatibility is not available on the target.
---

# Legacy XposedBridge modules

The legacy API is still the compatibility floor for LSPatch and classic Xposed.
It is less type-safe than libxposed, but it is small, stable and widely loaded.

## Dependency

The artifact is hosted on the Xposed repository, not Maven Central:

```kotlin
repositories {
    maven("https://api.xposed.info/") { content { includeGroup("de.robv.android.xposed") } }
}
dependencies {
    compileOnly("de.robv.android.xposed:api:82")
}
```

Never bundle the API jar into the module APK.

## Manifest metadata

```xml
<application android:label="@string/app_name" android:description="@string/module_description">
    <meta-data android:name="xposedmodule" android:value="true" />
    <meta-data android:name="xposeddescription" android:value="What this module does" />
    <meta-data android:name="xposedminversion" android:value="82" />
    <meta-data android:name="xposedscope" android:resource="@array/xposed_scope" />
</application>
```

`assets/xposed_init` lists one fully qualified entry class per line:

```text
com.example.module.LegacyEntry
```

## Entry points

Implement one or more marker interfaces:

| Interface | Callback | Use |
|---|---|---|
| `IXposedHookLoadPackage` | `handleLoadPackage(XC_LoadPackage.LoadPackageParam)` | most app hooks |
| `IXposedHookZygoteInit` | `initZygote(StartupParam)` | system-wide, early boot |
| `IXposedHookInitPackageResources` | `handleInitPackageResources(...)` | resource replacement |
| `IXposedHookCmdInit` | `initCmd(...)` | rare, command-line processes |

```kotlin
class LegacyEntry : IXposedHookLoadPackage {
    override fun handleLoadPackage(lpparam: XC_LoadPackage.LoadPackageParam) {
        if (lpparam.packageName != TARGET || lpparam.processName != TARGET) return
        runCatching {
            val clazz = XposedHelpers.findClass("com.example.Foo", lpparam.classLoader)
            XposedBridge.hookAllMethods(clazz, "bar", object : XC_MethodHook() {
                override fun beforeHookedMethod(param: MethodHookParam) {
                    // inspect or change param.args
                }
                override fun afterHookedMethod(param: MethodHookParam) {
                    // inspect or change param.result
                }
            })
        }.onFailure { XposedBridge.log("RevX: hook failed: $it") }
    }
}
```

`XC_MethodReplacement` overrides `replaceHookedMethod` to replace the method
entirely:

```kotlin
XposedBridge.hookAllMethods(clazz, "isPro", object : XC_MethodReplacement() {
    override fun replaceHookedMethod(param: MethodHookParam): Any = true
})
```

## Hook semantics

- Multiple callbacks per method form a stack. Higher priority runs first
  inbound and last outbound; the original method has the lowest priority.
- `beforeHookedMethod`: change `param.args`, set `param.result` to skip the
  original.
- `afterHookedMethod`: read or change `param.result`, inspect `param.throwable`.
- `param.thisObject` is the receiver; it is often best treated as a framework
  superclass or accessed reflectively.
- Always wrap hooks. An exception in a legacy hook can crash the target.

## XposedHelpers

Common helpers:

| Helper | Use |
|---|---|
| `findClass(name, classLoader)` | resolve a target class |
| `findMethodExact` / `findMethodBestMatch` | overload-aware lookup |
| `findAndHookMethod` | resolve + hook in one call |
| `hookAllMethods` / `hookAllConstructors` | all overloads |
| `getObjectField` / `setObjectField` | private fields |
| `getStaticObjectField` / `setStaticObjectField` | static fields |
| `callMethod` / `callStaticMethod` | invoke without access checks |
| `newInstance` | construct without access checks |
| `findField`, `getIntField`, `setBooleanField` | primitives |

Prefer `hookAllMethods` when the parameter list has changed across Android
versions, then filter inside the callback.

## XSharedPreferences

Legacy module settings bridge:

```kotlin
val prefs = XSharedPreferences("com.example.module", "settings")
prefs.makeWorldReadable() // deprecated; avoid on modern Android
val enabled = prefs.getBoolean("enabled", true)
```

On modern Android, `makeWorldReadable` is unreliable. LSPatch/NPatch and
LSPosed expose alternatives; read the framework docs for the exact mode. On
modern frameworks, prefer libxposed `RemotePreferences` behind an adapter.

## Resource hooks

```kotlin
class ResEntry : IXposedHookInitPackageResources {
    override fun handleInitPackageResources(resparam: XC_InitPackageResources.InitPackageResourcesParam) {
        if (resparam.packageName != TARGET) return
        resparam.res.setReplacement(TARGET, "string", "app_name", "Patched")
    }
}
```

Resource replacement is fragile across app updates and resource shrinking.
Prefer hooking the method that consumes the resource.

## ProGuard

```proguard
-keep class com.example.module.LegacyEntry { public <init>(); }
-keepattributes *Annotation*
-adaptresourcefilecontents assets/xposed_init
```

Keep every class named in `assets/xposed_init`.

## Compatibility notes

- **LSPatch**: legacy is the safe baseline. It reads `assets/xposed_init` and
  supports `XSharedPreferences`-style settings. Modern API support depends on
  the build.
- **NPatch**: legacy modules load when `minApiVersion <= 94`, `targetApiVersion < 101`
  (or no `module.prop`) and a legacy entrypoint exists. A `targetApiVersion >= 101`
  without a modern entry is rejected because the framework routes to modern.
- **Vector/LSPosed (root)**: legacy modules run through the compatibility
  layer.
- **Classic Xposed**: legacy only.

A dual module can ship both entrypoints, but routing depends on the framework:
NPatch/Vector select the modern pipeline when `targetApiVersion >= 101` and
ignore the legacy entry, while LSPatch reads `assets/xposed_init`. Prefer
separate `legacy` and `modern` flavors for distribution.

## Debug loop

```bash
adb logcat -c
adb shell am force-stop <target>
adb shell am start -n <target>/<activity>
adb logcat -v time | grep -iE 'Xposed|LSPosed|Vector|NPatch|AndroidRuntime'
```

Log the classloader, the resolved method and the arguments on the first run of
a new hook. Remove the noise once it works.

## Deliverable checklist

- [ ] `assets/xposed_init` matches the entry class.
- [ ] Manifest metadata present and accurate.
- [ ] Package and process filtered.
- [ ] Every hook wrapped with `runCatching` and logged.
- [ ] Settings adapter works on the target framework.
- [ ] ProGuard keeps the entry class.
- [ ] APK inspected for `assets/xposed_init`.
- [ ] Verified on LSPatch or the legacy pipeline of the target framework.

See `references/xposedbridge.md` for the API surface and module anatomy.
