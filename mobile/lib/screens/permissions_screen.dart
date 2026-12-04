import 'package:flutter/material.dart';

import '../core/native_bridge.dart';
import '../core/permissions.dart';
import '../l10n/l10n.dart';
import '../ui/components.dart';
import '../ui/theme.dart';
import 'vpn_state_screen.dart';

/// Every permission in one place: how many are allowed, which still need the user's OK, and one tap to the exact
/// Android page (or the system dialog) where it is switched on. Re-checks itself whenever the user comes back.
class PermissionsScreen extends StatefulWidget {
  const PermissionsScreen({super.key});
  @override
  State<PermissionsScreen> createState() => _PermissionsScreenState();
}

class _PermissionsScreenState extends State<PermissionsScreen> with WidgetsBindingObserver {
  List<PermItem>? _items;
  // "Allow all" run: items tried in this run, the one whose page / dialog is open now, step counter
  bool _guided = false;
  final Set<String> _tried = {};
  String? _awaiting;
  int _step = 0, _steps = 0;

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
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s != AppLifecycleState.resumed) return;
    if (_guided && _awaiting != null) {
      _afterStep(); // back from a page / dialog of "Allow all": next one
    } else {
      _load(); // back from Settings: show the new state at once
    }
  }

  /// Owner request 2026-12-04: one tap walks through everything still off. Android lets no app switch these on by
  /// itself - so FraudShield opens each one in turn and the user only taps Allow / flips the switch.
  Future<void> _allowAll() async {
    final items = _items ?? await Permissions.load();
    if (!mounted) return;
    final pending = <PermItem>[]; // still off, in the order they will be opened
    for (var p = nextGuided(items, const {}); p != null; p = nextGuided(items, {for (final x in pending) x.id})) {
      pending.add(p);
    }
    // owner request 2026-12-04: one pop-up with everything ticked and ONE Allow - untick what you don't want
    final chosen = await showModalBottomSheet<Set<String>>(context: context, isScrollControlled: true, showDragHandle: true,
        builder: (_) => _AllowAllSheet(items: pending));
    if (chosen == null || chosen.isEmpty || !mounted) return;
    _tried..clear()..addAll(pending.map((p) => p.id).where((id) => !chosen.contains(id))); // unticked: skipped
    _steps = chosen.length;
    _step = 0;
    setState(() => _guided = true);
    final asked = (await NativeBridge.permAskAll()).where(chosen.contains).toList(); // all pop-ups in ONE request
    _tried.addAll(asked);
    if (asked.isNotEmpty) {
      _step += asked.length;
      _awaiting = 'dialogs'; // Android's pop-ups are open; continue when the app comes back
    } else {
      await _next();
    }
  }

  Future<void> _afterStep() async {
    final id = _awaiting;
    _awaiting = null;
    await _load();
    if (!mounted) return;
    final p = _items?.where((e) => e.id == id).firstOrNull;
    if (p != null && p.unknown) { // the maker keeps it private: one "Yes, done" instead of finding the button later
      final l = context.l10n;
      final yes = await showDialog<bool>(context: context, builder: (c) => AlertDialog(
            content: Text(l.permDidYou(p.title(l))),
            actions: [
              TextButton(key: const Key('perm-guided-notnow'), onPressed: () => Navigator.pop(c, false), child: Text(l.permNotNow)),
              FilledButton(key: const Key('perm-guided-yes'), onPressed: () => Navigator.pop(c, true), child: Text(l.permYesDone)),
            ]));
      if (yes == true) { await NativeBridge.permConfirm(p.id); await _load(); }
    }
    await _next();
  }

  Future<void> _next() async {
    if (!mounted) return;
    final l = context.l10n;
    final p = nextGuided(_items ?? const [], _tried);
    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    if (p == null) {
      setState(() => _guided = false);
      messenger.showSnackBar(SnackBar(content: Text(l.permGuidedFinished)));
      return;
    }
    _tried.add(p.id);
    _step++;
    messenger.showSnackBar(SnackBar(duration: const Duration(seconds: 6),
        content: Text(l.permStep(_step.clamp(1, _steps), _steps, p.title(l)), key: const Key('perm-guided-step'))));
    if (p.kind == 'screen') { // VPN: its own explanation screen, then Android's dialog
      await Navigator.push(context, MaterialPageRoute(builder: (_) => const VpnStateScreen()));
      await _load();
      return _next();
    }
    _awaiting = p.id;
    final how = await NativeBridge.permOpen(p.id);
    if (how == 'none') { _awaiting = null; await _next(); } // nothing to open on this Android version
  }

  Future<void> _load() async {
    final items = await Permissions.load();
    if (mounted) setState(() => _items = items);
  }

  Future<void> _open(PermItem p) async {
    if (p.kind == 'screen') { // VPN: its own consent screen explains it before Android's dialog
      await Navigator.push(context, MaterialPageRoute(builder: (_) => const VpnStateScreen()));
    } else {
      await NativeBridge.permOpen(p.id);
    }
    await Future<void>.delayed(const Duration(milliseconds: 400));
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final items = _items;
    return Scaffold(
      appBar: AppBar(title: Text(l.permTitle)),
      body: items == null
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 32), children: [
                _summary(context, Permissions.count(items)),
                if (Permissions.count(items).pending > 0) _allowAllCard(context),
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 14, 4, 0),
                  child: Text(l.permIntro, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
                ),
                if (items.any((p) => !p.granted && !p.unknown))
                  GroupCard(icon: Icons.pending_actions_rounded, feature: Feature.cleaner, title: l.permNeedsOk, children: [
                    for (final p in items.where((p) => !p.granted && !p.unknown)) _row(context, p),
                  ]),
                if (items.any((p) => p.unknown))
                  GroupCard(icon: Icons.build_circle_rounded, feature: Feature.device, title: l.permByHand, children: [
                    for (final p in items.where((p) => p.unknown)) _row(context, p),
                  ]),
                if (items.any((p) => p.granted))
                  GroupCard(icon: Icons.verified_rounded, feature: Feature.account, title: l.permAllowed, children: [
                    for (final p in items.where((p) => p.granted)) _row(context, p),
                  ]),
              ]),
            ),
    );
  }

  Widget _allowAllCard(BuildContext context) {
    final l = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        FilledButton.icon(
          key: const Key('perm-allow-all'),
          style: FilledButton.styleFrom(minimumSize: const Size(48, 52)),
          onPressed: _guided ? null : _allowAll,
          icon: const Icon(Icons.done_all_rounded),
          label: Text(l.permAllowAll),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
          child: Text(l.permAllowAllHint, style: Theme.of(context).textTheme.bodySmall),
        ),
      ]),
    );
  }

  Widget _summary(BuildContext context, ({int allowed, int total, int pending}) c) {
    final l = context.l10n;
    final t = Theme.of(context).textTheme;
    final done = c.pending == 0;
    return Container(
      key: const Key('perm-summary-hero'),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: done ? Feature.account.gradient : AppColors.brandGradient,
        borderRadius: BorderRadius.circular(26),
        boxShadow: [BoxShadow(color: AppColors.violet.withValues(alpha: 0.25), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: Row(children: [
        ProtectionRing(on: c.allowed, total: c.total, size: 84),
        const SizedBox(width: 16),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l.permSummary(c.allowed, c.total), key: const Key('perm-count'),
              style: t.titleLarge?.copyWith(color: Colors.white)),
          const SizedBox(height: 4),
          Text(done ? l.permAllDone : l.permPending(c.pending), key: const Key('perm-pending'),
              style: t.bodyMedium?.copyWith(color: Colors.white)),
        ])),
      ]),
    );
  }

  Widget _row(BuildContext context, PermItem p) {
    final l = context.l10n;
    final t = Theme.of(context);
    final label = p.unknown ? l.permOpen : l.permAllow;
    return FeatureTile(
      tileKey: Key('perm-${p.id}'),
      icon: p.icon, feature: p.feature,
      title: p.title(l),
      statusWidget: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(p.why(l), style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant)),
        // the phone maker keeps this setting private: say so, so a "pending" item is never a mystery
        if (p.unknown) Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(l.permConfirmHint, style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant)),
        ),
        const SizedBox(height: 6),
        Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
          if (p.granted) Pill(p.confirmed ? l.permConfirmedByYou : l.permOn, tone: Tone.safe, icon: Icons.check_rounded),
          if (p.unknown)
            OutlinedButton.icon(
              key: Key('perm-confirm-${p.id}'),
              style: OutlinedButton.styleFrom(minimumSize: const Size(48, 48)),
              onPressed: () async { await NativeBridge.permConfirm(p.id); await _load(); },
              icon: const Icon(Icons.task_alt_rounded),
              label: Text(l.permConfirmDone),
            ),
          if (!p.granted && !p.required && !p.unknown) Pill(l.permOptional, tone: Tone.neutral),
          if (!p.granted)
            FilledButton.tonal(
              key: Key('perm-open-${p.id}'),
              style: FilledButton.styleFrom(minimumSize: const Size(48, 44)),
              onPressed: () => _open(p),
              child: Text(label),
            ),
        ]),
      ]),
      onTap: p.granted ? null : () => _open(p),
    );
  }
}

/// Home-screen summary: "9 of 11 allowed - 2 need your OK", tap to open the permissions page.
class PermissionSummaryCard extends StatelessWidget {
  final int allowed, total;
  final VoidCallback onTap;
  const PermissionSummaryCard({super.key, required this.allowed, required this.total, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final pending = total - allowed;
    return FeatureTile(
      tileKey: const Key('perm-summary'),
      icon: pending == 0 ? Icons.verified_user_rounded : Icons.admin_panel_settings_rounded,
      feature: pending == 0 ? Feature.account : Feature.cleaner,
      title: '${l.permTitle} - ${l.permSummary(allowed, total)}',
      status: pending == 0 ? l.permAllDone : l.permPending(pending),
      tone: pending == 0 ? Tone.safe : Tone.warn,
      trailingIcon: Icons.chevron_right_rounded,
      onTap: onTap,
    );
  }
}

/// "Allow all" pop-up: every permission still off, ticked; says which are a quick pop-up and which open a settings
/// page (Android lets only the user flip those). One Allow starts the walk-through with the ticked ones.
class _AllowAllSheet extends StatefulWidget {
  final List<PermItem> items;
  const _AllowAllSheet({required this.items});
  @override
  State<_AllowAllSheet> createState() => _AllowAllSheetState();
}

class _AllowAllSheetState extends State<_AllowAllSheet> {
  late final Set<String> _on = widget.items.map((p) => p.id).toSet();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context).textTheme;
    return SafeArea(child: ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.85),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(padding: const EdgeInsets.fromLTRB(20, 0, 20, 4), child: Text(l.permSheetTitle, style: t.titleLarge)),
        Padding(padding: const EdgeInsets.fromLTRB(20, 0, 20, 8), child: Text(l.permSheetIntro, style: t.bodyMedium)),
        Flexible(child: ListView(shrinkWrap: true, children: [
          for (final p in widget.items)
            CheckboxListTile(
              key: Key('perm-sheet-${p.id}'),
              value: _on.contains(p.id),
              onChanged: (v) => setState(() => v == true ? _on.add(p.id) : _on.remove(p.id)),
              secondary: Icon(p.icon),
              title: Text(p.title(l)),
              subtitle: Text(p.kind == 'dialog' || p.kind == 'screen' ? l.permSheetPopup : l.permSheetSettings),
            ),
        ])),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: FilledButton.icon(
            key: const Key('perm-sheet-allow'),
            style: FilledButton.styleFrom(minimumSize: const Size(48, 52)),
            onPressed: _on.isEmpty ? null : () => Navigator.pop(context, Set<String>.of(_on)),
            icon: const Icon(Icons.done_all_rounded),
            label: Text(l.permSheetAllow(_on.length)),
          ),
        ),
      ]),
    ));
  }
}
