package com.fraudshield.app

import android.Manifest
import android.app.Activity
import android.app.AppOpsManager
import android.app.NotificationManager
import android.app.role.RoleManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.net.VpnService
import android.os.Build
import android.os.Environment
import android.os.PowerManager
import android.provider.Settings
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * One place for every permission FraudShield uses: status of each, and "open the exact page where the user flips it".
 * Runtime permissions are asked with the system dialog the first times; once Android stops showing the dialog
 * (denied twice / "don't ask again") the app's own permission page opens instead. Special accesses open their
 * per-app toggle page directly wherever Android has one (notification access, all-files, usage, full-screen).
 */
object PermissionsChannel {
    val METHODS = setOf("permStatus", "permOpen", "permConfirm", "permAskAll")
    private const val PREFS = "fraudshield_perms"
    /** Settings no app can read on these phones (the maker keeps them private): the user confirms them once. */
    private val CONFIRMABLE = setOf("battery", "autostart", "bgPopup")

    fun handle(a: Activity, call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "permStatus" -> result.success(status(a))
            "permConfirm" -> {
                val id = call.argument<String>("id") ?: ""
                if (id in CONFIRMABLE) prefs(a).edit().putBoolean("confirmed_$id", call.argument<Boolean>("on") ?: true).apply()
                result.success(status(a))
            }
            "permOpen" -> result.success(try { open(a, call.argument<String>("id") ?: "") } catch (e: Exception) { appDetails(a); "details" })
            "permAskAll" -> result.success(askAll(a))
            else -> result.notImplemented()
        }
    }

    private fun granted(c: Context, p: String) = c.checkSelfPermission(p) == PackageManager.PERMISSION_GRANTED

    private fun listenerOn(c: Context): Boolean {
        val flat = Settings.Secure.getString(c.contentResolver, "enabled_notification_listeners") ?: return false
        return flat.split(':').any { ComponentName.unflattenFromString(it)?.packageName == c.packageName }
    }

    private fun usageOn(c: Context): Boolean {
        val ops = c.getSystemService(Context.APP_OPS_SERVICE) as AppOpsManager
        @Suppress("DEPRECATION")
        val mode = if (Build.VERSION.SDK_INT >= 29) ops.unsafeCheckOpNoThrow(AppOpsManager.OPSTR_GET_USAGE_STATS, android.os.Process.myUid(), c.packageName)
        else ops.checkOpNoThrow(AppOpsManager.OPSTR_GET_USAGE_STATS, android.os.Process.myUid(), c.packageName)
        return mode == AppOpsManager.MODE_ALLOWED
    }

    private fun roleHeld(c: Context) = Build.VERSION.SDK_INT >= 29 &&
        (c.getSystemService(Context.ROLE_SERVICE) as RoleManager).isRoleHeld(RoleManager.ROLE_CALL_SCREENING)

    private fun maker() = Build.MANUFACTURER.lowercase()

    /** id -> {granted, required, kind}; kind tells Flutter how the opener works (dialog / page / screen). */
    fun status(c: Context): Map<String, Map<String, Any>> {
        val nm = c.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        val pm = c.getSystemService(Context.POWER_SERVICE) as PowerManager
        val out = linkedMapOf<String, Map<String, Any>>()
        fun put(id: String, ok: Boolean, required: Boolean, kind: String) { out[id] = mapOf("granted" to ok, "required" to required, "kind" to kind) }
        put("notifications", if (Build.VERSION.SDK_INT >= 33) granted(c, Manifest.permission.POST_NOTIFICATIONS) else nm.areNotificationsEnabled(), true, "dialog")
        put("fullScreen", if (Build.VERSION.SDK_INT >= 34) nm.canUseFullScreenIntent() else true, true, "page")
        put("notificationAccess", listenerOn(c), true, "page")
        put("allFiles", if (Build.VERSION.SDK_INT >= 30) Environment.isExternalStorageManager() else granted(c, Manifest.permission.READ_EXTERNAL_STORAGE), true, "page")
        put("phone", granted(c, Manifest.permission.READ_PHONE_STATE), true, "dialog")
        // counts only when protection is really running (consent given once but VPN off = still needs the user)
        put("vpn", VpnService.prepare(c) == null && FraudVpnService.status(c)["running"] == true, true, "screen")
        put("callScreening", roleHeld(c), false, "dialog")
        put("contacts", granted(c, Manifest.permission.READ_CONTACTS), false, "dialog")
        put("callLog", granted(c, Manifest.permission.READ_CALL_LOG), false, "dialog")
        if (Build.VERSION.SDK_INT >= 28) put("callCut", granted(c, Manifest.permission.ANSWER_PHONE_CALLS), false, "dialog") // 19.3
        put("usage", usageOn(c), false, "page")
        val vendor = maker() in setOf("xiaomi", "redmi", "poco", "oppo", "realme", "vivo", "oneplus", "huawei", "honor")
        fun confirmed(id: String) = prefs(c).getBoolean("confirmed_$id", false)
        if (pm.isIgnoringBatteryOptimizations(c.packageName)) put("battery", true, false, "page")
        else if (vendor) {
            // Xiaomi / Oppo / Vivo... replace Android's battery dialog with their own page ("No restrictions") and keep
            // that choice private - no app can read it (checked on a POCO M6 Pro: Android's flag stays off). So: open
            // that page, and the user's one tap on "I've done this" counts. Never shown as pending forever.
            out["battery"] = if (confirmed("battery")) mapOf("granted" to true, "required" to false, "kind" to "page", "confirmed" to true)
                else mapOf("granted" to false, "required" to false, "kind" to "page", "unknown" to true)
        } else put("battery", false, false, "page")
        // a blocked fake site opens FraudShield's warning page OVER the browser (the browser itself only says
        // "Address not found"); Android allows that only with "Display over other apps"
        put("overlay", BlockedSite.canShowOverApps(c), true, "page")
        if (vendor) {
            // no API can read MIUI / ColorOS autostart either: same "open it, then confirm" flow
            out["autostart"] = if (confirmed("autostart")) mapOf("granted" to true, "required" to false, "kind" to "page", "confirmed" to true)
                else mapOf("granted" to false, "required" to false, "kind" to "page", "unknown" to true)
        }
        if (maker() in setOf("xiaomi", "redmi", "poco")) {
            // MIUI blocks pages opened from the background unless "Display pop-up windows while running in the
            // background" is allowed - private to MIUI as well, so: open it, then confirm
            out["bgPopup"] = if (confirmed("bgPopup")) mapOf("granted" to true, "required" to false, "kind" to "page", "confirmed" to true)
                else mapOf("granted" to false, "required" to false, "kind" to "page", "unknown" to true)
        }
        return out
    }

    private fun prefs(c: Context) = c.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    /** Ask with the system dialog while Android still shows it; afterwards open the app's permission page. */
    private fun askOrPage(a: Activity, perms: Array<String>, code: Int, key: String): String {
        val asked = prefs(a).getInt("asked_$key", 0)
        val canShowDialog = asked == 0 || perms.any { a.shouldShowRequestPermissionRationale(it) }
        return if (canShowDialog && asked < 2) {
            prefs(a).edit().putInt("asked_$key", asked + 1).apply()
            a.requestPermissions(perms, code); "dialog"
        } else { appPermissionsPage(a); "details" }
    }

    /** Owner request 2026-12-04 ("15 permissions irritate the customer"): every runtime permission still missing is
     *  asked in ONE request - Android shows its pop-ups back to back (Allow, Allow, ...) without leaving the app.
     *  Same rules as [askOrPage]: a group Android no longer shows a dialog for is left out (its page opens later).
     *  Returns the item ids that were asked. */
    fun askAll(a: Activity): List<String> {
        val perms = ArrayList<String>(); val ids = ArrayList<String>()
        val e = prefs(a).edit()
        fun add(id: String, key: String, vararg p: String) {
            val missing = p.filter { !granted(a, it) }
            if (missing.isEmpty()) return
            val asked = prefs(a).getInt("asked_$key", 0)
            if ((asked == 0 || missing.any { a.shouldShowRequestPermissionRationale(it) }) && asked < 2) {
                perms += missing; ids += id; e.putInt("asked_$key", asked + 1)
            }
        }
        if (Build.VERSION.SDK_INT >= 33) add("notifications", "notif", Manifest.permission.POST_NOTIFICATIONS)
        add("phone", "phone", Manifest.permission.READ_PHONE_STATE, Manifest.permission.CALL_PHONE)
        add("contacts", "contacts", Manifest.permission.READ_CONTACTS)
        add("callLog", "calllog", Manifest.permission.READ_CALL_LOG)
        if (Build.VERSION.SDK_INT >= 28) add("callCut", "callcut", Manifest.permission.ANSWER_PHONE_CALLS)
        if (Build.VERSION.SDK_INT < 30) add("allFiles", "files", Manifest.permission.READ_EXTERNAL_STORAGE, Manifest.permission.WRITE_EXTERNAL_STORAGE)
        e.apply()
        if (perms.isNotEmpty()) a.requestPermissions(perms.toTypedArray(), 18)
        return ids
    }

    private fun appDetails(a: Activity) =
        a.startActivity(Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.parse("package:" + a.packageName)))

    /** The app's "Permissions" list where possible (Android 11+ has no per-permission page for third-party apps). */
    private fun appPermissionsPage(a: Activity) = try {
        a.startActivity(Intent("android.intent.action.MANAGE_APP_PERMISSIONS").putExtra("android.intent.extra.PACKAGE_NAME", a.packageName))
    } catch (e: Exception) { appDetails(a) }

    private fun tryStart(a: Activity, vararg intents: Intent): String {
        for (i in intents) try { a.startActivity(i); return i.action ?: "intent" } catch (e: Exception) { }
        appDetails(a); return "details"
    }

    fun open(a: Activity, id: String): String {
        val pkg = Uri.parse("package:" + a.packageName)
        return when (id) {
            "notifications" -> if (Build.VERSION.SDK_INT >= 33 && !granted(a, Manifest.permission.POST_NOTIFICATIONS) && prefs(a).getInt("asked_notif", 0) < 2)
                askOrPage(a, arrayOf(Manifest.permission.POST_NOTIFICATIONS), 12, "notif")
            else tryStart(a, Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).putExtra(Settings.EXTRA_APP_PACKAGE, a.packageName))
            "fullScreen" -> if (Build.VERSION.SDK_INT >= 34) tryStart(a, Intent(Settings.ACTION_MANAGE_APP_USE_FULL_SCREEN_INTENT, pkg)) else "none"
            "notificationAccess" -> {
                val cn = ComponentName(a, AdNotificationListener::class.java)
                if (Build.VERSION.SDK_INT >= 30) tryStart(a,
                    Intent(Settings.ACTION_NOTIFICATION_LISTENER_DETAIL_SETTINGS).putExtra(Settings.EXTRA_NOTIFICATION_LISTENER_COMPONENT_NAME, cn.flattenToString()),
                    Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS))
                else tryStart(a, Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS))
            }
            "allFiles" -> if (Build.VERSION.SDK_INT >= 30) tryStart(a, Intent(Settings.ACTION_MANAGE_APP_ALL_FILES_ACCESS_PERMISSION, pkg),
                Intent(Settings.ACTION_MANAGE_ALL_FILES_ACCESS_PERMISSION))
            else askOrPage(a, arrayOf(Manifest.permission.READ_EXTERNAL_STORAGE, Manifest.permission.WRITE_EXTERNAL_STORAGE), 14, "files")
            "phone" -> askOrPage(a, arrayOf(Manifest.permission.READ_PHONE_STATE, Manifest.permission.CALL_PHONE), 11, "phone")
            "contacts" -> askOrPage(a, arrayOf(Manifest.permission.READ_CONTACTS), 15, "contacts")
            "callLog" -> askOrPage(a, arrayOf(Manifest.permission.READ_CALL_LOG, Manifest.permission.PROCESS_OUTGOING_CALLS), 16, "calllog")
            "callCut" -> if (Build.VERSION.SDK_INT >= 28) askOrPage(a, arrayOf(Manifest.permission.ANSWER_PHONE_CALLS), 17, "callcut") else "none" 
            "callScreening" -> if (Build.VERSION.SDK_INT >= 29) {
                val rm = a.getSystemService(Context.ROLE_SERVICE) as RoleManager
                if (rm.isRoleAvailable(RoleManager.ROLE_CALL_SCREENING)) { a.startActivityForResult(rm.createRequestRoleIntent(RoleManager.ROLE_CALL_SCREENING), 4716); "role" }
                else tryStart(a, Intent(Settings.ACTION_MANAGE_DEFAULT_APPS_SETTINGS))
            } else "none"
            "usage" -> tryStart(a, Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS, pkg), Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS))
            // Android's own one-tap "Allow" dialog: it sets the exemption this screen checks. (Xiaomi's "No restrictions"
            // in App info is stored privately - apps cannot read it, so it never turned this item green.) App info and
            // the list page stay as fallbacks for phones without the dialog.
            "battery" -> tryStart(a, Intent(Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS, pkg),
                Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, pkg), Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS))
            "autostart" -> { VpnState.openAutostart(a); "autostart" }
            "overlay" -> tryStart(a, Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION, pkg), Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION))
            // MIUI's own per-app permission page ("Other permissions" -> pop-up windows in background)
            "bgPopup" -> tryStart(a, Intent("miui.intent.action.APP_PERM_EDITOR").setClassName("com.miui.securitycenter",
                "com.miui.permcenter.permissions.PermissionsEditorActivity").putExtra("extra_pkgname", a.packageName),
                Intent("miui.intent.action.APP_PERM_EDITOR").putExtra("extra_pkgname", a.packageName),
                Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, pkg))
            else -> { appDetails(a); "details" }
        }
    }
}
