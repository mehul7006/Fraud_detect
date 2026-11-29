import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fraudshield/core/permissions.dart';
import 'package:fraudshield/core/weekly_report.dart';
import 'package:fraudshield/l10n/l10n.dart';
import 'package:fraudshield/screens/qr_scan_screen.dart';
import 'package:fraudshield/screens/safety_screen.dart';
import 'package:fraudshield/screens/weekly_report_screen.dart';
import 'helpers.dart';

/// 20.5 QR scanner (camera faked) and 20.7 weekly safety report.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeNative native;
  setUp(() => native = FakeNative()..install());
  tearDown(() => native.remove());

  Future<void> pump(WidgetTester t, Widget w) async {
    t.view.physicalSize = const Size(1080, 4000);
    t.view.devicePixelRatio = 2.75;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: w,
    ));
    await t.pumpAndSettle();
  }

  /// a fake camera: one button that "sees" [code]
  QrScannerBuilder camera(String code) =>
      (c, onCode) => Center(child: TextButton(key: const Key('fake-camera'), onPressed: () => onCode(code), child: const Text('see QR')));

  group('20.5 QR scanner', () {
    final bodies = <String, Map>{};
    final api = apiWith((r) async {
      bodies[r.url.path] = jsonDecode(r.body) as Map;
      if (r.url.path.endsWith('/scan/upi')) {
        return jsonResponse(200, {'verdict': 'MALICIOUS', 'score': 90, 'kind': 'COLLECT', 'reasons': ['This QR asks to COLLECT money from you.'],
          'payee': {'vpa': 'refund.desk@ybl'}});
      }
      if (r.url.path.endsWith('/scan/url')) {
        return jsonResponse(200, {'verdict': 'MALICIOUS', 'reasons': ['Website was created 3 days ago'],
          'impersonatedBrand': 'SBI', 'officialUrl': 'https://onlinesbi.sbi'});
      }
      return jsonResponse(200, {});
    });
    setUp(bodies.clear);

    testWidgets('UPI QR -> UPI check runs by itself with the scanned payload', (t) async {
      await pump(t, QrScanScreen(api: api, scanner: camera('upi://pay?pa=refund.desk@ybl&am=4999&mode=collect')));
      await t.tap(find.byKey(const Key('fake-camera')));
      await t.pumpAndSettle();
      expect(find.byType(UpiCheckScreen), findsOneWidget);
      expect(bodies['/api/v1/scan/upi'] ?? bodies.values.first, {'qrPayload': 'upi://pay?pa=refund.desk@ybl&am=4999&mode=collect'});
      expect(find.byKey(const Key('upi-verdict-MALICIOUS')), findsOneWidget);
    });

    testWidgets('website QR -> link check, fake brand + real site shown, nothing opened', (t) async {
      await pump(t, QrScanScreen(api: api, scanner: camera('https://sbi-kyc-update.top/login')));
      await t.tap(find.byKey(const Key('fake-camera')));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('qr-verdict-MALICIOUS')), findsOneWidget);
      expect(find.text('Looks like SBI but is not. Real site: https://onlinesbi.sbi'), findsOneWidget);
      expect(native.count('openUrl'), 0);
      await t.tap(find.byKey(const Key('qr-again')));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('fake-camera')), findsOneWidget, reason: 'scan again shows the camera');
    });

    testWidgets('plain text QR -> explained, nothing sent', (t) async {
      await pump(t, QrScanScreen(api: api, scanner: camera('Table 7 - Wi-Fi password on the menu')));
      await t.tap(find.byKey(const Key('fake-camera')));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('qr-plain')), findsOneWidget);
      expect(bodies, isEmpty);
    });

    testWidgets('"Scan QR" on the UPI check fills the field and checks', (t) async {
      await pump(t, UpiCheckScreen(api: api, scanner: camera('upi://pay?pa=refund.desk@ybl&mode=collect')));
      await t.tap(find.byKey(const Key('upi-scan')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('fake-camera')));
      await t.pumpAndSettle();
      expect(find.byType(QrScanScreen), findsNothing, reason: 'the code goes back to the UPI check');
      expect(find.byKey(const Key('upi-verdict-MALICIOUS')), findsOneWidget);
    });
  });

  group('20.7 weekly report', () {
    final now = DateTime(2026, 11, 25, 12);
    int ms(DateTime d) => d.millisecondsSinceEpoch;

    test('counts only the last 7 days; each source on its own', () {
      final r = WeeklyReport.from(
        now: now,
        recentBlocks: [
          {'domain': 'indianbank-kyc.online', 'at': ms(now.subtract(const Duration(days: 1)))},
          {'domain': 'fleepkart.com', 'at': ms(now.subtract(const Duration(days: 3)))},
          {'domain': 'old-scam.top', 'at': ms(now.subtract(const Duration(days: 9)))},
        ],
        blockStats: {'total': 250, 'byCategory': {'ads': 40, 'trackers': 210, 'malware': 0}},
        callLog: [
          {'at': ms(now.subtract(const Duration(days: 2))), 'undone': false},
          {'at': ms(now.subtract(const Duration(days: 2))), 'undone': true}, // marked "not spam"
        ],
        threats: [
          {'createdAt': now.subtract(const Duration(days: 1)).toUtc().toIso8601String()},
          {'createdAt': now.subtract(const Duration(days: 20)).toUtc().toIso8601String()},
        ],
        threatSummary: {'open': 1},
        perms: const [PermItem('vpn', granted: true, required: true, kind: 'screen'),
          PermItem('overlay', granted: false, required: true, kind: 'page')],
      );
      expect([r.fakeSites, r.trackers, r.ads, r.calls, r.threats, r.openThreats, r.protectionsOff], [2, 210, 40, 1, 1, 1, 1]);
      expect(r.topSites, ['indianbank-kyc.online', 'fleepkart.com']);
      expect(WeeklyReport.from(now: now).serverOk, isFalse, reason: 'no threats list = offline, said so');
    });

    testWidgets('screen: plain sentences, offline threats said honestly, fix-permissions button', (t) async {
      await pump(t, WeeklyReportScreen(loader: () async => const WeeklyReport(
          fakeSites: 2, calls: 3, trackers: 200, ads: 10, protectionsOff: 1, serverOk: false, topSites: ['fleepkart.com'])));
      expect(find.text('5 dangerous sites and calls stopped this week'), findsOneWidget);
      expect(find.text('2 fake or scam websites blocked'), findsOneWidget);
      expect(find.text('210 tracker and ad requests blocked'), findsOneWidget);
      expect(find.text('Threat history could not be loaded (no internet)'), findsOneWidget);
      expect(find.byKey(const Key('week-perms')), findsOneWidget);
    });

    testWidgets('quiet week with everything on', (t) async {
      await pump(t, WeeklyReportScreen(loader: () async => const WeeklyReport()));
      expect(find.text('A quiet week - nothing dangerous reached you.'), findsOneWidget);
      expect(find.byKey(const Key('week-all-on')), findsOneWidget);
    });
  });
}
