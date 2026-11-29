import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Why a sign-in step failed, in words the login screen can show.
enum AuthFailure { wrongCredentials, emailInUse, weakPassword, invalidEmail, tooMany, network, googleNotSetUp, notSetUp, cancelled, other }

class AuthError implements Exception {
  final AuthFailure kind;
  final String? detail;
  AuthError(this.kind, [this.detail]);
  @override
  String toString() => 'AuthError($kind${detail == null ? '' : ': $detail'})';
}

/// The signed-in Firebase account (email + whether the address is verified).
class AuthUser {
  final String email;
  final bool emailVerified;
  const AuthUser(this.email, this.emailVerified);
}

/// Sign-in provider used by the login screen. Firebase in the app; tests pass a fake.
abstract class AuthBackend {
  Future<AuthUser> signIn(String email, String password);
  Future<AuthUser> signUp(String email, String password); // also sends the verification email
  Future<void> sendVerification();
  Future<bool> reloadVerified();
  Future<String> idToken();
  Future<void> resetPassword(String email);
  Future<AuthUser> google();
  Future<void> signOut();
  String? get currentEmail;
}

/// Set in main() when Firebase is configured (null in tests and in debug builds made with FS_DEV_PASSWORD_LOGIN=true,
/// which keep the old direct password sign-in for the automated device test).
AuthBackend? appAuth;

/// Debug-only switch for the end-to-end device test: never active in release builds.
const bool kDevPasswordLogin = kDebugMode && bool.fromEnvironment('FS_DEV_PASSWORD_LOGIN');

class FirebaseAuthBackend implements AuthBackend {
  FirebaseAuth get _fa => FirebaseAuth.instance;
  bool _googleReady = false;

  AuthError _map(Object e) {
    if (e is AuthError) return e;
    if (e is FirebaseAuthException) {
      return switch (e.code) {
        'wrong-password' || 'invalid-credential' || 'user-not-found' || 'INVALID_LOGIN_CREDENTIALS' => AuthError(AuthFailure.wrongCredentials),
        'email-already-in-use' => AuthError(AuthFailure.emailInUse),
        'weak-password' || 'password-does-not-meet-requirements' => AuthError(AuthFailure.weakPassword, e.message),
        'invalid-email' => AuthError(AuthFailure.invalidEmail),
        'too-many-requests' => AuthError(AuthFailure.tooMany),
        'network-request-failed' => AuthError(AuthFailure.network),
        // email sign-in switched off, or Firebase Authentication never set up in the console (device finding
        // 2026-11-25: CONFIGURATION_NOT_FOUND) - an owner setup problem, said plainly instead of "failed"
        'operation-not-allowed' || 'configuration-not-found' => AuthError(AuthFailure.notSetUp, e.code),
        _ when '${e.code} ${e.message}'.contains('CONFIGURATION_NOT_FOUND') => AuthError(AuthFailure.notSetUp, e.code),
        _ => AuthError(AuthFailure.other, e.code),
      };
    }
    if (e is GoogleSignInException) {
      return e.code == GoogleSignInExceptionCode.canceled
          ? AuthError(AuthFailure.cancelled)
          : AuthError(AuthFailure.googleNotSetUp, e.code.name);
    }
    return AuthError(AuthFailure.other, e.runtimeType.toString());
  }

  AuthUser _user(User u) => AuthUser(u.email ?? '', u.emailVerified);

  @override
  String? get currentEmail => _fa.currentUser?.email;

  @override
  Future<AuthUser> signIn(String email, String password) async {
    try {
      final c = await _fa.signInWithEmailAndPassword(email: email.trim(), password: password);
      return _user(c.user!);
    } catch (e) { throw _map(e); }
  }

  @override
  Future<AuthUser> signUp(String email, String password) async {
    try {
      final c = await _fa.createUserWithEmailAndPassword(email: email.trim(), password: password);
      await c.user!.sendEmailVerification();
      return _user(c.user!);
    } catch (e) { throw _map(e); }
  }

  @override
  Future<void> sendVerification() async {
    try { await _fa.currentUser?.sendEmailVerification(); } catch (e) { throw _map(e); }
  }

  @override
  Future<bool> reloadVerified() async {
    try {
      await _fa.currentUser?.reload();
      return _fa.currentUser?.emailVerified ?? false;
    } catch (e) { throw _map(e); }
  }

  @override
  Future<String> idToken() async {
    try {
      final t = await _fa.currentUser?.getIdToken(true); // fresh: carries the new email_verified
      if (t == null) throw AuthError(AuthFailure.other, 'no user');
      return t;
    } catch (e) { throw _map(e); }
  }

  @override
  Future<void> resetPassword(String email) async {
    try { await _fa.sendPasswordResetEmail(email: email.trim()); } catch (e) { throw _map(e); }
  }

  @override
  Future<AuthUser> google() async {
    try {
      if (!_googleReady) { await GoogleSignIn.instance.initialize(); _googleReady = true; }
      final account = await GoogleSignIn.instance.authenticate();
      final idt = account.authentication.idToken;
      if (idt == null) throw AuthError(AuthFailure.googleNotSetUp, 'no id token');
      final c = await _fa.signInWithCredential(GoogleAuthProvider.credential(idToken: idt));
      return _user(c.user!);
    } catch (e) { throw _map(e); }
  }

  @override
  Future<void> signOut() async {
    try { await GoogleSignIn.instance.signOut(); } catch (_) {}
    try { await _fa.signOut(); } catch (_) {}
  }
}
