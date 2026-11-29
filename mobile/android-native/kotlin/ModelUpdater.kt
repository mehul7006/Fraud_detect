package com.fraudshield.app

import android.content.Context
import org.json.JSONObject
import java.io.File
import java.security.MessageDigest

/**
 * 14.3: newer scam-message model from the server without an app release (GET /config/models/message).
 * Taken only if ALL hold: the ECDSA signature (key built into the app, same as the block lists) verifies over
 * [canonical]; the version is HIGHER than the one in use (an attacker replaying an old signed model cannot roll the
 * phone back); the file's SHA-256 and size match the signed meta; and the file loads as a model. Otherwise the
 * current model stays. The app ships v1 (assets/models/msg-v1.bin). Runs with the VPN's 6-hour syncs.
 */
object ModelUpdater {
    const val SHIPPED_VERSION = 1L
    private const val PREFS = "fraudshield_model"
    private const val FILE = "msg-model.bin" // MessageClassifier.get() prefers this file

    /** Same text the server signs (MessageModelService.canonical). */
    fun canonical(version: Long, size: Long, sha256: String) = "fraudshield-model-v1\nmessage\n$version\n$size\n$sha256"

    enum class Decision { UP_TO_DATE, BAD_SIGNATURE, DOWNLOAD }

    /** Pure decision on the server's meta (JVM-tested). [verify] checks a signature over a text. */
    fun decide(current: Long, version: Long, size: Long, sha256: String?, signature: String?,
               verify: (String, String) -> Boolean): Decision {
        if (version <= current || sha256.isNullOrBlank() || size <= 0) return Decision.UP_TO_DATE
        if (signature.isNullOrBlank() || !verify(canonical(version, size, sha256), signature)) return Decision.BAD_SIGNATURE
        return Decision.DOWNLOAD
    }

    /** The downloaded bytes must be exactly what was signed. */
    fun matches(bytes: ByteArray, size: Long, sha256: String): Boolean =
        bytes.size.toLong() == size && MessageDigest.getInstance("SHA-256").digest(bytes).joinToString("") { "%02x".format(it) } == sha256

    fun version(ctx: Context): Long {
        val p = ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        // the version only counts while its file is still there (cleared storage = back to the shipped model)
        return if (File(ctx.filesDir, FILE).exists()) p.getLong("version", SHIPPED_VERSION) else SHIPPED_VERSION
    }

    /** @return the version in use afterwards. */
    fun sync(ctx: Context): Long {
        val current = version(ctx)
        val (code, body) = BackgroundScanner.request(ctx, "/config/models/message", null)
        if (code != 200 || body == null) return current
        val m = JSONObject(body)
        val version = m.optLong("version"); val size = m.optLong("size")
        val sha = m.optString("sha256").takeIf { it.isNotBlank() && it != "null" }
        val sig = m.optString("signature").takeIf { it.isNotBlank() && it != "null" }
        when (decide(current, version, size, sha, sig) { t, s -> DomainGuard.verify(t, s, DomainGuard.BLOCKLIST_PUBLIC_KEY) }) {
            Decision.UP_TO_DATE -> return current
            Decision.BAD_SIGNATURE -> { android.util.Log.w("FraudShield", "message model v$version: signature invalid - ignored"); return current }
            Decision.DOWNLOAD -> Unit
        }
        val bytes = AdBlocker.download(ctx, "/config/models/message/file") ?: return current
        if (!matches(bytes, size, sha!!)) { android.util.Log.w("FraudShield", "message model v$version does not match its signature"); return current }
        try { MessageClassifier.load(bytes.inputStream()).classify("test") } catch (e: Exception) {
            android.util.Log.w("FraudShield", "message model v$version unreadable: ${e.javaClass.simpleName}"); return current
        }
        val f = File(ctx.filesDir, FILE)
        val tmp = File(ctx.filesDir, "$FILE.tmp")
        tmp.writeBytes(bytes)
        if (!tmp.renameTo(f)) { f.delete(); if (!tmp.renameTo(f)) return current }
        ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().putLong("version", version).apply()
        MessageClassifier.reset() // next message uses the new model
        android.util.Log.i("FraudShield", "message model updated v$current -> v$version")
        return version
    }
}
