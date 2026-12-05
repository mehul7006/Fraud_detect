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
 *
 * OWNER RULES (2026-12-05):
 *  - ONE PHONE AT A TIME: a new sign-in ends every session of the account (the previous phone's app and background
 *    scanner); that phone is told "signed in on another phone".
 *  - Otherwise a phone stays signed in until the user logs out (or uninstalls / deletes the account): the session
 *    slides (each renewal starts a new long lifetime) and a lost renewal answer is not mistaken for theft. A stolen
 *    token that BOTH the thief and the owner use is still detected (family revoked).
 */
@Service
public class TokenService {
    private static final SecureRandom RANDOM = new SecureRandom();
    private final JwtService jwt;
    private final RefreshTokenRepository refresh;
    private final UserRepository users;
    private final Duration refreshTtl;

    public TokenService(JwtService jwt, RefreshTokenRepository refresh, UserRepository users,
                        @Value("${fraudshield.jwt.refresh-ttl-days:3650}") long refreshDays) {
        this.jwt = jwt; this.refresh = refresh; this.users = users; this.refreshTtl = Duration.ofDays(refreshDays);
    }

    static String hash(String raw) {
        try {
            return HexFormat.of().formatHex(MessageDigest.getInstance("SHA-256").digest(raw.getBytes(StandardCharsets.UTF_8)));
        } catch (Exception e) {
            throw new IllegalStateException(e);
        }
    }

    static final String OTHER_PHONE = "OTHER_PHONE";

    private TokenResponse issue(User u, String family, String client) {
        byte[] b = new byte[32];
        RANDOM.nextBytes(b);
        String raw = Base64.getUrlEncoder().withoutPadding().encodeToString(b);
        refresh.save(new RefreshToken(u.getId(), family, hash(raw), client, Instant.now().plus(refreshTtl)));
        return new TokenResponse(jwt.create(u.getId(), u.getRole()), raw, jwt.ttlSeconds());
    }

    /** New sign-in (register / login / Google): a new family, and - one phone at a time - every other session of the
     *  account ends now (refresh tokens revoked as OTHER_PHONE, access tokens issued before now rejected). */
    @Transactional
    public TokenResponse login(User u) {
        refresh.findByUserIdAndRevokedAtIsNull(u.getId()).forEach(t -> t.revoke(OTHER_PHONE));
        // 1 ms back: the new token below must be strictly newer than the cut (same-millisecond tokens are rejected)
        u.invalidateTokensIssuedBefore(Instant.now().minusMillis(1));
        users.save(u);
        return issue(u, UUID.randomUUID().toString(), "app");
    }

    /**
     * Extra, independent session for another part of the app (the background scanner, 7.11).
     * Security review 2026-12-03: a 15-minute access token alone must not be turned into a 30-day session, so the caller
     * also proves it holds a live refresh token of the same user ([proofRefresh], not rotated by this call), and each
     * user keeps ONE session of this kind - an older one is revoked (one phone at a time).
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
        if (t.isRevoked() && OTHER_PHONE.equals(t.getRevokeReason()))
            throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Your account was signed in on another phone");
        if (t.isRevoked() && !t.getExpiresAt().isBefore(Instant.now())) {
            // LOST ANSWER (owner rule 2026-12-05): the phone renewed, the server rotated, but the answer never arrived
            // (weak mobile network), so the phone asks again later with the same token. Recognised when this token was
            // the LAST one the login used (nothing in the family was used after it) and the login is still alive (its
            // unused successor). The unused successor is replaced. A thief replaying an old token after the owner has
            // renewed again still hits the re-use rule below.
            var fam = refresh.findByFamily(t.getFamily());
            boolean lastUsed = fam.stream().noneMatch(x -> x.isRevoked() && x.getRevokedAt().isAfter(t.getRevokedAt()));
            var live = fam.stream().filter(x -> !x.isRevoked() && x.getExpiresAt().isAfter(Instant.now())).toList();
            if (lastUsed && !live.isEmpty()) {
                User u = users.findById(t.getUserId())
                        .orElseThrow(() -> new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Unknown user"));
                live.forEach(RefreshToken::revoke);
                return issue(u, t.getFamily(), t.getClient());
            }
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
