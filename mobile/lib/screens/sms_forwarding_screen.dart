import 'package:flutter/material.dart';

import '../core/carrier_classifier.dart';

import '../core/native_bridge.dart';
import '../l10n/l10n.dart';
import '../ui/components.dart';
import '../ui/screen_kit.dart';
import '../ui/theme.dart';
import 'sms_audit_screen.dart';

/// 3.8: SMS can leave the phone two ways - an app that reads/forwards SMS (shown and removable right here), or
/// forwarding set at the operator. The operator setting is asked from the network in the background (*#21#, per
/// service: voice / data / SMS) and turned off in one tap (##002#); the dialer codes remain as a fallback, and
/// operator-specific SMS forwarding services that the network does not report still need customer care.
class SmsForwardingScreen extends StatefulWidget {
  final AppsLoader? loader; // injectable for tests
  final Future<void> Function(String package)? onUninstall;
  final Future<void> Function(String package)? onReview;
  final Future<void> Function(String code)? onDial;
  final Future<String> Function(String code)? onUssd; // network query in the background (no dialer)
  final Future<String> Function()? onDisable; // ##002# in the background
  const SmsForwardingScreen({super.key, this.loader, this.onUninstall, this.onReview, this.onDial, this.onUssd, this.onDisable});

  @override
  State<SmsForwardingScreen> createState() => _SmsForwardingScreenState();
}

class _SmsForwardingScreenState extends State<SmsForwardingScreen> {
  late Future<List<Map<String, dynamic>>> _f = _load();

  Future<List<Map<String, dynamic>>> _load() => (widget.loader ?? NativeBridge.auditApps)();

  Future<void> _dial(String code) => (widget.onDial ?? NativeBridge.dial)(code); // opens the dialer, never calls

  // ---- automatic operator check: the network is asked in the background, nothing to type
  String? _reply;
  bool _busy = false;
  /// the network refused (device finding, Vi on 4G: "Unexpected response from network" / ERROR:-1) - the user must be
  /// told what works instead, above all when the one-tap TURN-OFF is the thing that failed
  bool _refused = false;
  final _classifier = CarrierClassifier.builtIn();

  static bool _isRefusal(String? r) => r != null &&
      (r.startsWith('ERROR') || RegExp(r'unexpected response|network error|connection problem|invalid mmi', caseSensitive: false).hasMatch(r));

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    setState(() => _busy = true);
    String r;
    try { r = await (widget.onUssd ?? NativeBridge.ussd)('*#21#'); } catch (_) { r = 'ERROR'; }
    if (mounted) setState(() { _reply = r; _busy = false; if (_isRefusal(r)) _refused = true; });
  }

  Future<void> _turnOff() async {
    final l = context.l10n;
    final ok = await showDialog<bool>(context: context, builder: (c) => AlertDialog(
      icon: const Icon(Icons.phone_disabled_rounded),
      title: Text(l.secFwdOffTitle),
      content: Text(l.secFwdOffBody),
      actions: [
        TextButton(key: const Key('fwd-off-no'), onPressed: () => Navigator.pop(c, false), child: Text(l.vpnNotNow)),
        FilledButton(key: const Key('fwd-off-yes'), onPressed: () => Navigator.pop(c, true), child: Text(l.secFwdOffConfirm)),
      ],
    ));
    if (ok != true || !mounted) return;
    setState(() { _busy = true; _refused = false; });
    String res;
    try { res = await (widget.onDisable ?? NativeBridge.disableCallForwarding)(); } catch (_) { res = 'ERROR'; }
    if (_isRefusal(res) && mounted) setState(() => _refused = true);
    await _check();
  }

  Widget _operatorStatus(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context);
    final rows = _classifier.services(_reply);
    final overall = _classifier.classify(_reply);
    final readable = rows.isNotEmpty && overall != CarrierState.unknown;
    final anyOn = overall == CarrierState.active;
    return Card(
      key: const Key('fwd-auto'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Icon(anyOn ? Icons.warning_rounded : (readable ? Icons.verified_rounded : Icons.help_outline_rounded),
                color: (anyOn ? Tone.danger : (readable ? Tone.safe : Tone.warn)).fg(context)),
            const SizedBox(width: 10),
            Expanded(child: Text(
              _busy ? l.secFwdChecking : anyOn ? l.secFwdOn : readable ? l.secFwdAllOff : l.secFwdUnreadable,
              key: const Key('fwd-auto-headline'),
              style: t.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            )),
          ]),
          if (_busy) const Padding(padding: EdgeInsets.only(top: 10), child: LinearProgressIndicator()),
          if (!_busy && readable) ...[
            const SizedBox(height: 10),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final r in rows)
                Pill('${r.service}: ${r.state == CarrierState.active ? l.secFwdForwarded : r.state == CarrierState.inactive ? l.secFwdNotForwarded : '?'}',
                    tone: r.state == CarrierState.active ? Tone.danger : r.state == CarrierState.inactive ? Tone.safe : Tone.neutral,
                    icon: r.service.toLowerCase().contains('sms') ? Icons.sms_rounded : Icons.call_rounded),
            ]),
          ],
          const SizedBox(height: 12),
          Wrap(spacing: 10, runSpacing: 10, children: [
            OutlinedButton.icon(key: const Key('fwd-recheck'), onPressed: _busy ? null : _check,
                icon: const Icon(Icons.refresh_rounded), label: Text(l.secFwdRecheck)),
            if (anyOn || !readable)
              FilledButton.icon(key: const Key('fwd-off'), onPressed: _busy ? null : _turnOff,
                  icon: const Icon(Icons.phone_disabled_rounded), label: Text(l.secFwdTurnOff)),
          ]),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l.smsFwdTitle)),
      body: RefreshIndicator(
        onRefresh: () async { setState(() { _f = _load(); }); await _f.catchError((_) => <Map<String, dynamic>>[]); },
        child: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 24), children: [
          IntroBanner(icon: Icons.forward_to_inbox_rounded, feature: Feature.message, text: l.smsFwdIntro),

          // ---- 1. apps on this phone
          SectionTitle(l.smsFwd1Title, subtitle: l.smsFwd1Body),
          FutureBuilder<List<Map<String, dynamic>>>(
            future: _f,
            builder: (c, s) {
              if (s.hasError) {
                return NoticeCard(icon: Icons.error_outline_rounded, tone: Tone.info, title: l.secSmsAppsTitle, body: l.secSmsCheckFailed);
              }
              if (!s.hasData) return const Padding(padding: EdgeInsets.all(12), child: LinearProgressIndicator());
              final user = s.data!.where((a) => canReadMessages(a) && a['isSystem'] != true).toList()
                ..sort((a, b) => (a['label'] as String).toLowerCase().compareTo((b['label'] as String).toLowerCase()));
              if (user.isEmpty) {
                return Card(
                  key: const Key('sms-none'),
                  color: Tone.safe.bg(context),
                  child: ListTile(leading: Icon(Icons.check_circle_rounded, color: Tone.safe.fg(context)), title: Text(l.secSmsNone)),
                );
              }
              return Column(children: [
                for (final a in user) SmsAppRow(app: a, canUninstall: true, onUninstall: widget.onUninstall, onReview: widget.onReview),
              ]);
            },
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SmsAuditScreen(loader: widget.loader))),
              child: Text(l.smsFwd1Button),
            ),
          ),

          // ---- 2. operator forwarding: checked automatically with the network; dialer codes only as a fallback
          SectionTitle(l.secFwdOperatorTitle),
          _operatorStatus(context),
          if (_refused)
            NoticeCard(key: const Key('fwd-refused'), icon: Icons.cell_tower_rounded, tone: Tone.warn,
                title: l.secFwdRefusedTitle, body: l.secFwdRefusedBody),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(l.secFwdOperatorBody, style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  key: const Key('fwd-check'),
                  onPressed: () => _dial('*#21#'),
                  icon: const Icon(Icons.dialpad_rounded),
                  label: Text(l.secFwdCheck),
                ),
                const SizedBox(height: 10),
                FilledButton.icon(
                  key: const Key('fwd-cancel'),
                  onPressed: () => _dial('##002#'),
                  icon: const Icon(Icons.phone_disabled_rounded),
                  label: Text(l.secFwdCancel),
                ),
              ]),
            ),
          ),

          // ---- 3. what only the operator / the user can check
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(children: [
                StepRow(n: 1, feature: Feature.message, title: l.smsFwd2Title, body: l.smsFwd2Body),
                StepRow(n: 2, feature: Feature.message, title: l.smsFwd3Title, body: l.smsFwd3Body, last: true),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}
