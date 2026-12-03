import 'package:flutter_test/flutter_test.dart';
import 'package:fraudshield/core/inbox_kind.dart';

/// 14.4: the "scam message" alert opens with its own why / what-to-do in the inbox.
void main() {
  test('scam-message alerts get their own kind (tag first, words as fallback)', () {
    expect(inboxKindOf('Scam message in WhatsApp?', 'This message looks like a prize / lottery scam (96% sure).', 'scamMessage'),
        InboxKind.scamMessage);
    expect(inboxKindOf('Scam message in WhatsApp?', 'This message looks like a prize / lottery scam (96% sure).'), InboxKind.scamMessage);
    expect(inboxKindOf('WhatsApp में ठगी वाला मैसेज?', 'यह मैसेज इनाम / लॉटरी वाली ठगी जैसा है'), InboxKind.scamMessage);
  });
}
