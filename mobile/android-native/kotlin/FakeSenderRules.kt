package com.fraudshield.app

/**
 * 20.4 Fake bank SMS sender - pure rules (JVM-tested). In India every genuine bank / UPI / OTP SMS is sent through a
 * TRAI-registered sender header ("VM-SBIINB", "AX-HDFCBK", "JD-ICICIT-S"). A message that CLAIMS to be from a bank,
 * UPI app, KYC desk or carries an OTP but comes from an ordinary mobile number is spoofing - the classic KYC scam.
 */
object FakeSenderRules {
    /** "+91 98765 43210", "919876543210", "09876543210", "9876543210" - an Indian mobile number (starts 6-9). */
    fun isPlainMobile(sender: String?): Boolean {
        val d = sender?.filter { it.isDigit() || it == '+' } ?: return false
        if (sender.any { it.isLetter() }) return false
        val digits = d.removePrefix("+")
        val local = when {
            digits.length == 12 && digits.startsWith("91") -> digits.substring(2)
            digits.length == 11 && digits.startsWith("0") -> digits.substring(1)
            else -> digits
        }
        return local.length == 10 && local[0] in '6'..'9'
    }

    private val HEADER = Regex("""^[A-Z]{2}-[A-Z0-9]{6}(-[STPG])?$""", RegexOption.IGNORE_CASE)

    /** Registered header: 2 letters, dash, 6 letters/digits, optional "-S/-T/-P/-G" suffix. */
    fun isRegisteredHeader(sender: String?): Boolean = sender != null && HEADER.matches(sender.trim())

    // English: bank / UPI / KYC names and phrases (whole words; "a/c" only with the slash; no "bob" - a name).
    // Hindi: phrases, not single words (खाता = also "eats", आधार = "basis", पैन inside पैनल).
    private val BANK = Regex("(?i)\\b(sbi|state bank|yono|hdfc|icici|axis bank|kotak|pnb|punjab national|bank of baroda|canara|" +
        "union bank|idfc|yes bank|indusind|bank of india|indian bank|federal bank|rbl|au bank|paytm|phonepe|google pay|gpay|bhim|" +
        "npci|upi|net ?banking|debit card|credit card|kyc|e-?kyc|pan card|pan|aadhaa?r|otp|one time password|" +
        "account (has been |is |will be )?(blocked|suspended|closed|frozen))\\b|\\ba/c\\b" +
        "|बैंक खाता|बैंक|केवाईसी|ओटीपी|आधार (नंबर|कार्ड)|पैन कार्ड|खाता (बंद|ब्लॉक)")

    /** The text claims to come from a bank / UPI / KYC desk or carries a one-time code. */
    fun claimsBank(text: String): Boolean = BANK.containsMatchIn(text)

    /** Flag: plain mobile sender + bank/UPI/KYC/OTP claim. A registered header never is. */
    fun isFake(sender: String?, text: String): Boolean = !isRegisteredHeader(sender) && isPlainMobile(sender) && claimsBank(text)

    /** SMS apps whose notifications carry the sender in the title. The phone's default SMS app is added at run time. */
    val SMS_APPS = setOf("com.google.android.apps.messaging", "com.android.mms", "com.android.messaging",
        "com.samsung.android.messaging", "com.miui.mms", "com.oneplus.mms", "com.coloros.mms", "com.vivo.message", "com.truecaller")
}
