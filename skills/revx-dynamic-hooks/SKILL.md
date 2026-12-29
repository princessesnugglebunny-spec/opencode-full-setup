---
name: revx-dynamic-hooks
description: Prototype, observe and verify Android hooks at runtime before committing to an Xposed module. Use when tracing a target method with Frida, checking a classloader or overload, driving an app to a trigger path, reading structured hook events, or running a Zafiro-style on-device compile/implant/verify loop with deferred hooks and a circuit breaker.
---

# Dynamic hooks

Static recon tells you what might run. Dynamic hooks prove it. Use this skill
to reach a behavior at runtime, then translate the proven hook into a durable
module.

## Two lanes

### Lane A - Frida-first (portable, recommended)

Works on any rooted or debuggable device with a Frida server, and with
`frida-gadget` on non-rooted apps where appropriate.

```bash
frida-ps -U | grep -i <app>
frida -U -f <pkg> -l trace.js --no-pause
```

`trace.js`:

```javascript
Java.perform(function () {
  var Target = Java.use("com.example.Foo");
  Target.bar.overloads.forEach(function (overload) {
    console.log("overload", overload.argumentTypes.map(function (t) { return t.className; }).join(","));
  });
  Target.bar.overload("java.lang.String", "int").implementation = function (s, n) {
    console.log("bar", s, n, Java.use("android.util.Log").getStackTraceString(Java.use("java.lang.Throwable").$new()));
    var result = this.bar(s, n);
    console.log("bar ->", result);
    return result;
  };
});
```

Then prove the effect: change a return value, skip the original, or mutate an
argument and observe the UI.

### Lane B - on-device compile/implant loop (Zafiro-style)

If a compatible runtime is installed on the phone, the loop is:

1. Write multi-file Java 8 against the runtime's `DynamicHook` contract
   (`onLoad(DynamicHookApi)`).
2. Compile to DEX on device (ECJ) with a restricted import allowlist.
3. Implant the DEX pack by package name.
4. Force-stop and cold-start the target on a virtual display.
5. Drive the trigger path.
6. Read structured events: `BOOT`, `HOOK_OK`, `HOOK_ERR`, `RUNTIME_ERR`,
   `LOG`, `EMIT`.
7. Fix from the real signature/classloader error and repeat.

The contract (from Zafiro's `xposed-api`) is worth keeping even without the
runtime: `hookMethod`, `hookAllMethods`, `hookConstructor`,
`hookAllConstructors`, `hookMember`, `findClass`, `callMethod`,
`callStaticMethod`, `newInstance`, `getField`, `setField`, `getPath`,
`withClassLoader`, `appContext`, `log`, `emit`, `dump`. Every registration
returns a `Runnable` that unregisters it.

Do not pretend this lane exists unless the runtime is actually installed. Lane
A is always available with Frida.

## Deferred hooks

A target class may be loaded after `Application.attachBaseContext`. The robust
pattern:

1. Try to resolve and hook.
2. On failure, register a retry keyed by class name.
3. When a new `BaseDexClassLoader` appears, retry.
4. Emit `HOOK_ERR` with `deferred=true`, then `HOOK_OK` with
   `deferred-hooked` when it lands.
5. Give up after a bounded number of retries and report the classloader chain.

Never block the main thread waiting for a class.

## Event contract

One JSON object per line, append-only:

```json
{"ts":1700000000000,"pid":1234,"tag":"BOOT","hook":"main","data":{}}
{"ts":1700000000010,"pid":1234,"tag":"HOOK_OK","hook":"main","data":{"class":"com.example.Foo","method":"bar"}}
{"ts":1700000000020,"pid":1234,"tag":"RUNTIME_ERR","hook":"main","data":{"message":"NoSuchMethodException"}}
```

Rules:

- `pid` identifies the process generation; ignore events from older pids.
- `HOOK_OK` is per registered hook, not per module.
- `RUNTIME_ERR` is a failure, even if the app keeps running.
- `EMIT` carries a JSON payload; keep it small (it crosses a process boundary).
- Truncate/dump bounded object graphs, never entire object trees.

## Verification protocol

```bash
adb shell am force-stop <pkg>
adb logcat -c
# clear the event file if the runtime uses one
adb shell am start -n <pkg>/<activity>
# drive the trigger
adb logcat -d -v time | grep -E 'BOOT|HOOK_OK|HOOK_ERR|RUNTIME_ERR|EMIT'
```

Pass criteria:

- `BOOT` for the current pid.
- Every expected `HOOK_OK`.
- Zero `RUNTIME_ERR`.
- The `EMIT`/`LOG` record that proves the trigger ran.

A hook that registers but never fires is not verified. A hook that fires but
crashes the app is not done.

## Circuit breaker

A hook that throws in a loop can take down the host. The runtime should trip
after a bounded number of exceptions, disable the offending hook, and log a
single `RUNTIME_ERR` with `tripped=true`. When writing a module, wrap each
callback and count failures per hook id.

## Frida -> Xposed translation

| Frida | Modern Xposed | Legacy Xposed |
|---|---|---|
| `Java.use("C")` | `cl.loadClass("C")` | `XposedHelpers.findClass("C", cl)` |
| `C.m.overload(...)` | `getDeclaredMethod(...)` | `findMethodExact(...)` |
| `implementation = function` | `hook(m).intercept { chain -> ... }` | `XC_MethodHook` |
| `this.m(...)` | `chain.proceed()` | `param.method.invoke(...)` |
| `return value` | `return` from interceptor | `param.setResult(...)` |
| `Java.enumerateClassLoaders` | `PackageReadyParam.getClassLoader()` | `lpparam.classLoader` |
| `Java.choose` | instance tracking in `afterHookedMethod` | same |

## Safety

- Instrument only the operator's device and the apps in scope.
- Frida leaves the target running after detach; kill or restart it to reset.
- A crashing hook loop can make the app unusable; keep a force-stop and a
  module-disable path ready.
- Do not bypass security checks on apps the operator does not own.

## Deliverable checklist

- [ ] Runtime lane named (Frida or on-device runtime) and actually available.
- [ ] Target method proven reachable, with overloads enumerated.
- [ ] Hook effect observed, not just logged.
- [ ] Event log or Frida output saved with the pid and timestamp.
- [ ] Deferred/classloader behavior documented.
- [ ] Translation to modern/legacy module noted.
- [ ] No `RUNTIME_ERR` in the final run.

See `references/hook-loop.md` and `scripts/verify-hook.sh`.
