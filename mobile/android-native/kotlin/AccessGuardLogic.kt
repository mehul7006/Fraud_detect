package com.fraudshield.app

/**
 * "Who can access my phone" - pure rules (JVM-tested). An app is listed when it can reach what a scammer wants:
 *  - SCREEN_CONTROL  an accessibility service is ON: it can read the screen and tap for you
 *  - REMOTE_ACCESS   a remote-control / screen-share app (AnyDesk, TeamViewer QuickSupport, RustDesk...) is installed
 *  - SMS_READ        it holds READ_SMS / RECEIVE_SMS: it reads every SMS, including bank OTPs
 *  - NOTIF_READ      notification access is ON: it reads OTPs as they arrive
 *  - OVERLAY         it may draw over other apps (fake login / UPI PIN screens)
 *  - DEVICE_ADMIN    it is a device administrator (can lock / wipe; cannot be uninstalled until removed)
 *  - AD_SPAM         it floods notifications or opens itself (6.x ad abuse)
 * System apps and FraudShield itself are never listed. The default SMS app may read SMS - that is its job.
 */
object AccessGuardLogic {
    enum class Kind { SCREEN_CONTROL, REMOTE_ACCESS, SMS_READ, NOTIF_READ, OVERLAY, DEVICE_ADMIN, AD_SPAM }
    enum class Risk { HIGH, MEDIUM }

    val REMOTE_APPS = setOf(
        "com.anydesk.anydeskandroid", "com.teamviewer.quicksupport.market", "com.teamviewer.host.market",
        "com.teamviewer.teamviewer.market.mobile", "com.sand.airdroid", "com.sand.airdroidbiz", "com.rustdesk.rustdesk",
        "com.microsoft.rdc.androidx", "net.christianbeier.droidvnc_ng", "com.realvnc.viewer.android", "com.splashtop.remote.pad.v2",
        "com.splashtop.sos", "com.zoho.assist.agent", "com.carriez.flutter_hbb", "com.anydesk.adcontrol.ad1",
    )
    const val AD_NOTIFS_PER_HOUR = 6
    const val AD_SELF_LAUNCHES = 3

    data class App(val pkg: String, val isSystem: Boolean, val smsGranted: Boolean, val accessibilityOn: Boolean,
                   val listenerOn: Boolean, val overlay: Boolean, val deviceAdmin: Boolean,
                   val notifPerHour: Int = 0, val selfLaunches: Int = 0)

    /**
     * Put on the phone at the factory by its maker (cannot be uninstalled - device finding: Xiaomi Calculator,
     * "uninstall unsuccessful"). Android itself picks the folder: every installed app gets a random one that contains
     * its own name (/data/app/~~x==/com.app-y==/, older Android /data/app/com.app-1/), while factory preloads keep the
     * maker's folder (/data/app/MIUICalculatorGlobal/). No app can choose its folder, so a fake app cannot hide this way.
     */
    fun isFactoryPreload(sourceDir: String?, pkg: String): Boolean {
        if (sourceDir == null || !sourceDir.startsWith("/data/app/") || sourceDir.contains("/~~")) return false
        val folder = sourceDir.removePrefix("/data/app/").substringBefore('/')
        return folder.isNotEmpty() && !folder.startsWith(pkg)
    }

    fun kinds(a: App, defaultSms: String?, self: String): Set<Kind> {
        if (a.pkg == self || a.isSystem) return emptySet()
        val k = mutableSetOf<Kind>()
        if (a.accessibilityOn) k += Kind.SCREEN_CONTROL
        if (a.pkg in REMOTE_APPS) k += Kind.REMOTE_ACCESS
        if (a.smsGranted && a.pkg != defaultSms) k += Kind.SMS_READ
        if (a.listenerOn) k += Kind.NOTIF_READ
        if (a.overlay) k += Kind.OVERLAY
        if (a.deviceAdmin) k += Kind.DEVICE_ADMIN
        if (a.notifPerHour >= AD_NOTIFS_PER_HOUR || a.selfLaunches >= AD_SELF_LAUNCHES) k += Kind.AD_SPAM
        return k
    }

    fun risk(k: Set<Kind>): Risk? = when {
        k.isEmpty() -> null
        Kind.SCREEN_CONTROL in k || Kind.REMOTE_ACCESS in k || Kind.SMS_READ in k -> Risk.HIGH
        else -> Risk.MEDIUM
    }

    /** "pkg|KIND" keys present now but not in the last snapshot = access gained since then. */
    fun gained(previous: Set<String>, now: Map<String, Set<Kind>>): Map<String, Set<Kind>> =
        now.mapValues { (pkg, ks) -> ks.filter { "$pkg|$it" !in previous }.toSet() }.filterValues { it.isNotEmpty() }

    fun keys(now: Map<String, Set<Kind>>): Set<String> = now.flatMap { (p, ks) -> ks.map { "$p|$it" } }.toSet()

    /** Auto-block the internet at once: an app that newly got SMS access (Play allows that only for the default SMS app)
     *  or screen control can steal an OTP and send it out - cutting its internet stops the sending. */
    fun autoBlock(gained: Set<Kind>): Boolean = Kind.SMS_READ in gained || Kind.SCREEN_CONTROL in gained
}
