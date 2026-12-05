import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fraudshield/core/protection_engine.dart';
import 'package:fraudshield/core/settings_store.dart';
import 'package:fraudshield/screens/dashboard_screen.dart';
import 'package:fraudshield/screens/link_trust_screen.dart';
import 'package:fraudshield/screens/search_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'helpers.dart';

/// Owner request 2026-12-05: "open suspicious links after a warning" and trusted chats must be easy to find - their own
/// page with a short guide, reachable from the home screen and from search; the same panel as in Settings.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeNative native;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    native = FakeNative()..install();
    native.notifAccess = true;
  });
  tearDown(() => native.remove());

  void tall(WidgetTester t) {
    t.view.physicalSize = const Size(800, 4000);
    t.view.devicePixelRatio = 1.0;
    addTearDown(t.view.reset);
  }

  testWidgets('the page explains how it works and holds both choices', (t) async {
    tall(t);
    await t.pumpWidget(const MaterialApp(home: LinkTrustScreen()));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('lt-guide')), findsOneWidget);
    expect(find.text('How link protection works'), findsOneWidget);
    expect(find.byKey(const Key('lt-no-access')), findsNothing);
    expect(find.byKey(const Key('trust-open-suspicious')), findsOneWidget);
    expect(find.byKey(const Key('trust-chat-add')), findsOneWidget);
    await t.tap(find.byKey(const Key('trust-open-suspicious')));
    await t.pumpAndSettle();
    expect(native.trustOpen, isTrue);
  });

  testWidgets('without notification access the page says link checks are off, with a button', (t) async {
    tall(t);
    native.notifAccess = false;
    await t.pumpWidget(const MaterialApp(home: LinkTrustScreen()));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('lt-no-access')), findsOneWidget);
    expect(find.text('Turn on'), findsOneWidget);
  });

  testWidgets('home: Link protection opens the page; the tile shows trusted chats and the choice', (t) async {
    t.view.physicalSize = const Size(800, 3200);
    t.view.devicePixelRatio = 1.0;
    addTearDown(t.view.reset);
    native.trustChats = [{'app': 'whatsapp', 'id': '+91 98765 43210'}, {'app': 'telegram', 'id': 'Deals India'}];
    final engine = ProtectionEngine(api: apiWith((r) async => jsonResponse(200, {})));
    await t.pumpWidget(MaterialApp(home: DashboardScreen(engine: engine, api: apiWith((r) async => jsonResponse(200, {})),
        autoStart: false, onLogout: () {})));
    await t.pumpAndSettle();
    expect(find.text('2 trusted chats · suspicious links blocked'), findsOneWidget);
    await t.tap(find.byKey(const Key('link-trust-tile')));
    await t.pumpAndSettle();
    expect(find.byType(LinkTrustScreen), findsOneWidget);
    await t.tap(find.byKey(const Key('trust-open-suspicious')));
    await t.pumpAndSettle();
    await t.pageBack();
    await t.pumpAndSettle();
    expect(find.text('2 trusted chats · suspicious links open after a warning'), findsOneWidget, reason: 'tile refreshed on return');
    // changed while the app was in the background: shown again when it comes back
    native.trustChats = [];
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.pumpAndSettle();
    expect(find.text('0 trusted chats · suspicious links open after a warning'), findsOneWidget);
    await t.tap(find.text('Link protection'));
    await t.pumpAndSettle();
    expect(find.byType(LinkTrustScreen), findsOneWidget);
  });

  test('search finds it by everyday words (English and Hindi)', () {
    final index = featureIndex(engine: ProtectionEngine(api: apiWith((r) async => jsonResponse(200, {})), settings: SettingsStore()));
    String best(String q) => (index.where((e) => e.score(q) > 0).toList()..sort((a, b) => b.score(q).compareTo(a.score(q)))).first.en;
    expect(best('trusted chat'), 'Trusted chats');
    expect(best('whatsapp number'), 'Trusted chats');
    expect(best('open anyway'), 'Open suspicious links after a warning');
    expect(best('भरोसेमंद'), 'Trusted chats');
  });
}
