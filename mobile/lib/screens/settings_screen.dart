import 'package:flutter/material.dart';
import '../core/api_client.dart';
import '../core/native_bridge.dart';
import 'call_guard_settings_screen.dart';
import 'consent_screen.dart';
import 'states.dart';
import '../core/protection_engine.dart';
import '../core/settings_store.dart';
import '../l10n/l10n.dart';
import '../ui/components.dart';
import '../ui/theme.dart';

/// Link-protection settings (4.9): which apps are watched, and domains the user trusts.
class SettingsScreen extends StatefulWidget {
  final ProtectionEngine engine;
  final ApiClient? api; // injectable for tests; defaults to the engine's client
  const SettingsScreen({super.key, required this.engine, this.api});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  SettingsStore get store => widget.engine.settings;
  List<Map<String, dynamic>> _apps = [];
  Set<String> _disabled = {};
  List<String> _trusted = [];
  final _domain = TextEditingController();
  String? _error;
  bool _loading = true;
  String _language = 'system'; // 8.11
  ({String name, String phone})? _contact; // 7.4
  final _cName = TextEditingController();
  final _cPhone = TextEditingController();
  String? _contactError;
  bool _msgCheck = false; // 14.4
  // owner request 2026-12-05: suspicious links - open after a warning, trusted chats (LinkTrust.kt)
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
    _domain.dispose();
    _chatId.dispose();
    _cName.dispose();
    _cPhone.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    List<Map<String, dynamic>> apps = [];
    try {
      apps = (await NativeBridge.auditApps()).where((a) => a['isSystem'] != true).toList()
        ..sort((a, b) => (a['label'] as String).toLowerCase().compareTo((b['label'] as String).toLowerCase()));
    } catch (_) {}
    final d = await store.disabledPackages();
    final t = await store.trustedDomains();
    final lang = await store.language();
    final contact = await store.emergencyContact();
    bool msgCheck = false;
    try { msgCheck = await NativeBridge.msgTextCheckGet(); } catch (_) {}
    Map<String, dynamic> trust = const {};
    try { trust = await NativeBridge.trustSettings(); } catch (_) {}
    if (!mounted) return;
    setState(() { _apps = apps; _disabled = d; _trusted = t; _language = lang; _contact = contact; _msgCheck = msgCheck;
      _applyTrust(trust); _loading = false; });
  }

  void _applyTrust(Map<String, dynamic> t) {
    _openSuspicious = t['openSuspicious'] == true;
    _chats = ((t['chats'] as List?) ?? const []).map((e) => Map<String, String>.from((e as Map).map((k, v) => MapEntry('$k', '$v')))).toList();
    _recent = ((t['recent'] as List?) ?? const []).map((e) => Map<String, String>.from((e as Map).map((k, v) => MapEntry('$k', '$v')))).toList();
  }

  Future<void> _setChats(List<Map<String, String>> chats) async {
    try {
      final t = await NativeBridge.trustSetChats(chats);
      if (mounted) setState(() => _applyTrust(t));
    } catch (_) {}
  }

  Future<void> _addChat() async {
    final id = _chatId.text.trim();
    if (id.isEmpty) { setState(() => _chatError = context.l10n.trustChatEmpty); return; }
    _chatId.clear();
    setState(() => _chatError = null);
    if (_chats.any((c) => c['app'] == _chatApp && c['id'] == id)) {
      return;
    }
    await _setChats([..._chats, {'app': _chatApp, 'id': id}]);
  }

  String _appName(String app) {
    final l = context.l10n;
    return switch (app) {
      'whatsapp' => l.trustAppWhatsapp, 'telegram' => l.trustAppTelegram, 'signal' => l.trustAppSignal,
      'instagram' => l.trustAppInstagram, 'messenger' => l.trustAppMessenger, 'sms' => l.trustAppSms, _ => l.trustAppAny,
    };
  }

  Future<void> _add() async {
    final d = SettingsStore.normaliseDomain(_domain.text);
    if (d == null) {
      setState(() => _error = context.l10n.domainInvalid);
      return;
    }
    await store.addTrustedDomain(d);
    _domain.clear();
    setState(() => _error = null);
    await _load();
  }

  Future<void> _saveContact() async {
    final ok = await store.setEmergencyContact(_cName.text, _cPhone.text);
    if (!mounted) return;
    if (!ok) {
      setState(() => _contactError = context.l10n.contactInvalid);
      return;
    }
    _cName.clear();
    _cPhone.clear();
    setState(() => _contactError = null);
    await _load();
  }

  Future<void> _confirmDelete() async {
    final l = context.l10n;
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        icon: const Icon(Icons.delete_forever, color: Colors.red, size: 40),
        title: Text(l.deleteAccount),
        content: Text(l.deleteAccountBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.cancel)),
          FilledButton(
            key: const Key('delete-account-confirm'),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(c, true),
            child: Text(l.deleteAccountConfirm),
          ),
        ],
      ),
    );
    if (yes != true) return;
    try {
      await (widget.api ?? widget.engine.api).deleteAccount(); // fires onSessionExpired -> login screen
      await NativeBridge.clearBackgroundSession().catchError((_) {});
      if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(friendlyError(e, l))));
    }
  }

  /// 8.11: switches the whole app at once (MaterialApp listens to [appLocale]) and remembers it.
  Future<void> _setLanguage(String code) async {
    await store.setLanguage(code);
    appLocale.value = localeFromSetting(code);
    if (mounted) setState(() => _language = code);
  }

  Widget _group(BuildContext context, IconData icon, Feature f, String title, String? body, List<Widget> children) =>
      Card(
        margin: const EdgeInsets.only(top: 14),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              FeatureIcon(icon, f, size: 40),
              const SizedBox(width: 12),
              Expanded(child: Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700))),
            ]),
            if (body != null) Padding(padding: const EdgeInsets.only(top: 10), child: Text(body)),
            const SizedBox(height: 6),
            ...children,
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(context.l10n.linkSettings)),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 32), children: [
                // Call Shield (auto-cut, warning screen, read aloud) is also reachable from Settings - owners looked here
                FeatureTile(
                  tileKey: const Key('settings-call-shield'),
                  icon: Icons.phone_disabled_rounded, feature: Feature.call,
                  title: context.l10n.csTitle, status: context.l10n.csSettingsSub, tone: Tone.info,
                  trailingIcon: Icons.chevron_right_rounded,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CallGuardSettingsScreen())),
                ),
                _group(context, Icons.translate_rounded, Feature.message, context.l10n.language, null, [
                  RadioGroup<String>(
                    groupValue: _language,
                    onChanged: (v) => _setLanguage(v!),
                    child: Column(children: [
                      for (final (code, label) in [
                        ('system', context.l10n.languageSystem),
                        ('en', context.l10n.languageEnglish),
                        ('hi', context.l10n.languageHindi),
                      ])
                        RadioListTile<String>(key: Key('language-$code'), dense: true, contentPadding: EdgeInsets.zero, title: Text(label), value: code),
                    ]),
                  ),
                ]),
                // 7.4: optional emergency contact, kept on the phone only
                _group(context, Icons.family_restroom_rounded, Feature.account, context.l10n.contactSection, context.l10n.contactBody, [
                  if (_contact != null)
                    ListTile(
                      key: const Key('contact-saved'),
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.contact_phone_outlined),
                      title: Text(context.l10n.contactSaved(_contact!.name)),
                      subtitle: Text(_contact!.phone),
                      trailing: IconButton(
                        key: const Key('contact-remove'),
                        icon: const Icon(Icons.close),
                        tooltip: context.l10n.contactRemove,
                        onPressed: () async { await store.clearEmergencyContact(); await _load(); },
                      ),
                    )
                  else ...[
                    const SizedBox(height: 6),
                    TextField(key: const Key('contact-name'), controller: _cName,
                        decoration: InputDecoration(labelText: context.l10n.contactName, prefixIcon: const Icon(Icons.person_outline_rounded))),
                    const SizedBox(height: 10),
                    TextField(key: const Key('contact-phone'), controller: _cPhone, keyboardType: TextInputType.phone,
                        decoration: InputDecoration(labelText: context.l10n.contactPhone, errorText: _contactError, prefixIcon: const Icon(Icons.phone_outlined))),
                    Align(alignment: Alignment.centerRight,
                        child: TextButton(key: const Key('contact-save'), onPressed: _saveContact, child: Text(context.l10n.contactSave))),
                  ],
                ]),
                _group(context, Icons.verified_user_rounded, Feature.web, context.l10n.trustedSites, context.l10n.trustedSitesBody, [
                  const SizedBox(height: 8),
                  Row(children: [
                    Expanded(
                      child: TextField(
                        key: const Key('trusted-domain-field'),
                        controller: _domain,
                        keyboardType: TextInputType.url,
                        decoration: InputDecoration(labelText: context.l10n.domain, hintText: 'example.com', errorText: _error),
                        onSubmitted: (_) => _add(),
                      ),
                    ),
                    IconButton(key: const Key('trusted-domain-add'), icon: Icon(Icons.add_circle_rounded, color: Theme.of(context).colorScheme.primary, size: 32),
                        tooltip: context.l10n.trustDomain, onPressed: _add),
                  ]),
                  for (final d in _trusted)
                    ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.verified_user_outlined, color: Tone.safe.fg(context)),
                      title: Text(d),
                      trailing: IconButton(
                          icon: const Icon(Icons.close),
                          tooltip: context.l10n.removeDomain(d),
                          onPressed: () async {
                            await store.removeTrustedDomain(d);
                            await _load();
                          }),
                    ),
                ]),
                // owner request 2026-12-05: suspicious links - open after a warning / trusted chats
                _group(context, Icons.link_rounded, Feature.web, context.l10n.trustLinksTitle, context.l10n.trustLinksBody, [
                  SwitchListTile(
                    key: const Key('trust-open-suspicious'),
                    contentPadding: EdgeInsets.zero,
                    title: Text(context.l10n.trustOpenSwitch),
                    subtitle: Text(_openSuspicious ? context.l10n.trustOpenOn : context.l10n.trustOpenOff),
                    value: _openSuspicious,
                    onChanged: (on) async {
                      try {
                        final t = await NativeBridge.trustSetOpenSuspicious(on);
                        if (mounted) setState(() => _applyTrust(t));
                      } catch (_) {}
                    },
                  ),
                ]),
                _group(context, Icons.forum_rounded, Feature.message, context.l10n.trustChatsTitle, context.l10n.trustChatsBody, [
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    key: const Key('trust-chat-app'),
                    initialValue: _chatApp,
                    decoration: InputDecoration(labelText: context.l10n.trustChatApp),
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
                        decoration: InputDecoration(labelText: context.l10n.trustChatId,
                            hintText: _chatApp == 'whatsapp' ? '+91 98765 43210' : 'Deals India', errorText: _chatError),
                        onSubmitted: (_) => _addChat(),
                      ),
                    ),
                    IconButton(key: const Key('trust-chat-add'), icon: Icon(Icons.add_circle_rounded, color: Theme.of(context).colorScheme.primary, size: 32),
                        tooltip: context.l10n.trustChatAdd, onPressed: _addChat),
                  ]),
                  // tap a chat FraudShield saw in a notification - its name then matches exactly
                  if (_recent.any((r) => !_chats.any((c) => c['app'] == r['app'] && c['id'] == r['id']))) ...[
                    Padding(padding: const EdgeInsets.only(top: 8, bottom: 4), child: Text(context.l10n.trustRecentTitle,
                        style: Theme.of(context).textTheme.labelLarge)),
                    Wrap(spacing: 6, runSpacing: 4, children: [
                      for (final r in _recent.where((r) => !_chats.any((c) => c['app'] == r['app'] && c['id'] == r['id'])).take(15))
                        ActionChip(
                          key: Key('trust-recent-${r['app']}-${r['id']}'),
                          avatar: const Icon(Icons.add_rounded, size: 18),
                          label: Text('${r['id']} · ${_appName(r['app'] ?? 'any')}'),
                          onPressed: () => _setChats([..._chats, {'app': r['app'] ?? 'any', 'id': r['id'] ?? ''}]),
                        ),
                    ]),
                  ],
                  if (_chats.isNotEmpty)
                    Padding(padding: const EdgeInsets.only(top: 8), child: Text(context.l10n.trustListTitle(_chats.length),
                        style: Theme.of(context).textTheme.labelLarge)),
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
                          tooltip: context.l10n.trustChatRemove(c['id'] ?? ''),
                          onPressed: () => _setChats(_chats.where((x) => !(x['app'] == c['app'] && x['id'] == c['id'])).toList())),
                    ),
                ]),
                // 14.4: optional, off by default; the per-app list below applies to it too
                _group(context, Icons.mark_chat_read_rounded, Feature.message, context.l10n.msgTextCheckTitle, context.l10n.msgTextCheckBody, [
                  SwitchListTile(
                    key: const Key('msg-text-check'),
                    contentPadding: EdgeInsets.zero,
                    title: Text(context.l10n.msgTextCheckSwitch),
                    value: _msgCheck,
                    onChanged: (on) async {
                      try { await NativeBridge.msgTextCheckSet(on); } catch (_) {}
                      if (mounted) setState(() => _msgCheck = on);
                    },
                  ),
                ]),
                _group(context, Icons.apps_rounded, Feature.apps, context.l10n.appsToWatch, context.l10n.appsToWatchBody, [
                  if (_apps.isEmpty) Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: Text(context.l10n.noAppsFound)),
                  for (final a in _apps)
                    SwitchListTile(
                      key: Key('app-${a['packageName']}'),
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text(a['label'] as String),
                      subtitle: Text(a['packageName'] as String),
                      value: !_disabled.contains(a['packageName']),
                      onChanged: (on) async {
                        await store.setPackageMonitored(a['packageName'] as String, on);
                        await _load();
                      },
                    ),
                ]),
                // 9.4: privacy policy + in-app account deletion (Google Play requirement)
                _group(context, Icons.manage_accounts_rounded, Feature.history, context.l10n.accountSection, null, [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.privacy_tip_outlined),
                    title: Text(context.l10n.privacyPolicy),
                    trailing: const Icon(Icons.open_in_new_rounded),
                    onTap: () => NativeBridge.openUrl(kPrivacyUrl),
                  ),
                  ListTile(
                    key: const Key('terms-of-use'),
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.gavel_rounded),
                    title: Text(context.l10n.termsOfUse),
                    trailing: const Icon(Icons.open_in_new_rounded),
                    onTap: () => NativeBridge.openUrl(kTermsUrl),
                  ),
                  ListTile(
                    key: const Key('licences'),
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.description_outlined),
                    title: Text(context.l10n.openSourceLicences),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => showLicensePage(context: context, applicationName: 'FraudShield'),
                  ),
                  ListTile(
                    key: const Key('delete-account'),
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.delete_forever_rounded, color: Tone.danger.fg(context)),
                    title: Text(context.l10n.deleteAccount, style: TextStyle(color: Tone.danger.fg(context))), // 8.12: 4.5:1 contrast
                    onTap: _confirmDelete,
                  ),
                ]),
              ]),
      );
}
