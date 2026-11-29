import 'package:flutter/material.dart';

import '../core/api_client.dart';
import '../core/safety.dart';
import '../l10n/l10n.dart';
import '../ui/components.dart';
import '../ui/theme.dart';
import 'states.dart';

/// 19.2 (finishes 15.8): automatic guardian alerts through the server. The protected person makes a one-time code
/// (24 h) with the name the guardian will see; the guardian types it in. On a CRITICAL threat every guardian gets a
/// push saying only WHO and WHEN ("FraudShield stopped a scam on Papa's phone at 14:05") - never the scam itself.
class GuardianAutoSection extends StatefulWidget {
  final ApiClient? api;
  const GuardianAutoSection({super.key, this.api});
  @override
  State<GuardianAutoSection> createState() => _GuardianAutoSectionState();
}

class _GuardianAutoSectionState extends State<GuardianAutoSection> {
  ApiClient get _api => widget.api ?? ApiClient.instance;
  final _myName = TextEditingController(), _code = TextEditingController();
  Map<String, dynamic>? _links, _invite;
  String? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() { _myName.dispose(); _code.dispose(); super.dispose(); }

  Future<void> _load() async {
    try {
      final l = await _api.guardians();
      if (mounted) setState(() => _links = l);
    } catch (e) {
      if (mounted) setState(() => _error = friendlyError(e, context.l10n));
    }
  }

  Future<void> _run(Future<void> Function() body) async {
    setState(() { _busy = true; _error = null; });
    try {
      await body();
      await _load();
    } on ApiException catch (e) {
      if (!mounted) return;
      final l = context.l10n;
      setState(() => _error = e.status == 404 ? l.gaCodeNotFound : e.status == 409 ? l.gaLimit : e.status == 400 ? l.gaBadInput : friendlyError(e, l));
    } catch (e) {
      if (mounted) setState(() => _error = friendlyError(e, context.l10n));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  List<Map<String, dynamic>> _list(String k) =>
      ((_links?[k] as List?) ?? const []).map((e) => Map<String, dynamic>.from(e as Map)).toList();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context);
    final mine = _list('myGuardians'), protect = _list('iProtect');
    final code = _invite?['code'] as String?;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SectionTitle(l.gaTitle, subtitle: l.gaIntro),
      if (_error != null)
        NoticeCard(key: const Key('ga-error'), icon: Icons.error_outline_rounded, tone: Tone.warn, title: l.gaTitle, body: _error!),

      // ---- 1. family members get MY alerts
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(l.gaGetMyAlerts, style: t.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(l.gaGetMyAlertsBody, style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant)),
            const SizedBox(height: 12),
            if (code == null) ...[
              TextField(key: const Key('ga-name'), controller: _myName,
                  decoration: InputDecoration(labelText: l.gaMyName, hintText: l.gaMyNameHint, prefixIcon: const Icon(Icons.badge_outlined))),
              const SizedBox(height: 12),
              FilledButton.icon(key: const Key('ga-invite'),
                  onPressed: _busy || mine.length >= 3 ? null : () => _run(() async {
                        final inv = await _api.guardianInvite(_myName.text.trim());
                        if (mounted) setState(() => _invite = inv);
                      }),
                  icon: const Icon(Icons.key_rounded), label: Text(mine.length >= 3 ? l.gaLimit : l.gaMakeCode)),
            ] else ...[
              Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(color: Tone.info.bg(context), borderRadius: BorderRadius.circular(16)),
                child: Column(children: [
                  Text(l.gaCodeIs, style: t.textTheme.bodyMedium),
                  SelectableText('${code.substring(0, 4)} ${code.substring(4)}', key: const Key('ga-code'),
                      style: t.textTheme.headlineMedium?.copyWith(letterSpacing: 4, color: Tone.info.fg(context))),
                  Text(l.gaCodeValid, style: t.textTheme.bodySmall),
                ]),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(key: const Key('ga-share'),
                  onPressed: () => SafetyNative.shareText(l.gaShareText(code), subject: 'FraudShield'),
                  icon: const Icon(Icons.share_rounded), label: Text(l.gaShare)),
            ],
            for (final g in mine)
              ListTile(
                key: Key('ga-mine-${g['id']}'), contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.shield_rounded),
                title: Text(g['name'] as String? ?? ''),
                trailing: IconButton(key: Key('ga-remove-${g['id']}'), tooltip: l.gaRemove, icon: const Icon(Icons.link_off_rounded),
                    onPressed: _busy ? null : () => _run(() => _api.guardianRemove((g['id'] as num).toInt()))),
              ),
          ]),
        ),
      ),

      // ---- 2. I get THEIR alerts
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(l.gaProtectSomeone, style: t.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(l.gaProtectSomeoneBody, style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant)),
            const SizedBox(height: 12),
            TextField(key: const Key('ga-accept-code'), controller: _code, textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(labelText: l.gaEnterCode, prefixIcon: const Icon(Icons.pin_rounded))),
            const SizedBox(height: 12),
            FilledButton.tonalIcon(key: const Key('ga-accept'),
                onPressed: _busy ? null : () => _run(() async { await _api.guardianAccept(_code.text); _code.clear(); }),
                icon: const Icon(Icons.how_to_reg_rounded), label: Text(l.gaAccept)),
            for (final p in protect)
              ListTile(
                key: Key('ga-protect-${p['id']}'), contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.family_restroom_rounded),
                title: Text(l.gaYouProtect(p['name'] as String? ?? '')),
                trailing: IconButton(key: Key('ga-remove-${p['id']}'), tooltip: l.gaRemove, icon: const Icon(Icons.link_off_rounded),
                    onPressed: _busy ? null : () => _run(() => _api.guardianRemove((p['id'] as num).toInt()))),
              ),
          ]),
        ),
      ),
    ]);
  }
}
