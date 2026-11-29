import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fraudshield/core/protection_engine.dart';
import 'package:fraudshield/l10n/l10n.dart';
import 'package:fraudshield/screens/call_shield_card.dart';
import 'package:fraudshield/screens/dashboard_screen.dart';
import 'package:fraudshield/screens/scam_stop_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'helpers.dart';

/// 21.x Call Shield: settings card, STOP variants, and the CALL_CUT event from the native side.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeNative native;
  setUp(() { SharedPreferences.setMockInitialValues({}); native = FakeNative()..install(); });
  tearDown(() => native.remove());

  Future<void> pump(WidgetTester t, Widget w) async {
    t.view.physicalSize = const Size(1080, 5000);
    t.view.devicePixelRatio = 2.75;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: SingleChildScrollView(child: w))));
    await t.pumpAndSettle();
  }

  testWidgets('settings: defaults as approved, each rule switches, missing permissions said plainly', (t) async {
    var s = <String, dynamic>{'enabled': true, 'cutOnOtp': true, 'cutOnRemoteApp': true, 'declineUnknownVideo': true,
      'declineAllUnknownVoip': true, 'showWarning': true, 'speakWarning': false, 'canEndCalls': false, 'canJudgeCallers': false, 'notificationAccess': true, 'usageAccess': true};
    final sets = <String>[];
    await pump(t, CallShieldCard(load: () async => s, set: (k, on) async { sets.add('$k=$on'); s = {...s, k: on}; return s; }));
    expect(t.widget<SwitchListTile>(find.byKey(const Key('cs-cutOnOtp'))).value, isTrue);
    expect(t.widget<SwitchListTile>(find.byKey(const Key('cs-declineUnknownVideo'))).value, isTrue);
    expect(t.widget<SwitchListTile>(find.byKey(const Key('cs-declineAllUnknownVoip'))).value, isTrue, reason: 'on by default (owner)');
    expect(t.widget<SwitchListTile>(find.byKey(const Key('cs-showWarning'))).value, isTrue, reason: 'warning shown by default');
    expect(t.widget<SwitchListTile>(find.byKey(const Key('cs-speakWarning'))).value, isFalse, reason: 'silent by default');
    expect(find.byKey(const Key('cs-need-callCut')), findsOneWidget);
    expect(find.byKey(const Key('cs-need-contacts')), findsOneWidget, reason: 'no normal call is cut until contacts can be checked');
    expect(find.byKey(const Key('cs-honest')), findsOneWidget, reason: 'says plainly that calls are never listened to');
    await t.tap(find.byKey(const Key('cs-declineAllUnknownVoip')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('cs-enabled')));
    await t.pumpAndSettle();
    expect(sets, ['declineAllUnknownVoip=false', 'enabled=false']);
    expect(find.byKey(const Key('cs-cutOnOtp')), findsNothing, reason: 'master off hides the rules');
  });

  testWidgets('STOP variants: digital arrest and "FraudShield ended the call"', (t) async {
    await pump(t, const SizedBox());
    await t.pumpWidget(const MaterialApp(home: ScamStopScreen(speakOnOpen: false, variant: StopVariant.digitalArrest)));
    await t.pumpAndSettle();
    expect(find.text('Police never arrest anyone on a video call'), findsOneWidget);
    expect(find.textContaining('never question or arrest anyone on a video call'), findsOneWidget);
    // the opening sentence fits the trick (device 2026-11-29: the bank-scam sentence was shown for every kind)
    expect(find.textContaining('digital arrest'), findsOneWidget);
    expect(find.textContaining('this is how bank scams work'), findsNothing);
    await t.pumpWidget(const MaterialApp(home: ScamStopScreen(speakOnOpen: false, variant: StopVariant.otp, callEnded: true)));
    await t.pumpAndSettle();
    expect(find.text('FraudShield ended the call to protect you'), findsOneWidget);
    expect(find.textContaining('Never share an OTP'), findsOneWidget);
    expect(ScamStopScreen.variantFor('REMOTE_APP'), StopVariant.remoteApp);
    expect(ScamStopScreen.variantFor('UNKNOWN_VIDEO_CALL'), StopVariant.digitalArrest);
  });

  testWidgets('CALL_CUT event from Call Shield opens the matching STOP screen', (t) async {
    t.view.physicalSize = const Size(1080, 3200);
    t.view.devicePixelRatio = 2.5;
    addTearDown(t.view.reset);
    final api = apiWith((r) async => jsonResponse(200, {}));
    final engine = ProtectionEngine(api: api);
    await t.pumpWidget(MaterialApp(home: DashboardScreen(engine: engine, api: api, autoStart: false, onLogout: () {})));
    await t.pumpAndSettle();
    native.pendingEvents = [{'kind': 'CALL_CUT', 'reason': 'DIGITAL_ARREST', 'ended': 'true'}];
    await t.runAsync(engine.runFast);
    await t.pumpAndSettle();
    final stop = t.widget<ScamStopScreen>(find.byType(ScamStopScreen));
    expect(stop.variant, StopVariant.digitalArrest);
    expect(stop.callEnded, isTrue);
    expect(find.text('FraudShield ended the call to protect you'), findsOneWidget);
  });

  testWidgets('owner choice: the STOP warning after a cut is silent by default, spoken only when switched on, hidden when off',
      (t) async {
    t.view.physicalSize = const Size(1080, 3200);
    t.view.devicePixelRatio = 2.5;
    addTearDown(t.view.reset);
    final api = apiWith((r) async => jsonResponse(200, {}));
    final engine = ProtectionEngine(api: api);
    await t.pumpWidget(MaterialApp(home: DashboardScreen(engine: engine, api: api, autoStart: false, onLogout: () {})));
    await t.pumpAndSettle();

    native.pendingEvents = [{'kind': 'CALL_CUT', 'reason': 'OTP', 'ended': 'true', 'show': 'true', 'speak': 'false'}];
    await t.runAsync(engine.runFast);
    await t.pumpAndSettle();
    expect(t.widget<ScamStopScreen>(find.byType(ScamStopScreen)).speakOnOpen, isFalse, reason: 'silent by default');
    Navigator.of(t.element(find.byType(ScamStopScreen))).pop();
    await t.pumpAndSettle();

    native.pendingEvents = [{'kind': 'CALL_CUT', 'reason': 'OTP', 'ended': 'true', 'show': 'true', 'speak': 'true'}];
    await t.runAsync(engine.runFast);
    await t.pumpAndSettle();
    expect(t.widget<ScamStopScreen>(find.byType(ScamStopScreen)).speakOnOpen, isTrue, reason: 'user switched speech on');
    Navigator.of(t.element(find.byType(ScamStopScreen))).pop();
    await t.pumpAndSettle();

    native.pendingEvents = [{'kind': 'CALL_CUT', 'reason': 'OTP', 'ended': 'true', 'show': 'false', 'speak': 'true'}];
    await t.runAsync(engine.runFast);
    await t.pumpAndSettle();
    expect(find.byType(ScamStopScreen), findsNothing, reason: 'warning switched off: call still cut, no screen');
  });

  /// Owner rule 2026-11-29: Gallery / Files opened during an unknown call -> cut + its own STOP text.
  testWidgets('STOP variant for Gallery / Files during a call', (t) async {
    expect(ScamStopScreen.variantFor('MEDIA_ACCESS'), StopVariant.media);
    await t.pumpWidget(const MaterialApp(home: ScamStopScreen(speakOnOpen: false, variant: StopVariant.media)));
    await t.pumpAndSettle();
    expect(find.textContaining('Aadhaar, PAN, bank card or cheque'), findsWidgets);
  });
}
