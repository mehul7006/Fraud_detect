import 'dart:convert';

import 'api_client.dart';
import 'call_guard.dart';
import 'native_bridge.dart';
import 'permissions.dart';

/// 20.7: the last 7 days in numbers, from what is already on the phone (VPN blocks, block stats, call log, permissions)
/// plus the threat history on the server. Every source is optional: one failing source never hides the others.
class WeeklyReport {
  final int fakeSites, trackers, ads, malware, calls, threats, openThreats, protectionsOff;
  /// review 20.7: the phone keeps only the last 50 blocked fake sites - "at least" when the week filled that list
  final bool sitesCapped;
  final List<String> topSites; // fake sites blocked (domains), newest first, max 3
  final bool serverOk;
  const WeeklyReport({this.fakeSites = 0, this.trackers = 0, this.ads = 0, this.malware = 0, this.calls = 0, this.threats = 0,
      this.openThreats = 0, this.protectionsOff = 0, this.topSites = const [], this.serverOk = true, this.sitesCapped = false});
  static const recentCap = 50;

  static const window = Duration(days: 7);

  /// Pure: builds the report from the raw sources (tested without a phone).
  static WeeklyReport from({
    required DateTime now,
    List<Map> recentBlocks = const [],
    Map<String, dynamic>? blockStats,
    List<Map<String, dynamic>> callLog = const [],
    List<dynamic>? threats,
    Map<String, dynamic>? threatSummary,
    List<PermItem> perms = const [],
  }) {
    final since = now.subtract(window).millisecondsSinceEpoch;
    final sites = recentBlocks.where((b) => ((b['at'] as num?) ?? 0) >= since).toList()
      ..sort((a, b) => ((b['at'] as num?) ?? 0).compareTo((a['at'] as num?) ?? 0));
    final byCat = Map<String, dynamic>.from((blockStats?['byCategory'] as Map?) ?? const {});
    final weekThreats = (threats ?? const []).whereType<Map>().where((t) {
      final d = DateTime.tryParse('${t['createdAt']}');
      return d != null && d.millisecondsSinceEpoch >= since;
    }).length;
    return WeeklyReport(
      // distinct sites: the same site blocked again a minute later is still one site (review 20.7)
      fakeSites: sites.map((b) => '${b['domain']}').where((d) => d.isNotEmpty).toSet().length,
      sitesCapped: recentBlocks.length >= recentCap && sites.length >= recentBlocks.length,
      topSites: sites.map((b) => '${b['domain']}').where((d) => d.isNotEmpty).toSet().take(3).toList(),
      trackers: (byCat['trackers'] as num?)?.toInt() ?? 0,
      ads: (byCat['ads'] as num?)?.toInt() ?? 0,
      malware: (byCat['malware'] as num?)?.toInt() ?? 0,
      calls: callLog.where((c) => c['undone'] != true && ((c['at'] as num?) ?? 0) >= since).length,
      threats: weekThreats,
      openThreats: (threatSummary?['open'] as num?)?.toInt() ?? 0,
      protectionsOff: Permissions.count(perms).pending,
      serverOk: threats != null,
    );
  }

  /// Reads every source on the phone (+ the server), each one on its own.
  static Future<WeeklyReport> load({ApiClient? api}) async {
    final a = api ?? ApiClient.instance;
    Future<T?> safe<T>(Future<T> Function() f) async { try { return await f(); } catch (_) { return null; } }
    final vpn = await safe(NativeBridge.vpnStatus);
    List<Map> blocks = const [];
    try { blocks = (jsonDecode((vpn?['recentBlocks'] as String?) ?? '[]') as List).cast<Map>(); } catch (_) {}
    return from(
      now: DateTime.now(),
      recentBlocks: blocks,
      blockStats: await safe(() => NativeBridge.blockStats(7)),
      callLog: await safe(() => CallGuardNative.log(days: 7)) ?? const [],
      threats: await safe(a.threats),
      threatSummary: await safe(a.threatSummary),
      perms: await safe(Permissions.load) ?? const [],
    );
  }
}
