import 'package:flutter/material.dart';

import '../core/native_bridge.dart';
import '../l10n/l10n.dart';
import '../ui/components.dart';
import '../ui/theme.dart';
import 'permissions_screen.dart';

/// Owner request 2026-12-05: suspicious links ("open after a warning") and trusted chats must be easy to find and to
/// understand. One panel ([LinkTrustPanel]) is shown in Settings AND on its own page ([LinkTrustScreen], opened from the
/// home screen's "Link protection" tile and from search), so both always show the same thing. Storage: LinkTrust.kt.
class LinkTrustScreen extends StatefulWidget {
  const LinkTrustScreen({super.key});
  @override
  State<LinkTrustScreen> createState() => _LinkTrustScreenState();
}

class _LinkTrustScreenState extends State<LinkTrustScreen> {
  bool? _access;

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    bool a = true;
    try { a = await NativeBridge.hasNotificationAccess(); } catch (_) {}
    if (mounted) setState(() => _access = a);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l.linkProtection)),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 32), children: [
        if (_access == false)
          NoticeCard(cardKey: const Key('lt-no-access'), icon: Icons.notifications_off_rounded, tone: Tone.danger,
              title: l.ltNoAccessTitle, body: l.ltNoAccessBody, action: l.ltNoAccessAction,
              onAction: () async {
                await Navigator.push(context, MaterialPageRoute(builder: (_) => const PermissionsScreen()));
                _check();
              }),
        Card(
          key: const Key('lt-guide'),
          margin: const EdgeInsets.only(top: 14),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const FeatureIcon(Icons.lightbulb_rounded, Feature.web, size: 40),
                const SizedBox(width: 12),
                Expanded(child: Text(l.ltGuideTitle, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700))),
              ]),
              const SizedBox(height: 10),
              for (final (i, s) in [l.ltGuide1, l.ltGuide2, l.ltGuide3, l.ltGuide4].indexed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    CircleAvatar(radius: 12, child: Text('${i + 1}', style: const TextStyle(fontSize: 12))),
                    const SizedBox(width: 10),
                    Expanded(child: Text(s)),
                  ]),
                ),
            ]),
          ),
        ),
        const LinkTrustPanel(),
      ]),
    );
  }
}

/// "Suspicious links" switch + "Trusted chats" (add by number / name, tap a recently seen chat, ✕ to check it again).
class LinkTrustPanel extends StatefulWidget {
  const LinkTrustPanel({super.key});
  @override
  State<LinkTrustPanel> createState() => _LinkTrustPanelState();
}

class _LinkTrustPanelState extends State<LinkTrustPanel> {
  bool _openSuspicious = false;
  List<Map<String, String>> _chats = [];
  List<Map<String, String>> _recent = []; // chat names seen in recent notifications (on the phone only)
  String _chatApp = 'whatsapp';
  final _chatId = TextEditingController();
  String? _chatError;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _chatId.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final t = await NativeBridge.trustSettings();
      if (mounted) setState(() => _apply(t));
    } catch (_) {}
  }

  static List<Map<String, String>> _rows(Object? v) =>
      ((v as List?) ?? const []).map((e) => Map<String, String>.from((e as Map).map((k, v) => MapEntry('$k', '$v')))).toList();

  void _apply(Map<String, dynamic> t) {
    _openSuspicious = t['openSuspicious'] == true;
    _chats = _rows(t['chats']);
    _recent = _rows(t['recent']);
  }

  Future<void> _setChats(List<Map<String, String>> chats) async {
    try {
      final t = await NativeBridge.trustSetChats(chats);
      if (mounted) setState(() => _apply(t));
    } catch (_) {}
  }

  Future<void> _addChat() async {
    final id = _chatId.text.trim();
    if (id.isEmpty) { setState(() => _chatError = context.l10n.trustChatEmpty); return; }
    _chatId.clear();
    setState(() => _chatError = null);
    if (_chats.any((c) => c['app'] == _chatApp && c['id'] == id)) return;
    await _setChats([..._chats, {'app': _chatApp, 'id': id}]);
  }

  String _appName(String app) {
    final l = context.l10n;
    return switch (app) {
      'whatsapp' => l.trustAppWhatsapp, 'telegram' => l.trustAppTelegram, 'signal' => l.trustAppSignal,
      'instagram' => l.trustAppInstagram, 'messenger' => l.trustAppMessenger, 'sms' => l.trustAppSms, _ => l.trustAppAny,
    };
  }

  Widget _group(IconData icon, Feature f, String title, String body, List<Widget> children) => Card(
        margin: const EdgeInsets.only(top: 14),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              FeatureIcon(icon, f, size: 40),
              const SizedBox(width: 12),
              Expanded(child: Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700))),
            ]),
            Padding(padding: const EdgeInsets.only(top: 10), child: Text(body)),
            const SizedBox(height: 6),
            ...children,
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final offered = _recent.where((r) => !_chats.any((c) => c['app'] == r['app'] && c['id'] == r['id'])).take(15).toList();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _group(Icons.link_rounded, Feature.web, l.trustLinksTitle, l.trustLinksBody, [
        SwitchListTile(
          key: const Key('trust-open-suspicious'),
          contentPadding: EdgeInsets.zero,
          title: Text(l.trustOpenSwitch),
          subtitle: Text(_openSuspicious ? l.trustOpenOn : l.trustOpenOff),
          value: _openSuspicious,
          onChanged: (on) async {
            try {
              final t = await NativeBridge.trustSetOpenSuspicious(on);
              if (mounted) setState(() => _apply(t));
            } catch (_) {}
          },
        ),
      ]),
      _group(Icons.forum_rounded, Feature.message, l.trustChatsTitle, l.trustChatsBody, [
        // tap a chat FraudShield saw in a notification - its name then matches exactly (easiest way, so it comes first)
        if (offered.isNotEmpty) ...[
          Padding(padding: const EdgeInsets.only(top: 8, bottom: 4), child: Text(l.trustRecentTitle, style: Theme.of(context).textTheme.labelLarge)),
          Wrap(spacing: 6, runSpacing: 4, children: [
            for (final r in offered)
              ActionChip(
                key: Key('trust-recent-${r['app']}-${r['id']}'),
                avatar: const Icon(Icons.add_rounded, size: 18),
                label: Text('${r['id']} · ${_appName(r['app'] ?? 'any')}'),
                onPressed: () => _setChats([..._chats, {'app': r['app'] ?? 'any', 'id': r['id'] ?? ''}]),
              ),
          ]),
        ],
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          key: const Key('trust-chat-app'),
          initialValue: _chatApp,
          decoration: InputDecoration(labelText: l.trustChatApp),
          items: [for (final a in const ['whatsapp', 'telegram', 'signal', 'instagram', 'messenger', 'sms', 'any'])
            DropdownMenuItem(value: a, child: Text(_appName(a)))],
          onChanged: (v) => setState(() => _chatApp = v ?? 'whatsapp'),
        ),
        Row(children: [
          Expanded(
            child: TextField(
              key: const Key('trust-chat-id'),
              controller: _chatId,
              keyboardType: _chatApp == 'whatsapp' ? TextInputType.phone : TextInputType.text,
              decoration: InputDecoration(labelText: l.trustChatId,
                  hintText: _chatApp == 'whatsapp' ? '+91 98765 43210' : 'Deals India', errorText: _chatError),
              onSubmitted: (_) => _addChat(),
            ),
          ),
          IconButton(key: const Key('trust-chat-add'), icon: Icon(Icons.add_circle_rounded, color: Theme.of(context).colorScheme.primary, size: 32),
              tooltip: l.trustChatAdd, onPressed: _addChat),
        ]),
        if (_chats.isNotEmpty)
          Padding(padding: const EdgeInsets.only(top: 8), child: Text(l.trustListTitle(_chats.length), style: Theme.of(context).textTheme.labelLarge)),
        for (final c in _chats)
          ListTile(
            key: Key('trust-chat-${c['app']}-${c['id']}'),
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.verified_rounded, color: Tone.safe.fg(context)),
            title: Text(c['id'] ?? ''),
            subtitle: Text(_appName(c['app'] ?? 'any')),
            trailing: IconButton(
                icon: const Icon(Icons.close),
                tooltip: l.trustChatRemove(c['id'] ?? ''),
                onPressed: () => _setChats(_chats.where((x) => !(x['app'] == c['app'] && x['id'] == c['id'])).toList())),
          ),
      ]),
    ]);
  }
}

/// Home screen: "Trusted chats & suspicious links" - how many chats are trusted and what happens to suspicious links;
/// one tap opens [LinkTrustScreen].
class LinkTrustTile extends StatefulWidget {
  const LinkTrustTile({super.key});
  @override
  State<LinkTrustTile> createState() => _LinkTrustTileState();
}

class _LinkTrustTileState extends State<LinkTrustTile> with WidgetsBindingObserver {
  Map<String, dynamic>? _t;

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

  /// Device test 2026-12-05: the tile kept an old state after a change made while the app was in the background.
  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.resumed) _load();
  }

  Future<void> _load() async {
    try {
      final t = await NativeBridge.trustSettings();
      if (mounted) setState(() => _t = t);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final n = ((_t?['chats'] as List?) ?? const []).length;
    final open = _t?['openSuspicious'] == true;
    return FeatureTile(
      tileKey: const Key('link-trust-tile'),
      icon: Icons.forum_rounded, feature: Feature.message,
      title: l.ltTileTitle,
      status: _t == null ? null : (open ? l.ltTileOpen(n) : l.ltTileBlocked(n)),
      tone: Tone.info,
      trailingIcon: Icons.chevron_right_rounded,
      onTap: () async {
        await Navigator.push(context, MaterialPageRoute(builder: (_) => const LinkTrustScreen()));
        _load();
      },
    );
  }
}
