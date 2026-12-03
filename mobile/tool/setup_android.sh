#!/usr/bin/env bash
# Generates the Android shell for the Flutter app and merges our native Kotlin code + manifest entries.
# Idempotent: safe to run again. Used locally, in Docker verification and in CI.
# Usage (from the mobile/ folder):  bash tool/setup_android.sh
set -euo pipefail
cd "$(dirname "$0")/.."

PKG_DIR=android/app/src/main/kotlin/com/fraudshield/app

# Flutter lives on E: on the dev PC (E:\flutter); use it when it is not on PATH, and fail loudly otherwise
if ! command -v flutter >/dev/null 2>&1; then
  for d in /e/flutter/bin /mnt/e/flutter/bin; do [ -x "$d/flutter" ] && export PATH="$d:$PATH" && break; done
fi
command -v flutter >/dev/null 2>&1 || { echo "setup_android.sh: flutter not found (add E:\\flutter\\bin to PATH)" >&2; exit 1; }

flutter create . --platforms=android --org com.fraudshield --project-name fraudshield
rm -f test/widget_test.dart   # template test refers to a MyApp we don't have

# applicationId / namespace -> com.fraudshield.app (matches the Kotlin package)
grep -rl "com.fraudshield.fraudshield" android 2>/dev/null | xargs -r sed -i 's/com\.fraudshield\.fraudshield/com.fraudshield.app/g'
rm -rf android/app/src/main/kotlin/com/fraudshield/fraudshield
mkdir -p "$PKG_DIR"
cp android-native/kotlin/*.kt "$PKG_DIR/"

# unit tests for pure-Kotlin code (4.6): copy tests and add JUnit
mkdir -p android/app/src/test/kotlin/com/fraudshield/app
cp android-native/test/*.kt android/app/src/test/kotlin/com/fraudshield/app/ 2>/dev/null || true
for f in android/app/build.gradle.kts android/app/build.gradle; do
  if [ -f "$f" ] && ! grep -q "junit:junit" "$f"; then
    if [[ "$f" == *.kts ]]; then printf '
dependencies {
    testImplementation("junit:junit:4.13.2")
}
' >> "$f"
    else printf '
dependencies {
    testImplementation "junit:junit:4.13.2"
}
' >> "$f"; fi
  fi
done

# Windows with the project and the pub cache on different drives breaks Kotlin incremental caches
grep -q 'kotlin.incremental' android/gradle.properties || echo 'kotlin.incremental=false' >> android/gradle.properties
# the dev PC / CI runners have ~3 GB free: the template's 8 GB heap made Gradle swap (8-min debug builds, OOM kills)
sed -i 's/^org.gradle.jvmargs=.*/org.gradle.jvmargs=-Xmx2g -XX:MaxMetaspaceSize=768m -XX:ReservedCodeCacheSize=256m -XX:+HeapDumpOnOutOfMemoryError/' android/gradle.properties
# 20.5 QR scanner: ML Kit barcode model from Play services (unbundled, smaller APK) instead of inside the app
grep -q 'mobile_scanner.useUnbundled' android/gradle.properties || echo 'dev.steenbakker.mobile_scanner.useUnbundled=true' >> android/gradle.properties

# minSdk 26 (USSD API) - works for both groovy and kotlin gradle files
for f in android/app/build.gradle android/app/build.gradle.kts; do
  [ -f "$f" ] && sed -i 's/minSdk = flutter.minSdkVersion/minSdk = 26/; s/minSdkVersion flutter.minSdkVersion/minSdkVersion 26/' "$f"
done

# merge manifest entries (idempotent: each permission / component is added only if missing, so re-running
# the script on an existing android/ folder also picks up permissions added in later phases)
PYBIN=$(command -v python3 || command -v python)
"$PYBIN" - <<'PY'
p = 'android/app/src/main/AndroidManifest.xml'
m = open(p, encoding='utf-8').read()
perms = ['INTERNET', 'POST_NOTIFICATIONS', 'USE_FULL_SCREEN_INTENT', 'CALL_PHONE', 'READ_PHONE_STATE',
         'QUERY_ALL_PACKAGES', 'MANAGE_EXTERNAL_STORAGE', 'PACKAGE_USAGE_STATS', 'REQUEST_DELETE_PACKAGES',
         'FOREGROUND_SERVICE', 'FOREGROUND_SERVICE_SYSTEM_EXEMPTED', 'RECEIVE_BOOT_COMPLETED',  # 12.x VPN
         'READ_CONTACTS', 'READ_CALL_LOG', 'PROCESS_OUTGOING_CALLS',  # 16.x call guard: optional, never-block-known-people (Play call-log declaration)
         'REQUEST_IGNORE_BATTERY_OPTIMIZATIONS',
         'SYSTEM_ALERT_WINDOW',
         'CAMERA',  # 20.5 scan a QR before paying (asked only when the scanner opens)
         'ANSWER_PHONE_CALLS']  # 19.3 Call Shield: end a scam call by itself (TelecomManager.endCall, runtime permission)  # blocked fake site -> warning page over the browser (Play: security / anti-fraud use)  # one-tap "Allow" for Android's battery exemption (Play declaration: VPN / security)
add = ''.join(f'    <uses-permission android:name="android.permission.{x}"/>\n' for x in perms
              if f'android.permission.{x}"' not in m)
# 5.8: old storage permissions, Android 8-10 only
for x in ['READ_EXTERNAL_STORAGE', 'WRITE_EXTERNAL_STORAGE']:
    if f'android.permission.{x}"' not in m:
        add += f'    <uses-permission android:name="android.permission.{x}" android:maxSdkVersion="29"/>\n'
if add:
    m = m.replace('<application', add + '    <application', 1)
if 'GET_INSTALLED_APPS' not in m:  # Xiaomi/HyperOS own permission: lets the background access watch see the app list
    m = m.replace('<application', '<uses-permission android:name="com.android.permission.GET_INSTALLED_APPS"/>\n    <application', 1)
if 'android.hardware.camera"' not in m:  # 20.5: CAMERA must not make Play hide the app from phones without a camera
    m = m.replace('<application', '<uses-feature android:name="android.hardware.camera" android:required="false"/>\n    <application', 1)
if 'requestLegacyExternalStorage' not in m:
    m = m.replace('<application', '<application android:requestLegacyExternalStorage="true"', 1)
if 'AdNotificationListener' not in m:
    svc = ('        <service android:name=".AdNotificationListener" android:exported="true" '
           'android:label="FraudShield link and ad monitor" '
           'android:permission="android.permission.BIND_NOTIFICATION_LISTENER_SERVICE">\n'
           '            <intent-filter><action android:name="android.service.notification.NotificationListenerService"/></intent-filter>\n'
           '        </service>\n')
    m = m.replace('</application>', svc + '    </application>', 1)
if 'FraudVpnService' not in m:  # Phase 12: DNS-only VPN + restart after reboot
    vpn = ('        <service android:name=".FraudVpnService" android:exported="false" '
           'android:permission="android.permission.BIND_VPN_SERVICE" android:foregroundServiceType="systemExempted">\n'
           '            <intent-filter><action android:name="android.net.VpnService"/></intent-filter>\n'
           '            <meta-data android:name="android.net.VpnService.SUPPORTS_ALWAYS_ON" android:value="true"/>\n'
           '        </service>\n'
           '        <receiver android:name=".VpnBootReceiver" android:exported="false">\n'
           '            <intent-filter><action android:name="android.intent.action.BOOT_COMPLETED"/>'
           '<action android:name="android.intent.action.MY_PACKAGE_REPLACED"/></intent-filter>\n'
           '        </receiver>\n')
    m = m.replace('</application>', vpn + '    </application>', 1)
if 'CallGuardService' not in m:  # Phase 16: call screening (role "Caller ID & spam", Android 10+) + notification buttons
    cg = ('        <service android:name=".CallGuardService" android:exported="true" '
          'android:permission="android.permission.BIND_SCREENING_SERVICE">\n'
          '            <intent-filter><action android:name="android.telecom.CallScreeningService"/></intent-filter>\n'
          '        </service>\n'
          '        <receiver android:name=".CallActionReceiver" android:exported="false"/>\n')
    m = m.replace('</application>', cg + '    </application>', 1)
if 'DebugCommandReceiver' not in m:  # automated device tests: adb-only (DUMP permission), no-op in release builds
    dbg = ('        <receiver android:name=".DebugCommandReceiver" android:exported="true" '
           'android:permission="android.permission.DUMP"/>\n')
    m = m.replace('</application>', dbg + '    </application>', 1)
if 'WeeklyReportJob' not in m:  # 20.7 weekly safety report notification (own job)
    wj = ('        <service android:name=".WeeklyReportJob" android:exported="false" '
          'android:permission="android.permission.BIND_JOB_SERVICE"/>\n')
    m = m.replace('</application>', wj + '    </application>', 1)
if 'HealthJob' not in m:  # self-check every 15 min (protection working? forwarding on?) - Android's job scheduler
    hj = ('        <service android:name=".HealthJob" android:exported="false" '
          'android:permission="android.permission.BIND_JOB_SERVICE"/>\n')
    m = m.replace('</application>', hj + '    </application>', 1)
if 'OutgoingCallReceiver' not in m:  # call-forwarding watch: a dialled *401* / **21* code, Android 8+ any maker (protected system broadcast)
    m = m.replace('</application>', '        <receiver android:name=".OutgoingCallReceiver" android:exported="true"><intent-filter>'
                  '<action android:name="android.intent.action.NEW_OUTGOING_CALL"/></intent-filter></receiver>\n    </application>', 1)
if 'CallShieldReceiver' not in m:  # 21.12 "Scam call? Tap here" (own notification only, not exported)
    m = m.replace('</application>', '        <receiver android:name=".CallShieldReceiver" android:exported="false"/>\n    </application>', 1)
if 'android.intent.action.SEND' not in m:
    share = ('            <intent-filter><action android:name="android.intent.action.SEND"/>'
             '<category android:name="android.intent.category.DEFAULT"/><data android:mimeType="text/plain"/></intent-filter>\n')
    m = m.replace('</activity>', share + '        </activity>', 1)
open(p, 'w', encoding='utf-8').write(m)
print('manifest merged')
PY

# Debug + profile (test) builds only: allow plain http so the emulator (http://10.0.2.2:<port>) and real phones on the
# home Wi-Fi (profile = small sideload test APK, http://<PC LAN IP>:18080) can reach a local backend.
# Release builds are NOT touched and stay https-only (Android default for apps targeting API 28+).
"$PYBIN" - <<'PY'
for p in ('android/app/src/debug/AndroidManifest.xml', 'android/app/src/profile/AndroidManifest.xml'):
    m = open(p, encoding='utf-8').read()
    if 'usesCleartextTraffic' in m:
        print(p, 'already allows cleartext'); continue
    m = m.replace('</manifest>', '    <application android:usesCleartextTraffic="true"/>\n</manifest>', 1)
    open(p, 'w', encoding='utf-8').write(m)
    print(p, ': cleartext allowed (debug/profile test builds only)')
PY

# 8.9 + 9.5: release signing from android/key.properties, R8 shrink/obfuscate, refuse debug-signed release builds
"$PYBIN" tool/release_gradle.py
# 7.3 + 9.6: Firebase (push alerts, crash reports) when android-native/google-services.json is present
"$PYBIN" tool/firebase_gradle.py
# 18.9: Play / website build flag (--dart-define=FS_FLAVOUR=play|web) -> BuildConfig.FS_FLAVOUR
"$PYBIN" tool/flavour_gradle.py
"$PYBIN" tool/pin_gradle.py   # 8.9 certificate pinning switch

flutter pub get
echo "Android setup complete."

# UI: Aurora Shield app icon (adaptive, vector) + splash, and the proper app name in the launcher
cp -r android-native/res/. android/app/src/main/res/
rm -f android/app/src/main/res/mipmap-*/ic_launcher.png.unused 2>/dev/null
sed -i 's/android:label="fraudshield"/android:label="FraudShield"/' android/app/src/main/AndroidManifest.xml
