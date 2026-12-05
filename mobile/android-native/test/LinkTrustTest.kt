package com.fraudshield.app

import org.junit.Assert.*
import org.junit.Test
import java.io.File

/** Owner request 2026-12-05: trusted chats + "open suspicious links after a warning". */
class LinkTrustTest {
    private val wa = "com.whatsapp"
    private val tg = "org.telegram.messenger"
    private fun c(app: String, id: String) = LinkTrust.Chat(app, id)

    @Test fun whatsappNumber_matchesTheUnsavedSendersNumberInAnyFormat() {
        val chats = listOf(c("whatsapp", "+91 98765 43210"))
        assertTrue(LinkTrust.matches(chats, wa, false, listOf("+91 98765 43210")))
        assertTrue(LinkTrust.matches(chats, wa, false, listOf("098765-43210")))
        assertFalse("another number", LinkTrust.matches(chats, wa, false, listOf("+91 98765 43211")))
        assertFalse("same number in Telegram: not this entry", LinkTrust.matches(chats, tg, false, listOf("+91 98765 43210")))
    }

    @Test fun whatsappNumber_savedInContacts_matchesTheContactName() {
        val chats = listOf(c("whatsapp", "9876543210"))
        val contacts: (String) -> List<String> = { if (it == "9876543210") listOf("Mummy Ji") else emptyList() }
        assertTrue(LinkTrust.matches(chats, wa, false, listOf("Mummy Ji"), contacts))
        assertTrue("WhatsApp group line 'Group: Sender'", LinkTrust.matches(chats, wa, false, listOf("Family: Mummy Ji"), contacts))
        assertFalse(LinkTrust.matches(chats, wa, false, listOf("Rahul"), contacts))
    }

    @Test fun telegramChatOrChannelName_caseAndSymbolsIgnored() {
        val chats = listOf(c("telegram", "@Deals India"))
        assertTrue(LinkTrust.matches(chats, tg, false, listOf("Deals India 🔥")))
        assertTrue(LinkTrust.matches(chats, "org.telegram.messenger.web", false, listOf("deals india")))
        assertFalse("a different channel", LinkTrust.matches(chats, tg, false, listOf("Deals India Loot")))
        assertFalse("WhatsApp chat with that name: not trusted by a Telegram entry", LinkTrust.matches(chats, wa, false, listOf("Deals India")))
    }

    @Test fun anyAppAndSmsEntries() {
        assertTrue(LinkTrust.matches(listOf(c("any", "Office Group")), "com.instagram.android", false, listOf("Office Group")))
        assertTrue(LinkTrust.matches(listOf(c("sms", "AX-HDFCBK")), "com.google.android.apps.messaging", true, listOf("AX-HDFCBK")))
        assertFalse(LinkTrust.matches(listOf(c("sms", "AX-HDFCBK")), wa, false, listOf("AX-HDFCBK")))
        assertFalse("nothing trusted", LinkTrust.matches(emptyList(), wa, false, listOf("x")))
    }

    @Test fun storageRoundTrip_dropsUnknownApps() {
        val enc = LinkTrust.encode(listOf(c("whatsapp", "98765 43210"), c("telegram", "Deals")))
        assertEquals(listOf(c("whatsapp", "98765 43210"), c("telegram", "Deals")), LinkTrust.decode(enc))
        assertEquals(emptyList<LinkTrust.Chat>(), LinkTrust.decode("nope\tx"))
        assertEquals(emptyList<LinkTrust.Chat>(), LinkTrust.decode("garbage"))
        assertEquals("a tab in a name cannot break the list", listOf(c("any", "a b")), LinkTrust.decode(LinkTrust.encode(listOf(c("any", "a\tb")))))
    }

    @Test fun openAnyway_letsOnlyThatSiteThroughForTheTimeGiven_theScamListStillWins() {
        var now = 1_000_000L
        val g = DomainGuard { now }
        g.remember("odd-deal.xyz", DomainGuard.Verdict(true, null, null, now, suspicious = true))
        assertEquals(DomainGuard.Action.BLOCK_VERDICT, g.decide("odd-deal.xyz"))
        g.allowFor("odd-deal.xyz", LinkTrust.OPEN_ANYWAY_MS)
        assertEquals(DomainGuard.Action.ALLOW, g.decide("odd-deal.xyz"))
        assertEquals("sub-domain too", DomainGuard.Action.ALLOW, g.decide("www.odd-deal.xyz"))
        now += LinkTrust.OPEN_ANYWAY_MS + 1
        assertEquals("after the hour: blocked again", DomainGuard.Action.BLOCK_VERDICT, g.decide("odd-deal.xyz"))
    }

    @Test fun fileNamesAreFoundInChatNotifications() {
        assertEquals(listOf("Invoice March.pdf"), LinkTrust.fileNamesIn("📄 Invoice March.pdf"))
        assertEquals(listOf("wedding_card.apk"), LinkTrust.fileNamesIn("Rahul: wedding_card.apk"))
        assertEquals(listOf("report.docx", "photo.jpg"), LinkTrust.fileNamesIn("report.docx, photo.jpg"))
        assertEquals(emptyList<String>(), LinkTrust.fileNamesIn("see you at 5.30 pm"))
        assertEquals("a web link is not a file", emptyList<String>(), LinkTrust.fileNamesIn("https://flipkart.com/offer"))
    }

    @Test fun appOfAPackage() {
        assertEquals("whatsapp", LinkTrust.appOf("com.whatsapp.w4b", false))
        assertEquals("telegram", LinkTrust.appOf("org.telegram.messenger", false))
        assertEquals("sms", LinkTrust.appOf("com.google.android.apps.messaging", true))
        assertNull("not a messaging app", LinkTrust.appOf("com.android.chrome", false))
    }

    @Test fun everyHandledTrustMethodIsRouted() {
        val src = listOf("src/main/kotlin/com/fraudshield/app/TrustChannel.kt", "../android-native/kotlin/TrustChannel.kt",
            "../../android-native/kotlin/TrustChannel.kt").map(::File).first { it.exists() }.readText()
        val handled = Regex("\"(trust[A-Za-z]+)\" ->").findAll(src).map { it.groupValues[1] }.toSet()
        assertEquals(3, handled.size)
        assertEquals(emptySet<String>(), handled - TrustChannel.METHODS)
    }

    /** Device test 2026-12-05: the block page was for m.site.top, the verdict on site.top - both must open. */
    @Test fun openAnyway_alsoOpensTheSuspiciousParent_neverAFakeOne() {
        val now = 5_000_000L
        val g = DomainGuard { now }
        g.remember("cheap-deals.top", DomainGuard.Verdict(true, null, null, now, suspicious = true))
        g.openAnyway("m.cheap-deals.top", LinkTrust.OPEN_ANYWAY_MS)
        assertEquals(DomainGuard.Action.ALLOW, g.decide("m.cheap-deals.top"))
        assertEquals(DomainGuard.Action.ALLOW, g.decide("cheap-deals.top"))
        val f = DomainGuard { now }
        f.remember("sbi-kyc.top", DomainGuard.Verdict(true, "SBI", null, now))
        f.openAnyway("m.sbi-kyc.top", LinkTrust.OPEN_ANYWAY_MS)
        assertEquals("a brand copy stays blocked", DomainGuard.Action.BLOCK_VERDICT, f.decide("sbi-kyc.top"))
    }

    /** Owner request 2026-12-05: removing a chat brings back the checks - also for files it ALREADY sent. */
    @Test fun aTrustedFileEndsWhenItsChatIsRemoved() {
        val fam = c("whatsapp", "9876543210"); val now = 1_000L
        val row = LinkTrust.fileRow("Wedding_Card.apk", fam, now + LinkTrust.TRUSTED_FILE_MS)
        val want = LinkTrust.fileNameForms("Wedding_Card (1).apk")
        assertTrue(LinkTrust.fileRowTrusts(row, want, now, listOf(fam)))
        assertFalse("chat removed", LinkTrust.fileRowTrusts(row, want, now, emptyList()))
        assertFalse("48 hours over", LinkTrust.fileRowTrusts(row, want, now + LinkTrust.TRUSTED_FILE_MS + 1, listOf(fam)))
        assertFalse("another file", LinkTrust.fileRowTrusts(row, LinkTrust.fileNameForms("gift.apk"), now, listOf(fam)))
        assertFalse("an old row without its chat", LinkTrust.fileRowTrusts("weddingcardapk\t" + (now + 9_999), want, now, listOf(fam)))
        assertEquals(fam, LinkTrust.matchedChat(listOf(c("telegram", "x"), fam), wa, false, listOf("+91 98765 43210")))
    }
}
