/// Owner request 2026-11-29: a notification in the inbox opens with WHY it was sent and WHAT TO DO.
/// Since 2026-11-30 every FraudShield alert carries its own kind tag (AlertNotifier.KIND, or the channel - see
/// InboxStore.kindOf); the words are only the fallback for older items and pushes without a tag.
/// Device 2026-11-30: by words alone "WhatsApp can now flood you with ads" read as an account takeover and the weekly
/// summary ("... 1 fake site(s) ...") as a fake site.
enum InboxKind {
  guardian, callEnded, callWarning, callScreened, fakeSite, suspiciousSite, fakeSms, scamMessage, dangerousApp, appAccess, adSpam, forwarding,
  dangerousFile, account, sim, protection, weekly, cleanup, other
}

InboxKind inboxKindOf(String title, String text, [String? kind]) {
  // device test 2026-12-05: a merely SUSPICIOUS site / link (tag fakeSite) was explained as "copies a real brand"
  final suspicious = RegExp(r'suspicious (site|link)|संदिग्ध (साइट|लिंक)').hasMatch(title.toLowerCase());
  if ((kind == null || kind == 'fakeSite') && suspicious) return InboxKind.suspiciousSite;
  for (final k in InboxKind.values) {
    if (k.name == kind) return k;
  }
  final t = title.toLowerCase();
  final all = '$t ${text.toLowerCase()}';
  bool has(List<String> w) => w.any(all.contains);
  bool titled(List<String> w) => w.any(t.contains);
  if (t.startsWith('fraudshield: ') && all.contains('stopped a scam') || has(['guardian', 'अभिभावक'])) return InboxKind.guardian;
  // summaries and status first: their text mentions "fake site", "scam" and "SIM" in passing
  if (titled(['your week with fraudshield', 'आपका हफ़्ता'])) return InboxKind.weekly;
  if (titled(['cannot reach its server', 'web protection stopped', 'cannot read alerts', 'is signed out',
    'block lists are out of date', 'protection is paused', 'सुरक्षा रुकी'])) {
    return InboxKind.protection;
  }
  if (titled(['leftover', 'बची हुई फ़ाइल'])) return InboxKind.cleanup;
  if (has(['ended a call', 'ended the call', 'की कॉल काट', 'could not end the call', 'कॉल नहीं कट'])) return InboxKind.callEnded;
  if (has(['careful - this may be a scam', 'stop - this looks like a scam', 'do not read this code out', 'सावधान - यह स्कैम',
    'सावधान: यह धोखा', 'रुकिए! यह धोखा', 'यह कोड किसी को न बताएँ'])) {
    return InboxKind.callWarning;
  }
  if (has(['· call allowed', '· call rejected', '· call blocked', 'कॉल आने दी गई', 'number you blocked'])) return InboxKind.callScreened;
  if (has(['call forwarding', 'call-forwarding', 'कॉल फ़ॉरवर्ड', 'कॉल फॉरवर्ड'])) return InboxKind.forwarding;
  if (has(['flood you with ads'])) return InboxKind.adSpam;
  if (has(['can read your sms', 'control your screen', 'read your notifications', 'remote control of your phone',
    'device administrator', 'draw over other apps', 'gained access', 'sms और', 'स्क्रीन नियंत्रित'])) {
    return InboxKind.appAccess;
  }
  if (has(['sms came from an ordinary mobile number', 'आम मोबाइल नंबर से आया'])) return InboxKind.fakeSms;
  if (titled(['scam message in', 'ठगी वाला मैसेज'])) return InboxKind.scamMessage;
  if (RegExp(r'\bsim\b').hasMatch(t) || t.contains('सिम')) return InboxKind.sim;
  if (has(['fake', 'dangerous site', 'blocked fake', 'scam site', 'नकली साइट'])) return InboxKind.fakeSite;
  if (has(['dangerous app', 'risky app', 'check this new app', 'just installed', 'ख़तरनाक ऐप', 'जोखिम वाला ऐप'])) return InboxKind.dangerousApp;
  if (has(['suspicious file', 'dangerous file', 'फ़ाइल'])) return InboxKind.dangerousFile;
  if (has(['login code', 'new device', 'लॉगिन कोड', 'नया डिवाइस'])) return InboxKind.account;
  return InboxKind.other;
}
