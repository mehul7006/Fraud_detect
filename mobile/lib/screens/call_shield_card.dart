import 'package:flutter/material.dart';

import '../core/native_bridge.dart';
import '../l10n/l10n.dart';
import '../ui/components.dart';
import '../ui/theme.dart';

/// 21.11: Call Shield settings - a master switch and one switch per rule, each with a plain sentence, plus what is
/// still needed for it to work. Honest: FraudShield never hears a call (no Android app can).
class CallShieldCard extends StatefulWidget {
  final Future<Map<String, dynamic>> Function()? load; // injectable for tests
  final Future<Map<String, dynamic>> Function(String key, bool on)? set;
  const CallShieldCard({super.key, this.load, this.set});
  @override
  State<CallShieldCard> createState() => _CallShieldCardState();
}

class _CallShieldCardState extends State<CallShieldCard> with WidgetsBindingObserver {
  Map<String, dynamic>? _s;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load();
  }

  @override
  void dispose() { WidgetsBinding.instance.removeObserver(this); super.dispose(); }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) { if (s == AppLifecycleState.resumed) _load(); }

  Object? _error; // never hide the card silently (device finding: the owner could not find the switches)

  Future<void> _load() async {
    try {
      final s = await (widget.load ?? NativeBridge.callShieldStatus)();
      if (mounted) setState(() { _s = s; _error = null; });
    } catch (e) {
      debugPrint('Call Shield settings could not load: $e');
      if (mounted) setState(() => _error = e);
    }
  }

  Future<void> _set(String key, bool on) async {
    final s = await (widget.set ?? NativeBridge.callShieldSet)(key, on);
    if (mounted) setState(() => _s = s);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final s = _s;
    if (s == null) {
      // loading, or the settings could not be read: still show the card, never an empty gap
      return Card(
        key: const Key('call-shield-card'),
        child: ListTile(
          leading: const FeatureIcon(Icons.phone_disabled_rounded, Feature.call),
          title: Text(l.csTitle),
          subtitle: Text(_error == null ? l.checking : l.csLoadFailed),
          trailing: _error == null ? null : const Icon(Icons.refresh_rounded),
          onTap: _error == null ? null : _load,
        ),
      );
    }
    final on = s['enabled'] == true;
    Widget rule(String key, String title, String body) => SwitchListTile(
          key: Key('cs-$key'), value: s[key] == true, onChanged: on ? (v) => _set(key, v) : null,
          title: Text(title), subtitle: Text(body), contentPadding: EdgeInsets.zero);
    final missing = <(String, String)>[
      if (s['canEndCalls'] != true) ('callCut', l.csNeedEndCalls),
      if (s['canJudgeCallers'] != true) ('contacts', l.csNeedContacts),
      if (s['notificationAccess'] != true) ('notificationAccess', l.csNeedNotif),
      if (s['usageAccess'] != true) ('usage', l.csNeedUsage),
    ];
    return Card(
      key: const Key('call-shield-card'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SwitchListTile(
            key: const Key('cs-enabled'), value: on, onChanged: (v) => _set('enabled', v), contentPadding: EdgeInsets.zero,
            secondary: const FeatureIcon(Icons.phone_disabled_rounded, Feature.call),
            title: Text(l.csTitle, style: Theme.of(context).textTheme.titleMedium),
            subtitle: Text(l.csIntro)),
          if (on) ...[
            rule('cutOnOtp', l.csOtp, l.csOtpBody),
            rule('cutOnRemoteApp', l.csRemote, l.csRemoteBody),
            rule('cutOnBankingApp', l.csBank, l.csBankBody), // owner 2026-11-29: default on (was warn only)
            rule('cutOnMediaAccess', l.csMedia, l.csMediaBody), // owner 2026-11-29: Gallery / Files -> cut
            rule('declineUnknownVideo', l.csVideo, l.csVideoBody),
            rule('declineAllUnknownVoip', l.csAllVoip, l.csAllVoipBody),
            // after a cut: show the STOP warning (default on) and, only then, optionally read it aloud (default off)
            rule('showWarning', l.csShowWarning, l.csShowWarningBody),
            if (s['showWarning'] == true) rule('speakWarning', l.csSpeakWarning, l.csSpeakWarningBody),
            if (s['cutOnBankingApp'] == false)
              Padding(padding: const EdgeInsets.only(top: 4), child: Text(l.csBankWarn, style: Theme.of(context).textTheme.bodySmall)),
            for (final m in missing)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Pill(m.$2, key: Key('cs-need-${m.$1}'), tone: Tone.warn, icon: Icons.info_outline_rounded),
              ),
          ],
          const SizedBox(height: 8),
          Text(l.csHonest, key: const Key('cs-honest'),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
        ]),
      ),
    );
  }
}
