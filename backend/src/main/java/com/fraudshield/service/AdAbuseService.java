package com.fraudshield.service;

import com.fraudshield.config.AdAbuseProperties;
import com.fraudshield.domain.Enums.Verdict;
import com.fraudshield.dto.Dtos.AppInfo;
import com.fraudshield.dto.Dtos.AppResult;
import com.fraudshield.repo.Repositories.AppReputationRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import java.util.ArrayList;
import java.util.List;

/** Ad-abuse / risky-app score. Weights come from {@link AdAbuseProperties} (6.1); reputation overrides scoring (6.2). */
@Service
public class AdAbuseService {
    private final AdAbuseProperties w;
    private final AppReputationRepository reputation; // null in plain unit tests

    @Autowired
    public AdAbuseService(AdAbuseProperties w, AppReputationRepository reputation) { this.w = w; this.reputation = reputation; }

    /** Default weights, no reputation table (unit tests and the accuracy test). */
    public AdAbuseService() { this(new AdAbuseProperties(), null); }

    public AdAbuseService(AdAbuseProperties w) { this(w, null); }

    /**
     * 13.1: signing keys of apps an admin marked BAD (cert_sha256 on a BAD row). An app signed with one of them is harmful
     * under ANY package name - repackaged malware reuses real apps' names, but only the attacker holds its key. A key
     * that a GOOD (known-good / official) app also uses is never counted: a shared or public test key must not block a
     * real app. Re-read at most every 5 minutes.
     */
    /** Keys shared by many harmless apps - never "bad", whatever a list says: Google Play's source-stamp certificate (every
     *  Play app carries it) and Android's public test key. */
    static final java.util.Set<String> NEVER_BAD = java.util.Set.of(
            "3257d599a49d2c961a471ca9843f59d341a405884583fc087df4237b733bbd6d",
            "a40da80a59d170caa950cf15c18c454d47a39b26989d8b640ecd745ba71bf5dc");

    /** seed/bad-signing-keys.csv: keys of known malware (13.1, MalwareBazaar 2026-12-02). */
    static final java.util.Set<String> SEED_BAD = loadSeedBad();

    static java.util.Set<String> loadSeedBad() {
        try (var in = AdAbuseService.class.getResourceAsStream("/seed/bad-signing-keys.csv")) {
            if (in == null) return java.util.Set.of();
            java.util.Set<String> out = new java.util.HashSet<>();
            for (String l : new String(in.readAllBytes(), java.nio.charset.StandardCharsets.UTF_8).split("\r?\n")) {
                if (l.isBlank() || l.startsWith("#") || l.startsWith("cert_sha256")) continue;
                String c = l.split(",", 2)[0].strip().toLowerCase();
                if (c.matches("[0-9a-f]{64}") && !NEVER_BAD.contains(c)) out.add(c);
            }
            return java.util.Set.copyOf(out);
        } catch (Exception e) {
            return java.util.Set.of();
        }
    }

    private volatile java.util.Set<String> badCerts = SEED_BAD;
    private volatile long badCertsAt = 0;

    java.util.Set<String> badCerts() {
        if (reputation == null) return SEED_BAD;
        long now = System.currentTimeMillis();
        if (now - badCertsAt > 300_000) {
            java.util.Set<String> bad = new java.util.HashSet<>(SEED_BAD), good = new java.util.HashSet<>(NEVER_BAD);
            for (var r : reputation.findAll()) {
                if (r.getCertSha256() == null) continue;
                ("BAD".equals(r.getVerdict()) ? bad : good).addAll(AppTrust.parseCerts(r.getCertSha256()));
            }
            bad.removeAll(good);
            badCerts = java.util.Set.copyOf(bad);
            badCertsAt = now;
        }
        return badCerts;
    }

    public AppResult score(AppInfo a) {
        if (a.isSystem()) return new AppResult(a.packageName(), 0, Verdict.SAFE, List.of());
        if (a.certSha256() != null && !java.util.Collections.disjoint(AppTrust.parseCerts(a.certSha256()), badCerts()))
            return new AppResult(a.packageName(), 100, Verdict.MALICIOUS, List.of("Signed with the key of a known harmful app"));
        if (reputation != null) {
            var rep = reputation.findByPackageName(a.packageName());
            if (rep.isPresent()) {
                var r = rep.get();
                if ("BAD".equals(r.getVerdict()))
                    return new AppResult(a.packageName(), 100, Verdict.MALICIOUS, List.of("Known harmful app"));
                // GOOD: only the genuine app is trusted (6.2); a look-alike using the same package name is not
                switch (AppTrust.check(r.getCertSha256(), a.certSha256(), a.installer())) {
                    case GENUINE -> { return new AppResult(a.packageName(), 0, Verdict.SAFE, List.of()); }
                    case FAKE -> {
                        String name = r.getLabel() != null ? r.getLabel() : a.packageName();
                        return new AppResult(a.packageName(), 100, Verdict.MALICIOUS,
                                List.of("Fake copy of " + name + ": not signed by the real developer"));
                    }
                    case UNVERIFIED -> { /* not proven genuine: score it like any other app */ }
                }
            }
        }
        List<String> reasons = new ArrayList<>();
        int score = 0;
        if (a.notifPerHour() >= w.getNotifHigh()) { score += w.getNotifHighWeight(); reasons.add(a.notifPerHour() + " notifications/hour"); }
        else if (a.notifPerHour() >= w.getNotifMid()) { score += w.getNotifMidWeight(); reasons.add(a.notifPerHour() + " notifications/hour"); }
        else if (a.notifPerHour() >= w.getNotifLow()) { score += w.getNotifLowWeight(); reasons.add("Frequent notifications"); }
        if (a.hasOverlayPermission()) { score += w.getOverlayWeight(); reasons.add("Can draw over other apps"); }
        if (a.hasFullScreenIntent()) { score += w.getFullScreenWeight(); reasons.add("Can launch full-screen pop-ups"); }
        if (a.hasAccessibility()) { score += w.getAccessibilityWeight(); reasons.add("Uses accessibility service"); }
        if (a.hasSmsPermission()) { score += w.getSmsWeight(); reasons.add("Can read/receive SMS"); }
        if (a.hasNotificationListener()) { score += w.getListenerWeight(); reasons.add("Can read your notifications"); }
        if (a.selfLaunchCount() >= w.getSelfLaunchHigh()) { score += w.getSelfLaunchHighWeight(); reasons.add("Opened itself " + a.selfLaunchCount() + " times in 24 h"); }
        else if (a.selfLaunchCount() >= w.getSelfLaunchLow()) { score += w.getSelfLaunchLowWeight(); reasons.add("Opened itself without you"); }
        score = Math.min(100, score);
        return new AppResult(a.packageName(), score, Verdict.fromScore(score), reasons);
    }

    public List<AppResult> scanAll(List<AppInfo> apps) { return apps.stream().map(this::score).toList(); }
}
