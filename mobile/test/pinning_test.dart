import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fraudshield/core/pinning.dart';

/// 8.9 certificate pinning: release + https only, fail-safe date, and the Dart copy equals the asset file.
void main() {
  test('pinned only in release builds over https, and only until the fail-safe date', () {
    final now = DateTime.utc(2026, 12, 3);
    expect(shouldPin(release: true, baseUrl: 'https://api.example.in/api/v1', now: now), isTrue);
    expect(shouldPin(release: false, baseUrl: 'https://api.example.in/api/v1', now: now), isFalse, reason: 'debug / tests');
    expect(shouldPin(release: true, baseUrl: 'http://10.0.2.2:8080/api/v1', now: now), isFalse);
    expect(shouldPin(release: true, baseUrl: 'https://api.example.in/api/v1', now: DateTime.utc(2028, 6, 2)), isFalse,
        reason: 'after kPinUntil an old app must not lock itself out');
    expect(shouldPin(release: true, baseUrl: 'https://api.example.in/api/v1', now: now, enabled: false), isFalse);
  });

  test('the four roots: Let\'s Encrypt X1 + X2, ZeroSSL USERTrust RSA + ECC; Dart copy == asset', () {
    final asset = File('assets/pins/api-roots.pem').readAsStringSync();
    final blocks = RegExp(r'-----BEGIN CERTIFICATE-----[\s\S]*?-----END CERTIFICATE-----').allMatches(asset).map((m) => m.group(0)!).toList();
    expect(blocks, hasLength(4));
    for (final b in blocks) {
      expect(kApiRootsPem.contains(b), isTrue);
    }
    // a context built from them must load (valid PEM)
    expect(() => SecurityContext(withTrustedRoots: false).setTrustedCertificatesBytes(kApiRootsPem.codeUnits), returnsNormally);
  });
}
