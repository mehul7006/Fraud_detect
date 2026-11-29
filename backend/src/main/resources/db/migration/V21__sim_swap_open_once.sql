-- 20.1 review: SIM_SWAP is a one-open-at-a-time state threat (ThreatService.ONE_OPEN_AT_A_TIME); the unique partial
-- index that backs that rule (last rebuilt in V16) gets it too, so two concurrent reports cannot create two OPEN rows.
DROP INDEX uq_threat_open_once;
CREATE UNIQUE INDEX uq_threat_open_once
    ON threat_events (user_id, type)
    WHERE status = 'OPEN'
      AND type IN ('CALL_FORWARDING', 'SMS_FORWARDING', 'WHATSAPP_TAKEOVER', 'TELEGRAM_TAKEOVER', 'CLONE_RISK',
                   'ACCOUNT_TAKEOVER', 'LIVE_SCAM', 'SIM_SWAP');
