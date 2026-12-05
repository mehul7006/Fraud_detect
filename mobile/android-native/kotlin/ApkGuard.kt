package com.fraudshield.app

import android.app.AppOpsManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.ApplicationInfo
import android.content.pm.PackageManager
import android.media.MediaScannerConnection
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.os.FileObserver
import android.os.Handler
import android.os.HandlerThread
import android.provider.Settings
import org.json.JSONObject
import java.io.File
import java.io.FileInputStream
import java.nio.file.Files
import java.util.zip.ZipFile

/**
 * Owner request 2026-12-01 - stop app files (APK) and sideloaded apps:
 *  1. Watches the folders where chat apps / browsers / Bluetooth put received files. An installer file (APK, APK
 *     bundle, or a ZIP / renamed file with an APK inside) is moved out of shared storage into FraudShield's private
 *     folder within about a second - from WhatsApp it then cannot be opened, so it cannot be installed. Saved contact or
 *     not makes no difference (a hacked friend's WhatsApp sends the same file). Kept 7 days, then deleted.
 *  2. An app installed from outside an app store after this protection started: its internet is cut at once (AppFirewall,
 *     the on-device VPN), the uninstall dialog opens and the alert stays until it is gone. If the owner ignores it the
 *     internet stays off; only the owner can allow it again in FraudShield.
 *  3. When such an app is uninstalled: its leftover files (ownership index, MediaStore, folders named after it) and its
 *     installer files are deleted without asking - the owner asked for exactly that.
 *  4. Which apps may install other apps ("Install unknown apps")? WhatsApp / browsers / file managers with it ON are
 *     shown with a tap that opens the switch.
 * Limits (Android, no app can do more): FraudShield cannot stop WhatsApp downloading the file or block the system
 * installer itself; a file in a folder Android does not let it see is not caught; an app that talks to fixed IP addresses
 * is not stopped by the DNS block (AppFirewall).
 */
object ApkGuard {
    private const val TAG = "FraudShieldApk"
    private const val PREFS = "fraudshield_apkguard"
    private const val KEY_SINCE = "since"
    private const val KEY_BLOCKED_APPS = "blocked_apps"
    private const val KEY_LAST_INSTALL_SWEEP = "last_install_sweep"
    const val ACTION_DELETE_FILE = "com.fraudshield.app.APK_DELETE"

    private val thread by lazy { HandlerThread("fs-apkguard").apply { start() } }
    private val handler by lazy { Handler(thread.looper) }
    private val observers = HashMap<String, FileObserver>() // strong refs: a collected FileObserver stops watching
    private val checked = HashMap<String, Long>()            // path -> length+mtime already judged harmless
    @Volatile private var app: Context? = null
    private val seq = java.util.concurrent.atomic.AtomicInteger()

    fun prefs(ctx: Context) = ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    /** Owner switches (Blocked apps & files screen). All on by default. */
    val SETTINGS = listOf("files", "apps", "popup", "links")
    fun isOn(ctx: Context, key: String) = prefs(ctx).getBoolean("set_$key", true)
    fun setOn(ctx: Context, key: String, on: Boolean) {
        require(key in SETTINGS)
        prefs(ctx).edit().putBoolean("set_$key", on).apply()
        if (key == "files") { val c = ctx.applicationContext; handler.post { rewatch(c); if (on) sweepFiles(c) } }
    }

    private fun hasAllFiles(): Boolean = if (Build.VERSION.SDK_INT >= 30) Environment.isExternalStorageManager() else true

    /** Received-file folders (source label for the alert). */
    fun roots(): List<Pair<File, String>> {
        val ext = Environment.getExternalStorageDirectory()
        return listOf(
            "Download" to "Downloads",
            "Android/media/com.whatsapp/WhatsApp/Media/WhatsApp Documents" to "WhatsApp",
            "WhatsApp/Media/WhatsApp Documents" to "WhatsApp",
            "Android/media/com.whatsapp.w4b/WhatsApp Business/Media/WhatsApp Business Documents" to "WhatsApp Business",
            "WhatsApp Business/Media/WhatsApp Business Documents" to "WhatsApp Business",
            "Android/media/org.telegram.messenger/Telegram" to "Telegram",
            "Telegram" to "Telegram",
            "Bluetooth" to "Bluetooth",
            "ShareMe" to "ShareMe",
            "Documents" to "Documents",
        ).map { (p, s) -> File(ext, p) to s }
    }

    /** Each root and its folders two levels down (WhatsApp Documents/Sent, Download/Telegram ...). */
    private fun watchDirs(): List<Pair<File, String>> {
        val out = mutableListOf<Pair<File, String>>()
        fun add(d: File, src: String, depth: Int) {
            if (out.size >= 300 || !d.isDirectory || Files.isSymbolicLink(d.toPath())) return
            out.add(d to src)
            if (depth < 2) d.listFiles()?.filter { it.isDirectory && it.name != ".thumbnails" }?.forEach { add(it, src, depth + 1) }
        }
        for ((d, s) in roots()) add(d, s, 0)
        return out
    }

    /** Started by the long-running parts (VPN service, notification listener, health job). Safe to call often. */
    fun start(ctx: Context) {
        val c = ctx.applicationContext
        app = c
        val p = prefs(c)
        if (p.getLong(KEY_SINCE, 0) == 0L) p.edit().putLong(KEY_SINCE, System.currentTimeMillis()).apply()
        handler.post { rewatch(c); sweepFiles(c) }
    }

    @Synchronized private fun rewatch(ctx: Context) {
        if (!isOn(ctx, "files")) { observers.values.forEach { it.stopWatching() }; observers.clear(); return } // owner switched it off
        if (!hasAllFiles()) { android.util.Log.w(TAG, "no all-files access - app files are not watched"); return }
        val want = watchDirs().associate { it.first.absolutePath to it.second }
        (observers.keys - want.keys).forEach { observers.remove(it)?.stopWatching() }
        for ((path, src) in want) {
            if (path in observers) continue
            val dir = File(path)
            @Suppress("DEPRECATION")
            val o = object : FileObserver(path, CLOSE_WRITE or MOVED_TO or CREATE) {
                override fun onEvent(event: Int, name: String?) {
                    if (name == null) return
                    val f = File(dir, name)
                    if (event and CREATE != 0 && f.isDirectory) { handler.postDelayed({ rewatch(ctx) }, 300); return }
                    // a finished file: judge it now; a created one: once it stops growing (some apps never "close" it)
                    val done = event and (CLOSE_WRITE or MOVED_TO) != 0
                    handler.postDelayed({ judge(ctx, f, src, finished = done) }, if (done) 100 else 1500)
                }
            }
            o.startWatching()
            observers[path] = o
        }
        android.util.Log.i(TAG, "watching ${observers.size} folders")
    }

    /** Fallback for anything the watcher missed (phone restarted, folder made later): looks at every watched folder. */
    @Synchronized fun sweepFiles(ctx: Context): Int {
        if (!hasAllFiles() || !isOn(ctx, "files")) return 0
        val found = mutableListOf<Found>()
        for ((d, src) in watchDirs()) d.listFiles()?.forEach { f -> if (f.isFile) judge(ctx, f, src, finished = false, alert = false)?.let(found::add) }
        // one alert for a sweep, however many files (device 2026-12-01: 17 old APKs gave 17 pop-ups)
        when (found.size) { 0 -> Unit; 1 -> alertOne(ctx, found[0]); else -> alertMany(ctx, found) }
        purgeOld(ctx)
        return found.size
    }

    private data class Found(val id: String, val name: String, val source: String, val app: String?, val gone: Boolean, val kept: Boolean)

    /** Chat-app notification arrived (a file may follow): look again in a moment, in case the watcher is not allowed. */
    fun soon(ctx: Context) {
        val c = ctx.applicationContext
        for (ms in longArrayOf(2_000, 8_000, 30_000)) handler.postDelayed({ sweepFiles(c) }, ms)
    }

    /** Non-null when [f] was an installer (taken out of reach if possible). One file at a time: the folder watcher,
     *  the sweeps and the health job must never handle the same file together (device 2026-12-01: double alerts). */
    @Synchronized private fun judge(ctx: Context, f: File, src: String, finished: Boolean, tries: Int = 0, alert: Boolean = true): Found? {
        try {
            if (!isOn(ctx, "files") || !f.isFile || ApkGuardLogic.isPartial(f.name) || Files.isSymbolicLink(f.toPath())) return null
            if (!finished && tries < 20 && System.currentTimeMillis() - f.lastModified() < 1500) { // still being written
                handler.postDelayed({ judge(ctx, f, src, finished, tries + 1) }, 1500); return null
            }
            val stamp = f.length() * 31 + f.lastModified()
            if (checked[f.absolutePath] == stamp) return null
            if (!isInstaller(f)) { if (checked.size > 5000) checked.clear(); checked[f.absolutePath] = stamp; return null }
            // owner request 2026-12-05: a file a TRUSTED chat just sent (its name was in that chat's notification) stays
            // where it is - only a known malware sample (server: MALICIOUS, e.g. a known fingerprint or "x.pdf.apk")
            // is still taken out. Checked off the watcher thread; offline = left alone (the owner trusts the sender).
            if (LinkTrust.isTrustedFile(ctx, f.name)) {
                checked[f.absolutePath] = stamp
                Thread { trustedFileCheck(ctx, f, src, alert) }.start()
                return null
            }
            return quarantine(ctx, f, src).also { if (alert) alertOne(ctx, it) }
        } catch (e: Exception) { android.util.Log.w(TAG, "judge failed: ${e.javaClass.simpleName}"); return null }
    }

    /** A trusted chat's file: asks the server about its fingerprint; only MALICIOUS (known malware / disguised name)
     *  takes it out. Logged without the file name. */
    private fun trustedFileCheck(ctx: Context, f: File, src: String, alert: Boolean) {
        val verdict = try {
            val (code, body) = BackgroundScanner.request(ctx, "/scan/file", org.json.JSONObject()
                .put("sha256", FileScanner.sha256(f)).put("fileName", f.name).put("sizeBytes", f.length()).put("sourceApp", src).put("trustedChat", true))
            if (code == 200 && body != null) org.json.JSONObject(body).optString("verdict") else null
        } catch (e: Exception) { null }
        android.util.Log.i(TAG, "file from a trusted chat: server verdict=${verdict ?: "none (offline)"}")
        if (verdict == "MALICIOUS" && f.isFile) synchronized(this) {
            val x = quarantine(ctx, f, src)
            if (alert) alertOne(ctx, x)
        }
    }

    fun isInstaller(f: File): Boolean {
        if (ApkGuardLogic.hasInstallerExtension(f.name)) return true
        if (f.length() < 22) return false
        val head = ByteArray(4)
        FileInputStream(f).use { if (it.read(head) < 4) return false }
        if (!ApkGuardLogic.isZipMagic(head)) return false
        return try { ZipFile(f).use { z -> ApkGuardLogic.zipLooksLikeInstaller(z.entries().asSequence().map { it.name }.take(20_000)) } }
        catch (e: Exception) { false }
    }

    private fun quarantine(ctx: Context, f: File, src: String): Found {
        val pm = ctx.packageManager
        val info = try { pm.getPackageArchiveInfo(f.path, 0) } catch (e: Exception) { null }
        val appName = info?.applicationInfo?.let { ai -> ai.sourceDir = f.path; ai.publicSourceDir = f.path; try { ai.loadLabel(pm).toString() } catch (e: Exception) { null } }
        val dir = File(ctx.filesDir, "quarantine").apply { mkdirs() }
        // unique even within one millisecond (first build: two checks shared a name and one deleted the other's copy)
        val id = "${System.currentTimeMillis()}_${seq.incrementAndGet()}_${Integer.toHexString(f.absolutePath.hashCode())}"
        require(!File(dir, "$id.bin").exists())
        val dest = File(dir, "$id.bin")
        val moved = f.renameTo(dest) || (try { f.copyTo(dest, overwrite = true); f.delete() || run { dest.delete(); false } } catch (e: Exception) { dest.delete(); false })
        val gone = moved || f.delete()
        try { MediaScannerConnection.scanFile(ctx, arrayOf(f.absolutePath), null, null) } catch (_: Exception) { } // galleries / file managers forget it
        if (moved) prefs(ctx).edit().putString("q:$id", JSONObject().put("name", f.name).put("from", f.absolutePath).put("source", src)
            .put("pkg", info?.packageName ?: "").put("app", appName ?: "").put("at", System.currentTimeMillis()).toString()).apply()
        android.util.Log.i(TAG, "installer file from $src ${if (gone) "removed" else "could NOT be removed"} (pkg=${info?.packageName ?: "?"})")
        return Found(id, f.name, src, appName, gone, moved)
    }

    private fun alertOne(ctx: Context, x: Found) {
        val hi = CallNotifier.hindi()
        val what = if (x.app != null) "\"${x.name}\" (app: ${x.app})" else "\"${x.name}\""
        val title = if (!x.gone) (if (hi) "ख़तरनाक ऐप फ़ाइल - इसे न खोलें" else "Dangerous app file - do not open it")
            else if (hi) "${x.source} से आई ऐप फ़ाइल रोकी गई" else "Blocked an app file from ${x.source}"
        val body = if (!x.gone) (if (hi) "$what आपके फ़ोन पर ऐप इंस्टॉल कर सकती है। FraudShield इसे हटा नहीं सका - इसे न खोलें, डिलीट करें।"
                                 else "$what can install an app on your phone. FraudShield could not remove it - do not open it, delete it.")
            else if (hi) "$what आपके फ़ोन पर ऐप इंस्टॉल कर सकती थी। FraudShield ने इसे हटा दिया, अब यह खुल नहीं सकती। ठग ऐसी फ़ाइल भेजकर फ़ोन पर कब्ज़ा करते हैं - जान-पहचान वाले के हैक हुए WhatsApp से भी।"
            else "$what could install an app on your phone. FraudShield removed it, so it cannot be opened. Scammers take over phones with such files - also from a known contact whose WhatsApp was hacked."
        val del = PendingIntent.getBroadcast(ctx, x.id.hashCode(), Intent(ctx, ApkGuardReceiver::class.java).setAction(ACTION_DELETE_FILE).putExtra("id", x.id),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
        AlertNotifier.show(ctx, title, body, ("apkfile:${x.id}").hashCode(), kind = "dangerousFile",
            actions = if (x.kept) listOf((if (hi) "अभी पूरी तरह मिटाएँ" else "Delete for good now") to del) else emptyList())
    }

    private fun alertMany(ctx: Context, all: List<Found>) {
        val hi = CallNotifier.hindi()
        val names = all.take(6).joinToString(", ") { it.name } + if (all.size > 6) " …" else ""
        val left = all.count { !it.gone }
        AlertNotifier.show(ctx,
            if (hi) "${all.size} ऐप फ़ाइलें रोकी गईं" else "Blocked ${all.size} app files",
            (if (hi) "ये फ़ाइलें आपके फ़ोन पर ऐप इंस्टॉल कर सकती थीं: $names. FraudShield ने इन्हें हटा दिया (7 दिन सुरक्षित रखी जाएँगी)।"
             else "These files could install apps on your phone: $names. FraudShield removed them (kept safe for 7 days).") +
                (if (left > 0) (if (hi) " $left को हटाया नहीं जा सका - उन्हें न खोलें।" else " $left could not be removed - do not open them.") else ""),
            "apkfiles:sweep".hashCode(), kind = "dangerousFile")
    }

    /** Owner trusts a quarantined file (e.g. their own test build): put it back where it was. */
    @Synchronized fun restore(ctx: Context, id: String): Boolean {
        val meta = quarantined(ctx).firstOrNull { it.optString("id") == id } ?: return false
        val src = File(File(ctx.filesDir, "quarantine"), "$id.bin")
        val to = File(meta.getString("from"))
        if (!src.isFile || to.exists()) return false
        return try {
            to.parentFile?.mkdirs(); src.copyTo(to); src.delete()
            prefs(ctx).edit().remove("q:$id").apply()
            checked[to.absolutePath] = to.length() * 31 + to.lastModified() // not taken again at once
            MediaScannerConnection.scanFile(ctx, arrayOf(to.absolutePath), null, null)
            true
        } catch (e: Exception) { false }
    }

    /** Records whose file is missing are dropped (the double-handling bug of the first build left some). */
    fun tidy(ctx: Context): Int {
        val dir = File(ctx.filesDir, "quarantine")
        val bad = quarantined(ctx).filter { !File(dir, "${it.getString("id")}.bin").isFile }
        val nm = ctx.getSystemService(Context.NOTIFICATION_SERVICE) as android.app.NotificationManager
        bad.forEach { prefs(ctx).edit().remove("q:${it.getString("id")}").apply(); nm.cancel(("apkfile:${it.getString("id")}").hashCode()) }
        // many single-file alerts on screen -> one summary
        val good = quarantined(ctx)
        val shown = try { nm.activeNotifications.map { it.id }.toSet() } catch (e: Exception) { emptySet() }
        val single = good.filter { ("apkfile:${it.getString("id")}").hashCode() in shown }
        if (single.size > 1) {
            single.forEach { nm.cancel(("apkfile:${it.getString("id")}").hashCode()) }
            alertMany(ctx, good.map { Found(it.getString("id"), it.optString("name"), it.optString("source"), it.optString("app").ifBlank { null }, true, true) })
        }
        return bad.size
    }

    fun deleteQuarantined(ctx: Context, id: String) {
        File(File(ctx.filesDir, "quarantine"), "$id.bin").delete()
        prefs(ctx).edit().remove("q:$id").apply()
    }

    fun quarantined(ctx: Context): List<JSONObject> = prefs(ctx).all.filterKeys { it.startsWith("q:") }
        .mapNotNull { (k, v) -> runCatching { JSONObject(v as String).put("id", k.removePrefix("q:")) }.getOrNull() }

    private fun purgeOld(ctx: Context) {
        val now = System.currentTimeMillis()
        quarantined(ctx).filter { now - it.optLong("at") > ApkGuardLogic.KEEP_MS }.forEach { deleteQuarantined(ctx, it.getString("id")) }
    }

    // ---------------- sideloaded apps ----------------

    private fun installer(pm: PackageManager, pkg: String): String? = try {
        if (Build.VERSION.SDK_INT >= 30) pm.getInstallSourceInfo(pkg).installingPackageName
        else @Suppress("DEPRECATION") pm.getInstallerPackageName(pkg)
    } catch (e: Exception) { null }

    /** InstallWatcher, PACKAGE_ADDED (first install). Runs before the slower server check. */
    fun onInstalled(ctx: Context, pkg: String): Boolean {
        val pm = ctx.packageManager
        val pi = try { pm.getPackageInfo(pkg, 0) } catch (e: Exception) { return false }
        val ai = pi.applicationInfo ?: return false
        val isSystem = ai.flags and ApplicationInfo.FLAG_SYSTEM != 0
        val since = prefs(ctx).getLong(KEY_SINCE, 0)
        if (!isOn(ctx, "apps")) return false
        if (!ApkGuardLogic.blockNewInstall(pkg, ctx.packageName, isSystem, installer(pm, pkg), pi.firstInstallTime, since)) return false
        block(ctx, pkg, ai.loadLabel(pm).toString(), "it was installed from outside an app store", REASON_SIDELOADED, installer(pm, pkg))
        return true
    }

    /** InstallWatcher: the server called a store app dangerous. */
    fun onDangerous(ctx: Context, pkg: String, label: String, reason: String) {
        if (pkg in blockedApps(ctx)) return
        block(ctx, pkg, label, reason, REASON_DANGEROUS, null)
    }

    fun blockedApps(ctx: Context): Set<String> = prefs(ctx).getStringSet(KEY_BLOCKED_APPS, emptySet())!!.toSet()

    const val REASON_SIDELOADED = "SIDELOADED"
    const val REASON_DANGEROUS = "DANGEROUS"

    private fun block(ctx: Context, pkg: String, label: String, why: String, reason: String, from: String?) {
        prefs(ctx).edit().putStringSet(KEY_BLOCKED_APPS, blockedApps(ctx) + pkg).putString("label:$pkg", label)
            .putString("why:$pkg", reason).putLong("at:$pkg", System.currentTimeMillis()).putString("installer:$pkg", from ?: "").apply()
        AppFirewall.setBlocked(ctx, pkg, true) // internet off before it can phone home
        android.util.Log.i(TAG, "new app blocked: internet off, uninstall asked (sideloaded or dangerous)")
        remind(ctx, pkg, label, why)
        if (isOn(ctx, "popup")) openUninstall(ctx, pkg)
        handler.post { // slower work after the user already sees the dialog
            try { LeftoverIndex.get(ctx).putLabel(pkg, label) } catch (_: Exception) { }
            try { removeInstallersOf(ctx, pkg) } catch (_: Exception) { } // its installer file: out of reach as well
        }
    }

    fun uninstallIntent(pkg: String): Intent =
        Intent(Intent.ACTION_DELETE, Uri.parse("package:$pkg")).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)

    /** The system "Uninstall?" dialog right away (Android allows it: FraudShield may draw over other apps). */
    fun openUninstall(ctx: Context, pkg: String) {
        try { ctx.startActivity(uninstallIntent(pkg)) } catch (e: Exception) { android.util.Log.w(TAG, "uninstall dialog not opened: ${e.javaClass.simpleName}") }
    }

    /** The alert with an Uninstall button; shown again by [keepReminding] while the app is on the phone. */
    fun remind(ctx: Context, pkg: String, label: String, why: String = "it was installed from outside an app store") {
        val hi = CallNotifier.hindi()
        val un = PendingIntent.getActivity(ctx, ("uninstall:$pkg").hashCode(), uninstallIntent(pkg), PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
        val title = if (hi) "$label का इंटरनेट बंद किया - इसे हटाएँ" else "$label is cut off from the internet - uninstall it"
        val body = if (hi) "$label बाहर से इंस्टॉल हुआ ऐप है। FraudShield ने इसका इंटरनेट बंद कर दिया है। अगर आपने इसे खुद जान-बूझकर इंस्टॉल नहीं किया, तो अभी हटाएँ - हटाने पर इसकी बची फ़ाइलें भी मिटा दी जाएँगी।"
            else "FraudShield cut $label off from the internet because $why. If you did not mean to install it, uninstall it now - its leftover files are deleted too. Its internet stays off until you allow it in FraudShield."
        AlertNotifier.show(ctx, title, body, ("blockedapp:$pkg").hashCode(), kind = "dangerousApp", open = un,
            actions = listOf((if (hi) "हटाएँ (अनइंस्टॉल)" else "Uninstall") to un)) // swiped away -> back with the next health check
    }

    /** Owner allowed the app in FraudShield (app details -> internet on): stop treating it as blocked. */
    fun release(ctx: Context, pkg: String) {
        if (pkg !in blockedApps(ctx)) return
        prefs(ctx).edit().putStringSet(KEY_BLOCKED_APPS, blockedApps(ctx) - pkg).apply()
        (ctx.getSystemService(Context.NOTIFICATION_SERVICE) as android.app.NotificationManager).cancel(("blockedapp:$pkg").hashCode())
    }

    /** Health job: a blocked app that is still installed keeps its alert (re-shown if it was cleared) and its block. */
    fun keepReminding(ctx: Context): Int {
        val nm = ctx.getSystemService(Context.NOTIFICATION_SERVICE) as android.app.NotificationManager
        val showing = try { nm.activeNotifications.map { it.id }.toSet() } catch (e: Exception) { emptySet() }
        var n = 0
        for (pkg in blockedApps(ctx)) {
            if (!LeftoverFinder.isInstalled(ctx, pkg)) continue
            if (pkg !in AppFirewall.blocked(ctx)) { release(ctx, pkg); continue } // the owner allowed it in FraudShield
            n++
            // what it writes is recorded while it is here (after removal Android forgets whose files they were)
            try { LeftoverIndex.get(ctx).refreshIfStale(ctx, maxAgeMs = 10 * 60_000L) } catch (_: Exception) { }
            if (("blockedapp:$pkg").hashCode() !in showing) remind(ctx, pkg, prefs(ctx).getString("label:$pkg", pkg)!!)
        }
        return n
    }

    /** Installed while FraudShield was not running (no PACKAGE_ADDED seen): catch up. */
    fun sweepInstalls(ctx: Context): Int {
        val p = prefs(ctx)
        val since = p.getLong(KEY_SINCE, 0)
        if (since == 0L) return 0
        val last = maxOf(since, p.getLong(KEY_LAST_INSTALL_SWEEP, 0))
        val now = System.currentTimeMillis()
        var n = 0
        @Suppress("DEPRECATION")
        for (pi in ctx.packageManager.getInstalledPackages(0)) {
            if (pi.firstInstallTime < last || pi.packageName in blockedApps(ctx)) continue
            if (onInstalled(ctx, pi.packageName)) n++
        }
        p.edit().putLong(KEY_LAST_INSTALL_SWEEP, now).apply()
        return n
    }

    /** InstallWatcher, PACKAGE_FULLY_REMOVED. True when it was one of ours: everything it left is deleted. */
    fun onRemoved(ctx: Context, pkg: String): Boolean {
        if (pkg !in blockedApps(ctx)) return false
        val label = prefs(ctx).getString("label:$pkg", null) ?: pkg
        prefs(ctx).edit().putStringSet(KEY_BLOCKED_APPS, blockedApps(ctx) - pkg).remove("label:$pkg").apply()
        (ctx.getSystemService(Context.NOTIFICATION_SERVICE) as android.app.NotificationManager).cancel(("blockedapp:$pkg").hashCode())
        WarnScheduler.stop(ctx, pkg, ignore = false)
        // Security review 2026-12-03: delete automatically ONLY the files Android's MediaStore recorded as created by
        // this app (ownership index, never folders). Folders that merely carry its NAME could be the owner's own
        // ("Aadhaar", "Bills" - an attacker picks the app's name) -> they go to the normal "tap to review" flow below.
        val owned = try { LeftoverIndex.get(ctx).owned(pkg).filter { !it.second }.map { it.first } } catch (e: Exception) { emptyList() }
        val plan = LeftoverCleaner.plan(ctx, owned, pkg, allDirect = true)
        val files = LeftoverCleaner.deleteDirect(plan)
        val apks = try { removeInstallersOf(ctx, pkg) } catch (e: Exception) { 0 }
        try { LeftoverFinder.onRemoved(ctx, pkg) } catch (_: Exception) { } // anything else: the owner reviews it
        android.util.Log.i(TAG, "blocked app removed: $files leftover file(s) deleted, ${plan.refused.size} refused, $apks installer(s)")
        val hi = CallNotifier.hindi()
        AlertNotifier.show(ctx, if (hi) "$label हटा दिया गया" else "$label is removed",
            if (hi) "इसकी $files बची फ़ाइलें और ${apks} इंस्टॉलर फ़ाइल भी मिटा दी गईं।" else "$files leftover file(s) and $apks installer file(s) of it were deleted too.",
            ("blockedapp-gone:$pkg").hashCode(), kind = "cleanup")
        return true
    }

    /** Installer files of [pkg] in the received-file folders and Download (any depth): quarantined. */
    private fun removeInstallersOf(ctx: Context, pkg: String): Int {
        if (!hasAllFiles()) return 0
        val pm = ctx.packageManager
        var n = 0
        val dirs = roots().map { it.first } + File(Environment.getExternalStorageDirectory(), "Download")
        for (d in dirs.distinct()) {
            d.walkTopDown().maxDepth(4).onEnter { !Files.isSymbolicLink(it.toPath()) }.filter { it.isFile && ApkGuardLogic.hasInstallerExtension(it.name) }.forEach { f ->
                val p = try { pm.getPackageArchiveInfo(f.path, 0)?.packageName } catch (e: Exception) { null }
                if (p == pkg) { quarantine(ctx, f, "Download"); n++ }
            }
        }
        return n
    }

    // ---------------- "Install unknown apps" ----------------

    /** Apps (from the risky list) that are allowed to install other apps right now. */
    fun installAllowed(ctx: Context): List<Pair<String, String>> {
        val pm = ctx.packageManager
        val aom = ctx.getSystemService(Context.APP_OPS_SERVICE) as AppOpsManager
        return ApkGuardLogic.RISKY_SOURCES.mapNotNull { (pkg, name) ->
            val uid = try { pm.getApplicationInfo(pkg, 0).uid } catch (e: Exception) { return@mapNotNull null }
            val mode = try {
                if (Build.VERSION.SDK_INT >= 29) aom.unsafeCheckOpNoThrow("android:request_install_packages", uid, pkg)
                else @Suppress("DEPRECATION") aom.checkOpNoThrow("android:request_install_packages", uid, pkg)
            } catch (e: Exception) { AppOpsManager.MODE_DEFAULT }
            if (mode == AppOpsManager.MODE_ALLOWED) pkg to name else null
        }
    }

    /** The "Install unknown apps" switch of one app. */
    fun unknownSourcesIntent(pkg: String): Intent =
        Intent(Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES, Uri.parse("package:$pkg")).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)

    /** Health job: one alert per app that can install apps (again after 7 days while it stays on). */
    fun checkInstallSources(ctx: Context): Int {
        val p = prefs(ctx)
        val now = System.currentTimeMillis()
        val on = installAllowed(ctx)
        val hi = CallNotifier.hindi()
        for ((pkg, name) in on) {
            if (now - p.getLong("src_warned:$pkg", 0) < 7L * 24 * 3600 * 1000) continue
            val open = PendingIntent.getActivity(ctx, ("unknownsrc:$pkg").hashCode(), unknownSourcesIntent(pkg),
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
            AlertNotifier.show(ctx,
                if (hi) "$name से ऐप इंस्टॉल हो सकते हैं - इसे बंद करें" else "$name can install apps - turn it off",
                if (hi) "$name के लिए \"अज्ञात ऐप इंस्टॉल करें\" चालू है। चैट में आई एक फ़ाइल पर टैप से ठग का ऐप इंस्टॉल हो सकता है। टैप करें और स्विच बंद करें।"
                else "\"Install unknown apps\" is ON for $name: one tap on a file sent in a chat can install a scammer's app. Tap and switch it off.",
                ("unknownsrc:$pkg").hashCode(), kind = "appAccess", open = open,
                actions = listOf((if (hi) "बंद करें" else "Turn off") to open))
            p.edit().putLong("src_warned:$pkg", now).apply()
        }
        on.map { it.first }.let { still -> p.all.keys.filter { it.startsWith("src_warned:") && it.removePrefix("src_warned:") !in still }
            .forEach { p.edit().remove(it).apply() } } // switched off: warn again if it is ever switched back on
        return on.size
    }

    // ---------------- the "Blocked apps & files" screen ----------------

    /** Everything the screen shows, in one call. */
    fun overview(ctx: Context): Map<String, Any?> {
        val pm = ctx.packageManager
        val dir = File(ctx.filesDir, "quarantine")
        val now = System.currentTimeMillis()
        val files = quarantined(ctx).map { q ->
            val id = q.getString("id")
            mapOf("id" to id, "name" to q.optString("name"), "source" to q.optString("source"), "pkg" to q.optString("pkg"),
                "app" to q.optString("app"), "at" to q.optLong("at"), "size" to File(dir, "$id.bin").length(),
                "daysLeft" to ((ApkGuardLogic.KEEP_MS - (now - q.optLong("at"))) / (24 * 3600 * 1000L)).coerceAtLeast(0))
        }.sortedByDescending { it["at"] as Long }
        val p = prefs(ctx)
        val guardApps = blockedApps(ctx)
        val apps = (AppFirewall.blocked(ctx) + guardApps).distinct().mapNotNull { pkg ->
            val installed = LeftoverFinder.isInstalled(ctx, pkg)
            if (!installed && pkg !in guardApps) return@mapNotNull null
            val ai = try { pm.getApplicationInfo(pkg, 0) } catch (e: Exception) { null }
            val first = try { pm.getPackageInfo(pkg, 0).firstInstallTime } catch (e: Exception) { 0L }
            mapOf("pkg" to pkg, "label" to (ai?.loadLabel(pm)?.toString() ?: p.getString("label:$pkg", pkg)),
                "installed" to installed, "internetBlocked" to (pkg in AppFirewall.blocked(ctx)),
                "reason" to (if (pkg in guardApps) p.getString("why:$pkg", REASON_SIDELOADED) else "USER"),
                "at" to (p.getLong("at:$pkg", 0L).takeIf { it > 0 } ?: first),
                "installer" to (p.getString("installer:$pkg", null)?.ifBlank { null } ?: installer(pm, pkg) ?: ""))
        }
        val allowed = installAllowed(ctx).map { it.first }.toSet()
        val sources = ApkGuardLogic.RISKY_SOURCES.mapNotNull { (pkg, name) ->
            if (!LeftoverFinder.isInstalled(ctx, pkg)) null else mapOf("pkg" to pkg, "name" to name, "allowed" to (pkg in allowed))
        }
        return mapOf("settings" to SETTINGS.associateWith { isOn(ctx, it) }, "watching" to observers.size, "allFiles" to hasAllFiles(),
            "since" to p.getLong(KEY_SINCE, 0), "files" to files, "apps" to apps, "sources" to sources)
    }

    /** Owner re-blocks an app they had allowed. */
    fun blockAgain(ctx: Context, pkg: String) = AppFirewall.setBlocked(ctx, pkg, true)

    fun deleteAllQuarantined(ctx: Context): Int = quarantined(ctx).onEach { deleteQuarantined(ctx, it.getString("id")) }.size

    /** "Check now": folders + new apps + install switches. */
    fun checkNow(ctx: Context): Map<String, Int> {
        start(ctx)
        return mapOf("files" to sweepFiles(ctx), "apps" to sweepInstalls(ctx), "canInstall" to installAllowed(ctx).size)
    }

    /** Debug / health summary (no file names, no paths). */
    fun status(ctx: Context): String = "watching=${observers.size} allFiles=${hasAllFiles()} quarantined=${quarantined(ctx).size} " +
        "blockedApps=${blockedApps(ctx).size} installAllowed=${installAllowed(ctx).map { it.second }}"
}

/** "Delete for good now" on the blocked-file alert. */
class ApkGuardReceiver : android.content.BroadcastReceiver() {
    override fun onReceive(ctx: Context, intent: Intent) {
        if (intent.action != ApkGuard.ACTION_DELETE_FILE) return
        val id = intent.getStringExtra("id") ?: return
        ApkGuard.deleteQuarantined(ctx, id)
        (ctx.getSystemService(Context.NOTIFICATION_SERVICE) as android.app.NotificationManager).cancel(("apkfile:$id").hashCode())
    }
}
