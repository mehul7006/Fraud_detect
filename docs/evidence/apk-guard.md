# App files and sideloaded apps (owner request 2026-12-01)

`ApkGuard.kt` / `ApkGuardLogic.kt` (unit tests `ApkGuardLogicTest`), started by the VPN service, the notification listener
and the health job.

## Device test - POCO M6 Pro, HyperOS, Android 15 (2026-12-01)

| Test | Result |
|---|---|
| APK copied into `WhatsApp Documents` as `Wedding_Card.apk` | removed **0.35 s** later (22:23:29.205 → .558), alert "Blocked an app file from WhatsApp" ✅ |
| APK renamed `invoice.pdf` (WhatsApp Documents) | removed within 1 s ✅ |
| ZIP named `photo.jpg` with `gift/update.apk` inside (Download) | removed within 1 s ✅ |
| ordinary `note.txt` next to them | left alone ✅ |
| harmless app (Open Camera) installed over USB = sideloaded | in the same second: internet off (AppFirewall), uninstall dialog opened, alert with Uninstall button ✅ |
| owner tapped Uninstall (6 s after install) | removed; 2 s later its 4 leftover files (DCIM/OpenCamera test photos of 2026-11-24) deleted, alert "Open Camera is removed" ✅ |
| "Install unknown apps" | found ON for WhatsApp on this phone → alert with "Turn off" ✅ |

First start swept the APKs already in the folders (14 kept in quarantine, mostly test builds sent over WhatsApp).
**Bug found and fixed:** two checks handled the same file at once in the first build - double "could not be removed"
alerts, and 4 files were lost (same quarantine name in the same millisecond, one check deleted the other's copy). Now one
file at a time (`@Synchronized`), unique names, one summary alert per sweep.

## Screen: "Blocked apps & files" (2026-12-02)
`lib/screens/app_guard_screen.dart` - opened from the home screen ("File protection" tile and its own tile, which shows
the most urgent state), from Search (apk, unknown apps, allow internet ...) - EN/HI:
- **Can install apps**: chat apps / browsers / file managers with "Install unknown apps" ON or OFF, "Turn off" opens the switch.
- **Apps without internet**: every app whose internet is cut - installed outside a store / found dangerous / blocked by
  the owner - since when, installed by what (in words); Uninstall, Allow internet (confirm with the risk), Block again.
- **Blocked app files**: name, where from, the app inside (name + package), size, date, days until deleted; Delete now,
  Put back (confirm), Delete all.
- **Suspicious files found** by the file check, with Delete.
- **Settings**: remove app files / cut internet of outside-store apps / open the uninstall dialog / block flagged chat
  links everywhere (switching off asks first), "Check now", how many folders are watched.
Widget tests `test/app_guard_test.dart`; full suite 557 passed.

## Links
A link flagged in a chat (background scan SUSPICIOUS / MALICIOUS) now also blocks its site in the on-device VPN for every
app and browser (`BackgroundPolicy.siteToBlock`); public short-link services and shared sites (Google Docs, Drive,
GitHub, Telegraph ...) are never blocked whole.

## Limits (Android)
FraudShield cannot stop WhatsApp downloading a file or block the system installer itself - it removes the file before it
can be opened and points the owner to "Install unknown apps". The internet block is a DNS block: an app using fixed IP
addresses is not stopped. Leftover cleaning also takes folders named exactly after the app (here an older install's photos).
