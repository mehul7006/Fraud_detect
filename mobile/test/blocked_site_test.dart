import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fraudshield/core/protection_engine.dart';
import 'package:fraudshield/screens/dashboard_screen.dart';
import 'package:fraudshield/screens/fake_site_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'helpers.dart';

/// Device finding (POCO M6 Pro, 2026-11-25): a fake bank link from WhatsApp was blocked, but Firefox only said
/// "Address not found" - it looked like "not blocked". Now the blocked site opens FraudShield's own warning page.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeNative native;
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    native = FakeNative()..install();
  });
  tearDown(() => native.remove());

  Future<void> pump(WidgetTester t) async {
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 2.75;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(home: DashboardScreen(
        engine: ProtectionEngine(api: apiWith((r) async => jsonResponse(200, {}))),
        api: apiWith((r) async => jsonResponse(200, {})), autoStart: false, onLogout: () {})));
    await t.pumpAndSettle();
  }

  testWidgets('blocked fake bank site -> full warning page naming the brand and the real site, shown once', (t) async {
    native.blockedSite = {'domain': 'indianbank-kyc.online', 'brand': 'Indian Bank', 'officialUrl': 'https://www.indianbank.in', 'app': 'Firefox'};
    await pump(t);
    expect(find.byType(FakeSiteScreen), findsOneWidget);
    expect(find.text('This looks like Indian Bank but is NOT Indian Bank'), findsOneWidget);
    expect(find.textContaining('Address not found'), findsOneWidget, reason: "explains the browser's message is the block");
    expect(find.text('Opened from: Firefox'), findsOneWidget);
    expect(find.text('Blocked by FraudShield - this site has no internet access on your phone'), findsOneWidget); // owner 2026-12-02
    expect(native.blockedSite, isNull, reason: 'taken once - never shown twice');
  });

  testWidgets('blocked scam site without a brand -> red alert, not a broken-looking page', (t) async {
    native.blockedSite = {'domain': 'win-lottery-now.top', 'brand': '', 'officialUrl': '', 'app': ''};
    await pump(t);
    expect(find.byType(FakeSiteScreen), findsNothing);
    expect(find.text('Blocked by FraudShield - no internet access for this site'), findsOneWidget);
    expect(find.textContaining('win-lottery-now.top'), findsOneWidget);
  });

  testWidgets('nothing blocked -> nothing shown', (t) async {
    await pump(t);
    expect(find.byType(FakeSiteScreen), findsNothing);
    expect(find.text('Blocked by FraudShield - no internet access for this site'), findsNothing);
  });

  testWidgets('history button shows the open-threat count from /threats/summary', (t) async {
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 2.75;
    addTearDown(t.view.reset);
    final api = apiWith((r) async => r.url.path.endsWith('/threats/summary')
        ? jsonResponse(200, {'total': 9, 'open': 3, 'byType': {}, 'bySeverity': {}}) : jsonResponse(200, {}));
    await t.pumpWidget(MaterialApp(home: DashboardScreen(
        engine: ProtectionEngine(api: api), api: api, autoStart: false, onLogout: () {})));
    await t.pumpAndSettle();
    expect(find.descendant(of: find.byKey(const Key('history-button')), matching: find.text('3')), findsOneWidget);
    expect(find.byTooltip('Threat history - 3 open'), findsOneWidget);
  });
}
