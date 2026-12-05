import 'package:flutter/material.dart';

import '../core/inbox_kind.dart';
import '../core/native_bridge.dart';
import '../l10n/l10n.dart';
import '../ui/components.dart';
import '../ui/theme.dart';
import 'states.dart';

/// Owner request 2026-11-29: every notification FraudShield showed in the last 36 hours (guardian alerts, call cuts,
/// risky apps, blocked sites, forwarding ...), newest first. Kept on the phone only; opening this marks them read.
class NotificationsScreen extends StatefulWidget {
  /// injectable for widget tests: the saved notifications ({title, text, at})
  final Future<List<Map<String, dynamic>>> Function()? load;
  const NotificationsScreen({super.key, this.load});
  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late Future<List<Map<String, dynamic>>> _f = _load();

  Future<List<Map<String, dynamic>>> _load() async {
    final l = await (widget.load ?? NativeBridge.inbox)();
    NativeBridge.inboxSeen().catchError((_) {});
    return l;
  }

  Future<void> _clear() async {
    await NativeBridge.inboxClear().catchError((_) {});
    if (mounted) setState(() { _f = _load(); });
  }

  static String _when(BuildContext c, int ms) {
    final d = DateTime.fromMillisecondsSinceEpoch(ms);
    final now = DateTime.now();
    final time = TimeOfDay.fromDateTime(d).format(c);
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(d.year, d.month, d.day);
    if (day == today) return time;
    final hi = Localizations.localeOf(c).languageCode == 'hi';
    return today.difference(day).inDays == 1 ? (hi ? 'कल $time' : 'Yesterday $time') : '${d.day}/${d.month} $time';
  }

  static InboxKind _kind(Map<String, dynamic> n) => inboxKindOf('${n['title']}', '${n['text']}', n['kind'] as String?);

  /// Icon and colour per kind (read from the notification's words - see inboxKindOf).
  static (IconData, Tone) _look(InboxKind k) => switch (k) {
        InboxKind.guardian => (Icons.family_restroom_rounded, Tone.danger),
        InboxKind.callEnded => (Icons.phone_disabled_rounded, Tone.danger),
        InboxKind.callWarning => (Icons.phone_in_talk_rounded, Tone.warn),
        InboxKind.callScreened => (Icons.phone_callback_rounded, Tone.info),
        InboxKind.fakeSite => (Icons.web_asset_off_rounded, Tone.danger),
        InboxKind.suspiciousSite => (Icons.link_off_rounded, Tone.warn),
        InboxKind.fakeSms => (Icons.sms_failed_rounded, Tone.danger),
        InboxKind.scamMessage => (Icons.mark_chat_unread_rounded, Tone.danger),
        InboxKind.dangerousApp => (Icons.gpp_bad_rounded, Tone.danger),
        InboxKind.appAccess => (Icons.admin_panel_settings_rounded, Tone.danger),
        InboxKind.adSpam => (Icons.campaign_rounded, Tone.warn),
        InboxKind.forwarding => (Icons.phone_forwarded_rounded, Tone.danger),
        InboxKind.dangerousFile => (Icons.insert_drive_file_rounded, Tone.warn),
        InboxKind.account => (Icons.lock_person_rounded, Tone.warn),
        InboxKind.sim => (Icons.sim_card_alert_rounded, Tone.danger),
        InboxKind.protection => (Icons.shield_outlined, Tone.warn),
        InboxKind.weekly => (Icons.insights_rounded, Tone.info),
        InboxKind.cleanup => (Icons.cleaning_services_rounded, Tone.info),
        InboxKind.other => (Icons.notifications_rounded, Tone.info),
      };

  static (String, String) _explain(BuildContext c, InboxKind k) {
    final l = c.l10n;
    return switch (k) {
      InboxKind.guardian => (l.inboxWhyGuardian, l.inboxTodoGuardian),
      InboxKind.callEnded => (l.inboxWhyCallEnded, l.inboxTodoCallEnded),
      InboxKind.callWarning => (l.inboxWhyCallWarning, l.inboxTodoCallWarning),
      InboxKind.callScreened => (l.inboxWhyCallScreened, l.inboxTodoCallScreened),
      InboxKind.fakeSite => (l.inboxWhyFakeSite, l.inboxTodoFakeSite),
      InboxKind.suspiciousSite => (l.inboxWhySuspiciousSite, l.inboxTodoSuspiciousSite),
      InboxKind.fakeSms => (l.inboxWhyFakeSms, l.inboxTodoFakeSms),
      InboxKind.scamMessage => (l.inboxWhyScamMessage, l.inboxTodoScamMessage),
      InboxKind.dangerousApp => (l.inboxWhyDangerousApp, l.inboxTodoDangerousApp),
      InboxKind.appAccess => (l.inboxWhyAppAccess, l.inboxTodoAppAccess),
      InboxKind.adSpam => (l.inboxWhyAdSpam, l.inboxTodoAdSpam),
      InboxKind.forwarding => (l.inboxWhyForwarding, l.inboxTodoForwarding),
      InboxKind.dangerousFile => (l.inboxWhyDangerousFile, l.inboxTodoDangerousFile),
      InboxKind.account => (l.inboxWhyAccount, l.inboxTodoAccount),
      InboxKind.sim => (l.inboxWhySim, l.inboxTodoSim),
      InboxKind.protection => (l.inboxWhyProtection, l.inboxTodoProtection),
      InboxKind.weekly => (l.inboxWhyWeekly, l.inboxTodoWeekly),
      InboxKind.cleanup => (l.inboxWhyCleanup, l.inboxTodoCleanup),
      InboxKind.other => (l.inboxWhyOther, l.inboxTodoOther),
    };
  }

  /// Owner request 2026-11-29: tap -> the full notification, why it was sent, what to do, and Remove.
  Future<void> _details(Map<String, dynamic> n) async {
    final title = '${n['title']}', text = '${n['text']}';
    final k = _kind(n);
    final (why, todo) = _explain(context, k);
    final l = context.l10n;
    final t = Theme.of(context);
    final remove = await showModalBottomSheet<bool>(
      context: context, isScrollControlled: true, showDragHandle: true,
      builder: (c) => SafeArea(child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(key: const Key('inbox-detail'), crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Icon(_look(k).$1, color: _look(k).$2.fg(c)), const SizedBox(width: 10),
            Expanded(child: Text(title, style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700))),
          ]),
          const SizedBox(height: 4),
          Text(_when(c, (n['at'] as num).toInt()), style: t.textTheme.bodySmall),
          if (text.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 12), child: SelectableText(text)),
          const SizedBox(height: 16),
          Text(l.inboxWhy, style: t.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(why, key: const Key('inbox-why')),
          const SizedBox(height: 14),
          Text(l.inboxTodo, style: t.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(todo),
          const SizedBox(height: 20),
          OutlinedButton.icon(key: const Key('inbox-remove'), onPressed: () => Navigator.pop(c, true),
              icon: const Icon(Icons.delete_outline_rounded), label: Text(l.inboxRemove)),
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.inboxClose)),
        ]),
      )),
    );
    if (remove == true) {
      await NativeBridge.inboxRemove((n['at'] as num).toInt(), title).catchError((_) {});
      if (mounted) setState(() { _f = _load(); });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l.inboxTitle), actions: [
        TextButton(key: const Key('inbox-clear'), onPressed: _clear, child: Text(l.inboxClear)),
      ]),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _f,
        builder: (c, s) {
          if (s.hasError) return EmptyState(icon: Icons.notifications_off_rounded, text: l.inboxEmpty);
          if (!s.hasData) return const Center(child: CircularProgressIndicator());
          final items = s.data!;
          if (items.isEmpty) return EmptyState(icon: Icons.notifications_none_rounded, text: l.inboxEmpty);
          return ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 32), children: [
            Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(l.inboxIntro, style: Theme.of(c).textTheme.bodySmall)),
            for (final n in items)
              Card(
                key: Key('inbox-${n['at']}'),
                child: ListTile(
                  onTap: () => _details(n),
                  leading: FeatureIcon(_look(_kind(n)).$1, Feature.history, size: 38),
                  title: Text('${n['title']}', style: TextStyle(fontWeight: FontWeight.w600,
                      color: _look(_kind(n)).$2.fg(c))),
                  subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    if ('${n['text']}'.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 2),
                        child: Text('${n['text']}', maxLines: 2, overflow: TextOverflow.ellipsis)),
                    Padding(padding: const EdgeInsets.only(top: 4),
                        child: Text(_when(c, (n['at'] as num).toInt()), style: Theme.of(c).textTheme.bodySmall)),
                  ]),
                  isThreeLine: true,
                ),
              ),
          ]);
        },
      ),
    );
  }
}
