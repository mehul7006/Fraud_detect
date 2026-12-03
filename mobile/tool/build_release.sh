#!/usr/bin/env bash
# Google Play release build in one step (docs/GO-LIVE-GUIDE.md, step 6). Run from the repo root in Git Bash:
#
#     bash mobile/tool/build_release.sh api.yourdomain.in            # the Play Store file (.aab)
#     bash mobile/tool/build_release.sh api.yourdomain.in --apk      # also a universal release .apk (testers / your phone)
#     bash mobile/tool/build_release.sh api.yourdomain.in --web      # website "Pro" edition: .apk WITH ad blocking
#                                                                      (never upload this one to Google Play - 22.4)
#
# Uses the version in mobile/pubspec.yaml (raise the number after "+" for EVERY upload), signs with the upload key in
# _devtools/keys (passwords in mobile/android/key.properties), builds the Play edition (no ad blocking), and keeps the
# files that turn crash reports back into readable code (build/symbols, mapping.txt) per version.
set -euo pipefail
HOST="${1:?usage: build_release.sh <api host, e.g. api.fraudshield.in> [--apk]}"
case "$HOST" in http*|*/*) echo "give only the host name, e.g. api.fraudshield.in"; exit 1;; esac
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$ROOT/mobile"
export PUB_CACHE="${PUB_CACHE:-$ROOT/_devtools/pub-cache}"
FLUTTER="${FLUTTER:-$(command -v flutter || echo /e/flutter/bin/flutter)}"
[ -f android/key.properties ] || { echo "android/key.properties missing - run: python tools/release/make_upload_key.py (once)"; exit 1; }

bash tool/setup_android.sh >/dev/null                               # native code + manifest into android/
cp android-native/kotlin/*.kt android/app/src/main/kotlin/com/fraudshield/app/
VER=$(grep -m1 '^version:' pubspec.yaml | awk '{print $2}')
EDITION=play; [ "${2:-}" = "--web" ] && EDITION=web
DEFINES=(--dart-define=API_BASE="https://$HOST/api/v1" --dart-define=PRIVACY_URL="https://$HOST/privacy" --dart-define=TERMS_URL="https://$HOST/terms" --dart-define=FS_FLAVOUR=$EDITION)
echo "== FraudShield $VER ($EDITION edition) for https://$HOST"
if [ "$EDITION" = web ]; then   # website download: one universal APK, ads blocked too; not for Google Play
  "$FLUTTER" build apk --release --obfuscate --split-debug-info="build/symbols/$VER-web" "${DEFINES[@]}"
  mkdir -p "build/release/$VER"
  cp build/app/outputs/flutter-apk/app-release.apk "build/release/$VER/FraudShield-Pro-$VER.apk"
  KEYTOOL="${KEYTOOL:-$(command -v keytool || echo /e/Android/jdk-17.0.2/bin/keytool)}"
  echo "== signed by:"; "$KEYTOOL" -printcert -jarfile "build/release/$VER/FraudShield-Pro-$VER.apk" | grep -m2 -E "Owner|SHA256"
  echo "== done: mobile/build/release/$VER/FraudShield-Pro-$VER.apk (website edition - do NOT upload to Google Play)"
  exit 0
fi
"$FLUTTER" build appbundle --release --obfuscate --split-debug-info="build/symbols/$VER" "${DEFINES[@]}"
if [ "${2:-}" = "--apk" ]; then   # universal APK (arm64 + armv7 + x86_64): installs on any phone, e.g. shared on WhatsApp for testers
  "$FLUTTER" build apk --release --obfuscate --split-debug-info="build/symbols/$VER" "${DEFINES[@]}"
fi
mkdir -p "build/release/$VER"
cp build/app/outputs/bundle/release/app-release.aab "build/release/$VER/FraudShield-$VER.aab"
cp build/app/outputs/mapping/release/mapping.txt "build/release/$VER/mapping.txt" 2>/dev/null || true
[ -f build/app/outputs/flutter-apk/app-release.apk ] && [ "${2:-}" = "--apk" ] && cp build/app/outputs/flutter-apk/app-release.apk "build/release/$VER/FraudShield-$VER.apk"
KEYTOOL="${KEYTOOL:-$(command -v keytool || echo /e/Android/jdk-17.0.2/bin/keytool)}"
echo "== signed by:"; "$KEYTOOL" -printcert -jarfile "build/release/$VER/FraudShield-$VER.aab" | grep -m2 -E "Owner|SHA256"
echo "== done: mobile/build/release/$VER/ (upload FraudShield-$VER.aab to Play Console; keep mapping.txt and build/symbols/$VER)"
