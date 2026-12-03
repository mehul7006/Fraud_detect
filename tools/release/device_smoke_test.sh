#!/usr/bin/env bash
# 8.13: smoke test of FraudShield on ONE emulator (Android version matrix). Usage: matrix_one.sh <avd> <label>
# Boots headless, installs the x86_64 debug APK, starts the app, checks: no crash, process alive, the native parts
# answer (app-file guard, website protection status, Call Shield status, message check), notification listener binds,
# block-page overlay permission grantable. Then shuts the emulator down. Never touches the real phones.
export MSYS_NO_PATHCONV=1
AVD=$1; LABEL=$2
SDK="E:/Android/Sdk"
export ANDROID_AVD_HOME="E:/fraud detection/_devtools/avd" ANDROID_SDK_ROOT="$SDK" ANDROID_HOME="$SDK"
ADB="$SDK/platform-tools/adb.exe"
APK="E:/fraud detection/_devtools/apk/FraudShield-x64-debug.apk"
PORT=5580; SER="emulator-$PORT"
"$SDK/emulator/emulator.exe" -avd "$AVD" -port $PORT -no-window -no-audio -no-boot-anim -no-snapshot -gpu swiftshader_indirect -memory 1536 > "$TEMP/emu-$AVD.log" 2>&1 &
EMU_PID=$!
$ADB -s $SER wait-for-device
for i in $(seq 1 120); do [ "$($ADB -s $SER shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')" = 1 ] && break; sleep 3; done
REL=$($ADB -s $SER shell getprop ro.build.version.release | tr -d '\r'); SDKV=$($ADB -s $SER shell getprop ro.build.version.sdk | tr -d '\r')
echo "== $LABEL: Android $REL (API $SDKV) booted after ~$((i*3)) s"
$ADB -s $SER shell settings put global package_verifier_enable 0 >/dev/null 2>&1
$ADB -s $SER uninstall com.fraudshield.app >/dev/null 2>&1
echo "install: $($ADB -s $SER install -t "$APK" 2>&1 | tr -d "" | grep -E "Success|Failure" | tail -1)"
echo "installed version: $($ADB -s $SER shell dumpsys package com.fraudshield.app | grep -m1 -oE "versionName=[^ ]+" | tr -d "")"
$ADB -s $SER logcat -c
$ADB -s $SER shell cmd notification allow_listener com.fraudshield.app/com.fraudshield.app.AdNotificationListener >/dev/null 2>&1
$ADB -s $SER shell appops set com.fraudshield.app SYSTEM_ALERT_WINDOW allow >/dev/null 2>&1
$ADB -s $SER shell monkey -p com.fraudshield.app -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1
sleep 25
PIDV=$($ADB -s $SER shell pidof com.fraudshield.app | tr -d '\r')
echo "app process: ${PIDV:-NOT RUNNING}"
for c in apkGuard vpnStatus callShield msgTextCheck blockStats; do
  $ADB -s $SER shell am broadcast -n com.fraudshield.app/.DebugCommandReceiver --es cmd $c --ez on true >/dev/null 2>&1
done
sleep 4
$ADB -s $SER logcat -d -s FraudShieldDebug:* | sed 's/.*FraudShieldDebug: //' | cut -c1-150 | sed 's/^/  /'
echo "listener: $($ADB -s $SER logcat -d | grep -c 'notification listener: connected') connected event(s)"
echo "crashes: $($ADB -s $SER logcat -d -b crash | grep -c 'com.fraudshield')  (FATAL lines: $($ADB -s $SER logcat -d | grep -cE 'FATAL EXCEPTION.*|AndroidRuntime.*com.fraudshield'))"
$ADB -s $SER exec-out screencap -p > "$TEMP/matrix-$AVD.png"
$ADB -s $SER emu kill >/dev/null 2>&1
sleep 8; kill $EMU_PID 2>/dev/null
echo "== $LABEL done"
