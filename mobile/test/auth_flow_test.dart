import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fraudshield/core/api_client.dart';
import 'package:fraudshield/core/auth_service.dart';
import 'package:fraudshield/l10n/app_localizations.dart';
import 'package:fraudshield/screens/login_screen.dart';
import 'package:fraudshield/screens/verify_email_screen.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'helpers.dart';

/// Firebase sign-in on the login screen: rules before sending, verified email required, Google, forgot password.
void main() {
  late FakeAuth auth;
  late List<String> server;
  late int done;

  ApiClient api() => ApiClient(
      client: MockClient((r) async {
        server.add('${r.url.path} ${r.body}');
        return http.Response(jsonEncode({'token': 'tok', 'refreshToken': 'rt'}), 200);
      }),
      store: MemoryTokenStore(), baseUrl: 'http://test/api/v1');

  var online = true;
  setUp(() { auth = FakeAuth(); server = []; done = 0; online = true; });

  Future<void> pump(WidgetTester t, {AuthBackend? withAuth}) async {
    t.view.physicalSize = const Size(1080, 3200);
    t.view.devicePixelRatio = 2.5;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales,
      home: LoginScreen(api: api(), auth: withAuth ?? auth, onDone: () => done++, hasInternet: () async => online),
    ));
    await t.pumpAndSettle();
  }

  Future<void> fill(WidgetTester t, String email, String pass, {String? confirm}) async {
    await t.enterText(find.byType(TextField).at(0), email);
    await t.enterText(find.byKey(const Key('auth-pass')), pass);
    if (find.byKey(const Key('auth-confirm')).evaluate().isNotEmpty) {
      await t.enterText(find.byKey(const Key('auth-confirm')), confirm ?? pass); // create account: typed twice
    }
    await t.pump();
  }

  testWidgets('sign-up: confirm password must match; live hint; show/hide toggle', (t) async {
    await pump(t);
    await t.tap(find.text('New here? Register'));
    await t.pump();
    expect(find.byKey(const Key('auth-confirm')), findsOneWidget, reason: 'create account asks for the password twice');
    await fill(t, 'asha@example.com', 'Fraud-Shield-9', confirm: 'Fraud-Shield-8');
    expect(find.text('Passwords do not match - type the same password twice'), findsOneWidget, reason: 'live hint');
    await t.tap(find.text('Create account'));
    await t.pumpAndSettle();
    expect(auth.calls, isEmpty, reason: 'nothing sent while they differ');
    await fill(t, 'asha@example.com', 'Fraud-Shield-9');
    expect(find.text('Passwords match'), findsOneWidget);
    expect(t.widget<TextField>(find.byKey(const Key('auth-pass'))).obscureText, isTrue);
    await t.tap(find.byKey(const Key('auth-show-pass')));
    await t.pump();
    expect(t.widget<TextField>(find.byKey(const Key('auth-pass'))).obscureText, isFalse);
    expect(t.widget<TextField>(find.byKey(const Key('auth-confirm'))).obscureText, isFalse);
    await t.tap(find.text('Create account'));
    await t.pumpAndSettle();
    expect(find.byType(VerifyEmailScreen), findsOneWidget, reason: 'matching -> account created -> verify email');
  });

  testWidgets('login (existing account) has no confirm field', (t) async {
    await pump(t);
    expect(find.byKey(const Key('auth-confirm')), findsNothing);
  });

  testWidgets('invalid email is caught before anything is sent', (t) async {
    await pump(t);
    await fill(t, 'name@test', 'Fraud-Shield-9');
    await t.tap(find.text('Login'));
    await t.pumpAndSettle();
    expect(find.text('Enter a valid email address, like name@example.com'), findsOneWidget);
    expect(auth.calls, isEmpty);
    expect(server, isEmpty);
  });

  testWidgets('sign-up: live strength hint and the password rules', (t) async {
    await pump(t);
    await t.tap(find.text('New here? Register'));
    await t.pump();
    await fill(t, 'asha@example.com', 'abc');
    expect(find.text('Password strength: weak'), findsOneWidget);
    await fill(t, 'asha@example.com', 'Fraud-Shield-9');
    expect(find.text('Password strength: strong'), findsOneWidget);
    for (final (pass, msg) in [
      ('password123', 'This password is too common - choose another'),
      ('onlyletters', 'Use letters and numbers together'),
      ('short1', 'Use at least 8 characters'),
      ('asha2026x', 'Do not use your email name in the password'),
    ]) {
      await fill(t, 'asha@example.com', pass);
      await t.tap(find.text('Create account'));
      await t.pumpAndSettle();
      expect(find.text(msg), findsOneWidget, reason: pass);
    }
    expect(auth.calls, isEmpty);
  });

  testWidgets('new account: verification email, no sign-in until the link is opened', (t) async {
    await pump(t);
    await t.tap(find.text('New here? Register'));
    await t.pump();
    await fill(t, 'asha@example.com', 'Fraud-Shield-9');
    await t.tap(find.text('Create account'));
    await t.pumpAndSettle();
    expect(find.byType(VerifyEmailScreen), findsOneWidget);
    expect(find.textContaining('asha@example.com'), findsWidgets);
    expect(server, isEmpty, reason: 'unverified: the server is never asked');

    await t.tap(find.byKey(const Key('verify-done')));
    await t.pumpAndSettle();
    expect(find.text('Not verified yet - open the link in the email first.'), findsOneWidget);
    expect(server, isEmpty);

    await t.tap(find.byKey(const Key('verify-resend')));
    await t.pumpAndSettle();
    expect(auth.calls.where((c) => c == 'resend'), hasLength(1));

    auth.verified = true;
    await t.tap(find.byKey(const Key('verify-done')));
    await t.pumpAndSettle();
    expect(server.single, contains('/api/v1/auth/firebase'));
    expect(server.single, contains('fake-id-token'));
    expect(done, 1);
  });

  testWidgets('verified sign-in goes straight to the server sign-in', (t) async {
    auth.verified = true;
    await pump(t);
    await fill(t, 'asha@example.com', 'Fraud-Shield-9');
    await t.tap(find.text('Login'));
    await t.pumpAndSettle();
    expect(server.single, contains('/auth/firebase'));
    expect(done, 1);
  });

  testWidgets('unverified existing account is sent to the verify screen, not signed in', (t) async {
    await pump(t);
    await fill(t, 'asha@example.com', 'Fraud-Shield-9');
    await t.tap(find.text('Login'));
    await t.pumpAndSettle();
    expect(find.byType(VerifyEmailScreen), findsOneWidget);
    await t.tap(find.byKey(const Key('verify-other')));
    await t.pumpAndSettle();
    expect(auth.calls, contains('signOut'));
    expect(done, 0);
  });

  testWidgets('Continue with Google signs in; not set up -> plain message', (t) async {
    await pump(t);
    await t.tap(find.byKey(const Key('auth-google')));
    await t.pumpAndSettle();
    expect(auth.calls, contains('google'));
    expect(done, 1);

    auth.fail = AuthError(AuthFailure.googleNotSetUp);
    await pump(t);
    await t.tap(find.byKey(const Key('auth-google')));
    await t.pumpAndSettle();
    expect(find.text('Google sign-in is not available yet. Please use email and password.'), findsOneWidget);
  });

  /// Device test 2026-12-06 (OnePlus without internet): Google "cancelled" + offline showed nothing at all.
  testWidgets('Google without internet says so; a real cancel stays quiet', (t) async {
    auth.fail = AuthError(AuthFailure.cancelled);
    online = false;
    await pump(t);
    await t.tap(find.byKey(const Key('auth-google')));
    await t.pumpAndSettle();
    expect(find.textContaining('internet'), findsWidgets);
    online = true;
    await pump(t);
    await t.tap(find.byKey(const Key('auth-google')));
    await t.pumpAndSettle();
    expect(find.textContaining('internet'), findsNothing);
    expect(done, 0);
  });

  testWidgets('wrong password and too many attempts show plain messages', (t) async {
    auth.fail = AuthError(AuthFailure.wrongCredentials);
    await pump(t);
    await fill(t, 'asha@example.com', 'Fraud-Shield-9');
    await t.tap(find.text('Login'));
    await t.pumpAndSettle();
    expect(find.text('Wrong email or password'), findsOneWidget);
    auth.fail = AuthError(AuthFailure.tooMany);
    await t.tap(find.text('Login'));
    await t.pumpAndSettle();
    expect(find.text('Too many attempts. Please wait a few minutes and try again.'), findsOneWidget);
  });

  testWidgets('forgot password: needs the email, then sends the reset link', (t) async {
    await pump(t);
    await t.tap(find.byKey(const Key('auth-forgot')));
    await t.pumpAndSettle();
    expect(find.text('Enter your email address first'), findsOneWidget);
    await t.enterText(find.byType(TextField).at(0), 'asha@example.com');
    await t.tap(find.byKey(const Key('auth-forgot')));
    await t.pumpAndSettle();
    expect(auth.calls, contains('reset:asha@example.com'));
    expect(find.text('We sent a password reset link to asha@example.com.'), findsOneWidget);
  });

  testWidgets('without Firebase (tests / debug device test) the direct server sign-in is used', (t) async {
    appAuth = null;
    t.view.physicalSize = const Size(1080, 3200);
    t.view.devicePixelRatio = 2.5;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(home: LoginScreen(api: api(), onDone: () => done++)));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('auth-google')), findsNothing);
    await fill(t, 'asha@example.com', 'Fraud-Shield-9');
    await t.tap(find.text('Login'));
    await t.pumpAndSettle();
    expect(server.single, contains('/auth/login'));
    expect(done, 1);
  });
}
