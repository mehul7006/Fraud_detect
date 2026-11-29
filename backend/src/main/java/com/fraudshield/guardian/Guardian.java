package com.fraudshield.guardian;

import jakarta.persistence.*;
import java.time.Instant;
import java.util.List;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.transaction.annotation.Transactional;

/** 19.2: guardian invite codes and links (entities + repositories, nested - considerNestedRepositories). */
public final class Guardian {
    private Guardian() {}

    @Entity(name = "GuardianInvite") // explicit: a nested class is otherwise named "Guardian$Invite" in queries
    @Table(name = "guardian_invites")
    public static class Invite {
        @Id
        private String code;
        @Column(name = "protected_user_id", nullable = false)
        private Long protectedUserId;
        @Column(name = "display_name", nullable = false)
        private String displayName;
        @Column(name = "created_at", nullable = false)
        private Instant createdAt = Instant.now();
        @Column(name = "expires_at", nullable = false)
        private Instant expiresAt;

        protected Invite() {}
        public Invite(String code, Long protectedUserId, String displayName, Instant expiresAt) {
            this.code = code; this.protectedUserId = protectedUserId; this.displayName = displayName; this.expiresAt = expiresAt;
        }
        public String getCode() { return code; }
        public Long getProtectedUserId() { return protectedUserId; }
        public String getDisplayName() { return displayName; }
        public Instant getExpiresAt() { return expiresAt; }
    }

    @Entity(name = "GuardianLink")
    @Table(name = "guardian_links")
    public static class Link {
        @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
        private Long id;
        @Column(name = "protected_user_id", nullable = false)
        private Long protectedUserId;
        @Column(name = "guardian_user_id", nullable = false)
        private Long guardianUserId;
        @Column(name = "display_name", nullable = false)
        private String displayName;
        @Column(name = "created_at", nullable = false)
        private Instant createdAt = Instant.now();
        @Column(name = "last_alert_at")
        private Instant lastAlertAt;

        protected Link() {}
        public Link(Long protectedUserId, Long guardianUserId, String displayName) {
            this.protectedUserId = protectedUserId; this.guardianUserId = guardianUserId; this.displayName = displayName;
        }
        public Long getId() { return id; }
        public Long getProtectedUserId() { return protectedUserId; }
        public Long getGuardianUserId() { return guardianUserId; }
        public String getDisplayName() { return displayName; }
        public Instant getCreatedAt() { return createdAt; }
        public Instant getLastAlertAt() { return lastAlertAt; }
        public void setLastAlertAt(Instant t) { this.lastAlertAt = t; }
    }

    public interface InviteRepository extends JpaRepository<Invite, String> {
        @Modifying @Transactional
        void deleteByProtectedUserId(Long protectedUserId);
        /** Claims a code: deletes it if still valid. 1 = this caller won (a concurrent accept gets 0 -> clean 404). */
        @Modifying @Transactional
        @org.springframework.data.jpa.repository.Query("delete from GuardianInvite i where i.code = :c and i.expiresAt > :now")
        int claim(@org.springframework.data.repository.query.Param("c") String code, @org.springframework.data.repository.query.Param("now") Instant now);
    }

    public interface LinkRepository extends JpaRepository<Link, Long> {
        List<Link> findByProtectedUserId(Long protectedUserId);
        List<Link> findByGuardianUserId(Long guardianUserId);
        Optional<Link> findByProtectedUserIdAndGuardianUserId(Long protectedUserId, Long guardianUserId);
        long countByProtectedUserId(Long protectedUserId);
        /** Claims the right to push for this link now: 1 row only if no push in the last gap (no duplicate pushes when two
         *  CRITICAL threats are recorded at the same moment). */
        @Modifying @Transactional
        @org.springframework.data.jpa.repository.Query("update GuardianLink l set l.lastAlertAt = :now where l.id = :id and (l.lastAlertAt is null or l.lastAlertAt < :cutoff)")
        int claimAlert(@org.springframework.data.repository.query.Param("id") Long id, @org.springframework.data.repository.query.Param("now") Instant now,
                       @org.springframework.data.repository.query.Param("cutoff") Instant cutoff);
    }
}
