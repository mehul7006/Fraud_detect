import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;

/// 20.6: has this password appeared in known data leaks? Have I Been Pwned "Pwned Passwords" range API with
/// k-anonymity: only the FIRST 5 hex characters of the password's SHA-1 leave the phone; the matching of the rest is
/// done here. The password and its full hash are never sent, stored or logged. `Add-Padding` hides the answer size.
/// Free, no key. Offline / slow / error -> null ("could not check"), never a false "leaked".
class PasswordLeakCheck {
  static const endpoint = 'https://api.pwnedpasswords.com/range/';
  final http.Client _http;
  final Duration timeout;
  PasswordLeakCheck({http.Client? client, this.timeout = const Duration(seconds: 4)}) : _http = client ?? http.Client();

  /// review 20.6: one client per screen, closed when the screen goes (no socket left open per sign-up attempt).
  void close() => _http.close();

  /// SHA-1 of the password, upper-case hex (as the API lists it).
  static String sha1Hex(String password) => sha1.convert(utf8.encode(password)).toString().toUpperCase();

  /// How often the password appears in leaks (0 = not found), or null when the check could not run.
  Future<int?> timesLeaked(String password) async {
    if (password.isEmpty) return 0;
    final h = sha1Hex(password);
    final prefix = h.substring(0, 5), suffix = h.substring(5);
    try {
      final r = await _http.get(Uri.parse('$endpoint$prefix'), headers: {'Add-Padding': 'true'}).timeout(timeout);
      if (r.statusCode != 200) return null;
      for (final line in const LineSplitter().convert(r.body)) {
        final i = line.indexOf(':');
        if (i <= 0) continue;
        if (line.substring(0, i).trim().toUpperCase() == suffix) {
          final n = int.tryParse(line.substring(i + 1).trim()) ?? 0;
          return n; // padding rows have count 0
        }
      }
      return 0;
    } catch (_) {
      return null; // offline / timeout: do not block anyone
    }
  }
}
