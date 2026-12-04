import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fraudshield/core/api_client.dart';
import 'package:fraudshield/screens/threats_screen.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

ApiClient _api(MockClientHandler h) =>
    ApiClient(client: MockClient(h), store: MemoryTokenStore(), baseUrl: 'http://test/api/v1');

Map<String, dynamic> _threat(int id, String title, String sev, String status) => {
      'id': id, 'type': 'MALICIOUS_LINK', 'severity': sev, 'title': title,
      'detail': 'detail $id', 'sourceApp': null, 'status': status, 'createdAt': '2026-11-20T10:00:00Z'
    };

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  /// Offline-first (2026-11-28): the history stays readable without internet (saved copy, clearly marked).
  testWidgets('offline after one online visit: the saved list is shown with a note', (t) async {
    var down = false;
    ThreatsScreen screen() => ThreatsScreen(api: _api((r) async {
          if (down) throw const SocketException('down');
          return http.Response(jsonEncode([_threat(2, 'Dangerous link blocked', 'CRITICAL', 'OPEN')]), 200);
        }));
    await t.pumpWidget(MaterialApp(home: screen()));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('threats-offline')), findsNothing);
    down = true;
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(MaterialApp(home: screen()));
    await t.pumpAndSettle();
    expect(find.text('Dangerous link blocked'), findsOneWidget);
    expect(find.byKey(const Key('threats-offline')), findsOneWidget);
  });

  testWidgets('2.7 shows threats from the backend', (t) async {
    final api = _api((r) async => http.Response(
        jsonEncode([_threat(2, 'Dangerous link blocked', 'CRITICAL', 'OPEN'), _threat(1, 'Old one', 'LOW', 'RESOLVED')]), 200));
    await t.pumpWidget(MaterialApp(home: ThreatsScreen(api: api)));
    await t.pumpAndSettle();
    expect(find.text('Dangerous link blocked'), findsOneWidget);
    expect(find.text('Old one'), findsOneWidget);
    expect(find.text('Resolve'), findsOneWidget, reason: 'only OPEN threats have a Resolve button');
    expect(find.byIcon(Icons.check), findsOneWidget, reason: 'resolved threat shows a check');
  });

  /// Owner request 2026-12-04: the history grew to 211 entries - "Clear history" and "Mark all resolved".
  for (final (item, method, path, reply) in [
    ('history-clear', 'DELETE', '/api/v1/threats', '{"deleted":211}'),
    ('history-resolve-all', 'POST', '/api/v1/threats/resolve-all', '{"resolved":211}'),
  ]) {
    testWidgets('menu: $item asks first, calls the server once, then reloads the list', (t) async {
      final calls = <String>[];
      var cleared = false;
      final api = _api((r) async {
        calls.add('${r.method} ${r.url.path}');
        if (r.method == method && r.url.path == path) { cleared = true; return http.Response(reply, 200); }
        return http.Response(jsonEncode(cleared ? [] : [_threat(2, 'Dangerous link blocked', 'MEDIUM', 'OPEN')]), 200);
      });
      await t.pumpWidget(MaterialApp(home: ThreatsScreen(api: api)));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('history-menu')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(Key(item)));
      await t.pumpAndSettle();
      expect(calls.where((c) => c.startsWith(method) && c.endsWith(path)), isEmpty, reason: 'nothing happens before the OK');
      await t.tap(find.byKey(const Key('history-confirm')));
      await t.pumpAndSettle();
      expect(calls.where((c) => c == '$method $path').length, 1);
      expect(find.textContaining('211'), findsOneWidget, reason: 'says how many');
      expect(find.text('Dangerous link blocked'), findsNothing, reason: 'list reloaded');
    });
  }

  testWidgets('2.7 empty list shows the safe message', (t) async {
    await t.pumpWidget(MaterialApp(home: ThreatsScreen(api: _api((r) async => http.Response('[]', 200)))));
    await t.pumpAndSettle();
    expect(find.text('No threats found. You are safe.'), findsOneWidget);
  });

  testWidgets('2.7 / 8.10 offline: plain message + Try again, which reloads', (t) async {
    var down = true;
    await t.pumpWidget(MaterialApp(home: ThreatsScreen(api: _api((r) async {
      if (down) throw const SocketException('down');
      return http.Response('[]', 200, headers: {'content-type': 'application/json'});
    }))));
    await t.pumpAndSettle();
    expect(find.textContaining('No internet connection'), findsOneWidget);
    down = false;
    await t.tap(find.text('Try again'));
    await t.pumpAndSettle();
    expect(find.text('No threats found. You are safe.'), findsOneWidget);
  });

  testWidgets('2.7 Resolve posts to the backend and reloads the list', (t) async {
    var resolved = false;
    var resolveCalls = 0;
    final api = _api((r) async {
      if (r.method == 'POST' && r.url.path == '/api/v1/threats/5/resolve') {
        resolveCalls++;
        resolved = true;
        return http.Response('', 204);
      }
      return http.Response(jsonEncode([_threat(5, 'Call forwarding is ON', 'CRITICAL', resolved ? 'RESOLVED' : 'OPEN')]), 200);
    });
    await t.pumpWidget(MaterialApp(home: ThreatsScreen(api: api)));
    await t.pumpAndSettle();
    await t.tap(find.text('Resolve'));
    await t.pumpAndSettle();
    expect(resolveCalls, 1);
    expect(find.text('Resolve'), findsNothing);
    expect(find.byIcon(Icons.check), findsOneWidget);
  });
}
