# RevX root / Shizuku shell template

A minimal privilege ladder for Android tooling:

| Runner | Privilege | Mechanism |
|---|---|---|
| `AppRunner` | app uid | `sh` as the app |
| `ShizukuRunner` | shell (2000) or root (0) | Shizuku UserService over AIDL |
| `RootRunner` | root | libsu (Magisk/KernelSU/APatch) |

`PrivilegeSelector` picks the least-privileged runner that is actually
available, and `MainActivity` runs `id` with it.

## Build

```bash
./gradlew :app:assembleDebug
```

## Install and run

```bash
adb install -r app/build/outputs/apk/debug/app-debug.apk
```

- For root: grant the su prompt.
- For Shizuku: start Shizuku (adb or root), tap **Grant Shizuku**, approve the dialog.
- Without either, the app still runs the command as the app uid.

## Design notes

- The Shizuku `UserService` is the supported path since Shizuku API 13;
  `Shizuku.newProcess` is deprecated.
- `ShellUserService` runs with shell/root uid. Keep it small and do not expose
  arbitrary intents to it.
- `exec` may block while connecting: always call it off the main thread.
- The AIDL `destroy()` transaction code is reserved by Shizuku for unbind.
- `RootRunner` returns exit code 126 instead of silently running as the app uid
  when root is denied.

## Recovery

If a command misbehaves, stop the app (`adb shell am force-stop
dev.revx.template.shell`) and revoke the su/Shizuku grant. Nothing in this
template persists a system change.
