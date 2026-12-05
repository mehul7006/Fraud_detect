// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'FraudShield';

  @override
  String get threatHistory => 'Threat history';

  @override
  String get linkSettings => 'Link settings';

  @override
  String get logOut => 'Log out';

  @override
  String get allow => 'Allow';

  @override
  String get grantAccess => 'Grant access';

  @override
  String get permNotifTitle => 'Allow notifications';

  @override
  String get permNotifBody =>
      'Android 13+ blocks all alerts until you allow notifications. Without it FraudShield cannot warn you.';

  @override
  String get permLinkTitle => 'Enable link & ad monitoring';

  @override
  String get permLinkBody =>
      'Grant Notification Access so FraudShield can scan links sent via WhatsApp, Telegram, SMS and count ad spam. Message text is never uploaded.';

  @override
  String get permFilesTitle => 'Enable file protection';

  @override
  String get permFilesBody =>
      'Allow storage access (\"All files access\" on Android 11 and newer) so FraudShield can scan downloaded APK/PDF files. Only hash and file name are sent.';

  @override
  String get permPhoneTitle => 'Phone permission';

  @override
  String get permPhoneBody =>
      'Needed to check call forwarding with your carrier.';

  @override
  String get permUsageTitle => 'Find apps that open by themselves (optional)';

  @override
  String get permUsageBody =>
      'Allow Usage Access so FraudShield can notice apps that pop up without you tapping them. Only a count per app is kept; nothing leaves your phone except that count.';

  @override
  String get offlineTitle => 'Can\'t reach the FraudShield server';

  @override
  String get offlineBody =>
      'Link and file checks are kept and retried automatically. Tap a tile to try again.';

  @override
  String threatsSaved(String time) {
    return 'This is the saved list from $time. It updates by itself when the internet is back.';
  }

  @override
  String offlineSavedBody(String time) {
    return 'Showing the last results (from $time). Call, SMS and app-access protection keep working on the phone; everything else updates by itself when the internet is back.';
  }

  @override
  String get couldntCheck => 'Couldn\'t check right now - tap to retry';

  @override
  String get checking => 'checking...';

  @override
  String get callForwarding => 'Call forwarding';

  @override
  String get cloneRemote => 'Clone / remote access';

  @override
  String get riskyApps => 'Risky / ad-spam apps';

  @override
  String get linkProtection => 'Link protection';

  @override
  String get fileProtection => 'File protection';

  @override
  String get statusOn => 'ON';

  @override
  String get statusOff => 'OFF';

  @override
  String get statusActive => 'ACTIVE';

  @override
  String get statusOk => 'OK';

  @override
  String statusRisk(String score) {
    return 'RISK $score';
  }

  @override
  String get fwdUnavailable =>
      'UNAVAILABLE - can\'t query your carrier from the app';

  @override
  String get vpnBankTitle => 'Bank app says \"turn off VPN\"?';

  @override
  String get vpnBankBypass => 'Let bank & UPI apps skip web protection';

  @override
  String get vpnBankBypassSub =>
      'Most bank apps then open normally. Calls, SMS and app checks still protect you.';

  @override
  String get vpnPauseBody =>
      'Still not opening? Pause web protection for 10 minutes - it switches back on by itself.';

  @override
  String get vpnPause10 => 'Pause 10 minutes';

  @override
  String vpnPausedUntil(String time) {
    return 'Web protection is paused. It switches back on at $time.';
  }

  @override
  String get vpnResumeNow => 'Switch back on now';

  @override
  String get vpnPauseLockdown =>
      'Cannot pause: your phone\'s \"Block connections without VPN\" setting would cut the internet.';

  @override
  String get fwdWatching =>
      'Watched automatically - you are alerted the moment it is switched on';

  @override
  String get fwdFoundOnPhone =>
      'Found on this phone: a forwarding code was dialled or the phone shows forwarding is on.';

  @override
  String get fwdUnknown => 'UNKNOWN - carrier answer not understood';

  @override
  String fwdCarrierSaid(String text) {
    return 'UNKNOWN - carrier answer not understood\nCarrier said: \"$text\"';
  }

  @override
  String get checkManually => 'Check manually';

  @override
  String get fwdCheckInSettings => 'Check in phone settings';

  @override
  String get carrierReplies => 'Carrier replies';

  @override
  String carrierRepliesBody(String json) {
    return 'Phone numbers are masked. Nothing was sent.\nCopy this and add your carrier name and whether forwarding was ON.\n\n$json';
  }

  @override
  String get copy => 'Copy';

  @override
  String get close => 'Close';

  @override
  String get notNow => 'Not now';

  @override
  String ignoredAppsTitle(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ignored apps',
      one: '1 ignored app',
    );
    return '$_temp0';
  }

  @override
  String get ignoredAppsBody =>
      'You chose not to be warned about these. Tap \"Warn me again\" if that was a mistake.';

  @override
  String get unignore => 'Warn me again';

  @override
  String get accountSecurity => 'Account security';

  @override
  String get secureWhatsApp => 'Secure WhatsApp';

  @override
  String get secureWhatsAppSub => 'Log out all other devices';

  @override
  String get secureTelegram => 'Secure Telegram';

  @override
  String get secureTelegramSub => 'Terminate other sessions';

  @override
  String get smsForwarding => 'SMS forwarding';

  @override
  String get smsForwardingSub => 'Cannot be read by apps - see how to check';

  @override
  String get smsReaders => 'Apps that can read my SMS';

  @override
  String get smsReadersSub => 'Find OTP-stealing apps';

  @override
  String get secureAccount => 'Secure account';

  @override
  String get iUnderstand => 'I understand';

  @override
  String get ignore => 'Ignore';

  @override
  String get email => 'Email';

  @override
  String get passwordHint => 'Password (min 8)';

  @override
  String get login => 'Login';

  @override
  String get createAccount => 'Create account';

  @override
  String get haveAccount => 'Have an account? Login';

  @override
  String get newHere => 'New here? Register';

  @override
  String get signingIn => 'Signing in';

  @override
  String get wrongPassword => 'Wrong email or password';

  @override
  String get emailTaken => 'Email already registered';

  @override
  String get errOffline =>
      'No internet connection. FraudShield keeps watching; checks that need the server will retry automatically.';

  @override
  String get errTooMany =>
      'Too many attempts. Please wait a minute and try again.';

  @override
  String get errSession => 'Your session has ended. Please log in again.';

  @override
  String get errServer =>
      'FraudShield server problem. Please try again in a few minutes.';

  @override
  String get errGeneric => 'Something went wrong. Please try again.';

  @override
  String get tryAgain => 'Try again';

  @override
  String get noThreats => 'No threats found. You are safe.';

  @override
  String get resolve => 'Resolve';

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'Phone default';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageHindi => 'हिन्दी (Hindi)';

  @override
  String wizTitle(String app) {
    return 'Secure $app';
  }

  @override
  String get wizWarning =>
      'Apps cannot log out other devices for you - only you can do it inside the app. Follow these steps now.';

  @override
  String wizOpenNow(String app) {
    return 'Open $app now';
  }

  @override
  String get wizNotInstalled => 'App not installed';

  @override
  String get waStep1 => 'Open WhatsApp > tap the 3 dots > Linked devices.';

  @override
  String get waStep2 =>
      'Tap every device you do not recognise > Log out. (Or: Log out from all devices.)';

  @override
  String get waStep3 =>
      'Settings > Account > Two-step verification > Turn on and set a PIN + recovery email.';

  @override
  String get waStep4 =>
      'Settings > Account > Passkeys / Email address: add an email so only you can recover the account.';

  @override
  String get waStep5 =>
      'Never share the 6-digit code received by SMS. WhatsApp support never asks for it.';

  @override
  String get waStep6 =>
      'If you are locked out: Uninstall > reinstall > register your number again. This logs the attacker out.';

  @override
  String get tgStep1 => 'Open Telegram > Settings > Devices.';

  @override
  String get tgStep2 => 'Tap \"Terminate all other sessions\".';

  @override
  String get tgStep3 =>
      'Settings > Privacy and Security > Two-Step Verification > set a password + recovery email.';

  @override
  String get tgStep4 =>
      'Settings > Privacy and Security > Active Websites: disconnect unknown ones.';

  @override
  String get tgStep5 =>
      'Settings > Privacy and Security > Passcode Lock: enable.';

  @override
  String get tgStep6 => 'Never share Telegram login codes.';

  @override
  String get smsFwdTitle => 'Check SMS forwarding';

  @override
  String get smsFwdIntro =>
      'Apps cannot see whether your carrier forwards your SMS. Follow these three checks.';

  @override
  String get smsFwd1Title => 'Remove apps that can read your SMS';

  @override
  String get smsFwd1Body =>
      'Scam \"SMS forwarder\" apps copy your OTPs to another phone.';

  @override
  String get smsFwd1Button => 'Show apps that read my SMS';

  @override
  String get smsFwd2Title => 'Ask your carrier';

  @override
  String get smsFwd2Body =>
      'Call customer care from your own number and ask: \"Is SMS forwarding or SMS redirect active on my number?\" Ask them to switch it off and to tell you if the SIM was duplicated or replaced.';

  @override
  String get smsFwd3Title => 'Watch for a SIM swap';

  @override
  String get smsFwd3Body =>
      'If your phone suddenly shows \"No service\" for no reason, call the carrier at once from another phone. A swapped SIM receives all your SMS and calls.';

  @override
  String get smsAuditTitle => 'Apps that can read your SMS';

  @override
  String get smsAuditError => 'Could not read installed apps';

  @override
  String get smsAuditIntro =>
      'If you do not recognise an app below, uninstall it. An unknown app that can read SMS can forward your OTPs.';

  @override
  String smsAuditUser(String count) {
    return 'Installed by you ($count)';
  }

  @override
  String get smsAuditNoneUser => 'No user-installed app can read your SMS';

  @override
  String smsAuditSystem(String count) {
    return 'System apps - usually safe ($count)';
  }

  @override
  String get readsSms => 'Reads SMS';

  @override
  String get readsNotifications => 'Reads notifications';

  @override
  String get uninstall => 'Uninstall';

  @override
  String get riskyTitle => 'Risky apps';

  @override
  String get riskyFailedTitle => 'Could not check your apps';

  @override
  String get riskyFailedBody =>
      'Check your internet connection and pull down to try again.';

  @override
  String get riskyCheckingTitle => 'Checking your apps...';

  @override
  String get riskyCheckingBody => 'This takes a few seconds.';

  @override
  String get riskyNoneTitle => 'No risky apps found';

  @override
  String get riskyNoneBody => 'Pull down to check again.';

  @override
  String get riskyShareTitle => 'Help improve risky-app detection';

  @override
  String get riskyShareBody =>
      'When you Uninstall or Ignore a flagged app, send its risk signals (notification count, permissions it can use) and your choice. No messages, no contacts, no list of your other apps.';

  @override
  String get newBadge => 'NEW';

  @override
  String get trustedSites => 'Trusted websites';

  @override
  String get trustedSitesBody =>
      'Links to these sites (and their sub-domains) are never scanned or flagged.';

  @override
  String get domain => 'Domain';

  @override
  String get domainInvalid => 'Enter a domain like example.com';

  @override
  String get trustDomain => 'Trust this domain';

  @override
  String removeDomain(String domain) {
    return 'Remove $domain';
  }

  @override
  String get appsToWatch => 'Apps to watch';

  @override
  String get appsToWatchBody =>
      'Turn an app off and links and message text in its notifications are ignored.';

  @override
  String get noAppsFound => 'No apps found.';

  @override
  String get alertNoDanger => 'No known danger found';

  @override
  String alertNoDangerBody(String url) {
    return '$url\n\nStill be careful with links you did not expect.';
  }

  @override
  String get notifDangerous => 'Dangerous link!';

  @override
  String get alertSuspiciousLink => 'Suspicious link';

  @override
  String get alertDangerous => 'DANGEROUS LINK - do not open';

  @override
  String get alertCheckFailed => 'Could not check the link';

  @override
  String alertCheckFailedBody(String url) {
    return '$url\n\nNo connection to FraudShield. Try again in a moment.';
  }

  @override
  String get alertNoLink => 'No link found';

  @override
  String get alertNoLinkBody =>
      'The text you shared does not contain a web link.';

  @override
  String get notifSuspiciousFile => 'Suspicious file received';

  @override
  String get alertMaliciousFile => 'MALICIOUS FILE';

  @override
  String get alertSuspiciousFile => 'Suspicious file';

  @override
  String get actionDeleteFile => 'Delete file';

  @override
  String alertDeleteQ(String name) {
    return 'Delete \"$name\"?';
  }

  @override
  String get alertDeleteQBody =>
      'This removes the file from your phone. It cannot be undone.';

  @override
  String get actionYesDelete => 'Yes, delete it';

  @override
  String get alertDeleted => 'File deleted';

  @override
  String alertDeletedBody(String name) {
    return '\"$name\" was removed.';
  }

  @override
  String get alertDeleteFailed => 'Could not delete the file';

  @override
  String get alertDeleteFailedBody =>
      'FraudShield only deletes files in Downloads, WhatsApp and Telegram folders.';

  @override
  String alertLoginCode(String app) {
    return '$app login code received';
  }

  @override
  String alertLoginCodeBody(String app) {
    return 'A $app login code just arrived. If YOU did not just log in, someone is trying to take over your account. NEVER share this code.';
  }

  @override
  String get actionNotMe => 'I did NOT request it';

  @override
  String notifNewDevice(String app) {
    return '$app: new device activity';
  }

  @override
  String get notifNewDeviceBody => 'Open FraudShield to secure your account';

  @override
  String alertNewDevice(String app) {
    return '$app may be accessed from another device';
  }

  @override
  String get alertNewDeviceBody =>
      'A new-device or linked-device notice appeared. Log out all other devices now.';

  @override
  String get alertClone => 'Possible clone / remote access';

  @override
  String get notifFwdOn => 'Call forwarding is ON';

  @override
  String notifFwdOnBody(String condition) {
    return 'Forwarding $condition is active. Scammers use this to steal OTP calls.';
  }

  @override
  String alertFwdOnBody(String condition, String carrier) {
    return 'Forwarding $condition is active.\n\nCarrier says:\n$carrier\n\nScammers use this to steal OTP calls.';
  }

  @override
  String get actionFwdOff => 'Turn OFF forwarding';

  @override
  String get fwdIconNote => '(Android also shows its call forwarding icon.)';

  @override
  String get fwdAll => 'all calls';

  @override
  String get fwdBusy => 'when busy';

  @override
  String get fwdNoAnswer => 'when not answered';

  @override
  String get fwdUnreachable => 'when unreachable';

  @override
  String alertRiskyApp(String label) {
    return 'Risky app: $label';
  }

  @override
  String alertNewRiskyApp(String label) {
    return 'New risky app: $label';
  }

  @override
  String get actionIgnoreApp => 'Ignore this app';

  @override
  String appsRisky(String count) {
    return '$count risky';
  }

  @override
  String get consentTitle => 'Before you start';

  @override
  String get consentIntro =>
      'FraudShield checks your phone for scams. Here is exactly what it does with your data.';

  @override
  String get consentChecks => 'What is checked with our server';

  @override
  String get consentChecksBody =>
      'Web links in your notifications, the fingerprint (not the content) of new downloaded files, apps that show a risky sign, and a scrambled ID of your phone and SIM to detect cloning and SIM swap.';

  @override
  String get consentNever => 'What never leaves your phone';

  @override
  String get consentNeverBody =>
      'The text of your messages and notifications, your contacts, photos, file contents, call log, location and the list of all your apps.';

  @override
  String get consentShared => 'Who else sees data';

  @override
  String get consentSharedBody =>
      'Links are checked with Google Safe Browsing and file fingerprints with VirusTotal. No ads, no analytics, no selling of data.';

  @override
  String get consentDelete => 'You stay in control';

  @override
  String get consentDeleteBody =>
      'Each permission is asked separately and can be turned off. Settings > Delete my account removes all your data at once.';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get readPrivacyPolicy => 'Read the full privacy policy';

  @override
  String get agreeContinue => 'Agree and continue';

  @override
  String get deleteAccount => 'Delete my account';

  @override
  String get deleteAccountBody =>
      'Removes your account and all data linked to it (threat history, devices, app checks) from our server. This cannot be undone.';

  @override
  String get deleteAccountConfirm => 'Delete everything';

  @override
  String get cancel => 'Cancel';

  @override
  String get accountSection => 'Account and privacy';

  @override
  String get contactSection => 'Emergency contact (optional)';

  @override
  String get contactBody =>
      'Someone you trust. On a critical alert you can tell them with one tap (your SMS app opens with the message ready). Saved only on this phone.';

  @override
  String get contactName => 'Name';

  @override
  String get contactPhone => 'Mobile number';

  @override
  String get contactSave => 'Save contact';

  @override
  String get contactRemove => 'Remove contact';

  @override
  String get contactInvalid => 'Enter a name and a 10-digit mobile number';

  @override
  String contactSaved(String name) {
    return 'Emergency contact: $name';
  }

  @override
  String tellContact(String name) {
    return 'Tell $name';
  }

  @override
  String contactMessage(String title) {
    return 'FraudShield alert on my phone: $title. If anyone (even \"me\") asks you for an OTP, money or a code now, call me first on my number.';
  }

  @override
  String get permFsiTitle => 'Allow full-screen security alerts';

  @override
  String get permFsiBody =>
      'Android 14 and newer only lets alarm and calling apps fill the screen. Allow it so a critical warning (call forwarding ON, account takeover) appears even on the lock screen. Without it you still get a notification.';

  @override
  String get blockedSiteTitle =>
      'Blocked by FraudShield - no internet access for this site';

  @override
  String get blockedSiteReason =>
      'FraudShield found this site fake, dangerous or suspicious and blocked it: it has no internet access on your phone, in any browser or app. Your browser may only say \"can\'t reach this page\" or \"Address not found\" - that is FraudShield\'s block, not a broken link. Do not enter any password, OTP or card details. Sure it is safe? Add it under Settings > Trusted sites.';

  @override
  String blockedSiteFrom(String app) {
    return 'Opened from: $app';
  }

  @override
  String fakeSiteTitle(String brand) {
    return 'This looks like $brand but is NOT $brand';
  }

  @override
  String get fakeSiteThisLink => 'This link';

  @override
  String fakeSiteReal(String brand) {
    return 'Real $brand';
  }

  @override
  String get fakeSiteWhy => 'Why we think so';

  @override
  String get fakeSiteAdvice =>
      'Do not enter your password, OTP, PIN or card details on this site. If you already did, call your bank and the cyber-crime helpline 1930 now.';

  @override
  String fakeSiteGoReal(String brand) {
    return 'Go to the real $brand site';
  }

  @override
  String get fakeSiteReport => 'Report';

  @override
  String get fakeSiteReportCyber => 'Report to Cyber Crime (1930)';

  @override
  String get fakeSiteWrong => 'This warning is wrong';

  @override
  String get fakeSiteThanks => 'Thank you - we will check it.';

  @override
  String fakeSiteDiffLabel(String seen, String real) {
    return 'This link $seen is different from the real address $real';
  }

  @override
  String notifFakeSite(String brand) {
    return 'Fake $brand site!';
  }

  @override
  String get whyRisky => 'Why is this risky?';

  @override
  String get vpnTitle => 'Fake-website protection';

  @override
  String get vpnTileOn => 'On - checks the sites every app opens';

  @override
  String get vpnTilePrivateDns =>
      'Not working - \"Private DNS\" is on in phone settings. Tap to fix';

  @override
  String get vpnTileOff => 'Off - tap to block fake sites in every app';

  @override
  String get vpnConsentTitle => 'Block fake websites in every app';

  @override
  String get vpnConsentIntro =>
      'FraudShield sets up a small VPN that stays on your phone. When any app or browser looks up a website name, FraudShield checks the name first and blocks known fake sites.';

  @override
  String get vpnSeesTitle => 'What FraudShield sees';

  @override
  String get vpnSees =>
      'Only website names (like flipkart.com) and which app asked for them. Your internet traffic does not go through FraudShield.';

  @override
  String get vpnNotSeesTitle => 'What it never sees';

  @override
  String get vpnNotSees =>
      'Pages, messages, passwords, payments or full links. Nothing is recorded on our server.';

  @override
  String get vpnSentTitle => 'What leaves your phone';

  @override
  String get vpnSent =>
      'Only an unknown website name, to check if it is fake - never linked to you. In local-only mode nothing is sent.';

  @override
  String get vpnConsentNote =>
      'Android will ask you to allow a VPN connection. A key icon appears at the top while protection is on.';

  @override
  String get vpnTurnOn => 'Turn on protection';

  @override
  String get vpnTurnOff => 'Turn off';

  @override
  String get vpnTurnOffProtection => 'Turn off FraudShield protection';

  @override
  String get vpnNotNow => 'Not now';

  @override
  String get vpnStateOn => 'Protection is on';

  @override
  String get vpnStateOff => 'Protection is off';

  @override
  String get vpnStateOtherVpn => 'Another VPN is connected';

  @override
  String get vpnStateOtherVpnBody =>
      'Android allows only one VPN at a time. Turn the other VPN off in Android settings, then turn FraudShield on again.';

  @override
  String get vpnStatePrivateDns => 'Private DNS is on';

  @override
  String vpnStatePrivateDnsBody(String name) {
    return 'Your phone sends website names to $name directly, so FraudShield cannot check them. Set Private DNS to \"Automatic\" or \"Off\".';
  }

  @override
  String get vpnStateRevoked => 'Protection was switched off';

  @override
  String get vpnStateRevokedBody =>
      'It was turned off in Android settings or replaced by another VPN. Turn it on again to stay protected.';

  @override
  String get vpnStateNoConsent => 'Allow the VPN prompt to turn protection on.';

  @override
  String get vpnOpenVpnSettings => 'Open VPN settings';

  @override
  String get vpnAlwaysOnTitle => 'Always-on VPN is switched on';

  @override
  String get vpnAlwaysOnBody =>
      'Your phone is set to keep FraudShield\'s protection on all the time, so Android starts it again straight away. That is the safest setting.\n\nTo turn it off anyway: open VPN settings, tap the gear next to FraudShield and switch off \"Always-on VPN\". Then you can turn protection off here.';

  @override
  String get vpnAlwaysOnKeep => 'Keep it on';

  @override
  String get vpnOpenDnsSettings => 'Open network settings';

  @override
  String vpnStats(int n) {
    return '$n site names checked';
  }

  @override
  String vpnBlockedCount(int n) {
    return '$n fake sites blocked';
  }

  @override
  String vpnListSize(int n) {
    return '$n known fake sites on your phone';
  }

  @override
  String get vpnRecent => 'Recently blocked';

  @override
  String get vpnNoneBlocked => 'Nothing blocked yet.';

  @override
  String get vpnLocalOnly => 'Local-only mode';

  @override
  String get vpnLocalOnlyBody =>
      'Use only the list on the phone; never ask the server about a website.';

  @override
  String get vpnBlockDoh => 'Block hidden DNS services';

  @override
  String get vpnBlockDohBody =>
      'Some browsers look up sites through their own encrypted DNS and skip the check. Blocking it makes them use the checked one.';

  @override
  String get vpnUpstream => 'DNS provider';

  @override
  String get vpnUpstreamSystem => 'Your network\'s (default)';

  @override
  String get vpnTopApps => 'Which apps contact which sites';

  @override
  String get vpnTopAppsBody =>
      'Last 30 days. Data use comes from Android\'s own counters (needs Usage Access).';

  @override
  String vpnSitesCount(int n) {
    return '$n sites';
  }

  @override
  String get vpnNoTraffic =>
      'No data yet - turn protection on and use your phone for a while.';

  @override
  String get vpnKeepOnTitle => 'Keep protection on after a restart';

  @override
  String get vpnKeepOnBody =>
      'Your phone stops apps from starting by themselves. So that protection comes back after a restart or update: 1) in VPN settings tap FraudShield and turn on \"Always-on VPN\"; 2) allow Autostart for FraudShield.';

  @override
  String get vpnAlwaysOn => 'Always-on VPN';

  @override
  String get vpnAutostart => 'Allow Autostart';

  @override
  String get appDetailAccess => 'What it can access';

  @override
  String get appDetailNothing => 'No sensitive access granted.';

  @override
  String get appDetailTrackers => 'Tracking code inside';

  @override
  String get appDetailNoTrackers => 'No known tracking code found.';

  @override
  String get appDetailTalksTo => 'Who it talked to (last 7 days)';

  @override
  String get appDetailTalksToBody =>
      'From the fake-website protection on this phone. Site names never leave your phone.';

  @override
  String get appDetailNoNetwork =>
      'No data - turn on fake-website protection to see this.';

  @override
  String get appDetailNoNetworkYet =>
      'Nothing seen in the last 7 days - this app has not connected to any site since protection was turned on.';

  @override
  String appDetailAdServers(int n) {
    return '$n advertising / tracking servers';
  }

  @override
  String get appDetailMalware => 'Talks to a known malware server!';

  @override
  String get appBlockInternet => 'Block internet';

  @override
  String get appUnblockInternet => 'Allow internet again';

  @override
  String get appBlockedNote =>
      'Internet blocked for this app (while fake-website protection is on). Apps with fixed server addresses may still connect.';

  @override
  String get appRevoke => 'Remove permissions';

  @override
  String appFakeTitle(String name) {
    return 'This is NOT the real $name app';
  }

  @override
  String get appIgnored =>
      'You chose to ignore this app. FraudShield will not remind you.';

  @override
  String get msgTitle => 'Check a message';

  @override
  String get msgIntro =>
      'Paste an SMS or WhatsApp message. FraudShield checks it on your phone - the text does not leave your phone.';

  @override
  String get msgHint => 'Paste the message here';

  @override
  String get msgCheck => 'Check';

  @override
  String get msgSafe => 'No scam signs found';

  @override
  String msgScam(String name) {
    return 'Looks like a $name - do not reply, click or pay';
  }

  @override
  String msgSuspicious(String name) {
    return 'Be careful: this may be a $name';
  }

  @override
  String get msgCatKyc => 'fake bank KYC / account-block scam';

  @override
  String get msgCatPrize => 'fake prize / lottery scam';

  @override
  String get msgCatParcel => 'fake parcel / courier scam';

  @override
  String get msgCatPower => 'fake electricity-disconnection scam';

  @override
  String get msgCatJob => 'fake job / task scam';

  @override
  String get msgCatLoan => 'fake loan scam';

  @override
  String get msgCatArrest => '\"digital arrest\" scam';

  @override
  String get msgCatOtp => 'OTP theft scam';

  @override
  String get msgCatUpi => 'UPI refund / collect scam';

  @override
  String get msgCatInvest => 'fake investment scam';

  @override
  String get msgCatGeneric => 'scam';

  @override
  String msgLinkFake(String name) {
    return 'Fake $name website - do not open';
  }

  @override
  String get msgLinkBad => 'Dangerous link - do not open';

  @override
  String get msgLinkOk => 'No danger found in this link';

  @override
  String get msgLinkUnknown => 'Could not check this link';

  @override
  String get msgAdvice =>
      'Never share an OTP, PIN or password. If you already paid or shared, call your bank and the cyber-crime helpline 1930 now.';

  @override
  String get msgCloudButton => 'Check with cloud AI';

  @override
  String get msgCloudTitle => 'Send this message for a deeper check?';

  @override
  String get msgCloudFirst =>
      'The message text is sent securely (HTTPS) to the FraudShield server for a deeper check. It is used only for this check: it is not stored, not logged and not linked to you. Links in it are checked too. You decide every time - nothing is ever sent without this tap.';

  @override
  String get msgCloudAgain =>
      'This message will be sent to the FraudShield server for a deeper check (not stored, not logged).';

  @override
  String get msgCloudSend => 'Send for check';

  @override
  String get msgCloudDone => 'Includes the cloud check (message not stored).';

  @override
  String get msgCloudFailed =>
      'Cloud check not available right now - the phone\'s own check above still applies.';

  @override
  String get msgDashTile => 'Check a message';

  @override
  String get msgDashTileSub =>
      'Paste an SMS / WhatsApp message to see if it is a scam';

  @override
  String get leftTile => 'Leftover files';

  @override
  String get leftTileSub => 'Find files that removed apps left on your phone';

  @override
  String leftTilePending(int count) {
    return '$count removed app(s) left files - tap to review';
  }

  @override
  String get leftTitle => 'Leftover files';

  @override
  String leftTitleApp(String name) {
    return 'Leftovers of $name';
  }

  @override
  String get leftIntro =>
      'Android removes each app\'s private data by itself. Apps can also save files in shared folders (Pictures, Download, their own folders) - those stay after uninstall. Nothing is removed until you choose and confirm.';

  @override
  String get leftPrivateNote =>
      'FraudShield cannot see other apps\' Android/data folders (Android does not allow it) - Android cleans those itself when an app is removed.';

  @override
  String get leftGroupInstaller => 'App installers (.apk)';

  @override
  String get leftGroupCache => 'Cache and temporary files';

  @override
  String get leftGroupMedia => 'Photos, videos and audio';

  @override
  String get leftGroupDocument => 'Documents';

  @override
  String get leftGroupOther => 'Other files';

  @override
  String get leftWhatInstaller =>
      'Installer file - not needed once the app is installed or removed.';

  @override
  String get leftWhatCache =>
      'Temporary data the app made for itself - safe to remove.';

  @override
  String get leftWhatMedia =>
      'Your photos, videos or audio saved by the app - check before removing.';

  @override
  String get leftWhatDocument =>
      'Documents saved by the app - check before removing.';

  @override
  String get leftWhatOther => 'Files the app saved - check before removing.';

  @override
  String leftFolderInfo(int files, String size) {
    return 'Folder, $files files, $size';
  }

  @override
  String get leftNothing => 'Nothing left behind - all clean.';

  @override
  String get leftRemovedApps => 'Removed apps';

  @override
  String leftRemovedInfo(int files, String size) {
    return '$files files, $size';
  }

  @override
  String get leftOrphans => 'Folders of apps that are no longer installed';

  @override
  String leftOrphanFrom(String name) {
    return 'From $name';
  }

  @override
  String get leftApks => 'Old app installers in Download';

  @override
  String get leftApkSame => 'The same version is installed - not needed';

  @override
  String get leftApkOlder => 'Older than the installed app - not needed';

  @override
  String get leftApkNewer =>
      'Newer than the installed app - an update you have not installed';

  @override
  String get leftApkNotInstalled => 'This app is not installed';

  @override
  String get leftApkFlagged => 'Flagged by file protection - remove it';

  @override
  String get leftApkUnreadable => 'Could not read this installer';

  @override
  String leftDelete(int count, String size) {
    return 'Remove selected ($count, $size)';
  }

  @override
  String leftConfirmTitle(int count) {
    return 'Remove $count item(s)?';
  }

  @override
  String get leftConfirmBody =>
      'Photos, videos and audio go to the phone\'s trash - you can restore them for 30 days. Other files (installers, documents, cache) are deleted. Files of apps that are still installed are always left alone.';

  @override
  String get leftConfirmYes => 'Remove';

  @override
  String get leftCancel => 'Cancel';

  @override
  String get leftKeep => 'Keep all';

  @override
  String leftDone(int trashed, int deleted) {
    return 'Moved $trashed to trash, deleted $deleted.';
  }

  @override
  String leftRefused(int count) {
    return '$count item(s) left alone - they belong to an installed app or a protected folder.';
  }

  @override
  String get leftCancelled => 'Nothing was removed.';

  @override
  String get leftSettingsTitle => 'Nothing left in Settings?';

  @override
  String get leftSetClear => 'No longer listed';

  @override
  String get leftSetLeftover =>
      'Still points to the removed app - open Settings and switch it off';

  @override
  String get leftSetUnknown => 'Android does not let apps check this';

  @override
  String get leftKindAccessibility => 'Accessibility';

  @override
  String get leftKindNotif => 'Notification access';

  @override
  String get leftKindAdmin => 'Device admin';

  @override
  String get leftKindVpn => 'Always-on VPN';

  @override
  String get leftKindSms => 'Default SMS app';

  @override
  String get leftKindDialer => 'Default phone app';

  @override
  String get leftKindBrowser => 'Default browser';

  @override
  String get leftKindHome => 'Default home screen';

  @override
  String get leftNeedAccess =>
      'Allow file access so FraudShield can find leftover files.';

  @override
  String get callTile => 'Call guard';

  @override
  String get callTileOff => 'Off - tap to block scam calls';

  @override
  String callTileOn(int blocked) {
    String _temp0 = intl.Intl.pluralLogic(
      blocked,
      locale: localeName,
      other: '$blocked calls',
      one: '1 call',
    );
    return 'On - $_temp0 stopped in 30 days';
  }

  @override
  String get callTileUnsupported => 'Needs Android 10 or newer';

  @override
  String get callTitle => 'Call guard';

  @override
  String get callIntro =>
      'FraudShield checks incoming calls from numbers that are not in your contacts - on your phone, without sending the number anywhere.';

  @override
  String get callUnsupported =>
      'Call guard needs Android 10 or newer. You can still report a scam number below.';

  @override
  String get callRoleTitle => 'Let FraudShield screen calls';

  @override
  String get callRoleBody =>
      'Android will ask you to choose FraudShield as the \"Caller ID & spam\" app. Your phone app stays the same.';

  @override
  String get callRoleButton => 'Allow';

  @override
  String get callRoleOn => 'FraudShield is screening calls';

  @override
  String get callModeTitle => 'What should happen to risky calls?';

  @override
  String get callMode1 => 'Only label calls';

  @override
  String get callMode1Sub => 'Never cut a call - just tell me who it might be';

  @override
  String get callMode2 => 'Block known scam numbers (recommended)';

  @override
  String get callMode2Sub =>
      'Numbers many people reported as fraud are rejected';

  @override
  String get callMode3 => 'Block scams, silence risky calls';

  @override
  String get callMode3Sub =>
      'Foreign and unusual numbers ring silently; you still see them';

  @override
  String get callMode4 => 'Reject all unknown numbers';

  @override
  String get callMode4Sub =>
      'Only saved contacts and numbers you marked \"Not spam\" can ring';

  @override
  String get callMode4WarnTitle => 'Reject every unknown caller?';

  @override
  String get callMode4WarnBody =>
      'Delivery agents, doctors, a new school number or a new bank office will NOT ring. They appear in Blocked calls, where you can allow them. Emergency numbers and official 1600 bank calls always ring.';

  @override
  String get callMode4Confirm => 'Yes, reject unknown';

  @override
  String get callCancel => 'Cancel';

  @override
  String get callContactsTitle => 'Never block people you know';

  @override
  String get callContactsBody =>
      'Let FraudShield check callers against your saved contacts, on this phone only. Nothing is uploaded.';

  @override
  String get callContactsButton => 'Allow contacts and call history';

  @override
  String get callNotifTitle => 'Allow notifications';

  @override
  String get callNotifBody =>
      'So FraudShield can tell you who called and why a call was stopped.';

  @override
  String get callAllowTitle => 'Always allow';

  @override
  String get callAllowHint => 'Phone number';

  @override
  String get callAllowAdd => 'Add';

  @override
  String get callAllowInvalid => 'Not a valid phone number';

  @override
  String get callAllowEmpty => 'No numbers yet';

  @override
  String get callRemove => 'Remove';

  @override
  String get callBlockTitle => 'Numbers you blocked';

  @override
  String callListInfo(int count) {
    return 'Scam list on this phone: $count numbers';
  }

  @override
  String get callSync => 'Update list';

  @override
  String get callSyncDone => 'List updated';

  @override
  String get callSyncFailed =>
      'Could not update now - the list on the phone still works';

  @override
  String get callBlockedTitle => 'Blocked calls';

  @override
  String get callBlockedSub => 'Last 30 days - kept only on this phone';

  @override
  String get callBlockedEmpty => 'No screened calls in the last 30 days';

  @override
  String get callActionReject => 'Rejected';

  @override
  String get callActionSilence => 'Silenced';

  @override
  String get callActionAllow => 'Rang, with a warning';

  @override
  String get callUndone => 'Allowed by you';

  @override
  String get callNotSpam => 'Not spam';

  @override
  String callNotSpamDone(String number) {
    return 'OK - $number is always allowed now';
  }

  @override
  String get callReport => 'Report';

  @override
  String get callReportTitle => 'Report a number';

  @override
  String get callReportIntro =>
      'When many people report the same number it goes on the scam list for everyone. One report per number per person.';

  @override
  String get callReportNumber => 'Phone number';

  @override
  String get callReportCategory => 'What was it?';

  @override
  String get callCatScam => 'Fraud / scam';

  @override
  String get callCatSpam => 'Spam';

  @override
  String get callCatTele => 'Telemarketing';

  @override
  String get callReportSend => 'Report to FraudShield';

  @override
  String get callReportDone => 'Reported - thank you';

  @override
  String get callReportProtected =>
      'This is an official 1600 / 140 service number. TRAI does not allow these to be reported or blocked.';

  @override
  String get callReportLimit =>
      'You have reported many numbers today - please try again tomorrow';

  @override
  String get callReportFailed =>
      'Could not report now - check your internet and try again';

  @override
  String get callGovTitle => 'Report to the government (Chakshu)';

  @override
  String get callGovBody =>
      'Sanchar Saathi \"Chakshu\" is the Department of Telecommunications\' free portal for reporting fraud calls and SMS. Copy the number, then paste it in the form.';

  @override
  String get callGovCopy => 'Copy number';

  @override
  String get callGovCopied => 'Number copied';

  @override
  String get callGovOpen => 'Open Chakshu';

  @override
  String get callGovMoney =>
      'Lost money? Call 1930 now or report at cybercrime.gov.in';

  @override
  String get blockTitleWeb => 'Ad & tracker blocking';

  @override
  String get blockTitlePlay => 'Tracker & malware blocking';

  @override
  String get blockIntroWeb =>
      'Blocks ads, tracking and malware servers in every app and browser - on your phone, nothing is sent anywhere.';

  @override
  String get blockIntroPlay =>
      'Blocks known tracking and malware servers in every app and browser - on your phone, nothing is sent anywhere.';

  @override
  String get blockAdsNotInPlay =>
      'Ads are not blocked in this version: Google Play rules do not allow blocking other apps\' ads. The version from our website can block ads.';

  @override
  String get blockNeedsVpn =>
      'Works while Fake-website protection (the on-phone VPN) is on.';

  @override
  String get blockCatAds => 'Ads';

  @override
  String get blockCatAdsSub => 'Ad servers in apps and websites';

  @override
  String get blockCatTrackers => 'Trackers';

  @override
  String get blockCatTrackersSub =>
      'Analytics and tracking servers that follow what you do';

  @override
  String get blockCatMalware => 'Malware & scam sites';

  @override
  String get blockCatMalwareSub => 'Known malware, phishing and scam servers';

  @override
  String blockList(int count) {
    return 'Block list: $count sites';
  }

  @override
  String get blockListNone => 'Block list not downloaded yet';

  @override
  String get blockUpdate => 'Update now';

  @override
  String get blockUpdated => 'Block list is up to date';

  @override
  String get blockUpdateFailed => 'Could not update the block list right now';

  @override
  String get blockPause5 => 'Pause blocking for 5 minutes';

  @override
  String blockPausedUntil(String time) {
    return 'Paused until $time';
  }

  @override
  String get blockResume => 'Resume now';

  @override
  String get blockAllowedApps => 'Apps not blocked';

  @override
  String get blockAllowedAppsNone => 'None - blocking applies to every app';

  @override
  String get blockAllowApp => 'Allow an app…';

  @override
  String get blockPickApp => 'Choose the app';

  @override
  String get blockPickAppBody =>
      'Apps seen by the VPN. \"Allow\" stops blocking for that app. \"This app broke\" does the same and keeps a note on this phone (nothing is sent).';

  @override
  String get blockAllow => 'Allow';

  @override
  String get blockAppBroke => 'This app broke';

  @override
  String blockAppBrokeDone(String app) {
    return '$app is no longer blocked. The note stays on this phone.';
  }

  @override
  String get blockRemove => 'Remove';

  @override
  String get blockAllowedSites => 'Sites not blocked';

  @override
  String get blockAddSite => 'Allow a site';

  @override
  String get blockSiteHint => 'example.com';

  @override
  String get blockAdd => 'Add';

  @override
  String get blockStats => 'Blocking statistics';

  @override
  String blockStatsTotal(int count) {
    return '$count requests blocked';
  }

  @override
  String blockStatsSaved(String size) {
    return 'About $size of data saved (estimate)';
  }

  @override
  String get blockStatsByCat => 'By type';

  @override
  String get blockStatsByApp => 'By app';

  @override
  String get blockStatsTop => 'Most blocked sites';

  @override
  String blockStatsDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Last $count days',
      one: 'Last 24 hours',
    );
    return '$_temp0';
  }

  @override
  String get blockStatsLocal =>
      'Counted on your phone; these numbers never leave it.';

  @override
  String get blockStatsEmpty => 'Nothing blocked yet.';

  @override
  String blockVpnCount(int count) {
    return '$count requests blocked since the VPN started';
  }

  @override
  String get safeTileTitle => 'Scam help';

  @override
  String get safeTileSub =>
      'Live scam guard, check before you pay, recovery kit, drills';

  @override
  String get safeHubTitle => 'Scam help';

  @override
  String get safeGuardTitle => 'Live scam guard';

  @override
  String get safeGuardSub =>
      'STOP warning when a scam call, a screen-sharing app and your bank app come together';

  @override
  String get safeUpiTitle => 'Check before you pay';

  @override
  String get safeUpiSub => 'UPI ID or the text of a UPI QR code';

  @override
  String get safeCareTitle => 'Check a customer-care number';

  @override
  String get safeCareSub => 'Fake helpline numbers are a common trap';

  @override
  String get safeRecoveryTitle => 'I was scammed - what now?';

  @override
  String get safeRecoverySub =>
      'First-hour steps, 1930, block your cards, evidence';

  @override
  String get safeGuardianTitle => 'Guardian';

  @override
  String get safeGuardianSub => 'A family member you can reach in one tap';

  @override
  String get safeDrillsTitle => 'Scam drills';

  @override
  String get safeDrillsSub => 'Practise spotting 5 common scams';

  @override
  String get safeGuardIntro =>
      'Most bank scams follow one pattern: an unknown caller keeps you on the phone, asks you to open a screen-sharing app (AnyDesk, TeamViewer...), then to open your bank app or read out an OTP. When FraudShield sees these together it shows a STOP warning. Only the kind of signal is sent to FraudShield - never the number, the app name or the code.';

  @override
  String get safeGuardSwitch => 'Live scam guard';

  @override
  String get safeOtpSwitch => 'Warn me when an OTP arrives during a call';

  @override
  String get safeOtpSwitchSub =>
      'Works on the phone only; the code is never stored';

  @override
  String get safePermsTitle => 'What the guard needs';

  @override
  String get safePermPhone => 'Phone: is a call going on';

  @override
  String get safePermCallLog =>
      'Caller\'s number - checked against your contacts on the phone';

  @override
  String get safePermContacts => 'Contacts';

  @override
  String get safePermUsage => 'Usage access: which app is open';

  @override
  String get safePermNotif => 'Notification access: an OTP arrived';

  @override
  String get safeAllow => 'Allow';

  @override
  String get safeAllowed => 'Allowed';

  @override
  String get safeTestStop => 'Test the STOP warning';

  @override
  String get safeStopTitle => 'STOP!';

  @override
  String get safeStopHeadline => 'This looks like a scam happening right now';

  @override
  String get safeStopWarnHeadline => 'Careful: this may be a scam';

  @override
  String get safeStopBody =>
      'A caller, a screen-sharing app and your bank app at the same time - this is how bank scams work.';

  @override
  String get stopMediaBody =>
      'Your photos, camera or files were opened while a caller was on the line. Scammers ask for photos of your Aadhaar, PAN, bank card or cheque to empty your account.';

  @override
  String get stopMediaStep1 =>
      'Never send photos of your Aadhaar, PAN, bank card or cheque to a caller';

  @override
  String get csMedia => 'Gallery, Camera or Files opened during the call';

  @override
  String get csMediaBody =>
      'Your photos, camera or file manager opened while an unsaved number is on the line (phone or WhatsApp call): the call is ended - scammers ask for photos of your Aadhaar / PAN / card / cheque. Saved contacts: warning only.';

  @override
  String get stopArrestBody =>
      'Someone says they are police, CBI, ED or customs and is questioning you on a call or video call. Real officers never do this - it is the \"digital arrest\" scam.';

  @override
  String get stopOtpBody =>
      'An unknown caller and a one-time code (OTP) at the same time - the caller wants your code to take your money or account.';

  @override
  String get stopRemoteBody =>
      'An unknown caller asked you to open a screen-sharing app - with it they can see and control your phone, including your bank app.';

  @override
  String get safeStopStep1 => 'Hang up the call now.';

  @override
  String get safeStopStep2 => 'Do not share any OTP, PIN or password.';

  @override
  String get safeStopStep3 =>
      'Close and uninstall the screen-sharing app (AnyDesk, TeamViewer...).';

  @override
  String get safeStopStep4 =>
      'If you already paid or shared a code: call 1930 now.';

  @override
  String get safeStopSpeak => 'Read aloud';

  @override
  String get safeNoVoice =>
      'No voice for this language on this phone - please read the steps above.';

  @override
  String get safeCall1930 => 'Call 1930';

  @override
  String get safeOpenRecovery => 'Open recovery kit';

  @override
  String get safeImSafe => 'I am safe - close';

  @override
  String safeCallGuardian(String name) {
    return 'Call $name';
  }

  @override
  String safeTellGuardian(String name) {
    return 'Message $name';
  }

  @override
  String get safeGuardianSms =>
      'FraudShield alert: I may be talking to a scammer right now. Please call me.';

  @override
  String get safeRecTitle => 'Recovery kit';

  @override
  String get safeRecIntro =>
      'Act within the first hour (the \"golden hour\"): the faster you report, the better the chance to freeze the money.';

  @override
  String get safeRecStart => 'I was just scammed - start the clock';

  @override
  String safeRecElapsed(String time) {
    return '$time since you started';
  }

  @override
  String get safeRecReset => 'Reset';

  @override
  String get safeRec1930 => 'Call 1930 - National Cyber Crime Helpline';

  @override
  String get safeRecPortal => 'Report at cybercrime.gov.in';

  @override
  String get safeRecBlockTitle => 'Block your card / account';

  @override
  String get safeRecBlockSub =>
      'Numbers read on each bank\'s own website (Nov 2026). Double-check on your card.';

  @override
  String get safeRecChecklist => 'Checklist';

  @override
  String get safeRecStepCall1930 => 'Called 1930';

  @override
  String get safeRecStepBank => 'Called my bank; blocked card / UPI';

  @override
  String get safeRecStepPasswords =>
      'Changed UPI PIN, net-banking and email passwords';

  @override
  String get safeRecStepRemote => 'Uninstalled screen-sharing apps';

  @override
  String get safeRecStepPortal => 'Filed a complaint at cybercrime.gov.in';

  @override
  String get safeRecStepKeep => 'Saved the complaint / acknowledgement number';

  @override
  String get safeRecEvidence => 'Evidence pack';

  @override
  String get safeRecEvidenceSub =>
      'Write down what happened. It stays on your phone until you share it.';

  @override
  String get safeRecEvWho => 'Scammer\'s number / UPI ID / link';

  @override
  String get safeRecEvMoney => 'Amount, date and time of each payment';

  @override
  String get safeRecEvApps => 'Apps they asked you to install';

  @override
  String get safeRecEvNotes => 'What happened';

  @override
  String get safeRecShare => 'Share evidence';

  @override
  String get safeRecScreens =>
      'Screenshots: open Gallery, select them and share them to your complaint or bank.';

  @override
  String get safeGuardianIntro =>
      'Choose a family member. When FraudShield sees a scam happening, the STOP screen offers one tap to call or message them. Nothing is sent automatically and no message content is shared.';

  @override
  String get safeGuardianName => 'Name';

  @override
  String get safeGuardianNumber => 'Mobile number';

  @override
  String get safeGuardianSave => 'Save guardian';

  @override
  String get safeGuardianRemove => 'Remove guardian';

  @override
  String safeGuardianSaved(String name) {
    return '$name is your guardian';
  }

  @override
  String get safeGuardianInvalid =>
      'Enter a name and a valid Indian mobile number';

  @override
  String get safeGuardianTest => 'Send a test message';

  @override
  String get safeGuardianTestText =>
      'FraudShield test: you are my guardian. If I am ever in a scam call, FraudShield will help me call or message you.';

  @override
  String get safeUpiHint => 'UPI ID (name@bank) or QR text (upi://pay?...)';

  @override
  String get safeUpiQrNote =>
      'To check a QR code: tap \"Scan QR with camera\" below - you can also choose a QR picture (screenshot or photo) there.';

  @override
  String get safeCheck => 'Check';

  @override
  String get safeVerdictSafe => 'No warning signs found';

  @override
  String get safeVerdictSusp => 'Be careful';

  @override
  String get safeVerdictBad => 'Do not pay';

  @override
  String safeUpiPayee(String vpa) {
    return 'Pays to: $vpa';
  }

  @override
  String get safeReport => 'Report as scam';

  @override
  String threatHistoryOpen(int n) {
    return 'Threat history - $n open';
  }

  @override
  String get safeCommunitySuspicious =>
      'Others reported it too - marked suspicious';

  @override
  String get safeCommunityConfirmed => 'Confirmed scam by FraudShield';

  @override
  String get safeReported => 'Reported - thank you';

  @override
  String get safeReportFailed => 'Could not report right now';

  @override
  String get safeCheckFailed => 'Could not check right now - try again';

  @override
  String get safeCareHint => 'Phone number';

  @override
  String get safeCareBrand => 'Company (optional, e.g. SBI)';

  @override
  String get safeCareOfficial => 'Official number';

  @override
  String get safeCareFake => 'Fake customer-care number';

  @override
  String get safeCareSusp => 'Not an official number';

  @override
  String get safeCareUnknown =>
      'Not in our list - check on the company\'s own website';

  @override
  String get safeCareReal => 'Real numbers';

  @override
  String get safeDrillsIntro =>
      'Short practice rounds. Pick what you would do - there is no right or wrong in front of anyone, just learning.';

  @override
  String safeDrillBest(int score) {
    return 'Best: $score%';
  }

  @override
  String get safeDrillNotPlayed => 'Not played yet';

  @override
  String get safeDrillNext => 'Next';

  @override
  String get safeDrillFinish => 'Finish';

  @override
  String safeDrillResult(int score) {
    return 'You scored $score%';
  }

  @override
  String get safeDrillSafe => 'Safe choice';

  @override
  String get safeDrillRisky => 'Risky choice';

  @override
  String get homeProtected => 'You\'re protected';

  @override
  String homeRingLabel(int on, int total) {
    return '$on of $total protections on';
  }

  @override
  String homeNeedsAttention(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n protections need attention',
      one: '1 protection needs attention',
    );
    return '$_temp0';
  }

  @override
  String get homeProtectedDetail =>
      'All shields are up. FraudShield keeps watching in the background.';

  @override
  String get homeAttentionDetail => 'Turn them on below to stay fully safe.';

  @override
  String get homeQuick => 'Quick actions';

  @override
  String get homeStatus => 'Protection status';

  @override
  String get homeStatusSub => 'Tap a card to check again or turn it on';

  @override
  String get homeTools => 'Tools & help';

  @override
  String get homeAccountSub => 'Stop account takeover and SMS theft';

  @override
  String get homeScamHelp => 'Scam help';

  @override
  String get homeCallGuard => 'Call guard';

  @override
  String get homeCleaner => 'Clean leftovers';

  @override
  String get homeScammed => 'I was scammed';

  @override
  String get ui2LoginPromise =>
      'Stops scams, fake sites and account theft - before they reach you.';

  @override
  String get ui1VpnOptions => 'Privacy & DNS options';

  @override
  String get homeGroupPhone => 'Your phone & apps';

  @override
  String get homeGroupPhoneSub => 'Risky apps, cloning and leftover files';

  @override
  String get homeGroupCalls => 'Calls & messages';

  @override
  String get homeGroupCallsSub => 'Block scam calls, stop SMS theft';

  @override
  String get permTitle => 'Permissions';

  @override
  String permSummary(int allowed, int total) {
    return '$allowed of $total allowed';
  }

  @override
  String permPending(int n) {
    return '$n need your OK - tap to allow';
  }

  @override
  String get permAllDone => 'Everything FraudShield needs is allowed';

  @override
  String get permIntro =>
      'FraudShield asks only for what a protection needs. Tap an item: the exact Android page opens - switch it on and come back.';

  @override
  String get permNeedsOk => 'Needs your OK';

  @override
  String get permAllowed => 'Allowed';

  @override
  String get permByHand => 'Check in phone settings';

  @override
  String get permOptional => 'Optional';

  @override
  String get permAllow => 'Allow';

  @override
  String get permOpen => 'Open';

  @override
  String get permConfirmHint =>
      'Your phone keeps this setting private, so FraudShield cannot see it. Tap Open, choose \"No restrictions\" (or allow it), then tap \"I\'ve done this\".';

  @override
  String get permConfirmDone => 'I\'ve done this';

  @override
  String get permConfirmedByYou => 'On (you confirmed)';

  @override
  String get permOn => 'On';

  @override
  String get permNameNotifications => 'Notifications';

  @override
  String get permWhyNotifications => 'So scam warnings can reach you.';

  @override
  String get permNameFullScreen => 'Full-screen alerts';

  @override
  String get permWhyFullScreen =>
      'Critical warnings show even on the lock screen.';

  @override
  String get permNameNotifAccess => 'Notification access';

  @override
  String get permWhyNotifAccess =>
      'Checks links in your messages and notifications. Message text is never uploaded.';

  @override
  String get permNameFiles => 'All files access';

  @override
  String get permWhyFiles => 'Scans downloaded APK and PDF files for danger.';

  @override
  String get permNamePhone => 'Phone';

  @override
  String get permWhyPhone =>
      'Checks call forwarding and powers the scam alarm.';

  @override
  String get permNameVpn => 'Fake-website protection (VPN)';

  @override
  String get permWhyVpn => 'Blocks fake and dangerous sites in every app.';

  @override
  String get permNameCallScreening => 'Caller ID & spam';

  @override
  String get permWhyCallScreening => 'Lets Call guard stop scam calls.';

  @override
  String get permNameContacts => 'Contacts';

  @override
  String get permWhyContacts => 'Your saved contacts are never blocked.';

  @override
  String get permNameCallLog => 'Call history';

  @override
  String get permWhyCallLog =>
      'Lets FraudShield see the caller\'s number so it can check it against your contacts.';

  @override
  String get permNameUsage => 'Usage access';

  @override
  String get permWhyUsage => 'Notices apps that open by themselves.';

  @override
  String get permNameBattery => 'Battery: no restrictions';

  @override
  String get permWhyBattery => 'Keeps protection running in the background.';

  @override
  String get permNameAutostart => 'Autostart (phone maker setting)';

  @override
  String get permWhyAutostart =>
      'Lets protection start again after a restart. Android cannot show us this one - please check it.';

  @override
  String get qrTitle => 'Scan a QR before you pay';

  @override
  String get qrIntro =>
      'Point the camera at the QR code. FraudShield checks it first - nothing is paid or opened from here.';

  @override
  String get qrScanButton => 'Scan QR with camera';

  @override
  String get qrCameraLabel => 'Camera view for scanning a QR code';

  @override
  String get qrNoCamera =>
      'FraudShield needs the camera only to read the QR code. Allow Camera in settings, then try again.';

  @override
  String get qrCameraError =>
      'The camera could not start. Close other camera apps and try again.';

  @override
  String get qrOpenSettings => 'Open settings';

  @override
  String get qrFound => 'QR code read';

  @override
  String get qrPlainTitle => 'No payment or website in this QR';

  @override
  String get qrPlainBody =>
      'This QR holds only text, so there is nothing to pay or open. Never pay from a QR someone sends to give you money.';

  @override
  String get qrLinkBad => 'Dangerous website - do not open it';

  @override
  String get qrLinkSusp => 'Suspicious website - be careful';

  @override
  String get qrLinkSafe => 'No warning signs found for this website';

  @override
  String qrLinkFakeBrand(String brand, String url) {
    return 'Looks like $brand but is not. Real site: $url';
  }

  @override
  String get qrAgain => 'Scan another QR';

  @override
  String get inboxTitle => 'Notifications';

  @override
  String get searchTitle => 'Search';

  @override
  String get moreMenu => 'More';

  @override
  String get searchHint => 'Search: call, SMS, QR, VPN, speak ...';

  @override
  String searchNothing(String q) {
    return 'Nothing found for \"$q\". Try another word, e.g. call, SMS, UPI, apps.';
  }

  @override
  String get inboxClear => 'Clear all';

  @override
  String get inboxEmpty => 'No FraudShield notifications in the last 36 hours.';

  @override
  String get inboxIntro =>
      'Everything FraudShield told you in the last 36 hours, newest first. Kept on this phone only.';

  @override
  String get inboxWhy => 'Why you got this';

  @override
  String get inboxTodo => 'What to do now';

  @override
  String get inboxRemove => 'Remove this notification';

  @override
  String get inboxClose => 'Close';

  @override
  String get inboxWhyGuardian =>
      'Someone who chose you as their guardian had a scam stopped on their phone. FraudShield tells the guardian at once, with the reason - never the caller\'s number or any message.';

  @override
  String get inboxTodoGuardian =>
      'Call them now and check they are OK. If they already paid or shared a code, help them call 1930.';

  @override
  String get inboxWhyCallEnded =>
      'During a call from a number that is not in your contacts, a scam sign happened: a one-time code arrived, or a screen-sharing, bank / UPI, Gallery, Camera or Files app was opened. Scammers use exactly these steps, so FraudShield ended the call.';

  @override
  String get inboxTodoCallEnded =>
      'Do not call that number back. Never share an OTP or open a screen-sharing app for a caller. If you already paid or shared a code, call 1930 now.';

  @override
  String get inboxWhyCallWarning =>
      'A scam sign happened during a call (a code, a screen-sharing or bank app, the Gallery). The caller is saved in your contacts, so FraudShield only warned you and did not end the call.';

  @override
  String get inboxTodoCallWarning =>
      'If you did not expect this, hang up and call the person back on the number you know. Share no code.';

  @override
  String get inboxWhyFakeSite =>
      'An app or the browser tried to open a website that copies a real brand or is on the list of scam sites. FraudShield blocked it before it loaded.';

  @override
  String get inboxTodoFakeSite =>
      'Do not try to open it another way. Use the real app or type the real website address yourself.';

  @override
  String get inboxWhyDangerousApp =>
      'An app on your phone looks dangerous: it may copy the name of a real app, come from outside the app store, or ask for your SMS or screen.';

  @override
  String get inboxTodoDangerousApp =>
      'Open it in FraudShield (Risky apps) and uninstall it, unless you are sure it is genuine.';

  @override
  String get inboxWhyAppAccess =>
      'An app got access to your SMS (OTPs) or to control your screen - the two things bank-fraud apps need. FraudShield cut that app\'s internet so it cannot send anything out.';

  @override
  String get inboxTodoAppAccess =>
      'If you do not know this app, uninstall it. If you do, remove that access in Settings > Apps.';

  @override
  String get inboxWhyForwarding =>
      'Call forwarding was switched on. Your calls - and bank OTP calls - could go to someone else\'s phone.';

  @override
  String get inboxTodoForwarding =>
      'If you did not switch it on, turn it off at once (Phone settings > Call forwarding) and call your bank.';

  @override
  String get inboxWhyDangerousFile =>
      'A file that arrived on your phone (Download, WhatsApp) looks dangerous - for example an app installer from outside the app store.';

  @override
  String get inboxTodoDangerousFile =>
      'Do not open it. Delete it from the alert or from Leftover files.';

  @override
  String get inboxWhyAccount =>
      'Something happened that is used to take over accounts: a login code you did not ask for, a new device on WhatsApp / Telegram, or a SIM change.';

  @override
  String get inboxTodoAccount =>
      'Never share the code. Open the app and log out other devices; call your operator if your SIM stopped working.';

  @override
  String get inboxWhyOther =>
      'FraudShield sent this to tell you about your phone\'s protection.';

  @override
  String get inboxTodoOther =>
      'Read the message above. Open FraudShield if it asks you to switch something on.';

  @override
  String get inboxWhyCallScreened =>
      'FraudShield\'s call guard looked at an incoming call: it was blocked (a number you or many users reported, or one you blocked), or let through with a note saying who was calling.';

  @override
  String get inboxTodoCallScreened =>
      'Nothing to do. If a call you wanted was blocked, open Call guard and tap \"Not spam\" for that number.';

  @override
  String get inboxWhyFakeSms =>
      'An SMS that talks about a bank, UPI, KYC or an OTP came from an ordinary mobile number. Real banks always send from a registered sender name (like VM-SBIINB), so this is very likely fake.';

  @override
  String get inboxTodoFakeSms =>
      'Do not open its link, call its number or share any code. Delete the SMS; you can report the number at sancharsaathi.gov.in (Chakshu).';

  @override
  String get inboxWhyAdSpam =>
      'An app just got the right to show its own pop-ups or ads over other apps (or full-screen notifications). Apps that misuse this flood you with ads and fake \"virus\" warnings.';

  @override
  String get inboxTodoAdSpam =>
      'If you allowed it yourself for a reason, nothing to do. If not, tap the alert (or open Risky apps) and switch that permission off.';

  @override
  String get inboxWhyProtection =>
      'One of FraudShield\'s protections stopped working - for example web protection was switched off, notification access was removed, you were signed out or the server could not be reached for a long time.';

  @override
  String get inboxTodoProtection =>
      'Open FraudShield; the home screen shows what is off and a button to switch it back on. If it was the server, just keep the internet on - FraudShield catches up by itself.';

  @override
  String get inboxWhySim =>
      'Something changed with your SIM: it was removed and put back, a different SIM was put in, or it had no network for a long time while Wi-Fi worked. Scammers move a victim\'s number to their own SIM (SIM swap) to receive bank OTPs.';

  @override
  String get inboxTodoSim =>
      'If you did it yourself, nothing to do. If not, call your operator at once from another phone and ask your bank to block net banking / UPI.';

  @override
  String get inboxWhyWeekly =>
      'Once a week FraudShield sums up what it stopped on this phone: fake sites, scam calls and tracker / ad requests. The counts are made on your phone only.';

  @override
  String get inboxTodoWeekly =>
      'Nothing to do. Tap \"Your week with FraudShield\" on the home screen to see the details.';

  @override
  String get inboxWhyCleanup =>
      'FraudShield found files that apps you removed left behind, or old app installers you no longer need.';

  @override
  String get inboxTodoCleanup =>
      'Open Leftover files, check the list and delete what you do not need. Nothing is deleted without you.';

  @override
  String get qrFromImage => 'Choose a QR picture (screenshot or photo)';

  @override
  String get qrNoQrInImage =>
      'No QR code found in this picture. Choose a clearer picture, or scan the QR with the camera.';

  @override
  String get weekTitle => 'Your week with FraudShield';

  @override
  String get weekTileSub => 'What was stopped in the last 7 days';

  @override
  String get weekIntro =>
      'The last 7 days on this phone: what FraudShield stopped and what still needs you.';

  @override
  String get weekQuiet => 'A quiet week - nothing dangerous reached you.';

  @override
  String weekStopped(int n) {
    return '$n dangerous sites and calls stopped this week';
  }

  @override
  String weekSites(int n) {
    return '$n fake or scam websites blocked';
  }

  @override
  String weekCalls(int n) {
    return '$n scam or spam calls blocked or silenced';
  }

  @override
  String weekTrackers(int n) {
    return '$n tracker and ad requests blocked';
  }

  @override
  String weekThreats(int n, int open) {
    return '$n new threats this week · $open still open';
  }

  @override
  String get weekThreatsOffline =>
      'Threat history could not be loaded (no internet)';

  @override
  String weekPermsTitle(int n) {
    return '$n protections are switched off';
  }

  @override
  String get weekPermsBody =>
      'Some protection cannot work until you allow it. It takes a minute.';

  @override
  String get weekPermsFix => 'Fix now';

  @override
  String get weekAllOn => 'Every protection is on.';

  @override
  String get accTitle => 'Who can access my phone';

  @override
  String get accTileSub =>
      'Apps that read SMS / OTPs or control your screen - stop them';

  @override
  String get accIntro =>
      'Apps that can read your SMS and OTPs, see or control your screen, or let someone else in. Stop anything you did not allow.';

  @override
  String accSummary(int high, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total apps',
      one: '1 app',
    );
    return '$high need attention · $_temp0 listed';
  }

  @override
  String get accHigh => 'Can steal OTPs or control your phone';

  @override
  String get accMedium => 'Worth checking';

  @override
  String get accNone =>
      'No app can read your SMS, control your screen or remote-control your phone.';

  @override
  String get accFailed =>
      'The list of apps could not be read. Pull down to try again.';

  @override
  String get accKindScreen => 'Sees & controls screen';

  @override
  String get accKindRemote => 'Remote control app';

  @override
  String get accKindSms => 'Reads SMS & OTPs';

  @override
  String get accKindNotif => 'Reads notifications';

  @override
  String get accKindOverlay => 'Draws over apps';

  @override
  String get accKindAdmin => 'Device admin';

  @override
  String get accKindAds => 'Floods ads';

  @override
  String get accBlockInternet => 'Block its internet now';

  @override
  String get accAllowInternet => 'Allow internet again';

  @override
  String get accNetBlocked => 'Internet blocked';

  @override
  String get accAutoBlocked => 'Blocked by FraudShield';

  @override
  String get accNotFromPlay => 'Not installed from Google Play';

  @override
  String accRemove(String what) {
    return 'Remove: $what';
  }

  @override
  String get accLimit =>
      'Blocking its internet stops an app sending your OTPs or screen anywhere. Android does not let any app switch another app off - to remove its access for good, use Remove or Uninstall.';

  @override
  String get permNameOverlay => 'Show warnings over other apps';

  @override
  String get permWhyOverlay =>
      'When you tap a fake or scam link, FraudShield blocks it and shows its red warning page right on top of the browser - instead of only a notification.';

  @override
  String get permNameBgPopup => 'Pop-up windows in background (Xiaomi)';

  @override
  String get permWhyBgPopup =>
      'Xiaomi also needs \"Display pop-up windows while running in the background\" for the warning page to appear over the browser.';

  @override
  String get secWaAlertTitle =>
      'Someone may be trying to get into your WhatsApp';

  @override
  String secWaAlertBody(String what, String time) {
    return '$what at $time. Do the two highlighted steps now.';
  }

  @override
  String get secWaWhatCode => 'A WhatsApp login code you did not ask for';

  @override
  String get secWaWhatDevice => 'A new device or session on your WhatsApp';

  @override
  String get secWaClearTitle => 'No suspicious WhatsApp activity found';

  @override
  String get secWaClearBody =>
      'FraudShield watches for new linked devices and login codes. Finish the checklist so nobody can take over.';

  @override
  String get secWaUnknown =>
      'Could not check right now - the checklist below still works.';

  @override
  String get secChecklist => 'Your safety checklist';

  @override
  String secProgress(int done, int total) {
    return '$done of $total done';
  }

  @override
  String get secOpenWa => 'Open WhatsApp';

  @override
  String get secDone => 'Done';

  @override
  String get secOptional => 'Optional';

  @override
  String get secDoNow => 'Do this now';

  @override
  String get secWaLinkedTitle => 'Log out devices you don\'t know';

  @override
  String get secWaLinkedBody =>
      'WhatsApp > tap ⋮ (3 dots) > Linked devices > tap any device you don\'t recognise > Log out.';

  @override
  String get secWaPinTitle => 'Turn on two-step verification';

  @override
  String get secWaPinBody =>
      'Settings > Account > Two-step verification > Turn on > choose a 6-digit PIN only you know.';

  @override
  String get secWaEmailTitle => 'Add a recovery email';

  @override
  String get secWaEmailBody =>
      'In two-step verification, add your email address - then only you can reset the PIN.';

  @override
  String get secWaNotifTitle => 'Turn on security notifications';

  @override
  String get secWaNotifBody =>
      'Settings > Account > Security notifications > On. WhatsApp then tells you when something changes.';

  @override
  String get secWaPasskeyTitle => 'Add a passkey';

  @override
  String get secWaPasskeyBody =>
      'Settings > Account > Passkeys > Create passkey. Your screen lock then protects every login.';

  @override
  String get secWaReregTitle => 'If someone took your account';

  @override
  String get secWaReregBody =>
      'Open WhatsApp and register your number again with the SMS code. The other person is logged out at once. Never share that code with anyone.';

  @override
  String get secNotInstalled => 'WhatsApp is not installed on this phone';

  @override
  String get secReviewPerms => 'Review permissions';

  @override
  String get secSmsAppsTitle => 'Apps that can read or send your SMS';

  @override
  String get secSmsNone => 'No app can read your SMS except the system';

  @override
  String get secSmsCheckFailed => 'Could not list the apps right now.';

  @override
  String get secFwdOperatorTitle => 'Forwarding at your mobile operator';

  @override
  String get secFwdOperatorBody =>
      'Call forwarding can be checked and switched off with standard codes - FraudShield opens your dialer, you press call. SMS forwarding services differ by operator: ask customer care (below).';

  @override
  String get secFwdCheck => 'Check call forwarding (*#21#)';

  @override
  String get secFwdCancel => 'Switch off all forwarding (##002#)';

  @override
  String get authForgot => 'Forgot password?';

  @override
  String get authNotSetUp =>
      'Sign-up with email is not switched on yet on our side. Please try again later.';

  @override
  String get authConfirmPassword => 'Confirm password';

  @override
  String leakPwFound(int n) {
    return 'This password appeared in data leaks $n times - choose another one';
  }

  @override
  String get leakTitle => 'Has my password leaked?';

  @override
  String get leakTileSub => 'Check a password against known data leaks';

  @override
  String get leakIntro =>
      'Criminals try leaked passwords on bank, email and UPI apps. Check yours - the password never leaves your phone.';

  @override
  String get leakPasswordLabel => 'Password to check';

  @override
  String get leakCheckButton => 'Check';

  @override
  String leakFoundTitle(int n) {
    return 'Leaked $n times - change it now';
  }

  @override
  String get leakFoundBody =>
      'Change this password everywhere you use it, starting with email, bank and UPI apps. Never reuse it.';

  @override
  String get leakCleanTitle => 'Not found in known leaks';

  @override
  String get leakCleanBody =>
      'Good. Still use a different password for every important account.';

  @override
  String get leakUnknownTitle => 'Could not check right now';

  @override
  String get leakUnknownBody => 'Check your internet and try again.';

  @override
  String get leakPrivacy =>
      'How it works: the password is scrambled on your phone and only the first 5 characters of that code are sent to Have I Been Pwned - never the password itself.';

  @override
  String get authPwMatch => 'Passwords match';

  @override
  String get authPwMismatch =>
      'Passwords do not match - type the same password twice';

  @override
  String get authShowPassword => 'Show password';

  @override
  String get authHidePassword => 'Hide password';

  @override
  String authResetSent(String email) {
    return 'We sent a password reset link to $email.';
  }

  @override
  String get authEnterEmailFirst => 'Enter your email address first';

  @override
  String get authGoogle => 'Continue with Google';

  @override
  String get authSignedInElsewhere =>
      'Your account was signed in on another phone, so FraudShield signed out here. FraudShield works on one phone at a time - sign in again to protect this phone.';

  @override
  String get authOr => 'or';

  @override
  String get authGoogleNotSetUp =>
      'Google sign-in is not available yet. Please use email and password.';

  @override
  String get authVerifyTitle => 'Verify your email';

  @override
  String authVerifyBody(String email) {
    return 'We sent a link to $email. Open it, then come back and tap \"I\'ve verified\".';
  }

  @override
  String get authCheckSpam => 'Can\'t find it? Look in Spam or Promotions.';

  @override
  String get authResend => 'Send the email again';

  @override
  String get authResent => 'Email sent again.';

  @override
  String get authVerifiedBtn => 'I\'ve verified';

  @override
  String get authNotYet =>
      'Not verified yet - open the link in the email first.';

  @override
  String get authOtherAccount => 'Use a different account';

  @override
  String get authEmailInvalid =>
      'Enter a valid email address, like name@example.com';

  @override
  String get authPw8 => 'Use at least 8 characters';

  @override
  String get authPwMax => 'Use at most 72 characters';

  @override
  String get authPwMix => 'Use letters and numbers together';

  @override
  String get authPwCommon => 'This password is too common - choose another';

  @override
  String get authPwName => 'Do not use your email name in the password';

  @override
  String authStrength(String level) {
    return 'Password strength: $level';
  }

  @override
  String get authWeak => 'weak';

  @override
  String get authFair => 'fair';

  @override
  String get authGood => 'good';

  @override
  String get authStrong => 'strong';

  @override
  String get authTooMany =>
      'Too many attempts. Please wait a few minutes and try again.';

  @override
  String get authFailed => 'Sign-in did not work. Please try again.';

  @override
  String get secFwdChecking => 'Asking your network...';

  @override
  String get secFwdOn => 'Forwarding is ON - calls or SMS go to another number';

  @override
  String get secFwdAllOff => 'Your network says nothing is forwarded';

  @override
  String get secFwdUnreadable =>
      'Your network\'s answer could not be read - use the buttons below';

  @override
  String get secFwdRefusedTitle => 'Your network refused the request';

  @override
  String get secFwdRefusedBody =>
      'Some networks (often Vi and Jio on 4G) answer \"Unexpected response from network\". Try this:\n1. Turn mobile data ON and try again.\n2. Settings > SIM > Preferred network type: choose one with 2G, then try again.\n3. Still not working? Call your operator (Vi 199, Jio 198, Airtel 121) and say: \"Please turn off all call and SMS forwarding on my number.\"';

  @override
  String get secFwdForwarded => 'forwarded';

  @override
  String get secFwdNotForwarded => 'not forwarded';

  @override
  String get secFwdRecheck => 'Check again';

  @override
  String get secFwdTurnOff => 'Turn off all forwarding';

  @override
  String get secFwdOffTitle => 'Turn off all forwarding?';

  @override
  String get secFwdOffBody =>
      'FraudShield asks your network to stop ALL call and SMS forwarding. This also removes forwarding to voicemail if you use it - you can set that up again later.';

  @override
  String get secFwdOffConfirm => 'Turn off';

  @override
  String get gaTitle => 'Automatic alerts for family';

  @override
  String get gaIntro =>
      'When FraudShield stops a scam, your family can get an alert by themselves - only who and when, never the message, link or number.';

  @override
  String get gaGetMyAlerts => 'Let a family member get my alerts';

  @override
  String get gaGetMyAlertsBody =>
      'Make a code and give it to them (up to 3 people). They type it into their FraudShield.';

  @override
  String get gaMyName => 'Your name, as they will see it';

  @override
  String get gaMyNameHint => 'e.g. Papa, Maa, Asha';

  @override
  String get gaMakeCode => 'Make a code';

  @override
  String get gaCodeIs => 'Code for your family member:';

  @override
  String get gaCodeValid => 'Works once, for 24 hours';

  @override
  String get gaShare => 'Send the code';

  @override
  String gaShareText(String code) {
    return 'Please protect me in FraudShield: open FraudShield > Scam help > Family guardian > Protect a family member, and enter this code: $code';
  }

  @override
  String get gaProtectSomeone => 'Protect a family member';

  @override
  String get gaProtectSomeoneBody =>
      'Enter the code they made. You will get an alert whenever FraudShield stops a scam on their phone.';

  @override
  String get gaEnterCode => 'Their 8-letter code';

  @override
  String get gaAccept => 'Start protecting';

  @override
  String gaYouProtect(String name) {
    return 'You protect $name';
  }

  @override
  String get gaRemove => 'Remove this link';

  @override
  String get gaCodeNotFound =>
      'This code is wrong or has expired - ask them to make a new one.';

  @override
  String get gaLimit => 'Already 3 guardians (or already linked)';

  @override
  String get gaBadInput =>
      'Please check the name or code (you cannot use your own code).';

  @override
  String get permNameCallCut => 'End scam calls automatically';

  @override
  String get permWhyCallCut =>
      'Lets FraudShield hang up a call from an unsaved number when a scam sign appears (an OTP arrives, a screen-sharing app opens). Saved contacts are never cut.';

  @override
  String get csTitle => 'Call Shield - end scam calls';

  @override
  String get csIntro =>
      'FraudShield hangs up for you when a call from an unsaved number turns into a scam. Saved contacts are never cut.';

  @override
  String get csOtp => 'OTP arrives during the call';

  @override
  String get csOtpBody =>
      'A code from your bank arrives while an unsaved number is on the line: the call is ended at once.';

  @override
  String get csRemote => 'Screen-sharing app opened during the call';

  @override
  String get csRemoteBody =>
      'AnyDesk, TeamViewer and similar apps opened while an unsaved number is on the line: the call is ended.';

  @override
  String get csVideo => 'Decline unknown video calls';

  @override
  String get csVideoBody =>
      'WhatsApp, Telegram, Signal, Skype, IMO, Botim video calls from unsaved numbers are declined - \"police\" video calls are a scam.';

  @override
  String get csAllVoip => 'Decline ALL unknown internet calls';

  @override
  String get csAllVoipBody =>
      'Every WhatsApp / Telegram / Signal call (voice and video) from an unsaved number is declined. Saved contacts are never declined. Switch off if you expect calls from new numbers (delivery, new contacts).';

  @override
  String get csSettingsSub => 'Cut scam calls · warning screen · read aloud';

  @override
  String get csLoadFailed => 'Settings could not be loaded - tap to try again';

  @override
  String get csShowWarning => 'Show a warning after a scam call is cut';

  @override
  String get csShowWarningBody =>
      'Opens the red STOP screen with what to do next. Off: the call is still cut and saved in Threat history, only a short notification remains.';

  @override
  String get csSpeakWarning => 'Read the warning aloud';

  @override
  String get csSpeakWarningBody =>
      'The phone speaks the STOP warning. Off by default - the warning appears silently.';

  @override
  String get csBankWarn =>
      'Banking app opened during an unknown call: you get a warning, the call is not ended.';

  @override
  String get csBank => 'Bank or UPI app opened during the call';

  @override
  String get csBankBody =>
      'PhonePe, Google Pay, Paytm, your bank app ... opened while an unsaved number is on the line (phone or WhatsApp call): the call is ended. Switch off to get only a warning.';

  @override
  String get csNeedEndCalls =>
      'Allow \"End scam calls automatically\" on the Permissions page';

  @override
  String get csNeedContacts =>
      'Allow Contacts and Call log, so saved contacts are recognised (until then no normal call is ended)';

  @override
  String get csNeedNotif =>
      'Allow notification access (OTPs and chat-app calls)';

  @override
  String get csNeedUsage =>
      'Allow usage access (to see a screen-sharing app open)';

  @override
  String get csHonest =>
      'FraudShield never listens to calls - no app on Android can. It acts on what the phone can see: codes arriving, apps opening, who is calling.';

  @override
  String get csEndedHeadline => 'FraudShield ended the call to protect you';

  @override
  String get csArrestHeadline => 'Police never arrest anyone on a video call';

  @override
  String get csArrestStep1 =>
      'Police, CBI, ED or customs never question or arrest anyone on a video call - this is a scam';

  @override
  String get csArrestStep2 =>
      'Do not pay any fine, deposit or \"verification\" money';

  @override
  String get csArrestStep3 => 'Do not stay on the call or keep the camera on';

  @override
  String get csOtpStep1 =>
      'Never share an OTP - not with your bank, police, or anyone on a call';

  @override
  String get csRemoteStep1 =>
      'Close the screen-sharing app (AnyDesk, TeamViewer...) and uninstall it';

  @override
  String get qrOtherAppTitle =>
      'This QR opens another app or a setting - do not open it';

  @override
  String get qrOtherAppBody =>
      'It is not a payment and not a web page. Codes like this can install apps, call or message numbers, or change Wi-Fi. Do not open it unless you know who made it.';

  @override
  String get qrTooLongTitle => 'Too long for a payment - suspicious';

  @override
  String get qrTooLongBody =>
      'This code is far longer than any real payment QR. Do not pay with it.';

  @override
  String weekSitesAtLeast(int n) {
    return 'At least $n fake sites blocked (the phone keeps the last 50)';
  }

  @override
  String weekMalware(int n) {
    return '$n connections to malware sites blocked';
  }

  @override
  String get msgTextCheckTitle => 'Check message text for scams';

  @override
  String get msgTextCheckBody =>
      'WhatsApp, Telegram, SMS and other chat apps: the text of a new message is checked by FraudShield\'s model on your phone. The text is never sent anywhere. Apps you turn off below are skipped.';

  @override
  String get msgTextCheckSwitch => 'Warn me about scam messages';

  @override
  String get inboxWhyScamMessage =>
      'A new message in a chat app or SMS reads like a known scam (for example a KYC block, prize, parcel, job or refund message). FraudShield\'s model checked the text on your phone only.';

  @override
  String get inboxTodoScamMessage =>
      'Do not reply, open its link, pay or share any code. If it claims to be your bank or a company, call them on the number printed on your card or their official website. Block and report the sender.';

  @override
  String get blockedNoInternet =>
      'Blocked by FraudShield - this site has no internet access on your phone';

  @override
  String get termsOfUse => 'Terms of use';

  @override
  String get readTermsOfUse => 'Read the terms of use';

  @override
  String get consentAgreeNote =>
      'By tapping \"Agree and continue\" you accept FraudShield\'s Terms of Use and Privacy Policy. You must be 18 or older.';

  @override
  String get openSourceLicences => 'Open-source licences';

  @override
  String get blockStatsLatest => 'Latest blocks';

  @override
  String get blockStatsSeeAll => 'See every block';

  @override
  String get permAllowAll => 'Allow all';

  @override
  String get permAllowAllHint =>
      'One tap: FraudShield opens each setting in turn. Just tap Allow, or switch FraudShield on, and come back - the next one opens by itself.';

  @override
  String permStep(int step, int total, String name) {
    return 'Step $step of $total: $name - tap Allow or switch FraudShield on, then come back';
  }

  @override
  String permDidYou(String name) {
    return 'Did you turn on \"$name\"?';
  }

  @override
  String get permYesDone => 'Yes, done';

  @override
  String get permNotNow => 'Not now';

  @override
  String get permGuidedFinished =>
      'Done. Anything you skipped stays in the list below - tap it any time.';

  @override
  String get permSheetTitle => 'Turn on FraudShield\'s protection';

  @override
  String get permSheetIntro =>
      'Everything ticked is switched on step by step. Android lets only you flip some switches - FraudShield opens each page for you.';

  @override
  String get permSheetPopup => 'Quick pop-up: tap Allow';

  @override
  String get permSheetSettings =>
      'Opens a settings page: switch FraudShield on';

  @override
  String permSheetAllow(int n) {
    return 'Allow ($n)';
  }

  @override
  String get trustLinksTitle => 'Suspicious links';

  @override
  String get trustLinksBody =>
      'Known fake sites (like a fake bank page) are always blocked. These choices are only about links FraudShield finds suspicious.';

  @override
  String get trustOpenSwitch => 'Let me open suspicious links after a warning';

  @override
  String get trustOpenOn =>
      'On: you still get the alert. Tapping the link shows the warning with \"Open anyway\" - after you confirm, it opens.';

  @override
  String get trustOpenOff =>
      'Off: suspicious links are blocked and cannot be opened.';

  @override
  String get trustChatsTitle => 'Trusted chats';

  @override
  String get trustChatsBody =>
      'Links and files (PDF, documents, APK) from these chats are not flagged: suspicious links open normally and their files stay where they are. Only a known fake site or known malware is still stopped - a friend\'s hacked account is a common trick. WhatsApp: the phone number. Telegram and others: the chat or channel name exactly as shown (Telegram does not share user IDs with other apps). Anyone can copy a name, so prefer numbers.';

  @override
  String get trustChatApp => 'App';

  @override
  String get trustChatId => 'Phone number or chat name';

  @override
  String get trustChatAdd => 'Add trusted chat';

  @override
  String trustChatRemove(String name) {
    return 'Remove $name';
  }

  @override
  String get trustChatEmpty => 'Enter a phone number or the chat name';

  @override
  String get trustChatHacked =>
      'It came from a chat you trust - that account may have been hacked.';

  @override
  String get trustAppWhatsapp => 'WhatsApp';

  @override
  String get trustAppTelegram => 'Telegram';

  @override
  String get trustAppSignal => 'Signal';

  @override
  String get trustAppInstagram => 'Instagram';

  @override
  String get trustAppMessenger => 'Messenger';

  @override
  String get trustAppSms => 'SMS';

  @override
  String get trustAppAny => 'Any app';

  @override
  String get trustRecentTitle => 'Recently seen chats - tap one to trust it';

  @override
  String trustListTitle(int n) {
    return 'Trusted ($n) - tap ✕ to check that chat again';
  }

  @override
  String get ltGuideTitle => 'How link protection works';

  @override
  String get ltGuide1 =>
      'FraudShield checks every link that arrives in WhatsApp, Telegram, SMS and other apps.';

  @override
  String get ltGuide2 =>
      'Known fake sites (a fake bank or KYC page) are always blocked - in every browser and app.';

  @override
  String get ltGuide3 =>
      'Suspicious links are blocked. If you like, they can open after a warning - your choice below.';

  @override
  String get ltGuide4 =>
      'Trusted chats: links and files from family and friends you add here are not flagged.';

  @override
  String get ltNoAccessTitle => 'Link checks are off';

  @override
  String get ltNoAccessBody =>
      'FraudShield needs notification access to see the links in your chats.';

  @override
  String get ltNoAccessAction => 'Turn on';

  @override
  String get ltTileTitle => 'Trusted chats & suspicious links';

  @override
  String ltTileBlocked(int n) {
    return '$n trusted chats · suspicious links blocked';
  }

  @override
  String ltTileOpen(int n) {
    return '$n trusted chats · suspicious links open after a warning';
  }

  @override
  String get inboxWhySuspiciousSite =>
      'FraudShield found warning signs on this link or site (for example a new or risky web address), so it is blocked to be safe. It is not on the list of known fake sites.';

  @override
  String get inboxTodoSuspiciousSite =>
      'Open it only if you know the sender. You can let such links open after a warning, or trust that chat, in Link protection. Never enter a password, OTP, PIN or card details there.';
}
