package com.fraudshield.app

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.database.ContentObserver
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.CallLog
import android.telephony.PhoneStateListener
import android.telephony.TelephonyCallback
import android.telephony.TelephonyManager
import java.util.concurrent.CountDownLatch
import java.util.concurrent.TimeUnit

/**
 * Pure rules (JVM-tested): is this dialled "number" a code that SWITCHES ON call forwarding?
 * The classic Indian scam: "dial *401*<our number> to get your parcel / KYC" -> all calls (and OTP calls) go to the
 * scammer. Jio uses its own *40x* codes (placed as a real call to an IVR, so they appear in the call log); the GSM
 * codes (**21*, **61*, ...) are handled by the dialer and flip Android's forwarding flag.
 */
object ForwardingCodes {
    enum class Kind { ALWAYS, NO_ANSWER, BUSY, UNREACHABLE, CONDITIONAL_ALL, ALL }

    // *401*  Jio always   *403* no answer   *405* busy   *409* unreachable   (deactivation codes are *402 / *404 ... / *413)
    private val JIO = Regex("""^\*40([1359])\*?\+?\d{6,}#?$""")
    // GSM: *21* / **21* always, 61 no answer, 62 unreachable, 67 busy, 002 all, 004 all conditional
    private val GSM = Regex("""^\*\*?(21|61|62|67|002|004)\*\+?\d{6,}(\*\d+)?#$""")

    fun classify(number: String?): Kind? {
        val n = number?.replace(Regex("""[\s\-()]"""), "") ?: return null
        JIO.matchEntire(n)?.let {
            return when (it.groupValues[1]) { "1" -> Kind.ALWAYS; "3" -> Kind.NO_ANSWER; "5" -> Kind.BUSY; else -> Kind.UNREACHABLE }
        }
        GSM.matchEntire(n)?.let {
            return when (it.groupValues[1]) {
                "21" -> Kind.ALWAYS; "61" -> Kind.NO_ANSWER; "62" -> Kind.UNREACHABLE; "67" -> Kind.BUSY
                "002" -> Kind.ALL; else -> Kind.CONDITIONAL_ALL
            }
        }
        return null
    }

    // switching forwarding OFF: Jio *402 / *404 / *406 / *410 / *413, GSM ##21# / ##61# ... / ##002# / ##004# (and #21#)
    private val OFF = Regex("""^(\*4(02|04|06|10|13)#?|##?(21|61|62|67|002|004)#)$""")
    fun isOffCode(number: String?): Boolean = number?.replace(Regex("""[\s\-()]"""), "")?.let { OFF.matches(it) } == true

    // apps that post the phone's own "call forwarding is on" sign (AOSP com.android.phone; makers keep it or rename it)
    private val PHONE_APP = Regex("""(^com\.android\.phone$)|telephony|telecom|incallui|\.phone$|dialer|\.contacts$""")
    private val FWD_WORDS = Regex("""forward|divert|फ़ॉरवर्ड|फॉरवर्ड|डायवर्ट""", RegexOption.IGNORE_CASE)
    private val OFF_WORDS = Regex("""\b(off|disabled|deactivat\w*|erased|cancel\w*|not active|failed|unsuccessful)\b|बंद""", RegexOption.IGNORE_CASE)

    /** SMS sender headers of the Indian operators (VM-JIOINF, AD-AIRTEL, VI-VIINFO, BSNL ...) - only THEIR message counts:
     *  a scam SMS that says "dial *401* to activate call forwarding" must not raise the alarm by itself. */
    private val OPERATOR_SENDER = Regex("""(^|[^a-z])(jio|airtel|vodafone|vi[-_ ]?info|viinfo|idea|bsnl|mtnl)""", RegexOption.IGNORE_CASE)
    private val SMS_ON = Regex("""activat\w*|enabled|success\w*|\bis (now )?on\b|चालू|सक्रिय""", RegexOption.IGNORE_CASE)
    private val SMS_OFF = Regex("""deactivat\w*|disabled|\bcancel\w*|\boff\b|बंद""", RegexOption.IGNORE_CASE)

    /**
     * Owner rule 2026-11-29 (no code sent, no paid API): the operator's own SMS after forwarding was switched on / off.
     * true = says ON, false = says OFF, null = not an operator forwarding SMS (a phone number is never an operator).
     */
    fun operatorSmsSays(sender: String?, text: String?): Boolean? {
        if (sender == null || !OPERATOR_SENDER.containsMatchIn(sender) || sender.count { it.isDigit() } >= 10) return null
        val t = text ?: return null
        if (!FWD_WORDS.containsMatchIn(t)) return null
        return when {
            SMS_OFF.containsMatchIn(t) -> false
            SMS_ON.containsMatchIn(t) -> true
            else -> null
        }
    }

    /** The phone app's status notification says forwarding is ON (all makers: matched by words, not one package). */
    fun phoneNotificationSaysOn(pkg: String, title: String?, text: String?): Boolean {
        if (!PHONE_APP.containsMatchIn(pkg)) return false
        val all = listOfNotNull(title, text).joinToString(" ")
        return FWD_WORDS.containsMatchIn(all) && !OFF_WORDS.containsMatchIn(all)
    }
}

/**
 * Automatic call-forwarding watch for EVERY Android phone (8-15, any maker, any network, single or dual SIM).
 * FraudShield never dials a USSD / MMI code by itself (owner rule 2026-11-27): the network is never asked, only
 * watched. Device finding 2026-11-26 (OnePlus CPH2473, Jio): Jio does not answer *#21#, does not raise the
 * forwarding flag, and a dialled code never reaches the call log - so no single signal works everywhere. Five
 * independent, passive signals; any one of them is enough:
 *  1. The moment a forwarding code is dialled (*401*number, **21*number# ...):
 *     a. OutgoingCallReceiver - Android's "new outgoing call" broadcast, Android 8+, no role needed;
 *     b. CallGuardService - the call-screening role sees outgoing calls (Android 10+).
 *  2. Android's forwarding flag (status-bar icon) - a live listener PER SIM, re-read on every 15-minute health check.
 *  3. The phone app's own "call forwarding is on" notification (notification listener, any maker's phone app).
 *  4. The call log - networks that place *40x* as a real call; re-scanned every health check (catches codes dialled
 *     while FraudShield was not running).
 * One alert per finding (same code from 1a + 1b within a minute = one alert); the number is never stored, logged or sent.
 */
object ForwardingWatch {
    private const val PREFS = "fraudshield_forwarding"
    private var observer: ContentObserver? = null
    private val flagStops = HashMap<Int, () -> Unit>() // subscription id -> unregister

    private fun prefs(ctx: Context) = ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
    private fun granted(ctx: Context, p: String) = ctx.checkSelfPermission(p) == PackageManager.PERMISSION_GRANTED

    /** Live watch - from the notification listener, the app start and every health check. Safe to call again. */
    fun register(ctx: Context) {
        val app = ctx.applicationContext
        if (Looper.myLooper() != Looper.getMainLooper()) { // old PhoneStateListener needs a looper thread
            val l = CountDownLatch(1)
            Handler(Looper.getMainLooper()).post { try { register(app) } finally { l.countDown() } }
            l.await(3, TimeUnit.SECONDS); return
        }
        synchronized(this) {
            val main = Handler(Looper.getMainLooper())
            if (observer == null && granted(app, Manifest.permission.READ_CALL_LOG)) {
                observer = object : ContentObserver(main) {
                    override fun onChange(selfChange: Boolean) { Thread({ try { scanCallLog(app) } catch (_: Exception) { } }, "fs-fwd-log").start() }
                }.also { try { app.contentResolver.registerContentObserver(CallLog.Calls.CONTENT_URI, true, it) } catch (_: Exception) { } }
            }
            if (!granted(app, Manifest.permission.READ_PHONE_STATE)) return
            val base = app.getSystemService(Context.TELEPHONY_SERVICE) as? TelephonyManager ?: return
            for (sub in subscriptions(app)) {
                if (sub in flagStops) continue
                try {
                    val tm = if (sub < 0) base else base.createForSubscriptionId(sub)
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                        val l = object : TelephonyCallback(), TelephonyCallback.CallForwardingIndicatorListener {
                            override fun onCallForwardingIndicatorChanged(cfi: Boolean) = onFlag(app, sub, cfi)
                        }
                        tm.registerTelephonyCallback(app.mainExecutor, l)
                        flagStops[sub] = { tm.unregisterTelephonyCallback(l) }
                    } else {
                        @Suppress("DEPRECATION")
                        val l = object : PhoneStateListener() { // created on the main thread -> main looper
                            @Deprecated("old API, used below Android 12")
                            override fun onCallForwardingIndicatorChanged(cfi: Boolean) = onFlag(app, sub, cfi)
                        }
                        @Suppress("DEPRECATION") tm.listen(l, PhoneStateListener.LISTEN_CALL_FORWARDING_INDICATOR)
                        @Suppress("DEPRECATION") flagStops[sub] = { tm.listen(l, PhoneStateListener.LISTEN_NONE) }
                    }
                } catch (_: Exception) { }
            }
        }
    }

    /** Active SIMs (both slots on dual-SIM phones); -1 = "the default SIM" when the list cannot be read. */
    private fun subscriptions(ctx: Context): List<Int> = try {
        val sm = ctx.getSystemService(android.telephony.SubscriptionManager::class.java)
        sm?.activeSubscriptionInfoList?.map { it.subscriptionId }?.takeIf { it.isNotEmpty() } ?: listOf(-1)
    } catch (_: Exception) { listOf(-1) }

    @Synchronized fun unregister(ctx: Context) {
        observer?.let { try { ctx.applicationContext.contentResolver.unregisterContentObserver(it) } catch (_: Exception) { } }
        observer = null
        flagStops.values.forEach { try { it() } catch (_: Exception) { } }
        flagStops.clear()
    }

    @Volatile private var loop: Thread? = null

    /** Re-check every 3 minutes while the notification listener runs (Android's job scheduler cannot go below 15). */
    @Synchronized fun startFiveMinuteCheck(ctx: Context) {
        if (loop?.isAlive == true) return
        val app = ctx.applicationContext
        loop = Thread({
            while (true) {
                try { Thread.sleep(3 * 60_000L) } catch (_: InterruptedException) { break }
                try { android.util.Log.i("FraudShield", "forwarding 3-min check: ${check(app)}") } catch (_: Exception) { }
                // same loop: who can read SMS / control the screen (Android tells no app when another app is granted
                // access, so it is looked up - every 3 min instead of only with the 15-min job; owner request 2026-11-28)
                try { android.util.Log.i("FraudShield", "access 3-min check: gained=${AccessGuard.watch(app)}") } catch (_: Exception) { }
                try { NetSync.retryIfWaiting(app) } catch (_: Exception) { } // server was down while internet was up
                try { FraudVpnService.restartIfWanted(app) } catch (_: Exception) { } // killed by an update / the system
            }
        }, "fs-fwd-5min").apply { isDaemon = true; start() }
    }

    /** Every 15-minute health check: (re)start the live watch, read the flag, scan the call log. Never dials anything. */
    fun check(ctx: Context): String {
        try { register(ctx) } catch (_: Exception) { }
        val latch = CountDownLatch(1); var flag: Boolean? = null
        Handler(Looper.getMainLooper()).post { CallForwardIndicator.read(ctx) { flag = it; latch.countDown() } }
        latch.await(5, TimeUnit.SECONDS)
        flag?.let { onFlag(ctx, -1, it) }
        val found = try { scanCallLog(ctx) } catch (_: Exception) { -1 }
        synchronized(this) { return "flag=$flag sims=${flagStops.size} codes=$found" }
    }

    private fun onFlag(ctx: Context, sub: Int, on: Boolean) {
        val p = prefs(ctx); val key = "flag_reported_$sub"
        if (!on) { p.edit().putBoolean(key, false).apply(); return }
        // the default-SIM read (-1) and that SIM's own listener report the same flag: one alert while any is on
        if (p.getBoolean(key, false)) return
        val already = p.all.any { (k, v) -> k.startsWith("flag_reported_") && v == true }
        p.edit().putBoolean(key, true).apply()
        if (!already) alert(ctx, ForwardingCodes.Kind.ALWAYS, "Android shows the call-forwarding sign (your network turned forwarding on)")
    }

    /** Any outgoing number (broadcast or call screening): alert when it is a forwarding code. */
    fun onOutgoing(ctx: Context, number: String?, source: String) {
        if (ForwardingCodes.isOffCode(number)) { markOff(ctx); android.util.Log.i("FraudShield", "forwarding off code dialled via=$source"); return }
        val kind = ForwardingCodes.classify(number) ?: return
        android.util.Log.i("FraudShield", "forwarding code dialled kind=$kind via=$source")
        val p = prefs(ctx); val now = System.currentTimeMillis()
        synchronized(this) {
            if (p.getString("last_dial_kind", null) == kind.name && now - p.getLong("last_dial_at", 0) < 60_000) return
            p.edit().putString("last_dial_kind", kind.name).putLong("last_dial_at", now).commit()
        }
        onCodeDialled(ctx, kind)
    }

    /** The phone app posted its "call forwarding is on" notification. One alert until it goes away and comes back. */
    fun onPhoneNotification(ctx: Context, pkg: String, title: String?, text: String?) {
        if (!ForwardingCodes.phoneNotificationSaysOn(pkg, title, text)) return
        val p = prefs(ctx); val now = System.currentTimeMillis()
        if (now - p.getLong("notif_alert_at", 0) < 6 * 3600_000L) return
        p.edit().putLong("notif_alert_at", now).apply()
        alert(ctx, ForwardingCodes.Kind.ALWAYS, "Your phone shows a call-forwarding notification")
    }

    /** The operator's SMS: forwarding switched ON -> alert (once per 6 h); switched OFF -> the alert is cleared. */
    fun onOperatorSms(ctx: Context, sender: String?, text: String?) {
        when (ForwardingCodes.operatorSmsSays(sender, text)) {
            true -> {
                val p = prefs(ctx); val now = System.currentTimeMillis()
                if (now - p.getLong("sms_alert_at", 0) < 6 * 3600_000L) return
                p.edit().putLong("sms_alert_at", now).apply()
                alert(ctx, ForwardingCodes.Kind.ALWAYS, "Your operator sent an SMS: call forwarding was switched on")
            }
            false -> markOff(ctx)
            null -> {}
        }
    }

    /** Outgoing calls to forwarding codes since the last scan (first run: last 24 h). Returns how many were new. */
    @Synchronized fun scanCallLog(ctx: Context): Int {
        if (!granted(ctx, Manifest.permission.READ_CALL_LOG)) return -1
        val p = prefs(ctx)
        val now = System.currentTimeMillis()
        val since = p.getLong("log_scanned_to", now - 24 * 3600_000L)
        var newest = since; var n = 0
        ctx.contentResolver.query(CallLog.Calls.CONTENT_URI, arrayOf(CallLog.Calls.NUMBER, CallLog.Calls.DATE),
            "${CallLog.Calls.TYPE} = ? AND ${CallLog.Calls.DATE} > ?",
            arrayOf(CallLog.Calls.OUTGOING_TYPE.toString(), since.toString()), "${CallLog.Calls.DATE} ASC")?.use { c ->
            while (c.moveToNext()) {
                val date = c.getLong(1); if (date > newest) newest = date
                val kind = ForwardingCodes.classify(c.getString(0)) ?: continue
                n++
                alert(ctx, kind, "A forwarding code was dialled on this phone")
            }
        }
        p.edit().putLong("log_scanned_to", newest).apply()
        return n
    }

    /** A forwarding code was just dialled (seen by the call screening service, before the network acts on it). */
    fun onCodeDialled(ctx: Context, kind: ForwardingCodes.Kind) =
        alert(ctx, kind, "A call-forwarding code was dialled on this phone")

    /** The user switched forwarding off (off code dialled, or FraudShield's "turn off" button). */
    fun markOff(ctx: Context) = prefs(ctx).edit().putLong("off_at", System.currentTimeMillis()).apply()

    /** For the app's call-forwarding tile: last ON finding vs last OFF (the flag itself is read separately). */
    fun status(ctx: Context): Map<String, Any?> = prefs(ctx).let { p ->
        mapOf("onAt" to p.getLong("on_at", 0), "offAt" to p.getLong("off_at", 0), "kind" to p.getString("on_kind", null))
    }

    private fun alert(ctx: Context, kind: ForwardingCodes.Kind, how: String) {
        android.util.Log.i("FraudShield", "forwarding switched on: kind=$kind ($how)")
        prefs(ctx).edit().putLong("on_at", System.currentTimeMillis()).putString("on_kind", kind.name).apply()
        val hi = CallNotifier.hindi()
        val what = when (kind) {
            ForwardingCodes.Kind.ALWAYS, ForwardingCodes.Kind.ALL -> if (hi) "आपकी सारी कॉल" else "ALL your calls"
            else -> if (hi) "कुछ हालात में आपकी कॉल" else "Some of your calls"
        }
        AlertNotifier.show(ctx,
            if (hi) "कॉल फ़ॉरवर्डिंग चालू हो गई है!" else "Call forwarding was just switched ON",
            if (hi) "$what अब किसी दूसरे नंबर पर जा रही हैं - OTP कॉल भी। अगर आपने यह नहीं किया, तो तुरंत बंद करें: टैप करें।"
            else "$what now go to another number - OTP calls too. If you did not do this, turn it off now: tap here.",
            "fwd:${kind}".hashCode(), mapOf(AccessGuard.OPEN to "forwarding"), kind = "forwarding")
        Thread({
            try {
                BackgroundScanner.request(ctx, "/threats", org.json.JSONObject()
                    .put("type", "CALL_FORWARDING").put("severity", "CRITICAL")
                    .put("title", "Calls are being forwarded")
                    .put("detail", "$how (${kind.name.lowercase()}). Found automatically by FraudShield"))
            } catch (_: Exception) { }
        }, "fs-fwd-report").start()
    }
}

/**
 * Android's "new outgoing call" broadcast (Android 8+, every maker; protected - only the system can send it). Sees
 * a dialled forwarding code before the network acts on it, without the call-screening role. Needs
 * PROCESS_OUTGOING_CALLS (same permission group as the call log, so no extra dialog). The call is never changed.
 */
class OutgoingCallReceiver : android.content.BroadcastReceiver() {
    override fun onReceive(ctx: Context, intent: android.content.Intent) {
        if (intent.action != android.content.Intent.ACTION_NEW_OUTGOING_CALL) return
        @Suppress("DEPRECATION") val number = intent.getStringExtra(android.content.Intent.EXTRA_PHONE_NUMBER)
        if (ForwardingCodes.classify(number) == null && !ForwardingCodes.isOffCode(number)) return
        val app = ctx.applicationContext; val done = goAsync()
        Thread({ try { ForwardingWatch.onOutgoing(app, number, "broadcast") } catch (_: Exception) { } finally { done.finish() } }, "fs-fwd-out").start()
    }
}
