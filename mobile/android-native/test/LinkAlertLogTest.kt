package com.fraudshield.app

import org.junit.Assert.*
import org.junit.Test

/** Device 2026-12-03: a Telegram deal channel re-posted the same ajiio.in links and FraudShield alerted again and
 *  again (the memory was 5 minutes, RAM only). A link is now handled once a day, and the alert names app + time. */
class LinkAlertLogTest {
    private val t0 = 1_796_322_118_586L

    @Test fun sameLinkOncePerDay() {
        assertTrue(LinkAlertLog.due(null, t0))
        assertFalse("10 minutes later: quiet", LinkAlertLog.due(t0, t0 + 600_000))
        assertFalse("23 hours later: quiet", LinkAlertLog.due(t0, t0 + 23 * 3_600_000L))
        assertTrue("next day: checked again", LinkAlertLog.due(t0, t0 + LinkAlertLog.DAY_MS))
        assertTrue("clock moved back: check", LinkAlertLog.due(t0, t0 - 1000))
    }

    @Test fun pruneKeepsOnlyTodayAndTheNewest() {
        val m = mapOf("old" to t0 - LinkAlertLog.DAY_MS - 1, "a" to t0 - 10, "b" to t0 - 5, "c" to t0)
        assertEquals(setOf("a", "b", "c"), LinkAlertLog.prune(m, t0).keys)
        assertEquals(setOf("b", "c"), LinkAlertLog.prune(m, t0, cap = 2).keys)
    }

    @Test fun alertNamesTheAppTheTimeAndTheSiteCount() {
        val (title, text) = BackgroundPolicy.alertFor("SUSPICIOUS", "https://ajiio.in/Oy1jutY", listOf("Looks like ajio.com"),
            "Telegram", "23:51", "ajiio.in", 3)!!
        assertEquals("Suspicious link in Telegram", title)
        assertTrue(text, text.contains("Seen in Telegram at 23:51 · 3 links from ajiio.in today"))
        assertTrue(text.startsWith("https://ajiio.in/Oy1jutY"))
        val (d, dt) = BackgroundPolicy.alertFor("MALICIOUS", "https://x.top", emptyList(), "WhatsApp", "10:02")!!
        assertEquals("Dangerous link in WhatsApp!", d)
        assertTrue(dt.endsWith("Do not open it.") && !dt.contains("links from"))
        assertTrue(BackgroundPolicy.alertFor("SUSPICIOUS", "https://a", emptyList(), "Telegram", "9:00", hi = true)!!.first.contains("Telegram"))
        assertNull(BackgroundPolicy.alertFor("SAFE", "https://a", emptyList(), "Telegram", "9:00"))
    }
}
