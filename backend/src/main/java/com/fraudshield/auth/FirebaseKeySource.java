package com.fraudshield.auth;

import java.io.ByteArrayInputStream;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.charset.StandardCharsets;
import java.security.PublicKey;
import java.security.cert.CertificateFactory;
import java.security.cert.X509Certificate;
import java.time.Duration;
import java.time.Instant;
import java.util.HashMap;
import java.util.Map;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

/**
 * Google's public keys for Firebase ID tokens (x509 certificates by key id), cached as long as Google's
 * Cache-Control max-age says. Tests replace this bean with a local key.
 */
@Component
public class FirebaseKeySource {
    private static final Pattern MAX_AGE = Pattern.compile("max-age=(\\d+)");
    private final String url;
    private final HttpClient http = HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(5)).build();
    private volatile Map<String, PublicKey> cache = Map.of();
    private volatile Instant expires = Instant.EPOCH;

    public FirebaseKeySource(@Value("${fraudshield.firebase.certs-url:https://www.googleapis.com/robot/v1/metadata/x509/securetoken@system.gserviceaccount.com}") String url) {
        this.url = url;
    }

    /** The key for {@code kid}, refreshing the certificate list when it expired or the kid is new. Null if unknown. */
    public PublicKey key(String kid) {
        PublicKey k = cache.get(kid);
        if (k != null && Instant.now().isBefore(expires)) return k;
        refresh();
        return cache.get(kid);
    }

    private synchronized void refresh() {
        if (Instant.now().isBefore(expires.minusSeconds(3500)) && !cache.isEmpty()) return; // refreshed a moment ago
        try {
            HttpResponse<String> r = http.send(HttpRequest.newBuilder(URI.create(url)).timeout(Duration.ofSeconds(8)).GET().build(),
                    HttpResponse.BodyHandlers.ofString());
            if (r.statusCode() != 200) return;
            Map<String, PublicKey> next = parse(r.body());
            if (next.isEmpty()) return;
            long maxAge = 3600;
            Matcher m = MAX_AGE.matcher(r.headers().firstValue("Cache-Control").orElse(""));
            if (m.find()) maxAge = Long.parseLong(m.group(1));
            cache = next;
            expires = Instant.now().plusSeconds(Math.max(60, Math.min(maxAge, 86_400)));
        } catch (Exception e) {
            // keep the last good keys; a token with an unknown kid simply fails verification
        }
    }

    /** {"kid": "-----BEGIN CERTIFICATE-----\n..."} -> kid -> public key */
    static Map<String, PublicKey> parse(String json) throws Exception {
        Map<String, PublicKey> out = new HashMap<>();
        var node = new com.fasterxml.jackson.databind.ObjectMapper().readTree(json);
        CertificateFactory cf = CertificateFactory.getInstance("X.509");
        for (var it = node.fields(); it.hasNext(); ) {
            var e = it.next();
            var cert = (X509Certificate) cf.generateCertificate(new ByteArrayInputStream(e.getValue().asText().getBytes(StandardCharsets.US_ASCII)));
            out.put(e.getKey(), cert.getPublicKey());
        }
        return out;
    }
}
