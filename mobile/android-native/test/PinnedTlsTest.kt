package com.fraudshield.app

import org.junit.Assert.*
import org.junit.Test

/** 8.9: native pinning only in release builds over https, switchable, and fail-safe after the date. */
class PinnedTlsTest {
    private val now = 1796300000000L // 2026-12-03

    @Test fun releaseHttpsBeforeTheDate_isPinned() = assertTrue(PinnedTls.shouldPin(debug = false, enabled = true, https = true, now = now))
    @Test fun debugBuilds_areNotPinned() = assertFalse(PinnedTls.shouldPin(debug = true, enabled = true, https = true, now = now))
    @Test fun switchedOff_isNotPinned() = assertFalse(PinnedTls.shouldPin(debug = false, enabled = false, https = true, now = now))
    @Test fun afterTheFailSafeDate_normalTrustAgain() = assertFalse(PinnedTls.shouldPin(debug = false, enabled = true, https = true, now = PinnedTls.UNTIL))
    @Test fun sameDateAsTheDartSide() = assertEquals(1843430400000L, PinnedTls.UNTIL) // 2028-06-01 UTC = kPinUntil
}
