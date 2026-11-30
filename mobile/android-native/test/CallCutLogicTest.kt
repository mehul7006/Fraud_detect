package com.fraudshield.app

import com.fraudshield.app.CallCutLogic.Action
import com.fraudshield.app.CallCutLogic.Call
import com.fraudshield.app.CallCutLogic.Event
import com.fraudshield.app.CallCutLogic.Reason
import com.fraudshield.app.CallCutLogic.Settings
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class CallCutLogicTest {
    private val unknownActive = Call(ringing = false, active = true, contact = false, voip = false)
    private val unknownRinging = Call(ringing = true, active = false, contact = false, voip = true)
    private val contactActive = Call(ringing = false, active = true, contact = true, voip = false)
    private val d = Settings()

    @Test fun defaults_cut_otp_and_remote_app_during_unknown_call() {
        assertEquals(CallCutLogic.Decision(Action.END_CALL, Reason.OTP), CallCutLogic.decide(unknownActive, Event.OTP_ARRIVED, d))
        assertEquals(CallCutLogic.Decision(Action.END_CALL, Reason.REMOTE_APP), CallCutLogic.decide(unknownActive, Event.REMOTE_APP_FOREGROUND, d))
        // owner 2026-11-29: a bank / UPI app opened during an unknown call cuts it too (regular and chat-app calls)
        assertEquals(CallCutLogic.Decision(Action.END_CALL, Reason.BANKING_APP), CallCutLogic.decide(unknownActive, Event.BANKING_APP_FOREGROUND, d))
        assertEquals(Action.END_CALL, CallCutLogic.decide(unknownActive.copy(voip = true), Event.BANKING_APP_FOREGROUND, d).action)
    }

    @Test fun bank_app_cut_can_be_switched_back_to_warn_only() {
        val warnOnly = d.copy(cutOnBankingApp = false)
        assertEquals(CallCutLogic.Decision(Action.WARN, Reason.BANKING_APP), CallCutLogic.decide(unknownActive, Event.BANKING_APP_FOREGROUND, warnOnly))
    }

    /** Owner rules 2026-11-29: unknown caller -> OTP / remote app / bank app / Gallery-Files = CUT (phone and chat-app
     *  calls); saved contact -> the same four = WARNING only. */
    @Test fun owner_rules_unknown_cut_saved_contact_warn() {
        val four = listOf(Event.OTP_ARRIVED, Event.REMOTE_APP_FOREGROUND, Event.BANKING_APP_FOREGROUND, Event.GALLERY_FOREGROUND)
        for (e in four) {
            assertEquals("$e unknown phone call", Action.END_CALL, CallCutLogic.decide(unknownActive, e, d).action)
            assertEquals("$e unknown chat-app call", Action.END_CALL, CallCutLogic.decide(unknownActive.copy(voip = true), e, d).action)
            assertEquals("$e saved contact", Action.WARN, CallCutLogic.decide(contactActive, e, d).action)
            assertEquals("$e saved contact chat-app", Action.WARN, CallCutLogic.decide(contactActive.copy(voip = true), e, d).action)
        }
        assertEquals(Reason.MEDIA_ACCESS, CallCutLogic.decide(unknownActive, Event.GALLERY_FOREGROUND, d).reason)
        assertEquals(Action.WARN, CallCutLogic.decide(unknownActive, Event.GALLERY_FOREGROUND, d.copy(cutOnMediaAccess = false)).action)
        // not in a call (or still ringing): nothing
        assertEquals(Action.NONE, CallCutLogic.decide(null, Event.GALLERY_FOREGROUND, d).action)
    }

    @Test fun saved_contacts_are_never_cut() {
        for (e in Event.values()) {
            val a = CallCutLogic.decide(contactActive, e, d).action
            assertTrue("$e -> $a", a == Action.WARN || a == Action.NONE)
        }
        assertEquals(Action.NONE, CallCutLogic.decide(contactActive.copy(ringing = true, active = false, voip = true), Event.VIDEO_CALL_UNKNOWN, d).action)
    }

    @Test fun unknown_video_and_voice_chat_calls_declined_by_default_voice_can_be_switched_off() {
        assertEquals(CallCutLogic.Decision(Action.DECLINE, Reason.UNKNOWN_VIDEO_CALL), CallCutLogic.decide(unknownRinging, Event.VIDEO_CALL_UNKNOWN, d))
        // owner 2026-11-26: unknown WhatsApp / Telegram VOICE calls are declined too, by default
        assertEquals(CallCutLogic.Decision(Action.DECLINE, Reason.UNKNOWN_VOIP_CALL), CallCutLogic.decide(unknownRinging, Event.VOIP_INCOMING_UNKNOWN, d))
        assertEquals(Action.NONE, CallCutLogic.decide(unknownRinging, Event.VOIP_INCOMING_UNKNOWN, d.copy(declineAllUnknownVoip = false)).action)
        assertEquals(Action.END_CALL, CallCutLogic.decide(unknownRinging.copy(ringing = false, active = true), Event.DIGITAL_ARREST_WORDS, d).action)
    }

    @Test fun switches_turn_cutting_into_warnings_and_off_means_nothing() {
        val warnOnly = d.copy(cutOnOtp = false, cutOnRemoteApp = false, declineUnknownVideo = false)
        assertEquals(Action.WARN, CallCutLogic.decide(unknownActive, Event.OTP_ARRIVED, warnOnly).action)
        assertEquals(Action.WARN, CallCutLogic.decide(unknownActive, Event.REMOTE_APP_FOREGROUND, warnOnly).action)
        assertEquals(Action.WARN, CallCutLogic.decide(unknownRinging, Event.VIDEO_CALL_UNKNOWN, warnOnly).action)
        for (e in Event.values()) assertEquals(Action.NONE, CallCutLogic.decide(unknownActive, e, d.copy(enabled = false)).action)
    }

    @Test fun no_call_no_cut() {
        assertEquals(Action.NONE, CallCutLogic.decide(null, Event.OTP_ARRIVED, d).action)
        assertEquals(Action.WARN, CallCutLogic.decide(null, Event.DIGITAL_ARREST_WORDS, d).action)
        assertEquals(Action.NONE, CallCutLogic.decide(unknownRinging.copy(voip = false), Event.OTP_ARRIVED, d).action, ) // not answered yet
    }

    @Test fun notification_helpers() {
        assertTrue(CallCutLogic.looksLikeNumber("+91 98765 43210"))
        assertTrue(CallCutLogic.looksLikeNumber("+1 (202) 555-0147"))
        assertFalse(CallCutLogic.looksLikeNumber("Papa"))
        assertFalse(CallCutLogic.looksLikeNumber("Mom 2"))
        assertTrue(CallCutLogic.isVideo("Incoming video call"))
        assertTrue(CallCutLogic.isVideo("आने वाला वीडियो कॉल"))
        assertFalse(CallCutLogic.isVideo("Incoming voice call"))
        for (t in listOf("Decline", "DECLINE", "Hang up", "End call", "अस्वीकार करें", "काटें", "कॉल समाप्त करें")) assertTrue(t, CallCutLogic.isDeclineAction(t))
        for (t in listOf("Answer", "Reply", "Mute", "Speaker")) assertFalse(t, CallCutLogic.isDeclineAction(t))
        assertTrue(CallCutLogic.isAnswerAction("Answer"))
        assertEquals("+9198•••••10", CallCutLogic.mask("+91 98765 43210"))
        assertEquals("an unknown caller", CallCutLogic.mask(null))
    }

    @Test fun ongoing_chat_app_call_remote_app_hangs_up_unknown_warns_contact() {
        val voipOngoingUnknown = Call(ringing = false, active = true, contact = false, voip = true)
        assertEquals(CallCutLogic.Decision(Action.END_CALL, Reason.REMOTE_APP), CallCutLogic.decide(voipOngoingUnknown, Event.REMOTE_APP_FOREGROUND, d))
        assertEquals(CallCutLogic.Decision(Action.WARN, Reason.REMOTE_APP),
            CallCutLogic.decide(voipOngoingUnknown.copy(contact = true), Event.REMOTE_APP_FOREGROUND, d))
        assertEquals(Action.END_CALL, CallCutLogic.decide(voipOngoingUnknown, Event.OTP_ARRIVED, d).action)
    }

    @Test fun call_waiting_is_never_cut() {
        // in a call with Mom, an unknown number waits: nothing may be cut (which call is which cannot be told apart)
        val waiting = unknownActive.copy(multi = true)
        for (e in Event.values()) {
            val a = CallCutLogic.decide(waiting, e, d).action
            assertTrue("$e -> $a", a == Action.WARN || a == Action.NONE)
        }
    }

    @Test fun emergency_helpline_and_short_numbers_are_protected() {
        for (n in listOf("100", "112", "1930", "+91 1930", "108", "1091", "56767", "0112")) assertTrue(n, CallCutLogic.isProtectedNumber(n))
        assertFalse(CallCutLogic.isProtectedNumber("+91 98765 43210"))
        assertFalse(CallCutLogic.isProtectedNumber(null))
    }

    @Test fun messages_only_warn_and_only_from_a_number() {
        // news forward in a family group during a delivery call: never END, and a group / saved name is not even warned
        val news = "Police arrest 3 in money laundering case"
        assertEquals(Action.NONE, CallCutLogic.messageAction("Family Group", news))
        assertEquals(Action.NONE, CallCutLogic.messageAction("Papa", "CBI: you are under digital arrest"))
        assertEquals(Action.WARN, CallCutLogic.messageAction("+91 98765 43210", "CBI officer: you are under digital arrest"))
        assertEquals(Action.NONE, CallCutLogic.messageAction("+91 98765 43210", "Reached home"))
    }

    @Test fun digital_arrest_words_in_three_languages() {
        for (t in listOf("I am CBI officer, video call pe rahiye", "Aapke naam par parcel mila, drugs hain",
                "Money laundering case mein aapka naam hai", "Aadhaar misuse hua hai", "Cyber crime: aapko giraftaar kiya jayega",
                "ईडी: आपके खिलाफ वारंट है", "Parcel in your name contains drugs", "Court summons issued, stay on the video call"))
            assertTrue(t, CallCutLogic.isDigitalArrest(t))
        for (t in listOf("Food court pe milte hain, fir movie chalenge", "Delhi Police: your e-FIR no. 4521 has been registered. Track online.",
                "Lost phone report submitted to the police portal", "वह रोटी खाता है"))
            assertFalse(t, CallCutLogic.isDigitalArrest(t))
    }

    @Test fun digital_arrest_words_basic() {
        for (t in listOf("CBI officer: you are under digital arrest", "Mumbai Police: arrest warrant issued in your name",
                "Customs: illegal parcel with drugs found, FIR registered", "डिजिटल अरेस्ट - सीबीआई", "पुलिस: आपके नाम वारंट है",
                "Crime branch se bol raha hoon, aapko giraftar kiya jayega")) assertTrue(t, CallCutLogic.isDigitalArrest(t))
        for (t in listOf("Police station near me", "Your parcel is out for delivery", "Court Road restaurant offer", "Arrest of inflation: 10% off"))
            assertFalse(t, CallCutLogic.isDigitalArrest(t))
    }

    // device finding 2026-11-26: WhatsApp's incoming VIDEO call has the buttons [Decline, Video] - "Video" is the pick-up
    @Test fun whatsapp_video_call_counts_as_ringing() {
        assertTrue(CallCutLogic.isAnswerAction("Video"))
        assertTrue(CallCutLogic.isAnswerAction("Voice"))
        assertFalse("Decline is never the pick-up button", CallCutLogic.isAnswerAction("Decline"))
        assertTrue("incoming", CallCutLogic.isRingingCallType(1))
        assertTrue("screening", CallCutLogic.isRingingCallType(3))
        assertFalse("ongoing", CallCutLogic.isRingingCallType(2))
        assertFalse("not a CallStyle", CallCutLogic.isRingingCallType(0))
        // ringing unknown video call on WhatsApp -> declined (default ON)
        val d = CallCutLogic.decide(CallCutLogic.Call(ringing = true, active = false, contact = false, voip = true),
            CallCutLogic.Event.VIDEO_CALL_UNKNOWN, CallCutLogic.Settings())
        assertEquals(CallCutLogic.Action.DECLINE, d.action)
    }

    /** Device 2026-11-30: Telegram shows a stranger's own profile name - a name alone must not mean "saved". */
    @Test fun telegram_name_is_saved_only_when_a_contact_has_it() {
        val tg = "org.telegram.messenger"; val wa = "com.whatsapp"
        assertFalse(CallCutLogic.chatCallerSaved(tg, "SBI Customer Care", numberSaved = false, nameSaved = false))
        assertTrue(CallCutLogic.chatCallerSaved(tg, "Papa", numberSaved = false, nameSaved = true))
        assertFalse(CallCutLogic.chatCallerSaved(tg, "+91 98765 43210", numberSaved = false, nameSaved = false))
        assertTrue(CallCutLogic.chatCallerSaved(tg, "+91 98765 43210", numberSaved = true, nameSaved = false))
        assertTrue("WhatsApp shows a name only for saved contacts", CallCutLogic.chatCallerSaved(wa, "Papa", false, false))
        assertFalse(CallCutLogic.chatCallerSaved(wa, "+91 98765 43210", numberSaved = false, nameSaved = false))
        assertTrue("no title: never cut on a guess", CallCutLogic.chatCallerSaved(tg, null, false, false))
    }

    /** Device 2026-11-30: Telegram's answered call = ongoing notification with "End call", no call marker. */
    @Test fun telegram_answered_call_is_still_a_call() {
        assertTrue(CallCutLogic.isOngoingChatCall("org.telegram.messenger", true, listOf("End call")))
        assertFalse("not ongoing", CallCutLogic.isOngoingChatCall("org.telegram.messenger", false, listOf("End call")))
        assertFalse("a music player", CallCutLogic.isOngoingChatCall("org.telegram.messenger", true, listOf("Pause", "Next")))
        assertFalse("not a chat app", CallCutLogic.isOngoingChatCall("com.spotify.music", true, listOf("End call")))
    }
}
