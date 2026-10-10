import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_pa.dart';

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
    Locale('hi'),
    Locale('pa'),
  ];

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @statusEnabled.
  ///
  /// In en, this message translates to:
  /// **'Enabled'**
  String get statusEnabled;

  /// No description provided for @statusDisabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get statusDisabled;

  /// No description provided for @drawerActive.
  ///
  /// In en, this message translates to:
  /// **'Status: Active'**
  String get drawerActive;

  /// No description provided for @drawerProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get drawerProfile;

  /// No description provided for @drawerPreferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get drawerPreferences;

  /// No description provided for @drawerSetup.
  ///
  /// In en, this message translates to:
  /// **'Setup checklist'**
  String get drawerSetup;

  /// No description provided for @drawerCaptureLab.
  ///
  /// In en, this message translates to:
  /// **'Capture Lab'**
  String get drawerCaptureLab;

  /// No description provided for @drawerContact.
  ///
  /// In en, this message translates to:
  /// **'Contact Us'**
  String get drawerContact;

  /// No description provided for @drawerCredits.
  ///
  /// In en, this message translates to:
  /// **'Credits'**
  String get drawerCredits;

  /// No description provided for @drawerSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get drawerSignOut;

  /// No description provided for @authSubtitleLogin.
  ///
  /// In en, this message translates to:
  /// **'Authenticate to continue'**
  String get authSubtitleLogin;

  /// No description provided for @authSubtitleSignup.
  ///
  /// In en, this message translates to:
  /// **'Register new agent'**
  String get authSubtitleSignup;

  /// No description provided for @authSubtitleReset.
  ///
  /// In en, this message translates to:
  /// **'Set a new password for this SIM number'**
  String get authSubtitleReset;

  /// No description provided for @authName.
  ///
  /// In en, this message translates to:
  /// **'Your Name'**
  String get authName;

  /// No description provided for @authMobile.
  ///
  /// In en, this message translates to:
  /// **'Mobile Number (from your SIM)'**
  String get authMobile;

  /// No description provided for @authMobileChoose.
  ///
  /// In en, this message translates to:
  /// **'Mobile Number (choose a SIM)'**
  String get authMobileChoose;

  /// No description provided for @authReading.
  ///
  /// In en, this message translates to:
  /// **'Reading the SIMs in this phone...'**
  String get authReading;

  /// No description provided for @authNoNumber.
  ///
  /// In en, this message translates to:
  /// **'No number available'**
  String get authNoNumber;

  /// No description provided for @authRecheck.
  ///
  /// In en, this message translates to:
  /// **'Check the SIMs again'**
  String get authRecheck;

  /// No description provided for @authSimHelper.
  ///
  /// In en, this message translates to:
  /// **'SIM {slot} - {carrier}'**
  String authSimHelper(int slot, String carrier);

  /// No description provided for @authSimHelperPlain.
  ///
  /// In en, this message translates to:
  /// **'SIM {slot}'**
  String authSimHelperPlain(int slot);

  /// No description provided for @authSimItem.
  ///
  /// In en, this message translates to:
  /// **'SIM {slot}: {number}'**
  String authSimItem(int slot, String number);

  /// No description provided for @authPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPassword;

  /// No description provided for @authNewPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get authNewPassword;

  /// No description provided for @authSubmit.
  ///
  /// In en, this message translates to:
  /// **'SUBMIT'**
  String get authSubmit;

  /// No description provided for @authCreate.
  ///
  /// In en, this message translates to:
  /// **'CREATE PROTOCOL'**
  String get authCreate;

  /// No description provided for @authSetNew.
  ///
  /// In en, this message translates to:
  /// **'SET NEW PASSWORD'**
  String get authSetNew;

  /// No description provided for @authToSignup.
  ///
  /// In en, this message translates to:
  /// **'No active user? Sign up here.'**
  String get authToSignup;

  /// No description provided for @authToLogin.
  ///
  /// In en, this message translates to:
  /// **'Existing user? Log in here.'**
  String get authToLogin;

  /// No description provided for @authBackToLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to log in.'**
  String get authBackToLogin;

  /// No description provided for @authForgot.
  ///
  /// In en, this message translates to:
  /// **'Forgot password? Set a new one for this SIM number'**
  String get authForgot;

  /// No description provided for @authNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your name'**
  String get authNameRequired;

  /// No description provided for @authNameLong.
  ///
  /// In en, this message translates to:
  /// **'Name must be 30 characters or less'**
  String get authNameLong;

  /// No description provided for @authPassRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a password'**
  String get authPassRequired;

  /// No description provided for @authPassShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters long'**
  String get authPassShort;

  /// No description provided for @authNoSim.
  ///
  /// In en, this message translates to:
  /// **'No SIM card found in this phone.'**
  String get authNoSim;

  /// No description provided for @authSimHidden.
  ///
  /// In en, this message translates to:
  /// **'The SIM in this phone does not share its mobile number, so PHAROS cannot sign you in with it.'**
  String get authSimHidden;

  /// No description provided for @authSimDenied.
  ///
  /// In en, this message translates to:
  /// **'PHAROS needs the Phone permission to read the number of your SIM. Allow it and check again.'**
  String get authSimDenied;

  /// No description provided for @authSimBlocked.
  ///
  /// In en, this message translates to:
  /// **'The Phone permission is blocked. Allow it in Settings > Apps > PHAROS > Permissions, then check again.'**
  String get authSimBlocked;

  /// No description provided for @authSimReadFail.
  ///
  /// In en, this message translates to:
  /// **'Could not read the SIMs: {error}'**
  String authSimReadFail(String error);

  /// No description provided for @authPickSim.
  ///
  /// In en, this message translates to:
  /// **'No SIM number to use. See the message under Mobile Number.'**
  String get authPickSim;

  /// No description provided for @authNoAccount.
  ///
  /// In en, this message translates to:
  /// **'No account for this number yet. Tap Sign up here first.'**
  String get authNoAccount;

  /// No description provided for @authWrongPass.
  ///
  /// In en, this message translates to:
  /// **'Wrong password for this number.'**
  String get authWrongPass;

  /// No description provided for @authExists.
  ///
  /// In en, this message translates to:
  /// **'An account already exists for this number. Log in, or use Forgot password.'**
  String get authExists;

  /// No description provided for @authPassChanged.
  ///
  /// In en, this message translates to:
  /// **'Password changed. Log in with the new password.'**
  String get authPassChanged;

  /// No description provided for @authLoginOk.
  ///
  /// In en, this message translates to:
  /// **'Login Successful!'**
  String get authLoginOk;

  /// No description provided for @authSignupOk.
  ///
  /// In en, this message translates to:
  /// **'Sign Up Successful!'**
  String get authSignupOk;

  /// No description provided for @homeIntro1.
  ///
  /// In en, this message translates to:
  /// **'PHAROS is an advanced cybersecurity application designed to detect voice phishing and deepfakes via real-time microphone monitoring.'**
  String get homeIntro1;

  /// No description provided for @homeIntro2.
  ///
  /// In en, this message translates to:
  /// **'It utilizes a persistent background engine for continuous audio capture during active calls to package and analyze voice data securely.'**
  String get homeIntro2;

  /// No description provided for @homeOpenDashboard.
  ///
  /// In en, this message translates to:
  /// **'OPEN DASHBOARD'**
  String get homeOpenDashboard;

  /// No description provided for @homeSetup.
  ///
  /// In en, this message translates to:
  /// **'SETUP CHECKLIST  {done}/{total}'**
  String homeSetup(int done, int total);

  /// No description provided for @protChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking protection...'**
  String get protChecking;

  /// No description provided for @protOk.
  ///
  /// In en, this message translates to:
  /// **'Protected'**
  String get protOk;

  /// No description provided for @protOkSub.
  ///
  /// In en, this message translates to:
  /// **'Calls are checked while you talk. The engine is online.'**
  String get protOkSub;

  /// No description provided for @protLimited.
  ///
  /// In en, this message translates to:
  /// **'Protection limited'**
  String get protLimited;

  /// No description provided for @protBad.
  ///
  /// In en, this message translates to:
  /// **'Not protected'**
  String get protBad;

  /// No description provided for @issueMic.
  ///
  /// In en, this message translates to:
  /// **'Microphone permission is missing, so PHAROS cannot listen to calls.'**
  String get issueMic;

  /// No description provided for @issueService.
  ///
  /// In en, this message translates to:
  /// **'The PHAROS listening service is not running.'**
  String get issueService;

  /// No description provided for @issueEngineOff.
  ///
  /// In en, this message translates to:
  /// **'The engine switch is off, so calls are not checked for scams.'**
  String get issueEngineOff;

  /// No description provided for @issueEngineUnset.
  ///
  /// In en, this message translates to:
  /// **'The engine address or access token is missing.'**
  String get issueEngineUnset;

  /// No description provided for @issueEngineDown.
  ///
  /// In en, this message translates to:
  /// **'The engine cannot be reached, so calls would not be checked.'**
  String get issueEngineDown;

  /// No description provided for @issueNotif.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off, so scam alerts cannot appear on screen (vibration still works).'**
  String get issueNotif;

  /// No description provided for @issueNotPriv.
  ///
  /// In en, this message translates to:
  /// **'This phone is not set up for call-audio capture, so PHAROS can only hear through the microphone (speakerphone).'**
  String get issueNotPriv;

  /// No description provided for @fixAllowMic.
  ///
  /// In en, this message translates to:
  /// **'Allow microphone'**
  String get fixAllowMic;

  /// No description provided for @fixStart.
  ///
  /// In en, this message translates to:
  /// **'Start listening'**
  String get fixStart;

  /// No description provided for @fixTurnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get fixTurnOn;

  /// No description provided for @fixSetEngine.
  ///
  /// In en, this message translates to:
  /// **'Set engine'**
  String get fixSetEngine;

  /// No description provided for @fixRetry.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get fixRetry;

  /// No description provided for @fixAllowNotif.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications'**
  String get fixAllowNotif;

  /// No description provided for @protDetails.
  ///
  /// In en, this message translates to:
  /// **'Open the setup checklist'**
  String get protDetails;

  /// No description provided for @consentTitle.
  ///
  /// In en, this message translates to:
  /// **'Send call audio to the engine?'**
  String get consentTitle;

  /// No description provided for @consentBody.
  ///
  /// In en, this message translates to:
  /// **'While a call is in progress, its audio (the other person and you) is sent to the engine address you set so it can be checked for scams. Only turn this on for a server you control, and only for calls you are allowed to analyse.'**
  String get consentBody;

  /// No description provided for @consentTurnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get consentTurnOn;

  /// No description provided for @setupTitle.
  ///
  /// In en, this message translates to:
  /// **'SETUP'**
  String get setupTitle;

  /// No description provided for @setupWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome, {name}'**
  String setupWelcome(String name);

  /// No description provided for @setupIntro.
  ///
  /// In en, this message translates to:
  /// **'Let us make sure PHAROS can protect your calls. Each step below shows whether it is done, and fixes it with one tap.'**
  String get setupIntro;

  /// No description provided for @setupHowTitle.
  ///
  /// In en, this message translates to:
  /// **'How PHAROS protects you'**
  String get setupHowTitle;

  /// No description provided for @setupHow1.
  ///
  /// In en, this message translates to:
  /// **'It listens only while a call is in progress.'**
  String get setupHow1;

  /// No description provided for @setupHow2.
  ///
  /// In en, this message translates to:
  /// **'The call audio travels over a secure (https) connection to your PHAROS engine, which checks it for scam tactics and does not store it. Your name, your number and the caller number are never sent.'**
  String get setupHow2;

  /// No description provided for @setupHow3.
  ///
  /// In en, this message translates to:
  /// **'If a call looks like a scam you get a notification and a vibration right away, with the reason.'**
  String get setupHow3;

  /// No description provided for @setupHow4.
  ///
  /// In en, this message translates to:
  /// **'After the call you can tell PHAROS whether it was right. You can switch the engine off at any time in Preferences.'**
  String get setupHow4;

  /// No description provided for @setupSteps.
  ///
  /// In en, this message translates to:
  /// **'Your checklist'**
  String get setupSteps;

  /// No description provided for @stepMic.
  ///
  /// In en, this message translates to:
  /// **'Microphone'**
  String get stepMic;

  /// No description provided for @stepMicSub.
  ///
  /// In en, this message translates to:
  /// **'Lets PHAROS hear the call. It listens only while a call is active.'**
  String get stepMicSub;

  /// No description provided for @stepNotif.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get stepNotif;

  /// No description provided for @stepNotifSub.
  ///
  /// In en, this message translates to:
  /// **'Lets scam alerts appear on the screen during a call.'**
  String get stepNotifSub;

  /// No description provided for @stepPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone and SIM number'**
  String get stepPhone;

  /// No description provided for @stepPhoneSub.
  ///
  /// In en, this message translates to:
  /// **'Used only to show your SIM number at sign-in. It never leaves this phone.'**
  String get stepPhoneSub;

  /// No description provided for @stepBattery.
  ///
  /// In en, this message translates to:
  /// **'Background use'**
  String get stepBattery;

  /// No description provided for @stepBatterySub.
  ///
  /// In en, this message translates to:
  /// **'Stops the phone from putting PHAROS to sleep during a call.'**
  String get stepBatterySub;

  /// No description provided for @stepPriv.
  ///
  /// In en, this message translates to:
  /// **'Call-audio capture'**
  String get stepPriv;

  /// No description provided for @stepPrivOk.
  ///
  /// In en, this message translates to:
  /// **'This phone lets PHAROS hear both sides of a call.'**
  String get stepPrivOk;

  /// No description provided for @stepPrivNo.
  ///
  /// In en, this message translates to:
  /// **'This phone is not set up for it: PHAROS hears only through the microphone (use speakerphone).'**
  String get stepPrivNo;

  /// No description provided for @stepEngine.
  ///
  /// In en, this message translates to:
  /// **'Engine address and token'**
  String get stepEngine;

  /// No description provided for @stepEngineUnset.
  ///
  /// In en, this message translates to:
  /// **'Not set yet. Add the address and token you were given.'**
  String get stepEngineUnset;

  /// No description provided for @stepEngineTesting.
  ///
  /// In en, this message translates to:
  /// **'Testing the connection...'**
  String get stepEngineTesting;

  /// No description provided for @stepSwitch.
  ///
  /// In en, this message translates to:
  /// **'Send call audio to the engine'**
  String get stepSwitch;

  /// No description provided for @stepSwitchSub.
  ///
  /// In en, this message translates to:
  /// **'Needed for scam detection. It asks for your consent first.'**
  String get stepSwitchSub;

  /// No description provided for @stepDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get stepDone;

  /// No description provided for @stepFix.
  ///
  /// In en, this message translates to:
  /// **'Fix'**
  String get stepFix;

  /// No description provided for @stepOpenPrefs.
  ///
  /// In en, this message translates to:
  /// **'Open Preferences'**
  String get stepOpenPrefs;

  /// No description provided for @stepTest.
  ///
  /// In en, this message translates to:
  /// **'Test'**
  String get stepTest;

  /// No description provided for @setupAllSet.
  ///
  /// In en, this message translates to:
  /// **'You are all set. PHAROS will check your calls.'**
  String get setupAllSet;

  /// No description provided for @setupHelp.
  ///
  /// In en, this message translates to:
  /// **'Questions or a problem? Contact us'**
  String get setupHelp;

  /// No description provided for @contactTitle.
  ///
  /// In en, this message translates to:
  /// **'CONTACT US'**
  String get contactTitle;

  /// No description provided for @contactIntro.
  ///
  /// In en, this message translates to:
  /// **'Send us a question, a problem or a suggestion. It reaches us as an SMS.'**
  String get contactIntro;

  /// No description provided for @contactType.
  ///
  /// In en, this message translates to:
  /// **'What is it about?'**
  String get contactType;

  /// No description provided for @contactQuestion.
  ///
  /// In en, this message translates to:
  /// **'Question'**
  String get contactQuestion;

  /// No description provided for @contactProblem.
  ///
  /// In en, this message translates to:
  /// **'Problem'**
  String get contactProblem;

  /// No description provided for @contactSuggestion.
  ///
  /// In en, this message translates to:
  /// **'Suggestion'**
  String get contactSuggestion;

  /// No description provided for @contactOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get contactOther;

  /// No description provided for @contactMessage.
  ///
  /// In en, this message translates to:
  /// **'Your message'**
  String get contactMessage;

  /// No description provided for @contactHint.
  ///
  /// In en, this message translates to:
  /// **'Write your query here'**
  String get contactHint;

  /// No description provided for @contactPreview.
  ///
  /// In en, this message translates to:
  /// **'This is the SMS that will be sent:'**
  String get contactPreview;

  /// No description provided for @contactSend.
  ///
  /// In en, this message translates to:
  /// **'SEND AS SMS'**
  String get contactSend;

  /// No description provided for @contactNote.
  ///
  /// In en, this message translates to:
  /// **'This opens your messaging app with the message ready. Tap send there. Normal SMS charges apply.'**
  String get contactNote;

  /// No description provided for @contactEmpty.
  ///
  /// In en, this message translates to:
  /// **'Please write your message first'**
  String get contactEmpty;

  /// No description provided for @contactShort.
  ///
  /// In en, this message translates to:
  /// **'Please write at least 10 characters'**
  String get contactShort;

  /// No description provided for @contactFailed.
  ///
  /// In en, this message translates to:
  /// **'No messaging app could be opened. The message was copied: paste it into an SMS to {number}.'**
  String contactFailed(String number);

  /// No description provided for @setTitle.
  ///
  /// In en, this message translates to:
  /// **'PREFERENCES'**
  String get setTitle;

  /// No description provided for @setLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get setLanguage;

  /// No description provided for @setLanguageHint.
  ///
  /// In en, this message translates to:
  /// **'Used for the app, alerts and notifications.'**
  String get setLanguageHint;

  /// No description provided for @setPermHeader.
  ///
  /// In en, this message translates to:
  /// **'App Permissions'**
  String get setPermHeader;

  /// No description provided for @setPermHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a permission to open system settings.'**
  String get setPermHint;

  /// No description provided for @setMic.
  ///
  /// In en, this message translates to:
  /// **'Microphone'**
  String get setMic;

  /// No description provided for @setNotif.
  ///
  /// In en, this message translates to:
  /// **'Notifications (alerts)'**
  String get setNotif;

  /// No description provided for @setPriv.
  ///
  /// In en, this message translates to:
  /// **'Privileged capture (call audio)'**
  String get setPriv;

  /// No description provided for @setPrivOk.
  ///
  /// In en, this message translates to:
  /// **'System app: call-audio sources allowed'**
  String get setPrivOk;

  /// No description provided for @setPrivNo.
  ///
  /// In en, this message translates to:
  /// **'Normal app: mic fallback only'**
  String get setPrivNo;

  /// No description provided for @setCapture.
  ///
  /// In en, this message translates to:
  /// **'Capture'**
  String get setCapture;

  /// No description provided for @setChunk.
  ///
  /// In en, this message translates to:
  /// **'Chunk length'**
  String get setChunk;

  /// No description provided for @setChunkHint.
  ///
  /// In en, this message translates to:
  /// **'Audio is cut into windows this long and handed to the AI engine. Applies from the next call.'**
  String get setChunkHint;

  /// No description provided for @setSplit.
  ///
  /// In en, this message translates to:
  /// **'Separate caller and my voice'**
  String get setSplit;

  /// No description provided for @setSplitHint.
  ///
  /// In en, this message translates to:
  /// **'Cellular calls: the other party and you arrive as separate chunks (needs privileged install). Off = one mixed track.'**
  String get setSplitHint;

  /// No description provided for @setOverlap.
  ///
  /// In en, this message translates to:
  /// **'1 s overlap between chunks'**
  String get setOverlap;

  /// No description provided for @setOverlapHint.
  ///
  /// In en, this message translates to:
  /// **'Stops words being cut at chunk edges.'**
  String get setOverlapHint;

  /// No description provided for @setKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep chunks on disk (debug)'**
  String get setKeep;

  /// No description provided for @setKeepHint.
  ///
  /// In en, this message translates to:
  /// **'Saves the last 100 chunks as WAV for testing. Off by default: call audio is not stored.'**
  String get setKeepHint;

  /// No description provided for @setEngine.
  ///
  /// In en, this message translates to:
  /// **'AI engine'**
  String get setEngine;

  /// No description provided for @setSend.
  ///
  /// In en, this message translates to:
  /// **'Send call audio to the engine'**
  String get setSend;

  /// No description provided for @setSendHint.
  ///
  /// In en, this message translates to:
  /// **'Off by default. Needed for scam detection: audio leaves this phone for the server below.'**
  String get setSendHint;

  /// No description provided for @setAddress.
  ///
  /// In en, this message translates to:
  /// **'Engine address'**
  String get setAddress;

  /// No description provided for @setToken.
  ///
  /// In en, this message translates to:
  /// **'Access token'**
  String get setToken;

  /// No description provided for @setTokenSaved.
  ///
  /// In en, this message translates to:
  /// **'saved - type to replace'**
  String get setTokenSaved;

  /// No description provided for @setTokenHint.
  ///
  /// In en, this message translates to:
  /// **'shared secret'**
  String get setTokenHint;

  /// No description provided for @setSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get setSave;

  /// No description provided for @setSaveTest.
  ///
  /// In en, this message translates to:
  /// **'Save & test connection'**
  String get setSaveTest;

  /// No description provided for @setSaved.
  ///
  /// In en, this message translates to:
  /// **'Engine settings saved. Applies from the next call.'**
  String get setSaved;

  /// No description provided for @setCaptureLab.
  ///
  /// In en, this message translates to:
  /// **'Capture Lab'**
  String get setCaptureLab;

  /// No description provided for @setCaptureLabSub.
  ///
  /// In en, this message translates to:
  /// **'Cellular: {call}   VoIP: {voip}'**
  String setCaptureLabSub(String call, String voip);

  /// No description provided for @dashCall.
  ///
  /// In en, this message translates to:
  /// **'CALL'**
  String get dashCall;

  /// No description provided for @dashCapture.
  ///
  /// In en, this message translates to:
  /// **'CAPTURE'**
  String get dashCapture;

  /// No description provided for @dashService.
  ///
  /// In en, this message translates to:
  /// **'SERVICE'**
  String get dashService;

  /// No description provided for @dashIdle.
  ///
  /// In en, this message translates to:
  /// **'IDLE'**
  String get dashIdle;

  /// No description provided for @dashCellular.
  ///
  /// In en, this message translates to:
  /// **'CELLULAR'**
  String get dashCellular;

  /// No description provided for @dashVoip.
  ///
  /// In en, this message translates to:
  /// **'VOIP'**
  String get dashVoip;

  /// No description provided for @dashManual.
  ///
  /// In en, this message translates to:
  /// **'MANUAL'**
  String get dashManual;

  /// No description provided for @dashRecording.
  ///
  /// In en, this message translates to:
  /// **'RECORDING'**
  String get dashRecording;

  /// No description provided for @dashSleeping.
  ///
  /// In en, this message translates to:
  /// **'SLEEPING'**
  String get dashSleeping;

  /// No description provided for @dashOn.
  ///
  /// In en, this message translates to:
  /// **'ON'**
  String get dashOn;

  /// No description provided for @dashOff.
  ///
  /// In en, this message translates to:
  /// **'OFF'**
  String get dashOff;

  /// No description provided for @verdictScam.
  ///
  /// In en, this message translates to:
  /// **'LIKELY SCAM'**
  String get verdictScam;

  /// No description provided for @verdictWarn.
  ///
  /// In en, this message translates to:
  /// **'SUSPICIOUS'**
  String get verdictWarn;

  /// No description provided for @verdictSafe.
  ///
  /// In en, this message translates to:
  /// **'LOOKS SAFE'**
  String get verdictSafe;

  /// No description provided for @fbRealScam.
  ///
  /// In en, this message translates to:
  /// **'Real scam'**
  String get fbRealScam;

  /// No description provided for @fbFalseAlarm.
  ///
  /// In en, this message translates to:
  /// **'False alarm'**
  String get fbFalseAlarm;

  /// No description provided for @fbThanks.
  ///
  /// In en, this message translates to:
  /// **'Thanks, noted.'**
  String get fbThanks;

  /// No description provided for @engineOnline.
  ///
  /// In en, this message translates to:
  /// **'ENGINE ONLINE  {sec} s'**
  String engineOnline(String sec);

  /// No description provided for @engineUnreachable.
  ///
  /// In en, this message translates to:
  /// **'ENGINE UNREACHABLE: call not analysed'**
  String get engineUnreachable;

  /// No description provided for @engineHeard.
  ///
  /// In en, this message translates to:
  /// **'Heard: {text}'**
  String engineHeard(String text);

  /// No description provided for @metricSource.
  ///
  /// In en, this message translates to:
  /// **'SOURCE'**
  String get metricSource;

  /// No description provided for @metricChunks.
  ///
  /// In en, this message translates to:
  /// **'CHUNKS'**
  String get metricChunks;

  /// No description provided for @metricLevel.
  ///
  /// In en, this message translates to:
  /// **'LEVEL'**
  String get metricLevel;

  /// No description provided for @metricSplit.
  ///
  /// In en, this message translates to:
  /// **'SPLIT'**
  String get metricSplit;

  /// No description provided for @lastChunk.
  ///
  /// In en, this message translates to:
  /// **'Last chunk: {info}'**
  String lastChunk(String info);

  /// No description provided for @captureStart.
  ///
  /// In en, this message translates to:
  /// **'START CAPTURE (TEST, MIC)'**
  String get captureStart;

  /// No description provided for @captureStop.
  ///
  /// In en, this message translates to:
  /// **'STOP CAPTURE (TEST)'**
  String get captureStop;

  /// No description provided for @testWarning.
  ///
  /// In en, this message translates to:
  /// **'Test warning'**
  String get testWarning;

  /// No description provided for @testScam.
  ///
  /// In en, this message translates to:
  /// **'Test scam'**
  String get testScam;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'PROFILE'**
  String get profileTitle;

  /// No description provided for @profileNoNumber.
  ///
  /// In en, this message translates to:
  /// **'No number provided'**
  String get profileNoNumber;

  /// No description provided for @creditsTitle.
  ///
  /// In en, this message translates to:
  /// **'CREDITS'**
  String get creditsTitle;

  /// No description provided for @creditsMentor.
  ///
  /// In en, this message translates to:
  /// **'MENTOR'**
  String get creditsMentor;

  /// No description provided for @creditsGuidance.
  ///
  /// In en, this message translates to:
  /// **'GUIDANCE'**
  String get creditsGuidance;

  /// No description provided for @creditsDevelopers.
  ///
  /// In en, this message translates to:
  /// **'DEVELOPERS'**
  String get creditsDevelopers;

  /// No description provided for @adviceButton.
  ///
  /// In en, this message translates to:
  /// **'What to do now'**
  String get adviceButton;

  /// No description provided for @adviceFollowUp.
  ///
  /// In en, this message translates to:
  /// **'Your last call looked like a scam'**
  String get adviceFollowUp;

  /// No description provided for @adviceTitle.
  ///
  /// In en, this message translates to:
  /// **'If this was a scam call'**
  String get adviceTitle;

  /// No description provided for @adviceSub.
  ///
  /// In en, this message translates to:
  /// **'PHAROS can be wrong, but these steps cost nothing.'**
  String get adviceSub;

  /// No description provided for @adviceAlways.
  ///
  /// In en, this message translates to:
  /// **'Hang up if the call is still on. Do not call back the number that rang you.'**
  String get adviceAlways;

  /// No description provided for @adviceOtp.
  ///
  /// In en, this message translates to:
  /// **'You were asked for an OTP, PIN or card details. Never share them. If you already did, call your bank at once on the number printed on your card and ask them to block the card or account.'**
  String get adviceOtp;

  /// No description provided for @adviceMoney.
  ///
  /// In en, this message translates to:
  /// **'You were asked for money or fees. Do not send anything. If you already paid, call 1930 immediately: the sooner it is reported, the better the chance of stopping the transfer.'**
  String get adviceMoney;

  /// No description provided for @adviceRemote.
  ///
  /// In en, this message translates to:
  /// **'You were asked to install an app or share your screen. Do not. If you already did, uninstall that app, switch on airplane mode and call your bank from another phone.'**
  String get adviceRemote;

  /// No description provided for @adviceThreat.
  ///
  /// In en, this message translates to:
  /// **'Police, courts, banks and government offices do not threaten arrest or blocking over a phone call, and do not ask you to stay on the line.'**
  String get adviceThreat;

  /// No description provided for @adviceSecret.
  ///
  /// In en, this message translates to:
  /// **'A caller who tells you to keep it secret or not to hang up is a warning sign. Tell a family member or a friend what happened.'**
  String get adviceSecret;

  /// No description provided for @adviceAuthority.
  ///
  /// In en, this message translates to:
  /// **'Check who they claim to be: call that organisation yourself on its official number, never one the caller gave you.'**
  String get adviceAuthority;

  /// No description provided for @adviceUrgent.
  ///
  /// In en, this message translates to:
  /// **'Pressure to act right now is how scammers stop you from thinking. A real office will let you check first.'**
  String get adviceUrgent;

  /// No description provided for @adviceVoice.
  ///
  /// In en, this message translates to:
  /// **'The voice may be AI-generated. Even if it sounds like someone you know, call that person back on their own number.'**
  String get adviceVoice;

  /// No description provided for @adviceCall.
  ///
  /// In en, this message translates to:
  /// **'Call 1930 (cyber-fraud helpline)'**
  String get adviceCall;

  /// No description provided for @adviceReport.
  ///
  /// In en, this message translates to:
  /// **'Report on cybercrime.gov.in'**
  String get adviceReport;

  /// No description provided for @adviceFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open it. Dial 1930 or visit cybercrime.gov.in.'**
  String get adviceFailed;

  /// No description provided for @adviceClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get adviceClose;

  /// No description provided for @authShowPass.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get authShowPass;

  /// No description provided for @authHidePass.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get authHidePass;

  /// No description provided for @profileChangeName.
  ///
  /// In en, this message translates to:
  /// **'Change name'**
  String get profileChangeName;

  /// No description provided for @profileChangePass.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get profileChangePass;

  /// No description provided for @profileCurrentPass.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get profileCurrentPass;

  /// No description provided for @profileNameChanged.
  ///
  /// In en, this message translates to:
  /// **'Name updated.'**
  String get profileNameChanged;

  /// No description provided for @profilePassChanged.
  ///
  /// In en, this message translates to:
  /// **'Password changed.'**
  String get profilePassChanged;

  /// No description provided for @profileWrongCurrent.
  ///
  /// In en, this message translates to:
  /// **'The current password is wrong.'**
  String get profileWrongCurrent;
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
      <String>['en', 'hi', 'pa'].contains(locale.languageCode);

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
    case 'pa':
      return AppLocalizationsPa();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
