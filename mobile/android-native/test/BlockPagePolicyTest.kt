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
}
