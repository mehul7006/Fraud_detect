package com.fraudshield.app

import android.app.usage.UsageEvents
import android.app.usage.UsageStatsManager
import android.content.Context
import android.os.Build

/**
 * Owner request 2026-12-02: a fake / dangerous site must never just look "broken". Every time the person opens it in a
 * browser or another app on screen, FraudShield's own page comes up on top: "Blocked by FraudShield - this site has no
 * internet access". Only repeat look-ups of the same open (browsers retry several times in a second or two) are merged.
 * Look-ups from an app in the background bring the page back at most once a minute, so nothing floods the screen.
 */
object BlockPagePolicy {
    /** The same open: browsers retry / pre-fetch the name for a few seconds. */
    const val SAME_OPEN_MS = 8_000L
    /** Owner 2026-12-02: "not once in 30 minutes - immediately". An app looking a bad site up in the background (often
     *  malware phoning home) brings the page back at most once a minute, so it cannot flood the screen. */
    const val BACKGROUND_MS = 60_000L

    /** Pure (unit-tested): show the page again now? */
    fun showPage(now: Long, lastPageAt: Long, appOnScreen: Boolean): Boolean =
        now - lastPageAt >= (if (appOnScreen) SAME_OPEN_MS else BACKGROUND_MS)

    /** Package that came to the front last (Usage Access; null without it). Nothing is stored. */
    fun topPackage(ctx: Context, now: Long = System.currentTimeMillis()): String? {
        if (!UsageAuditor.hasUsageAccess(ctx)) return null
        return try {
            val usm = ctx.getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager
            val ev = usm.queryEvents(now - 30 * 60_000L, now + 1000)
            val e = UsageEvents.Event()
            val resumed = if (Build.VERSION.SDK_INT >= 29) UsageEvents.Event.ACTIVITY_RESUMED else @Suppress("DEPRECATION") UsageEvents.Event.MOVE_TO_FOREGROUND
            var top: String? = null
            while (ev.hasNextEvent()) { ev.getNextEvent(e); if (e.eventType == resumed) top = e.packageName }
            top
        } catch (_: Exception) { null }
    }

    /** Is the app behind this look-up the one on screen (browser the person is using)? Unknown -> treated as on screen,
     *  so a real open is never hidden. */
    fun onScreen(ctx: Context, uid: Int): Boolean {
        val top = topPackage(ctx) ?: return true
        val pkgs = try { ctx.packageManager.getPackagesForUid(uid)?.toSet() } catch (_: Exception) { null } ?: return true
        return top in pkgs || top == ctx.packageName // FraudShield's own page on top: a reload from the browser behind it
    }
}
