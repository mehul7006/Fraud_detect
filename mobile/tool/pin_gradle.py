"""8.9: build-time switch for certificate pinning on the Kotlin side (idempotent; run by tool/setup_android.sh).
Reads PIN_CAS from the dart-defines into BuildConfig.PIN_CAS (true unless exactly "off"), the same define the Dart side
reads (lib/core/pinning.dart), so `--dart-define=PIN_CAS=off` turns pinning off everywhere."""
import os
p = os.path.join(os.path.dirname(__file__), "..", "android", "app", "build.gradle.kts")
s = open(p, encoding="utf-8").read()
MARK = "// 8.9 pin flag"
if MARK in s:
    print("pin flag already in build.gradle.kts")
    raise SystemExit
top = '''
%s: PIN_CAS from the dart-defines (pinning on unless exactly "off")
val fsPinCas: Boolean = ((project.findProperty("dart-defines") as String?) ?: "")
    .split(",").filter { it.isNotBlank() }
    .map { try { String(Base64.getDecoder().decode(it)) } catch (e: IllegalArgumentException) { "" } }
    .firstOrNull { it.startsWith("PIN_CAS=") }?.substringAfter("=") != "off"
''' % MARK
if "import java.util.Base64" not in s:
    s = "import java.util.Base64\n" + s
anchor = "android {\n"
assert anchor in s, "android { block not found"
s = s.replace(anchor, top + "\n" + anchor, 1)
anchor2 = "    defaultConfig {\n"
assert anchor2 in s, "defaultConfig block not found"
s = s.replace(anchor2, anchor2 + '        buildConfigField("boolean", "PIN_CAS", "$fsPinCas")\n', 1)
open(p, "w", encoding="utf-8", newline="\n").write(s)
print("pin flag added to build.gradle.kts")
