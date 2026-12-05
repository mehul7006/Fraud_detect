# Device test matrix (roadmap 8.13 / 16.13)

| Device | Maker skin | Android | How tested | Result |
|---|---|---|---|---|
| POCO M6 Pro | Xiaomi HyperOS | 15 | real phone, daily use since 2026-11-22 (VPN, Call Shield, app-file guard, block page, 24 h battery 2.5 %/day) | ✅ (Xiaomi needs Autostart + pop-up permission - 19.7 guide in the app) |
| OnePlus Nord CE3 Lite | ColorOS (OPPO) | 14 | real phone 2026-11-29 … 12-03 (calls, scam SMS alert, 5 browsers, block page overlay, data-usage match, ad analyser, sideload guard) | ✅ |
| Pixel-type emulator | stock Android | 10 (API 29) | 2026-12-03 smoke test (`matrix_one.sh`): fresh install of 1.0.0, app started, native parts answered, notification listener connected, no crash | ✅ (file guard active at once: old storage permission) |
| Pixel-type emulator | stock Android | 11 (API 30) | same | ✅ |
| Pixel-type emulator | stock Android | 12 (API 31) | same | ✅ |
| Pixel-type emulator | stock Android | 14 (API 34) | same | ✅ |
| Samsung Galaxy A54 **profile** emulator (`samsung_a54`: 1080×2340, 420 dpi) | stock Android (NOT One UI) | 14 (API 34) | 2026-12-05 full function test, driven step by step (below) | ✅ all functions; One UI's own background limits still untested |
| Samsung (One UI) | – | – | **real phone not tested** - One UI battery / background rules need a Samsung phone (beta tester) | open |
| Realme / Vivo | – | – | **not tested** - needs a phone (beta tester) | open |

Smoke test steps per emulator (all automatic): boot headless → uninstall any old copy → install the x86_64 debug APK →
allow the notification listener and "display over other apps" → open the app → debug commands `apkGuard`,
`vpnStatus`, `callShield`, `msgTextCheck`, `blockStats` must answer → count `notification listener: connected` →
check the crash buffer and `FATAL EXCEPTION` → screenshot → shut down.

Note found on the way: an emulator still had a months-old FraudShield with a higher version number; `adb install -r`
refused the new one silently and the first run tested the old app. The script now uninstalls first and prints the
installed version - the same would happen on a tester's phone that has an old development build (uninstall first).

## Full function test on the Samsung A54 profile emulator (2026-12-05, Play edition debug build, API via 10.0.2.2)
Screenshots: `_devtools/shots/samsung/`. Each step done in the app like a user (taps / typing), events from the emulator's
own telephony (`emu sms send`, `emu gsm call`).

| # | Function | Result |
|---|---|---|
| 1 | Fresh install, first start | ✅ login screen; **bug found + fixed**: "FraudShield is signed out - sign in again" was shown before anyone had ever signed in (HealthLogic `everSignedIn`) |
| 2 | Email check, show password, wrong login | ✅ "Enter a valid email address", eye button, "Wrong email or password" |
| 3 | Login → consent screen → home | ✅ "Before you start" (data use), Agree → home 4/6, permissions 10 of 13 (no Xiaomi-only items - correct) |
| 4 | Permissions → "Allow all" pop-up | ✅ 4 missing items ticked, one "Allow (4)" button, guided flow opened step 1 |
| 5 | VPN disclosure + consent | ✅ in-app disclosure first; "Not now" = nothing starts; "Turn on" → Android's VPN request → on |
| 6 | VPN carries only DNS | ✅ routes only 10.111.222.x/32 + fdfd::x/128 on tun0 |
| 7 | Fake site blocked | ✅ fleepkart.com → unknown host + alert "Blocked fake Flipkart site"; wikipedia.org resolves |
| 8 | Scam link in a chat notification | ✅ "Fake State Bank of India site!" (lock screen shows only "Unlock your phone to see it") |
| 9 | Scam SMS with link (network SMS) | ✅ "Dangerous link!" + full STOP screen with reasons after login |
| 10 | Incoming call, 140 series | ✅ screened in 10 ms, "Registered promotional call (140 number)", "Scam call? Tap here" shown |
| 11 | Blocked number calls | ✅ REJECTED in 9 ms |
| 12 | Same, app process killed / **force-stopped** | ✅ Android restarted FraudShield, REJECTED in 6 ms / 37 ms |
| 13 | History count, re-login, menu → Clear history | ✅ badge 2 stays after re-login; confirm dialog; "No threats found"; badge gone |
| 14 | Alerts inbox | ✅ every alert with time; health check reported "web protection stopped" after the emulator crash |
| 15 | Check a message (paste) | ✅ KBC lottery text → "fake prize / lottery scam" + 3 reasons + 1930 tip, checked on the phone |
| – | Stability | ✅ FraudShield 0 crashes, 0 ANRs. The **emulator itself** crashed 4× (exit 139) and System UI froze (software drawing on this PC; Windows logged graphics-driver resets "LiveKernelEvent 141", also when no emulator ran - Intel UHD 630 driver from 2019) |

What an emulator cannot show: Samsung One UI / Realme UI / Vivo battery savers closing apps, maker permission pages,
real-carrier behaviour. Those stay open for a real phone (closed beta).
