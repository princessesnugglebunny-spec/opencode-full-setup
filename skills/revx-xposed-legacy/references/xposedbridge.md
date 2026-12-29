# XposedBridge legacy reference

## How legacy Xposed works

Android starts every app by forking `Zygote`, which is launched from
`app_process`. The classic Xposed installer replaces/extended `app_process` so
that `XposedBridge.jar` is on the classpath and `XposedBridge.main` runs inside
Zygote before the first app.

`XposedBridge` loads modules, then hooks methods. The native hook changes a
method's entry to a generic trampoline; when the method is called,
`handleHookedMethod` runs the registered callbacks with the receiver,
arguments and method identity, then invokes the original or a replacement.

Modern frameworks (LSPosed, Vector, NPatch) implement the same legacy contract
on top of ART hooking (LSPlant/LSPlt) without modifying `app_process` on disk.

## Module anatomy

| Piece | Required | Meaning |
|---|---|---|
| Android app APK | yes | a module is a normal app |
| `xposedmodule=true` meta-data | yes | makes it discoverable |
| `xposedminversion` | yes | API version the module needs |
| `xposeddescription` | recommended | shown in managers |
| `assets/xposed_init` | yes | entry classes, one per line |
| settings activity | optional | configuration UI |
| `xposedscope` resource | optional | suggested scope |

The module is installed like an app, enabled in the manager, and the target app
is restarted (or the device rebooted on classic Xposed).

## Entry interfaces

```java
public interface IXposedHookLoadPackage {
    void handleLoadPackage(XC_LoadPackage.LoadPackageParam lpparam) throws Throwable;
}

public interface IXposedHookZygoteInit {
    void initZygote(StartupParam startupParam) throws Throwable;
}

public interface IXposedHookInitPackageResources {
    void handleInitPackageResources(XC_InitPackageResources.InitPackageResourcesParam resparam) throws Throwable;
}
```

`LoadPackageParam` fields: `packageName`, `processName`, `classLoader`,
`appInfo`, `isFirstApplication`.

## Callback model

```java
XposedBridge.hookMethod(member, new XC_MethodHook() {
    @Override protected void beforeHookedMethod(MethodHookParam param) throws Throwable {}
    @Override protected void afterHookedMethod(MethodHookParam param) throws Throwable {}
});
```

`MethodHookParam`:

| Field/method | Meaning |
|---|---|
| `thisObject` | receiver (`null` for static) |
| `args` | argument array, mutable |
| `method` | hooked `Member` |
| `result` | return value, mutable |
| `throwable` | exception thrown by the original |
| `setResult(Object)` | set result and skip the original |
| `getResult()` | current result |
| `hasThrowable()` | original threw |
| `getThrowable()` | the exception |

Callbacks run in a stack: highest priority first inbound, last outbound. The
original method is the lowest priority. `XC_MethodReplacement` replaces it
completely and must return the replacement value.

## XposedHelpers

```java
findClass(String, ClassLoader)
findMethodExact(Class, String, Object... parameterTypes)
findMethodBestMatch(Class, String, Object... args)
findAndHookMethod(Class/String, ClassLoader, String, Object..., XC_MethodHook)
hookAllMethods(Class, String, XC_MethodHook)
hookAllConstructors(Class, XC_MethodHook)
getObjectField(Object, String)
setObjectField(Object, String, Object)
getStaticObjectField(Class, String)
setStaticObjectField(Class, String, Object)
callMethod(Object, String, Object...)
callStaticMethod(Class, String, Object...)
newInstance(Class, Object...)
findField(Class, String)
```

Parameter types can be `Class` objects or type names for primitives. When
overloads differ across versions, use `hookAllMethods` and inspect
`param.method.getParameterTypes()`.

## XSharedPreferences

```java
XSharedPreferences prefs = new XSharedPreferences("com.example.module", "settings");
prefs.reload();
boolean enabled = prefs.getBoolean("enabled", true);
```

It reads another app's `SharedPreferences` XML directly. SELinux and scoped
storage broke this on newer Android; `makeWorldReadable()` is deprecated and
often ineffective. Frameworks provide their own bridges:

- LSPosed/Vector: libxposed remote preferences.
- NPatch/LSPatch: remote preferences through the manager service.
- Legacy-only setups: file-based workarounds.

Abstract settings behind an interface so one hook core can run on all of them.

## Resource replacement

```java
resparam.res.setReplacement(pkg, "string", "name", "value");
resparam.res.setReplacement(pkg, "drawable", "icon", replacementDrawable);
```

Available in `handleInitPackageResources`. It is applied when the app's
resources are initialized, before most code runs. It breaks when the app uses
resource shrinking, custom resource loaders or dynamic feature modules.
Hooking the consumer method is more robust.

## Class loaders

- `lpparam.classLoader` loads the target app.
- Boot classes (`android.*`, `java.*`) come from the boot classpath and are
  visible everywhere.
- A class from a dynamically loaded DEX needs the loader that owns it; enumerate
  `BaseDexClassLoader` instances when the app loads plugins.
- In `IXposedHookZygoteInit`, the app classloader does not exist yet; hook
  framework/boot classes only.

## Common failure modes

| Symptom | Cause |
|---|---|
| module enabled, nothing happens | wrong scope, wrong process, or hook not reached |
| `ClassNotFoundError` | wrong loader or class removed by R8 |
| `NoSuchMethodError` | overload changed; enumerate declared methods |
| target crashes on hook | unguarded callback; wrap and log |
| settings not seen | `XSharedPreferences` not refreshed or file unreadable |
| resource replacement ignored | app uses a custom resources object |
| works on one Android version only | hidden API / signature drift; add version checks |

## Debugging

```java
XposedBridge.log("RevX: pkg=" + lpparam.packageName + " proc=" + lpparam.processName);
XposedBridge.log("RevX: loader=" + lpparam.classLoader);
```

Check the manager's log and logcat. On NPatch, also check
`cache/npatch/bootstrap_state.json` and the Xposed log page.

## Safety

- Wrap every hook in `try/catch (Throwable)`.
- Provide a disable path (manager toggle, settings switch, safe mode).
- Do not hook `ActivityThread` or other core classes unless the task requires
  it; prefer app-level methods.
- Keep a backup of the target app and its data before patching.
