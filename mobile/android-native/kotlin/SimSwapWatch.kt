package com.fraudshield.app

import android.Manifest
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.PackageManager
import android.net.ConnectivityManager
import android.net.NetworkCapabilities
import android.provider.Settings
import android.telephony.ServiceState
import android.telephony.SubscriptionManager
import android.telephony.TelephonyManager
import org.json.JSONArray
import org.json.JSONObject
import java.security.MessageDigest

/**
 * 20.1: reads one id per active SIM subscription (hash of subscription id + MCC-MNC - never the ICCID or the number;
 * not the carrier id, which changes with carrier-database updates), the voice SIM's network state and Wi-Fi, every
 * 15 minutes (HealthWatch). SimSwapLogic decides. A "SIM out" seen by the legacy SIM-state broadcast (registered at run
 * time by the notification listener, where Android still delivers it) is remembered so a short out-and-back-in between
 * two runs is not missed. Threats that cannot be sent (offline - typical during a real swap) are queued and retried.
 */
object SimSwapWatch {
    private const val PREFS = "fraudshield_sim"

    private fun granted(ctx: Context) = ctx.checkSelfPermission(Manifest.permission.READ_PHONE_STATE) == PackageManager.PERMISSION_GRANTED

    fun read(ctx: Context): SimSwapLogic.Now {
        val tm = ctx.getSystemService(TelephonyManager::class.java)
        val now = System.currentTimeMillis()
        val airplane = Settings.Global.getInt(ctx.contentResolver, Settings.Global.AIRPLANE_MODE_ON, 0) == 1
        val wifi = try {
            val cm = ctx.getSystemService(ConnectivityManager::class.java)
            @Suppress("DEPRECATION")
            cm.allNetworks.any { n -> cm.getNetworkCapabilities(n)?.let {
                it.hasTransport(NetworkCapabilities.TRANSPORT_WIFI) && it.hasCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET) } == true }
        } catch (e: Exception) { false }
        if (!granted(ctx)) {
            val present = tm != null && tm.simState == TelephonyManager.SIM_STATE_READY
            return SimSwapLogic.Now(present, null, null, airplane, wifi, now)
        }
        val subs = try { ctx.getSystemService(SubscriptionManager::class.java)?.activeSubscriptionInfoList.orEmpty() } catch (e: SecurityException) { emptyList() }
        val ids = subs.map { s ->
            val mccMnc = if (android.os.Build.VERSION.SDK_INT >= 29) "${s.mccString}${s.mncString}" else "${s.mcc}${s.mnc}"
            sha256("${s.subscriptionId}|$mccMnc").take(16)
        }.toSet()
        val voiceSub = SubscriptionManager.getDefaultVoiceSubscriptionId()
        val inService = try {
            val t = if (voiceSub != SubscriptionManager.INVALID_SUBSCRIPTION_ID) tm!!.createForSubscriptionId(voiceSub) else tm!!
            when (t.serviceState?.state) {
                ServiceState.STATE_IN_SERVICE -> true
                ServiceState.STATE_OUT_OF_SERVICE, ServiceState.STATE_EMERGENCY_ONLY -> false
                else -> null
            }
        } catch (e: Exception) { null }
        return SimSwapLogic.Now(subs.isNotEmpty(), ids, inService, airplane, wifi, now)
    }

    private fun memory(ctx: Context): SimSwapLogic.Memory {
        val p = ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        return SimSwapLogic.Memory(p.getStringSet("sims", emptySet())!!.toSet(), p.getBoolean("absent_seen", false),
            p.getLong("no_service_since", 0), p.getBoolean("no_service_reported", false))
    }

    private fun save(ctx: Context, m: SimSwapLogic.Memory) = ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit()
        .putStringSet("sims", m.sims).putBoolean("absent_seen", m.absentSeen).putLong("no_service_since", m.noServiceSince)
        .putBoolean("no_service_reported", m.noServiceReported).apply()

    /** The SIM-state broadcast said "absent": remember it (only if a SIM was known). */
    @Synchronized fun markAbsent(ctx: Context) {
        val m = memory(ctx)
        if (m.sims.isNotEmpty() && !m.absentSeen) save(ctx, m.copy(absentSeen = true))
    }

    /** @return the events raised now (also alerted + reported to Threat history). */
    @Synchronized fun check(ctx: Context): Set<SimSwapLogic.Event> {
        flushQueue(ctx)
        val r = SimSwapLogic.decide(memory(ctx), read(ctx))
        save(ctx, r.memory)
        val hi = java.util.Locale.getDefault().language == "hi"
        for (e in r.events) {
            val (title, body) = when (e) {
                SimSwapLogic.Event.SIM_CHANGED -> if (hi) "आपकी SIM बदल गई" to
                    "इस फ़ोन में SIM कार्ड बदल गया है। अगर यह आपने नहीं किया, तो अभी अपने बैंक और ऑपरेटर को कॉल करें - कोई आपके OTP पाने के लिए आपका नंबर ले सकता है।"
                    else "Your SIM changed" to
                    "The SIM card in this phone changed. If you did not do this, call your bank and your operator NOW - someone may be taking over your number to get your OTPs."
                SimSwapLogic.Event.SIM_REINSERTED -> if (hi) "आपकी SIM निकाली गई और फिर लगाई गई" to
                    "अगर यह आपने नहीं किया, तो किसी ने आपकी SIM दूसरे फ़ोन में इस्तेमाल की हो सकती है। अपने बैंक ऐप और WhatsApp में अनजान लॉगिन जाँचें।"
                    else "Your SIM was taken out and put back" to
                    "If this was not you, someone may have used your SIM in another phone. Check your bank app and WhatsApp for logins you do not know."
                SimSwapLogic.Event.NO_SERVICE_LONG -> if (hi) "30 मिनट से आपकी SIM में नेटवर्क नहीं" to
                    "SIM फ़ोन में है, Wi-Fi चल रहा है, पर मोबाइल नेटवर्क नहीं। आपका नंबर किसी दूसरी SIM पर ले जाया गया हो सकता है। दूसरे फ़ोन से ऑपरेटर को कॉल करें और बैंक / UPI रोकें।"
                    else "Your SIM has had no network for 30 minutes" to
                    "Your SIM is in the phone and Wi-Fi works, but there is no mobile network. Your number may have been moved to another SIM (SIM swap). Call your operator from another phone and block your bank's net banking / UPI."
            }
            AlertNotifier.show(ctx, title, body, "sim:$e".hashCode(), mapOf(AccessGuard.OPEN to "health"), kind = "sim")
            queue(ctx, JSONObject().put("type", "SIM_SWAP")
                .put("severity", if (e == SimSwapLogic.Event.SIM_CHANGED) "CRITICAL" else "HIGH")
                .put("title", title).put("detail", e.name))
        }
        flushQueue(ctx)
        return r.events
    }

    // ---- offline queue (max 10, oldest dropped) ----
    private fun queue(ctx: Context, j: JSONObject) {
        val p = ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val a = JSONArray(p.getString("pending", "[]"))
        a.put(j)
        val keep = JSONArray(); for (i in maxOf(0, a.length() - 10) until a.length()) keep.put(a.get(i))
        p.edit().putString("pending", keep.toString()).apply()
    }

    private fun flushQueue(ctx: Context) {
        val p = ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val a = JSONArray(p.getString("pending", "[]"))
        if (a.length() == 0) return
        val left = JSONArray()
        for (i in 0 until a.length()) {
            val (code, _) = try { BackgroundScanner.request(ctx, "/threats", a.getJSONObject(i)) } catch (e: Exception) { 0 to null }
            if (code !in 200..299 && code != 400) left.put(a.get(i)) // 400 = never accepted: drop, do not retry forever
        }
        p.edit().putString("pending", left.toString()).apply()
    }

    /** Legacy SIM-state broadcast, registered at run time by the always-running notification listener. */
    fun register(ctx: Context): BroadcastReceiver? = try {
        val r = object : BroadcastReceiver() {
            override fun onReceive(c: Context, i: Intent) {
                when (i.getStringExtra("ss")) {
                    // device 2026-11-29 (OnePlus, dual-SIM phone with ONE SIM): the EMPTY slot says "ABSENT" on every modem
                    // restart -> false "your SIM was taken out and put back". Counted only when, 20 s later, the phone
                    // really has no active SIM at all and flight mode is off.
                    "ABSENT" -> Thread { try {
                        Thread.sleep(20_000)
                        val now = read(c)
                        if (!now.present && !now.airplane) markAbsent(c)
                        else android.util.Log.i("FraudShield", "sim: ABSENT ignored (a SIM is still active or flight mode)")
                    } catch (_: Exception) { } }.start()
                    "LOADED" -> Thread { try { Thread.sleep(20_000); check(c) } catch (_: Exception) { } }.start() // let subscriptions settle
                }
            }
        }
        if (android.os.Build.VERSION.SDK_INT >= 33) ctx.registerReceiver(r, IntentFilter("android.intent.action.SIM_STATE_CHANGED"), Context.RECEIVER_EXPORTED)
        else ctx.registerReceiver(r, IntentFilter("android.intent.action.SIM_STATE_CHANGED"))
        r
    } catch (e: Exception) { null }

    private fun sha256(s: String) = MessageDigest.getInstance("SHA-256").digest(s.toByteArray()).joinToString("") { "%02x".format(it) }
}
