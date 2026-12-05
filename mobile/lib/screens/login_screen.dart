import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:io' show InternetAddress, SocketException;
import '../core/api_client.dart';
import '../core/auth_service.dart';
import '../core/credential_rules.dart';
import '../core/leak_check.dart';
import '../ui/theme.dart';
import 'states.dart';
import 'verify_email_screen.dart';
import '../l10n/l10n.dart';

/// 9.6: test-crash button, compiled in only with --dart-define CRASH_TEST=true.
const bool kCrashTest = bool.fromEnvironment('CRASH_TEST');

/// Sign in / create account.
/// With Firebase ([auth] set, the normal app): email + password through Firebase Authentication - a new account must
/// verify its email before it can continue - plus "Forgot password?" and "Continue with Google". The server only
/// accepts verified Firebase accounts. Without Firebase (widget tests, the debug-only device test build) the old
/// direct server sign-in is used.
class LoginScreen extends StatefulWidget {
  final VoidCallback onDone;
  final ApiClient? api; // injectable for tests; defaults to the app-wide client
  final AuthBackend? auth; // injectable for tests; defaults to [appAuth]
  final PasswordLeakCheck? leakCheck; // 20.6, injectable for tests
  final Future<bool> Function()? hasInternet; // injectable for tests; default: a quick name lookup
  const LoginScreen({super.key, required this.onDone, this.api, this.auth, this.leakCheck, this.hasInternet});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _confirm = TextEditingController(); // create account: type the password twice
  bool _busy = false, _register = false, _showPass = false;
  String? _error, _info;
  /// One phone at a time (owner rule 2026-12-05): this phone was signed out because the account signed in elsewhere.
  late final bool _otherPhone = (_api.sessionEndedReason ?? '').contains('another phone');

  ApiClient get _api => widget.api ?? ApiClient.instance;
  AuthBackend? get _auth => widget.auth ?? appAuth;

  @override
  void initState() {
    super.initState();
    _pass.addListener(() { if (_register && mounted) setState(() {}); }); // live strength hint
    _confirm.addListener(() { if (_register && mounted) setState(() {}); }); // live "passwords match"
  }

  late final PasswordLeakCheck _leak = widget.leakCheck ?? PasswordLeakCheck(); // one client, closed in dispose

  @override
  void dispose() {
    if (widget.leakCheck == null) _leak.close();
    _email.dispose(); _pass.dispose(); _confirm.dispose();
    super.dispose();
  }

  String _authMessage(AuthError e) {
    final l = context.l10n;
    return switch (e.kind) {
      AuthFailure.wrongCredentials => l.wrongPassword,
      AuthFailure.emailInUse => l.emailTaken,
      AuthFailure.weakPassword => l.authPwMix,
      AuthFailure.invalidEmail => l.authEmailInvalid,
      AuthFailure.tooMany => l.authTooMany,
      AuthFailure.network => friendlyError(const SocketException('offline'), l),
      AuthFailure.googleNotSetUp => l.authGoogleNotSetUp,
      AuthFailure.notSetUp => l.authNotSetUp,
      AuthFailure.cancelled => '',
      AuthFailure.other => l.authFailed,
    };
  }

  /// Firebase account signed in: verified -> server sign-in; not verified -> the "check your inbox" screen.
  Future<void> _continueWith(AuthBackend auth, AuthUser u) async {
    if (!u.emailVerified) {
      if (!mounted) return;
      final ok = await Navigator.push<bool>(context, MaterialPageRoute(
          builder: (_) => VerifyEmailScreen(auth: auth, api: _api, email: u.email)));
      if (ok == true) widget.onDone();
      return;
    }
    await _api.firebaseLogin(await auth.idToken());
    widget.onDone();
  }

  static Future<bool> _online() async {
    try {
      final r = await InternetAddress.lookup('www.google.com').timeout(const Duration(seconds: 3));
      return r.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  Future<void> _run(Future<void> Function() body) async {
    setState(() { _busy = true; _error = null; _info = null; });
    try {
      await body();
    } on AuthError catch (e) {
      // device test 2026-12-06 (OnePlus, no Wi-Fi / mobile data): Google's account picker works offline, then Android
      // reports the failed sign-in as "cancelled" - the screen showed nothing. Offline is now said plainly.
      if (e.kind == AuthFailure.cancelled && !await (widget.hasInternet ?? _online)()) {
        if (mounted) setState(() => _error = friendlyError(const SocketException('offline'), context.l10n));
        return;
      }
      final m = _authMessage(e);
      if (mounted && m.isNotEmpty) setState(() => _error = m);
    } on ApiException catch (e) {
      if (!mounted) return;
      final l = context.l10n;
      setState(() => _error = e.status == 401
          ? l.wrongPassword
          : e.status == 409
              ? l.emailTaken
              : e.status == 400 || e.status == 403
                  ? e.message
                  : friendlyError(e, l));
    } catch (e) {
      if (kDebugMode) debugPrint('login/register failed: ${e.runtimeType}'); // debug builds only; no password / token
      if (!mounted) return;
      setState(() => _error = friendlyError(e, context.l10n));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _submit() async {
    final l = context.l10n;
    final email = _email.text.trim(), pass = _pass.text;
    final bad = CredentialRules.emailProblem(email, l) ??
        (_register ? CredentialRules.passwordProblem(pass, email, l) ?? (pass != _confirm.text ? l.authPwMismatch : null) : null);
    if (bad != null) { setState(() { _error = bad; _info = null; }); return; }
    // 20.6: a new password that already appeared in data leaks is refused (k-anonymity: only 5 hash characters
    // leave the phone). Offline / slow = skipped, never blocks sign-up.
    if (_register) {
      setState(() { _busy = true; _error = null; _info = null; });
      final n = await _leak.timesLeaked(pass);
      if (!mounted) return;
      setState(() => _busy = false);
      if (n != null && n > 0) { setState(() => _error = context.l10n.leakPwFound(n)); return; }
    }
    final auth = _auth;
    await _run(() async {
      if (auth == null) { // tests / debug device test: direct server sign-in
        _register ? await _api.register(email, pass) : await _api.login(email, pass);
        widget.onDone();
        return;
      }
      final u = _register ? await auth.signUp(email, pass) : await auth.signIn(email, pass);
      await _continueWith(auth, u);
    });
  }

  Future<void> _forgot() async {
    final l = context.l10n;
    final email = _email.text.trim();
    if (CredentialRules.emailProblem(email, l) != null) { setState(() => _error = l.authEnterEmailFirst); return; }
    await _run(() async {
      await _auth!.resetPassword(email);
      if (mounted) setState(() => _info = l.authResetSent(email));
    });
  }

  Future<void> _google() async {
    final auth = _auth!;
    await _run(() async => _continueWith(auth, await auth.google()));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context);
    final top = MediaQuery.paddingOf(context).top;
    final firebase = _auth != null;
    return Scaffold(
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: ListView(padding: EdgeInsets.zero, children: [
          // brand hero: shield, name, one-line promise
          Container(
            padding: EdgeInsets.fromLTRB(24, top + 40, 24, 56),
            decoration: const BoxDecoration(
              gradient: AppColors.brandGradient,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(36)),
            ),
            child: Column(children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16), shape: BoxShape.circle,
                  border: Border.all(color: Colors.white.withValues(alpha: 0.35), width: 2),
                ),
                child: const Icon(Icons.shield_moon, size: 56, color: Colors.white),
              ),
              const SizedBox(height: 16),
              Text(l.appTitle, style: t.textTheme.headlineMedium?.copyWith(color: Colors.white)),
              const SizedBox(height: 6),
              Text(l.ui2LoginPromise, textAlign: TextAlign.center,
                  style: t.textTheme.bodyLarge?.copyWith(color: Colors.white)),
            ]),
          ),
          // form card, lifted over the hero edge
          Transform.translate(
            offset: const Offset(0, -28),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Card(
                elevation: 6,
                shadowColor: AppColors.indigo.withValues(alpha: 0.25),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    TextField(controller: _email, keyboardType: TextInputType.emailAddress, autofillHints: const [AutofillHints.email],
                        decoration: InputDecoration(labelText: l.email, prefixIcon: const Icon(Icons.alternate_email_rounded))),
                    const SizedBox(height: 14),
                    TextField(key: const Key('auth-pass'), controller: _pass, obscureText: !_showPass,
                        autofillHints: [_register ? AutofillHints.newPassword : AutofillHints.password],
                        decoration: InputDecoration(labelText: l.passwordHint, prefixIcon: const Icon(Icons.lock_outline_rounded),
                            suffixIcon: IconButton(key: const Key('auth-show-pass'),
                                tooltip: _showPass ? l.authHidePassword : l.authShowPassword,
                                icon: Icon(_showPass ? Icons.visibility_off_rounded : Icons.visibility_rounded),
                                onPressed: () => setState(() => _showPass = !_showPass)))),
                    if (_register && _pass.text.isNotEmpty) _strength(context),
                    if (_register) ...[
                      const SizedBox(height: 14),
                      TextField(key: const Key('auth-confirm'), controller: _confirm, obscureText: !_showPass,
                          autofillHints: const [AutofillHints.newPassword],
                          decoration: InputDecoration(labelText: l.authConfirmPassword, prefixIcon: const Icon(Icons.lock_reset_rounded))),
                      if (_confirm.text.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 6, left: 4),
                          child: Row(children: [
                            Icon(_confirm.text == _pass.text ? Icons.check_circle_rounded : Icons.cancel_rounded, size: 18,
                                color: (_confirm.text == _pass.text ? Tone.safe : Tone.danger).fg(context)),
                            const SizedBox(width: 6),
                            Expanded(child: Text(_confirm.text == _pass.text ? l.authPwMatch : l.authPwMismatch,
                                key: const Key('auth-match'),
                                style: t.textTheme.bodySmall?.copyWith(color: (_confirm.text == _pass.text ? Tone.safe : Tone.danger).fg(context)))),
                          ]),
                        ),
                    ],
                    if (firebase && !_register)
                      Align(alignment: Alignment.centerRight,
                          child: TextButton(key: const Key('auth-forgot'), onPressed: _busy ? null : _forgot, child: Text(l.authForgot))),
                    if (_info != null) _note(context, _info!, Tone.safe, Icons.mark_email_read_rounded),
                    if (_otherPhone && _error == null && _info == null)
                      KeyedSubtree(key: const Key('login-other-phone'),
                          child: _note(context, context.l10n.authSignedInElsewhere, Tone.warn, Icons.phonelink_lock_rounded)),
                    if (_error != null) _note(context, _error!, Tone.danger, Icons.error_outline_rounded),
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: _busy ? null : _submit,
                      child: _busy
                          ? SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.4, semanticsLabel: l.signingIn))
                          : Text(_register ? l.createAccount : l.login),
                    ),
                    if (firebase) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Row(children: [
                          const Expanded(child: Divider(height: 1)),
                          Padding(padding: const EdgeInsets.symmetric(horizontal: 12),
                              child: Text(l.authOr, style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant))),
                          const Expanded(child: Divider(height: 1)),
                        ]),
                      ),
                      OutlinedButton.icon(
                        key: const Key('auth-google'),
                        onPressed: _busy ? null : _google,
                        icon: const Icon(Icons.g_mobiledata_rounded, size: 30),
                        label: Text(l.authGoogle),
                      ),
                    ],
                    const SizedBox(height: 6),
                    TextButton(key: const Key('auth-toggle'), onPressed: () => setState(() { _register = !_register; _error = null; _info = null; _confirm.clear(); }),
                        child: Text(_register ? l.haveAccount : l.newHere)),
                    // 9.6: only in builds made with --dart-define CRASH_TEST=true (never in store builds) - checks Crashlytics
                    if (kCrashTest)
                      TextButton(key: const Key('test-crash'), onPressed: () => throw StateError('FraudShield Crashlytics test crash'),
                          child: const Text('Send test crash')),
                  ]),
                ),
              ),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _strength(BuildContext context) {
    final l = context.l10n;
    final s = CredentialRules.strength(_pass.text);
    final tone = switch (s) { 0 => Tone.danger, 1 => Tone.warn, _ => Tone.safe };
    final label = [l.authWeak, l.authFair, l.authGood, l.authStrong][s];
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(children: [
        Expanded(child: ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(value: (s + 1) / 4, minHeight: 6, color: tone.fg(context), backgroundColor: tone.bg(context)),
        )),
        const SizedBox(width: 10),
        Flexible(child: Text(l.authStrength(label), key: const Key('pw-strength'),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: tone.fg(context), fontWeight: FontWeight.w600))),
      ]),
    );
  }

  Widget _note(BuildContext context, String text, Tone tone, IconData icon) {
    final t = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: tone.bg(context), borderRadius: BorderRadius.circular(14)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: tone.fg(context), size: 20),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: t.textTheme.bodyMedium?.copyWith(color: tone.fg(context)))),
      ]),
    );
  }
}
