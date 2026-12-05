import 'package:flutter/material.dart';

import '../core/api_client.dart';
import '../core/protection_engine.dart';
import '../l10n/l10n.dart';
import '../ui/components.dart';
import '../ui/theme.dart';
import 'app_guard_screen.dart';
import 'block_detail_screens.dart';
import 'blocked_calls_screen.dart';
import 'blocking_screen.dart';
import 'call_guard_settings_screen.dart';
import 'check_message_screen.dart';
import 'drills_screen.dart';
import 'guardian_screen.dart';
import 'leak_check_screen.dart';
import 'leftover_screen.dart';
import 'link_trust_screen.dart';
import 'notifications_screen.dart';
import 'permissions_screen.dart';
import 'phone_access_screen.dart';
import 'qr_scan_screen.dart';
import 'recovery_kit_screen.dart';
import 'risky_apps_screen.dart';
import 'safety_screen.dart';
import 'settings_screen.dart';
import 'sms_audit_screen.dart';
import 'sms_forwarding_screen.dart';
import 'takeover_wizard_screen.dart';
import 'threats_screen.dart';
import 'vpn_state_screen.dart';
import 'weekly_report_screen.dart';

/// One searchable feature or setting: its name and a short line in English and Hindi, the words people may type for it
/// (both languages, also everyday words like "otp", "upi", "speak"), and the page it opens.
class SearchEntry {
  final String en, hi, subEn, subHi;
  final List<String> words;
  final IconData icon;
  final Feature feature;
  final WidgetBuilder open;
  const SearchEntry(this.en, this.hi, this.subEn, this.subHi, this.words, this.icon, this.feature, this.open);

  /// 0 = no match. Every typed word must be found (in the name, the line or the search words); a hit in the name counts
  /// more, so the best page comes first.
  int score(String query) {
    final q = query.toLowerCase().trim();
    if (q.isEmpty) return 0;
    final name = '$en $hi'.toLowerCase();
    final all = '$name ${'$subEn $subHi'.toLowerCase()} ${words.join(' ').toLowerCase()}';
    var s = 0;
    for (final w in q.split(RegExp(r'\s+'))) {
      if (!all.contains(w)) return 0;
      s += name.contains(w) ? 3 : 1;
    }
    return s;
  }
}

/// Owner request 2026-11-29: the home screen's search - every feature and setting found by a word, one tap to open it.
List<SearchEntry> featureIndex({required ProtectionEngine engine, ApiClient? api}) => [
      SearchEntry('Fake-website protection', 'नकली वेबसाइट सुरक्षा', 'VPN, Private DNS, bank apps, pause', 'VPN, प्राइवेट DNS, बैंक ऐप, रोकें',
          ['vpn', 'website', 'site', 'link', 'dns', 'private dns', 'internet', 'bank app', 'pause', 'वेबसाइट', 'लिंक', 'इंटरनेट'],
          Icons.vpn_lock_rounded, Feature.web, (_) => const VpnStateScreen()),
      SearchEntry('Ad & tracker blocking', 'विज्ञापन और ट्रैकर ब्लॉक', 'Block ads, trackers and malware sites', 'विज्ञापन, ट्रैकर, मैलवेयर रोकें',
          ['ads', 'ad', 'tracker', 'malware', 'block list', 'विज्ञापन'], Icons.block_rounded, Feature.web, (_) => const BlockingScreen()),
      SearchEntry('Blocking statistics', 'ब्लॉक आँकड़े', 'What was blocked, per app, with time and reason', 'हर ऐप में क्या रोका गया, कब और क्यों',
          ['stats', 'statistics', 'blocked', 'data saved', 'ads blocked', 'which app', 'history', 'timeline', 'आँकड़े', 'विज्ञापन'],
          Icons.bar_chart_rounded, Feature.web, (_) => const BlockingStatsScreen()),
      SearchEntry('Latest blocks (timeline)', 'हाल में रोके गए', 'Every block with its time: ads, trackers, fake sites',
          'हर रोक समय के साथ: विज्ञापन, ट्रैकर, नकली साइट', ['timeline', 'latest', 'recent', 'when', 'time', 'ads', 'tracker', 'समय'],
          Icons.timeline_rounded, Feature.web, (_) => const BlockTimelineScreen()),
      SearchEntry('Which apps contact which sites', 'कौन सा ऐप किस साइट से जुड़ता है', 'Internet use per app', 'हर ऐप का इंटरनेट',
          ['traffic', 'apps internet', 'top apps', 'data'], Icons.lan_rounded, Feature.web, (_) => const TopAppsScreen()),
      // owner request 2026-12-05: easy to find - "trusted", a WhatsApp number, "open link", "allow link" ...
      SearchEntry('Trusted chats', 'भरोसेमंद चैट', 'Links and files from family and friends are not flagged',
          'परिवार और दोस्तों के लिंक और फ़ाइलें नहीं रोकी जातीं',
          ['trusted', 'trust', 'chat', 'whatsapp number', 'telegram channel', 'group', 'friend', 'family', 'allow', 'file', 'pdf', 'apk',
            'भरोसा', 'भरोसेमंद', 'चैट', 'दोस्त', 'परिवार'],
          Icons.forum_rounded, Feature.message, (_) => const LinkTrustScreen()),
      SearchEntry('Open suspicious links after a warning', 'चेतावनी के बाद संदिग्ध लिंक खोलें', 'Blocked, or "Open anyway" after you confirm',
          'रोके जाएँ, या पुष्टि के बाद "फिर भी खोलें"',
          ['open link', 'open anyway', 'allow link', 'suspicious', 'blocked site', 'unblock', 'link', 'संदिग्ध', 'लिंक', 'खोलें'],
          Icons.link_rounded, Feature.web, (_) => const LinkTrustScreen()),
      SearchEntry('Call guard', 'कॉल गार्ड', 'Block scam calls, blocked numbers, trusted numbers', 'ठगी वाली कॉल रोकें, ब्लॉक / भरोसेमंद नंबर',
          ['call', 'calls', 'spam', 'block number', 'unknown caller', 'caller id', 'कॉल', 'नंबर', 'स्पैम'],
          Icons.phone_locked_rounded, Feature.call, (_) => const CallGuardSettingsScreen()),
      SearchEntry('Call Shield (auto cut)', 'कॉल शील्ड (अपने-आप कॉल काटे)', 'Cut a scam call: OTP, AnyDesk, UPI app, Gallery; speak the warning',
          'ठगी वाली कॉल काटे: OTP, AnyDesk, UPI ऐप, गैलरी; चेतावनी बोलकर सुनाएँ',
          ['call', 'cut', 'hang up', 'otp', 'anydesk', 'remote', 'upi', 'gallery', 'camera', 'whatsapp call', 'speak', 'voice', 'read aloud',
            'warning', 'कॉल', 'काटें', 'बोल', 'आवाज़'],
          Icons.phone_disabled_rounded, Feature.call, (_) => const CallGuardSettingsScreen()),
      SearchEntry('Blocked calls', 'रोकी गई कॉल', 'Calls FraudShield stopped; Not spam', 'FraudShield ने कौन सी कॉल रोकी',
          ['blocked calls', 'not spam', 'unblock', 'call log', 'कॉल'], Icons.phone_missed_rounded, Feature.call, (_) => BlockedCallsScreen(api: api)),
      SearchEntry('Call forwarding', 'कॉल फ़ॉरवर्डिंग', 'Your calls or OTPs going to someone else', 'आपकी कॉल / OTP किसी और को',
          ['forwarding', 'forward', 'divert', 'jio', '*401', '##21', 'फ़ॉरवर्ड'], Icons.phone_forwarded_rounded, Feature.call,
          (_) => const SmsForwardingScreen()),
      SearchEntry('SMS forwarding', 'SMS फ़ॉरवर्डिंग', 'Apps that could forward your SMS', 'जो ऐप आपके SMS आगे भेज सकते हैं',
          ['sms', 'message', 'forward sms', 'otp', 'मैसेज'], Icons.forward_to_inbox_rounded, Feature.message, (_) => const SmsForwardingScreen()),
      SearchEntry('Apps that can read my SMS', 'मेरे SMS पढ़ने वाले ऐप', 'Find OTP-stealing apps', 'OTP चुराने वाले ऐप ढूँढें',
          ['sms', 'otp', 'read sms', 'message', 'मैसेज'], Icons.manage_search_rounded, Feature.message, (_) => const SmsAuditScreen()),
      SearchEntry('Check a message', 'मैसेज जाँचें', 'Paste an SMS or WhatsApp message', 'SMS या WhatsApp मैसेज जाँचें',
          ['message', 'sms', 'whatsapp', 'scam message', 'text', 'मैसेज'], Icons.mark_chat_read_rounded, Feature.message,
          (_) => CheckMessageScreen(api: api)),
      SearchEntry('Who can access my phone', 'मेरा फ़ोन कौन चला सकता है', 'Apps that read SMS or control the screen', 'SMS पढ़ने या स्क्रीन चलाने वाले ऐप',
          ['access', 'accessibility', 'screen', 'sms', 'remote', 'control', 'स्क्रीन'], Icons.admin_panel_settings_rounded, Feature.apps,
          (_) => const PhoneAccessScreen()),
      SearchEntry('Risky / ad-spam apps', 'जोखिम वाले ऐप', 'Fake and dangerous apps, ignored apps', 'नकली और ख़तरनाक ऐप, अनदेखे ऐप',
          ['apps', 'app', 'risky', 'fake app', 'malware', 'virus', 'ignore', 'uninstall', 'ऐप'], Icons.ads_click_rounded, Feature.apps,
          (_) => RiskyAppsScreen(engine: engine)),
      SearchEntry('Blocked apps & files', 'रोके गए ऐप और फ़ाइलें', 'APK files from chats, apps without internet, Install unknown apps',
          'चैट से आई APK फ़ाइलें, बिना इंटरनेट वाले ऐप, अज्ञात ऐप इंस्टॉल',
          ['apk', 'app file', 'blocked', 'quarantine', 'install', 'unknown apps', 'sideload', 'internet', 'allow internet', 'restore',
            'whatsapp file', 'virus', 'malware', 'uninstall', 'ऐप फ़ाइल', 'इंस्टॉल', 'इंटरनेट'],
          Icons.gpp_maybe_rounded, Feature.files, (_) => const AppGuardScreen()),
      SearchEntry('Leftover files', 'बची हुई फ़ाइलें', 'Files removed apps left; old installers', 'हटाए गए ऐप की बची फ़ाइलें; पुराने इंस्टॉलर',
          ['files', 'storage', 'leftover', 'apk', 'installer', 'clean', 'फ़ाइल'], Icons.cleaning_services_rounded, Feature.files,
          (_) => const LeftoverScreen()),
      SearchEntry('Scan a QR before paying', 'पेमेंट से पहले QR जाँचें', 'Camera or a QR picture', 'कैमरा या QR की फ़ोटो',
          ['qr', 'scan', 'upi', 'pay', 'payment', 'camera', 'picture', 'image', 'पेमेंट'], Icons.qr_code_scanner_rounded, Feature.web,
          (_) => QrScanScreen(api: api)),
      SearchEntry('Check a UPI ID', 'UPI ID जाँचें', 'Before you pay or accept a request', 'पेमेंट से पहले',
          ['upi', 'pay', 'vpa', 'collect', 'refund', 'पेमेंट'], Icons.currency_rupee_rounded, Feature.web, (_) => UpiCheckScreen(api: api)),
      SearchEntry('Customer care number check', 'कस्टमर केयर नंबर जाँचें', 'Is this helpline real?', 'क्या यह हेल्पलाइन असली है?',
          ['customer care', 'helpline', 'number', 'care', 'हेल्पलाइन'], Icons.support_agent_rounded, Feature.call, (_) => CareNumberScreen(api: api)),
      SearchEntry('Has my password leaked?', 'क्या मेरा पासवर्ड लीक हुआ?', 'Checked without sending your password', 'पासवर्ड भेजे बिना जाँच',
          ['password', 'leak', 'hacked', 'पासवर्ड'], Icons.password_rounded, Feature.account, (_) => const LeakCheckScreen()),
      SearchEntry('Secure WhatsApp', 'WhatsApp सुरक्षित करें', 'Log out other devices, two-step PIN', 'बाक़ी डिवाइस लॉग आउट, दो-चरण PIN',
          ['whatsapp', 'account', 'hacked', 'otp', 'pin'], Icons.chat_rounded, Feature.account,
          (_) => TakeoverWizardScreen(app: 'whatsapp', api: api)),
      SearchEntry('Secure Telegram', 'Telegram सुरक्षित करें', 'Log out other devices, password', 'बाक़ी डिवाइस लॉग आउट, पासवर्ड',
          ['telegram', 'account', 'hacked'], Icons.send_rounded, Feature.account, (_) => TakeoverWizardScreen(app: 'telegram', api: api)),
      SearchEntry('Guardian (family alerts)', 'अभिभावक (परिवार को अलर्ट)', 'A family member gets an alert when a scam is stopped',
          'ठगी रुकने पर परिवार के सदस्य को अलर्ट', ['guardian', 'family', 'parent', 'papa', 'mummy', 'invite code', 'परिवार', 'अभिभावक'],
          Icons.family_restroom_rounded, Feature.account, (_) => GuardianScreen(api: api)),
      SearchEntry('I was scammed - recovery kit', 'मेरे साथ ठगी हुई - रिकवरी किट', '1930, cybercrime.gov.in, block your bank card',
          '1930, cybercrime.gov.in, बैंक कार्ड ब्लॉक', ['scammed', 'lost money', '1930', 'cybercrime', 'police', 'complaint', 'block card', 'ठगी', 'पैसे'],
          Icons.healing_rounded, Feature.account, (_) => const RecoveryKitScreen()),
      SearchEntry('Scam help', 'ठगी में मदद', 'All safety tools in one place', 'सारे सुरक्षा टूल एक जगह',
          ['help', 'safety', 'tools', 'मदद'], Icons.health_and_safety_rounded, Feature.scam, (_) => SafetyScreen(api: api)),
      SearchEntry('Live scam guard', 'लाइव ठगी गार्ड', 'Warns during a call + remote app + bank app', 'कॉल + रिमोट ऐप + बैंक ऐप पर चेतावनी',
          ['live', 'scam', 'guard', 'warning', 'speak', 'voice'], Icons.shield_moon_rounded, Feature.scam, (_) => const ScamGuardScreen()),
      SearchEntry('Scam drills (practice)', 'ठगी अभ्यास', 'Practise spotting scams', 'ठगी पहचानने का अभ्यास',
          ['drill', 'practice', 'learn', 'quiz', 'अभ्यास'], Icons.school_rounded, Feature.scam, (_) => const DrillsScreen()),
      SearchEntry('Notifications (last 36 hours)', 'सूचनाएँ (पिछले 36 घंटे)', 'Everything FraudShield told you', 'FraudShield ने जो भी बताया',
          ['notification', 'alerts', 'inbox', 'सूचना'], Icons.notifications_rounded, Feature.history, (_) => const NotificationsScreen()),
      SearchEntry('Threat history', 'ख़तरों का इतिहास', 'Every threat FraudShield found', 'FraudShield को मिले सारे ख़तरे',
          ['history', 'threats', 'log', 'इतिहास'], Icons.history_rounded, Feature.history, (_) => ThreatsScreen(api: api)),
      SearchEntry('Your week with FraudShield', 'FraudShield के साथ आपका हफ़्ता', 'What was stopped in the last 7 days', 'पिछले 7 दिनों में क्या रोका',
          ['week', 'report', 'weekly', 'हफ़्ता'], Icons.insights_rounded, Feature.history, (_) => const WeeklyReportScreen()),
      SearchEntry('Permissions', 'अनुमतियाँ', 'Everything FraudShield needs, one tap each', 'FraudShield को क्या चाहिए',
          ['permission', 'allow', 'battery', 'autostart', 'notification access', 'अनुमति', 'बैटरी'], Icons.verified_user_rounded, Feature.device,
          (_) => const PermissionsScreen()),
      SearchEntry('Settings', 'सेटिंग', 'Language, link checks, trusted sites, privacy', 'भाषा, लिंक जाँच, भरोसेमंद साइट, प्राइवेसी',
          ['settings', 'language', 'hindi', 'english', 'trusted', 'privacy', 'delete account', 'सेटिंग', 'भाषा'], Icons.tune_rounded, Feature.device,
          (_) => SettingsScreen(engine: engine)),
    ];

class SearchScreen extends StatefulWidget {
  final List<SearchEntry> entries;
  const SearchScreen({super.key, required this.entries});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _q = TextEditingController();

  @override
  void dispose() { _q.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final hi = Localizations.localeOf(context).languageCode == 'hi';
    final q = _q.text;
    final hits = q.trim().isEmpty
        ? widget.entries
        : (widget.entries.where((e) => e.score(q) > 0).toList()..sort((a, b) => b.score(q).compareTo(a.score(q))));
    return Scaffold(
      appBar: AppBar(title: TextField(
        key: const Key('search-field'), controller: _q, autofocus: true, textInputAction: TextInputAction.search,
        decoration: InputDecoration(hintText: l.searchHint, border: InputBorder.none, filled: false),
        onChanged: (_) => setState(() {}),
      ), actions: [
        if (q.isNotEmpty) IconButton(tooltip: l.inboxClose, icon: const Icon(Icons.close_rounded), onPressed: () => setState(_q.clear)),
      ]),
      body: hits.isEmpty
          ? Center(child: Padding(padding: const EdgeInsets.all(24),
              child: Text(l.searchNothing(q.trim()), key: const Key('search-nothing'), textAlign: TextAlign.center)))
          : ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 32), children: [
              for (final e in hits)
                Card(child: ListTile(
                  key: Key('search-${e.en}'),
                  leading: FeatureIcon(e.icon, e.feature, size: 38),
                  title: Text(hi ? e.hi : e.en, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(hi ? e.subHi : e.subEn),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: e.open)),
                )),
            ]),
    );
  }
}
