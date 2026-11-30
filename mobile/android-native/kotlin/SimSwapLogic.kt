package com.fraudshield.app

/**
 * 20.1 SIM-swap alert - pure rules (JVM-tested). A fraudster gets a duplicate SIM of YOUR number to receive your OTPs.
 * Signs the phone can see:
 *  - SIM_CHANGED (CRITICAL): a SIM this phone knew disappeared AND an unknown one appeared. One id per subscription
 *    (dual-SIM safe): switching SIM 2 off, or SIM 2 registering late after a restart, is NOT a change.
 *  - SIM_REINSERTED: the SIM was out and the same SIM is back ("if this was not you..."): someone may have used it.
 *  - NO_SERVICE_LONG: SIM in, flight mode off, Wi-Fi works, but no mobile network for [NO_SERVICE_MS] - what the victim
 *    sees when the number has been moved to another SIM. Without Wi-Fi it is not judged (basement, metro, no coverage).
 * The first run only remembers. Each event is reported once (no-service again only after it was normal in between).
 */
object SimSwapLogic {
    const val NO_SERVICE_MS = 30L * 60_000

    enum class Event { SIM_CHANGED, SIM_REINSERTED, NO_SERVICE_LONG }

    /** What the phone sees now. [sims] = one id per active subscription, null = cannot be read (no permission).
     *  [inService] = the voice SIM has mobile network (null = unknown). */
    data class Now(val present: Boolean, val sims: Set<String>?, val inService: Boolean?, val airplane: Boolean,
                   val wifi: Boolean, val at: Long)

    data class Memory(val sims: Set<String> = emptySet(), val absentSeen: Boolean = false,
                      val noServiceSince: Long = 0, val noServiceReported: Boolean = false)

    data class Result(val events: Set<Event>, val memory: Memory)

    fun decide(m: Memory, n: Now): Result {
        val events = mutableSetOf<Event>()
        var sims = m.sims
        var absent = m.absentSeen
        if (!n.present) {
            // flight mode switches the SIM off on many phones: that is not "taken out" (device 2026-11-29)
            if (m.sims.isNotEmpty() && !n.airplane) absent = true // remembered until the SIM is back (also from the SIM-state receiver)
        } else if (n.sims != null && n.sims.isNotEmpty()) {
            if (m.sims.isEmpty()) sims = n.sims // first run: remember only
            else {
                val gone = m.sims - n.sims
                val new = n.sims - m.sims
                when {
                    gone.isNotEmpty() && new.isNotEmpty() -> { events += Event.SIM_CHANGED; sims = n.sims }
                    else -> {
                        if (absent) events += Event.SIM_REINSERTED // same SIM(s) back after being out
                        sims = m.sims + n.sims // a late / re-enabled second SIM is added, a switched-off one kept
                    }
                }
            }
            absent = false
        }
        // no mobile network while the SIM is in, flight mode is off and Wi-Fi works
        val outage = n.present && n.inService == false && !n.airplane && n.wifi
        var since = m.noServiceSince
        var reported = m.noServiceReported
        if (outage) {
            if (since == 0L) since = n.at
            if (!reported && n.at - since >= NO_SERVICE_MS) { events += Event.NO_SERVICE_LONG; reported = true }
        } else if (n.inService == true || n.airplane || !n.present || !n.wifi) {
            since = 0
            if (n.inService == true) reported = false // normal again: may alert again later
        }
        return Result(events, Memory(sims, absent, since, reported))
    }
}
