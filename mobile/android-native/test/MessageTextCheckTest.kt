package com.fraudshield.app

import org.junit.Assert.*
import org.junit.Test

/** 14.4: optional message-text check - off by default, disabled apps ignored, only sure verdicts alert. */
class MessageTextCheckTest {
    private val body = "Dear customer your SBI account will be blocked today, update KYC now at the link"

    @Test fun onlyWhenSwitchedOn_andForMessageApps() {
        assertFalse("off by default / switched off", MessageTextCheck.shouldCheck("com.whatsapp", false, false, emptySet(), body, false))
        assertTrue(MessageTextCheck.shouldCheck("com.whatsapp", false, true, emptySet(), body, false))
        assertTrue("an SMS app", MessageTextCheck.shouldCheck("com.coloros.mms", true, true, emptySet(), body, false))
        assertFalse("not a message app", MessageTextCheck.shouldCheck("com.flipkart.android", false, true, emptySet(), body, false))
    }

    @Test fun disabledAppsAndHiddenOrShortTextAreIgnored() {
        assertFalse(MessageTextCheck.shouldCheck("com.whatsapp", false, true, setOf("com.whatsapp"), body, false))
        assertFalse("Android hid the text (OTP)", MessageTextCheck.shouldCheck("com.whatsapp", false, true, emptySet(), body, true))
        assertFalse("too short to judge", MessageTextCheck.shouldCheck("com.whatsapp", false, true, emptySet(), "ok see you", false))
    }

    @Test fun onlySureScamVerdictsAlert() {
        assertEquals("BANK_KYC_BLOCK", MessageTextCheck.verdict(0.86, "BANK_KYC_BLOCK")) // the owner's test SMS (device)
        assertEquals("ELECTRICITY_DISCONNECT", MessageTextCheck.verdict(0.61, "ELECTRICITY_DISCONNECT"))
        assertNull("a real delivery SMS scored 0.39", MessageTextCheck.verdict(0.39, "COURIER_PARCEL"))
        assertNull(MessageTextCheck.verdict(0.99, "GENUINE"))
    }

    @Test fun alertTextNamesTheAppAndKind_inBothLanguages() {
        val (t, b) = MessageTextCheck.alert("WhatsApp", "LOTTERY_PRIZE", 96, hi = false)
        assertEquals("Scam message in WhatsApp?", t)
        assertTrue(b.contains("prize / lottery") && b.contains("96% sure") && b.contains("not sent anywhere"))
        val (th, _) = MessageTextCheck.alert("WhatsApp", "LOTTERY_PRIZE", 96, hi = true)
        assertTrue(th.contains("ठगी वाला मैसेज"))
    }
}
