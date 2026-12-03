import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fraudshield/l10n/l10n.dart';
import 'package:fraudshield/screens/permissions_screen.dart';
import 'helpers.dart';

/// Device finding (POCO M6 Pro, 2026-11-25): Xiaomi replaces Android's battery dialog with its own "No restrictions"
/// page and keeps that choice private, so the battery item stayed "needs your OK" even after the user had set it.
/// Now it explains why, opens that page, and one "I've done this" tap turns it green for good.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeNative native;
  setUp(() => native = FakeNative()..vendorPhone = true..install());
  tearDown(() => native.remove());

  Future<void> pump(WidgetTester t) async {
    t.view.physicalSize = const Size(1080, 9000);
    t.view.devicePixelRatio = 2.75;
    addTearDown(t.view.reset);
    await t.pumpWidget(const MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: PermissionsScreen(),
    ));
    await t.pumpAndSettle();
  }

  testWidgets('Xiaomi battery: not "needs your OK", explains why, confirm once -> on and counted', (t) async {
    await pump(t);
    expect(find.byKey(const Key('perm-confirm-battery')), findsOneWidget, reason: 'listed under "check in phone settings"');
    expect(find.textContaining('keeps this setting private'), findsWidgets);
    final before = t.widget<Text>(find.byKey(const Key('perm-count'))).data;

    await t.tap(find.byKey(const Key('perm-confirm-battery')));
    await t.pumpAndSettle();
    expect(native.permConfirmed, contains('battery'));
    expect(find.byKey(const Key('perm-confirm-battery')), findsNothing);
    expect(find.text('On (you confirmed)'), findsOneWidget);
    expect(t.widget<Text>(find.byKey(const Key('perm-count'))).data, isNot(before), reason: 'now counted as allowed');
    expect(find.byKey(const Key('perm-open-battery')), findsNothing, reason: 'no more asking');
  });

  testWidgets('a phone where Android itself reports the battery exemption needs no confirmation', (t) async {
    native.permBattery = true;
    await pump(t);
    expect(find.byKey(const Key('perm-confirm-battery')), findsNothing);
    expect(find.byKey(const Key('perm-open-battery')), findsNothing);
  });
}
