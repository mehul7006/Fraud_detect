package com.fraudshield.app

import android.content.ComponentName
import android.content.Context
import android.provider.Settings
import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification
import org.json.JSONArray
import org.json.JSONObject

/**
 * Runs in background once the user grants Notification Access.
 * PRIVACY: we never store message text. We keep only (a) per-package notification timestamps for ad-abuse counting,
 * (b) extracted URLs, (c) a flag "login-code notification seen" (the code itself is never stored).
 */
class AdNotificationListener : NotificationListenerService() {

    override fun onListenerConnected() { // 13.10 / 13.11: this service runs all the time - a good host
        instance = this
        android.util.Log.i("FraudShield", "notification listener: connected")
        InstallWatcher.register(this)
        ApkGuard.start(this) // app files arriving in WhatsApp / Telegram / Download (owner request 2026-12-01)
        NetSync.register(this) // offline-first: catch up the moment internet is back
        if (simReceiver == null) simReceiver = SimSwapWatch.register(this) // 20.1: catch a short SIM out-and-back-in
        try { ForwardingWatch.register(this) } catch (_: Exception) { } // live: forwarding flag + forwarding codes dialled
        ForwardingWatch.startFiveMinuteCheck(this) // extra re-check every 5 min (the health job's minimum is 15 min)
        // off the main thread: WarnScheduler walks the installed apps; on a slow / busy phone this used to take
        // long enough for Android to report "FraudShield isn't responding" (seen on the emulator, 2026-11-24)
        Thread({
            try { WarnScheduler.tick(this) } catch (_: Exception) { }
            try { ScamSignalCollector.ensure(this) } catch (_: Exception) { } // 15.2 live scam guard (opt-in; posts to its own handler)
        }, "fs-listener-start").start()
    }

    override fun onNotificationPosted(sbn: StatusBarNotification) {
        val pkg = sbn.packageName
        if (pkg == packageName) { // FraudShield's own notification -> the in-app inbox (bell, last 36 h); status ones skipped
            val n = sbn.notification
            if (!sbn.isOngoing && (n.flags and android.app.Notification.FLAG_GROUP_SUMMARY) == 0) try {
                val ex = n.extras
                InboxStore.add(this, sbn.key, ex.getCharSequence("android.title")?.toString(),
                    (ex.getCharSequence("android.bigText") ?: ex.getCharSequence("android.text"))?.toString(), sbn.postTime,
                    InboxStore.kindOf(ex.getString(AlertNotifier.KIND), n.channelId))
            } catch (_: Exception) { }
            return
        }
        // a chat message may carry a file: look at the received-file folders in a moment (backs up the folder watcher)
        if (pkg in ApkGuardLogic.RISKY_SOURCES && !sbn.isOngoing) ApkGuard.soon(this)
        // 19.3 Call Shield: chat-app call notifications are "ongoing" too - handled before the noise filter below
        if (BuildConfig.DEBUG && (pkg in CallCutLogic.VOIP_APPS || pkg in CallCutLogic.VIDEO_ONLY_APPS)) {
            val n = sbn.notification
            val acts = n.actions.orEmpty().map { it.title?.toString() ?: "" }
            android.util.Log.i("FraudShieldCall", "voip-notif pkg=$pkg isCall=${CallShield.isCallNotification(sbn)} category=${n.category} " +
                "template=${n.extras.getString(android.app.Notification.EXTRA_TEMPLATE)?.substringAfterLast('$')} ongoing=${sbn.isOngoing} " +
                "actions=$acts answer=${acts.any { CallCutLogic.isAnswerAction(it) }} decline=${acts.any { CallCutLogic.isDeclineAction(it) }} " +
                "titleIsNumber=${CallCutLogic.looksLikeNumber(n.extras.getCharSequence(android.app.Notification.EXTRA_TITLE)?.toString())}")
        }
        if ((pkg in CallCutLogic.VOIP_APPS || pkg in CallCutLogic.VIDEO_ONLY_APPS) && CallShield.isCallNotification(sbn)) {
            try { CallShield.onVoipNotification(this, sbn) } catch (_: Exception) { }
            return
        }
        // the phone app's "call forwarding is on" sign is an ongoing notification -> checked before the noise filter
        try {
            val ex = sbn.notification.extras
            ForwardingWatch.onPhoneNotification(this, pkg, ex.getCharSequence("android.title")?.toString(),
                listOfNotNull(ex.getCharSequence("android.text"), ex.getCharSequence("android.bigText")).joinToString(" "))
        } catch (_: Exception) { }
        // noise: ongoing (music, downloads, navigation) and group summaries repeat the same text
        if (sbn.isOngoing || (sbn.notification.flags and android.app.Notification.FLAG_GROUP_SUMMARY) != 0) return
        val prefs = getSharedPreferences(PREFS, MODE_PRIVATE)
        val now = System.currentTimeMillis()

        // 1. count notifications in the last hour (timestamps only, capped per package - 6.4)
        synchronized(LOCK) {
            val key = "n_$pkg"
            prefs.edit().putString(key, NotifCounter.add(prefs.getString(key, null), now)).apply()
        }

        val extras = sbn.notification.extras
        val text = listOfNotNull(extras.getCharSequence("android.title"), extras.getCharSequence("android.text"),
            extras.getCharSequence("android.bigText")).joinToString(" ")

        // 15.2 / 15.4: a one-time code arrived - only the FACT is passed on, never the text or the code
        // Android 15+ HIDES the text of OTP notifications from apps like FraudShield ("sensitive notification content"),
        // so the code can't be seen - but Android flags such a notification as sensitive: that flag IS the OTP signal
        // (device finding, POCO M6 Pro Android 15, 2026-11-26: an OTP SMS during a scam call was not recognised)
        val sensitive = hasSensitiveContent(sbn)
        // a code arrived (hidden by Android or visible), OR the word "OTP" is merely mentioned (owner rule: wording, not format)
        val otpLike = sensitive || ScamSignalLogic.isOtpText(text) || ScamSignalLogic.mentionsOtp(text)
        if (BuildConfig.DEBUG && otpLike) android.util.Log.i("FraudShieldCall", "otp-like notification from $pkg (sensitive=$sensitive, text never logged)")
        // hidden OTPs all carry the same placeholder text: tell them apart by the notification itself, not by the text
        val otpKey = if (sensitive) "otp:${sbn.key}:${sbn.notification.`when`}" else "otp:$pkg:${text.hashCode()}"
        if (otpLike && firstSeenRecently(otpKey, now)) {
            // the live-scam statistics (15.2) only count a real code; Call Shield also acts on a mere mention
            if (sensitive || ScamSignalLogic.isOtpText(text)) try { ScamSignalCollector.onOtp(this) } catch (_: Exception) { }
            try { CallShield.onEvent(this, CallCutLogic.Event.OTP_ARRIVED) } catch (_: Exception) { } // 19.3: cut the scam call
        }

        // 20.3 digital-arrest words in a chat / SMS MESSAGE: a warning at most (never a cut - news forwards exist), only when
        // the sender is a phone number (not a saved name or a group); once per message body per 24 h
        if (pkg in CallCutLogic.VOIP_APPS || pkg in CallCutLogic.VIDEO_ONLY_APPS || isSmsApp(pkg)) {
            val title = extras.getCharSequence("android.title")?.toString()
            val body = listOfNotNull(extras.getCharSequence("android.text"), extras.getCharSequence("android.bigText")).joinToString(" ")
            if (CallCutLogic.messageAction(title, body) == CallCutLogic.Action.WARN && firstAlertToday(this, "arrest:${body.hashCode()}")) {
                try {
                    CallShield.warn(this, CallCutLogic.Reason.DIGITAL_ARREST_MESSAGE)
                    reportThreat("DIGITAL_ARREST", "HIGH", "\"Digital arrest\" scam message", "Police / CBI / arrest words from ${CallCutLogic.mask(title)}")
                } catch (_: Exception) { }
            }
        }
        // 20.4 a "bank / UPI / KYC / OTP" SMS from an ordinary mobile number = spoofed (real ones use a registered header)
        if (isSmsApp(pkg)) {
            val sender = extras.getCharSequence("android.title")?.toString()
            val body = listOfNotNull(extras.getCharSequence("android.text"), extras.getCharSequence("android.bigText")).joinToString(" ")
            try { ForwardingWatch.onOperatorSms(this, sender, body) } catch (_: Exception) { } // operator: "call forwarding activated"
            if (FakeSenderRules.isFake(sender, body) && firstAlertToday(this, "fakesender:${body.hashCode()}")) {
                val hi = java.util.Locale.getDefault().language == "hi"
                AlertNotifier.show(this,
                    if (hi) "यह \"बैंक\" SMS एक आम मोबाइल नंबर से आया है" else "This \"bank\" SMS came from an ordinary mobile number",
                    if (hi) "असली बैंक, UPI और OTP SMS हमेशा रजिस्टर्ड नाम (जैसे VM-SBIINB) से आते हैं। इसके लिंक न खोलें, कोई कोड या जानकारी न दें।"
                    else "Real bank, UPI and OTP messages always come from a registered sender name (like VM-SBIINB). Do not open its link or share any code or details.",
                    "fakesender:${body.hashCode()}".hashCode(), kind = "fakeSms")
                reportThreat("FAKE_SENDER_SMS", "HIGH", "Fake bank SMS from a mobile number", "Sender ${CallCutLogic.mask(sender)}")
            }
        }

        // 14.4 (optional, off by default): the message TEXT judged by the on-device scam model - never leaves the phone
        try {
            val body = listOfNotNull(extras.getCharSequence("android.text"), extras.getCharSequence("android.bigText")).joinToString(" ")
            val disabled = BackgroundSession.load(this)?.disabled ?: emptySet()
            val check = MessageTextCheck.shouldCheck(pkg, isSmsApp(pkg), MessageTextCheck.isOn(this), disabled, body, sensitive)
            if (BuildConfig.DEBUG && (isSmsApp(pkg) || pkg in MessageTextCheck.CHAT_APPS))
                android.util.Log.i("FraudShieldMsg", "msgtext $pkg check=$check len=${body.length} sensitive=$sensitive") // never the text
            if (check && firstSeenRecently("msgtext:$pkg:${body.hashCode()}", now)) {
                val r = MessageClassifier.get(this).classify(body)
                if (BuildConfig.DEBUG) android.util.Log.i("FraudShieldMsg", "msgtext score=${"%.2f".format(r.scamProbability)} ${r.category}")
                MessageTextCheck.verdict(r.scamProbability, r.category)?.let { cat ->
                    if (firstAlertToday(this, "msgtext:${body.hashCode()}")) {
                        val appName = try { packageManager.getApplicationLabel(packageManager.getApplicationInfo(pkg, 0)).toString() } catch (e: Exception) { pkg }
                        val (t, b) = MessageTextCheck.alert(appName, cat, (r.scamProbability * 100).toInt(), CallNotifier.hindi())
                        AlertNotifier.show(this, t, b, "msgtext:${body.hashCode()}".hashCode(), kind = "scamMessage")
                    }
                }
            }
        } catch (_: Throwable) { } // the model must never break the listener

        // 2. URLs in any notification (WhatsApp, Telegram, SMS, mail...)
        // 7.11: while FraudShield is closed the link is checked right here (BackgroundScanner); otherwise / if that
        // is not possible it is queued for the app exactly as before.
        val queue: (JSONObject) -> Unit = { addEvent(prefs, it) }
        val links = UrlExtractor.extract(text).take(5).filter { firstSeenRecently(it, now) }
        // owner request 2026-12-05: links AND files from a chat the owner trusts (Settings > Trusted chats) - LinkTrust
        val chatNames = try {
            listOf("android.title", "android.conversationTitle", "android.subText", "android.title.big")
                .mapNotNull { extras.getCharSequence(it)?.toString() }
        } catch (_: Throwable) { emptyList() }
        val chatApp = LinkTrust.appOf(pkg, isSmsApp(pkg))
        if (chatApp != null) try { // the chat's NAME only (never the message), so Settings can offer it to trust
            (extras.getCharSequence("android.conversationTitle") ?: extras.getCharSequence("android.title"))
                ?.toString()?.let { LinkTrust.recordChat(this, chatApp, it) }
        } catch (_: Throwable) { }
        val files = try { LinkTrust.fileNamesIn(text) } catch (_: Throwable) { emptyList() }
        val fromChat = if (links.isEmpty() && files.isEmpty()) null else try {
            LinkTrust.matchedChat(LinkTrust.chats(this), pkg, isSmsApp(pkg), chatNames) { number -> contactNames(number) }
        } catch (_: Throwable) { null }
        val trustedChat = fromChat != null
        if (fromChat != null) files.forEach { LinkTrust.rememberTrustedFile(this, it, fromChat) }
        links.forEach { url ->
            if (!BackgroundScanner.onLink(this, url, pkg, queue, trustedChat))
                queue(JSONObject().put("kind", "LINK").put("pkg", pkg).put("url", url).put("trusted", trustedChat))
        }

        // 3. login-code notifications for WhatsApp/Telegram -> possible takeover attempt
        val low = text.lowercase()
        val mentionsApp = low.contains("whatsapp") || low.contains("telegram") || pkg.contains("whatsapp") || pkg.contains("telegram")
        // SMS / chat apps re-post old notifications when their group updates ("3 new messages"): the same notice must
        // not alert again. Key = app + kind + hash of the text, kept in memory only (the code is never stored).
        val noticeKey = { kind: String -> "notice:$kind:$pkg:${text.hashCode()}" }
        // only a REAL login code (SMS naming WhatsApp/Telegram, or the official "Telegram" account) - never a chat
        // message that merely says "code"/"OTP" (device finding 2026-11-26)
        val loginApp = ScamSignalLogic.loginCodeApp(pkg, extras.getCharSequence("android.title")?.toString(), text, isSmsApp(pkg))
        if (loginApp != null && firstSeenRecently(noticeKey("code"), now)) {
            val app = loginApp
            // app closed: alert at once from here (like new-device notices); app open: the app shows its own alert
            if (!BackgroundScanner.onLoginCode(this, app, queue)) addEvent(prefs, JSONObject().put("kind", "LOGIN_CODE").put("pkg", pkg).put("app", app))
        }
        // 4. new device / linked device notices
        if (mentionsApp && (low.contains("new login") || low.contains("new device") || low.contains("linked device")
                    || low.contains("whatsapp web") || low.contains("log in from")) && firstSeenRecently(noticeKey("device"), now)) {
            val app = if (low.contains("telegram") || pkg.contains("telegram")) "telegram" else "whatsapp"
            if (!BackgroundScanner.onNewDevice(this, app, queue)) addEvent(prefs, JSONObject().put("kind", "NEW_DEVICE").put("pkg", pkg).put("app", app))
        }
    }

    override fun onNotificationRemoved(sbn: StatusBarNotification) { CallShield.onNotificationRemoved(sbn) } // 21.x call over

    override fun onListenerDisconnected() {
        if (instance === this) instance = null
        super.onListenerDisconnected()
        rebindIfNeeded(this) // ask Android to connect us again (Call Shield for WhatsApp / Telegram depends on it)
    }

    /** Default SMS app or a known SMS app (sender name in the notification title). */
    /** Names saved in the phone's contacts for [number] (a saved WhatsApp number shows as its contact name). Empty
     *  without the Contacts permission. Nothing is stored or sent. */
    private fun contactNames(number: String): List<String> = try {
        if (checkSelfPermission(android.Manifest.permission.READ_CONTACTS) != android.content.pm.PackageManager.PERMISSION_GRANTED) emptyList()
        else contentResolver.query(android.net.Uri.withAppendedPath(android.provider.ContactsContract.PhoneLookup.CONTENT_FILTER_URI,
                android.net.Uri.encode(number)), arrayOf(android.provider.ContactsContract.PhoneLookup.DISPLAY_NAME), null, null, null)
            ?.use { c -> buildList { while (c.moveToNext()) c.getString(0)?.let { add(it) } } } ?: emptyList()
    } catch (_: Exception) { emptyList() }

    private fun isSmsApp(pkg: String): Boolean =pkg in FakeSenderRules.SMS_APPS ||
        pkg == (try { android.provider.Telephony.Sms.getDefaultSmsPackage(this) } catch (_: Exception) { null })

    /** Threat history (never the message text or the full number). Offline / signed out: skipped. */
    private fun reportThreat(type: String, severity: String, title: String, detail: String) {
        Thread { try { BackgroundScanner.request(this, "/threats", JSONObject().put("type", type).put("severity", severity)
            .put("title", title).put("detail", detail).put("sourceApp", "notification")) } catch (_: Exception) { } }.start()
    }

    /** Android 15+ replaces the text of notifications with one-time codes by a fixed system sentence ("Sensitive
     *  notification content hidden", in the phone's language) for apps like FraudShield. That sentence = an OTP arrived.
     *  Read from Android's own resources, never hard-coded, so every language works. */
    private fun hasSensitiveContent(sbn: StatusBarNotification): Boolean {
        val marker = redactedMarker ?: return false
        val e = sbn.notification.extras
        return listOfNotNull(e.getCharSequence("android.text"), e.getCharSequence("android.bigText"))
            .any { it.toString().contains(marker) }
    }

    @Synchronized
    private fun addEvent(prefs: android.content.SharedPreferences, e: JSONObject) {
        val arr = JSONArray(prefs.getString(EVENTS, "[]"))
        if (arr.length() > 200) return // safety cap
        arr.put(e)
        prefs.edit().putString(EVENTS, arr.toString()).apply()
    }

    private var simReceiver: android.content.BroadcastReceiver? = null

    companion object {
        const val PREFS = "fraudshield_events"
        private const val EVENTS = "pending"
        private const val DEDUPE_MS = 300_000L // same link within 5 minutes is queued once
        private val seen = object : LinkedHashMap<String, Long>(64, 0.75f, false) {
            override fun removeEldestEntry(e: MutableMap.MutableEntry<String, Long>) = size > 200
        }

        @Synchronized
        fun firstSeenRecently(url: String, now: Long): Boolean {
            val k = url.lowercase()
            val last = seen[k]
            if (last != null && now - last < DEDUPE_MS) return false
            seen[k] = now
            return true
        }

        private val LOCK = Any()

        /** Android's own "content hidden" sentence (Android 15+), or null where the system has none. */
        val redactedMarker: String? by lazy {
            try {
                val r = android.content.res.Resources.getSystem()
                val id = r.getIdentifier("redacted_notification_message", "string", "android")
                if (id != 0) r.getString(id).trim().takeIf { it.length >= 8 } else null
            } catch (_: Throwable) { null }
        }

        @Volatile var instance: AdNotificationListener? = null

        /** Device 2026-11-30 (POCO, HyperOS): after an app update the listener stayed allowed but was never connected
         *  again - no WhatsApp / Telegram call was seen, an unknown Telegram call + GPay was not cut. Android lets the app
         *  ask for the connection back; harmless when it is already connected. */
        fun rebindIfNeeded(ctx: Context) {
            if (instance != null) return
            try {
                if (ctx.packageName !in androidx.core.app.NotificationManagerCompat.getEnabledListenerPackages(ctx)) return
                val cn = android.content.ComponentName(ctx, AdNotificationListener::class.java)
                android.service.notification.NotificationListenerService.requestRebind(cn)
                android.util.Log.i("FraudShield", "notification listener: rebind requested")
                // Device 2026-11-30 (POCO, HyperOS): the request alone was ignored - the listener stayed allowed but
                // unbound (no calls, no OTPs seen). Still not connected after a few seconds: switch the component off and
                // on, which makes the system bind it again. At most once a minute (the toggle itself disconnects).
                val app = ctx.applicationContext
                android.os.Handler(android.os.Looper.getMainLooper()).postDelayed({
                    if (instance != null) return@postDelayed
                    val now = System.currentTimeMillis()
                    if (now - lastToggle < 60_000L) return@postDelayed
                    lastToggle = now
                    try {
                        val pm = app.packageManager
                        pm.setComponentEnabledSetting(cn, android.content.pm.PackageManager.COMPONENT_ENABLED_STATE_DISABLED,
                            android.content.pm.PackageManager.DONT_KILL_APP)
                        pm.setComponentEnabledSetting(cn, android.content.pm.PackageManager.COMPONENT_ENABLED_STATE_ENABLED,
                            android.content.pm.PackageManager.DONT_KILL_APP)
                        android.service.notification.NotificationListenerService.requestRebind(cn)
                        android.util.Log.i("FraudShield", "notification listener: still unbound - component toggled")
                    } catch (e: Exception) { android.util.Log.w("FraudShield", "notification listener toggle failed: ${e.javaClass.simpleName}") }
                }, 5_000L)
            } catch (e: Exception) { android.util.Log.w("FraudShield", "notification listener rebind failed: ${e.javaClass.simpleName}") }
        }
        @Volatile private var lastToggle = 0L

        /** Keys of the notifications showing now; null = the listener is not connected (cannot tell). */
        fun activeKeys(): Set<String>? = try { instance?.activeNotifications?.map { it.key }?.toSet() } catch (_: Exception) { null }

        /** 21.x: is this chat-app call notification still there in the same phase (still ringing / still in a call)? */
        fun callNotificationStillRinging(key: String, ringing: Boolean): Boolean = try {
            val n = instance?.activeNotifications?.firstOrNull { it.key == key }?.notification
            n != null && n.actions.orEmpty().any { if (ringing) CallCutLogic.isAnswerAction(it.title?.toString()) else CallCutLogic.isDeclineAction(it.title?.toString()) }
        } catch (_: Exception) { false }

        /** Message-based alerts: once per body per 24 h, remembered across restarts (max 300 entries). */
        @Synchronized fun firstAlertToday(ctx: Context, key: String): Boolean {
            val p = ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            val now = System.currentTimeMillis()
            val o = try { JSONObject(p.getString("alerted", "{}")) } catch (_: Exception) { JSONObject() }
            val last = o.optLong(key, 0)
            if (now - last < 24 * 3600_000L) return false
            val keep = JSONObject()
            o.keys().asSequence().filter { now - o.optLong(it) < 24 * 3600_000L }.toList().takeLast(299).forEach { keep.put(it, o.optLong(it)) }
            keep.put(key, now)
            p.edit().putString("alerted", keep.toString()).apply()
            return true
        }

        /** 15.2: other parts (live scam guard) hand events to the app through the same queue. */
        @Synchronized
        fun queueEvent(ctx: Context, e: JSONObject) {
            val prefs = ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            val arr = JSONArray(prefs.getString(EVENTS, "[]"))
            if (arr.length() > 200) return
            arr.put(e)
            prefs.edit().putString(EVENTS, arr.toString()).apply()
        }

        fun notifPerHour(ctx: Context, pkg: String): Int =
            NotifCounter.count(ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getString("n_$pkg", null), System.currentTimeMillis())

        /** Returns pending events as list of maps and clears them. */
        @Synchronized
        fun takePending(ctx: Context): List<Map<String, String>> {
            val prefs = ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            val arr = JSONArray(prefs.getString(EVENTS, "[]"))
            prefs.edit().putString(EVENTS, "[]").apply()
            return (0 until arr.length()).map { i ->
                val o = arr.getJSONObject(i)
                o.keys().asSequence().associateWith { o.getString(it) }
            }
        }

        fun isEnabled(ctx: Context): Boolean {
            val flat = Settings.Secure.getString(ctx.contentResolver, "enabled_notification_listeners") ?: return false
            val me = ComponentName(ctx, AdNotificationListener::class.java)
            return flat.split(":").any { ComponentName.unflattenFromString(it) == me }
        }
    }
}
