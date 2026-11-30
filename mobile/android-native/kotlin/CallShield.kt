package com.fraudshield.app

import android.Manifest
import android.app.Notification
import android.app.PendingIntent
import android.content.Context
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.provider.ContactsContract
import android.service.notification.StatusBarNotification
import android.telecom.TelecomManager
import android.telephony.TelephonyManager
import org.json.JSONObject

/**
 * 21.x Call Shield auto-cut: ends / declines scam calls by itself (CallCutLogic decides).
 *  - regular calls: TelecomManager.endCall() (runtime permission "Answer phone calls")
 *  - chat-app calls (WhatsApp, Telegram, Signal, Skype, IMO, Botim; Meet / Zoom for unknown video): the call
 *    notification's own Decline / Hang up button is pressed, and the result is checked (still there = "could not end")
 * PRIME RULE - never cut a saved contact: a caller counts as known when it is in the phone's contacts (chat-app callers
 * shown as digits are looked up too), when it cannot be judged (no Contacts / Call log permission), when two calls exist
 * at once (call waiting), and for emergency / helpline / short numbers.
 * Call AUDIO is never heard - no Android app outside the system can on Android 10+.
 * After a cut: alert, the STOP screen (opened at once where Android allows it), Threat history (SCAM_CALL_ENDED, CRITICAL
 * -> linked guardians, 20.2), the number blocked (regular calls). At most one of these per number per 10 minutes.
 * The number itself is never stored in clear text beyond the call (block list = the 16.x store) or sent.
 */
object CallShield {
    private const val PREFS = "fraudshield_callshield"
    private const val ALERT_ID = 79
    private const val VOIP_MAX_AGE_MS = 2 * 3600_000L
    private const val REPEAT_GAP_MS = 10 * 60_000L

    fun settings(ctx: Context): CallCutLogic.Settings {
        val p = ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val d = CallCutLogic.Settings()
        return CallCutLogic.Settings(p.getBoolean("enabled", d.enabled), p.getBoolean("cutOnOtp", d.cutOnOtp),
            p.getBoolean("cutOnRemoteApp", d.cutOnRemoteApp), p.getBoolean("declineUnknownVideo", d.declineUnknownVideo),
            p.getBoolean("declineAllUnknownVoip", d.declineAllUnknownVoip), p.getBoolean("cutOnBankingApp", d.cutOnBankingApp),
            p.getBoolean("cutOnMediaAccess", d.cutOnMediaAccess))
    }

    fun setSetting(ctx: Context, key: String, on: Boolean) {
        if (key !in setOf("enabled", "cutOnOtp", "cutOnRemoteApp", "declineUnknownVideo", "declineAllUnknownVoip", "cutOnBankingApp", "cutOnMediaAccess",
                "showWarning", "speakWarning")) return
        ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().putBoolean(key, on).apply()
        if (key == "enabled") { if (on) ScamSignalCollector.ensure(ctx) else if (!ScamSignalCollector.enabled(ctx)) ScamSignalCollector.setEnabled(ctx, false) }
    }

    fun enabled(ctx: Context) = settings(ctx).enabled

    /** Owner choice (2026-11-26): after a cut, show the full STOP warning (default ON) and read it aloud (default OFF -
     *  the warning appears silently unless the user switches speech on). The short alert notification always stays. */
    fun showWarning(ctx: Context) = ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getBoolean("showWarning", true)
    fun speakWarning(ctx: Context) = ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getBoolean("speakWarning", false)
    private fun cutEvent(ctx: Context, r: CallCutLogic.Reason, ended: Boolean) = JSONObject().put("kind", "CALL_CUT")
        .put("reason", r.name).put("ended", ended).put("show", showWarning(ctx)).put("speak", speakWarning(ctx))

    private fun granted(ctx: Context, p: String) = ctx.checkSelfPermission(p) == PackageManager.PERMISSION_GRANTED
    fun canEndCalls(ctx: Context) = Build.VERSION.SDK_INT >= 28 && granted(ctx, Manifest.permission.ANSWER_PHONE_CALLS)
    /** Regular callers can only be judged with both permissions; otherwise every caller counts as known (never cut). */
    fun canJudgeCallers(ctx: Context) = granted(ctx, Manifest.permission.READ_CONTACTS) && granted(ctx, Manifest.permission.READ_CALL_LOG)

    fun status(ctx: Context): Map<String, Any?> {
        val s = settings(ctx)
        return mapOf("enabled" to s.enabled, "cutOnOtp" to s.cutOnOtp, "cutOnRemoteApp" to s.cutOnRemoteApp,
            "declineUnknownVideo" to s.declineUnknownVideo, "declineAllUnknownVoip" to s.declineAllUnknownVoip,
            "cutOnBankingApp" to s.cutOnBankingApp, "cutOnMediaAccess" to s.cutOnMediaAccess,
            "showWarning" to showWarning(ctx), "speakWarning" to speakWarning(ctx),
            "canEndCalls" to canEndCalls(ctx), "canJudgeCallers" to canJudgeCallers(ctx),
            "notificationAccess" to AdNotificationListener.isEnabled(ctx), "usageAccess" to UsageAuditor.hasUsageAccess(ctx))
    }

    // ---- who is calling: saved contact? ----

    /** Saved contact (phone's own lookup normalises +91 / 0 / spaces)? Emergency / helpline / short numbers count as
     *  known. Without READ_CONTACTS nobody can be judged -> known (never cut). */
    /** Call screening found this incoming caller in the contacts (or a service number) - remembered for the call. */
    @Volatile private var screenedKnownAt = 0L
    private val warnedThisCall = java.util.Collections.synchronizedSet(mutableSetOf<CallCutLogic.Reason>())
    fun noteScreenedKnown() { screenedKnownAt = System.currentTimeMillis() }
    /** True for a call that screening judged known within the last 2 minutes (it rang just now). */
    fun screenedKnownRecently() = System.currentTimeMillis() - screenedKnownAt < 120_000L

    fun isKnown(ctx: Context, number: String?): Boolean {
        if (number.isNullOrBlank() || CallCutLogic.isProtectedNumber(number)) return true
        if (Build.VERSION.SDK_INT >= 29) try {
            if (ctx.getSystemService(TelephonyManager::class.java)?.isEmergencyNumber(number) == true) return true
        } catch (_: Exception) { }
        if (!granted(ctx, Manifest.permission.READ_CONTACTS)) return true
        return try {
            val uri = Uri.withAppendedPath(ContactsContract.PhoneLookup.CONTENT_FILTER_URI, Uri.encode(number))
            ctx.contentResolver.query(uri, arrayOf(ContactsContract.PhoneLookup._ID), null, null, null)?.use { it.count > 0 } ?: true
        } catch (_: Exception) { true }
    }

    /** A contact on the phone has exactly this name (Telegram shows the phone's contact name when the caller is saved).
     *  Without contacts permission: treated as saved, like [isKnown] (never cut on a guess). */
    fun isContactName(ctx: Context, name: String?): Boolean {
        val n = name?.trim()
        if (n.isNullOrEmpty()) return false
        if (!granted(ctx, Manifest.permission.READ_CONTACTS)) return true
        return try {
            ctx.contentResolver.query(ContactsContract.Contacts.CONTENT_URI, arrayOf(ContactsContract.Contacts._ID),
                "${ContactsContract.Contacts.DISPLAY_NAME} = ? COLLATE NOCASE", arrayOf(n), null)?.use { it.count > 0 } ?: true
        } catch (_: Exception) { true }
    }

    // ---- the call right now (memory only) ----
    data class VoipCall(val key: String, val pkg: String, val ringing: Boolean, val contact: Boolean, val title: String?,
                        val decline: PendingIntent?, val at: Long)
    @Volatile var regular: CallCutLogic.Call? = null
    @Volatile var regularNumber: String? = null // only while the call lasts, for the masked alert text and the block
    @Volatile var voip: VoipCall? = null
    @Volatile private var multi = false

    /** The chat-app call, only if its notification is really still there and not too old (a missed removal must never
     *  turn a later OTP into a false "ended a call"). */
    private fun liveVoip(): VoipCall? {
        val v = voip ?: return null
        val stillThere = AdNotificationListener.activeKeys()?.contains(v.key)
        if (System.currentTimeMillis() - v.at > VOIP_MAX_AGE_MS || stillThere == false) { voip = null; return null }
        return v
    }

    /** A call is in progress right now: a regular call answered, or a chat-app call that is ongoing (not just ringing). */
    fun callInProgress(): Boolean = regular?.active == true || liveVoip()?.ringing == false

    private fun currentCall(): Pair<CallCutLogic.Call, Boolean>? {
        liveVoip()?.let { v -> return CallCutLogic.Call(v.ringing, !v.ringing, v.contact, voip = true, multi = multi) to true }
        regular?.let { return it.copy(multi = multi || it.multi) to false }
        return null
    }

    /** ScamSignalCollector: regular call state. [contact] = known (see [isKnown]). */
    fun onRegularCall(ringing: Boolean, active: Boolean, contact: Boolean, number: String?, ctx: Context? = null) {
        if (!ringing && !active) { regular = null; regularNumber = null; multi = false; screenedKnownAt = 0L; warnedThisCall.clear(); ctx?.let { hideScamButton(it) }; return }
        regular = CallCutLogic.Call(ringing, active, contact, voip = false, multi = multi)
        regularNumber = number
        // 21.12: "Scam call? Tap here" only for a single call that is not from a known number
        if (ctx != null) { if (!contact && !multi && enabled(ctx) && canEndCalls(ctx)) showScamButton(ctx) else hideScamButton(ctx) }
    }

    /** A second call rings while one is in progress (call waiting): from now until all calls end, nothing is cut
     *  automatically and the tap button is hidden - which call is which cannot be told apart. */
    fun onCallWaiting(ctx: Context) {
        multi = true
        regular = regular?.copy(multi = true)
        hideScamButton(ctx)
    }

    /** Something happened (OTP / remote app / banking app / words) - decide and act. Returns the decision. */
    fun onEvent(ctx: Context, event: CallCutLogic.Event): CallCutLogic.Decision {
        val app = ctx.applicationContext
        val now = currentCall()
        val d = CallCutLogic.decide(now?.first, event, settings(app))
        // debug builds only: the decision path, never a number or message text
        if (BuildConfig.DEBUG) android.util.Log.i("FraudShieldCall", "event=$event call=${now?.first} voip=${now?.second} -> $d")
        act(app, d, viaVoip = now?.second == true)
        return d
    }

    private fun act(ctx: Context, d: CallCutLogic.Decision, viaVoip: Boolean) {
        val reason = d.reason ?: return
        when (d.action) {
            CallCutLogic.Action.NONE -> return
            // once per call and reason: reopening the Gallery during a call with family must not repeat it (device 2026-11-29)
            CallCutLogic.Action.WARN -> if (warnedThisCall.add(reason)) warn(ctx, reason)
            CallCutLogic.Action.END_CALL, CallCutLogic.Action.DECLINE -> {
                if (viaVoip) {
                    val v = voip ?: return
                    pressDecline(ctx, v) { ok -> if (ok) afterCut(ctx, reason, CallCutLogic.mask(v.title), null) else couldNotEnd(ctx, reason) }
                } else {
                    val number = regularNumber
                    if (endRegularCall(ctx)) afterCut(ctx, reason, CallCutLogic.mask(number), number) else couldNotEnd(ctx, reason)
                }
            }
        }
    }

    /** Presses Decline / Hang up, then checks ~2 s later that the call notification is gone or changed (Android 14+
     *  can silently refuse a background tap). */
    private fun pressDecline(ctx: Context, v: VoipCall, done: (Boolean) -> Unit) {
        val pi = v.decline ?: return done(false)
        try { pi.send() } catch (e: Exception) { return done(false) }
        Thread {
            try { Thread.sleep(2_000) } catch (_: InterruptedException) { }
            val still = AdNotificationListener.callNotificationStillRinging(v.key, v.ringing)
            if (!still) voip = null
            done(!still)
        }.start()
    }

    @Suppress("DEPRECATION", "MissingPermission")
    private fun endRegularCall(ctx: Context): Boolean {
        if (!canEndCalls(ctx)) return false
        return try { ctx.getSystemService(TelecomManager::class.java)?.endCall() == true } catch (e: Exception) { false }
    }

    private fun hindi() = java.util.Locale.getDefault().language == "hi"

    private fun reasonText(r: CallCutLogic.Reason): String = if (hindi()) when (r) {
        CallCutLogic.Reason.OTP -> "कॉल के दौरान एक OTP आया"
        CallCutLogic.Reason.REMOTE_APP -> "कॉल के दौरान स्क्रीन-शेयरिंग / रिमोट कंट्रोल ऐप खोला गया"
        CallCutLogic.Reason.BANKING_APP -> "कॉल के दौरान बैंक / UPI ऐप खोला गया"
        CallCutLogic.Reason.MEDIA_ACCESS -> "कॉल के दौरान गैलरी / कैमरा / फ़ाइलें खोली गईं - आधार, PAN, बैंक कार्ड या चेक की फ़ोटो कॉल करने वाले को कभी न भेजें"
        CallCutLogic.Reason.UNKNOWN_VIDEO_CALL -> "एक अनजान नंबर ने चैट ऐप पर वीडियो कॉल किया"
        CallCutLogic.Reason.UNKNOWN_VOIP_CALL -> "एक अनजान नंबर ने चैट ऐप पर कॉल किया"
        CallCutLogic.Reason.DIGITAL_ARREST -> "कॉल करने वाले ने खुद को पुलिस / सीबीआई / कस्टम बताया (\"डिजिटल अरेस्ट\")"
        CallCutLogic.Reason.DIGITAL_ARREST_MESSAGE -> "एक अनजान नंबर के मैसेज में पुलिस / सीबीआई / गिरफ्तारी की धमकी है (\"डिजिटल अरेस्ट\")"
        CallCutLogic.Reason.USER_TAPPED -> "आपने इसे स्कैम कॉल बताया (नंबर ब्लॉक)"
    } else when (r) {
        CallCutLogic.Reason.OTP -> "a one-time code arrived during the call"
        CallCutLogic.Reason.REMOTE_APP -> "a screen-sharing / remote-control app was opened during the call"
        CallCutLogic.Reason.BANKING_APP -> "a bank / UPI app was opened during the call"
        CallCutLogic.Reason.MEDIA_ACCESS -> "your Gallery / camera / files were opened during the call - never send photos of Aadhaar, PAN, bank card or cheque to a caller"
        CallCutLogic.Reason.UNKNOWN_VIDEO_CALL -> "an unknown number video-called you on a chat app"
        CallCutLogic.Reason.UNKNOWN_VOIP_CALL -> "an unknown number called you on a chat app"
        CallCutLogic.Reason.DIGITAL_ARREST -> "the caller claimed to be police / CBI / customs (\"digital arrest\")"
        CallCutLogic.Reason.DIGITAL_ARREST_MESSAGE -> "a message from an unknown number threatens police / CBI action (\"digital arrest\")"
        CallCutLogic.Reason.USER_TAPPED -> "you said it was a scam call (number blocked)"
    }

    private val lastCut = java.util.concurrent.ConcurrentHashMap<String, Long>()

    private fun afterCut(ctx: Context, r: CallCutLogic.Reason, who: String, number: String?) {
        // the same number redialling: the call is still ended, but one alert / threat / guardian push per 10 minutes
        val now = System.currentTimeMillis()
        val repeat = (lastCut[who] ?: 0) > now - REPEAT_GAP_MS
        lastCut[who] = now
        if (number != null && !CallCutLogic.isProtectedNumber(number)) // regular call: block the number that was ENDED
            try { CallGuardStore.load(ctx); CallGuardStore.setBlocked(ctx, number, true) } catch (_: Exception) { }
        if (repeat) { android.util.Log.i("FraudShieldCall", "call ended: ${r.name} (same caller again - no new alert)"); return }
        val hi = hindi()
        AlertNotifier.show(ctx, if (hi) "FraudShield ने $who की कॉल काट दी" else "FraudShield ended a call from $who",
            (if (hi) "क्यों: " else "Why: ") + reasonText(r) + (if (hi) ". पुलिस कभी वीडियो कॉल पर गिरफ्तार नहीं करती, और कोई असली व्यक्ति OTP नहीं माँगता। पैसे गए हों तो 1930 पर कॉल करें।"
            else ". Police never arrest anyone on a video call, and nobody genuine asks for an OTP. If you lost money call 1930."), ALERT_ID, kind = "callEnded")
        AdNotificationListener.queueEvent(ctx, cutEvent(ctx, r, true))
        if (showWarning(ctx)) openStopScreen(ctx) // the warning screen only when the user wants it
        Thread {
            try {
                BackgroundScanner.request(ctx, "/threats", JSONObject().put("type", "SCAM_CALL_ENDED").put("severity", "CRITICAL")
                    .put("title", "FraudShield ended a scam call").put("detail", "Reason: ${r.name}").put("sourceApp", "callshield"))
            } catch (_: Exception) { }
        }.start()
        android.util.Log.i("FraudShieldCall", "call ended: ${r.name}")
    }

    /** 21.12 / 21.10: the STOP screen at once, over whatever is on screen, where Android allows it (overlay permission);
     *  otherwise the alert opens it when tapped. */
    private fun openStopScreen(ctx: Context) {
        if (!BlockedSite.canShowOverApps(ctx)) return
        try {
            ctx.startActivity(android.content.Intent(ctx, MainActivity::class.java)
                .addFlags(android.content.Intent.FLAG_ACTIVITY_NEW_TASK or android.content.Intent.FLAG_ACTIVITY_REORDER_TO_FRONT))
        } catch (_: Exception) { }
    }

    private fun couldNotEnd(ctx: Context, r: CallCutLogic.Reason) {
        // reason name only (no number): device 2026-11-29 a cut that silently did not happen left no trace in the log
        android.util.Log.w("FraudShieldCall", "could not end call: ${r.name} canEndCalls=${canEndCalls(ctx)}")
        val hi = hindi()
        AlertNotifier.show(ctx, if (hi) "कॉल नहीं कट पाई - अभी खुद काटें" else "Could not end the call - hang up now",
            (if (hi) "क्यों: " else "Why: ") + reasonText(r) + (if (hi) ". कोई कोड न बताएँ।" else ". Share no code."), ALERT_ID, kind = "callEnded")
        AdNotificationListener.queueEvent(ctx, cutEvent(ctx, r, false))
    }

    fun warn(ctx: Context, r: CallCutLogic.Reason) {
        val hi = hindi()
        AlertNotifier.show(ctx, if (hi) "सावधान - यह स्कैम हो सकता है" else "Careful - this may be a scam",
            (if (hi) "क्यों: " else "Why: ") + reasonText(r) + (if (hi) ". कॉल काटें, कोई कोड न बताएँ, स्क्रीन-शेयरिंग ऐप बंद करें।"
            else ". Hang up, share no code, close any screen-sharing app."), ALERT_ID, kind = "callWarning")
        AdNotificationListener.queueEvent(ctx, cutEvent(ctx, r, false))
    }

    // ---- 21.12 "Scam call? Tap here": one tap ends the call, blocks the number, opens the STOP screen ----
    private const val BUTTON_ID = 80
    private const val CH_BUTTON = "fraudshield_callshield"
    const val ACTION_USER_CUT = "com.fraudshield.app.CALL_SHIELD_END"

    private fun showScamButton(ctx: Context) {
        val nm = ctx.getSystemService(android.app.NotificationManager::class.java) ?: return
        if (Build.VERSION.SDK_INT >= 26) nm.createNotificationChannel(android.app.NotificationChannel(CH_BUTTON, "Call Shield",
            android.app.NotificationManager.IMPORTANCE_HIGH))
        val pi = PendingIntent.getBroadcast(ctx, BUTTON_ID, android.content.Intent(ctx, CallShieldReceiver::class.java).setAction(ACTION_USER_CUT),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
        val hi = hindi()
        val n = androidx.core.app.NotificationCompat.Builder(ctx, CH_BUTTON)
            .setSmallIcon(android.R.drawable.ic_dialog_alert)
            .setContentTitle(if (hi) "स्कैम कॉल? यहाँ दबाएँ" else "Scam call? Tap here")
            .setContentText(if (hi) "एक टैप: कॉल कटेगी और नंबर ब्लॉक होगा" else "One tap ends the call and blocks this number")
            .setOngoing(true).setPriority(androidx.core.app.NotificationCompat.PRIORITY_HIGH)
            .setCategory(androidx.core.app.NotificationCompat.CATEGORY_CALL)
            .setContentIntent(pi)
            .addAction(android.R.drawable.ic_menu_close_clear_cancel, if (hi) "कॉल काटें + ब्लॉक" else "End + block", pi)
            .build()
        try { nm.notify(BUTTON_ID, n) } catch (_: SecurityException) { }
    }

    private fun hideScamButton(ctx: Context) { ctx.getSystemService(android.app.NotificationManager::class.java)?.cancel(BUTTON_ID) }

    /** The user tapped "Scam call? Tap here". Refused for a known caller or two calls at once (could end / block the
     *  wrong one). Blocks only the number of the call that was really ended. */
    fun onUserCut(ctx: Context): Boolean {
        val app = ctx.applicationContext
        hideScamButton(app)
        val call = regular
        val number = regularNumber
        if (call == null || call.contact || call.multi || multi) return false
        if (!endRegularCall(app)) { couldNotEnd(app, CallCutLogic.Reason.USER_TAPPED); return false }
        afterCut(app, CallCutLogic.Reason.USER_TAPPED, CallCutLogic.mask(number), number)
        return true
    }

    // ---- chat-app call notifications (from AdNotificationListener) ----

    fun isCallNotification(sbn: StatusBarNotification): Boolean {
        val n = sbn.notification
        return n.category == Notification.CATEGORY_CALL ||
            n.extras.getString(Notification.EXTRA_TEMPLATE)?.contains("CallStyle") == true ||
            CallCutLogic.isOngoingChatCall(sbn.packageName, sbn.isOngoing, n.actions.orEmpty().map { it.title?.toString() })
    }

    fun onVoipNotification(ctx: Context, sbn: StatusBarNotification) {
        val pkg = sbn.packageName
        if (pkg !in CallCutLogic.VOIP_APPS && pkg !in CallCutLogic.VIDEO_ONLY_APPS) return
        if (!enabled(ctx)) return
        val n = sbn.notification
        val title = n.extras.getCharSequence(Notification.EXTRA_TITLE)?.toString()
        val text = listOfNotNull(title, n.extras.getCharSequence(Notification.EXTRA_TEXT), n.extras.getCharSequence(Notification.EXTRA_SUB_TEXT)).joinToString(" ")
        val actions = n.actions.orEmpty()
        // ringing = Android's call-type flag says incoming / screening (CallStyle), else a pick-up button exists
        val ringing = CallCutLogic.isRingingCallType(n.extras.getInt("android.callType", 0)) ||
            actions.any { CallCutLogic.isAnswerAction(it.title?.toString()) }
        val decline = actions.firstOrNull { CallCutLogic.isDeclineAction(it.title?.toString()) }?.actionIntent
        // a name = saved in the chat app; digits are looked up in the phone's contacts too (relatives saved as 098...)
        val contact = CallCutLogic.chatCallerSaved(pkg, title,
            numberSaved = CallCutLogic.looksLikeNumber(title) && isKnown(ctx, title),
            nameSaved = !CallCutLogic.looksLikeNumber(title) && isContactName(ctx, title))
        val before = voip
        voip = VoipCall(sbn.key, pkg, ringing, contact, title, decline, System.currentTimeMillis())
        if (before?.key == sbn.key && before.ringing == ringing) return // same call, same phase: already judged
        // an ongoing chat-app call from an unsaved number: watch which apps come to the front (remote-control app -> hang up)
        if (!ringing) ScamSignalCollector.startCallPolling(ctx) // saved contacts too: they get warnings (owner 2026-11-29)
        val video = CallCutLogic.isVideo(text)
        if (BuildConfig.DEBUG) android.util.Log.i("FraudShieldCall", "voip-call ringing=$ringing contact=$contact video=$video declineFound=${decline != null}")
        val event = when {
            CallCutLogic.isDigitalArrest(text) -> CallCutLogic.Event.DIGITAL_ARREST_WORDS
            ringing && video && !contact -> CallCutLogic.Event.VIDEO_CALL_UNKNOWN
            ringing && !contact && pkg in CallCutLogic.VOIP_APPS -> CallCutLogic.Event.VOIP_INCOMING_UNKNOWN
            else -> null
        } ?: return
        onEvent(ctx, event)
    }

    fun onNotificationRemoved(sbn: StatusBarNotification) { if (voip?.key == sbn.key) { voip = null; if (regular == null) warnedThisCall.clear() } }
}

/** 21.12: the "Scam call? Tap here" button (not exported - only FraudShield's own notification can send it). */
class CallShieldReceiver : android.content.BroadcastReceiver() {
    override fun onReceive(ctx: Context, intent: android.content.Intent) {
        if (intent.action == CallShield.ACTION_USER_CUT) CallShield.onUserCut(ctx)
    }
}
