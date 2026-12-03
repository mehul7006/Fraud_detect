package com.fraudshield.app

import android.content.Context

/**
 * 14.4: optional check of the TEXT of incoming messages (SMS and chat-app notifications) with the on-device scam-message
 * model (14.3, MessageClassifier). Off by default; the owner switches it on in Settings. Apps switched off in
 * "Which apps FraudShield watches" (the link-check list) are skipped too. The text never leaves the phone and is never
 * logged or stored - only "a scam message arrived in WhatsApp" is shown, once per message per day.
 */
object MessageTextCheck {
    private const val PREFS = "fraudshield_msgcheck"
    /** Sure enough to interrupt the owner. Device 2026-12-02 (OnePlus, model v2): 8 real messages (bank credit, OTP,
     *  delivery, bill, recharge, KYC done, family chat) scored 0.04-0.39; 8 scams 0.61-0.99. 0.90 missed 4 of the 8 (the
     *  owner's KYC scam scored 0.86) - 0.60 catches all 8 and stays well above every real one. A warning only, never a block. */
    const val THRESHOLD = 0.60
    const val MIN_CHARS = 25

    /** Chat apps whose notifications carry the message text (SMS apps come from FakeSenderRules / the default SMS app). */
    val CHAT_APPS = CallCutLogic.VOIP_APPS + setOf("org.telegram.messenger.web", "org.thunderdog.challegram", "com.facebook.orca",
        "com.instagram.android", "com.google.android.apps.dynamite", "com.snapchat.android", "jp.naver.line.android")

    fun isOn(ctx: Context) = ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getBoolean("on", false)
    fun setOn(ctx: Context, on: Boolean) = ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().putBoolean("on", on).apply()

    /** Pure (unit-tested): is this notification's text checked at all? */
    fun shouldCheck(pkg: String, isSmsApp: Boolean, enabled: Boolean, disabledApps: Set<String>, body: String, hiddenByAndroid: Boolean): Boolean =
        enabled && !hiddenByAndroid && pkg !in disabledApps && (isSmsApp || pkg in CHAT_APPS) && body.trim().length >= MIN_CHARS

    /** Pure: the scam category to warn about, or null (not sure enough / genuine). */
    fun verdict(scamProbability: Double, category: String): String? =
        if (scamProbability >= THRESHOLD && category != "GENUINE") category else null

    /** Pure: the kind of scam in plain words. */
    fun words(category: String, hi: Boolean): String = when (category) {
        "BANK_KYC_BLOCK" -> if (hi) "बैंक / KYC बंद होने" else "bank / KYC block"
        "LOTTERY_PRIZE" -> if (hi) "इनाम / लॉटरी" else "prize / lottery"
        "COURIER_PARCEL" -> if (hi) "कूरियर / पार्सल" else "courier / parcel"
        "ELECTRICITY_DISCONNECT" -> if (hi) "बिजली कटने" else "electricity cut"
        "JOB_TASK" -> if (hi) "नौकरी / टास्क" else "job / task"
        "LOAN_INSTANT" -> if (hi) "तुरंत लोन" else "instant loan"
        "DIGITAL_ARREST" -> if (hi) "\"डिजिटल अरेस्ट\"" else "\"digital arrest\""
        "OTP_REQUEST" -> if (hi) "OTP माँगने" else "OTP request"
        "UPI_REFUND" -> if (hi) "UPI रिफ़ंड" else "UPI refund"
        "INVESTMENT_TRADING" -> if (hi) "निवेश / ट्रेडिंग" else "investment / trading"
        else -> if (hi) "ठगी" else "scam"
    }

    /** Pure: alert title + text. [app] = the app's name, [percent] = model certainty. */
    fun alert(app: String, category: String, percent: Int, hi: Boolean): Pair<String, String> =
        if (hi) "$app में ठगी वाला मैसेज?" to "यह मैसेज ${words(category, true)} वाली ठगी जैसा है ($percent% पक्का)। इसका जवाब न दें, लिंक न खोलें, पैसे या कोई कोड न दें। जाँच आपके फ़ोन पर ही हुई - मैसेज कहीं नहीं भेजा गया।"
        else "Scam message in $app?" to "This message looks like a ${words(category, false)} scam ($percent% sure). Do not reply, open its link, pay or share any code. Checked on your phone only - the message was not sent anywhere."
}
