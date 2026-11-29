import 'package:flutter/material.dart';

import '../core/leak_check.dart';
import '../l10n/l10n.dart';
import '../ui/components.dart';
import '../ui/screen_kit.dart';
import '../ui/theme.dart';

/// 20.6: "Has my password leaked?" - checked with k-anonymity (only 5 characters of a scrambled code leave the phone,
/// never the password). Free, no key. (The paid email-breach check was dropped by the owner, 2026-11-26.)
class LeakCheckScreen extends StatefulWidget {
  final PasswordLeakCheck? check; // injectable for tests
  const LeakCheckScreen({super.key, this.check});
  @override
  State<LeakCheckScreen> createState() => _LeakCheckScreenState();
}

class _LeakCheckScreenState extends State<LeakCheckScreen> {
  final _pass = TextEditingController();
  bool _show = false, _busy = false, _checked = false;
  int? _times; // null after a check = could not check

  @override
  void dispose() {
    _pass.dispose();
    super.dispose();
  }

  Future<void> _check() async {
    if (_pass.text.isEmpty) return;
    setState(() { _busy = true; _checked = false; });
    final n = await (widget.check ?? PasswordLeakCheck()).timesLeaked(_pass.text);
    if (mounted) setState(() { _busy = false; _checked = true; _times = n; });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.leakTitle)),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 24), children: [
        IntroBanner(icon: Icons.password_rounded, feature: Feature.account, text: l.leakIntro),
        TextField(
          key: const Key('leak-input'), controller: _pass, obscureText: !_show,
          autofillHints: const [AutofillHints.password],
          decoration: InputDecoration(labelText: l.leakPasswordLabel, prefixIcon: const Icon(Icons.lock_outline_rounded),
              suffixIcon: IconButton(tooltip: _show ? l.authHidePassword : l.authShowPassword,
                  icon: Icon(_show ? Icons.visibility_off_rounded : Icons.visibility_rounded),
                  onPressed: () => setState(() => _show = !_show))),
          onSubmitted: (_) => _check(),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(key: const Key('leak-check'), onPressed: _busy ? null : _check,
            icon: const Icon(Icons.search_rounded), label: Text(l.leakCheckButton)),
        if (_busy) const Padding(padding: EdgeInsets.only(top: 12), child: LinearProgressIndicator()),
        if (_checked && !_busy) ...[
          const SizedBox(height: 12),
          if (_times == null)
            NoticeCard(key: const Key('leak-unknown'), icon: Icons.wifi_off_rounded, tone: Tone.info, title: l.leakUnknownTitle, body: l.leakUnknownBody)
          else if (_times! > 0)
            NoticeCard(key: const Key('leak-found'), icon: Icons.warning_rounded, tone: Tone.danger,
                title: l.leakFoundTitle(_times!), body: l.leakFoundBody)
          else
            NoticeCard(key: const Key('leak-clean'), icon: Icons.verified_rounded, tone: Tone.safe, title: l.leakCleanTitle, body: l.leakCleanBody),
        ],
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 12, 4, 0),
          child: Text(l.leakPrivacy, style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
        ),
      ]),
    );
  }
}
