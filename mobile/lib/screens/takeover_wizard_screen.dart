import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/api_client.dart';
import '../core/native_bridge.dart';
import '../l10n/l10n.dart';
import '../ui/components.dart';
import '../ui/screen_kit.dart';
import '../ui/theme.dart';

/// WhatsApp: "Secure WhatsApp now" - live status from FraudShield's own detection + an interactive checklist
/// (WhatsApp gives no app a way to log out its devices, so the user does each step inside WhatsApp; we open it).
/// Telegram: the step guide (full control comes from the Telegram guard).
class TakeoverWizardScreen extends StatelessWidget {
  final String app; // 'whatsapp' | 'telegram'
  final ApiClient? api; // injectable for tests
  const TakeoverWizardScreen({super.key, required this.app, this.api});

  bool get _wa => app == 'whatsapp';

  @override
  Widget build(BuildContext context) {
    if (_wa) return SecureWhatsAppScreen(api: api);
    final l = context.l10n;
    const pkg = 'org.telegram.messenger';
    const name = 'Telegram';
    final steps = [l.tgStep1, l.tgStep2, l.tgStep3, l.tgStep4, l.tgStep5, l.tgStep6];
    const f = Feature.web;
    return Scaffold(
      appBar: AppBar(title: Text(l.wizTitle(name))),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 24), children: [
        IntroBanner(icon: Icons.send_rounded, feature: f, text: l.wizWarning),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(children: [
              for (var i = 0; i < steps.length; i++)
                StepRow(n: i + 1, feature: f, title: steps[i], last: i == steps.length - 1),
            ]),
          ),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          icon: const Icon(Icons.open_in_new_rounded),
          label: Text(l.wizOpenNow(name)),
          onPressed: () async {
            final ok = await NativeBridge.openApp(pkg);
            if (!ok && context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.wizNotInstalled), duration: const Duration(seconds: 6)));
            }
          },
        ),
      ]),
    );
  }
}

/// One checklist step. Ids are stored on the phone (SharedPreferences `wa_check_<id>`).
class _WaStep {
  final String id;
  final IconData icon;
  final bool optional;
  final String Function(AppLocalizations) title, body;
  const _WaStep(this.id, this.icon, this.title, this.body, {this.optional = false});
}

final _waSteps = <_WaStep>[
  _WaStep('linked', Icons.devices_other_rounded, (l) => l.secWaLinkedTitle, (l) => l.secWaLinkedBody),
  _WaStep('pin', Icons.pin_rounded, (l) => l.secWaPinTitle, (l) => l.secWaPinBody),
  _WaStep('email', Icons.alternate_email_rounded, (l) => l.secWaEmailTitle, (l) => l.secWaEmailBody),
  _WaStep('notifs', Icons.notifications_active_rounded, (l) => l.secWaNotifTitle, (l) => l.secWaNotifBody),
  _WaStep('passkey', Icons.fingerprint_rounded, (l) => l.secWaPasskeyTitle, (l) => l.secWaPasskeyBody, optional: true),
  _WaStep('rereg', Icons.restart_alt_rounded, (l) => l.secWaReregTitle, (l) => l.secWaReregBody),
];

class SecureWhatsAppScreen extends StatefulWidget {
  final ApiClient? api;
  const SecureWhatsAppScreen({super.key, this.api});
  @override
  State<SecureWhatsAppScreen> createState() => _SecureWhatsAppScreenState();
}

class _SecureWhatsAppScreenState extends State<SecureWhatsAppScreen> {
  ApiClient get _api => widget.api ?? ApiClient.instance;
  Map<String, dynamic>? _threat; // newest OPEN WhatsApp takeover threat
  bool _checked = false, _failed = false;
  final _done = <String>{};

  @override
  void initState() {
    super.initState();
    _loadChecklist();
    _loadThreat();
  }

  Future<void> _loadChecklist() async {
    final p = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() { for (final s in _waSteps) { if (p.getBool('wa_check_${s.id}') == true) _done.add(s.id); } });
  }

  Future<void> _setDone(String id, bool v) async {
    setState(() => v ? _done.add(id) : _done.remove(id));
    final p = await SharedPreferences.getInstance();
    await p.setBool('wa_check_$id', v);
  }

  Future<void> _loadThreat() async {
    try {
      final all = await _api.threats();
      final open = all.whereType<Map>().map((m) => m.cast<String, dynamic>())
          .where((t) => t['type'] == 'WHATSAPP_TAKEOVER' && t['status'] == 'OPEN').toList()
        ..sort((a, b) => '${b['createdAt']}'.compareTo('${a['createdAt']}'));
      if (mounted) setState(() { _threat = open.isEmpty ? null : open.first; _checked = true; _failed = false; });
    } catch (_) {
      if (mounted) setState(() { _checked = true; _failed = true; });
    }
  }

  Future<void> _resolve() async {
    final id = _threat?['id'];
    if (id is! int) return;
    try {
      await _api.resolve(id);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.secWaUnknown)));
      return;
    }
    _loadThreat();
  }

  /// Opens WhatsApp (or WhatsApp Business when only that one is installed).
  Future<void> _openWhatsApp() async {
    // WhatsApp, or WhatsApp Business when only that one is on the phone
    final business = !await NativeBridge.isInstalled('com.whatsapp') && await NativeBridge.isInstalled('com.whatsapp.w4b');
    final ok = await NativeBridge.openApp(business ? 'com.whatsapp.w4b' : 'com.whatsapp');
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.secNotInstalled), duration: const Duration(seconds: 6)));
    }
  }

  DateTime? get _threatTime => DateTime.tryParse('${_threat?['createdAt'] ?? ''}')?.toLocal();
  bool get _fresh => _threat != null && (_threatTime == null || DateTime.now().difference(_threatTime!).inHours < 24);

  String _clock(DateTime? t) {
    if (t == null) return '';
    final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
    return '${t.day}/${t.month} $h:${t.minute.toString().padLeft(2, '0')} ${t.hour < 12 ? 'AM' : 'PM'}';
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    // when an attack is fresh, "log out devices" and "take the account back" come first
    final steps = [..._waSteps];
    if (_fresh) {
      steps.sort((a, b) => (_urgent(b) ? 1 : 0) - (_urgent(a) ? 1 : 0));
    }
    final total = _waSteps.length;
    final done = _waSteps.where((s) => _done.contains(s.id)).length;
    return Scaffold(
      appBar: AppBar(title: Text(l.wizTitle('WhatsApp'))),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 32), children: [
        _status(context),
        const SizedBox(height: 14),
        Card(
          key: const Key('wa-progress'),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const FeatureIcon(Icons.checklist_rounded, Feature.account, size: 40),
                const SizedBox(width: 12),
                // pill under the title: large text / Hindi never runs out of room
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(l.secChecklist, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Pill(l.secProgress(done, total), tone: done == total ? Tone.safe : Tone.info),
                ])),
              ]),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(value: done / total, minHeight: 10),
              ),
            ]),
          ),
        ),
        for (var i = 0; i < steps.length; i++) _stepCard(context, i + 1, steps[i]),
      ]),
    );
  }

  bool _urgent(_WaStep s) => s.id == 'linked' || s.id == 'rereg';

  Widget _status(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context).textTheme;
    if (!_checked) return const LinearProgressIndicator();
    final danger = _threat != null;
    final what = '${_threat?['detail'] ?? ''}'.toLowerCase().contains('code') ? l.secWaWhatCode : l.secWaWhatDevice;
    return Container(
      key: Key(danger ? 'wa-status-alert' : (_failed ? 'wa-status-unknown' : 'wa-status-clear')),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: danger ? AppColors.dangerGradient : (_failed ? Feature.history.gradient : Feature.account.gradient),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(danger ? Icons.gpp_bad_rounded : (_failed ? Icons.cloud_off_rounded : Icons.verified_user_rounded), color: Colors.white, size: 32),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(danger ? l.secWaAlertTitle : (_failed ? l.secChecklist : l.secWaClearTitle),
                style: t.titleMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(danger ? l.secWaAlertBody(what, _clock(_threatTime)) : (_failed ? l.secWaUnknown : l.secWaClearBody),
                style: t.bodyMedium?.copyWith(color: Colors.white)),
          ])),
        ]),
        if (danger) ...[
          const SizedBox(height: 12),
          Wrap(spacing: 10, runSpacing: 10, children: [
            FilledButton.icon(
              key: const Key('wa-open-now'),
              style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: AppColors.danger),
              onPressed: _openWhatsApp,
              icon: const Icon(Icons.open_in_new_rounded),
              label: Text(l.secOpenWa),
            ),
            OutlinedButton.icon(
              key: const Key('wa-resolve'),
              style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: Colors.white, width: 1.4)),
              onPressed: _resolve,
              icon: const Icon(Icons.task_alt_rounded),
              label: Text(l.resolve),
            ),
          ]),
        ],
      ]),
    );
  }

  Widget _stepCard(BuildContext context, int n, _WaStep s) {
    final l = context.l10n;
    final th = Theme.of(context);
    final isDone = _done.contains(s.id);
    final urgent = _fresh && _urgent(s) && !isDone;
    return Card(
      key: Key('wa-step-${s.id}'),
      margin: const EdgeInsets.only(top: 12),
      shape: urgent
          ? RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: Tone.danger.fg(context), width: 2))
          : null,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 12, 6),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: 36, height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: isDone ? null : (urgent ? AppColors.dangerGradient : Feature.account.gradient),
                color: isDone ? Tone.safe.bg(context) : null,
                shape: BoxShape.circle,
              ),
              child: isDone
                  ? Icon(Icons.check_rounded, color: Tone.safe.fg(context))
                  : Text('$n', style: th.textTheme.titleSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w700)),
            ),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(s.title(l), style: th.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700,
                  decoration: isDone ? TextDecoration.lineThrough : null)),
              if (urgent || s.optional) ...[
                const SizedBox(height: 4),
                Pill(urgent ? l.secDoNow : l.secOptional, tone: urgent ? Tone.danger : Tone.neutral,
                    icon: urgent ? Icons.priority_high_rounded : null),
              ],
              const SizedBox(height: 6),
              Text(s.body(l), style: th.textTheme.bodyMedium?.copyWith(color: th.colorScheme.onSurfaceVariant)),
            ])),
          ]),
          const SizedBox(height: 6),
          Wrap(spacing: 8, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
            OutlinedButton.icon(
              key: Key('wa-open-${s.id}'),
              onPressed: _openWhatsApp,
              icon: const Icon(Icons.open_in_new_rounded, size: 18),
              label: Text(l.secOpenWa),
            ),
            MergeSemantics(child: InkWell( // TalkBack reads "Done, checkbox, checked" as one control
              key: Key('wa-done-${s.id}'),
              borderRadius: BorderRadius.circular(12),
              onTap: () => _setDone(s.id, !isDone),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Checkbox(value: isDone, onChanged: (v) => _setDone(s.id, v ?? false)),
                  Text(l.secDone, style: th.textTheme.labelLarge),
                  const SizedBox(width: 8),
                ]),
              ),
            )),
          ]),
        ]),
      ),
    );
  }
}
