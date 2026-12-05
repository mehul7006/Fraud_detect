import 'package:fraudshield/core/auth_service.dart';
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fraudshield/core/api_client.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

http.Response jsonResponse(int status, Object body) =>
    http.Response(jsonEncode(body), status, headers: {'content-type': 'application/json'});

ApiClient apiWith(MockClientHandler h, {TokenStore? store}) =>
    ApiClient(client: MockClient(h), store: store ?? MemoryTokenStore(), baseUrl: 'http://test/api/v1');

/// Stands in for the Kotlin side (MainActivity). Records every call so tests can assert what the app asked Android to do.
class FakeNative {
  static const channel = MethodChannel('com.fraudshield.app/native');

  bool notifAccess = false, filesAccess = false, phone = false, notifPermission = true, usageAccess = true, fullScreen = true;
  bool permContacts = false, permCallLog = false, permBattery = false, permAutostartRow = true;
  /// a Xiaomi / Oppo / Vivo phone: battery "No restrictions" cannot be read, the user confirms it
  bool vendorPhone = false;
  /// "Display over other apps" (warning page over the browser for a blocked fake site)
  bool permOverlay = true;
  /// a site the VPN just blocked (BlockedSite.kt), taken once by the dashboard
  Map<String, String>? blockedSite;
  final permConfirmed = <String>{};
  // owner request 2026-12-05: Settings > Suspicious links / Trusted chats
  bool trustOpen = false;
  List<Map<String, String>> trustChats = [];
  List<Map<String, String>> trustRecent = [];
  Map<String, dynamic> vendorItem(String id) => permConfirmed.contains(id)
      ? {'granted': true, 'required': false, 'kind': 'page', 'confirmed': true}
      : {'granted': false, 'required': false, 'kind': 'page', 'unknown': true};
  /// 12.x VPN: what vpnStatus returns; vpnStart flips running (as Android does after the prompt).
  Map<String, dynamic> vpn = {'running': false, 'prepared': false, 'state': 'OFF', 'blockDoh': true, 'localOnly': false,
    'upstream': 'system', 'blocklistSize': 0, 'queries': 0, 'blocked': 0, 'recentBlocks': '[]'};
  List<Map<String, dynamic>> topApps = [];
  /// 18.x blocking: what blockSettings returns; the set/allow calls change it like AdBlocker.kt does.
  Map<String, dynamic> block = {'flavour': 'play', 'adsAvailable': false, 'categories': ['trackers', 'malware'], 'pausedUntil': 0,
    'allowedApps': <String>[], 'allowedSites': <String>[], 'brokeReports': '[]', 'listVersion': 0, 'listSize': 0};
  Map<String, dynamic> blockStats = {'total': 0, 'byCategory': {}, 'byApp': [], 'topDomains': [], 'estimatedBytesSaved': 0};
  bool blockSyncOk = true;
  Map<String, dynamic> blockCall(String m, Map<String, dynamic> a) {
    List<String> l(String k) => List<String>.from(block[k] as List);
    switch (m) {
      case 'blockSetCategory':
        final c = l('categories')..remove(a['category']);
        if (a['on'] == true && (a['category'] != 'ads' || block['adsAvailable'] == true)) c.add(a['category'] as String);
        block = {...block, 'categories': c};
      case 'blockPause':
        final min = (a['minutes'] as int?) ?? 0;
        block = {...block, 'pausedUntil': min <= 0 ? 0 : DateTime.now().millisecondsSinceEpoch + min * 60000};
      case 'blockAllowApp' || 'blockAppBroke':
        final p = l('allowedApps')..remove(a['package']);
        if (m == 'blockAppBroke' || a['allow'] == true) p.add(a['package'] as String);
        block = {...block, 'allowedApps': p};
      case 'blockAllowSite':
        final s = l('allowedSites')..remove(a['domain']);
        if (a['allow'] == true) s.add(a['domain'] as String);
        block = {...block, 'allowedSites': s};
    }
    return block;
  }
  /// 14.x on-device model stand-in: text -> {scam, category, categoryProbability, ms}
  Map<String, dynamic> Function(String) messageModel = (_) => {'scam': 0.02, 'category': 'BANK_KYC_BLOCK', 'categoryProbability': 0.1, 'ms': 1.0};
  /// 16.x call guard (CallGuardBridge.kt stand-in)
  Map<String, dynamic> callGuard = {'supported': true, 'sdk': 35, 'roleHeld': false, 'mode': 2, 'allow': <String>[],
    'block': <String>[], 'scamListSize': 0, 'scamListVersion': 0, 'rulesVersion': '2026-11-24.1',
    'contactsPermission': false, 'callLogPermission': false, 'counts': <String, int>{}};
  List<Map<String, dynamic>> callLog = [];
  bool callOpenLog = false;
  /// canonical form like CallNumbers.canonical for the numbers tests use: 10 digits -> +91, '+' kept, else null
  static String? canonicalNumber(String s) {
    final d = s.replaceAll(RegExp(r'[\s\-.()]'), '');
    if (RegExp(r'^\+\d{8,15}$').hasMatch(d)) return d;
    if (RegExp(r'^\d{10}$').hasMatch(d)) return '+91$d';
    if (RegExp(r'^0\d{10}$').hasMatch(d)) return '+91${d.substring(1)}';
    if (RegExp(r'^91\d{10}$').hasMatch(d)) return '+$d';
    return null;
  }
  /// 13.x app detail
  List<Map<String, dynamic>> appTrackers = [];
  Map<String, dynamic> appNetwork = {};
  Set<String> firewall = {};
  Set<String> installed = {};
  List<Map<String, dynamic>> apps = [];
  List<Map<String, String>> pendingEvents = [];
  /// 15.x live scam guard
  Map<String, dynamic> guardStatus = {'enabled': false, 'otpGuard': true, 'phoneState': false, 'callLog': false,
    'contacts': false, 'usageAccess': false, 'notificationAccess': true};
  bool speakOk = true;
  String? sharedText;
  List<Map<String, dynamic>> newFiles = [];
  Map<String, dynamic> deviceInfo = {
    'deviceId': 'dev1', 'model': 'Test', 'osVersion': 'Android 13', 'simHash': 's', 'fingerprint': 'f',
    'rooted': false, 'emulator': true, 'playProtectOn': true, 'remoteAppsInstalled': <String>[],
  };

  /// Carrier answer for a USSD code. Return 'NO_PERMISSION' / 'UNSUPPORTED' / 'ERROR:n' to simulate failures.
  String Function(String code) ussd = (_) => 'Call forwarding is not active';
  Object? Function()? ussdThrows;

  /// Android's unconditional-forwarding flag (CallForwardIndicator.kt); null = unknown.
  bool? forwardingIndicator;

  /// Called when the app runs ##002#.
  void Function()? onDisableForwarding;

  final calls = <MethodCall>[];

  int count(String method) => calls.where((c) => c.method == method).length;
  List<String> ussdCodes() =>
      calls.where((c) => c.method == 'checkCallForwarding').map((c) => (c.arguments as Map)['code'] as String).toList();

  void install() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      switch (call.method) {
        case 'permStatus':
          Map<String, dynamic> e(bool g, bool req, String kind) => {'granted': g, 'required': req, 'kind': kind};
          return {
            'notifications': e(notifPermission, true, 'dialog'),
            'fullScreen': e(fullScreen, true, 'page'),
            'notificationAccess': e(notifAccess, true, 'page'),
            'allFiles': e(filesAccess, true, 'page'),
            'phone': e(phone, true, 'dialog'),
            'vpn': e(vpn['prepared'] == true && vpn['running'] == true, true, 'screen'),
            'callScreening': e(callGuard['roleHeld'] == true, false, 'dialog'),
            'contacts': e(permContacts, false, 'dialog'),
            'callLog': e(permCallLog, false, 'dialog'),
            'usage': e(usageAccess, false, 'page'),
            // Xiaomi & co keep battery / autostart private: unknown until the user confirms (same as PermissionsChannel.kt)
            'battery': permBattery ? e(true, false, 'page') : vendorPhone ? vendorItem('battery') : e(false, false, 'page'),
            if (permAutostartRow) 'autostart': vendorItem('autostart'),
            'overlay': e(permOverlay, true, 'page'),
          };
        case 'takeBlockedSite':
          final s = blockedSite;
          blockedSite = null;
          return s;
        case 'permConfirm':
          final a = call.arguments as Map;
          if ((a['on'] as bool?) ?? true) { permConfirmed.add(a['id'] as String); } else { permConfirmed.remove(a['id']); }
          return null;
        case 'trustSettings':
          return {'openSuspicious': trustOpen, 'chats': trustChats, 'recent': trustRecent};
        case 'trustSetOpenSuspicious':
          trustOpen = (call.arguments as Map)['on'] == true;
          return {'openSuspicious': trustOpen, 'chats': trustChats, 'recent': trustRecent};
        case 'trustSetChats':
          trustChats = [for (final c in ((call.arguments as Map)['chats'] as List)) Map<String, String>.from(c as Map)];
          return {'openSuspicious': trustOpen, 'chats': trustChats, 'recent': trustRecent};
        case 'permAskAll': // "Allow all": the pop-up permissions in one request; the fake user taps Allow on each
          final asked = [if (!notifPermission) 'notifications', if (!phone) 'phone', if (!permContacts) 'contacts', if (!permCallLog) 'callLog'];
          notifPermission = phone = permContacts = permCallLog = true;
          return asked;
        case 'permOpen':
          return 'page';
        case 'hasNotificationAccess':
          return notifAccess;
        case 'hasAllFilesAccess':
          return filesAccess;
        case 'hasPhonePermission':
          return phone;
        case 'hasNotificationPermission':
          return notifPermission;
        case 'getDeviceInfo':
          return deviceInfo;
        case 'takeSharedText':
          final t = sharedText;
          sharedText = null;
          return t;
        case 'takePendingEvents':
          final e = pendingEvents;
          pendingEvents = [];
          return e;
        case 'scanNewFiles':
          return newFiles;
        case 'vpnStatus':
          return vpn;
        case 'vpnStart':
          vpn = {...vpn, 'running': true, 'prepared': true, 'state': 'ON'};
          return true;
        case 'vpnStop':
          vpn = {...vpn, 'running': false, 'state': 'OFF'};
          return true;
        case 'vpnSetOptions':
          final a = Map<String, dynamic>.from(call.arguments as Map);
          vpn = {...vpn, if (a.containsKey('localOnly')) 'localOnly': a['localOnly'], if (a.containsKey('blockDoh')) 'blockDoh': a['blockDoh'],
            if (a.containsKey('upstream')) 'upstream': a['upstream']};
          return true;
        case 'vpnTopApps':
          return topApps;
        case 'classifyMessage':
          return messageModel((call.arguments as Map)['text'] as String);
        case 'callGuardStatus':
          return callGuard;
        case 'callGuardRequestRole':
          callGuard = {...callGuard, 'roleHeld': true};
          return true;
        case 'callGuardSetMode':
          callGuard = {...callGuard, 'mode': (call.arguments as Map)['mode']};
          return true;
        case 'callGuardAllow':
        case 'callGuardNotSpam':
          final a = call.arguments as Map;
          final c = canonicalNumber(a['number'] as String);
          if (c == null) return null;
          final allow = {...(callGuard['allow'] as List).cast<String>()};
          if (a['allow'] == false) { allow.remove(c); } else { allow.add(c); }
          callGuard = {...callGuard, 'allow': allow.toList()};
          if (call.method == 'callGuardNotSpam') {
            callLog = [for (final r in callLog) r['number'] == c ? {...r, 'undone': true} : r];
          }
          return c;
        case 'callGuardBlock':
          return canonicalNumber((call.arguments as Map)['number'] as String);
        case 'callGuardLog':
          return callLog;
        case 'callGuardSync':
          return {'rules': true, 'numbers': true};
        case 'callGuardCheck':
          final n = (call.arguments as Map)['number'] as String;
          final c = canonicalNumber(n);
          final prot = c != null && (c.startsWith('+911600') || c.startsWith('+91140'));
          return {'canonical': c, 'protected': prot, 'rule': prot ? 'IN_1600_SERVICE' : null, 'label': null};
        case 'callGuardTakeOpenLog':
          final o = callOpenLog;
          callOpenLog = false;
          return o;
        case 'appTrackers':
          return appTrackers;
        case 'appNetwork':
          return appNetwork;
        case 'appFirewallList':
          return firewall.toList();
        case 'appFirewallSet':
          final m = call.arguments as Map;
          if (m['block'] == true) { firewall.add(m['package'] as String); } else { firewall.remove(m['package']); }
          return true;
        case 'canUseFullScreenAlerts':
          return fullScreen;
        case 'hasUsageAccess':
          return usageAccess;
        case 'isInstalled':
          return installed.contains((call.arguments as Map)['package']);
        case 'auditApps':
          return apps;
        case 'checkCallForwarding':
          if (ussdThrows != null) throw PlatformException(code: 'NATIVE_ERROR', message: 'boom');
          return ussd((call.arguments as Map)['code'] as String);
        case 'forwardingIndicator':
          return forwardingIndicator;
        case 'disableCallForwarding':
          onDisableForwarding?.call();
          return 'OK';
        case 'blockSettings' || 'blockSetCategory' || 'blockPause' || 'blockAllowApp' || 'blockAllowSite' || 'blockAppBroke':
          return blockCall(call.method, Map<String, dynamic>.from((call.arguments as Map?) ?? const {}));
        case 'blockStats':
          return blockStats;
        case 'scamGuardStatus': // 15.2
          return guardStatus;
        case 'scamGuardSet':
          guardStatus = {...guardStatus, 'enabled': (call.arguments as Map)['enabled']};
          return true;
        case 'scamGuardOtp':
          guardStatus = {...guardStatus, 'otpGuard': (call.arguments as Map)['enabled']};
          return true;
        case 'speak': // 15.3
          return speakOk;
        case 'scamGuardSimulate':
          return false;
        case 'blockSync':
          return blockSyncOk;
        default:
          return true; // openXSettings, requestXPermission, dialCode, showAlert, uninstallApp, openApp, deleteFile
      }
    });
  }

  void remove() =>
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, null);
}

/// Firebase sign-in stand-in for widget tests (login + verify-email screens).
class FakeAuth implements AuthBackend {
  bool verified = false;
  AuthError? fail;
  final calls = <String>[];
  @override String? currentEmail;
  Future<T> _r<T>(String c, T v) async { calls.add(c); if (fail != null) throw fail!; return v; }
  @override Future<AuthUser> signIn(String e, String p) => _r('signIn', AuthUser(currentEmail = e, verified));
  @override Future<AuthUser> signUp(String e, String p) => _r('signUp', AuthUser(currentEmail = e, false));
  @override Future<void> sendVerification() => _r('resend', null);
  @override Future<bool> reloadVerified() => _r('reload', verified);
  @override Future<String> idToken() => _r('idToken', 'fake-id-token');
  @override Future<void> resetPassword(String e) => _r('reset:$e', null);
  @override Future<AuthUser> google() => _r('google', const AuthUser('g@example.com', true));
  @override Future<void> signOut() => _r('signOut', null);
}
