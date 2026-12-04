package com.fraudshield.service;

import com.fraudshield.domain.Enums.Severity;
import com.fraudshield.domain.Enums.ThreatType;
import com.fraudshield.domain.ThreatEvent;
import com.fraudshield.dto.Dtos.ThreatDto;
import com.fraudshield.repo.Repositories.ThreatEventRepository;
import com.fraudshield.repo.Repositories.UserRepository;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;
import java.util.EnumSet;
import java.util.Map;
import java.util.List;
import java.util.Optional;
import java.util.Set;

@Service
public class ThreatService {
    /**
     * "State" threats: while one is OPEN, a second one adds no information (forwarding is either on or off).
     * Also enforced by the unique index uq_threat_open_once (V2), so concurrent reports cannot duplicate.
     */
    static final Set<ThreatType> ONE_OPEN_AT_A_TIME = EnumSet.of(ThreatType.CALL_FORWARDING, ThreatType.SMS_FORWARDING,
            ThreatType.WHATSAPP_TAKEOVER, ThreatType.TELEGRAM_TAKEOVER, ThreatType.CLONE_RISK, ThreatType.ACCOUNT_TAKEOVER, ThreatType.LIVE_SCAM, ThreatType.SIM_SWAP);

    /** @param created false when an equivalent OPEN threat already existed and was returned instead */
    public record Reported(ThreatDto threat, boolean created) {}

    private final ThreatEventRepository threats;
    private final UserRepository users;
    private final PushService push;

    /** 7.3: threats the SERVER detects (not the phone itself) are pushed to all of the user's devices. */
    static final Set<String> SERVER_SOURCES = Set.of("correlation", "device");

    public ThreatService(ThreatEventRepository threats, UserRepository users, PushService push) {
        this.threats = threats; this.users = users; this.push = push;
    }

    /** Plain insert, used for per-event threats (links, files, apps). */
    public ThreatEvent record(Long userId, ThreatType type, Severity sev, String title, String detail, String src) {
        return alertGuardians(threats.save(new ThreatEvent(userId, type, sev, title, trim(detail, 1000), src)));
    }

    /** 19.2: linked guardians (if any) get a who/when-only push for every CRITICAL threat. Never fails the recording. */
    private com.fraudshield.guardian.GuardianService guardians;
    @org.springframework.beans.factory.annotation.Autowired(required = false)
    public void setGuardians(com.fraudshield.guardian.GuardianService g) { this.guardians = g; }

    private ThreatEvent alertGuardians(ThreatEvent t) {
        if (guardians != null && t.getSeverity() == Severity.CRITICAL) {
            try { guardians.onCriticalThreat(t.getUserId(), t.getType(), t.getDetail(), java.time.Instant.now()); }
            catch (RuntimeException e) { org.slf4j.LoggerFactory.getLogger(ThreatService.class).warn("guardian alert failed: {}", e.getClass().getSimpleName()); }
        }
        return t;
    }

    /** 11.10: as {@link #record}, keeping the {en, hi} explanation of the verdict. */
    public ThreatEvent record(Long userId, ThreatType type, Severity sev, String title, String detail, String src,
                              java.util.Map<String, String> explanation) {
        var t = new ThreatEvent(userId, type, sev, title, trim(detail, 1000), src);
        if (explanation != null) t.setExplanation(trim(explanation.get("en"), 600), trim(explanation.get("hi"), 600));
        return alertGuardians(threats.save(t));
    }

    /** Records only if the user has no OPEN threat of this type yet (avoids hourly duplicates). */
    public void recordOnce(Long userId, ThreatType type, Severity sev, String title, String detail, String src) {
        report(userId, type, sev, title, detail, src);
    }

    /**
     * Idempotent report for on-device findings. For state threats returns the existing OPEN one instead of
     * creating a duplicate - safe against repeated and concurrent calls.
     */
    public Reported report(Long userId, ThreatType type, Severity sev, String title, String detail, String src) {
        Reported r = reportOnly(userId, type, sev, title, detail, src);
        if (r.created() && src != null && SERVER_SOURCES.contains(src) && (sev == Severity.CRITICAL || sev == Severity.HIGH)) {
            // short, no personal data: the payload passes through Google's servers
            push.notifyUser(userId, title, "Open FraudShield now to secure your account.",
                    Map.of("threatId", String.valueOf(r.threat().id()), "type", type.name()));
        }
        return r;
    }

    private Reported reportOnly(Long userId, ThreatType type, Severity sev, String title, String detail, String src) {
        if (!ONE_OPEN_AT_A_TIME.contains(type)) {
            return new Reported(toDto(record(userId, type, sev, title, detail, src)), true);
        }
        Optional<ThreatEvent> existing = findOpen(userId, type);
        if (existing.isPresent()) {
            ThreatEvent t = existing.get();
            // a more severe report of an already OPEN state threat (e.g. SIM swap after a no-service warning) upgrades it -
            // otherwise a later CRITICAL would be swallowed (no guardian alert)
            if (sev.ordinal() > t.getSeverity().ordinal()) {
                t.upgrade(sev, title, trim(detail, 1000));
                return new Reported(toDto(alertGuardians(threats.save(t))), false);
            }
            return new Reported(toDto(t), false);
        }
        try {
            return new Reported(toDto(record(userId, type, sev, title, detail, src)), true);
        } catch (DataIntegrityViolationException raceLost) {
            // another request inserted the same OPEN threat between our check and insert
            return findOpen(userId, type).map(t -> new Reported(toDto(t), false)).orElseThrow(() -> raceLost);
        }
    }

    private Optional<ThreatEvent> findOpen(Long userId, ThreatType type) {
        return threats.findFirstByUserIdAndTypeAndStatusOrderByCreatedAtDesc(userId, type, "OPEN");
    }

    public com.fraudshield.dto.Dtos.ThreatSummary summary(Long userId) {
        var byType = new java.util.LinkedHashMap<String, Long>();
        for (ThreatType t : ThreatType.values()) byType.put(t.name(), 0L);
        threats.countByType(userId).forEach(r -> byType.put(((ThreatType) r[0]).name(), (Long) r[1]));
        var bySev = new java.util.LinkedHashMap<String, Long>();
        for (Severity v : Severity.values()) bySev.put(v.name(), 0L);
        threats.countBySeverity(userId).forEach(r -> bySev.put(((Severity) r[0]).name(), (Long) r[1]));
        return new com.fraudshield.dto.Dtos.ThreatSummary(threats.countByUserId(userId),
                threats.countByUserIdAndStatus(userId, "OPEN"), byType, bySev);
    }

    public List<ThreatDto> list(Long userId, String status) {
        var rows = status == null ? threats.findByUserIdOrderByCreatedAtDesc(userId)
                : threats.findByUserIdAndStatusOrderByCreatedAtDesc(userId, status);
        return rows.stream().map(ThreatService::toDto).toList();
    }

    /**
     * Device 2026-12-04: a Telegram deal channel produced 211 history entries - 135 for one site. A flagged link is
     * recorded once per site + app + day; more links from that site that day add nothing new to the history.
     * @return false when the site was already in today's open history (nothing stored)
     */
    public boolean recordLink(Long userId, Severity sev, String site, String reasons, String src, java.util.Map<String, String> explanation) {
        String prefix = site + " - ";
        java.time.Instant dayAgo = java.time.Instant.now().minus(java.time.Duration.ofDays(1));
        boolean seen = src == null
                ? threats.existsByUserIdAndTypeAndStatusAndSourceAppIsNullAndDetailStartingWithAndCreatedAtAfter(userId, ThreatType.MALICIOUS_LINK, "OPEN", prefix, dayAgo)
                : threats.existsByUserIdAndTypeAndStatusAndSourceAppAndDetailStartingWithAndCreatedAtAfter(userId, ThreatType.MALICIOUS_LINK, "OPEN", src, prefix, dayAgo);
        if (seen) return false;
        record(userId, ThreatType.MALICIOUS_LINK, sev, "Dangerous link blocked", prefix + reasons, src, explanation);
        return true;
    }

    /** "Mark all resolved": every open entry - except live dangers that are still ON (forwarding, takeover, SIM swap...). */
    @Transactional
    public int resolveAll(Long userId) { return threats.resolveAllExcept(userId, ONE_OPEN_AT_A_TIME); }

    /** "Clear history" (the user's own data, DPDP erasure): deletes every entry except live dangers still open. */
    @Transactional
    public int clearHistory(Long userId) { return threats.clearHistoryExcept(userId, ONE_OPEN_AT_A_TIME); }

    @Transactional
    public void resolve(Long userId, Long id) {
        ThreatEvent t = threats.findById(id).filter(x -> x.getUserId().equals(userId))
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND));
        t.resolve();
    }

    /** GDPR-style erase: cascades devices + threats via FK. */
    @Transactional
    public void deleteAccount(Long userId) { users.deleteById(userId); }

    static ThreatDto toDto(ThreatEvent t) {
        return new ThreatDto(t.getId(), t.getType().name(), t.getSeverity().name(), t.getTitle(), t.getDetail(),
                t.getSourceApp(), t.getStatus(), t.getCreatedAt().toString(), t.getExplanationEn(), t.getExplanationHi());
    }
    private static String trim(String s, int n) { return s == null ? null : s.length() > n ? s.substring(0, n) : s; }
}
