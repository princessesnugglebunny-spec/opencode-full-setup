---
name: revx-native-art
description: Follow an Android app below Java into DEX, ART and native code. Use when a hook target is native, when JNI registration or a .so must be analyzed, when unpacking or anti-tamper blocks static analysis, or when deciding between a Java hook, a native hook (LSPlant/LSPlt) and a direct patch.
---

# Native / ART analysis

Use this when the behavior is not reachable from Java, or when Java is only a
thin wrapper around a native library.

## Layers

```text
Kotlin/Java  ->  DEX  ->  ART (ArtMethod, JNI bridge)  ->  native .so (JNI, libc, custom)
```

Know which layer owns the decision before choosing a hook.

## DEX and Smali

```bash
unzip -o target.apk 'classes*.dex' -d dex/
dexdump -d dex/classes.dex | head            # or baksmali
apktool d -f target.apk                     # Smali under smali*/
grep -rn "Lcom/example/Foo;->bar" smali*/
```

- Smali is the assembly of DEX: registers, `invoke-*`, `iget/iput`, `const-*`.
- Obfuscated names are meaningless; follow call sites, strings and field types.
- `invoke-virtual` vs `invoke-static` vs `invoke-direct` tells you the dispatch.
- Native methods appear as `native` declarations; their implementation is in a
  `.so`.

## ART internals worth knowing

| Concept | Why it matters |
|---|---|
| `ArtMethod` | one per method; entry point, flags, declaring class, code item |
| Quick entrypoint | the compiled/interpreter entry that hooks replace |
| JNI bridge | `native` methods enter through a generated trampoline |
| Class linker / class loader | resolves a class; wrong loader = wrong copy |
| Hidden API policy | blocks reflection on non-SDK members on newer Android |
| Inline caches / JIT / AOT | code may be optimized, inlined or compiled ahead |
| Deoptimization | required before some instrumentation; LSPlant handles it |
| Instrumentation entrypoint | interpreter path used when a method is hooked |

Useful runtime checks with Frida:

```javascript
Java.perform(function () {
  var M = Java.use("com.example.Foo");
  console.log(M.bar.overloads.map(function (o) { return o.argumentTypes.join(","); }));
});
```

## JNI

Two registration styles:

1. **Static**: exported symbol `Java_com_example_Foo_bar` (mangled; `_1` for
   `_`, `_2` for `;`, `_3` for `[`).
2. **Dynamic**: `JNI_OnLoad` calls `RegisterNatives` with a table. Static symbol
   search will not find it; find the table in the `.so`.

In REA:

- `inspect_native_exports` - exported JNI symbols.
- `search_strings` / `search_procedures` - class/method names used by dynamic
  registration.
- `xrefs` from the string to the registration table.
- `analyze_function`, `procedure_pseudo_code` - read the native method.

## Native library workflow

```bash
unzip -l target.apk 'lib/*'
unzip -o target.apk 'lib/arm64-v8a/*' -d libs/
file libs/lib/arm64-v8a/libexample.so
readelf -d libs/lib/arm64-v8a/libexample.so | head
nm -D --defined-only libs/lib/arm64-v8a/libexample.so | head
```

Then open it with REA:

```text
open_binary -> binary_overview
search_strings / search_procedures
analyze_function / procedure_pseudo_code / xrefs
inspect_native_exports / inspect_elf_notes / inspect_binary_layout
```

Providers: Ghidra or IDA must be configured. Without one, say so; do not invent
decompiled code.

## Hook or patch?

| Situation | Choose |
|---|---|
| Java/Kotlin method, stable signature | Java hook (libxposed or legacy) |
| Java method called in a hot loop | narrow method, or native hook if overhead matters |
| Native method with exported JNI | native hook (LSPlant) or Frida prototype |
| Native method registered dynamically | find the method pointer first |
| Behavior is a return constant or flag | hook the caller or patch the Smali |
| Anti-tamper checks the DEX | patch the check or move the hook earlier |
| No stable hook point | direct Smali patch, with a signing/recovery plan |

Prefer the shallowest layer that works. Native hooks are harder to port across
ABIs and Android versions.

## LSPlant / LSPlt (Vector core)

- **LSPlant** hooks ART methods in Java/native frames; it deoptimizes the target,
  installs a trampoline and keeps a backup callable.
- **LSPlt** hooks a native library's PLT/GOT entries; useful when the target is
  a C function called from a `.so` and the symbol is resolvable.
- Both live in the framework, not in your module. A module requests a hook; the
  framework decides how to install it.
- ABI matters: `arm64-v8a` is the phone; `x86_64` is the emulator. A hook that
  works on one may not on the other.

## Packers and anti-tamper

| Marker | Meaning |
|---|---|
| stub `Application` loading `assets/*.dex` | dynamic code |
| `libjiagu`, `libshell`, `libDexHelper` | packer |
| `ptrace`, `/proc/self/maps`, Frida port scan | anti-debug |
| signature checks, root checks | integrity |
| encrypted `.so` sections | native packing |

When packed: gather runtime evidence (Frida after unpack), dump DEX from memory
only on the operator's own device with explicit approval, and never claim a
clean decompile you do not have.

## Evidence rules

- A symbol name is not a behavior; follow the call path.
- Pseudocode is an inference, not original source.
- Static absence is not proof: dynamic registration, reflection and packing hide
  code.
- Record the ABI, Android version, library hash and provider used.

## Deliverable checklist

- [ ] ABI(s) and library hashes recorded.
- [ ] JNI registration style identified.
- [ ] Symbol/offset/xref evidence cited.
- [ ] Provider named (Ghidra/IDA/JEB) and its limits stated.
- [ ] Hook point chosen with the reason it beats a shallower layer.
- [ ] If unpacking was needed, the approval and method are documented.
- [ ] No fabricated decompilation.
