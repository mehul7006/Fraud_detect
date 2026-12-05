# FraudShield Privacy Policy

_Version 2.1 – 5 December 2026 (trusted chats, one phone at a time). Version 2: 2 December 2026. Version 1: 22 November 2026.
Company details filled in 4 December 2026; review by an advocate pending before publication (roadmap 9.4).
Still to fill when the server is live: **[region]** (where the server is) and **[web deletion page]**._

FraudShield protects your phone against scams: dangerous links, harmful files, call forwarding, risky apps and account
takeover. This policy explains exactly what the app reads on your phone, what it sends to our server, and why.

## 1. What never leaves your phone
- **The text of your messages and notifications.** FraudShield reads notifications only to find web links, login-code
  notices and ad spam - and, only if you switch on **"Check message text for scams"** (off by default), to score the
  text of a new SMS / chat message with a scam model that runs **on your phone**. The message text itself is never
  uploaded, stored or logged; you see at most "Scam message in WhatsApp?".
- **App files (APK) FraudShield takes out of WhatsApp, Telegram, Download, Bluetooth or ShareMe.** They are moved into
  FraudShield's private folder on your phone, kept 7 days so you can put one back, then deleted. Neither the file nor
  its name is uploaded.
- **What your phone does during a call** (for Call Shield and the live scam guard): that a one-time code arrived, that a
  screen-sharing, UPI or gallery app came to the front. Only these facts are used, on the phone; no code, number or
  screen content is read or sent.
- **Which apps can read SMS, control the screen or act as device admin** ("Who can access my phone") - checked on the
  phone; a short threat record is sent only when an app newly gains such access (see 2.6).
- **Your contacts, photos, files' contents, call logs, SMS contents and location.**
- **Carrier replies to the call-forwarding check** (they can contain phone numbers). Only the result (on / off) is used.
- **The list of all your apps.** Only apps that already show a risky sign are checked with our server (see 2.4).
- **Your trusted chats** (Settings > Trusted chats: phone numbers or chat names you add) and your choice to open
  suspicious links after a warning. They stay on your phone; to recognise a trusted WhatsApp number that is saved in
  your contacts, FraudShield looks up that number's contact name on the phone. Nothing of this is sent anywhere.

## 2. What is sent to the FraudShield server, and why
| Data | Why | When |
|---|---|---|
| **2.1 Account:** email address and password (stored only as a one-way hash, never readable) | to log you in | when you register / log in |
| **2.2 Device check:** a scrambled (SHA-256) device ID, scrambled SIM ID and scrambled hardware fingerprint, phone model, Android version, whether the phone is rooted or an emulator, whether Google Play Protect is on, and which known remote-access apps (e.g. AnyDesk, TeamViewer) are installed | to warn you about phone cloning, SIM swap and remote control (scammers use these to take over accounts) | about once an hour while protection runs |
| **2.3 Links:** the web address of a link found in a notification or shared with FraudShield, and the name of the app it came from | to check the link against known scam sites | when a link arrives |
| **2.4 Apps with a risky sign:** for those apps only: package name, signing-certificate fingerprint, the store that installed it, how many notifications it posted in the last hour, which sensitive permissions it holds (overlay, SMS, accessibility, notification access, full-screen alerts) and how often it opened by itself | to warn you about ad-spam, fake and SMS-stealing apps | about once an hour |
| **2.5 Files:** the SHA-256 fingerprint, file name and size of a newly downloaded APK / PDF / document (never the file itself) | to check it against known malware | when a new file appears in Downloads, WhatsApp or Telegram folders |
| **2.6 Threats found:** type, severity, short title (e.g. "Call forwarding is ON (all calls)", "Digital-arrest scam message", "Fake bank SMS from a mobile number" - the sender is shown masked, the message text is never sent) | your threat history; account-takeover warnings; guardian alerts | when a threat is found |
| **2.9 Guardian (optional):** the name you give the guardian (up to 40 characters), the link between your two accounts, and when the last alert was sent. When FraudShield stops a scam on your phone, your guardian receives a short alert ("FraudShield stopped a scam call for [name]") - never the number, link or message | so a family member can help you at once | only after you invite a guardian and they accept; you can remove them any time |
| **2.10 Protection health:** that a protection stopped (web protection off, notification access removed, signed out, server unreachable) - shown to you as a notification | so you know when you are not protected | checked about every 15 minutes, on the phone |
| **2.7 Optional:** if you switch on "Help improve risky-app detection", the signals in 2.4 plus your choice (Uninstall / Ignore) for that app | to make detection more accurate | only when you choose it (off by default) |
| **2.8 Optional:** links you report as wrongly flagged / missed | to correct our block list | only when you report one |

## 3. Who else sees data
- **Google Safe Browsing** receives the web address of links we check (2.3).
- **VirusTotal** (Google) receives only the file fingerprint (2.5) – never the file.
- **Firebase Cloud Messaging** (Google) delivers our warnings to your phone. It receives a push token for your app
  install and the short warning title (e.g. "Account takeover in progress") – no links, numbers or account details.
- **Firebase Authentication** (Google) handles sign-in: your email address and password (stored by Firebase as a
  one-way hash, never seen by FraudShield), or your Google account's name, email and picture if you choose
  "Continue with Google". Firebase sends the email-verification and password-reset emails. FraudShield's server
  only receives a signed proof that you are signed in and your verified email address.
- **Firebase Crashlytics** (Google), release builds only: when the app crashes, a crash report (technical stack
  trace, phone model, Android version, app version) so we can fix the bug. No messages, contacts or account data.
- **Have I Been Pwned – Pwned Passwords** (leak check, 20.6): when you create an account or use "Has my password
  leaked?", the password is turned into a one-way code (SHA-1) **on your phone** and only the **first 5 characters**
  of that code are sent. The service answers with a list of codes, and your phone compares the rest itself. Your
  password and its full code never leave the phone.
- **No advertising, no analytics SDKs, no selling or sharing of data** with anyone else.
- Our hosting provider stores the data on our behalf in [region], encrypted in transit (HTTPS) and at rest.

## 4. Permissions and what each is used for
| Permission | Used for |
|---|---|
| Notification access | find dangerous links, login codes and new-device notices in notifications; count ad spam |
| All files access / storage (Android 8–10) | check newly downloaded files for malware |
| Phone (calls / phone state) | ask your carrier whether call forwarding is on (`*#21#` and similar) |
| Usage access (optional) | notice apps that open by themselves |
| Notifications | show you warnings |
| Query all packages | find risky and fake apps |
| VPN (optional, "Fake-website protection") | block fake websites in every app - see 4a |
| Display over other apps | show FraudShield's "This site is blocked" page over the browser, and the warning during a scam call |
| Answer / end phone calls (Call Shield, optional) | end a call that looks like a scam (e.g. a code arrived and a screen-sharing app opened) - see 4c |
| Contacts (optional) | never warn about or end calls with people you saved |
| Call log (optional) | tell an unknown caller from a known one; stays on the phone |
| Camera (only when you scan a QR code) | read the QR before you pay; the picture is not stored or sent |
| All files access | also: take app files (APK) out of chat / download folders - see 4d |
FraudShield works without any single permission; that protection is then switched off and the app says so.

### 4a. Fake-website protection (on-device VPN)
When you turn it on, FraudShield runs a VPN **on your phone** that handles only website-name lookups (DNS).
- **Seen:** the website names apps look up (e.g. `flipkart.com`) and which app looked them up. Kept on your phone
  for 30 days ("Which apps contact which sites"); never uploaded. Data-use numbers come from Android's own counters.
- **Never seen:** page content, full links, messages, passwords, payments. Your internet traffic does not pass
  through FraudShield.
- **Sent to our server:** only a website name not yet known, to check whether it is fake. It is not stored and not
  linked to your account. In "Local-only mode" nothing is sent. The list of known fake sites is downloaded as
  hashed, signed entries.
- You can turn it off in the app or in Android settings at any time.

### 4b. Call guard
When you make FraudShield your "caller ID & spam app", Android asks it about each incoming call from a number that is
not in your contacts. The decision is made **on your phone**.
- **Stays on your phone:** your call log, your contacts, who called you and when, the list of blocked calls
  (kept 30 days on the phone), your always-allow list.
- **Downloaded:** a signed list of scam-number fingerprints (SHA-256 hashes, never numbers) and free number-pattern
  rules (for example the official 1600 and 140 series and foreign country codes).
- **Lookup of an unknown number:** the phone may send only the **first 5 characters of the number's fingerprint**.
  That prefix is shared by thousands of numbers, so the server cannot tell which number called you. The server
  answers with every reported fingerprint in that group and your phone finds the match itself.
- **When you tap "Report":** the number and the category you choose (scam / spam / telemarketing) are sent to the
  server. The server turns the number into its fingerprint at once and keeps only the fingerprint, the category and
  your one vote (so the same person cannot report a number twice). The number itself is never stored or logged. Your
  vote is deleted when you delete your account.
- **Never collected:** call recordings, call audio, the caller's name, your contacts, your call history.
- **Limits, honestly:** a fingerprint of a phone number can in principle be matched back to the number by trying
  every possible number, so a fingerprint is treated as personal data and protected like it.
- Calls from the official **1600** (banks, insurers, government) and **140** (registered promotional) series are
  never marked as spam or blocked by FraudShield, as TRAI requires. To stop promotional calls, use DND (call or SMS 1909).

### 4c. Call Shield (Phases 19-21)
Call Shield decides **on your phone**. It ends a call (yours or a WhatsApp / Telegram call) only by the rules you can
see and switch in the app: an unknown caller while a one-time code arrives, a screen-sharing / UPI / gallery app opened
during the call, a known scam pattern. Calls from your contacts are never ended unless you choose so. Nothing about the
call is uploaded; a guardian alert (2.9) says only that a scam call was stopped. The app's spoken warning is generated
on the phone.

### 4d. App files and apps from outside an app store
- An app file (APK, also renamed or inside a ZIP) appearing in WhatsApp, Telegram, Download, Bluetooth or ShareMe folders
  is moved to FraudShield's private folder on the phone (1); nothing is uploaded. You can delete it or put it back.
- An app installed from outside an app store loses its internet access through the on-device VPN until you uninstall it
  or allow it in FraudShield; its details are checked like 2.4. When you uninstall it, its leftover files are deleted.
- FraudShield checks which apps may "Install unknown apps" and shows you the switch; it changes nothing itself.
- Links found dangerous or suspicious in a chat are also blocked in every browser (on the phone, 4a).
- All of this can be switched off in "Blocked apps & files".

## 5. How long we keep data
Until you delete your account. Threats you mark as resolved stay in your history until then. Login sessions
expire after 30 days of not opening the app. On the phone only: website look-ups 30 days, blocked calls 30 days,
quarantined app files 7 days, the notification inbox 36 hours.

## 6. Your rights: see, correct, delete
Under the Digital Personal Data Protection Act, 2023 we act as the "Data Fiduciary" for the data in section 2. We
process it on the basis of your consent (given when you accept this policy and grant each permission) and only for
the purposes stated here. You have the right to:
- **access** a summary of your data and how it is used, and **correct or complete** it;
- **withdraw consent** at any time - switch the feature or permission off, or delete your account (withdrawal does not
  affect what was lawfully done before);
- **erasure** - delete your account (below);
- **nominate** another person to exercise these rights if you die or become unable to (write to us);
- **grievance redressal** - write to our Grievance Officer (below); if you are not satisfied you may complain to the
  **Data Protection Board of India**.
You can ask for this notice in English or any language of the Eighth Schedule of the Constitution; the app is in
English and Hindi.

- **Delete your account and all its data** at any time: FraudShield > Settings > **Delete my account**, or on the
  web at **[web deletion page]**. This removes every record linked to you from our database immediately (tested
  automatically: no row of a deleted user remains).
- To get a copy of your data or ask a question: **support@dixmora.in**.
- Grievance officer (India, IT Rules 2021 / DPDP Act 2023): **Mehulsinh, support@dixmora.in, B-437, Nishit Park Society, Adinath Nagar, Odhav, Ahmedabad, Gujarat – 382415**. We acknowledge a
  complaint within 24 hours and resolve it within 15 days.
- If there is a personal-data breach we inform the Data Protection Board and the affected users as the law requires.
- Using FraudShield is also subject to our Terms of Use (`/terms`).

## 7. Children
FraudShield is meant for adults (**18 and over**). Under the DPDP Act anyone under 18 is a child; we do not knowingly
create accounts for children or process their data, and we do no tracking, profiling or targeted advertising of
anyone. If you believe a child created an account, write to us and we delete it.

## 8. Changes
If this policy changes in a way that affects your data, the app asks you to read and accept the new version.

Contact: **Dixmora Softech**, **B-437, Nishit Park Society, Adinath Nagar, Odhav, Ahmedabad, Gujarat – 382415**, **support@dixmora.in**.
