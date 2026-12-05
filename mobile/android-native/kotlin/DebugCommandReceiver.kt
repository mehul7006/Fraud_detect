package com.fraudshield.app

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.util.Log

/**
 * DEBUG BUILDS ONLY: lets automated device tests (adb) switch the settings a user would tap, because MIUI blocks
 * injected taps. Protected by android.permission.DUMP in the manifest (only the adb shell / system hold it) and a
 * no-op in release builds. Output goes to logcat tag FraudShieldDebug: counts and masked values only, never a full
 * phone number.
 *
 *   adb shell am broadcast -n com.fraudshield.app/.DebugCommandReceiver --es cmd <command> [--es arg <value>] [--ez on true|false]
 */
class DebugCommandReceiver : BroadcastReceiver() {
    override fun onReceive(ctx: Context, intent: Intent) {
        if (!BuildConfig.DEBUG) return
        val cmd = intent.getStringExtra("cmd") ?: return
        val arg = intent.getStringExtra("arg") ?: ""
        val on = intent.getBooleanExtra("on", true)
        val pending = goAsync()
        Thread {
            val out = try { run(ctx.applicationContext, cmd, arg, on) } catch (e: Throwable) { "ERROR ${e.javaClass.simpleName}: ${e.message?.take(120)}" }
            Log.i(TAG, "$cmd -> $out")
            pending.finish()
        }.start()
    }

    private fun mask(n: String?) = if (n == null) "null" else n.take(3) + "…" + n.takeLast(2)

    private fun run(ctx: Context, cmd: String, arg: String, on: Boolean): String = when (cmd) {
        // 12.7 local-only: no server checks, list only
        "localOnly" -> {
            FraudVpnService.prefs(ctx).edit().putBoolean("local_only", on).apply()
            FraudVpnService.applyOptions(ctx); "localOnly=${FraudVpnService.guard.localOnly}"
        }
        // 13.9 block internet for one app (per-UID NXDOMAIN)
        "firewall" -> { AppFirewall.setBlocked(ctx, arg, on); "blocked=${AppFirewall.blocked(ctx)}" }
        // 16.x call guard
        "callMode" -> { CallGuardStore.setMode(ctx, arg.toInt()); CallGuardStore.load(ctx); "mode=${CallGuardStore.mode(ctx)}" }
        "callBlock" -> { val c = CallGuardStore.setBlocked(ctx, arg, on); CallGuardStore.load(ctx); "number=${mask(c)} blocked=$on blockList=${CallGuardStore.block(ctx).size}" }
        "callAllow" -> { val c = CallGuardStore.setAllowed(ctx, arg, on); CallGuardStore.load(ctx); "number=${mask(c)} allowed=$on allowList=${CallGuardStore.allow(ctx).size}" }
        "callSync" -> { val r = CallGuardStore.sync(ctx); CallGuardStore.load(ctx); "sync=$r" }
        "callState" -> { val l = CallGuardStore.lists(ctx); "mode=${l.mode} allow=${l.allow.size} block=${l.block.size}" }
        // 18.4 / 18.5 blocking
        "blockPause" -> { AdBlocker.init(ctx, BuildConfig.FS_FLAVOUR); AdBlocker.pause(ctx, arg.toIntOrNull() ?: 0); "pausedUntil=${AdBlocker.policy.pausedUntil}" }
        "blockAllowApp" -> { AdBlocker.init(ctx, BuildConfig.FS_FLAVOUR); AdBlocker.allowApp(ctx, arg, on); FraudVpnService.cache.clear(); "allowedApps=${AdBlocker.allowedApps(ctx)}" }
        "blockAllowSite" -> { AdBlocker.init(ctx, BuildConfig.FS_FLAVOUR); AdBlocker.allowSite(ctx, arg, on); FraudVpnService.cache.clear(); "allowedSites=${AdBlocker.policy.allowedSites}" }
        "blockStats" -> {
            AdBlocker.init(ctx, BuildConfig.FS_FLAVOUR); BlockStats.get(ctx).flush()
            val s = BlockStats.get(ctx).summary(arg.toIntOrNull() ?: 1)
            "total=${s["total"]} byCategory=${s["byCategory"]} top=${(s["topDomains"] as List<*>).take(5)} apps=${(s["byApp"] as List<*>).size}"
        }
        // 18.5: the VPN screen's live counter next to the saved statistics (must grow by the same amount)
        "vpnStatus" -> {
            AdBlocker.init(ctx, BuildConfig.FS_FLAVOUR); BlockStats.get(ctx).flush()
            val s = FraudVpnService.status(ctx)
            "running=${s["running"]} alwaysOn=${s["alwaysOn"]} queries=${s["queries"]} blocked=${s["blocked"]} adBlocked=${s["adBlocked"]} " +
                "statsTotalToday=${BlockStats.get(ctx).summary(1)["total"]} since=${s["since"]}"
        }
        // DNS forwarding diagnosis: each upstream the VPN would use, asked for google.com - plain socket and bound to the
        // underlying (non-VPN) network. Prints OK + ms or the exception, per server.
        "dnsProbe" -> {
            val q = byteArrayOf(0x12, 0x34, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0, 6, 'g'.code.toByte(), 'o'.code.toByte(), 'o'.code.toByte(),
                'g'.code.toByte(), 'l'.code.toByte(), 'e'.code.toByte(), 3, 'c'.code.toByte(), 'o'.code.toByte(), 'm'.code.toByte(), 0, 0, 1, 0, 1)
            val cm = ctx.getSystemService(android.net.ConnectivityManager::class.java)
            val under = cm.allNetworks.firstOrNull { n -> cm.getNetworkCapabilities(n)?.let {
                !it.hasTransport(android.net.NetworkCapabilities.TRANSPORT_VPN) && it.hasCapability(android.net.NetworkCapabilities.NET_CAPABILITY_INTERNET) } == true }
            fun ask(server: java.net.InetAddress, bind: Boolean): String = try {
                java.net.DatagramSocket().use { s ->
                    if (bind) { if (under == null) return "no-underlying"; under.bindSocket(s) }
                    s.soTimeout = 2000; val t = System.nanoTime()
                    s.send(java.net.DatagramPacket(q, q.size, java.net.InetSocketAddress(server, 53)))
                    val r = java.net.DatagramPacket(ByteArray(512), 512); s.receive(r)
                    "OK ${(System.nanoTime() - t) / 1_000_000}ms"
                }
            } catch (e: Exception) { "${e.javaClass.simpleName}: ${e.message?.take(60)}" }
            "underlying=$under " + FraudVpnService.upstreams(ctx).joinToString(" | ") { s ->
                "${s.hostAddress} plain=[${ask(s, false)}] bound=[${ask(s, true)}]"
            }
        }
        "blockSettings" -> { AdBlocker.init(ctx, BuildConfig.FS_FLAVOUR); AdBlocker.settings(ctx).filterKeys { it != "brokeReports" }.toString() }
        // 17.x leftovers
        "leftoverScan" -> OrphanScanner.scan(ctx).joinToString(prefix = "orphans=[", postfix = "]") { "${it["rel"]} (${it["files"]} files, ${it["bytes"]} B, app=${it["note"]}, group=${it["group"]}, ticked=${it["selected"] ?: it["ticked"]})" }
        "leftoverApks" -> LeftoverFinder.oldApks(ctx, emptySet()).joinToString(prefix = "apks=[", postfix = "]") { "${it["rel"] ?: it["path"]}: ${it["status"]} ticked=${it["selected"] ?: it["ticked"]}" }
        "leftoverCheck" -> SettingsResidueCheck.check(ctx, arg).joinToString { "${it.kind}=${it.state}" }
        // 3.x call forwarding: CHECK ONLY (never ##002#) - network replies + Android's forwarding indicator; numbers masked
        "fwdCheck" -> {
            fun await(block: ((String) -> Unit) -> Unit): String {
                val latch = java.util.concurrent.CountDownLatch(1); var out = "TIMEOUT"
                android.os.Handler(android.os.Looper.getMainLooper()).post { block { out = it; latch.countDown() } }
                latch.await(15, java.util.concurrent.TimeUnit.SECONDS); return out
            }
            val maskNum = Regex("""\+?\d[\d\s-]{6,}\d""")
            // only *#21# (networks like Jio never answer -> 4 codes x 25 s exceeded the broadcast limit and the app was killed)
            val replies = listOf("*#21#").joinToString(" || ") { code ->
                "$code=" + await { cb -> CallForwardChecker.run(ctx, code, cb) }.replace(maskNum, "<number>").replace('\n', ' ').take(120)
            }
            val ind = await { cb -> CallForwardIndicator.read(ctx) { v -> cb(v.toString()) } }
            "indicator=$ind | $replies | live=${ForwardingWatch.check(ctx)}"
        }
        // 3.4 device test ONLY (owner asked, 2026-11-25): set always-forward to a number the owner gave, then capture the
        // network's real "forwarding ON" answer; fwdOff clears it again (##21# + ##002#). Number masked in the log.
        "fwdSet" -> {
            require(Regex("""\+?\d{10,13}""").matches(arg)) { "arg must be a phone number" }
            val latch = java.util.concurrent.CountDownLatch(1); var out = "TIMEOUT"
            android.os.Handler(android.os.Looper.getMainLooper()).post { CallForwardChecker.run(ctx, "**21*$arg#") { out = it; latch.countDown() } }
            latch.await(30, java.util.concurrent.TimeUnit.SECONDS)
            "set ${mask(arg)} -> " + out.replace(arg, mask(arg)).replace(Regex("""\+?\d[\d\s-]{6,}\d"""), "<number>").replace('\n', ' ').take(200)
        }
        "fwdOff" -> listOf("##21#", "##002#").joinToString(" || ") { code ->
            val latch = java.util.concurrent.CountDownLatch(1); var out = "TIMEOUT"
            android.os.Handler(android.os.Looper.getMainLooper()).post { CallForwardChecker.run(ctx, code) { out = it; latch.countDown() } }
            latch.await(30, java.util.concurrent.TimeUnit.SECONDS)
            "$code=" + out.replace(Regex("""\+?\d[\d\s-]{6,}\d"""), "<number>").replace('\n', ' ').take(150)
        }
        // 19.1 SIM swap: what the phone sees (identity shortened) and the decision now
        "simCheck" -> { val n = SimSwapWatch.read(ctx); "present=${n.present} sims=${n.sims?.size} wifi=${n.wifi} inService=${n.inService} airplane=${n.airplane} events=${SimSwapWatch.check(ctx)}" }
        // 19.3 Call Shield: "callShield" = status; "callCutSim" arg=EVENT[:contact][:ringing|:voip] -> decision only (a real call
        // is ended only if one is in progress); "callCutAlert" arg=REASON shows the after-cut alert + STOP screen path
        "callShield" -> CallShield.status(ctx).toString()
        "callCutSim" -> {
            val parts = arg.split(':'); val ev = CallCutLogic.Event.valueOf(parts[0])
            val call = CallCutLogic.Call(ringing = "ringing" in parts, active = "ringing" !in parts, contact = "contact" in parts, voip = "voip" in parts, multi = "multi" in parts)
            "decision=${CallCutLogic.decide(call, ev, CallShield.settings(ctx))} liveCall=${CallShield.regular != null || CallShield.voip != null}"
        }
        // 20.3 / 20.4 rule checks on the phone: arg "sender|text" -> fake-sender verdict + digital-arrest verdict (no alert)
        "msgRules" -> { val (snd, txt) = arg.split('|', limit = 2).let { it[0] to it.getOrElse(1) { "" } }
            "fakeSender=${FakeSenderRules.isFake(snd, txt)} digitalArrest=${CallCutLogic.isDigitalArrest(txt)} messageAction=${CallCutLogic.messageAction(snd, txt)} sender=${CallCutLogic.mask(snd)}" }
        "arrestWarn" -> { CallShield.warn(ctx, CallCutLogic.Reason.DIGITAL_ARREST); "digital-arrest warning + STOP event queued" }
        "callCutAlert" -> {
            AlertNotifier.show(ctx, "FraudShield ended a call from ${CallCutLogic.mask("+919876543210")}", "TEST (debug): ${arg.ifBlank { "OTP" }}", 79, kind = "callEnded")
            AdNotificationListener.queueEvent(ctx, org.json.JSONObject().put("kind", "CALL_CUT").put("reason", arg.ifBlank { "OTP" }).put("ended", true))
            "alert + STOP event queued"
        }
        // self-check now (same as the 15-min job); "healthForceFwd" also forces today's forwarding check
        "health" -> HealthWatch.run(ctx)
        "bytesFor" -> { // arg = package|startMs|mobile|wifi   (12.8: compare with Settings > Data usage)
            val (p, st, ty) = arg.split('|')
            val uid = ctx.packageManager.getApplicationInfo(p, 0).uid
            val t = if (ty == "wifi") android.net.ConnectivityManager.TYPE_WIFI else android.net.ConnectivityManager.TYPE_MOBILE
            val (rx, tx) = TrafficStore.get(ctx).bytesFor(uid, st.toLong(), System.currentTimeMillis(), t)
            "$p $ty rx=$rx tx=$tx total=${rx + tx}"
        }
        "msgTextCheck" -> { MessageTextCheck.setOn(ctx, on); "on=${MessageTextCheck.isOn(ctx)}" }
        "topApps" -> TrafficStore.get(ctx).topApps(arg.toIntOrNull() ?: 30, 10).joinToString(" | ") { "${it["package"]}: rx=${it["bytesRx"]} tx=${it["bytesTx"]} lookups=${it["lookups"]}" }
        "apkGuard" -> { ApkGuard.start(ctx); ApkGuard.status(ctx) }
        "apkSweep" -> "files=${ApkGuard.sweepFiles(ctx)} apps=${ApkGuard.sweepInstalls(ctx)} ${ApkGuard.status(ctx)}"
        "apkList" -> ApkGuard.quarantined(ctx).joinToString(prefix = "q=[", postfix = "]") { "${it.optString("id")}:${it.optString("name")}:${it.optString("source")}:${it.optString("pkg")}" }
        "apkRestore" -> "restored=${ApkGuard.restore(ctx, arg)}"
        "apkTidy" -> "dropped=${ApkGuard.tidy(ctx)} left=${ApkGuard.quarantined(ctx).size}"
        "apkSources" -> "warned=${ApkGuard.checkInstallSources(ctx)} allowed=${ApkGuard.installAllowed(ctx).map { it.second }}"
        // Android 15 OTP redaction: the system sentence FraudShield looks for (no user content)
        "redactMarker" -> "marker=${AdNotificationListener.redactedMarker} sdk=${android.os.Build.VERSION.SDK_INT}"
        "healthForceFwd" -> { ctx.getSharedPreferences("fraudshield_health", Context.MODE_PRIVATE).edit().remove("fwd_checked_at").apply(); HealthWatch.run(ctx) }
        // 20.7: show this week's report notification now (counts only)
        "weeklyReport" -> { WeeklyReport.schedule(ctx); WeeklyReport.notify(ctx); "counts=${WeeklyReport.counts(ctx)}" }
        "healthJob" -> { HealthWatch.schedule(ctx); "pending=${ctx.getSystemService(android.app.job.JobScheduler::class.java)?.getPendingJob(4711) != null}" }
        // who can access the phone (labels + kinds only) / run the watcher once (alerts + auto-block for gained access)
        "accessScan" -> AccessGuard.scan(ctx).values.joinToString(prefix = "apps=[", postfix = "]") {
            "${it["label"]}:${(it["kinds"] as List<*>).joinToString("+")}:${it["risk"]}${if (it["internetBlocked"] == true) ":NET_BLOCKED" else ""}" }
        "accessWatch" -> "gained=${AccessGuard.watch(ctx)} autoBlocked=${AccessGuard.autoBlocked(ctx)}"
        // 14.3 signed model update: version before -> after, and a scam test sentence through the model in use
        "classify" -> MessageClassifier.get(ctx).classify(arg).let { "scam=${"%.2f".format(it.scamProbability)} ${it.category}" }
        // owner request 2026-12-05: end-to-end test of trusted chats / "open suspicious links" (debug builds only)
        "trustChat" -> {
            val app = arg.substringBefore('|'); val id = arg.substringAfter('|')
            val rest = LinkTrust.chats(ctx).filterNot { it.app == app && it.id == id }
            LinkTrust.setChats(ctx, if (on) rest + LinkTrust.Chat(app, id) else rest)
            "trustedChats=${LinkTrust.chats(ctx).size}"
        }
        "trustOpen" -> { LinkTrust.setOpenSuspicious(ctx, on); "openSuspicious=${LinkTrust.openSuspicious(ctx)}" }
        "trustState" -> "open=${LinkTrust.openSuspicious(ctx)} chats=${LinkTrust.chats(ctx).size} recent=${LinkTrust.recentChats(ctx).size} " +
            "trustedFile(card.apk)=${LinkTrust.isTrustedFile(ctx, "card.apk")}"
        "modelSync" -> {
            val before = ModelUpdater.version(ctx); val after = ModelUpdater.sync(ctx)
            val r = MessageClassifier.get(ctx).classify("Dear customer your SBI account will be blocked today, update KYC now")
            "model v$before -> v$after scam=${"%.2f".format(r.scamProbability)} ${r.category}"
        }
        else -> "unknown command"
    }

    companion object { const val TAG = "FraudShieldDebug" }
}
