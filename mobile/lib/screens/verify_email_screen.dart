import 'package:flutter/material.dart';

import '../core/api_client.dart';
import '../core/auth_service.dart';
import '../l10n/l10n.dart';
import '../ui/theme.dart';
import 'states.dart';

/// "Check your inbox": a new (or not yet verified) account must open the email link before FraudShield signs it in.
/// Pops `true` once the email is verified and the server accepted the sign-in.
class VerifyEmailScreen extends StatefulWidget {
  final AuthBackend auth;
  final ApiClient api;
  final String email;
  const VerifyEmailScreen({super.key, required this.auth, required this.api, required this.email});
  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  bool _busy = false;
  String? _msg;
  Tone _tone = Tone.info;

  Future<void> _check() async {
    setState(() { _busy = true; _msg = null; });
    try {
      if (!await widget.auth.reloadVerified()) {
        if (mounted) setState(() { _msg = context.l10n.authNotYet; _tone = Tone.warn; });
        return;
      }
      await widget.api.firebaseLogin(await widget.auth.idToken());
      if (mounted) Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (mounted) setState(() { _msg = e.status == 403 ? context.l10n.authNotYet : friendlyError(e, context.l10n); _tone = Tone.danger; });
    } catch (e) {
      if (mounted) setState(() { _msg = context.l10n.authFailed; _tone = Tone.danger; });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resend() async {
    setState(() { _busy = true; _msg = null; });
    try {
      await widget.auth.sendVerification();
      if (mounted) setState(() { _msg = context.l10n.authResent; _tone = Tone.safe; });
    } on AuthError catch (e) {
      if (mounted) setState(() { _msg = e.kind == AuthFailure.tooMany ? context.l10n.authTooMany : context.l10n.authFailed; _tone = Tone.danger; });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _other() async {
    await widget.auth.signOut();
    if (mounted) Navigator.pop(context, false);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.authVerifyTitle)),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 32), children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(gradient: AppColors.brandGradient, borderRadius: BorderRadius.circular(26)),
          child: Column(children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.18), shape: BoxShape.circle),
              child: const Icon(Icons.mark_email_unread_rounded, color: Colors.white, size: 44),
            ),
            const SizedBox(height: 14),
            Text(l.authVerifyBody(widget.email), key: const Key('verify-body'), textAlign: TextAlign.center,
                style: t.textTheme.bodyLarge?.copyWith(color: Colors.white)),
          ]),
        ),
        const SizedBox(height: 12),
        Text(l.authCheckSpam, textAlign: TextAlign.center, style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant)),
        if (_msg != null)
          Container(
            margin: const EdgeInsets.only(top: 14),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: _tone.bg(context), borderRadius: BorderRadius.circular(14)),
            child: Text(_msg!, key: const Key('verify-msg'), style: t.textTheme.bodyMedium?.copyWith(color: _tone.fg(context))),
          ),
        const SizedBox(height: 20),
        FilledButton.icon(key: const Key('verify-done'), onPressed: _busy ? null : _check,
            icon: const Icon(Icons.verified_rounded), label: Text(l.authVerifiedBtn)),
        const SizedBox(height: 10),
        OutlinedButton.icon(key: const Key('verify-resend'), onPressed: _busy ? null : _resend,
            icon: const Icon(Icons.forward_to_inbox_rounded), label: Text(l.authResend)),
        const SizedBox(height: 6),
        TextButton(key: const Key('verify-other'), onPressed: _busy ? null : _other, child: Text(l.authOtherAccount)),
      ]),
    );
  }
}
