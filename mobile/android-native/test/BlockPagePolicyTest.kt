package com.fraudshield.app

import org.junit.Assert.*
import org.junit.Test

/** Owner request 2026-12-02: the "blocked by FraudShield" page every time a fake site is opened on screen. */
class BlockPagePolicyTest {
    private val t0 = 1_000_000_000L

    @Test fun openedOnScreen_pageEveryTime_retriesOfOneOpenMerged() {
        assertTrue("first open", BlockPagePolicy.showPage(t0, 0, appOnScreen = true))
        assertFalse("browser retry 2 s later = same open", BlockPagePolicy.showPage(t0 + 2_000, t0, appOnScreen = true))
        assertTrue("opened again 10 s later", BlockPagePolicy.showPage(t0 + 10_000, t0, appOnScreen = true))
        assertTrue("opened again a minute later", BlockPagePolicy.showPage(t0 + 60_000, t0, appOnScreen = true))
    }

    @Test fun backgroundLookups_atMostOncePerMinute_neverHalfAnHour() {
        assertTrue(BlockPagePolicy.showPage(t0, 0, appOnScreen = false))
        assertFalse(BlockPagePolicy.showPage(t0 + 20_000, t0, appOnScreen = false))
        assertTrue(BlockPagePolicy.showPage(t0 + 60_000, t0, appOnScreen = false))
    }

    /** Device test 2026-12-05: a merely suspicious site was announced as "on the list of fake / scam sites". */
    @Test fun notificationText_suspiciousIsNotCalledFake_andSaysWhereTheChoiceIs() {
        val (t, b) = BlockPagePolicy.note("odd.top", null, null, suspicious = true, app = "Chrome", canOpenAnyway = false, hi = false)
        assertEquals("Blocked suspicious site", t)
        assertFalse(b.contains("list of fake"))
        assertTrue(b.contains("Link protection"))
        val (_, on) = BlockPagePolicy.note("odd.top", null, null, suspicious = true, app = null, canOpenAnyway = true, hi = false)
        assertTrue(on.contains("Open anyway"))
        val (ft, fb) = BlockPagePolicy.note("sbi-kyc.top", "SBI", "https://sbi.co.in", suspicious = false, app = null, canOpenAnyway = true, hi = false)
        assertEquals("Blocked fake SBI site", ft)
        assertFalse("never an 'open anyway' hint for a fake site", fb.contains("Open anyway"))
        assertTrue(BlockPagePolicy.note("x.top", null, null, suspicious = false, app = null, canOpenAnyway = true, hi = false).second.contains("list of fake"))
        assertEquals("संदिग्ध साइट रोकी गई", BlockPagePolicy.note("odd.top", null, null, true, null, false, hi = true).first)
    }
}
