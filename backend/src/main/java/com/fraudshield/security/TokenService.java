package com.fraudshield.security;

import com.fraudshield.domain.RefreshToken;
import com.fraudshield.domain.User;
import com.fraudshield.dto.Dtos.TokenResponse;
import com.fraudshield.repo.Repositories.RefreshTokenRepository;
import com.fraudshield.repo.Repositories.UserRepository;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.time.Duration;
import java.time.Instant;
import java.util.Base64;
import java.util.HexFormat;
import java.util.UUID;

/**
 * 8.2: issues access + refresh tokens, rotates refresh tokens, detects re-use, and logs out.
 * Refresh tokens are random 256-bit values; only their SHA-256 is stored.
 */
@Service
public class TokenService {
    private static final SecureRandom RANDOM = new SecureRandom();
    private final JwtService jwt;
    private final RefreshTokenRepository refresh;
    private final UserRepository users;
    private final Duration refreshTtl;

    public TokenService(JwtService jwt, RefreshTokenRepository refresh, UserRepository users,
                        @Value("${fraudshield.jwt.refresh-ttl-days:30}") long refreshDays) {
        this.jwt = jwt; this.refresh = refresh; this.users = users; this.refreshTtl = Duration.ofDays(refreshDays);
    }

    static String hash(String raw) {
        try {
            return HexFormat.of().formatHex(MessageDigest.getInstance("SHA-256").digest(raw.getBytes(StandardCharsets.UTF_8)));
        } catch (Exception e) {
            throw new IllegalStateException(e);
        }
    }

    private TokenResponse issue(User u, String family, String client) {
        byte[] b = new byte[32];
        RANDOM.nextBytes(b);
        String raw = Base64.getUrlEncoder().withoutPadding().encodeToString(b);
        refresh.save(new RefreshToken(u.getId(), family, hash(raw), client, Instant.now().plus(refreshTtl)));
        return new TokenResponse(jwt.create(u.getId(), u.getRole()), raw, jwt.ttlSeconds());
    }

    /** New login (register / login): a new family. */
    @Transactional
    public TokenResponse login(User u) { return issue(u, UUID.randomUUID().toString(), "app"); }

    /**
     * Extra, independent session for another part of the app (the background scanner, 7.11).
     * Security review 2026-12-03: a 15-minute access token alone must not be turned into a 30-day session, so the caller
     * also proves it holds a live refresh token of the same user ([proofRefresh], not rotated by this call), and each
     * user keeps ONE session of this kind - an older one is revoked.
     */
    @Transactional
    public TokenResponse extraSession(Long userId, String client, String proofRefresh) {
        User u = users.findById(userId).orElseThrow(() -> new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Unknown user"));
        RefreshToken proof = proofRefresh == null || proofRefresh.isBlank() ? null : refresh.findByTokenHash(hash(proofRefresh)).orElse(null);
        if (proof == null || !proof.getUserId().equals(userId) || proof.isRevoked() || proof.getExpiresAt().isBefore(Instant.now()))
            throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "A valid refresh token is required");
        refresh.findByUserIdAndRevokedAtIsNull(userId).stream()
                .filter(t -> client.equals(t.getClient())).forEach(RefreshToken::revoke);
        return issue(u, UUID.randomUUID().toString(), client);
    }

    /**
     * A token swapped this recently, while its session is still alive, is a parallel request of the same phone (several
     * requests got 401 at once and each renewed), not a thief. Device finding 2026-11-28: the third parallel renew
     * revoked the whole family and logged the user out. Logout / theft revocation leaves no live token -> no grace.
     */
    static final Duration REUSE_GRACE = Duration.ofSeconds(30);

    /** Swap a refresh token for a new pair. A token that was already swapped is a stolen copy: revoke its family. */
    @Transactional(noRollbackFor = ResponseStatusException.class)
    public TokenResponse refresh(String raw) {
        RefreshToken t = refresh.lockByTokenHash(hash(raw))
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Invalid refresh token"));
        if (t.isRevoked() && t.getRevokedAt().isAfter(Instant.now().minus(REUSE_GRACE)) && !t.getExpiresAt().isBefore(Instant.now())
                && refresh.findByFamily(t.getFamily()).stream().anyMatch(x -> !x.isRevoked() && x.getExpiresAt().isAfter(Instant.now()))) {
            User u = users.findById(t.getUserId())
                    .orElseThrow(() -> new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Unknown user"));
            return issue(u, t.getFamily(), t.getClient());
        }
        if (t.isRevoked()) {
            refresh.findByFamily(t.getFamily()).forEach(RefreshToken::revoke); // re-use detected
            throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Refresh token already used - please log in again");
        }
        if (t.getExpiresAt().isBefore(Instant.now())) {
            t.revoke();
            throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Session expired - please log in again");
        }
        User u = users.findById(t.getUserId())
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Unknown user"));
        t.revoke(); // used once; logout already revoked every refresh token of the user
        return issue(u, t.getFamily(), t.getClient());
    }

    /** Logout everywhere: every refresh token revoked, every access token issued until now rejected. */
    @Transactional
    public void logout(Long userId) {
        refresh.findByUserIdAndRevokedAtIsNull(userId).forEach(RefreshToken::revoke);
        users.findById(userId).ifPresent(u -> u.invalidateTokensIssuedBefore(Instant.now()));
    }
}
