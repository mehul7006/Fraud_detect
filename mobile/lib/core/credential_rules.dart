import '../l10n/app_localizations.dart';

/// Sign-up rules - the same as the server's CredentialRules.java, so people see the problem before sending.
class CredentialRules {
  static final _email = RegExp(
      r"^[A-Za-z0-9.!#$%&'*+/=?^_`{|}~-]{1,64}@(?=.{4,253}$)([A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?\.)+[A-Za-z]{2,24}$");

  /// Common passwords that would otherwise pass "8 characters, letters and numbers" (kept in sync with the server).
  static const common = {
    'password1', 'password12', 'password123', 'password1234', 'passw0rd', 'p@ssw0rd', 'p@ssword1',
    'qwerty123', 'qwerty1234', 'qwertyuiop1', 'abc12345', 'abcd1234', 'abcdef123', 'abc123456', '1q2w3e4r',
    '1qaz2wsx', 'zaq12wsx', 'iloveyou1', 'welcome1', 'welcome123', 'admin123', 'admin1234', 'letmein1',
    'monkey123', 'dragon123', 'sunshine1', 'princess1', 'football1', 'baseball1', 'master123', 'superman1',
    'trustno1', 'michael1', 'shadow123', 'india123', 'india1234', 'bharat123', 'krishna123', 'ganesh123',
    'test1234', 'test12345', 'testing123', 'changeme1', 'aa123456', 'a1234567', 'asdf1234', 'asdfgh123',
    'zxcvbnm1', 'computer1', 'internet1', 'samsung123', 'nokia1234', 'mobile123', 'pakistan123', 'cricket123',
  };

  static String? emailProblem(String email, AppLocalizations l) {
    final e = email.trim();
    if (e.isEmpty || e.length > 254 || !_email.hasMatch(e)) return l.authEmailInvalid;
    return null;
  }

  static String? passwordProblem(String password, String email, AppLocalizations l) {
    if (password.length < 8) return l.authPw8;
    if (password.length > 72) return l.authPwMax;
    if (!password.contains(RegExp(r'[A-Za-zÀ-￿]')) || !password.contains(RegExp(r'\d'))) return l.authPwMix;
    final low = password.toLowerCase();
    if (common.contains(low)) return l.authPwCommon;
    final at = email.indexOf('@');
    if (at >= 4 && low.contains(email.substring(0, at).toLowerCase())) return l.authPwName;
    return null;
  }

  /// 0 = weak ... 3 = strong (only a hint; the rules above decide).
  static int strength(String p) {
    if (p.length < 8) return 0;
    var s = 0;
    if (p.length >= 12) s++;
    if (p.contains(RegExp(r'[a-z]')) && p.contains(RegExp(r'[A-Z]'))) s++;
    if (p.contains(RegExp(r'\d'))) s++;
    if (p.contains(RegExp(r'[^A-Za-z0-9]'))) s++;
    if (common.contains(p.toLowerCase())) return 0;
    return s >= 4 ? 3 : s >= 3 ? 2 : s >= 1 ? 1 : 0;
  }
}
