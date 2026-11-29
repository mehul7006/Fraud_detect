import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fraudshield/core/leak_check.dart';
import 'package:fraudshield/l10n/l10n.dart';
import 'package:fraudshield/screens/leak_check_screen.dart';
import 'package:fraudshield/screens/login_screen.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'helpers.dart';

/// 20.6: password leak check with k-anonymity - only 5 hash characters leave the phone.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // SHA-1("password") = 5BAA61E4C9B93F3F0682250B6CF8331B7EE68FD8
  const pwHash = '5BAA61E4C9B93F3F0682250B6CF8331B7EE68FD8';
  final sent = <Uri>[];
  final sentHeaders = <Map<String, String>>[];

  PasswordLeakCheck withReply(String body, {int status = 200, bool offline = false}) => PasswordLeakCheck(client: MockClient((r) async {
        sent.add(r.url);
        sentHeaders.add(r.headers);
        if (offline) throw const SocketException('offline');
        return http.Response(body, status);
      }));

  setUp(() { sent.clear(); sentHeaders.clear(); });

  test('only the first 5 hash characters are sent, the rest is matched on the phone', () async {
    expect(PasswordLeakCheck.sha1Hex('password'), pwHash);
    final n = await withReply('0018A45C4D1DEF81644B54AB7F969B88D65:1\r\n${pwHash.substring(5)}:9659365\r\nFFFFF00000000000000000000000000000E:0')
        .timesLeaked('password');
    expect(n, 9659365);
    expect(sent.single.toString(), 'https://api.pwnedpasswords.com/range/5BAA6');
    expect(sent.single.toString().contains(pwHash.substring(5)), isFalse, reason: 'the rest of the hash never leaves');
    expect(sent.single.path, '/range/5BAA6', reason: 'path = prefix only; no password, no query');
    expect(sent.single.query, isEmpty);
    expect(sentHeaders.single['Add-Padding'], 'true');
  });

  test('not in the list (or only a padding row) = 0; offline / server error = null (never a false "leaked")', () async {
    expect(await withReply('0018A45C4D1DEF81644B54AB7F969B88D65:3').timesLeaked('password'), 0);
    expect(await withReply('${pwHash.substring(5)}:0').timesLeaked('password'), 0, reason: 'padding row');
    expect(await withReply('', offline: true).timesLeaked('password'), isNull);
    expect(await withReply('oops', status: 503).timesLeaked('password'), isNull);
  });

  group('sign-up', () {
    late FakeNative native;
    setUp(() => native = FakeNative()..install());
    tearDown(() => native.remove());

    Future<void> signUp(WidgetTester t, PasswordLeakCheck check, List<String> server) async {
      t.view.physicalSize = const Size(1080, 3200);
      t.view.devicePixelRatio = 2.5;
      addTearDown(t.view.reset);
      await t.pumpWidget(MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: LoginScreen(onDone: () {}, leakCheck: check, api: apiWith((r) async {
          server.add(r.url.path);
          return jsonResponse(200, {'token': 't', 'refreshToken': 'r', 'expiresIn': 900});
        })),
      ));
      await t.tap(find.text('New here? Register'));
      await t.pump();
      await t.enterText(find.byType(TextField).at(0), 'asha@example.com');
      await t.enterText(find.byKey(const Key('auth-pass')), 'Fraud-Shield-9');
      await t.enterText(find.byKey(const Key('auth-confirm')), 'Fraud-Shield-9');
      await t.tap(find.text('Create account'));
      await t.pumpAndSettle();
    }

    testWidgets('a leaked password is refused before any account is created', (t) async {
      final server = <String>[];
      final h = PasswordLeakCheck.sha1Hex('Fraud-Shield-9');
      await signUp(t, withReply('${h.substring(5)}:12'), server);
      expect(find.text('This password appeared in data leaks 12 times - choose another one'), findsOneWidget);
      expect(server, isEmpty);
    });

    testWidgets('offline leak check never blocks sign-up', (t) async {
      final server = <String>[];
      await signUp(t, withReply('', offline: true), server);
      expect(server.where((p) => p.endsWith('/auth/register')), isNotEmpty);
    });
  });

  testWidgets('tool screen: leaked password shown; no email-breach check (dropped: paid API)', (t) async {
    final h = PasswordLeakCheck.sha1Hex('hunter2');
    await t.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: LeakCheckScreen(check: withReply('${h.substring(5)}:17043')),
    ));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('leak-email')), findsNothing, reason: 'email-breach check removed');
    await t.enterText(find.byKey(const Key('leak-input')), 'hunter2');
    await t.tap(find.byKey(const Key('leak-check')));
    await t.pumpAndSettle();
    expect(find.text('Leaked 17043 times - change it now'), findsOneWidget);
  });
}
