import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fraudshield/core/protection_engine.dart';
import 'package:fraudshield/screens/dashboard_screen.dart';
import 'package:fraudshield/screens/sms_forwarding_screen.dart';
import 'package:fraudshield/screens/takeover_wizard_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'helpers.dart';

/// "Secure WhatsApp now" (live status + checklist) and the actionable SMS-forwarding screen.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeNative native;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    native = FakeNative()..install();
  });
  tearDown(() => native.remove());

  Map<String, dynamic> threat(int id, {String detail = 'Unrequested login code', String status = 'OPEN', DateTime? at}) => {
        'id': id, 'type': 'WHATSAPP_TAKEOVER', 'severity': 'CRITICAL', 'title': 'WhatsApp takeover attempt', 'detail': detail,
        'sourceApp': 'whatsapp', 'status': status, 'createdAt': (at ?? DateTime.now().toUtc()).toIso8601String(),
      };

  Future<void> tall(WidgetTester t) async {
    t.view.physicalSize = const Size(1080, 6000);
    t.view.devicePixelRatio = 2.5;
    addTearDown(t.view.reset);
  }

  group('Secure WhatsApp now', () {
    testWidgets('an open takeover threat shows the red banner; Resolve posts and turns it green', (t) async {
      await tall(t);
      var resolved = false;
      final api = apiWith((r) async {
        if (r.method == 'POST' && r.url.path.endsWith('/threats/7/resolve')) { resolved = true; return jsonResponse(204, {}); }
        return jsonResponse(200, resolved ? [threat(7, status: 'RESOLVED')] : [threat(7)]);
      });
      await t.pumpWidget(MaterialApp(home: TakeoverWizardScreen(app: 'whatsapp', api: api)));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('wa-status-alert')), findsOneWidget);
      expect(find.textContaining('A WhatsApp login code you did not ask for'), findsOneWidget);
      await t.tap(find.byKey(const Key('wa-resolve')));
      await t.pumpAndSettle();
      expect(resolved, isTrue);
      expect(find.byKey(const Key('wa-status-clear')), findsOneWidget);
    });

    testWidgets('no WhatsApp threat: green "no suspicious activity"; other threat types are ignored', (t) async {
      await tall(t);
      final api = apiWith((r) async => jsonResponse(200, [
            {...threat(1), 'type': 'MALICIOUS_LINK'}, threat(2, status: 'RESOLVED'),
          ]));
      await t.pumpWidget(MaterialApp(home: TakeoverWizardScreen(app: 'whatsapp', api: api)));
      await t.pumpAndSettle();
      expect(find.text('No suspicious WhatsApp activity found'), findsOneWidget);
    });

    testWidgets('a fresh attack puts "log out devices" and "take the account back" first, marked "Do this now"', (t) async {
      await tall(t);
      await t.pumpWidget(MaterialApp(home: TakeoverWizardScreen(app: 'whatsapp', api: apiWith((r) async => jsonResponse(200, [threat(3)])))));
      await t.pumpAndSettle();
      final ys = {for (final id in ['linked', 'rereg', 'pin']) id: t.getTopLeft(find.byKey(Key('wa-step-$id'))).dy};
      expect(ys['linked']! < ys['pin']! && ys['rereg']! < ys['pin']!, isTrue, reason: 'urgent steps first: $ys');
      expect(find.text('Do this now'), findsNWidgets(2));
    });

    testWidgets('the checklist is saved on the phone and shown again', (t) async {
      await tall(t);
      final api = apiWith((r) async => jsonResponse(200, []));
      await t.pumpWidget(MaterialApp(home: TakeoverWizardScreen(app: 'whatsapp', api: api)));
      await t.pumpAndSettle();
      expect(find.text('0 of 6 done'), findsOneWidget);
      await t.tap(find.byKey(const Key('wa-done-pin')));
      await t.tap(find.byKey(const Key('wa-done-email')));
      await t.pumpAndSettle();
      expect(find.text('2 of 6 done'), findsOneWidget);
      expect((await SharedPreferences.getInstance()).getBool('wa_check_pin'), isTrue);
      // leave and come back: still done
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(MaterialApp(home: TakeoverWizardScreen(app: 'whatsapp', api: api, key: UniqueKey())));
      await t.pumpAndSettle();
      expect(find.text('2 of 6 done'), findsOneWidget);
    });

    testWidgets('Open WhatsApp opens WhatsApp; with only WhatsApp Business installed it opens that', (t) async {
      await tall(t);
      Future<List<Object?>> openFor(Set<String> installed) async {
        native.installed = installed;
        native.calls.clear();
        await t.pumpWidget(MaterialApp(home: TakeoverWizardScreen(app: 'whatsapp', api: apiWith((r) async => jsonResponse(200, [])), key: UniqueKey())));
        await t.pumpAndSettle();
        await t.tap(find.byKey(const Key('wa-open-linked')));
        await t.pumpAndSettle();
        return native.calls.where((c) => c.method == 'openApp').map((c) => (c.arguments as Map)['package']).toList();
      }
      expect(await openFor({'com.whatsapp'}), ['com.whatsapp']);
      expect(await openFor({'com.whatsapp.w4b'}), ['com.whatsapp.w4b']);
      expect(await openFor({'com.whatsapp', 'com.whatsapp.w4b'}), ['com.whatsapp']);
    });

    testWidgets('Telegram keeps its step guide', (t) async {
      await t.pumpWidget(const MaterialApp(home: TakeoverWizardScreen(app: 'telegram')));
      await t.pumpAndSettle();
      expect(find.text('Secure Telegram'), findsOneWidget);
      expect(find.text('Open Telegram now'), findsOneWidget);
    });

    testWidgets('a WhatsApp takeover alert opens "Secure WhatsApp now" from its main button', (t) async {
      t.view.physicalSize = const Size(800, 3200);
      t.view.devicePixelRatio = 1.0;
      addTearDown(t.view.reset);
      final api = apiWith((r) async => jsonResponse(200, r.url.path.endsWith('/threats') ? [threat(9)] : {}));
      final engine = ProtectionEngine(api: api);
      await t.pumpWidget(MaterialApp(home: DashboardScreen(engine: engine, api: api, autoStart: false, onLogout: () {})));
      await t.pumpAndSettle();
      engine.alerts.add(Alert('New device on your WhatsApp', 'x', 'CRITICAL', [], secureApp: 'whatsapp'));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('secure-now')));
      await t.pumpAndSettle();
      expect(find.byType(SecureWhatsAppScreen), findsOneWidget);
      expect(find.byKey(const Key('wa-status-alert')), findsOneWidget);
    });
  });

  group('SMS forwarding is actionable', () {
    Map<String, dynamic> app(String pkg, String label, {bool sms = false, bool system = false}) => {
          'packageName': pkg, 'label': label, 'hasSmsPermission': sms, 'hasNotificationListener': false, 'isSystem': system,
        };

    testWidgets('apps that can read SMS are listed right here with Review permissions and Uninstall', (t) async {
      await tall(t);
      final reviewed = <String>[], removed = <String>[];
      await t.pumpWidget(MaterialApp(home: SmsForwardingScreen(
        loader: () async => [app('com.evil.fwd', 'Free SMS Forwarder', sms: true), app('com.google.messages', 'Messages', sms: true, system: true)],
        onReview: (p) async => reviewed.add(p), onUninstall: (p) async => removed.add(p),
      )));
      await t.pumpAndSettle();
      expect(find.text('Free SMS Forwarder'), findsOneWidget);
      expect(find.text('Messages'), findsNothing, reason: 'system apps only on the full list');
      await t.tap(find.byKey(const Key('sms-review-com.evil.fwd')));
      await t.tap(find.byKey(const Key('sms-uninstall-com.evil.fwd')));
      expect(reviewed, ['com.evil.fwd']);
      expect(removed, ['com.evil.fwd']);
    });

    testWidgets('no such app: a green all-clear', (t) async {
      await tall(t);
      await t.pumpWidget(MaterialApp(home: SmsForwardingScreen(loader: () async => [app('com.calc', 'Calculator')])));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('sms-none')), findsOneWidget);
      expect(find.text('No app can read your SMS except the system'), findsOneWidget);
    });

    testWidgets('operator buttons put *#21# and ##002# in the dialer (never call by themselves)', (t) async {
      await tall(t);
      final dialed = <String>[];
      await t.pumpWidget(MaterialApp(home: SmsForwardingScreen(loader: () async => [], onDial: (c) async => dialed.add(c))));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('fwd-check')));
      await t.tap(find.byKey(const Key('fwd-cancel')));
      expect(dialed, ['*#21#', '##002#']);
    });

    testWidgets('without a test hook the dial buttons use the native dialer (dialCode)', (t) async {
      await tall(t);
      await t.pumpWidget(MaterialApp(home: SmsForwardingScreen(loader: () async => [])));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('fwd-cancel')));
      await t.pumpAndSettle();
      expect(native.calls.where((c) => c.method == 'dialCode').map((c) => (c.arguments as Map)['code']), ['##002#']);
    });
  });
}
