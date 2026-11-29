import 'package:flutter/material.dart';

import '../core/weekly_report.dart';
import '../l10n/l10n.dart';
import '../ui/components.dart';
import '../ui/theme.dart';
import 'permissions_screen.dart';

/// 20.7: "Your week with FraudShield" - what was stopped in the last 7 days and what still needs the user.
class WeeklyReportScreen extends StatefulWidget {
  final Future<WeeklyReport> Function()? loader; // injectable for tests
  const WeeklyReportScreen({super.key, this.loader});
  @override
  State<WeeklyReportScreen> createState() => _WeeklyReportScreenState();
}

class _WeeklyReportScreenState extends State<WeeklyReportScreen> {
  late Future<WeeklyReport> _f = _load();
  Future<WeeklyReport> _load() => (widget.loader ?? WeeklyReport.load)();

  Widget _row(BuildContext context, Key key, IconData icon, Feature f, String text, {Tone tone = Tone.neutral}) => ListTile(
        key: key,
        leading: FeatureIcon(icon, f),
        title: Text(text),
        trailing: tone == Tone.neutral ? null : Icon(tone == Tone.safe ? Icons.check_circle_rounded : Icons.warning_rounded,
            color: tone.fg(context)),
      );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(),
      body: RefreshIndicator(
        onRefresh: () async { setState(() => _f = _load()); await _f.catchError((_) => const WeeklyReport()); },
        child: FutureBuilder<WeeklyReport>(
          future: _f,
          builder: (c, s) {
            final r = s.data;
            return ListView(padding: const EdgeInsets.fromLTRB(16, 0, 16, 32), children: [
              ScreenBanner(icon: Icons.insights_rounded, feature: Feature.history, title: l.weekTitle, subtitle: l.weekIntro),
              if (r == null)
                const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()))
              else ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 12, 4, 8),
                  child: Text(r.fakeSites + r.calls + r.trackers + r.ads + r.malware == 0 ? l.weekQuiet : l.weekStopped(r.fakeSites + r.calls),
                      key: const Key('week-headline'), style: Theme.of(context).textTheme.titleMedium),
                ),
                Card(child: Column(children: [
                  _row(context, const Key('week-sites'), Icons.gpp_bad_rounded, Feature.web,
                      r.sitesCapped ? l.weekSitesAtLeast(r.fakeSites) : l.weekSites(r.fakeSites),
                      tone: r.fakeSites > 0 ? Tone.safe : Tone.neutral),
                  if (r.topSites.isNotEmpty)
                    Padding(padding: const EdgeInsets.fromLTRB(72, 0, 16, 8),
                        child: Text(r.topSites.join(', '), style: Theme.of(context).textTheme.bodySmall)),
                  _row(context, const Key('week-calls'), Icons.phone_disabled_rounded, Feature.call, l.weekCalls(r.calls),
                      tone: r.calls > 0 ? Tone.safe : Tone.neutral),
                  _row(context, const Key('week-trackers'), Icons.visibility_off_rounded, Feature.apps, l.weekTrackers(r.trackers + r.ads)),
                  if (r.malware > 0) // review 20.7: the notification counted these too
                    _row(context, const Key('week-malware'), Icons.coronavirus_rounded, Feature.scam, l.weekMalware(r.malware), tone: Tone.safe),
                  _row(context, const Key('week-threats'), Icons.history_rounded, Feature.history,
                      r.serverOk ? l.weekThreats(r.threats, r.openThreats) : l.weekThreatsOffline,
                      tone: r.openThreats > 0 ? Tone.warn : Tone.neutral),
                ])),
                if (r.protectionsOff > 0)
                  NoticeCard(key: const Key('week-perms'), icon: Icons.shield_outlined, tone: Tone.warn,
                      title: l.weekPermsTitle(r.protectionsOff), body: l.weekPermsBody,
                      action: l.weekPermsFix,
                      onAction: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PermissionsScreen())))
                else
                  Card(key: const Key('week-all-on'), color: Tone.safe.bg(context),
                      child: ListTile(leading: Icon(Icons.verified_user_rounded, color: Tone.safe.fg(context)), title: Text(l.weekAllOn))),
              ],
            ]);
          },
        ),
      ),
    );
  }
}
