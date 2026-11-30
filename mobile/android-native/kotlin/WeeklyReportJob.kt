package com.fraudshield.app

import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.job.JobInfo
import android.app.job.JobParameters
import android.app.job.JobScheduler
import android.app.job.JobService
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.Build
import androidx.core.app.NotificationCompat
import org.json.JSONArray

/**
 * 20.7: once a week a calm notification "This week FraudShield stopped ..." that opens the weekly report screen
 * (weekly_report_screen.dart). Counts come only from the phone (VPN blocks, block stats, call log) - nothing is sent.
 * Own JobScheduler job (persisted across restarts); not an alarm-level alert.
 */
object WeeklyReport {
    private const val JOB_ID = 4712
    private const val CH = "fraudshield_weekly"
    const val NOTIF_ID = 4712
    private const val WEEK_MS = 7L * 24 * 3600_000

    fun schedule(ctx: Context) {
        val js = ctx.getSystemService(JobScheduler::class.java) ?: return
        if (js.getPendingJob(JOB_ID) != null) return
        js.schedule(JobInfo.Builder(JOB_ID, ComponentName(ctx, WeeklyReportJob::class.java))
            .setPeriodic(WEEK_MS).setPersisted(true).build())
    }

    data class Counts(val sites: Int, val calls: Int, val blocked: Int)

    fun counts(ctx: Context, now: Long = System.currentTimeMillis()): Counts {
        val since = now - WEEK_MS
        val sites = try {
            val a = JSONArray(FraudVpnService.prefs(ctx).getString("recent_blocks", "[]"))
            // distinct sites (the same site re-blocked a minute later is one site - review 20.7)
            (0 until a.length()).map { a.getJSONObject(it) }.filter { it.optLong("at") >= since }.map { it.optString("domain") }.toSet().size
        } catch (e: Exception) { 0 }
        val calls = try { CallLogStore.get(ctx).recent(7).count { it["undone"] != true } } catch (e: Exception) { 0 }
        val blocked = try { (BlockStats.get(ctx).summary(7)["total"] as? Number)?.toInt() ?: 0 } catch (e: Exception) { 0 }
        return Counts(sites, calls, blocked)
    }

    /** Plain sentence for the notification (English; the screen itself follows the app language). */
    fun text(c: Counts): String =
        if (c.sites + c.calls + c.blocked == 0) "A quiet week - nothing dangerous reached you. Tap to see your report."
        else "This week FraudShield stopped ${c.sites} fake site(s), ${c.calls} scam call(s) and ${c.blocked} tracker / ad request(s). Tap to see your report."

    /** Pure: a weekly summary may be sent (none in the last 6 days; a clock set back counts as due). */
    fun due(lastSent: Long, now: Long): Boolean = lastSent <= 0 || now - lastSent >= 6L * 24 * 3600_000 || now < lastSent

    fun notify(ctx: Context) {
        val nm = ctx.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (Build.VERSION.SDK_INT >= 26) nm.createNotificationChannel(NotificationChannel(CH, "Weekly safety report", NotificationManager.IMPORTANCE_DEFAULT))
        val open = PendingIntent.getActivity(ctx, NOTIF_ID,
            Intent(ctx, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP)
                .putExtra(AccessGuard.OPEN, "weekly"),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
        // device 2026-11-30: a restart / reinstall schedules the periodic job anew and Android runs it at once -> a second
        // "Your week" a day after the first. At most one per 6 days.
        val p = ctx.getSharedPreferences("fraudshield_weekly", Context.MODE_PRIVATE)
        val now = System.currentTimeMillis()
        if (!due(p.getLong("last_sent", 0), now)) return
        val c = counts(ctx)
        if (c.sites + c.calls + c.blocked == 0) return // review 20.7: nothing to report - no notification
        p.edit().putLong("last_sent", now).apply()
        val body = text(c)
        nm.notify(NOTIF_ID, NotificationCompat.Builder(ctx, CH)
            .setSmallIcon(android.R.drawable.ic_lock_idle_lock)
            .setContentTitle("Your week with FraudShield").setContentText(body)
            .setStyle(NotificationCompat.BigTextStyle().bigText(body))
            .setContentIntent(open).setAutoCancel(true).build())
    }
}

class WeeklyReportJob : JobService() {
    override fun onStartJob(params: JobParameters): Boolean {
        Thread({
            try { WeeklyReport.notify(applicationContext) } catch (e: Throwable) {
                android.util.Log.w("FraudShield", "weekly report failed: ${e.javaClass.simpleName}")
            }
            jobFinished(params, false)
        }, "fs-weekly").start()
        return true
    }
    override fun onStopJob(params: JobParameters) = true
}
