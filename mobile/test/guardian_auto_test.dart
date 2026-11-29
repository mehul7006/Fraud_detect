import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fraudshield/screens/guardian_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'helpers.dart';

/// 19.2: automatic guardian alerts - make / share a code, accept a code, see and remove links, plain errors.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeNative native;
  setUp(() { SharedPreferences.setMockInitialValues({}); native = FakeNative()..install(); });
  tearDown(() => native.remove());

  Future<void> pump(WidgetTester t, Widget w) async {
    t.view.physicalSize = const Size(1080, 6000);
    t.view.devicePixelRatio = 2.75;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(home: w));
    await t.pumpAndSettle();
  }

  testWidgets('protected person makes a code; guardian enters it; both see the link; remove works', (t) async {
    final calls = <String>[];
    var links = {'myGuardians': [], 'iProtect': []};
    final api = apiWith((r) async {
      calls.add('${r.method} ${r.url.path}${r.body.isEmpty ? '' : ' ${r.body}'}');
      if (r.url.path.endsWith('/guardians/invite')) return jsonResponse(201, {'code': 'ABCD2345', 'expiresAt': '2026-11-26T10:00:00Z'});
      if (r.url.path.endsWith('/guardians/accept')) {
        final code = (jsonDecode(r.body) as Map)['code'];
        if (code != 'WXYZ6789') return jsonResponse(404, {'status': 404, 'message': 'code not found or expired'});
        links = {'myGuardians': [], 'iProtect': [{'id': 7, 'name': 'Papa', 'since': '2026-11-25T10:00:00Z'}]};
        return jsonResponse(200, {'id': 7, 'name': 'Papa', 'since': '2026-11-25T10:00:00Z'});
      }
      if (r.method == 'DELETE') { links = {'myGuardians': [], 'iProtect': []}; return jsonResponse(204, {}); }
      return jsonResponse(200, links);
    });
    await pump(t, GuardianScreen(api: api));

    await t.enterText(find.byKey(const Key('ga-name')), 'Papa');
    await t.tap(find.byKey(const Key('ga-invite')));
    await t.pumpAndSettle();
    expect(calls, contains('POST /api/v1/guardians/invite {"name":"Papa"}'));
    expect(find.text('ABCD 2345'), findsOneWidget, reason: 'easy to read out over the phone');
    expect(find.byKey(const Key('ga-share')), findsOneWidget);

    await t.enterText(find.byKey(const Key('ga-accept-code')), 'nope1234');
    await t.tap(find.byKey(const Key('ga-accept')));
    await t.pumpAndSettle();
    expect(find.text('This code is wrong or has expired - ask them to make a new one.'), findsOneWidget);

    await t.enterText(find.byKey(const Key('ga-accept-code')), 'WXYZ6789');
    await t.tap(find.byKey(const Key('ga-accept')));
    await t.pumpAndSettle();
    expect(find.text('You protect Papa'), findsOneWidget);

    await t.tap(find.byKey(const Key('ga-remove-7')));
    await t.pumpAndSettle();
    expect(calls.where((c) => c.startsWith('DELETE /api/v1/guardians/7')), hasLength(1));
    expect(find.text('You protect Papa'), findsNothing);
  });
}
