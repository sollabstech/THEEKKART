# THEEKKART dev runner for this machine.
#
# Works around two local environment faults (see tools/BUILD_ISSUE.md):
#   1. AF_UNIX sockets are broken -> Gradle can't open a Selector. The patched
#      sun.nio.ch.PipeImpl in tools/jdk-patch forces TCP loopback; it must be on
#      the Gradle *launcher* JVM too, hence GRADLE_OPTS below.
#   2. Android Studio's bundled JDK 25 is too new for Gradle 9.3.1, so Flutter
#      is pointed at the downloaded JDK 21 (already done via `flutter config`).
#
# Usage:  pwsh tools/run.ps1            # flutter run on the connected phone
#         pwsh tools/run.ps1 build     # flutter build apk --debug

param([string]$cmd = "run")

$flutter = "C:\Users\sollabstech\Desktop\flutter\bin"
$patch   = "C:\Users\sollabstech\Desktop\THEEKKART\tools\jdk-patch"

$env:PATH        = "$flutter;$env:PATH"
$env:GRADLE_OPTS = "--patch-module java.base=$patch"

Set-Location "C:\Users\sollabstech\Desktop\THEEKKART"

if ($cmd -eq "build") {
    flutter build apk --debug
} else {
    flutter run
}
