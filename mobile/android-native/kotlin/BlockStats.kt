package com.fraudshield.app

import android.content.Context
import android.database.sqlite.SQLiteDatabase
import android.database.sqlite.SQLiteOpenHelper
import java.util.concurrent.ConcurrentHashMap
import java.util.concurrent.atomic.AtomicInteger
import java.util.concurrent.atomic.AtomicLong

/**
 * 18.5: what the blocker blocked - per app, per category, top domains - kept ON THE PHONE only (local SQLite,
 * 30 days), never sent anywhere. Counted like TrafficStore (12.8): in memory, flushed every 30 s by the VPN.
 * "Data saved" is an estimate (blocked requests x an assumed average response), labelled as such in the app.
 */
class BlockStats private constructor(ctx: Context) : SQLiteOpenHelper(ctx, "block_stats.db", null, 2) {
    private val app = ctx.applicationContext
    private val pending = ConcurrentHashMap<String, AtomicInteger>() // "day|uid|cat|domain" -> count
    // owner request 2026-12-03 ("show my app's work"): WHEN each address was blocked, per app - first / last time per
    // app + address, and the latest 1,000 blocks with their exact time (all on the phone, 30 days)
    private val firstAt = ConcurrentHashMap<String, Long>()
    private val lastAt = ConcurrentHashMap<String, Long>()
    private val recentQueue = java.util.concurrent.ConcurrentLinkedQueue<Array<Any>>() // [at, uid, cat, domain]

    override fun onCreate(db: SQLiteDatabase) {
        db.execSQL("CREATE TABLE blocked (day INTEGER NOT NULL, uid INTEGER NOT NULL, cat INTEGER NOT NULL, domain TEXT NOT NULL, n INTEGER NOT NULL, PRIMARY KEY(day, uid, cat, domain))")
        createV2(db)
    }
    override fun onUpgrade(db: SQLiteDatabase, o: Int, n: Int) { if (o < 2) createV2(db) }

    private fun createV2(db: SQLiteDatabase) {
        db.execSQL("CREATE TABLE IF NOT EXISTS seen (uid INTEGER NOT NULL, cat INTEGER NOT NULL, domain TEXT NOT NULL, first_at INTEGER NOT NULL, last_at INTEGER NOT NULL, n INTEGER NOT NULL, PRIMARY KEY(uid, cat, domain))")
        db.execSQL("CREATE TABLE IF NOT EXISTS recent (at INTEGER NOT NULL, uid INTEGER NOT NULL, cat INTEGER NOT NULL, domain TEXT NOT NULL)")
        db.execSQL("CREATE INDEX IF NOT EXISTS recent_at ON recent(at)")
    }

    fun record(uid: Int, cat: Int, domain: String) {
        total.incrementAndGet()
        val now = System.currentTimeMillis()
        val key = "${today()}|$uid|$cat|$domain"
        pending.computeIfAbsent(key) { AtomicInteger() }.incrementAndGet()
        firstAt.putIfAbsent(key, now)
        lastAt[key] = now
        recentQueue.add(arrayOf(now, uid, cat, domain))
        while (recentQueue.size > RECENT_MAX) recentQueue.poll()
    }

    @Synchronized fun flush() {
        if (pending.isEmpty()) return
        val db = writableDatabase
        db.beginTransaction()
        try {
            for (k in pending.keys.toList()) {
                val n = pending.remove(k)?.get() ?: continue
                val first = firstAt.remove(k) ?: System.currentTimeMillis()
                val last = lastAt.remove(k) ?: first
                val (day, uid, cat, domain) = k.split("|", limit = 4)
                db.execSQL("UPDATE blocked SET n = n + ? WHERE day = ? AND uid = ? AND cat = ? AND domain = ?", arrayOf<Any>(n, day.toLong(), uid.toInt(), cat.toInt(), domain))
                db.execSQL("INSERT OR IGNORE INTO blocked(day, uid, cat, domain, n) VALUES(?,?,?,?,?)", arrayOf<Any>(day.toLong(), uid.toInt(), cat.toInt(), domain, n))
                db.execSQL("INSERT OR IGNORE INTO seen(uid, cat, domain, first_at, last_at, n) VALUES(?,?,?,?,?,0)", arrayOf<Any>(uid.toInt(), cat.toInt(), domain, first, last))
                db.execSQL("UPDATE seen SET n = n + ?, last_at = MAX(last_at, ?), first_at = MIN(first_at, ?) WHERE uid = ? AND cat = ? AND domain = ?",
                    arrayOf<Any>(n, last, first, uid.toInt(), cat.toInt(), domain))
            }
            while (true) {
                val e = recentQueue.poll() ?: break
                db.execSQL("INSERT INTO recent(at, uid, cat, domain) VALUES(?,?,?,?)", e)
            }
            db.execSQL("DELETE FROM recent WHERE at < (SELECT COALESCE(MIN(at), 0) FROM (SELECT at FROM recent ORDER BY at DESC LIMIT $RECENT_MAX))")
            db.execSQL("DELETE FROM seen WHERE last_at < ?", arrayOf<Any>(System.currentTimeMillis() - 30L * 86_400_000L))
            db.execSQL("DELETE FROM blocked WHERE day < ?", arrayOf<Any>(today() - 30))
            db.setTransactionSuccessful()
        } finally { db.endTransaction() }
    }

    /** Rows of the last [days] days (flushes first so the numbers match the VPN counters). */
    fun rows(days: Int): List<Row> {
        flush()
        val out = ArrayList<Row>()
        readableDatabase.rawQuery("SELECT uid, cat, domain, SUM(n) FROM blocked WHERE day > ? GROUP BY uid, cat, domain", arrayOf((today() - days).toString())).use { c ->
            while (c.moveToNext()) out += Row(c.getInt(0), c.getInt(1), c.getString(2), c.getInt(3))
        }
        return out
    }

    fun summary(days: Int): Map<String, Any?> {
        val s = summarize(rows(days))
        val pm = app.packageManager
        return mapOf(
            "total" to s.total, "byCategory" to s.byCategory, "estimatedBytesSaved" to s.estimatedBytesSaved,
            "topDomains" to s.topDomains.map { mapOf("domain" to it.first, "category" to NAMES[it.second], "count" to it.third) },
            "recent" to recent(50),
            "byApp" to s.byApp.map { (uid, n) -> appInfo(uid) + mapOf("count" to n, "byCategory" to (s.appCategories[uid] ?: emptyMap())) },
            "sinceStart" to total.get(),
        )
    }

    /** uid -> package + label ("Unknown app" when Android cannot tell). */
    private fun appInfo(uid: Int): Map<String, Any?> {
        val pm = app.packageManager
        val pkg = UidResolver.packageOf(app, uid)
        val label = pkg?.let { try { pm.getApplicationLabel(pm.getApplicationInfo(it, 0)).toString() } catch (_: Exception) { it } }
        return mapOf("uid" to uid, "package" to pkg, "label" to (label ?: if (uid < 0) "Unknown app" else "uid $uid"))
    }

    /** One app: every blocked address with count + first / last time, totals per category, its latest blocks. */
    fun appDetail(uid: Int, days: Int): Map<String, Any?> {
        flush()
        // Device 2026-12-03: the app LIST counts from the daily totals (weeks back), the page read only the time-stamped
        // records (new since that update) -> "nothing blocked" for an app the list showed thousands for. Now the page
        // counts from the SAME daily totals; exact first / last times are added where they exist, otherwise the days.
        val times = HashMap<String, Pair<Long, Long>>()
        readableDatabase.rawQuery("SELECT cat, domain, first_at, last_at FROM seen WHERE uid = ?", arrayOf(uid.toString())).use { c ->
            while (c.moveToNext()) times["${c.getInt(0)}|${c.getString(1)}"] = c.getLong(2) to c.getLong(3)
        }
        val domains = ArrayList<Map<String, Any>>()
        val byCat = HashMap<String, Int>()
        readableDatabase.rawQuery("SELECT cat, domain, SUM(n) AS t, MIN(day), MAX(day) FROM blocked WHERE uid = ? AND day > ? " +
            "GROUP BY cat, domain ORDER BY MAX(day) DESC, t DESC", arrayOf(uid.toString(), (today() - days).toString())).use { c ->
            while (c.moveToNext()) {
                val cat = NAMES[c.getInt(0)] ?: "other"
                val n = c.getInt(2)
                byCat[cat] = (byCat[cat] ?: 0) + n
                if (domains.size >= 300) continue // totals stay complete; the list shows the 300 most recent addresses
                val exact = times["${c.getInt(0)}|${c.getString(1)}"]
                val firstDay = c.getLong(3) * 86_400_000L; val lastDay = c.getLong(4) * 86_400_000L
                domains += mapOf("domain" to c.getString(1), "category" to cat, "count" to n,
                    "firstAt" to (exact?.first?.takeIf { it >= firstDay } ?: firstDay),
                    "lastAt" to (exact?.second ?: (lastDay + 86_399_999L)),
                    "exact" to (exact != null))
            }
        }
        return appInfo(uid) + mapOf("domains" to domains, "byCategory" to byCat, "total" to byCat.values.sum(), "recent" to recent(100, uid = uid))
    }

    /** Latest blocks with their exact time; optionally one app and / or one category. */
    fun recent(limit: Int, uid: Int? = null, category: String? = null): List<Map<String, Any?>> {
        flush()
        val cat = category?.let { c -> NAMES.entries.firstOrNull { it.value == c }?.key }
        val where = listOfNotNull(uid?.let { "uid = $it" }, cat?.let { "cat = $it" }).joinToString(" AND ").ifBlank { "1" }
        val out = ArrayList<Map<String, Any?>>()
        val labels = HashMap<Int, Map<String, Any?>>()
        readableDatabase.rawQuery("SELECT at, uid, cat, domain FROM recent WHERE $where ORDER BY at DESC LIMIT ${limit.coerceIn(1, RECENT_MAX)}", null).use { c ->
            while (c.moveToNext()) {
                val u = c.getInt(1)
                out += labels.getOrPut(u) { appInfo(u) } + mapOf("at" to c.getLong(0), "category" to (NAMES[c.getInt(2)] ?: "other"), "domain" to c.getString(3))
            }
        }
        return out
    }

    data class Row(val uid: Int, val cat: Int, val domain: String, val n: Int)
    data class Summary(val total: Int, val byCategory: Map<String, Int>, val byApp: List<Pair<Int, Int>>,
                       val topDomains: List<Triple<String, Int, Int>>, val estimatedBytesSaved: Long,
                       val appCategories: Map<Int, Map<String, Int>> = emptyMap())

    private fun today() = System.currentTimeMillis() / 86_400_000L

    companion object {
        /** Assumed average size of one blocked ad / tracker response (an estimate, shown as one). */
        const val AVG_BYTES = 20_000L
        const val RECENT_MAX = 1000
        /** Besides the block-list categories: a fake / scam site (VPN verdict or scam list) and an app whose internet
         *  FraudShield or the owner cut (AppFirewall / ApkGuard). */
        const val SCAM = 4
        const val CUT = 5
        val NAMES: Map<Int, String> = BlockList.NAMES + mapOf(SCAM to "scam", CUT to "internetCut")
        /** Blocked lookups since the VPN process started (matches the VPN's counter). */
        val total = AtomicLong()

        @Volatile private var inst: BlockStats? = null
        fun get(ctx: Context) = inst ?: synchronized(this) { inst ?: BlockStats(ctx.applicationContext).also { inst = it } }

        /** Pure (unit-tested). */
        fun summarize(rows: List<Row>, top: Int = 20): Summary {
            val byCat = rows.groupBy { it.cat }.mapValues { e -> e.value.sumOf { it.n } }
            return Summary(
                total = rows.sumOf { it.n },
                byCategory = NAMES.entries.associate { it.value to (byCat[it.key] ?: 0) },
                byApp = rows.groupBy { it.uid }.map { it.key to it.value.sumOf { r -> r.n } }.sortedByDescending { it.second },
                topDomains = rows.groupBy { it.domain }.map { (d, rs) -> Triple(d, rs.maxBy { it.n }.cat, rs.sumOf { it.n }) }
                    .sortedWith(compareByDescending<Triple<String, Int, Int>> { it.third }.thenBy { it.first }).take(top),
                estimatedBytesSaved = rows.filter { it.cat == BlockList.ADS || it.cat == BlockList.TRACKERS }.sumOf { it.n } * AVG_BYTES,
                appCategories = rows.groupBy { it.uid }.mapValues { (_, rs) ->
                    rs.groupBy { NAMES[it.cat] ?: "other" }.mapValues { e -> e.value.sumOf { it.n } } },
            )
        }
    }
}
