package com.fraudshield.app

import android.content.Context
import org.json.JSONObject

/**
 * Owner request 2026-12-05 - two choices about SUSPICIOUS links (never about known fake sites, which stay blocked):
 *
 *  1. "Let me open suspicious links after a warning" (off by default). Off: a suspicious site is blocked, as before.
 *     On: the alert still comes; tapping the link shows the block page with "Open anyway" -> "Are you sure?" -> the
 *     site opens (allowed for [OPEN_ANYWAY_MS]).
 *  2. Trusted chats: a WhatsApp number, a Telegram chat / channel name, ... per messaging app. A SUSPICIOUS link from
 *     such a chat raises no alert and opens. A KNOWN FAKE site from it is still warned about and blocked - hacked
 *     accounts sending scam links to family and friends are a common trick.
 *
 * Android notifications carry the chat's NAME (and, for unsaved WhatsApp senders, the number) - never a Telegram user
 * ID - so a chat is matched by its name as shown in the notification, or by its phone number (also through the
 * phone's contacts: a saved number shows as the contact's name).
 */
object LinkTrust {
    private const val PREFS = "fraudshield_link_trust"
    const val OPEN_ANYWAY_MS = 60 * 60_000L          // "Open anyway": that site opens for 1 hour
    const val TRUSTED_CHAT_MS = 24 * 3600_000L       // a suspicious site sent by a trusted chat: opens for 24 hours

    /** app = whatsapp | telegram | signal | instagram | messenger | sms | any; id = phone number or chat name. */
    data class Chat(val app: String, val id: String)

    val APPS = linkedMapOf(
        "whatsapp" to setOf("com.whatsapp", "com.whatsapp.w4b"),
        "telegram" to setOf("org.telegram.messenger", "org.telegram.messenger.web", "org.thunderdog.challegram", "org.telegram.plus"),
        "signal" to setOf("org.thoughtcrime.securesms"),
        "instagram" to setOf("com.instagram.android", "com.instagram.lite"),
        "messenger" to setOf("com.facebook.orca", "com.facebook.mlite"),
        "sms" to emptySet(), // the phone's SMS app (decided by the caller)
        "any" to emptySet(),
    )

    // ---- pure rules (JVM-tested) ----

    /** Only letters and digits, lower case ("~ Rahul 🙂" == "rahul", "@DealsIndia" == "dealsindia"). */
    fun norm(s: String): String = s.lowercase().filter { it.isLetterOrDigit() }

    /** A phone number entry: mostly digits (spaces, +, - allowed), at least 7 digits. Compared by its last 10 digits. */
    fun phoneOf(s: String): String? {
        val d = s.filter { it.isDigit() }
        return if (d.length >= 7 && s.none { it.isLetter() }) d.takeLast(10) else null
    }

    /**
     * Is the chat this notification came from trusted? [names] = what the notification shows (title, conversation
     * title, sub-text); [contactNamesOf] = names saved in the phone's contacts for a number (empty without permission).
     */
    fun matches(chats: List<Chat>, pkg: String, isSmsApp: Boolean, names: List<String>,
                 contactNamesOf: (String) -> List<String> = { emptyList() }): Boolean =
        matchedChat(chats, pkg, isSmsApp, names, contactNamesOf) != null

    /** The trusted chat this notification came from (null = none) - files remember it, so removing the chat ends them. */
    fun matchedChat(chats: List<Chat>, pkg: String, isSmsApp: Boolean, names: List<String>,
                    contactNamesOf: (String) -> List<String> = { emptyList() }): Chat? {
        if (chats.isEmpty()) return null
        val shown = names.flatMap { n -> listOf(n) + n.split(":", " - ", "@", "~").map { it.trim() } }
            .filter { it.isNotBlank() }
        val shownNorm = shown.map(::norm).filter { it.isNotEmpty() }.toSet()
        val shownPhones = shown.mapNotNull { phoneOf(it) }.toSet()
        for (c in chats) {
            val appOk = c.app == "any" || (c.app == "sms" && isSmsApp) || pkg in (APPS[c.app] ?: emptySet())
            if (!appOk || c.id.isBlank()) continue
            val phone = phoneOf(c.id)
            if (phone != null) {
                if (phone in shownPhones) return c
                if (contactNamesOf(c.id).map(::norm).any { it.isNotEmpty() && it in shownNorm }) return c
            } else if (norm(c.id).isNotEmpty() && norm(c.id) in shownNorm) return c
        }
        return null
    }

    /** One chat per line: "app<TAB>id" (tabs / line breaks in a name become spaces). */
    fun encode(chats: List<Chat>): String =
        chats.joinToString("\n") { it.app + "\t" + it.id.replace('\t', ' ').replace('\n', ' ').replace('\r', ' ') }

    fun decode(s: String?): List<Chat> = (s ?: "").split("\n").mapNotNull { line ->
        val i = line.indexOf('\t')
        if (i <= 0) null else Chat(line.substring(0, i), line.substring(i + 1))
    }.filter { it.id.isNotBlank() && it.app in APPS }

    // ---- storage ----
    private fun prefs(ctx: Context) = ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
    fun chats(ctx: Context): List<Chat> = decode(prefs(ctx).getString("chats_v1", ""))
    fun setChats(ctx: Context, chats: List<Chat>) = prefs(ctx).edit().putString("chats_v1", encode(chats.take(200))).apply()
    fun openSuspicious(ctx: Context): Boolean = prefs(ctx).getBoolean("open_suspicious", false)
    fun setOpenSuspicious(ctx: Context, on: Boolean) = prefs(ctx).edit().putBoolean("open_suspicious", on).apply()

    /** The last full link seen for a site (so "Open anyway" opens the page the user tapped, not just the home page). */
    fun rememberUrl(ctx: Context, host: String, url: String) {
        val p = prefs(ctx)
        val m = try { JSONObject(p.getString("last_urls", "{}")!!) } catch (_: Exception) { JSONObject() }
        m.put(host.lowercase(), url)
        if (m.length() > 300) { val k = m.keys().next(); m.remove(k) }
        p.edit().putString("last_urls", m.toString()).apply()
    }

    fun urlFor(ctx: Context, host: String): String = try {
        JSONObject(prefs(ctx).getString("last_urls", "{}")!!).optString(host.lowercase()).ifBlank { "https://$host/" }
    } catch (_: Exception) { "https://$host/" }

    // ---- owner request 2026-12-05 (2): see the chat names, and trust FILES from trusted chats too ----

    /** The messaging app a package belongs to (whatsapp, telegram ...), "sms" for the phone's SMS app, null otherwise. */
    fun appOf(pkg: String, isSmsApp: Boolean): String? =
        if (isSmsApp) "sms" else APPS.entries.firstOrNull { pkg in it.value }?.key

    /** File names in a notification text ("📄 Invoice.pdf", "wedding card.apk"). */
    private val FILE = Regex("""([\p{L}\p{N}_\-.()\[\] ]{1,120}?\.(?:apk|apks|xapk|apkm|pdf|docx?|xlsx?|pptx?|csv|txt|zip|rar|7z|jpe?g|png|mp4|mp3|opus))\b""",
        RegexOption.IGNORE_CASE)
    fun fileNamesIn(text: String): List<String> =
        FILE.findAll(text).map { it.groupValues[1].trim().replace(Regex("""^[^\p{L}\p{N}]+"""), "") }
            .filter { it.length > 4 }.distinct().take(5).toList()

    /** Recent chats as lines "app<TAB>name<TAB>lastSeen" (newest first, max 40): shown in Settings to tap and trust. */
    fun recordChat(ctx: Context, app: String, name: String, now: Long = System.currentTimeMillis()) {
        val n = name.replace('\t', ' ').replace('\n', ' ').trim().take(80)
        if (n.isBlank()) return
        val p = prefs(ctx)
        val rows = (p.getString("recent_chats", "") ?: "").split("\n").filter { it.isNotBlank() }
            .filterNot { it.startsWith("$app\t$n\t") }
        val next = (listOf("$app\t$n\t$now") + rows).take(40)
        p.edit().putString("recent_chats", next.joinToString("\n")).apply()
    }

    fun recentChats(ctx: Context): List<Map<String, String>> =
        (prefs(ctx).getString("recent_chats", "") ?: "").split("\n").mapNotNull { r ->
            val c = r.split("\t"); if (c.size < 3) null else mapOf("app" to c[0], "id" to c[1], "at" to c[2])
        }

    /** A file a trusted chat just sent (its name was in that chat's notification): not quarantined / not flagged,
     *  unless its fingerprint is a known malware sample. Remembered 48 hours. */
    const val TRUSTED_FILE_MS = 48 * 3600_000L
    private const val SEP = '\u001F' // between app and chat id inside a file row

    /** One remembered file: "name<TAB>until<TAB>app<US>id" (the chat it came from). */
    fun fileRow(name: String, chat: Chat?, until: Long): String =
        norm(name) + "\t" + until + (if (chat != null) "\t" + chat.app + SEP + chat.id.replace('\t', ' ').replace('\n', ' ') else "")

    /** Pure (JVM-tested): is [row] a still-valid trust for one of the names in [want]? Its chat must STILL be trusted -
     *  owner request 2026-12-05: removing a chat brings back every check, also for files it already sent. */
    fun fileRowTrusts(row: String, want: Set<String>, now: Long, chats: List<Chat>): Boolean {
        val c = row.split("\t")
        if (c.size < 3 || c[0] !in want || (c[1].toLongOrNull() ?: 0) <= now) return false // no chat in the row: not trusted
        val app = c[2].substringBefore(SEP); val id = c[2].substringAfter(SEP)
        return chats.any { it.app == app && it.id == id }
    }

    /** "Invoice (1).pdf" / "Invoice-1.pdf" -> also "invoice.pdf" (WhatsApp / Telegram save copies like that). */
    fun fileNameForms(fileName: String): Set<String> =
        setOf(norm(fileName), norm(fileName.replace(Regex("""\s*[(\-]\d{1,3}\)?(?=\.[A-Za-z0-9]+$)"""), "")))

    fun rememberTrustedFile(ctx: Context, name: String, chat: Chat?, now: Long = System.currentTimeMillis()) {
        val p = prefs(ctx)
        val rows = (p.getString("trusted_files", "") ?: "").split("\n").filter { it.isNotBlank() }
            .filter { (it.split("\t").getOrNull(1)?.toLongOrNull() ?: 0) > now }.filterNot { it.startsWith(norm(name) + "\t") }
        p.edit().putString("trusted_files", (listOf(fileRow(name, chat, now + TRUSTED_FILE_MS)) + rows).take(200).joinToString("\n")).apply()
    }

    fun isTrustedFile(ctx: Context, fileName: String, now: Long = System.currentTimeMillis()): Boolean {
        val want = fileNameForms(fileName); val chats = chats(ctx)
        return (prefs(ctx).getString("trusted_files", "") ?: "").split("\n").any { fileRowTrusts(it, want, now, chats) }
    }

    fun settings(ctx: Context): Map<String, Any> = mapOf("openSuspicious" to openSuspicious(ctx),
        "chats" to chats(ctx).map { mapOf("app" to it.app, "id" to it.id) }, "recent" to recentChats(ctx))
}
