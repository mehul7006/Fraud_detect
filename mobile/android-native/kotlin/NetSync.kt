package com.fraudshield.app

import android.content.Context
import android.net.ConnectivityManager
import android.net.Network
import android.net.NetworkCapabilities
import android.net.NetworkRequest
import org.json.JSONObject

/**
 * Offline-first: everything that runs on the phone keeps working without internet (call / forwarding / SMS-access
 * watch, on-phone site list, message model). What needs the server waits, and this catches up the moment a working
 * internet connection is back - also while the app is closed:
 *  - apps installed offline get their server check (fake app / privacy / ad-abuse)
 *  - links, new-device and login-code notices that could not be sent are sent now
 *  - site / ad-tracker / scam-number lists and the message model are refreshed
 *  - the app is told (prefs "back_at"), so it re-runs its own queues (links, files) and failed checks when opened
 * Registered by the always-running parts (notification listener, VPN service). At most one catch-up per 5 minutes.
 */
object NetSync {
    private const val PREFS = "fraudshield_netsync"
    const val KEY_BACK_AT = "back_at"
    private const val MIN_GAP_MS = 5 * 60_000L
    private const val PENDING_INSTALLS = "pending_installs"

    @Volatile private var registered = false
    @Volatile private var lastRun = 0L

    fun prefs(ctx: Context) = ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    fun register(ctx: Context) {
        if (registered) return
        val app = ctx.applicationContext
        try {
            val cm = app.getSystemService(ConnectivityManager::class.java)
            // a real (non-VPN) network that Android checked reaches the internet; FraudShield is outside its own VPN
            val req = NetworkRequest.Builder()
                .addCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET)
                .addCapability(NetworkCapabilities.NET_CAPABILITY_VALIDATED)
                .addCapability(NetworkCapabilities.NET_CAPABILITY_NOT_VPN)
                .build()
            cm.registerNetworkCallback(req, object : ConnectivityManager.NetworkCallback() {
                override fun onAvailable(network: Network) = trigger(app)
            })
            registered = true
        } catch (e: Exception) { android.util.Log.w("FraudShield", "net sync not registered: ${e.javaClass.simpleName}") }
    }

    private fun trigger(ctx: Context) {
        val now = System.currentTimeMillis()
        if (now - lastRun < MIN_GAP_MS) return
        lastRun = now
        Thread({ try { catchUp(ctx) } catch (e: Throwable) { android.util.Log.w("FraudShield", "net sync failed: ${e.javaClass.simpleName}") } },
            "fs-net-sync").start()
    }

    /**
     * Something is still waiting (an app check, a notice) although the internet is up - the server was down when it
     * came back. Retried from the 3-minute loop, at most once per 5 minutes; only the waiting items, not the lists.
     */
    fun retryIfWaiting(ctx: Context) {
        val now = System.currentTimeMillis()
        if (now - lastRun < MIN_GAP_MS) return
        val installs = prefs(ctx).getStringSet(PENDING_INSTALLS, emptySet())!!
        val events = ctx.getSharedPreferences(AdNotificationListener.PREFS, Context.MODE_PRIVATE).getString("pending", "[]") ?: "[]"
        if (installs.isEmpty() && events.length <= 2) return
        lastRun = now
        for (pkg in takePendingInstalls(ctx)) step("install check") { InstallWatcher.check(ctx, pkg, retry = true) }
        step("queued events") { resendQueuedEvents(ctx) }
    }

    /** Runs every catch-up step on its own (one failing must not stop the others). */
    fun catchUp(ctx: Context) {
        prefs(ctx).edit().putLong(KEY_BACK_AT, System.currentTimeMillis()).apply()
        val pending = takePendingInstalls(ctx)
        for (pkg in pending) step("install check") { InstallWatcher.check(ctx, pkg, retry = true) }
        step("queued events") { resendQueuedEvents(ctx) }
        step("site list") { FraudVpnService.syncBlocklist(ctx) }
        step("domain categories") { AppNetworkAnalyzer.sync(ctx) }
        step("message model") { ModelUpdater.sync(ctx) }
        step("ad list") { AdBlocker.sync(ctx) }
        step("call lists") { CallGuardStore.syncIfStale(ctx) }
        android.util.Log.i("FraudShield", "net sync: internet back, caught up (${pending.size} app checks)")
    }

    private inline fun step(name: String, block: () -> Unit) {
        try { block() } catch (e: Throwable) { android.util.Log.w("FraudShield", "net sync $name failed: ${e.javaClass.simpleName}") }
    }

    /**
     * Notices that could not reach the server while offline: sent again now. A notice that still fails goes back into
     * the queue (BackgroundScanner does that), and the app picks up the rest when it is opened.
     */
    private fun resendQueuedEvents(ctx: Context) {
        if (BackgroundSession.appInForeground) return // the open app drains the queue itself (every 15 s)
        val events = AdNotificationListener.takePending(ctx)
        val back: (JSONObject) -> Unit = { AdNotificationListener.queueEvent(ctx, it) }
        for (e in events) {
            val handled = when (e["kind"]) {
                "LINK" -> BackgroundScanner.onLink(ctx, e["url"] ?: continue, e["pkg"] ?: "", back)
                "NEW_DEVICE" -> BackgroundScanner.onNewDevice(ctx, e["app"] ?: continue, back, alert = false) // already alerted
                "LOGIN_CODE" -> BackgroundScanner.onLoginCode(ctx, e["app"] ?: continue, back, alert = false)
                else -> false
            }
            if (!handled) back(JSONObject(e as Map<*, *>)) // anything else is for the app: keep it
        }
    }

    // ---- apps installed while the server could not be reached (InstallWatcher) ----
    @Synchronized fun addPendingInstall(ctx: Context, pkg: String) {
        val s = prefs(ctx).getStringSet(PENDING_INSTALLS, emptySet())!!.toMutableSet()
        if (s.size < 100 && s.add(pkg)) prefs(ctx).edit().putStringSet(PENDING_INSTALLS, s).apply()
    }

    @Synchronized fun takePendingInstalls(ctx: Context): Set<String> {
        val s = prefs(ctx).getStringSet(PENDING_INSTALLS, emptySet())!!.toSet()
        if (s.isNotEmpty()) prefs(ctx).edit().remove(PENDING_INSTALLS).apply()
        return s
    }
}
