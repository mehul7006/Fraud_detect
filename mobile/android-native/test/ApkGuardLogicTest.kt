package com.fraudshield.app

import org.junit.Assert.*
import org.junit.Test

/** Owner request 2026-12-01: app files from chats never get the chance to be installed; sideloaded new apps are cut off. */
class ApkGuardLogicTest {
    @Test fun installerExtensions() {
        assertTrue(ApkGuardLogic.hasInstallerExtension("Wedding Card.apk"))
        assertTrue(ApkGuardLogic.hasInstallerExtension("PM_KISAN.APK"))
        assertTrue(ApkGuardLogic.hasInstallerExtension("game.xapk"))
        assertTrue(ApkGuardLogic.hasInstallerExtension("bank.apks"))
        assertFalse(ApkGuardLogic.hasInstallerExtension("photo.jpg"))
        assertFalse(ApkGuardLogic.hasInstallerExtension("apk"))
        assertFalse(ApkGuardLogic.hasInstallerExtension("notes.apk.txt"))
    }

    @Test fun downloadsInProgressWait() {
        assertTrue(ApkGuardLogic.isPartial("app.apk.crdownload"))
        assertTrue(ApkGuardLogic.isPartial(".pending-1733-app.apk"))
        assertFalse(ApkGuardLogic.isPartial("app.apk"))
    }

    @Test fun zipMagic() {
        assertTrue(ApkGuardLogic.isZipMagic(byteArrayOf(0x50, 0x4B, 0x03, 0x04, 0x14)))
        assertFalse(ApkGuardLogic.isZipMagic(byteArrayOf(0x25, 0x50, 0x44, 0x46))) // %PDF
        assertFalse(ApkGuardLogic.isZipMagic(byteArrayOf(0x50, 0x4B)))
    }

    @Test fun renamedApkAndApkInsideAZipAreCaught_officeFilesAreNot() {
        assertTrue(ApkGuardLogic.zipLooksLikeInstaller(sequenceOf("AndroidManifest.xml", "classes.dex", "res/a.png"))) // "photo.jpg" that is an APK
        assertTrue(ApkGuardLogic.zipLooksLikeInstaller(sequenceOf("readme.txt", "files/update.apk")))                 // several files, one an APK
        assertTrue(ApkGuardLogic.zipLooksLikeInstaller(sequenceOf("manifest.json", "base.APK", "config.arm64_v8a.apk"))) // .xapk bundle
        assertFalse(ApkGuardLogic.zipLooksLikeInstaller(sequenceOf("[Content_Types].xml", "word/document.xml")))     // .docx
        assertFalse(ApkGuardLogic.zipLooksLikeInstaller(sequenceOf("photos/1.jpg", "photos/2.jpg")))
    }

    @Test fun storeInstallsAreNormal_everythingElseIsSideloaded() {
        assertFalse(ApkGuardLogic.isSideloaded("com.android.vending"))
        assertFalse(ApkGuardLogic.isSideloaded("com.xiaomi.mipicks"))
        assertTrue(ApkGuardLogic.isSideloaded("com.google.android.packageinstaller")) // tapped an APK file
        assertTrue(ApkGuardLogic.isSideloaded("com.whatsapp"))
        assertTrue(ApkGuardLogic.isSideloaded(null))
    }

    @Test fun onlyNewSideloadedUserAppsAreBlocked() {
        fun b(pkg: String = "com.fake.kyc", system: Boolean = false, installer: String? = "com.google.android.packageinstaller",
              first: Long = 2_000, since: Long = 1_000) = ApkGuardLogic.blockNewInstall(pkg, "com.fraudshield.app", system, installer, first, since)
        assertTrue(b())
        assertFalse("from the Play Store", b(installer = "com.android.vending"))
        assertFalse("installed before the protection started", b(first = 500))
        assertFalse("FraudShield itself", b(pkg = "com.fraudshield.app"))
        assertFalse("system app", b(system = true))
        assertFalse("protection not started yet", b(since = 0))
    }
}
