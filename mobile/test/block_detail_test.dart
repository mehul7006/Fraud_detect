import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fraudshield/l10n/app_localizations.dart';
import 'package:fraudshield/screens/block_detail_screens.dart';
import 'package:fraudshield/screens/blocking_screen.dart';

/// Owner request 2026-12-03: "show the customer what FraudShield does" - every block per app and per type, with the
/// time and the reason.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const ch = MethodChannel('com.fraudshield.app/native');
  final at = DateTime(2026, 12, 3, 22, 41).millisecondsSinceEpoch;
  late List<MethodCall> calls;

  Map<String, dynamic> flipkart() => {
        'uid': 10234, 'package': 'com.flipkart.android', 'label': 'Flipkart', 'total': 42,
        'byCategory': {'ads': 30, 'trackers': 12},
        'domains': [
          {'domain': 'googleads.g.doubleclick.net', 'category': 'ads', 'count': 30, 'firstAt': at - 3600000, 'lastAt': at},
          {'domain': 'app-measurement.com', 'category': 'trackers', 'count': 12, 'firstAt': at - 7200000, 'lastAt': at - 60000},
        ],
        'recent': [
          {'at': at, 'domain': 'googleads.g.doubleclick.net', 'category': 'ads', 'label': 'Flipkart'},
        ],
      };

  setUp(() {
    calls = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(ch, (c) async {
      calls.add(c);
      switch (c.method) {
        case 'blockStats':
          return {'total': 43, 'byCategory': {'ads': 30, 'trackers': 12, 'malware': 0, 'scam': 1, 'internetCut': 0},
            'byApp': [{'uid': 10234, 'package': 'com.flipkart.android', 'label': 'Flipkart', 'count': 42, 'byCategory': {'ads': 30, 'trackers': 12}}],
            'topDomains': [], 'estimatedBytesSaved': 840000,
            'recent': [{'at': at, 'domain': 'sbi-kyc-update.top', 'category': 'scam', 'label': 'Chrome'}]};
        case 'blockAppDetail': return flipkart();
        case 'blockRecent':
          return {'items': [
            {'at': at, 'domain': 'googleads.g.doubleclick.net', 'category': 'ads', 'label': 'Flipkart'},
            {'at': at - 1000, 'domain': 'sbi-kyc-update.top', 'category': 'scam', 'label': 'Chrome'},
          ]};
      }
      return null;
    });
  });

  Future<void> pump(WidgetTester t, Widget w) async {
    t.view.physicalSize = const Size(1080, 4000);
    t.view.devicePixelRatio = 2.5;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales, home: w));
    await t.pumpAndSettle();
  }

  testWidgets('an app\'s page: every blocked address with count, first / last time and the reason', (t) async {
    await pump(t, AppBlocksScreen(uid: 10234, label: 'Flipkart', loader: (u, d) async => flipkart()));
    expect(find.textContaining('blocked 42 request(s) from this app'), findsOneWidget);
    expect(find.text('30 Ads'), findsOneWidget);
    expect(find.text('12 Trackers'), findsOneWidget);
    expect(find.textContaining('An advertising server'), findsOneWidget, reason: 'the reason is shown');
    expect(find.text('googleads.g.doubleclick.net'), findsWidgets);
    expect(find.textContaining('30 time(s) · first'), findsOneWidget);
    expect(find.text('Latest blocks'), findsOneWidget);
  });

  testWidgets('statistics: tap an app -> its page; latest blocks with the time', (t) async {
    await pump(t, const BlockingStatsScreen());
    expect(find.text('30 Ads · 12 Trackers'), findsOneWidget);
    expect(find.text('sbi-kyc-update.top'), findsOneWidget, reason: 'a fake site in the latest blocks');
    await t.tap(find.byKey(const Key('stats-app-com.flipkart.android')));
    await t.pumpAndSettle();
    expect(calls.last.method, 'blockAppDetail');
    expect((calls.last.arguments as Map)['uid'], 10234);
    expect(find.byType(AppBlocksScreen), findsOneWidget);
  });

  testWidgets('older blocks (before exact times were kept) show their days, and the counts match the list', (t) async {
    final older = {...flipkart(), 'domains': [
      {'domain': 'ads.flipkart.net', 'category': 'ads', 'count': 8479, 'firstAt': DateTime(2026, 11, 27).millisecondsSinceEpoch,
        'lastAt': DateTime(2026, 12, 3, 23, 59).millisecondsSinceEpoch, 'exact': false}], 'byCategory': {'ads': 8479}, 'total': 8479, 'recent': []};
    await pump(t, AppBlocksScreen(uid: 10234, label: 'Flipkart', loader: (u, d) async => older));
    expect(find.textContaining('8479 time(s) · 27 Nov – 3 Dec'), findsOneWidget);
    expect(find.text('8479 Ads'), findsOneWidget);
    expect(find.textContaining('Nothing blocked'), findsNothing);
  });

  testWidgets('statistics also show everything else FraudShield stopped, with counts', (t) async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(ch, (c) async {
      switch (c.method) {
        case 'blockStats': return {'total': 0, 'byCategory': {}, 'byApp': [], 'topDomains': [], 'estimatedBytesSaved': 0, 'recent': []};
        case 'apkGuardOverview': return {'files': [{'id': 'a'}, {'id': 'b'}], 'apps': [{'installed': true, 'internetBlocked': true}]};
        case 'callGuardLog': return [{'action': 'REJECT'}, {'action': 'SILENCE'}, {'action': 'ALLOW'}];
        case 'inbox': return [{'title': 'Scam message in Messages?', 'text': 'x', 'kind': 'scamMessage'}, {'title': 'Your week', 'text': '', 'kind': 'weekly'}];
      }
      return null;
    });
    await pump(t, const BlockingStatsScreen());
    expect(find.text('Everything FraudShield stopped'), findsOneWidget);
    Text pill(String key) => t.widget<Text>(find.descendant(of: find.byKey(Key(key)), matching: find.byType(Text)).last);
    expect(find.descendant(of: find.byKey(const Key('stopped-files')), matching: find.text('2')), findsOneWidget);
    expect(find.descendant(of: find.byKey(const Key('stopped-apps')), matching: find.text('1')), findsOneWidget);
    expect(find.descendant(of: find.byKey(const Key('stopped-calls')), matching: find.text('2')), findsOneWidget);
    expect(find.descendant(of: find.byKey(const Key('stopped-warnings')), matching: find.text('1')), findsOneWidget, reason: 'the weekly summary is not a warning');
    pill('stopped-files');
  });

  testWidgets('a failed load says so instead of spinning for ever (device 2026-12-03)', (t) async {
    await pump(t, AppBlocksScreen(uid: 1, label: 'X', loader: (u, d) async => throw MissingPluginException('blockAppDetail')));
    expect(find.byKey(const Key('block-load-error')), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('timeline: every block newest first, filter by type', (t) async {
    await pump(t, const BlockTimelineScreen());
    expect(find.text('Each block, newest first'), findsOneWidget);
    expect(find.text('sbi-kyc-update.top'), findsOneWidget);
    await t.tap(find.byKey(const Key('tl-scam')));
    await t.pumpAndSettle();
    expect((calls.last.arguments as Map)['category'], 'scam');
    expect(find.textContaining('A fake or dangerous website'), findsOneWidget);
  });
}
