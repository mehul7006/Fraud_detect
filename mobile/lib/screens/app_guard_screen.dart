import 'dart:io';

import 'package:flutter/material.dart';

import '../core/leftovers.dart';
import '../core/native_bridge.dart';
import '../ui/components.dart';
import '../ui/theme.dart';

/// Owner request 2026-12-01: one place that shows what the app-file guard did and lets anyone set it up -
///  - which apps may install other apps ("Install unknown apps") with a one-tap "Turn off",
///  - apps cut off from the internet (installed from outside an app store, found dangerous, or blocked by the owner),
///    why, since when, installed by what - Uninstall / Allow internet,
///  - app files (APK) taken out of WhatsApp / Telegram / Download - Delete now / Restore,
///  - other suspicious files the file check found,
///  - the switches of every part.
class AppGuardScreen extends StatefulWidget {
  /// Injectable for tests; default: the phone (ApkGuard.overview).
  final Future<Map<String, dynamic>> Function()? loader;
  final Future<List<String>> Function()? flaggedLoader;
  final Future<void> Function(String key, bool on)? setter;
  const AppGuardScreen({super.key, this.loader, this.flaggedLoader, this.setter});
  @override
  State<AppGuardScreen> createState() => _AppGuardScreenState();
}

class _AppGuardScreenState extends State<AppGuardScreen> with WidgetsBindingObserver {
  Map<String, dynamic>? _d;
  List<String> _flagged = const [];
  bool _checking = false;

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

  /// Back from Settings / the uninstall dialog: show the new state.
  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.resumed) _load();
  }

  Future<void> _load() async {
    Map<String, dynamic> d;
    try { d = await (widget.loader ?? NativeBridge.apkGuardOverview)(); } catch (_) { d = {}; }
    List<String> flagged = const [];
    try {
      final all = await (widget.flaggedLoader ?? FlaggedFiles.all)();
      flagged = widget.flaggedLoader != null ? all : all.where((p) => File(p).existsSync()).toList();
    } catch (_) {}
    if (mounted) setState(() { _d = d; _flagged = flagged; });
  }

  bool get _hi => Localizations.localeOf(context).languageCode == 'hi';
  String t(String en, String hi) => _hi ? hi : en;

  List<Map<String, dynamic>> _list(String k) => ((_d?[k] as List?) ?? const []).cast<Map<String, dynamic>>();

  String _when(Object? ms) {
    final v = (ms as num?)?.toInt() ?? 0;
    if (v <= 0) return '';
    final d = DateTime.fromMillisecondsSinceEpoch(v);
    const en = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    const hi = ['जन', 'फ़र', 'मार्च', 'अप्रै', 'मई', 'जून', 'जुला', 'अग', 'सित', 'अक्टू', 'नव', 'दिस'];
    String two(int n) => n.toString().padLeft(2, '0');
    return '${d.day} ${(_hi ? hi : en)[d.month - 1]}, ${two(d.hour)}:${two(d.minute)}';
  }

  /// Who installed it, in words.
  String _installer(String p) => switch (p) {
        '' || 'com.android.shell' => t('a computer (USB) or unknown', 'कंप्यूटर (USB) या अज्ञात'),
        'com.google.android.packageinstaller' || 'com.android.packageinstaller' || 'com.miui.packageinstaller' =>
          t('an app file (APK) someone opened', 'किसी ऐप फ़ाइल (APK) से'),
        'com.android.vending' => 'Google Play',
        'com.whatsapp' => 'WhatsApp',
        'org.telegram.messenger' => 'Telegram',
        'com.android.chrome' => 'Chrome',
        _ => p,
      };

  String _reason(String r) => switch (r) {
        'SIDELOADED' => t('Installed from outside an app store', 'ऐप स्टोर के बाहर से इंस्टॉल हुआ'),
        'DANGEROUS' => t('FraudShield found it dangerous', 'FraudShield ने इसे ख़तरनाक पाया'),
        _ => t('You blocked its internet', 'आपने इसका इंटरनेट बंद किया'),
      };

  Future<bool> _confirm(String title, String body, String yes, {bool danger = false}) async =>
      await showDialog<bool>(context: context, builder: (c) => AlertDialog(
            title: Text(title), content: Text(body),
            actions: [
              TextButton(onPressed: () => Navigator.pop(c, false), child: Text(t('Cancel', 'रद्द करें'))),
              FilledButton(
                  style: danger ? FilledButton.styleFrom(backgroundColor: Tone.danger.fg(c)) : null,
                  onPressed: () => Navigator.pop(c, true), child: Text(yes)),
            ],
          )) ??
      false;

  void _snack(String s) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s)));

  Future<void> _set(String key, bool on) async {
    await (widget.setter ?? NativeBridge.apkGuardSet)(key, on);
    await _load();
  }

  Future<void> _checkNow() async {
    setState(() => _checking = true);
    try {
      final r = await NativeBridge.apkGuardCheckNow();
      _snack(t('Checked: ${r['files'] ?? 0} app file(s) removed, ${r['apps'] ?? 0} new app(s) cut off.',
          'जाँच हो गई: ${r['files'] ?? 0} ऐप फ़ाइल हटाई गई, ${r['apps'] ?? 0} नए ऐप का इंटरनेट बंद।'));
    } catch (_) {}
    if (mounted) setState(() => _checking = false);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final d = _d;
    final files = _list('files'), apps = _list('apps'), sources = _list('sources');
    final settings = ((d?['settings'] as Map?) ?? const {}).cast<String, dynamic>();
    final canInstall = sources.where((s) => s['allowed'] == true).toList();
    final cutOff = apps.where((a) => a['installed'] == true && a['internetBlocked'] == true).length;
    final tt = Theme.of(context).textTheme;
    Widget card(List<Widget> children) => Card(child: Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children)));

    return Scaffold(
      appBar: AppBar(title: Text(t('Blocked apps & files', 'रोके गए ऐप और फ़ाइलें'))),
      body: d == null
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 32), children: [
                ScreenBanner(icon: Icons.gpp_maybe_rounded, feature: Feature.files,
                    title: t('Blocked apps & files', 'रोके गए ऐप और फ़ाइलें'),
                    subtitle: t('App files from chats, apps installed from outside a store, and who can install apps',
                        'चैट से आई ऐप फ़ाइलें, स्टोर के बाहर से इंस्टॉल हुए ऐप, और कौन ऐप इंस्टॉल कर सकता है')),
                const SizedBox(height: 12),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  Pill(t('${files.length} file(s) blocked', '${files.length} फ़ाइल रोकी गईं'),
                      tone: files.isEmpty ? Tone.safe : Tone.info, icon: Icons.folder_off_rounded),
                  Pill(t('$cutOff app(s) without internet', '$cutOff ऐप बिना इंटरनेट'),
                      tone: cutOff == 0 ? Tone.safe : Tone.warn, icon: Icons.wifi_off_rounded),
                  Pill(t('${canInstall.length} app(s) can install apps', '${canInstall.length} ऐप इंस्टॉल कर सकते हैं'),
                      tone: canInstall.isEmpty ? Tone.safe : Tone.danger, icon: Icons.install_mobile_rounded),
                ]),
                if (d['allFiles'] == false) ...[
                  const SizedBox(height: 12),
                  NoticeCard(icon: Icons.folder_rounded, tone: Tone.danger, cardKey: const Key('guard-allfiles'),
                      title: t('App files are not watched', 'ऐप फ़ाइलों पर नज़र नहीं'),
                      body: t('Allow "All files access" so FraudShield can take app files out of WhatsApp, Telegram and Download.',
                          '"सभी फ़ाइलों का ऐक्सेस" दें ताकि FraudShield WhatsApp, Telegram और Download से ऐप फ़ाइलें हटा सके।'),
                      action: t('Allow', 'अनुमति दें'), onAction: NativeBridge.openAllFilesAccessSettings),
                ],

                // ---- 1. who can install apps
                SectionTitle(t('Can install apps', 'ऐप इंस्टॉल कर सकते हैं'),
                    subtitle: t('With "Install unknown apps" ON, one tap on a file from a chat or a website can install a scammer\'s app.',
                        '"अज्ञात ऐप इंस्टॉल करें" चालू हो तो चैट या वेबसाइट की एक फ़ाइल पर टैप से ठग का ऐप इंस्टॉल हो सकता है।')),
                card([
                  if (sources.isEmpty) Text(t('No chat app, browser or file manager found.', 'कोई चैट ऐप, ब्राउज़र या फ़ाइल मैनेजर नहीं मिला।')),
                  for (final s in sources)
                    ListTile(
                      key: Key('guard-source-${s['pkg']}'), dense: true, contentPadding: EdgeInsets.zero,
                      leading: Icon(s['allowed'] == true ? Icons.warning_amber_rounded : Icons.check_circle_rounded,
                          color: (s['allowed'] == true ? Tone.danger : Tone.safe).fg(context)),
                      title: Text('${s['name']}'),
                      subtitle: Text(s['allowed'] == true ? t('Can install apps - turn it off', 'ऐप इंस्टॉल कर सकता है - बंद करें')
                          : t('Cannot install apps', 'ऐप इंस्टॉल नहीं कर सकता')),
                      trailing: s['allowed'] == true
                          ? FilledButton(onPressed: () => NativeBridge.apkOpenInstallSetting('${s['pkg']}'), child: Text(t('Turn off', 'बंद करें')))
                          : TextButton(onPressed: () => NativeBridge.apkOpenInstallSetting('${s['pkg']}'), child: Text(t('Open', 'खोलें'))),
                    ),
                ]),

                // ---- 2. apps without internet
                SectionTitle(t('Apps without internet', 'बिना इंटरनेट वाले ऐप'),
                    subtitle: t('FraudShield keeps their internet off until you uninstall them or allow them here.',
                        'जब तक आप इन्हें हटाएँ या यहाँ अनुमति न दें, FraudShield इनका इंटरनेट बंद रखता है।')),
                if (apps.isEmpty)
                  card([Row(children: [
                    Icon(Icons.check_circle_rounded, color: Tone.safe.fg(context)), const SizedBox(width: 8),
                    Expanded(child: Text(t('No app is cut off from the internet.', 'किसी ऐप का इंटरनेट बंद नहीं है।'))),
                  ])])
                else
                  for (final a in apps) _appCard(a, tt),

                // ---- 3. blocked app files
                SectionTitle(t('Blocked app files', 'रोकी गई ऐप फ़ाइलें'),
                    subtitle: t('Taken out of WhatsApp, Telegram, Download and Bluetooth so they cannot be opened. Deleted for good after 7 days.',
                        'WhatsApp, Telegram, Download और Bluetooth से हटाई गईं ताकि खुल न सकें। 7 दिन बाद हमेशा के लिए मिट जाती हैं।')),
                if (files.isEmpty)
                  card([Row(children: [
                    Icon(Icons.check_circle_rounded, color: Tone.safe.fg(context)), const SizedBox(width: 8),
                    Expanded(child: Text(t('No app file was blocked.', 'कोई ऐप फ़ाइल नहीं रोकी गई।'))),
                  ])])
                else ...[
                  card([
                    for (final f in files) _fileTile(f),
                  ]),
                  Align(alignment: Alignment.centerRight, child: TextButton.icon(
                    key: const Key('guard-delete-all'),
                    style: TextButton.styleFrom(foregroundColor: Tone.danger.fg(context)),
                    icon: const Icon(Icons.delete_forever_rounded),
                    label: Text(t('Delete all for good', 'सब हमेशा के लिए मिटाएँ')),
                    onPressed: () async {
                      if (!await _confirm(t('Delete all ${files.length} files?', 'सभी ${files.length} फ़ाइलें मिटाएँ?'),
                          t('They cannot be restored afterwards.', 'इसके बाद वापस नहीं आएँगी।'), t('Delete', 'मिटाएँ'), danger: true)) { return; }
                      await NativeBridge.apkFileDeleteAll();
                      await _load();
                    },
                  )),
                ],

                // ---- 4. other suspicious files
                if (_flagged.isNotEmpty) ...[
                  SectionTitle(t('Suspicious files found', 'संदिग्ध फ़ाइलें मिलीं'),
                      subtitle: t('Files the file check flagged. Delete them if you do not know them.',
                          'फ़ाइल जाँच ने इन्हें संदिग्ध पाया। अगर आप इन्हें नहीं जानते तो मिटा दें।')),
                  card([
                    for (final p in _flagged)
                      ListTile(
                        key: Key('guard-flagged-$p'), dense: true, contentPadding: EdgeInsets.zero,
                        leading: Icon(Icons.description_rounded, color: Tone.warn.fg(context)),
                        title: Text(p.split('/').last), subtitle: Text(p.replaceFirst('/storage/emulated/0/', '')),
                        trailing: IconButton(tooltip: t('Delete', 'मिटाएँ'), icon: Icon(Icons.delete_outline_rounded, color: Tone.danger.fg(context)),
                            onPressed: () async {
                              if (!await _confirm(t('Delete this file?', 'यह फ़ाइल मिटाएँ?'), p.split('/').last, t('Delete', 'मिटाएँ'), danger: true)) { return; }
                              final ok = await NativeBridge.deleteFile(p);
                              _snack(ok ? t('Deleted.', 'मिटा दी गई।') : t('Could not delete it.', 'मिटाई नहीं जा सकी।'));
                              await _load();
                            }),
                      ),
                  ]),
                ],

                // ---- 5. settings
                SectionTitle(t('Settings', 'सेटिंग'),
                    subtitle: d['allFiles'] == true
                        ? t('Watching ${d['watching'] ?? 0} folders right now.', 'अभी ${d['watching'] ?? 0} फ़ोल्डर पर नज़र है।')
                        : null),
                card([
                  _switch('files', settings, t('Remove app files from chats and downloads', 'चैट और डाउनलोड से ऐप फ़ाइलें हटाएँ'),
                      t('APK files - also renamed ones or hidden in a ZIP - from anyone, saved contact or not.',
                          'APK फ़ाइलें - नाम बदली हुई या ZIP में छिपी भी - किसी से भी, सेव कॉन्टैक्ट हो या नहीं।')),
                  _switch('apps', settings, t('Cut the internet of apps installed from outside a store', 'स्टोर के बाहर से इंस्टॉल ऐप का इंटरनेट बंद करें'),
                      t('Right after the install, until you uninstall or allow it here.', 'इंस्टॉल होते ही, जब तक आप इसे हटाएँ या यहाँ अनुमति दें।')),
                  _switch('popup', settings, t('Ask to uninstall at once', 'तुरंत हटाने को कहें'),
                      t('Opens the Uninstall dialog for such an app.', 'ऐसे ऐप के लिए हटाने (अनइंस्टॉल) का डायलॉग खोलता है।')),
                  _switch('links', settings, t('Block flagged chat links in every app', 'चैट में पकड़े गए लिंक हर ऐप में रोकें'),
                      t('A link found dangerous in a chat will not open later in a browser or another app.',
                          'चैट में ख़तरनाक पाया गया लिंक बाद में ब्राउज़र या किसी और ऐप में नहीं खुलेगा।')),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    key: const Key('guard-check-now'),
                    onPressed: _checking ? null : _checkNow,
                    icon: _checking ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.search_rounded),
                    label: Text(t('Check now', 'अभी जाँचें')),
                  ),
                ]),
                const SizedBox(height: 12),
                Text(
                  t('What Android does not allow any app: stopping WhatsApp from downloading a file, or blocking the installer itself. '
                      'FraudShield removes the file before it can be opened. The internet block works on site names; an app that uses '
                      'fixed IP addresses can still get through.',
                      'Android किसी ऐप को यह नहीं करने देता: WhatsApp को फ़ाइल डाउनलोड करने से रोकना, या इंस्टॉलर को ही रोकना। '
                      'FraudShield फ़ाइल को खुलने से पहले हटा देता है। इंटरनेट रोक साइट के नाम पर काम करती है; सीधे IP पते वाला ऐप फिर भी जुड़ सकता है।'),
                  style: tt.bodySmall,
                ),
              ]),
            ),
    );
  }

  Widget _switch(String key, Map<String, dynamic> settings, String title, String sub) => SwitchListTile(
        key: Key('guard-set-$key'), contentPadding: EdgeInsets.zero,
        value: settings[key] != false, title: Text(title), subtitle: Text(sub),
        onChanged: (on) async {
          if (!on && !await _confirm(t('Turn this protection off?', 'यह सुरक्षा बंद करें?'),
              t('Scammers mostly take over phones with app files and apps from outside a store.',
                  'ठग ज़्यादातर ऐप फ़ाइलों और स्टोर के बाहर के ऐप से फ़ोन पर कब्ज़ा करते हैं।'),
              t('Turn off', 'बंद करें'), danger: true)) { return; }
          await _set(key, on);
        },
      );

  Widget _appCard(Map<String, dynamic> a, TextTheme tt) {
    final pkg = '${a['pkg']}';
    final installed = a['installed'] == true, blocked = a['internetBlocked'] == true;
    return Card(
      key: Key('guard-app-$pkg'),
      child: Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(Icons.android_rounded, color: (blocked ? Tone.danger : Tone.warn).fg(context)), const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${a['label']}', style: tt.titleMedium),
            Text(pkg, style: tt.bodySmall),
          ])),
        ]),
        const SizedBox(height: 8),
        Wrap(spacing: 6, runSpacing: 6, children: [
          Pill(_reason('${a['reason']}'), tone: a['reason'] == 'USER' ? Tone.info : Tone.danger),
          if (!installed) Pill(t('Uninstalled', 'हटा दिया गया'), tone: Tone.safe, icon: Icons.check_rounded)
          else Pill(blocked ? t('Internet off', 'इंटरनेट बंद') : t('Internet allowed by you', 'आपने इंटरनेट की अनुमति दी'),
              tone: blocked ? Tone.warn : Tone.neutral, icon: blocked ? Icons.wifi_off_rounded : Icons.wifi_rounded),
        ]),
        const SizedBox(height: 6),
        if (_when(a['at']).isNotEmpty) Text(t('Since ${_when(a['at'])}', '${_when(a['at'])} से'), style: tt.bodySmall),
        if (a['reason'] != 'USER') Text(t('Installed by: ${_installer('${a['installer']}')}', 'किसने इंस्टॉल किया: ${_installer('${a['installer']}')}'),
            style: tt.bodySmall),
        if (installed) ...[
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 4, children: [
            FilledButton.icon(
              key: Key('guard-uninstall-$pkg'),
              style: FilledButton.styleFrom(backgroundColor: Tone.danger.fg(context)),
              onPressed: () => NativeBridge.uninstallApp(pkg),
              icon: const Icon(Icons.delete_outline_rounded), label: Text(t('Uninstall', 'हटाएँ')),
            ),
            if (blocked)
              OutlinedButton.icon(
                key: Key('guard-allow-$pkg'),
                onPressed: () async {
                  if (!await _confirm(t('Allow ${a['label']} on the internet?', '${a['label']} को इंटरनेट दें?'),
                      t('Only if you installed it yourself on purpose and trust where it came from. A scam app sends your SMS, OTPs and photos out as soon as it gets internet.',
                          'सिर्फ़ तभी, जब आपने इसे ख़ुद जान-बूझकर इंस्टॉल किया हो और भरोसा हो। ठगी वाला ऐप इंटरनेट मिलते ही आपके SMS, OTP और फ़ोटो भेज देता है।'),
                      t('Allow internet', 'इंटरनेट दें'))) { return; }
                  await NativeBridge.apkAllowApp(pkg);
                  await _load();
                },
                icon: const Icon(Icons.wifi_rounded), label: Text(t('Allow internet', 'इंटरनेट दें')),
              )
            else
              OutlinedButton.icon(
                key: Key('guard-block-$pkg'),
                onPressed: () async { await NativeBridge.apkBlockApp(pkg); await _load(); },
                icon: const Icon(Icons.wifi_off_rounded), label: Text(t('Block internet again', 'इंटरनेट फिर बंद करें')),
              ),
          ]),
        ],
      ])),
    );
  }

  Widget _fileTile(Map<String, dynamic> f) {
    final id = '${f['id']}';
    final app = '${f['app'] ?? ''}', pkg = '${f['pkg'] ?? ''}';
    final size = (f['size'] as num?)?.toInt() ?? 0;
    final days = (f['daysLeft'] as num?)?.toInt() ?? 0;
    final lines = [
      t('From ${f['source']}', '${f['source']} से'),
      if (app.isNotEmpty) t('App inside: $app', 'अंदर का ऐप: $app'),
      if (pkg.isNotEmpty) pkg,
      [if (size > 0) humanSize(size), _when(f['at'])].where((x) => x.isNotEmpty).join(' · '),
      t('Deleted for good in $days day(s)', '$days दिन में हमेशा के लिए मिट जाएगी'),
    ];
    return ListTile(
      key: Key('guard-file-$id'), contentPadding: EdgeInsets.zero, isThreeLine: true,
      leading: Icon(Icons.folder_off_rounded, color: Tone.danger.fg(context)),
      title: Text('${f['name']}'),
      subtitle: Text(lines.join('\n')),
      trailing: PopupMenuButton<String>(
        key: Key('guard-file-menu-$id'),
        onSelected: (v) async {
          if (v == 'delete') {
            await NativeBridge.apkFileDelete(id);
          } else if (v == 'restore') {
            if (!await _confirm(t('Put this file back?', 'यह फ़ाइल वापस रखें?'),
                t('Only if it is your own file or you fully trust the sender. If you open it, it can install an app on your phone - '
                    'FraudShield will then cut that app\'s internet.',
                    'सिर्फ़ तभी, जब यह आपकी अपनी फ़ाइल हो या भेजने वाले पर पूरा भरोसा हो। खोलने पर यह आपके फ़ोन पर ऐप इंस्टॉल कर सकती है - '
                    'तब FraudShield उस ऐप का इंटरनेट बंद कर देगा।'),
                t('Put back', 'वापस रखें'), danger: true)) { return; }
            final ok = await NativeBridge.apkFileRestore(id);
            _snack(ok ? t('Put back where it was.', 'जहाँ थी वहीं वापस रख दी गई।') : t('Could not put it back.', 'वापस नहीं रखी जा सकी।'));
          }
          await _load();
        },
        itemBuilder: (_) => [
          PopupMenuItem(value: 'delete', child: Text(t('Delete for good now', 'अभी हमेशा के लिए मिटाएँ'))),
          PopupMenuItem(value: 'restore', child: Text(t('Put back (I trust it)', 'वापस रखें (भरोसा है)'))),
        ],
      ),
    );
  }
}

/// Home-screen tile: what the guard holds right now.
class AppGuardTile extends StatefulWidget {
  const AppGuardTile({super.key});
  @override
  State<AppGuardTile> createState() => _AppGuardTileState();
}

class _AppGuardTileState extends State<AppGuardTile> with WidgetsBindingObserver {
  Map<String, dynamic>? _d;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.resumed) _refresh();
  }

  Future<void> _refresh() async {
    try {
      final d = await NativeBridge.apkGuardOverview();
      if (mounted) setState(() => _d = d);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final hi = Localizations.localeOf(context).languageCode == 'hi';
    final d = _d;
    final files = ((d?['files'] as List?) ?? const []).length;
    final apps = ((d?['apps'] as List?) ?? const []).cast<Map>().where((a) => a['installed'] == true && a['internetBlocked'] == true).length;
    final canInstall = ((d?['sources'] as List?) ?? const []).cast<Map>().where((s) => s['allowed'] == true).map((s) => '${s['name']}').toList();
    final String status;
    final Tone tone;
    if (d == null) {
      status = hi ? 'जाँच रहे हैं…' : 'Checking…';
      tone = Tone.neutral;
    } else if (canInstall.isNotEmpty) {
      status = hi ? '${canInstall.join(', ')} ऐप इंस्टॉल कर सकता है - बंद करें' : '${canInstall.join(', ')} can install apps - turn it off';
      tone = Tone.danger;
    } else if (apps > 0) {
      status = hi ? '$apps ऐप बिना इंटरनेट - हटाएँ' : '$apps app(s) cut off from the internet - uninstall';
      tone = Tone.warn;
    } else {
      status = hi ? '$files फ़ाइल रोकी गईं · कोई ऐप बंद नहीं' : '$files file(s) blocked · no app cut off';
      tone = Tone.safe;
    }
    return FeatureTile(
      tileKey: const Key('appguard-tile'),
      icon: Icons.gpp_maybe_rounded, feature: Feature.files,
      title: hi ? 'रोके गए ऐप और फ़ाइलें' : 'Blocked apps & files',
      status: status, tone: tone, trailingIcon: Icons.chevron_right_rounded,
      onTap: () async {
        await Navigator.push(context, MaterialPageRoute(builder: (_) => const AppGuardScreen()));
        _refresh();
      },
    );
  }
}
