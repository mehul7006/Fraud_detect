package com.fraudshield.app

import com.fraudshield.app.ForwardingCodes.Kind
import org.junit.Assert.*
import org.junit.Test

class ForwardingCodesTest {
    /** Owner rule 2026-11-29: no code sent, no paid API - the operator's own SMS counts; nobody else's. */
    @Test fun operator_sms_about_forwarding() {
        assertEquals(true, ForwardingCodes.operatorSmsSays("JX-JIOINF", "Call Forwarding is activated on your Jio number to 98XXXXXX10"))
        assertEquals(true, ForwardingCodes.operatorSmsSays("AD-AIRTEL", "Your call divert request was successful"))
        assertEquals(true, ForwardingCodes.operatorSmsSays("VM-VIINFO", "आपके नंबर पर कॉल फॉरवर्ड चालू कर दिया गया है"))
        assertEquals(false, ForwardingCodes.operatorSmsSays("JX-JIOINF", "Call Forwarding has been deactivated"))
        // a scam SMS (ordinary mobile number, or a fake name) telling you to dial the code: not the operator
        assertEquals(null, ForwardingCodes.operatorSmsSays("+919812345678", "Jio KYC: dial *401* to activate call forwarding"))
        assertEquals(null, ForwardingCodes.operatorSmsSays("Courier", "Call forwarding activated for your parcel"))
        // the operator, but about something else
        assertEquals(null, ForwardingCodes.operatorSmsSays("JX-JIOINF", "Your recharge of Rs 299 is successful"))
    }

    @Test fun jio_forwarding_codes_are_found() {
        assertEquals(Kind.ALWAYS, ForwardingCodes.classify("*401*9876543210"))          // the parcel / KYC scam
        assertEquals(Kind.ALWAYS, ForwardingCodes.classify("*401*+919876543210"))
        assertEquals(Kind.ALWAYS, ForwardingCodes.classify("*4019876543210"))
        assertEquals(Kind.NO_ANSWER, ForwardingCodes.classify("*403*9876543210"))
        assertEquals(Kind.BUSY, ForwardingCodes.classify("*405*9876543210"))
        assertEquals(Kind.UNREACHABLE, ForwardingCodes.classify("*409*9876543210"))
    }

    @Test fun gsm_forwarding_codes_are_found() {
        assertEquals(Kind.ALWAYS, ForwardingCodes.classify("**21*9876543210#"))
        assertEquals(Kind.ALWAYS, ForwardingCodes.classify("*21*+91 98765 43210#"))
        assertEquals(Kind.NO_ANSWER, ForwardingCodes.classify("**61*9876543210*11#"))
        assertEquals(Kind.UNREACHABLE, ForwardingCodes.classify("**62*9876543210#"))
        assertEquals(Kind.BUSY, ForwardingCodes.classify("**67*9876543210#"))
        assertEquals(Kind.ALL, ForwardingCodes.classify("**002*9876543210#"))
        assertEquals(Kind.CONDITIONAL_ALL, ForwardingCodes.classify("**004*9876543210#"))
    }

    @Test fun normal_numbers_status_and_off_codes_are_not_forwarding() {
        listOf(null, "", "9876543210", "+919876543210", "*#21#", "##21#", "##002#", "*402", "*413", "*121#", "*199#",
            "*401*", "*401*123", "1800123456", "*#06#").forEach { assertNull(it, ForwardingCodes.classify(it)) }
    }

    @Test fun phone_app_forwarding_notification_any_maker() {
        assertTrue(ForwardingCodes.phoneNotificationSaysOn("com.android.phone", "Call forwarding", "Unconditional call forwarding is on"))
        assertTrue(ForwardingCodes.phoneNotificationSaysOn("com.samsung.android.app.telephonyui", "Call forwarding on", null))
        assertTrue(ForwardingCodes.phoneNotificationSaysOn("com.google.android.dialer", "Calls are forwarded", "SIM 2"))
        assertTrue(ForwardingCodes.phoneNotificationSaysOn("com.android.phone", "कॉल फ़ॉरवर्डिंग चालू है", null))
        // other apps, and "off" / failed messages, are not a finding
        assertFalse(ForwardingCodes.phoneNotificationSaysOn("com.whatsapp", "Call forwarding", "on"))
        assertFalse(ForwardingCodes.phoneNotificationSaysOn("com.android.phone", "Call forwarding", "Call forwarding is off"))
        assertFalse(ForwardingCodes.phoneNotificationSaysOn("com.android.phone", "Call forwarding", "Registration unsuccessful"))
        assertFalse(ForwardingCodes.phoneNotificationSaysOn("com.android.phone", "Missed call", "9876543210"))
    }

    @Test fun off_codes_clear_the_finding() {
        listOf("*402", "*413", "*402#", "##21#", "##002#", "##004#", "#21#", "##61#").forEach { assertTrue(it, ForwardingCodes.isOffCode(it)) }
        listOf("*401*9876543210", "*#21#", "**21*9876543210#", "9876543210", null, "*403*98765").forEach { assertFalse("$it", ForwardingCodes.isOffCode(it)) }
    }
}
