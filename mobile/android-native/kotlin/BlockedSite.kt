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

    @Volatile private var pending: Map<String, String>? = null

    /** MainActivity: an intent carrying a blocked site (from the alert or from [showNow]). */
    fun captureIntent(i: Intent?) {
        val d = i?.getStringExtra(DOMAIN) ?: return
        pending = mapOf("domain" to d, "brand" to (i.getStringExtra(BRAND) ?: ""),
            "officialUrl" to (i.getStringExtra(OFFICIAL) ?: ""), "app" to (i.getStringExtra(APP) ?: ""))
        i.removeExtra(DOMAIN) // a re-created activity must not show it twice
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
            site.forEach { (k, v) -> i.putExtra(k, v) }
            ctx.startActivity(i)
        } catch (e: Exception) {
            android.util.Log.w("FraudShield", "warning page could not be opened over the browser: ${e.javaClass.simpleName}")
        }
    }
}
