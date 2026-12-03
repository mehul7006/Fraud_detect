package com.fraudshield.app

import android.content.Context
import java.net.HttpURLConnection
import java.security.KeyStore
import java.security.cert.CertificateFactory
import javax.net.ssl.HttpsURLConnection
import javax.net.ssl.SSLContext
import javax.net.ssl.SSLSocketFactory
import javax.net.ssl.TrustManagerFactory

/**
 * 8.9 certificate pinning for the native side (background scanner, block-list downloads) - same roots as the Dart side
 * (lib/core/pinning.dart): Let's Encrypt ISRG Root X1 / X2 and ZeroSSL USERTrust RSA / ECC, read from the app's
 * assets/pins/api-roots.pem. Release builds only; off with --dart-define=PIN_CAS=off; fail-safe after [UNTIL] (normal
 * Android trust again, so an outdated app never locks itself out).
 */
object PinnedTls {
    /** 2028-06-01 00:00 UTC - same date as kPinUntil in pinning.dart. */
    const val UNTIL = 1843430400000L
    private const val ASSET = "flutter_assets/assets/pins/api-roots.pem"
    @Volatile private var factory: SSLSocketFactory? = null

    /** Pure (unit-tested): pin this connection? */
    fun shouldPin(debug: Boolean, enabled: Boolean, https: Boolean, now: Long): Boolean = !debug && enabled && https && now < UNTIL

    fun apply(ctx: Context, conn: HttpURLConnection) {
        if (conn !is HttpsURLConnection) return
        if (!shouldPin(BuildConfig.DEBUG, BuildConfig.PIN_CAS, true, System.currentTimeMillis())) return
        conn.sslSocketFactory = factory ?: build(ctx).also { factory = it }
    }

    private fun build(ctx: Context): SSLSocketFactory {
        val pem = ctx.assets.open(ASSET).use { it.readBytes().toString(Charsets.US_ASCII) }
        val blocks = Regex("""-----BEGIN CERTIFICATE-----[\s\S]*?-----END CERTIFICATE-----""").findAll(pem).map { it.value }.toList()
        check(blocks.isNotEmpty()) { "no pinned roots" }
        val cf = CertificateFactory.getInstance("X.509")
        val ks = KeyStore.getInstance(KeyStore.getDefaultType()).apply { load(null, null) }
        blocks.forEachIndexed { i, b -> ks.setCertificateEntry("root$i", cf.generateCertificate(b.byteInputStream())) }
        val tmf = TrustManagerFactory.getInstance(TrustManagerFactory.getDefaultAlgorithm()).apply { init(ks) }
        return SSLContext.getInstance("TLS").apply { init(null, tmf.trustManagers, null) }.socketFactory
    }
}
