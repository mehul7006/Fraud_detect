package com.fraudshield.app

import android.content.Context
import android.content.Intent
import android.os.Build
import android.provider.Settings

/**
 * A fake / scam site FraudShield just blocked, handed to the app so it can show its full warning page
 * (fake_site_screen.dart): which site, which brand it imitates, the real site, and "do not enter any details".
 *
 * Two ways in: (1) at once over the browser when Android allows FraudShield to open a page from the background
 * ("Display over other apps"; Xiaomi also needs "Display pop-up windows while running in background"), and (2) the
 * alert notification's tap. The app takes the site with the "takeBlockedSite" call when it comes to the front.
 */
object BlockedSite {
    const val DOMAIN = "fs_blocked_domain"
    const val BRAND = "fs_blocked_brand"
    const val OFFICIAL = "fs_blocked_official"
    const val APP = "fs_blocked_app"
    /** "1" = blocked only as SUSPICIOUS (not a known fake): LinkTrust's "Open anyway" may apply. */
    const val SUSPICIOUS = "fs_blocked_suspicious"
    /** The only extra MainActivity accepts: a one-time code for a site FraudShield itself blocked. */
    const val TOKEN = "fs_blocked_token"

    @Volatile private var pending: Map<String, String>? = null

    /**
     * Security review 2026-12-03: MainActivity is exported (it is the launcher), so ANY app could start it with
     * domain / brand / "official site" extras and make FraudShield show a phishing address as the "real site". Now the
     * site never travels in the intent: FraudShield keeps it here and the intent carries only a random one-time code.
     */
    private val offered = LinkedHashMap<String, Map<String, String>>()

    /** A one-time code for [site] (DOMAIN / BRAND / OFFICIAL / APP keys); kept in memory, last 50. */
    @Synchronized fun offer(site: Map<String, String>): String {
        val t = java.util.UUID.randomUUID().toString()
        offered[t] = site
        while (offered.size > 50) offered.remove(offered.keys.first())
        return t
    }

    /** Extras for a notification / activity intent that opens the warning page for [site]. */
    fun extrasFor(site: Map<String, String>): Map<String, String> = mapOf(TOKEN to offer(site))

    /** FraudShield's own overlay "Details" button: hand the site over directly. */
    fun setPending(site: Map<String, String>) { pending = toPage(site) }

    private fun toPage(s: Map<String, String>) = mapOf("domain" to (s[DOMAIN] ?: ""), "brand" to (s[BRAND] ?: ""),
        "officialUrl" to (s[OFFICIAL] ?: ""), "app" to (s[APP] ?: ""))

    /** MainActivity: an intent from the alert or from [showNow]. Unknown codes (or plain extras) are ignored. */
    fun captureIntent(i: Intent?) {
        val t = i?.getStringExtra(TOKEN) ?: return
        i.removeExtra(TOKEN) // a re-created activity must not show it twice
        val site = synchronized(this) { offered.remove(t) } ?: return
        if ((site[DOMAIN] ?: "").isNotBlank()) pending = toPage(site)
    }

    /** Flutter: the site to warn about, once. */
    fun take(): Map<String, String>? = pending.also { pending = null }

    fun canShowOverApps(ctx: Context) = Build.VERSION.SDK_INT < 23 || Settings.canDrawOverlays(ctx)

    /** Opens the warning page over whatever is on screen, when Android allows it; otherwise the alert stays the way in. */
    fun showNow(ctx: Context, site: Map<String, String>) {
        if (!canShowOverApps(ctx)) return
        try {
            val i = Intent(ctx, MainActivity::class.java)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_REORDER_TO_FRONT)
            extrasFor(site).forEach { (k, v) -> i.putExtra(k, v) }
            ctx.startActivity(i)
        } catch (e: Exception) {
            android.util.Log.w("FraudShield", "warning page could not be opened over the browser: ${e.javaClass.simpleName}")
        }
    }
}
