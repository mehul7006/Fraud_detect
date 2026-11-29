import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fraudshield/core/protection_engine.dart';
import 'package:fraudshield/l10n/l10n.dart';
import 'package:fraudshield/screens/app_detail_screen.dart';
import 'package:fraudshield/screens/check_message_screen.dart';
import 'package:fraudshield/screens/permissions_screen.dart';
import 'package:fraudshield/screens/dashboard_screen.dart';
import 'package:fraudshield/screens/drills_screen.dart';
import 'package:fraudshield/screens/guardian_screen.dart';
import 'package:fraudshield/screens/recovery_kit_screen.dart';
import 'package:fraudshield/screens/safety_screen.dart';
import 'package:fraudshield/screens/scam_stop_screen.dart';
import 'package:fraudshield/screens/fake_site_screen.dart';
import 'package:fraudshield/screens/login_screen.dart';
import 'package:fraudshield/screens/vpn_consent_screen.dart';
import 'package:fraudshield/screens/vpn_state_screen.dart';
import 'package:fraudshield/screens/risky_apps_screen.dart';
import 'package:fraudshield/screens/settings_screen.dart';
import 'package:fraudshield/screens/sms_audit_screen.dart';
import 'package:fraudshield/screens/sms_forwarding_screen.dart';
import 'package:fraudshield/screens/takeover_wizard_screen.dart';
import 'package:fraudshield/screens/threats_screen.dart';
import 'package:fraudshield/screens/verify_email_screen.dart';
import 'package:fraudshield/screens/consent_screen.dart';
import 'package:fraudshield/screens/call_guard_settings_screen.dart';
import 'package:fraudshield/screens/report_number_screen.dart';
import 'package:fraudshield/screens/leftover_screen.dart';
import 'package:fraudshield/screens/blocking_screen.dart';
import 'package:fraudshield/screens/blocked_calls_screen.dart';
import 'package:fraudshield/screens/phone_access_screen.dart';
import 'package:fraudshield/screens/leak_check_screen.dart';
import 'package:fraudshield/screens/qr_scan_screen.dart';
import 'package:fraudshield/screens/weekly_report_screen.dart';
import 'package:fraudshield/core/weekly_report.dart';
import 'package:fraudshield/ui/theme.dart';
import 'package:fraudshield/ui/components.dart';
import 'package:flutter/rendering.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'helpers.dart';

/// 8.12: every screen passes Flutter's accessibility guidelines (TalkBack labels, 48 dp touch targets, text contrast)
/// and still works with very large text (200 %), in English and Hindi.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeNative native;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    native = FakeNative()
      ..notifAccess = true
      ..filesAccess = true
      ..phone = true
      ..apps = [
        {'packageName': 'com.spam.app', 'label': 'Spam App', 'hasSmsPermission': true, 'hasNotificationListener': false, 'isSystem': false},
      ]
      ..install();
  });
  tearDown(() => native.remove());

  ProtectionEngine engine() => ProtectionEngine(api: apiWith((r) async => jsonResponse(200, [])));

  final screens = <String, Widget Function()>{
    'login': () => LoginScreen(onDone: () {}, api: apiWith((r) async => jsonResponse(200, {}))),
    'login (Firebase: Google + forgot password)': () => LoginScreen(onDone: () {}, auth: FakeAuth(), api: apiWith((r) async => jsonResponse(200, {}))),
    'verify email': () => VerifyEmailScreen(auth: FakeAuth(), api: apiWith((r) async => jsonResponse(200, {})), email: 'asha.verma@example.com'),
    'dashboard': () => DashboardScreen(engine: engine(), api: apiWith((r) async => jsonResponse(200, {})), autoStart: false, onLogout: () {}),
    'dashboard (worst case: forwarding unknown, offline, risky apps)': () {
      final e = engine()..status.value = {'forwarding': 'UNKNOWN', 'clone': 'ERROR', 'apps': '2 risky'};
      e.unrecognisedAnswer.value = 'कॉल आगे भेजना\nVoice: अग्रेषित नहीं किया गया\nडेटा: अग्रेषित नहीं किया गया';
      return DashboardScreen(engine: e, api: apiWith((r) async => jsonResponse(200, {})), autoStart: false, onLogout: () {});
    },
    'threats': () => ThreatsScreen(api: apiWith((r) async => jsonResponse(200, [
          {'id': 1, 'type': 'MALICIOUS_LINK', 'severity': 'HIGH', 'title': 'Dangerous link', 'detail': 'http://x', 'status': 'OPEN', 'createdAt': '2026-11-22',
            'explanationEn': 'This link pretends to be Flipkart, but it is not the real Flipkart website. The site was created only a few days ago.',
            'explanationHi': 'यह लिंक Flipkart होने का दिखावा करता है, लेकिन यह Flipkart की असली वेबसाइट नहीं है।'}
        ]))),
    'settings': () => SettingsScreen(engine: engine()),
    'risky apps': () => RiskyAppsScreen(engine: engine()),
    'sms audit': () => const SmsAuditScreen(),
    'sms forwarding': () => const SmsForwardingScreen(),
    'secure whatsapp (attack in progress)': () => TakeoverWizardScreen(app: 'whatsapp', api: apiWith((r) async => jsonResponse(200, [
          {'id': 1, 'type': 'WHATSAPP_TAKEOVER', 'severity': 'CRITICAL', 'title': 'x', 'detail': 'Unrequested login code', 'status': 'OPEN',
           'createdAt': DateTime.now().toUtc().toIso8601String()},
        ]))),
    'secure whatsapp (all clear)': () => TakeoverWizardScreen(app: 'whatsapp', api: apiWith((r) async => jsonResponse(200, []))),
    'telegram wizard': () => const TakeoverWizardScreen(app: 'telegram'),
    'vpn consent (12.1)': () => const VpnConsentScreen(),
    'permissions (all in one place)': () => const PermissionsScreen(),
    'scam STOP (15.3)': () => const ScamStopScreen(speakOnOpen: false),
    'recovery kit (15.6)': () => const RecoveryKitScreen(),
    'scam help hub (15.x)': () => const SafetyScreen(),
    'live scam guard (15.2)': () => const ScamGuardScreen(),
    'drills (15.10)': () => const DrillsScreen(),
    'guardian (15.8)': () => const GuardianScreen(),
    'guardian auto-alerts (19.2)': () => GuardianScreen(api: apiWith((r) async => jsonResponse(200, {
          'myGuardians': [{'id': 1, 'name': 'Guardian 1', 'since': '2026-11-25T10:00:00Z'}],
          'iProtect': [{'id': 2, 'name': 'Papa', 'since': '2026-11-25T10:00:00Z'}]}))),
    'check a message (14.4)': () => CheckMessageScreen(api: apiWith((r) async => jsonResponse(200, {})),
        initialText: 'Dear customer aapka SBI account aaj block ho jayega, KYC pending hai. Turant update karein'),
    'risky app detail (13.8)': () => AppDetailScreen(engine: engine(), app: const RiskyApp('com.x.torch', 'Torch Pro', 80, 'MALICIOUS',
        ['Asks for your contacts and SMS, which a torch app does not need'], audit: {'grantedPermissions': ['android.permission.READ_SMS']})),
    'vpn protection (12.10)': () => const VpnStateScreen(),
    'fake site (10.11)': () => const FakeSiteScreen(site: FakeSite(url: 'https://fleepkart.com/big-billion-days', brand: 'Flipkart',
        officialUrl: 'https://www.flipkart.com', reasons: ['Looks like Flipkart but is not Flipkart: Misspells "flipkart" by 2 letters', 'Website was created only 3 days ago'])),
    'consent (first start)': () => ConsentScreen(onAccept: () {}, onDecline: () {}),
    'call guard settings (16.x)': () => CallGuardSettingsScreen(api: apiWith((r) async => jsonResponse(200, {}))),
    'call shield settings (21.11)': () => CallGuardSettingsScreen(api: apiWith((r) async => jsonResponse(200, {})),
        callShieldLoad: () async => {'enabled': true, 'cutOnOtp': true, 'cutOnRemoteApp': true, 'declineUnknownVideo': true,
          'declineAllUnknownVoip': false, 'canEndCalls': false, 'canJudgeCallers': false, 'notificationAccess': false, 'usageAccess': false},
        callShieldSet: (k, on) async => {}),
    'STOP - digital arrest, call ended (21.10)': () => const ScamStopScreen(speakOnOpen: false, variant: StopVariant.digitalArrest, callEnded: true),
    'report a number (16.x)': () => ReportNumberScreen(api: apiWith((r) async => jsonResponse(200, {})), number: '+919876543210'),
    'blocked calls (16.x)': () => BlockedCallsScreen(api: apiWith((r) async => jsonResponse(200, []))),
    'leftover cleaner (17.x)': () => const LeftoverScreen(),
    'ad blocking (18.x)': () => const BlockingScreen(adsInBuild: true),
    'blocking stats (18.x)': () => const BlockingStatsScreen(),
    'leak check (20.6)': () => const LeakCheckScreen(),
    'QR scanner (20.5, result shown)': () => QrScanScreen(
        api: apiWith((r) async => jsonResponse(200, {'verdict': 'SUSPICIOUS', 'reasons': ['Website was created 3 days ago']})),
        scanner: (c, onCode) => Center(child: FilledButton(onPressed: () => onCode('https://x.top'), child: const Text('Scan')))),
    'weekly report (20.7)': () => WeeklyReportScreen(loader: () async => const WeeklyReport(
        fakeSites: 2, calls: 3, trackers: 200, ads: 10, threats: 1, openThreats: 1, protectionsOff: 1, topSites: ['fleepkart.com'])),
    'who can access my phone': () => PhoneAccessScreen(loader: () async => [
          {'packageName': 'com.fake.otp', 'label': 'Free Recharge', 'kinds': ['SMS_READ', 'OVERLAY', 'SCREEN_CONTROL'], 'risk': 'HIGH',
           'internetBlocked': false, 'installer': null},
          {'packageName': 'com.anydesk.anydeskandroid', 'label': 'AnyDesk', 'kinds': ['REMOTE_ACCESS'], 'risk': 'HIGH',
           'internetBlocked': true, 'autoBlocked': true, 'installer': 'com.android.vending'},
        ]),
  };

  Future<void> pump(WidgetTester t, Widget w,
      {Locale locale = const Locale('en'), double textScale = 1, Brightness brightness = Brightness.light}) async {
    t.view.physicalSize = const Size(1080, 2340); // a common phone (Pixel 5 / Redmi Note 12), 2.75 dpr
    t.view.devicePixelRatio = 2.75;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: buildTheme(brightness), // the real Aurora theme, so the contrast check sees the colours users see
      builder: (c, child) => MediaQuery(data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(textScale)), child: child!),
      home: w,
    ));
    await t.pumpAndSettle();
  }

  testWidgets('shield ring is read as words, quick-action labels are never cut off at 200 % text', (t) async {
    final h = t.ensureSemantics();
    await pump(t, Scaffold(body: Column(children: [
      const ProtectionRing(on: 5, total: 6),
      SizedBox(width: 160, child: QuickAction(icon: Icons.school_rounded, feature: Feature.device,
          label: 'Check a message before you reply to it', onTap: () {})),
    ])), textScale: 2.0);
    expect(find.bySemanticsLabel('5 of 6 protections on'), findsOneWidget);
    final p = t.renderObject<RenderParagraph>(find.text('Check a message before you reply to it'));
    expect(p.didExceedMaxLines, isFalse, reason: 'label must wrap, not end in "..."');
    h.dispose();
  });

  for (final e in screens.entries) {
    for (final b in Brightness.values) {
      testWidgets('${e.key}: TalkBack labels, 48 dp touch targets, readable contrast (${b.name})', (t) async {
        final h = t.ensureSemantics();
        await pump(t, e.value(), brightness: b);
        await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(t, meetsGuideline(androidTapTargetGuideline));
        await expectLater(t, meetsGuideline(textContrastGuideline));
        h.dispose();
      });
    }

    for (final locale in const [Locale('en'), Locale('hi')]) {
      testWidgets('${e.key}: 200 % text in ${locale.languageCode} - nothing overflows', (t) async {
        await pump(t, e.value(), locale: locale, textScale: 2.0);
        expect(t.takeException(), isNull, reason: 'layout overflow / error at 200 % text');
      });
    }
  }
}
