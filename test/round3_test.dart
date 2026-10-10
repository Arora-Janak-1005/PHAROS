import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharos/account_store.dart';
import 'package:pharos/advice.dart';
import 'package:pharos/developer.dart';
import 'package:pharos/l10n/app_localizations_en.dart';
import 'package:pharos/user_session.dart';
import 'package:pharos/validators.dart';
import 'test_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final t = AppLocalizationsEn();

  group('accounts', () {
    test('a password is any 8+ characters, symbols and spaces included', () {
      expect(passwordError(t, 'Pa\$\$w0rd!'), isNull);
      expect(passwordError(t, 'my pass phrase 1'), isNull);
      expect(passwordError(t, 'short1!'), t.authPassShort);
      expect(passwordError(t, ''), t.authPassRequired);
    });

    test('a name is 2-30 characters', () {
      expect(nameError(t, ' A '), t.authNameRequired);
      expect(nameError(t, 'Asha Rao'), isNull);
      expect(nameError(t, 'x' * 31), t.authNameLong);
    });

    test('the name can be changed and the password changed, each leaving the other as it was', () async {
      AccountStore.dirOverride = await Directory.systemTemp.createTemp('pharos_round3');
      await AccountStore.create('9000000001', 'Asha Rao', 'Passw0rdX');
      expect(await AccountStore.setName('9000000001', 'Asha R. Singh'), true);
      expect(await AccountStore.setName('9000000009', 'Nobody'), false);
      expect(await AccountStore.login('9000000001', 'Passw0rdX'), 'Asha R. Singh'); // new name, same password
      expect(await AccountStore.setPassword('9000000001', 'Brand n3w pw!'), true);
      expect(await AccountStore.login('9000000001', 'Passw0rdX'), isNull);
      expect(await AccountStore.login('9000000001', 'Brand n3w pw!'), 'Asha R. Singh'); // new password, same name
    });
  });

  group('developer tools', () {
    tearDown(() => UserSession.mobileNumber = '');

    test('only the developer SIM number sees them', () {
      UserSession.mobileNumber = '9773732208';
      expect(isDeveloper, true);
      for (final n in ['', '9000000001', '9773732209', 'Namanmeet Singh']) {
        UserSession.mobileNumber = n;
        expect(isDeveloper, false, reason: n);
      }
    });

    test('a name is not enough: anyone can type a name', () {
      UserSession.name = 'Namanmeet Singh';
      UserSession.mobileNumber = '9000000001';
      expect(isDeveloper, false);
      UserSession.name = 'PHAROS AGENT';
    });
  });

  group('what to do now', () {
    test('tags come from the engine and pick the advice', () {
      expect(parseTags('otp,authority'), {'otp', 'authority'});
      expect(parseTags(null), isEmpty);
      expect(adviceLines(t, {}), [t.adviceAlways]);
      final l = adviceLines(t, {'money', 'otp'});
      expect(l, [t.adviceAlways, t.adviceOtp, t.adviceMoney]); // most urgent first, whatever the order of the tags
    });

    testWidgets('the sheet shows the tailored steps and both ways to report', (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1600));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(testApp(Builder(builder: (c) => Scaffold(body: Center(child: TextButton(onPressed: () => showAdviceSheet(c, {'otp'}), child: const Text('open')))))));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.textContaining('You were asked for an OTP'), findsOneWidget);
      expect(find.textContaining('You were asked for money'), findsNothing); // not what this call did
      expect(find.text('Call 1930 (cyber-fraud helpline)'), findsOneWidget);
      expect(find.text('Report on cybercrime.gov.in'), findsOneWidget);
    });
  });
}
