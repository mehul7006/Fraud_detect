package com.fraudshield.app

import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class FakeSenderRulesTest {
    @Test fun spoofed_bank_sms_from_a_mobile_number_is_flagged() {
        for ((sender, text) in listOf(
            "+91 98765 43210" to "Dear customer your SBI account will be blocked today, update KYC: http://sbi-kyc.top",
            "9876543210" to "HDFC Bank: your net banking is suspended, verify now",
            "09812345678" to "Your OTP for UPI payment is 482910. Do not share",
            "+919812345678" to "प्रिय ग्राहक, आपका बैंक खाता बंद हो जाएगा, केवाईसी अपडेट करें",
            "7012345678" to "PhonePe cashback Rs 2000 credited, claim now",
        )) assertTrue("$sender | $text", FakeSenderRules.isFake(sender, text))
    }

    @Test fun real_registered_headers_and_normal_chats_pass() {
        assertFalse(FakeSenderRules.isFake("VM-SBIINB", "Your a/c XX1234 is debited Rs 500. Not you? Call 1800..."))
        assertFalse(FakeSenderRules.isFake("AX-HDFCBK-S", "OTP 123456 for your transaction"))
        assertFalse(FakeSenderRules.isFake("JD-ICICIT", "KYC reminder"))
        assertFalse("friend talking about a bank", FakeSenderRules.isFake("Rahul", "meet me at the SBI branch at 5"))
        assertFalse("mobile number but no bank claim", FakeSenderRules.isFake("+91 98765 43210", "Reached home, call you later"))
        assertFalse("landline / short code", FakeSenderRules.isFake("56767", "Your OTP is 1234"))
    }

    @Test fun review_fixes_more_scam_wording_and_no_hindi_false_alarms() {
        for (t in listOf("Your account has been blocked, click to verify", "Update PAN today or a/c will be closed",
                "YONO points expire today, redeem now")) assertTrue(t, FakeSenderRules.isFake("+91 98765 43210", t))
        for (t in listOf("वह रोटी खाता है", "इस बात का आधार क्या है?", "सोलर पैनल लगवाना है", "Bob called, call him back",
                "AC repair tomorrow at 10")) assertFalse(t, FakeSenderRules.isFake("+91 98765 43210", t))
    }

    @Test fun number_and_header_shapes() {
        assertTrue(FakeSenderRules.isPlainMobile("+91 98765-43210"))
        assertFalse(FakeSenderRules.isPlainMobile("+91 5876543210"), "Indian mobiles start 6-9")
        assertFalse(FakeSenderRules.isPlainMobile("VM-SBIINB"))
        assertTrue(FakeSenderRules.isRegisteredHeader("vm-sbiinb"))
        assertTrue(FakeSenderRules.isRegisteredHeader("JD-ICICIT-S"))
        assertFalse(FakeSenderRules.isRegisteredHeader("SBI-BANK-OFFICIAL"))
    }

    private fun assertFalse(c: Boolean, msg: String) = org.junit.Assert.assertFalse(msg, c)
}
