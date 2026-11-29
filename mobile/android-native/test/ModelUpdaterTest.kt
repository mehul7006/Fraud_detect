package com.fraudshield.app

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test
import java.security.KeyPairGenerator
import java.security.MessageDigest
import java.security.Signature
import java.security.spec.ECGenParameterSpec
import java.util.Base64

/** 14.3: a model update is taken only when signed, newer and intact. */
class ModelUpdaterTest {
    private val kp = KeyPairGenerator.getInstance("EC").apply { initialize(ECGenParameterSpec("secp256r1")) }.generateKeyPair()
    private val pub = Base64.getEncoder().encodeToString(kp.public.encoded)
    private fun sign(t: String) = Base64.getEncoder().encodeToString(
        Signature.getInstance("SHA256withECDSA").run { initSign(kp.private); update(t.toByteArray()); sign() })
    private val verify = { t: String, s: String -> DomainGuard.verify(t, s, pub) }
    private val bytes = "FSMSG1 pretend model".toByteArray()
    private val sha = MessageDigest.getInstance("SHA-256").digest(bytes).joinToString("") { "%02x".format(it) }

    @Test fun signed_newer_model_is_downloaded() {
        val sig = sign(ModelUpdater.canonical(2, bytes.size.toLong(), sha))
        assertEquals(ModelUpdater.Decision.DOWNLOAD, ModelUpdater.decide(1, 2, bytes.size.toLong(), sha, sig, verify))
        assertTrue(ModelUpdater.matches(bytes, bytes.size.toLong(), sha))
    }

    @Test fun same_or_older_version_is_never_taken_even_if_signed() {
        val old = sign(ModelUpdater.canonical(1, bytes.size.toLong(), sha))
        assertEquals(ModelUpdater.Decision.UP_TO_DATE, ModelUpdater.decide(2, 1, bytes.size.toLong(), sha, old, verify))
        assertEquals(ModelUpdater.Decision.UP_TO_DATE, ModelUpdater.decide(2, 2, bytes.size.toLong(), sha, old, verify))
        assertEquals(ModelUpdater.Decision.UP_TO_DATE, ModelUpdater.decide(1, 0, 0, null, null, verify), "nothing published")
    }

    @Test fun unsigned_wrongly_signed_or_relabelled_models_are_refused() {
        val n = bytes.size.toLong()
        assertEquals(ModelUpdater.Decision.BAD_SIGNATURE, ModelUpdater.decide(1, 2, n, sha, null, verify))
        val other = KeyPairGenerator.getInstance("EC").apply { initialize(ECGenParameterSpec("secp256r1")) }.generateKeyPair()
        val foreign = Base64.getEncoder().encodeToString(Signature.getInstance("SHA256withECDSA").run {
            initSign(other.private); update(ModelUpdater.canonical(2, n, sha).toByteArray()); sign() })
        assertEquals(ModelUpdater.Decision.BAD_SIGNATURE, ModelUpdater.decide(1, 2, n, sha, foreign, verify))
        // v2's signature presented as v9: the version is inside the signed text
        val v2 = sign(ModelUpdater.canonical(2, n, sha))
        assertEquals(ModelUpdater.Decision.BAD_SIGNATURE, ModelUpdater.decide(1, 9, n, sha, v2, verify))
    }

    @Test fun tampered_download_does_not_match() {
        val bad = bytes.clone().also { it[3] = 'X'.code.toByte() }
        assertFalse(ModelUpdater.matches(bad, bytes.size.toLong(), sha))
        assertFalse(ModelUpdater.matches(bytes.copyOf(bytes.size - 1), bytes.size.toLong(), sha))
    }

    private fun assertEquals(expected: Any, actual: Any, msg: String) = org.junit.Assert.assertEquals(msg, expected, actual)
}
