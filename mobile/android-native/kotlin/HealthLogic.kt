package com.fraudshield.app

/**
 * Self-check rules (JVM-tested): protection must keep working while nothing suspicious is happening, because an attack
 * can start any time. [HealthWatch] measures, this decides. The user is told ONCE when something breaks (not every
 * 15 minutes), and again if it breaks again after being fixed.
 */
object HealthLogic {
    enum class Check { VPN, NOTIFICATION_ACCESS, SESSION, SERVER, BLOCK_LIST }

    data class State(
        val vpnWanted: Boolean, val vpnRunning: Boolean, val listenerOn: Boolean, val signedIn: Boolean,
        val lastServerOkAt: Long, val listSyncedAt: Long, val now: Long,
        /** Signed in at least once on this phone. A brand-new install (emulator test 2026-12-05) said "FraudShield is
         *  signed out - sign in AGAIN" before the user had ever signed in: only a lost session is "signed out". */
        val everSignedIn: Boolean = true,
    )

    /** The SESSION notification. [otherPhone]: the server ended it because the account signed in on another phone
     *  (one phone at a time) - said plainly, so it does not look like a fault. */
    fun sessionMessage(otherPhone: Boolean): Pair<String, String> = if (otherPhone)
        "FraudShield was signed in on another phone" to "Your account protects one phone at a time, so background checks stopped on this phone. Tap to sign in here again."
    else "FraudShield is signed out" to "Background checks need you to sign in again. Tap to open FraudShield."

    const val SERVER_STALE_MS = 12L * 3600_000
    const val LIST_STALE_MS = 48L * 3600_000

    fun broken(s: State): Set<Check> {
        val b = mutableSetOf<Check>()
        if (s.vpnWanted && !s.vpnRunning) b += Check.VPN
        if (!s.listenerOn) b += Check.NOTIFICATION_ACCESS
        if (!s.signedIn) { if (s.everSignedIn) b += Check.SESSION }
        // only judged once there was a first success (a brand-new install is not "broken")
        else if (s.lastServerOkAt > 0 && s.now - s.lastServerOkAt > SERVER_STALE_MS) b += Check.SERVER
        if (s.vpnWanted && s.listSyncedAt > 0 && s.now - s.listSyncedAt > LIST_STALE_MS) b += Check.BLOCK_LIST
        return b
    }

    /** What to alert about now: broken now, and not already reported. */
    fun newlyBroken(alreadyReported: Set<Check>, now: Set<Check>): Set<Check> = now - alreadyReported

    /** Network answer to *#21#: true = some service is forwarded, false = all lines say not forwarded, null = unreadable.
     *  Per line, like the app's CarrierClassifier: ONE forwarded line means forwarding is on. */
    fun forwardingOn(reply: String?): Boolean? {
        if (reply.isNullOrBlank() || reply.startsWith("ERROR") || reply == "TIMEOUT") return null
        var sawOff = false
        for (line in reply.lines().map { it.trim() }.filter { it.contains(':') }) {
            val v = line.substringAfter(':').trim().lowercase()
            when {
                v.contains("not forwarded") || v.contains("not active") || v.contains("inactive") || v.contains("अग्रेषित नहीं") -> sawOff = true
                Regex("""\+?\d[\d\s-]{8,}""").containsMatchIn(v) || v.contains("forwarded to") -> return true
            }
        }
        return if (sawOff) false else null
    }
}
