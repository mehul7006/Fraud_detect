import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fraudshield/core/carrier_classifier.dart';
import 'package:fraudshield/screens/sms_forwarding_screen.dart';
import 'helpers.dart';

/// Operator forwarding is checked with the network automatically (no codes to type) and turned off in one tap.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeNative native;
  setUp(() => native = FakeNative()..install());
  tearDown(() => native.remove());

  // the real answer of the test phone's network (2026-11-25), and the same with SMS forwarded to a number
  const allOff = 'Call forwarding\nVoice: Not forwarded\nData: Not forwarded\nFAX: Not forwarded\nSMS: Not forwarded\nSync: Not forwarded\nAsync';
  const smsOn = 'Call forwarding\nVoice: Not forwarded\nData: Not forwarded\nFAX: Not forwarded\nSMS: +919876543210\nSync: Not forwarded';

  test('each service is judged on its own: one forwarded line = ON, and it says which', () {
    final c = CarrierClassifier.builtIn();
    expect(c.classify(allOff), CarrierState.inactive);
    expect(c.classify(smsOn), CarrierState.active);
    final sms = c.services(smsOn).firstWhere((s) => s.service == 'SMS');
    expect(sms.state, CarrierState.active);
    expect(c.services(smsOn).firstWhere((s) => s.service == 'Voice').state, CarrierState.inactive);
  });

  Future<void> pump(WidgetTester t, String reply, {Future<String> Function()? onDisable}) async {
    t.view.physicalSize = const Size(1080, 6000);
    t.view.devicePixelRatio = 2.5;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(home: SmsForwardingScreen(
      loader: () async => const [], onUssd: (_) async => reply, onDisable: onDisable)));
    await t.pumpAndSettle();
  }

  testWidgets('all clear: green, every service listed, no turn-off button', (t) async {
    await pump(t, allOff);
    expect(find.text('Your network says nothing is forwarded'), findsOneWidget);
    expect(find.text('SMS: not forwarded'), findsOneWidget);
    expect(find.text('Voice: not forwarded'), findsOneWidget);
    expect(find.byKey(const Key('fwd-off')), findsNothing);
  });

  testWidgets('SMS forwarded: red, says SMS, one tap (after a warning) turns it off and re-checks', (t) async {
    var reply = smsOn;
    var disabled = 0;
    t.view.physicalSize = const Size(1080, 6000);
    t.view.devicePixelRatio = 2.5;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(home: SmsForwardingScreen(
      loader: () async => const [], onUssd: (_) async => reply,
      onDisable: () async { disabled++; reply = allOff; return 'OK'; })));
    await t.pumpAndSettle();
    expect(find.text('Forwarding is ON - calls or SMS go to another number'), findsOneWidget);
    expect(find.text('SMS: forwarded'), findsOneWidget);
    await t.tap(find.byKey(const Key('fwd-off')));
    await t.pumpAndSettle();
    expect(find.textContaining('voicemail'), findsOneWidget, reason: 'warns before removing voicemail forwarding');
    await t.tap(find.byKey(const Key('fwd-off-no')));
    await t.pumpAndSettle();
    expect(disabled, 0, reason: '"Not now" changes nothing');
    await t.tap(find.byKey(const Key('fwd-off')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('fwd-off-yes')));
    await t.pumpAndSettle();
    expect(disabled, 1);
    expect(find.text('Your network says nothing is forwarded'), findsOneWidget, reason: 'checked again by itself');
  });

  testWidgets('network refuses the TURN-OFF (Vi on 4G): user is told exactly what to do, incl. the operator number', (t) async {
    // device finding 2026-11-25: Vi answered "Unexpected response from network" / ERROR:-1
    t.view.physicalSize = const Size(1080, 6000);
    t.view.devicePixelRatio = 2.5;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(home: SmsForwardingScreen(
      loader: () async => const [], onUssd: (_) async => smsOn, onDisable: () async => 'ERROR:-1')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('fwd-refused')), findsNothing, reason: 'the check itself worked');
    await t.tap(find.byKey(const Key('fwd-off')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('fwd-off-yes')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('fwd-refused')), findsOneWidget);
    expect(find.text('Your network refused the request'), findsOneWidget);
    expect(find.textContaining('Vi 199'), findsOneWidget);
    expect(find.text('Forwarding is ON - calls or SMS go to another number'), findsOneWidget, reason: 'never pretends it is off');
  });

  testWidgets('network refuses the CHECK: same guidance', (t) async {
    await pump(t, 'Call settings error: Unexpected response from network');
    expect(find.byKey(const Key('fwd-refused')), findsOneWidget);
  });

  testWidgets('unreadable answer: honest message + turn-off and dialer fallback still offered', (t) async {
    await pump(t, 'Call forwarding');
    expect(find.text("Your network's answer could not be read - use the buttons below"), findsOneWidget);
    expect(find.byKey(const Key('fwd-off')), findsOneWidget);
    expect(find.byKey(const Key('fwd-check')), findsOneWidget);
  });
}
