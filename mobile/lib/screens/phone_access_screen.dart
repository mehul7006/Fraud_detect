import 'package:flutter/material.dart';

import '../core/native_bridge.dart';
import '../l10n/l10n.dart';
import '../ui/components.dart';
import '../ui/theme.dart';

/// "Who can access my phone": every app that can read SMS / OTPs, read notifications, see or control the screen,
/// draw fake screens, remote-control the phone, act as device admin or flood ads - and the strongest stop Android
/// allows: cut its internet NOW (a stolen OTP cannot leave the phone), the exact page to remove the access, uninstall.
class PhoneAccessScreen extends StatefulWidget {
  final Future<List<Map<String, dynamic>>> Function()? loader; // injectable for tests
  const PhoneAccessScreen({super.key, this.loader});
  @override
  State<PhoneAccessScreen> createState() => _PhoneAccessScreenState();
}

class _PhoneAccessScreenState extends State<PhoneAccessScreen> with WidgetsBindingObserver {
  List<Map<String, dynamic>>? _apps;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) { if (s == AppLifecycleState.resumed) _load(); } // back from Settings

  Future<void> _load() async {
    try {
      final a = await (widget.loader ?? NativeBridge.accessScan)();
      a.sort((x, y) => (x['risk'] == 'HIGH' ? 0 : 1).compareTo(y['risk'] == 'HIGH' ? 0 : 1));
      if (mounted) setState(() { _apps = a; _failed = false; });
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _setInternet(Map<String, dynamic> a, bool block) async {
    await NativeBridge.appFirewallSet(a['packageName'] as String, block);
    await _load();
  }

  static String kindLabel(AppLocalizations l, String k) => switch (k) {
        'SCREEN_CONTROL' => l.accKindScreen, 'REMOTE_ACCESS' => l.accKindRemote, 'SMS_READ' => l.accKindSms,
        'NOTIF_READ' => l.accKindNotif, 'OVERLAY' => l.accKindOverlay, 'DEVICE_ADMIN' => l.accKindAdmin,
        'AD_SPAM' => l.accKindAds, _ => k,
      };

  static IconData kindIcon(String k) => switch (k) {
        'SCREEN_CONTROL' => Icons.touch_app_rounded, 'REMOTE_ACCESS' => Icons.connected_tv_rounded,
        'SMS_READ' => Icons.sms_rounded, 'NOTIF_READ' => Icons.mark_chat_unread_rounded, 'OVERLAY' => Icons.layers_rounded,
        'DEVICE_ADMIN' => Icons.admin_panel_settings_rounded, 'AD_SPAM' => Icons.campaign_rounded, _ => Icons.help_outline_rounded,
      };

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final apps = _apps;
    final high = apps?.where((a) => a['risk'] == 'HIGH').toList() ?? const [];
    final medium = apps?.where((a) => a['risk'] != 'HIGH').toList() ?? const [];
    return Scaffold(
      appBar: AppBar(),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(padding: const EdgeInsets.fromLTRB(16, 0, 16, 32), children: [
          ScreenBanner(icon: Icons.admin_panel_settings_rounded, feature: Feature.device, title: l.accTitle, subtitle: l.accIntro),
          if (_failed)
            NoticeCard(icon: Icons.error_outline_rounded, tone: Tone.info, title: l.accTitle, body: l.accFailed)
          else if (apps == null)
            const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()))
          else if (apps.isEmpty)
            Card(key: const Key('acc-none'), color: Tone.safe.bg(context),
                child: ListTile(leading: Icon(Icons.verified_user_rounded, color: Tone.safe.fg(context)), title: Text(l.accNone)))
          else ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 12, 4, 4),
              child: Text(l.accSummary(high.length, apps.length), key: const Key('acc-summary'),
                  style: Theme.of(context).textTheme.titleMedium),
            ),
            if (high.isNotEmpty) SectionTitle(l.accHigh),
            for (final a in high) _AppCard(app: a, onInternet: _setInternet),
            if (medium.isNotEmpty) SectionTitle(l.accMedium),
            for (final a in medium) _AppCard(app: a, onInternet: _setInternet),
          ],
          const SizedBox(height: 12),
          Text(l.accLimit, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
        ]),
      ),
    );
  }
}

class _AppCard extends StatelessWidget {
  final Map<String, dynamic> app;
  final Future<void> Function(Map<String, dynamic>, bool) onInternet;
  const _AppCard({required this.app, required this.onInternet});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context);
    final pkg = app['packageName'] as String;
    final kinds = ((app['kinds'] as List?) ?? const []).cast<String>();
    final high = app['risk'] == 'HIGH';
    final blocked = app['internetBlocked'] == true;
    final fromPlay = app['installer'] == 'com.android.vending';
    return Card(
      key: Key('acc-$pkg'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(high ? Icons.gpp_maybe_rounded : Icons.info_outline_rounded, color: (high ? Tone.danger : Tone.warn).fg(context)),
            const SizedBox(width: 10),
            Expanded(child: Text(app['label'] as String? ?? pkg, style: t.textTheme.titleMedium)),
          ]),
          if (!fromPlay) Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(l.accNotFromPlay, style: t.textTheme.bodySmall?.copyWith(color: Tone.danger.fg(context))),
          ),
          const SizedBox(height: 10),
          Wrap(spacing: 6, runSpacing: 6, children: [
            if (blocked) Pill(app['autoBlocked'] == true ? l.accAutoBlocked : l.accNetBlocked, tone: Tone.safe, icon: Icons.wifi_off_rounded),
            for (final k in kinds)
              Pill(_PhoneAccessScreenState.kindLabel(l, k), tone: high ? Tone.danger : Tone.warn, icon: _PhoneAccessScreenState.kindIcon(k)),
          ]),
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: [
            blocked
                ? OutlinedButton.icon(key: Key('acc-unblock-$pkg'), onPressed: () => onInternet(app, false),
                    icon: const Icon(Icons.wifi_rounded), label: Text(l.accAllowInternet))
                : FilledButton.icon(key: Key('acc-block-$pkg'), onPressed: () => onInternet(app, true),
                    icon: const Icon(Icons.wifi_off_rounded), label: Text(l.accBlockInternet)),
            for (final k in kinds.where((k) => k != 'REMOTE_ACCESS' && k != 'AD_SPAM'))
              OutlinedButton(key: Key('acc-fix-$pkg-$k'), onPressed: () => NativeBridge.accessOpenFix(pkg, k),
                  child: Text(l.accRemove(_PhoneAccessScreenState.kindLabel(l, k)))),
            OutlinedButton.icon(key: Key('acc-uninstall-$pkg'), onPressed: () => NativeBridge.uninstallApp(pkg),
                icon: const Icon(Icons.delete_outline_rounded), label: Text(l.uninstall)),
          ]),
        ]),
      ),
    );
  }
}
