import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hi')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'FraudShield'**
  String get appTitle;

  /// No description provided for @threatHistory.
  ///
  /// In en, this message translates to:
  /// **'Threat history'**
  String get threatHistory;

  /// No description provided for @linkSettings.
  ///
  /// In en, this message translates to:
  /// **'Link settings'**
  String get linkSettings;

  /// No description provided for @logOut.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logOut;

  /// No description provided for @allow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get allow;

  /// No description provided for @grantAccess.
  ///
  /// In en, this message translates to:
  /// **'Grant access'**
  String get grantAccess;

  /// No description provided for @permNotifTitle.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications'**
  String get permNotifTitle;

  /// No description provided for @permNotifBody.
  ///
  /// In en, this message translates to:
  /// **'Android 13+ blocks all alerts until you allow notifications. Without it FraudShield cannot warn you.'**
  String get permNotifBody;

  /// No description provided for @permLinkTitle.
  ///
  /// In en, this message translates to:
  /// **'Enable link & ad monitoring'**
  String get permLinkTitle;

  /// No description provided for @permLinkBody.
  ///
  /// In en, this message translates to:
  /// **'Grant Notification Access so FraudShield can scan links sent via WhatsApp, Telegram, SMS and count ad spam. Message text is never uploaded.'**
  String get permLinkBody;

  /// No description provided for @permFilesTitle.
  ///
  /// In en, this message translates to:
  /// **'Enable file protection'**
  String get permFilesTitle;

  /// No description provided for @permFilesBody.
  ///
  /// In en, this message translates to:
  /// **'Allow storage access (\"All files access\" on Android 11 and newer) so FraudShield can scan downloaded APK/PDF files. Only hash and file name are sent.'**
  String get permFilesBody;

  /// No description provided for @permPhoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Phone permission'**
  String get permPhoneTitle;

  /// No description provided for @permPhoneBody.
  ///
  /// In en, this message translates to:
  /// **'Needed to check call forwarding with your carrier.'**
  String get permPhoneBody;

  /// No description provided for @permUsageTitle.
  ///
  /// In en, this message translates to:
  /// **'Find apps that open by themselves (optional)'**
  String get permUsageTitle;

  /// No description provided for @permUsageBody.
  ///
  /// In en, this message translates to:
  /// **'Allow Usage Access so FraudShield can notice apps that pop up without you tapping them. Only a count per app is kept; nothing leaves your phone except that count.'**
  String get permUsageBody;

  /// No description provided for @offlineTitle.
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach the FraudShield server'**
  String get offlineTitle;

  /// No description provided for @offlineBody.
  ///
  /// In en, this message translates to:
  /// **'Link and file checks are kept and retried automatically. Tap a tile to try again.'**
  String get offlineBody;

  /// No description provided for @threatsSaved.
  ///
  /// In en, this message translates to:
  /// **'This is the saved list from {time}. It updates by itself when the internet is back.'**
  String threatsSaved(String time);

  /// No description provided for @offlineSavedBody.
  ///
  /// In en, this message translates to:
  /// **'Showing the last results (from {time}). Call, SMS and app-access protection keep working on the phone; everything else updates by itself when the internet is back.'**
  String offlineSavedBody(String time);

  /// No description provided for @couldntCheck.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t check right now - tap to retry'**
  String get couldntCheck;

  /// No description provided for @checking.
  ///
  /// In en, this message translates to:
  /// **'checking...'**
  String get checking;

  /// No description provided for @callForwarding.
  ///
  /// In en, this message translates to:
  /// **'Call forwarding'**
  String get callForwarding;

  /// No description provided for @cloneRemote.
  ///
  /// In en, this message translates to:
  /// **'Clone / remote access'**
  String get cloneRemote;

  /// No description provided for @riskyApps.
  ///
  /// In en, this message translates to:
  /// **'Risky / ad-spam apps'**
  String get riskyApps;

  /// No description provided for @linkProtection.
  ///
  /// In en, this message translates to:
  /// **'Link protection'**
  String get linkProtection;

  /// No description provided for @fileProtection.
  ///
  /// In en, this message translates to:
  /// **'File protection'**
  String get fileProtection;

  /// No description provided for @statusOn.
  ///
  /// In en, this message translates to:
  /// **'ON'**
  String get statusOn;

  /// No description provided for @statusOff.
  ///
  /// In en, this message translates to:
  /// **'OFF'**
  String get statusOff;

  /// No description provided for @statusActive.
  ///
  /// In en, this message translates to:
  /// **'ACTIVE'**
  String get statusActive;

  /// No description provided for @statusOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get statusOk;

  /// No description provided for @statusRisk.
  ///
  /// In en, this message translates to:
  /// **'RISK {score}'**
  String statusRisk(String score);

  /// No description provided for @fwdUnavailable.
  ///
  /// In en, this message translates to:
  /// **'UNAVAILABLE - can\'t query your carrier from the app'**
  String get fwdUnavailable;

  /// No description provided for @vpnBankTitle.
  ///
  /// In en, this message translates to:
  /// **'Bank app says \"turn off VPN\"?'**
  String get vpnBankTitle;

  /// No description provided for @vpnBankBypass.
  ///
  /// In en, this message translates to:
  /// **'Let bank & UPI apps skip web protection'**
  String get vpnBankBypass;

  /// No description provided for @vpnBankBypassSub.
  ///
  /// In en, this message translates to:
  /// **'Most bank apps then open normally. Calls, SMS and app checks still protect you.'**
  String get vpnBankBypassSub;

  /// No description provided for @vpnPauseBody.
  ///
  /// In en, this message translates to:
  /// **'Still not opening? Pause web protection for 10 minutes - it switches back on by itself.'**
  String get vpnPauseBody;

  /// No description provided for @vpnPause10.
  ///
  /// In en, this message translates to:
  /// **'Pause 10 minutes'**
  String get vpnPause10;

  /// No description provided for @vpnPausedUntil.
  ///
  /// In en, this message translates to:
  /// **'Web protection is paused. It switches back on at {time}.'**
  String vpnPausedUntil(String time);

  /// No description provided for @vpnResumeNow.
  ///
  /// In en, this message translates to:
  /// **'Switch back on now'**
  String get vpnResumeNow;

  /// No description provided for @vpnPauseLockdown.
  ///
  /// In en, this message translates to:
  /// **'Cannot pause: your phone\'s \"Block connections without VPN\" setting would cut the internet.'**
  String get vpnPauseLockdown;

  /// No description provided for @fwdWatching.
  ///
  /// In en, this message translates to:
  /// **'Watched automatically - you are alerted the moment it is switched on'**
  String get fwdWatching;

  /// No description provided for @fwdFoundOnPhone.
  ///
  /// In en, this message translates to:
  /// **'Found on this phone: a forwarding code was dialled or the phone shows forwarding is on.'**
  String get fwdFoundOnPhone;

  /// No description provided for @fwdUnknown.
  ///
  /// In en, this message translates to:
  /// **'UNKNOWN - carrier answer not understood'**
  String get fwdUnknown;

  /// No description provided for @fwdCarrierSaid.
  ///
  /// In en, this message translates to:
  /// **'UNKNOWN - carrier answer not understood\nCarrier said: \"{text}\"'**
  String fwdCarrierSaid(String text);

  /// No description provided for @checkManually.
  ///
  /// In en, this message translates to:
  /// **'Check manually'**
  String get checkManually;

  /// No description provided for @fwdCheckInSettings.
  ///
  /// In en, this message translates to:
  /// **'Check in phone settings'**
  String get fwdCheckInSettings;

  /// No description provided for @carrierReplies.
  ///
  /// In en, this message translates to:
  /// **'Carrier replies'**
  String get carrierReplies;

  /// No description provided for @carrierRepliesBody.
  ///
  /// In en, this message translates to:
  /// **'Phone numbers are masked. Nothing was sent.\nCopy this and add your carrier name and whether forwarding was ON.\n\n{json}'**
  String carrierRepliesBody(String json);

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @ignoredAppsTitle.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 ignored app} other{{n} ignored apps}}'**
  String ignoredAppsTitle(int n);

  /// No description provided for @ignoredAppsBody.
  ///
  /// In en, this message translates to:
  /// **'You chose not to be warned about these. Tap \"Warn me again\" if that was a mistake.'**
  String get ignoredAppsBody;

  /// No description provided for @unignore.
  ///
  /// In en, this message translates to:
  /// **'Warn me again'**
  String get unignore;

  /// No description provided for @accountSecurity.
  ///
  /// In en, this message translates to:
  /// **'Account security'**
  String get accountSecurity;

  /// No description provided for @secureWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'Secure WhatsApp'**
  String get secureWhatsApp;

  /// No description provided for @secureWhatsAppSub.
  ///
  /// In en, this message translates to:
  /// **'Log out all other devices'**
  String get secureWhatsAppSub;

  /// No description provided for @secureTelegram.
  ///
  /// In en, this message translates to:
  /// **'Secure Telegram'**
  String get secureTelegram;

  /// No description provided for @secureTelegramSub.
  ///
  /// In en, this message translates to:
  /// **'Terminate other sessions'**
  String get secureTelegramSub;

  /// No description provided for @smsForwarding.
  ///
  /// In en, this message translates to:
  /// **'SMS forwarding'**
  String get smsForwarding;

  /// No description provided for @smsForwardingSub.
  ///
  /// In en, this message translates to:
  /// **'Cannot be read by apps - see how to check'**
  String get smsForwardingSub;

  /// No description provided for @smsReaders.
  ///
  /// In en, this message translates to:
  /// **'Apps that can read my SMS'**
  String get smsReaders;

  /// No description provided for @smsReadersSub.
  ///
  /// In en, this message translates to:
  /// **'Find OTP-stealing apps'**
  String get smsReadersSub;

  /// No description provided for @secureAccount.
  ///
  /// In en, this message translates to:
  /// **'Secure account'**
  String get secureAccount;

  /// No description provided for @iUnderstand.
  ///
  /// In en, this message translates to:
  /// **'I understand'**
  String get iUnderstand;

  /// No description provided for @ignore.
  ///
  /// In en, this message translates to:
  /// **'Ignore'**
  String get ignore;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'Password (min 8)'**
  String get passwordHint;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @haveAccount.
  ///
  /// In en, this message translates to:
  /// **'Have an account? Login'**
  String get haveAccount;

  /// No description provided for @newHere.
  ///
  /// In en, this message translates to:
  /// **'New here? Register'**
  String get newHere;

  /// No description provided for @signingIn.
  ///
  /// In en, this message translates to:
  /// **'Signing in'**
  String get signingIn;

  /// No description provided for @wrongPassword.
  ///
  /// In en, this message translates to:
  /// **'Wrong email or password'**
  String get wrongPassword;

  /// No description provided for @emailTaken.
  ///
  /// In en, this message translates to:
  /// **'Email already registered'**
  String get emailTaken;

  /// No description provided for @errOffline.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. FraudShield keeps watching; checks that need the server will retry automatically.'**
  String get errOffline;

  /// No description provided for @errTooMany.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait a minute and try again.'**
  String get errTooMany;

  /// No description provided for @errSession.
  ///
  /// In en, this message translates to:
  /// **'Your session has ended. Please log in again.'**
  String get errSession;

  /// No description provided for @errServer.
  ///
  /// In en, this message translates to:
  /// **'FraudShield server problem. Please try again in a few minutes.'**
  String get errServer;

  /// No description provided for @errGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errGeneric;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @noThreats.
  ///
  /// In en, this message translates to:
  /// **'No threats found. You are safe.'**
  String get noThreats;

  /// No description provided for @resolve.
  ///
  /// In en, this message translates to:
  /// **'Resolve'**
  String get resolve;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'Phone default'**
  String get languageSystem;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageHindi.
  ///
  /// In en, this message translates to:
  /// **'हिन्दी (Hindi)'**
  String get languageHindi;

  /// No description provided for @wizTitle.
  ///
  /// In en, this message translates to:
  /// **'Secure {app}'**
  String wizTitle(String app);

  /// No description provided for @wizWarning.
  ///
  /// In en, this message translates to:
  /// **'Apps cannot log out other devices for you - only you can do it inside the app. Follow these steps now.'**
  String get wizWarning;

  /// No description provided for @wizOpenNow.
  ///
  /// In en, this message translates to:
  /// **'Open {app} now'**
  String wizOpenNow(String app);

  /// No description provided for @wizNotInstalled.
  ///
  /// In en, this message translates to:
  /// **'App not installed'**
  String get wizNotInstalled;

  /// No description provided for @waStep1.
  ///
  /// In en, this message translates to:
  /// **'Open WhatsApp > tap the 3 dots > Linked devices.'**
  String get waStep1;

  /// No description provided for @waStep2.
  ///
  /// In en, this message translates to:
  /// **'Tap every device you do not recognise > Log out. (Or: Log out from all devices.)'**
  String get waStep2;

  /// No description provided for @waStep3.
  ///
  /// In en, this message translates to:
  /// **'Settings > Account > Two-step verification > Turn on and set a PIN + recovery email.'**
  String get waStep3;

  /// No description provided for @waStep4.
  ///
  /// In en, this message translates to:
  /// **'Settings > Account > Passkeys / Email address: add an email so only you can recover the account.'**
  String get waStep4;

  /// No description provided for @waStep5.
  ///
  /// In en, this message translates to:
  /// **'Never share the 6-digit code received by SMS. WhatsApp support never asks for it.'**
  String get waStep5;

  /// No description provided for @waStep6.
  ///
  /// In en, this message translates to:
  /// **'If you are locked out: Uninstall > reinstall > register your number again. This logs the attacker out.'**
  String get waStep6;

  /// No description provided for @tgStep1.
  ///
  /// In en, this message translates to:
  /// **'Open Telegram > Settings > Devices.'**
  String get tgStep1;

  /// No description provided for @tgStep2.
  ///
  /// In en, this message translates to:
  /// **'Tap \"Terminate all other sessions\".'**
  String get tgStep2;

  /// No description provided for @tgStep3.
  ///
  /// In en, this message translates to:
  /// **'Settings > Privacy and Security > Two-Step Verification > set a password + recovery email.'**
  String get tgStep3;

  /// No description provided for @tgStep4.
  ///
  /// In en, this message translates to:
  /// **'Settings > Privacy and Security > Active Websites: disconnect unknown ones.'**
  String get tgStep4;

  /// No description provided for @tgStep5.
  ///
  /// In en, this message translates to:
  /// **'Settings > Privacy and Security > Passcode Lock: enable.'**
  String get tgStep5;

  /// No description provided for @tgStep6.
  ///
  /// In en, this message translates to:
  /// **'Never share Telegram login codes.'**
  String get tgStep6;

  /// No description provided for @smsFwdTitle.
  ///
  /// In en, this message translates to:
  /// **'Check SMS forwarding'**
  String get smsFwdTitle;

  /// No description provided for @smsFwdIntro.
  ///
  /// In en, this message translates to:
  /// **'Apps cannot see whether your carrier forwards your SMS. Follow these three checks.'**
  String get smsFwdIntro;

  /// No description provided for @smsFwd1Title.
  ///
  /// In en, this message translates to:
  /// **'Remove apps that can read your SMS'**
  String get smsFwd1Title;

  /// No description provided for @smsFwd1Body.
  ///
  /// In en, this message translates to:
  /// **'Scam \"SMS forwarder\" apps copy your OTPs to another phone.'**
  String get smsFwd1Body;

  /// No description provided for @smsFwd1Button.
  ///
  /// In en, this message translates to:
  /// **'Show apps that read my SMS'**
  String get smsFwd1Button;

  /// No description provided for @smsFwd2Title.
  ///
  /// In en, this message translates to:
  /// **'Ask your carrier'**
  String get smsFwd2Title;

  /// No description provided for @smsFwd2Body.
  ///
  /// In en, this message translates to:
  /// **'Call customer care from your own number and ask: \"Is SMS forwarding or SMS redirect active on my number?\" Ask them to switch it off and to tell you if the SIM was duplicated or replaced.'**
  String get smsFwd2Body;

  /// No description provided for @smsFwd3Title.
  ///
  /// In en, this message translates to:
  /// **'Watch for a SIM swap'**
  String get smsFwd3Title;

  /// No description provided for @smsFwd3Body.
  ///
  /// In en, this message translates to:
  /// **'If your phone suddenly shows \"No service\" for no reason, call the carrier at once from another phone. A swapped SIM receives all your SMS and calls.'**
  String get smsFwd3Body;

  /// No description provided for @smsAuditTitle.
  ///
  /// In en, this message translates to:
  /// **'Apps that can read your SMS'**
  String get smsAuditTitle;

  /// No description provided for @smsAuditError.
  ///
  /// In en, this message translates to:
  /// **'Could not read installed apps'**
  String get smsAuditError;

  /// No description provided for @smsAuditIntro.
  ///
  /// In en, this message translates to:
  /// **'If you do not recognise an app below, uninstall it. An unknown app that can read SMS can forward your OTPs.'**
  String get smsAuditIntro;

  /// No description provided for @smsAuditUser.
  ///
  /// In en, this message translates to:
  /// **'Installed by you ({count})'**
  String smsAuditUser(String count);

  /// No description provided for @smsAuditNoneUser.
  ///
  /// In en, this message translates to:
  /// **'No user-installed app can read your SMS'**
  String get smsAuditNoneUser;

  /// No description provided for @smsAuditSystem.
  ///
  /// In en, this message translates to:
  /// **'System apps - usually safe ({count})'**
  String smsAuditSystem(String count);

  /// No description provided for @readsSms.
  ///
  /// In en, this message translates to:
  /// **'Reads SMS'**
  String get readsSms;

  /// No description provided for @readsNotifications.
  ///
  /// In en, this message translates to:
  /// **'Reads notifications'**
  String get readsNotifications;

  /// No description provided for @uninstall.
  ///
  /// In en, this message translates to:
  /// **'Uninstall'**
  String get uninstall;

  /// No description provided for @riskyTitle.
  ///
  /// In en, this message translates to:
  /// **'Risky apps'**
  String get riskyTitle;

  /// No description provided for @riskyFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not check your apps'**
  String get riskyFailedTitle;

  /// No description provided for @riskyFailedBody.
  ///
  /// In en, this message translates to:
  /// **'Check your internet connection and pull down to try again.'**
  String get riskyFailedBody;

  /// No description provided for @riskyCheckingTitle.
  ///
  /// In en, this message translates to:
  /// **'Checking your apps...'**
  String get riskyCheckingTitle;

  /// No description provided for @riskyCheckingBody.
  ///
  /// In en, this message translates to:
  /// **'This takes a few seconds.'**
  String get riskyCheckingBody;

  /// No description provided for @riskyNoneTitle.
  ///
  /// In en, this message translates to:
  /// **'No risky apps found'**
  String get riskyNoneTitle;

  /// No description provided for @riskyNoneBody.
  ///
  /// In en, this message translates to:
  /// **'Pull down to check again.'**
  String get riskyNoneBody;

  /// No description provided for @riskyShareTitle.
  ///
  /// In en, this message translates to:
  /// **'Help improve risky-app detection'**
  String get riskyShareTitle;

  /// No description provided for @riskyShareBody.
  ///
  /// In en, this message translates to:
  /// **'When you Uninstall or Ignore a flagged app, send its risk signals (notification count, permissions it can use) and your choice. No messages, no contacts, no list of your other apps.'**
  String get riskyShareBody;

  /// No description provided for @newBadge.
  ///
  /// In en, this message translates to:
  /// **'NEW'**
  String get newBadge;

  /// No description provided for @trustedSites.
  ///
  /// In en, this message translates to:
  /// **'Trusted websites'**
  String get trustedSites;

  /// No description provided for @trustedSitesBody.
  ///
  /// In en, this message translates to:
  /// **'Links to these sites (and their sub-domains) are never scanned or flagged.'**
  String get trustedSitesBody;

  /// No description provided for @domain.
  ///
  /// In en, this message translates to:
  /// **'Domain'**
  String get domain;

  /// No description provided for @domainInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a domain like example.com'**
  String get domainInvalid;

  /// No description provided for @trustDomain.
  ///
  /// In en, this message translates to:
  /// **'Trust this domain'**
  String get trustDomain;

  /// No description provided for @removeDomain.
  ///
  /// In en, this message translates to:
  /// **'Remove {domain}'**
  String removeDomain(String domain);

  /// No description provided for @appsToWatch.
  ///
  /// In en, this message translates to:
  /// **'Apps to watch'**
  String get appsToWatch;

  /// No description provided for @appsToWatchBody.
  ///
  /// In en, this message translates to:
  /// **'Turn an app off and links and message text in its notifications are ignored.'**
  String get appsToWatchBody;

  /// No description provided for @noAppsFound.
  ///
  /// In en, this message translates to:
  /// **'No apps found.'**
  String get noAppsFound;

  /// No description provided for @alertNoDanger.
  ///
  /// In en, this message translates to:
  /// **'No known danger found'**
  String get alertNoDanger;

  /// No description provided for @alertNoDangerBody.
  ///
  /// In en, this message translates to:
  /// **'{url}\n\nStill be careful with links you did not expect.'**
  String alertNoDangerBody(String url);

  /// No description provided for @notifDangerous.
  ///
  /// In en, this message translates to:
  /// **'Dangerous link!'**
  String get notifDangerous;

  /// No description provided for @alertSuspiciousLink.
  ///
  /// In en, this message translates to:
  /// **'Suspicious link'**
  String get alertSuspiciousLink;

  /// No description provided for @alertDangerous.
  ///
  /// In en, this message translates to:
  /// **'DANGEROUS LINK - do not open'**
  String get alertDangerous;

  /// No description provided for @alertCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not check the link'**
  String get alertCheckFailed;

  /// No description provided for @alertCheckFailedBody.
  ///
  /// In en, this message translates to:
  /// **'{url}\n\nNo connection to FraudShield. Try again in a moment.'**
  String alertCheckFailedBody(String url);

  /// No description provided for @alertNoLink.
  ///
  /// In en, this message translates to:
  /// **'No link found'**
  String get alertNoLink;

  /// No description provided for @alertNoLinkBody.
  ///
  /// In en, this message translates to:
  /// **'The text you shared does not contain a web link.'**
  String get alertNoLinkBody;

  /// No description provided for @notifSuspiciousFile.
  ///
  /// In en, this message translates to:
  /// **'Suspicious file received'**
  String get notifSuspiciousFile;

  /// No description provided for @alertMaliciousFile.
  ///
  /// In en, this message translates to:
  /// **'MALICIOUS FILE'**
  String get alertMaliciousFile;

  /// No description provided for @alertSuspiciousFile.
  ///
  /// In en, this message translates to:
  /// **'Suspicious file'**
  String get alertSuspiciousFile;

  /// No description provided for @actionDeleteFile.
  ///
  /// In en, this message translates to:
  /// **'Delete file'**
  String get actionDeleteFile;

  /// No description provided for @alertDeleteQ.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"?'**
  String alertDeleteQ(String name);

  /// No description provided for @alertDeleteQBody.
  ///
  /// In en, this message translates to:
  /// **'This removes the file from your phone. It cannot be undone.'**
  String get alertDeleteQBody;

  /// No description provided for @actionYesDelete.
  ///
  /// In en, this message translates to:
  /// **'Yes, delete it'**
  String get actionYesDelete;

  /// No description provided for @alertDeleted.
  ///
  /// In en, this message translates to:
  /// **'File deleted'**
  String get alertDeleted;

  /// No description provided for @alertDeletedBody.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" was removed.'**
  String alertDeletedBody(String name);

  /// No description provided for @alertDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not delete the file'**
  String get alertDeleteFailed;

  /// No description provided for @alertDeleteFailedBody.
  ///
  /// In en, this message translates to:
  /// **'FraudShield only deletes files in Downloads, WhatsApp and Telegram folders.'**
  String get alertDeleteFailedBody;

  /// No description provided for @alertLoginCode.
  ///
  /// In en, this message translates to:
  /// **'{app} login code received'**
  String alertLoginCode(String app);

  /// No description provided for @alertLoginCodeBody.
  ///
  /// In en, this message translates to:
  /// **'A {app} login code just arrived. If YOU did not just log in, someone is trying to take over your account. NEVER share this code.'**
  String alertLoginCodeBody(String app);

  /// No description provided for @actionNotMe.
  ///
  /// In en, this message translates to:
  /// **'I did NOT request it'**
  String get actionNotMe;

  /// No description provided for @notifNewDevice.
  ///
  /// In en, this message translates to:
  /// **'{app}: new device activity'**
  String notifNewDevice(String app);

  /// No description provided for @notifNewDeviceBody.
  ///
  /// In en, this message translates to:
  /// **'Open FraudShield to secure your account'**
  String get notifNewDeviceBody;

  /// No description provided for @alertNewDevice.
  ///
  /// In en, this message translates to:
  /// **'{app} may be accessed from another device'**
  String alertNewDevice(String app);

  /// No description provided for @alertNewDeviceBody.
  ///
  /// In en, this message translates to:
  /// **'A new-device or linked-device notice appeared. Log out all other devices now.'**
  String get alertNewDeviceBody;

  /// No description provided for @alertClone.
  ///
  /// In en, this message translates to:
  /// **'Possible clone / remote access'**
  String get alertClone;

  /// No description provided for @notifFwdOn.
  ///
  /// In en, this message translates to:
  /// **'Call forwarding is ON'**
  String get notifFwdOn;

  /// No description provided for @notifFwdOnBody.
  ///
  /// In en, this message translates to:
  /// **'Forwarding {condition} is active. Scammers use this to steal OTP calls.'**
  String notifFwdOnBody(String condition);

  /// No description provided for @alertFwdOnBody.
  ///
  /// In en, this message translates to:
  /// **'Forwarding {condition} is active.\n\nCarrier says:\n{carrier}\n\nScammers use this to steal OTP calls.'**
  String alertFwdOnBody(String condition, String carrier);

  /// No description provided for @actionFwdOff.
  ///
  /// In en, this message translates to:
  /// **'Turn OFF forwarding'**
  String get actionFwdOff;

  /// No description provided for @fwdIconNote.
  ///
  /// In en, this message translates to:
  /// **'(Android also shows its call forwarding icon.)'**
  String get fwdIconNote;

  /// No description provided for @fwdAll.
  ///
  /// In en, this message translates to:
  /// **'all calls'**
  String get fwdAll;

  /// No description provided for @fwdBusy.
  ///
  /// In en, this message translates to:
  /// **'when busy'**
  String get fwdBusy;

  /// No description provided for @fwdNoAnswer.
  ///
  /// In en, this message translates to:
  /// **'when not answered'**
  String get fwdNoAnswer;

  /// No description provided for @fwdUnreachable.
  ///
  /// In en, this message translates to:
  /// **'when unreachable'**
  String get fwdUnreachable;

  /// No description provided for @alertRiskyApp.
  ///
  /// In en, this message translates to:
  /// **'Risky app: {label}'**
  String alertRiskyApp(String label);

  /// No description provided for @alertNewRiskyApp.
  ///
  /// In en, this message translates to:
  /// **'New risky app: {label}'**
  String alertNewRiskyApp(String label);

  /// No description provided for @actionIgnoreApp.
  ///
  /// In en, this message translates to:
  /// **'Ignore this app'**
  String get actionIgnoreApp;

  /// No description provided for @appsRisky.
  ///
  /// In en, this message translates to:
  /// **'{count} risky'**
  String appsRisky(String count);

  /// No description provided for @consentTitle.
  ///
  /// In en, this message translates to:
  /// **'Before you start'**
  String get consentTitle;

  /// No description provided for @consentIntro.
  ///
  /// In en, this message translates to:
  /// **'FraudShield checks your phone for scams. Here is exactly what it does with your data.'**
  String get consentIntro;

  /// No description provided for @consentChecks.
  ///
  /// In en, this message translates to:
  /// **'What is checked with our server'**
  String get consentChecks;

  /// No description provided for @consentChecksBody.
  ///
  /// In en, this message translates to:
  /// **'Web links in your notifications, the fingerprint (not the content) of new downloaded files, apps that show a risky sign, and a scrambled ID of your phone and SIM to detect cloning and SIM swap.'**
  String get consentChecksBody;

  /// No description provided for @consentNever.
  ///
  /// In en, this message translates to:
  /// **'What never leaves your phone'**
  String get consentNever;

  /// No description provided for @consentNeverBody.
  ///
  /// In en, this message translates to:
  /// **'The text of your messages and notifications, your contacts, photos, file contents, call log, location and the list of all your apps.'**
  String get consentNeverBody;

  /// No description provided for @consentShared.
  ///
  /// In en, this message translates to:
  /// **'Who else sees data'**
  String get consentShared;

  /// No description provided for @consentSharedBody.
  ///
  /// In en, this message translates to:
  /// **'Links are checked with Google Safe Browsing and file fingerprints with VirusTotal. No ads, no analytics, no selling of data.'**
  String get consentSharedBody;

  /// No description provided for @consentDelete.
  ///
  /// In en, this message translates to:
  /// **'You stay in control'**
  String get consentDelete;

  /// No description provided for @consentDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Each permission is asked separately and can be turned off. Settings > Delete my account removes all your data at once.'**
  String get consentDeleteBody;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @readPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Read the full privacy policy'**
  String get readPrivacyPolicy;

  /// No description provided for @agreeContinue.
  ///
  /// In en, this message translates to:
  /// **'Agree and continue'**
  String get agreeContinue;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete my account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountBody.
  ///
  /// In en, this message translates to:
  /// **'Removes your account and all data linked to it (threat history, devices, app checks) from our server. This cannot be undone.'**
  String get deleteAccountBody;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete everything'**
  String get deleteAccountConfirm;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @accountSection.
  ///
  /// In en, this message translates to:
  /// **'Account and privacy'**
  String get accountSection;

  /// No description provided for @contactSection.
  ///
  /// In en, this message translates to:
  /// **'Emergency contact (optional)'**
  String get contactSection;

  /// No description provided for @contactBody.
  ///
  /// In en, this message translates to:
  /// **'Someone you trust. On a critical alert you can tell them with one tap (your SMS app opens with the message ready). Saved only on this phone.'**
  String get contactBody;

  /// No description provided for @contactName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get contactName;

  /// No description provided for @contactPhone.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get contactPhone;

  /// No description provided for @contactSave.
  ///
  /// In en, this message translates to:
  /// **'Save contact'**
  String get contactSave;

  /// No description provided for @contactRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove contact'**
  String get contactRemove;

  /// No description provided for @contactInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a name and a 10-digit mobile number'**
  String get contactInvalid;

  /// No description provided for @contactSaved.
  ///
  /// In en, this message translates to:
  /// **'Emergency contact: {name}'**
  String contactSaved(String name);

  /// No description provided for @tellContact.
  ///
  /// In en, this message translates to:
  /// **'Tell {name}'**
  String tellContact(String name);

  /// No description provided for @contactMessage.
  ///
  /// In en, this message translates to:
  /// **'FraudShield alert on my phone: {title}. If anyone (even \"me\") asks you for an OTP, money or a code now, call me first on my number.'**
  String contactMessage(String title);

  /// No description provided for @permFsiTitle.
  ///
  /// In en, this message translates to:
  /// **'Allow full-screen security alerts'**
  String get permFsiTitle;

  /// No description provided for @permFsiBody.
  ///
  /// In en, this message translates to:
  /// **'Android 14 and newer only lets alarm and calling apps fill the screen. Allow it so a critical warning (call forwarding ON, account takeover) appears even on the lock screen. Without it you still get a notification.'**
  String get permFsiBody;

  /// No description provided for @blockedSiteTitle.
  ///
  /// In en, this message translates to:
  /// **'Blocked by FraudShield - no internet access for this site'**
  String get blockedSiteTitle;

  /// No description provided for @blockedSiteReason.
  ///
  /// In en, this message translates to:
  /// **'FraudShield found this site fake, dangerous or suspicious and blocked it: it has no internet access on your phone, in any browser or app. Your browser may only say \"can\'t reach this page\" or \"Address not found\" - that is FraudShield\'s block, not a broken link. Do not enter any password, OTP or card details. Sure it is safe? Add it under Settings > Trusted sites.'**
  String get blockedSiteReason;

  /// No description provided for @blockedSiteFrom.
  ///
  /// In en, this message translates to:
  /// **'Opened from: {app}'**
  String blockedSiteFrom(String app);

  /// No description provided for @fakeSiteTitle.
  ///
  /// In en, this message translates to:
  /// **'This looks like {brand} but is NOT {brand}'**
  String fakeSiteTitle(String brand);

  /// No description provided for @fakeSiteThisLink.
  ///
  /// In en, this message translates to:
  /// **'This link'**
  String get fakeSiteThisLink;

  /// No description provided for @fakeSiteReal.
  ///
  /// In en, this message translates to:
  /// **'Real {brand}'**
  String fakeSiteReal(String brand);

  /// No description provided for @fakeSiteWhy.
  ///
  /// In en, this message translates to:
  /// **'Why we think so'**
  String get fakeSiteWhy;

  /// No description provided for @fakeSiteAdvice.
  ///
  /// In en, this message translates to:
  /// **'Do not enter your password, OTP, PIN or card details on this site. If you already did, call your bank and the cyber-crime helpline 1930 now.'**
  String get fakeSiteAdvice;

  /// No description provided for @fakeSiteGoReal.
  ///
  /// In en, this message translates to:
  /// **'Go to the real {brand} site'**
  String fakeSiteGoReal(String brand);

  /// No description provided for @fakeSiteReport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get fakeSiteReport;

  /// No description provided for @fakeSiteReportCyber.
  ///
  /// In en, this message translates to:
  /// **'Report to Cyber Crime (1930)'**
  String get fakeSiteReportCyber;

  /// No description provided for @fakeSiteWrong.
  ///
  /// In en, this message translates to:
  /// **'This warning is wrong'**
  String get fakeSiteWrong;

  /// No description provided for @fakeSiteThanks.
  ///
  /// In en, this message translates to:
  /// **'Thank you - we will check it.'**
  String get fakeSiteThanks;

  /// No description provided for @fakeSiteDiffLabel.
  ///
  /// In en, this message translates to:
  /// **'This link {seen} is different from the real address {real}'**
  String fakeSiteDiffLabel(String seen, String real);

  /// No description provided for @notifFakeSite.
  ///
  /// In en, this message translates to:
  /// **'Fake {brand} site!'**
  String notifFakeSite(String brand);

  /// No description provided for @whyRisky.
  ///
  /// In en, this message translates to:
  /// **'Why is this risky?'**
  String get whyRisky;

  /// No description provided for @vpnTitle.
  ///
  /// In en, this message translates to:
  /// **'Fake-website protection'**
  String get vpnTitle;

  /// No description provided for @vpnTileOn.
  ///
  /// In en, this message translates to:
  /// **'On - checks the sites every app opens'**
  String get vpnTileOn;

  /// No description provided for @vpnTilePrivateDns.
  ///
  /// In en, this message translates to:
  /// **'Not working - \"Private DNS\" is on in phone settings. Tap to fix'**
  String get vpnTilePrivateDns;

  /// No description provided for @vpnTileOff.
  ///
  /// In en, this message translates to:
  /// **'Off - tap to block fake sites in every app'**
  String get vpnTileOff;

  /// No description provided for @vpnConsentTitle.
  ///
  /// In en, this message translates to:
  /// **'Block fake websites in every app'**
  String get vpnConsentTitle;

  /// No description provided for @vpnConsentIntro.
  ///
  /// In en, this message translates to:
  /// **'FraudShield sets up a small VPN that stays on your phone. When any app or browser looks up a website name, FraudShield checks the name first and blocks known fake sites.'**
  String get vpnConsentIntro;

  /// No description provided for @vpnSeesTitle.
  ///
  /// In en, this message translates to:
  /// **'What FraudShield sees'**
  String get vpnSeesTitle;

  /// No description provided for @vpnSees.
  ///
  /// In en, this message translates to:
  /// **'Only website names (like flipkart.com) and which app asked for them. Your internet traffic does not go through FraudShield.'**
  String get vpnSees;

  /// No description provided for @vpnNotSeesTitle.
  ///
  /// In en, this message translates to:
  /// **'What it never sees'**
  String get vpnNotSeesTitle;

  /// No description provided for @vpnNotSees.
  ///
  /// In en, this message translates to:
  /// **'Pages, messages, passwords, payments or full links. Nothing is recorded on our server.'**
  String get vpnNotSees;

  /// No description provided for @vpnSentTitle.
  ///
  /// In en, this message translates to:
  /// **'What leaves your phone'**
  String get vpnSentTitle;

  /// No description provided for @vpnSent.
  ///
  /// In en, this message translates to:
  /// **'Only an unknown website name, to check if it is fake - never linked to you. In local-only mode nothing is sent.'**
  String get vpnSent;

  /// No description provided for @vpnConsentNote.
  ///
  /// In en, this message translates to:
  /// **'Android will ask you to allow a VPN connection. A key icon appears at the top while protection is on.'**
  String get vpnConsentNote;

  /// No description provided for @vpnTurnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on protection'**
  String get vpnTurnOn;

  /// No description provided for @vpnTurnOff.
  ///
  /// In en, this message translates to:
  /// **'Turn off'**
  String get vpnTurnOff;

  /// No description provided for @vpnTurnOffProtection.
  ///
  /// In en, this message translates to:
  /// **'Turn off FraudShield protection'**
  String get vpnTurnOffProtection;

  /// No description provided for @vpnNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get vpnNotNow;

  /// No description provided for @vpnStateOn.
  ///
  /// In en, this message translates to:
  /// **'Protection is on'**
  String get vpnStateOn;

  /// No description provided for @vpnStateOff.
  ///
  /// In en, this message translates to:
  /// **'Protection is off'**
  String get vpnStateOff;

  /// No description provided for @vpnStateOtherVpn.
  ///
  /// In en, this message translates to:
  /// **'Another VPN is connected'**
  String get vpnStateOtherVpn;

  /// No description provided for @vpnStateOtherVpnBody.
  ///
  /// In en, this message translates to:
  /// **'Android allows only one VPN at a time. Turn the other VPN off in Android settings, then turn FraudShield on again.'**
  String get vpnStateOtherVpnBody;

  /// No description provided for @vpnStatePrivateDns.
  ///
  /// In en, this message translates to:
  /// **'Private DNS is on'**
  String get vpnStatePrivateDns;

  /// No description provided for @vpnStatePrivateDnsBody.
  ///
  /// In en, this message translates to:
  /// **'Your phone sends website names to {name} directly, so FraudShield cannot check them. Set Private DNS to \"Automatic\" or \"Off\".'**
  String vpnStatePrivateDnsBody(String name);

  /// No description provided for @vpnStateRevoked.
  ///
  /// In en, this message translates to:
  /// **'Protection was switched off'**
  String get vpnStateRevoked;

  /// No description provided for @vpnStateRevokedBody.
  ///
  /// In en, this message translates to:
  /// **'It was turned off in Android settings or replaced by another VPN. Turn it on again to stay protected.'**
  String get vpnStateRevokedBody;

  /// No description provided for @vpnStateNoConsent.
  ///
  /// In en, this message translates to:
  /// **'Allow the VPN prompt to turn protection on.'**
  String get vpnStateNoConsent;

  /// No description provided for @vpnOpenVpnSettings.
  ///
  /// In en, this message translates to:
  /// **'Open VPN settings'**
  String get vpnOpenVpnSettings;

  /// No description provided for @vpnAlwaysOnTitle.
  ///
  /// In en, this message translates to:
  /// **'Always-on VPN is switched on'**
  String get vpnAlwaysOnTitle;

  /// No description provided for @vpnAlwaysOnBody.
  ///
  /// In en, this message translates to:
  /// **'Your phone is set to keep FraudShield\'s protection on all the time, so Android starts it again straight away. That is the safest setting.\n\nTo turn it off anyway: open VPN settings, tap the gear next to FraudShield and switch off \"Always-on VPN\". Then you can turn protection off here.'**
  String get vpnAlwaysOnBody;

  /// No description provided for @vpnAlwaysOnKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep it on'**
  String get vpnAlwaysOnKeep;

  /// No description provided for @vpnOpenDnsSettings.
  ///
  /// In en, this message translates to:
  /// **'Open network settings'**
  String get vpnOpenDnsSettings;

  /// No description provided for @vpnStats.
  ///
  /// In en, this message translates to:
  /// **'{n} site names checked'**
  String vpnStats(int n);

  /// No description provided for @vpnBlockedCount.
  ///
  /// In en, this message translates to:
  /// **'{n} fake sites blocked'**
  String vpnBlockedCount(int n);

  /// No description provided for @vpnListSize.
  ///
  /// In en, this message translates to:
  /// **'{n} known fake sites on your phone'**
  String vpnListSize(int n);

  /// No description provided for @vpnRecent.
  ///
  /// In en, this message translates to:
  /// **'Recently blocked'**
  String get vpnRecent;

  /// No description provided for @vpnNoneBlocked.
  ///
  /// In en, this message translates to:
  /// **'Nothing blocked yet.'**
  String get vpnNoneBlocked;

  /// No description provided for @vpnLocalOnly.
  ///
  /// In en, this message translates to:
  /// **'Local-only mode'**
  String get vpnLocalOnly;

  /// No description provided for @vpnLocalOnlyBody.
  ///
  /// In en, this message translates to:
  /// **'Use only the list on the phone; never ask the server about a website.'**
  String get vpnLocalOnlyBody;

  /// No description provided for @vpnBlockDoh.
  ///
  /// In en, this message translates to:
  /// **'Block hidden DNS services'**
  String get vpnBlockDoh;

  /// No description provided for @vpnBlockDohBody.
  ///
  /// In en, this message translates to:
  /// **'Some browsers look up sites through their own encrypted DNS and skip the check. Blocking it makes them use the checked one.'**
  String get vpnBlockDohBody;

  /// No description provided for @vpnUpstream.
  ///
  /// In en, this message translates to:
  /// **'DNS provider'**
  String get vpnUpstream;

  /// No description provided for @vpnUpstreamSystem.
  ///
  /// In en, this message translates to:
  /// **'Your network\'s (default)'**
  String get vpnUpstreamSystem;

  /// No description provided for @vpnTopApps.
  ///
  /// In en, this message translates to:
  /// **'Which apps contact which sites'**
  String get vpnTopApps;

  /// No description provided for @vpnTopAppsBody.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days. Data use comes from Android\'s own counters (needs Usage Access).'**
  String get vpnTopAppsBody;

  /// No description provided for @vpnSitesCount.
  ///
  /// In en, this message translates to:
  /// **'{n} sites'**
  String vpnSitesCount(int n);

  /// No description provided for @vpnNoTraffic.
  ///
  /// In en, this message translates to:
  /// **'No data yet - turn protection on and use your phone for a while.'**
  String get vpnNoTraffic;

  /// No description provided for @vpnKeepOnTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep protection on after a restart'**
  String get vpnKeepOnTitle;

  /// No description provided for @vpnKeepOnBody.
  ///
  /// In en, this message translates to:
  /// **'Your phone stops apps from starting by themselves. So that protection comes back after a restart or update: 1) in VPN settings tap FraudShield and turn on \"Always-on VPN\"; 2) allow Autostart for FraudShield.'**
  String get vpnKeepOnBody;

  /// No description provided for @vpnAlwaysOn.
  ///
  /// In en, this message translates to:
  /// **'Always-on VPN'**
  String get vpnAlwaysOn;

  /// No description provided for @vpnAutostart.
  ///
  /// In en, this message translates to:
  /// **'Allow Autostart'**
  String get vpnAutostart;

  /// No description provided for @appDetailAccess.
  ///
  /// In en, this message translates to:
  /// **'What it can access'**
  String get appDetailAccess;

  /// No description provided for @appDetailNothing.
  ///
  /// In en, this message translates to:
  /// **'No sensitive access granted.'**
  String get appDetailNothing;

  /// No description provided for @appDetailTrackers.
  ///
  /// In en, this message translates to:
  /// **'Tracking code inside'**
  String get appDetailTrackers;

  /// No description provided for @appDetailNoTrackers.
  ///
  /// In en, this message translates to:
  /// **'No known tracking code found.'**
  String get appDetailNoTrackers;

  /// No description provided for @appDetailTalksTo.
  ///
  /// In en, this message translates to:
  /// **'Who it talked to (last 7 days)'**
  String get appDetailTalksTo;

  /// No description provided for @appDetailTalksToBody.
  ///
  /// In en, this message translates to:
  /// **'From the fake-website protection on this phone. Site names never leave your phone.'**
  String get appDetailTalksToBody;

  /// No description provided for @appDetailNoNetwork.
  ///
  /// In en, this message translates to:
  /// **'No data - turn on fake-website protection to see this.'**
  String get appDetailNoNetwork;

  /// No description provided for @appDetailNoNetworkYet.
  ///
  /// In en, this message translates to:
  /// **'Nothing seen in the last 7 days - this app has not connected to any site since protection was turned on.'**
  String get appDetailNoNetworkYet;

  /// No description provided for @appDetailAdServers.
  ///
  /// In en, this message translates to:
  /// **'{n} advertising / tracking servers'**
  String appDetailAdServers(int n);

  /// No description provided for @appDetailMalware.
  ///
  /// In en, this message translates to:
  /// **'Talks to a known malware server!'**
  String get appDetailMalware;

  /// No description provided for @appBlockInternet.
  ///
  /// In en, this message translates to:
  /// **'Block internet'**
  String get appBlockInternet;

  /// No description provided for @appUnblockInternet.
  ///
  /// In en, this message translates to:
  /// **'Allow internet again'**
  String get appUnblockInternet;

  /// No description provided for @appBlockedNote.
  ///
  /// In en, this message translates to:
  /// **'Internet blocked for this app (while fake-website protection is on). Apps with fixed server addresses may still connect.'**
  String get appBlockedNote;

  /// No description provided for @appRevoke.
  ///
  /// In en, this message translates to:
  /// **'Remove permissions'**
  String get appRevoke;

  /// No description provided for @appFakeTitle.
  ///
  /// In en, this message translates to:
  /// **'This is NOT the real {name} app'**
  String appFakeTitle(String name);

  /// No description provided for @appIgnored.
  ///
  /// In en, this message translates to:
  /// **'You chose to ignore this app. FraudShield will not remind you.'**
  String get appIgnored;

  /// No description provided for @msgTitle.
  ///
  /// In en, this message translates to:
  /// **'Check a message'**
  String get msgTitle;

  /// No description provided for @msgIntro.
  ///
  /// In en, this message translates to:
  /// **'Paste an SMS or WhatsApp message. FraudShield checks it on your phone - the text does not leave your phone.'**
  String get msgIntro;

  /// No description provided for @msgHint.
  ///
  /// In en, this message translates to:
  /// **'Paste the message here'**
  String get msgHint;

  /// No description provided for @msgCheck.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get msgCheck;

  /// No description provided for @msgSafe.
  ///
  /// In en, this message translates to:
  /// **'No scam signs found'**
  String get msgSafe;

  /// No description provided for @msgScam.
  ///
  /// In en, this message translates to:
  /// **'Looks like a {name} - do not reply, click or pay'**
  String msgScam(String name);

  /// No description provided for @msgSuspicious.
  ///
  /// In en, this message translates to:
  /// **'Be careful: this may be a {name}'**
  String msgSuspicious(String name);

  /// No description provided for @msgCatKyc.
  ///
  /// In en, this message translates to:
  /// **'fake bank KYC / account-block scam'**
  String get msgCatKyc;

  /// No description provided for @msgCatPrize.
  ///
  /// In en, this message translates to:
  /// **'fake prize / lottery scam'**
  String get msgCatPrize;

  /// No description provided for @msgCatParcel.
  ///
  /// In en, this message translates to:
  /// **'fake parcel / courier scam'**
  String get msgCatParcel;

  /// No description provided for @msgCatPower.
  ///
  /// In en, this message translates to:
  /// **'fake electricity-disconnection scam'**
  String get msgCatPower;

  /// No description provided for @msgCatJob.
  ///
  /// In en, this message translates to:
  /// **'fake job / task scam'**
  String get msgCatJob;

  /// No description provided for @msgCatLoan.
  ///
  /// In en, this message translates to:
  /// **'fake loan scam'**
  String get msgCatLoan;

  /// No description provided for @msgCatArrest.
  ///
  /// In en, this message translates to:
  /// **'\"digital arrest\" scam'**
  String get msgCatArrest;

  /// No description provided for @msgCatOtp.
  ///
  /// In en, this message translates to:
  /// **'OTP theft scam'**
  String get msgCatOtp;

  /// No description provided for @msgCatUpi.
  ///
  /// In en, this message translates to:
  /// **'UPI refund / collect scam'**
  String get msgCatUpi;

  /// No description provided for @msgCatInvest.
  ///
  /// In en, this message translates to:
  /// **'fake investment scam'**
  String get msgCatInvest;

  /// No description provided for @msgCatGeneric.
  ///
  /// In en, this message translates to:
  /// **'scam'**
  String get msgCatGeneric;

  /// No description provided for @msgLinkFake.
  ///
  /// In en, this message translates to:
  /// **'Fake {name} website - do not open'**
  String msgLinkFake(String name);

  /// No description provided for @msgLinkBad.
  ///
  /// In en, this message translates to:
  /// **'Dangerous link - do not open'**
  String get msgLinkBad;

  /// No description provided for @msgLinkOk.
  ///
  /// In en, this message translates to:
  /// **'No danger found in this link'**
  String get msgLinkOk;

  /// No description provided for @msgLinkUnknown.
  ///
  /// In en, this message translates to:
  /// **'Could not check this link'**
  String get msgLinkUnknown;

  /// No description provided for @msgAdvice.
  ///
  /// In en, this message translates to:
  /// **'Never share an OTP, PIN or password. If you already paid or shared, call your bank and the cyber-crime helpline 1930 now.'**
  String get msgAdvice;

  /// No description provided for @msgCloudButton.
  ///
  /// In en, this message translates to:
  /// **'Check with cloud AI'**
  String get msgCloudButton;

  /// No description provided for @msgCloudTitle.
  ///
  /// In en, this message translates to:
  /// **'Send this message for a deeper check?'**
  String get msgCloudTitle;

  /// No description provided for @msgCloudFirst.
  ///
  /// In en, this message translates to:
  /// **'The message text is sent securely (HTTPS) to the FraudShield server for a deeper check. It is used only for this check: it is not stored, not logged and not linked to you. Links in it are checked too. You decide every time - nothing is ever sent without this tap.'**
  String get msgCloudFirst;

  /// No description provided for @msgCloudAgain.
  ///
  /// In en, this message translates to:
  /// **'This message will be sent to the FraudShield server for a deeper check (not stored, not logged).'**
  String get msgCloudAgain;

  /// No description provided for @msgCloudSend.
  ///
  /// In en, this message translates to:
  /// **'Send for check'**
  String get msgCloudSend;

  /// No description provided for @msgCloudDone.
  ///
  /// In en, this message translates to:
  /// **'Includes the cloud check (message not stored).'**
  String get msgCloudDone;

  /// No description provided for @msgCloudFailed.
  ///
  /// In en, this message translates to:
  /// **'Cloud check not available right now - the phone\'s own check above still applies.'**
  String get msgCloudFailed;

  /// No description provided for @msgDashTile.
  ///
  /// In en, this message translates to:
  /// **'Check a message'**
  String get msgDashTile;

  /// No description provided for @msgDashTileSub.
  ///
  /// In en, this message translates to:
  /// **'Paste an SMS / WhatsApp message to see if it is a scam'**
  String get msgDashTileSub;

  /// No description provided for @leftTile.
  ///
  /// In en, this message translates to:
  /// **'Leftover files'**
  String get leftTile;

  /// No description provided for @leftTileSub.
  ///
  /// In en, this message translates to:
  /// **'Find files that removed apps left on your phone'**
  String get leftTileSub;

  /// No description provided for @leftTilePending.
  ///
  /// In en, this message translates to:
  /// **'{count} removed app(s) left files - tap to review'**
  String leftTilePending(int count);

  /// No description provided for @leftTitle.
  ///
  /// In en, this message translates to:
  /// **'Leftover files'**
  String get leftTitle;

  /// No description provided for @leftTitleApp.
  ///
  /// In en, this message translates to:
  /// **'Leftovers of {name}'**
  String leftTitleApp(String name);

  /// No description provided for @leftIntro.
  ///
  /// In en, this message translates to:
  /// **'Android removes each app\'s private data by itself. Apps can also save files in shared folders (Pictures, Download, their own folders) - those stay after uninstall. Nothing is removed until you choose and confirm.'**
  String get leftIntro;

  /// No description provided for @leftPrivateNote.
  ///
  /// In en, this message translates to:
  /// **'FraudShield cannot see other apps\' Android/data folders (Android does not allow it) - Android cleans those itself when an app is removed.'**
  String get leftPrivateNote;

  /// No description provided for @leftGroupInstaller.
  ///
  /// In en, this message translates to:
  /// **'App installers (.apk)'**
  String get leftGroupInstaller;

  /// No description provided for @leftGroupCache.
  ///
  /// In en, this message translates to:
  /// **'Cache and temporary files'**
  String get leftGroupCache;

  /// No description provided for @leftGroupMedia.
  ///
  /// In en, this message translates to:
  /// **'Photos, videos and audio'**
  String get leftGroupMedia;

  /// No description provided for @leftGroupDocument.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get leftGroupDocument;

  /// No description provided for @leftGroupOther.
  ///
  /// In en, this message translates to:
  /// **'Other files'**
  String get leftGroupOther;

  /// No description provided for @leftWhatInstaller.
  ///
  /// In en, this message translates to:
  /// **'Installer file - not needed once the app is installed or removed.'**
  String get leftWhatInstaller;

  /// No description provided for @leftWhatCache.
  ///
  /// In en, this message translates to:
  /// **'Temporary data the app made for itself - safe to remove.'**
  String get leftWhatCache;

  /// No description provided for @leftWhatMedia.
  ///
  /// In en, this message translates to:
  /// **'Your photos, videos or audio saved by the app - check before removing.'**
  String get leftWhatMedia;

  /// No description provided for @leftWhatDocument.
  ///
  /// In en, this message translates to:
  /// **'Documents saved by the app - check before removing.'**
  String get leftWhatDocument;

  /// No description provided for @leftWhatOther.
  ///
  /// In en, this message translates to:
  /// **'Files the app saved - check before removing.'**
  String get leftWhatOther;

  /// No description provided for @leftFolderInfo.
  ///
  /// In en, this message translates to:
  /// **'Folder, {files} files, {size}'**
  String leftFolderInfo(int files, String size);

  /// No description provided for @leftNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing left behind - all clean.'**
  String get leftNothing;

  /// No description provided for @leftRemovedApps.
  ///
  /// In en, this message translates to:
  /// **'Removed apps'**
  String get leftRemovedApps;

  /// No description provided for @leftRemovedInfo.
  ///
  /// In en, this message translates to:
  /// **'{files} files, {size}'**
  String leftRemovedInfo(int files, String size);

  /// No description provided for @leftOrphans.
  ///
  /// In en, this message translates to:
  /// **'Folders of apps that are no longer installed'**
  String get leftOrphans;

  /// No description provided for @leftOrphanFrom.
  ///
  /// In en, this message translates to:
  /// **'From {name}'**
  String leftOrphanFrom(String name);

  /// No description provided for @leftApks.
  ///
  /// In en, this message translates to:
  /// **'Old app installers in Download'**
  String get leftApks;

  /// No description provided for @leftApkSame.
  ///
  /// In en, this message translates to:
  /// **'The same version is installed - not needed'**
  String get leftApkSame;

  /// No description provided for @leftApkOlder.
  ///
  /// In en, this message translates to:
  /// **'Older than the installed app - not needed'**
  String get leftApkOlder;

  /// No description provided for @leftApkNewer.
  ///
  /// In en, this message translates to:
  /// **'Newer than the installed app - an update you have not installed'**
  String get leftApkNewer;

  /// No description provided for @leftApkNotInstalled.
  ///
  /// In en, this message translates to:
  /// **'This app is not installed'**
  String get leftApkNotInstalled;

  /// No description provided for @leftApkFlagged.
  ///
  /// In en, this message translates to:
  /// **'Flagged by file protection - remove it'**
  String get leftApkFlagged;

  /// No description provided for @leftApkUnreadable.
  ///
  /// In en, this message translates to:
  /// **'Could not read this installer'**
  String get leftApkUnreadable;

  /// No description provided for @leftDelete.
  ///
  /// In en, this message translates to:
  /// **'Remove selected ({count}, {size})'**
  String leftDelete(int count, String size);

  /// No description provided for @leftConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {count} item(s)?'**
  String leftConfirmTitle(int count);

  /// No description provided for @leftConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Photos, videos and audio go to the phone\'s trash - you can restore them for 30 days. Other files (installers, documents, cache) are deleted. Files of apps that are still installed are always left alone.'**
  String get leftConfirmBody;

  /// No description provided for @leftConfirmYes.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get leftConfirmYes;

  /// No description provided for @leftCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get leftCancel;

  /// No description provided for @leftKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep all'**
  String get leftKeep;

  /// No description provided for @leftDone.
  ///
  /// In en, this message translates to:
  /// **'Moved {trashed} to trash, deleted {deleted}.'**
  String leftDone(int trashed, int deleted);

  /// No description provided for @leftRefused.
  ///
  /// In en, this message translates to:
  /// **'{count} item(s) left alone - they belong to an installed app or a protected folder.'**
  String leftRefused(int count);

  /// No description provided for @leftCancelled.
  ///
  /// In en, this message translates to:
  /// **'Nothing was removed.'**
  String get leftCancelled;

  /// No description provided for @leftSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing left in Settings?'**
  String get leftSettingsTitle;

  /// No description provided for @leftSetClear.
  ///
  /// In en, this message translates to:
  /// **'No longer listed'**
  String get leftSetClear;

  /// No description provided for @leftSetLeftover.
  ///
  /// In en, this message translates to:
  /// **'Still points to the removed app - open Settings and switch it off'**
  String get leftSetLeftover;

  /// No description provided for @leftSetUnknown.
  ///
  /// In en, this message translates to:
  /// **'Android does not let apps check this'**
  String get leftSetUnknown;

  /// No description provided for @leftKindAccessibility.
  ///
  /// In en, this message translates to:
  /// **'Accessibility'**
  String get leftKindAccessibility;

  /// No description provided for @leftKindNotif.
  ///
  /// In en, this message translates to:
  /// **'Notification access'**
  String get leftKindNotif;

  /// No description provided for @leftKindAdmin.
  ///
  /// In en, this message translates to:
  /// **'Device admin'**
  String get leftKindAdmin;

  /// No description provided for @leftKindVpn.
  ///
  /// In en, this message translates to:
  /// **'Always-on VPN'**
  String get leftKindVpn;

  /// No description provided for @leftKindSms.
  ///
  /// In en, this message translates to:
  /// **'Default SMS app'**
  String get leftKindSms;

  /// No description provided for @leftKindDialer.
  ///
  /// In en, this message translates to:
  /// **'Default phone app'**
  String get leftKindDialer;

  /// No description provided for @leftKindBrowser.
  ///
  /// In en, this message translates to:
  /// **'Default browser'**
  String get leftKindBrowser;

  /// No description provided for @leftKindHome.
  ///
  /// In en, this message translates to:
  /// **'Default home screen'**
  String get leftKindHome;

  /// No description provided for @leftNeedAccess.
  ///
  /// In en, this message translates to:
  /// **'Allow file access so FraudShield can find leftover files.'**
  String get leftNeedAccess;

  /// No description provided for @callTile.
  ///
  /// In en, this message translates to:
  /// **'Call guard'**
  String get callTile;

  /// No description provided for @callTileOff.
  ///
  /// In en, this message translates to:
  /// **'Off - tap to block scam calls'**
  String get callTileOff;

  /// No description provided for @callTileOn.
  ///
  /// In en, this message translates to:
  /// **'On - {blocked, plural, =1{1 call} other{{blocked} calls}} stopped in 30 days'**
  String callTileOn(int blocked);

  /// No description provided for @callTileUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Needs Android 10 or newer'**
  String get callTileUnsupported;

  /// No description provided for @callTitle.
  ///
  /// In en, this message translates to:
  /// **'Call guard'**
  String get callTitle;

  /// No description provided for @callIntro.
  ///
  /// In en, this message translates to:
  /// **'FraudShield checks incoming calls from numbers that are not in your contacts - on your phone, without sending the number anywhere.'**
  String get callIntro;

  /// No description provided for @callUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Call guard needs Android 10 or newer. You can still report a scam number below.'**
  String get callUnsupported;

  /// No description provided for @callRoleTitle.
  ///
  /// In en, this message translates to:
  /// **'Let FraudShield screen calls'**
  String get callRoleTitle;

  /// No description provided for @callRoleBody.
  ///
  /// In en, this message translates to:
  /// **'Android will ask you to choose FraudShield as the \"Caller ID & spam\" app. Your phone app stays the same.'**
  String get callRoleBody;

  /// No description provided for @callRoleButton.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get callRoleButton;

  /// No description provided for @callRoleOn.
  ///
  /// In en, this message translates to:
  /// **'FraudShield is screening calls'**
  String get callRoleOn;

  /// No description provided for @callModeTitle.
  ///
  /// In en, this message translates to:
  /// **'What should happen to risky calls?'**
  String get callModeTitle;

  /// No description provided for @callMode1.
  ///
  /// In en, this message translates to:
  /// **'Only label calls'**
  String get callMode1;

  /// No description provided for @callMode1Sub.
  ///
  /// In en, this message translates to:
  /// **'Never cut a call - just tell me who it might be'**
  String get callMode1Sub;

  /// No description provided for @callMode2.
  ///
  /// In en, this message translates to:
  /// **'Block known scam numbers (recommended)'**
  String get callMode2;

  /// No description provided for @callMode2Sub.
  ///
  /// In en, this message translates to:
  /// **'Numbers many people reported as fraud are rejected'**
  String get callMode2Sub;

  /// No description provided for @callMode3.
  ///
  /// In en, this message translates to:
  /// **'Block scams, silence risky calls'**
  String get callMode3;

  /// No description provided for @callMode3Sub.
  ///
  /// In en, this message translates to:
  /// **'Foreign and unusual numbers ring silently; you still see them'**
  String get callMode3Sub;

  /// No description provided for @callMode4.
  ///
  /// In en, this message translates to:
  /// **'Reject all unknown numbers'**
  String get callMode4;

  /// No description provided for @callMode4Sub.
  ///
  /// In en, this message translates to:
  /// **'Only saved contacts and numbers you marked \"Not spam\" can ring'**
  String get callMode4Sub;

  /// No description provided for @callMode4WarnTitle.
  ///
  /// In en, this message translates to:
  /// **'Reject every unknown caller?'**
  String get callMode4WarnTitle;

  /// No description provided for @callMode4WarnBody.
  ///
  /// In en, this message translates to:
  /// **'Delivery agents, doctors, a new school number or a new bank office will NOT ring. They appear in Blocked calls, where you can allow them. Emergency numbers and official 1600 bank calls always ring.'**
  String get callMode4WarnBody;

  /// No description provided for @callMode4Confirm.
  ///
  /// In en, this message translates to:
  /// **'Yes, reject unknown'**
  String get callMode4Confirm;

  /// No description provided for @callCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get callCancel;

  /// No description provided for @callContactsTitle.
  ///
  /// In en, this message translates to:
  /// **'Never block people you know'**
  String get callContactsTitle;

  /// No description provided for @callContactsBody.
  ///
  /// In en, this message translates to:
  /// **'Let FraudShield check callers against your saved contacts, on this phone only. Nothing is uploaded.'**
  String get callContactsBody;

  /// No description provided for @callContactsButton.
  ///
  /// In en, this message translates to:
  /// **'Allow contacts and call history'**
  String get callContactsButton;

  /// No description provided for @callNotifTitle.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications'**
  String get callNotifTitle;

  /// No description provided for @callNotifBody.
  ///
  /// In en, this message translates to:
  /// **'So FraudShield can tell you who called and why a call was stopped.'**
  String get callNotifBody;

  /// No description provided for @callAllowTitle.
  ///
  /// In en, this message translates to:
  /// **'Always allow'**
  String get callAllowTitle;

  /// No description provided for @callAllowHint.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get callAllowHint;

  /// No description provided for @callAllowAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get callAllowAdd;

  /// No description provided for @callAllowInvalid.
  ///
  /// In en, this message translates to:
  /// **'Not a valid phone number'**
  String get callAllowInvalid;

  /// No description provided for @callAllowEmpty.
  ///
  /// In en, this message translates to:
  /// **'No numbers yet'**
  String get callAllowEmpty;

  /// No description provided for @callRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get callRemove;

  /// No description provided for @callBlockTitle.
  ///
  /// In en, this message translates to:
  /// **'Numbers you blocked'**
  String get callBlockTitle;

  /// No description provided for @callListInfo.
  ///
  /// In en, this message translates to:
  /// **'Scam list on this phone: {count} numbers'**
  String callListInfo(int count);

  /// No description provided for @callSync.
  ///
  /// In en, this message translates to:
  /// **'Update list'**
  String get callSync;

  /// No description provided for @callSyncDone.
  ///
  /// In en, this message translates to:
  /// **'List updated'**
  String get callSyncDone;

  /// No description provided for @callSyncFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not update now - the list on the phone still works'**
  String get callSyncFailed;

  /// No description provided for @callBlockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Blocked calls'**
  String get callBlockedTitle;

  /// No description provided for @callBlockedSub.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days - kept only on this phone'**
  String get callBlockedSub;

  /// No description provided for @callBlockedEmpty.
  ///
  /// In en, this message translates to:
  /// **'No screened calls in the last 30 days'**
  String get callBlockedEmpty;

  /// No description provided for @callActionReject.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get callActionReject;

  /// No description provided for @callActionSilence.
  ///
  /// In en, this message translates to:
  /// **'Silenced'**
  String get callActionSilence;

  /// No description provided for @callActionAllow.
  ///
  /// In en, this message translates to:
  /// **'Rang, with a warning'**
  String get callActionAllow;

  /// No description provided for @callUndone.
  ///
  /// In en, this message translates to:
  /// **'Allowed by you'**
  String get callUndone;

  /// No description provided for @callNotSpam.
  ///
  /// In en, this message translates to:
  /// **'Not spam'**
  String get callNotSpam;

  /// No description provided for @callNotSpamDone.
  ///
  /// In en, this message translates to:
  /// **'OK - {number} is always allowed now'**
  String callNotSpamDone(String number);

  /// No description provided for @callReport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get callReport;

  /// No description provided for @callReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Report a number'**
  String get callReportTitle;

  /// No description provided for @callReportIntro.
  ///
  /// In en, this message translates to:
  /// **'When many people report the same number it goes on the scam list for everyone. One report per number per person.'**
  String get callReportIntro;

  /// No description provided for @callReportNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get callReportNumber;

  /// No description provided for @callReportCategory.
  ///
  /// In en, this message translates to:
  /// **'What was it?'**
  String get callReportCategory;

  /// No description provided for @callCatScam.
  ///
  /// In en, this message translates to:
  /// **'Fraud / scam'**
  String get callCatScam;

  /// No description provided for @callCatSpam.
  ///
  /// In en, this message translates to:
  /// **'Spam'**
  String get callCatSpam;

  /// No description provided for @callCatTele.
  ///
  /// In en, this message translates to:
  /// **'Telemarketing'**
  String get callCatTele;

  /// No description provided for @callReportSend.
  ///
  /// In en, this message translates to:
  /// **'Report to FraudShield'**
  String get callReportSend;

  /// No description provided for @callReportDone.
  ///
  /// In en, this message translates to:
  /// **'Reported - thank you'**
  String get callReportDone;

  /// No description provided for @callReportProtected.
  ///
  /// In en, this message translates to:
  /// **'This is an official 1600 / 140 service number. TRAI does not allow these to be reported or blocked.'**
  String get callReportProtected;

  /// No description provided for @callReportLimit.
  ///
  /// In en, this message translates to:
  /// **'You have reported many numbers today - please try again tomorrow'**
  String get callReportLimit;

  /// No description provided for @callReportFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not report now - check your internet and try again'**
  String get callReportFailed;

  /// No description provided for @callGovTitle.
  ///
  /// In en, this message translates to:
  /// **'Report to the government (Chakshu)'**
  String get callGovTitle;

  /// No description provided for @callGovBody.
  ///
  /// In en, this message translates to:
  /// **'Sanchar Saathi \"Chakshu\" is the Department of Telecommunications\' free portal for reporting fraud calls and SMS. Copy the number, then paste it in the form.'**
  String get callGovBody;

  /// No description provided for @callGovCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy number'**
  String get callGovCopy;

  /// No description provided for @callGovCopied.
  ///
  /// In en, this message translates to:
  /// **'Number copied'**
  String get callGovCopied;

  /// No description provided for @callGovOpen.
  ///
  /// In en, this message translates to:
  /// **'Open Chakshu'**
  String get callGovOpen;

  /// No description provided for @callGovMoney.
  ///
  /// In en, this message translates to:
  /// **'Lost money? Call 1930 now or report at cybercrime.gov.in'**
  String get callGovMoney;

  /// No description provided for @blockTitleWeb.
  ///
  /// In en, this message translates to:
  /// **'Ad & tracker blocking'**
  String get blockTitleWeb;

  /// No description provided for @blockTitlePlay.
  ///
  /// In en, this message translates to:
  /// **'Tracker & malware blocking'**
  String get blockTitlePlay;

  /// No description provided for @blockIntroWeb.
  ///
  /// In en, this message translates to:
  /// **'Blocks ads, tracking and malware servers in every app and browser - on your phone, nothing is sent anywhere.'**
  String get blockIntroWeb;

  /// No description provided for @blockIntroPlay.
  ///
  /// In en, this message translates to:
  /// **'Blocks known tracking and malware servers in every app and browser - on your phone, nothing is sent anywhere.'**
  String get blockIntroPlay;

  /// No description provided for @blockAdsNotInPlay.
  ///
  /// In en, this message translates to:
  /// **'Ads are not blocked in this version: Google Play rules do not allow blocking other apps\' ads. The version from our website can block ads.'**
  String get blockAdsNotInPlay;

  /// No description provided for @blockNeedsVpn.
  ///
  /// In en, this message translates to:
  /// **'Works while Fake-website protection (the on-phone VPN) is on.'**
  String get blockNeedsVpn;

  /// No description provided for @blockCatAds.
  ///
  /// In en, this message translates to:
  /// **'Ads'**
  String get blockCatAds;

  /// No description provided for @blockCatAdsSub.
  ///
  /// In en, this message translates to:
  /// **'Ad servers in apps and websites'**
  String get blockCatAdsSub;

  /// No description provided for @blockCatTrackers.
  ///
  /// In en, this message translates to:
  /// **'Trackers'**
  String get blockCatTrackers;

  /// No description provided for @blockCatTrackersSub.
  ///
  /// In en, this message translates to:
  /// **'Analytics and tracking servers that follow what you do'**
  String get blockCatTrackersSub;

  /// No description provided for @blockCatMalware.
  ///
  /// In en, this message translates to:
  /// **'Malware & scam sites'**
  String get blockCatMalware;

  /// No description provided for @blockCatMalwareSub.
  ///
  /// In en, this message translates to:
  /// **'Known malware, phishing and scam servers'**
  String get blockCatMalwareSub;

  /// No description provided for @blockList.
  ///
  /// In en, this message translates to:
  /// **'Block list: {count} sites'**
  String blockList(int count);

  /// No description provided for @blockListNone.
  ///
  /// In en, this message translates to:
  /// **'Block list not downloaded yet'**
  String get blockListNone;

  /// No description provided for @blockUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update now'**
  String get blockUpdate;

  /// No description provided for @blockUpdated.
  ///
  /// In en, this message translates to:
  /// **'Block list is up to date'**
  String get blockUpdated;

  /// No description provided for @blockUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not update the block list right now'**
  String get blockUpdateFailed;

  /// No description provided for @blockPause5.
  ///
  /// In en, this message translates to:
  /// **'Pause blocking for 5 minutes'**
  String get blockPause5;

  /// No description provided for @blockPausedUntil.
  ///
  /// In en, this message translates to:
  /// **'Paused until {time}'**
  String blockPausedUntil(String time);

  /// No description provided for @blockResume.
  ///
  /// In en, this message translates to:
  /// **'Resume now'**
  String get blockResume;

  /// No description provided for @blockAllowedApps.
  ///
  /// In en, this message translates to:
  /// **'Apps not blocked'**
  String get blockAllowedApps;

  /// No description provided for @blockAllowedAppsNone.
  ///
  /// In en, this message translates to:
  /// **'None - blocking applies to every app'**
  String get blockAllowedAppsNone;

  /// No description provided for @blockAllowApp.
  ///
  /// In en, this message translates to:
  /// **'Allow an app…'**
  String get blockAllowApp;

  /// No description provided for @blockPickApp.
  ///
  /// In en, this message translates to:
  /// **'Choose the app'**
  String get blockPickApp;

  /// No description provided for @blockPickAppBody.
  ///
  /// In en, this message translates to:
  /// **'Apps seen by the VPN. \"Allow\" stops blocking for that app. \"This app broke\" does the same and keeps a note on this phone (nothing is sent).'**
  String get blockPickAppBody;

  /// No description provided for @blockAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get blockAllow;

  /// No description provided for @blockAppBroke.
  ///
  /// In en, this message translates to:
  /// **'This app broke'**
  String get blockAppBroke;

  /// No description provided for @blockAppBrokeDone.
  ///
  /// In en, this message translates to:
  /// **'{app} is no longer blocked. The note stays on this phone.'**
  String blockAppBrokeDone(String app);

  /// No description provided for @blockRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get blockRemove;

  /// No description provided for @blockAllowedSites.
  ///
  /// In en, this message translates to:
  /// **'Sites not blocked'**
  String get blockAllowedSites;

  /// No description provided for @blockAddSite.
  ///
  /// In en, this message translates to:
  /// **'Allow a site'**
  String get blockAddSite;

  /// No description provided for @blockSiteHint.
  ///
  /// In en, this message translates to:
  /// **'example.com'**
  String get blockSiteHint;

  /// No description provided for @blockAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get blockAdd;

  /// No description provided for @blockStats.
  ///
  /// In en, this message translates to:
  /// **'Blocking statistics'**
  String get blockStats;

  /// No description provided for @blockStatsTotal.
  ///
  /// In en, this message translates to:
  /// **'{count} requests blocked'**
  String blockStatsTotal(int count);

  /// No description provided for @blockStatsSaved.
  ///
  /// In en, this message translates to:
  /// **'About {size} of data saved (estimate)'**
  String blockStatsSaved(String size);

  /// No description provided for @blockStatsByCat.
  ///
  /// In en, this message translates to:
  /// **'By type'**
  String get blockStatsByCat;

  /// No description provided for @blockStatsByApp.
  ///
  /// In en, this message translates to:
  /// **'By app'**
  String get blockStatsByApp;

  /// No description provided for @blockStatsTop.
  ///
  /// In en, this message translates to:
  /// **'Most blocked sites'**
  String get blockStatsTop;

  /// No description provided for @blockStatsDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Last 24 hours} other{Last {count} days}}'**
  String blockStatsDays(int count);

  /// No description provided for @blockStatsLocal.
  ///
  /// In en, this message translates to:
  /// **'Counted on your phone; these numbers never leave it.'**
  String get blockStatsLocal;

  /// No description provided for @blockStatsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing blocked yet.'**
  String get blockStatsEmpty;

  /// No description provided for @blockVpnCount.
  ///
  /// In en, this message translates to:
  /// **'{count} requests blocked since the VPN started'**
  String blockVpnCount(int count);

  /// No description provided for @safeTileTitle.
  ///
  /// In en, this message translates to:
  /// **'Scam help'**
  String get safeTileTitle;

  /// No description provided for @safeTileSub.
  ///
  /// In en, this message translates to:
  /// **'Live scam guard, check before you pay, recovery kit, drills'**
  String get safeTileSub;

  /// No description provided for @safeHubTitle.
  ///
  /// In en, this message translates to:
  /// **'Scam help'**
  String get safeHubTitle;

  /// No description provided for @safeGuardTitle.
  ///
  /// In en, this message translates to:
  /// **'Live scam guard'**
  String get safeGuardTitle;

  /// No description provided for @safeGuardSub.
  ///
  /// In en, this message translates to:
  /// **'STOP warning when a scam call, a screen-sharing app and your bank app come together'**
  String get safeGuardSub;

  /// No description provided for @safeUpiTitle.
  ///
  /// In en, this message translates to:
  /// **'Check before you pay'**
  String get safeUpiTitle;

  /// No description provided for @safeUpiSub.
  ///
  /// In en, this message translates to:
  /// **'UPI ID or the text of a UPI QR code'**
  String get safeUpiSub;

  /// No description provided for @safeCareTitle.
  ///
  /// In en, this message translates to:
  /// **'Check a customer-care number'**
  String get safeCareTitle;

  /// No description provided for @safeCareSub.
  ///
  /// In en, this message translates to:
  /// **'Fake helpline numbers are a common trap'**
  String get safeCareSub;

  /// No description provided for @safeRecoveryTitle.
  ///
  /// In en, this message translates to:
  /// **'I was scammed - what now?'**
  String get safeRecoveryTitle;

  /// No description provided for @safeRecoverySub.
  ///
  /// In en, this message translates to:
  /// **'First-hour steps, 1930, block your cards, evidence'**
  String get safeRecoverySub;

  /// No description provided for @safeGuardianTitle.
  ///
  /// In en, this message translates to:
  /// **'Guardian'**
  String get safeGuardianTitle;

  /// No description provided for @safeGuardianSub.
  ///
  /// In en, this message translates to:
  /// **'A family member you can reach in one tap'**
  String get safeGuardianSub;

  /// No description provided for @safeDrillsTitle.
  ///
  /// In en, this message translates to:
  /// **'Scam drills'**
  String get safeDrillsTitle;

  /// No description provided for @safeDrillsSub.
  ///
  /// In en, this message translates to:
  /// **'Practise spotting 5 common scams'**
  String get safeDrillsSub;

  /// No description provided for @safeGuardIntro.
  ///
  /// In en, this message translates to:
  /// **'Most bank scams follow one pattern: an unknown caller keeps you on the phone, asks you to open a screen-sharing app (AnyDesk, TeamViewer...), then to open your bank app or read out an OTP. When FraudShield sees these together it shows a STOP warning. Only the kind of signal is sent to FraudShield - never the number, the app name or the code.'**
  String get safeGuardIntro;

  /// No description provided for @safeGuardSwitch.
  ///
  /// In en, this message translates to:
  /// **'Live scam guard'**
  String get safeGuardSwitch;

  /// No description provided for @safeOtpSwitch.
  ///
  /// In en, this message translates to:
  /// **'Warn me when an OTP arrives during a call'**
  String get safeOtpSwitch;

  /// No description provided for @safeOtpSwitchSub.
  ///
  /// In en, this message translates to:
  /// **'Works on the phone only; the code is never stored'**
  String get safeOtpSwitchSub;

  /// No description provided for @safePermsTitle.
  ///
  /// In en, this message translates to:
  /// **'What the guard needs'**
  String get safePermsTitle;

  /// No description provided for @safePermPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone: is a call going on'**
  String get safePermPhone;

  /// No description provided for @safePermCallLog.
  ///
  /// In en, this message translates to:
  /// **'Caller\'s number - checked against your contacts on the phone'**
  String get safePermCallLog;

  /// No description provided for @safePermContacts.
  ///
  /// In en, this message translates to:
  /// **'Contacts'**
  String get safePermContacts;

  /// No description provided for @safePermUsage.
  ///
  /// In en, this message translates to:
  /// **'Usage access: which app is open'**
  String get safePermUsage;

  /// No description provided for @safePermNotif.
  ///
  /// In en, this message translates to:
  /// **'Notification access: an OTP arrived'**
  String get safePermNotif;

  /// No description provided for @safeAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get safeAllow;

  /// No description provided for @safeAllowed.
  ///
  /// In en, this message translates to:
  /// **'Allowed'**
  String get safeAllowed;

  /// No description provided for @safeTestStop.
  ///
  /// In en, this message translates to:
  /// **'Test the STOP warning'**
  String get safeTestStop;

  /// No description provided for @safeStopTitle.
  ///
  /// In en, this message translates to:
  /// **'STOP!'**
  String get safeStopTitle;

  /// No description provided for @safeStopHeadline.
  ///
  /// In en, this message translates to:
  /// **'This looks like a scam happening right now'**
  String get safeStopHeadline;

  /// No description provided for @safeStopWarnHeadline.
  ///
  /// In en, this message translates to:
  /// **'Careful: this may be a scam'**
  String get safeStopWarnHeadline;

  /// No description provided for @safeStopBody.
  ///
  /// In en, this message translates to:
  /// **'A caller, a screen-sharing app and your bank app at the same time - this is how bank scams work.'**
  String get safeStopBody;

  /// No description provided for @stopMediaBody.
  ///
  /// In en, this message translates to:
  /// **'Your photos, camera or files were opened while a caller was on the line. Scammers ask for photos of your Aadhaar, PAN, bank card or cheque to empty your account.'**
  String get stopMediaBody;

  /// No description provided for @stopMediaStep1.
  ///
  /// In en, this message translates to:
  /// **'Never send photos of your Aadhaar, PAN, bank card or cheque to a caller'**
  String get stopMediaStep1;

  /// No description provided for @csMedia.
  ///
  /// In en, this message translates to:
  /// **'Gallery, Camera or Files opened during the call'**
  String get csMedia;

  /// No description provided for @csMediaBody.
  ///
  /// In en, this message translates to:
  /// **'Your photos, camera or file manager opened while an unsaved number is on the line (phone or WhatsApp call): the call is ended - scammers ask for photos of your Aadhaar / PAN / card / cheque. Saved contacts: warning only.'**
  String get csMediaBody;

  /// No description provided for @stopArrestBody.
  ///
  /// In en, this message translates to:
  /// **'Someone says they are police, CBI, ED or customs and is questioning you on a call or video call. Real officers never do this - it is the \"digital arrest\" scam.'**
  String get stopArrestBody;

  /// No description provided for @stopOtpBody.
  ///
  /// In en, this message translates to:
  /// **'An unknown caller and a one-time code (OTP) at the same time - the caller wants your code to take your money or account.'**
  String get stopOtpBody;

  /// No description provided for @stopRemoteBody.
  ///
  /// In en, this message translates to:
  /// **'An unknown caller asked you to open a screen-sharing app - with it they can see and control your phone, including your bank app.'**
  String get stopRemoteBody;

  /// No description provided for @safeStopStep1.
  ///
  /// In en, this message translates to:
  /// **'Hang up the call now.'**
  String get safeStopStep1;

  /// No description provided for @safeStopStep2.
  ///
  /// In en, this message translates to:
  /// **'Do not share any OTP, PIN or password.'**
  String get safeStopStep2;

  /// No description provided for @safeStopStep3.
  ///
  /// In en, this message translates to:
  /// **'Close and uninstall the screen-sharing app (AnyDesk, TeamViewer...).'**
  String get safeStopStep3;

  /// No description provided for @safeStopStep4.
  ///
  /// In en, this message translates to:
  /// **'If you already paid or shared a code: call 1930 now.'**
  String get safeStopStep4;

  /// No description provided for @safeStopSpeak.
  ///
  /// In en, this message translates to:
  /// **'Read aloud'**
  String get safeStopSpeak;

  /// No description provided for @safeNoVoice.
  ///
  /// In en, this message translates to:
  /// **'No voice for this language on this phone - please read the steps above.'**
  String get safeNoVoice;

  /// No description provided for @safeCall1930.
  ///
  /// In en, this message translates to:
  /// **'Call 1930'**
  String get safeCall1930;

  /// No description provided for @safeOpenRecovery.
  ///
  /// In en, this message translates to:
  /// **'Open recovery kit'**
  String get safeOpenRecovery;

  /// No description provided for @safeImSafe.
  ///
  /// In en, this message translates to:
  /// **'I am safe - close'**
  String get safeImSafe;

  /// No description provided for @safeCallGuardian.
  ///
  /// In en, this message translates to:
  /// **'Call {name}'**
  String safeCallGuardian(String name);

  /// No description provided for @safeTellGuardian.
  ///
  /// In en, this message translates to:
  /// **'Message {name}'**
  String safeTellGuardian(String name);

  /// No description provided for @safeGuardianSms.
  ///
  /// In en, this message translates to:
  /// **'FraudShield alert: I may be talking to a scammer right now. Please call me.'**
  String get safeGuardianSms;

  /// No description provided for @safeRecTitle.
  ///
  /// In en, this message translates to:
  /// **'Recovery kit'**
  String get safeRecTitle;

  /// No description provided for @safeRecIntro.
  ///
  /// In en, this message translates to:
  /// **'Act within the first hour (the \"golden hour\"): the faster you report, the better the chance to freeze the money.'**
  String get safeRecIntro;

  /// No description provided for @safeRecStart.
  ///
  /// In en, this message translates to:
  /// **'I was just scammed - start the clock'**
  String get safeRecStart;

  /// No description provided for @safeRecElapsed.
  ///
  /// In en, this message translates to:
  /// **'{time} since you started'**
  String safeRecElapsed(String time);

  /// No description provided for @safeRecReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get safeRecReset;

  /// No description provided for @safeRec1930.
  ///
  /// In en, this message translates to:
  /// **'Call 1930 - National Cyber Crime Helpline'**
  String get safeRec1930;

  /// No description provided for @safeRecPortal.
  ///
  /// In en, this message translates to:
  /// **'Report at cybercrime.gov.in'**
  String get safeRecPortal;

  /// No description provided for @safeRecBlockTitle.
  ///
  /// In en, this message translates to:
  /// **'Block your card / account'**
  String get safeRecBlockTitle;

  /// No description provided for @safeRecBlockSub.
  ///
  /// In en, this message translates to:
  /// **'Numbers read on each bank\'s own website (Nov 2026). Double-check on your card.'**
  String get safeRecBlockSub;

  /// No description provided for @safeRecChecklist.
  ///
  /// In en, this message translates to:
  /// **'Checklist'**
  String get safeRecChecklist;

  /// No description provided for @safeRecStepCall1930.
  ///
  /// In en, this message translates to:
  /// **'Called 1930'**
  String get safeRecStepCall1930;

  /// No description provided for @safeRecStepBank.
  ///
  /// In en, this message translates to:
  /// **'Called my bank; blocked card / UPI'**
  String get safeRecStepBank;

  /// No description provided for @safeRecStepPasswords.
  ///
  /// In en, this message translates to:
  /// **'Changed UPI PIN, net-banking and email passwords'**
  String get safeRecStepPasswords;

  /// No description provided for @safeRecStepRemote.
  ///
  /// In en, this message translates to:
  /// **'Uninstalled screen-sharing apps'**
  String get safeRecStepRemote;

  /// No description provided for @safeRecStepPortal.
  ///
  /// In en, this message translates to:
  /// **'Filed a complaint at cybercrime.gov.in'**
  String get safeRecStepPortal;

  /// No description provided for @safeRecStepKeep.
  ///
  /// In en, this message translates to:
  /// **'Saved the complaint / acknowledgement number'**
  String get safeRecStepKeep;

  /// No description provided for @safeRecEvidence.
  ///
  /// In en, this message translates to:
  /// **'Evidence pack'**
  String get safeRecEvidence;

  /// No description provided for @safeRecEvidenceSub.
  ///
  /// In en, this message translates to:
  /// **'Write down what happened. It stays on your phone until you share it.'**
  String get safeRecEvidenceSub;

  /// No description provided for @safeRecEvWho.
  ///
  /// In en, this message translates to:
  /// **'Scammer\'s number / UPI ID / link'**
  String get safeRecEvWho;

  /// No description provided for @safeRecEvMoney.
  ///
  /// In en, this message translates to:
  /// **'Amount, date and time of each payment'**
  String get safeRecEvMoney;

  /// No description provided for @safeRecEvApps.
  ///
  /// In en, this message translates to:
  /// **'Apps they asked you to install'**
  String get safeRecEvApps;

  /// No description provided for @safeRecEvNotes.
  ///
  /// In en, this message translates to:
  /// **'What happened'**
  String get safeRecEvNotes;

  /// No description provided for @safeRecShare.
  ///
  /// In en, this message translates to:
  /// **'Share evidence'**
  String get safeRecShare;

  /// No description provided for @safeRecScreens.
  ///
  /// In en, this message translates to:
  /// **'Screenshots: open Gallery, select them and share them to your complaint or bank.'**
  String get safeRecScreens;

  /// No description provided for @safeGuardianIntro.
  ///
  /// In en, this message translates to:
  /// **'Choose a family member. When FraudShield sees a scam happening, the STOP screen offers one tap to call or message them. Nothing is sent automatically and no message content is shared.'**
  String get safeGuardianIntro;

  /// No description provided for @safeGuardianName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get safeGuardianName;

  /// No description provided for @safeGuardianNumber.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get safeGuardianNumber;

  /// No description provided for @safeGuardianSave.
  ///
  /// In en, this message translates to:
  /// **'Save guardian'**
  String get safeGuardianSave;

  /// No description provided for @safeGuardianRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove guardian'**
  String get safeGuardianRemove;

  /// No description provided for @safeGuardianSaved.
  ///
  /// In en, this message translates to:
  /// **'{name} is your guardian'**
  String safeGuardianSaved(String name);

  /// No description provided for @safeGuardianInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a name and a valid Indian mobile number'**
  String get safeGuardianInvalid;

  /// No description provided for @safeGuardianTest.
  ///
  /// In en, this message translates to:
  /// **'Send a test message'**
  String get safeGuardianTest;

  /// No description provided for @safeGuardianTestText.
  ///
  /// In en, this message translates to:
  /// **'FraudShield test: you are my guardian. If I am ever in a scam call, FraudShield will help me call or message you.'**
  String get safeGuardianTestText;

  /// No description provided for @safeUpiHint.
  ///
  /// In en, this message translates to:
  /// **'UPI ID (name@bank) or QR text (upi://pay?...)'**
  String get safeUpiHint;

  /// No description provided for @safeUpiQrNote.
  ///
  /// In en, this message translates to:
  /// **'To check a QR code: tap \"Scan QR with camera\" below - you can also choose a QR picture (screenshot or photo) there.'**
  String get safeUpiQrNote;

  /// No description provided for @safeCheck.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get safeCheck;

  /// No description provided for @safeVerdictSafe.
  ///
  /// In en, this message translates to:
  /// **'No warning signs found'**
  String get safeVerdictSafe;

  /// No description provided for @safeVerdictSusp.
  ///
  /// In en, this message translates to:
  /// **'Be careful'**
  String get safeVerdictSusp;

  /// No description provided for @safeVerdictBad.
  ///
  /// In en, this message translates to:
  /// **'Do not pay'**
  String get safeVerdictBad;

  /// No description provided for @safeUpiPayee.
  ///
  /// In en, this message translates to:
  /// **'Pays to: {vpa}'**
  String safeUpiPayee(String vpa);

  /// No description provided for @safeReport.
  ///
  /// In en, this message translates to:
  /// **'Report as scam'**
  String get safeReport;

  /// No description provided for @threatHistoryOpen.
  ///
  /// In en, this message translates to:
  /// **'Threat history - {n} open'**
  String threatHistoryOpen(int n);

  /// No description provided for @safeCommunitySuspicious.
  ///
  /// In en, this message translates to:
  /// **'Others reported it too - marked suspicious'**
  String get safeCommunitySuspicious;

  /// No description provided for @safeCommunityConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed scam by FraudShield'**
  String get safeCommunityConfirmed;

  /// No description provided for @safeReported.
  ///
  /// In en, this message translates to:
  /// **'Reported - thank you'**
  String get safeReported;

  /// No description provided for @safeReportFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not report right now'**
  String get safeReportFailed;

  /// No description provided for @safeCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not check right now - try again'**
  String get safeCheckFailed;

  /// No description provided for @safeCareHint.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get safeCareHint;

  /// No description provided for @safeCareBrand.
  ///
  /// In en, this message translates to:
  /// **'Company (optional, e.g. SBI)'**
  String get safeCareBrand;

  /// No description provided for @safeCareOfficial.
  ///
  /// In en, this message translates to:
  /// **'Official number'**
  String get safeCareOfficial;

  /// No description provided for @safeCareFake.
  ///
  /// In en, this message translates to:
  /// **'Fake customer-care number'**
  String get safeCareFake;

  /// No description provided for @safeCareSusp.
  ///
  /// In en, this message translates to:
  /// **'Not an official number'**
  String get safeCareSusp;

  /// No description provided for @safeCareUnknown.
  ///
  /// In en, this message translates to:
  /// **'Not in our list - check on the company\'s own website'**
  String get safeCareUnknown;

  /// No description provided for @safeCareReal.
  ///
  /// In en, this message translates to:
  /// **'Real numbers'**
  String get safeCareReal;

  /// No description provided for @safeDrillsIntro.
  ///
  /// In en, this message translates to:
  /// **'Short practice rounds. Pick what you would do - there is no right or wrong in front of anyone, just learning.'**
  String get safeDrillsIntro;

  /// No description provided for @safeDrillBest.
  ///
  /// In en, this message translates to:
  /// **'Best: {score}%'**
  String safeDrillBest(int score);

  /// No description provided for @safeDrillNotPlayed.
  ///
  /// In en, this message translates to:
  /// **'Not played yet'**
  String get safeDrillNotPlayed;

  /// No description provided for @safeDrillNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get safeDrillNext;

  /// No description provided for @safeDrillFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get safeDrillFinish;

  /// No description provided for @safeDrillResult.
  ///
  /// In en, this message translates to:
  /// **'You scored {score}%'**
  String safeDrillResult(int score);

  /// No description provided for @safeDrillSafe.
  ///
  /// In en, this message translates to:
  /// **'Safe choice'**
  String get safeDrillSafe;

  /// No description provided for @safeDrillRisky.
  ///
  /// In en, this message translates to:
  /// **'Risky choice'**
  String get safeDrillRisky;

  /// No description provided for @homeProtected.
  ///
  /// In en, this message translates to:
  /// **'You\'re protected'**
  String get homeProtected;

  /// No description provided for @homeRingLabel.
  ///
  /// In en, this message translates to:
  /// **'{on} of {total} protections on'**
  String homeRingLabel(int on, int total);

  /// No description provided for @homeNeedsAttention.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 protection needs attention} other{{n} protections need attention}}'**
  String homeNeedsAttention(int n);

  /// No description provided for @homeProtectedDetail.
  ///
  /// In en, this message translates to:
  /// **'All shields are up. FraudShield keeps watching in the background.'**
  String get homeProtectedDetail;

  /// No description provided for @homeAttentionDetail.
  ///
  /// In en, this message translates to:
  /// **'Turn them on below to stay fully safe.'**
  String get homeAttentionDetail;

  /// No description provided for @homeQuick.
  ///
  /// In en, this message translates to:
  /// **'Quick actions'**
  String get homeQuick;

  /// No description provided for @homeStatus.
  ///
  /// In en, this message translates to:
  /// **'Protection status'**
  String get homeStatus;

  /// No description provided for @homeStatusSub.
  ///
  /// In en, this message translates to:
  /// **'Tap a card to check again or turn it on'**
  String get homeStatusSub;

  /// No description provided for @homeTools.
  ///
  /// In en, this message translates to:
  /// **'Tools & help'**
  String get homeTools;

  /// No description provided for @homeAccountSub.
  ///
  /// In en, this message translates to:
  /// **'Stop account takeover and SMS theft'**
  String get homeAccountSub;

  /// No description provided for @homeScamHelp.
  ///
  /// In en, this message translates to:
  /// **'Scam help'**
  String get homeScamHelp;

  /// No description provided for @homeCallGuard.
  ///
  /// In en, this message translates to:
  /// **'Call guard'**
  String get homeCallGuard;

  /// No description provided for @homeCleaner.
  ///
  /// In en, this message translates to:
  /// **'Clean leftovers'**
  String get homeCleaner;

  /// No description provided for @homeScammed.
  ///
  /// In en, this message translates to:
  /// **'I was scammed'**
  String get homeScammed;

  /// No description provided for @ui2LoginPromise.
  ///
  /// In en, this message translates to:
  /// **'Stops scams, fake sites and account theft - before they reach you.'**
  String get ui2LoginPromise;

  /// No description provided for @ui1VpnOptions.
  ///
  /// In en, this message translates to:
  /// **'Privacy & DNS options'**
  String get ui1VpnOptions;

  /// No description provided for @homeGroupPhone.
  ///
  /// In en, this message translates to:
  /// **'Your phone & apps'**
  String get homeGroupPhone;

  /// No description provided for @homeGroupPhoneSub.
  ///
  /// In en, this message translates to:
  /// **'Risky apps, cloning and leftover files'**
  String get homeGroupPhoneSub;

  /// No description provided for @homeGroupCalls.
  ///
  /// In en, this message translates to:
  /// **'Calls & messages'**
  String get homeGroupCalls;

  /// No description provided for @homeGroupCallsSub.
  ///
  /// In en, this message translates to:
  /// **'Block scam calls, stop SMS theft'**
  String get homeGroupCallsSub;

  /// No description provided for @permTitle.
  ///
  /// In en, this message translates to:
  /// **'Permissions'**
  String get permTitle;

  /// No description provided for @permSummary.
  ///
  /// In en, this message translates to:
  /// **'{allowed} of {total} allowed'**
  String permSummary(int allowed, int total);

  /// No description provided for @permPending.
  ///
  /// In en, this message translates to:
  /// **'{n} need your OK - tap to allow'**
  String permPending(int n);

  /// No description provided for @permAllDone.
  ///
  /// In en, this message translates to:
  /// **'Everything FraudShield needs is allowed'**
  String get permAllDone;

  /// No description provided for @permIntro.
  ///
  /// In en, this message translates to:
  /// **'FraudShield asks only for what a protection needs. Tap an item: the exact Android page opens - switch it on and come back.'**
  String get permIntro;

  /// No description provided for @permNeedsOk.
  ///
  /// In en, this message translates to:
  /// **'Needs your OK'**
  String get permNeedsOk;

  /// No description provided for @permAllowed.
  ///
  /// In en, this message translates to:
  /// **'Allowed'**
  String get permAllowed;

  /// No description provided for @permByHand.
  ///
  /// In en, this message translates to:
  /// **'Check in phone settings'**
  String get permByHand;

  /// No description provided for @permOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get permOptional;

  /// No description provided for @permAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get permAllow;

  /// No description provided for @permOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get permOpen;

  /// No description provided for @permConfirmHint.
  ///
  /// In en, this message translates to:
  /// **'Your phone keeps this setting private, so FraudShield cannot see it. Tap Open, choose \"No restrictions\" (or allow it), then tap \"I\'ve done this\".'**
  String get permConfirmHint;

  /// No description provided for @permConfirmDone.
  ///
  /// In en, this message translates to:
  /// **'I\'ve done this'**
  String get permConfirmDone;

  /// No description provided for @permConfirmedByYou.
  ///
  /// In en, this message translates to:
  /// **'On (you confirmed)'**
  String get permConfirmedByYou;

  /// No description provided for @permOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get permOn;

  /// No description provided for @permNameNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get permNameNotifications;

  /// No description provided for @permWhyNotifications.
  ///
  /// In en, this message translates to:
  /// **'So scam warnings can reach you.'**
  String get permWhyNotifications;

  /// No description provided for @permNameFullScreen.
  ///
  /// In en, this message translates to:
  /// **'Full-screen alerts'**
  String get permNameFullScreen;

  /// No description provided for @permWhyFullScreen.
  ///
  /// In en, this message translates to:
  /// **'Critical warnings show even on the lock screen.'**
  String get permWhyFullScreen;

  /// No description provided for @permNameNotifAccess.
  ///
  /// In en, this message translates to:
  /// **'Notification access'**
  String get permNameNotifAccess;

  /// No description provided for @permWhyNotifAccess.
  ///
  /// In en, this message translates to:
  /// **'Checks links in your messages and notifications. Message text is never uploaded.'**
  String get permWhyNotifAccess;

  /// No description provided for @permNameFiles.
  ///
  /// In en, this message translates to:
  /// **'All files access'**
  String get permNameFiles;

  /// No description provided for @permWhyFiles.
  ///
  /// In en, this message translates to:
  /// **'Scans downloaded APK and PDF files for danger.'**
  String get permWhyFiles;

  /// No description provided for @permNamePhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get permNamePhone;

  /// No description provided for @permWhyPhone.
  ///
  /// In en, this message translates to:
  /// **'Checks call forwarding and powers the scam alarm.'**
  String get permWhyPhone;

  /// No description provided for @permNameVpn.
  ///
  /// In en, this message translates to:
  /// **'Fake-website protection (VPN)'**
  String get permNameVpn;

  /// No description provided for @permWhyVpn.
  ///
  /// In en, this message translates to:
  /// **'Blocks fake and dangerous sites in every app.'**
  String get permWhyVpn;

  /// No description provided for @permNameCallScreening.
  ///
  /// In en, this message translates to:
  /// **'Caller ID & spam'**
  String get permNameCallScreening;

  /// No description provided for @permWhyCallScreening.
  ///
  /// In en, this message translates to:
  /// **'Lets Call guard stop scam calls.'**
  String get permWhyCallScreening;

  /// No description provided for @permNameContacts.
  ///
  /// In en, this message translates to:
  /// **'Contacts'**
  String get permNameContacts;

  /// No description provided for @permWhyContacts.
  ///
  /// In en, this message translates to:
  /// **'Your saved contacts are never blocked.'**
  String get permWhyContacts;

  /// No description provided for @permNameCallLog.
  ///
  /// In en, this message translates to:
  /// **'Call history'**
  String get permNameCallLog;

  /// No description provided for @permWhyCallLog.
  ///
  /// In en, this message translates to:
  /// **'Lets FraudShield see the caller\'s number so it can check it against your contacts.'**
  String get permWhyCallLog;

  /// No description provided for @permNameUsage.
  ///
  /// In en, this message translates to:
  /// **'Usage access'**
  String get permNameUsage;

  /// No description provided for @permWhyUsage.
  ///
  /// In en, this message translates to:
  /// **'Notices apps that open by themselves.'**
  String get permWhyUsage;

  /// No description provided for @permNameBattery.
  ///
  /// In en, this message translates to:
  /// **'Battery: no restrictions'**
  String get permNameBattery;

  /// No description provided for @permWhyBattery.
  ///
  /// In en, this message translates to:
  /// **'Keeps protection running in the background.'**
  String get permWhyBattery;

  /// No description provided for @permNameAutostart.
  ///
  /// In en, this message translates to:
  /// **'Autostart (phone maker setting)'**
  String get permNameAutostart;

  /// No description provided for @permWhyAutostart.
  ///
  /// In en, this message translates to:
  /// **'Lets protection start again after a restart. Android cannot show us this one - please check it.'**
  String get permWhyAutostart;

  /// No description provided for @qrTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan a QR before you pay'**
  String get qrTitle;

  /// No description provided for @qrIntro.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at the QR code. FraudShield checks it first - nothing is paid or opened from here.'**
  String get qrIntro;

  /// No description provided for @qrScanButton.
  ///
  /// In en, this message translates to:
  /// **'Scan QR with camera'**
  String get qrScanButton;

  /// No description provided for @qrCameraLabel.
  ///
  /// In en, this message translates to:
  /// **'Camera view for scanning a QR code'**
  String get qrCameraLabel;

  /// No description provided for @qrNoCamera.
  ///
  /// In en, this message translates to:
  /// **'FraudShield needs the camera only to read the QR code. Allow Camera in settings, then try again.'**
  String get qrNoCamera;

  /// No description provided for @qrCameraError.
  ///
  /// In en, this message translates to:
  /// **'The camera could not start. Close other camera apps and try again.'**
  String get qrCameraError;

  /// No description provided for @qrOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get qrOpenSettings;

  /// No description provided for @qrFound.
  ///
  /// In en, this message translates to:
  /// **'QR code read'**
  String get qrFound;

  /// No description provided for @qrPlainTitle.
  ///
  /// In en, this message translates to:
  /// **'No payment or website in this QR'**
  String get qrPlainTitle;

  /// No description provided for @qrPlainBody.
  ///
  /// In en, this message translates to:
  /// **'This QR holds only text, so there is nothing to pay or open. Never pay from a QR someone sends to give you money.'**
  String get qrPlainBody;

  /// No description provided for @qrLinkBad.
  ///
  /// In en, this message translates to:
  /// **'Dangerous website - do not open it'**
  String get qrLinkBad;

  /// No description provided for @qrLinkSusp.
  ///
  /// In en, this message translates to:
  /// **'Suspicious website - be careful'**
  String get qrLinkSusp;

  /// No description provided for @qrLinkSafe.
  ///
  /// In en, this message translates to:
  /// **'No warning signs found for this website'**
  String get qrLinkSafe;

  /// No description provided for @qrLinkFakeBrand.
  ///
  /// In en, this message translates to:
  /// **'Looks like {brand} but is not. Real site: {url}'**
  String qrLinkFakeBrand(String brand, String url);

  /// No description provided for @qrAgain.
  ///
  /// In en, this message translates to:
  /// **'Scan another QR'**
  String get qrAgain;

  /// No description provided for @inboxTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get inboxTitle;

  /// No description provided for @searchTitle.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchTitle;

  /// No description provided for @moreMenu.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get moreMenu;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search: call, SMS, QR, VPN, speak ...'**
  String get searchHint;

  /// No description provided for @searchNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing found for \"{q}\". Try another word, e.g. call, SMS, UPI, apps.'**
  String searchNothing(String q);

  /// No description provided for @inboxClear.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get inboxClear;

  /// No description provided for @inboxEmpty.
  ///
  /// In en, this message translates to:
  /// **'No FraudShield notifications in the last 36 hours.'**
  String get inboxEmpty;

  /// No description provided for @inboxIntro.
  ///
  /// In en, this message translates to:
  /// **'Everything FraudShield told you in the last 36 hours, newest first. Kept on this phone only.'**
  String get inboxIntro;

  /// No description provided for @inboxWhy.
  ///
  /// In en, this message translates to:
  /// **'Why you got this'**
  String get inboxWhy;

  /// No description provided for @inboxTodo.
  ///
  /// In en, this message translates to:
  /// **'What to do now'**
  String get inboxTodo;

  /// No description provided for @inboxRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove this notification'**
  String get inboxRemove;

  /// No description provided for @inboxClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get inboxClose;

  /// No description provided for @inboxWhyGuardian.
  ///
  /// In en, this message translates to:
  /// **'Someone who chose you as their guardian had a scam stopped on their phone. FraudShield tells the guardian at once, with the reason - never the caller\'s number or any message.'**
  String get inboxWhyGuardian;

  /// No description provided for @inboxTodoGuardian.
  ///
  /// In en, this message translates to:
  /// **'Call them now and check they are OK. If they already paid or shared a code, help them call 1930.'**
  String get inboxTodoGuardian;

  /// No description provided for @inboxWhyCallEnded.
  ///
  /// In en, this message translates to:
  /// **'During a call from a number that is not in your contacts, a scam sign happened: a one-time code arrived, or a screen-sharing, bank / UPI, Gallery, Camera or Files app was opened. Scammers use exactly these steps, so FraudShield ended the call.'**
  String get inboxWhyCallEnded;

  /// No description provided for @inboxTodoCallEnded.
  ///
  /// In en, this message translates to:
  /// **'Do not call that number back. Never share an OTP or open a screen-sharing app for a caller. If you already paid or shared a code, call 1930 now.'**
  String get inboxTodoCallEnded;

  /// No description provided for @inboxWhyCallWarning.
  ///
  /// In en, this message translates to:
  /// **'A scam sign happened during a call (a code, a screen-sharing or bank app, the Gallery). The caller is saved in your contacts, so FraudShield only warned you and did not end the call.'**
  String get inboxWhyCallWarning;

  /// No description provided for @inboxTodoCallWarning.
  ///
  /// In en, this message translates to:
  /// **'If you did not expect this, hang up and call the person back on the number you know. Share no code.'**
  String get inboxTodoCallWarning;

  /// No description provided for @inboxWhyFakeSite.
  ///
  /// In en, this message translates to:
  /// **'An app or the browser tried to open a website that copies a real brand or is on the list of scam sites. FraudShield blocked it before it loaded.'**
  String get inboxWhyFakeSite;

  /// No description provided for @inboxTodoFakeSite.
  ///
  /// In en, this message translates to:
  /// **'Do not try to open it another way. Use the real app or type the real website address yourself.'**
  String get inboxTodoFakeSite;

  /// No description provided for @inboxWhyDangerousApp.
  ///
  /// In en, this message translates to:
  /// **'An app on your phone looks dangerous: it may copy the name of a real app, come from outside the app store, or ask for your SMS or screen.'**
  String get inboxWhyDangerousApp;

  /// No description provided for @inboxTodoDangerousApp.
  ///
  /// In en, this message translates to:
  /// **'Open it in FraudShield (Risky apps) and uninstall it, unless you are sure it is genuine.'**
  String get inboxTodoDangerousApp;

  /// No description provided for @inboxWhyAppAccess.
  ///
  /// In en, this message translates to:
  /// **'An app got access to your SMS (OTPs) or to control your screen - the two things bank-fraud apps need. FraudShield cut that app\'s internet so it cannot send anything out.'**
  String get inboxWhyAppAccess;

  /// No description provided for @inboxTodoAppAccess.
  ///
  /// In en, this message translates to:
  /// **'If you do not know this app, uninstall it. If you do, remove that access in Settings > Apps.'**
  String get inboxTodoAppAccess;

  /// No description provided for @inboxWhyForwarding.
  ///
  /// In en, this message translates to:
  /// **'Call forwarding was switched on. Your calls - and bank OTP calls - could go to someone else\'s phone.'**
  String get inboxWhyForwarding;

  /// No description provided for @inboxTodoForwarding.
  ///
  /// In en, this message translates to:
  /// **'If you did not switch it on, turn it off at once (Phone settings > Call forwarding) and call your bank.'**
  String get inboxTodoForwarding;

  /// No description provided for @inboxWhyDangerousFile.
  ///
  /// In en, this message translates to:
  /// **'A file that arrived on your phone (Download, WhatsApp) looks dangerous - for example an app installer from outside the app store.'**
  String get inboxWhyDangerousFile;

  /// No description provided for @inboxTodoDangerousFile.
  ///
  /// In en, this message translates to:
  /// **'Do not open it. Delete it from the alert or from Leftover files.'**
  String get inboxTodoDangerousFile;

  /// No description provided for @inboxWhyAccount.
  ///
  /// In en, this message translates to:
  /// **'Something happened that is used to take over accounts: a login code you did not ask for, a new device on WhatsApp / Telegram, or a SIM change.'**
  String get inboxWhyAccount;

  /// No description provided for @inboxTodoAccount.
  ///
  /// In en, this message translates to:
  /// **'Never share the code. Open the app and log out other devices; call your operator if your SIM stopped working.'**
  String get inboxTodoAccount;

  /// No description provided for @inboxWhyOther.
  ///
  /// In en, this message translates to:
  /// **'FraudShield sent this to tell you about your phone\'s protection.'**
  String get inboxWhyOther;

  /// No description provided for @inboxTodoOther.
  ///
  /// In en, this message translates to:
  /// **'Read the message above. Open FraudShield if it asks you to switch something on.'**
  String get inboxTodoOther;

  /// No description provided for @inboxWhyCallScreened.
  ///
  /// In en, this message translates to:
  /// **'FraudShield\'s call guard looked at an incoming call: it was blocked (a number you or many users reported, or one you blocked), or let through with a note saying who was calling.'**
  String get inboxWhyCallScreened;

  /// No description provided for @inboxTodoCallScreened.
  ///
  /// In en, this message translates to:
  /// **'Nothing to do. If a call you wanted was blocked, open Call guard and tap \"Not spam\" for that number.'**
  String get inboxTodoCallScreened;

  /// No description provided for @inboxWhyFakeSms.
  ///
  /// In en, this message translates to:
  /// **'An SMS that talks about a bank, UPI, KYC or an OTP came from an ordinary mobile number. Real banks always send from a registered sender name (like VM-SBIINB), so this is very likely fake.'**
  String get inboxWhyFakeSms;

  /// No description provided for @inboxTodoFakeSms.
  ///
  /// In en, this message translates to:
  /// **'Do not open its link, call its number or share any code. Delete the SMS; you can report the number at sancharsaathi.gov.in (Chakshu).'**
  String get inboxTodoFakeSms;

  /// No description provided for @inboxWhyAdSpam.
  ///
  /// In en, this message translates to:
  /// **'An app just got the right to show its own pop-ups or ads over other apps (or full-screen notifications). Apps that misuse this flood you with ads and fake \"virus\" warnings.'**
  String get inboxWhyAdSpam;

  /// No description provided for @inboxTodoAdSpam.
  ///
  /// In en, this message translates to:
  /// **'If you allowed it yourself for a reason, nothing to do. If not, tap the alert (or open Risky apps) and switch that permission off.'**
  String get inboxTodoAdSpam;

  /// No description provided for @inboxWhyProtection.
  ///
  /// In en, this message translates to:
  /// **'One of FraudShield\'s protections stopped working - for example web protection was switched off, notification access was removed, you were signed out or the server could not be reached for a long time.'**
  String get inboxWhyProtection;

  /// No description provided for @inboxTodoProtection.
  ///
  /// In en, this message translates to:
  /// **'Open FraudShield; the home screen shows what is off and a button to switch it back on. If it was the server, just keep the internet on - FraudShield catches up by itself.'**
  String get inboxTodoProtection;

  /// No description provided for @inboxWhySim.
  ///
  /// In en, this message translates to:
  /// **'Something changed with your SIM: it was removed and put back, a different SIM was put in, or it had no network for a long time while Wi-Fi worked. Scammers move a victim\'s number to their own SIM (SIM swap) to receive bank OTPs.'**
  String get inboxWhySim;

  /// No description provided for @inboxTodoSim.
  ///
  /// In en, this message translates to:
  /// **'If you did it yourself, nothing to do. If not, call your operator at once from another phone and ask your bank to block net banking / UPI.'**
  String get inboxTodoSim;

  /// No description provided for @inboxWhyWeekly.
  ///
  /// In en, this message translates to:
  /// **'Once a week FraudShield sums up what it stopped on this phone: fake sites, scam calls and tracker / ad requests. The counts are made on your phone only.'**
  String get inboxWhyWeekly;

  /// No description provided for @inboxTodoWeekly.
  ///
  /// In en, this message translates to:
  /// **'Nothing to do. Tap \"Your week with FraudShield\" on the home screen to see the details.'**
  String get inboxTodoWeekly;

  /// No description provided for @inboxWhyCleanup.
  ///
  /// In en, this message translates to:
  /// **'FraudShield found files that apps you removed left behind, or old app installers you no longer need.'**
  String get inboxWhyCleanup;

  /// No description provided for @inboxTodoCleanup.
  ///
  /// In en, this message translates to:
  /// **'Open Leftover files, check the list and delete what you do not need. Nothing is deleted without you.'**
  String get inboxTodoCleanup;

  /// No description provided for @qrFromImage.
  ///
  /// In en, this message translates to:
  /// **'Choose a QR picture (screenshot or photo)'**
  String get qrFromImage;

  /// No description provided for @qrNoQrInImage.
  ///
  /// In en, this message translates to:
  /// **'No QR code found in this picture. Choose a clearer picture, or scan the QR with the camera.'**
  String get qrNoQrInImage;

  /// No description provided for @weekTitle.
  ///
  /// In en, this message translates to:
  /// **'Your week with FraudShield'**
  String get weekTitle;

  /// No description provided for @weekTileSub.
  ///
  /// In en, this message translates to:
  /// **'What was stopped in the last 7 days'**
  String get weekTileSub;

  /// No description provided for @weekIntro.
  ///
  /// In en, this message translates to:
  /// **'The last 7 days on this phone: what FraudShield stopped and what still needs you.'**
  String get weekIntro;

  /// No description provided for @weekQuiet.
  ///
  /// In en, this message translates to:
  /// **'A quiet week - nothing dangerous reached you.'**
  String get weekQuiet;

  /// No description provided for @weekStopped.
  ///
  /// In en, this message translates to:
  /// **'{n} dangerous sites and calls stopped this week'**
  String weekStopped(int n);

  /// No description provided for @weekSites.
  ///
  /// In en, this message translates to:
  /// **'{n} fake or scam websites blocked'**
  String weekSites(int n);

  /// No description provided for @weekCalls.
  ///
  /// In en, this message translates to:
  /// **'{n} scam or spam calls blocked or silenced'**
  String weekCalls(int n);

  /// No description provided for @weekTrackers.
  ///
  /// In en, this message translates to:
  /// **'{n} tracker and ad requests blocked'**
  String weekTrackers(int n);

  /// No description provided for @weekThreats.
  ///
  /// In en, this message translates to:
  /// **'{n} new threats this week · {open} still open'**
  String weekThreats(int n, int open);

  /// No description provided for @weekThreatsOffline.
  ///
  /// In en, this message translates to:
  /// **'Threat history could not be loaded (no internet)'**
  String get weekThreatsOffline;

  /// No description provided for @weekPermsTitle.
  ///
  /// In en, this message translates to:
  /// **'{n} protections are switched off'**
  String weekPermsTitle(int n);

  /// No description provided for @weekPermsBody.
  ///
  /// In en, this message translates to:
  /// **'Some protection cannot work until you allow it. It takes a minute.'**
  String get weekPermsBody;

  /// No description provided for @weekPermsFix.
  ///
  /// In en, this message translates to:
  /// **'Fix now'**
  String get weekPermsFix;

  /// No description provided for @weekAllOn.
  ///
  /// In en, this message translates to:
  /// **'Every protection is on.'**
  String get weekAllOn;

  /// No description provided for @accTitle.
  ///
  /// In en, this message translates to:
  /// **'Who can access my phone'**
  String get accTitle;

  /// No description provided for @accTileSub.
  ///
  /// In en, this message translates to:
  /// **'Apps that read SMS / OTPs or control your screen - stop them'**
  String get accTileSub;

  /// No description provided for @accIntro.
  ///
  /// In en, this message translates to:
  /// **'Apps that can read your SMS and OTPs, see or control your screen, or let someone else in. Stop anything you did not allow.'**
  String get accIntro;

  /// No description provided for @accSummary.
  ///
  /// In en, this message translates to:
  /// **'{high} need attention · {total, plural, =1{1 app} other{{total} apps}} listed'**
  String accSummary(int high, int total);

  /// No description provided for @accHigh.
  ///
  /// In en, this message translates to:
  /// **'Can steal OTPs or control your phone'**
  String get accHigh;

  /// No description provided for @accMedium.
  ///
  /// In en, this message translates to:
  /// **'Worth checking'**
  String get accMedium;

  /// No description provided for @accNone.
  ///
  /// In en, this message translates to:
  /// **'No app can read your SMS, control your screen or remote-control your phone.'**
  String get accNone;

  /// No description provided for @accFailed.
  ///
  /// In en, this message translates to:
  /// **'The list of apps could not be read. Pull down to try again.'**
  String get accFailed;

  /// No description provided for @accKindScreen.
  ///
  /// In en, this message translates to:
  /// **'Sees & controls screen'**
  String get accKindScreen;

  /// No description provided for @accKindRemote.
  ///
  /// In en, this message translates to:
  /// **'Remote control app'**
  String get accKindRemote;

  /// No description provided for @accKindSms.
  ///
  /// In en, this message translates to:
  /// **'Reads SMS & OTPs'**
  String get accKindSms;

  /// No description provided for @accKindNotif.
  ///
  /// In en, this message translates to:
  /// **'Reads notifications'**
  String get accKindNotif;

  /// No description provided for @accKindOverlay.
  ///
  /// In en, this message translates to:
  /// **'Draws over apps'**
  String get accKindOverlay;

  /// No description provided for @accKindAdmin.
  ///
  /// In en, this message translates to:
  /// **'Device admin'**
  String get accKindAdmin;

  /// No description provided for @accKindAds.
  ///
  /// In en, this message translates to:
  /// **'Floods ads'**
  String get accKindAds;

  /// No description provided for @accBlockInternet.
  ///
  /// In en, this message translates to:
  /// **'Block its internet now'**
  String get accBlockInternet;

  /// No description provided for @accAllowInternet.
  ///
  /// In en, this message translates to:
  /// **'Allow internet again'**
  String get accAllowInternet;

  /// No description provided for @accNetBlocked.
  ///
  /// In en, this message translates to:
  /// **'Internet blocked'**
  String get accNetBlocked;

  /// No description provided for @accAutoBlocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked by FraudShield'**
  String get accAutoBlocked;

  /// No description provided for @accNotFromPlay.
  ///
  /// In en, this message translates to:
  /// **'Not installed from Google Play'**
  String get accNotFromPlay;

  /// No description provided for @accRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove: {what}'**
  String accRemove(String what);

  /// No description provided for @accLimit.
  ///
  /// In en, this message translates to:
  /// **'Blocking its internet stops an app sending your OTPs or screen anywhere. Android does not let any app switch another app off - to remove its access for good, use Remove or Uninstall.'**
  String get accLimit;

  /// No description provided for @permNameOverlay.
  ///
  /// In en, this message translates to:
  /// **'Show warnings over other apps'**
  String get permNameOverlay;

  /// No description provided for @permWhyOverlay.
  ///
  /// In en, this message translates to:
  /// **'When you tap a fake or scam link, FraudShield blocks it and shows its red warning page right on top of the browser - instead of only a notification.'**
  String get permWhyOverlay;

  /// No description provided for @permNameBgPopup.
  ///
  /// In en, this message translates to:
  /// **'Pop-up windows in background (Xiaomi)'**
  String get permNameBgPopup;

  /// No description provided for @permWhyBgPopup.
  ///
  /// In en, this message translates to:
  /// **'Xiaomi also needs \"Display pop-up windows while running in the background\" for the warning page to appear over the browser.'**
  String get permWhyBgPopup;

  /// No description provided for @secWaAlertTitle.
  ///
  /// In en, this message translates to:
  /// **'Someone may be trying to get into your WhatsApp'**
  String get secWaAlertTitle;

  /// No description provided for @secWaAlertBody.
  ///
  /// In en, this message translates to:
  /// **'{what} at {time}. Do the two highlighted steps now.'**
  String secWaAlertBody(String what, String time);

  /// No description provided for @secWaWhatCode.
  ///
  /// In en, this message translates to:
  /// **'A WhatsApp login code you did not ask for'**
  String get secWaWhatCode;

  /// No description provided for @secWaWhatDevice.
  ///
  /// In en, this message translates to:
  /// **'A new device or session on your WhatsApp'**
  String get secWaWhatDevice;

  /// No description provided for @secWaClearTitle.
  ///
  /// In en, this message translates to:
  /// **'No suspicious WhatsApp activity found'**
  String get secWaClearTitle;

  /// No description provided for @secWaClearBody.
  ///
  /// In en, this message translates to:
  /// **'FraudShield watches for new linked devices and login codes. Finish the checklist so nobody can take over.'**
  String get secWaClearBody;

  /// No description provided for @secWaUnknown.
  ///
  /// In en, this message translates to:
  /// **'Could not check right now - the checklist below still works.'**
  String get secWaUnknown;

  /// No description provided for @secChecklist.
  ///
  /// In en, this message translates to:
  /// **'Your safety checklist'**
  String get secChecklist;

  /// No description provided for @secProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} done'**
  String secProgress(int done, int total);

  /// No description provided for @secOpenWa.
  ///
  /// In en, this message translates to:
  /// **'Open WhatsApp'**
  String get secOpenWa;

  /// No description provided for @secDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get secDone;

  /// No description provided for @secOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get secOptional;

  /// No description provided for @secDoNow.
  ///
  /// In en, this message translates to:
  /// **'Do this now'**
  String get secDoNow;

  /// No description provided for @secWaLinkedTitle.
  ///
  /// In en, this message translates to:
  /// **'Log out devices you don\'t know'**
  String get secWaLinkedTitle;

  /// No description provided for @secWaLinkedBody.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp > tap ⋮ (3 dots) > Linked devices > tap any device you don\'t recognise > Log out.'**
  String get secWaLinkedBody;

  /// No description provided for @secWaPinTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn on two-step verification'**
  String get secWaPinTitle;

  /// No description provided for @secWaPinBody.
  ///
  /// In en, this message translates to:
  /// **'Settings > Account > Two-step verification > Turn on > choose a 6-digit PIN only you know.'**
  String get secWaPinBody;

  /// No description provided for @secWaEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a recovery email'**
  String get secWaEmailTitle;

  /// No description provided for @secWaEmailBody.
  ///
  /// In en, this message translates to:
  /// **'In two-step verification, add your email address - then only you can reset the PIN.'**
  String get secWaEmailBody;

  /// No description provided for @secWaNotifTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn on security notifications'**
  String get secWaNotifTitle;

  /// No description provided for @secWaNotifBody.
  ///
  /// In en, this message translates to:
  /// **'Settings > Account > Security notifications > On. WhatsApp then tells you when something changes.'**
  String get secWaNotifBody;

  /// No description provided for @secWaPasskeyTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a passkey'**
  String get secWaPasskeyTitle;

  /// No description provided for @secWaPasskeyBody.
  ///
  /// In en, this message translates to:
  /// **'Settings > Account > Passkeys > Create passkey. Your screen lock then protects every login.'**
  String get secWaPasskeyBody;

  /// No description provided for @secWaReregTitle.
  ///
  /// In en, this message translates to:
  /// **'If someone took your account'**
  String get secWaReregTitle;

  /// No description provided for @secWaReregBody.
  ///
  /// In en, this message translates to:
  /// **'Open WhatsApp and register your number again with the SMS code. The other person is logged out at once. Never share that code with anyone.'**
  String get secWaReregBody;

  /// No description provided for @secNotInstalled.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp is not installed on this phone'**
  String get secNotInstalled;

  /// No description provided for @secReviewPerms.
  ///
  /// In en, this message translates to:
  /// **'Review permissions'**
  String get secReviewPerms;

  /// No description provided for @secSmsAppsTitle.
  ///
  /// In en, this message translates to:
  /// **'Apps that can read or send your SMS'**
  String get secSmsAppsTitle;

  /// No description provided for @secSmsNone.
  ///
  /// In en, this message translates to:
  /// **'No app can read your SMS except the system'**
  String get secSmsNone;

  /// No description provided for @secSmsCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not list the apps right now.'**
  String get secSmsCheckFailed;

  /// No description provided for @secFwdOperatorTitle.
  ///
  /// In en, this message translates to:
  /// **'Forwarding at your mobile operator'**
  String get secFwdOperatorTitle;

  /// No description provided for @secFwdOperatorBody.
  ///
  /// In en, this message translates to:
  /// **'Call forwarding can be checked and switched off with standard codes - FraudShield opens your dialer, you press call. SMS forwarding services differ by operator: ask customer care (below).'**
  String get secFwdOperatorBody;

  /// No description provided for @secFwdCheck.
  ///
  /// In en, this message translates to:
  /// **'Check call forwarding (*#21#)'**
  String get secFwdCheck;

  /// No description provided for @secFwdCancel.
  ///
  /// In en, this message translates to:
  /// **'Switch off all forwarding (##002#)'**
  String get secFwdCancel;

  /// No description provided for @authForgot.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get authForgot;

  /// No description provided for @authNotSetUp.
  ///
  /// In en, this message translates to:
  /// **'Sign-up with email is not switched on yet on our side. Please try again later.'**
  String get authNotSetUp;

  /// No description provided for @authConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get authConfirmPassword;

  /// No description provided for @leakPwFound.
  ///
  /// In en, this message translates to:
  /// **'This password appeared in data leaks {n} times - choose another one'**
  String leakPwFound(int n);

  /// No description provided for @leakTitle.
  ///
  /// In en, this message translates to:
  /// **'Has my password leaked?'**
  String get leakTitle;

  /// No description provided for @leakTileSub.
  ///
  /// In en, this message translates to:
  /// **'Check a password against known data leaks'**
  String get leakTileSub;

  /// No description provided for @leakIntro.
  ///
  /// In en, this message translates to:
  /// **'Criminals try leaked passwords on bank, email and UPI apps. Check yours - the password never leaves your phone.'**
  String get leakIntro;

  /// No description provided for @leakPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password to check'**
  String get leakPasswordLabel;

  /// No description provided for @leakCheckButton.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get leakCheckButton;

  /// No description provided for @leakFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Leaked {n} times - change it now'**
  String leakFoundTitle(int n);

  /// No description provided for @leakFoundBody.
  ///
  /// In en, this message translates to:
  /// **'Change this password everywhere you use it, starting with email, bank and UPI apps. Never reuse it.'**
  String get leakFoundBody;

  /// No description provided for @leakCleanTitle.
  ///
  /// In en, this message translates to:
  /// **'Not found in known leaks'**
  String get leakCleanTitle;

  /// No description provided for @leakCleanBody.
  ///
  /// In en, this message translates to:
  /// **'Good. Still use a different password for every important account.'**
  String get leakCleanBody;

  /// No description provided for @leakUnknownTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not check right now'**
  String get leakUnknownTitle;

  /// No description provided for @leakUnknownBody.
  ///
  /// In en, this message translates to:
  /// **'Check your internet and try again.'**
  String get leakUnknownBody;

  /// No description provided for @leakPrivacy.
  ///
  /// In en, this message translates to:
  /// **'How it works: the password is scrambled on your phone and only the first 5 characters of that code are sent to Have I Been Pwned - never the password itself.'**
  String get leakPrivacy;

  /// No description provided for @authPwMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords match'**
  String get authPwMatch;

  /// No description provided for @authPwMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match - type the same password twice'**
  String get authPwMismatch;

  /// No description provided for @authShowPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get authShowPassword;

  /// No description provided for @authHidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get authHidePassword;

  /// No description provided for @authResetSent.
  ///
  /// In en, this message translates to:
  /// **'We sent a password reset link to {email}.'**
  String authResetSent(String email);

  /// No description provided for @authEnterEmailFirst.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address first'**
  String get authEnterEmailFirst;

  /// No description provided for @authGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get authGoogle;

  /// No description provided for @authSignedInElsewhere.
  ///
  /// In en, this message translates to:
  /// **'Your account was signed in on another phone, so FraudShield signed out here. FraudShield works on one phone at a time - sign in again to protect this phone.'**
  String get authSignedInElsewhere;

  /// No description provided for @authOr.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get authOr;

  /// No description provided for @authGoogleNotSetUp.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in is not available yet. Please use email and password.'**
  String get authGoogleNotSetUp;

  /// No description provided for @authVerifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify your email'**
  String get authVerifyTitle;

  /// No description provided for @authVerifyBody.
  ///
  /// In en, this message translates to:
  /// **'We sent a link to {email}. Open it, then come back and tap \"I\'ve verified\".'**
  String authVerifyBody(String email);

  /// No description provided for @authCheckSpam.
  ///
  /// In en, this message translates to:
  /// **'Can\'t find it? Look in Spam or Promotions.'**
  String get authCheckSpam;

  /// No description provided for @authResend.
  ///
  /// In en, this message translates to:
  /// **'Send the email again'**
  String get authResend;

  /// No description provided for @authResent.
  ///
  /// In en, this message translates to:
  /// **'Email sent again.'**
  String get authResent;

  /// No description provided for @authVerifiedBtn.
  ///
  /// In en, this message translates to:
  /// **'I\'ve verified'**
  String get authVerifiedBtn;

  /// No description provided for @authNotYet.
  ///
  /// In en, this message translates to:
  /// **'Not verified yet - open the link in the email first.'**
  String get authNotYet;

  /// No description provided for @authOtherAccount.
  ///
  /// In en, this message translates to:
  /// **'Use a different account'**
  String get authOtherAccount;

  /// No description provided for @authEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address, like name@example.com'**
  String get authEmailInvalid;

  /// No description provided for @authPw8.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters'**
  String get authPw8;

  /// No description provided for @authPwMax.
  ///
  /// In en, this message translates to:
  /// **'Use at most 72 characters'**
  String get authPwMax;

  /// No description provided for @authPwMix.
  ///
  /// In en, this message translates to:
  /// **'Use letters and numbers together'**
  String get authPwMix;

  /// No description provided for @authPwCommon.
  ///
  /// In en, this message translates to:
  /// **'This password is too common - choose another'**
  String get authPwCommon;

  /// No description provided for @authPwName.
  ///
  /// In en, this message translates to:
  /// **'Do not use your email name in the password'**
  String get authPwName;

  /// No description provided for @authStrength.
  ///
  /// In en, this message translates to:
  /// **'Password strength: {level}'**
  String authStrength(String level);

  /// No description provided for @authWeak.
  ///
  /// In en, this message translates to:
  /// **'weak'**
  String get authWeak;

  /// No description provided for @authFair.
  ///
  /// In en, this message translates to:
  /// **'fair'**
  String get authFair;

  /// No description provided for @authGood.
  ///
  /// In en, this message translates to:
  /// **'good'**
  String get authGood;

  /// No description provided for @authStrong.
  ///
  /// In en, this message translates to:
  /// **'strong'**
  String get authStrong;

  /// No description provided for @authTooMany.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait a few minutes and try again.'**
  String get authTooMany;

  /// No description provided for @authFailed.
  ///
  /// In en, this message translates to:
  /// **'Sign-in did not work. Please try again.'**
  String get authFailed;

  /// No description provided for @secFwdChecking.
  ///
  /// In en, this message translates to:
  /// **'Asking your network...'**
  String get secFwdChecking;

  /// No description provided for @secFwdOn.
  ///
  /// In en, this message translates to:
  /// **'Forwarding is ON - calls or SMS go to another number'**
  String get secFwdOn;

  /// No description provided for @secFwdAllOff.
  ///
  /// In en, this message translates to:
  /// **'Your network says nothing is forwarded'**
  String get secFwdAllOff;

  /// No description provided for @secFwdUnreadable.
  ///
  /// In en, this message translates to:
  /// **'Your network\'s answer could not be read - use the buttons below'**
  String get secFwdUnreadable;

  /// No description provided for @secFwdRefusedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your network refused the request'**
  String get secFwdRefusedTitle;

  /// No description provided for @secFwdRefusedBody.
  ///
  /// In en, this message translates to:
  /// **'Some networks (often Vi and Jio on 4G) answer \"Unexpected response from network\". Try this:\n1. Turn mobile data ON and try again.\n2. Settings > SIM > Preferred network type: choose one with 2G, then try again.\n3. Still not working? Call your operator (Vi 199, Jio 198, Airtel 121) and say: \"Please turn off all call and SMS forwarding on my number.\"'**
  String get secFwdRefusedBody;

  /// No description provided for @secFwdForwarded.
  ///
  /// In en, this message translates to:
  /// **'forwarded'**
  String get secFwdForwarded;

  /// No description provided for @secFwdNotForwarded.
  ///
  /// In en, this message translates to:
  /// **'not forwarded'**
  String get secFwdNotForwarded;

  /// No description provided for @secFwdRecheck.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get secFwdRecheck;

  /// No description provided for @secFwdTurnOff.
  ///
  /// In en, this message translates to:
  /// **'Turn off all forwarding'**
  String get secFwdTurnOff;

  /// No description provided for @secFwdOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn off all forwarding?'**
  String get secFwdOffTitle;

  /// No description provided for @secFwdOffBody.
  ///
  /// In en, this message translates to:
  /// **'FraudShield asks your network to stop ALL call and SMS forwarding. This also removes forwarding to voicemail if you use it - you can set that up again later.'**
  String get secFwdOffBody;

  /// No description provided for @secFwdOffConfirm.
  ///
  /// In en, this message translates to:
  /// **'Turn off'**
  String get secFwdOffConfirm;

  /// No description provided for @gaTitle.
  ///
  /// In en, this message translates to:
  /// **'Automatic alerts for family'**
  String get gaTitle;

  /// No description provided for @gaIntro.
  ///
  /// In en, this message translates to:
  /// **'When FraudShield stops a scam, your family can get an alert by themselves - only who and when, never the message, link or number.'**
  String get gaIntro;

  /// No description provided for @gaGetMyAlerts.
  ///
  /// In en, this message translates to:
  /// **'Let a family member get my alerts'**
  String get gaGetMyAlerts;

  /// No description provided for @gaGetMyAlertsBody.
  ///
  /// In en, this message translates to:
  /// **'Make a code and give it to them (up to 3 people). They type it into their FraudShield.'**
  String get gaGetMyAlertsBody;

  /// No description provided for @gaMyName.
  ///
  /// In en, this message translates to:
  /// **'Your name, as they will see it'**
  String get gaMyName;

  /// No description provided for @gaMyNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Papa, Maa, Asha'**
  String get gaMyNameHint;

  /// No description provided for @gaMakeCode.
  ///
  /// In en, this message translates to:
  /// **'Make a code'**
  String get gaMakeCode;

  /// No description provided for @gaCodeIs.
  ///
  /// In en, this message translates to:
  /// **'Code for your family member:'**
  String get gaCodeIs;

  /// No description provided for @gaCodeValid.
  ///
  /// In en, this message translates to:
  /// **'Works once, for 24 hours'**
  String get gaCodeValid;

  /// No description provided for @gaShare.
  ///
  /// In en, this message translates to:
  /// **'Send the code'**
  String get gaShare;

  /// No description provided for @gaShareText.
  ///
  /// In en, this message translates to:
  /// **'Please protect me in FraudShield: open FraudShield > Scam help > Family guardian > Protect a family member, and enter this code: {code}'**
  String gaShareText(String code);

  /// No description provided for @gaProtectSomeone.
  ///
  /// In en, this message translates to:
  /// **'Protect a family member'**
  String get gaProtectSomeone;

  /// No description provided for @gaProtectSomeoneBody.
  ///
  /// In en, this message translates to:
  /// **'Enter the code they made. You will get an alert whenever FraudShield stops a scam on their phone.'**
  String get gaProtectSomeoneBody;

  /// No description provided for @gaEnterCode.
  ///
  /// In en, this message translates to:
  /// **'Their 8-letter code'**
  String get gaEnterCode;

  /// No description provided for @gaAccept.
  ///
  /// In en, this message translates to:
  /// **'Start protecting'**
  String get gaAccept;

  /// No description provided for @gaYouProtect.
  ///
  /// In en, this message translates to:
  /// **'You protect {name}'**
  String gaYouProtect(String name);

  /// No description provided for @gaRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove this link'**
  String get gaRemove;

  /// No description provided for @gaCodeNotFound.
  ///
  /// In en, this message translates to:
  /// **'This code is wrong or has expired - ask them to make a new one.'**
  String get gaCodeNotFound;

  /// No description provided for @gaLimit.
  ///
  /// In en, this message translates to:
  /// **'Already 3 guardians (or already linked)'**
  String get gaLimit;

  /// No description provided for @gaBadInput.
  ///
  /// In en, this message translates to:
  /// **'Please check the name or code (you cannot use your own code).'**
  String get gaBadInput;

  /// No description provided for @permNameCallCut.
  ///
  /// In en, this message translates to:
  /// **'End scam calls automatically'**
  String get permNameCallCut;

  /// No description provided for @permWhyCallCut.
  ///
  /// In en, this message translates to:
  /// **'Lets FraudShield hang up a call from an unsaved number when a scam sign appears (an OTP arrives, a screen-sharing app opens). Saved contacts are never cut.'**
  String get permWhyCallCut;

  /// No description provided for @csTitle.
  ///
  /// In en, this message translates to:
  /// **'Call Shield - end scam calls'**
  String get csTitle;

  /// No description provided for @csIntro.
  ///
  /// In en, this message translates to:
  /// **'FraudShield hangs up for you when a call from an unsaved number turns into a scam. Saved contacts are never cut.'**
  String get csIntro;

  /// No description provided for @csOtp.
  ///
  /// In en, this message translates to:
  /// **'OTP arrives during the call'**
  String get csOtp;

  /// No description provided for @csOtpBody.
  ///
  /// In en, this message translates to:
  /// **'A code from your bank arrives while an unsaved number is on the line: the call is ended at once.'**
  String get csOtpBody;

  /// No description provided for @csRemote.
  ///
  /// In en, this message translates to:
  /// **'Screen-sharing app opened during the call'**
  String get csRemote;

  /// No description provided for @csRemoteBody.
  ///
  /// In en, this message translates to:
  /// **'AnyDesk, TeamViewer and similar apps opened while an unsaved number is on the line: the call is ended.'**
  String get csRemoteBody;

  /// No description provided for @csVideo.
  ///
  /// In en, this message translates to:
  /// **'Decline unknown video calls'**
  String get csVideo;

  /// No description provided for @csVideoBody.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp, Telegram, Signal, Skype, IMO, Botim video calls from unsaved numbers are declined - \"police\" video calls are a scam.'**
  String get csVideoBody;

  /// No description provided for @csAllVoip.
  ///
  /// In en, this message translates to:
  /// **'Decline ALL unknown internet calls'**
  String get csAllVoip;

  /// No description provided for @csAllVoipBody.
  ///
  /// In en, this message translates to:
  /// **'Every WhatsApp / Telegram / Signal call (voice and video) from an unsaved number is declined. Saved contacts are never declined. Switch off if you expect calls from new numbers (delivery, new contacts).'**
  String get csAllVoipBody;

  /// No description provided for @csSettingsSub.
  ///
  /// In en, this message translates to:
  /// **'Cut scam calls · warning screen · read aloud'**
  String get csSettingsSub;

  /// No description provided for @csLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Settings could not be loaded - tap to try again'**
  String get csLoadFailed;

  /// No description provided for @csShowWarning.
  ///
  /// In en, this message translates to:
  /// **'Show a warning after a scam call is cut'**
  String get csShowWarning;

  /// No description provided for @csShowWarningBody.
  ///
  /// In en, this message translates to:
  /// **'Opens the red STOP screen with what to do next. Off: the call is still cut and saved in Threat history, only a short notification remains.'**
  String get csShowWarningBody;

  /// No description provided for @csSpeakWarning.
  ///
  /// In en, this message translates to:
  /// **'Read the warning aloud'**
  String get csSpeakWarning;

  /// No description provided for @csSpeakWarningBody.
  ///
  /// In en, this message translates to:
  /// **'The phone speaks the STOP warning. Off by default - the warning appears silently.'**
  String get csSpeakWarningBody;

  /// No description provided for @csBankWarn.
  ///
  /// In en, this message translates to:
  /// **'Banking app opened during an unknown call: you get a warning, the call is not ended.'**
  String get csBankWarn;

  /// No description provided for @csBank.
  ///
  /// In en, this message translates to:
  /// **'Bank or UPI app opened during the call'**
  String get csBank;

  /// No description provided for @csBankBody.
  ///
  /// In en, this message translates to:
  /// **'PhonePe, Google Pay, Paytm, your bank app ... opened while an unsaved number is on the line (phone or WhatsApp call): the call is ended. Switch off to get only a warning.'**
  String get csBankBody;

  /// No description provided for @csNeedEndCalls.
  ///
  /// In en, this message translates to:
  /// **'Allow \"End scam calls automatically\" on the Permissions page'**
  String get csNeedEndCalls;

  /// No description provided for @csNeedContacts.
  ///
  /// In en, this message translates to:
  /// **'Allow Contacts and Call log, so saved contacts are recognised (until then no normal call is ended)'**
  String get csNeedContacts;

  /// No description provided for @csNeedNotif.
  ///
  /// In en, this message translates to:
  /// **'Allow notification access (OTPs and chat-app calls)'**
  String get csNeedNotif;

  /// No description provided for @csNeedUsage.
  ///
  /// In en, this message translates to:
  /// **'Allow usage access (to see a screen-sharing app open)'**
  String get csNeedUsage;

  /// No description provided for @csHonest.
  ///
  /// In en, this message translates to:
  /// **'FraudShield never listens to calls - no app on Android can. It acts on what the phone can see: codes arriving, apps opening, who is calling.'**
  String get csHonest;

  /// No description provided for @csEndedHeadline.
  ///
  /// In en, this message translates to:
  /// **'FraudShield ended the call to protect you'**
  String get csEndedHeadline;

  /// No description provided for @csArrestHeadline.
  ///
  /// In en, this message translates to:
  /// **'Police never arrest anyone on a video call'**
  String get csArrestHeadline;

  /// No description provided for @csArrestStep1.
  ///
  /// In en, this message translates to:
  /// **'Police, CBI, ED or customs never question or arrest anyone on a video call - this is a scam'**
  String get csArrestStep1;

  /// No description provided for @csArrestStep2.
  ///
  /// In en, this message translates to:
  /// **'Do not pay any fine, deposit or \"verification\" money'**
  String get csArrestStep2;

  /// No description provided for @csArrestStep3.
  ///
  /// In en, this message translates to:
  /// **'Do not stay on the call or keep the camera on'**
  String get csArrestStep3;

  /// No description provided for @csOtpStep1.
  ///
  /// In en, this message translates to:
  /// **'Never share an OTP - not with your bank, police, or anyone on a call'**
  String get csOtpStep1;

  /// No description provided for @csRemoteStep1.
  ///
  /// In en, this message translates to:
  /// **'Close the screen-sharing app (AnyDesk, TeamViewer...) and uninstall it'**
  String get csRemoteStep1;

  /// No description provided for @qrOtherAppTitle.
  ///
  /// In en, this message translates to:
  /// **'This QR opens another app or a setting - do not open it'**
  String get qrOtherAppTitle;

  /// No description provided for @qrOtherAppBody.
  ///
  /// In en, this message translates to:
  /// **'It is not a payment and not a web page. Codes like this can install apps, call or message numbers, or change Wi-Fi. Do not open it unless you know who made it.'**
  String get qrOtherAppBody;

  /// No description provided for @qrTooLongTitle.
  ///
  /// In en, this message translates to:
  /// **'Too long for a payment - suspicious'**
  String get qrTooLongTitle;

  /// No description provided for @qrTooLongBody.
  ///
  /// In en, this message translates to:
  /// **'This code is far longer than any real payment QR. Do not pay with it.'**
  String get qrTooLongBody;

  /// No description provided for @weekSitesAtLeast.
  ///
  /// In en, this message translates to:
  /// **'At least {n} fake sites blocked (the phone keeps the last 50)'**
  String weekSitesAtLeast(int n);

  /// No description provided for @weekMalware.
  ///
  /// In en, this message translates to:
  /// **'{n} connections to malware sites blocked'**
  String weekMalware(int n);

  /// No description provided for @msgTextCheckTitle.
  ///
  /// In en, this message translates to:
  /// **'Check message text for scams'**
  String get msgTextCheckTitle;

  /// No description provided for @msgTextCheckBody.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp, Telegram, SMS and other chat apps: the text of a new message is checked by FraudShield\'s model on your phone. The text is never sent anywhere. Apps you turn off below are skipped.'**
  String get msgTextCheckBody;

  /// No description provided for @msgTextCheckSwitch.
  ///
  /// In en, this message translates to:
  /// **'Warn me about scam messages'**
  String get msgTextCheckSwitch;

  /// No description provided for @inboxWhyScamMessage.
  ///
  /// In en, this message translates to:
  /// **'A new message in a chat app or SMS reads like a known scam (for example a KYC block, prize, parcel, job or refund message). FraudShield\'s model checked the text on your phone only.'**
  String get inboxWhyScamMessage;

  /// No description provided for @inboxTodoScamMessage.
  ///
  /// In en, this message translates to:
  /// **'Do not reply, open its link, pay or share any code. If it claims to be your bank or a company, call them on the number printed on your card or their official website. Block and report the sender.'**
  String get inboxTodoScamMessage;

  /// No description provided for @blockedNoInternet.
  ///
  /// In en, this message translates to:
  /// **'Blocked by FraudShield - this site has no internet access on your phone'**
  String get blockedNoInternet;

  /// No description provided for @termsOfUse.
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get termsOfUse;

  /// No description provided for @readTermsOfUse.
  ///
  /// In en, this message translates to:
  /// **'Read the terms of use'**
  String get readTermsOfUse;

  /// No description provided for @consentAgreeNote.
  ///
  /// In en, this message translates to:
  /// **'By tapping \"Agree and continue\" you accept FraudShield\'s Terms of Use and Privacy Policy. You must be 18 or older.'**
  String get consentAgreeNote;

  /// No description provided for @openSourceLicences.
  ///
  /// In en, this message translates to:
  /// **'Open-source licences'**
  String get openSourceLicences;

  /// No description provided for @blockStatsLatest.
  ///
  /// In en, this message translates to:
  /// **'Latest blocks'**
  String get blockStatsLatest;

  /// No description provided for @blockStatsSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See every block'**
  String get blockStatsSeeAll;

  /// No description provided for @permAllowAll.
  ///
  /// In en, this message translates to:
  /// **'Allow all'**
  String get permAllowAll;

  /// No description provided for @permAllowAllHint.
  ///
  /// In en, this message translates to:
  /// **'One tap: FraudShield opens each setting in turn. Just tap Allow, or switch FraudShield on, and come back - the next one opens by itself.'**
  String get permAllowAllHint;

  /// No description provided for @permStep.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}: {name} - tap Allow or switch FraudShield on, then come back'**
  String permStep(int step, int total, String name);

  /// No description provided for @permDidYou.
  ///
  /// In en, this message translates to:
  /// **'Did you turn on \"{name}\"?'**
  String permDidYou(String name);

  /// No description provided for @permYesDone.
  ///
  /// In en, this message translates to:
  /// **'Yes, done'**
  String get permYesDone;

  /// No description provided for @permNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get permNotNow;

  /// No description provided for @permGuidedFinished.
  ///
  /// In en, this message translates to:
  /// **'Done. Anything you skipped stays in the list below - tap it any time.'**
  String get permGuidedFinished;

  /// No description provided for @permSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn on FraudShield\'s protection'**
  String get permSheetTitle;

  /// No description provided for @permSheetIntro.
  ///
  /// In en, this message translates to:
  /// **'Everything ticked is switched on step by step. Android lets only you flip some switches - FraudShield opens each page for you.'**
  String get permSheetIntro;

  /// No description provided for @permSheetPopup.
  ///
  /// In en, this message translates to:
  /// **'Quick pop-up: tap Allow'**
  String get permSheetPopup;

  /// No description provided for @permSheetSettings.
  ///
  /// In en, this message translates to:
  /// **'Opens a settings page: switch FraudShield on'**
  String get permSheetSettings;

  /// No description provided for @permSheetAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow ({n})'**
  String permSheetAllow(int n);

  /// No description provided for @trustLinksTitle.
  ///
  /// In en, this message translates to:
  /// **'Suspicious links'**
  String get trustLinksTitle;

  /// No description provided for @trustLinksBody.
  ///
  /// In en, this message translates to:
  /// **'Known fake sites (like a fake bank page) are always blocked. These choices are only about links FraudShield finds suspicious.'**
  String get trustLinksBody;

  /// No description provided for @trustOpenSwitch.
  ///
  /// In en, this message translates to:
  /// **'Let me open suspicious links after a warning'**
  String get trustOpenSwitch;

  /// No description provided for @trustOpenOn.
  ///
  /// In en, this message translates to:
  /// **'On: you still get the alert. Tapping the link shows the warning with \"Open anyway\" - after you confirm, it opens.'**
  String get trustOpenOn;

  /// No description provided for @trustOpenOff.
  ///
  /// In en, this message translates to:
  /// **'Off: suspicious links are blocked and cannot be opened.'**
  String get trustOpenOff;

  /// No description provided for @trustChatsTitle.
  ///
  /// In en, this message translates to:
  /// **'Trusted chats'**
  String get trustChatsTitle;

  /// No description provided for @trustChatsBody.
  ///
  /// In en, this message translates to:
  /// **'Links and files (PDF, documents, APK) from these chats are not flagged: suspicious links open normally and their files stay where they are. Only a known fake site or known malware is still stopped - a friend\'s hacked account is a common trick. WhatsApp: the phone number. Telegram and others: the chat or channel name exactly as shown (Telegram does not share user IDs with other apps). Anyone can copy a name, so prefer numbers.'**
  String get trustChatsBody;

  /// No description provided for @trustChatApp.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get trustChatApp;

  /// No description provided for @trustChatId.
  ///
  /// In en, this message translates to:
  /// **'Phone number or chat name'**
  String get trustChatId;

  /// No description provided for @trustChatAdd.
  ///
  /// In en, this message translates to:
  /// **'Add trusted chat'**
  String get trustChatAdd;

  /// No description provided for @trustChatRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String trustChatRemove(String name);

  /// No description provided for @trustChatEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter a phone number or the chat name'**
  String get trustChatEmpty;

  /// No description provided for @trustChatHacked.
  ///
  /// In en, this message translates to:
  /// **'It came from a chat you trust - that account may have been hacked.'**
  String get trustChatHacked;

  /// No description provided for @trustAppWhatsapp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get trustAppWhatsapp;

  /// No description provided for @trustAppTelegram.
  ///
  /// In en, this message translates to:
  /// **'Telegram'**
  String get trustAppTelegram;

  /// No description provided for @trustAppSignal.
  ///
  /// In en, this message translates to:
  /// **'Signal'**
  String get trustAppSignal;

  /// No description provided for @trustAppInstagram.
  ///
  /// In en, this message translates to:
  /// **'Instagram'**
  String get trustAppInstagram;

  /// No description provided for @trustAppMessenger.
  ///
  /// In en, this message translates to:
  /// **'Messenger'**
  String get trustAppMessenger;

  /// No description provided for @trustAppSms.
  ///
  /// In en, this message translates to:
  /// **'SMS'**
  String get trustAppSms;

  /// No description provided for @trustAppAny.
  ///
  /// In en, this message translates to:
  /// **'Any app'**
  String get trustAppAny;

  /// No description provided for @trustRecentTitle.
  ///
  /// In en, this message translates to:
  /// **'Recently seen chats - tap one to trust it'**
  String get trustRecentTitle;

  /// No description provided for @trustListTitle.
  ///
  /// In en, this message translates to:
  /// **'Trusted ({n}) - tap ✕ to check that chat again'**
  String trustListTitle(int n);

  /// No description provided for @ltGuideTitle.
  ///
  /// In en, this message translates to:
  /// **'How link protection works'**
  String get ltGuideTitle;

  /// No description provided for @ltGuide1.
  ///
  /// In en, this message translates to:
  /// **'FraudShield checks every link that arrives in WhatsApp, Telegram, SMS and other apps.'**
  String get ltGuide1;

  /// No description provided for @ltGuide2.
  ///
  /// In en, this message translates to:
  /// **'Known fake sites (a fake bank or KYC page) are always blocked - in every browser and app.'**
  String get ltGuide2;

  /// No description provided for @ltGuide3.
  ///
  /// In en, this message translates to:
  /// **'Suspicious links are blocked. If you like, they can open after a warning - your choice below.'**
  String get ltGuide3;

  /// No description provided for @ltGuide4.
  ///
  /// In en, this message translates to:
  /// **'Trusted chats: links and files from family and friends you add here are not flagged.'**
  String get ltGuide4;

  /// No description provided for @ltNoAccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Link checks are off'**
  String get ltNoAccessTitle;

  /// No description provided for @ltNoAccessBody.
  ///
  /// In en, this message translates to:
  /// **'FraudShield needs notification access to see the links in your chats.'**
  String get ltNoAccessBody;

  /// No description provided for @ltNoAccessAction.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get ltNoAccessAction;

  /// No description provided for @ltTileTitle.
  ///
  /// In en, this message translates to:
  /// **'Trusted chats & suspicious links'**
  String get ltTileTitle;

  /// No description provided for @ltTileBlocked.
  ///
  /// In en, this message translates to:
  /// **'{n} trusted chats · suspicious links blocked'**
  String ltTileBlocked(int n);

  /// No description provided for @ltTileOpen.
  ///
  /// In en, this message translates to:
  /// **'{n} trusted chats · suspicious links open after a warning'**
  String ltTileOpen(int n);

  /// No description provided for @inboxWhySuspiciousSite.
  ///
  /// In en, this message translates to:
  /// **'FraudShield found warning signs on this link or site (for example a new or risky web address), so it is blocked to be safe. It is not on the list of known fake sites.'**
  String get inboxWhySuspiciousSite;

  /// No description provided for @inboxTodoSuspiciousSite.
  ///
  /// In en, this message translates to:
  /// **'Open it only if you know the sender. You can let such links open after a warning, or trust that chat, in Link protection. Never enter a password, OTP, PIN or card details there.'**
  String get inboxTodoSuspiciousSite;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'hi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
