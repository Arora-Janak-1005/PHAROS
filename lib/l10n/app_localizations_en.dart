// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get cancel => 'Cancel';

  @override
  String get statusEnabled => 'Enabled';

  @override
  String get statusDisabled => 'Disabled';

  @override
  String get drawerActive => 'Status: Active';

  @override
  String get drawerProfile => 'Profile';

  @override
  String get drawerPreferences => 'Preferences';

  @override
  String get drawerSetup => 'Setup checklist';

  @override
  String get drawerCaptureLab => 'Capture Lab';

  @override
  String get drawerContact => 'Contact Us';

  @override
  String get drawerCredits => 'Credits';

  @override
  String get drawerSignOut => 'Sign Out';

  @override
  String get authSubtitleLogin => 'Authenticate to continue';

  @override
  String get authSubtitleSignup => 'Register new agent';

  @override
  String get authSubtitleReset => 'Set a new password for this SIM number';

  @override
  String get authName => 'Your Name';

  @override
  String get authMobile => 'Mobile Number (from your SIM)';

  @override
  String get authMobileChoose => 'Mobile Number (choose a SIM)';

  @override
  String get authReading => 'Reading the SIMs in this phone...';

  @override
  String get authNoNumber => 'No number available';

  @override
  String get authRecheck => 'Check the SIMs again';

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
  String get authPassword => 'Password';

  @override
  String get authNewPassword => 'New password';

  @override
  String get authSubmit => 'SUBMIT';

  @override
  String get authCreate => 'CREATE PROTOCOL';

  @override
  String get authSetNew => 'SET NEW PASSWORD';

  @override
  String get authToSignup => 'No active user? Sign up here.';

  @override
  String get authToLogin => 'Existing user? Log in here.';

  @override
  String get authBackToLogin => 'Back to log in.';

  @override
  String get authForgot => 'Forgot password? Set a new one for this SIM number';

  @override
  String get authNameRequired => 'Please enter your name';

  @override
  String get authNameLong => 'Name must be 30 characters or less';

  @override
  String get authPassRequired => 'Please enter a password';

  @override
  String get authPassShort => 'Password must be at least 8 characters long';

  @override
  String get authNoSim => 'No SIM card found in this phone.';

  @override
  String get authSimHidden =>
      'The SIM in this phone does not share its mobile number, so PHAROS cannot sign you in with it.';

  @override
  String get authSimDenied =>
      'PHAROS needs the Phone permission to read the number of your SIM. Allow it and check again.';

  @override
  String get authSimBlocked =>
      'The Phone permission is blocked. Allow it in Settings > Apps > PHAROS > Permissions, then check again.';

  @override
  String authSimReadFail(String error) {
    return 'Could not read the SIMs: $error';
  }

  @override
  String get authPickSim =>
      'No SIM number to use. See the message under Mobile Number.';

  @override
  String get authNoAccount =>
      'No account for this number yet. Tap Sign up here first.';

  @override
  String get authWrongPass => 'Wrong password for this number.';

  @override
  String get authExists =>
      'An account already exists for this number. Log in, or use Forgot password.';

  @override
  String get authPassChanged =>
      'Password changed. Log in with the new password.';

  @override
  String get authLoginOk => 'Login Successful!';

  @override
  String get authSignupOk => 'Sign Up Successful!';

  @override
  String get homeIntro1 =>
      'PHAROS is an advanced cybersecurity application designed to detect voice phishing and deepfakes via real-time microphone monitoring.';

  @override
  String get homeIntro2 =>
      'It utilizes a persistent background engine for continuous audio capture during active calls to package and analyze voice data securely.';

  @override
  String get homeOpenDashboard => 'OPEN DASHBOARD';

  @override
  String homeSetup(int done, int total) {
    return 'SETUP CHECKLIST  $done/$total';
  }

  @override
  String get protChecking => 'Checking protection...';

  @override
  String get protOk => 'Protected';

  @override
  String get protOkSub =>
      'Calls are checked while you talk. The engine is online.';

  @override
  String get protLimited => 'Protection limited';

  @override
  String get protBad => 'Not protected';

  @override
  String get issueMic =>
      'Microphone permission is missing, so PHAROS cannot listen to calls.';

  @override
  String get issueService => 'The PHAROS listening service is not running.';

  @override
  String get issueEngineOff =>
      'The engine switch is off, so calls are not checked for scams.';

  @override
  String get issueEngineUnset =>
      'The engine address or access token is missing.';

  @override
  String get issueEngineDown =>
      'The engine cannot be reached, so calls would not be checked.';

  @override
  String get issueNotif =>
      'Notifications are off, so scam alerts cannot appear on screen (vibration still works).';

  @override
  String get issueNotPriv =>
      'This phone is not set up for call-audio capture, so PHAROS can only hear through the microphone (speakerphone).';

  @override
  String get fixAllowMic => 'Allow microphone';

  @override
  String get fixStart => 'Start listening';

  @override
  String get fixTurnOn => 'Turn on';

  @override
  String get fixSetEngine => 'Set engine';

  @override
  String get fixRetry => 'Check again';

  @override
  String get fixAllowNotif => 'Allow notifications';

  @override
  String get protDetails => 'Open the setup checklist';

  @override
  String get consentTitle => 'Send call audio to the engine?';

  @override
  String get consentBody =>
      'While a call is in progress, its audio (the other person and you) is sent to the engine address you set so it can be checked for scams. Only turn this on for a server you control, and only for calls you are allowed to analyse.';

  @override
  String get consentTurnOn => 'Turn on';

  @override
  String get setupTitle => 'SETUP';

  @override
  String setupWelcome(String name) {
    return 'Welcome, $name';
  }

  @override
  String get setupIntro =>
      'Let us make sure PHAROS can protect your calls. Each step below shows whether it is done, and fixes it with one tap.';

  @override
  String get setupHowTitle => 'How PHAROS protects you';

  @override
  String get setupHow1 => 'It listens only while a call is in progress.';

  @override
  String get setupHow2 =>
      'The call audio travels over a secure (https) connection to your PHAROS engine, which checks it for scam tactics and does not store it. Your name, your number and the caller number are never sent.';

  @override
  String get setupHow3 =>
      'If a call looks like a scam you get a notification and a vibration right away, with the reason.';

  @override
  String get setupHow4 =>
      'After the call you can tell PHAROS whether it was right. You can switch the engine off at any time in Preferences.';

  @override
  String get setupSteps => 'Your checklist';

  @override
  String get stepMic => 'Microphone';

  @override
  String get stepMicSub =>
      'Lets PHAROS hear the call. It listens only while a call is active.';

  @override
  String get stepNotif => 'Notifications';

  @override
  String get stepNotifSub =>
      'Lets scam alerts appear on the screen during a call.';

  @override
  String get stepPhone => 'Phone and SIM number';

  @override
  String get stepPhoneSub =>
      'Used only to show your SIM number at sign-in. It never leaves this phone.';

  @override
  String get stepBattery => 'Background use';

  @override
  String get stepBatterySub =>
      'Stops the phone from putting PHAROS to sleep during a call.';

  @override
  String get stepPriv => 'Call-audio capture';

  @override
  String get stepPrivOk => 'This phone lets PHAROS hear both sides of a call.';

  @override
  String get stepPrivNo =>
      'This phone is not set up for it: PHAROS hears only through the microphone (use speakerphone).';

  @override
  String get stepEngine => 'Engine address and token';

  @override
  String get stepEngineUnset =>
      'Not set yet. Add the address and token you were given.';

  @override
  String get stepEngineTesting => 'Testing the connection...';

  @override
  String get stepSwitch => 'Send call audio to the engine';

  @override
  String get stepSwitchSub =>
      'Needed for scam detection. It asks for your consent first.';

  @override
  String get stepDone => 'Done';

  @override
  String get stepFix => 'Fix';

  @override
  String get stepOpenPrefs => 'Open Preferences';

  @override
  String get stepTest => 'Test';

  @override
  String get setupAllSet => 'You are all set. PHAROS will check your calls.';

  @override
  String get setupHelp => 'Questions or a problem? Contact us';

  @override
  String get contactTitle => 'CONTACT US';

  @override
  String get contactIntro =>
      'Send us a question, a problem or a suggestion. It reaches us as an SMS.';

  @override
  String get contactType => 'What is it about?';

  @override
  String get contactQuestion => 'Question';

  @override
  String get contactProblem => 'Problem';

  @override
  String get contactSuggestion => 'Suggestion';

  @override
  String get contactOther => 'Other';

  @override
  String get contactMessage => 'Your message';

  @override
  String get contactHint => 'Write your query here';

  @override
  String get contactPreview => 'This is the SMS that will be sent:';

  @override
  String get contactSend => 'SEND AS SMS';

  @override
  String get contactNote =>
      'This opens your messaging app with the message ready. Tap send there. Normal SMS charges apply.';

  @override
  String get contactEmpty => 'Please write your message first';

  @override
  String get contactShort => 'Please write at least 10 characters';

  @override
  String contactFailed(String number) {
    return 'No messaging app could be opened. The message was copied: paste it into an SMS to $number.';
  }

  @override
  String get setTitle => 'PREFERENCES';

  @override
  String get setLanguage => 'Language';

  @override
  String get setLanguageHint => 'Used for the app, alerts and notifications.';

  @override
  String get setPermHeader => 'App Permissions';

  @override
  String get setPermHint => 'Tap a permission to open system settings.';

  @override
  String get setMic => 'Microphone';

  @override
  String get setNotif => 'Notifications (alerts)';

  @override
  String get setPriv => 'Privileged capture (call audio)';

  @override
  String get setPrivOk => 'System app: call-audio sources allowed';

  @override
  String get setPrivNo => 'Normal app: mic fallback only';

  @override
  String get setCapture => 'Capture';

  @override
  String get setChunk => 'Chunk length';

  @override
  String get setChunkHint =>
      'Audio is cut into windows this long and handed to the AI engine. Applies from the next call.';

  @override
  String get setSplit => 'Separate caller and my voice';

  @override
  String get setSplitHint =>
      'Cellular calls: the other party and you arrive as separate chunks (needs privileged install). Off = one mixed track.';

  @override
  String get setOverlap => '1 s overlap between chunks';

  @override
  String get setOverlapHint => 'Stops words being cut at chunk edges.';

  @override
  String get setKeep => 'Keep chunks on disk (debug)';

  @override
  String get setKeepHint =>
      'Saves the last 100 chunks as WAV for testing. Off by default: call audio is not stored.';

  @override
  String get setEngine => 'AI engine';

  @override
  String get setSend => 'Send call audio to the engine';

  @override
  String get setSendHint =>
      'Off by default. Needed for scam detection: audio leaves this phone for the server below.';

  @override
  String get setAddress => 'Engine address';

  @override
  String get setToken => 'Access token';

  @override
  String get setTokenSaved => 'saved - type to replace';

  @override
  String get setTokenHint => 'shared secret';

  @override
  String get setSave => 'Save';

  @override
  String get setSaveTest => 'Save & test connection';

  @override
  String get setSaved => 'Engine settings saved. Applies from the next call.';

  @override
  String get setCaptureLab => 'Capture Lab';

  @override
  String setCaptureLabSub(String call, String voip) {
    return 'Cellular: $call   VoIP: $voip';
  }

  @override
  String get dashCall => 'CALL';

  @override
  String get dashCapture => 'CAPTURE';

  @override
  String get dashService => 'SERVICE';

  @override
  String get dashIdle => 'IDLE';

  @override
  String get dashCellular => 'CELLULAR';

  @override
  String get dashVoip => 'VOIP';

  @override
  String get dashManual => 'MANUAL';

  @override
  String get dashRecording => 'RECORDING';

  @override
  String get dashSleeping => 'SLEEPING';

  @override
  String get dashOn => 'ON';

  @override
  String get dashOff => 'OFF';

  @override
  String get verdictScam => 'LIKELY SCAM';

  @override
  String get verdictWarn => 'SUSPICIOUS';

  @override
  String get verdictSafe => 'LOOKS SAFE';

  @override
  String get fbRealScam => 'Real scam';

  @override
  String get fbFalseAlarm => 'False alarm';

  @override
  String get fbThanks => 'Thanks, noted.';

  @override
  String engineOnline(String sec) {
    return 'ENGINE ONLINE  $sec s';
  }

  @override
  String get engineUnreachable => 'ENGINE UNREACHABLE: call not analysed';

  @override
  String engineHeard(String text) {
    return 'Heard: $text';
  }

  @override
  String get metricSource => 'SOURCE';

  @override
  String get metricChunks => 'CHUNKS';

  @override
  String get metricLevel => 'LEVEL';

  @override
  String get metricSplit => 'SPLIT';

  @override
  String lastChunk(String info) {
    return 'Last chunk: $info';
  }

  @override
  String get captureStart => 'START CAPTURE (TEST, MIC)';

  @override
  String get captureStop => 'STOP CAPTURE (TEST)';

  @override
  String get testWarning => 'Test warning';

  @override
  String get testScam => 'Test scam';

  @override
  String get profileTitle => 'PROFILE';

  @override
  String get profileNoNumber => 'No number provided';

  @override
  String get creditsTitle => 'CREDITS';

  @override
  String get creditsMentor => 'MENTOR';

  @override
  String get creditsGuidance => 'GUIDANCE';

  @override
  String get creditsDevelopers => 'DEVELOPERS';

  @override
  String get adviceButton => 'What to do now';

  @override
  String get adviceFollowUp => 'Your last call looked like a scam';

  @override
  String get adviceTitle => 'If this was a scam call';

  @override
  String get adviceSub => 'PHAROS can be wrong, but these steps cost nothing.';

  @override
  String get adviceAlways =>
      'Hang up if the call is still on. Do not call back the number that rang you.';

  @override
  String get adviceOtp =>
      'You were asked for an OTP, PIN or card details. Never share them. If you already did, call your bank at once on the number printed on your card and ask them to block the card or account.';

  @override
  String get adviceMoney =>
      'You were asked for money or fees. Do not send anything. If you already paid, call 1930 immediately: the sooner it is reported, the better the chance of stopping the transfer.';

  @override
  String get adviceRemote =>
      'You were asked to install an app or share your screen. Do not. If you already did, uninstall that app, switch on airplane mode and call your bank from another phone.';

  @override
  String get adviceThreat =>
      'Police, courts, banks and government offices do not threaten arrest or blocking over a phone call, and do not ask you to stay on the line.';

  @override
  String get adviceSecret =>
      'A caller who tells you to keep it secret or not to hang up is a warning sign. Tell a family member or a friend what happened.';

  @override
  String get adviceAuthority =>
      'Check who they claim to be: call that organisation yourself on its official number, never one the caller gave you.';

  @override
  String get adviceUrgent =>
      'Pressure to act right now is how scammers stop you from thinking. A real office will let you check first.';

  @override
  String get adviceVoice =>
      'The voice may be AI-generated. Even if it sounds like someone you know, call that person back on their own number.';

  @override
  String get adviceCall => 'Call 1930 (cyber-fraud helpline)';

  @override
  String get adviceReport => 'Report on cybercrime.gov.in';

  @override
  String get adviceFailed =>
      'Could not open it. Dial 1930 or visit cybercrime.gov.in.';

  @override
  String get adviceClose => 'Close';

  @override
  String get authShowPass => 'Show password';

  @override
  String get authHidePass => 'Hide password';

  @override
  String get profileChangeName => 'Change name';

  @override
  String get profileChangePass => 'Change password';

  @override
  String get profileCurrentPass => 'Current password';

  @override
  String get profileNameChanged => 'Name updated.';

  @override
  String get profilePassChanged => 'Password changed.';

  @override
  String get profileWrongCurrent => 'The current password is wrong.';
}
