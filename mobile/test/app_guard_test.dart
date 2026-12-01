import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fraudshield/screens/app_guard_screen.dart';
import 'package:fraudshield/screens/search_screen.dart';
import 'package:fraudshield/core/protection_engine.dart';
import 'package:fraudshield/core/settings_store.dart';
import 'helpers.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Owner request 2026-12-01: the "Blocked apps & files" screen shows every blocked file / app with the details, and
/// every switch; nothing is put back or allowed without a confirm.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const ch = MethodChannel('com.fraudshield.app/native');
  late List<MethodCall> calls;
  late Map<String, dynamic> overview;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    calls = [];
    overview = {
      'settings': {'files': true, 'apps': true, 'popup': true, 'links': true},
      'watching': 25, 'allFiles': true, 'since': 1,
      'files': [
        {'id': 'f1', 'name': 'Wedding_Card.apk', 'source': 'WhatsApp', 'pkg': 'com.fake.card', 'app': 'Card Viewer',
          'at': DateTime(2026, 12, 1, 22, 23).millisecondsSinceEpoch, 'size': 5 << 20, 'daysLeft': 6},
      ],
      'apps': [
        {'pkg': 'com.fake.kyc', 'label': 'KYC Update', 'installed': true, 'internetBlocked': true, 'reason': 'SIDELOADED',
          'at': DateTime(2026, 12, 1, 22, 24).millisecondsSinceEpoch, 'installer': 'com.google.android.packageinstaller'},
        {'pkg': 'com.game.x', 'label': 'Game X', 'installed': true, 'internetBlocked': true, 'reason': 'USER', 'at': 0, 'installer': ''},
      ],
      'sources': [
        {'pkg': 'com.whatsapp', 'name': 'WhatsApp', 'allowed': true},
        {'pkg': 'com.android.chrome', 'name': 'Chrome', 'allowed': false},
      ],
    };
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(ch, (c) async {
      calls.add(c);
      switch (c.method) {
        case 'apkGuardOverview': return overview;
        case 'apkFileRestore': return true;
        case 'apkGuardSet':
          final a = c.arguments as Map;
          overview = {...overview, 'settings': {...(overview['settings'] as Map), a['key']: a['on']}};
          return true;
      }
      return null;
    });
  });

  Future<void> open(WidgetTester t) async {
    t.view.physicalSize = const Size(1080, 4000);
    t.view.devicePixelRatio = 2.5;
    addTearDown(t.view.reset);
    await t.pumpWidget(const MaterialApp(home: AppGuardScreen()));
    await t.pumpAndSettle();
  }

  testWidgets('shows who can install apps, apps without internet with the reason, blocked files with the details', (t) async {
    await open(t);
    expect(find.text('1 file(s) blocked'), findsOneWidget);
    expect(find.text('2 app(s) without internet'), findsOneWidget);
    expect(find.text('1 app(s) can install apps'), findsOneWidget);
    // install switch: WhatsApp ON -> "Turn off" opens its setting
    expect(find.text('Can install apps - turn it off'), findsOneWidget);
    await t.tap(find.descendant(of: find.byKey(const Key('guard-source-com.whatsapp')), matching: find.text('Turn off')));
    expect(calls.last.method, 'apkOpenInstallSetting');
    expect((calls.last.arguments as Map)['package'], 'com.whatsapp');
    // apps: reason, installer in words
    expect(find.text('Installed from outside an app store'), findsOneWidget);
    expect(find.text('You blocked its internet'), findsOneWidget);
    expect(find.text('Installed by: an app file (APK) someone opened'), findsOneWidget);
    // file: where from, what app, size, days left
    expect(find.text('Wedding_Card.apk'), findsOneWidget);
    expect(find.textContaining('From WhatsApp'), findsOneWidget);
    expect(find.textContaining('App inside: Card Viewer'), findsOneWidget);
    expect(find.textContaining('5.0 MB'), findsOneWidget);
    expect(find.textContaining('Deleted for good in 6 day(s)'), findsOneWidget);
  });

  testWidgets('allow internet and put back need a confirm', (t) async {
    await open(t);
    await t.tap(find.byKey(const Key('guard-allow-com.fake.kyc')));
    await t.pumpAndSettle();
    expect(find.textContaining('A scam app sends your SMS'), findsOneWidget);
    await t.tap(find.text('Cancel'));
    await t.pumpAndSettle();
    expect(calls.where((c) => c.method == 'apkAllowApp'), isEmpty);
    await t.tap(find.byKey(const Key('guard-allow-com.fake.kyc')));
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(FilledButton, 'Allow internet'));
    await t.pumpAndSettle();
    expect(calls.where((c) => c.method == 'apkAllowApp').single.arguments, {'package': 'com.fake.kyc'});

    await t.tap(find.byKey(const Key('guard-file-menu-f1')));
    await t.pumpAndSettle();
    await t.tap(find.text('Put back (I trust it)'));
    await t.pumpAndSettle();
    expect(find.text('Put this file back?'), findsOneWidget);
    await t.tap(find.text('Put back'));
    await t.pumpAndSettle();
    expect(calls.where((c) => c.method == 'apkFileRestore').single.arguments, {'id': 'f1'});
  });

  testWidgets('switching a protection off asks first, then saves it', (t) async {
    await open(t);
    await t.scrollUntilVisible(find.byKey(const Key('guard-set-files')), 300, scrollable: find.byType(Scrollable).first);
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('guard-set-files')));
    await t.pumpAndSettle();
    expect(find.text('Turn this protection off?'), findsOneWidget);
    await t.tap(find.widgetWithText(FilledButton, 'Turn off'));
    await t.pumpAndSettle();
    expect(calls.where((c) => c.method == 'apkGuardSet').single.arguments, {'key': 'files', 'on': false});
    expect(t.widget<SwitchListTile>(find.byKey(const Key('guard-set-files'))).value, isFalse);
  });

  testWidgets('empty: says nothing is blocked', (t) async {
    overview = {...overview, 'files': [], 'apps': [], 'sources': []};
    await open(t);
    expect(find.text('No app is cut off from the internet.'), findsOneWidget);
    expect(find.text('No app file was blocked.'), findsOneWidget);
  });

  test('search finds the screen by everyday words', () {
    final e = featureIndex(engine: ProtectionEngine(api: apiWith((r) async => jsonResponse(200, {})), settings: SettingsStore()));
    for (final q in ['apk', 'unknown apps', 'allow internet', 'इंटरनेट']) {
      final best = (e.where((x) => x.score(q) > 0).toList()..sort((a, b) => b.score(q).compareTo(a.score(q))));
      expect(best.map((x) => x.en), contains('Blocked apps & files'), reason: q);
    }
  });
}
