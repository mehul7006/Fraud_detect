package com.fraudshield.app

import com.fraudshield.app.HealthLogic.Check
import com.fraudshield.app.HealthLogic.State
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

class HealthLogicTest {
    private val h = 3600_000L
    private val now = 1_000L * h
    private fun ok() = State(vpnWanted = true, vpnRunning = true, listenerOn = true, signedIn = true,
        lastServerOkAt = now - h, listSyncedAt = now - 10 * h, now = now)

    @Test fun all_working_is_quiet() = assertEquals(emptySet<Check>(), HealthLogic.broken(ok()))

    @Test fun each_failure_is_named() {
        assertEquals(setOf(Check.VPN), HealthLogic.broken(ok().copy(vpnRunning = false)))
        assertEquals(setOf(Check.NOTIFICATION_ACCESS), HealthLogic.broken(ok().copy(listenerOn = false)))
        assertEquals(setOf(Check.SESSION), HealthLogic.broken(ok().copy(signedIn = false)))
        // brand-new install, never signed in: not "signed out" (the app's own login screen asks)
        assertEquals(emptySet<Check>(), HealthLogic.broken(ok().copy(signedIn = false, everSignedIn = false)))
        assertEquals(setOf(Check.SERVER), HealthLogic.broken(ok().copy(lastServerOkAt = now - 13 * h)))
        assertEquals(setOf(Check.BLOCK_LIST), HealthLogic.broken(ok().copy(listSyncedAt = now - 49 * h)))
    }

    @Test fun user_choice_and_fresh_install_are_not_failures() {
        assertEquals(emptySet<Check>(), HealthLogic.broken(ok().copy(vpnWanted = false, vpnRunning = false, listSyncedAt = 1)),
            ) // the user switched web protection off on purpose: not "broken", and its list age does not matter
        assertEquals(emptySet<Check>(), HealthLogic.broken(ok().copy(lastServerOkAt = 0, listSyncedAt = 0)))
    }

    @Test fun alert_once_then_again_only_after_a_fix() {
        val first = HealthLogic.newlyBroken(emptySet(), setOf(Check.VPN))
        assertEquals(setOf(Check.VPN), first)
        assertEquals(emptySet<Check>(), HealthLogic.newlyBroken(setOf(Check.VPN), setOf(Check.VPN)), "no repeat every 15 min")
        // fixed (reported set becomes empty), then broken again -> alert again
        assertEquals(setOf(Check.VPN), HealthLogic.newlyBroken(emptySet(), setOf(Check.VPN)))
    }

    @Test fun forwarding_reply_is_judged_per_line() {
        val off = "Call forwarding\nVoice: Not forwarded\nData: Not forwarded\nSMS: Not forwarded"
        assertEquals(false, HealthLogic.forwardingOn(off))
        assertEquals(true, HealthLogic.forwardingOn("Call forwarding\nVoice: +91 98765 43210\nData: Not forwarded"))
        assertEquals(true, HealthLogic.forwardingOn("Call forwarding\nSMS: +919876543210\nVoice: Not forwarded"))
        assertEquals(false, HealthLogic.forwardingOn("कॉल अग्रेषण\nVoice: अग्रेषित नहीं किया गया"))
        assertNull(HealthLogic.forwardingOn("ERROR:-1"))
        assertNull(HealthLogic.forwardingOn("Call forwarding"))
    }

    private fun assertEquals(e: Any, a: Any, msg: String) = org.junit.Assert.assertEquals(msg, e, a)

    /** One phone at a time: the background notice says WHY it stopped. */
    @Test fun sessionMessage_namesTheOtherPhone() {
        assertEquals("FraudShield was signed in on another phone", HealthLogic.sessionMessage(true).first)
        assertEquals("FraudShield is signed out", HealthLogic.sessionMessage(false).first)
    }
}
