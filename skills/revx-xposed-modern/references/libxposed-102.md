# libxposed API 102 reference

## Artifacts

| Coordinate | Role |
|---|---|
| `io.github.libxposed:api:102.0.0` | module API (`compileOnly`) |
| `io.github.libxposed:service:102.0.0` | module-app ↔ framework service |
| `io.github.libxposed:interface:102.0.1` | service AIDL for framework developers |

Android `minSdk 26`. The 102 AARs declare `minCompileSdk 37`; use a matching
`compileSdk` or the AAR-metadata check will fail.

## API versions

- **101** — first API of this generation. Modules are no longer injected into
  zygote; they load only in scoped processes.
- **102** — hot reload, entry classes can stop receiving callbacks, hooks can be
  replaced atomically by object or id. Modules targeting 102 cannot call legacy
  `de.robv.android.xposed` APIs.

`LIB_API` is the library's compile-time version. `getApiVersion()` is the
framework's runtime version. Check the runtime one.

## Framework properties

```java
long props = getFrameworkProperties();
boolean system = (props & PROP_CAP_SYSTEM) != 0;
boolean remote = (props & PROP_CAP_REMOTE) != 0;
boolean protectedApi = (props & PROP_RT_API_PROTECTION) != 0;
```

| Bit | Meaning |
|---|---|
| `PROP_CAP_SYSTEM` | can hook system_server and system processes |
| `PROP_CAP_REMOTE` | remote preferences and files supported |
| `PROP_RT_API_PROTECTION` | API access via reflection/dynamic code disallowed |

Optional features must be probed, not assumed.

## Hook chain

```java
interface XposedInterface {
    HookBuilder hook(Executable origin);
    Invoker<?, Method> getInvoker(Method method);
    <T> CtorInvoker<T> getInvoker(Constructor<T> constructor);
    String getFrameworkName();
    String getFrameworkVersion();
    long getFrameworkVersionCode();
    long getFrameworkProperties();
    void log(int priority, String tag, String msg);
    void log(int priority, String tag, String msg, Throwable tr);
    SharedPreferences getRemotePreferences(String group);
    List<String> getRemoteFiles();
    ParcelFileDescriptor openRemoteFile(String name);
    boolean deleteRemoteFile(String name);
}
```

`Chain`:

| Method | Semantics |
|---|---|
| `getExecutable()` | the hooked method/constructor |
| `getThisObject()` | receiver, null for static |
| `getArgs()` | live argument list |
| `getArg(i)` | typed access to one argument |
| `proceed()` | run the rest of the chain |
| `proceed(Object[] args)` | run the rest with replaced args |
| `proceedWith(Object thisObject)` | run the rest with a different receiver |
| `proceedWith(Object thisObject, Object[] args)` | both |

`HookBuilder`:

| Method | Semantics |
|---|---|
| `setPriority(int)` | higher runs earlier inbound, later outbound |
| `setExceptionMode(ExceptionMode)` | per-hook exception policy |
| `setId(String)` | stable id for atomic replacement |
| `intercept(Hooker)` | install, returns `HookHandle` |

`HookHandle`: `getExecutable()`, `getId()`, `unhook()`, `replaceHook(Hooker)`.

Priorities: `PRIORITY_HIGHEST` (`Integer.MAX_VALUE`),
`PRIORITY_DEFAULT` (50), `PRIORITY_LOWEST` (`Integer.MIN_VALUE`).

## Exception modes

- `DEFAULT` — follow `module.prop` `exceptionMode`; `PROTECTIVE` if absent.
- `PROTECTIVE` — a hooker exception is caught and logged. Before `proceed()`,
  the chain continues without that hook; after `proceed()`, the proceeded
  result/exception is kept. Exceptions from `proceed()` always propagate.
- `PASSTHROUGH` — the hooker exception propagates. For debugging.

## Invoker

```java
sealed interface Type permits Type.Origin, Type.Chain {
    record Origin() implements Type {}          // skip every hook
    record Chain(int maxPriority) implements Type {} // run hooks <= maxPriority
}
```

The default invoker type is `Chain.FULL` (the whole chain), not `Origin`.
`CtorInvoker` separates allocation from initialization for special-call
semantics.

## Lifecycle

`XposedModuleInterface`:

| Callback | Parameter | Notes |
|---|---|---|
| `onModuleLoaded` | `ModuleLoadedParam` | once per module generation per process; `isSystemServer()`, `getProcessName()` |
| `onPackageLoaded` | `PackageLoadedParam` | default classloader ready, before `AppComponentFactory` (API 29+); `isFirstPackage()`, `getDefaultClassLoader()` |
| `onPackageReady` | `PackageReadyParam` | app classloader and `AppComponentFactory` available |
| `onSystemServerStarting` | `SystemServerStartingParam` | system_server classloader |
| `onHotReloading` | `HotReloadingParam` | old code; return `true` to allow; `setSavedInstanceState(Object)` |
| `onHotReloaded` | `HotReloadedParam` | new code; state from the old generation |

`ModuleLoadedParam` is the base of `HotReloadedParam`. Do not perform
initialization before `onModuleLoaded`.

## Module configuration

`META-INF/xposed/module.prop` (Properties):

| Key | Required | Meaning |
|---|---|---|
| `minApiVersion` | yes | minimum Xposed API |
| `targetApiVersion` | yes | target Xposed API |
| `staticScope` | no | scope is fixed; users should not widen |
| `exceptionMode` | no | `protective` or `passthrough` |
| `autoHotReload` | no | API 102; app updates may trigger reload |

`META-INF/xposed/java_init.list` — one fully qualified Java entry per line.
`META-INF/xposed/native_init.list` — native entries.
`META-INF/xposed/scope.list` — package names; `system` is the virtual package
for system_server. The `android` package is still a valid scope because some of
its components run in `:ui`, not system_server.

## Hot reload

Requires exactly one Java entry, no native entry, framework support, and
`onHotReloading` returning `true`. State passed across generations must not
retain objects from the old module classloader. Use primitives, strings, arrays
and framework `Bundle` values.

## Service (module app side)

`XposedServiceHelper` binds to the framework's `IXposedService` provider.
`XposedService` exposes:

- framework name/version/versionCode/properties
- `getScope()`, `requestScope(packages, callback)`, `removeScope(packages)`
- `getRunningTargets()`, `hotReloadModule(targetId, data, callback)`
- `getRemotePreferences(group)`
- `listRemoteFiles()`, `openRemoteFile(name)`, `deleteRemoteFile(name)`

`RemotePreferences` implements `SharedPreferences` over Binder. Read values at
use time; listeners fire on updates. The provider is Direct Boot aware, so app
initialization must tolerate running before user unlock.

Hot-reload callback results: `HOT_RELOAD_SUCCEEDED`, `HOT_RELOAD_FAILED`,
`HOT_RELOAD_UNSUPPORTED`, `HOT_RELOAD_IN_PROGRESS`, `HOT_RELOAD_PROCESS_DIED`.

## Errors

- `XposedFrameworkError` — framework-level failure.
- `HookFailedError` — fatal hook failure; report it, don't swallow it.
- `HookBuilder.intercept` may throw `IllegalArgumentException` for an invalid
  executable or priority.

## ProGuard / packaging

```proguard
-dontwarn io.github.libxposed.annotation.**
-adaptresourcefilecontents META-INF/xposed/java_init.list
-keep,allowoptimization,allowobfuscation public class * extends io.github.libxposed.api.XposedModule {
    public <init>();
}
```

```kotlin
packaging { resources { merges += "META-INF/xposed/*" } }
```
