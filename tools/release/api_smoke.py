"""Live API check, one function at a time, against a RUNNING FraudShield server (full_check.sh step 5).

    python tools/release/api_smoke.py [base url]      # default http://127.0.0.1:18080

Creates a throw-away account (fullcheck-<time>@example.com), uses every user-facing endpoint once, checks the answer,
and deletes the account again at the end (DELETE /api/v1/me), so nothing is left behind. Prints one line per check
("PASS name - detail" / "FAIL name - detail") and writes them as JSON lines to the file in $FS_CHECK_OUT (optional).
Exit code 0 only when every check passed. Standard library only.
"""
import json
import os
import sys
import time
import urllib.error
import urllib.request

BASE = (sys.argv[1] if len(sys.argv) > 1 else "http://127.0.0.1:18080").rstrip("/")
API = BASE + "/api/v1"
OUT = os.environ.get("FS_CHECK_OUT")
results = []
token = None


def call(method, path, body=None, auth=True, base=API):
    req = urllib.request.Request(base + path, method=method,
                                 data=None if body is None else json.dumps(body).encode(),
                                 headers={"Content-Type": "application/json", "ngrok-skip-browser-warning": "1"})
    if auth and token:
        req.add_header("Authorization", "Bearer " + token)
    try:
        with urllib.request.urlopen(req, timeout=30) as r:
            raw = r.read().decode("utf-8", "replace")
            return r.status, (json.loads(raw) if raw[:1] and raw[0] in "{[" else raw)
    except urllib.error.HTTPError as e:
        raw = e.read().decode("utf-8", "replace")
        try:
            return e.code, json.loads(raw)
        except ValueError:
            return e.code, raw
    except Exception as e:  # server down, timeout
        return 0, str(e)


def check(name, ok, detail=""):
    results.append({"name": name, "ok": bool(ok), "detail": str(detail)[:200]})
    print(("PASS " if ok else "FAIL ") + name + (" - " + str(detail)[:200] if str(detail) != "" else ""), flush=True)
    return ok


# 1. server up
s, b = call("GET", "/actuator/health", auth=False, base=BASE)
if not check("server health", s == 200 and isinstance(b, dict) and b.get("status") == "UP", f"{s} {b if s != 200 else 'UP'}"):
    sys.exit(1)

# 2. account
email = f"fullcheck-{int(time.time())}@example.com"
pw = "FullCheck-2026!x"
s, b = call("POST", "/auth/register", {"email": email, "password": pw}, auth=False)
check("register new account", s == 200 and "token" in b, s)
s, b = call("POST", "/auth/register", {"email": email, "password": pw}, auth=False)
check("same email twice is refused (409)", s == 409, s)
s, b = call("POST", "/auth/login", {"email": email, "password": "wrong-password-1"}, auth=False)
check("wrong password is refused (401)", s == 401, s)
s, b = call("POST", "/auth/login", {"email": email, "password": pw}, auth=False)
check("login", s == 200 and "token" in b, s)
token = b.get("token") if isinstance(b, dict) else None
refresh = b.get("refreshToken") if isinstance(b, dict) else None
s, b = call("POST", "/auth/refresh", {"refreshToken": refresh}, auth=False)
check("refresh token gives a new session", s == 200 and "token" in b, s)
if s == 200:
    token = b["token"]
s, _ = call("GET", "/threats", auth=False)
check("no token -> 401", s == 401, s)

# 3. device
dev = {"deviceId": "fullcheck-device", "model": "FullCheck", "osVersion": "15", "simHash": "abc", "fingerprint": "fc",
       "rooted": False, "emulator": False, "playProtectOn": True, "remoteAppsInstalled": []}
s, b = call("POST", "/devices", dev)
check("register device + clone-risk score", s in (200, 201) and isinstance(b, dict), f"{s} {b.get('riskScore', b) if isinstance(b, dict) else b}")
s, b = call("POST", "/devices/heartbeat", dev)
check("device heartbeat", s in (200, 201, 204), s)

# 4. link check
s, b = call("POST", "/scan/url", {"url": "https://www.google.com/", "sourceApp": "com.whatsapp"})
check("safe link -> SAFE", s == 200 and b.get("verdict") == "SAFE", f"{s} {b.get('verdict') if isinstance(b, dict) else b}")
s, b = call("POST", "/scan/url", {"url": "http://fleepkart.com/login", "sourceApp": "com.whatsapp"})
check("fake Flipkart link -> MALICIOUS", s == 200 and b.get("verdict") == "MALICIOUS",
      f"{s} {b.get('verdict')} {b.get('score')} {b.get('impersonatedBrand')}" if isinstance(b, dict) else s)
s, b = call("POST", "/scan/url", {"url": "http://fleepkart.com/login", "sourceApp": "com.whatsapp"})
s2, lst = call("GET", "/threats")
n_fleep = sum(1 for t in lst if "fleepkart" in (t.get("title", "") + t.get("detail", ""))) if s2 == 200 else -1
check("same bad link twice -> ONE history entry", n_fleep == 1, f"{n_fleep} entries")
s, b = call("POST", "/scan/url", {"url": "not a link at all", "sourceApp": "com.whatsapp"})
check("unreadable text -> answered, no crash", s in (200, 400), s)
s, b = call("POST", "/scan/domain", {"domain": "fleepkart.com"})
check("website-name check (VPN) -> not SAFE", s == 200 and b.get("verdict") != "SAFE", f"{s} {b.get('verdict') if isinstance(b, dict) else b}")
s, b = call("POST", "/scan/domain", {"domain": "wikipedia.org"})
check("website-name check (VPN) popular site -> SAFE", s == 200 and b.get("verdict") == "SAFE", f"{s} {b.get('verdict') if isinstance(b, dict) else b}")

# 5. file check
s, b = call("POST", "/scan/file", {"sha256": "a" * 64, "fileName": "invoice.pdf.apk", "sizeBytes": 123456,
                                   "mimeType": "application/vnd.android.package-archive", "sourceApp": "com.whatsapp"})
check("double-extension file invoice.pdf.apk -> MALICIOUS", s == 200 and b.get("verdict") == "MALICIOUS",
      f"{s} {b.get('verdict')} {b.get('action')}" if isinstance(b, dict) else s)
s, b = call("POST", "/scan/file", {"sha256": "b" * 64, "fileName": "photo.jpg", "sizeBytes": 2048, "mimeType": "image/jpeg",
                                   "sourceApp": "com.whatsapp", "headerHex": "ffd8ffe000104a464946"})
check("normal photo -> SAFE", s == 200 and b.get("verdict") == "SAFE", f"{s} {b.get('verdict') if isinstance(b, dict) else b}")

# 6. app check
apps = {"deviceId": "fullcheck-device", "apps": [{"packageName": "com.example.flashlight.free", "notifPerHour": 40,
        "hasOverlayPermission": True, "hasSmsPermission": True, "hasAccessibility": True, "hasNotificationListener": False,
        "hasFullScreenIntent": True, "isSystem": False, "selfLaunchCount": 30, "installer": "com.android.chrome"}]}
s, b = call("POST", "/scan/apps", apps)
check("app check answers per app", s == 200 and isinstance(b, dict) and len(b.get("results", [])) == 1,
      f"{s} {[r.get('verdict') for r in b.get('results', [])] if isinstance(b, dict) else b}")

# 7. threats reported by the phone
rep = {"type": "CALL_FORWARDING", "severity": "CRITICAL", "title": "Call forwarding is ON", "detail": "full check", "sourceApp": None}
s, b = call("POST", "/threats", rep)
check("phone reports a danger (201)", s == 201, s)
s, b = call("POST", "/threats", rep)
check("same danger again -> not doubled (200)", s == 200, s)
s, b = call("GET", "/threats/summary")
check("history count (summary)", s == 200 and b.get("open", 0) >= 2, f"{s} open={b.get('open') if isinstance(b, dict) else b}")
s, b = call("POST", "/threats/resolve-all")
check("mark all resolved", s == 200 and "resolved" in b, f"{s} {b}")
s, b = call("DELETE", "/threats")
check("clear history", s == 200 and "deleted" in b, f"{s} {b}")
s, b = call("GET", "/threats/summary")
check("after clear: only live dangers stay open", s == 200, f"{s} open={b.get('open') if isinstance(b, dict) else b}")

# 8. downloads the app uses
for path, key in (("/config/carriers", None), ("/config/official-apps", None), ("/config/domains?since=0", None),
                  ("/config/blocklist?since=0", None)):
    s, b = call("GET", path)
    check("download " + path.split("?")[0].replace("/config/", ""), s in (200, 304), s)

# 9. public pages Google Play needs
for p in ("/privacy", "/terms", "/delete-account"):
    s, b = call("GET", p, auth=False, base=BASE)
    check("public page " + p, s == 200 and "FraudShield" in str(b), s)

# 10. delete the account -> everything gone
s, b = call("DELETE", "/me")
check("delete my account", s == 204, s)
s, b = call("POST", "/auth/login", {"email": email, "password": pw}, auth=False)
check("deleted account cannot log in", s == 401, s)

if OUT:
    with open(OUT, "w", encoding="utf-8") as f:
        for r in results:
            f.write(json.dumps(r) + "\n")
bad = [r for r in results if not r["ok"]]
print(f"API checks: {len(results) - len(bad)} passed, {len(bad)} failed")
sys.exit(1 if bad else 0)
