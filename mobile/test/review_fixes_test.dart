import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fraudshield/core/weekly_report.dart';
import 'package:fraudshield/l10n/l10n.dart';
import 'package:fraudshield/screens/qr_scan_screen.dart';
import 'package:fraudshield/screens/scam_stop_screen.dart';
import 'helpers.dart';

/// Review batches 20.5 / 20.7 / 21: behaviour the reviewers asked for.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeNative native;
  setUp(() => native = FakeNative()..install());
  tearDown(() => native.remove());

  Future<void> scan(WidgetTester t, String code) async {
    t.view.physicalSize = const Size(1080, 4000);
    t.view.devicePixelRatio = 2.75;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales,
      home: QrScanScreen(key: UniqueKey(), api: apiWith((r) async => jsonResponse(200, {})),
          scanner: (c, onCode) => TextButton(key: const Key('fake-scan'), onPressed: () => onCode(code), child: const Text('scan'))),
    ));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('fake-scan')));
    await t.pumpAndSettle();
  }

  testWidgets('20.5: a QR for another app / setting is a "do not open" warning, not plain text', (t) async {
    for (final c in ['intent://scan/#Intent;scheme=zxing;end', 'javascript:alert(1)', 'WIFI:S:Free;T:WPA;P:x;;', 'tel:+919876543210', 'market://details?id=x']) {
      await scan(t, c);
      expect(find.byKey(const Key('qr-other-app')), findsOneWidget, reason: c);
      expect(find.byKey(const Key('qr-plain')), findsNothing, reason: c);
    }
    await scan(t, 'Table 12 - thank you!');
    expect(find.byKey(const Key('qr-plain')), findsOneWidget);
  });

  testWidgets('20.5: an over-long "payment" QR is called suspicious and never sent', (t) async {
    await scan(t, 'upi://pay?pa=x@ybl&tn=${'A' * 2100}');
    expect(find.byKey(const Key('qr-too-long')), findsOneWidget);
  });

  test('20.7: distinct sites, malware counted, "at least" when the 50-entry list is full', () {
    final now = DateTime(2026, 11, 25, 12);
    final at = now.subtract(const Duration(hours: 1)).millisecondsSinceEpoch;
    final r = WeeklyReport.from(now: now,
        recentBlocks: [for (var i = 0; i < 3; i++) {'domain': 'sbi-kyc.top', 'at': at}, {'domain': 'hdfc-x.in', 'at': at}],
        blockStats: {'byCategory': {'trackers': 4, 'ads': 2, 'malware': 3}});
    expect(r.fakeSites, 2, reason: 'the same site re-blocked is one site');
    expect(r.malware, 3);
    expect(r.sitesCapped, isFalse);
    final full = WeeklyReport.from(now: now, recentBlocks: [for (var i = 0; i < 50; i++) {'domain': 'f$i.top', 'at': at}]);
    expect(full.sitesCapped, isTrue);
  });

  test('21: message-based digital-arrest warnings open the digital-arrest STOP variant', () {
    expect(ScamStopScreen.variantFor('DIGITAL_ARREST_MESSAGE'), StopVariant.digitalArrest);
  });
}
