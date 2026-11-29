-- 19.2 guardian auto-alert (finishes 15.8): a protected person invites up to 3 guardians with a one-time code.
-- On a CRITICAL threat the guardians get a push that says only WHO (the name the protected person chose) and WHEN.
CREATE TABLE guardian_invites (
    code              VARCHAR(12)  PRIMARY KEY,
    protected_user_id BIGINT       NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    display_name      VARCHAR(40)  NOT NULL,
    created_at        TIMESTAMPTZ  NOT NULL DEFAULT now(),
    expires_at        TIMESTAMPTZ  NOT NULL
);
CREATE INDEX guardian_invites_user ON guardian_invites (protected_user_id);

CREATE TABLE guardian_links (
    id                BIGSERIAL    PRIMARY KEY,
    protected_user_id BIGINT       NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    guardian_user_id  BIGINT       NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    display_name      VARCHAR(40)  NOT NULL,
    created_at        TIMESTAMPTZ  NOT NULL DEFAULT now(),
    last_alert_at     TIMESTAMPTZ,
    CONSTRAINT guardian_links_pair UNIQUE (protected_user_id, guardian_user_id),
    CONSTRAINT guardian_links_not_self CHECK (protected_user_id <> guardian_user_id)
);
CREATE INDEX guardian_links_guardian ON guardian_links (guardian_user_id);
