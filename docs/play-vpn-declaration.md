# 12.11 Google Play: VpnService declaration and in-app disclosure

_Version 2 - 5 December 2026: re-checked against the live Google Play pages "VpnService" (answer/12564964), "Device and
Network Abuse" (answer/9888379) and "User Data" (answer/10144311). Version 1: November 2026._ **Re-read the live pages on
the day you submit** - Google changes them without a date on the page.

## What the current policy requires (short)
| Requirement (Play policy, Dec 2026) | FraudShield | Where |
|---|---|---|
| VPN only for a permitted core use; one listed use is "Device security apps (for example, anti-virus, mobile device management, firewall)" | Declared as **Device security**: an anti-fraud / anti-phishing filter is a security firewall for website names | form Q2 below |
| No collection of personal / sensitive data without **prominent in-app disclosure and affirmative consent** (not the privacy policy alone; Back / tapping away is not consent) | `vpn_consent_screen.dart` before Android's VPN prompt; only "Turn on protection" counts; Back and "Not now" = no consent; shown again the next time the user turns it on | in-app disclosure below |
| No redirecting / manipulating other apps' traffic for monetization; "any manipulation of ads that can impact monetization will result in rejection" | Nothing is redirected or monetized. The **Play edition does not block ads** (22.4 decision); the ads category does not exist in it | `ad-blocking-policy.md` |
| Data sent off the device must use modern cryptography | The only thing sent: an unknown website name, over **HTTPS** to our server | form Q4 |
| Document the VpnService use in the store listing | Sentence for the full description below | listing text |
| Declaration form with two videos (each 90 s or less) | Scripts below | videos |
| Submit the form again whenever the VPN use changes | Owner's checklist | checklist |

## Play Console > App content > VPN service (form answers)
**Q1 - Is VPN the core functionality of your app?** Yes - "Fake-website protection" is one of FraudShield's core
protections (blocks fake bank / shopping / government websites in every app).

**Q2 - Which functionality?** ☑ **Device security (including anti-virus and firewall)**. (Do not tick anything else -
a category that does not match the app's purpose leads to rejection.)

**Description (paste):**
> FraudShield is an anti-fraud security app. Its VPN is a local firewall for website names (DNS): it runs on the
> device, receives only the website-name lookups of apps, and blocks names on a signed list of fake banking, shopping
> and government websites and malware hosts, so the fake page cannot load; the user sees a warning naming the real
> site. All other traffic goes directly to the internet - it is not routed through the VPN, not inspected, not
> proxied and not modified. There is no remote VPN server: the tunnel ends on the device. Ads are not blocked or
> changed, and no traffic is redirected or used for monetization.

**Q4 - Data collected or shared through the VPN:**
> Website names looked up by apps on the device and which app looked them up. They are kept on the device only
> (30 days, the user can delete them). For a website name FraudShield does not know yet, only that name is sent to
> our server over HTTPS to check whether it is a known fake site; the server answers and does not store the name or
> link it to the user (no account ID is sent with it; like any web request it arrives from the phone's IP address,
> which is not stored with it). "Local-only mode" turns these checks off. No page content, full web addresses,
> messages, passwords or payment data pass through the VPN. Nothing is used for advertising, sold, or given to
> anyone else.

Data categories to tick (keep the same in Data safety, `PLAY-DECLARATIONS.md`): **Web browsing - website names**
(processed to check them, not stored on the server - "processed ephemerally"); **App activity - which app looked
them up** (stays on the device - not collected).

**Q5 - Does the app redirect or manipulate traffic for monetization?** No.

## Two videos (each 90 seconds or less, upload to YouTube as "Unlisted")
1. **VPN in use:** open FraudShield → Website protection shows ON (key icon in the status bar) → open a known test fake
   site in Chrome (e.g. one from the app's "Try it" drill) → FraudShield's block page names the real site → open a
   normal site (works) → turn protection off in the app.
2. **Disclosure and consent:** fresh install → Website protection → "Turn on" → the disclosure screen (what is seen,
   what is never seen, what leaves the phone) → tap **Not now** (nothing starts - the non-consent flow) → tap "Turn on"
   again (the disclosure shows again - it can be re-triggered) → **Turn on protection** → Android's VPN prompt → OK.

## Store listing (full description) - sentence to include
> Fake-website protection uses Android's VpnService to run a local filter on your phone: it checks only the names of
> websites that apps open and blocks known fake and scam sites. Your traffic is not sent through any server.

## In-app prominent disclosure (shown before the system prompt) - `vpn_consent_screen.dart`
Title "Block fake websites in every app", then three labelled points: **What FraudShield sees** (only website names
and which app asked), **What it never sees** (pages, messages, passwords, payments, full links; nothing recorded on
the server), **What leaves your phone** (only an unknown website name, never linked to you; nothing in local-only
mode), and the note that Android will ask to allow a VPN and shows a key icon. Buttons: **Turn on protection** /
**Not now**. English and Hindi. It is its own screen (not mixed with other permissions), appears in normal use (when
the user turns the protection on - no menu digging), and only the "Turn on protection" button counts as consent.

## Checklist before submission
- [ ] Re-read the three policy pages on the day of submission
- [ ] Play Console > App content > VPN service: answers above, both videos linked
- [ ] Data safety answers match Q4 (`docs/PLAY-DECLARATIONS.md`)
- [ ] Privacy policy section 4a (VPN) matches Q4, incl. HTTPS and the 30-day on-phone retention
- [ ] Store listing contains the VpnService sentence above
- [ ] Foreground service type `systemExempted` for the VPN service (Play Console > App content > Foreground service
      permissions: "VPN app")
- [ ] Any later change in what the VPN does (new categories, new data) → submit this form again

## Tracker blocking (decided 2026-12-05)
The owner chose: in the Play edition tracker blocking is **off by default** (user's own choice); malware / fake sites on.

## Background of that decision
The policy does not mention **trackers**. The Play edition can block tracker / analytics domains. Google's rule is
about the *effect on other apps' ads*: blocking ad-attribution trackers (AppsFlyer, Adjust, Branch ...) could be read
as "manipulation of ads that can impact monetization". Safest for approval: in the Play edition keep tracker blocking
**off by default** (user's own choice) or leave trackers out and block only fake sites + malware. See 18.1.
