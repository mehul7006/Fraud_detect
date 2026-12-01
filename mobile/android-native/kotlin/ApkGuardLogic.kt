package com.fraudshield.app

/**
 * Owner request 2026-12-01: an app file (APK) sent in WhatsApp / Telegram / downloaded must never get the chance to be
 * installed, whoever sent it (saved contact or not - a hacked friend's WhatsApp sends the same "wedding card.apk").
 * Pure rules, unit tested (ApkGuardLogicTest). The Android side is ApkGuard.
 */
object ApkGuardLogic {
    /** Installer files. .xapk / .apks / .apkm are bundles of several APKs (split installs). */
    val INSTALLER_EXT = setOf("apk", "xapk", "apks", "apkm", "apkx")

    /** Still being written by the downloading app - checked again when it is finished. */
    private val PARTIAL_SUFFIX = listOf(".crdownload", ".part", ".tmp", ".download", ".opdownload", ".partial")

    /** App stores: an app from these is an ordinary install. Everything else (chat file, browser download, file manager,
     *  adb) is a sideloaded install. */
    val STORES = setOf("com.android.vending", "com.xiaomi.mipicks", "com.xiaomi.market", "com.sec.android.app.samsungapps",
        "com.huawei.appmarket", "com.oppo.market", "com.heytap.market", "com.vivo.appstore", "com.indus.appstore",
        "com.amazon.venezia")

    fun hasInstallerExtension(name: String): Boolean = name.substringAfterLast('.', "").lowercase() in INSTALLER_EXT

    fun isPartial(name: String): Boolean {
        val n = name.lowercase()
        return n.startsWith(".pending-") || n.startsWith(".trashed-") || PARTIAL_SUFFIX.any { n.endsWith(it) }
    }

    /** First bytes of a ZIP file (APKs are ZIP files). */
    fun isZipMagic(head: ByteArray): Boolean =
        head.size >= 4 && head[0] == 0x50.toByte() && head[1] == 0x4B.toByte() && head[2] == 0x03.toByte() && head[3] == 0x04.toByte()

    /**
     * A ZIP is an installer when it IS an APK (AndroidManifest.xml + classes.dex at the top) or CARRIES one (a .zip /
     * "photo.jpg" with an .apk inside - several files hidden in one). Word / Excel files are ZIPs too but have neither.
     */
    fun zipLooksLikeInstaller(entries: Sequence<String>): Boolean = entries.any { e ->
        val n = e.lowercase()
        n == "androidmanifest.xml" || n == "classes.dex" || INSTALLER_EXT.any { n.endsWith(".$it") }
    }

    fun isSideloaded(installer: String?): Boolean = installer == null || installer !in STORES

    /**
     * Cut the internet of a new app and ask to uninstall it? Only for apps installed after this protection started
     * ([since]) - apps the owner had before are left alone - and never FraudShield itself or a system app.
     */
    fun blockNewInstall(pkg: String, self: String, isSystem: Boolean, installer: String?, firstInstall: Long, since: Long): Boolean =
        pkg != self && !isSystem && since > 0 && firstInstall >= since && isSideloaded(installer)

    /** Apps whose "Install unknown apps" switch matters most: the ways a scam APK arrives. */
    val RISKY_SOURCES = linkedMapOf(
        "com.whatsapp" to "WhatsApp", "com.whatsapp.w4b" to "WhatsApp Business", "org.telegram.messenger" to "Telegram",
        "org.telegram.messenger.web" to "Telegram", "org.thunderdog.challegram" to "Telegram X",
        "com.android.chrome" to "Chrome", "org.mozilla.firefox" to "Firefox", "com.microsoft.emmx" to "Edge",
        "com.brave.browser" to "Brave", "com.sec.android.app.sbrowser" to "Samsung Internet", "com.mi.globalbrowser" to "Mi Browser",
        "com.android.browser" to "Browser", "com.opera.browser" to "Opera", "com.UCMobile.intl" to "UC Browser",
        "com.google.android.gm" to "Gmail", "com.facebook.orca" to "Messenger", "com.instagram.android" to "Instagram",
        "com.mi.android.globalFileexplorer" to "File Manager", "com.google.android.apps.nbu.files" to "Files by Google",
        "com.android.documentsui" to "Files", "com.sec.android.app.myfiles" to "My Files", "com.coloros.filemanager" to "File Manager",
        "com.xiaomi.midrop" to "ShareMe", "com.android.bluetooth" to "Bluetooth")

    /** Quarantined files are kept this long (so a mistake can still be undone by support), then deleted. */
    const val KEEP_MS = 7L * 24 * 3600 * 1000
}
