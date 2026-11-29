-- Firebase Authentication: verified sign-in (email link / Google). Existing password users are linked by their
-- verified email on their next Firebase sign-in ("verify on next login"); the uid is stored once linked.
ALTER TABLE users ADD COLUMN firebase_uid VARCHAR(128);
CREATE UNIQUE INDEX uq_users_firebase_uid ON users (firebase_uid) WHERE firebase_uid IS NOT NULL;
