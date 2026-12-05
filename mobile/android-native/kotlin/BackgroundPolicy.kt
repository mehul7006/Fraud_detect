package com.fraudshield.app

/**
 * 7.11: what to do with a link / notice seen by the notification listener. Pure logic (unit tested).
 *  - app on screen       -> QUEUE: the Flutter app scans it and shows its in-app alert (unchanged behaviour)
 *  - app closed / away   -> SCAN now in the background (no need to open FraudShield)
 *  - no saved session    -> QUEUE: scanned the next time the app runs (never lost)
 *  - app turned off for that messenger, or a trusted site (4.9) -> SKIP
 */
object BackgroundPolicy {
    /** A text field from a server answer: Android's org.json returns the TEXT "null" for a JSON null (device finding
     *  2026-12-05, POCO: "ramesh-photos.xyz looks like null but is not null" - and the trusted-chat rule never applied). */
    fun text(v: String?): String? = v?.trim()?.takeUnless { it.isEmpty() || it.equals("null", ignoreCase = true) }

    enum class Action { SCAN, QUEUE, SKIP }

    fun forLink(host: String?, pkg: String?, disabledPackages: Set<String>, trustedDomains: Collection<String>,
                appInForeground: Boolean, hasSession: Boolean): Action = when {
        pkg != null && pkg in disabledPackages -> Action.SKIP
        host != null && isTrusted(host, trustedDomains) -> Action.SKIP
        appInForeground || !hasSession -> Action.QUEUE
        else -> Action.SCAN
    }

    /** Host of a link found in a notification ("example.com/x" has no scheme - add one before parsing). */
    fun hostOf(url: String): String? = runCatching {
        java.net.URI(if (url.contains("://")) url else "http://$url").host?.lowercase()
    }.getOrNull()

    /** Same rule as the app (ProtectionEngine.isTrusted): the domain itself or a sub-domain of it. */
    fun isTrusted(host: String, trusted: Collection<String>): Boolean {
        val h = host.lowercase().trimEnd('.')
        return trusted.any { d -> val t = d.lowercase().trim().trimEnd('.'); t.isNotEmpty() && (h == t || h.endsWith(".$t")) }
    }

    /** Notification text for a background verdict; null = safe, stay quiet (same as the app).
     *  Owner request 2026-12-03: says WHERE the link was seen and WHEN, and how many from that site today. */
    fun alertFor(verdict: String, url: String, reasons: List<String>, app: String? = null, at: String? = null,
                 site: String? = null, sameSiteToday: Int = 1, hi: Boolean = false): Pair<String, String>? {
        val where = when {
            app == null -> ""
            hi -> "$app में${if (at != null) " $at बजे" else ""} मिला"
            else -> "Seen in $app${if (at != null) " at $at" else ""}"
        }
        val more = if (sameSiteToday > 1 && site != null) (if (hi) " · आज $site के $sameSiteToday लिंक" else " · $sameSiteToday links from $site today") else ""
        fun lines(last: String?) = listOfNotNull(url, (where + more).ifBlank { null }, reasons.joinToString(", ").ifBlank { null }, last).joinToString("\n")
        return when (verdict) {
            "MALICIOUS" -> (if (hi) "ख़तरनाक लिंक${app?.let { " - $it" } ?: ""}!" else "Dangerous link${app?.let { " in $it" } ?: ""}!") to
                lines(if (hi) "इसे न खोलें।" else "Do not open it.")
            "SUSPICIOUS" -> (if (hi) "संदिग्ध लिंक${app?.let { " - $it" } ?: ""}" else "Suspicious link${app?.let { " in $it" } ?: ""}") to lines(null)
            else -> null
        }
    }

    /** Public link shorteners: one bad bit.ly link must not block every bit.ly link (the warning still comes per link). */
    val PUBLIC_SHORTENERS = setOf("bit.ly", "tinyurl.com", "t.co", "goo.gl", "is.gd", "cutt.ly", "rb.gy", "ow.ly", "shorturl.at",
        "tiny.cc", "s.id", "t.ly", "v.gd", "buff.ly", "rebrand.ly", "bl.ink", "lnkd.in", "wa.me", "t.me", "g.co", "youtu.be")

    /** Sites where everybody's pages live under one name (the bad page is a path): never blocked as a whole. */
    val SHARED_SITES = setOf("google.com", "forms.gle", "dropbox.com", "live.com", "1drv.ms", "github.com", "gitlab.com",
        "telegra.ph", "linktr.ee", "youtube.com", "facebook.com", "fb.me", "instagram.com", "whatsapp.com", "x.com",
        "twitter.com", "linkedin.com", "medium.com", "wordpress.com", "amazonaws.com", "microsoft.com", "apple.com",
        "notion.so", "canva.com", "jotform.com", "typeform.com", "pastebin.com", "archive.org", "mega.nz", "mediafire.com")

    /** Host the VPN should refuse after a flagged link (null = do not block the whole site, the per-link alert stays). */
    fun siteToBlock(url: String): String? {
        val h = hostOf(url)?.trimEnd('.') ?: return null
        if (!h.contains('.')) return null
        if ((PUBLIC_SHORTENERS + SHARED_SITES).any { h == it || h.endsWith(".$it") }) return null
        return h
    }

    /** Server error classes: retry later through the app's offline queue, or give up quietly. */
    fun queueOnFailure(httpStatus: Int): Boolean = httpStatus == 0 || httpStatus == 401 || httpStatus == 408 ||
        httpStatus == 429 || httpStatus >= 500
}
