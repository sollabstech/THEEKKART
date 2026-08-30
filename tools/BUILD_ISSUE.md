# Why `flutter run` / `flutter build` fails on this machine

**Symptom:** every Gradle task dies in ~3–10 s with:

```
FAILURE: Build failed with an exception.
* What went wrong:
java.io.IOException: Unable to establish loopback connection
```

**Root cause — an OS fault, not the project.** AF_UNIX (Unix-domain sockets)
is broken on this Windows install: every `connect()` on an AF_UNIX socket
returns `SocketException: Invalid argument`. Confirmed with a 12-line test that
uses no Flutter, no Gradle — just `java tools/AfUnix.java`.

Every modern JDK (tested 17.0.7, 17.0.20, 21, 25) uses an AF_UNIX socket for
the Java NIO `Selector`'s internal wake-up pipe on Windows, with no fallback
and no flag to disable it. Gradle's daemon client opens a `Selector`, so
**no Gradle build can run until AF_UNIX works.**

## Fix (do these in order, then re-test)

1. **Reboot the PC.** A wedged `afunix.sys` after a Windows update is the
   usual cause; a restart clears it. This is the most likely fix.

2. If still broken, from an **Administrator** PowerShell:
   ```powershell
   sc.exe stop afunix
   sc.exe start afunix
   ```

3. Re-test (should print `AF_UNIX OK`):
   ```powershell
   & "C:\Users\sollabstech\jdks\jdk-21.0.12.1+1\bin\java.exe" tools\AfUnix.java
   ```

4. Still failing after a reboot? Check:
   - Windows Update for a pending 25H2 quality fix
   - Windows Security → App & browser control → Exploit protection (a global
     override can break loopback sockets) — reset to defaults
   - `sfc /scannow` then `DISM /Online /Cleanup-Image /RestoreHealth`

## Once AF_UNIX works

Flutter is already pointed at a clean JDK 21 (the Android Studio JDK 25 is too
new for this project's Gradle 9.3.1 anyway):

```powershell
flutter config --jdk-dir "C:\Users\sollabstech\jdks\jdk-21.0.12.1+1"   # already set
cd C:\Users\sollabstech\Desktop\THEEKKART
flutter run
```

You can delete the extra JDKs that were downloaded while diagnosing:
`C:\Users\sollabstech\jdks\jdk-17.0.7+7` and `...\jdk-17.0.20.1+1`.
Keep `jdk-21.0.12.1+1`.
