package com.fraudshield.app

import com.fraudshield.app.SimSwapLogic.Event
import com.fraudshield.app.SimSwapLogic.Memory
import com.fraudshield.app.SimSwapLogic.Now
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class SimSwapLogicTest {
    private val min = 60_000L
    private val t0 = 1_795_000_000_000L // a real clock time (0 means "no outage yet" in the logic)
    private fun now(sims: Set<String>?, at: Long = t0, present: Boolean = true, inService: Boolean? = true,
                    airplane: Boolean = false, wifi: Boolean = true) = Now(present, sims, inService, airplane, wifi, at)

    @Test fun first_run_only_remembers() {
        val r = SimSwapLogic.decide(Memory(), now(setOf("A")))
        assertTrue(r.events.isEmpty())
        assertEquals(setOf("A"), r.memory.sims)
    }

    @Test fun a_different_sim_is_critical_once() {
        val r = SimSwapLogic.decide(Memory(setOf("A")), now(setOf("B")))
        assertEquals(setOf(Event.SIM_CHANGED), r.events)
        assertTrue(SimSwapLogic.decide(r.memory, now(setOf("B"), t0 + 15 * min)).events.isEmpty())
    }

    @Test fun same_sim_out_and_back_in_is_reported_as_reinserted() {
        val out = SimSwapLogic.decide(Memory(setOf("A")), now(null, present = false, inService = null))
        assertTrue(out.events.isEmpty())
        assertTrue(out.memory.absentSeen)
        val back = SimSwapLogic.decide(out.memory, now(setOf("A"), t0 + 15 * min))
        assertEquals(setOf(Event.SIM_REINSERTED), back.events)
        assertTrue(SimSwapLogic.decide(back.memory, now(setOf("A"), t0 + 30 * min)).events.isEmpty(), "once")
    }

    /** Device 2026-11-29 (OnePlus): flight mode turns the SIM off - back on is not "taken out and put back". */
    @Test fun flight_mode_on_and_off_is_not_a_reinsert() {
        var m = SimSwapLogic.decide(SimSwapLogic.Memory(), now(setOf("a"))).memory
        m = SimSwapLogic.decide(m, now(null, present = false, airplane = true)).memory
        val back = SimSwapLogic.decide(m, now(setOf("a")))
        assertTrue(back.events.toString(), back.events.isEmpty())
    }

    @Test fun dual_sim_second_sim_off_or_late_is_not_a_swap() {
        val both = Memory(setOf("A", "B"))
        assertTrue("SIM 2 switched off", SimSwapLogic.decide(both, now(setOf("A"))).events.isEmpty())
        val late = SimSwapLogic.decide(Memory(setOf("A")), now(setOf("A", "B")))
        assertTrue("SIM 2 registered late", late.events.isEmpty())
        assertEquals(setOf("A", "B"), late.memory.sims)
        assertEquals("SIM 1 replaced while SIM 2 stays", setOf(Event.SIM_CHANGED), SimSwapLogic.decide(both, now(setOf("B", "C"))).events)
        assertTrue("unreadable list", SimSwapLogic.decide(both, now(null)).events.isEmpty())
    }

    @Test fun long_no_service_with_wifi_alerts_once() {
        var m = Memory(setOf("A"))
        m = SimSwapLogic.decide(m, now(setOf("A"), t0, inService = false)).memory
        assertTrue(SimSwapLogic.decide(m, now(setOf("A"), t0 + 20 * min, inService = false)).events.isEmpty())
        val r = SimSwapLogic.decide(m, now(setOf("A"), t0 + 31 * min, inService = false))
        assertEquals(setOf(Event.NO_SERVICE_LONG), r.events)
        assertTrue(SimSwapLogic.decide(r.memory, now(setOf("A"), t0 + 60 * min, inService = false)).events.isEmpty(), "not every 15 min")
        val ok = SimSwapLogic.decide(r.memory, now(setOf("A"), t0 + 70 * min)).memory
        val again = SimSwapLogic.decide(SimSwapLogic.decide(ok, now(setOf("A"), t0 + 80 * min, inService = false)).memory,
            now(setOf("A"), t0 + 111 * min, inService = false))
        assertEquals(setOf(Event.NO_SERVICE_LONG), again.events)
    }

    @Test fun no_wifi_flight_mode_or_unknown_service_never_alert() {
        var m = Memory(setOf("A"))
        m = SimSwapLogic.decide(m, now(setOf("A"), t0, inService = false, wifi = false)).memory
        assertTrue("metro / basement", SimSwapLogic.decide(m, now(setOf("A"), t0 + 120 * min, inService = false, wifi = false)).events.isEmpty())
        m = SimSwapLogic.decide(Memory(setOf("A")), now(setOf("A"), t0, inService = false, airplane = true)).memory
        assertTrue(SimSwapLogic.decide(m, now(setOf("A"), t0 + 120 * min, inService = false, airplane = true)).events.isEmpty())
        assertTrue(SimSwapLogic.decide(Memory(setOf("A")), now(setOf("A"), t0 + 120 * min, inService = null)).events.isEmpty())
    }

    private fun assertTrue(c: Boolean, msg: String) = org.junit.Assert.assertTrue(msg, c)
    private fun assertTrue(msg: String, c: Boolean) = org.junit.Assert.assertTrue(msg, c)
    private fun assertEquals(msg: String, e: Any, a: Any) = org.junit.Assert.assertEquals(msg, e, a)
}
