"""Turns docs/PRIVACY-POLICY.md, docs/ACCOUNT-DELETION.md and docs/TERMS-OF-USE.md into the public web pages the
server serves at /privacy, /delete-account and /terms (Google Play needs the first two as public URLs). Run after editing either document:

    python tools/release/build_public_pages.py

Then rebuild / redeploy the server. Small Markdown subset only (headings, lists, tables, bold, code, links-as-text) -
no third-party package needed."""
import html
import os
import re

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
STATIC = os.path.join(ROOT, "backend", "src", "main", "resources", "static")
PAGES = {"privacy": "PRIVACY-POLICY.md", "delete-account": "ACCOUNT-DELETION.md", "terms": "TERMS-OF-USE.md"}


def inline(t):
    t = html.escape(t, quote=False)
    t = re.sub(r"`([^`]+)`", r"<code>\1</code>", t)
    t = re.sub(r"\*\*([^*]+)\*\*", r"<strong>\1</strong>", t)
    t = re.sub(r"(?<![*\w])_([^_]+)_(?![\w])", r"<em>\1</em>", t)
    return t


def convert(md):
    out, para, lst, table = [], [], None, []

    def flush():
        nonlocal para, lst, table
        if para:
            out.append("<p>" + inline(" ".join(para)) + "</p>"); para = []
        if lst:
            out.append("<%s>%s</%s>" % (lst[0], "".join("<li>%s</li>" % inline(i) for i in lst[1]), lst[0])); lst = None
        if table:
            rows = [r for r in table if not re.fullmatch(r"\|?[\s:|-]+\|?", r)]
            cells = [[c.strip() for c in r.strip().strip("|").split("|")] for r in rows]
            head = "".join("<th>%s</th>" % inline(c) for c in cells[0])
            body = "".join("<tr>%s</tr>" % "".join("<td>%s</td>" % inline(c) for c in r) for r in cells[1:])
            out.append("<table><thead><tr>%s</tr></thead><tbody>%s</tbody></table>" % (head, body)); table = []

    for line in md.splitlines():
        s = line.rstrip()
        m = re.match(r"^(#{1,3}) (.*)", s)
        if m:
            flush(); n = len(m.group(1)); out.append("<h%d>%s</h%d>" % (n, inline(m.group(2)), n)); continue
        if s.startswith("|"):
            if para or lst: flush()
            table.append(s); continue
        elif table:
            flush()
        b = re.match(r"^\s*[-*] (.*)", s)
        o = re.match(r"^\s*\d+\. (.*)", s)
        if b or o:
            kind = "ul" if b else "ol"
            if para: flush()
            if lst and lst[0] != kind: flush()
            lst = lst or (kind, [])
            lst[1].append((b or o).group(1)); continue
        if s.startswith("  ") and lst:            # continuation of a list item
            lst[1][-1] += " " + s.strip(); continue
        if not s.strip():
            flush(); continue
        if lst: flush()
        para.append(s.strip())
    flush()
    return "\n".join(out)


def page(title, body):
    return ("<!doctype html>\n<html lang=\"en\"><head><meta charset=\"utf-8\">"
            "<meta name=\"viewport\" content=\"width=device-width, initial-scale=1\">"
            "<title>%s</title><link rel=\"stylesheet\" href=\"/public.css\"></head>\n<body><main>\n%s\n</main></body></html>\n"
            % (html.escape(title), body))


CSS = """body{margin:0;background:#f7f7fb;color:#111827;font:16px/1.55 system-ui,-apple-system,Segoe UI,Roboto,sans-serif}
main{max-width:860px;margin:0 auto;padding:24px 16px 48px}h1{font-size:1.7rem;margin:.2em 0 .6em}h2{font-size:1.25rem;margin-top:1.8em}
h3{font-size:1.05rem;margin-top:1.4em}table{border-collapse:collapse;width:100%;display:block;overflow-x:auto;margin:1em 0}
th,td{border:1px solid #d1d5db;padding:8px;text-align:left;vertical-align:top}th{background:#eef2ff}code{background:#eef2ff;padding:0 4px;border-radius:4px}
li{margin:.3em 0}@media (prefers-color-scheme:dark){body{background:#0b1020;color:#e5e7eb}th{background:#1e2546}td,th{border-color:#374151}code{background:#1e2546}}
"""

if __name__ == "__main__":
    os.makedirs(STATIC, exist_ok=True)
    with open(os.path.join(STATIC, "public.css"), "w", encoding="utf-8", newline="\n") as f:
        f.write(CSS)
    for slug, doc in PAGES.items():
        md = open(os.path.join(ROOT, "docs", doc), encoding="utf-8").read()
        title = (re.search(r"^# (.*)", md, re.M) or [None, "FraudShield"])[1]
        os.makedirs(os.path.join(STATIC, slug), exist_ok=True)
        with open(os.path.join(STATIC, slug, "index.html"), "w", encoding="utf-8", newline="\n") as f:
            f.write(page(title, convert(md)))
        print("written static/%s/index.html" % slug)
