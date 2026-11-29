# Firebase Authentication setup (owner steps)

FraudShield signs people in with **Firebase Authentication**: email + password with a **verified email**, "Forgot
password?", and **Continue with Google**. The server (`POST /api/v1/auth/firebase`) accepts only verified Firebase
accounts. Project: **`fraudshield-e6d90`** (already used for push + Crashlytics).

## 1. Turn the sign-in methods on
Firebase console > project **fraudshield-e6d90** > **Build > Authentication** > **Get started** (first time) >
**Sign-in method**:
1. **Email/Password** > Enable (leave "Email link (passwordless)" off) > Save.
2. **Google** > Enable > choose the **project support email** > Save.

## 2. Add the app's signing fingerprints (needed for Google sign-in)
Firebase console > **Project settings** (gear) > **Your apps** > Android app `com.fraudshield.app` >
**Add fingerprint** - add all four:

| Key | SHA-1 | SHA-256 |
|---|---|---|
| Debug (this PC, `~/.android/debug.keystore`) | `B4:EB:DA:84:4D:3E:9D:7E:A6:B7:2D:FF:82:41:9A:E2:EF:FF:8D:50` | `E2:4D:3C:F4:EA:2D:3D:83:7E:B1:30:10:58:66:C6:7E:53:32:2B:1B:05:E0:6B:D1:AF:FC:6F:0D:1F:FD:2C:9B` |
| Release upload key (`_devtools/keys/fraudshield-upload.jks`) | `FD:9F:10:65:DC:6C:F8:A6:BF:7B:DC:E8:EB:40:FA:1C:E6:32:16:37` | `4F:EE:B5:55:C0:F0:23:15:24:E2:DE:F1:8A:F7:FC:EF:BA:98:99:2B:11:50:68:D9:CD:25:C4:1F:75:05:FD:31` |

After the app is on Google Play with **Play App Signing**, also add the **app signing key** fingerprints from
Play Console > Setup > App signing (Google re-signs the app; without those, Google sign-in fails for store installs).

## 3. Download the new config file
Still in Project settings > Your apps > **google-services.json** > Download, and replace
`mobile/android-native/google-services.json`. The new file contains the OAuth client that Google sign-in needs
(the current one has none - until it is replaced, the app shows "Google sign-in is not available yet").
Then rebuild (`mobile/tool/setup_android.sh` copies it into `android/app/`).

## 4. Recommended settings
- Authentication > **Settings > Password policy**: enforce - minimum length 8, require a number and a letter (the app
  and the server already check the same, plus a common-password list).
- Authentication > **Settings > User actions**: keep "Enable create (sign-up)" on; turn on **email enumeration
  protection**.
- Authentication > **Templates**: set the **Template language** (English; Hindi templates can be added) and the
  sender name "FraudShield" for *Email address verification* and *Password reset*.
- Authentication > **Settings > Authorized domains**: keep the defaults (no web sign-in is used).
- Google Cloud console > APIs & Services > Credentials: restrict the Android API key to the app
  (package `com.fraudshield.app` + the SHA-1s above).

## 5. Server
- `FIREBASE_PROJECT_ID=fraudshield-e6d90` (default already), and in production `AUTH_PASSWORD_LOGIN=false`
  (`deploy/.env.prod.example`) - the old direct password endpoints then answer 410.
- No service-account key is needed for sign-in: the server checks the ID token against Google's public keys.

## 6. Existing accounts ("verify on next login")
People who already had an email + password account create / sign in to their Firebase account with the **same
email** (or Google with that email). After the email is verified, the server links it to the same account - their
threat history and settings stay.

## 7. Developer / device tests
Debug builds made with `--dart-define=FS_DEV_PASSWORD_LOGIN=true` keep the old direct password sign-in so the
automated device test (`mobile/integration_test/app_flow_test.dart`) can run without an email inbox. Release builds
ignore that switch.
