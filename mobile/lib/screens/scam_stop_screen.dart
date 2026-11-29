import 'package:flutter/material.dart';

import '../core/native_bridge.dart';
import '../core/safety.dart';
import '../core/settings_store.dart';
import '../l10n/l10n.dart';
import '../ui/theme.dart';
import 'recovery_kit_screen.dart';

/// 15.3: full-screen STOP warning (live scam in progress). Plain words, big buttons, read aloud in the app's language.
/// 15.8: if a guardian is set, one tap calls or messages them (the user taps Send - nothing goes automatically).
/// 21.10: which trick the STOP screen speaks to, and whether FraudShield already ended the call.
enum StopVariant { general, otp, remoteApp, digitalArrest, media }

class ScamStopScreen extends StatefulWidget {
  final bool critical;
  final bool speakOnOpen;
  final SettingsStore? settings;
  final StopVariant variant;
  final bool callEnded; // 21.10: Call Shield already ended / declined the call
  const ScamStopScreen({super.key, this.critical = true, this.speakOnOpen = true, this.settings,
      this.variant = StopVariant.general, this.callEnded = false});

  /// From the Call Shield event reason (CallCutLogic.Reason name).
  static StopVariant variantFor(String? reason) => switch (reason) {
        'OTP' => StopVariant.otp,
        'REMOTE_APP' => StopVariant.remoteApp,
        'MEDIA_ACCESS' => StopVariant.media, // Gallery / Files opened during the call
        'DIGITAL_ARREST' || 'DIGITAL_ARREST_MESSAGE' || 'UNKNOWN_VIDEO_CALL' => StopVariant.digitalArrest,
        _ => StopVariant.general,
      };

  @override
  State<ScamStopScreen> createState() => _ScamStopScreenState();
}

class _ScamStopScreenState extends State<ScamStopScreen> {
  ({String name, String phone})? _guardian;
  bool _noVoice = false;

  @override
  void initState() {
    super.initState();
    _loadGuardian();
    if (widget.speakOnOpen) WidgetsBinding.instance.addPostFrameCallback((_) => _speak());
  }

  Future<void> _loadGuardian() async {
    try {
      final g = await (widget.settings ?? SettingsStore()).emergencyContact().timeout(const Duration(seconds: 2));
      if (mounted) setState(() => _guardian = g);
    } catch (_) {/* a failed read never blocks the warning */}
  }

  String _headline(BuildContext c) {
    final l = c.l10n;
    if (widget.callEnded) return l.csEndedHeadline;
    if (widget.variant == StopVariant.digitalArrest) return l.csArrestHeadline;
    return widget.critical ? l.safeStopHeadline : l.safeStopWarnHeadline;
  }

  /// 21.10: the variant replaces the steps that matter for that trick; the rest stay the general advice.
  /// The opening sentence matches the situation (was the bank-scam sentence for every kind - device 2026-11-29).
  String _body(BuildContext context) {
    final l = context.l10n;
    return switch (widget.variant) {
      StopVariant.digitalArrest => l.stopArrestBody,
      StopVariant.otp => l.stopOtpBody,
      StopVariant.remoteApp => l.stopRemoteBody,
      StopVariant.media => l.stopMediaBody,
      StopVariant.general => l.safeStopBody,
    };
  }

  List<String> _steps(BuildContext c) {
    final l = c.l10n;
    return switch (widget.variant) {
      StopVariant.digitalArrest => [l.csArrestStep1, l.csArrestStep2, l.csArrestStep3, l.safeStopStep4],
      StopVariant.otp => [l.csOtpStep1, l.safeStopStep2, l.safeStopStep3, l.safeStopStep4],
      StopVariant.remoteApp => [l.csRemoteStep1, l.safeStopStep2, l.safeStopStep3, l.safeStopStep4],
      StopVariant.media => [l.stopMediaStep1, l.safeStopStep2, l.safeStopStep3, l.safeStopStep4],
      StopVariant.general => [l.safeStopStep1, l.safeStopStep2, l.safeStopStep3, l.safeStopStep4],
    };
  }

  String _spoken(BuildContext c) => [_headline(c), ..._steps(c)].join(' ');

  Future<void> _speak() async {
    if (!mounted) return;
    final lang = Localizations.localeOf(context).languageCode == 'hi' ? 'hi' : 'en';
    bool ok;
    try {
      ok = await SafetyNative.speak(_spoken(context), lang);
    } catch (_) {
      ok = false;
    }
    if (mounted && !ok) setState(() => _noVoice = true);
  }

  @override
  void dispose() {
    SafetyNative.stopSpeaking().catchError((_) {});
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context);
    final danger = Tone.danger.fg(context);
    final g = _guardian;
    var n = 0;
    Widget step(String text) {
      n++;
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 32, height: 32, alignment: Alignment.center,
            decoration: const BoxDecoration(gradient: AppColors.dangerGradient, shape: BoxShape.circle),
            child: Text('$n', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
          ),
          const SizedBox(width: 12),
          Expanded(child: Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Text(text, style: t.textTheme.titleMedium?.copyWith(fontSize: 18, fontWeight: FontWeight.w600)),
          )),
        ]),
      );
    }

    return PopScope(
      canPop: true,
      child: Scaffold(
        // the red header may sit under the status bar, the scrolled text must not (device 2026-11-29: text over the clock)
        body: SafeArea(top: true, bottom: false, child: ListView(padding: EdgeInsets.zero, children: [
          // unmistakable, calm: deep red hero, huge STOP
          Container(
            padding: EdgeInsets.fromLTRB(20, MediaQuery.paddingOf(context).top + 20, 20, 28),
            decoration: const BoxDecoration(
              gradient: AppColors.dangerGradient,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
            ),
            child: Column(children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.16), shape: BoxShape.circle),
                child: Icon(Icons.pan_tool_rounded, color: Colors.white, size: 56, semanticLabel: l.safeStopTitle),
              ),
              const SizedBox(height: 8),
              Text(l.safeStopTitle, key: const Key('stop-title'), textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 52, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: 2, height: 1.1)),
              const SizedBox(height: 6),
              Text(_headline(context), key: const Key('stop-headline'), textAlign: TextAlign.center,
                  style: t.textTheme.titleLarge?.copyWith(color: Colors.white)),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(_body(context), style: t.textTheme.bodyLarge),
                    const SizedBox(height: 16),
                    for (final s in _steps(context)) step(s),
                    if (_noVoice)
                      Text(l.safeNoVoice, key: const Key('stop-novoice'),
                          style: t.textTheme.bodyMedium?.copyWith(fontStyle: FontStyle.italic, color: t.colorScheme.onSurfaceVariant)),
                  ]),
                ),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                key: const Key('stop-1930'),
                style: FilledButton.styleFrom(backgroundColor: danger, foregroundColor: Theme.of(context).brightness == Brightness.dark ? AppColors.ink : Colors.white,
                    minimumSize: const Size.fromHeight(60)),
                onPressed: () => SafetyNative.dial('1930'),
                icon: const Icon(Icons.call_rounded), label: Text(l.safeCall1930, style: const TextStyle(fontSize: 18)),
              ),
            if (g != null) ...[
              const SizedBox(height: 8),
              FilledButton.tonalIcon(
                key: const Key('stop-call-guardian'),
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                onPressed: () => SafetyNative.dial(g.phone),
                icon: const Icon(Icons.family_restroom), label: Text(l.safeCallGuardian(g.name)),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                key: const Key('stop-tell-guardian'),
                onPressed: () => NativeBridge.composeSms(g.phone, l.safeGuardianSms),
                icon: const Icon(Icons.sms_outlined), label: Text(l.safeTellGuardian(g.name)),
              ),
            ],
              const SizedBox(height: 10),
              OutlinedButton.icon(key: const Key('stop-speak'), onPressed: _speak, icon: const Icon(Icons.volume_up_rounded), label: Text(l.safeStopSpeak)),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                key: const Key('stop-recovery'),
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RecoveryKitScreen())),
                icon: const Icon(Icons.healing_rounded), label: Text(l.safeOpenRecovery),
              ),
              const SizedBox(height: 6),
              TextButton(key: const Key('stop-close'), onPressed: () => Navigator.pop(context), child: Text(l.safeImSafe)),
            ]),
          ),
        ])),
      ),
    );
  }
}
