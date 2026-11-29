package com.fraudshield.app

import android.content.Context
import android.content.pm.ApplicationInfo

/**
 * Bank / UPI / wallet apps that refuse to open while a VPN is on ("Please turn off VPN"). They are left OUTSIDE
 * FraudShield's VPN, so for most of them nothing changes (they see the normal network). A bank app that checks for
 * any VPN on the whole phone still refuses -> "Pause 10 min" in the protection notification (FraudVpnService).
 */
object VpnBypass {
    // well-known Indian bank / UPI / wallet apps (re-check package names on Google Play before release)
    private val KNOWN = ScamSignalLogic.BANKING + setOf(
        "com.sbi.SBIFreedomPlus", "com.sbi.upi", "com.canarabank.mobility", "com.unionbankofindia.mbanking",
        "com.infrasofttech.indianBank", "com.idbibank.abhay_card", "com.yesbank", "com.idfcfirstbank.optimus",
        "com.indusind.mobilebanking", "com.fss.vyom", "com.bob.bobworld", "com.icicibank.pockets", "com.hdfcbank.payzapp",
        "com.kotak811mobilebankingapp.instantsavingsupiscanandpayrecharge")
    private val WORDS = Regex("""bank|banking|\bupi\b|upi\.|netbank|mbanking|\bpay\b|wallet|bhim""", RegexOption.IGNORE_CASE)

    /** A bank / UPI app from the built-in list (counts even when pre-installed by the phone maker). */
    fun isKnown(pkg: String) = pkg in KNOWN

    /** Stores whose apps are reviewed; a name that only LOOKS like a bank counts only for apps installed from here. */
    private val TRUSTED_STORES = setOf("com.android.vending")

    /**
     * Pure rule (JVM-tested). A known bank / UPI package always counts. Otherwise the name must look like a bank AND
     * the app must come from Google Play: a sideloaded "SBI Bank KYC" (the classic scam APK) must NOT escape the
     * fake-website protection by its name (review finding 2026-11-28).
     */
    fun isBankApp(pkg: String, label: String?, installer: String?): Boolean {
        if (pkg in KNOWN) return true
        if (installer !in TRUSTED_STORES) return false
        val words = pkg.replace('.', ' ').replace('_', ' ') + " " + (label ?: "")
        return WORDS.containsMatchIn(words)
    }

    private fun installer(pm: android.content.pm.PackageManager, pkg: String): String? = try {
        if (android.os.Build.VERSION.SDK_INT >= 30) pm.getInstallSourceInfo(pkg).installingPackageName
        else @Suppress("DEPRECATION") pm.getInstallerPackageName(pkg)
    } catch (_: Exception) { null }

    /** Installed (user) apps that are bank / UPI apps. Needs QUERY_ALL_PACKAGES (declared). */
    fun installedBankApps(ctx: Context): List<String> = try {
        val pm = ctx.packageManager
        // known bank / UPI apps count even when pre-installed by the phone maker (Google Pay is a system app on
        // OPPO / OnePlus - device finding 2026-11-29: it stayed inside the VPN); other system apps never do
        pm.getInstalledApplications(0).filter { it.packageName != ctx.packageName && (it.flags and ApplicationInfo.FLAG_SYSTEM == 0 || isKnown(it.packageName)) }
            .filter { isBankApp(it.packageName, try { pm.getApplicationLabel(it).toString() } catch (_: Exception) { null },
                installer(pm, it.packageName)) }
            .map { it.packageName }
    } catch (_: Exception) { emptyList() }
}
