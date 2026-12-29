# APK triage reference

## Tool inventory

| Tool | Purpose | Install |
|---|---|---|
| `aapt2` | badging, manifest, resources | Android SDK build-tools |
| `apksigner` | verify / sign | Android SDK build-tools |
| `zipalign` | alignment | Android SDK build-tools |
| `adb` | device, logs, UI | Android SDK platform-tools |
| `apktool` | resources + Smali, rebuild | `apktool` package or jar |
| `jadx` | Java decompile/search | jadx release |
| `frida` | runtime instrumentation | `pip install frida-tools`, server on device |
| `ghidra` / `ida` / `jeb` | native / deep analysis | caller-supplied, via REA |

REA never installs these. When a provider is missing, report it and stop that
lane; do not substitute a weaker claim.

## One-shot inventory

```bash
APK=target.apk
aapt2 dump badging "$APK"
aapt2 dump permissions "$APK"
apksigner verify --verbose --print-certs "$APK"
unzip -l "$APK" | head -60
unzip -l "$APK" | grep -E 'classes.*\.dex|lib/|assets/|res/raw|META-INF' | head -80
```

Manifest XML (binary) can be read without full decode:

```bash
aapt2 dump xmltree --file AndroidManifest.xml "$APK"
```

## Split APKs / app bundles

An installed app may be split by ABI, density or language. Pull every split:

```bash
adb shell pm path <pkg>
# each line: package:/data/app/.../base.apk
adb pull /data/app/.../base.apk
adb pull /data/app/.../split_config.arm64_v8a.apk
```

Merge for analysis with `apktool` or analyze the base plus the relevant split.
A missing split is a common reason a native library or resource "does not exist".

## DEX

```bash
unzip -o "$APK" 'classes*.dex' -d dex/
for f in dex/*.dex; do echo "$f $(stat -c%s "$f")"; done
```

- Multiple large DEX files: multidex, possibly a large dependency surface.
- Tiny DEX plus huge assets: likely a packer/loader.
- `assets/*.dex`, encrypted blobs, or a custom `Application` that loads them:
  dynamic loading; static JADX will miss the real code.

JADX tips:

```bash
jadx -d out --show-bad-code --deobf "$APK"
grep -rn "class .* extends Application" out/sources | head
grep -rn "DexClassLoader\|InMemoryDexClassLoader\|System.load" out/sources | head
```

## Resources

```bash
apktool d -f -s -o res-only "$APK"     # -s skips Smali
# or full:
apktool d -f -o work "$APK"
```

Resource IDs are stable across obfuscation. If code uses `R.string.foo`, find
the actual string, then search code for the ID. `resources.arsc` can be dumped
with `aapt2 dump resources`.

## Native

```bash
unzip -l "$APK" 'lib/*'
```

Note ABI coverage. `arm64-v8a` is the phone target; `x86_64` matters for
emulators. Open the `.so` with REA (`open_binary`), then:

- `binary_overview` for architecture, sections, protections.
- `search_procedures` / `search_strings` for the feature.
- `analyze_function`, `procedure_pseudo_code`, `xrefs` for the call path.
- `inspect_native_exports`, `inspect_elf_notes` for JNI entry points.

If Ghidra/IDA is not configured, say so; do not claim native analysis.

## Signing and integrity

```bash
apksigner verify --print-certs "$APK"
keytool -printcert -jarfile "$APK"
```

Look for:

- `META-INF/*.RSA`, `*.SF`, `*.MF` and the signer.
- Signature checks in code (`PackageManager.getPackageInfo` with
  `GET_SIGNATURES`, `MessageDigest`, `Signature`).
- `SafetyNet`, `Play Integrity`, `KeyAttestation`, root checks, Frida checks.
- `android:debuggable`, `usesCleartextTraffic`, network security config.

These decide whether a patched APK will even launch.

## Packing / obfuscation markers

| Marker | Meaning |
|---|---|
| `libjiagu*.so`, `libshell*.so`, `libDexHelper*.so` | packer |
| `assets/*.dex` loaded by a stub `Application` | dynamic code |
| Class names like `a.a.a`, one-letter packages | R8/ProGuard |
| String decryption methods called everywhere | string obfuscation |
| `attachBaseContext` loading native then DEX | packer bootstrap |
| `StubApp`, `AppComponentFactory` custom | packer/loader |

With a packer, static recon gives you the loader, not the app. Go runtime:
Frida after unpacking, or dump DEX from memory (operators' device, explicit
approval). Never promise a clean decompile you cannot produce.

## Report checklist

- [ ] Identity: package, version, SDK, ABI, signer.
- [ ] Components and processes that matter.
- [ ] Entry point and class-loader path.
- [ ] The requested behavior traced with class/method references.
- [ ] Ranked hook candidates with evidence.
- [ ] Native/packing/anti-tamper status.
- [ ] Runtime proof (command + output) or explicit `Unknown`.
- [ ] Next command for every unknown.
