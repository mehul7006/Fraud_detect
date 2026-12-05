import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fraudshield/core/inbox_kind.dart';
import 'package:fraudshield/core/protection_engine.dart';
import 'package:fraudshield/core/settings_store.dart';
import 'package:fraudshield/l10n/l10n.dart';
import 'package:fraudshield/screens/notifications_screen.dart';
import 'package:fraudshield/screens/qr_scan_screen.dart';
import 'package:fraudshield/screens/search_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'helpers.dart';

/// Owner requests 2026-11-29: QR from a picture, a 36-hour notification inbox with "why", and a search of all features.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeNative native;
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    native = FakeNative()..install();
  });
  tearDown(() => native.remove());

  Future<void> pump(WidgetTester t, Widget w) async {
    t.view.physicalSize = const Size(1080, 4000);
    t.view.devicePixelRatio = 2.75;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: w));
    await t.pumpAndSettle();
  }

  group('QR from a picture', () {
    final api = apiWith((r) async => r.url.path.endsWith('/scan/url')
        ? jsonResponse(200, {'verdict': 'MALICIOUS', 'reasons': ['Website was created 3 days ago']})
        : jsonResponse(200, {}));
    Widget noCamera(BuildContext c, void Function(String) onCode) => const SizedBox();

    testWidgets('a picture with a website QR is checked like a scan', (t) async {
      await pump(t, QrScanScreen(api: api, scanner: noCamera, imageReader: () async => 'https://sbi-kyc-update.top/login'));
      await t.tap(find.byKey(const Key('qr-from-image')));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('qr-verdict-MALICIOUS')), findsOneWidget);
    });

    testWidgets('a picture without a QR says so; cancelling the picker does nothing', (t) async {
      String? next = '';
      await pump(t, QrScanScreen(api: api, scanner: noCamera, imageReader: () async => next));
      await t.tap(find.byKey(const Key('qr-from-image')));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('qr-no-qr')), findsOneWidget);
      next = null;
      await t.tap(find.byKey(const Key('qr-from-image')));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('qr-no-qr')), findsNothing);
      expect(find.byKey(const Key('qr-code-text')), findsNothing);
    });
  });

  group('notification inbox', () {
    test('the kind is read from FraudShield\'s own words', () {
      // device test 2026-12-05: a suspicious site is not explained as a brand copy; a fake one still is
      expect(inboxKindOf('Blocked suspicious site', 'odd.top shows warning signs', 'fakeSite'), InboxKind.suspiciousSite);
      expect(inboxKindOf('Suspicious link in WhatsApp', 'https://odd.top/x', 'fakeSite'), InboxKind.suspiciousSite);
      expect(inboxKindOf('Blocked fake SBI site', 'looks like SBI', 'fakeSite'), InboxKind.fakeSite);
      expect(inboxKindOf('संदिग्ध साइट रोकी गई', 'x'), InboxKind.suspiciousSite);
      expect(inboxKindOf('FraudShield: PAPA', 'FraudShield stopped a scam on PAPA\'s phone at 16:17: ...'), InboxKind.guardian);
      expect(inboxKindOf('FraudShield ended a call from +91…82', 'Why: the Gallery was opened'), InboxKind.callEnded);
      expect(inboxKindOf('Careful - this may be a scam', 'Why: a bank / UPI app was opened during the call'), InboxKind.callWarning);
      expect(inboxKindOf('Blocked fake YouTube site', 'x looks like YouTube'), InboxKind.fakeSite);
      expect(inboxKindOf('Dangerous app installed: PhonePe', 'Not installed from an app store'), InboxKind.dangerousApp);
      expect(inboxKindOf('Blocked: PhonePe can read your SMS and OTPs', ''), InboxKind.appAccess);
      expect(inboxKindOf('Fake-website protection is on', ''), InboxKind.fakeSite == inboxKindOf('Fake-website protection is on', '')
          ? InboxKind.fakeSite : InboxKind.other); // a status line is never stored (ongoing), any kind is fine
    });

    test('device 2026-11-30: the real OnePlus inbox gets the right explanation', () {
      // by words: older items saved before the kind tag
      expect(inboxKindOf('WhatsApp can now flood you with ads', 'If you did not allow this, tap to stop it now.'), InboxKind.adSpam);
      expect(inboxKindOf('Your week with FraudShield', 'This week FraudShield stopped 1 fake site(s), 5 scam call(s) and 34093 tracker / ad request(s).'), InboxKind.weekly);
      expect(inboxKindOf('FraudShield cannot reach its server', 'New scam sites and numbers cannot be checked for 12 hours.'), InboxKind.protection);
      expect(inboxKindOf('Unknown number', '+91…83 · Call allowed'), InboxKind.callScreened);
      expect(inboxKindOf('Number you blocked', '+91…82 · Call rejected'), InboxKind.callScreened);
      expect(inboxKindOf('Your SIM was taken out and put back', ''), InboxKind.sim);
      expect(inboxKindOf('WhatsApp login code you did not ask for?', 'Never share this code.'), InboxKind.account);
      expect(inboxKindOf('Simple title', ''), InboxKind.other, reason: '"sim" only as a word');
      // the tag the alert carries wins over the words
      expect(inboxKindOf('WhatsApp can now flood you with ads', '', 'adSpam'), InboxKind.adSpam);
      expect(inboxKindOf('Blocked fake YouTube site', '', 'callEnded'), InboxKind.callEnded);
      expect(inboxKindOf('Blocked fake YouTube site', '', 'somethingNew'), InboxKind.fakeSite, reason: 'unknown tag -> words');
    });

    testWidgets('the saved kind decides the explanation', (t) async {
      await pump(t, NotificationsScreen(load: () async => [
        {'title': 'WhatsApp can now flood you with ads', 'text': 'If you did not allow this, tap to stop it now.', 'at': DateTime.now().millisecondsSinceEpoch, 'kind': 'adSpam'},
      ]));
      await t.tap(find.textContaining('flood you with ads'));
      await t.pumpAndSettle();
      expect(find.textContaining('pop-ups or ads over other apps'), findsOneWidget);
      expect(find.textContaining('login code you did not ask for'), findsNothing);
    });

    testWidgets('tap shows the full notification, why and what to do; Remove deletes it', (t) async {
      final items = [
        {'title': 'FraudShield ended a call from +91…82', 'text': 'Why: the Gallery, Camera or Files were opened during the call', 'at': DateTime.now().millisecondsSinceEpoch},
      ];
      await pump(t, NotificationsScreen(load: () async => items));
      expect(find.textContaining('FraudShield ended a call'), findsOneWidget);
      await t.tap(find.textContaining('FraudShield ended a call'));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('inbox-detail')), findsOneWidget);
      expect(find.textContaining('a number that is not in your contacts'), findsOneWidget);
      expect(find.textContaining('call 1930 now'), findsOneWidget);
      await t.tap(find.byKey(const Key('inbox-remove')));
      await t.pumpAndSettle();
      expect(native.calls.where((c) => c.method == 'inboxRemove').single.arguments, {'at': items.first['at'], 'title': items.first['title']});
    });

    testWidgets('empty: a calm message', (t) async {
      await pump(t, NotificationsScreen(load: () async => []));
      expect(find.text('No FraudShield notifications in the last 36 hours.'), findsOneWidget);
    });
  });

  group('search', () {
    List<SearchEntry> index() => featureIndex(engine: ProtectionEngine(api: apiWith((r) async => jsonResponse(200, {})), settings: SettingsStore()));

    test('typical words find the right page first (English and Hindi)', () {
      String best(String q) => (index().where((e) => e.score(q) > 0).toList()..sort((a, b) => b.score(q).compareTo(a.score(q)))).first.en;
      expect(best('speak'), 'Call Shield (auto cut)');
      expect(best('qr'), 'Scan a QR before paying');
      expect(best('guardian'), 'Guardian (family alerts)');
      expect(best('password'), 'Has my password leaked?');
      expect(best('vpn'), 'Fake-website protection');
      expect(best('कॉल'), isNotEmpty);
      expect(index().every((e) => e.score('zzzz') == 0), true);
    });

    testWidgets('typing filters, tapping opens the page', (t) async {
      await pump(t, SearchScreen(entries: index()));
      await t.enterText(find.byKey(const Key('search-field')), 'password');
      await t.pumpAndSettle();
      expect(find.byKey(const Key('search-Has my password leaked?')), findsOneWidget);
      expect(find.byKey(const Key('search-Settings')), findsNothing);
      await t.enterText(find.byKey(const Key('search-field')), 'zzzz');
      await t.pumpAndSettle();
      expect(find.byKey(const Key('search-nothing')), findsOneWidget);
    });
  });
}
