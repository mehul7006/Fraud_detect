package com.fraudshield.guardian;

import static org.junit.jupiter.api.Assertions.*;

import com.fraudshield.domain.Enums.ThreatType;
import org.junit.jupiter.api.Test;

/** Owner request 2026-11-29: the guardian's alert says WHY, from fixed reason codes only. */
class GuardianWhyTest {

    @Test
    void call_shield_reasons_become_plain_sentences() {
        assertEquals("a screen-sharing / remote-control app was opened during a call from an unknown number - the call was ended",
                GuardianService.why(ThreatType.SCAM_CALL_ENDED, "Reason: REMOTE_APP"));
        assertTrue(GuardianService.why(ThreatType.SCAM_CALL_ENDED, "Reason: OTP").startsWith("an OTP arrived"));
        assertTrue(GuardianService.why(ThreatType.SCAM_CALL_ENDED, "Reason: BANKING_APP").contains("bank / UPI app"));
        assertTrue(GuardianService.why(ThreatType.SCAM_CALL_ENDED, "Reason: MEDIA_ACCESS").contains("Gallery, Camera or Files"));
        assertTrue(GuardianService.why(ThreatType.CALL_FORWARDING, null).contains("call forwarding"));
    }

    /** Nothing the phone writes as free text may reach someone else's phone. */
    @Test
    void unknown_codes_and_free_text_are_never_forwarded() {
        assertNull(GuardianService.why(ThreatType.SCAM_CALL_ENDED, "Reason: caller +919812345678 said hello"));
        assertNull(GuardianService.why(ThreatType.SCAM_CALL_ENDED, null));
        assertNull(GuardianService.why(ThreatType.AD_ABUSE, "Reason: OTP"));
    }
}
