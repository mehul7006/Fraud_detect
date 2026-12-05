package com.fraudshield.app

import org.junit.After
import org.junit.Assert.*
import org.junit.Test
import java.net.DatagramPacket
import java.net.DatagramSocket
import java.net.InetAddress
import java.net.InetSocketAddress
import kotlin.concurrent.thread

/** 18.8: device 2026-12-02 - the first DNS server did not answer 8 % of lookups and pages waited 1.5 s each time.
 *  Two real UDP "DNS servers" on loopback (127.0.0.1 silent, 127.0.0.2 answering) on the same port. */
class DnsUpstreamTest {
    private val silentAddr = InetAddress.getByName("127.0.0.1")
    private val goodAddr = InetAddress.getByName("127.0.0.2")
    private val silent = DatagramSocket(InetSocketAddress(silentAddr, 0))
    private val port = silent.localPort
    private val good = DatagramSocket(InetSocketAddress(goodAddr, port))
    @Volatile private var goodAsked = 0
    @Volatile private var silentAsked = 0

    init {
        thread(isDaemon = true) { // answers with the question's ID + a marker byte
            val b = ByteArray(512)
            while (!good.isClosed) try {
                val p = DatagramPacket(b, b.size); good.receive(p); goodAsked++
                val ans = byteArrayOf(p.data[0], p.data[1], 0x42)
                good.send(DatagramPacket(ans, ans.size, p.socketAddress))
            } catch (_: Exception) { }
        }
        thread(isDaemon = true) { // never answers
            val b = ByteArray(512)
            while (!silent.isClosed) try { silent.receive(DatagramPacket(b, b.size)); silentAsked++ } catch (_: Exception) { }
        }
    }

    @After fun close() { good.close(); silent.close() }

    private val q = byteArrayOf(0x12, 0x34, 1, 0)

    @Test fun silentFirstServer_answerComesFromTheNextWithinTheHedgeTime() {
        val up = DnsUpstream(port = port, hedgeMs = 300)
        var misses = 0
        val t0 = System.nanoTime()
        val a = up.ask(q, listOf(silentAddr, goodAddr)) { misses++ }
        val ms = (System.nanoTime() - t0) / 1_000_000
        assertNotNull(a)
        assertEquals(0x42.toByte(), a!![2])
        assertTrue("answered after the hedge, not after 1.5 s: $ms ms", ms < 1000)
        assertEquals(1, misses)
        assertTrue(up.penalised(silentAddr))
    }

    @Test fun serverThatMissedIsAskedLastForAMinute() {
        var now = 1_000_000L
        val up = DnsUpstream(port = port, hedgeMs = 300, clock = { System.currentTimeMillis() })
        up.ask(q, listOf(silentAddr, goodAddr))
        silentAsked = 0
        val t0 = System.nanoTime()
        val a = up.ask(q, listOf(silentAddr, goodAddr))
        val ms = (System.nanoTime() - t0) / 1_000_000
        assertNotNull(a)
        assertEquals("the silent server is not asked first any more", 0, silentAsked)
        assertTrue("second lookup is instant: $ms ms", ms < 250)
        // after the penalty the order is normal again
        val later = DnsUpstream(port = port, penaltyMs = 60_000, clock = { now })
        later.ask(q, listOf(silentAddr, goodAddr))
        assertEquals(listOf(goodAddr, silentAddr), later.order(listOf(silentAddr, goodAddr)))
        now += 61_000
        assertEquals(listOf(silentAddr, goodAddr), later.order(listOf(silentAddr, goodAddr)))
    }

    @Test fun healthyFirstServer_onlyOneQuestionIsSent() {
        val up = DnsUpstream(port = port, hedgeMs = 300)
        val a = up.ask(q, listOf(goodAddr, silentAddr))
        assertNotNull(a)
        Thread.sleep(400) // longer than the hedge: no second question went out
        assertEquals(0, silentAsked)
    }

    @Test fun answerWithAWrongIdIsIgnored_noServer_meansNull() {
        val up = DnsUpstream(port = port, hedgeMs = 100, deadlineMs = 500)
        val t0 = System.nanoTime()
        assertNull(up.ask(q, listOf(silentAddr)))
        assertTrue((System.nanoTime() - t0) / 1_000_000 in 400..1500)
        assertNull(up.ask(byteArrayOf(1), listOf(goodAddr)))
        assertNull(up.ask(q, emptyList()))
    }
}
