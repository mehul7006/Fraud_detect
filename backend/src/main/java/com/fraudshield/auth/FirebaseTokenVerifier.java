package com.fraudshield.auth;

import io.jsonwebtoken.Claims;
import io.jsonwebtoken.Jws;
import io.jsonwebtoken.JwtException;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.LocatorAdapter;
import io.jsonwebtoken.ProtectedHeader;
import java.security.Key;
import java.time.Clock;
import java.time.Instant;
import java.util.Date;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

/**
 * Verifies a Firebase Authentication ID token without any Firebase SDK (rules from Firebase's "verify ID tokens
 * using a third-party JWT library"): RS256 signature with the Google key named by `kid`, iss / aud = our project,
 * exp in the future, iat and auth_time in the past, sub non-empty. Email + email_verified are returned for the
 * caller to decide. Any problem -> {@link InvalidTokenException}.
 */
@Component
public class FirebaseTokenVerifier {
    public record FirebaseUser(String uid, String email, boolean emailVerified, String provider) {}

    public static class InvalidTokenException extends RuntimeException {
        public InvalidTokenException(String m) { super(m); }
    }

    private static final long SKEW_SECONDS = 60;
    private final FirebaseKeySource keys;
    private final String projectId;
    private final Clock clock;

    @Autowired
    public FirebaseTokenVerifier(FirebaseKeySource keys, @Value("${fraudshield.firebase.project-id:fraudshield-e6d90}") String projectId) {
        this(keys, projectId, Clock.systemUTC());
    }

    FirebaseTokenVerifier(FirebaseKeySource keys, String projectId, Clock clock) {
        this.keys = keys; this.projectId = projectId; this.clock = clock;
    }

    public FirebaseUser verify(String idToken) {
        if (idToken == null || idToken.isBlank() || idToken.length() > 8192) throw new InvalidTokenException("missing token");
        if (projectId == null || projectId.isBlank()) throw new InvalidTokenException("firebase project not configured");
        Jws<Claims> jws;
        try {
            jws = Jwts.parser()
                    .keyLocator(new LocatorAdapter<Key>() {
                        @Override
                        protected Key locate(ProtectedHeader h) {
                            if (!"RS256".equals(h.getAlgorithm())) throw new InvalidTokenException("wrong algorithm");
                            Key k = h.getKeyId() == null ? null : keys.key(h.getKeyId());
                            if (k == null) throw new InvalidTokenException("unknown signing key");
                            return k;
                        }
                    })
                    .clock(() -> Date.from(clock.instant()))
                    .clockSkewSeconds(SKEW_SECONDS)
                    .requireIssuer("https://securetoken.google.com/" + projectId)
                    .requireAudience(projectId)
                    .build()
                    .parseSignedClaims(idToken);
        } catch (InvalidTokenException e) {
            throw e;
        } catch (JwtException | IllegalArgumentException e) {
            throw new InvalidTokenException("invalid token: " + e.getClass().getSimpleName());
        }
        Claims c = jws.getPayload();
        Instant now = clock.instant().plusSeconds(SKEW_SECONDS);
        if (c.getExpiration() == null) throw new InvalidTokenException("no expiry");
        if (c.getIssuedAt() == null || c.getIssuedAt().toInstant().isAfter(now)) throw new InvalidTokenException("issued in the future");
        Object authTime = c.get("auth_time");
        if (!(authTime instanceof Number n) || Instant.ofEpochSecond(n.longValue()).isAfter(now)) throw new InvalidTokenException("bad auth_time");
        String sub = c.getSubject();
        if (sub == null || sub.isBlank() || sub.length() > 128) throw new InvalidTokenException("no subject");
        String email = c.get("email", String.class);
        boolean verified = Boolean.TRUE.equals(c.get("email_verified", Boolean.class));
        String provider = null;
        if (c.get("firebase") instanceof java.util.Map<?, ?> fb && fb.get("sign_in_provider") instanceof String p) provider = p;
        return new FirebaseUser(sub, email, verified, provider);
    }
}
