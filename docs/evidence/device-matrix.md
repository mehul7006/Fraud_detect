# Device test matrix (roadmap 8.13 / 16.13)

| Device | Maker skin | Android | How tested | Result |
|---|---|---|---|---|
| POCO M6 Pro | Xiaomi HyperOS | 15 | real phone, daily use since 2026-11-22 (VPN, Call Shield, app-file guard, block page, 24 h battery 2.5 %/day) | ✅ (Xiaomi needs Autostart + pop-up permission - 19.7 guide in the app) |
| OnePlus Nord CE3 Lite | ColorOS (OPPO) | 14 | real phone 2026-11-29 … 12-03 (calls, scam SMS alert, 5 browsers, block page overlay, data-usage match, ad analyser, sideload guard) | ✅ |
| Pixel-type emulator | stock Android | 10 (API 29) | 2026-12-03 smoke test (`matrix_one.sh`): fresh install of 1.0.0, app started, native parts answered, notification listener connected, no crash | ✅ (file guard active at once: old storage permission) |
| Pixel-type emulator | stock Android | 11 (API 30) | same | ✅ |
| Pixel-type emulator | stock Android | 12 (API 31) | same | ✅ |
| Pixel-type emulator | stock Android | 14 (API 34) | same | ✅ |
| Samsung (One UI) | – | – | **not tested** - needs a Samsung phone (beta tester) | open |
| Realme / Vivo | – | – | **not tested** - needs a phone (beta tester) | open |

Smoke test steps per emulator (all automatic): boot headless → uninstall any old copy → install the x86_64 debug APK →
allow the notification listener and "display over other apps" → open the app → debug commands `apkGuard`,
`vpnStatus`, `callShield`, `msgTextCheck`, `blockStats` must answer → count `notification listener: connected` →
check the crash buffer and `FATAL EXCEPTION` → screenshot → shut down.

Note found on the way: an emulator still had a months-old FraudShield with a higher version number; `adb install -r`
refused the new one silently and the first run tested the old app. The script now uninstalls first and prints the
installed version - the same would happen on a tester's phone that has an old development build (uninstall first).
