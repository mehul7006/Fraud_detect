import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/api_client.dart';
import '../core/native_bridge.dart';
import '../core/protection_engine.dart';
import '../l10n/l10n.dart';
import 'call_guard_settings_screen.dart' show CallGuardTile, CallGuardSettingsScreen;
import 'check_message_screen.dart';
import 'app_guard_screen.dart' show AppGuardScreen, AppGuardTile;
import 'block_detail_screens.dart' show BlockedForYouTile;
import 'leftover_screen.dart' show LeftoverTile;
import 'fake_site_screen.dart';
import 'phone_access_screen.dart';
import 'weekly_report_screen.dart';
import 'vpn_state_screen.dart';
import 'why_panel.dart';
import '../core/auth_service.dart';
import 'permissions_screen.dart';
import '../core/permissions.dart';
import 'drills_screen.dart';
import 'recovery_kit_screen.dart';
import '../ui/components.dart';
import '../ui/theme.dart';
import 'risky_apps_screen.dart';
import 'safety_screen.dart';
import 'scam_stop_screen.dart';
import 'settings_screen.dart';
import 'sms_audit_screen.dart';
import 'sms_forwarding_screen.dart';
import 'takeover_wizard_screen.dart';
import 'link_trust_screen.dart';
import 'notifications_screen.dart';
import 'search_screen.dart';
import 'threats_screen.dart';

class DashboardScreen extends StatefulWidget {
  final VoidCallback onLogout;
  final ProtectionEngine? engine; // injectable for tests
  final ApiClient? api; // injectable for tests
  final bool autoStart; // tests turn the background timers off and drive the engine by hand
  const DashboardScreen({super.key, required this.onLogout, this.engine, this.api, this.autoStart = true});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> with WidgetsBindingObserver {
  late final ProtectionEngine engine = widget.engine ?? ProtectionEngine();
  StreamSubscription<Alert>? _sub;
  bool _notifAccess = false, _filesAccess = false, _vpnOn = false;
  String? _vpnState;
  /// Running AND really checking sites (Private DNS on = lookups go around the VPN).
  bool get _vpnWorking => _vpnOn && _vpnState != 'PRIVATE_DNS';
  bool _dialogOpen = false;
  List<PermItem>? _perms; // all permissions (summary card)
  int _openThreats = 0; // GET /threats/summary -> badge on the history button
  int _unreadNotifs = 0; // owner request 2026-11-29: notifications of the last 36 h -> badge on the bell
  final _queue = <Alert>[];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _sub = engine.alerts.stream.listen(_enqueue);
    _refreshPerms();
    engine.sharedMessage.addListener(_openSharedMessage); // 14.4
    engine.liveScam.addListener(_openScamStop); // 15.3
    if (widget.autoStart) engine.start();
    _showBlockedSite();
  }

  /// "N open" on the history button, from the server's summary (no full list download). Offline: no badge, no error.
  Future<void> _loadInboxCount() async {
    try {
      final n = await NativeBridge.inboxUnread();
      if (mounted && n != _unreadNotifs) setState(() => _unreadNotifs = n);
    } catch (_) {}
  }

  Future<void> _loadThreatCount() async {
    _loadInboxCount();
    try {
      final s = await (widget.api ?? ApiClient.instance).threatSummary();
      final n = (s['open'] as num?)?.toInt() ?? 0;
      if (mounted && n != _openThreats) setState(() => _openThreats = n);
    } catch (_) {}
  }

  /// The VPN blocked a fake / scam site (it opened FraudShield over the browser, or the alert was tapped): show the full
  /// warning - a browser can only say "Address not found", which looks like a broken link, not a block.
  Future<void> _showBlockedSite() async {
    // an "X can read your SMS" alert was tapped -> straight to who-can-access
    String? open;
    try { open = await NativeBridge.takeOpenRequest(); } catch (_) {}
    if (open == 'access' && mounted) _open(const PhoneAccessScreen());
    if (open == 'forwarding' && mounted) _open(const SmsForwardingScreen()); // daily self-check found forwarding ON
    if (open == 'callshield' && mounted) _open(const CallGuardSettingsScreen()); // straight to the Call Shield switches
    if (open == 'health' && mounted) _refreshPerms(); // a protection stopped: the home screen shows what is off
    if (open == 'weekly' && mounted) _open(const WeeklyReportScreen()); // 20.7 weekly report notification tapped
    Map<String, String>? s;
    try { s = await NativeBridge.takeBlockedSite(); } catch (_) {}
    if (s == null || !mounted) return;
    final domain = s['domain'] ?? '', brand = s['brand'] ?? '', official = s['officialUrl'] ?? '';
    final l = context.l10n;
    final reasons = [l.blockedSiteReason, if ((s['app'] ?? '').isNotEmpty) l.blockedSiteFrom(s['app']!)];
    if (brand.isNotEmpty && official.startsWith('https://')) {
      _enqueue(Alert(l.blockedSiteTitle, domain, 'CRITICAL', const [],
          fakeSite: FakeSite(url: 'https://$domain', brand: brand, officialUrl: official, reasons: reasons)));
    } else {
      _enqueue(Alert(l.blockedSiteTitle, '$domain\n\n${reasons.join('\n')}', 'CRITICAL', const []));
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    engine.sharedMessage.removeListener(_openSharedMessage);
    engine.liveScam.removeListener(_openScamStop);
    _sub?.cancel();
    engine.stop();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.resumed) {
      _refreshPerms();
      _showBlockedSite();
      if (widget.autoStart) {
        engine.runFast();
        engine.onResume();
      }
    }
  }

  Future<void> _refreshPerms() async {
    _loadThreatCount();
    final n = await NativeBridge.hasNotificationAccess();
    final f = await NativeBridge.hasAllFilesAccess();
    bool vpn = false;
    String? vpnState;
    try {
      final v = await NativeBridge.vpnStatus();
      vpn = v['running'] == true;
      vpnState = v['state'] as String?; // PRIVATE_DNS / OTHER_VPN: running but sites are NOT checked (12.10)
    } catch (_) {} // 12.x
    List<PermItem>? perms;
    try { perms = await Permissions.load(); } catch (_) {}
    if (mounted) setState(() { _notifAccess = n; _filesAccess = f; _vpnOn = vpn; _vpnState = vpnState; _perms = perms; });
  }

  // ---- blocking popup, one at a time ----
  void _enqueue(Alert a) {
    _queue.add(a);
    _drain();
  }

  Future<void> _drain() async {
    if (_dialogOpen || _queue.isEmpty || !mounted) return;
    _dialogOpen = true;
    final a = _queue.removeAt(0);
    if (a.fakeSite != null) { // 10.11: full-screen fake-site warning
      await Navigator.push(context, MaterialPageRoute(builder: (_) => FakeSiteScreen(site: a.fakeSite!, api: widget.api)));
      _dialogOpen = false;
      _drain();
      return;
    }
    final critical = a.severity == 'CRITICAL';
    // 7.4: reading the optional contact must never stop an alert from showing (a failed read = no contact)
    ({String name, String phone})? contact;
    if (critical) {
      try {
        contact = await engine.settings.emergencyContact().timeout(const Duration(seconds: 2));
      } catch (_) {}
    }
    final tell = contact; // final copy: usable inside the dialog builder
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: !critical,
      builder: (c) => AlertDialog(
        // theme-aware: a fixed light red made the white dark-mode text invisible (device finding 2026-11-28, POCO dark mode)
        backgroundColor: critical ? Tone.danger.bg(context) : null,
        icon: a.severity == 'INFO'
            ? const Icon(Icons.info_outline, color: Colors.blueGrey, size: 40)
            : Icon(critical ? Icons.gpp_bad : Icons.warning_amber, color: critical ? Colors.red : Colors.orange, size: 40),
        title: Text(a.title),
        content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start,
            children: [Text(a.body), if (WhyPanel.from(a.explanation) case final why?) why])),
        actions: [
          // takeover alert: the main action is "Secure account" -> straight into that app's "Secure now" screen
          if (a.secureApp != null)
            FilledButton(key: const Key('secure-now'), onPressed: () { Navigator.pop(c); _openWizard(a.secureApp!); }, child: Text(context.l10n.secureAccount)),
          for (final act in a.actions)
            FilledButton(onPressed: () async { Navigator.pop(c); await act.run(); }, child: Text(act.label)),
          if (a.secureApp == null && (a.title.toLowerCase().contains('whatsapp') || a.title.toLowerCase().contains('telegram')))
            TextButton(onPressed: () { Navigator.pop(c); _openWizard(a.title.toLowerCase().contains('telegram') ? 'telegram' : 'whatsapp'); },
                child: Text(context.l10n.secureAccount)),
          if (tell != null)
            TextButton.icon(
              key: const Key('tell-contact'),
              icon: const Icon(Icons.sms_outlined),
              label: Text(context.l10n.tellContact(tell.name)),
              onPressed: () => NativeBridge.composeSms(tell.phone, context.l10n.contactMessage(a.title)),
            ),
          TextButton(onPressed: () => Navigator.pop(c), child: Text(critical ? context.l10n.iUnderstand : context.l10n.notNow)), // 'Ignore' next to 'Ignore this app' confused
        ],
      ),
    );
    _dialogOpen = false;
    _drain();
  }

  void _openSharedMessage() {
    final text = engine.sharedMessage.value;
    if (text == null || !mounted) return;
    engine.sharedMessage.value = null;
    Navigator.push(context, MaterialPageRoute(builder: (_) => CheckMessageScreen(api: widget.api, initialText: text)));
  }

  void _openScamStop() { // 15.3: full-screen STOP, read aloud
    final level = engine.liveScam.value;
    if (level == null || !mounted) return;
    engine.liveScam.value = null;
    // 21.10: "CUT:OTP" / "WARN:DIGITAL_ARREST" from Call Shield -> the matching STOP variant
    final cs = level.contains(':') ? level.split(':') : null;
    Navigator.push(context, MaterialPageRoute(fullscreenDialog: true,
        builder: (_) => ScamStopScreen(critical: cs != null || level == 'CRITICAL', settings: engine.settings,
            variant: ScamStopScreen.variantFor(cs?[1]), callEnded: cs?[0] == 'CUT',
            // Call Shield: silent unless the user switched "read the warning aloud" on; 15.3 live-scam STOP unchanged
            speakOnOpen: cs == null || (cs.length > 2 && cs[2] == 'speak'))));
  }

  void _openWizard(String app) => Navigator.push(context, MaterialPageRoute(builder: (_) => TakeoverWizardScreen(app: app, api: widget.api)));
  Future<void> _open(Widget w) => Navigator.push(context, MaterialPageRoute(builder: (_) => w));

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light, // white status-bar icons on the gradient hero
        child: Stack(children: [ValueListenableBuilder<Map<String, String>>(
          valueListenable: engine.status,
          builder: (c, st, _) {
            // the six shields the user can see at a glance (hero ring)
            final checks = <bool>[
              st['forwarding'] == 'OFF' || st['forwarding'] == 'WATCHING',
              _vpnWorking,
              _notifAccess,
              _filesAccess,
              st['clone'] == 'OK',
              st['apps'] == 'OK',
            ];
            final on = checks.where((x) => x).length;
            final alert = st['forwarding'] == 'ACTIVE' || (st['clone'] ?? '').startsWith('RISK');
            final white = IconButton.styleFrom(foregroundColor: Colors.white, minimumSize: const Size(48, 48));
            final dark = Theme.of(context).brightness == Brightness.dark;
            return DecoratedBox(
              decoration: BoxDecoration(gradient: dark ? AppColors.canvasGradientDark : AppColors.canvasGradient),
              child: ListView(padding: EdgeInsets.zero, children: [
              HeroHeader(
                title: l.appTitle,
                on: on, total: checks.length, alert: alert,
                headline: on == checks.length ? l.homeProtected : l.homeNeedsAttention(checks.length - on),
                detail: on == checks.length ? l.homeProtectedDetail : l.homeAttentionDetail,
                actions: [
                  IconButton(key: const Key('search-button'), style: white, icon: const Icon(Icons.search_rounded), tooltip: l.searchTitle,
                      onPressed: () => _open(SearchScreen(entries: featureIndex(engine: engine, api: widget.api)))),
                  IconButton(key: const Key('inbox-button'), style: white,
                      icon: Badge(isLabelVisible: _unreadNotifs > 0, label: Text('$_unreadNotifs'), child: const Icon(Icons.notifications_rounded)),
                      tooltip: l.inboxTitle,
                      onPressed: () async { await _open(const NotificationsScreen()); _loadInboxCount(); }),
                  IconButton(key: const Key('history-button'), style: white,
                      icon: Badge(isLabelVisible: _openThreats > 0, label: Text('$_openThreats'), child: const Icon(Icons.history)),
                      tooltip: _openThreats > 0 ? l.threatHistoryOpen(_openThreats) : l.threatHistory,
                      onPressed: () async { await _open(ThreatsScreen(api: widget.api)); _loadThreatCount(); }),
                  // 5 buttons squeezed the name into three lines (device 2026-11-29): Settings + Log out in a menu
                  PopupMenuButton<String>(
                    key: const Key('more-button'), tooltip: l.moreMenu, iconColor: Colors.white,
                    onSelected: (v) async {
                      if (v == 'settings') { _open(SettingsScreen(engine: engine)); return; }
                      await (widget.api ?? ApiClient.instance).logout(); await appAuth?.signOut();
                      await NativeBridge.clearBackgroundSession().catchError((_) {}); widget.onLogout();
                    },
                    itemBuilder: (c) => [
                      PopupMenuItem(value: 'settings', child: ListTile(leading: const Icon(Icons.tune), title: Text(l.linkSettings), contentPadding: EdgeInsets.zero)),
                      PopupMenuItem(value: 'logout', child: ListTile(leading: const Icon(Icons.logout), title: Text(l.logOut), contentPadding: EdgeInsets.zero)),
                    ],
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  // every permission in one place: count + one tap to the permissions page
                  if (_perms != null)
                    PermissionSummaryCard(
                      allowed: Permissions.count(_perms!).allowed, total: Permissions.count(_perms!).total,
                      onTap: () async { await _open(const PermissionsScreen()); _refreshPerms(); },
                    ),
                  if (st.values.contains('ERROR') || st['offline'] == '1')
                    NoticeCard(cardKey: const Key('offline-banner'), icon: Icons.cloud_off_rounded, tone: Tone.info,
                        title: l.offlineTitle,
                        // offline-first: saved answers on screen - say from when, and that the rest catches up by itself
                        body: engine.offlineSince == null ? l.offlineBody
                            : l.offlineSavedBody(TimeOfDay.fromDateTime(engine.offlineSince!).format(context))),


                  SectionTitle(l.homeQuick),
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(child: QuickAction(icon: Icons.mark_chat_read_rounded, feature: Feature.message, label: l.msgDashTile,
                        onTap: () => _open(CheckMessageScreen(api: widget.api)))),
                    const SizedBox(width: 12),
                    Expanded(child: QuickAction(actionKey: const Key('safe-tile'), icon: Icons.health_and_safety_rounded, feature: Feature.scam,
                        label: l.safeTileTitle, onTap: () => _open(SafetyScreen(api: widget.api)))),
                  ]),
                  const SizedBox(height: 12),
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(child: QuickAction(icon: Icons.healing_rounded, feature: Feature.account, label: l.homeScammed,
                        onTap: () => _open(const RecoveryKitScreen()))),
                    const SizedBox(width: 12),
                    Expanded(child: QuickAction(icon: Icons.school_rounded, feature: Feature.device, label: l.safeDrillsTitle,
                        onTap: () => _open(const DrillsScreen()))),
                  ]),

                  // ---- group 1: the shields that run all the time
                  GroupCard(icon: Icons.shield_rounded, feature: Feature.web, title: l.homeStatus, subtitle: l.homeStatusSub, children: [
                    _forwardingTile(st['forwarding']),
                    FeatureTile(
                      icon: _vpnOn ? Icons.vpn_lock_rounded : Icons.vpn_lock_outlined, feature: Feature.web,
                      title: l.vpnTitle,
                      status: _vpnState == 'PRIVATE_DNS' ? l.vpnTilePrivateDns : _vpnOn ? l.vpnTileOn : l.vpnTileOff,
                      tone: _vpnState == 'PRIVATE_DNS' ? Tone.warn : _vpnOn ? Tone.safe : Tone.danger,
                      trailingIcon: Icons.chevron_right_rounded,
                      onTap: () async { await Navigator.push(context, MaterialPageRoute(builder: (_) => const VpnStateScreen())); _refreshPerms(); },
                    ),
                    const BlockedForYouTile(), // owner request 2026-12-03: what FraudShield did for you today -> every block
                    // owner request 2026-12-05: tap = how link checks work, "open after a warning", trusted chats
                    _tile(Icons.link_rounded, Feature.web, l.linkProtection, _notifAccess ? l.statusOn : l.statusOff, bad: !_notifAccess, opens: true,
                        onTap: () async { await _open(const LinkTrustScreen()); _refreshPerms(); }),
                    const LinkTrustTile(),
                    _tile(Icons.insert_drive_file_rounded, Feature.files, l.fileProtection, _filesAccess ? l.statusOn : l.statusOff, bad: !_filesAccess, opens: true,
                        onTap: () => _open(const AppGuardScreen())), // owner 2026-12-01: what was blocked + settings
                  ]),

                  // ---- group 2: the phone itself
                  GroupCard(icon: Icons.smartphone_rounded, feature: Feature.apps, title: l.homeGroupPhone, subtitle: l.homeGroupPhoneSub, children: [
                    FeatureTile( // who can read SMS / OTPs, control the screen, remote-control the phone -> stop it
                      tileKey: const Key('access-tile'),
                      icon: Icons.admin_panel_settings_rounded, feature: Feature.device, title: l.accTitle, status: l.accTileSub,
                      tone: Tone.info, trailingIcon: Icons.chevron_right_rounded,
                      onTap: () => _open(const PhoneAccessScreen()),
                    ),
                    FeatureTile(
                      icon: Icons.ads_click_rounded, feature: Feature.apps, title: l.riskyApps, status: _appsText(st['apps']),
                      tone: (st['apps'] ?? '').contains('risky') ? Tone.danger : st['apps'] == 'OK' ? Tone.safe : Tone.neutral,
                      trailingIcon: Icons.chevron_right_rounded,
                      onTap: () => _open(RiskyAppsScreen(engine: engine)),
                    ),
                    _tile(Icons.phonelink_lock_rounded, Feature.device, l.cloneRemote, _cloneText(st['clone']), onTap: engine.checkDevice,
                        bad: (st['clone'] ?? '').startsWith('RISK')),
                    const AppGuardTile(), // blocked app files, apps without internet, "Install unknown apps"
                    const LeftoverTile(), // 17.x
                    FeatureTile( // 20.7 the last 7 days in plain sentences
                      tileKey: const Key('weekly-tile'),
                      icon: Icons.insights_rounded, feature: Feature.history, title: l.weekTitle, status: l.weekTileSub,
                      tone: Tone.info, trailingIcon: Icons.chevron_right_rounded,
                      onTap: () => _open(const WeeklyReportScreen()),
                    ),
                  ]),

                  // ---- group 3: calls and SMS
                  GroupCard(icon: Icons.call_rounded, feature: Feature.call, title: l.homeGroupCalls, subtitle: l.homeGroupCallsSub, children: [
                    CallGuardTile(api: widget.api), // 16.x
                    FeatureTile(icon: Icons.forward_to_inbox_rounded, feature: Feature.message, title: l.smsForwarding, status: l.smsForwardingSub,
                        trailingIcon: Icons.chevron_right_rounded, onTap: () => _open(const SmsForwardingScreen())),
                    FeatureTile(icon: Icons.manage_search_rounded, feature: Feature.history, title: l.smsReaders, status: l.smsReadersSub,
                        trailingIcon: Icons.chevron_right_rounded, onTap: () => _open(const SmsAuditScreen())),
                  ]),

                  // ---- group 4: accounts
                  GroupCard(icon: Icons.lock_person_rounded, feature: Feature.account, title: l.accountSecurity, subtitle: l.homeAccountSub, children: [
                    FeatureTile(icon: Icons.chat_rounded, feature: Feature.account, title: l.secureWhatsApp, status: l.secureWhatsAppSub,
                        trailingIcon: Icons.chevron_right_rounded, onTap: () => _openWizard('whatsapp')),
                    FeatureTile(icon: Icons.send_rounded, feature: Feature.web, title: l.secureTelegram, status: l.secureTelegramSub,
                        trailingIcon: Icons.chevron_right_rounded, onTap: () => _openWizard('telegram')),
                  ]),
                ]),
              ),
            ]));
          },
        ),
          // brand strip behind the status bar: scrolled cards never show through it (white icons stay readable)
          Positioned(top: 0, left: 0, right: 0, height: MediaQuery.paddingOf(context).top,
              child: const IgnorePointer(child: DecoratedBox(decoration: BoxDecoration(gradient: AppColors.brandGradient)))),
        ]),
      ),
    );
  }

  String _appsText(String? s) {
    final l = context.l10n;
    if (s == null) return l.checking;
    if (s == 'ERROR') return l.couldntCheck;
    if (s == 'OK') return l.statusOk;
    final m = RegExp(r'^(\d+) risky$').firstMatch(s);
    return m != null ? l.appsRisky(m.group(1)!) : s;
  }

  /// engine codes -> words in the user's language
  String? _cloneText(String? s) {
    if (s == null || s == 'ERROR') return s;
    final l = context.l10n;
    if (s == 'OK') return l.statusOk;
    if (s.startsWith('RISK ')) return l.statusRisk(s.substring(5));
    return s;
  }

  /// Call-forwarding tile. When the app cannot query the carrier (or cannot understand the answer) it offers
  /// to open the dialer with the check code so the user can look themselves (3.6).
  Widget _forwardingTile(String? s) {
    final l = context.l10n;
    final v = s ?? l.checking;
    final canFallback = v == 'UNKNOWN' || v == 'UNAVAILABLE';
    final subtitle = switch (v) {
      'UNAVAILABLE' => l.fwdUnavailable,
      'UNKNOWN' => _unknownText(),
      'ACTIVE' => l.statusActive,
      'OFF' => l.statusOff,
      'WATCHING' => l.fwdWatching,
      _ => v,
    };
    final tone = v == 'ACTIVE' ? Tone.danger : v == 'OFF' || v == 'WATCHING' ? Tone.safe : (canFallback ? Tone.warn : Tone.neutral);
    final t = Theme.of(context);
    final style = t.textTheme.bodyMedium?.copyWith(color: tone.fg(context), fontWeight: FontWeight.w500);
    return FeatureTile(
      icon: Icons.phone_forwarded_rounded, feature: Feature.call,
      title: l.callForwarding, tone: tone,
      // 8.12: the fallback button goes under the text (not in `trailing`) so large text / Hindi never squeezes it
      // owner rule 2026-11-29: a check with no code sent - open the phone's own call settings ("Call forwarding")
      statusWidget: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(subtitle, style: style),
        Wrap(alignment: WrapAlignment.end, spacing: 4, children: [
          TextButton(key: const Key('fwd-settings'), onPressed: NativeBridge.openCallSettings, child: Text(l.fwdCheckInSettings)),
          if (canFallback) TextButton(onPressed: engine.dialForwardingCheck, child: Text(l.checkManually)),
        ]),
      ]),
      onTap: engine.checkCallForwarding,
      onLongPress: _captureReplies,
      trailingIcon: canFallback ? null : Icons.refresh_rounded,
    );
  }

  /// 3.4: long-press the call forwarding tile -> the four carrier replies (numbers masked) ready to copy.
  Future<void> _captureReplies() async {
    final rows = await engine.captureCarrierReplies();
    final text = const JsonEncoder.withIndent('  ').convert(rows);
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(context.l10n.carrierReplies),
        content: SingleChildScrollView(child: SelectableText(context.l10n.carrierRepliesBody(text))),
        actions: [
          TextButton(onPressed: () { Clipboard.setData(ClipboardData(text: text)); Navigator.pop(c); }, child: Text(context.l10n.copy)),
          TextButton(onPressed: () => Navigator.pop(c), child: Text(context.l10n.close)),
        ],
      ),
    );
  }

  String _unknownText() {
    final said = engine.unrecognisedAnswer.value?.trim();
    if (said == null || said.isEmpty) return context.l10n.fwdUnknown;
    final shown = said.length > 140 ? '${said.substring(0, 140)}...' : said;
    return context.l10n.fwdCarrierSaid(shown);
  }

  Widget _tile(IconData i, Feature f, String t, String? s, {VoidCallback? onTap, bool bad = false, bool opens = false}) {
    final v = s == 'ERROR' ? context.l10n.couldntCheck : s ?? context.l10n.checking;
    final known = s != null && s != 'ERROR';
    return FeatureTile(
      icon: i, feature: f, title: t, status: v,
      tone: !known ? Tone.neutral : (bad ? Tone.danger : Tone.safe),
      onTap: onTap, trailingIcon: onTap == null ? null : opens ? Icons.chevron_right_rounded : Icons.refresh_rounded,
    );
  }
}
