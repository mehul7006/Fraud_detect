package com.fraudshield.app

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.provider.Settings
import android.telephony.TelephonyManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/** Bridge: Flutter <-> native protection features. Channel name must match lib/core/native_bridge.dart */
class MainActivity : FlutterActivity() {
    private val channel = "com.fraudshield.app/native"
    private var sharedText: String? = null
    private var vpnConsent: MethodChannel.Result? = null   // 12.1: waiting for the system VPN prompt
    private var pickedImage: MethodChannel.Result? = null  // QR from a picture: waiting for the photo picker

    @Deprecated("FlutterActivity still routes results here")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (LeftoverBridge.onActivityResult(this, requestCode, resultCode)) return // 17.4 trash dialog
        if (CallGuardBridge.onActivityResult(this, requestCode, resultCode)) return // 16.6 call-screening role
        if (requestCode == PICK_IMAGE) {
            val r = pickedImage; pickedImage = null
            val uri = data?.data
            if (resultCode != RESULT_OK || uri == null) { r?.success(null); return }
            // copied into the app's own cache (the picker grants a one-time read): the QR reader needs a file path
            Thread {
                val path = try {
                    val f = java.io.File(cacheDir, "qr-pick.img")
                    contentResolver.openInputStream(uri)?.use { i -> f.outputStream().use { o -> i.copyTo(o, 64 * 1024) } }
                    if (f.length() in 1..(20L * 1024 * 1024)) f.absolutePath else null
                } catch (_: Exception) { null }
                runOnUiThread { r?.success(path) }
            }.start()
            return
        }
        if (requestCode == VPN_CONSENT) {
            val ok = resultCode == RESULT_OK
            if (ok) FraudVpnService.start(this)
            vpnConsent?.success(ok); vpnConsent = null
        }
    }

    // 4.8: a link shared from the browser (Share -> FraudShield) arrives as ACTION_SEND text/plain
    private fun captureShare(i: Intent?) {
        LeftoverBridge.captureIntent(i) // 17.2: "X left N files" notification tapped
        BlockedSite.captureIntent(i) // fake site blocked by the VPN -> full warning page
        AccessGuard.captureIntent(i) // "X can read your SMS" alert tapped -> who-can-access screen
        CallGuardBridge.captureIntent(i) // 16.9: call notification tapped -> blocked-calls log
        if (i?.action == Intent.ACTION_SEND && i.type == "text/plain") {
            sharedText = i.getStringExtra(Intent.EXTRA_TEXT)
        }
    }

    override fun onCreate(savedInstanceState: android.os.Bundle?) {
        super.onCreate(savedInstanceState)
        captureShare(intent)
        try { HealthWatch.schedule(this) } catch (e: Exception) { } // protection checks itself every 15 min from now on
        try { WeeklyReport.schedule(this) } catch (e: Exception) { } // 20.7 weekly safety report notification
    }

    // 7.11: while FraudShield is on screen the Flutter side handles links (in-app alert); otherwise the listener does
    override fun onResume() {
        super.onResume(); BackgroundSession.appInForeground = true
        FraudVpnService.restartIfWanted(this) // after an update (Xiaomi blocks the automatic restart)
        AdNotificationListener.rebindIfNeeded(this) // same for the notification listener (Call Shield for chat apps)
        // Xiaomi / Redmi / POCO (MIUI, HyperOS): their own "Get installed apps" permission - without it the background
        // access watch sees no apps (device finding 2026-11-28). Asked once per app version; ignored on other phones.
        try {
            val p = getSharedPreferences("fraudshield_access", MODE_PRIVATE)
            if (Build.MANUFACTURER.equals("Xiaomi", true) && p.getLong("miui_apps_asked_ver", -1) != BuildConfig.VERSION_CODE.toLong() &&
                checkSelfPermission("com.android.permission.GET_INSTALLED_APPS") != android.content.pm.PackageManager.PERMISSION_GRANTED) {
                p.edit().putLong("miui_apps_asked_ver", BuildConfig.VERSION_CODE.toLong()).apply()
                requestPermissions(arrayOf("com.android.permission.GET_INSTALLED_APPS"), 4720)
            }
        } catch (_: Exception) { }
        // call-forwarding watch: PROCESS_OUTGOING_CALLS is in the call-log group, so once the call log is allowed Android
        // grants it at once without a dialog (older installs got only READ_CALL_LOG). Asked once per app version.
        try {
            val p = getSharedPreferences("fraudshield_forwarding", MODE_PRIVATE)
            if (checkSelfPermission(android.Manifest.permission.READ_CALL_LOG) == android.content.pm.PackageManager.PERMISSION_GRANTED &&
                checkSelfPermission(android.Manifest.permission.PROCESS_OUTGOING_CALLS) != android.content.pm.PackageManager.PERMISSION_GRANTED &&
                p.getLong("outgoing_asked_ver", -1) != BuildConfig.VERSION_CODE.toLong()) {
                p.edit().putLong("outgoing_asked_ver", BuildConfig.VERSION_CODE.toLong()).apply()
                requestPermissions(arrayOf(android.Manifest.permission.PROCESS_OUTGOING_CALLS), 4719)
            }
        } catch (_: Exception) { }
        try { ForwardingWatch.register(this) } catch (_: Exception) { }
        // opening FraudShield checks access at once (an app given SMS access a moment ago is found now, not in 15 min)
        val app = applicationContext
        Thread({ try { AccessGuard.watch(app) } catch (_: Exception) { } }, "fs-access-open").start()
    }
    override fun onPause() { BackgroundSession.appInForeground = false; super.onPause() }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        captureShare(intent)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channel).setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "getDeviceInfo" -> result.success(DeviceInfo.collect(this))
                    // ---- Phase 12 VPN
                    "vpnStart" -> {
                        val consent = android.net.VpnService.prepare(this)
                        if (consent == null) { FraudVpnService.start(this); result.success(true) }
                        else { vpnConsent = result; @Suppress("DEPRECATION") startActivityForResult(consent, VPN_CONSENT) }
                    }
                    "vpnStop" -> { FraudVpnService.stop(this); result.success(true) }
                    "vpnPause" -> { FraudVpnService.pause(this, call.argument<Int>("minutes") ?: 10); result.success(true) }
                    "vpnResume" -> { FraudVpnService.resume(this); result.success(true) }
                    "vpnSetBankBypass" -> { // takes effect at the next VPN start / resume
                        FraudVpnService.prefs(this).edit().putBoolean(FraudVpnService.KEY_BANK_BYPASS, call.argument<Boolean>("on") ?: true).apply()
                        result.success(true)
                    }
                    // ---- Phase 14 message check (on the phone)
                    "classifyMessage" -> Thread {
                        val r = try { MessageClassifier.get(this).classify(call.argument<String>("text") ?: "") } catch (ex: Throwable) { null } // never crash the app (and its VPN)
                        if (r != null) android.util.Log.i("FraudShieldMsg", "classified in %.1f ms".format(r.ms)) // timing only, never the text
                        runOnUiThread {
                            if (r == null) result.error("MODEL", "message model not available", null)
                            else result.success(mapOf("scam" to r.scamProbability, "category" to r.category,
                                "categoryProbability" to r.categoryProbability, "ms" to r.ms))
                        }
                    }.start()
                    // ---- Phase 13 app protection
                    "appTrackers" -> Thread {
                        val t = try { TrackerScanner.scan(this, call.argument<String>("package") ?: "") } catch (ex: Exception) { emptyList() }
                        runOnUiThread { result.success(t.map { mapOf("name" to it.name, "category" to it.category) }) }
                    }.start()
                    "appFirewallSet" -> { AppFirewall.setBlocked(this, call.argument<String>("package") ?: "", call.argument<Boolean>("block") == true); result.success(true) }
                    "appFirewallList" -> result.success(AppFirewall.blocked(this).toList())
                    "msgTextCheckGet" -> result.success(MessageTextCheck.isOn(this)) // 14.4
                    "msgTextCheckSet" -> { MessageTextCheck.setOn(this, call.argument<Boolean>("on") ?: false); result.success(true) }
                    // owner request 2026-12-01: the "Blocked apps & files" screen
                    "apkGuardOverview" -> Thread {
                        val r = try { ApkGuard.overview(this) } catch (e: Exception) { null }
                        runOnUiThread { result.success(r) }
                    }.start()
                    "apkGuardSet" -> { ApkGuard.setOn(this, call.argument<String>("key") ?: "", call.argument<Boolean>("on") ?: true); result.success(true) }
                    "apkGuardCheckNow" -> Thread {
                        val r = try { ApkGuard.checkNow(this) } catch (e: Exception) { emptyMap<String, Int>() }
                        runOnUiThread { result.success(r) }
                    }.start()
                    "apkFileDelete" -> { ApkGuard.deleteQuarantined(this, call.argument<String>("id") ?: ""); result.success(true) }
                    "apkFileDeleteAll" -> result.success(ApkGuard.deleteAllQuarantined(this))
                    "apkFileRestore" -> Thread {
                        val ok = try { ApkGuard.restore(this, call.argument<String>("id") ?: "") } catch (e: Exception) { false }
                        runOnUiThread { result.success(ok) }
                    }.start()
                    "apkAllowApp" -> { AppFirewall.setBlocked(this, call.argument<String>("package") ?: "", false); result.success(true) }
                    "apkBlockApp" -> { ApkGuard.blockAgain(this, call.argument<String>("package") ?: ""); result.success(true) }
                    "apkOpenInstallSetting" -> {
                        try { startActivity(ApkGuard.unknownSourcesIntent(call.argument<String>("package") ?: "")) } catch (e: Exception) { }
                        result.success(true)
                    }
                    "appNetwork" -> Thread {
                        val n = (try { AppNetworkAnalyzer.forApp(this, call.argument<String>("package") ?: "") } catch (ex: Exception) { emptyMap<String, Any?>() }) +
                            mapOf("vpnOn" to (FraudVpnService.isRunning() || FraudVpnService.isPaused(this))) // "no data" vs "nothing seen yet"
                        runOnUiThread { result.success(n) }
                    }.start()
                    "appIgnore" -> { WarnScheduler.stop(this, call.argument<String>("package") ?: "", ignore = call.argument<Boolean>("ignore") != false); result.success(true) }
                    "appWarn" -> { // 13.10: a risky app found by the full check (not only at install) is reminded about too
                        WarnScheduler.add(this, call.argument<String>("package") ?: "", call.argument<String>("title") ?: "",
                            call.argument<String>("body") ?: "", fromApp = true); result.success(true)
                    }
                    "openCallSettings" -> { // forwarding check without any code: the phone's own call settings
                        val tries = listOf(android.content.Intent(android.telecom.TelecomManager.ACTION_SHOW_CALL_SETTINGS),
                            android.content.Intent("android.settings.CALL_SETTINGS"), android.content.Intent(android.provider.Settings.ACTION_SETTINGS))
                        result.success(tries.any { i -> try { startActivity(i.addFlags(android.content.Intent.FLAG_ACTIVITY_NEW_TASK)); true } catch (_: Exception) { false } })
                    }
                    "inbox" -> result.success(InboxStore.list(this).map { mapOf("title" to it.title, "text" to it.text, "at" to it.at, "kind" to it.kind) })
                    "inboxUnread" -> result.success(InboxStore.unread(this))
                    "inboxSeen" -> { InboxStore.markSeen(this); result.success(true) }
                    "inboxClear" -> { InboxStore.clear(this); result.success(true) }
                    "inboxRemove" -> { InboxStore.remove(this, (call.argument<Number>("at") ?: 0).toLong(), call.argument<String>("title") ?: ""); result.success(true) }
                    "pickImage" -> { // QR from a screenshot / photo: Android's photo picker, no storage permission needed
                        pickedImage?.success(null); pickedImage = result
                        val i = if (android.os.Build.VERSION.SDK_INT >= 33) Intent(android.provider.MediaStore.ACTION_PICK_IMAGES)
                                else Intent(Intent.ACTION_GET_CONTENT).setType("image/*").addCategory(Intent.CATEGORY_OPENABLE)
                        try { @Suppress("DEPRECATION") startActivityForResult(i, PICK_IMAGE) } catch (_: Exception) { pickedImage = null; result.success(null) }
                    }
                    "netBackAt" -> result.success(NetSync.prefs(this).getLong(NetSync.KEY_BACK_AT, 0L)) // offline-first
                    "appIgnored" -> result.success(WarnScheduler.isIgnored(this, call.argument<String>("package") ?: ""))
                    "appDomains" -> Thread {
                        val d = try { TrafficStore.get(this).domainsOf(call.argument<String>("package") ?: "", call.argument<Int>("days") ?: 7) } catch (ex: Exception) { emptyList() }
                        runOnUiThread { result.success(d) }
                    }.start()
                    "openAppPermissions" -> {
                        startActivity(Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.parse("package:" + call.argument<String>("package"))))
                        result.success(true)
                    }
                    "vpnStatus" -> result.success(FraudVpnService.status(this))
                    "vpnSetOptions" -> {
                        val e = FraudVpnService.prefs(this).edit()
                        call.argument<Boolean>("localOnly")?.let { e.putBoolean("local_only", it) }
                        call.argument<Boolean>("blockDoh")?.let { e.putBoolean("block_doh", it) }
                        call.argument<String>("upstream")?.let { if (it in setOf("system", "cloudflare", "google", "quad9")) e.putString("upstream", it) }
                        e.apply()
                        FraudVpnService.applyOptions(this); FraudVpnService.cache.clear()
                        result.success(true)
                    }
                    "vpnTopApps" -> Thread {
                        val apps = try { TrafficStore.get(this).topApps() } catch (ex: Exception) { emptyList() }
                        runOnUiThread { result.success(apps) }
                    }.start()
                    "vpnSyncBlocklist" -> Thread {
                        val ok = try { FraudVpnService.syncBlocklist(this) } catch (ex: Exception) { false }
                        runOnUiThread { result.success(ok) }
                    }.start()
                    in BlockChannel.METHODS -> BlockChannel.handle(this, call, result) // 18.4 / 18.5 ad & tracker blocking
                    in PermissionsChannel.METHODS -> PermissionsChannel.handle(this, call, result) // all permissions in one place
                    in TrustChannel.METHODS -> TrustChannel.handle(this, call, result) // suspicious links + trusted chats
                    "openVpnSettings" -> { startActivity(Intent(Settings.ACTION_VPN_SETTINGS)); result.success(true) }
                    "openAutostartSettings" -> { VpnState.openAutostart(this); result.success(true) }
                    "openPrivateDnsSettings" -> { startActivity(Intent(Settings.ACTION_WIRELESS_SETTINGS)); result.success(true) }
                    "hasNotificationAccess" -> result.success(AdNotificationListener.isEnabled(this))
                    "openNotificationAccessSettings" -> {
                        PermissionsChannel.open(this, "notificationAccess"); result.success(true) // FraudShield's own toggle page
                    }
                    "hasAllFilesAccess" -> result.success(hasStorageAccess())
                    "openAllFilesAccessSettings" -> { requestStorageAccess(); result.success(true) }
                    "requestPhonePermission" -> {
                        requestPermissions(arrayOf(Manifest.permission.CALL_PHONE, Manifest.permission.READ_PHONE_STATE), 11)
                        result.success(true)
                    }
                    "hasPhonePermission" -> result.success(
                        checkSelfPermission(Manifest.permission.CALL_PHONE) == PackageManager.PERMISSION_GRANTED)
                    "hasNotificationPermission" -> result.success(
                        Build.VERSION.SDK_INT < 33 ||
                            checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) == PackageManager.PERMISSION_GRANTED)
                    "requestNotificationPermission" -> {
                        if (Build.VERSION.SDK_INT >= 33) requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), 12)
                        result.success(true)
                    }
                    "checkCallForwarding" -> {
                        val code = call.argument<String>("code") ?: "*#21#"
                        if (!allowedUssd(code)) { result.error("BAD_CODE", "USSD code not allowed", null) }
                        else CallForwardChecker.run(this, code) { result.success(it) }
                    }
                    "forwardingIndicator" -> CallForwardIndicator.read(this) { result.success(it) }
                    // passive watch status for the tile (no USSD): Android's flag + what ForwardingWatch found
                    "forwardingWatchStatus" -> CallForwardIndicator.read(this) { flag ->
                        result.success(ForwardingWatch.status(this) + mapOf("flag" to flag)) }
                    "disableCallForwarding" -> CallForwardChecker.run(this, "##002#") { ForwardingWatch.markOff(this); result.success(it) }
                    "dialCode" -> {
                        val code = call.argument<String>("code") ?: ""
                        if (!allowedUssd(code)) { result.error("BAD_CODE", "USSD code not allowed", null) }
                        else {
                            startActivity(Intent(Intent.ACTION_DIAL, Uri.parse("tel:" + Uri.encode(code))))
                            result.success(true)
                        }
                    }
                    "auditApps" -> Thread {
                        // reading packages + usage events can take a second; keep the UI thread free
                        val r = try { AppAuditor.audit(this) } catch (e: Exception) { null }
                        // 13.2 verification on test phones: debug builds keep the last inventory (on the phone only)
                        if (r != null && (applicationInfo.flags and android.content.pm.ApplicationInfo.FLAG_DEBUGGABLE) != 0) try {
                            java.io.File(filesDir, "last-audit.json").writeText(org.json.JSONArray(r.map { org.json.JSONObject(it) }).toString())
                        } catch (e: Exception) { }
                        runOnUiThread { if (r != null) result.success(r) else result.error("AUDIT_FAILED", "app audit failed", null) }
                    }.start()
                    "hasUsageAccess" -> result.success(UsageAuditor.hasUsageAccess(this))
                    "openUsageAccessSettings" -> { UsageAuditor.openUsageAccessSettings(this); result.success(true) }
                    "usageAudit" -> Thread {
                        val r = try { UsageAuditor.selfLaunches(this) } catch (e: Exception) { emptyMap<String, Int>() }
                        runOnUiThread { result.success(r) }
                    }.start()
                    "isInstalled" -> result.success(try {
                        packageManager.getPackageInfo(call.argument<String>("package") ?: "", 0); true
                    } catch (e: Exception) { false })
                    "setBackgroundSession" -> {
                        BackgroundSession.save(this, call.argument<String>("apiBase") ?: "", call.argument<String>("token"),
                            call.argument<String>("refresh"),
                            call.argument<List<String>>("disabled") ?: emptyList(), call.argument<List<String>>("trusted") ?: emptyList())
                        // trusted sites apply to the website protection at once (not only at the next VPN start)
                        FraudVpnService.guard.trusted = (call.argument<List<String>>("trusted") ?: emptyList())
                            .map { it.lowercase().trim().trimEnd('.') }.filter { it.contains('.') }.toSet()
                        FraudVpnService.cache.clear()
                        result.success(true)
                    }
                    "clearBackgroundSession" -> { BackgroundSession.clear(this); result.success(true) }
                    "takeSharedText" ->{ val t = sharedText; sharedText = null; result.success(t) }
                    "takeBlockedSite" -> result.success(BlockedSite.take())
                    "takeOpenRequest" -> result.success(AccessGuard.takeOpenRequest())
                    "callShieldStatus" -> result.success(CallShield.status(this)) // 19.3
                    "callShieldSet" -> { CallShield.setSetting(this, call.argument<String>("key") ?: "", call.argument<Boolean>("on") ?: false); result.success(CallShield.status(this)) }
                    "accessScan" -> Thread {
                        val r = try { AccessGuard.scan(this).values.toList() } catch (e: Exception) { null }
                        runOnUiThread { if (r != null) result.success(r) else result.error("SCAN", "could not read apps", null) }
                    }.start()
                    "accessOpenFix" -> { AccessGuard.openFix(this, call.argument<String>("package") ?: "", call.argument<String>("kind") ?: ""); result.success(true) }
                    "takePendingEvents" -> result.success(AdNotificationListener.takePending(this))
                    "scanNewFiles" -> Thread {
                        // hashing big files must not block the UI thread (5.4.3)
                        val r = try { FileScanner.scanNew(this) } catch (e: Exception) { null }
                        runOnUiThread { if (r != null) result.success(r) else result.error("SCAN_FAILED", "file scan failed", null) }
                    }.start()
                    "deleteFile" -> result.success(FileScanner.delete(call.argument<String>("path") ?: ""))
                    "uninstallApp" -> {
                        val pkg = call.argument<String>("package") ?: ""
                        startActivity(Intent(Intent.ACTION_DELETE, Uri.parse("package:$pkg")))
                        result.success(true)
                    }
                    "composeSms" -> {
                        // 7.4: no SEND_SMS permission (Play-restricted): the SMS app opens, the user sends
                        val n = (call.argument<String>("number") ?: "").filter { it.isDigit() || it == '+' }
                        if (n.length < 10) result.success(false)
                        else try {
                            startActivity(Intent(Intent.ACTION_SENDTO, Uri.parse("smsto:$n"))
                                .putExtra("sms_body", call.argument<String>("body") ?: ""))
                            result.success(true)
                        } catch (e: Exception) { result.success(false) }
                    }
                    "canUseFullScreenAlerts" -> result.success(AlertNotifier.canUseFullScreen(this))
                    "openFullScreenAlertSettings" -> { AlertNotifier.openFullScreenSettings(this); result.success(true) }
                    "openUrl" -> {
                        val u = call.argument<String>("url") ?: ""
                        if (!u.startsWith("https://")) result.success(false) // never open other schemes from Dart
                        else try { startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(u))); result.success(true) }
                        catch (e: Exception) { result.success(false) }
                    }
                    "openApp" -> {
                        val pkg = call.argument<String>("package") ?: ""
                        val i = packageManager.getLaunchIntentForPackage(pkg)
                        if (i != null) { startActivity(i); result.success(true) } else result.success(false)
                    }
                    "showAlert" -> {
                        AlertNotifier.show(this, call.argument<String>("title") ?: "FraudShield",
                            call.argument<String>("body") ?: "", call.argument<Int>("id") ?: 1, kind = call.argument<String>("kind") ?: "")
                        result.success(true)
                    }
                    else -> if (!SafetyBridge.handle(this, call, result) && // Phase 15
                        !LeftoverBridge.handle(this, call, result) && // Phase 17
                        !CallGuardBridge.handle(this, call, result)) result.notImplemented() // Phase 16
                }
            } catch (e: Exception) {
                result.error("NATIVE_ERROR", e.message, null)
            }
        }
    }

    // 5.8: storage permission per Android version, see StorageAccess
    @Suppress("DEPRECATION")
    private val legacyStorage = arrayOf(Manifest.permission.READ_EXTERNAL_STORAGE, Manifest.permission.WRITE_EXTERNAL_STORAGE)

    private fun hasStorageAccess(): Boolean = StorageAccess.hasAccess(
        Build.VERSION.SDK_INT,
        Build.VERSION.SDK_INT >= StorageAccess.ALL_FILES_SDK && Environment.isExternalStorageManager(),
        checkSelfPermission(legacyStorage[0]) == PackageManager.PERMISSION_GRANTED,
        checkSelfPermission(legacyStorage[1]) == PackageManager.PERMISSION_GRANTED)

    private var storageAskedAt = 0L

    private fun requestStorageAccess() {
        when (StorageAccess.request(Build.VERSION.SDK_INT)) {
            StorageAccess.Request.ALL_FILES_SETTINGS -> startActivity(
                Intent(Settings.ACTION_MANAGE_APP_ALL_FILES_ACCESS_PERMISSION, Uri.parse("package:$packageName")))
            StorageAccess.Request.RUNTIME_PROMPT -> {
                storageAskedAt = android.os.SystemClock.elapsedRealtime()
                requestPermissions(legacyStorage, STORAGE_REQUEST)
            }
        }
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != STORAGE_REQUEST) return
        val granted = grantResults.isNotEmpty() && grantResults.all { it == PackageManager.PERMISSION_GRANTED }
        val elapsed = android.os.SystemClock.elapsedRealtime() - storageAskedAt
        if (StorageAccess.openAppSettingsInstead(granted, elapsed)) startActivity(
            Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.parse("package:$packageName")))
    }

    private companion object { const val STORAGE_REQUEST = 13; const val VPN_CONSENT = 4120; const val PICK_IMAGE = 4121 }

    /** Only MMI codes for querying/disabling forwarding. Prevents the bridge from dialing arbitrary USSD. */
    private fun allowedUssd(code: String) = code in setOf("*#21#", "*#67#", "*#61#", "*#62#", "*#002#", "##002#")

}
