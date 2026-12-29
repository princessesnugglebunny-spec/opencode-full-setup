# Framework internals: Vector

Vector is a Zygisk ART hooking framework built on LSPlant. It keeps the
original Xposed contract while implementing the modern libxposed API. NPatch
embeds a Vector core, so Vector behavior is the reference for rootless modules
too.

## Two generations, one runtime

- `xposed/` implements the modern libxposed API in Kotlin.
- `legacy/` implements `de.robv.android.xposed` compatibility.
- A DI contract (`LegacyFrameworkDelegate`) is injected at startup, so the
  modern module never depends on legacy classes directly.
- `VectorBootstrap` and `VectorLifecycleManager` dispatch Android lifecycle
  events (for example `LoadedApk.createClassLoader`) to both generations.

Consequence for module authors: a process may run modern and legacy modules at
once. Do not assume your hook is alone in the chain.

## Hook execution

- `VectorHookBuilder` validates the target `Executable`, bundles the `Hooker`,
  priority and `ExceptionMode` into a `VectorHookRecord`, and registers it
  natively through JNI.
- `VectorNativeHooker` is the JNI trampoline. On a hooked call it fetches the
  active hooks from the native registry, builds the root `VectorChain`, and runs
  it.
- `VectorChain` is the recursive `proceed()` state machine. Higher-priority
  hooks run first inbound and last outbound.
- Exception handling is per hook:
  - `PROTECTIVE`: before `proceed()`, a throwing hook is skipped; after
    `proceed()`, the proceeded result or throwable is restored.
  - `PASSTHROUGH`: the exception reaches the caller.

## Invocation

- `Invoker.Type.Origin` calls JNI directly (`HookBridge.invokeOriginalMethod`)
  and bypasses every hook.
- `Invoker.Type.Chain(maxPriority)` builds a localized chain containing only
  hooks at or below that priority.
- `VectorCtorInvoker` separates object allocation from initialization so
  `newInstanceSpecial` is safe.

## Module loading and isolation

Modules load from memory, not from an extracted APK file:

- The module APK is read into `SharedMemory` (ashmem), then the DEX buffers are
  ingested by ART and the ashmem is unmapped. This avoids Java-heap limits and
  leftover file descriptors.
- `VectorModuleClassLoader` is attached only to the framework's classloader
  branch, so the target app cannot discover the module by walking
  `ClassLoader.getParent()`.
- `VectorURLStreamHandler` serves `jar:` requests from the module path without
  populating Android's global `JarFile` cache.

Consequences:

- The module cannot assume a normal file path exists for its own APK.
- Resources must be read through the framework's mechanisms.
- A leaked object from a module classloader can keep an entire generation
  alive; hot reload makes this visible as memory growth.

## Services and manager

- `services/daemon-service` and `services/manager-service` implement the
  framework-side Binder surface over the libxposed service interface.
- `manager/` is a Compose app that normally runs injected into
  `com.android.shell`, not installed as a normal app. It holds no privilege of
  its own; it configures the root daemon over Binder.
- The manager receives its binder by reflection: the framework loads
  `<managerPackage>.Constants` and calls the static `setBinder(IBinder)`.
  Renaming that class or method breaks the handshake at runtime with no
  compile error.
- Binder arrival order is not fixed: it may arrive before the activity, or the
  activity may start first.

## Debugging notes

- Framework logs use `Xposed`, `LSPosed`, `Vector` tags depending on the layer.
- A module can be listed but never loaded if its scope or process filter does
  not match.
- A crash that appears only with the module enabled is usually an unguarded
  hook; enable `PROTECTIVE` and log the throwable.
- Legacy and modern log formats differ; collect both when debugging a mixed
  setup.
- NPatch embeds the core and records bootstrap failures in
  `cache/npatch/bootstrap_state.json`; check that file when a patched app
  starts without hooks.

## What not to rely on

- Exact hook ordering across modules: priorities can tie.
- Internal class names of the framework: they change between releases.
- The target app's classloader identity: verify it at runtime.
- A patched app's signer: it is the patch keystore, not the original.
