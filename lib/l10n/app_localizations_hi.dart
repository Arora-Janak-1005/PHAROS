// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get cancel => 'रद्द करें';

  @override
  String get statusEnabled => 'चालू';

  @override
  String get statusDisabled => 'बंद';

  @override
  String get drawerActive => 'स्थिति: सक्रिय';

  @override
  String get drawerProfile => 'प्रोफ़ाइल';

  @override
  String get drawerPreferences => 'सेटिंग्स';

  @override
  String get drawerSetup => 'सेटअप चेकलिस्ट';

  @override
  String get drawerCaptureLab => 'कैप्चर लैब';

  @override
  String get drawerContact => 'हमसे संपर्क करें';

  @override
  String get drawerCredits => 'क्रेडिट्स';

  @override
  String get drawerSignOut => 'साइन आउट';

  @override
  String get authSubtitleLogin => 'जारी रखने के लिए पहचान करें';

  @override
  String get authSubtitleSignup => 'नया एजेंट पंजीकृत करें';

  @override
  String get authSubtitleReset => 'इस SIM नंबर के लिए नया पासवर्ड सेट करें';

  @override
  String get authName => 'आपका नाम';

  @override
  String get authMobile => 'मोबाइल नंबर (आपके SIM से)';

  @override
  String get authMobileChoose => 'मोबाइल नंबर (SIM चुनें)';

  @override
  String get authReading => 'इस फ़ोन के SIM पढ़े जा रहे हैं...';

  @override
  String get authNoNumber => 'कोई नंबर उपलब्ध नहीं';

  @override
  String get authRecheck => 'SIM फिर से जाँचें';

  @override
  String authSimHelper(int slot, String carrier) {
    return 'SIM $slot - $carrier';
  }

  @override
  String authSimHelperPlain(int slot) {
    return 'SIM $slot';
  }

  @override
  String authSimItem(int slot, String number) {
    return 'SIM $slot: $number';
  }

  @override
  String get authPassword => 'पासवर्ड';

  @override
  String get authNewPassword => 'नया पासवर्ड';

  @override
  String get authSubmit => 'जमा करें';

  @override
  String get authCreate => 'खाता बनाएँ';

  @override
  String get authSetNew => 'नया पासवर्ड सेट करें';

  @override
  String get authToSignup => 'कोई सक्रिय उपयोगकर्ता नहीं? यहाँ साइन अप करें।';

  @override
  String get authToLogin => 'पहले से उपयोगकर्ता हैं? यहाँ लॉग इन करें।';

  @override
  String get authBackToLogin => 'लॉग इन पर वापस जाएँ।';

  @override
  String get authForgot => 'पासवर्ड भूल गए? इस SIM नंबर के लिए नया सेट करें';

  @override
  String get authNameRequired => 'कृपया अपना नाम डालें';

  @override
  String get authNameLong => 'नाम 30 अक्षरों या उससे कम का होना चाहिए';

  @override
  String get authPassRequired => 'कृपया पासवर्ड डालें';

  @override
  String get authPassShort => 'पासवर्ड कम से कम 8 अक्षरों का होना चाहिए';

  @override
  String get authNoSim => 'इस फ़ोन में कोई SIM कार्ड नहीं मिला।';

  @override
  String get authSimHidden =>
      'इस फ़ोन का SIM अपना मोबाइल नंबर साझा नहीं करता, इसलिए PHAROS इससे साइन इन नहीं करा सकता।';

  @override
  String get authSimDenied =>
      'आपके SIM का नंबर पढ़ने के लिए PHAROS को फ़ोन की अनुमति चाहिए। अनुमति दें और फिर जाँचें।';

  @override
  String get authSimBlocked =>
      'फ़ोन की अनुमति बंद की हुई है। सेटिंग्स > ऐप्स > PHAROS > अनुमतियाँ में इसे चालू करें, फिर जाँचें।';

  @override
  String authSimReadFail(String error) {
    return 'SIM पढ़े नहीं जा सके: $error';
  }

  @override
  String get authPickSim =>
      'उपयोग के लिए कोई SIM नंबर नहीं है। मोबाइल नंबर के नीचे का संदेश देखें।';

  @override
  String get authNoAccount =>
      'इस नंबर का अभी कोई खाता नहीं है। पहले यहाँ साइन अप पर टैप करें।';

  @override
  String get authWrongPass => 'इस नंबर के लिए पासवर्ड गलत है।';

  @override
  String get authExists =>
      'इस नंबर का खाता पहले से मौजूद है। लॉग इन करें, या पासवर्ड भूल गए का उपयोग करें।';

  @override
  String get authPassChanged => 'पासवर्ड बदल गया। नए पासवर्ड से लॉग इन करें।';

  @override
  String get authLoginOk => 'लॉग इन सफल रहा!';

  @override
  String get authSignupOk => 'साइन अप सफल रहा!';

  @override
  String get homeIntro1 =>
      'PHAROS एक उन्नत साइबर सुरक्षा ऐप है, जो रियल-टाइम माइक्रोफ़ोन निगरानी के ज़रिए वॉइस फ़िशिंग और डीपफ़ेक आवाज़ों का पता लगाता है।';

  @override
  String get homeIntro2 =>
      'यह चालू कॉल के दौरान लगातार ऑडियो कैप्चर करने के लिए बैकग्राउंड में चलने वाले इंजन का उपयोग करता है, ताकि आवाज़ के डेटा को सुरक्षित रूप से पैक और विश्लेषित किया जा सके।';

  @override
  String get homeOpenDashboard => 'डैशबोर्ड खोलें';

  @override
  String homeSetup(int done, int total) {
    return 'सेटअप चेकलिस्ट  $done/$total';
  }

  @override
  String get protChecking => 'सुरक्षा की जाँच हो रही है...';

  @override
  String get protOk => 'सुरक्षित';

  @override
  String get protOkSub => 'बात करते समय कॉल की जाँच होती है। इंजन ऑनलाइन है।';

  @override
  String get protLimited => 'सुरक्षा सीमित है';

  @override
  String get protBad => 'सुरक्षित नहीं';

  @override
  String get issueMic =>
      'माइक्रोफ़ोन की अनुमति नहीं है, इसलिए PHAROS कॉल नहीं सुन सकता।';

  @override
  String get issueService => 'PHAROS की सुनने वाली सेवा चल नहीं रही।';

  @override
  String get issueEngineOff =>
      'इंजन स्विच बंद है, इसलिए कॉल की स्कैम के लिए जाँच नहीं होती।';

  @override
  String get issueEngineUnset => 'इंजन का पता या एक्सेस टोकन नहीं डाला गया है।';

  @override
  String get issueEngineDown =>
      'इंजन तक नहीं पहुँच पा रहे, इसलिए कॉल की जाँच नहीं होगी।';

  @override
  String get issueNotif =>
      'नोटिफ़िकेशन बंद हैं, इसलिए स्कैम अलर्ट स्क्रीन पर नहीं दिखेंगे (वाइब्रेशन फिर भी होगा)।';

  @override
  String get issueNotPriv =>
      'यह फ़ोन कॉल-ऑडियो कैप्चर के लिए सेट नहीं है, इसलिए PHAROS सिर्फ़ माइक्रोफ़ोन (स्पीकरफ़ोन) से सुन सकता है।';

  @override
  String get fixAllowMic => 'माइक्रोफ़ोन की अनुमति दें';

  @override
  String get fixStart => 'सुनना शुरू करें';

  @override
  String get fixTurnOn => 'चालू करें';

  @override
  String get fixSetEngine => 'इंजन सेट करें';

  @override
  String get fixRetry => 'फिर से जाँचें';

  @override
  String get fixAllowNotif => 'नोटिफ़िकेशन की अनुमति दें';

  @override
  String get protDetails => 'सेटअप चेकलिस्ट खोलें';

  @override
  String get consentTitle => 'कॉल का ऑडियो इंजन को भेजें?';

  @override
  String get consentBody =>
      'कॉल चलने के दौरान उसकी आवाज़ (सामने वाले की और आपकी) आपके तय किए इंजन पते पर भेजी जाती है, ताकि स्कैम की जाँच हो सके। इसे सिर्फ़ अपने नियंत्रण वाले सर्वर के लिए और सिर्फ़ उन कॉल के लिए चालू करें जिनकी जाँच की आपको अनुमति है।';

  @override
  String get consentTurnOn => 'चालू करें';

  @override
  String get setupTitle => 'सेटअप';

  @override
  String setupWelcome(String name) {
    return 'स्वागत है, $name';
  }

  @override
  String get setupIntro =>
      'आइए सुनिश्चित करें कि PHAROS आपकी कॉल की सुरक्षा कर सके। नीचे हर चरण बताता है कि वह पूरा हुआ या नहीं, और एक टैप में उसे ठीक भी करता है।';

  @override
  String get setupHowTitle => 'PHAROS आपकी सुरक्षा कैसे करता है';

  @override
  String get setupHow1 => 'यह सिर्फ़ तब सुनता है जब कोई कॉल चल रही हो।';

  @override
  String get setupHow2 =>
      'कॉल की आवाज़ सुरक्षित (https) कनेक्शन से आपके PHAROS इंजन तक जाती है, जो स्कैम के तरीक़ों की जाँच करता है और उसे सहेजता नहीं है। आपका नाम, आपका नंबर और कॉल करने वाले का नंबर कभी नहीं भेजा जाता।';

  @override
  String get setupHow3 =>
      'अगर कोई कॉल स्कैम जैसी लगे तो आपको तुरंत नोटिफ़िकेशन और वाइब्रेशन मिलता है, कारण के साथ।';

  @override
  String get setupHow4 =>
      'कॉल के बाद आप PHAROS को बता सकते हैं कि वह सही था या नहीं। आप सेटिंग्स में कभी भी इंजन बंद कर सकते हैं।';

  @override
  String get setupSteps => 'आपकी चेकलिस्ट';

  @override
  String get stepMic => 'माइक्रोफ़ोन';

  @override
  String get stepMicSub =>
      'PHAROS को कॉल सुनने देता है। यह सिर्फ़ चालू कॉल के दौरान सुनता है।';

  @override
  String get stepNotif => 'नोटिफ़िकेशन';

  @override
  String get stepNotifSub =>
      'कॉल के दौरान स्कैम अलर्ट को स्क्रीन पर दिखने देता है।';

  @override
  String get stepPhone => 'फ़ोन और SIM नंबर';

  @override
  String get stepPhoneSub =>
      'सिर्फ़ साइन-इन पर आपका SIM नंबर दिखाने के लिए। यह इस फ़ोन से बाहर कभी नहीं जाता।';

  @override
  String get stepBattery => 'बैकग्राउंड में चलना';

  @override
  String get stepBatterySub =>
      'फ़ोन को कॉल के दौरान PHAROS को सुलाने से रोकता है।';

  @override
  String get stepPriv => 'कॉल-ऑडियो कैप्चर';

  @override
  String get stepPrivOk =>
      'यह फ़ोन PHAROS को कॉल के दोनों तरफ़ की आवाज़ सुनने देता है।';

  @override
  String get stepPrivNo =>
      'यह फ़ोन इसके लिए सेट नहीं है: PHAROS सिर्फ़ माइक्रोफ़ोन से सुनता है (स्पीकरफ़ोन इस्तेमाल करें)।';

  @override
  String get stepEngine => 'इंजन का पता और टोकन';

  @override
  String get stepEngineUnset =>
      'अभी सेट नहीं है। आपको दिया गया पता और टोकन डालें।';

  @override
  String get stepEngineTesting => 'कनेक्शन जाँचा जा रहा है...';

  @override
  String get stepSwitch => 'कॉल का ऑडियो इंजन को भेजें';

  @override
  String get stepSwitchSub =>
      'स्कैम की पहचान के लिए ज़रूरी है। पहले आपकी सहमति माँगता है।';

  @override
  String get stepDone => 'हो गया';

  @override
  String get stepFix => 'ठीक करें';

  @override
  String get stepOpenPrefs => 'सेटिंग्स खोलें';

  @override
  String get stepTest => 'जाँचें';

  @override
  String get setupAllSet => 'सब तैयार है। PHAROS आपकी कॉल की जाँच करेगा।';

  @override
  String get setupHelp => 'कोई सवाल या समस्या? हमसे संपर्क करें';

  @override
  String get contactTitle => 'संपर्क करें';

  @override
  String get contactIntro =>
      'हमें अपना सवाल, समस्या या सुझाव भेजें। यह हमें SMS के रूप में मिलता है।';

  @override
  String get contactType => 'यह किस बारे में है?';

  @override
  String get contactQuestion => 'सवाल';

  @override
  String get contactProblem => 'समस्या';

  @override
  String get contactSuggestion => 'सुझाव';

  @override
  String get contactOther => 'अन्य';

  @override
  String get contactMessage => 'आपका संदेश';

  @override
  String get contactHint => 'अपनी बात यहाँ लिखें';

  @override
  String get contactPreview => 'यह वह SMS है जो भेजा जाएगा:';

  @override
  String get contactSend => 'SMS के रूप में भेजें';

  @override
  String get contactNote =>
      'यह आपका मैसेज ऐप संदेश तैयार करके खोलता है। वहाँ भेजें पर टैप करें। सामान्य SMS शुल्क लगेगा।';

  @override
  String get contactEmpty => 'कृपया पहले अपना संदेश लिखें';

  @override
  String get contactShort => 'कृपया कम से कम 10 अक्षर लिखें';

  @override
  String contactFailed(String number) {
    return 'कोई मैसेज ऐप नहीं खुल सका। संदेश कॉपी हो गया है: इसे $number को SMS में चिपकाएँ।';
  }

  @override
  String get setTitle => 'सेटिंग्स';

  @override
  String get setLanguage => 'भाषा';

  @override
  String get setLanguageHint =>
      'ऐप, अलर्ट और नोटिफ़िकेशन में इस्तेमाल होती है।';

  @override
  String get setPermHeader => 'ऐप की अनुमतियाँ';

  @override
  String get setPermHint =>
      'सिस्टम सेटिंग्स खोलने के लिए किसी अनुमति पर टैप करें।';

  @override
  String get setMic => 'माइक्रोफ़ोन';

  @override
  String get setNotif => 'नोटिफ़िकेशन (अलर्ट)';

  @override
  String get setPriv => 'विशेष कैप्चर (कॉल ऑडियो)';

  @override
  String get setPrivOk => 'सिस्टम ऐप: कॉल-ऑडियो स्रोत मान्य';

  @override
  String get setPrivNo => 'सामान्य ऐप: सिर्फ़ माइक का विकल्प';

  @override
  String get setCapture => 'कैप्चर';

  @override
  String get setChunk => 'हिस्से की लंबाई';

  @override
  String get setChunkHint =>
      'ऑडियो को इतनी लंबाई के हिस्सों में काटकर AI इंजन को दिया जाता है। अगली कॉल से लागू होगा।';

  @override
  String get setSplit => 'कॉल करने वाले और मेरी आवाज़ को अलग रखें';

  @override
  String get setSplitHint =>
      'सेल्युलर कॉल: सामने वाला और आप अलग-अलग हिस्सों में पहुँचते हैं (विशेष इंस्टॉल चाहिए)। बंद = एक मिली-जुली ट्रैक।';

  @override
  String get setOverlap => 'हिस्सों के बीच 1 सेकंड का ओवरलैप';

  @override
  String get setOverlapHint => 'हिस्सों के किनारों पर शब्द कटने से रोकता है।';

  @override
  String get setKeep => 'हिस्से डिस्क पर रखें (डीबग)';

  @override
  String get setKeepHint =>
      'परीक्षण के लिए आख़िरी 100 हिस्से WAV के रूप में सहेजता है। डिफ़ॉल्ट रूप से बंद: कॉल का ऑडियो सहेजा नहीं जाता।';

  @override
  String get setEngine => 'AI इंजन';

  @override
  String get setSend => 'कॉल का ऑडियो इंजन को भेजें';

  @override
  String get setSendHint =>
      'डिफ़ॉल्ट रूप से बंद। स्कैम की पहचान के लिए ज़रूरी: ऑडियो इस फ़ोन से नीचे दिए सर्वर पर जाता है।';

  @override
  String get setAddress => 'इंजन का पता';

  @override
  String get setToken => 'एक्सेस टोकन';

  @override
  String get setTokenSaved => 'सहेजा हुआ - बदलने के लिए लिखें';

  @override
  String get setTokenHint => 'साझा गोपनीय कुंजी';

  @override
  String get setSave => 'सहेजें';

  @override
  String get setSaveTest => 'सहेजें और कनेक्शन जाँचें';

  @override
  String get setSaved =>
      'इंजन की सेटिंग्स सहेज ली गईं। अगली कॉल से लागू होंगी।';

  @override
  String get setCaptureLab => 'कैप्चर लैब';

  @override
  String setCaptureLabSub(String call, String voip) {
    return 'सेल्युलर: $call   VoIP: $voip';
  }

  @override
  String get dashCall => 'कॉल';

  @override
  String get dashCapture => 'रिकॉर्डिंग';

  @override
  String get dashService => 'सेवा';

  @override
  String get dashIdle => 'खाली';

  @override
  String get dashCellular => 'सेल्युलर';

  @override
  String get dashVoip => 'VoIP';

  @override
  String get dashManual => 'मैनुअल';

  @override
  String get dashRecording => 'रिकॉर्ड हो रहा';

  @override
  String get dashSleeping => 'इंतज़ार में';

  @override
  String get dashOn => 'चालू';

  @override
  String get dashOff => 'बंद';

  @override
  String get verdictScam => 'संभावित स्कैम';

  @override
  String get verdictWarn => 'संदिग्ध';

  @override
  String get verdictSafe => 'सुरक्षित लगती है';

  @override
  String get fbRealScam => 'असली स्कैम';

  @override
  String get fbFalseAlarm => 'झूठा अलार्म';

  @override
  String get fbThanks => 'धन्यवाद, दर्ज कर लिया।';

  @override
  String engineOnline(String sec) {
    return 'इंजन ऑनलाइन  $sec सेकंड';
  }

  @override
  String get engineUnreachable =>
      'इंजन तक नहीं पहुँच पा रहे: कॉल की जाँच नहीं हुई';

  @override
  String engineHeard(String text) {
    return 'सुना: $text';
  }

  @override
  String get metricSource => 'स्रोत';

  @override
  String get metricChunks => 'हिस्से';

  @override
  String get metricLevel => 'स्तर';

  @override
  String get metricSplit => 'अलग-अलग';

  @override
  String lastChunk(String info) {
    return 'आख़िरी हिस्सा: $info';
  }

  @override
  String get captureStart => 'कैप्चर शुरू करें (टेस्ट, माइक)';

  @override
  String get captureStop => 'कैप्चर रोकें (टेस्ट)';

  @override
  String get testWarning => 'टेस्ट चेतावनी';

  @override
  String get testScam => 'टेस्ट स्कैम';

  @override
  String get profileTitle => 'प्रोफ़ाइल';

  @override
  String get profileNoNumber => 'कोई नंबर नहीं दिया गया';

  @override
  String get creditsTitle => 'क्रेडिट्स';

  @override
  String get creditsMentor => 'मार्गदर्शक';

  @override
  String get creditsGuidance => 'सहयोग';

  @override
  String get creditsDevelopers => 'डेवलपर्स';

  @override
  String get adviceButton => 'अब क्या करें';

  @override
  String get adviceFollowUp => 'आपकी पिछली कॉल स्कैम जैसी लगी';

  @override
  String get adviceTitle => 'अगर यह स्कैम कॉल थी';

  @override
  String get adviceSub =>
      'PHAROS गलत भी हो सकता है, लेकिन इन कदमों में कोई नुकसान नहीं।';

  @override
  String get adviceAlways =>
      'अगर कॉल अभी चल रही है तो काट दें। जिस नंबर से कॉल आई उस पर वापस कॉल न करें।';

  @override
  String get adviceOtp =>
      'आपसे OTP, PIN या कार्ड की जानकारी माँगी गई। इन्हें कभी साझा न करें। अगर दे दी है तो तुरंत अपने बैंक को कार्ड पर छपे नंबर पर कॉल करें और कार्ड या खाता ब्लॉक करवाएँ।';

  @override
  String get adviceMoney =>
      'आपसे पैसे या फ़ीस माँगी गई। कुछ न भेजें। अगर भेज दिए हैं तो तुरंत 1930 पर कॉल करें: जितनी जल्दी शिकायत होगी, पैसे रोके जाने की उम्मीद उतनी ज़्यादा है।';

  @override
  String get adviceRemote =>
      'आपसे ऐप इंस्टॉल करने या स्क्रीन साझा करने को कहा गया। ऐसा न करें। अगर कर दिया है तो वह ऐप हटा दें, एयरप्लेन मोड चालू करें और किसी दूसरे फ़ोन से अपने बैंक को कॉल करें।';

  @override
  String get adviceThreat =>
      'पुलिस, अदालत, बैंक या सरकारी दफ़्तर फ़ोन पर गिरफ़्तारी या खाता बंद करने की धमकी नहीं देते और न ही लाइन पर बने रहने को कहते हैं।';

  @override
  String get adviceSecret =>
      'जो कॉल करने वाला बात छिपाने या फ़ोन न काटने को कहे, वह खतरे का संकेत है। अपने परिवार के किसी सदस्य या दोस्त को बताएँ कि क्या हुआ।';

  @override
  String get adviceAuthority =>
      'जाँचें कि वे जो बता रहे हैं वह सच है: उस संस्था को खुद उसके आधिकारिक नंबर पर कॉल करें, कॉल करने वाले के दिए नंबर पर नहीं।';

  @override
  String get adviceUrgent =>
      'तुरंत कदम उठाने का दबाव ठग इसलिए डालते हैं कि आप सोच न सकें। असली दफ़्तर आपको पहले जाँचने देता है।';

  @override
  String get adviceVoice =>
      'आवाज़ AI से बनी हो सकती है। भले ही वह किसी जानने वाले जैसी लगे, उस व्यक्ति को उसके अपने नंबर पर वापस कॉल करें।';

  @override
  String get adviceCall => '1930 पर कॉल करें (साइबर ठगी हेल्पलाइन)';

  @override
  String get adviceReport => 'cybercrime.gov.in पर शिकायत करें';

  @override
  String get adviceFailed =>
      'यह नहीं खुल सका। 1930 डायल करें या cybercrime.gov.in पर जाएँ।';

  @override
  String get adviceClose => 'बंद करें';

  @override
  String get authShowPass => 'पासवर्ड दिखाएँ';

  @override
  String get authHidePass => 'पासवर्ड छिपाएँ';

  @override
  String get profileChangeName => 'नाम बदलें';

  @override
  String get profileChangePass => 'पासवर्ड बदलें';

  @override
  String get profileCurrentPass => 'मौजूदा पासवर्ड';

  @override
  String get profileNameChanged => 'नाम बदल गया।';

  @override
  String get profilePassChanged => 'पासवर्ड बदल गया।';

  @override
  String get profileWrongCurrent => 'मौजूदा पासवर्ड गलत है।';
}
