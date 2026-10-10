import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharos/language.dart';
import 'package:pharos/protection.dart';
import 'package:pharos/screens/contact_screen.dart';
import 'package:pharos/user_session.dart';
import 'package:pharos/widgets/protection_banner.dart';
import 'test_app.dart';

/// Everything the user has set up, with the engine answering. Tests change one thing at a time.
Snapshot _snap({bool mic = true, bool notif = true, bool service = true, bool privileged = true, bool engineOn = true, bool engineSet = true, bool? engineUp = true}) =>
    Snapshot(mic: mic, notif: notif, phone: true, battery: true, service: service, privileged: privileged, engineOn: engineOn, engineSet: engineSet, engineUp: engineUp, engineMsg: 'Engine ready');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('home status tells the truth', () {
    test('everything on and the engine answering is protected', () {
      expect(_snap().level, Level.ok);
      expect(_snap().issues, isEmpty);
      expect(_snap().done, Snapshot.total);
    });

    test('the engine switch off (the default) is NOT protected, even though the service runs', () {
      final s = _snap(engineOn: false, engineSet: false, engineUp: null);
      expect(s.level, Level.bad);
      expect(s.issues.first, Issue.engineOff);
    });

    test('switch on but no address or token is NOT protected', () {
      final s = _snap(engineSet: false, engineUp: null);
      expect(s.level, Level.bad);
      expect(s.issues, [Issue.engineUnset]);
    });

    test('an engine that does not answer is NOT protected; one that has not answered yet is "checking"', () {
      expect(_snap(engineUp: false).level, Level.bad);
      expect(_snap(engineUp: false).issues, [Issue.engineDown]);
      expect(_snap(engineUp: null).level, Level.checking);
    });

    test('without the microphone only that is reported (the service cannot run without it)', () {
      final s = _snap(mic: false, service: false);
      expect(s.issues.first, Issue.mic);
      expect(s.issues.contains(Issue.service), false);
      expect(_snap(service: false).issues.first, Issue.service);
    });

    test('notifications off or no call-audio capture limits the protection but does not fake safety', () {
      expect(_snap(notif: false).level, Level.limited);
      expect(_snap(privileged: false).level, Level.limited);
      expect(_snap(notif: false).issues, [Issue.notif]);
    });
  });

  group('banner', () {
    testWidgets('shows why and offers the one-tap fix', (t) async {
      Issue? fixed;
      await t.pumpWidget(testApp(Scaffold(body: ProtectionBanner(snap: _snap(engineOn: false, engineUp: null), busy: false, onFix: (i) => fixed = i, onDetails: () {}))));
      expect(find.text('Not protected'), findsOneWidget);
      expect(find.textContaining('engine switch is off'), findsOneWidget);
      await t.tap(find.text('Turn on'));
      expect(fixed, Issue.engineOff);
    });

    testWidgets('says Protected only when everything is true, and speaks Hindi and Punjabi', (t) async {
      await t.pumpWidget(testApp(Scaffold(body: ProtectionBanner(snap: _snap(), busy: false, onFix: (_) {}, onDetails: () {}))));
      expect(find.text('Protected'), findsOneWidget);
      await t.pumpWidget(testApp(Scaffold(body: ProtectionBanner(snap: _snap(engineOn: false, engineUp: null), busy: false, onFix: (_) {}, onDetails: () {})), lang: 'hi'));
      expect(find.text('सुरक्षित नहीं'), findsOneWidget);
      await t.pumpWidget(testApp(Scaffold(body: ProtectionBanner(snap: _snap(engineOn: false, engineUp: null), busy: false, onFix: (_) {}, onDetails: () {})), lang: 'pa'));
      expect(find.text('ਸੁਰੱਖਿਅਤ ਨਹੀਂ'), findsOneWidget);
    });
  });

  group('contact page', () {
    test('the SMS is templated, in English, with the user\'s own words at the end', () {
      expect(
        queryTemplate(type: 'Problem', name: 'Asha Rao', mobile: '9000000001', version: '1.3.0', message: '  The alert came late.  '),
        'PHAROS QUERY\nType: Problem\nName: Asha Rao\nMobile: 9000000001\nApp: 1.3.0\nMessage: The alert came late.',
      );
    });

    testWidgets('a short message is refused; a good one opens the messaging app with the template', (t) async {
      UserSession.name = 'Asha Rao';
      UserSession.mobileNumber = '9000000001';
      final calls = mockControl((c) async => c.method == 'status' ? {'version': '1.3.0'} : (c.method == 'composeSms' ? true : null));
      await t.binding.setSurfaceSize(const Size(800, 1400)); // a phone-sized screen: the whole form is on it
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(testApp(const ContactScreen()));
      await t.pump();
      expect(find.textContaining(supportNumber), findsWidgets); // the preview shows who it goes to

      await t.enterText(find.byType(TextFormField), 'short');
      await t.ensureVisible(find.textContaining('SEND AS SMS'));
      await t.tap(find.textContaining('SEND AS SMS'));
      await t.pump();
      expect(find.text('Please write at least 10 characters'), findsOneWidget);
      expect(calls.where((c) => c.method == 'composeSms'), isEmpty);

      await t.enterText(find.byType(TextFormField), 'The alert came after the call ended.');
      await t.ensureVisible(find.textContaining('SEND AS SMS'));
      await t.tap(find.textContaining('SEND AS SMS'));
      await t.pump();
      final sms = calls.singleWhere((c) => c.method == 'composeSms').arguments as Map;
      expect(sms['number'], supportNumber);
      expect(sms['body'], 'PHAROS QUERY\nType: Question\nName: Asha Rao\nMobile: 9000000001\nApp: 1.3.0\nMessage: The alert came after the call ended.');
      UserSession.name = 'PHAROS AGENT';
      UserSession.mobileNumber = '';
    });
  });

  group('language', () {
    test('choosing a language is saved with the other preferences and applied; loading reads it back', () async {
      final calls = mockControl((c) async => {'lang': 'pa'});
      await AppLang.set('hi');
      expect(AppLang.locale.value, const Locale('hi'));
      expect(calls.last.method, 'setConfig');
      expect((calls.last.arguments as Map)['lang'], 'hi');
      await AppLang.load(); // the native side answers with what it has stored
      expect(AppLang.locale.value, const Locale('pa'));
      AppLang.locale.value = const Locale('en');
    });

    test('Hindi and Punjabi have every string English has, with the same placeholders', () {
      Map<String, dynamic> arb(String l) => jsonDecode(File('lib/l10n/app_$l.arb').readAsStringSync()) as Map<String, dynamic>;
      final en = arb('en');
      final keys = en.keys.where((k) => !k.startsWith('@')).toSet();
      final holes = RegExp(r'\{(\w+)\}');
      for (final l in ['hi', 'pa']) {
        final o = arb(l);
        expect(o.keys.where((k) => !k.startsWith('@')).toSet(), keys, reason: l);
        for (final k in keys) {
          expect((o[k] as String).trim(), isNotEmpty, reason: '$l $k');
          expect(holes.allMatches(o[k] as String).map((m) => m.group(1)).toSet(), holes.allMatches(en[k] as String).map((m) => m.group(1)).toSet(), reason: '$l $k placeholders');
        }
      }
    });
  });
}
