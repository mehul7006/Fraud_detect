# Business model and distribution – recommendation (roadmap 22.3, 22.4)

## Owner decision (2026-12-04)

* **22.4 Distribution:** launch on Google Play only (no ad blocking). Website "Pro" build with ad blocking later;
  when it comes, ad blocking is on by default there.
* **22.3 Business model:** **completely free for now** - no payments, no subscriptions, **no ads** inside FraudShield.
  The Family plan / partnerships below stay as options to decide after launch, once real users and running costs are
  known. Nothing to build for payments now (no Play Billing, no paywall).

Prepared 3 December 2026 for the owner's decision. Nothing here is switched on in the app yet; the app is free and has
no payments today.

## 1. Distribution (22.4)

| Edition | Where | Blocks | How to build |
|---|---|---|---|
| **Play edition** (main) | Google Play | fake / scam sites, malware, trackers, scam calls / messages, app files - **no ad blocking** | `bash mobile/tool/build_release.sh api.yourdomain.in` |
| **Pro edition** (optional) | your own website only | everything above **plus ads** in every app | `bash mobile/tool/build_release.sh api.yourdomain.in --web` |

**Why two:** Google Play's *Device and Network Abuse* policy does not allow an app to block or interfere with **ads in
other apps** (details and quotes: `docs/ad-blocking-policy.md`). Trackers and malware may be blocked. The Pro edition
is the same code with ad blocking on.

**Recommendation: launch the Play edition only, and keep the Pro edition for later.**
- To install the Pro edition, people must allow "Install unknown apps" – exactly what FraudShield warns against, and
  FraudShield's own app-file guard would remove the downloaded file. It sends a mixed message to the people you protect.
- Play gives automatic updates, trust (Play Protect) and reviews; for a security app, trust is everything.
- If you offer the Pro edition later: same signing key, publish its SHA-256 on your site, and only from your own domain
  over HTTPS. Never upload the Pro build to Play (it would be rejected and can risk the account).

## 2. Business model (22.3)

**Principle:** protection that stops someone losing money must stay **free** - that is what builds downloads, reviews
and trust. Charge for convenience and for protecting other people.

| Plan | Price idea | What it includes |
|---|---|---|
| **Free** | ₹0, forever | every protection on one phone: fake-site blocking, scam calls / messages, app-file guard, account-takeover alerts, call forwarding check, Hindi + English |
| **Family** | ~₹49 / month or ~₹399 / year | guardian alerts for up to 5 family members' phones, a weekly family report ("what FraudShield stopped for Papa"), priority help when someone was scammed |
| **Business / partners** (later) | contract | banks, telecom operators, NBFCs and CSR programmes: co-branded app for their customers, scam number / scam site intelligence feed (anonymous, counts only), awareness drills |

- Subscriptions inside an app on Play **must use Google Play Billing** (Google keeps 15 % of subscriptions). Add it only
  when the Family plan is ready; the server already links guardians to accounts (Phase 20).
- Do **not** add advertising: an anti-fraud app that shows ads loses trust (and the privacy policy promises no ads).

## 3. Running costs to plan for

| Item | Free tier today | When it costs money |
|---|---|---|
| Server (VPS 2 GB) + domain | – | ~₹600–1,300 / month + ~₹800 / year |
| Google Safe Browsing | free, **non-commercial only** | for a business app switch to **Google Web Risk API** (pay per 1,000 checks after a free quota) |
| VirusTotal | free key, non-commercial, ~500 checks / day | a commercial licence is expensive - start with the free key during the beta, then decide (the app works without it: hashes are also checked against the server's own lists) |
| Firebase (sign-in, push, crash reports) | free for this size | only at very large scale |
| Claude API (optional "why" explanations) | not needed - built-in English / Hindi templates are used without it | per use; set a monthly limit |
| Google Play | US$ 25 once | 15 % of subscriptions |

## 4. Suggested order
1. Launch free on Play (GO-LIVE-GUIDE), closed beta first.
2. After ~1,000 active users with good reviews: add the Family plan with Play Billing.
3. Talk to banks / telecoms with real numbers from the admin page (scams stopped, top fake sites).
4. Pro edition only if users clearly ask for ad blocking.
