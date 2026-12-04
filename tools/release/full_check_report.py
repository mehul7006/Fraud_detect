"""Builds docs/evidence/full-test-report.md from the results of full_check.sh: a summary per step and EVERY single test
with its result (server JUnit XML, Flutter JSON reporter, Kotlin JUnit XML, API and phone check lines).

    python tools/release/full_check_report.py <_devtools/fullcheck> <report.md>
Exit code 0 when no step failed.
"""
import collections
import datetime
import glob
import json
import os
import subprocess
import sys
import xml.etree.ElementTree as ET

OUT, REPORT = sys.argv[1], sys.argv[2]
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))


def junit(folder):
    """{class: [(test, status, seconds)]}"""
    res = collections.OrderedDict()
    for f in sorted(glob.glob(os.path.join(folder, "TEST-*.xml"))):
        try:
            root = ET.parse(f).getroot()
        except ET.ParseError:
            continue
        for tc in root.iter("testcase"):
            cls = tc.get("classname", "?").split(".")[-1]
            st = "PASS"
            if tc.find("failure") is not None or tc.find("error") is not None:
                st = "FAIL"
            elif tc.find("skipped") is not None:
                st = "SKIP"
            res.setdefault(cls, []).append((tc.get("name", "?"), st, float(tc.get("time", 0) or 0)))
    return res


def flutter(path):
    """{test file: [(test, status, seconds)]} from `flutter test --reporter json`."""
    suites, tests, res = {}, {}, collections.OrderedDict()
    if not os.path.exists(path):
        return res
    for line in open(path, encoding="utf-8", errors="replace"):
        line = line.strip()
        if not line.startswith("{"):
            continue
        try:
            e = json.loads(line)
        except ValueError:
            continue
        t = e.get("type")
        if t == "suite":
            suites[e["suite"]["id"]] = os.path.basename(e["suite"].get("path") or "?")
        elif t == "testStart":
            tests[e["test"]["id"]] = (e["test"]["name"], e["test"]["suiteID"], e["time"])
        elif t == "testDone" and not e.get("hidden"):
            name, sid, t0 = tests.get(e["testID"], ("?", None, e["time"]))
            if name.startswith("loading "):
                continue
            st = "SKIP" if e.get("skipped") else ("PASS" if e.get("result") == "success" else "FAIL")
            res.setdefault(suites.get(sid, "?"), []).append((name, st, (e["time"] - t0) / 1000))
    return res


def lines(path, prefix_ok=("PASS",), prefix_bad=("FAIL",)):
    out = []
    if os.path.exists(path):
        for l in open(path, encoding="utf-8", errors="replace"):
            l = l.rstrip()
            for p in prefix_ok + prefix_bad + ("SKIP", "INFO"):
                if l.startswith(p + " "):
                    out.append((l[len(p) + 1:], p, 0.0))
    return out


def count(groups):
    c = collections.Counter(st for tests in groups.values() for _, st, _ in tests)
    return c["PASS"], c["FAIL"], c["SKIP"]


steps = [l.rstrip("\n").split("\t") for l in open(os.path.join(OUT, "steps.tsv"), encoding="utf-8")]
parts = collections.OrderedDict()
parts["1"] = ("Server (Java, Spring Boot) - every unit + integration test", junit(os.path.join(OUT, "backend")))
parts["3"] = ("App (Flutter) - every test", flutter(os.path.join(OUT, "flutter.json")))
parts["4"] = ("Android side (Kotlin) - every test", junit(os.path.join(OUT, "kotlin")))
parts["5"] = ("Live API - one function at a time", {"api_smoke.py": lines(os.path.join(OUT, "api.log"))})
parts["6"] = ("Phone health check (read-only)", {"phone_check.sh": [x for x in lines(os.path.join(OUT, "phone.log")) if x[1] != "INFO"]})
parts["7"] = ("Legal documents", {"docs": lines(os.path.join(OUT, "docs.log"))})

try:
    commit = subprocess.run(["git", "-C", ROOT, "log", "-1", "--format=%h %s"], capture_output=True, text=True).stdout.strip()
except Exception:
    commit = "?"
md = ["# FraudShield full test report", "",
      f"_Made by `tools/release/full_check.sh` on {datetime.datetime.now():%Y-%m-%d %H:%M}, code version `{commit}`._", "",
      "## Summary", "", "| Step | Result | Tests passed | Failed | Skipped | Time |", "|---|---|---|---|---|---|"]
tp = tf = ts = 0
failed_steps = 0
for name, rc, sec, log in steps:
    key = name.split(" ", 1)[0]
    p = f = s = ""
    if key in parts:
        p, f, s = count(parts[key][1])
        tp += p; tf += f; ts += s
    result = "✅ PASS" if rc == "0" else ("⏭ skipped" if rc == "2" else "❌ FAIL")
    failed_steps += rc not in ("0", "2")
    md.append(f"| {name} | {result} | {p} | {f} | {s} | {int(sec) // 60} min {int(sec) % 60} s |")
md += ["", f"**Total: {tp} tests passed, {tf} failed, {ts} skipped. "
           + ("Everything works.**" if failed_steps == 0 and tf == 0 else f"{failed_steps} step(s) FAILED - see below.**"), ""]
mm = os.path.join(OUT, "backend", "model-metrics.md")
if os.path.exists(mm):
    md += ["## Link AI model quality (from the server tests)", "", open(mm, encoding="utf-8").read().strip(), ""]
fails = [(k, g, t) for k, (_, groups) in parts.items() for g, tests in groups.items() for t, st, _ in tests if st == "FAIL"]
if fails:
    md += ["## Failed tests", ""] + [f"- step {k} · {g} · {t}" for k, g, t in fails] + [""]
md += ["## Every test, one by one", ""]
for key, (title, groups) in parts.items():
    p, f, s = count(groups)
    md += [f"### Step {key}: {title} ({p} passed, {f} failed, {s} skipped)", ""]
    if not groups or not any(groups.values()):
        md += ["_Not run this time._", ""]
        continue
    for g, tests in groups.items():
        gp, gf, gs = count({g: tests})
        md.append(f"<details><summary><b>{g}</b> - {gp} passed" + (f", <b>{gf} FAILED</b>" if gf else "")
                  + (f", {gs} skipped" if gs else "") + "</summary>\n")
        for t, st, _ in tests:
            icon = {"PASS": "✅", "FAIL": "❌", "SKIP": "⏭"}.get(st, "•")
            md.append(f"- {icon} {t.replace('|', '/')}")
        md.append("\n</details>\n")
os.makedirs(os.path.dirname(REPORT), exist_ok=True)
open(REPORT, "w", encoding="utf-8", newline="\n").write("\n".join(md) + "\n")
print(f"report: {REPORT}  ({tp} passed, {tf} failed, {ts} skipped; {failed_steps} step(s) failed)")
sys.exit(1 if failed_steps or tf else 0)
