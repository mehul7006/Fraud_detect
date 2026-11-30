package com.fraudshield.app

import android.Manifest
import android.app.admin.DevicePolicyManager
import android.content.Context
import android.content.Intent
import android.content.pm.ApplicationInfo
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.provider.Settings
import android.provider.Telephony
import com.fraudshield.app.AccessGuardLogic.Kind

/**
 * "Who can access my phone": which apps can read SMS / OTPs, see or control the screen, draw fake screens, or are
 * remote-control tools - and the strongest stop Android allows a normal app: cut that app's internet AT ONCE (the VPN
 * firewall, 13.9: a stolen OTP cannot be sent out), open the exact page where the access is removed, or uninstall.
 * (No normal app may force-stop, freeze or revoke another app's permissions - only the user can.)
 *
 * [watch] runs every 15 min with the VPN and on every install: access GAINED since the last run raises an alert, and
 * new SMS / screen-control access also blocks that app's internet immediately (the user can undo it in the screen).
 */
object AccessGuard {
    private const val PREFS = "fraudshield_access"
    private val PREINSTALLED_DIRS = listOf("/system/", "/product/", "/vendor/", "/system_ext/", "/odm/", "/oem/")

    fun scan(ctx: Context): Map<String, Map<String, Any?>> {
        val pm = ctx.packageManager
        val a11y = AppAuditor.enabledPackages(ctx, Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES)
        val listeners = AppAuditor.enabledPackages(ctx, "enabled_notification_listeners")
        val admins = try {
            (ctx.getSystemService(Context.DEVICE_POLICY_SERVICE) as DevicePolicyManager).activeAdmins?.map { it.packageName }?.toSet()
        } catch (e: Exception) { null } ?: emptySet()
        val defaultSms = try { Telephony.Sms.getDefaultSmsPackage(ctx) } catch (e: Exception) { null }
        val blocked = AppFirewall.blocked(ctx)
        val pkgs = installedWithPermissions(pm)
        val out = linkedMapOf<String, Map<String, Any?>>()
        var outsideApps = 0
        for (p in pkgs) {
            val ai = p.applicationInfo ?: continue
            // preinstalled by the phone maker (Xiaomi Notes / Calculator / Screen Recorder ...): they live on read-only
            // system partitions no downloaded app can reach - judged by WHERE the app is, never by its name
            // ... or signed with the phone's own PLATFORM key (same key as Android itself - Xiaomi Notes / Screen
            // Recorder on the POCO test phone); no outside app can have that key
            val preinstalled = ai.sourceDir?.let { d -> PREINSTALLED_DIRS.any { d.startsWith(it) } } == true ||
                AccessGuardLogic.isFactoryPreload(ai.sourceDir, p.packageName) ||
                try { pm.checkSignatures("android", p.packageName) == PackageManager.SIGNATURE_MATCH } catch (e: Exception) { false }
            val isSystem = preinstalled || (ai.flags and (ApplicationInfo.FLAG_SYSTEM or ApplicationInfo.FLAG_UPDATED_SYSTEM_APP)) != 0
            if (isSystem || p.packageName == ctx.packageName) continue
            outsideApps++
            val perms = p.requestedPermissions?.toSet() ?: emptySet()
            fun granted(x: String) = x in perms && pm.checkPermission(x, p.packageName) == PackageManager.PERMISSION_GRANTED
            val app = AccessGuardLogic.App(
                p.packageName, false,
                smsGranted = granted(Manifest.permission.READ_SMS) || granted(Manifest.permission.RECEIVE_SMS),
                accessibilityOn = p.packageName in a11y, listenerOn = p.packageName in listeners,
                overlay = AppAuditor.overlayAllowed(ctx, pm, p.packageName, ai.uid, Manifest.permission.SYSTEM_ALERT_WINDOW in perms),
                deviceAdmin = p.packageName in admins,
                notifPerHour = AdNotificationListener.notifPerHour(ctx, p.packageName))
            val kinds = AccessGuardLogic.kinds(app, defaultSms, ctx.packageName)
            if (kinds.isEmpty()) continue
            out[p.packageName] = mapOf(
                "packageName" to p.packageName, "label" to ai.loadLabel(pm).toString(),
                "kinds" to kinds.map { it.name }, "risk" to AccessGuardLogic.risk(kinds)?.name,
                "internetBlocked" to (p.packageName in blocked),
                "autoBlocked" to (p.packageName in autoBlocked(ctx)),
                "installer" to installer(pm, p.packageName), "firstInstallTime" to p.firstInstallTime)
        }
        lastScanSawApps = outsideApps > 0
        return out
    }

    /**
     * false when the last scan saw NO downloaded app at all: the phone hid the app list (Xiaomi / HyperOS "Get installed
     * apps" not allowed in the background - device finding 2026-11-28). Such a scan must not replace the snapshot.
     */
    @Volatile var lastScanSawApps = true

    /**
     * All apps WITH their permissions. One big request can exceed Android's 1 MB binder limit on phones with many apps
     * and then fails silently -> the scan saw no app at all (device finding 2026-11-28, POCO M6 Pro: a test app with SMS
     * access was never found). Fallback: the plain list (small), then each app's permissions one by one.
     */
    @Suppress("DEPRECATION")
    private fun installedWithPermissions(pm: PackageManager): List<android.content.pm.PackageInfo> {
        try { return pm.getInstalledPackages(PackageManager.GET_PERMISSIONS) } catch (e: Exception) {
            android.util.Log.w("FraudShield", "access scan: full list failed (${e.javaClass.simpleName}) - reading apps one by one")
        }
        val names = try { pm.getInstalledPackages(0).map { it.packageName } } catch (e: Exception) { emptyList() }
        return names.mapNotNull { n -> try { pm.getPackageInfo(n, PackageManager.GET_PERMISSIONS) } catch (e: Exception) { null } }
    }

    private fun installer(pm: PackageManager, pkg: String): String? = try {
        if (Build.VERSION.SDK_INT >= 30) pm.getInstallSourceInfo(pkg).installingPackageName
        else @Suppress("DEPRECATION") pm.getInstallerPackageName(pkg)
    } catch (e: Exception) { null }

    fun autoBlocked(ctx: Context): Set<String> =
        ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getStringSet("auto_blocked", emptySet())!!.toSet()

    /** Alerts (and auto-blocks) for access gained since the last run. The first run only remembers what is there. */
    @Synchronized fun watch(ctx: Context): Int {
        val p = ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val apps = scan(ctx)
        if (!lastScanSawApps) { // hidden list: keep the old snapshot (no false "gained" for every app on the next full scan)
            android.util.Log.w("FraudShield", "access watch: app list hidden by the phone - skipped")
            return -1
        }
        val now = apps.mapValues { (_, v) -> (v["kinds"] as List<*>).map { Kind.valueOf(it as String) }.toSet() }
        val first = !p.contains("snapshot")
        val gained = if (first) emptyMap() else AccessGuardLogic.gained(p.getStringSet("snapshot", emptySet())!!, now)
        val auto = autoBlocked(ctx).toMutableSet()
        for ((pkg, kinds) in gained) {
            val label = apps[pkg]?.get("label") as? String ?: pkg
            val block = AccessGuardLogic.autoBlock(kinds) && pkg !in AppFirewall.blocked(ctx)
            if (block) { AppFirewall.setBlocked(ctx, pkg, true); auto += pkg }
            val what = kinds.joinToString(", ") { describe(it) }
            AlertNotifier.show(ctx,
                if (block) "Blocked: $label can $what" else "$label can now $what",
                if (block) "FraudShield cut $label's internet so it cannot send your OTPs or screen anywhere. Tap to review, remove its access or uninstall it."
                else "If you did not allow this, tap to stop it now.",
                ("access:$pkg").hashCode(), mapOf(OPEN to "access"),
                kind = if (kinds.all { it == Kind.AD_SPAM }) "adSpam" else "appAccess")
        }
        p.edit().putStringSet("snapshot", AccessGuardLogic.keys(now)).putStringSet("auto_blocked", auto).apply()
        android.util.Log.i("FraudShield", "access watch: apps with access=${now.size} gained=${gained.size}")
        return gained.size
    }

    private fun describe(k: Kind) = when (k) {
        Kind.SCREEN_CONTROL -> "see and control your screen"
        Kind.REMOTE_ACCESS -> "give someone remote control of your phone"
        Kind.SMS_READ -> "read your SMS and OTPs"
        Kind.NOTIF_READ -> "read your notifications (OTPs too)"
        Kind.OVERLAY -> "draw over other apps"
        Kind.DEVICE_ADMIN -> "act as device administrator"
        Kind.AD_SPAM -> "flood you with ads"
    }

    /** The exact page where this access is removed. */
    fun openFix(ctx: Context, pkg: String, kind: String) {
        val uri = Uri.parse("package:$pkg")
        val candidates = when (kind) {
            "SCREEN_CONTROL" -> listOf(Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS))
            "NOTIF_READ" -> listOf(Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS))
            "OVERLAY" -> listOf(Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION, uri))
            "DEVICE_ADMIN" -> listOf(Intent().setClassName("com.android.settings", "com.android.settings.DeviceAdminSettings"),
                Intent(Settings.ACTION_SECURITY_SETTINGS))
            else -> listOf(Intent("android.intent.action.MANAGE_APP_PERMISSIONS").putExtra("android.intent.extra.PACKAGE_NAME", pkg),
                Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, uri))
        } + Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, uri)
        for (i in candidates) try { ctx.startActivity(i.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)); return } catch (e: Exception) { }
    }

    /** Notification extra: which FraudShield screen to open when the alert is tapped. */
    const val OPEN = "fs_open"
    @Volatile private var openRequest: String? = null
    fun captureIntent(i: Intent?) { i?.getStringExtra(OPEN)?.let { openRequest = it; i.removeExtra(OPEN) } }
    fun takeOpenRequest(): String? = openRequest.also { openRequest = null }
}
