// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Panjabi Punjabi (`pa`).
class AppLocalizationsPa extends AppLocalizations {
  AppLocalizationsPa([String locale = 'pa']) : super(locale);

  @override
  String get cancel => 'ਰੱਦ ਕਰੋ';

  @override
  String get statusEnabled => 'ਚਾਲੂ';

  @override
  String get statusDisabled => 'ਬੰਦ';

  @override
  String get drawerActive => 'ਸਥਿਤੀ: ਸਰਗਰਮ';

  @override
  String get drawerProfile => 'ਪ੍ਰੋਫ਼ਾਈਲ';

  @override
  String get drawerPreferences => 'ਸੈਟਿੰਗਾਂ';

  @override
  String get drawerSetup => 'ਸੈੱਟਅੱਪ ਚੈੱਕਲਿਸਟ';

  @override
  String get drawerCaptureLab => 'ਕੈਪਚਰ ਲੈਬ';

  @override
  String get drawerContact => 'ਸਾਡੇ ਨਾਲ ਸੰਪਰਕ ਕਰੋ';

  @override
  String get drawerCredits => 'ਕ੍ਰੈਡਿਟਸ';

  @override
  String get drawerSignOut => 'ਸਾਈਨ ਆਊਟ';

  @override
  String get authSubtitleLogin => 'ਜਾਰੀ ਰੱਖਣ ਲਈ ਪਛਾਣ ਕਰੋ';

  @override
  String get authSubtitleSignup => 'ਨਵਾਂ ਏਜੰਟ ਰਜਿਸਟਰ ਕਰੋ';

  @override
  String get authSubtitleReset => 'ਇਸ SIM ਨੰਬਰ ਲਈ ਨਵਾਂ ਪਾਸਵਰਡ ਸੈੱਟ ਕਰੋ';

  @override
  String get authName => 'ਤੁਹਾਡਾ ਨਾਮ';

  @override
  String get authMobile => 'ਮੋਬਾਈਲ ਨੰਬਰ (ਤੁਹਾਡੇ SIM ਤੋਂ)';

  @override
  String get authMobileChoose => 'ਮੋਬਾਈਲ ਨੰਬਰ (SIM ਚੁਣੋ)';

  @override
  String get authReading => 'ਇਸ ਫ਼ੋਨ ਦੇ SIM ਪੜ੍ਹੇ ਜਾ ਰਹੇ ਹਨ...';

  @override
  String get authNoNumber => 'ਕੋਈ ਨੰਬਰ ਉਪਲਬਧ ਨਹੀਂ';

  @override
  String get authRecheck => 'SIM ਦੁਬਾਰਾ ਜਾਂਚੋ';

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
  String get authPassword => 'ਪਾਸਵਰਡ';

  @override
  String get authNewPassword => 'ਨਵਾਂ ਪਾਸਵਰਡ';

  @override
  String get authSubmit => 'ਜਮ੍ਹਾਂ ਕਰੋ';

  @override
  String get authCreate => 'ਖਾਤਾ ਬਣਾਓ';

  @override
  String get authSetNew => 'ਨਵਾਂ ਪਾਸਵਰਡ ਸੈੱਟ ਕਰੋ';

  @override
  String get authToSignup => 'ਕੋਈ ਸਰਗਰਮ ਵਰਤੋਂਕਾਰ ਨਹੀਂ? ਇੱਥੇ ਸਾਈਨ ਅੱਪ ਕਰੋ।';

  @override
  String get authToLogin => 'ਪਹਿਲਾਂ ਤੋਂ ਵਰਤੋਂਕਾਰ ਹੋ? ਇੱਥੇ ਲੌਗ ਇਨ ਕਰੋ।';

  @override
  String get authBackToLogin => 'ਲੌਗ ਇਨ ਉੱਤੇ ਵਾਪਸ ਜਾਓ।';

  @override
  String get authForgot => 'ਪਾਸਵਰਡ ਭੁੱਲ ਗਏ? ਇਸ SIM ਨੰਬਰ ਲਈ ਨਵਾਂ ਸੈੱਟ ਕਰੋ';

  @override
  String get authNameRequired => 'ਕਿਰਪਾ ਕਰਕੇ ਆਪਣਾ ਨਾਮ ਪਾਓ';

  @override
  String get authNameLong => 'ਨਾਮ 30 ਅੱਖਰਾਂ ਜਾਂ ਉਸ ਤੋਂ ਘੱਟ ਦਾ ਹੋਣਾ ਚਾਹੀਦਾ ਹੈ';

  @override
  String get authPassRequired => 'ਕਿਰਪਾ ਕਰਕੇ ਪਾਸਵਰਡ ਪਾਓ';

  @override
  String get authPassShort => 'ਪਾਸਵਰਡ ਘੱਟੋ-ਘੱਟ 8 ਅੱਖਰਾਂ ਦਾ ਹੋਣਾ ਚਾਹੀਦਾ ਹੈ';

  @override
  String get authNoSim => 'ਇਸ ਫ਼ੋਨ ਵਿੱਚ ਕੋਈ SIM ਕਾਰਡ ਨਹੀਂ ਮਿਲਿਆ।';

  @override
  String get authSimHidden =>
      'ਇਸ ਫ਼ੋਨ ਦਾ SIM ਆਪਣਾ ਮੋਬਾਈਲ ਨੰਬਰ ਸਾਂਝਾ ਨਹੀਂ ਕਰਦਾ, ਇਸ ਲਈ PHAROS ਇਸ ਨਾਲ ਸਾਈਨ ਇਨ ਨਹੀਂ ਕਰਵਾ ਸਕਦਾ।';

  @override
  String get authSimDenied =>
      'ਤੁਹਾਡੇ SIM ਦਾ ਨੰਬਰ ਪੜ੍ਹਨ ਲਈ PHAROS ਨੂੰ ਫ਼ੋਨ ਦੀ ਇਜਾਜ਼ਤ ਚਾਹੀਦੀ ਹੈ। ਇਜਾਜ਼ਤ ਦਿਓ ਅਤੇ ਦੁਬਾਰਾ ਜਾਂਚੋ।';

  @override
  String get authSimBlocked =>
      'ਫ਼ੋਨ ਦੀ ਇਜਾਜ਼ਤ ਬੰਦ ਕੀਤੀ ਹੋਈ ਹੈ। ਸੈਟਿੰਗਾਂ > ਐਪਾਂ > PHAROS > ਇਜਾਜ਼ਤਾਂ ਵਿੱਚ ਇਸਨੂੰ ਚਾਲੂ ਕਰੋ, ਫਿਰ ਜਾਂਚੋ।';

  @override
  String authSimReadFail(String error) {
    return 'SIM ਪੜ੍ਹੇ ਨਹੀਂ ਜਾ ਸਕੇ: $error';
  }

  @override
  String get authPickSim =>
      'ਵਰਤਣ ਲਈ ਕੋਈ SIM ਨੰਬਰ ਨਹੀਂ ਹੈ। ਮੋਬਾਈਲ ਨੰਬਰ ਹੇਠਾਂ ਦਿੱਤਾ ਸੁਨੇਹਾ ਦੇਖੋ।';

  @override
  String get authNoAccount =>
      'ਇਸ ਨੰਬਰ ਦਾ ਹਾਲੇ ਕੋਈ ਖਾਤਾ ਨਹੀਂ ਹੈ। ਪਹਿਲਾਂ ਇੱਥੇ ਸਾਈਨ ਅੱਪ ਉੱਤੇ ਟੈਪ ਕਰੋ।';

  @override
  String get authWrongPass => 'ਇਸ ਨੰਬਰ ਲਈ ਪਾਸਵਰਡ ਗ਼ਲਤ ਹੈ।';

  @override
  String get authExists =>
      'ਇਸ ਨੰਬਰ ਦਾ ਖਾਤਾ ਪਹਿਲਾਂ ਤੋਂ ਮੌਜੂਦ ਹੈ। ਲੌਗ ਇਨ ਕਰੋ, ਜਾਂ ਪਾਸਵਰਡ ਭੁੱਲ ਗਏ ਵਰਤੋ।';

  @override
  String get authPassChanged => 'ਪਾਸਵਰਡ ਬਦਲ ਗਿਆ। ਨਵੇਂ ਪਾਸਵਰਡ ਨਾਲ ਲੌਗ ਇਨ ਕਰੋ।';

  @override
  String get authLoginOk => 'ਲੌਗ ਇਨ ਸਫਲ ਰਿਹਾ!';

  @override
  String get authSignupOk => 'ਸਾਈਨ ਅੱਪ ਸਫਲ ਰਿਹਾ!';

  @override
  String get homeIntro1 =>
      'PHAROS ਇੱਕ ਉੱਨਤ ਸਾਈਬਰ ਸੁਰੱਖਿਆ ਐਪ ਹੈ, ਜੋ ਰੀਅਲ-ਟਾਈਮ ਮਾਈਕ੍ਰੋਫ਼ੋਨ ਨਿਗਰਾਨੀ ਰਾਹੀਂ ਵੌਇਸ ਫ਼ਿਸ਼ਿੰਗ ਅਤੇ ਡੀਪਫ਼ੇਕ ਆਵਾਜ਼ਾਂ ਦਾ ਪਤਾ ਲਗਾਉਂਦਾ ਹੈ।';

  @override
  String get homeIntro2 =>
      'ਇਹ ਚੱਲ ਰਹੀਆਂ ਕਾਲਾਂ ਦੌਰਾਨ ਲਗਾਤਾਰ ਆਡੀਓ ਕੈਪਚਰ ਕਰਨ ਲਈ ਬੈਕਗ੍ਰਾਊਂਡ ਵਿੱਚ ਚੱਲਣ ਵਾਲੇ ਇੰਜਣ ਦੀ ਵਰਤੋਂ ਕਰਦਾ ਹੈ, ਤਾਂ ਜੋ ਆਵਾਜ਼ ਦੇ ਡੇਟਾ ਨੂੰ ਸੁਰੱਖਿਅਤ ਢੰਗ ਨਾਲ ਪੈਕ ਅਤੇ ਵਿਸ਼ਲੇਸ਼ਣ ਕੀਤਾ ਜਾ ਸਕੇ।';

  @override
  String get homeOpenDashboard => 'ਡੈਸ਼ਬੋਰਡ ਖੋਲ੍ਹੋ';

  @override
  String homeSetup(int done, int total) {
    return 'ਸੈੱਟਅੱਪ ਚੈੱਕਲਿਸਟ  $done/$total';
  }

  @override
  String get protChecking => 'ਸੁਰੱਖਿਆ ਦੀ ਜਾਂਚ ਹੋ ਰਹੀ ਹੈ...';

  @override
  String get protOk => 'ਸੁਰੱਖਿਅਤ';

  @override
  String get protOkSub =>
      'ਗੱਲ ਕਰਦੇ ਸਮੇਂ ਕਾਲਾਂ ਦੀ ਜਾਂਚ ਹੁੰਦੀ ਹੈ। ਇੰਜਣ ਆਨਲਾਈਨ ਹੈ।';

  @override
  String get protLimited => 'ਸੁਰੱਖਿਆ ਸੀਮਤ ਹੈ';

  @override
  String get protBad => 'ਸੁਰੱਖਿਅਤ ਨਹੀਂ';

  @override
  String get issueMic =>
      'ਮਾਈਕ੍ਰੋਫ਼ੋਨ ਦੀ ਇਜਾਜ਼ਤ ਨਹੀਂ ਹੈ, ਇਸ ਲਈ PHAROS ਕਾਲਾਂ ਨਹੀਂ ਸੁਣ ਸਕਦਾ।';

  @override
  String get issueService => 'PHAROS ਦੀ ਸੁਣਨ ਵਾਲੀ ਸੇਵਾ ਚੱਲ ਨਹੀਂ ਰਹੀ।';

  @override
  String get issueEngineOff =>
      'ਇੰਜਣ ਸਵਿੱਚ ਬੰਦ ਹੈ, ਇਸ ਲਈ ਕਾਲਾਂ ਦੀ ਸਕੈਮ ਲਈ ਜਾਂਚ ਨਹੀਂ ਹੁੰਦੀ।';

  @override
  String get issueEngineUnset => 'ਇੰਜਣ ਦਾ ਪਤਾ ਜਾਂ ਐਕਸੈਸ ਟੋਕਨ ਨਹੀਂ ਪਾਇਆ ਗਿਆ।';

  @override
  String get issueEngineDown =>
      'ਇੰਜਣ ਤੱਕ ਨਹੀਂ ਪਹੁੰਚ ਸਕੇ, ਇਸ ਲਈ ਕਾਲਾਂ ਦੀ ਜਾਂਚ ਨਹੀਂ ਹੋਵੇਗੀ।';

  @override
  String get issueNotif =>
      'ਨੋਟੀਫ਼ਿਕੇਸ਼ਨ ਬੰਦ ਹਨ, ਇਸ ਲਈ ਸਕੈਮ ਅਲਰਟ ਸਕ੍ਰੀਨ ਉੱਤੇ ਨਹੀਂ ਦਿਸਣਗੇ (ਵਾਈਬ੍ਰੇਸ਼ਨ ਫਿਰ ਵੀ ਹੋਵੇਗੀ)।';

  @override
  String get issueNotPriv =>
      'ਇਹ ਫ਼ੋਨ ਕਾਲ-ਆਡੀਓ ਕੈਪਚਰ ਲਈ ਸੈੱਟ ਨਹੀਂ ਹੈ, ਇਸ ਲਈ PHAROS ਸਿਰਫ਼ ਮਾਈਕ੍ਰੋਫ਼ੋਨ (ਸਪੀਕਰਫ਼ੋਨ) ਰਾਹੀਂ ਸੁਣ ਸਕਦਾ ਹੈ।';

  @override
  String get fixAllowMic => 'ਮਾਈਕ੍ਰੋਫ਼ੋਨ ਦੀ ਇਜਾਜ਼ਤ ਦਿਓ';

  @override
  String get fixStart => 'ਸੁਣਨਾ ਸ਼ੁਰੂ ਕਰੋ';

  @override
  String get fixTurnOn => 'ਚਾਲੂ ਕਰੋ';

  @override
  String get fixSetEngine => 'ਇੰਜਣ ਸੈੱਟ ਕਰੋ';

  @override
  String get fixRetry => 'ਦੁਬਾਰਾ ਜਾਂਚੋ';

  @override
  String get fixAllowNotif => 'ਨੋਟੀਫ਼ਿਕੇਸ਼ਨ ਦੀ ਇਜਾਜ਼ਤ ਦਿਓ';

  @override
  String get protDetails => 'ਸੈੱਟਅੱਪ ਚੈੱਕਲਿਸਟ ਖੋਲ੍ਹੋ';

  @override
  String get consentTitle => 'ਕਾਲ ਦਾ ਆਡੀਓ ਇੰਜਣ ਨੂੰ ਭੇਜੋ?';

  @override
  String get consentBody =>
      'ਕਾਲ ਚੱਲਣ ਦੌਰਾਨ ਉਸਦੀ ਆਵਾਜ਼ (ਸਾਹਮਣੇ ਵਾਲੇ ਦੀ ਅਤੇ ਤੁਹਾਡੀ) ਤੁਹਾਡੇ ਤੈਅ ਕੀਤੇ ਇੰਜਣ ਪਤੇ ਉੱਤੇ ਭੇਜੀ ਜਾਂਦੀ ਹੈ, ਤਾਂ ਜੋ ਸਕੈਮ ਦੀ ਜਾਂਚ ਹੋ ਸਕੇ। ਇਸਨੂੰ ਸਿਰਫ਼ ਆਪਣੇ ਕੰਟਰੋਲ ਵਾਲੇ ਸਰਵਰ ਲਈ ਅਤੇ ਸਿਰਫ਼ ਉਨ੍ਹਾਂ ਕਾਲਾਂ ਲਈ ਚਾਲੂ ਕਰੋ ਜਿਨ੍ਹਾਂ ਦੀ ਜਾਂਚ ਦੀ ਤੁਹਾਨੂੰ ਇਜਾਜ਼ਤ ਹੈ।';

  @override
  String get consentTurnOn => 'ਚਾਲੂ ਕਰੋ';

  @override
  String get setupTitle => 'ਸੈੱਟਅੱਪ';

  @override
  String setupWelcome(String name) {
    return 'ਜੀ ਆਇਆਂ ਨੂੰ, $name';
  }

  @override
  String get setupIntro =>
      'ਆਓ ਯਕੀਨੀ ਬਣਾਈਏ ਕਿ PHAROS ਤੁਹਾਡੀਆਂ ਕਾਲਾਂ ਦੀ ਸੁਰੱਖਿਆ ਕਰ ਸਕੇ। ਹੇਠਾਂ ਹਰ ਕਦਮ ਦੱਸਦਾ ਹੈ ਕਿ ਉਹ ਪੂਰਾ ਹੋਇਆ ਜਾਂ ਨਹੀਂ, ਅਤੇ ਇੱਕ ਟੈਪ ਵਿੱਚ ਉਸਨੂੰ ਠੀਕ ਵੀ ਕਰਦਾ ਹੈ।';

  @override
  String get setupHowTitle => 'PHAROS ਤੁਹਾਡੀ ਸੁਰੱਖਿਆ ਕਿਵੇਂ ਕਰਦਾ ਹੈ';

  @override
  String get setupHow1 => 'ਇਹ ਸਿਰਫ਼ ਉਦੋਂ ਸੁਣਦਾ ਹੈ ਜਦੋਂ ਕੋਈ ਕਾਲ ਚੱਲ ਰਹੀ ਹੋਵੇ।';

  @override
  String get setupHow2 =>
      'ਕਾਲ ਦੀ ਆਵਾਜ਼ ਸੁਰੱਖਿਅਤ (https) ਕਨੈਕਸ਼ਨ ਰਾਹੀਂ ਤੁਹਾਡੇ PHAROS ਇੰਜਣ ਤੱਕ ਜਾਂਦੀ ਹੈ, ਜੋ ਸਕੈਮ ਦੇ ਤਰੀਕਿਆਂ ਦੀ ਜਾਂਚ ਕਰਦਾ ਹੈ ਅਤੇ ਉਸਨੂੰ ਸੰਭਾਲਦਾ ਨਹੀਂ। ਤੁਹਾਡਾ ਨਾਮ, ਤੁਹਾਡਾ ਨੰਬਰ ਅਤੇ ਕਾਲ ਕਰਨ ਵਾਲੇ ਦਾ ਨੰਬਰ ਕਦੇ ਨਹੀਂ ਭੇਜਿਆ ਜਾਂਦਾ।';

  @override
  String get setupHow3 =>
      'ਜੇ ਕੋਈ ਕਾਲ ਸਕੈਮ ਵਰਗੀ ਲੱਗੇ ਤਾਂ ਤੁਹਾਨੂੰ ਤੁਰੰਤ ਨੋਟੀਫ਼ਿਕੇਸ਼ਨ ਅਤੇ ਵਾਈਬ੍ਰੇਸ਼ਨ ਮਿਲਦੀ ਹੈ, ਕਾਰਨ ਸਮੇਤ।';

  @override
  String get setupHow4 =>
      'ਕਾਲ ਤੋਂ ਬਾਅਦ ਤੁਸੀਂ PHAROS ਨੂੰ ਦੱਸ ਸਕਦੇ ਹੋ ਕਿ ਉਹ ਸਹੀ ਸੀ ਜਾਂ ਨਹੀਂ। ਤੁਸੀਂ ਸੈਟਿੰਗਾਂ ਵਿੱਚ ਕਿਸੇ ਵੀ ਸਮੇਂ ਇੰਜਣ ਬੰਦ ਕਰ ਸਕਦੇ ਹੋ।';

  @override
  String get setupSteps => 'ਤੁਹਾਡੀ ਚੈੱਕਲਿਸਟ';

  @override
  String get stepMic => 'ਮਾਈਕ੍ਰੋਫ਼ੋਨ';

  @override
  String get stepMicSub =>
      'PHAROS ਨੂੰ ਕਾਲ ਸੁਣਨ ਦਿੰਦਾ ਹੈ। ਇਹ ਸਿਰਫ਼ ਚੱਲਦੀ ਕਾਲ ਦੌਰਾਨ ਸੁਣਦਾ ਹੈ।';

  @override
  String get stepNotif => 'ਨੋਟੀਫ਼ਿਕੇਸ਼ਨ';

  @override
  String get stepNotifSub =>
      'ਕਾਲ ਦੌਰਾਨ ਸਕੈਮ ਅਲਰਟ ਨੂੰ ਸਕ੍ਰੀਨ ਉੱਤੇ ਦਿਖਣ ਦਿੰਦਾ ਹੈ।';

  @override
  String get stepPhone => 'ਫ਼ੋਨ ਅਤੇ SIM ਨੰਬਰ';

  @override
  String get stepPhoneSub =>
      'ਸਿਰਫ਼ ਸਾਈਨ-ਇਨ ਉੱਤੇ ਤੁਹਾਡਾ SIM ਨੰਬਰ ਦਿਖਾਉਣ ਲਈ। ਇਹ ਇਸ ਫ਼ੋਨ ਤੋਂ ਬਾਹਰ ਕਦੇ ਨਹੀਂ ਜਾਂਦਾ।';

  @override
  String get stepBattery => 'ਬੈਕਗ੍ਰਾਊਂਡ ਵਿੱਚ ਚੱਲਣਾ';

  @override
  String get stepBatterySub =>
      'ਫ਼ੋਨ ਨੂੰ ਕਾਲ ਦੌਰਾਨ PHAROS ਨੂੰ ਸੁਲਾਉਣ ਤੋਂ ਰੋਕਦਾ ਹੈ।';

  @override
  String get stepPriv => 'ਕਾਲ-ਆਡੀਓ ਕੈਪਚਰ';

  @override
  String get stepPrivOk =>
      'ਇਹ ਫ਼ੋਨ PHAROS ਨੂੰ ਕਾਲ ਦੇ ਦੋਵਾਂ ਪਾਸਿਆਂ ਦੀ ਆਵਾਜ਼ ਸੁਣਨ ਦਿੰਦਾ ਹੈ।';

  @override
  String get stepPrivNo =>
      'ਇਹ ਫ਼ੋਨ ਇਸ ਲਈ ਸੈੱਟ ਨਹੀਂ ਹੈ: PHAROS ਸਿਰਫ਼ ਮਾਈਕ੍ਰੋਫ਼ੋਨ ਰਾਹੀਂ ਸੁਣਦਾ ਹੈ (ਸਪੀਕਰਫ਼ੋਨ ਵਰਤੋ)।';

  @override
  String get stepEngine => 'ਇੰਜਣ ਦਾ ਪਤਾ ਅਤੇ ਟੋਕਨ';

  @override
  String get stepEngineUnset =>
      'ਹਾਲੇ ਸੈੱਟ ਨਹੀਂ ਹੈ। ਤੁਹਾਨੂੰ ਦਿੱਤਾ ਗਿਆ ਪਤਾ ਅਤੇ ਟੋਕਨ ਪਾਓ।';

  @override
  String get stepEngineTesting => 'ਕਨੈਕਸ਼ਨ ਜਾਂਚਿਆ ਜਾ ਰਿਹਾ ਹੈ...';

  @override
  String get stepSwitch => 'ਕਾਲ ਦਾ ਆਡੀਓ ਇੰਜਣ ਨੂੰ ਭੇਜੋ';

  @override
  String get stepSwitchSub =>
      'ਸਕੈਮ ਦੀ ਪਛਾਣ ਲਈ ਲੋੜੀਂਦਾ ਹੈ। ਪਹਿਲਾਂ ਤੁਹਾਡੀ ਸਹਿਮਤੀ ਮੰਗਦਾ ਹੈ।';

  @override
  String get stepDone => 'ਹੋ ਗਿਆ';

  @override
  String get stepFix => 'ਠੀਕ ਕਰੋ';

  @override
  String get stepOpenPrefs => 'ਸੈਟਿੰਗਾਂ ਖੋਲ੍ਹੋ';

  @override
  String get stepTest => 'ਜਾਂਚੋ';

  @override
  String get setupAllSet => 'ਸਭ ਤਿਆਰ ਹੈ। PHAROS ਤੁਹਾਡੀਆਂ ਕਾਲਾਂ ਦੀ ਜਾਂਚ ਕਰੇਗਾ।';

  @override
  String get setupHelp => 'ਕੋਈ ਸਵਾਲ ਜਾਂ ਸਮੱਸਿਆ? ਸਾਡੇ ਨਾਲ ਸੰਪਰਕ ਕਰੋ';

  @override
  String get contactTitle => 'ਸੰਪਰਕ ਕਰੋ';

  @override
  String get contactIntro =>
      'ਸਾਨੂੰ ਆਪਣਾ ਸਵਾਲ, ਸਮੱਸਿਆ ਜਾਂ ਸੁਝਾਅ ਭੇਜੋ। ਇਹ ਸਾਨੂੰ SMS ਵਜੋਂ ਮਿਲਦਾ ਹੈ।';

  @override
  String get contactType => 'ਇਹ ਕਿਸ ਬਾਰੇ ਹੈ?';

  @override
  String get contactQuestion => 'ਸਵਾਲ';

  @override
  String get contactProblem => 'ਸਮੱਸਿਆ';

  @override
  String get contactSuggestion => 'ਸੁਝਾਅ';

  @override
  String get contactOther => 'ਹੋਰ';

  @override
  String get contactMessage => 'ਤੁਹਾਡਾ ਸੁਨੇਹਾ';

  @override
  String get contactHint => 'ਆਪਣੀ ਗੱਲ ਇੱਥੇ ਲਿਖੋ';

  @override
  String get contactPreview => 'ਇਹ ਉਹ SMS ਹੈ ਜੋ ਭੇਜਿਆ ਜਾਵੇਗਾ:';

  @override
  String get contactSend => 'SMS ਵਜੋਂ ਭੇਜੋ';

  @override
  String get contactNote =>
      'ਇਹ ਤੁਹਾਡੀ ਮੈਸੇਜ ਐਪ ਨੂੰ ਸੁਨੇਹਾ ਤਿਆਰ ਕਰਕੇ ਖੋਲ੍ਹਦਾ ਹੈ। ਉੱਥੇ ਭੇਜੋ ਉੱਤੇ ਟੈਪ ਕਰੋ। ਆਮ SMS ਖਰਚਾ ਲੱਗੇਗਾ।';

  @override
  String get contactEmpty => 'ਕਿਰਪਾ ਕਰਕੇ ਪਹਿਲਾਂ ਆਪਣਾ ਸੁਨੇਹਾ ਲਿਖੋ';

  @override
  String get contactShort => 'ਕਿਰਪਾ ਕਰਕੇ ਘੱਟੋ-ਘੱਟ 10 ਅੱਖਰ ਲਿਖੋ';

  @override
  String contactFailed(String number) {
    return 'ਕੋਈ ਮੈਸੇਜ ਐਪ ਨਹੀਂ ਖੁੱਲ੍ਹ ਸਕੀ। ਸੁਨੇਹਾ ਕਾਪੀ ਹੋ ਗਿਆ ਹੈ: ਇਸਨੂੰ $number ਨੂੰ SMS ਵਿੱਚ ਪੇਸਟ ਕਰੋ।';
  }

  @override
  String get setTitle => 'ਸੈਟਿੰਗਾਂ';

  @override
  String get setLanguage => 'ਭਾਸ਼ਾ';

  @override
  String get setLanguageHint => 'ਐਪ, ਅਲਰਟ ਅਤੇ ਨੋਟੀਫ਼ਿਕੇਸ਼ਨ ਵਿੱਚ ਵਰਤੀ ਜਾਂਦੀ ਹੈ।';

  @override
  String get setPermHeader => 'ਐਪ ਦੀਆਂ ਇਜਾਜ਼ਤਾਂ';

  @override
  String get setPermHint =>
      'ਸਿਸਟਮ ਸੈਟਿੰਗਾਂ ਖੋਲ੍ਹਣ ਲਈ ਕਿਸੇ ਇਜਾਜ਼ਤ ਉੱਤੇ ਟੈਪ ਕਰੋ।';

  @override
  String get setMic => 'ਮਾਈਕ੍ਰੋਫ਼ੋਨ';

  @override
  String get setNotif => 'ਨੋਟੀਫ਼ਿਕੇਸ਼ਨ (ਅਲਰਟ)';

  @override
  String get setPriv => 'ਵਿਸ਼ੇਸ਼ ਕੈਪਚਰ (ਕਾਲ ਆਡੀਓ)';

  @override
  String get setPrivOk => 'ਸਿਸਟਮ ਐਪ: ਕਾਲ-ਆਡੀਓ ਸਰੋਤ ਮਨਜ਼ੂਰ';

  @override
  String get setPrivNo => 'ਆਮ ਐਪ: ਸਿਰਫ਼ ਮਾਈਕ ਦਾ ਬਦਲ';

  @override
  String get setCapture => 'ਕੈਪਚਰ';

  @override
  String get setChunk => 'ਹਿੱਸੇ ਦੀ ਲੰਬਾਈ';

  @override
  String get setChunkHint =>
      'ਆਡੀਓ ਨੂੰ ਇੰਨੀ ਲੰਬਾਈ ਦੇ ਹਿੱਸਿਆਂ ਵਿੱਚ ਕੱਟ ਕੇ AI ਇੰਜਣ ਨੂੰ ਦਿੱਤਾ ਜਾਂਦਾ ਹੈ। ਅਗਲੀ ਕਾਲ ਤੋਂ ਲਾਗੂ ਹੋਵੇਗਾ।';

  @override
  String get setSplit => 'ਕਾਲ ਕਰਨ ਵਾਲੇ ਅਤੇ ਮੇਰੀ ਆਵਾਜ਼ ਨੂੰ ਵੱਖ ਰੱਖੋ';

  @override
  String get setSplitHint =>
      'ਸੈਲੂਲਰ ਕਾਲਾਂ: ਸਾਹਮਣੇ ਵਾਲਾ ਅਤੇ ਤੁਸੀਂ ਵੱਖ-ਵੱਖ ਹਿੱਸਿਆਂ ਵਿੱਚ ਪਹੁੰਚਦੇ ਹੋ (ਵਿਸ਼ੇਸ਼ ਇੰਸਟਾਲ ਚਾਹੀਦਾ ਹੈ)। ਬੰਦ = ਇੱਕ ਮਿਲੀ-ਜੁਲੀ ਟ੍ਰੈਕ।';

  @override
  String get setOverlap => 'ਹਿੱਸਿਆਂ ਵਿਚਕਾਰ 1 ਸਕਿੰਟ ਦਾ ਓਵਰਲੈਪ';

  @override
  String get setOverlapHint =>
      'ਹਿੱਸਿਆਂ ਦੇ ਕਿਨਾਰਿਆਂ ਉੱਤੇ ਸ਼ਬਦ ਕੱਟੇ ਜਾਣ ਤੋਂ ਰੋਕਦਾ ਹੈ।';

  @override
  String get setKeep => 'ਹਿੱਸੇ ਡਿਸਕ ਉੱਤੇ ਰੱਖੋ (ਡੀਬੱਗ)';

  @override
  String get setKeepHint =>
      'ਜਾਂਚ ਲਈ ਆਖ਼ਰੀ 100 ਹਿੱਸੇ WAV ਵਜੋਂ ਸੇਵ ਕਰਦਾ ਹੈ। ਮੂਲ ਰੂਪ ਵਿੱਚ ਬੰਦ: ਕਾਲ ਦਾ ਆਡੀਓ ਸੇਵ ਨਹੀਂ ਹੁੰਦਾ।';

  @override
  String get setEngine => 'AI ਇੰਜਣ';

  @override
  String get setSend => 'ਕਾਲ ਦਾ ਆਡੀਓ ਇੰਜਣ ਨੂੰ ਭੇਜੋ';

  @override
  String get setSendHint =>
      'ਮੂਲ ਰੂਪ ਵਿੱਚ ਬੰਦ। ਸਕੈਮ ਦੀ ਪਛਾਣ ਲਈ ਲੋੜੀਂਦਾ: ਆਡੀਓ ਇਸ ਫ਼ੋਨ ਤੋਂ ਹੇਠਾਂ ਦਿੱਤੇ ਸਰਵਰ ਉੱਤੇ ਜਾਂਦਾ ਹੈ।';

  @override
  String get setAddress => 'ਇੰਜਣ ਦਾ ਪਤਾ';

  @override
  String get setToken => 'ਐਕਸੈਸ ਟੋਕਨ';

  @override
  String get setTokenSaved => 'ਸੇਵ ਕੀਤਾ - ਬਦਲਣ ਲਈ ਲਿਖੋ';

  @override
  String get setTokenHint => 'ਸਾਂਝੀ ਗੁਪਤ ਕੁੰਜੀ';

  @override
  String get setSave => 'ਸੇਵ ਕਰੋ';

  @override
  String get setSaveTest => 'ਸੇਵ ਕਰੋ ਅਤੇ ਕਨੈਕਸ਼ਨ ਜਾਂਚੋ';

  @override
  String get setSaved =>
      'ਇੰਜਣ ਦੀਆਂ ਸੈਟਿੰਗਾਂ ਸੇਵ ਹੋ ਗਈਆਂ। ਅਗਲੀ ਕਾਲ ਤੋਂ ਲਾਗੂ ਹੋਣਗੀਆਂ।';

  @override
  String get setCaptureLab => 'ਕੈਪਚਰ ਲੈਬ';

  @override
  String setCaptureLabSub(String call, String voip) {
    return 'ਸੈਲੂਲਰ: $call   VoIP: $voip';
  }

  @override
  String get dashCall => 'ਕਾਲ';

  @override
  String get dashCapture => 'ਰਿਕਾਰਡਿੰਗ';

  @override
  String get dashService => 'ਸੇਵਾ';

  @override
  String get dashIdle => 'ਖਾਲੀ';

  @override
  String get dashCellular => 'ਸੈਲੂਲਰ';

  @override
  String get dashVoip => 'VoIP';

  @override
  String get dashManual => 'ਮੈਨੁਅਲ';

  @override
  String get dashRecording => 'ਰਿਕਾਰਡ ਹੋ ਰਿਹਾ';

  @override
  String get dashSleeping => 'ਉਡੀਕ ਵਿੱਚ';

  @override
  String get dashOn => 'ਚਾਲੂ';

  @override
  String get dashOff => 'ਬੰਦ';

  @override
  String get verdictScam => 'ਸੰਭਾਵਿਤ ਸਕੈਮ';

  @override
  String get verdictWarn => 'ਸ਼ੱਕੀ';

  @override
  String get verdictSafe => 'ਸੁਰੱਖਿਅਤ ਲੱਗਦੀ ਹੈ';

  @override
  String get fbRealScam => 'ਅਸਲੀ ਸਕੈਮ';

  @override
  String get fbFalseAlarm => 'ਝੂਠਾ ਅਲਾਰਮ';

  @override
  String get fbThanks => 'ਧੰਨਵਾਦ, ਦਰਜ ਕਰ ਲਿਆ।';

  @override
  String engineOnline(String sec) {
    return 'ਇੰਜਣ ਆਨਲਾਈਨ  $sec ਸਕਿੰਟ';
  }

  @override
  String get engineUnreachable =>
      'ਇੰਜਣ ਤੱਕ ਨਹੀਂ ਪਹੁੰਚ ਸਕੇ: ਕਾਲ ਦੀ ਜਾਂਚ ਨਹੀਂ ਹੋਈ';

  @override
  String engineHeard(String text) {
    return 'ਸੁਣਿਆ: $text';
  }

  @override
  String get metricSource => 'ਸਰੋਤ';

  @override
  String get metricChunks => 'ਹਿੱਸੇ';

  @override
  String get metricLevel => 'ਪੱਧਰ';

  @override
  String get metricSplit => 'ਵੱਖ-ਵੱਖ';

  @override
  String lastChunk(String info) {
    return 'ਆਖ਼ਰੀ ਹਿੱਸਾ: $info';
  }

  @override
  String get captureStart => 'ਕੈਪਚਰ ਸ਼ੁਰੂ ਕਰੋ (ਟੈਸਟ, ਮਾਈਕ)';

  @override
  String get captureStop => 'ਕੈਪਚਰ ਰੋਕੋ (ਟੈਸਟ)';

  @override
  String get testWarning => 'ਟੈਸਟ ਚੇਤਾਵਨੀ';

  @override
  String get testScam => 'ਟੈਸਟ ਸਕੈਮ';

  @override
  String get profileTitle => 'ਪ੍ਰੋਫ਼ਾਈਲ';

  @override
  String get profileNoNumber => 'ਕੋਈ ਨੰਬਰ ਨਹੀਂ ਦਿੱਤਾ ਗਿਆ';

  @override
  String get creditsTitle => 'ਕ੍ਰੈਡਿਟਸ';

  @override
  String get creditsMentor => 'ਮਾਰਗਦਰਸ਼ਕ';

  @override
  String get creditsGuidance => 'ਸਹਿਯੋਗ';

  @override
  String get creditsDevelopers => 'ਡਿਵੈਲਪਰ';

  @override
  String get adviceButton => 'ਹੁਣ ਕੀ ਕਰਨਾ ਹੈ';

  @override
  String get adviceFollowUp => 'ਤੁਹਾਡੀ ਪਿਛਲੀ ਕਾਲ ਸਕੈਮ ਵਰਗੀ ਲੱਗੀ';

  @override
  String get adviceTitle => 'ਜੇ ਇਹ ਸਕੈਮ ਕਾਲ ਸੀ';

  @override
  String get adviceSub =>
      'PHAROS ਗ਼ਲਤ ਵੀ ਹੋ ਸਕਦਾ ਹੈ, ਪਰ ਇਨ੍ਹਾਂ ਕਦਮਾਂ ਵਿੱਚ ਕੋਈ ਨੁਕਸਾਨ ਨਹੀਂ।';

  @override
  String get adviceAlways =>
      'ਜੇ ਕਾਲ ਹਾਲੇ ਚੱਲ ਰਹੀ ਹੈ ਤਾਂ ਕੱਟ ਦਿਓ। ਜਿਸ ਨੰਬਰ ਤੋਂ ਕਾਲ ਆਈ ਉਸ ਉੱਤੇ ਵਾਪਸ ਕਾਲ ਨਾ ਕਰੋ।';

  @override
  String get adviceOtp =>
      'ਤੁਹਾਡੇ ਤੋਂ OTP, PIN ਜਾਂ ਕਾਰਡ ਦੀ ਜਾਣਕਾਰੀ ਮੰਗੀ ਗਈ। ਇਹ ਕਦੇ ਸਾਂਝੀ ਨਾ ਕਰੋ। ਜੇ ਦੇ ਦਿੱਤੀ ਹੈ ਤਾਂ ਤੁਰੰਤ ਆਪਣੇ ਬੈਂਕ ਨੂੰ ਕਾਰਡ ਉੱਤੇ ਛਪੇ ਨੰਬਰ ਉੱਤੇ ਕਾਲ ਕਰੋ ਅਤੇ ਕਾਰਡ ਜਾਂ ਖਾਤਾ ਬਲੌਕ ਕਰਵਾਓ।';

  @override
  String get adviceMoney =>
      'ਤੁਹਾਡੇ ਤੋਂ ਪੈਸੇ ਜਾਂ ਫ਼ੀਸ ਮੰਗੀ ਗਈ। ਕੁਝ ਨਾ ਭੇਜੋ। ਜੇ ਭੇਜ ਦਿੱਤੇ ਹਨ ਤਾਂ ਤੁਰੰਤ 1930 ਉੱਤੇ ਕਾਲ ਕਰੋ: ਜਿੰਨੀ ਜਲਦੀ ਸ਼ਿਕਾਇਤ ਹੋਵੇਗੀ, ਪੈਸੇ ਰੋਕੇ ਜਾਣ ਦੀ ਉਮੀਦ ਓਨੀ ਵੱਧ ਹੈ।';

  @override
  String get adviceRemote =>
      'ਤੁਹਾਨੂੰ ਐਪ ਇੰਸਟਾਲ ਕਰਨ ਜਾਂ ਸਕ੍ਰੀਨ ਸਾਂਝੀ ਕਰਨ ਲਈ ਕਿਹਾ ਗਿਆ। ਅਜਿਹਾ ਨਾ ਕਰੋ। ਜੇ ਕਰ ਦਿੱਤਾ ਹੈ ਤਾਂ ਉਹ ਐਪ ਹਟਾ ਦਿਓ, ਏਅਰਪਲੇਨ ਮੋਡ ਚਾਲੂ ਕਰੋ ਅਤੇ ਕਿਸੇ ਦੂਜੇ ਫ਼ੋਨ ਤੋਂ ਆਪਣੇ ਬੈਂਕ ਨੂੰ ਕਾਲ ਕਰੋ।';

  @override
  String get adviceThreat =>
      'ਪੁਲਿਸ, ਅਦਾਲਤ, ਬੈਂਕ ਜਾਂ ਸਰਕਾਰੀ ਦਫ਼ਤਰ ਫ਼ੋਨ ਉੱਤੇ ਗ੍ਰਿਫ਼ਤਾਰੀ ਜਾਂ ਖਾਤਾ ਬੰਦ ਕਰਨ ਦੀ ਧਮਕੀ ਨਹੀਂ ਦਿੰਦੇ ਅਤੇ ਨਾ ਹੀ ਲਾਈਨ ਉੱਤੇ ਬਣੇ ਰਹਿਣ ਲਈ ਕਹਿੰਦੇ ਹਨ।';

  @override
  String get adviceSecret =>
      'ਜੋ ਕਾਲ ਕਰਨ ਵਾਲਾ ਗੱਲ ਲੁਕਾਉਣ ਜਾਂ ਫ਼ੋਨ ਨਾ ਕੱਟਣ ਲਈ ਕਹੇ, ਉਹ ਖ਼ਤਰੇ ਦਾ ਸੰਕੇਤ ਹੈ। ਆਪਣੇ ਪਰਿਵਾਰ ਦੇ ਕਿਸੇ ਮੈਂਬਰ ਜਾਂ ਦੋਸਤ ਨੂੰ ਦੱਸੋ ਕਿ ਕੀ ਹੋਇਆ।';

  @override
  String get adviceAuthority =>
      'ਜਾਂਚੋ ਕਿ ਉਹ ਜੋ ਦੱਸ ਰਹੇ ਹਨ ਸੱਚ ਹੈ: ਉਸ ਸੰਸਥਾ ਨੂੰ ਆਪ ਉਸਦੇ ਅਧਿਕਾਰਤ ਨੰਬਰ ਉੱਤੇ ਕਾਲ ਕਰੋ, ਕਾਲ ਕਰਨ ਵਾਲੇ ਦੇ ਦਿੱਤੇ ਨੰਬਰ ਉੱਤੇ ਨਹੀਂ।';

  @override
  String get adviceUrgent =>
      'ਤੁਰੰਤ ਕਦਮ ਚੁੱਕਣ ਦਾ ਦਬਾਅ ਠੱਗ ਇਸ ਲਈ ਪਾਉਂਦੇ ਹਨ ਕਿ ਤੁਸੀਂ ਸੋਚ ਨਾ ਸਕੋ। ਅਸਲੀ ਦਫ਼ਤਰ ਤੁਹਾਨੂੰ ਪਹਿਲਾਂ ਜਾਂਚਣ ਦਿੰਦਾ ਹੈ।';

  @override
  String get adviceVoice =>
      'ਆਵਾਜ਼ AI ਨਾਲ ਬਣੀ ਹੋ ਸਕਦੀ ਹੈ। ਭਾਵੇਂ ਉਹ ਕਿਸੇ ਜਾਣਕਾਰ ਵਰਗੀ ਲੱਗੇ, ਉਸ ਵਿਅਕਤੀ ਨੂੰ ਉਸਦੇ ਆਪਣੇ ਨੰਬਰ ਉੱਤੇ ਵਾਪਸ ਕਾਲ ਕਰੋ।';

  @override
  String get adviceCall => '1930 ਉੱਤੇ ਕਾਲ ਕਰੋ (ਸਾਈਬਰ ਠੱਗੀ ਹੈਲਪਲਾਈਨ)';

  @override
  String get adviceReport => 'cybercrime.gov.in ਉੱਤੇ ਸ਼ਿਕਾਇਤ ਕਰੋ';

  @override
  String get adviceFailed =>
      'ਇਹ ਨਹੀਂ ਖੁੱਲ੍ਹ ਸਕਿਆ। 1930 ਡਾਇਲ ਕਰੋ ਜਾਂ cybercrime.gov.in ਉੱਤੇ ਜਾਓ।';

  @override
  String get adviceClose => 'ਬੰਦ ਕਰੋ';

  @override
  String get authShowPass => 'ਪਾਸਵਰਡ ਦਿਖਾਓ';

  @override
  String get authHidePass => 'ਪਾਸਵਰਡ ਲੁਕਾਓ';

  @override
  String get profileChangeName => 'ਨਾਮ ਬਦਲੋ';

  @override
  String get profileChangePass => 'ਪਾਸਵਰਡ ਬਦਲੋ';

  @override
  String get profileCurrentPass => 'ਮੌਜੂਦਾ ਪਾਸਵਰਡ';

  @override
  String get profileNameChanged => 'ਨਾਮ ਬਦਲ ਗਿਆ।';

  @override
  String get profilePassChanged => 'ਪਾਸਵਰਡ ਬਦਲ ਗਿਆ।';

  @override
  String get profileWrongCurrent => 'ਮੌਜੂਦਾ ਪਾਸਵਰਡ ਗ਼ਲਤ ਹੈ।';
}
