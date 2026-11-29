package com.fraudshield.app

import com.fraudshield.app.AccessGuardLogic.App
import com.fraudshield.app.AccessGuardLogic.Kind
import com.fraudshield.app.AccessGuardLogic.Risk
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class AccessGuardLogicTest {
    private fun app(pkg: String, sms: Boolean = false, a11y: Boolean = false, listener: Boolean = false, overlay: Boolean = false,
                    admin: Boolean = false, system: Boolean = false, notifs: Int = 0, launches: Int = 0) =
        App(pkg, system, sms, a11y, listener, overlay, admin, notifs, launches)

    @Test fun sms_reader_that_is_not_the_sms_app_is_high_risk() {
        val k = AccessGuardLogic.kinds(app("com.fake.otp", sms = true), "com.google.android.apps.messaging", "com.fraudshield.app")
        assertEquals(setOf(Kind.SMS_READ), k)
        assertEquals(Risk.HIGH, AccessGuardLogic.risk(k))
    }

    @Test fun the_default_sms_app_system_apps_and_fraudshield_are_not_listed() {
        assertTrue(AccessGuardLogic.kinds(app("com.textra", sms = true), "com.textra", "com.fraudshield.app").isEmpty())
        assertTrue(AccessGuardLogic.kinds(app("com.android.phone", sms = true, system = true), null, "com.fraudshield.app").isEmpty())
        assertTrue(AccessGuardLogic.kinds(app("com.fraudshield.app", listener = true), null, "com.fraudshield.app").isEmpty())
    }

    @Test fun remote_control_and_screen_control_are_high_notification_readers_medium() {
        assertEquals(Risk.HIGH, AccessGuardLogic.risk(AccessGuardLogic.kinds(app("com.anydesk.anydeskandroid"), null, "x")))
        assertEquals(Risk.HIGH, AccessGuardLogic.risk(AccessGuardLogic.kinds(app("com.some.cleaner", a11y = true), null, "x")))
        assertEquals(Risk.MEDIUM, AccessGuardLogic.risk(AccessGuardLogic.kinds(app("com.watch.app", listener = true), null, "x")))
        assertEquals(setOf(Kind.AD_SPAM), AccessGuardLogic.kinds(app("com.torch", notifs = 9), null, "x"))
        assertNull(AccessGuardLogic.risk(emptySet()))
    }

    @Test fun only_newly_gained_access_alerts_and_sms_or_screen_control_auto_blocks() {
        val before = AccessGuardLogic.keys(mapOf("com.a" to setOf(Kind.NOTIF_READ)))
        val now = mapOf("com.a" to setOf(Kind.NOTIF_READ, Kind.SMS_READ), "com.b" to setOf(Kind.OVERLAY))
        val g = AccessGuardLogic.gained(before, now)
        assertEquals(mapOf("com.a" to setOf(Kind.SMS_READ), "com.b" to setOf(Kind.OVERLAY)), g)
        assertTrue(AccessGuardLogic.autoBlock(g["com.a"]!!))
        assertFalse(AccessGuardLogic.autoBlock(g["com.b"]!!))
        assertTrue(AccessGuardLogic.gained(AccessGuardLogic.keys(now), now).isEmpty(), "nothing new -> no alert")
    }

    @Test fun factory_preloads_are_recognised_by_the_folder_android_chose() {
        // real paths from the POCO M6 Pro (2026-11-25)
        assertTrue(AccessGuardLogic.isFactoryPreload("/data/app/MIUICalculatorGlobal/base.apk", "com.miui.calculator"))
        assertTrue(AccessGuardLogic.isFactoryPreload("/data/app/GlobalWPSLITE/base.apk", "cn.wps.xiaomi.abroad.lite"))
        assertFalse(AccessGuardLogic.isFactoryPreload(
            "/data/app/~~zd7_PAXEJI4V5T7KOPLpUg==/org.mozilla.firefox-jBSjs4Tdjut0g7Zw22JjXQ==/base.apk", "org.mozilla.firefox"))
        assertFalse("older Android install", AccessGuardLogic.isFactoryPreload("/data/app/com.fake.calc-1/base.apk", "com.fake.calc"))
        // a fake app named like Xiaomi still gets a random folder from Android
        assertFalse(AccessGuardLogic.isFactoryPreload("/data/app/~~a==/com.miui.calculator2-b==/base.apk", "com.miui.calculator2"))
        assertFalse(AccessGuardLogic.isFactoryPreload(null, "x"))
    }

    private fun assertTrue(c: Boolean, msg: String) = org.junit.Assert.assertTrue(msg, c)
}
