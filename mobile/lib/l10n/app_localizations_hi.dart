// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => 'FraudShield';

  @override
  String get threatHistory => 'खतरों का इतिहास';

  @override
  String get linkSettings => 'लिंक सेटिंग';

  @override
  String get logOut => 'लॉग आउट';

  @override
  String get allow => 'अनुमति दें';

  @override
  String get grantAccess => 'एक्सेस दें';

  @override
  String get permNotifTitle => 'सूचनाओं की अनुमति दें';

  @override
  String get permNotifBody =>
      'Android 13 और नए में, सूचनाओं की अनुमति के बिना कोई भी चेतावनी नहीं दिखती। इसके बिना FraudShield आपको सावधान नहीं कर सकता।';

  @override
  String get permLinkTitle => 'लिंक और विज्ञापन निगरानी चालू करें';

  @override
  String get permLinkBody =>
      'Notification Access दें ताकि FraudShield WhatsApp, Telegram और SMS में आए लिंक जाँच सके और विज्ञापन स्पैम गिन सके। संदेश का टेक्स्ट कभी अपलोड नहीं होता।';

  @override
  String get permFilesTitle => 'फ़ाइल सुरक्षा चालू करें';

  @override
  String get permFilesBody =>
      'स्टोरेज की अनुमति दें (Android 11 और नए में \"All files access\") ताकि FraudShield डाउनलोड की गई APK/PDF फ़ाइलें जाँच सके। केवल फ़ाइल का हैश और नाम भेजा जाता है।';

  @override
  String get permPhoneTitle => 'फ़ोन की अनुमति';

  @override
  String get permPhoneBody =>
      'आपके ऑपरेटर से कॉल फ़ॉरवर्डिंग जाँचने के लिए ज़रूरी है।';

  @override
  String get permUsageTitle => 'अपने-आप खुलने वाले ऐप पहचानें (वैकल्पिक)';

  @override
  String get permUsageBody =>
      'Usage Access दें ताकि FraudShield उन ऐप्स को पहचान सके जो आपके छुए बिना खुल जाते हैं। हर ऐप की केवल एक गिनती रखी जाती है; उस गिनती के अलावा कुछ भी आपके फ़ोन से बाहर नहीं जाता।';

  @override
  String get offlineTitle => 'FraudShield सर्वर से संपर्क नहीं हो पा रहा';

  @override
  String get offlineBody =>
      'लिंक और फ़ाइल की जाँच सहेज ली जाती है और अपने-आप दोबारा की जाएगी। दोबारा कोशिश के लिए किसी टाइल पर टैप करें।';

  @override
  String threatsSaved(String time) {
    return 'यह $time की सहेजी गई सूची है। इंटरनेट आते ही अपने-आप अपडेट होगी।';
  }

  @override
  String offlineSavedBody(String time) {
    return 'पिछले नतीजे दिख रहे हैं ($time के)। कॉल, SMS और ऐप-एक्सेस सुरक्षा फ़ोन पर चालू रहती है; बाकी सब इंटरनेट आते ही अपने-आप अपडेट होगा।';
  }

  @override
  String get couldntCheck => 'अभी जाँच नहीं हो सकी - दोबारा के लिए टैप करें';

  @override
  String get checking => 'जाँच हो रही है...';

  @override
  String get callForwarding => 'कॉल फ़ॉरवर्डिंग';

  @override
  String get cloneRemote => 'क्लोन / रिमोट एक्सेस';

  @override
  String get riskyApps => 'जोखिम भरे / विज्ञापन-स्पैम ऐप';

  @override
  String get linkProtection => 'लिंक सुरक्षा';

  @override
  String get fileProtection => 'फ़ाइल सुरक्षा';

  @override
  String get statusOn => 'चालू';

  @override
  String get statusOff => 'बंद';

  @override
  String get statusActive => 'चालू है - आपकी कॉल आगे भेजी जा रही हैं!';

  @override
  String get statusOk => 'ठीक है';

  @override
  String statusRisk(String score) {
    return 'जोखिम $score';
  }

  @override
  String get fwdUnavailable =>
      'उपलब्ध नहीं - ऐप से आपके ऑपरेटर से जाँच नहीं हो सकती';

  @override
  String get vpnBankTitle => 'बैंक ऐप कह रहा है \"VPN बंद करें\"?';

  @override
  String get vpnBankBypass => 'बैंक और UPI ऐप को वेब सुरक्षा से बाहर रखें';

  @override
  String get vpnBankBypassSub =>
      'ज़्यादातर बैंक ऐप फिर सामान्य रूप से खुलते हैं। कॉल, SMS और ऐप की जाँच चालू रहती है।';

  @override
  String get vpnPauseBody =>
      'फिर भी नहीं खुल रहा? वेब सुरक्षा 10 मिनट के लिए रोकें - यह अपने आप फिर चालू हो जाएगी।';

  @override
  String get vpnPause10 => '10 मिनट रोकें';

  @override
  String vpnPausedUntil(String time) {
    return 'वेब सुरक्षा रुकी है। $time पर अपने आप चालू होगी।';
  }

  @override
  String get vpnResumeNow => 'अभी चालू करें';

  @override
  String get vpnPauseLockdown =>
      'रोक नहीं सकते: फ़ोन की \"VPN के बिना कनेक्शन ब्लॉक करें\" सेटिंग इंटरनेट बंद कर देगी।';

  @override
  String get fwdWatching =>
      'अपने आप निगरानी - चालू होते ही आपको चेतावनी मिलेगी';

  @override
  String get fwdFoundOnPhone =>
      'इसी फ़ोन पर मिला: फ़ॉरवर्डिंग कोड डायल हुआ या फ़ोन बता रहा है कि फ़ॉरवर्डिंग चालू है।';

  @override
  String get fwdUnknown => 'अज्ञात - ऑपरेटर का जवाब समझ नहीं आया';

  @override
  String fwdCarrierSaid(String text) {
    return 'अज्ञात - ऑपरेटर का जवाब समझ नहीं आया\nऑपरेटर ने कहा: \"$text\"';
  }

  @override
  String get checkManually => 'खुद जाँचें';

  @override
  String get fwdCheckInSettings => 'फ़ोन सेटिंग में देखें';

  @override
  String get carrierReplies => 'ऑपरेटर के जवाब';

  @override
  String carrierRepliesBody(String json) {
    return 'फ़ोन नंबर छिपा दिए गए हैं। कुछ भी भेजा नहीं गया।\nइसे कॉपी करें और अपने ऑपरेटर का नाम और फ़ॉरवर्डिंग चालू थी या नहीं, यह जोड़ें।\n\n$json';
  }

  @override
  String get copy => 'कॉपी करें';

  @override
  String get close => 'बंद करें';

  @override
  String get notNow => 'अभी नहीं';

  @override
  String ignoredAppsTitle(int n) {
    return '$n अनदेखे ऐप';
  }

  @override
  String get ignoredAppsBody =>
      'आपने इनके बारे में चेतावनी बंद की है। गलती से किया हो तो \"फिर से चेतावनी दें\" दबाएँ।';

  @override
  String get unignore => 'फिर से चेतावनी दें';

  @override
  String get accountSecurity => 'खाते की सुरक्षा';

  @override
  String get secureWhatsApp => 'WhatsApp सुरक्षित करें';

  @override
  String get secureWhatsAppSub => 'बाकी सभी डिवाइस से लॉग आउट करें';

  @override
  String get secureTelegram => 'Telegram सुरक्षित करें';

  @override
  String get secureTelegramSub => 'बाकी सभी सेशन बंद करें';

  @override
  String get smsForwarding => 'SMS फ़ॉरवर्डिंग';

  @override
  String get smsForwardingSub => 'ऐप इसे पढ़ नहीं सकते - जाँचने का तरीका देखें';

  @override
  String get smsReaders => 'मेरे SMS पढ़ सकने वाले ऐप';

  @override
  String get smsReadersSub => 'OTP चुराने वाले ऐप खोजें';

  @override
  String get secureAccount => 'खाता सुरक्षित करें';

  @override
  String get iUnderstand => 'मैं समझ गया/गई';

  @override
  String get ignore => 'अनदेखा करें';

  @override
  String get email => 'ईमेल';

  @override
  String get passwordHint => 'पासवर्ड (कम से कम 8)';

  @override
  String get login => 'लॉग इन';

  @override
  String get createAccount => 'खाता बनाएँ';

  @override
  String get haveAccount => 'पहले से खाता है? लॉग इन करें';

  @override
  String get newHere => 'नए हैं? रजिस्टर करें';

  @override
  String get signingIn => 'लॉग इन हो रहा है';

  @override
  String get wrongPassword => 'ईमेल या पासवर्ड गलत है';

  @override
  String get emailTaken => 'यह ईमेल पहले से रजिस्टर है';

  @override
  String get errOffline =>
      'इंटरनेट कनेक्शन नहीं है। FraudShield निगरानी करता रहेगा; सर्वर वाली जाँच अपने-आप दोबारा होगी।';

  @override
  String get errTooMany =>
      'बहुत ज़्यादा कोशिशें। कृपया एक मिनट रुककर दोबारा कोशिश करें।';

  @override
  String get errSession =>
      'आपका सेशन समाप्त हो गया है। कृपया दोबारा लॉग इन करें।';

  @override
  String get errServer =>
      'FraudShield सर्वर में समस्या है। कृपया कुछ मिनट बाद कोशिश करें।';

  @override
  String get errGeneric => 'कुछ गड़बड़ हो गई। कृपया दोबारा कोशिश करें।';

  @override
  String get tryAgain => 'दोबारा कोशिश करें';

  @override
  String get noThreats => 'कोई खतरा नहीं मिला। आप सुरक्षित हैं।';

  @override
  String get resolve => 'हल हो गया';

  @override
  String get language => 'भाषा';

  @override
  String get languageSystem => 'फ़ोन की भाषा';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageHindi => 'हिन्दी (Hindi)';

  @override
  String wizTitle(String app) {
    return '$app सुरक्षित करें';
  }

  @override
  String get wizWarning =>
      'कोई भी ऐप आपके लिए दूसरे डिवाइस से लॉग आउट नहीं कर सकता - यह केवल आप ही उस ऐप के अंदर कर सकते हैं। अभी ये कदम उठाएँ।';

  @override
  String wizOpenNow(String app) {
    return '$app अभी खोलें';
  }

  @override
  String get wizNotInstalled => 'ऐप इंस्टॉल नहीं है';

  @override
  String get waStep1 =>
      'WhatsApp खोलें > 3 बिंदुओं पर टैप करें > Linked devices (लिंक किए गए डिवाइस)।';

  @override
  String get waStep2 =>
      'हर उस डिवाइस पर टैप करें जिसे आप नहीं पहचानते > Log out। (या: सभी डिवाइस से लॉग आउट करें।)';

  @override
  String get waStep3 =>
      'Settings > Account > Two-step verification > चालू करें और PIN + रिकवरी ईमेल सेट करें।';

  @override
  String get waStep4 =>
      'Settings > Account > Passkeys / Email address: ईमेल जोड़ें ताकि केवल आप ही खाता वापस पा सकें।';

  @override
  String get waStep5 =>
      'SMS से आया 6 अंकों का कोड कभी किसी को न बताएँ। WhatsApp सपोर्ट यह कभी नहीं माँगता।';

  @override
  String get waStep6 =>
      'अगर आप खाते से बाहर हो गए हैं: अनइंस्टॉल करें > फिर से इंस्टॉल करें > अपना नंबर दोबारा रजिस्टर करें। इससे हमलावर लॉग आउट हो जाता है।';

  @override
  String get tgStep1 => 'Telegram खोलें > Settings > Devices (डिवाइस)।';

  @override
  String get tgStep2 =>
      '\"Terminate all other sessions\" (बाकी सभी सेशन बंद करें) पर टैप करें।';

  @override
  String get tgStep3 =>
      'Settings > Privacy and Security > Two-Step Verification > पासवर्ड + रिकवरी ईमेल सेट करें।';

  @override
  String get tgStep4 =>
      'Settings > Privacy and Security > Active Websites: अनजान वेबसाइटों को डिस्कनेक्ट करें।';

  @override
  String get tgStep5 =>
      'Settings > Privacy and Security > Passcode Lock: चालू करें।';

  @override
  String get tgStep6 => 'Telegram के लॉग इन कोड कभी किसी को न बताएँ।';

  @override
  String get smsFwdTitle => 'SMS फ़ॉरवर्डिंग जाँचें';

  @override
  String get smsFwdIntro =>
      'कोई भी ऐप यह नहीं देख सकता कि आपका ऑपरेटर आपके SMS आगे भेज रहा है या नहीं। ये तीन जाँचें करें।';

  @override
  String get smsFwd1Title => 'आपके SMS पढ़ सकने वाले ऐप हटाएँ';

  @override
  String get smsFwd1Body =>
      'धोखेबाज़ \"SMS forwarder\" ऐप आपके OTP दूसरे फ़ोन पर कॉपी कर देते हैं।';

  @override
  String get smsFwd1Button => 'मेरे SMS पढ़ने वाले ऐप दिखाएँ';

  @override
  String get smsFwd2Title => 'अपने ऑपरेटर से पूछें';

  @override
  String get smsFwd2Body =>
      'अपने ही नंबर से कस्टमर केयर को कॉल करें और पूछें: \"क्या मेरे नंबर पर SMS फ़ॉरवर्डिंग या SMS रीडायरेक्ट चालू है?\" उनसे इसे बंद करने को कहें और यह भी पूछें कि क्या आपकी SIM की डुप्लिकेट बनी या बदली गई।';

  @override
  String get smsFwd3Title => 'SIM स्वैप से सावधान रहें';

  @override
  String get smsFwd3Body =>
      'अगर आपका फ़ोन अचानक बिना वजह \"No service\" दिखाए, तो तुरंत दूसरे फ़ोन से ऑपरेटर को कॉल करें। बदली गई SIM पर आपके सारे SMS और कॉल पहुँचते हैं।';

  @override
  String get smsAuditTitle => 'आपके SMS पढ़ सकने वाले ऐप';

  @override
  String get smsAuditError => 'इंस्टॉल किए गए ऐप पढ़े नहीं जा सके';

  @override
  String get smsAuditIntro =>
      'अगर आप नीचे किसी ऐप को नहीं पहचानते, तो उसे अनइंस्टॉल करें। SMS पढ़ सकने वाला अनजान ऐप आपके OTP आगे भेज सकता है।';

  @override
  String smsAuditUser(String count) {
    return 'आपके द्वारा इंस्टॉल किए गए ($count)';
  }

  @override
  String get smsAuditNoneUser =>
      'आपके द्वारा इंस्टॉल किया कोई भी ऐप आपके SMS नहीं पढ़ सकता';

  @override
  String smsAuditSystem(String count) {
    return 'सिस्टम ऐप - आमतौर पर सुरक्षित ($count)';
  }

  @override
  String get readsSms => 'SMS पढ़ता है';

  @override
  String get readsNotifications => 'सूचनाएँ पढ़ता है';

  @override
  String get uninstall => 'अनइंस्टॉल करें';

  @override
  String get riskyTitle => 'जोखिम भरे ऐप';

  @override
  String get riskyFailedTitle => 'आपके ऐप जाँचे नहीं जा सके';

  @override
  String get riskyFailedBody =>
      'इंटरनेट कनेक्शन जाँचें और दोबारा कोशिश के लिए नीचे खींचें।';

  @override
  String get riskyCheckingTitle => 'आपके ऐप जाँचे जा रहे हैं...';

  @override
  String get riskyCheckingBody => 'इसमें कुछ सेकंड लगते हैं।';

  @override
  String get riskyNoneTitle => 'कोई जोखिम भरा ऐप नहीं मिला';

  @override
  String get riskyNoneBody => 'दोबारा जाँचने के लिए नीचे खींचें।';

  @override
  String get riskyShareTitle =>
      'जोखिम भरे ऐप की पहचान बेहतर बनाने में मदद करें';

  @override
  String get riskyShareBody =>
      'जब आप किसी चिह्नित ऐप को अनइंस्टॉल या अनदेखा करें, तो उसके जोखिम संकेत (सूचनाओं की गिनती, उसकी अनुमतियाँ) और आपका फ़ैसला भेजें। कोई संदेश, कोई संपर्क, आपके दूसरे ऐप की कोई सूची नहीं।';

  @override
  String get newBadge => 'नया';

  @override
  String get trustedSites => 'भरोसेमंद वेबसाइटें';

  @override
  String get trustedSitesBody =>
      'इन साइटों (और इनके सब-डोमेन) के लिंक कभी जाँचे या चिह्नित नहीं किए जाते।';

  @override
  String get domain => 'डोमेन';

  @override
  String get domainInvalid => 'example.com जैसा डोमेन लिखें';

  @override
  String get trustDomain => 'इस डोमेन पर भरोसा करें';

  @override
  String removeDomain(String domain) {
    return '$domain हटाएँ';
  }

  @override
  String get appsToWatch => 'निगरानी वाले ऐप';

  @override
  String get appsToWatchBody =>
      'किसी ऐप को बंद करने पर उसकी सूचनाओं में आए लिंक और मैसेज के शब्द अनदेखे कर दिए जाते हैं।';

  @override
  String get noAppsFound => 'कोई ऐप नहीं मिला।';

  @override
  String get alertNoDanger => 'कोई ज्ञात खतरा नहीं मिला';

  @override
  String alertNoDangerBody(String url) {
    return '$url\n\nफिर भी, अनचाहे लिंक से सावधान रहें।';
  }

  @override
  String get notifDangerous => 'खतरनाक लिंक!';

  @override
  String get alertSuspiciousLink => 'संदिग्ध लिंक';

  @override
  String get alertDangerous => 'खतरनाक लिंक - इसे न खोलें';

  @override
  String get alertCheckFailed => 'लिंक की जाँच नहीं हो सकी';

  @override
  String alertCheckFailedBody(String url) {
    return '$url\n\nFraudShield से संपर्क नहीं हुआ। थोड़ी देर में दोबारा कोशिश करें।';
  }

  @override
  String get alertNoLink => 'कोई लिंक नहीं मिला';

  @override
  String get alertNoLinkBody =>
      'आपके शेयर किए गए टेक्स्ट में कोई वेब लिंक नहीं है।';

  @override
  String get notifSuspiciousFile => 'संदिग्ध फ़ाइल मिली';

  @override
  String get alertMaliciousFile => 'खतरनाक फ़ाइल';

  @override
  String get alertSuspiciousFile => 'संदिग्ध फ़ाइल';

  @override
  String get actionDeleteFile => 'फ़ाइल हटाएँ';

  @override
  String alertDeleteQ(String name) {
    return '\"$name\" हटाएँ?';
  }

  @override
  String get alertDeleteQBody =>
      'इससे फ़ाइल आपके फ़ोन से हट जाएगी। इसे वापस नहीं लाया जा सकता।';

  @override
  String get actionYesDelete => 'हाँ, हटा दें';

  @override
  String get alertDeleted => 'फ़ाइल हटा दी गई';

  @override
  String alertDeletedBody(String name) {
    return '\"$name\" हटा दी गई।';
  }

  @override
  String get alertDeleteFailed => 'फ़ाइल हटाई नहीं जा सकी';

  @override
  String get alertDeleteFailedBody =>
      'FraudShield केवल Downloads, WhatsApp और Telegram फ़ोल्डर की फ़ाइलें ही हटाता है।';

  @override
  String alertLoginCode(String app) {
    return '$app का लॉग इन कोड आया';
  }

  @override
  String alertLoginCodeBody(String app) {
    return 'अभी $app का लॉग इन कोड आया है। अगर आपने अभी लॉग इन नहीं किया, तो कोई आपका खाता हथियाने की कोशिश कर रहा है। यह कोड कभी किसी को न बताएँ।';
  }

  @override
  String get actionNotMe => 'मैंने यह नहीं माँगा';

  @override
  String notifNewDevice(String app) {
    return '$app: नए डिवाइस पर गतिविधि';
  }

  @override
  String get notifNewDeviceBody =>
      'अपना खाता सुरक्षित करने के लिए FraudShield खोलें';

  @override
  String alertNewDevice(String app) {
    return '$app किसी दूसरे डिवाइस से इस्तेमाल हो रहा हो सकता है';
  }

  @override
  String get alertNewDeviceBody =>
      'नए या लिंक किए गए डिवाइस की सूचना आई है। अभी बाकी सभी डिवाइस से लॉग आउट करें।';

  @override
  String get alertClone => 'संभावित क्लोन / रिमोट एक्सेस';

  @override
  String get notifFwdOn => 'कॉल फ़ॉरवर्डिंग चालू है';

  @override
  String notifFwdOnBody(String condition) {
    return 'फ़ॉरवर्डिंग ($condition) चालू है। धोखेबाज़ इससे OTP वाली कॉल चुराते हैं।';
  }

  @override
  String alertFwdOnBody(String condition, String carrier) {
    return 'फ़ॉरवर्डिंग ($condition) चालू है।\n\nऑपरेटर का जवाब:\n$carrier\n\nधोखेबाज़ इससे OTP वाली कॉल चुराते हैं।';
  }

  @override
  String get actionFwdOff => 'फ़ॉरवर्डिंग बंद करें';

  @override
  String get fwdIconNote =>
      '(Android भी कॉल फ़ॉरवर्डिंग का निशान दिखा रहा है।)';

  @override
  String get fwdAll => 'सभी कॉल';

  @override
  String get fwdBusy => 'व्यस्त होने पर';

  @override
  String get fwdNoAnswer => 'जवाब न देने पर';

  @override
  String get fwdUnreachable => 'पहुँच से बाहर होने पर';

  @override
  String alertRiskyApp(String label) {
    return 'जोखिम भरा ऐप: $label';
  }

  @override
  String alertNewRiskyApp(String label) {
    return 'नया जोखिम भरा ऐप: $label';
  }

  @override
  String get actionIgnoreApp => 'इस ऐप को अनदेखा करें';

  @override
  String appsRisky(String count) {
    return '$count जोखिम भरे';
  }

  @override
  String get consentTitle => 'शुरू करने से पहले';

  @override
  String get consentIntro =>
      'FraudShield आपके फ़ोन को धोखाधड़ी से बचाता है। आपके डेटा के साथ यह क्या करता है, यह रहा पूरा ब्यौरा।';

  @override
  String get consentChecks => 'हमारे सर्वर से क्या जाँचा जाता है';

  @override
  String get consentChecksBody =>
      'आपकी सूचनाओं में आए वेब लिंक, नई डाउनलोड हुई फ़ाइलों का फ़िंगरप्रिंट (सामग्री नहीं), जोखिम भरे दिखने वाले ऐप, और क्लोनिंग व SIM स्वैप पहचानने के लिए आपके फ़ोन और SIM की गुप्त (स्क्रैम्बल) ID।';

  @override
  String get consentNever => 'क्या कभी आपके फ़ोन से बाहर नहीं जाता';

  @override
  String get consentNeverBody =>
      'आपके संदेशों और सूचनाओं का टेक्स्ट, आपके संपर्क, फ़ोटो, फ़ाइलों की सामग्री, कॉल लॉग, लोकेशन और आपके सभी ऐप की सूची।';

  @override
  String get consentShared => 'और कौन डेटा देखता है';

  @override
  String get consentSharedBody =>
      'लिंक Google Safe Browsing से और फ़ाइल फ़िंगरप्रिंट VirusTotal से जाँचे जाते हैं। कोई विज्ञापन नहीं, कोई एनालिटिक्स नहीं, डेटा की कोई बिक्री नहीं।';

  @override
  String get consentDelete => 'नियंत्रण आपके हाथ में';

  @override
  String get consentDeleteBody =>
      'हर अनुमति अलग से माँगी जाती है और बंद की जा सकती है। Settings > खाता हटाएँ से आपका सारा डेटा एक साथ हट जाता है।';

  @override
  String get privacyPolicy => 'गोपनीयता नीति';

  @override
  String get readPrivacyPolicy => 'पूरी गोपनीयता नीति पढ़ें';

  @override
  String get agreeContinue => 'सहमत हूँ, आगे बढ़ें';

  @override
  String get deleteAccount => 'मेरा खाता हटाएँ';

  @override
  String get deleteAccountBody =>
      'आपका खाता और उससे जुड़ा सारा डेटा (खतरों का इतिहास, डिवाइस, ऐप की जाँच) हमारे सर्वर से हट जाएगा। इसे वापस नहीं लाया जा सकता।';

  @override
  String get deleteAccountConfirm => 'सब कुछ हटाएँ';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get accountSection => 'खाता और गोपनीयता';

  @override
  String get contactSection => 'आपातकालीन संपर्क (वैकल्पिक)';

  @override
  String get contactBody =>
      'कोई भरोसेमंद व्यक्ति। गंभीर चेतावनी पर आप एक टैप में उन्हें बता सकते हैं (आपका SMS ऐप संदेश तैयार करके खुलता है)। केवल इसी फ़ोन पर सहेजा जाता है।';

  @override
  String get contactName => 'नाम';

  @override
  String get contactPhone => 'मोबाइल नंबर';

  @override
  String get contactSave => 'संपर्क सहेजें';

  @override
  String get contactRemove => 'संपर्क हटाएँ';

  @override
  String get contactInvalid => 'नाम और 10 अंकों का मोबाइल नंबर लिखें';

  @override
  String contactSaved(String name) {
    return 'आपातकालीन संपर्क: $name';
  }

  @override
  String tellContact(String name) {
    return '$name को बताएँ';
  }

  @override
  String contactMessage(String title) {
    return 'मेरे फ़ोन पर FraudShield चेतावनी: $title। अगर अभी कोई (मेरे नाम से भी) आपसे OTP, पैसे या कोई कोड माँगे, तो पहले मुझे मेरे नंबर पर कॉल करें।';
  }

  @override
  String get permFsiTitle => 'फ़ुल-स्क्रीन सुरक्षा चेतावनी की अनुमति दें';

  @override
  String get permFsiBody =>
      'Android 14 और नए में केवल अलार्म और कॉलिंग ऐप पूरी स्क्रीन पर आ सकते हैं। इसकी अनुमति दें ताकि गंभीर चेतावनी (कॉल फ़ॉरवर्डिंग चालू, खाता हथियाना) लॉक स्क्रीन पर भी दिखे। इसके बिना भी आपको सूचना मिलती रहेगी।';

  @override
  String get blockedSiteTitle =>
      'FraudShield ने रोका - इस साइट के लिए इंटरनेट बंद';

  @override
  String get blockedSiteReason =>
      'FraudShield ने इस साइट को नकली, ख़तरनाक या संदिग्ध पाया और रोक दिया: आपके फ़ोन पर किसी भी ब्राउज़र या ऐप में इसे इंटरनेट नहीं मिलेगा। ब्राउज़र सिर्फ़ \"can\'t reach this page\" या \"Address not found\" दिखा सकता है - यह FraudShield की रोक है, खराब लिंक नहीं। कोई पासवर्ड, OTP या कार्ड जानकारी न डालें। पक्का सुरक्षित है? सेटिंग > भरोसेमंद साइट में जोड़ें।';

  @override
  String blockedSiteFrom(String app) {
    return 'यहाँ से खोला गया: $app';
  }

  @override
  String fakeSiteTitle(String brand) {
    return 'यह $brand जैसा दिखता है, पर $brand नहीं है';
  }

  @override
  String get fakeSiteThisLink => 'यह लिंक';

  @override
  String fakeSiteReal(String brand) {
    return 'असली $brand';
  }

  @override
  String get fakeSiteWhy => 'हमें ऐसा क्यों लगता है';

  @override
  String get fakeSiteAdvice =>
      'इस साइट पर अपना पासवर्ड, OTP, PIN या कार्ड की जानकारी न डालें। अगर डाल दी है, तो अभी अपने बैंक और साइबर क्राइम हेल्पलाइन 1930 पर कॉल करें।';

  @override
  String fakeSiteGoReal(String brand) {
    return 'असली $brand साइट पर जाएँ';
  }

  @override
  String get fakeSiteReport => 'रिपोर्ट करें';

  @override
  String get fakeSiteReportCyber => 'साइबर क्राइम को रिपोर्ट करें (1930)';

  @override
  String get fakeSiteWrong => 'यह चेतावनी गलत है';

  @override
  String get fakeSiteThanks => 'धन्यवाद - हम इसकी जाँच करेंगे।';

  @override
  String fakeSiteDiffLabel(String seen, String real) {
    return 'यह लिंक $seen असली पते $real से अलग है';
  }

  @override
  String notifFakeSite(String brand) {
    return 'नकली $brand साइट!';
  }

  @override
  String get whyRisky => 'यह खतरनाक क्यों है?';

  @override
  String get vpnTitle => 'नकली वेबसाइट से सुरक्षा';

  @override
  String get vpnTileOn => 'चालू - हर ऐप जो साइट खोलता है उसकी जाँच';

  @override
  String get vpnTilePrivateDns =>
      'काम नहीं कर रहा - फ़ोन सेटिंग में \"Private DNS\" चालू है। ठीक करने के लिए दबाएँ';

  @override
  String get vpnTileOff => 'बंद - हर ऐप में नकली साइट रोकने के लिए टैप करें';

  @override
  String get vpnConsentTitle => 'हर ऐप में नकली वेबसाइट रोकें';

  @override
  String get vpnConsentIntro =>
      'FraudShield आपके फ़ोन पर ही एक छोटा VPN चालू करता है। जब कोई भी ऐप या ब्राउज़र किसी वेबसाइट का नाम खोजता है, FraudShield पहले उस नाम की जाँच करता है और जानी-मानी नकली साइटों को रोक देता है।';

  @override
  String get vpnSeesTitle => 'FraudShield क्या देखता है';

  @override
  String get vpnSees =>
      'केवल वेबसाइट के नाम (जैसे flipkart.com) और कौन-सा ऐप उन्हें खोल रहा है। आपका इंटरनेट डेटा FraudShield से होकर नहीं जाता।';

  @override
  String get vpnNotSeesTitle => 'यह कभी क्या नहीं देखता';

  @override
  String get vpnNotSees =>
      'पेज, संदेश, पासवर्ड, भुगतान या पूरे लिंक। हमारे सर्वर पर कुछ भी रिकॉर्ड नहीं होता।';

  @override
  String get vpnSentTitle => 'आपके फ़ोन से क्या बाहर जाता है';

  @override
  String get vpnSent =>
      'केवल किसी अनजान वेबसाइट का नाम, यह जाँचने के लिए कि वह नकली है या नहीं - आपसे कभी जोड़ा नहीं जाता। केवल-फ़ोन मोड में कुछ नहीं भेजा जाता।';

  @override
  String get vpnConsentNote =>
      'Android आपसे VPN कनेक्शन की अनुमति माँगेगा। सुरक्षा चालू रहने पर ऊपर एक चाबी का निशान दिखता है।';

  @override
  String get vpnTurnOn => 'सुरक्षा चालू करें';

  @override
  String get vpnTurnOff => 'बंद करें';

  @override
  String get vpnTurnOffProtection => 'FraudShield सुरक्षा बंद करें';

  @override
  String get vpnNotNow => 'अभी नहीं';

  @override
  String get vpnStateOn => 'सुरक्षा चालू है';

  @override
  String get vpnStateOff => 'सुरक्षा बंद है';

  @override
  String get vpnStateOtherVpn => 'कोई दूसरा VPN जुड़ा है';

  @override
  String get vpnStateOtherVpnBody =>
      'Android एक समय में केवल एक VPN चलाने देता है। Android सेटिंग में दूसरा VPN बंद करें, फिर FraudShield दोबारा चालू करें।';

  @override
  String get vpnStatePrivateDns => 'प्राइवेट DNS चालू है';

  @override
  String vpnStatePrivateDnsBody(String name) {
    return 'आपका फ़ोन वेबसाइट के नाम सीधे $name को भेजता है, इसलिए FraudShield उनकी जाँच नहीं कर सकता। प्राइवेट DNS को \"Automatic\" या \"Off\" करें।';
  }

  @override
  String get vpnStateRevoked => 'सुरक्षा बंद कर दी गई';

  @override
  String get vpnStateRevokedBody =>
      'इसे Android सेटिंग में बंद किया गया या किसी दूसरे VPN ने इसकी जगह ले ली। सुरक्षित रहने के लिए इसे फिर चालू करें।';

  @override
  String get vpnStateNoConsent => 'सुरक्षा चालू करने के लिए VPN अनुमति दें।';

  @override
  String get vpnOpenVpnSettings => 'VPN सेटिंग खोलें';

  @override
  String get vpnAlwaysOnTitle => 'Always-on VPN चालू है';

  @override
  String get vpnAlwaysOnBody =>
      'आपका फ़ोन FraudShield की सुरक्षा हमेशा चालू रखने के लिए सेट है, इसलिए Android इसे तुरंत फिर से चालू कर देता है। यही सबसे सुरक्षित सेटिंग है।\n\nफिर भी बंद करना हो तो: VPN सेटिंग खोलें, FraudShield के पास गियर दबाएँ और \"Always-on VPN\" बंद करें। फिर यहाँ सुरक्षा बंद कर सकते हैं।';

  @override
  String get vpnAlwaysOnKeep => 'चालू रखें';

  @override
  String get vpnOpenDnsSettings => 'नेटवर्क सेटिंग खोलें';

  @override
  String vpnStats(int n) {
    return '$n साइट नाम जाँचे गए';
  }

  @override
  String vpnBlockedCount(int n) {
    return '$n नकली साइटें रोकी गईं';
  }

  @override
  String vpnListSize(int n) {
    return 'आपके फ़ोन पर $n जानी-मानी नकली साइटें';
  }

  @override
  String get vpnRecent => 'हाल में रोकी गई';

  @override
  String get vpnNoneBlocked => 'अभी तक कुछ नहीं रोका गया।';

  @override
  String get vpnLocalOnly => 'केवल-फ़ोन मोड';

  @override
  String get vpnLocalOnlyBody =>
      'केवल फ़ोन की सूची इस्तेमाल करें; सर्वर से किसी वेबसाइट के बारे में न पूछें।';

  @override
  String get vpnBlockDoh => 'छिपी DNS सेवाएँ रोकें';

  @override
  String get vpnBlockDohBody =>
      'कुछ ब्राउज़र अपनी अलग एन्क्रिप्टेड DNS से साइट खोजते हैं और जाँच से बच जाते हैं। इसे रोकने से वे जाँची गई DNS इस्तेमाल करते हैं।';

  @override
  String get vpnUpstream => 'DNS प्रदाता';

  @override
  String get vpnUpstreamSystem => 'आपके नेटवर्क का (डिफ़ॉल्ट)';

  @override
  String get vpnTopApps => 'कौन-सा ऐप किन साइटों से जुड़ता है';

  @override
  String get vpnTopAppsBody =>
      'पिछले 30 दिन। डेटा उपयोग Android के अपने काउंटर से है (उपयोग एक्सेस चाहिए)।';

  @override
  String vpnSitesCount(int n) {
    return '$n साइटें';
  }

  @override
  String get vpnNoTraffic =>
      'अभी कोई डेटा नहीं - सुरक्षा चालू करें और कुछ देर फ़ोन इस्तेमाल करें।';

  @override
  String get vpnKeepOnTitle => 'रीस्टार्ट के बाद भी सुरक्षा चालू रखें';

  @override
  String get vpnKeepOnBody =>
      'आपका फ़ोन ऐप्स को अपने-आप शुरू होने से रोकता है। रीस्टार्ट या अपडेट के बाद सुरक्षा वापस आए, इसके लिए: 1) VPN सेटिंग में FraudShield पर टैप करके \"Always-on VPN\" चालू करें; 2) FraudShield के लिए Autostart की अनुमति दें।';

  @override
  String get vpnAlwaysOn => 'Always-on VPN';

  @override
  String get vpnAutostart => 'Autostart की अनुमति दें';

  @override
  String get appDetailAccess => 'यह क्या एक्सेस कर सकता है';

  @override
  String get appDetailNothing => 'कोई संवेदनशील एक्सेस नहीं दिया गया।';

  @override
  String get appDetailTrackers => 'अंदर ट्रैकिंग कोड';

  @override
  String get appDetailNoTrackers => 'कोई जाना-पहचाना ट्रैकिंग कोड नहीं मिला।';

  @override
  String get appDetailTalksTo => 'यह किनसे जुड़ा (पिछले 7 दिन)';

  @override
  String get appDetailTalksToBody =>
      'इस फ़ोन की नकली-वेबसाइट सुरक्षा से। साइट के नाम आपके फ़ोन से बाहर नहीं जाते।';

  @override
  String get appDetailNoNetwork =>
      'कोई डेटा नहीं - इसे देखने के लिए नकली-वेबसाइट सुरक्षा चालू करें।';

  @override
  String get appDetailNoNetworkYet =>
      'पिछले 7 दिनों में कुछ नहीं दिखा - सुरक्षा चालू होने के बाद इस ऐप ने किसी साइट से कनेक्ट नहीं किया।';

  @override
  String appDetailAdServers(int n) {
    return '$n विज्ञापन / ट्रैकिंग सर्वर';
  }

  @override
  String get appDetailMalware => 'जाने-माने मैलवेयर सर्वर से जुड़ता है!';

  @override
  String get appBlockInternet => 'इंटरनेट बंद करें';

  @override
  String get appUnblockInternet => 'इंटरनेट फिर चालू करें';

  @override
  String get appBlockedNote =>
      'इस ऐप का इंटरनेट बंद है (जब तक नकली-वेबसाइट सुरक्षा चालू है)। तय सर्वर पते वाले ऐप फिर भी जुड़ सकते हैं।';

  @override
  String get appRevoke => 'अनुमतियाँ हटाएँ';

  @override
  String appFakeTitle(String name) {
    return 'यह असली $name ऐप नहीं है';
  }

  @override
  String get appIgnored =>
      'आपने इस ऐप को अनदेखा चुना। FraudShield याद नहीं दिलाएगा।';

  @override
  String get msgTitle => 'संदेश जाँचें';

  @override
  String get msgIntro =>
      'कोई SMS या WhatsApp संदेश यहाँ चिपकाएँ। FraudShield आपके फ़ोन पर ही जाँच करता है - संदेश फ़ोन से बाहर नहीं जाता।';

  @override
  String get msgHint => 'संदेश यहाँ चिपकाएँ';

  @override
  String get msgCheck => 'जाँचें';

  @override
  String get msgSafe => 'धोखाधड़ी के संकेत नहीं मिले';

  @override
  String msgScam(String name) {
    return 'यह $name लगता है - जवाब, क्लिक या भुगतान न करें';
  }

  @override
  String msgSuspicious(String name) {
    return 'सावधान: यह $name हो सकता है';
  }

  @override
  String get msgCatKyc => 'नकली बैंक KYC / खाता-बंद धोखा';

  @override
  String get msgCatPrize => 'नकली इनाम / लॉटरी धोखा';

  @override
  String get msgCatParcel => 'नकली पार्सल / कूरियर धोखा';

  @override
  String get msgCatPower => 'नकली बिजली-कटौती धोखा';

  @override
  String get msgCatJob => 'नकली नौकरी / टास्क धोखा';

  @override
  String get msgCatLoan => 'नकली लोन धोखा';

  @override
  String get msgCatArrest => '\"डिजिटल अरेस्ट\" धोखा';

  @override
  String get msgCatOtp => 'OTP चोरी धोखा';

  @override
  String get msgCatUpi => 'UPI रिफंड / कलेक्ट धोखा';

  @override
  String get msgCatInvest => 'नकली निवेश धोखा';

  @override
  String get msgCatGeneric => 'धोखा';

  @override
  String msgLinkFake(String name) {
    return 'नकली $name वेबसाइट - न खोलें';
  }

  @override
  String get msgLinkBad => 'खतरनाक लिंक - न खोलें';

  @override
  String get msgLinkOk => 'इस लिंक में खतरा नहीं मिला';

  @override
  String get msgLinkUnknown => 'इस लिंक की जाँच नहीं हो सकी';

  @override
  String get msgAdvice =>
      'OTP, PIN या पासवर्ड कभी साझा न करें। अगर भुगतान या जानकारी दे चुके हैं, तो अभी बैंक और साइबर क्राइम हेल्पलाइन 1930 पर कॉल करें।';

  @override
  String get msgCloudButton => 'क्लाउड AI से जाँचें';

  @override
  String get msgCloudTitle => 'गहरी जाँच के लिए संदेश भेजें?';

  @override
  String get msgCloudFirst =>
      'गहरी जाँच के लिए संदेश सुरक्षित रूप से (HTTPS) FraudShield सर्वर को भेजा जाता है। इसका उपयोग केवल इसी जाँच के लिए होता है: यह न सेव होता है, न लॉग होता है, न आपसे जोड़ा जाता है। इसके लिंक भी जाँचे जाते हैं। हर बार आप तय करते हैं - इस टैप के बिना कभी कुछ नहीं भेजा जाता।';

  @override
  String get msgCloudAgain =>
      'यह संदेश गहरी जाँच के लिए FraudShield सर्वर को भेजा जाएगा (न सेव होगा, न लॉग होगा)।';

  @override
  String get msgCloudSend => 'जाँच के लिए भेजें';

  @override
  String get msgCloudDone => 'क्लाउड जाँच शामिल (संदेश सेव नहीं हुआ)।';

  @override
  String get msgCloudFailed =>
      'क्लाउड जाँच अभी उपलब्ध नहीं - ऊपर फ़ोन की अपनी जाँच मान्य है।';

  @override
  String get msgDashTile => 'संदेश जाँचें';

  @override
  String get msgDashTileSub =>
      'SMS / WhatsApp संदेश चिपकाकर देखें कि यह धोखा है या नहीं';

  @override
  String get leftTile => 'बची हुई फ़ाइलें';

  @override
  String get leftTileSub =>
      'हटाए गए ऐप्स ने फ़ोन पर जो फ़ाइलें छोड़ीं, उन्हें खोजें';

  @override
  String leftTilePending(int count) {
    return '$count हटाए गए ऐप ने फ़ाइलें छोड़ीं - देखने के लिए टैप करें';
  }

  @override
  String get leftTitle => 'बची हुई फ़ाइलें';

  @override
  String leftTitleApp(String name) {
    return '$name की बची हुई फ़ाइलें';
  }

  @override
  String get leftIntro =>
      'हर ऐप का निजी डेटा Android खुद हटा देता है। लेकिन ऐप साझा फ़ोल्डरों (Pictures, Download, अपने फ़ोल्डर) में भी फ़ाइलें सेव कर सकते हैं - वे अनइंस्टॉल के बाद भी रह जाती हैं। जब तक आप चुनकर पुष्टि न करें, कुछ भी नहीं हटाया जाता।';

  @override
  String get leftPrivateNote =>
      'FraudShield दूसरे ऐप्स के Android/data फ़ोल्डर नहीं देख सकता (Android इसकी अनुमति नहीं देता) - ऐप हटने पर Android उन्हें खुद साफ़ करता है।';

  @override
  String get leftGroupInstaller => 'ऐप इंस्टॉलर (.apk)';

  @override
  String get leftGroupCache => 'कैश और अस्थायी फ़ाइलें';

  @override
  String get leftGroupMedia => 'फ़ोटो, वीडियो और ऑडियो';

  @override
  String get leftGroupDocument => 'दस्तावेज़';

  @override
  String get leftGroupOther => 'अन्य फ़ाइलें';

  @override
  String get leftWhatInstaller =>
      'इंस्टॉलर फ़ाइल - ऐप इंस्टॉल या हटने के बाद इसकी ज़रूरत नहीं।';

  @override
  String get leftWhatCache => 'ऐप का अपना अस्थायी डेटा - हटाना सुरक्षित है।';

  @override
  String get leftWhatMedia =>
      'ऐप द्वारा सेव की गई आपकी फ़ोटो, वीडियो या ऑडियो - हटाने से पहले जाँच लें।';

  @override
  String get leftWhatDocument =>
      'ऐप द्वारा सेव किए गए दस्तावेज़ - हटाने से पहले जाँच लें।';

  @override
  String get leftWhatOther =>
      'ऐप द्वारा सेव की गई फ़ाइलें - हटाने से पहले जाँच लें।';

  @override
  String leftFolderInfo(int files, String size) {
    return 'फ़ोल्डर, $files फ़ाइलें, $size';
  }

  @override
  String get leftNothing => 'कुछ नहीं बचा - सब साफ़ है।';

  @override
  String get leftRemovedApps => 'हटाए गए ऐप';

  @override
  String leftRemovedInfo(int files, String size) {
    return '$files फ़ाइलें, $size';
  }

  @override
  String get leftOrphans => 'उन ऐप्स के फ़ोल्डर जो अब इंस्टॉल नहीं हैं';

  @override
  String leftOrphanFrom(String name) {
    return '$name से';
  }

  @override
  String get leftApks => 'Download में पुराने ऐप इंस्टॉलर';

  @override
  String get leftApkSame => 'यही वर्ज़न इंस्टॉल है - ज़रूरत नहीं';

  @override
  String get leftApkOlder => 'इंस्टॉल ऐप से पुराना - ज़रूरत नहीं';

  @override
  String get leftApkNewer =>
      'इंस्टॉल ऐप से नया - एक अपडेट जो आपने इंस्टॉल नहीं किया';

  @override
  String get leftApkNotInstalled => 'यह ऐप इंस्टॉल नहीं है';

  @override
  String get leftApkFlagged => 'फ़ाइल सुरक्षा ने इसे खतरनाक बताया - इसे हटाएँ';

  @override
  String get leftApkUnreadable => 'यह इंस्टॉलर पढ़ा नहीं जा सका';

  @override
  String leftDelete(int count, String size) {
    return 'चुने हुए हटाएँ ($count, $size)';
  }

  @override
  String leftConfirmTitle(int count) {
    return '$count चीज़ें हटाएँ?';
  }

  @override
  String get leftConfirmBody =>
      'फ़ोटो, वीडियो और ऑडियो फ़ोन के ट्रैश में जाते हैं - 30 दिन तक वापस ला सकते हैं। बाकी फ़ाइलें (इंस्टॉलर, दस्तावेज़, कैश) हटा दी जाती हैं। जो ऐप अभी इंस्टॉल हैं उनकी फ़ाइलें कभी नहीं छुई जातीं।';

  @override
  String get leftConfirmYes => 'हटाएँ';

  @override
  String get leftCancel => 'रद्द करें';

  @override
  String get leftKeep => 'सब रखें';

  @override
  String leftDone(int trashed, int deleted) {
    return '$trashed ट्रैश में भेजी गईं, $deleted हटाई गईं।';
  }

  @override
  String leftRefused(int count) {
    return '$count चीज़ें नहीं छुई गईं - वे किसी इंस्टॉल ऐप या सुरक्षित फ़ोल्डर की हैं।';
  }

  @override
  String get leftCancelled => 'कुछ नहीं हटाया गया।';

  @override
  String get leftSettingsTitle => 'सेटिंग्स में कुछ बचा तो नहीं?';

  @override
  String get leftSetClear => 'अब सूची में नहीं';

  @override
  String get leftSetLeftover =>
      'अभी भी हटाए गए ऐप की ओर इशारा करता है - सेटिंग्स खोलकर बंद करें';

  @override
  String get leftSetUnknown => 'Android ऐप्स को यह जाँचने नहीं देता';

  @override
  String get leftKindAccessibility => 'सुलभता (Accessibility)';

  @override
  String get leftKindNotif => 'नोटिफ़िकेशन एक्सेस';

  @override
  String get leftKindAdmin => 'डिवाइस एडमिन';

  @override
  String get leftKindVpn => 'हमेशा-चालू VPN';

  @override
  String get leftKindSms => 'डिफ़ॉल्ट SMS ऐप';

  @override
  String get leftKindDialer => 'डिफ़ॉल्ट फ़ोन ऐप';

  @override
  String get leftKindBrowser => 'डिफ़ॉल्ट ब्राउज़र';

  @override
  String get leftKindHome => 'डिफ़ॉल्ट होम स्क्रीन';

  @override
  String get leftNeedAccess =>
      'फ़ाइल एक्सेस दें ताकि FraudShield बची हुई फ़ाइलें खोज सके।';

  @override
  String get callTile => 'कॉल गार्ड';

  @override
  String get callTileOff => 'बंद - धोखे वाली कॉल रोकने के लिए टैप करें';

  @override
  String callTileOn(int blocked) {
    return 'चालू - 30 दिनों में $blocked कॉल रोकी गईं';
  }

  @override
  String get callTileUnsupported => 'Android 10 या नया चाहिए';

  @override
  String get callTitle => 'कॉल गार्ड';

  @override
  String get callIntro =>
      'FraudShield उन नंबरों की कॉल जाँचता है जो आपके कॉन्टैक्ट में नहीं हैं - आपके फ़ोन पर ही, नंबर कहीं भेजे बिना।';

  @override
  String get callUnsupported =>
      'कॉल गार्ड के लिए Android 10 या नया चाहिए। आप नीचे किसी धोखेबाज़ नंबर की रिपोर्ट फिर भी कर सकते हैं।';

  @override
  String get callRoleTitle => 'FraudShield को कॉल जाँचने दें';

  @override
  String get callRoleBody =>
      'Android आपसे FraudShield को \"कॉलर ID और स्पैम\" ऐप चुनने को कहेगा। आपका फ़ोन ऐप वही रहेगा।';

  @override
  String get callRoleButton => 'अनुमति दें';

  @override
  String get callRoleOn => 'FraudShield कॉल जाँच रहा है';

  @override
  String get callModeTitle => 'जोखिम वाली कॉल के साथ क्या हो?';

  @override
  String get callMode1 => 'सिर्फ़ जानकारी दिखाएँ';

  @override
  String get callMode1Sub => 'कोई कॉल न काटें - बस बताएँ कि कौन हो सकता है';

  @override
  String get callMode2 => 'ज्ञात धोखेबाज़ नंबर रोकें (सुझाया गया)';

  @override
  String get callMode2Sub =>
      'जिन नंबरों को कई लोगों ने धोखा बताया है, उनकी कॉल काट दी जाती है';

  @override
  String get callMode3 => 'धोखा रोकें, जोखिम वाली कॉल बिना आवाज़';

  @override
  String get callMode3Sub =>
      'विदेशी और असामान्य नंबर बिना आवाज़ के बजते हैं; आप उन्हें फिर भी देखते हैं';

  @override
  String get callMode4 => 'सभी अनजान नंबर काटें';

  @override
  String get callMode4Sub =>
      'सिर्फ़ सेव किए कॉन्टैक्ट और जिन्हें आपने \"स्पैम नहीं\" बताया, वही बज सकते हैं';

  @override
  String get callMode4WarnTitle => 'हर अनजान कॉल काटें?';

  @override
  String get callMode4WarnBody =>
      'डिलीवरी वाले, डॉक्टर, स्कूल का नया नंबर या बैंक का नया दफ़्तर नहीं बजेगा। ये रोकी गई कॉल में दिखेंगे, जहाँ आप इन्हें अनुमति दे सकते हैं। आपातकालीन नंबर और बैंकों की आधिकारिक 1600 कॉल हमेशा बजेंगी।';

  @override
  String get callMode4Confirm => 'हाँ, अनजान कॉल काटें';

  @override
  String get callCancel => 'रद्द करें';

  @override
  String get callContactsTitle => 'जान-पहचान वालों को कभी न रोकें';

  @override
  String get callContactsBody =>
      'FraudShield को कॉल करने वालों को आपके सेव किए कॉन्टैक्ट से इसी फ़ोन पर मिलाने दें। कुछ भी अपलोड नहीं होता।';

  @override
  String get callContactsButton => 'कॉन्टैक्ट और कॉल इतिहास की अनुमति दें';

  @override
  String get callNotifTitle => 'सूचनाओं की अनुमति दें';

  @override
  String get callNotifBody =>
      'ताकि FraudShield बता सके कि किसने कॉल की और कॉल क्यों रोकी गई।';

  @override
  String get callAllowTitle => 'हमेशा अनुमति';

  @override
  String get callAllowHint => 'फ़ोन नंबर';

  @override
  String get callAllowAdd => 'जोड़ें';

  @override
  String get callAllowInvalid => 'यह सही फ़ोन नंबर नहीं है';

  @override
  String get callAllowEmpty => 'अभी कोई नंबर नहीं';

  @override
  String get callRemove => 'हटाएँ';

  @override
  String get callBlockTitle => 'आपके ब्लॉक किए नंबर';

  @override
  String callListInfo(int count) {
    return 'इस फ़ोन पर धोखा सूची: $count नंबर';
  }

  @override
  String get callSync => 'सूची अपडेट करें';

  @override
  String get callSyncDone => 'सूची अपडेट हुई';

  @override
  String get callSyncFailed =>
      'अभी अपडेट नहीं हो सका - फ़ोन पर मौजूद सूची काम करती रहेगी';

  @override
  String get callBlockedTitle => 'रोकी गई कॉल';

  @override
  String get callBlockedSub => 'पिछले 30 दिन - सिर्फ़ इसी फ़ोन पर';

  @override
  String get callBlockedEmpty => 'पिछले 30 दिनों में कोई कॉल नहीं जाँची गई';

  @override
  String get callActionReject => 'काटी गई';

  @override
  String get callActionSilence => 'बिना आवाज़';

  @override
  String get callActionAllow => 'चेतावनी के साथ बजी';

  @override
  String get callUndone => 'आपने अनुमति दी';

  @override
  String get callNotSpam => 'स्पैम नहीं';

  @override
  String callNotSpamDone(String number) {
    return 'ठीक है - $number को अब हमेशा अनुमति है';
  }

  @override
  String get callReport => 'रिपोर्ट करें';

  @override
  String get callReportTitle => 'नंबर की रिपोर्ट करें';

  @override
  String get callReportIntro =>
      'जब कई लोग एक ही नंबर की रिपोर्ट करते हैं तो वह सबके लिए धोखा सूची में जुड़ जाता है। हर व्यक्ति एक नंबर की एक ही रिपोर्ट।';

  @override
  String get callReportNumber => 'फ़ोन नंबर';

  @override
  String get callReportCategory => 'यह क्या था?';

  @override
  String get callCatScam => 'धोखा / फ्रॉड';

  @override
  String get callCatSpam => 'स्पैम';

  @override
  String get callCatTele => 'टेलीमार्केटिंग';

  @override
  String get callReportSend => 'FraudShield को रिपोर्ट करें';

  @override
  String get callReportDone => 'रिपोर्ट भेजी गई - धन्यवाद';

  @override
  String get callReportProtected =>
      'यह आधिकारिक 1600 / 140 सेवा नंबर है। TRAI इनकी रिपोर्ट या ब्लॉक करने की अनुमति नहीं देता।';

  @override
  String get callReportLimit =>
      'आज आपने कई नंबरों की रिपोर्ट की है - कृपया कल फिर कोशिश करें';

  @override
  String get callReportFailed =>
      'अभी रिपोर्ट नहीं हो सकी - इंटरनेट जाँचकर फिर कोशिश करें';

  @override
  String get callGovTitle => 'सरकार को रिपोर्ट करें (चक्षु)';

  @override
  String get callGovBody =>
      'संचार साथी \"चक्षु\" दूरसंचार विभाग का मुफ़्त पोर्टल है जहाँ धोखे वाली कॉल और SMS की रिपोर्ट होती है। नंबर कॉपी करें, फिर फ़ॉर्म में पेस्ट करें।';

  @override
  String get callGovCopy => 'नंबर कॉपी करें';

  @override
  String get callGovCopied => 'नंबर कॉपी हुआ';

  @override
  String get callGovOpen => 'चक्षु खोलें';

  @override
  String get callGovMoney =>
      'पैसे गए? अभी 1930 पर कॉल करें या cybercrime.gov.in पर रिपोर्ट करें';

  @override
  String get blockTitleWeb => 'विज्ञापन और ट्रैकर ब्लॉकिंग';

  @override
  String get blockTitlePlay => 'ट्रैकर और मैलवेयर ब्लॉकिंग';

  @override
  String get blockIntroWeb =>
      'हर ऐप और ब्राउज़र में विज्ञापन, ट्रैकिंग और मैलवेयर सर्वर ब्लॉक करता है - आपके फ़ोन पर ही, कुछ भी कहीं नहीं भेजा जाता।';

  @override
  String get blockIntroPlay =>
      'हर ऐप और ब्राउज़र में जाने-माने ट्रैकिंग और मैलवेयर सर्वर ब्लॉक करता है - आपके फ़ोन पर ही, कुछ भी कहीं नहीं भेजा जाता।';

  @override
  String get blockAdsNotInPlay =>
      'इस संस्करण में विज्ञापन ब्लॉक नहीं होते: Google Play के नियम दूसरे ऐप के विज्ञापन ब्लॉक करने की अनुमति नहीं देते। हमारी वेबसाइट वाला संस्करण विज्ञापन ब्लॉक कर सकता है।';

  @override
  String get blockNeedsVpn =>
      'यह तब काम करता है जब नकली-वेबसाइट सुरक्षा (फ़ोन पर VPN) चालू हो।';

  @override
  String get blockCatAds => 'विज्ञापन';

  @override
  String get blockCatAdsSub => 'ऐप और वेबसाइट के विज्ञापन सर्वर';

  @override
  String get blockCatTrackers => 'ट्रैकर';

  @override
  String get blockCatTrackersSub =>
      'एनालिटिक्स और ट्रैकिंग सर्वर जो आपकी गतिविधि पर नज़र रखते हैं';

  @override
  String get blockCatMalware => 'मैलवेयर और धोखाधड़ी साइटें';

  @override
  String get blockCatMalwareSub =>
      'जाने-माने मैलवेयर, फ़िशिंग और धोखाधड़ी सर्वर';

  @override
  String blockList(int count) {
    return 'ब्लॉक सूची: $count साइटें';
  }

  @override
  String get blockListNone => 'ब्लॉक सूची अभी डाउनलोड नहीं हुई';

  @override
  String get blockUpdate => 'अभी अपडेट करें';

  @override
  String get blockUpdated => 'ब्लॉक सूची अप-टू-डेट है';

  @override
  String get blockUpdateFailed => 'ब्लॉक सूची अभी अपडेट नहीं हो सकी';

  @override
  String get blockPause5 => 'ब्लॉकिंग 5 मिनट के लिए रोकें';

  @override
  String blockPausedUntil(String time) {
    return '$time तक रुका हुआ';
  }

  @override
  String get blockResume => 'अभी फिर शुरू करें';

  @override
  String get blockAllowedApps => 'जिन ऐप पर ब्लॉकिंग नहीं';

  @override
  String get blockAllowedAppsNone => 'कोई नहीं - ब्लॉकिंग हर ऐप पर लागू है';

  @override
  String get blockAllowApp => 'किसी ऐप को अनुमति दें…';

  @override
  String get blockPickApp => 'ऐप चुनें';

  @override
  String get blockPickAppBody =>
      'VPN द्वारा देखे गए ऐप। \"अनुमति दें\" उस ऐप के लिए ब्लॉकिंग बंद करता है। \"यह ऐप बिगड़ गया\" भी यही करता है और इस फ़ोन पर एक नोट रखता है (कुछ नहीं भेजा जाता)।';

  @override
  String get blockAllow => 'अनुमति दें';

  @override
  String get blockAppBroke => 'यह ऐप बिगड़ गया';

  @override
  String blockAppBrokeDone(String app) {
    return '$app पर अब ब्लॉकिंग नहीं। नोट इसी फ़ोन पर रहेगा।';
  }

  @override
  String get blockRemove => 'हटाएँ';

  @override
  String get blockAllowedSites => 'जिन साइटों पर ब्लॉकिंग नहीं';

  @override
  String get blockAddSite => 'किसी साइट को अनुमति दें';

  @override
  String get blockSiteHint => 'example.com';

  @override
  String get blockAdd => 'जोड़ें';

  @override
  String get blockStats => 'ब्लॉकिंग आँकड़े';

  @override
  String blockStatsTotal(int count) {
    return '$count अनुरोध ब्लॉक हुए';
  }

  @override
  String blockStatsSaved(String size) {
    return 'लगभग $size डेटा बचा (अनुमान)';
  }

  @override
  String get blockStatsByCat => 'प्रकार के अनुसार';

  @override
  String get blockStatsByApp => 'ऐप के अनुसार';

  @override
  String get blockStatsTop => 'सबसे ज़्यादा ब्लॉक हुई साइटें';

  @override
  String blockStatsDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'पिछले $count दिन',
      one: 'पिछले 24 घंटे',
    );
    return '$_temp0';
  }

  @override
  String get blockStatsLocal =>
      'आपके फ़ोन पर गिना गया; ये आँकड़े फ़ोन से बाहर नहीं जाते।';

  @override
  String get blockStatsEmpty => 'अभी तक कुछ ब्लॉक नहीं हुआ।';

  @override
  String blockVpnCount(int count) {
    return 'VPN शुरू होने के बाद $count अनुरोध ब्लॉक हुए';
  }

  @override
  String get safeTileTitle => 'धोखाधड़ी से मदद';

  @override
  String get safeTileSub =>
      'लाइव स्कैम गार्ड, भुगतान से पहले जाँच, रिकवरी किट, अभ्यास';

  @override
  String get safeHubTitle => 'धोखाधड़ी से मदद';

  @override
  String get safeGuardTitle => 'लाइव स्कैम गार्ड';

  @override
  String get safeGuardSub =>
      'जब ठगी वाली कॉल, स्क्रीन-शेयरिंग ऐप और बैंक ऐप एक साथ हों तो STOP चेतावनी';

  @override
  String get safeUpiTitle => 'भुगतान से पहले जाँचें';

  @override
  String get safeUpiSub => 'UPI ID या UPI QR कोड का टेक्स्ट';

  @override
  String get safeCareTitle => 'कस्टमर-केयर नंबर जाँचें';

  @override
  String get safeCareSub => 'नकली हेल्पलाइन नंबर एक आम जाल हैं';

  @override
  String get safeRecoveryTitle => 'मेरे साथ ठगी हुई - अब क्या करूँ?';

  @override
  String get safeRecoverySub => 'पहले घंटे के कदम, 1930, कार्ड ब्लॉक, सबूत';

  @override
  String get safeGuardianTitle => 'अभिभावक (गार्डियन)';

  @override
  String get safeGuardianSub => 'परिवार का कोई सदस्य जिसे एक टैप में बुला सकें';

  @override
  String get safeDrillsTitle => 'धोखाधड़ी अभ्यास';

  @override
  String get safeDrillsSub => '5 आम धोखों को पहचानने का अभ्यास';

  @override
  String get safeGuardIntro =>
      'ज़्यादातर बैंक ठगी एक ही तरीके से होती है: अनजान कॉलर आपको फ़ोन पर रोके रखता है, स्क्रीन-शेयरिंग ऐप (AnyDesk, TeamViewer...) खुलवाता है, फिर बैंक ऐप खुलवाता है या OTP पूछता है। जब FraudShield ये सब एक साथ देखता है तो STOP चेतावनी दिखाता है। FraudShield को केवल संकेत का प्रकार भेजा जाता है - नंबर, ऐप का नाम या कोड कभी नहीं।';

  @override
  String get safeGuardSwitch => 'लाइव स्कैम गार्ड';

  @override
  String get safeOtpSwitch => 'कॉल के दौरान OTP आए तो चेतावनी दें';

  @override
  String get safeOtpSwitchSub =>
      'केवल फ़ोन पर काम करता है; कोड कभी सेव नहीं होता';

  @override
  String get safePermsTitle => 'गार्ड को क्या चाहिए';

  @override
  String get safePermPhone => 'फ़ोन: क्या कॉल चल रही है';

  @override
  String get safePermCallLog =>
      'कॉलर का नंबर - फ़ोन पर ही आपके कॉन्टैक्ट से मिलाया जाता है';

  @override
  String get safePermContacts => 'कॉन्टैक्ट';

  @override
  String get safePermUsage => 'उपयोग एक्सेस: कौन-सा ऐप खुला है';

  @override
  String get safePermNotif => 'नोटिफ़िकेशन एक्सेस: OTP आया';

  @override
  String get safeAllow => 'अनुमति दें';

  @override
  String get safeAllowed => 'अनुमति है';

  @override
  String get safeTestStop => 'STOP चेतावनी जाँचें';

  @override
  String get safeStopTitle => 'रुकिए!';

  @override
  String get safeStopHeadline => 'यह अभी चल रही ठगी लगती है';

  @override
  String get safeStopWarnHeadline => 'सावधान: यह ठगी हो सकती है';

  @override
  String get safeStopBody =>
      'कॉल करने वाला, स्क्रीन-शेयरिंग ऐप और बैंक ऐप एक साथ - बैंक ठगी ठीक ऐसे ही होती है।';

  @override
  String get stopMediaBody =>
      'कॉल चलते समय आपकी फ़ोटो, कैमरा या फ़ाइलें खोली गईं। ठग आपका खाता खाली करने के लिए आधार, PAN, बैंक कार्ड या चेक की फ़ोटो माँगते हैं।';

  @override
  String get stopMediaStep1 =>
      'आधार, PAN, बैंक कार्ड या चेक की फ़ोटो कॉल करने वाले को कभी न भेजें';

  @override
  String get csMedia => 'कॉल के दौरान गैलरी, कैमरा या फ़ाइलें खुलीं';

  @override
  String get csMediaBody =>
      'अनसेव नंबर से बात करते समय (फ़ोन या WhatsApp कॉल) फ़ोटो, कैमरा या फ़ाइल मैनेजर खुले: कॉल कट जाएगी - ठग आधार / PAN / कार्ड / चेक की फ़ोटो माँगते हैं। सेव संपर्क: सिर्फ़ चेतावनी।';

  @override
  String get stopArrestBody =>
      'कोई खुद को पुलिस, CBI, ED या कस्टम बताकर कॉल या वीडियो कॉल पर आपसे पूछताछ कर रहा है। असली अधिकारी ऐसा कभी नहीं करते - यह \"डिजिटल अरेस्ट\" ठगी है।';

  @override
  String get stopOtpBody =>
      'अनजान कॉल और उसी समय एक OTP - कॉल करने वाला आपका कोड लेकर आपका पैसा या खाता लेना चाहता है।';

  @override
  String get stopRemoteBody =>
      'अनजान कॉलर ने स्क्रीन-शेयरिंग ऐप खोलने को कहा - इससे वह आपका फ़ोन देख और चला सकता है, आपका बैंक ऐप भी।';

  @override
  String get safeStopStep1 => 'अभी कॉल काटें।';

  @override
  String get safeStopStep2 => 'कोई OTP, PIN या पासवर्ड न बताएँ।';

  @override
  String get safeStopStep3 =>
      'स्क्रीन-शेयरिंग ऐप (AnyDesk, TeamViewer...) बंद करें और हटा दें।';

  @override
  String get safeStopStep4 =>
      'अगर भुगतान कर दिया या कोड बता दिया है: अभी 1930 पर कॉल करें।';

  @override
  String get safeStopSpeak => 'पढ़कर सुनाएँ';

  @override
  String get safeNoVoice =>
      'इस फ़ोन पर इस भाषा की आवाज़ नहीं है - कृपया ऊपर के कदम पढ़ें।';

  @override
  String get safeCall1930 => '1930 पर कॉल करें';

  @override
  String get safeOpenRecovery => 'रिकवरी किट खोलें';

  @override
  String get safeImSafe => 'मैं सुरक्षित हूँ - बंद करें';

  @override
  String safeCallGuardian(String name) {
    return '$name को कॉल करें';
  }

  @override
  String safeTellGuardian(String name) {
    return '$name को संदेश भेजें';
  }

  @override
  String get safeGuardianSms =>
      'FraudShield चेतावनी: मैं शायद अभी किसी ठग से बात कर रहा/रही हूँ। कृपया मुझे कॉल करें।';

  @override
  String get safeRecTitle => 'रिकवरी किट';

  @override
  String get safeRecIntro =>
      'पहले घंटे (\"गोल्डन आवर\") में कदम उठाएँ: जितनी जल्दी शिकायत करेंगे, पैसा रुकवाने की संभावना उतनी अच्छी होगी।';

  @override
  String get safeRecStart => 'मेरे साथ अभी ठगी हुई - समय शुरू करें';

  @override
  String safeRecElapsed(String time) {
    return 'शुरू किए $time हुए';
  }

  @override
  String get safeRecReset => 'रीसेट';

  @override
  String get safeRec1930 =>
      '1930 पर कॉल करें - राष्ट्रीय साइबर क्राइम हेल्पलाइन';

  @override
  String get safeRecPortal => 'cybercrime.gov.in पर शिकायत करें';

  @override
  String get safeRecBlockTitle => 'अपना कार्ड / खाता ब्लॉक करें';

  @override
  String get safeRecBlockSub =>
      'हर बैंक की अपनी वेबसाइट से लिए नंबर (नवंबर 2026)। अपने कार्ड पर भी जाँच लें।';

  @override
  String get safeRecChecklist => 'चेकलिस्ट';

  @override
  String get safeRecStepCall1930 => '1930 पर कॉल किया';

  @override
  String get safeRecStepBank => 'बैंक को कॉल किया; कार्ड / UPI ब्लॉक किया';

  @override
  String get safeRecStepPasswords =>
      'UPI PIN, नेट-बैंकिंग और ईमेल पासवर्ड बदले';

  @override
  String get safeRecStepRemote => 'स्क्रीन-शेयरिंग ऐप हटाए';

  @override
  String get safeRecStepPortal => 'cybercrime.gov.in पर शिकायत दर्ज की';

  @override
  String get safeRecStepKeep => 'शिकायत / पावती नंबर सेव किया';

  @override
  String get safeRecEvidence => 'सबूत';

  @override
  String get safeRecEvidenceSub =>
      'जो हुआ वह लिखें। जब तक आप साझा न करें, यह आपके फ़ोन पर ही रहता है।';

  @override
  String get safeRecEvWho => 'ठग का नंबर / UPI ID / लिंक';

  @override
  String get safeRecEvMoney => 'हर भुगतान की रकम, तारीख और समय';

  @override
  String get safeRecEvApps => 'जो ऐप उन्होंने इंस्टॉल करवाए';

  @override
  String get safeRecEvNotes => 'क्या हुआ';

  @override
  String get safeRecShare => 'सबूत साझा करें';

  @override
  String get safeRecScreens =>
      'स्क्रीनशॉट: गैलरी खोलें, उन्हें चुनें और अपनी शिकायत या बैंक को भेजें।';

  @override
  String get safeGuardianIntro =>
      'परिवार का कोई सदस्य चुनें। जब FraudShield ठगी होते देखता है, तो STOP स्क्रीन पर उन्हें एक टैप में कॉल या संदेश करने का विकल्प आता है। अपने-आप कुछ नहीं भेजा जाता और किसी संदेश की सामग्री साझा नहीं होती।';

  @override
  String get safeGuardianName => 'नाम';

  @override
  String get safeGuardianNumber => 'मोबाइल नंबर';

  @override
  String get safeGuardianSave => 'गार्डियन सेव करें';

  @override
  String get safeGuardianRemove => 'गार्डियन हटाएँ';

  @override
  String safeGuardianSaved(String name) {
    return '$name आपके गार्डियन हैं';
  }

  @override
  String get safeGuardianInvalid => 'नाम और सही भारतीय मोबाइल नंबर डालें';

  @override
  String get safeGuardianTest => 'टेस्ट संदेश भेजें';

  @override
  String get safeGuardianTestText =>
      'FraudShield टेस्ट: आप मेरे गार्डियन हैं। अगर मैं कभी ठगी वाली कॉल में हुआ/हुई, तो FraudShield मुझे आपको कॉल या संदेश करने में मदद करेगा।';

  @override
  String get safeUpiHint => 'UPI ID (name@bank) या QR टेक्स्ट (upi://pay?...)';

  @override
  String get safeUpiQrNote =>
      'QR कोड जाँचने के लिए: नीचे \"कैमरे से QR स्कैन करें\" दबाएँ - वहाँ QR की फ़ोटो (स्क्रीनशॉट या फ़ोटो) भी चुन सकते हैं।';

  @override
  String get safeCheck => 'जाँचें';

  @override
  String get safeVerdictSafe => 'चेतावनी के संकेत नहीं मिले';

  @override
  String get safeVerdictSusp => 'सावधान रहें';

  @override
  String get safeVerdictBad => 'भुगतान न करें';

  @override
  String safeUpiPayee(String vpa) {
    return 'भुगतान जाएगा: $vpa';
  }

  @override
  String get safeReport => 'धोखे के रूप में रिपोर्ट करें';

  @override
  String threatHistoryOpen(int n) {
    return 'खतरों का इतिहास - $n खुले';
  }

  @override
  String get safeCommunitySuspicious =>
      'दूसरों ने भी इसकी शिकायत की - संदिग्ध माना गया';

  @override
  String get safeCommunityConfirmed => 'FraudShield ने स्कैम की पुष्टि की';

  @override
  String get safeReported => 'रिपोर्ट हो गई - धन्यवाद';

  @override
  String get safeReportFailed => 'अभी रिपोर्ट नहीं हो सकी';

  @override
  String get safeCheckFailed => 'अभी जाँच नहीं हो सकी - फिर कोशिश करें';

  @override
  String get safeCareHint => 'फ़ोन नंबर';

  @override
  String get safeCareBrand => 'कंपनी (वैकल्पिक, जैसे SBI)';

  @override
  String get safeCareOfficial => 'आधिकारिक नंबर';

  @override
  String get safeCareFake => 'नकली कस्टमर-केयर नंबर';

  @override
  String get safeCareSusp => 'आधिकारिक नंबर नहीं';

  @override
  String get safeCareUnknown =>
      'हमारी सूची में नहीं - कंपनी की अपनी वेबसाइट पर जाँचें';

  @override
  String get safeCareReal => 'असली नंबर';

  @override
  String get safeDrillsIntro =>
      'छोटे अभ्यास। चुनें कि आप क्या करेंगे - यह केवल सीखने के लिए है।';

  @override
  String safeDrillBest(int score) {
    return 'सर्वश्रेष्ठ: $score%';
  }

  @override
  String get safeDrillNotPlayed => 'अभी नहीं खेला';

  @override
  String get safeDrillNext => 'आगे';

  @override
  String get safeDrillFinish => 'समाप्त';

  @override
  String safeDrillResult(int score) {
    return 'आपका स्कोर $score%';
  }

  @override
  String get safeDrillSafe => 'सुरक्षित विकल्प';

  @override
  String get safeDrillRisky => 'जोखिम वाला विकल्प';

  @override
  String get homeProtected => 'आप सुरक्षित हैं';

  @override
  String homeRingLabel(int on, int total) {
    return '$total में से $on सुरक्षा चालू';
  }

  @override
  String homeNeedsAttention(int n) {
    return '$n सुरक्षा पर ध्यान दें';
  }

  @override
  String get homeProtectedDetail =>
      'सभी सुरक्षा चालू हैं। FraudShield पीछे से नज़र रखता है।';

  @override
  String get homeAttentionDetail =>
      'पूरी तरह सुरक्षित रहने के लिए नीचे इन्हें चालू करें।';

  @override
  String get homeQuick => 'तुरंत करें';

  @override
  String get homeStatus => 'सुरक्षा की स्थिति';

  @override
  String get homeStatusSub => 'दोबारा जाँचने या चालू करने के लिए कार्ड दबाएँ';

  @override
  String get homeTools => 'टूल और मदद';

  @override
  String get homeAccountSub => 'खाता चोरी और SMS चोरी रोकें';

  @override
  String get homeScamHelp => 'धोखे में मदद';

  @override
  String get homeCallGuard => 'कॉल गार्ड';

  @override
  String get homeCleaner => 'बचा डेटा साफ़ करें';

  @override
  String get homeScammed => 'मेरे साथ धोखा हुआ';

  @override
  String get ui2LoginPromise =>
      'धोखे, नकली साइट और खाता चोरी को आप तक पहुँचने से पहले रोकता है।';

  @override
  String get ui1VpnOptions => 'निजता और DNS विकल्प';

  @override
  String get homeGroupPhone => 'आपका फ़ोन और ऐप';

  @override
  String get homeGroupPhoneSub => 'जोखिम वाले ऐप, क्लोनिंग और बची फ़ाइलें';

  @override
  String get homeGroupCalls => 'कॉल और संदेश';

  @override
  String get homeGroupCallsSub => 'धोखे वाली कॉल रोकें, SMS चोरी रोकें';

  @override
  String get permTitle => 'अनुमतियाँ';

  @override
  String permSummary(int allowed, int total) {
    return '$total में से $allowed चालू';
  }

  @override
  String permPending(int n) {
    return '$n पर आपकी मंज़ूरी चाहिए - चालू करने के लिए दबाएँ';
  }

  @override
  String get permAllDone => 'FraudShield की ज़रूरी सब अनुमतियाँ चालू हैं';

  @override
  String get permIntro =>
      'FraudShield सिर्फ़ वही माँगता है जिसकी सुरक्षा को ज़रूरत है। किसी भी चीज़ को दबाएँ: Android का सही पेज खुलेगा - चालू करें और वापस आएँ।';

  @override
  String get permNeedsOk => 'आपकी मंज़ूरी चाहिए';

  @override
  String get permAllowed => 'चालू';

  @override
  String get permByHand => 'फ़ोन की सेटिंग में जाँचें';

  @override
  String get permOptional => 'वैकल्पिक';

  @override
  String get permAllow => 'चालू करें';

  @override
  String get permOpen => 'खोलें';

  @override
  String get permConfirmHint =>
      'आपका फ़ोन यह सेटिंग निजी रखता है, इसलिए FraudShield इसे नहीं देख सकता। खोलें दबाएँ, \"No restrictions\" (कोई प्रतिबंध नहीं) चुनें या अनुमति दें, फिर \"मैंने कर दिया\" दबाएँ।';

  @override
  String get permConfirmDone => 'मैंने कर दिया';

  @override
  String get permConfirmedByYou => 'चालू (आपने पुष्टि की)';

  @override
  String get permOn => 'चालू';

  @override
  String get permNameNotifications => 'सूचनाएँ';

  @override
  String get permWhyNotifications => 'ताकि धोखे की चेतावनी आप तक पहुँचे।';

  @override
  String get permNameFullScreen => 'पूरी स्क्रीन वाली चेतावनी';

  @override
  String get permWhyFullScreen => 'ज़रूरी चेतावनी लॉक स्क्रीन पर भी दिखे।';

  @override
  String get permNameNotifAccess => 'सूचना पढ़ने की अनुमति';

  @override
  String get permWhyNotifAccess =>
      'संदेशों और सूचनाओं के लिंक जाँचता है। संदेश का टेक्स्ट कभी अपलोड नहीं होता।';

  @override
  String get permNameFiles => 'सभी फ़ाइलों की अनुमति';

  @override
  String get permWhyFiles =>
      'डाउनलोड हुई APK और PDF फ़ाइलों में खतरा जाँचता है।';

  @override
  String get permNamePhone => 'फ़ोन';

  @override
  String get permWhyPhone =>
      'कॉल फ़ॉरवर्डिंग जाँचता है और धोखा अलार्म चलाता है।';

  @override
  String get permNameVpn => 'नकली वेबसाइट सुरक्षा (VPN)';

  @override
  String get permWhyVpn => 'हर ऐप में नकली और खतरनाक साइट रोकता है।';

  @override
  String get permNameCallScreening => 'कॉलर ID और स्पैम';

  @override
  String get permWhyCallScreening =>
      'कॉल गार्ड को धोखे वाली कॉल रोकने देता है।';

  @override
  String get permNameContacts => 'संपर्क';

  @override
  String get permWhyContacts => 'आपके सेव किए संपर्क कभी नहीं रोके जाते।';

  @override
  String get permNameCallLog => 'कॉल इतिहास';

  @override
  String get permWhyCallLog =>
      'FraudShield कॉल करने वाले का नंबर देख सके ताकि उसे आपके कॉन्टैक्ट से मिला सके।';

  @override
  String get permNameUsage => 'उपयोग की जानकारी';

  @override
  String get permWhyUsage => 'अपने आप खुलने वाले ऐप पकड़ता है।';

  @override
  String get permNameBattery => 'बैटरी: कोई रोक नहीं';

  @override
  String get permWhyBattery => 'सुरक्षा को पीछे से चालू रखता है।';

  @override
  String get permNameAutostart => 'ऑटोस्टार्ट (फ़ोन कंपनी की सेटिंग)';

  @override
  String get permWhyAutostart =>
      'रीस्टार्ट के बाद सुरक्षा फिर चालू हो। Android यह हमें नहीं दिखाता - कृपया खुद जाँचें।';

  @override
  String get qrTitle => 'पैसे देने से पहले QR स्कैन करें';

  @override
  String get qrIntro =>
      'कैमरा QR कोड पर रखें। FraudShield पहले जाँचता है - यहाँ से कोई पैसा नहीं जाता और कुछ नहीं खुलता।';

  @override
  String get qrScanButton => 'कैमरे से QR स्कैन करें';

  @override
  String get qrCameraLabel => 'QR कोड स्कैन करने के लिए कैमरा';

  @override
  String get qrNoCamera =>
      'FraudShield को कैमरा सिर्फ़ QR कोड पढ़ने के लिए चाहिए। सेटिंग में कैमरा की अनुमति दें, फिर कोशिश करें।';

  @override
  String get qrCameraError =>
      'कैमरा चालू नहीं हो सका। दूसरे कैमरा ऐप बंद करके फिर कोशिश करें।';

  @override
  String get qrOpenSettings => 'सेटिंग खोलें';

  @override
  String get qrFound => 'QR कोड पढ़ लिया';

  @override
  String get qrPlainTitle => 'इस QR में न पेमेंट है न वेबसाइट';

  @override
  String get qrPlainBody =>
      'इस QR में सिर्फ़ लिखा हुआ है, इसलिए यहाँ देने या खोलने को कुछ नहीं है। पैसे पाने के लिए भेजे गए QR से कभी पेमेंट न करें।';

  @override
  String get qrLinkBad => 'खतरनाक वेबसाइट - इसे न खोलें';

  @override
  String get qrLinkSusp => 'संदिग्ध वेबसाइट - सावधान रहें';

  @override
  String get qrLinkSafe => 'इस वेबसाइट में कोई चेतावनी नहीं मिली';

  @override
  String qrLinkFakeBrand(String brand, String url) {
    return '$brand जैसी दिखती है, पर है नहीं। असली साइट: $url';
  }

  @override
  String get qrAgain => 'दूसरा QR स्कैन करें';

  @override
  String get inboxTitle => 'सूचनाएँ';

  @override
  String get searchTitle => 'खोजें';

  @override
  String get moreMenu => 'और';

  @override
  String get searchHint => 'खोजें: कॉल, SMS, QR, VPN, बोल ...';

  @override
  String searchNothing(String q) {
    return '\"$q\" के लिए कुछ नहीं मिला। कोई और शब्द आज़माएँ, जैसे कॉल, SMS, UPI, ऐप।';
  }

  @override
  String get inboxClear => 'सब हटाएँ';

  @override
  String get inboxEmpty => 'पिछले 36 घंटों में FraudShield की कोई सूचना नहीं।';

  @override
  String get inboxIntro =>
      'पिछले 36 घंटों में FraudShield ने जो भी बताया, नया सबसे ऊपर। सिर्फ़ इसी फ़ोन पर रहता है।';

  @override
  String get inboxWhy => 'यह सूचना क्यों आई';

  @override
  String get inboxTodo => 'अब क्या करें';

  @override
  String get inboxRemove => 'यह सूचना हटाएँ';

  @override
  String get inboxClose => 'बंद करें';

  @override
  String get inboxWhyGuardian =>
      'जिन्होंने आपको अपना अभिभावक चुना है, उनके फ़ोन पर एक ठगी रोकी गई। FraudShield अभिभावक को तुरंत कारण के साथ बताता है - कॉल करने वाले का नंबर या कोई मैसेज कभी नहीं।';

  @override
  String get inboxTodoGuardian =>
      'अभी उन्हें कॉल करें और हाल पूछें। अगर पैसे दे दिए या कोड बता दिया हो, तो 1930 पर कॉल करवाएँ।';

  @override
  String get inboxWhyCallEnded =>
      'जो नंबर आपके संपर्कों में नहीं है, उसकी कॉल के दौरान ठगी का संकेत मिला: OTP आया, या स्क्रीन-शेयरिंग, बैंक / UPI, गैलरी, कैमरा या फ़ाइल ऐप खोला गया। ठग यही करवाते हैं, इसलिए FraudShield ने कॉल काट दी।';

  @override
  String get inboxTodoCallEnded =>
      'उस नंबर पर वापस कॉल न करें। किसी कॉलर को OTP न बताएँ, स्क्रीन-शेयरिंग ऐप न खोलें। पैसे गए हों या कोड बताया हो तो अभी 1930 पर कॉल करें।';

  @override
  String get inboxWhyCallWarning =>
      'कॉल के दौरान ठगी का संकेत मिला (कोड, स्क्रीन-शेयरिंग या बैंक ऐप, गैलरी)। कॉलर आपके संपर्कों में सेव है, इसलिए FraudShield ने सिर्फ़ चेतावनी दी, कॉल नहीं काटी।';

  @override
  String get inboxTodoCallWarning =>
      'अगर यह उम्मीद के मुताबिक़ नहीं था, तो कॉल काटें और जाने-पहचाने नंबर पर वापस कॉल करें। कोई कोड न बताएँ।';

  @override
  String get inboxWhyFakeSite =>
      'किसी ऐप या ब्राउज़र ने ऐसी वेबसाइट खोलनी चाही जो असली ब्रांड की नकल है या ठगी वाली सूची में है। FraudShield ने उसे खुलने से पहले रोक दिया।';

  @override
  String get inboxTodoFakeSite =>
      'इसे किसी और तरीक़े से खोलने की कोशिश न करें। असली ऐप इस्तेमाल करें या असली वेबसाइट का पता ख़ुद लिखें।';

  @override
  String get inboxWhyDangerousApp =>
      'आपके फ़ोन का एक ऐप ख़तरनाक लगता है: असली ऐप का नाम नक़ल कर सकता है, ऐप स्टोर के बाहर से आया हो, या SMS / स्क्रीन माँगता हो।';

  @override
  String get inboxTodoDangerousApp =>
      'इसे FraudShield (जोखिम वाले ऐप) में खोलकर अनइंस्टॉल करें, जब तक आपको पक्का भरोसा न हो।';

  @override
  String get inboxWhyAppAccess =>
      'एक ऐप को आपके SMS (OTP) या स्क्रीन नियंत्रण की अनुमति मिली - बैंक ठगी वाले ऐप को यही चाहिए। FraudShield ने उस ऐप का इंटरनेट बंद कर दिया ताकि वह कुछ भेज न सके।';

  @override
  String get inboxTodoAppAccess =>
      'अगर आप इस ऐप को नहीं जानते तो अनइंस्टॉल करें। जानते हैं तो सेटिंग > ऐप्स में वह अनुमति हटाएँ।';

  @override
  String get inboxWhyForwarding =>
      'कॉल फ़ॉरवर्डिंग चालू की गई। आपकी कॉल - और बैंक की OTP कॉल - किसी और के फ़ोन पर जा सकती हैं।';

  @override
  String get inboxTodoForwarding =>
      'अगर आपने चालू नहीं की, तो तुरंत बंद करें (फ़ोन सेटिंग > कॉल फ़ॉरवर्डिंग) और अपने बैंक को कॉल करें।';

  @override
  String get inboxWhyDangerousFile =>
      'आपके फ़ोन पर आई एक फ़ाइल (डाउनलोड, WhatsApp) ख़तरनाक लगती है - जैसे ऐप स्टोर के बाहर का ऐप इंस्टॉलर।';

  @override
  String get inboxTodoDangerousFile =>
      'इसे न खोलें। अलर्ट से या \'बची हुई फ़ाइलें\' से हटा दें।';

  @override
  String get inboxWhyAccount =>
      'खाता हड़पने में इस्तेमाल होने वाली चीज़ हुई: बिना माँगे लॉगिन कोड, WhatsApp / Telegram पर नया डिवाइस, या SIM बदली गई।';

  @override
  String get inboxTodoAccount =>
      'कोड कभी न बताएँ। ऐप खोलकर बाक़ी डिवाइस लॉग आउट करें; SIM बंद हो गई हो तो ऑपरेटर को कॉल करें।';

  @override
  String get inboxWhyOther =>
      'FraudShield ने यह आपके फ़ोन की सुरक्षा के बारे में बताने के लिए भेजा।';

  @override
  String get inboxTodoOther =>
      'ऊपर का संदेश पढ़ें। अगर कुछ चालू करने को कहा गया हो तो FraudShield खोलें।';

  @override
  String get inboxWhyCallScreened =>
      'FraudShield के कॉल गार्ड ने आने वाली कॉल जाँची: वह ब्लॉक हुई (ऐसा नंबर जिसे आपने या कई लोगों ने रिपोर्ट/ब्लॉक किया), या यह बताते हुए आने दी गई कि कौन कॉल कर रहा है।';

  @override
  String get inboxTodoCallScreened =>
      'कुछ करने की ज़रूरत नहीं। अगर कोई ज़रूरी कॉल ब्लॉक हुई हो, तो कॉल गार्ड खोलकर उस नंबर पर \"स्पैम नहीं\" दबाएँ।';

  @override
  String get inboxWhyFakeSms =>
      'बैंक, UPI, KYC या OTP की बात करने वाला SMS एक आम मोबाइल नंबर से आया। असली बैंक हमेशा रजिस्टर्ड नाम (जैसे VM-SBIINB) से भेजते हैं, इसलिए यह लगभग पक्का नकली है।';

  @override
  String get inboxTodoFakeSms =>
      'इसका लिंक न खोलें, नंबर पर कॉल न करें, कोई कोड न बताएँ। SMS हटा दें; नंबर sancharsaathi.gov.in (चक्षु) पर रिपोर्ट कर सकते हैं।';

  @override
  String get inboxWhyAdSpam =>
      'एक ऐप को दूसरे ऐप्स के ऊपर अपने पॉप-अप या विज्ञापन (या फ़ुल-स्क्रीन सूचनाएँ) दिखाने की अनुमति मिली। इसका ग़लत इस्तेमाल करने वाले ऐप विज्ञापनों और नकली \"वायरस\" चेतावनियों से परेशान करते हैं।';

  @override
  String get inboxTodoAdSpam =>
      'अगर आपने ख़ुद किसी वजह से अनुमति दी है, तो कुछ नहीं करना। नहीं तो अलर्ट दबाएँ (या जोखिम वाले ऐप खोलें) और वह अनुमति बंद करें।';

  @override
  String get inboxWhyProtection =>
      'FraudShield की कोई सुरक्षा काम करना बंद कर गई - जैसे वेबसाइट सुरक्षा बंद हुई, सूचना अनुमति हटी, आप साइन आउट हुए या बहुत देर तक सर्वर से संपर्क नहीं हुआ।';

  @override
  String get inboxTodoProtection =>
      'FraudShield खोलें; होम स्क्रीन पर दिखेगा क्या बंद है और उसे चालू करने का बटन। अगर सर्वर की बात थी, तो बस इंटरनेट चालू रखें - FraudShield ख़ुद सब अपडेट कर लेगा।';

  @override
  String get inboxWhySim =>
      'आपकी SIM में बदलाव हुआ: निकालकर वापस लगाई गई, दूसरी SIM लगी, या Wi-Fi चलते हुए भी बहुत देर तक नेटवर्क नहीं रहा। ठग बैंक OTP पाने के लिए आपका नंबर अपनी SIM पर ले लेते हैं (SIM स्वैप)।';

  @override
  String get inboxTodoSim =>
      'अगर यह आपने ख़ुद किया, तो कुछ नहीं करना। नहीं तो तुरंत दूसरे फ़ोन से ऑपरेटर को कॉल करें और बैंक से नेट बैंकिंग / UPI बंद करवाएँ।';

  @override
  String get inboxWhyWeekly =>
      'हफ़्ते में एक बार FraudShield बताता है कि इस फ़ोन पर उसने क्या रोका: नकली साइट, स्कैम कॉल और ट्रैकर / विज्ञापन। गिनती सिर्फ़ आपके फ़ोन पर होती है।';

  @override
  String get inboxTodoWeekly =>
      'कुछ करने की ज़रूरत नहीं। पूरी जानकारी के लिए होम स्क्रीन पर \"FraudShield के साथ आपका हफ़्ता\" दबाएँ।';

  @override
  String get inboxWhyCleanup =>
      'FraudShield को हटाए गए ऐप्स की छोड़ी हुई फ़ाइलें या पुराने ऐप इंस्टॉलर मिले जिनकी अब ज़रूरत नहीं।';

  @override
  String get inboxTodoCleanup =>
      '\'बची हुई फ़ाइलें\' खोलें, सूची देखें और जो नहीं चाहिए वह हटाएँ। आपकी मर्ज़ी के बिना कुछ नहीं हटता।';

  @override
  String get qrFromImage => 'QR की फ़ोटो चुनें (स्क्रीनशॉट या फ़ोटो)';

  @override
  String get qrNoQrInImage =>
      'इस फ़ोटो में कोई QR कोड नहीं मिला। साफ़ फ़ोटो चुनें या कैमरे से QR स्कैन करें।';

  @override
  String get weekTitle => 'FraudShield के साथ आपका हफ़्ता';

  @override
  String get weekTileSub => 'पिछले 7 दिनों में क्या रोका गया';

  @override
  String get weekIntro =>
      'इस फ़ोन के पिछले 7 दिन: FraudShield ने क्या रोका और किस पर अभी आपका ध्यान चाहिए।';

  @override
  String get weekQuiet => 'शांत हफ़्ता - कोई खतरा आप तक नहीं पहुँचा।';

  @override
  String weekStopped(int n) {
    return 'इस हफ़्ते $n खतरनाक साइटें और कॉल रोकी गईं';
  }

  @override
  String weekSites(int n) {
    return '$n नकली या स्कैम वेबसाइटें रोकी गईं';
  }

  @override
  String weekCalls(int n) {
    return '$n स्कैम या स्पैम कॉल रोकी या चुप की गईं';
  }

  @override
  String weekTrackers(int n) {
    return '$n ट्रैकर और विज्ञापन अनुरोध रोके गए';
  }

  @override
  String weekThreats(int n, int open) {
    return 'इस हफ़्ते $n नए खतरे · $open अभी खुले';
  }

  @override
  String get weekThreatsOffline =>
      'खतरों का इतिहास लोड नहीं हुआ (इंटरनेट नहीं)';

  @override
  String weekPermsTitle(int n) {
    return '$n सुरक्षा बंद हैं';
  }

  @override
  String get weekPermsBody =>
      'कुछ सुरक्षा तब तक काम नहीं करती जब तक आप अनुमति न दें। एक मिनट लगेगा।';

  @override
  String get weekPermsFix => 'अभी ठीक करें';

  @override
  String get weekAllOn => 'हर सुरक्षा चालू है।';

  @override
  String get accTitle => 'मेरे फ़ोन तक किसकी पहुँच है';

  @override
  String get accTileSub =>
      'SMS / OTP पढ़ने या स्क्रीन चलाने वाले ऐप - उन्हें रोकें';

  @override
  String get accIntro =>
      'वे ऐप जो आपके SMS और OTP पढ़ सकते हैं, स्क्रीन देख या चला सकते हैं, या किसी और को अंदर आने देते हैं। जो आपने अनुमति नहीं दी, उसे रोकें।';

  @override
  String accSummary(int high, int total) {
    return '$high पर ध्यान दें · $total ऐप';
  }

  @override
  String get accHigh => 'OTP चुरा सकते हैं या फ़ोन चला सकते हैं';

  @override
  String get accMedium => 'जाँच लें';

  @override
  String get accNone =>
      'कोई ऐप आपके SMS नहीं पढ़ सकता, स्क्रीन नहीं चला सकता और फ़ोन रिमोट से नहीं चला सकता।';

  @override
  String get accFailed =>
      'ऐप की सूची पढ़ी नहीं जा सकी। फिर कोशिश करने के लिए नीचे खींचें।';

  @override
  String get accKindScreen => 'स्क्रीन देखता और चलाता है';

  @override
  String get accKindRemote => 'रिमोट कंट्रोल ऐप';

  @override
  String get accKindSms => 'SMS और OTP पढ़ता है';

  @override
  String get accKindNotif => 'नोटिफ़िकेशन पढ़ता है';

  @override
  String get accKindOverlay => 'दूसरे ऐप के ऊपर दिखता है';

  @override
  String get accKindAdmin => 'डिवाइस एडमिन';

  @override
  String get accKindAds => 'बहुत विज्ञापन';

  @override
  String get accBlockInternet => 'अभी इसका इंटरनेट बंद करें';

  @override
  String get accAllowInternet => 'इंटरनेट फिर चालू करें';

  @override
  String get accNetBlocked => 'इंटरनेट बंद';

  @override
  String get accAutoBlocked => 'FraudShield ने रोका';

  @override
  String get accNotFromPlay => 'Google Play से इंस्टॉल नहीं हुआ';

  @override
  String accRemove(String what) {
    return 'हटाएँ: $what';
  }

  @override
  String get accLimit =>
      'इंटरनेट बंद करने से ऐप आपके OTP या स्क्रीन कहीं नहीं भेज सकता। Android किसी ऐप को दूसरा ऐप बंद करने नहीं देता - पहुँच हमेशा के लिए हटाने को हटाएँ या अनइंस्टॉल इस्तेमाल करें।';

  @override
  String get permNameOverlay => 'दूसरे ऐप के ऊपर चेतावनी दिखाएँ';

  @override
  String get permWhyOverlay =>
      'नकली या स्कैम लिंक दबाने पर FraudShield उसे रोकता है और अपना लाल चेतावनी पेज सीधे ब्राउज़र के ऊपर दिखाता है - सिर्फ़ नोटिफ़िकेशन नहीं।';

  @override
  String get permNameBgPopup => 'बैकग्राउंड में पॉप-अप विंडो (Xiaomi)';

  @override
  String get permWhyBgPopup =>
      'चेतावनी पेज ब्राउज़र के ऊपर दिखे, इसके लिए Xiaomi में \"Display pop-up windows while running in the background\" भी चालू करना होता है।';

  @override
  String get secWaAlertTitle =>
      'कोई आपके WhatsApp में घुसने की कोशिश कर रहा हो सकता है';

  @override
  String secWaAlertBody(String what, String time) {
    return '$time पर: $what। ऊपर दिखाए दो कदम अभी करें।';
  }

  @override
  String get secWaWhatCode => 'WhatsApp का लॉगिन कोड जो आपने नहीं माँगा';

  @override
  String get secWaWhatDevice => 'आपके WhatsApp पर नया डिवाइस या सेशन';

  @override
  String get secWaClearTitle => 'WhatsApp पर कोई संदिग्ध गतिविधि नहीं मिली';

  @override
  String get secWaClearBody =>
      'FraudShield नए जुड़े डिवाइस और लॉगिन कोड पर नज़र रखता है। चेकलिस्ट पूरी करें ताकि कोई खाता न छीन सके।';

  @override
  String get secWaUnknown =>
      'अभी जाँच नहीं हो सकी - नीचे की चेकलिस्ट फिर भी काम करती है।';

  @override
  String get secChecklist => 'आपकी सुरक्षा चेकलिस्ट';

  @override
  String secProgress(int done, int total) {
    return '$total में से $done पूरे';
  }

  @override
  String get secOpenWa => 'WhatsApp खोलें';

  @override
  String get secDone => 'हो गया';

  @override
  String get secOptional => 'वैकल्पिक';

  @override
  String get secDoNow => 'यह अभी करें';

  @override
  String get secWaLinkedTitle => 'अनजान डिवाइस लॉग आउट करें';

  @override
  String get secWaLinkedBody =>
      'WhatsApp > ⋮ (3 बिंदु) दबाएँ > Linked devices > जो डिवाइस आप नहीं पहचानते उसे दबाएँ > Log out।';

  @override
  String get secWaPinTitle => 'टू-स्टेप वेरिफ़िकेशन चालू करें';

  @override
  String get secWaPinBody =>
      'Settings > Account > Two-step verification > Turn on > 6 अंकों का PIN चुनें जो सिर्फ़ आप जानें।';

  @override
  String get secWaEmailTitle => 'रिकवरी ईमेल जोड़ें';

  @override
  String get secWaEmailBody =>
      'टू-स्टेप वेरिफ़िकेशन में अपना ईमेल जोड़ें - तब सिर्फ़ आप ही PIN बदल सकेंगे।';

  @override
  String get secWaNotifTitle => 'सुरक्षा सूचनाएँ चालू करें';

  @override
  String get secWaNotifBody =>
      'Settings > Account > Security notifications > On। कुछ बदलने पर WhatsApp आपको बताएगा।';

  @override
  String get secWaPasskeyTitle => 'पासकी जोड़ें';

  @override
  String get secWaPasskeyBody =>
      'Settings > Account > Passkeys > Create passkey। तब हर लॉगिन आपके स्क्रीन लॉक से सुरक्षित रहेगा।';

  @override
  String get secWaReregTitle => 'अगर किसी ने आपका खाता ले लिया';

  @override
  String get secWaReregBody =>
      'WhatsApp खोलें और SMS कोड से अपना नंबर फिर से रजिस्टर करें। दूसरा व्यक्ति तुरंत बाहर हो जाएगा। वह कोड किसी को न बताएँ।';

  @override
  String get secNotInstalled => 'इस फ़ोन पर WhatsApp इंस्टॉल नहीं है';

  @override
  String get secReviewPerms => 'अनुमतियाँ देखें';

  @override
  String get secSmsAppsTitle => 'ऐप जो आपके SMS पढ़ या भेज सकते हैं';

  @override
  String get secSmsNone => 'सिस्टम के अलावा कोई ऐप आपके SMS नहीं पढ़ सकता';

  @override
  String get secSmsCheckFailed => 'अभी ऐप की सूची नहीं बन सकी।';

  @override
  String get secFwdOperatorTitle => 'मोबाइल ऑपरेटर पर फ़ॉरवर्डिंग';

  @override
  String get secFwdOperatorBody =>
      'कॉल फ़ॉरवर्डिंग को मानक कोड से जाँचा और बंद किया जा सकता है - FraudShield डायलर खोलता है, कॉल आप दबाते हैं। SMS फ़ॉरवर्डिंग सेवा हर ऑपरेटर की अलग होती है: कस्टमर केयर से पूछें (नीचे)।';

  @override
  String get secFwdCheck => 'कॉल फ़ॉरवर्डिंग जाँचें (*#21#)';

  @override
  String get secFwdCancel => 'सारी फ़ॉरवर्डिंग बंद करें (##002#)';

  @override
  String get authForgot => 'पासवर्ड भूल गए?';

  @override
  String get authNotSetUp =>
      'ईमेल से साइन-अप अभी हमारी तरफ़ से चालू नहीं है। कृपया बाद में कोशिश करें।';

  @override
  String get authConfirmPassword => 'पासवर्ड दोबारा लिखें';

  @override
  String leakPwFound(int n) {
    return 'यह पासवर्ड डेटा लीक में $n बार मिला है - कोई दूसरा चुनें';
  }

  @override
  String get leakTitle => 'क्या मेरा पासवर्ड लीक हुआ?';

  @override
  String get leakTileSub => 'पासवर्ड को जाने-माने डेटा लीक से जाँचें';

  @override
  String get leakIntro =>
      'अपराधी लीक हुए पासवर्ड बैंक, ईमेल और UPI ऐप पर आज़माते हैं। अपना जाँचें - पासवर्ड आपके फ़ोन से बाहर नहीं जाता।';

  @override
  String get leakPasswordLabel => 'जाँचने वाला पासवर्ड';

  @override
  String get leakCheckButton => 'जाँचें';

  @override
  String leakFoundTitle(int n) {
    return '$n बार लीक हुआ - अभी बदलें';
  }

  @override
  String get leakFoundBody =>
      'यह पासवर्ड हर जगह बदलें जहाँ आप इसे इस्तेमाल करते हैं - पहले ईमेल, बैंक और UPI ऐप। इसे दोबारा कभी न इस्तेमाल करें।';

  @override
  String get leakCleanTitle => 'जाने-माने लीक में नहीं मिला';

  @override
  String get leakCleanBody =>
      'अच्छा है। फिर भी हर ज़रूरी खाते के लिए अलग पासवर्ड रखें।';

  @override
  String get leakUnknownTitle => 'अभी जाँच नहीं हो सकी';

  @override
  String get leakUnknownBody => 'इंटरनेट जाँचें और फिर कोशिश करें।';

  @override
  String get leakPrivacy =>
      'कैसे काम करता है: पासवर्ड आपके फ़ोन पर ही एक कोड में बदला जाता है और उस कोड के सिर्फ़ पहले 5 अक्षर Have I Been Pwned को भेजे जाते हैं - पासवर्ड कभी नहीं।';

  @override
  String get authPwMatch => 'दोनों पासवर्ड एक जैसे हैं';

  @override
  String get authPwMismatch =>
      'पासवर्ड मेल नहीं खाते - एक ही पासवर्ड दो बार लिखें';

  @override
  String get authShowPassword => 'पासवर्ड दिखाएँ';

  @override
  String get authHidePassword => 'पासवर्ड छिपाएँ';

  @override
  String authResetSent(String email) {
    return 'हमने $email पर पासवर्ड बदलने का लिंक भेजा है।';
  }

  @override
  String get authEnterEmailFirst => 'पहले अपना ईमेल पता लिखें';

  @override
  String get authGoogle => 'Google से आगे बढ़ें';

  @override
  String get authSignedInElsewhere =>
      'आपका खाता किसी दूसरे फ़ोन पर साइन इन हुआ, इसलिए यहाँ FraudShield से साइन आउट हो गया। FraudShield एक समय में एक ही फ़ोन पर चलता है - इस फ़ोन को सुरक्षित रखने के लिए फिर से साइन इन करें।';

  @override
  String get authOr => 'या';

  @override
  String get authGoogleNotSetUp =>
      'Google से लॉगिन अभी उपलब्ध नहीं है। कृपया ईमेल और पासवर्ड से लॉगिन करें।';

  @override
  String get authVerifyTitle => 'अपना ईमेल पक्का करें';

  @override
  String authVerifyBody(String email) {
    return 'हमने $email पर एक लिंक भेजा है। उसे खोलें, फिर वापस आकर \"मैंने पक्का कर दिया\" दबाएँ।';
  }

  @override
  String get authCheckSpam => 'नहीं मिला? स्पैम या प्रमोशन फ़ोल्डर देखें।';

  @override
  String get authResend => 'ईमेल फिर से भेजें';

  @override
  String get authResent => 'ईमेल फिर से भेज दिया।';

  @override
  String get authVerifiedBtn => 'मैंने पक्का कर दिया';

  @override
  String get authNotYet => 'अभी पक्का नहीं हुआ - पहले ईमेल का लिंक खोलें।';

  @override
  String get authOtherAccount => 'दूसरा खाता इस्तेमाल करें';

  @override
  String get authEmailInvalid => 'सही ईमेल पता लिखें, जैसे name@example.com';

  @override
  String get authPw8 => 'कम से कम 8 अक्षर रखें';

  @override
  String get authPwMax => 'ज़्यादा से ज़्यादा 72 अक्षर रखें';

  @override
  String get authPwMix => 'अक्षर और अंक दोनों रखें';

  @override
  String get authPwCommon => 'यह पासवर्ड बहुत आम है - कोई दूसरा चुनें';

  @override
  String get authPwName => 'पासवर्ड में अपने ईमेल का नाम न रखें';

  @override
  String authStrength(String level) {
    return 'पासवर्ड की मज़बूती: $level';
  }

  @override
  String get authWeak => 'कमज़ोर';

  @override
  String get authFair => 'ठीक';

  @override
  String get authGood => 'अच्छा';

  @override
  String get authStrong => 'मज़बूत';

  @override
  String get authTooMany =>
      'बहुत ज़्यादा कोशिशें। कुछ मिनट रुककर फिर कोशिश करें।';

  @override
  String get authFailed => 'लॉगिन नहीं हुआ। कृपया फिर कोशिश करें।';

  @override
  String get secFwdChecking => 'आपके नेटवर्क से पूछ रहे हैं...';

  @override
  String get secFwdOn =>
      'फ़ॉरवर्डिंग चालू है - कॉल या SMS किसी और नंबर पर जा रहे हैं';

  @override
  String get secFwdAllOff =>
      'आपका नेटवर्क बताता है कि कुछ भी फ़ॉरवर्ड नहीं हो रहा';

  @override
  String get secFwdUnreadable =>
      'नेटवर्क का जवाब पढ़ा नहीं जा सका - नीचे के बटन इस्तेमाल करें';

  @override
  String get secFwdRefusedTitle => 'आपके नेटवर्क ने यह अनुरोध मना कर दिया';

  @override
  String get secFwdRefusedBody =>
      'कुछ नेटवर्क (अक्सर 4G पर Vi और Jio) \"Unexpected response from network\" जवाब देते हैं। यह करें:\n1. मोबाइल डेटा चालू करें और फिर कोशिश करें।\n2. सेटिंग > SIM > Preferred network type: 2G वाला विकल्प चुनें, फिर कोशिश करें।\n3. फिर भी न हो तो अपने ऑपरेटर को कॉल करें (Vi 199, Jio 198, Airtel 121) और कहें: \"मेरे नंबर पर सारी कॉल और SMS फ़ॉरवर्डिंग बंद कर दीजिए।\"';

  @override
  String get secFwdForwarded => 'फ़ॉरवर्ड';

  @override
  String get secFwdNotForwarded => 'फ़ॉरवर्ड नहीं';

  @override
  String get secFwdRecheck => 'फिर जाँचें';

  @override
  String get secFwdTurnOff => 'सारी फ़ॉरवर्डिंग बंद करें';

  @override
  String get secFwdOffTitle => 'सारी फ़ॉरवर्डिंग बंद करें?';

  @override
  String get secFwdOffBody =>
      'FraudShield आपके नेटवर्क से सारी कॉल और SMS फ़ॉरवर्डिंग बंद करने को कहेगा। इससे वॉइसमेल की फ़ॉरवर्डिंग भी हट जाएगी (अगर आप इस्तेमाल करते हैं) - बाद में फिर चालू कर सकते हैं।';

  @override
  String get secFwdOffConfirm => 'बंद करें';

  @override
  String get gaTitle => 'परिवार के लिए अपने-आप अलर्ट';

  @override
  String get gaIntro =>
      'जब FraudShield कोई स्कैम रोकता है, तो आपके परिवार को अपने-आप अलर्ट मिल सकता है - सिर्फ़ कौन और कब, कभी मैसेज, लिंक या नंबर नहीं।';

  @override
  String get gaGetMyAlerts => 'परिवार के सदस्य को मेरे अलर्ट मिलें';

  @override
  String get gaGetMyAlertsBody =>
      'एक कोड बनाएँ और उन्हें दें (3 लोग तक)। वे इसे अपने FraudShield में डालें।';

  @override
  String get gaMyName => 'आपका नाम, जैसा उन्हें दिखेगा';

  @override
  String get gaMyNameHint => 'जैसे पापा, माँ, आशा';

  @override
  String get gaMakeCode => 'कोड बनाएँ';

  @override
  String get gaCodeIs => 'परिवार के सदस्य के लिए कोड:';

  @override
  String get gaCodeValid => 'एक बार, 24 घंटे तक चलता है';

  @override
  String get gaShare => 'कोड भेजें';

  @override
  String gaShareText(String code) {
    return 'कृपया FraudShield में मेरी सुरक्षा करें: FraudShield > स्कैम सहायता > परिवार गार्डियन > परिवार के सदस्य की सुरक्षा करें खोलें और यह कोड डालें: $code';
  }

  @override
  String get gaProtectSomeone => 'परिवार के सदस्य की सुरक्षा करें';

  @override
  String get gaProtectSomeoneBody =>
      'उनका बनाया कोड डालें। जब भी FraudShield उनके फ़ोन पर स्कैम रोकेगा, आपको अलर्ट मिलेगा।';

  @override
  String get gaEnterCode => 'उनका 8 अक्षर का कोड';

  @override
  String get gaAccept => 'सुरक्षा शुरू करें';

  @override
  String gaYouProtect(String name) {
    return 'आप $name की सुरक्षा करते हैं';
  }

  @override
  String get gaRemove => 'यह जुड़ाव हटाएँ';

  @override
  String get gaCodeNotFound =>
      'यह कोड गलत है या इसकी समय-सीमा खत्म हो गई - उनसे नया बनवाएँ।';

  @override
  String get gaLimit => 'पहले से 3 गार्डियन हैं (या पहले से जुड़े हैं)';

  @override
  String get gaBadInput =>
      'कृपया नाम या कोड जाँचें (आप अपना कोड इस्तेमाल नहीं कर सकते)।';

  @override
  String get permNameCallCut => 'स्कैम कॉल अपने-आप काटें';

  @override
  String get permWhyCallCut =>
      'अनसेव नंबर की कॉल में स्कैम का संकेत दिखे (OTP आए, स्क्रीन-शेयरिंग ऐप खुले) तो FraudShield कॉल काट सकता है। सेव संपर्क कभी नहीं कटते।';

  @override
  String get csTitle => 'कॉल शील्ड - स्कैम कॉल काटें';

  @override
  String get csIntro =>
      'अनसेव नंबर की कॉल स्कैम बनने लगे तो FraudShield आपके लिए कॉल काट देता है। सेव संपर्क कभी नहीं कटते।';

  @override
  String get csOtp => 'कॉल के दौरान OTP आए';

  @override
  String get csOtpBody =>
      'अनसेव नंबर से बात करते समय बैंक का कोड आए: कॉल तुरंत कट जाएगी।';

  @override
  String get csRemote => 'कॉल के दौरान स्क्रीन-शेयरिंग ऐप खुले';

  @override
  String get csRemoteBody =>
      'अनसेव नंबर से बात करते समय AnyDesk, TeamViewer जैसे ऐप खुलें: कॉल कट जाएगी।';

  @override
  String get csVideo => 'अनजान वीडियो कॉल मना करें';

  @override
  String get csVideoBody =>
      'अनसेव नंबर से WhatsApp, Telegram, Signal, Skype, IMO, Botim वीडियो कॉल मना होंगी - \"पुलिस\" वीडियो कॉल स्कैम होती है।';

  @override
  String get csAllVoip => 'सभी अनजान इंटरनेट कॉल मना करें';

  @override
  String get csAllVoipBody =>
      'अनसेव नंबर की हर WhatsApp / Telegram / Signal कॉल (वॉइस और वीडियो) मना होगी। सेव किए संपर्क कभी नहीं। नए नंबरों से कॉल की उम्मीद हो (डिलीवरी, नए संपर्क) तो बंद करें।';

  @override
  String get csSettingsSub =>
      'स्कैम कॉल काटें · चेतावनी स्क्रीन · बोलकर सुनाएँ';

  @override
  String get csLoadFailed =>
      'सेटिंग लोड नहीं हो सकी - फिर कोशिश करने के लिए दबाएँ';

  @override
  String get csShowWarning => 'स्कैम कॉल कटने के बाद चेतावनी दिखाएँ';

  @override
  String get csShowWarningBody =>
      'लाल STOP स्क्रीन खुलेगी और आगे क्या करें बताएगी। बंद: कॉल फिर भी कटेगी और खतरों के इतिहास में सेव होगी, सिर्फ़ छोटा नोटिफ़िकेशन रहेगा।';

  @override
  String get csSpeakWarning => 'चेतावनी बोलकर सुनाएँ';

  @override
  String get csSpeakWarningBody =>
      'फ़ोन STOP चेतावनी बोलकर सुनाएगा। शुरू में बंद - चेतावनी चुपचाप दिखेगी।';

  @override
  String get csBankWarn =>
      'अनजान कॉल के दौरान बैंक ऐप खुले: आपको चेतावनी मिलेगी, कॉल नहीं कटेगी।';

  @override
  String get csBank => 'कॉल के दौरान बैंक या UPI ऐप खुले';

  @override
  String get csBankBody =>
      'अनसेव नंबर से बात करते समय (फ़ोन या WhatsApp कॉल) PhonePe, Google Pay, Paytm, आपका बैंक ऐप ... खुले: कॉल कट जाएगी। सिर्फ़ चेतावनी चाहिए तो बंद करें।';

  @override
  String get csNeedEndCalls =>
      'अनुमतियाँ पेज पर \"स्कैम कॉल अपने-आप काटें\" की अनुमति दें';

  @override
  String get csNeedContacts =>
      'संपर्क और कॉल लॉग की अनुमति दें, ताकि सेव संपर्क पहचाने जाएँ (तब तक कोई सामान्य कॉल नहीं कटेगी)';

  @override
  String get csNeedNotif => 'नोटिफ़िकेशन एक्सेस दें (OTP और चैट-ऐप कॉल)';

  @override
  String get csNeedUsage =>
      'उपयोग एक्सेस दें (स्क्रीन-शेयरिंग ऐप खुलना देखने के लिए)';

  @override
  String get csHonest =>
      'FraudShield कभी कॉल नहीं सुनता - Android पर कोई ऐप नहीं सुन सकता। यह वही देखता है जो फ़ोन दिखाता है: कोड आना, ऐप खुलना, कौन कॉल कर रहा है।';

  @override
  String get csEndedHeadline => 'आपकी सुरक्षा के लिए FraudShield ने कॉल काट दी';

  @override
  String get csArrestHeadline => 'पुलिस कभी वीडियो कॉल पर गिरफ्तार नहीं करती';

  @override
  String get csArrestStep1 =>
      'पुलिस, सीबीआई, ईडी या कस्टम कभी वीडियो कॉल पर पूछताछ या गिरफ्तारी नहीं करते - यह धोखा है';

  @override
  String get csArrestStep2 =>
      'कोई जुर्माना, जमा राशि या \"वेरिफ़िकेशन\" पैसा न भेजें';

  @override
  String get csArrestStep3 => 'कॉल पर न रहें, कैमरा चालू न रखें';

  @override
  String get csOtpStep1 =>
      'OTP कभी किसी को न बताएँ - न बैंक को, न पुलिस को, न कॉल पर किसी को';

  @override
  String get csRemoteStep1 =>
      'स्क्रीन-शेयरिंग ऐप (AnyDesk, TeamViewer...) बंद करें और अनइंस्टॉल करें';

  @override
  String get qrOtherAppTitle =>
      'यह QR कोई दूसरा ऐप या सेटिंग खोलता है - इसे न खोलें';

  @override
  String get qrOtherAppBody =>
      'यह भुगतान नहीं है और वेब पेज भी नहीं। ऐसे कोड ऐप इंस्टॉल कर सकते हैं, नंबर पर कॉल / मैसेज कर सकते हैं या Wi-Fi बदल सकते हैं। जब तक पता न हो किसने बनाया, न खोलें।';

  @override
  String get qrTooLongTitle => 'भुगतान के लिए बहुत लंबा - संदिग्ध';

  @override
  String get qrTooLongBody =>
      'यह कोड किसी असली भुगतान QR से बहुत लंबा है। इससे भुगतान न करें।';

  @override
  String weekSitesAtLeast(int n) {
    return 'कम से कम $n नकली साइटें रोकी गईं (फ़ोन आखिरी 50 रखता है)';
  }

  @override
  String weekMalware(int n) {
    return 'मैलवेयर साइटों से $n कनेक्शन रोके गए';
  }

  @override
  String get msgTextCheckTitle => 'मैसेज के शब्दों में ठगी जाँचें';

  @override
  String get msgTextCheckBody =>
      'WhatsApp, Telegram, SMS और दूसरे चैट ऐप: नए मैसेज के शब्द FraudShield का मॉडल आपके फ़ोन पर ही जाँचता है। मैसेज कहीं नहीं भेजा जाता। नीचे बंद किए गए ऐप छोड़ दिए जाते हैं।';

  @override
  String get msgTextCheckSwitch => 'ठगी वाले मैसेज पर चेतावनी दें';

  @override
  String get inboxWhyScamMessage =>
      'चैट ऐप या SMS का नया मैसेज जानी-पहचानी ठगी जैसा है (जैसे KYC बंद, इनाम, पार्सल, नौकरी या रिफ़ंड वाला मैसेज)। FraudShield के मॉडल ने शब्द आपके फ़ोन पर ही जाँचे।';

  @override
  String get inboxTodoScamMessage =>
      'इसका जवाब न दें, लिंक न खोलें, पैसे या कोई कोड न दें। अगर यह आपका बैंक या कोई कंपनी होने का दावा करे, तो कार्ड पर छपे नंबर या उनकी आधिकारिक वेबसाइट से संपर्क करें। भेजने वाले को ब्लॉक और रिपोर्ट करें।';

  @override
  String get blockedNoInternet =>
      'FraudShield ने रोका - आपके फ़ोन पर इस साइट के लिए इंटरनेट बंद है';

  @override
  String get termsOfUse => 'उपयोग की शर्तें';

  @override
  String get readTermsOfUse => 'उपयोग की शर्तें पढ़ें';

  @override
  String get consentAgreeNote =>
      '\"सहमत हूँ और आगे बढ़ें\" दबाकर आप FraudShield की उपयोग की शर्तें और गोपनीयता नीति स्वीकार करते हैं। आपकी उम्र 18 वर्ष या उससे अधिक होनी चाहिए।';

  @override
  String get openSourceLicences => 'ओपन-सोर्स लाइसेंस';

  @override
  String get blockStatsLatest => 'हाल में रोके गए';

  @override
  String get blockStatsSeeAll => 'हर रोक देखें';

  @override
  String get permAllowAll => 'सभी अनुमति दें';

  @override
  String get permAllowAllHint =>
      'एक टैप: FraudShield हर सेटिंग बारी-बारी से खोलेगा। बस \"Allow\" दबाएँ या FraudShield चालू करें और वापस आएँ - अगली सेटिंग अपने आप खुलेगी।';

  @override
  String permStep(int step, int total, String name) {
    return 'चरण $step / $total: $name - \"Allow\" दबाएँ या FraudShield चालू करें, फिर वापस आएँ';
  }

  @override
  String permDidYou(String name) {
    return 'क्या आपने \"$name\" चालू किया?';
  }

  @override
  String get permYesDone => 'हाँ, कर दिया';

  @override
  String get permNotNow => 'अभी नहीं';

  @override
  String get permGuidedFinished =>
      'हो गया। जो छूट गया वह नीचे सूची में है - कभी भी दबाएँ।';

  @override
  String get permSheetTitle => 'FraudShield की सुरक्षा चालू करें';

  @override
  String get permSheetIntro =>
      'जिन पर टिक है वे एक-एक करके चालू होंगे। कुछ स्विच Android सिर्फ़ आपको चालू करने देता है - FraudShield हर पेज आपके लिए खोल देगा।';

  @override
  String get permSheetPopup => 'छोटा पॉप-अप: Allow दबाएँ';

  @override
  String get permSheetSettings => 'सेटिंग पेज खुलेगा: FraudShield चालू करें';

  @override
  String permSheetAllow(int n) {
    return 'अनुमति दें ($n)';
  }

  @override
  String get trustLinksTitle => 'संदिग्ध लिंक';

  @override
  String get trustLinksBody =>
      'जानी-पहचानी नकली साइटें (जैसे नकली बैंक पेज) हमेशा रोकी जाती हैं। ये विकल्प सिर्फ़ उन लिंक के लिए हैं जिन्हें FraudShield संदिग्ध पाता है।';

  @override
  String get trustOpenSwitch => 'चेतावनी के बाद संदिग्ध लिंक खोलने दें';

  @override
  String get trustOpenOn =>
      'चालू: अलर्ट फिर भी आएगा। लिंक दबाने पर चेतावनी में \"फिर भी खोलें\" दिखेगा - पुष्टि करने पर वह खुलेगा।';

  @override
  String get trustOpenOff => 'बंद: संदिग्ध लिंक रोके जाते हैं और नहीं खुलते।';

  @override
  String get trustChatsTitle => 'भरोसेमंद चैट';

  @override
  String get trustChatsBody =>
      'इन चैट से आए लिंक और फ़ाइलें (PDF, दस्तावेज़, APK) नहीं रोकी जाएँगी: संदिग्ध लिंक सामान्य रूप से खुलेंगे और फ़ाइलें जहाँ हैं वहीं रहेंगी। सिर्फ़ जानी-पहचानी नकली साइट या जाना-पहचाना मैलवेयर फिर भी रोका जाएगा - दोस्त का हैक हुआ खाता एक आम चाल है। WhatsApp: फ़ोन नंबर। Telegram और बाकी: चैट या चैनल का नाम, जैसा दिखता है (Telegram दूसरे ऐप को यूज़र ID नहीं देता)। नाम कोई भी कॉपी कर सकता है, इसलिए नंबर बेहतर है।';

  @override
  String get trustChatApp => 'ऐप';

  @override
  String get trustChatId => 'फ़ोन नंबर या चैट का नाम';

  @override
  String get trustChatAdd => 'भरोसेमंद चैट जोड़ें';

  @override
  String trustChatRemove(String name) {
    return '$name हटाएँ';
  }

  @override
  String get trustChatEmpty => 'फ़ोन नंबर या चैट का नाम लिखें';

  @override
  String get trustChatHacked =>
      'यह आपकी भरोसेमंद चैट से आया - हो सकता है वह खाता हैक हो गया हो।';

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
  String get trustAppAny => 'कोई भी ऐप';

  @override
  String get trustRecentTitle => 'हाल में दिखी चैट - भरोसा करने के लिए दबाएँ';

  @override
  String trustListTitle(int n) {
    return 'भरोसेमंद ($n) - उस चैट की जाँच फिर शुरू करने के लिए ✕ दबाएँ';
  }

  @override
  String get ltGuideTitle => 'लिंक सुरक्षा कैसे काम करती है';

  @override
  String get ltGuide1 =>
      'WhatsApp, Telegram, SMS और दूसरे ऐप में आने वाला हर लिंक FraudShield जाँचता है।';

  @override
  String get ltGuide2 =>
      'जानी-पहचानी नकली साइटें (नकली बैंक या KYC पेज) हमेशा रोकी जाती हैं - हर ब्राउज़र और ऐप में।';

  @override
  String get ltGuide3 =>
      'संदिग्ध लिंक रोके जाते हैं। आप चाहें तो वे चेतावनी के बाद खुल सकते हैं - नीचे आप चुनें।';

  @override
  String get ltGuide4 =>
      'भरोसेमंद चैट: यहाँ जोड़े गए परिवार और दोस्तों के लिंक और फ़ाइलें नहीं रोकी जातीं।';

  @override
  String get ltNoAccessTitle => 'लिंक जाँच बंद है';

  @override
  String get ltNoAccessBody =>
      'आपकी चैट के लिंक देखने के लिए FraudShield को सूचना की अनुमति चाहिए।';

  @override
  String get ltNoAccessAction => 'चालू करें';

  @override
  String get ltTileTitle => 'भरोसेमंद चैट और संदिग्ध लिंक';

  @override
  String ltTileBlocked(int n) {
    return '$n भरोसेमंद चैट · संदिग्ध लिंक रोके जाते हैं';
  }

  @override
  String ltTileOpen(int n) {
    return '$n भरोसेमंद चैट · संदिग्ध लिंक चेतावनी के बाद खुलते हैं';
  }

  @override
  String get inboxWhySuspiciousSite =>
      'FraudShield को इस लिंक या साइट में धोखे के संकेत मिले (जैसे नया या जोखिम वाला वेब पता), इसलिए सुरक्षा के लिए इसे रोका गया। यह जानी-पहचानी नकली साइटों की सूची में नहीं है।';

  @override
  String get inboxTodoSuspiciousSite =>
      'तभी खोलें जब आप भेजने वाले को जानते हों। लिंक सुरक्षा में आप ऐसे लिंक चेतावनी के बाद खोलने दे सकते हैं, या उस चैट पर भरोसा कर सकते हैं। वहाँ कभी पासवर्ड, OTP, PIN या कार्ड जानकारी न डालें।';
}
