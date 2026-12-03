package com.fraudshield.app

import android.content.Context
import org.json.JSONObject

/**
 * Owner request 2026-12-03: a link seen in a notification is checked and alerted AT MOST ONCE A DAY - also after the
 * app or the phone restarts (the listener's own memory is in RAM only) - and several flagged links from the same site
 * in the same app share ONE alert ("2 suspicious links from ajiio.in in Telegram today") instead of one pop-up each.
 * Kept on the phone only (private prefs), at most [CAP] links, 24 h.
 */
object LinkAlertLog {
    private const val PREFS = "fraudshield_link_alerts"
    const val DAY_MS = 24 * 3600 * 1000L
    const val CAP = 1000

    /** Pure: is a link last handled at [lastAt] due again at [now]? */
    fun due(lastAt: Long?, now: Long): Boolean = lastAt == null || now - lastAt >= DAY_MS || now < lastAt

    /** Pure: keep only entries younger than a day, newest [cap]. */
    fun prune(m: Map<String, Long>, now: Long, cap: Int = CAP): Map<String, Long> =
        m.filterValues { now - it in 0 until DAY_MS }.entries.sortedByDescending { it.value }.take(cap).associate { it.key to it.value }

    private fun load(ctx: Context, key: String): MutableMap<String, Long> {
        val j = try { JSONObject(ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getString(key, "{}") ?: "{}") } catch (e: Exception) { JSONObject() }
        return j.keys().asSequence().associateWith { j.optLong(it) }.toMutableMap()
    }

    private fun save(ctx: Context, key: String, m: Map<String, Long>) =
        ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().putString(key, JSONObject(m).toString()).apply()

    /** True the first time [url] is handled today (and records it); false = checked / alerted already, stay quiet. */
    @Synchronized fun firstToday(ctx: Context, url: String, now: Long = System.currentTimeMillis()): Boolean {
        val m = load(ctx, "links")
        val k = url.trim().lowercase()
        if (!due(m[k], now)) return false
        m[k] = now
        save(ctx, "links", prune(m, now))
        return true
    }

    /** Flagged links from [host] in [pkg] today, including [url] (for "N suspicious links from <site> today"). */
    @Synchronized fun flaggedToday(ctx: Context, pkg: String, host: String, url: String, now: Long = System.currentTimeMillis()): Int {
        val m = load(ctx, "flagged")
        m["$pkg|$host|${url.trim().lowercase()}"] = now
        val kept = prune(m, now)
        save(ctx, "flagged", kept)
        return kept.keys.count { it.startsWith("$pkg|$host|") }
    }
}
