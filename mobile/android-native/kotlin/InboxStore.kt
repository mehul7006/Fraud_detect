package com.fraudshield.app

import android.content.Context
import org.json.JSONArray
import org.json.JSONObject

/**
 * Owner request 2026-11-29: every notification FraudShield showed in the last 36 hours, in one list in the app (the bell
 * next to History) - alerts, guardian pushes, call cuts, risky apps, blocked sites, forwarding. Filled by the notification
 * listener (it sees FraudShield's own notifications too, also pushes Android shows by itself). Stays on the phone.
 */
object InboxStore {
    private const val PREFS = "fraudshield_inbox"
    private const val KEY = "items"
    private const val SEEN = "seen_at"
    const val KEEP_MS = 36 * 3600_000L
    private const val MAX = 200

    data class Item(val key: String, val title: String, val text: String, val at: Long, val kind: String = "")

    /** Pure: the alert's own kind tag, else the kind its channel stands for (call log, weekly summary, clean-up), else ""
     *  (then the app reads the words). Device 2026-11-30: "WhatsApp can now flood you with ads" was explained as an
     *  account takeover, the weekly summary as a fake site. */
    fun kindOf(tag: String?, channel: String?): String = tag?.takeIf { it.isNotBlank() } ?: when (channel) {
        "fraudshield_calls_blocked", "fraudshield_calls_info" -> "callScreened"
        "fraudshield_weekly" -> "weekly"
        "fraudshield_cleanup" -> "cleanup"
        else -> ""
    }

    /** Pure: the list after adding [n] at [now] - an update of the same notification with the same words is not a new
     *  entry, older than 36 h is dropped, at most [MAX] kept. Newest first. */
    fun added(items: List<Item>, n: Item, now: Long): List<Item> {
        val fresh = items.filter { now - it.at < KEEP_MS }
        if (fresh.any { it.key == n.key && it.title == n.title && it.text == n.text }) return fresh
        return (listOf(n) + fresh).take(MAX)
    }

    @Synchronized fun add(ctx: Context, key: String, title: String?, text: String?, at: Long, kind: String = "") {
        val t = title?.trim().orEmpty(); val x = text?.trim().orEmpty()
        if (t.isEmpty() && x.isEmpty()) return
        save(ctx, added(load(ctx), Item(key, t.take(200), x.take(1000), at, kind), System.currentTimeMillis()))
    }

    fun list(ctx: Context): List<Item> { val now = System.currentTimeMillis(); return load(ctx).filter { now - it.at < KEEP_MS } }

    fun unread(ctx: Context): Int {
        val seen = ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getLong(SEEN, 0)
        return list(ctx).count { it.at > seen }
    }

    fun markSeen(ctx: Context) = ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().putLong(SEEN, System.currentTimeMillis()).apply()

    /** One notification removed by the user (identified by its time and title). */
    @Synchronized fun remove(ctx: Context, at: Long, title: String) = save(ctx, load(ctx).filterNot { it.at == at && it.title == title })

    @Synchronized fun clear(ctx: Context) = ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().remove(KEY).apply()

    private fun load(ctx: Context): List<Item> = try {
        val a = JSONArray(ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getString(KEY, "[]"))
        (0 until a.length()).map { a.getJSONObject(it) }.map { Item(it.optString("k"), it.optString("t"), it.optString("x"), it.optLong("at"), it.optString("c")) }
    } catch (_: Exception) { emptyList() }

    private fun save(ctx: Context, items: List<Item>) {
        val a = JSONArray(); items.forEach { a.put(JSONObject().put("k", it.key).put("t", it.title).put("x", it.text).put("at", it.at).put("c", it.kind)) }
        ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().putString(KEY, a.toString()).apply()
    }
}
