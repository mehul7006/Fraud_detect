#!/usr/bin/env bash
# FULL CHECK before a release: every test of every part, one after another, then one report listing each test.
#
#     bash tools/release/full_check.sh                 # everything (about 25-35 minutes)
#     bash tools/release/full_check.sh --quick         # skip the server tests in Docker (about 8 minutes)
#
# Steps (one heavy job at a time - this PC has little free memory):
#   1. Server: all unit + integration tests on a real PostgreSQL (Docker, mvn verify, coverage gate)
#   2. App code: flutter analyze (no errors / warnings)
#   3. App: every Flutter test (screens, logic, texts in English + Hindi)
#   4. Android side: every Kotlin unit test (VPN, Call Shield, link alerts, permissions ...)
#   5. Live API: api_smoke.py against the running server (own throw-away account, deleted at the end)
#   6. Phone: phone_check.sh on the connected phone (read-only)
#   7. Documents: no unfilled [placeholders] left in the legal pages (except the two filled when the server is live)
# Report: docs/evidence/full-test-report.md (summary + every single test with PASS / FAIL). Logs: _devtools/fullcheck/
# Exit code 0 only when nothing failed.
set -u
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"; cd "$ROOT"
OUT="$ROOT/_devtools/fullcheck"; rm -rf "$OUT"; mkdir -p "$OUT/backend" "$OUT/kotlin"
export PUB_CACHE="${PUB_CACHE:-$ROOT/_devtools/pub-cache}"
export JAVA_HOME="${JAVA_HOME:-/e/Android/jdk-17.0.2}"
FLUTTER="${FLUTTER:-$(command -v flutter || echo /e/flutter/bin/flutter)}"
API="${FS_CHECK_API:-http://127.0.0.1:18080}"
QUICK=0; [ "${1:-}" = "--quick" ] && QUICK=1
STEPS="$OUT/steps.tsv"; : > "$STEPS"
step() {  # step <name> <log> <command...>
  local name=$1 log=$2; shift 2
  local t0=$(date +%s); echo "== $name ..."
  "$@" > "$log" 2>&1; local rc=$?
  local sec=$(( $(date +%s) - t0 ))
  if [ $rc = 0 ]; then echo "   PASS ($sec s)"; elif [ $rc = 2 ]; then echo "   SKIPPED ($sec s)"; else echo "   FAIL ($sec s) - see $log"; fi
  printf "%s\t%s\t%s\t%s\n" "$name" "$rc" "$sec" "$log" >> "$STEPS"
}

backend() {
  local W; W=$(cygpath -m "$ROOT" 2>/dev/null || echo "$ROOT"); local O; O=$(cygpath -m "$OUT/backend" 2>/dev/null || echo "$OUT/backend")
  MSYS_NO_PATHCONV=1 docker run --rm --memory 2g -e MAVEN_OPTS=-Xmx500m -v "$W":/repo:ro -v "$O":/out -v m2cache:/root/.m2 \
    -v /var/run/docker.sock:/var/run/docker.sock -e TESTCONTAINERS_HOST_OVERRIDE=host.docker.internal \
    maven:3.9-eclipse-temurin-21 sh -c 'mkdir -p /w/mobile/test && cp -r /repo/backend /w/backend && cp -r /repo/mobile/test/fixtures /w/mobile/test/ && cd /w/backend && rm -rf target && mvn -B -ntp verify; rc=$?; cp target/surefire-reports/TEST-*.xml target/failsafe-reports/TEST-*.xml /out/ 2>/dev/null; cp target/model-metrics.md /out/ 2>/dev/null; exit $rc'
}
analyze() { cd "$ROOT/mobile" && bash tool/setup_android.sh >/dev/null && "$FLUTTER" analyze; }
flutter_tests() { cd "$ROOT/mobile" && "$FLUTTER" test --reporter json > "$OUT/flutter.json"; }
kotlin() {
  cd "$ROOT/mobile" && cp android-native/kotlin/*.kt android/app/src/main/kotlin/com/fraudshield/app/ \
    && mkdir -p android/app/src/test/kotlin/com/fraudshield/app && cp android-native/test/*.kt android/app/src/test/kotlin/com/fraudshield/app/ \
    && cd android && ./gradlew :app:testDebugUnitTest --console=plain; local rc=$?
  cp "$ROOT"/mobile/build/app/test-results/testDebugUnitTest/TEST-*.xml "$OUT/kotlin/" 2>/dev/null
  ./gradlew --stop >/dev/null 2>&1; return $rc
}
api() { FS_CHECK_OUT="$OUT/api.jsonl" python "$ROOT/tools/release/api_smoke.py" "$API"; }
phone() { bash "$ROOT/tools/release/phone_check.sh" "${FS_PHONE:-}"; }
docs_check() {
  python - "$ROOT" <<'EOF'
import re, sys, os
root = sys.argv[1]; bad = 0
allowed = {"[region]", "[web deletion page]", "[name]"}  # [name] = example text in the guardian alert
for f in ("docs/PRIVACY-POLICY.md", "docs/TERMS-OF-USE.md", "docs/ACCOUNT-DELETION.md"):
    t = open(os.path.join(root, f), encoding="utf-8").read()
    left = sorted(set(re.findall(r"\[[A-Za-z][A-Za-z ,/-]{1,40}\]", t)) - allowed)
    print(("FAIL " if left else "PASS ") + f + (" - unfilled: " + ", ".join(left) if left else ""))
    bad += bool(left)
sys.exit(1 if bad else 0)
EOF
}

echo "FraudShield full check - $(date '+%Y-%m-%d %H:%M')"
if [ $QUICK = 0 ]; then step "1 Server tests (unit + integration, PostgreSQL)" "$OUT/backend.log" backend
else printf "%s\t2\t0\t-\n" "1 Server tests (unit + integration, PostgreSQL)" >> "$STEPS"; echo "== 1 Server tests: skipped (--quick)"; fi
step "2 App code analysis (flutter analyze)" "$OUT/analyze.log" analyze
step "3 App tests (Flutter)" "$OUT/flutter.log" flutter_tests
step "4 Android-side tests (Kotlin)" "$OUT/kotlin.log" kotlin
step "5 Live API, one function at a time" "$OUT/api.log" api
step "6 Phone health check (read-only)" "$OUT/phone.log" phone
step "7 Legal documents filled in" "$OUT/docs.log" docs_check
python "$ROOT/tools/release/full_check_report.py" "$OUT" "$ROOT/docs/evidence/full-test-report.md"
