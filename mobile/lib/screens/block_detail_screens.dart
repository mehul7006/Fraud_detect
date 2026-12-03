import 'package:flutter/material.dart';

import '../core/native_bridge.dart';
import '../ui/components.dart';
import '../ui/theme.dart';
import 'blocking_screen.dart' show BlockingStatsScreen;

/// Owner request 2026-12-03 - "show the customer what FraudShield does": every block, per app and per type, with the
/// time and the reason. Everything is counted on the phone (BlockStats.kt, 30 days) and never leaves it.

bool _hi(BuildContext c) => Localizations.localeOf(c).languageCode == 'hi';

/// Name, plain-language reason, icon and colour of each kind of block.
({String name, String reason, IconData icon, Tone tone}) blockKind(BuildContext c, String key) {
  final hi = _hi(c);
  String t(String en, String h) => hi ? h : en;
  return switch (key) {
    'ads' => (name: t('Ads', 'विज्ञापन'), icon: Icons.campaign_rounded, tone: Tone.warn,
        reason: t('An advertising server. Blocking it stops ads and pop-ups inside the app and saves data.',
            'विज्ञापन सर्वर। इसे रोकने से ऐप में विज्ञापन और पॉप-अप बंद होते हैं और डेटा बचता है।')),
    'trackers' => (name: t('Trackers', 'ट्रैकर'), icon: Icons.visibility_off_rounded, tone: Tone.info,
        reason: t('A tracking / analytics server that records what you do in apps. Blocked to protect your privacy.',
            'ट्रैकिंग / एनालिटिक्स सर्वर जो आप ऐप में क्या करते हैं वह दर्ज करता है। आपकी प्राइवेसी के लिए रोका गया।')),
    'malware' => (name: t('Malware', 'मैलवेयर'), icon: Icons.coronavirus_rounded, tone: Tone.danger,
        reason: t('A server known to spread viruses or steal data. The app could not reach it.',
            'वायरस फैलाने या डेटा चुराने वाला जाना-पहचाना सर्वर। ऐप उस तक नहीं पहुँच सका।')),
    'scam' => (name: t('Fake / scam sites', 'नकली / ठगी वाली साइट'), icon: Icons.gpp_bad_rounded, tone: Tone.danger,
        reason: t('A fake or dangerous website (for example a copy of a bank or shopping site). FraudShield stopped it from opening.',
            'नकली या ख़तरनाक वेबसाइट (जैसे बैंक या शॉपिंग साइट की नकल)। FraudShield ने इसे खुलने से रोका।')),
    'internetCut' => (name: t('Internet cut', 'इंटरनेट बंद'), icon: Icons.wifi_off_rounded, tone: Tone.danger,
        reason: t('This app\'s internet is cut (installed from outside an app store, found dangerous, or blocked by you), so it could not connect.',
            'इस ऐप का इंटरनेट बंद है (स्टोर के बाहर से इंस्टॉल, ख़तरनाक पाया गया, या आपने रोका), इसलिए यह जुड़ नहीं सका।')),
    _ => (name: t('Other', 'अन्य'), icon: Icons.block_rounded, tone: Tone.neutral, reason: ''),
  };
}

/// "3 Dec, 22:41" (today: "Today 22:41").
String blockTime(BuildContext c, Object? ms) {
  final v = (ms as num?)?.toInt() ?? 0;
  if (v <= 0) return '';
  final d = DateTime.fromMillisecondsSinceEpoch(v);
  final now = DateTime.now();
  String two(int n) => n.toString().padLeft(2, '0');
  final hm = '${two(d.hour)}:${two(d.minute)}';
  if (d.year == now.year && d.month == now.month && d.day == now.day) return '${_hi(c) ? 'आज' : 'Today'} $hm';
  const en = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  const hi = ['जन', 'फ़र', 'मार्च', 'अप्रै', 'मई', 'जून', 'जुला', 'अग', 'सित', 'अक्टू', 'नव', 'दिस'];
  return '${d.day} ${(_hi(c) ? hi : en)[d.month - 1]}, $hm';
}

/// A failed load says so (device 2026-12-03: a missing native method left the page spinning for ever).
Widget _loadError(BuildContext c) => Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [
      Icon(Icons.error_outline_rounded, size: 40, color: Tone.warn.fg(c)),
      const SizedBox(height: 10),
      Text(_hi(c) ? 'यह जानकारी अभी नहीं खुल सकी। पीछे जाकर फिर से खोलें।' : 'Could not load this right now. Go back and open it again.',
          key: const Key('block-load-error'), textAlign: TextAlign.center),
    ])));

List<Map<String, dynamic>> _maps(Object? v) => ((v as List?) ?? const []).map((e) => Map<String, dynamic>.from(e as Map)).toList();

/// Small pills "12 ads · 3 trackers".
Widget categoryPills(BuildContext c, Map<String, dynamic> byCat) => Wrap(spacing: 6, runSpacing: 6, children: [
      for (final e in byCat.entries.where((e) => ((e.value as num?) ?? 0) > 0))
        Pill('${e.value} ${blockKind(c, e.key).name}', tone: blockKind(c, e.key).tone, icon: blockKind(c, e.key).icon),
    ]);

/// One timeline row: time, what, which app.
Widget blockRow(BuildContext c, Map<String, dynamic> e, {bool showApp = true}) {
  final k = blockKind(c, '${e['category']}');
  return ListTile(
    dense: true, contentPadding: EdgeInsets.zero,
    leading: Icon(k.icon, color: k.tone.fg(c)),
    title: Text('${e['domain']}'),
    subtitle: Text([k.name, if (showApp) '${e['label']}'].join(' · ')),
    trailing: Text(blockTime(c, e['at']), style: Theme.of(c).textTheme.bodySmall),
  );
}

/// Everything FraudShield blocked for ONE app: totals per type, every address (count, first / last time, reason) and
/// its latest blocks.
class AppBlocksScreen extends StatelessWidget {
  final int uid;
  final String label;
  final int days;
  final Future<Map<String, dynamic>> Function(int uid, int days)? loader; // tests
  const AppBlocksScreen({super.key, required this.uid, required this.label, this.days = 7, this.loader});

  @override
  Widget build(BuildContext context) {
    final hi = _hi(context);
    String t(String en, String h) => hi ? h : en;
    final tt = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(label)),
      body: FutureBuilder<Map<String, dynamic>>(
        future: (loader ?? NativeBridge.blockAppDetail)(uid, days),
        builder: (c, snap) {
          if (snap.hasError) return _loadError(context);
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final d = snap.data!;
          final domains = _maps(d['domains']);
          final recent = _maps(d['recent']);
          final byCat = Map<String, dynamic>.from((d['byCategory'] as Map?) ?? const {});
          final kinds = domains.map((e) => '${e['category']}').toSet();
          return ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 32), children: [
            ScreenBanner(icon: Icons.shield_rounded, feature: Feature.web, title: label,
                subtitle: t('FraudShield blocked ${d['total'] ?? 0} request(s) from this app in the last $days day(s).',
                    'पिछले $days दिन में FraudShield ने इस ऐप के ${d['total'] ?? 0} अनुरोध रोके।')),
            const SizedBox(height: 10),
            categoryPills(context, byCat),
            if (domains.isEmpty) Card(margin: const EdgeInsets.only(top: 16),
                child: ListTile(title: Text(t('Nothing blocked for this app in this period.', 'इस अवधि में इस ऐप का कुछ नहीं रोका गया।')))),
            // why: one line per kind of block present
            if (kinds.isNotEmpty) ...[
              SectionTitle(t('Why FraudShield blocked these', 'FraudShield ने इन्हें क्यों रोका')),
              Card(child: Padding(padding: const EdgeInsets.fromLTRB(16, 6, 16, 10), child: Column(children: [
                for (final k in kinds)
                  ListTile(dense: true, contentPadding: EdgeInsets.zero, leading: Icon(blockKind(context, k).icon, color: blockKind(context, k).tone.fg(context)),
                      title: Text(blockKind(context, k).name), subtitle: Text(blockKind(context, k).reason)),
              ]))),
            ],
            if (domains.isNotEmpty) ...[
              SectionTitle(t('What was blocked', 'क्या रोका गया'),
                  subtitle: t('Each address this app tried to reach, how often and when.', 'इस ऐप ने जिन पतों तक पहुँचना चाहा, कितनी बार और कब।')),
              Card(child: Column(children: [
                for (final e in domains)
                  ListTile(
                    key: Key('app-block-${e['domain']}'), dense: true,
                    leading: Icon(blockKind(context, '${e['category']}').icon, color: blockKind(context, '${e['category']}').tone.fg(context)),
                    title: Text('${e['domain']}'),
                    subtitle: Text(t('${blockKind(context, '${e['category']}').name} · ${e['count']} time(s) · first ${blockTime(context, e['firstAt'])} · last ${blockTime(context, e['lastAt'])}',
                        '${blockKind(context, '${e['category']}').name} · ${e['count']} बार · पहली बार ${blockTime(context, e['firstAt'])} · आख़िरी ${blockTime(context, e['lastAt'])}')),
                  ),
              ])),
            ],
            if (recent.isNotEmpty) ...[
              SectionTitle(t('Latest blocks', 'हाल में रोके गए')),
              Card(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Column(children: [
                for (final e in recent.take(50)) blockRow(context, e, showApp: false),
              ]))),
            ],
            const SizedBox(height: 8),
            Text(t('Counted on your phone; these details never leave it.', 'आपके फ़ोन पर गिना गया; यह जानकारी कभी बाहर नहीं जाती।'), style: tt.bodySmall),
          ]);
        },
      ),
    );
  }
}

/// The latest blocks of all apps with their time, optionally one kind (ads / trackers / ... ).
class BlockTimelineScreen extends StatefulWidget {
  final String? category;
  final Future<List<Map<String, dynamic>>> Function(int limit, String? category)? loader; // tests
  const BlockTimelineScreen({super.key, this.category, this.loader});
  @override
  State<BlockTimelineScreen> createState() => _BlockTimelineScreenState();
}

class _BlockTimelineScreenState extends State<BlockTimelineScreen> {
  late String? _cat = widget.category;

  @override
  Widget build(BuildContext context) {
    final hi = _hi(context);
    String t(String en, String h) => hi ? h : en;
    return Scaffold(
      appBar: AppBar(title: Text(_cat == null ? t('Latest blocks', 'हाल में रोके गए') : blockKind(context, _cat!).name)),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        key: ValueKey(_cat),
        future: (widget.loader ?? NativeBridge.blockRecent)(500, _cat),
        builder: (c, snap) {
          if (snap.hasError) return _loadError(context);
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final items = snap.data!;
          // per app in this view
          final perApp = <String, int>{};
          for (final e in items) { perApp['${e['label']}'] = (perApp['${e['label']}'] ?? 0) + 1; }
          final apps = perApp.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
          return ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 32), children: [
            Wrap(spacing: 8, runSpacing: 8, children: [
              ChoiceChip(key: const Key('tl-all'), label: Text(t('All', 'सभी')), selected: _cat == null, onSelected: (_) => setState(() => _cat = null)),
              for (final k in const ['ads', 'trackers', 'malware', 'scam', 'internetCut'])
                ChoiceChip(key: Key('tl-$k'), label: Text(blockKind(context, k).name), selected: _cat == k, onSelected: (_) => setState(() => _cat = k)),
            ]),
            if (_cat != null) Padding(padding: const EdgeInsets.only(top: 10),
                child: Text(blockKind(context, _cat!).reason, style: Theme.of(context).textTheme.bodyMedium)),
            if (items.isEmpty) Card(margin: const EdgeInsets.only(top: 16), child: ListTile(title: Text(t('Nothing blocked yet.', 'अभी तक कुछ नहीं रोका गया।')))),
            if (apps.isNotEmpty) ...[
              SectionTitle(t('Apps', 'ऐप')),
              Card(child: Column(children: [
                for (final a in apps.take(15))
                  ListTile(dense: true, leading: const Icon(Icons.android_rounded), title: Text(a.key), trailing: Pill('${a.value}')),
              ])),
            ],
            if (items.isNotEmpty) ...[
              SectionTitle(t('Each block, newest first', 'हर रोक, नई पहले')),
              Card(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Column(children: [
                for (final e in items) blockRow(context, e),
              ]))),
            ],
          ]);
        },
      ),
    );
  }
}

/// Home screen: "FraudShield blocked N things for you today" - one tap to the full statistics.
class BlockedForYouTile extends StatefulWidget {
  const BlockedForYouTile({super.key});
  @override
  State<BlockedForYouTile> createState() => _BlockedForYouTileState();
}

class _BlockedForYouTileState extends State<BlockedForYouTile> {
  Map<String, dynamic>? _s;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final s = await NativeBridge.blockStats(1);
      if (mounted) setState(() => _s = s);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final hi = _hi(context);
    final s = _s;
    final total = ((s?['total'] as num?) ?? 0).toInt();
    final byCat = Map<String, dynamic>.from((s?['byCategory'] as Map?) ?? const {});
    final apps = ((s?['byApp'] as List?) ?? const []).length;
    final scams = ((byCat['scam'] as num?) ?? 0) + ((byCat['malware'] as num?) ?? 0);
    final status = s == null
        ? (hi ? 'गिन रहे हैं…' : 'Counting…')
        : total == 0
            ? (hi ? 'आज अभी तक कुछ रोकने की ज़रूरत नहीं पड़ी' : 'Nothing needed blocking today yet')
            : hi
                ? 'आज $apps ऐप में $total चीज़ें रोकीं${scams > 0 ? ' · $scams ख़तरनाक' : ''}'
                : '$total blocked today in $apps app(s)${scams > 0 ? ' · $scams dangerous' : ''}';
    return FeatureTile(
      tileKey: const Key('blocked-for-you-tile'),
      icon: Icons.verified_user_rounded, feature: Feature.web,
      title: hi ? 'आपके लिए रोका गया' : 'Blocked for you',
      status: status, tone: scams > 0 ? Tone.warn : total > 0 ? Tone.safe : Tone.neutral,
      trailingIcon: Icons.chevron_right_rounded,
      onTap: () async {
        await Navigator.push(context, MaterialPageRoute(builder: (_) => const BlockingStatsScreen()));
        _load();
      },
    );
  }
}
