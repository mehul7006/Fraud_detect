package com.fraudshield.app

import android.app.job.JobInfo
import android.app.job.JobParameters
import android.app.job.JobScheduler
import android.app.job.JobService
import android.content.ComponentName
import android.content.Context
import com.fraudshield.app.HealthLogic.Check

/**
 * Protection checks ITSELF every 15 minutes (Android's job scheduler: runs even when the app and the VPN are not
 * running, and again after a restart) - an attack can start any time, so a silently broken shield is the real danger.
 * Alerts once per failure (HealthLogic). Also watches call forwarding
 * (ForwardingWatch: passive, never dials a code) - forwarding switched on by a scammer is the start of an OTP takeover.
 * Runs the who-can-access watch (AccessGuard) too.
 */
object HealthWatch {
    private const val PREFS = "fraudshield_health"
    private const val JOB_ID = 4711

    /** Called by the app on start and by the boot receiver; JobScheduler keeps it (persisted across restarts). */
    fun schedule(ctx: Context) {
        val js = ctx.getSystemService(JobScheduler::class.java) ?: return
        if (js.getPendingJob(JOB_ID) != null) return
        js.schedule(JobInfo.Builder(JOB_ID, ComponentName(ctx, HealthJob::class.java))
            .setPeriodic(15 * 60_000L).setPersisted(true).build())
    }

    /** BackgroundScanner: the server refused the session. Told NOW (not at the next 15-min check) and why.
     *  Marked as reported, so the regular check does not repeat it. */
    fun sessionEnded(ctx: Context, otherPhone: Boolean) {
        val p = ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        if (!p.getBoolean("ever_signed_in", false)) return
        p.edit().putString("session_end", if (otherPhone) "other_phone" else "refused")
            .putStringSet("reported", (p.getStringSet("reported", emptySet())!! + Check.SESSION.name)).apply()
        val (title, body) = HealthLogic.sessionMessage(otherPhone)
        AlertNotifier.show(ctx, title, body, ("health:" + Check.SESSION).hashCode(), mapOf(AccessGuard.OPEN to "health"), kind = "protection")
    }

    /** BackgroundScanner: the server answered (any HTTP status = it is reachable). */
    fun serverReached(ctx: Context) =
        ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().putLong("server_ok_at", System.currentTimeMillis()).apply()

    @Synchronized fun run(ctx: Context): String {
        val p = ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val vpnPrefs = FraudVpnService.prefs(ctx)
        val listSynced = (try { AdBlocker.settings(ctx)["listSynced"] as? Long } catch (e: Exception) { null }) ?: 0L
        FraudVpnService.restartIfWanted(ctx) // repair first; the alert below only if it is still off
        AdNotificationListener.rebindIfNeeded(ctx)
        val signedIn = BackgroundSession.load(ctx) != null
        if (signedIn && !p.getBoolean("ever_signed_in", false)) p.edit().putBoolean("ever_signed_in", true).apply()
        if (signedIn && p.contains("session_end")) p.edit().remove("session_end").apply()
        val state = HealthLogic.State(
            vpnWanted = vpnPrefs.getBoolean(FraudVpnService.KEY_ENABLED, false),
            vpnRunning = FraudVpnService.isRunning() || FraudVpnService.isPaused(ctx),
            listenerOn = AdNotificationListener.isEnabled(ctx),
            signedIn = signedIn, everSignedIn = p.getBoolean("ever_signed_in", false),
            lastServerOkAt = p.getLong("server_ok_at", 0), listSyncedAt = listSynced, now = System.currentTimeMillis())
        val now = HealthLogic.broken(state)
        val reported = p.getStringSet("reported", emptySet())!!.mapNotNull { runCatching { Check.valueOf(it) }.getOrNull() }.toSet()
        for (c in HealthLogic.newlyBroken(reported, now)) {
            val (title, body) = message(c, p)
            AlertNotifier.show(ctx, title, body, ("health:$c").hashCode(), mapOf(AccessGuard.OPEN to "health"), kind = "protection")
        }
        // keep only what is still broken: a fixed check is forgotten, so breaking again alerts again
        p.edit().putStringSet("reported", now.map { it.name }.toSet()).putLong("last_run", state.now).apply()

        val sim = try { SimSwapWatch.check(ctx) } catch (e: Exception) { emptySet() } // 19.1 SIM swap
        // every run: live watch + flag + call log. No USSD / MMI code is ever sent automatically (owner rule 2026-11-27)
        val fwd = try { ForwardingWatch.check(ctx) } catch (e: Exception) { "error" }
        val access = try { AccessGuard.watch(ctx) } catch (e: Exception) { -1 }
        val apk = try { // owner request 2026-12-01: app files, sideloaded apps, "Install unknown apps"
            ApkGuard.start(ctx)
            "files=${ApkGuard.sweepFiles(ctx)} newApps=${ApkGuard.sweepInstalls(ctx)} blocked=${ApkGuard.keepReminding(ctx)} canInstall=${ApkGuard.checkInstallSources(ctx)}"
        } catch (e: Exception) { "error" }
        return "broken=$now sim=$sim forwarding=$fwd accessGained=$access apk=$apk"
    }

    private fun message(c: Check, p: android.content.SharedPreferences): Pair<String, String> = when (c) {
        Check.VPN -> "FraudShield web protection stopped" to "Fake and scam websites are NOT being blocked right now. Tap to switch protection back on."
        Check.NOTIFICATION_ACCESS -> "FraudShield cannot read alerts any more" to "Notification access was switched off: fake links, WhatsApp/Telegram login codes and OTP-during-call warnings are not checked. Tap to switch it back on."
        Check.SESSION -> HealthLogic.sessionMessage(otherPhone = p.getString("session_end", null) == "other_phone")
        Check.SERVER -> "FraudShield cannot reach its server" to "New scam sites and numbers cannot be checked for 12 hours. Check your internet; tap to open FraudShield."
        Check.BLOCK_LIST -> "FraudShield block lists are out of date" to "The lists of scam sites were not updated for 2 days. Open FraudShield with internet on to update them."
    }
}

class HealthJob : JobService() {
    override fun onStartJob(params: JobParameters): Boolean {
        Thread({
            try { android.util.Log.i("FraudShield", "health: ${HealthWatch.run(applicationContext)}") } catch (e: Throwable) {
                android.util.Log.w("FraudShield", "health check failed: ${e.javaClass.simpleName}")
            }
            jobFinished(params, false)
        }, "fs-health").start()
        return true
    }
    override fun onStopJob(params: JobParameters) = true // rescheduled
}
