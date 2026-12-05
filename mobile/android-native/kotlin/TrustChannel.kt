package com.fraudshield.app

import android.app.Activity
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/** Owner request 2026-12-05: Settings > Suspicious links + Trusted chats (LinkTrust). One branch in MainActivity. */
object TrustChannel {
    /** Every method [handle] answers - MainActivity routes ONLY these here (TrustChannelTest checks the handler). */
    val METHODS = setOf("trustSettings", "trustSetOpenSuspicious", "trustSetChats")

    fun handle(a: Activity, call: MethodCall, result: MethodChannel.Result) {
        val r: Any? = try {
            when (call.method) {
                "trustSettings" -> LinkTrust.settings(a)
                "trustSetOpenSuspicious" -> { LinkTrust.setOpenSuspicious(a, call.argument<Boolean>("on") == true); LinkTrust.settings(a) }
                "trustSetChats" -> {
                    val list = call.argument<List<Map<String, Any?>>>("chats").orEmpty()
                        .map { LinkTrust.Chat((it["app"] as? String) ?: "any", ((it["id"] as? String) ?: "").trim()) }
                        .filter { it.id.isNotBlank() && it.app in LinkTrust.APPS }
                    LinkTrust.setChats(a, list); LinkTrust.settings(a)
                }
                else -> null
            }
        } catch (e: Exception) { result.error("TRUST", e.message, null); return }
        result.success(r)
    }
}
