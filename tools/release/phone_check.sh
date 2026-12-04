#!/usr/bin/env bash
# Read-only health check of FraudShield on a connected phone (full_check.sh step 6). Never taps, never installs,
# never changes a setting, never dials anything. One line per check: "PASS name - detail" / "FAIL ..." / "INFO ...".
#
#     bash tools/release/phone_check.sh [adb serial]        # default: the first connected phone
ADB="${ADB:-/e/Android/Sdk/platform-tools/adb.exe}"
SER="${1:-$("$ADB" devices | awk 'NR>1 && $2=="device"{print $1; exit}')}"
[ -n "$SER" ] || { echo "SKIP no phone connected"; exit 2; }
A() { "$ADB" -s "$SER" "$@" 2>/dev/null | tr -d '\r'; }
P=com.fraudshield.app; FAILS=0
ok()   { echo "PASS $1${2:+ - $2}"; }
bad()  { echo "FAIL $1${2:+ - $2}"; FAILS=$((FAILS+1)); }
chk()  { if [ "$2" = 1 ]; then ok "$1" "$3"; else bad "$1" "$3"; fi; }

MODEL=$(A shell getprop ro.product.model); REL=$(A shell getprop ro.build.version.release)
echo "INFO phone $MODEL, Android $REL"
VER=$(A shell dumpsys package $P | grep -m1 -oE "versionName=[^ ]+")
chk "app installed" "$([ -n "$VER" ] && echo 1)" "$VER"
PID=$(A shell pidof $P)
chk "app running" "$([ -n "$PID" ] && echo 1)" "pid ${PID:-none}"

VPN=$(A shell dumpsys connectivity | grep -m1 "VPN:$P")
chk "website protection (VPN) connected" "$([ -n "$VPN" ] && echo 1)"
if [ -n "$VPN" ]; then
  ROUTES=$(echo "$VPN" | grep -oE "Routes: \[[^]]*\]")
  # only the two DNS addresses go into the VPN; all other traffic goes straight to the internet (12.11 declaration)
  echo "$ROUTES" | grep -qE "0\.0\.0\.0/0|::/0" && bad "VPN carries only DNS (Play declaration)" "$ROUTES" \
    || ok "VPN carries only DNS (Play declaration)" "no default route"
fi

LIS=$(A shell settings get secure enabled_notification_listeners)
chk "notification access (scam message + link check)" "$(echo "$LIS" | grep -q "$P" && echo 1)"
ROLE=$(A shell cmd role get-role-holders android.app.role.CALL_SCREENING)
chk "call screening role (Call Guard)" "$(echo "$ROLE" | grep -q "$P" && echo 1)"

PERMS=$(A shell dumpsys package $P)
for p in POST_NOTIFICATIONS READ_PHONE_STATE ANSWER_PHONE_CALLS READ_CALL_LOG READ_CONTACTS; do
  chk "permission $p" "$(echo "$PERMS" | grep -q "android.permission.$p: granted=true" && echo 1)"
done
OV=$(A shell appops get $P SYSTEM_ALERT_WINDOW)
chk "display over other apps (block page)" "$(echo "$OV" | grep -q "allow" && echo 1)" "$OV"

FWD=$(A shell dumpsys telephony.registry | grep -m2 mCallForwarding | tr -d ' ' | tr '\n' ' ')
if echo "$FWD" | grep -q "true"; then bad "call forwarding is OFF" "$FWD - CHECK: Settings > Call forwarding"
else ok "call forwarding is OFF" "$FWD"; fi
LAST=$(A logcat -d -v time FraudShield:I '*:S' | grep "forwarding 3-min check" | tail -1 | cut -c1-90)
chk "background forwarding check runs" "$([ -n "$LAST" ] && echo 1)" "$LAST"

if [ -n "$PID" ]; then
  CR=$(A logcat -d -b crash | grep -c "Process: $P")
  chk "no app crash in the crash log" "$([ "$CR" = 0 ] && echo 1)" "$CR crash(es)"
fi
echo "INFO phone checks done, $FAILS failed"
[ "$FAILS" = 0 ]
