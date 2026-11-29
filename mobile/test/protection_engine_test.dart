import 'package:flutter_test/flutter_test.dart';
import 'package:fraudshield/core/protection_engine.dart';

void main() {
  test('popup reasons: repeats and a shorter copy of a longer reason are shown once', () {
    expect(ProtectionEngine.distinctReasons([
      'Can read/receive SMS',
      'Installed from outside the app store',
      'Installed from outside the app store',
      'Installed from outside the app store and can read your SMS and control the screen - how banking trojans steal OTPs',
      'Can read/receive SMS',
    ]), [
      'Can read/receive SMS',
      'Installed from outside the app store and can read your SMS and control the screen - how banking trojans steal OTPs',
    ]);
  });

  test('detects forwarded response', () {
    expect(ProtectionEngine.looksForwarded('Voice call forwarding: active, forwarded to +919876543210'), true);
  });
  test('detects not forwarded response', () {
    expect(ProtectionEngine.looksForwarded('Call forwarding not forwarded'), false);
    expect(ProtectionEngine.looksForwarded('Service is inactive'), false);
  });
}
