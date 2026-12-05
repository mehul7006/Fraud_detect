-- Owner rules 2026-12-05:
--  * one account is signed in on ONE phone at a time: a new sign-in ends the sessions of the previous phone, which is
--    then told why ("signed in on another phone") instead of a generic "session expired";
--  * otherwise a phone stays signed in until the user logs out (long sliding sessions, lost renewal answers retried).
ALTER TABLE refresh_tokens ADD COLUMN revoke_reason VARCHAR(20);
