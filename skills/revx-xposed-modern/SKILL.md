---
name: revx-xposed-modern
description: Write and debug modern Xposed modules against libxposed API 101/102 (Vector, LSPosed, NPatch). Use when authoring an XposedModule entry, hooking with the interceptor chain, using invokers, remote preferences or the Xposed service, declaring module.prop/java_init.list/scope.list, or when hot reload and exception modes matter.
---

# Modern Xposed modules (libxposed 101/102)

The modern API replaces the legacy `de.robv.android.xposed` surface with a
type-safe lifecycle and an OkHttp-style interceptor chain. It is what Vector,
LSPosed and NPatch load for modules that declare the modern entrypoint.

## Dependency

```kotlin
dependencies {
    compileOnly("io.github.libxposed:api:102.0.0")
    implementation("io.github.libxposed:service:102.0.0") // only if the module app needs remote prefs/files
}
```

`compileOnly` is deliberate: the framework supplies the API at runtime. Never
bundle it into the module APK.

## Module metadata

`src/main/resources/META-INF/xposed/module.prop`:

```properties
minApiVersion=101
targetApiVersion=102
staticScope=false
# exceptionMode=protective   # default; passthrough to let hooks throw
# autoHotReload=true         # API 102, one Java entry only
```

`src/main/resources/META-INF/xposed/java_init.list`:

```text
com.example.module.ModuleMain
```

`src/main/resources/META-INF/xposed/scope.list`:

```text
com.example.target
# system   <- only for system_server work on a rooted framework
```

The app label is the module name and `android:description` is the module
description. There is no `xposedmodule` meta-data in the modern format.

## Entry class

```kotlin
class ModuleMain : XposedModule() {
    override fun onModuleLoaded(param: ModuleLoadedParam) {
        log(Log.INFO, TAG, "loaded in ${param.processName}")
    }

    override fun onPackageReady(param: PackageReadyParam) {
        if (param.packageName != TARGET) return
        hookSomething(param.classLoader)
    }
}
```

Lifecycle callbacks:

| Callback | When | Use |
|---|---|---|
| `onModuleLoaded` | module loaded in a process | logging, early identity |
| `onPackageLoaded` | default classloader ready (API 29+) | manifest-level work |
| `onPackageReady` | app classloader created | most hooks |
| `onSystemServerStarting` | system_server start | rooted system hooks only |
| `onHotReloading` / `onHotReloaded` | API 102 hot reload | save/restore neutral state |

Filter by **package and process**. In a process that loads many packages, check
`param.isFirstPackage` if order matters. Call `detach()` when the process is not
a target.

## Hooking

```kotlin
val target = cl.loadClass("com.example.Foo")
val method = target.getDeclaredMethod("bar", String::class.java)
hook(method)
    .setPriority(PRIORITY_DEFAULT)
    .setExceptionMode(ExceptionMode.PROTECTIVE)
    .intercept { chain ->
        val arg = chain.args[0] as String
        if (arg == "skip") {
            return@intercept "blocked"      // short-circuit the chain
        }
        val result = chain.proceed()        // run the rest of the chain
        "$result:${arg.length}"
    }
```

Rules:

- `chain.args` is the live argument array; mutate before `proceed()`.
- Return without `proceed()` to replace the result.
- `chain.proceed()` may throw if the original throws; handle it.
- `ExceptionMode.DEFAULT` follows `module.prop` (which falls back to
  `PROTECTIVE`). `PROTECTIVE` protects the host when an interceptor throws;
  `PASSTHROUGH` lets it propagate for debugging. Choose deliberately.
- `setPriority` orders interceptors: higher runs earlier on the way in and
  later on the way out.
- Keep the returned `HookHandle` if you need to unhook or replace later.

## Invoker

To call the original (or a partial chain) bypassing access checks:

```kotlin
val invoker = getInvoker(method)
val original = invoker.setType(Invoker.Type.ORIGIN).invoke(instance, *args)
val partial = invoker.setType(Invoker.Type.Chain(30)).invoke(instance, *args)
```

`ORIGIN` skips all hooks; `Chain(maxPriority)` runs only hooks at or below that
priority. Constructors have a separate invoker with allocation/special-call
semantics.

## Remote preferences and service

In the module app:

```kotlin
XposedServiceHelper.registerListener(object : XposedServiceHelper.OnServiceListener {
    override fun onServiceBind(service: XposedService) {
        val prefs = service.getRemotePreferences("settings")
        prefs.getBoolean("enabled", true)
    }
})
```

In the hooked process, modern modules read the same data through the
framework-provided `getRemotePreferences("settings")`. NPatch's Remote API uses
the same `IXposedService` surface. Use `Context.createDeviceProtectedStorageContext()`
for anything needed before first unlock.

The service also exposes framework name/version, scope request/remove, running
targets and hot reload. Check `getFrameworkProperties()` before using an
optional feature.

## Hot reload

API 102 can hot-reload a module without restarting the target when:

- exactly one Java entry class is declared,
- there is no native entry,
- the framework supports it,
- `onHotReloading` returns `true`.

Do not hold objects from the old classloader across the reload. Move state as
primitive/Bundle data.

## ProGuard / R8

```proguard
-dontwarn io.github.libxposed.annotation.**
-adaptresourcefilecontents META-INF/xposed/java_init.list
-keep,allowoptimization,allowobfuscation public class * extends io.github.libxposed.api.XposedModule {
    public <init>();
}
```

Also keep `META-INF/xposed/*` in packaging:

```kotlin
packaging { resources { merges += "META-INF/xposed/*" } }
```

## Debug loop

```bash
./gradlew :app:assembleDebug
adb install -r app-debug.apk
# enable the module in LSPosed/Vector or NPatch, scope the target, force-stop it
adb shell am force-stop <target>
adb logcat -c && adb shell am start -n <target>/<activity>
adb logcat -v time | grep -iE 'Xposed|LSPosed|Vector|NPatch|AndroidRuntime'
```

Common failures:

| Symptom | Cause |
|---|---|
| module listed but hooks never run | scope missing or process filtered out |
| `ClassNotFoundException` | wrong classloader or hooked too early |
| `NoSuchMethodException` | signature drift; enumerate declared methods |
| app crashes only when module enabled | unguarded hook; wrap and log |
| remote prefs stale | read at use time; framework may cache |
| hot reload unsupported | multiple entries, native entry, or framework limit |

## Deliverable checklist

- [ ] `module.prop`, `java_init.list`, `scope.list` present and consistent with the entry class.
- [ ] One entry class unless dual compatibility is intentional.
- [ ] Package and process filtered.
- [ ] Every hook guarded; failures logged, not thrown.
- [ ] Settings read from remote preferences at use time.
- [ ] Kill switch or detach path.
- [ ] ProGuard rules applied.
- [ ] Built APK inspected for the metadata files.
- [ ] Verified on the target framework with a logcat excerpt.

See `references/libxposed-102.md` for the API details and
`references/framework-internals.md` for how Vector executes the chain.
