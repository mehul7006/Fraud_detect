package com.fraudshield.auth;

import java.util.Locale;
import java.util.Set;
import java.util.regex.Pattern;

/**
 * Sign-up rules shared by the password endpoints (the app shows the same rules before sending):
 * a real-looking email (local@domain.tld, no spaces, at most 254 chars) and a password of 8-72 characters with at
 * least one letter and one digit, not one of the most common passwords and not the email's own name.
 * Returns null when fine, else a plain-language reason.
 */
public final class CredentialRules {
    private CredentialRules() {}

    private static final Pattern EMAIL = Pattern.compile(
            "^[A-Za-z0-9.!#$%&'*+/=?^_`{|}~-]{1,64}@(?=.{4,253}$)([A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?\\.)+[A-Za-z]{2,24}$");

    /** The most common passwords (breach lists) that still pass "letter + digit + 8 chars", plus obvious ones. */
    static final Set<String> COMMON = Set.of(
            "password1", "password12", "password123", "password1234", "passw0rd", "p@ssw0rd", "p@ssword1",
            "qwerty123", "qwerty1234", "qwertyuiop1", "abc12345", "abcd1234", "abcdef123", "abc123456", "1q2w3e4r",
            "1qaz2wsx", "zaq12wsx", "iloveyou1", "welcome1", "welcome123", "admin123", "admin1234", "letmein1",
            "monkey123", "dragon123", "sunshine1", "princess1", "football1", "baseball1", "master123", "superman1",
            "trustno1", "michael1", "shadow123", "india123", "india1234", "bharat123", "krishna123", "ganesh123",
            "test1234", "test12345", "testing123", "changeme1", "aa123456", "a1234567", "asdf1234", "asdfgh123",
            "zxcvbnm1", "computer1", "internet1", "samsung123", "nokia1234", "mobile123", "pakistan123", "cricket123");

    public static String emailProblem(String email) {
        if (email == null || email.isBlank()) return "Enter your email address";
        if (email.length() > 254 || !EMAIL.matcher(email.trim()).matches()) return "Enter a valid email address, like name@example.com";
        return null;
    }

    public static String passwordProblem(String password, String email) {
        if (password == null || password.length() < 8) return "Use at least 8 characters";
        if (password.length() > 72) return "Use at most 72 characters";
        if (password.chars().noneMatch(Character::isLetter) || password.chars().noneMatch(Character::isDigit))
            return "Use letters and numbers together";
        String low = password.toLowerCase(Locale.ROOT);
        if (COMMON.contains(low)) return "This password is too common - choose another";
        if (email != null && email.contains("@")) {
            String name = email.substring(0, email.indexOf('@')).toLowerCase(Locale.ROOT);
            if (name.length() >= 4 && low.contains(name)) return "Do not use your email name in the password";
        }
        return null;
    }
}
