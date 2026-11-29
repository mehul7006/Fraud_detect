import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fraudshield/l10n/l10n.dart';
import 'package:fraudshield/screens/phone_access_screen.dart';
import 'helpers.dart';

/// Who can access my phone: SMS / OTP readers, screen control, remote control - listed with a one-tap stop.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeNative native;
  setUp(() => native = FakeNative()..install());
  tearDown(() => native.remove());

  var apps = <Map<String, dynamic>>[];
  Future<void> pump(WidgetTester t) async {
    t.view.physicalSize = const Size(1080, 6000);
    t.view.devicePixelRatio = 2.75;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: PhoneAccessScreen(loader: () async => apps.map((a) => Map<String, dynamic>.from(a)).toList()),
    ));
    await t.pumpAndSettle();
  }

  testWidgets('OTP reader + remote app first, block internet in one tap, exact remove page per access', (t) async {
    apps = [
      {'packageName': 'com.watch.app', 'label': 'Watch Face', 'kinds': ['NOTIF_READ'], 'risk': 'MEDIUM',
       'internetBlocked': false, 'installer': 'com.android.vending'},
      {'packageName': 'com.fake.otp', 'label': 'Free Recharge', 'kinds': ['SMS_READ', 'OVERLAY'], 'risk': 'HIGH',
       'internetBlocked': false, 'installer': 'com.whatsapp'},
      {'packageName': 'com.anydesk.anydeskandroid', 'label': 'AnyDesk', 'kinds': ['REMOTE_ACCESS'], 'risk': 'HIGH',
       'internetBlocked': true, 'autoBlocked': true, 'installer': 'com.android.vending'},
    ];
    await pump(t);
    expect(find.text('2 need attention · 3 apps listed'), findsOneWidget);
    expect(t.getTopLeft(find.byKey(const Key('acc-com.fake.otp'))).dy,
        lessThan(t.getTopLeft(find.byKey(const Key('acc-com.watch.app'))).dy), reason: 'high risk first');
    expect(find.text('Reads SMS & OTPs'), findsOneWidget);
    expect(find.text('Not installed from Google Play'), findsOneWidget, reason: 'came from WhatsApp');
    expect(find.text('Blocked by FraudShield'), findsOneWidget);

    await t.tap(find.byKey(const Key('acc-block-com.fake.otp')));
    await t.pumpAndSettle();
    final fw = native.calls.where((c) => c.method == 'appFirewallSet').single.arguments as Map;
    expect(fw, {'package': 'com.fake.otp', 'block': true});

    await t.tap(find.byKey(const Key('acc-fix-com.fake.otp-SMS_READ')));
    await t.pumpAndSettle();
    expect(native.calls.where((c) => c.method == 'accessOpenFix').single.arguments, {'package': 'com.fake.otp', 'kind': 'SMS_READ'});
    expect(find.byKey(const Key('acc-fix-com.anydesk.anydeskandroid-REMOTE_ACCESS')), findsNothing,
        reason: 'a remote-control app has no switch - it is uninstalled');
    expect(find.byKey(const Key('acc-uninstall-com.anydesk.anydeskandroid')), findsOneWidget);
  });

  testWidgets('nobody has access: says so plainly', (t) async {
    apps = [];
    await pump(t);
    expect(find.byKey(const Key('acc-none')), findsOneWidget);
  });
}
