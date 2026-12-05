package com.fraudshield.app

import android.content.Context
import org.json.JSONObject
import java.net.HttpURLConnection
import java.net.URL
import java.util.concurrent.Executors

/**
 * 7.11: checks links (and reports new-device notices) straight from the notification listener, so protection works
 * while FraudShield is closed or swiped away. Android keeps an enabled NotificationListenerService running on its
 * own; no extra always-on service is needed. Network work runs on one background thread.
 * Anything that cannot be done now (offline, logged out, server error) goes to the normal event queue, which the app
 * processes on its next run - nothing is dropped.
 */
object BackgroundScanner {
    private val worker = Executors.newSingleThreadExecutor()

    /** @return true if the link was taken over by the background path (caller must not queue it again). */
    /** [trustedChat] = the link came from a chat the owner trusts (LinkTrust): a SUSPICIOUS verdict raises no alert and
     *  the site opens; a known fake site is still warned about and blocked. */
    fun onLink(ctx: Context, url: String, pkg: String, fallbackQueue: (JSONObject) -> Unit, trustedChat: Boolean = false): Boolean {
        appContext = ctx.applicationContext
        val session = BackgroundSession.load(ctx)
        BackgroundPolicy.hostOf(url)?.let { try { LinkTrust.rememberUrl(ctx, it, url) } catch (_: Exception) { } }
        // a trusted chat's link is handled here even while the app is open (the VPN must learn to let it through)
        val action = BackgroundPolicy.forLink(BackgroundPolicy.hostOf(url), pkg, session?.disabled ?: emptySet(),
            session?.trusted ?: emptyList(), BackgroundSession.appInForeground && !trustedChat, session != null)
        when (action) {
            BackgroundPolicy.Action.SKIP -> return true
            BackgroundPolicy.Action.QUEUE -> return false
            BackgroundPolicy.Action.SCAN -> Unit
        }
        val s = session!!
        // owner request 2026-12-03: one check / alert per link per day, also after a restart (deal channels re-post)
        if (!LinkAlertLog.firstToday(ctx, url)) return true
        val seenAt = System.currentTimeMillis()
        worker.execute {
            val (status, body) = post(s, "/scan/url", JSONObject().put("url", url).put("sourceApp", pkg).apply { if (trustedChat) put("trustedChat", true) })
            if (status in 200..299 && body != null) {
                val r = JSONObject(body)
                val reasons = r.optJSONArray("reasons")?.let { a -> (0 until a.length()).map { a.getString(it) } } ?: emptyList()
                val verdict = r.optString("verdict")
                val host = BackgroundPolicy.hostOf(url) ?: ""
                val flagged = verdict == "MALICIOUS" || verdict == "SUSPICIOUS"
                val brand = BackgroundPolicy.text(r.optString("impersonatedBrand"))
                val onlySuspicious = verdict == "SUSPICIOUS" && brand == null
                if (trustedChat && onlySuspicious) {
                    // owner request 2026-12-05: a chat the owner trusts - no alert, and the site opens when tapped
                    BackgroundPolicy.siteToBlock(url)?.let { FraudVpnService.guard.allowFor(it, LinkTrust.TRUSTED_CHAT_MS); FraudVpnService.cache.clear() }
                    android.util.Log.i("FraudShield", "background link scan: SUSPICIOUS from a trusted chat - allowed")
                    return@execute
                }
                val sameSite = if (flagged) LinkAlertLog.flaggedToday(ctx, pkg, host, url) else 0
                val appName = try { ctx.packageManager.getApplicationLabel(ctx.packageManager.getApplicationInfo(pkg, 0)).toString() } catch (e: Exception) { pkg }
                val at = java.text.SimpleDateFormat("HH:mm", java.util.Locale.getDefault()).format(java.util.Date(seenAt))
                BackgroundPolicy.alertFor(verdict, url, reasons, appName, at, host, sameSite, CallNotifier.hindi())?.let { (title, plain) ->
                    val text = if (!trustedChat) plain else plain + (if (CallNotifier.hindi())
                        "\nयह आपकी भरोसेमंद चैट से आया - हो सकता है वह खाता हैक हो गया हो।" else "\nIt came from a chat you trust - that account may have been hacked.")
                    // one alert per app + site: another flagged link from the same site updates it (no new pop-up)
                    AlertNotifier.show(ctx, title, text, "link:$pkg|$host".hashCode(), kind = "fakeSite")
                    // owner request 2026-12-01: a link flagged in a chat must not open later - in WhatsApp, another chat
                    // app or any browser. The on-device VPN refuses its site (warning page) for every app.
                    if (ApkGuard.isOn(ctx, "links")) BackgroundPolicy.siteToBlock(url)?.let { host ->
                        FraudVpnService.guard.remember(host, DomainGuard.Verdict(true, brand,
                            BackgroundPolicy.text(r.optString("officialUrl")), System.currentTimeMillis(), suspicious = onlySuspicious))
                        FraudVpnService.cache.clear()
                    }
                }
                android.util.Log.i("FraudShield", "background link scan: ${r.optString("verdict")}")
            } else if (BackgroundPolicy.queueOnFailure(status)) {
                fallbackQueue(JSONObject().put("kind", "LINK").put("pkg", pkg).put("url", url))
            }
        }
        return true
    }

    /** New-device / linked-device notice while the app is closed: alert now and tell the server (feeds 7.2). */
    fun onNewDevice(ctx: Context, app: String, fallbackQueue: (JSONObject) -> Unit, alert: Boolean = true): Boolean {
        appContext = ctx.applicationContext
        if (BackgroundSession.appInForeground) return false
        val s = BackgroundSession.load(ctx) ?: return false
        val name = if (app == "telegram") "Telegram" else "WhatsApp"
        if (alert) AlertNotifier.show(ctx, "$name: new device activity",
            "A new-device or linked-device notice appeared. Open $name and log out all other devices now.", 77, kind = "account")
        worker.execute {
            val (status, _) = post(s, "/threats", JSONObject()
                .put("type", if (app == "telegram") "TELEGRAM_TAKEOVER" else "WHATSAPP_TAKEOVER")
                .put("severity", "CRITICAL").put("title", "$name new device / session notice")
                .put("detail", "Seen while FraudShield was closed").put("sourceApp", app))
            if (BackgroundPolicy.queueOnFailure(status)) fallbackQueue(JSONObject().put("kind", "NEW_DEVICE").put("app", app))
        }
        return true
    }

    /** Unrequested WhatsApp / Telegram login code while the app is closed: someone is trying to register / log in
     *  with this number. Alert NOW (it cannot wait until the user opens FraudShield) and tell the server.
     *  The code itself is never read into the alert, stored or sent. */
    fun onLoginCode(ctx: Context, app: String, fallbackQueue: (JSONObject) -> Unit, alert: Boolean = true): Boolean {
        appContext = ctx.applicationContext
        if (BackgroundSession.appInForeground) return false
        val s = BackgroundSession.load(ctx) ?: return false
        val name = if (app == "telegram") "Telegram" else "WhatsApp"
        if (alert) AlertNotifier.show(ctx, "$name login code you did not ask for?",
            "Someone may be trying to log in to your $name. Never share this code. Open FraudShield > Secure $name now.", 78, kind = "account")
        worker.execute {
            val (status, _) = post(s, "/threats", JSONObject()
                .put("type", if (app == "telegram") "TELEGRAM_TAKEOVER" else "WHATSAPP_TAKEOVER")
                .put("severity", "HIGH").put("title", "$name takeover attempt")
                .put("detail", "Unrequested login code (seen while FraudShield was closed)").put("sourceApp", app))
            if (BackgroundPolicy.queueOnFailure(status)) fallbackQueue(JSONObject().put("kind", "LOGIN_CODE").put("app", app))
        }
        return true
    }

    /** 12.4 / 12.5: the VPN's server calls (same session + token renewal). [json] null = GET. */
    fun request(ctx: Context, path: String, json: JSONObject?): Pair<Int, String?> {
        appContext = ctx.applicationContext
        val s = BackgroundSession.load(ctx) ?: return 0 to null
        return post(s, path, json)
    }

    /** Sends; on 401 renews the scanner's own token once with its refresh token (8.2) and sends again. */
    private fun post(s: BackgroundSession.Session, path: String, json: JSONObject?): Pair<Int, String?> {
        val first = send(s.apiBase, path, json, s.token)
        if (first.first != 401 || s.refresh == null) return first
        val ctx = appContext ?: return first
        // One renewal at a time: the VPN asks about many sites at once, and each 401 used to renew with the same refresh
        // token (device finding 2026-11-28: 3 parallel renewals). A request that waited here uses the fresh token.
        val token = synchronized(renewLock) {
            val now = BackgroundSession.load(ctx) ?: return first
            if (now.token != s.token) now.token // another request renewed meanwhile
            else {
                val rt = now.refresh ?: return first
                val (code, body) = send(s.apiBase, "/auth/refresh", JSONObject().put("refreshToken", rt), null)
                if (code != 200 || body == null) {
                    if (code == 401) { // refused: wait for the app to hand over a new session; tell the person why
                        BackgroundSession.clear(ctx)
                        try { HealthWatch.sessionEnded(ctx, otherPhone = body?.contains("another phone") == true) } catch (_: Exception) { }
                    }
                    return first
                }
                val j = JSONObject(body)
                j.getString("token").also { BackgroundSession.updateTokens(ctx, it, j.optString("refreshToken").ifBlank { null }) }
            }
        }
        return send(s.apiBase, path, json, token)
    }

    private val renewLock = Any()
    @Volatile private var appContext: Context? = null

    private fun send(apiBase: String, path: String, json: JSONObject?, token: String?): Pair<Int, String?> = try {
        val c = URL(apiBase.trimEnd('/') + path).openConnection() as HttpURLConnection
        appContext?.let { PinnedTls.apply(it, c) } // 8.9: only Let's Encrypt / ZeroSSL roots (release)
        c.connectTimeout = 10_000; c.readTimeout = 20_000
        if (token != null) c.setRequestProperty("Authorization", "Bearer $token")
        if (json != null) {
            c.requestMethod = "POST"; c.doOutput = true
            c.setRequestProperty("Content-Type", "application/json")
            c.outputStream.use { it.write(json.toString().toByteArray(Charsets.UTF_8)) }
        } else c.requestMethod = "GET"
        val code = c.responseCode
        val body = (if (code in 200..299) c.inputStream else c.errorStream)?.bufferedReader()?.use { it.readText() }
        c.disconnect()
        if (code in 200..499) appContext?.let { HealthWatch.serverReached(it) } // reachable (self-check, HealthWatch)
        code to body
    } catch (e: Exception) {
        android.util.Log.w("FraudShield", "background request failed: ${e.javaClass.simpleName}")
        0 to null
    }
}
