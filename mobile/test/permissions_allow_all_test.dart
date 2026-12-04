import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fraudshield/core/permissions.dart';
import 'package:fraudshield/l10n/l10n.dart';
import 'package:fraudshield/screens/permissions_screen.dart';
import 'helpers.dart';

/// Owner request 2026-12-04: "15 permission asks irritate the customer - can it be one click?" Android lets no app
/// switch them on by itself, so "Allow all" asks every pop-up permission in ONE request and then opens each remaining
/// setting in turn by itself; the user only taps Allow / flips the switch and comes back.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeNative native;
  setUp(() => native = FakeNative()
    ..vendorPhone = true
    ..vpn['prepared'] = true
    ..vpn['running'] = true
    ..install());
  tearDown(() => native.remove());

  Future<void> pump(WidgetTester t) async {
    t.view.physicalSize = const Size(1080, 7000);
    t.view.devicePixelRatio = 2.75;
    addTearDown(t.view.reset);
    await t.pumpWidget(const MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales, home: PermissionsScreen()));
    await t.pumpAndSettle();
  }

  Future<void> backToApp(WidgetTester t) async {
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.pumpAndSettle();
  }

  testWidgets('one tap: pop-ups together, then each setting opens by itself, maker settings confirmed with one Yes', (t) async {
    await pump(t);
    await t.tap(find.byKey(const Key('perm-allow-all')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('perm-sheet-notificationAccess')), findsOneWidget, reason: 'our pop-up lists everything, ticked');
    expect(t.widget<CheckboxListTile>(find.byKey(const Key('perm-sheet-battery'))).value, isTrue);
    await t.tap(find.byKey(const Key('perm-sheet-allow')));
    await t.pumpAndSettle();
    expect(native.count('permAskAll'), 1, reason: 'all pop-up permissions in one request');
    expect(native.count('permOpen'), 0, reason: 'waits until Android\'s pop-ups are closed');

    for (var i = 0; i < 12 && find.byKey(const Key('perm-allow-all')).evaluate().isNotEmpty; i++) {
      if (find.byKey(const Key('perm-guided-yes')).evaluate().isNotEmpty) {
        await t.tap(find.byKey(const Key('perm-guided-yes')));
        await t.pumpAndSettle();
      } else {
        await backToApp(t);
      }
      if (t.widget<FilledButton>(find.byKey(const Key('perm-allow-all'))).onPressed != null) break; // run finished
    }
    final opened = native.calls.where((c) => c.method == 'permOpen').map((c) => (c.arguments as Map)['id']).toList();
    expect(opened.take(2), ['notificationAccess', 'allFiles'], reason: 'required settings first, in the guided order');
    expect(opened, containsAll(['callScreening', 'battery', 'autostart']));
    expect(opened.toSet().length, opened.length, reason: 'nothing is opened twice in one run');
    expect(opened, isNot(contains('phone')), reason: 'pop-up permissions were asked together, not one by one');
    expect(native.permConfirmed, containsAll(['battery', 'autostart']), reason: 'one "Yes, done" each');
    expect(find.textContaining('Anything you skipped'), findsOneWidget);
  });

  testWidgets('unticked items are skipped', (t) async {
    native.usageAccess = false;
    await pump(t);
    await t.tap(find.byKey(const Key('perm-allow-all')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('perm-sheet-usage')));
    await t.tap(find.byKey(const Key('perm-sheet-battery')));
    await t.pump();
    await t.tap(find.byKey(const Key('perm-sheet-allow')));
    await t.pumpAndSettle();
    for (var i = 0; i < 12; i++) {
      if (find.byKey(const Key('perm-guided-yes')).evaluate().isNotEmpty) { await t.tap(find.byKey(const Key('perm-guided-yes'))); await t.pumpAndSettle(); }
      else { await backToApp(t); }
      if (t.widget<FilledButton>(find.byKey(const Key('perm-allow-all'))).onPressed != null) break;
    }
    final opened = native.calls.where((c) => c.method == 'permOpen').map((c) => (c.arguments as Map)['id']).toList();
    expect(opened, isNot(contains('usage')));
    expect(opened, isNot(contains('battery')));
    expect(opened, contains('notificationAccess'));
  });

  test('order: required before optional, pop-ups before pages', () {
    PermItem p(String id, {bool req = true}) => PermItem(id, granted: false, required: req, kind: 'page');
    final items = [p('battery', req: false), p('overlay'), p('callScreening', req: false), p('notificationAccess')];
    expect(nextGuided(items, {})!.id, 'notificationAccess');
    expect(nextGuided(items, {'notificationAccess'})!.id, 'overlay');
    expect(nextGuided(items, {'notificationAccess', 'overlay'})!.id, 'callScreening');
    expect(nextGuided(items, {'notificationAccess', 'overlay', 'callScreening', 'battery'}), isNull);
  });

  testWidgets('no button when everything is on', (t) async {
    native..notifAccess = true..filesAccess = true..phone = true..permContacts = true..permCallLog = true
      ..permBattery = true..permAutostartRow = false..callGuard['roleHeld'] = true;
    await pump(t);
    expect(find.byKey(const Key('perm-allow-all')), findsNothing);
  });
}
