# Battery and 24 h soak (12.9 / 18.8 / 8.8)

## Xiaomi - POCO M6 Pro, HyperOS, Android 15 (2026-11-30 22:15 → 2026-12-01 21:36)

Source: `adb shell dumpsys batterystats --charged` (statistics since the last full charge), read when the phone was plugged
back in. Normal owner use, mostly on mobile data (the ngrok test build: every API call went over the internet), blocking on.

| | |
|---|---|
| Time on battery | 23 h 20 m (screen off 95.5 %, screen on 1 h 03 m) |
| Whole phone drain | 750 mAh (about 15.5 % of 4827 mAh) |
| **FraudShield** | **117 mAh = 2.4 % in 23 h 20 m → 2.5 %/day** (target < 3 %/day) ✅ |
| of which the owner using it | screen 9.3 + camera 15.1 (QR scans, 1 m 28 s) + foreground CPU 4.5 = 29 mAh |
| background only | **about 88 mAh = 1.8 %/day** |
| mobile radio | 63.7 mAh - 8.4 MB, radio on 2 h 30 m in 294 wake-ups. Mostly the forwarded DNS lookups of all apps (the VPN's own socket gets the blame for waking the radio, the apps would have looked these names up anyway) plus 763 server checks of unknown names |
| CPU | 26.1 mAh, 6 m 41 s in total (3 m 46 s in the background service) |
| motion sensor | 2.7 mAh, on for 14 h 46 m - **bug, fixed below** |
| wake locks | 0.04 mAh (30 s); HealthJob ran 43 times, 43 successful |

**Soak:** the app process ran 23 h 24 m without a restart; no crash or ANR for FraudShield in `dumpsys dropbox`. The phone went
from home Wi-Fi to mobile data during the day and the protection kept working (tunnel log: calls arrived from two
mobile-operator networks, all answered; the few 401s were expired sessions that renewed within a second).

**Lookup speed (18.8 "page load not slower"):** 3733 DNS lookups, FraudShield's own time 12.5 ms on average per lookup
(including the server check of unknown names). 305 times (8 %) the first DNS server did not answer within 1.5 s and the
next one did - worth a look on mobile data.

### Found and fixed (2026-12-01)

1. **Motion sensor left on for ~15 h.** The QR camera plugin (mobile_scanner) turns the accelerometer on with the camera. Our
   scan screen restarted the camera when the app came back but never stopped it when the app went to the background, so with
   the scan screen left open the sensor stayed on. `qr_scan_screen.dart` now stops the camera on `paused`/`hidden`.
2. **Same notification re-posted every 30 s.** The website-protection notification was rebuilt by the 30 s timer even when
   nothing had changed (184 posts that day). `FraudVpnService.updateNotification()` now posts only when the blocked count or
   the language changes; a pause clears it so the "protection is on" text comes back on resume.

Both cost little here (2.7 mAh and 0.04 mAh), the real cost was the phone waking for nothing.

## Second phone

Open: the same 24 h reading on the OnePlus Nord CE3 Lite (ColorOS, Android 14).
