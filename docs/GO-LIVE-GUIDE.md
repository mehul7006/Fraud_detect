# FraudShield – go-live guide (from D-U-N-S number to Google Play)

Written 3 December 2026 so you can publish **without any outside help**. Follow the steps in order; each ends with a
**check** that tells you it worked. Everything is on this PC (`E:\fraud detection`) and on GitHub
(`mehul7006/Fraud_detect`, branch `phase-7-9-takeover-hardening-release`).

**Commands** are typed in **Git Bash** on this PC (Start menu → "Git Bash"), starting in the project folder:
```bash
cd "/e/fraud detection"
```
Lines that start with `$` or `#` in the boxes are explanations, not commands.

---

## 0. What you need, and what it costs (one time / monthly)

| Item | Why | Rough cost |
|---|---|---|
| D-U-N-S number (applied) | Google Play **organisation** account | free |
| Google Play Console account (organisation) | publish the app | US$ 25 once |
| A domain name, e.g. `fraudshield.in` | the server address `api.fraudshield.in` | ~₹ 800 / year |
| A Linux server (VPS), Ubuntu 24.04, **2 GB RAM**, 20 GB disk, India region | runs the FraudShield server | ~₹ 500–1,200 / month |
| (Optional) managed PostgreSQL | automatic database backups | ~₹ 1,000 / month – or use the free "database on the same server" option |
| An email address for users / Google, e.g. `support@fraudshield.in` | privacy policy contact, Play listing | free with most domains |

The app itself, all its code, keys and documents are ready. **Nothing here needs a new AI subscription.**

---

## 1. Keep these files safe (do this today)

If you lose the **upload key**, Google can reset it (step 8 uses Play App Signing), but it takes days. Copy these to a
USB stick **and** to a private cloud folder (Google Drive), never to GitHub:

- `E:\fraud detection\.env` – every password and key
- `E:\fraud detection\_devtools\keys\` – the whole folder (upload key `fraudshield-upload.jks`, blocklist signing key,
  Firebase service account)
- `E:\fraud detection\mobile\android\key.properties` – the upload key's passwords
- `E:\fraud detection\mobile\android-native\google-services.json` – Firebase app config

**Check:** open the USB stick on another computer and see the files.

---

## 2. Change the keys that were ever pasted into a chat

They still work, but a key that was shown in a chat should be replaced before real users arrive. For each: open the
website, create a new key, delete the old one, put the new value in `.env` (and later in the server's `.env.prod`).

| Key in `.env` | Where | Note |
|---|---|---|
| `SAFE_BROWSING_KEY` | console.cloud.google.com → APIs & Services → Credentials | Restrict it to "Safe Browsing API". For a business app Google asks you to use **Web Risk API** instead (same key page). |
| `VT_API_KEY` | virustotal.com → your profile → API key | Free key = non-commercial use; buy a VirusTotal licence when you charge money. |
| `GITHUB_TOKEN` | github.com → Settings → Developer settings → Tokens | Not used by the app – just delete it. |
| `MALWAREBAZAAR_API_KEY` | bazaar.abuse.ch → Account | Research only – delete it. |
| `NGROK_AUTHTOKEN` | dashboard.ngrok.com → Your Authtoken → Reset | Only for testing from home; not needed in production. |
| `TELEGRAM_API_ID`, `TELEGRAM_API_HASH` | my.telegram.org | Low risk; replace only if Telegram complains. |

**Check:** `docs/SECRETS.md` explains every key in detail.

---

## 3. Buy the domain and the server

1. Buy a domain at any registrar (GoDaddy, Hostinger, Namecheap, Cloudflare…).
2. Rent a VPS: Ubuntu 24.04, 2 GB RAM, region Mumbai or Bangalore (DigitalOcean, Hostinger VPS, AWS Lightsail,
   Linode, Vultr…). Note its **public IP address**.
3. At the registrar's DNS page add a record: **Type A, Name `api`, Value = the server IP**.

**Check (after 10–30 minutes):** in Git Bash `nslookup api.yourdomain.in` shows your server's IP.

---

## 4. Put the FraudShield server on the VPS

Full reference: `deploy/README.md`. Short version:

**4.1 Log in to the server** (the provider shows the password / SSH key): `ssh root@<server IP>`

**4.2 Install Docker and open the firewall**
```bash
sudo apt-get update && sudo apt-get install -y docker.io docker-compose-v2 git
sudo ufw allow OpenSSH && sudo ufw allow 80/tcp && sudo ufw allow 443/tcp && sudo ufw enable
```

**4.3 Get the code** (GitHub asks for your username and a token with "read" access – make one at
github.com → Settings → Developer settings → Fine-grained tokens):
```bash
sudo git clone -b phase-7-9-takeover-hardening-release https://github.com/mehul7006/Fraud_detect.git /opt/fraudshield
cd /opt/fraudshield
```

**4.4 Fill in the settings**
```bash
cp deploy/.env.prod.example deploy/.env.prod && chmod 600 deploy/.env.prod
nano deploy/.env.prod
```
Fill these (copy the values from your PC's `.env` where it says so; Ctrl+O saves, Ctrl+X exits):

| Setting | Value |
|---|---|
| `DOMAIN` | `api.yourdomain.in` |
| Database (simplest): | add `--profile localdb` in 4.6 and set `DB_URL=jdbc:postgresql://db:5432/fraudshield`, `DB_USER=fraudshield`, `DB_PASSWORD=` a long random password (`openssl rand -base64 24`), `POSTGRES_DB=fraudshield` |
| `JWT_SECRET` | run `openssl rand -base64 48` on the server and paste the result |
| `AUTH_PASSWORD_LOGIN` | `false` |
| `FIREBASE_PROJECT_ID` | `fraudshield-e6d90` |
| `FIREBASE_WEB_API_KEY` | from your `.env` |
| `ADMIN_EMAIL` | the email you will use for the admin account |
| `SAFE_BROWSING_KEY`, `VT_ENABLED=true`, `VT_API_KEY` | the NEW keys from step 2 |
| `BLOCKLIST_SIGNING_KEY_FILE` | `/keys/blocklist-signing-key.pem` |
| `FIREBASE_CREDENTIALS_FILE` | `/keys/firebase-service-account.json` |
| `KEYS_DIR`, `BLOCKLISTS_DIR`, `MODELS_DIR` | `./keys`, `./blocklists`, `./models` (as in the example file) |
| `BACKUP_DIR` | `/var/backups/fraudshield` |
| `ALERT_WEBHOOK_URL` | optional (Telegram bot / Slack) |

**4.5 Copy the secret files from your PC to the server.** On your **PC** (Git Bash):
```bash
cd "/e/fraud detection"
python -I ml/blocklists/build_blocklists.py --download   # fresh website block lists (a few minutes)
scp _devtools/keys/blocklist-signing-key.pem _devtools/keys/firebase-service-account.json root@<server IP>:/opt/fraudshield/deploy/keys/
scp _devtools/blocklists/out/blocklists-play.bin _devtools/blocklists/out/blocklists-web.bin _devtools/blocklists/out/manifest.json root@<server IP>:/opt/fraudshield/deploy/blocklists/
```
(If `scp` says the folder does not exist, first run on the server: `mkdir -p /opt/fraudshield/deploy/{keys,blocklists,models}`.)
Then on the **server**:
```bash
sudo chown -R 10001:10001 /opt/fraudshield/deploy/keys && sudo chmod 600 /opt/fraudshield/deploy/keys/*
```

**4.6 Start it**
```bash
cd /opt/fraudshield
docker compose -f deploy/docker-compose.prod.yml --env-file deploy/.env.prod --profile localdb up -d --build
docker compose -f deploy/docker-compose.prod.yml --env-file deploy/.env.prod ps
```
The first start takes a few minutes (it builds the server and creates the database).

**Check (from your PC's browser):**
- `https://api.yourdomain.in/actuator/health` → `{"status":"UP"...}` with a padlock (HTTPS works)
- `https://api.yourdomain.in/privacy` → the privacy policy
- `https://api.yourdomain.in/delete-account` → the account deletion page
- `https://api.yourdomain.in/terms` → the Terms of Use
- Optional: test the HTTPS grade at ssllabs.com/ssltest → should be **A**.

**4.7 Backups and monitoring** (on the server, `sudo crontab -e`, add):
```
15 2 * * *   cd /opt/fraudshield && bash deploy/backup/pg_backup.sh >> /var/log/fraudshield-backup.log 2>&1
*/5 * * * *  cd /opt/fraudshield && bash deploy/monitor/check.sh   >> /var/log/fraudshield-monitor.log 2>&1
```
Also add a free uptime monitor (e.g. UptimeRobot) on `https://api.yourdomain.in/actuator/health`.

---

## 5. Fill in your company details in the privacy policy and the Terms of Use

**Status 4 Dec 2026:** company name, address, contact email, courts city and grievance officer are already filled in
(Dixmora Softech, Ahmedabad). Only two items are left, and they are known once the server is live: `[region]` and
`[web deletion page]` in `docs/PRIVACY-POLICY.md`. Then do the advocate review, and steps 2-3 below.

Play and Indian law (IT Rules 2021, DPDP Act 2023) require a real contact and a grievance officer. On your **PC**:
1. Open `docs/PRIVACY-POLICY.md`, `docs/TERMS-OF-USE.md` and `docs/ACCOUNT-DELETION.md` (Notepad or VS Code). Replace
   every `[Company name]` (legal name exactly as on the D-U-N-S record), `[registered address]` / `[address]`,
   `[contact email]`, `[region]` (where the server is, e.g. "India (Mumbai)"), `[web deletion page]`
   (= `https://api.yourdomain.in/delete-account`), `[city]` (the city whose courts handle disputes - usually your
   registered office's city) and the grievance officer `[grievance officer name]` / `[name, contact email, address]`
   (it can be you; you must answer complaints within 24 hours and resolve them within 15 days).
   **Strongly recommended:** have an Indian advocate read these three documents once before launch - they were drafted
   carefully against the IT Act 2000, IT Rules 2021, DPDP Act 2023 and Consumer Protection Act 2019, but they are not
   legal advice. Remove the line "Draft prepared for review..." at the top when done.
2. Turn them into the web pages and save to GitHub:
```bash
cd "/e/fraud detection"
python tools/release/build_public_pages.py
git add docs backend/src/main/resources/static && git commit -m "Privacy policy: company details" && git push
```
3. On the **server**, take the update:
```bash
cd /opt/fraudshield && sudo git pull
docker compose -f deploy/docker-compose.prod.yml --env-file deploy/.env.prod --profile localdb up -d --build
```
**Check:** `https://api.yourdomain.in/privacy` and `/terms` show your company name. (Users who already had the app are
asked once more to accept, because the Terms are new.)

---

## 6. Build the app for Google Play

On your **PC**:
1. Open `mobile/pubspec.yaml` and check the line `version: 1.0.0+1`. The number after `+` must go **up by one for
   every upload** to Play (1.0.0+1, then 1.0.1+2, 1.0.2+3 …).
2. Build (replace with your domain, host name only):
```bash
cd "/e/fraud detection"
bash mobile/tool/build_release.sh api.yourdomain.in --apk
```
It takes 10–20 minutes. At the end it prints "signed by: CN=FraudShield upload key" and the folder
`mobile/build/release/1.0.0+1/` with:
- `FraudShield-1.0.0+1.aab` – **this is what you upload to Play**
- `FraudShield-1.0.0+1.apk` – to try on your own phone first
- `mapping.txt` – keep it (turns crash reports into readable code); also keep `mobile/build/symbols/1.0.0+1/`

3. **Try the APK on a phone first.** The test phones have the development version, which has a different signature:
   uninstall FraudShield on the phone first, then copy the `.apk` to the phone and open it (or with USB:
   `/e/Android/Sdk/platform-tools/adb.exe install mobile/build/release/1.0.0+1/FraudShield-1.0.0+1.apk`).

**Check on the phone:** the app opens; you can create an account (email + verification link) and sign in; the home
screen shows protections; "Check a message" with `https://sbi-kyc-update.top/login` says dangerous; switching on
web protection and opening that link in Chrome shows "This site is blocked by FraudShield".

---

## 7. Google Play Console account (needs the D-U-N-S number)

1. Go to **play.google.com/console** → sign up → choose **Organisation** → enter the D-U-N-S number, the legal company
   name and address **exactly as in the D-U-N-S record**, a developer email, phone and website (your domain).
2. Pay the US$ 25 fee and finish **identity verification** (Google may ask for documents; it can take a few days).
3. Organisation accounts do **not** need the "20 testers for 14 days" rule that new personal accounts have – but a short
   closed test is still a good idea (step 9).

**Check:** the Console shows "Create app".

---

## 8. Create the app and fill every form

**8.1 Create app:** name **FraudShield**, default language English (add Hindi later), **App**, **Free**, accept the
declarations.

**8.2 App content** (left menu "Policy → App content"). Answers are prepared in `docs/PLAY-DECLARATIONS.md`:

| Form | What to enter |
|---|---|
| Privacy policy | `https://api.yourdomain.in/privacy` (the store listing can also link `https://api.yourdomain.in/terms`) |
| App access | "All or some functionality is restricted" → give a **test account** for Google's reviewers: create one in the app (a Gmail you own, verified), write its email + password here, and the instruction "Sign in; allow the permissions the app asks for." |
| Ads | **No** |
| Content rating | fill the questionnaire (no violence etc.) → usually "Everyone" / 3+ |
| Target audience | **18 and over** |
| News app | No |
| Data safety | copy from `docs/PLAY-DECLARATIONS.md` section 2 |
| Government app / financial features / health | None / No |
| Account deletion | `https://api.yourdomain.in/delete-account` |
| **Sensitive permissions** (Play asks when you upload, step 8.4) | the table in `docs/PLAY-DECLARATIONS.md` section 1 – paste the text; each needs a short **screen recording** of the feature (record with the phone's screen recorder, upload to YouTube as "Unlisted", paste the link) |
| VPN | text in `docs/play-vpn-declaration.md` |

**8.3 Store listing** (Grow → Store presence → Main store listing): short description (80 characters), full
description, app icon 512×512, feature graphic 1024×500, at least 2 phone screenshots (take them on the phone), category
**Tools**, your email. A ready text you can paste:

> Short: *Stops scam calls, fake websites, dangerous app files and account takeover – in English and Hindi.*
>
> Full: *FraudShield protects you from the scams of today: fake bank and UPI websites are blocked in every browser, scam
> calls are warned about or ended, app files sent on WhatsApp are taken away before they can install anything, apps
> that steal SMS or show ads over your screen are found, and WhatsApp / Telegram account takeover attempts are spotted.
> A family member can get an alert when a scam is stopped. Your messages, contacts and call log never leave your phone.*

**8.4 First upload – internal testing** (Test and release → Testing → Internal testing → Create new release):
- Accept **Play App Signing** (Google keeps the real signing key; your upload key only uploads).
- Upload `FraudShield-1.0.0+1.aab`, release name "1.0.0", notes "First release".
- Add your own Gmail as a tester, save, roll out. Open the "Copy link" on your phone and install from Play.

**8.5 Make Google sign-in work in the Play version (important):** Play re-signs the app with **its own key**, so
Firebase must know that key too:
1. Play Console → your app → **Test and release → Setup → App integrity → App signing** → copy the
   **App signing key certificate SHA-1** and **SHA-256**.
2. console.firebase.google.com → project **fraudshield-e6d90** → Project settings → Your apps → Android
   `com.fraudshield.app` → **Add fingerprint** → paste both.
3. Download the new **google-services.json** there and replace `E:\fraud detection\mobile\android-native\google-services.json`.
4. Raise the version in `mobile/pubspec.yaml` (`1.0.0+2`), build again (step 6), upload the new `.aab` to internal testing.

**Check:** on a phone that installed FraudShield **from Play**, "Continue with Google" signs you in.

---

## 9. Closed test, then production

1. **Closed testing** (recommended, ~1 week): Testing → Closed testing → create a track, add 10–20 testers' Gmail
   addresses (family / friends), promote the internal release to it. How to collect and sort feedback: `docs/BETA.md`.
2. Fix nothing yourself unless needed – most reports are "where is setting X" (the app's search finds every setting).
3. **Production:** Test and release → Production → Create release → "Add from library" (the tested `.aab`) →
   **Staged rollout 20 %** → after 2–3 days without crashes (Play Console → Quality → Android vitals) → **100 %**.

Google's review of the first production release can take **3–7 days**. If it is rejected, the email says which
policy; see section 11.

---

## 10. Every update later

**App update:**
```bash
cd "/e/fraud detection"
# 1. raise the version in mobile/pubspec.yaml (the number after + must go up)
bash mobile/tool/build_release.sh api.yourdomain.in
# 2. Play Console -> Production -> Create new release -> upload mobile/build/release/<version>/FraudShield-<version>.aab
```
**Server update** (on the server):
```bash
cd /opt/fraudshield && bash deploy/backup/pg_backup.sh     # backup first
sudo git pull && docker compose -f deploy/docker-compose.prod.yml --env-file deploy/.env.prod --profile localdb up -d --build
```
**Admin page:** `https://api.yourdomain.in/admin` – sign in with the `ADMIN_EMAIL` account (create it in the app first,
then restart the server once: `docker compose ... restart api`). There you confirm community reports, block / allow
sites, mark apps GOOD / BAD (a BAD app with its signing certificate is caught under any name).

**Certificate pinning end date:** the pinned list (Let's Encrypt ISRG Root X1 / X2, ZeroSSL USERTrust RSA / ECC) works
until **1 June 2028**; after that the app automatically falls back to Android's normal checks so it never locks itself
out. Before mid-2028, refresh the list (Let's Encrypt is moving to new roots "ISRG Root YE / YR"), change the date in
`mobile/lib/core/pinning.dart` (`kPinUntil`) and `mobile/android-native/kotlin/PinnedTls.kt` (`UNTIL`), and publish an
update.

**Block lists** (fake sites, ads, malware): refresh about once a month – on your PC run
`python -I ml/blocklists/build_blocklists.py --download` and copy the files to the server as in 4.5; phones download them by themselves.

---

## 11. If something goes wrong

| Problem | Fix |
|---|---|
| App says "Can't reach the FraudShield server" | Phone has no internet (Wi-Fi and mobile data off), or the server is down: open `https://api.yourdomain.in/actuator/health`. On the server: `docker compose -f deploy/docker-compose.prod.yml --env-file deploy/.env.prod ps` and `... logs api --tail 100`. |
| Google sign-in fails only in the Play version | Step 8.5 not done (Play's signing fingerprints missing in Firebase). |
| Play rejects `READ_CALL_LOG` / `PROCESS_OUTGOING_CALLS` | Choose the "Caller ID, spam detection and blocking" exception. If still refused: delete those two names from the permission list in `mobile/tool/setup_android.sh`, raise the version, rebuild, upload. Call Guard still works. |
| Play rejects `USE_FULL_SCREEN_INTENT` | Delete `'USE_FULL_SCREEN_INTENT',` from `mobile/tool/setup_android.sh`, raise the version, rebuild. Alerts still come as high-priority notifications. |
| Play rejects All files access | Answer that the app is an **antivirus / device-security** app that scans downloaded and received files (WhatsApp, Telegram, Download) – the demo video must show the "Blocked app files" screen. |
| VPN rejected | Make sure the video shows the in-app VPN explanation screen before Android's VPN prompt (`docs/play-vpn-declaration.md`). |
| Website blocked by mistake | User: Settings → Trusted sites. You: admin page → block list / link feedback. |
| HTTPS certificate error | DNS A record must point to the server; ports 80 and 443 open (`sudo ufw status`); `docker compose ... logs caddy`. |
| Lost the upload key | Play Console → App integrity → "Request upload key reset" (Play App Signing makes this possible). |
| App can't connect after you changed the server's certificate provider | The release app trusts only **Let's Encrypt** and **ZeroSSL** certificates for its own server (certificate pinning, 8.9) - Caddy uses exactly these, so normally nothing to do. If you ever put the server behind another provider (e.g. Cloudflare proxy), build once with pinning off: add `--dart-define=PIN_CAS=off` to the `DEFINES` line in `mobile/tool/build_release.sh`, or add that provider's root certificate to `mobile/assets/pins/api-roots.pem` **and** `mobile/lib/core/pinning.dart`. |

---

## 12. What is finished and what is optional

**Finished and tested** (see `docs/03-ROADMAP.md`, 200+ of 226 items): fake-website blocking in Chrome, Firefox, Edge,
Brave and Samsung Internet with the "blocked by FraudShield" page; call forwarding checks; Call Shield; scam-message
warnings; app-file guard (APK from WhatsApp removed in under a second); apps from outside a store cut off and removed;
29 official bank / UPI / shopping apps verified by certificate; 17 malware signing keys; guardian alerts; Hindi.

**Optional, after launch (not needed for Play):**
- Telegram full control (22.2) – needs a long one-time build on a PC with more memory.
- A separate website "Pro" edition with ad blocking (22.4) – Play's policy does not allow ad blocking inside other
  apps, so the Play edition blocks trackers and malware only (`docs/ad-blocking-policy.md`).
- Testing on Samsung / Realme / Pixel phones (16.13, 8.13) – ask beta testers with those phones.
- Better risky-app scoring (6.1) and link-model accuracy (11.3) – improve with real beta data later.
- Paid family plan (22.3) – decide once you have users.

Good luck with the launch!
