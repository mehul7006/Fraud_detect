package com.fraudshield.app

import org.junit.Assert.*
import org.junit.Test

class VpnBypassTest {
    private val play = "com.android.vending"

    @Test fun bank_and_upi_apps_skip_the_vpn() {
        assertTrue(VpnBypass.isBankApp("com.sbi.lotusintouch", "YONO SBI", play))
        assertTrue(VpnBypass.isBankApp("com.phonepe.app", "PhonePe", play))
        assertTrue(VpnBypass.isBankApp("com.example.unknownbank.mobile", null, play))        // "bank" in the package
        assertTrue(VpnBypass.isBankApp("com.foo.mb", "Saraswat Bank", play))                    // "Bank" in the label
        assertTrue(VpnBypass.isBankApp("in.coop.app", "BHIM Co-op UPI", play))
    }

    @Test fun known_bank_apps_count_whatever_installed_them() {
        assertTrue(VpnBypass.isBankApp("com.phonepe.app", "PhonePe", null))
        assertTrue(VpnBypass.isBankApp("com.sbi.lotusintouch", "YONO SBI", "com.xiaomi.mipicks"))
    }

    /** The classic scam APK (sent on WhatsApp) must not escape fake-site blocking by calling itself a bank. */
    @Test fun sideloaded_apps_named_like_a_bank_stay_protected() {
        listOf(null, "com.google.android.packageinstaller", "com.android.packageinstaller", "com.whatsapp")
            .forEach { inst ->
                assertFalse("$inst", VpnBypass.isBankApp("com.sbi.kyc.update", "SBI Bank KYC", inst))
                assertFalse("$inst", VpnBypass.isBankApp("com.fstest.fakepay", "PhonePe", inst))
                assertFalse("$inst", VpnBypass.isBankApp("com.reward.points", "UPI Reward Wallet", inst))
            }
    }

    @Test fun ordinary_apps_stay_protected() {
        listOf("com.whatsapp" to "WhatsApp", "com.android.chrome" to "Chrome", "com.instagram.android" to "Instagram",
            "com.spotify.music" to "Spotify", "com.google.android.youtube" to "YouTube", "com.paytel.games" to "Paytel Games")
            .forEach { (p, l) -> assertFalse(p, VpnBypass.isBankApp(p, l, play)) }
    }
}
