package com.fraudshield.domain;

public final class Enums {
    private Enums() {}

    public enum Verdict { SAFE, SUSPICIOUS, MALICIOUS;
        public static Verdict fromScore(int s) { return s >= 70 ? MALICIOUS : s >= 35 ? SUSPICIOUS : SAFE; }
    }
    public enum Severity { LOW, MEDIUM, HIGH, CRITICAL }
    public enum ThreatType {
        MALICIOUS_LINK, MALICIOUS_FILE, AD_ABUSE, CALL_FORWARDING, SMS_FORWARDING,
        CLONE_RISK, WHATSAPP_TAKEOVER, TELEGRAM_TAKEOVER, UNEXPECTED_OTP,
        /** 7.2: correlated - a login code / linked-device notice AND a new device or SIM change within minutes. */
        ACCOUNT_TAKEOVER,
        /** 15.1: correlated - long call from an unknown number + remote-access app + banking/UPI app + OTP, within minutes. */
        LIVE_SCAM,
        /** 19.1: the SIM in the phone changed, or the SIM lost network for 30+ min (number moved to another SIM). */
        SIM_SWAP,
        /** 19.3: a "digital arrest" video-call scam (fake police / CBI on a video call). */
        DIGITAL_ARREST,
        /** 19.4: an SMS that claims to be a bank / UPI / KYC message but comes from a plain mobile number. */
        FAKE_SENDER_SMS,
        /** 19.3: Call Shield ended / declined a scam call by itself (OTP / remote app / digital-arrest video call). */
        SCAM_CALL_ENDED
    }
}
