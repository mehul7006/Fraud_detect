package com.fraudshield.app

/**
 * 21.2 Call Shield auto-cut - pure rules (JVM-tested). Decides what to do with a call when something scam-like happens.
 * No non-system app can hear call audio on Android 10+, so the signals are the ones the phone CAN see: an OTP arriving
 * mid-call, a remote-control app opened mid-call, a banking app opened mid-call, an unknown video call on a chat app,
 * "police / CBI / digital arrest" words in a CALL notification.
 * PRIME RULE: a saved contact is NEVER cut or declined (at most warned). Also treated like a contact (never cut):
 * two calls at once (call waiting - which one is which cannot be told apart), emergency / helpline / short numbers.
 */
object CallCutLogic {
    enum class Event { OTP_ARRIVED, REMOTE_APP_FOREGROUND, BANKING_APP_FOREGROUND, GALLERY_FOREGROUND, VIDEO_CALL_UNKNOWN, VOIP_INCOMING_UNKNOWN, DIGITAL_ARREST_WORDS }
    enum class Action { END_CALL, DECLINE, WARN, NONE }
    enum class Reason { OTP, REMOTE_APP, BANKING_APP, MEDIA_ACCESS, UNKNOWN_VIDEO_CALL, UNKNOWN_VOIP_CALL, DIGITAL_ARREST, DIGITAL_ARREST_MESSAGE, USER_TAPPED }

    /** The user's switches (defaults = the owner-approved defaults). */
    data class Settings(
        val enabled: Boolean = true,
        val cutOnOtp: Boolean = true,
        val cutOnRemoteApp: Boolean = true,
        val declineUnknownVideo: Boolean = true,
        val declineAllUnknownVoip: Boolean = true, // owner 2026-11-26: unknown chat-app VOICE calls declined like video
        // owner 2026-11-29: a bank / UPI app opened during an unknown call (regular or chat-app) also CUTS it (was: warn
        // only); switch off for "warn only"
        val cutOnBankingApp: Boolean = true,
        // owner 2026-11-29: Gallery / Files opened during an unknown call cuts it too (Aadhaar / PAN / cheque photos)
        val cutOnMediaAccess: Boolean = true,
    )

    /** The call right now. [ringing] = not answered yet; [active] = in progress; [contact] = a saved contact (or cannot
     *  be judged); [multi] = more than one call at the same time (call waiting / conference). */
    data class Call(val ringing: Boolean, val active: Boolean, val contact: Boolean, val voip: Boolean, val multi: Boolean = false)

    data class Decision(val action: Action, val reason: Reason?)

    private val NONE = Decision(Action.NONE, null)

    fun decide(call: Call?, event: Event, s: Settings): Decision {
        if (!s.enabled) return NONE
        val inCall = call != null && (call.ringing || call.active)
        if (!inCall) return if (event == Event.DIGITAL_ARREST_WORDS) Decision(Action.WARN, Reason.DIGITAL_ARREST) else NONE
        call!!
        val stop = if (call.ringing && !call.active) Action.DECLINE else Action.END_CALL
        if (call.contact || call.multi) {
            // never cut a saved contact (or a call-waiting situation); a code or "police" words can still be a trick: warn
            return when (event) {
                Event.OTP_ARRIVED -> Decision(Action.WARN, Reason.OTP)
                Event.REMOTE_APP_FOREGROUND -> Decision(Action.WARN, Reason.REMOTE_APP)
                // owner 2026-11-29: a saved contact gets the same checks, as a WARNING only (never cut)
                Event.BANKING_APP_FOREGROUND -> if (!call.active) NONE else Decision(Action.WARN, Reason.BANKING_APP)
                Event.GALLERY_FOREGROUND -> if (!call.active) NONE else Decision(Action.WARN, Reason.MEDIA_ACCESS)
                Event.DIGITAL_ARREST_WORDS -> Decision(Action.WARN, Reason.DIGITAL_ARREST)
                else -> NONE
            }
        }
        return when (event) {
            Event.OTP_ARRIVED -> if (!call.active) NONE else Decision(if (s.cutOnOtp) Action.END_CALL else Action.WARN, Reason.OTP)
            Event.REMOTE_APP_FOREGROUND -> if (!call.active) NONE else Decision(if (s.cutOnRemoteApp) Action.END_CALL else Action.WARN, Reason.REMOTE_APP)
            Event.BANKING_APP_FOREGROUND -> if (!call.active) NONE else Decision(if (s.cutOnBankingApp) Action.END_CALL else Action.WARN, Reason.BANKING_APP)
            // photos / files opened during an unknown call (Aadhaar, PAN, cheque photos are what scammers ask for): cut
            Event.GALLERY_FOREGROUND -> if (!call.active) NONE else Decision(if (s.cutOnMediaAccess) Action.END_CALL else Action.WARN, Reason.MEDIA_ACCESS)
            Event.VIDEO_CALL_UNKNOWN -> Decision(if (s.declineUnknownVideo) stop else Action.WARN, Reason.UNKNOWN_VIDEO_CALL)
            Event.VOIP_INCOMING_UNKNOWN -> if (s.declineAllUnknownVoip && call.voip) Decision(stop, Reason.UNKNOWN_VOIP_CALL) else NONE
            Event.DIGITAL_ARREST_WORDS -> Decision(stop, Reason.DIGITAL_ARREST)
        }
    }

    /** 20.3: digital-arrest words in a chat / SMS MESSAGE (not a call notification): a warning at most - never a cut -
     *  and only when the sender is a phone number (not a saved name or a group: news forwards in family groups). */
    fun messageAction(senderTitle: String?, text: String): Action =
        if (looksLikeNumber(senderTitle) && isDigitalArrest(text)) Action.WARN else Action.NONE

    /** Emergency, police, women / child helplines, cyber-crime 1930 and other short codes: never cut, never blocked. */
    private val PROTECTED = setOf("100", "101", "102", "108", "112", "1091", "1098", "1930", "181", "14567", "1800")
    fun isProtectedNumber(number: String?): Boolean {
        val d = number?.filter { it.isDigit() } ?: return false
        return d.length < 6 || d in PROTECTED || PROTECTED.any { d == "91$it" || d == "0$it" }
    }

    // ---- notification helpers (VoIP call notifications from chat apps) ----

    /** Chat apps whose incoming / ongoing call notifications are handled. Meet / Zoom only for "decline unknown video". */
    val VOIP_APPS = setOf("com.whatsapp", "com.whatsapp.w4b", "org.telegram.messenger", "org.thoughtcrime.securesms",
        "com.skype.raider", "com.imo.android.imoim", "com.botim.app")
    /** Gallery / photos / file managers of the common makers + Android's file picker (sharing a photo opens it). */
    val GALLERY_APPS = setOf("com.miui.gallery", "com.google.android.apps.photos", "com.coloros.gallery3d", "com.oplus.gallery",
        "com.sec.android.gallery3d", "com.vivo.gallery", "com.android.gallery3d", "com.oneplus.gallery", "com.realme.gallery",
        "com.mi.android.globalFileexplorer", "com.android.fileexplorer", "com.google.android.apps.nbu.files", "com.coloros.filemanager",
        "com.oplus.filemanager", "com.oneplus.filemanager", "com.sec.android.app.myfiles", "com.vivo.filemanager",
        "com.android.documentsui", "com.google.android.documentsui")

    /** Built-in camera apps (owner 2026-11-29: camera during an unknown call = cut, like Gallery). The phone's own camera
     *  is also found at run time (ScamSignalCollector.cameraApps) - every maker names it differently. */
    val CAMERA_APPS = setOf("com.android.camera", "com.android.camera2", "com.oplus.camera", "com.coloros.camera",
        "com.oneplus.camera", "com.sec.android.app.camera", "com.google.android.GoogleCamera", "com.vivo.camera",
        "com.huawei.camera", "com.motorola.camera3", "com.mediatek.camera", "org.codeaurora.snapcam", "com.realme.camera")

    val VIDEO_ONLY_APPS = setOf("com.google.android.apps.tachyon", "com.google.android.apps.meetings", "us.zoom.videomeetings")

    private val NUMBER = Regex("""^\+?[\d\s()\-]{8,20}$""")
    private val VIDEO = Regex("(?i)video\\s*call|वीडियो\\s*कॉल|video calling")
    private val DECLINE = Regex("(?i)^(decline|reject|hang ?up|end( call)?|dismiss call|अस्वीकार|अस्वीकार करें|काटें|कॉल काटें|कॉल समाप्त|कॉल समाप्त करें|रद्द करें)$")
    // WhatsApp labels the pick-up button of a video call "Video" (device finding 2026-11-26: [Decline, Video])
    private val ANSWER = Regex("(?i)^(answer|accept|video|voice|join|उत्तर दें|जवाब दें|स्वीकार|स्वीकार करें|वीडियो|वॉइस)$")

    /** Android's own CallStyle call type (Notification.EXTRA_CALL_TYPE): 1 incoming, 2 ongoing, 3 screening. */
    fun isRingingCallType(callType: Int) = callType == 1 || callType == 3

    /** Digits shown instead of a name (the chat app did not match a contact). Still looked up in the phone's contacts. */
    /** Chat apps that show a name only when the caller is saved in the PHONE's contacts (unsaved -> the number).
     *  Telegram, Signal, imo, Botim show the caller's own profile name for strangers - a scammer picks it ("SBI Care"). */
    val NAME_MEANS_SAVED = setOf("com.whatsapp", "com.whatsapp.w4b")

    /** Pure: is the chat-app caller saved? [numberSaved] = the number is in the contacts, [nameSaved] = a contact has
     *  exactly this name. Device 2026-11-30: an unknown Telegram caller was treated as saved because a name was shown. */
    fun chatCallerSaved(pkg: String, title: String?, numberSaved: Boolean, nameSaved: Boolean): Boolean = when {
        title.isNullOrBlank() -> true // nothing to judge by: never cut on a guess
        looksLikeNumber(title) -> numberSaved
        pkg in NAME_MEANS_SAVED -> true
        else -> nameSaved
    }

    fun looksLikeNumber(title: String?): Boolean {
        val t = title?.trim() ?: return false
        return NUMBER.matches(t) && t.count { it.isDigit() } >= 8
    }

    fun isVideo(text: String): Boolean = VIDEO.containsMatchIn(text)
    /** Pure: a chat app's running call without Android's call marker. Device 2026-11-30 (POCO): Telegram marks only the
     *  RINGING notification as a call; once answered it is a plain ongoing notification with "End call" - the call
     *  was lost and an OTP during it was not acted on. */
    fun isOngoingChatCall(pkg: String, ongoing: Boolean, actions: List<String?>): Boolean =
        pkg in VOIP_APPS && ongoing && actions.any { isDeclineAction(it) }

    fun isDeclineAction(title: String?) = title != null && DECLINE.matches(title.trim())
    fun isAnswerAction(title: String?) = title != null && ANSWER.matches(title.trim())

    /** "Digital arrest" words (English, Hindi, Hinglish): a stand-alone scam phrase, or an authority AND a legal threat. */
    private val PHRASE = Regex("(?i)digital\\s*arrest|डिजिटल\\s*(अरेस्ट|गिरफ्तारी)|parcel (in|on|under) your name|" +
        "aapke naam (par|pe) .{0,25}(parcel|courier|case|fir|warrant|drugs|sim)|aadhaa?r (card )?(is )?misuse|aadhaa?r misuse|" +
        "video call (pe|par) (hi )?rahiye|stay on (the )?video call|do not (disconnect|cut) the (video )?call|" +
        "money laundering (case|mein|me|में)|fir (is )?(registered|lodged|filed) against you|aapke khilaf fir|" +
        "court (summons|warrant|order|notice)|arrest warrant|गिरफ्तारी (का )?वारंट|आपके (नाम|खिलाफ़?) .{0,20}(केस|एफआईआर|वारंट)")
    private val AUTHORITY = Regex("(?i)\\b(police|cbi|crime branch|cyber cell|cyber crime|enforcement directorate|ed officer|ed department|" +
        "customs|narcotics|ncb|trai|rbi officer|income tax officer)\\b|पुलिस|सीबीआई|ईडी|कस्टम|नारकोटिक्स|साइबर सेल|साइबर क्राइम|क्राइम ब्रांच")
    private val THREAT = Regex("(?i)\\b(arrest(ed)?|warrant|money laundering|drugs? (found|parcel)|illegal parcel|jail|" +
        "gira?ftaa?r(i)?|girftaa?r)\\b|गिरफ्तार|गिरफ़्तार|वारंट|मनी लॉन्ड्रिंग|जेल|केस दर्ज")

    fun isDigitalArrest(text: String): Boolean = PHRASE.containsMatchIn(text) || (AUTHORITY.containsMatchIn(text) && THREAT.containsMatchIn(text))

    /** For the alert text: "+9198•••••10" - never the full number. */
    fun mask(number: String?): String {
        val d = number?.filter { it.isDigit() || it == '+' } ?: return "an unknown caller"
        if (d.count { it.isDigit() } < 6) return "an unknown caller"
        return d.take(5) + "•••••" + d.takeLast(2)
    }
}
