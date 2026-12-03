package com.fraudshield.app

import org.junit.Assert.*
import org.junit.Test
import java.io.File

/** Device 2026-12-03: blockAppDetail / blockRecent were handled but not in METHODS, so MainActivity never routed them
 *  and the per-app page spun for ever. Every method the handler answers must be in the routing list. */
class BlockChannelTest {
    @Test fun everyHandledMethodIsRouted() {
        val src = listOf("src/main/kotlin/com/fraudshield/app/BlockChannel.kt", "../android-native/kotlin/BlockChannel.kt",
            "../../android-native/kotlin/BlockChannel.kt").map(::File).first { it.exists() }.readText()
        val handled = Regex("\"(block[A-Za-z]+)\" ->").findAll(src).map { it.groupValues[1] }.toSet()
        assertTrue("found the handler branches", handled.size >= 10)
        assertEquals("handled but not routed", emptySet<String>(), handled - BlockChannel.METHODS)
        assertTrue(BlockChannel.METHODS.containsAll(setOf("blockAppDetail", "blockRecent")))
    }
}
