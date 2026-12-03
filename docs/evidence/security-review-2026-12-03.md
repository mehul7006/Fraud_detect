# Pre-production security review – 3 December 2026 (roadmap 22.5)

Independent read-only review of the server (auth, admin, public pages, Caddy routes, server-side link fetching), the
Android native code (exported components, file moves / deletes, overlay) and the repository (secrets).

## Sound (no change needed)
- JWT: signature, user still exists, logout honoured; ADMIN role re-read from the database on every request;
  `/api/v1/admin/**` requires it; admin promoted only at start-up.
- Firebase ID tokens: RS256 only, `iss` / `aud` / `exp` / `iat` / `auth_time`, verified email required; password login
  off in production; `ProdConfigGuard` refuses weak secrets; per-IP auth rate limits (Caddy overwrites X-Forwarded-For).
- Public pages: only the listed files, strict CSP, no scripts; other `/admin*` paths 401; actuator only health / info.
- SSRF guard: every redirect hop checked against private / loopback / link-local / metadata / CGNAT / mapped ranges,
  connection pinned to the checked IP (no DNS rebinding), ports 80/443/8080/8443 only, 1 MB cap, one deadline.
- `DebugCommandReceiver` needs `android.permission.DUMP` and does nothing in release builds; `ApkGuardReceiver` not
  exported, immutable PendingIntent; ApkGuard skips symlinks and restores only to the recorded path; FileScanner delete
  checks `..`, symlinks and allowed roots.
- No real secret committed (`.env`, `google-services.json` git-ignored; examples are placeholders).

## Found and fixed the same day
| # | Severity | Issue | Fix | Test |
|---|---|---|---|---|
| 1 | medium | Exported MainActivity read `fs_blocked_domain/brand/official` extras from ANY intent - another app could make the warning page show a phishing address as the "real site"; `fs_leftovers=<pkg>` could open "leftovers" of an installed app with cache pre-ticked | the site never travels in an intent: one-time random code kept in memory (`BlockedSite.offer/extrasFor`), overlay hands it over directly; leftover screen / delete refuse installed packages | Kotlin compile + device flow |
| 2 | medium | Redirect-based trust ("short link ends on the brand's site") could be cloaked by a scam site recognising the checker; learned short-host trust could be primed | only a curated list of brands' own short-link domains (`UrlScanService.BRAND_SHORT_LINKS`: fkrt.*, amzn.to / amzn.in / a.co, myntr.it) and only when the link leads nowhere else; learned trust removed; checker sends an ordinary Chrome-on-Android User-Agent | `only_the_brands_own_short_link_domains_are_trusted`, `the_checker_looks_like_an_ordinary_phone_browser` |
| 3 | medium | Uninstalling a blocked app auto-deleted folders that merely carried its (attacker-chosen) name, e.g. `Aadhaar` | automatic: only files MediaStore recorded as created by that app + its installers; name-matched folders go to the user-confirmed "tap to review" flow (system trash) | ApkGuard / LeftoverCleaner |
| 4 | low | `/auth/background-session` turned a 15-minute access token into a 30-day session | needs the current refresh token as proof; one background session per user (older revoked) | `AuthTokensIT.backgroundSessionIsIndependent_andNeedsALogin`, app `background_session_test` |

## To repeat after the production server is up
SSL Labs (grade A expected with Caddy), `tools/security/scan.sh` (dependency CVEs), the admin page from outside.
