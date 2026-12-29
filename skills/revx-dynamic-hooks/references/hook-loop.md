# Hook loop reference

## Why runtime first

Obfuscated names, dynamic DEX, reflection and packers defeat static guesses.
A runtime trace gives you the real class, the real overload and the real
classloader. Write the Xposed module only after that.

## Frida setup

```bash
# device
adb shell getprop ro.product.cpu.abi
# push the matching frida-server, run as root (own device)
adb push frida-server /data/local/tmp/ && adb shell "su -c '/data/local/tmp/frida-server &'"
# host
python3 -m pip install frida-tools
frida-ps -U
```

Spawn vs attach:

- `-f <pkg>` spawns and pauses at the entry point; the script runs before the
  app's `Application`. Best for hooks that must be installed early.
- `-n <name>` attaches to a running process. Best for late triggers and for
  avoiding early anti-debug checks.

Use `--no-pause` when the script is ready, otherwise the app stays frozen.

## Enumerate before hooking

```javascript
Java.perform(function () {
  var C = Java.use("com.example.Foo");
  C.class.getDeclaredMethods().forEach(function (m) {
    console.log(m.toString());
  });
});
```

For a class that may not be loaded yet:

```javascript
Java.perform(function () {
  Java.enumerateClassLoaders({
    onMatch: function (loader) {
      try {
        var C = loader.loadClass("com.example.Foo");
        console.log("found in", loader);
      } catch (e) {}
    },
    onComplete: function () {}
  });
});
```

`Java.enumerateLoadedClasses` can also find the class, but it does not tell you
which loader owns it. Both are useful together.

## Trace, don't guess

```javascript
Java.perform(function () {
  var C = Java.use("com.example.Foo");
  C.bar.overloads.forEach(function (o) {
    o.implementation = function () {
      var args = Array.prototype.slice.call(arguments);
      console.log("bar", o.argumentTypes.join(","), JSON.stringify(args));
      try {
        var r = o.call(this, ...args);
        console.log(" ->", r);
        return r;
      } catch (e) {
        console.log(" threw", e);
        throw e;
      }
    };
  });
});
```

`JSON.stringify` on Java objects can be noisy or fail. Log class names and
primitive fields instead; use `Java.cast(obj, Java.use("..."))` when you know
the type.

## Proving a hook

Three levels:

1. **Registered** - the script installed the hook without error.
2. **Fired** - the callback ran on the trigger path.
3. **Effective** - changing the return/argument changed observable behavior.

Only level 3 justifies writing a module. Record the evidence for each.

## Deferred hook state machine

```text
resolve(class)
  ├─ ok      -> hook -> HOOK_OK
  └─ missing -> pending[class] = retry
new classloader
  └─ for each pending -> resolve again
       ├─ ok    -> hook -> HOOK_OK deferred-hooked
       └─ limit -> HOOK_ERR deferred-exhausted + loader chain
```

Bound the retries (for example 20 classloader events or 10 seconds) and always
report the final loader chain on failure.

## Event pipeline

If the on-device runtime writes `dynamic_hooks/events/<pkg>.jsonl`:

```bash
adb shell run-as <pkg> cat files/dynamic_hooks/events/<pkg>.jsonl
# or via root
adb shell su -c 'cat /data/data/<pkg>/files/dynamic_hooks/events/<pkg>.jsonl'
```

Filter by the latest pid; old generations can contain stale `HOOK_OK` lines.
A verifier should assert:

```
latest pid events contain BOOT
every expected hook id has HOOK_OK
no RUNTIME_ERR for the latest pid
at least one EMIT/LOG for the trigger
```

## Circuit breaker

Count exceptions per hook id. On trip:

- disable that hook,
- emit one `RUNTIME_ERR` with `tripped=true` and the last stack,
- keep the rest of the module alive,
- keep the host app alive.

Never let a hook exception escape into the target's main thread.

## Zafiro-style on-device loop

The documented chain (from `ai-xposed-dynamic-hooks.md`):

1. Agent writes multi-file Java 8 against `com.niki914.xposed.api.dynamic.*`.
2. On-device ECJ compiles to DEX; diagnostics return to the agent.
3. DEX pack implanted by package name.
4. `onLoad(DynamicHookApi)` runs after cold start, in `attachBaseContext`.
5. Deferred hooks retry when a new `BaseDexClassLoader` appears.
6. Agent force-stops, launches on a virtual display, drives the UI, reads
   events.
7. Circuit breaker and backup migration protect the host.

What is portable to this profile: the contract, the state machine, the event
schema and the verifier. What is not: the Zafiro app runtime itself. Use Frida
for the same loop unless that runtime is installed.

## Anti-debug and detection

Many apps check for Frida, root or Xposed. If the hook must run in such an app:

- prefer spawn-time hooks before checks run,
- expect `frida-server` names and ports to be detected,
- do not promise stealth; report the detection and the constraints,
- stay within the operator's own apps and authorized targets.

## Cleanup

```bash
adb shell am force-stop <pkg>
adb shell "su -c 'pkill frida-server'"
```

Detaching Frida does not kill the target. A failed cleanup leaves the
instrumentation attached; retry or force-stop.

## Evidence template

```markdown
# Dynamic hook: <goal>
- Device: <serial>, Android <ver>, ABI <abi>
- Target: <pkg> <version>
- Lane: Frida <ver> / on-device runtime <ver>
- Script: <path>
- Trigger: <UI path>
- Result: HOOK_OK <id>, effect observed: <before -> after>
- Errors: none / <list>
- Limits: <anti-debug, classloader, unknown overloads>
```
