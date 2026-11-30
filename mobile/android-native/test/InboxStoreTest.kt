package com.fraudshield.app

import com.fraudshield.app.InboxStore.Item
import org.junit.Assert.*
import org.junit.Test

/** Owner request 2026-11-29: the last 36 hours of FraudShield notifications in one list. */
class InboxStoreTest {
    private val h = 3600_000L

    @Test fun newest_first_and_36_hours_kept() {
        var l = emptyList<Item>()
        l = InboxStore.added(l, Item("a", "Risky app", "x", 0), 0)
        l = InboxStore.added(l, Item("b", "Call ended", "y", 10 * h), 10 * h)
        assertEquals(listOf("b", "a"), l.map { it.key })
        l = InboxStore.added(l, Item("c", "Guardian", "z", 37 * h), 37 * h) // "a" is now 37 h old
        assertEquals(listOf("c", "b"), l.map { it.key })
    }

    @Test fun the_same_notification_shown_again_is_one_entry_but_new_words_are_new() {
        var l = InboxStore.added(emptyList(), Item("k", "Blocked fake site", "one", 0), 0)
        l = InboxStore.added(l, Item("k", "Blocked fake site", "one", 5), 5)
        assertEquals(1, l.size)
        l = InboxStore.added(l, Item("k", "Blocked fake site", "two", 9), 9)
        assertEquals(2, l.size)
    }

    @Test fun at_most_200_kept() {
        var l = emptyList<Item>()
        for (i in 0 until 250) l = InboxStore.added(l, Item("k$i", "t", "$i", i.toLong()), i.toLong())
        assertEquals(200, l.size)
        assertEquals("k249", l.first().key)
    }

    /** Device 2026-11-30: the alert's own tag first, else its channel (call log, weekly, clean-up), else words in the app. */
    @Test fun kind_comes_from_the_tag_then_the_channel() {
        org.junit.Assert.assertEquals("adSpam", InboxStore.kindOf("adSpam", "fraudshield_critical"))
        org.junit.Assert.assertEquals("callScreened", InboxStore.kindOf(null, "fraudshield_calls_info"))
        org.junit.Assert.assertEquals("callScreened", InboxStore.kindOf("", "fraudshield_calls_blocked"))
        org.junit.Assert.assertEquals("weekly", InboxStore.kindOf(null, "fraudshield_weekly"))
        org.junit.Assert.assertEquals("", InboxStore.kindOf(null, "fraudshield_critical"))
    }

    /** Device 2026-11-30: "Your week with FraudShield" came twice in 36 h after a restart re-ran the job. */
    @Test fun weekly_summary_at_most_once_in_six_days() {
        val day = 24 * 3600_000L; val t = 1_795_000_000_000L
        org.junit.Assert.assertTrue(WeeklyReport.due(0, t))
        org.junit.Assert.assertFalse(WeeklyReport.due(t - day, t))
        org.junit.Assert.assertFalse(WeeklyReport.due(t - 5 * day, t))
        org.junit.Assert.assertTrue(WeeklyReport.due(t - 6 * day, t))
        org.junit.Assert.assertTrue("clock set back", WeeklyReport.due(t + day, t))
    }
}
