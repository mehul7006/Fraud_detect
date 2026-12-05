import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fraudshield/core/protection_engine.dart';
import 'package:fraudshield/screens/settings_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'helpers.dart';

/// Owner request 2026-12-05: Settings > Suspicious links ("open after a warning") and Trusted chats.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeNative native;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    native = FakeNative()..install();
  });
  tearDown(() => native.remove());

  ProtectionEngine engine() => ProtectionEngine(api: apiWith((r) async => jsonResponse(200, {})));

  Future<void> open(WidgetTester t) async {
    t.view.physicalSize = const Size(800, 9000);
    t.view.devicePixelRatio = 1.0;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(home: SettingsScreen(engine: engine())));
    await t.pumpAndSettle();
  }

  testWidgets('the switch is off by default (suspicious links blocked) and turns on', (t) async {
    await open(t);
    final sw = find.byKey(const Key('trust-open-suspicious'));
    expect(sw, findsOneWidget);
    expect(find.textContaining('are blocked and cannot be opened'), findsOneWidget);
    await t.tap(sw);
    await t.pumpAndSettle();
    expect(native.trustOpen, isTrue);
    expect(find.textContaining('Open anyway'), findsOneWidget);
  });

  testWidgets('add a WhatsApp number and a Telegram channel, then remove one', (t) async {
    await open(t);
    await t.enterText(find.byKey(const Key('trust-chat-id')), '+91 98765 43210');
    await t.tap(find.byKey(const Key('trust-chat-add')));
    await t.pumpAndSettle();
    expect(native.trustChats, [{'app': 'whatsapp', 'id': '+91 98765 43210'}]);

    await t.tap(find.byKey(const Key('trust-chat-app')));
    await t.pumpAndSettle();
    await t.tap(find.text('Telegram').last);
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('trust-chat-id')), 'Deals India');
    await t.tap(find.byKey(const Key('trust-chat-add')));
    await t.pumpAndSettle();
    expect(native.trustChats.length, 2);
    expect(find.byKey(const Key('trust-chat-telegram-Deals India')), findsOneWidget);

    await t.tap(find.byTooltip('Remove +91 98765 43210'));
    await t.pumpAndSettle();
    expect(native.trustChats, [{'app': 'telegram', 'id': 'Deals India'}]);
  });

  testWidgets('recently seen chats are shown; one tap trusts it, ✕ checks it again', (t) async {
    native.trustRecent = [{'app': 'telegram', 'id': 'Deals India', 'at': '1'}, {'app': 'whatsapp', 'id': 'Mummy Ji', 'at': '2'}];
    await open(t);
    expect(find.text('Recently seen chats - tap one to trust it'), findsOneWidget);
    await t.tap(find.byKey(const Key('trust-recent-telegram-Deals India')));
    await t.pumpAndSettle();
    expect(native.trustChats, [{'app': 'telegram', 'id': 'Deals India'}]);
    expect(find.byKey(const Key('trust-recent-telegram-Deals India')), findsNothing, reason: 'trusted: no longer offered');
    expect(find.byKey(const Key('trust-chat-telegram-Deals India')), findsOneWidget);
    expect(find.textContaining('Trusted (1)'), findsOneWidget);
    // remove it: checks start again, and it is offered again
    await t.tap(find.byTooltip('Remove Deals India'));
    await t.pumpAndSettle();
    expect(native.trustChats, isEmpty);
    expect(find.byKey(const Key('trust-recent-telegram-Deals India')), findsOneWidget);
  });

  testWidgets('an empty entry is refused with a hint', (t) async {
    await open(t);
    await t.tap(find.byKey(const Key('trust-chat-add')));
    await t.pumpAndSettle();
    expect(find.text('Enter a phone number or the chat name'), findsOneWidget);
    expect(native.trustChats, isEmpty);
  });
}
