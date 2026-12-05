package com.fraudshield.app

import java.net.DatagramPacket
import java.net.DatagramSocket
import java.net.InetAddress
import java.net.InetSocketAddress
import java.net.SocketTimeoutException
import java.util.concurrent.ConcurrentHashMap

/**
 * 18.8: asks the upstream DNS servers for one lookup, quickly.
 *
 * Device finding 2026-12-02 (POCO, 24 h): the first DNS server did not answer 8 % of lookups; the old code waited the
 * full 1.5 s before trying the next one, so those pages stalled. Now:
 *  - HEDGE: when the first server has not answered after [hedgeMs], the same question also goes to the next server
 *    (same socket); the first matching answer wins. Total wait at most [deadlineMs].
 *  - MEMORY: a server that missed an answer is asked last for [penaltyMs], so the next lookups go to one that works.
 * Only answers with the question's own ID from a server we asked are accepted (no spoofed / stray packets).
 */
class DnsUpstream(
    private val protect: (DatagramSocket) -> Unit = {},
    private val hedgeMs: Int = 400,
    private val deadlineMs: Int = 2500,
    private val penaltyMs: Long = 60_000,
    private val port: Int = 53,
    private val clock: () -> Long = System::currentTimeMillis,
) {
    private val missedAt = ConcurrentHashMap<InetAddress, Long>()

    /** Servers that recently missed an answer go last (stable order otherwise). */
    fun order(servers: List<InetAddress>): List<InetAddress> {
        val now = clock()
        return servers.sortedBy { s -> if ((missedAt[s] ?: Long.MIN_VALUE / 2) > now - penaltyMs) 1 else 0 }
    }

    fun penalised(s: InetAddress) = (missedAt[s] ?: Long.MIN_VALUE / 2) > clock() - penaltyMs

    /** The answer bytes, or null when no server answered in time. [onMiss] counts each server that did not answer. */
    fun ask(payload: ByteArray, servers: List<InetAddress>, onMiss: () -> Unit = {}): ByteArray? {
        if (payload.size < 2 || servers.isEmpty()) return null
        val order = order(servers)
        val asked = ArrayList<InetAddress>(order.size)
        try {
            DatagramSocket().use { s ->
                protect(s)
                // waiting uses the real monotonic timer; [clock] only dates the misses (penalty memory)
                fun ms() = System.nanoTime() / 1_000_000
                val start = ms()
                var next = 0
                fun sendNext() {
                    val srv = order[next++]
                    asked += srv
                    try { s.send(DatagramPacket(payload, payload.size, InetSocketAddress(srv, port))) } catch (_: Exception) { }
                }
                sendNext()
                var nextHedgeAt = start + hedgeMs
                val buf = ByteArray(4096)
                while (true) {
                    val now = ms()
                    if (now - start >= deadlineMs) break
                    if (next < order.size && now >= nextHedgeAt) { sendNext(); nextHedgeAt = now + hedgeMs }
                    val waitUntil = if (next < order.size) minOf(nextHedgeAt, start + deadlineMs) else start + deadlineMs
                    s.soTimeout = (waitUntil - now).toInt().coerceAtLeast(1)
                    val p = DatagramPacket(buf, buf.size)
                    try { s.receive(p) } catch (_: SocketTimeoutException) { continue }
                    val from = p.address
                    if (from !in asked || p.length < 2 || p.data[0] != payload[0] || p.data[1] != payload[1]) continue
                    // every server asked BEFORE the one that answered missed its chance
                    for (a in asked) { if (a == from) break; missedAt[a] = clock(); onMiss() }
                    missedAt.remove(from)
                    return p.data.copyOf(p.length)
                }
            }
        } catch (_: Exception) { }
        for (a in asked) { missedAt[a] = clock(); onMiss() }
        return null
    }
}
