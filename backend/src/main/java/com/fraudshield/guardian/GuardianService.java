package com.fraudshield.guardian;

import com.fraudshield.domain.Enums.ThreatType;
import com.fraudshield.service.PushService;
import java.security.SecureRandom;
import java.time.Duration;
import java.time.Instant;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import java.util.List;
import java.util.Map;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

/**
 * 19.2 (finishes 15.8): automatic guardian alerts.
 * The protected person makes a one-time invite code (24 h, one open code at a time) with the name the guardian will see
 * ("Papa"); the guardian enters it. Max {@link #MAX_GUARDIANS} guardians per person. Either side can remove the link.
 * On a CRITICAL threat every guardian gets one push - WHO (that chosen name) and WHEN only, never the scam content,
 * link, number or app - at most one per {@link #ALERT_GAP} per link.
 */
@Service
public class GuardianService {
    public static final int MAX_GUARDIANS = 3;
    static final Duration INVITE_TTL = Duration.ofHours(24);
    /** Owner rule 2026-11-29: every scam alerts the guardian AT ONCE (was: at most one per 10 min). Only the same burst
     *  - one event reported twice (background service + open app) - inside 30 s gives a single push. */
    static final Duration ALERT_GAP = Duration.ofSeconds(30);
    // no 0/O/1/I/L: read out over the phone without mistakes
    private static final char[] ALPHABET = "ABCDEFGHJKMNPQRSTUVWXYZ23456789".toCharArray();
    private static final DateTimeFormatter TIME = DateTimeFormatter.ofPattern("HH:mm").withZone(ZoneId.of("Asia/Kolkata"));

    public record InviteView(String code, Instant expiresAt) {}
    public record LinkView(Long id, String name, Instant since) {}
    public record Links(List<LinkView> myGuardians, List<LinkView> iProtect) {}

    private final Guardian.InviteRepository invites;
    private final Guardian.LinkRepository links;
    private final PushService push;
    private final SecureRandom random = new SecureRandom();

    public GuardianService(Guardian.InviteRepository invites, Guardian.LinkRepository links, PushService push) {
        this.invites = invites; this.links = links; this.push = push;
    }

    static String cleanName(String name) {
        String n = name == null ? "" : name.replaceAll("[\\p{Cntrl}<>]", "").strip();
        if (n.isEmpty() || n.length() > 40) throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "name: 1-40 characters");
        return n;
    }

    @Transactional
    public InviteView invite(Long protectedUserId, String name) {
        if (links.countByProtectedUserId(protectedUserId) >= MAX_GUARDIANS)
            throw new ResponseStatusException(HttpStatus.CONFLICT, "already " + MAX_GUARDIANS + " guardians");
        invites.deleteByProtectedUserId(protectedUserId); // one open code at a time
        StringBuilder c = new StringBuilder();
        for (int i = 0; i < 8; i++) c.append(ALPHABET[random.nextInt(ALPHABET.length)]);
        var inv = invites.save(new Guardian.Invite(c.toString(), protectedUserId, cleanName(name), Instant.now().plus(INVITE_TTL)));
        return new InviteView(inv.getCode(), inv.getExpiresAt());
    }

    /** Wrong / expired codes per user per hour: code guessing is stopped long before 8 characters could be guessed. */
    static final int MAX_FAILED_ACCEPTS = 10;
    private final com.github.benmanes.caffeine.cache.Cache<Long, java.util.concurrent.atomic.AtomicInteger> failed =
            com.github.benmanes.caffeine.cache.Caffeine.newBuilder().expireAfterWrite(Duration.ofHours(1)).maximumSize(100_000).build();

    private ResponseStatusException notFound(Long guardianUserId) {
        failed.get(guardianUserId, k -> new java.util.concurrent.atomic.AtomicInteger()).incrementAndGet();
        return new ResponseStatusException(HttpStatus.NOT_FOUND, "code not found or expired");
    }

    @Transactional
    public LinkView accept(Long guardianUserId, String rawCode) {
        var f = failed.getIfPresent(guardianUserId);
        if (f != null && f.get() >= MAX_FAILED_ACCEPTS)
            throw new ResponseStatusException(HttpStatus.TOO_MANY_REQUESTS, "too many wrong codes - try again in an hour");
        String code = rawCode == null ? "" : rawCode.toUpperCase().replaceAll("[^A-Z0-9]", "");
        var inv = invites.findById(code).filter(i -> i.getExpiresAt().isAfter(Instant.now())).orElseThrow(() -> notFound(guardianUserId));
        if (inv.getProtectedUserId().equals(guardianUserId))
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "you cannot be your own guardian");
        if (links.findByProtectedUserIdAndGuardianUserId(inv.getProtectedUserId(), guardianUserId).isPresent())
            throw new ResponseStatusException(HttpStatus.CONFLICT, "already linked");
        if (links.countByProtectedUserId(inv.getProtectedUserId()) >= MAX_GUARDIANS)
            throw new ResponseStatusException(HttpStatus.CONFLICT, "already " + MAX_GUARDIANS + " guardians");
        // one-time: claim (delete) the code first - of two people accepting at once only one wins
        if (invites.claim(code, Instant.now()) != 1) throw notFound(guardianUserId);
        var l = links.save(new Guardian.Link(inv.getProtectedUserId(), guardianUserId, inv.getDisplayName()));
        // the protected person is told at once (a code given away by mistake is seen and can be removed)
        push.notifyUser(inv.getProtectedUserId(), "FraudShield: new guardian linked",
                "A family member now gets your scam alerts (linked " + DateTimeFormatter.ofPattern("d MMM, HH:mm")
                        .withZone(ZoneId.of("Asia/Kolkata")).format(l.getCreatedAt()) + "). Not you? Remove it in FraudShield > Family guardian.",
                Map.of("type", "GUARDIAN_LINKED"));
        return new LinkView(l.getId(), l.getDisplayName(), l.getCreatedAt());
    }

    public Links list(Long userId) {
        // the protected side sees "Guardian 1, 2, 3" + date (no guardian e-mail is ever shown); the guardian sees the name
        var mine = links.findByProtectedUserId(userId);
        List<LinkView> my = new java.util.ArrayList<>();
        for (int i = 0; i < mine.size(); i++) my.add(new LinkView(mine.get(i).getId(), "Guardian " + (i + 1), mine.get(i).getCreatedAt()));
        var protect = links.findByGuardianUserId(userId).stream().map(l -> new LinkView(l.getId(), l.getDisplayName(), l.getCreatedAt())).toList();
        return new Links(my, protect);
    }

    @Transactional
    public void remove(Long userId, Long linkId) {
        var l = links.findById(linkId).filter(x -> x.getProtectedUserId().equals(userId) || x.getGuardianUserId().equals(userId))
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "no such link"));
        links.delete(l);
    }

    /** Call Shield reason codes ("Reason: OTP" in the threat detail) and threat types -> one plain sentence; null = unknown. */
    static String why(ThreatType type, String detail) {
        String code = detail == null ? "" : detail.replaceFirst("(?s)^Reason:\s*", "").trim();
        if (type == ThreatType.SCAM_CALL_ENDED) {
            String r = switch (code) {
                case "OTP" -> "an OTP arrived during a call from an unknown number";
                case "REMOTE_APP" -> "a screen-sharing / remote-control app was opened during a call from an unknown number";
                case "BANKING_APP" -> "a bank / UPI app was opened during a call from an unknown number";
                case "MEDIA_ACCESS" -> "the Gallery, Camera or Files were opened during a call from an unknown number";
                case "UNKNOWN_VIDEO_CALL" -> "an unknown number video-called on WhatsApp / a chat app";
                case "UNKNOWN_VOIP_CALL" -> "an unknown number called on WhatsApp / a chat app";
                case "DIGITAL_ARREST" -> "the caller pretended to be police / CBI (\"digital arrest\" scam)";
                case "USER_TAPPED" -> "they marked the call as a scam";
                default -> null;
            };
            return r == null ? null : r + " - the call was ended";
        }
        return switch (type) {
            case CALL_FORWARDING -> "call forwarding was switched on - their calls and OTPs could go to someone else";
            case SIM_SWAP -> "their SIM card was changed";
            case MALICIOUS_LINK -> "a dangerous link was blocked";
            case MALICIOUS_FILE -> "a dangerous file was found";
            default -> null;
        };
    }

    /** ThreatService: a CRITICAL threat was recorded for [protectedUserId]. Own transaction: a failure here can never
     *  roll back the threat itself. */
    @Transactional(propagation = org.springframework.transaction.annotation.Propagation.REQUIRES_NEW)
    public int onCriticalThreat(Long protectedUserId, ThreatType type, Instant at) { return onCriticalThreat(protectedUserId, type, null, at); }

    /**
     * Owner request 2026-11-29: the guardian sees WHY ("an unknown caller made her open a screen-sharing app - the call
     * was ended"). Only a fixed reason code is used ({@link #why}), never the threat's free text: no number, message or
     * app name of the protected person ever reaches someone else's phone.
     */
    public int onCriticalThreat(Long protectedUserId, ThreatType type, String detail, Instant at) {
        String why = why(type, detail);
        int sent = 0;
        for (var l : links.findByProtectedUserId(protectedUserId)) {
            if (links.claimAlert(l.getId(), at, at.minus(ALERT_GAP)) != 1) continue; // same burst (< 30 s) already pushed, or a parallel call won
            push.notifyUser(l.getGuardianUserId(), "FraudShield: " + l.getDisplayName(),
                    "FraudShield stopped a scam on " + l.getDisplayName() + "'s phone at " + TIME.format(at)
                            + (why == null ? "" : ": " + why) + ". Call them to check they are OK.",
                    Map.of("type", "GUARDIAN_ALERT"));
            sent++;
        }
        return sent;
    }
}
