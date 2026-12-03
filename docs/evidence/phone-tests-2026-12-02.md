# Phone tests 2026-12-02 - OnePlus Nord CE3 Lite (CPH2473, ColorOS 14, Android 14, Jio)

## 13.5 Network-behaviour analyser - PASS
Test app `com.fraudshield.adtest` (12 KB, built from the SDK tools, no Gradle; it only looks up 12 well-known ad / tracking
servers - doubleclick, googlesyndication, applovin, adcolony, chartboost, inmobi, criteo, moatads, mopub, appsflyer, flurry,
scorecardresearch - and their www. names). Analyser rule (`AppNetworkAnalyzer.analyze`) over the phone's own lookup log
(`vpn_traffic.db`) and signed category list (`domain-categories.txt`, 6 453 entries):

| App | Domains | Ad | Tracker | Result |
|---|---|---|---|---|
| test app | 24 | 20 | 4 | **MANY_AD_DOMAINS** |
| WhatsApp | 40 | 0 | 0 | not flagged |
| Chrome | 61 | 2 | 1 | not flagged |
| MyJio | 10 | 0 | 3 | not flagged |
| Google Pay | 3 | 0 | 0 | not flagged |

Side result: the sideloaded test app was cut off from the internet and the uninstall dialog opened within a second
(ApkGuard on a second maker); after `adb uninstall` the guard's clean-up ran.

## 12.8 Per-app data vs Android's Settings > Data usage - PASS
FraudShield reads bytes per app from `NetworkStatsManager` (`TrafficStore.bytesFor`, debug command `bytesFor`). Settings
shows MiB (1 MB = 1 048 576 bytes). Mobile data, this month:

| App | FraudShield | Settings |
|---|---|---|
| WhatsApp | 248.3 MB | 248 MB |
| YouTube | 404.7 MB | 405 MB |
| Chrome | 6.63 MB | 6.6 MB |
| JioHotstar | 248.7 MB (from 01:30 IST) | 249 MB |

JioHotstar first read 445 MB from 1 Dec 00:00 IST: the phone's Settings starts its December count at about 01:30 IST (UTC-aligned
cycle), and JioHotstar streamed between 00:00 and 01:30. Same window -> same number (< 1 % apart).

## 13.13 Official app certificates - 6 more (14 of 119)
`apksigner verify --print-certs -v` on copies installed by Google Play (installer `com.android.vending`): Flipkart, Google Pay
(v3.1 rotation: 2 keys), MyJio, Netflix (2 keys), Amazon, ShareChat -> `seed/official-apps.csv` + migration V22 (applied on the
dev server). PhonePe and Snapchat on this phone are OPPO preloads without a Play installer ("4.1.27-oppo", 2023) - not used.

## 13.1 Known-bad signing keys (server)
`AdAbuseService`: an app signed with the key of an app an admin marked BAD is MALICIOUS under any package name; a key a GOOD
app also uses never counts (shared / test keys). Test `known_bad_signing_key_flags_any_package_but_never_a_good_apps_key`.
The list itself is still empty: the earlier malware samples were not kept, only their names and hashes.

## 14.4 Message text in notifications (built, device test waiting)
`MessageTextCheck` (unit tests) + switch in Settings "Check message text for scams" (off by default; apps switched off in
"Apps to watch" are skipped; text checked by the on-device model only, never sent or stored); inbox kind `scamMessage`.
Switched on on the OnePlus; waiting for a scam-text SMS / WhatsApp message from another phone.

## 18.6 Five browsers - PASS (OnePlus, Android 14)
Fake SBI site `sbi-kyc-update.top` (does not exist publicly - so the proof is FraudShield's own page / counters, not the
browser error) and a real, existing tracker `api-js.mixpanel.com` (refused = FraudShield's block):

| Browser | Tracker refused | FraudShield page on the fake site |
|---|---|---|
| Chrome | yes (POCO 2026-11-24) | shown, 1st and 2nd open |
| Firefox | yes (POCO 2026-11-30) | shown (POCO 2026-11-30) |
| Edge | yes (trackers 1062 -> 1068) | shown, 1st and 2nd open |
| Brave | yes (its look-ups reach FraudShield) | shown, 1st and 2nd open |
| Samsung Internet (from Play) | yes (its look-ups reach FraudShield) | shown |

None of the browsers' own secure DNS got around the block.

## Block page every time (owner request 2026-12-02)
Before: the warning page came at most once in 30 minutes per site, and on Android 14 it never came at all - Android refused
to open the app from the background (`Background activity launch blocked ... callingUidHasAnyVisibleWindow: false`,
`BAL_BLOCK`) even with "Display over other apps". Now:
- `BlockOverlay`: FraudShield DRAWS the page over the browser (overlay window): "This site is blocked by FraudShield",
  the site, "No internet access for this site - it will not open in any browser or app on your phone", the brand it fakes
  and the real site, which app opened it; Details (opens the full page in the app) / OK, close.
- `BlockPagePolicy`: opened by the app on screen -> the page every time (one open's retries within 8 s merged); a look-up
  from an app in the background -> at most once a minute.
- SUSPICIOUS sites are blocked too (was: only MALICIOUS or a fake brand); the owner's Settings > Trusted sites now open
  even after such a verdict (scam lists still win), applied at once.

## 14.4 device test
A message to the phone's own number went as an RCS self-chat (no incoming notification) - the test needs an SMS /
WhatsApp message from another phone.

## 14.4 device test - PASS (23:17)
SMS from the POCO to the OnePlus: "Dear customer your SBI account will be blocked today. Update your KYC immediately ..." ->
FraudShield on the OnePlus: "Scam message in Messages?" (log: check=true, score 0.86, BANK_KYC_BLOCK; the text is never
logged). The first try at 0.90 stayed silent (0.86 < 0.90) - 16 messages scored on the phone (`classify` debug command):
8 real (bank credit, OTP, delivery, bill, recharge, KYC done, family chats) 0.04-0.39; 8 scams 0.61-0.99 -> line 0.60.

## 13.1 known-bad signing keys
30 MalwareBazaar samples under 40 MB downloaded one at a time into `_devtools/mb-work`, signing certificate read with
`apksigner` (ZIP read only - nothing run or installed), file deleted at once (0 left). 24 had certificates; 17 keys kept
(`seed/bad-signing-keys.csv`). Excluded: Google Play's source-stamp certificate (on every Play app - the first script
version picked it up by mistake: it would have flagged every Play app), Android's public test key, keys named Google Inc.,
adware-only samples. 0 overlap with official / known-good app keys.
