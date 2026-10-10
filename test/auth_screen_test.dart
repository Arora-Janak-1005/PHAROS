import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharos/account_store.dart';
import 'package:pharos/native/pharos_native.dart';
import 'package:pharos/screens/auth_screen.dart';
import 'test_app.dart';

const _two = [SimInfo(1, 'airtel', '+919000000001'), SimInfo(2, 'jio', '+919000000002')];

Widget _app(List<SimInfo> sims, {String lang = 'en'}) => testApp(AuthScreen(simLoader: () async => sims), lang: lang);

/// Account storage is real file I/O: it finishes in real time, and what follows each await runs on the next pump. A chain of awaits needs both, repeatedly.
Future<void> _io(WidgetTester t) async {
  for (var i = 0; i < 15; i++) {
    await t.runAsync(() => Future.delayed(const Duration(milliseconds: 40)));
    await t.pump();
  }
}

Finder _field(String label) => find.widgetWithText(TextFormField, label);

void main() {
  setUp(() async {
    AccountStore.dirOverride = await Directory.systemTemp.createTemp('pharos_auth');
  });

  testWidgets('two SIMs: a dropdown; a number with an account logs in, a new one signs up and asks for a name', (t) async {
    await t.runAsync(() => AccountStore.create('9000000001', 'Asha Rao', 'Passw0rdX'));
    await t.pumpWidget(_app(_two));
    await _io(t);
    expect(find.byType(DropdownButtonFormField<SimInfo>), findsOneWidget);
    expect(_field('Your Name'), findsNothing); // SIM 1 has an account: log in
    expect(find.text('SUBMIT'), findsOneWidget);

    await t.tap(find.byType(DropdownButtonFormField<SimInfo>));
    await t.pumpAndSettle();
    await t.tap(find.text('SIM 2: +919000000002').last);
    await t.pumpAndSettle();
    await _io(t);
    expect(_field('Your Name'), findsOneWidget); // SIM 2 has none: sign up
    expect(find.text('CREATE PROTOCOL'), findsOneWidget);
  });

  testWidgets('one SIM: its number is shown, not typed; sign up needs a name, then the welcome screen shows it', (t) async {
    await t.pumpWidget(_app([_two.first]));
    await _io(t);
    expect(find.byType(DropdownButtonFormField<SimInfo>), findsNothing);
    expect(find.text('+919000000001'), findsOneWidget);

    await t.enterText(_field('Password'), 'Passw0rdX');
    await t.tap(find.text('CREATE PROTOCOL'));
    await t.pump();
    expect(find.text('Please enter your name'), findsOneWidget); // the name is required

    await t.enterText(_field('Your Name'), '  Asha   Rao ');
    await t.tap(find.text('CREATE PROTOCOL'));
    await _io(t);
    await t.pump(const Duration(seconds: 2)); // the short "Sign Up Successful" pause, then the welcome screen
    await t.pump(const Duration(milliseconds: 600)); // (not pumpAndSettle: the welcome screen's "checking" spinner never stops)
    expect(find.text('Asha Rao'), findsOneWidget);
    expect(find.text('PHAROS AGENT'), findsNothing);
  });

  testWidgets('wrong password is refused; Forgot password sets a new one for the SIM number', (t) async {
    await t.runAsync(() => AccountStore.create('9000000001', 'Asha Rao', 'Passw0rdX'));
    await t.pumpWidget(_app([_two.first]));
    await _io(t);

    await t.enterText(_field('Password'), 'Wr0ngPassw');
    await t.tap(find.text('SUBMIT'));
    await _io(t);
    expect(find.text('Wrong password for this number.'), findsOneWidget);

    await t.tap(find.textContaining('Forgot password'));
    await t.pumpAndSettle();
    expect(find.text('SET NEW PASSWORD'), findsOneWidget);
    await t.enterText(_field('New password'), 'Brandn3wPw');
    await t.tap(find.text('SET NEW PASSWORD'));
    await _io(t);
    await t.pump(const Duration(seconds: 1)); // the earlier error snackbar leaves, then this one slides in
    expect(find.text('Password changed. Log in with the new password.'), findsOneWidget);
    expect(await t.runAsync(() => AccountStore.login('9000000001', 'Brandn3wPw')), 'Asha Rao');
    expect(await t.runAsync(() => AccountStore.login('9000000001', 'Passw0rdX')), null);
  });

  testWidgets('the password can be shown and hidden, and may contain symbols', (t) async {
    await t.pumpWidget(_app([_two.first]));
    await _io(t);
    bool obscured() => t.widget<EditableText>(find.byType(EditableText).last).obscureText;
    await t.enterText(_field('Password'), 'Pa\$\$ w0rd!x');
    expect(obscured(), true);
    await t.tap(find.byTooltip('Show password'));
    await t.pump();
    expect(obscured(), false);
    await t.tap(find.byTooltip('Hide password'));
    await t.pump();
    expect(obscured(), true);
    await t.enterText(_field('Your Name'), 'Asha Rao');
    await t.tap(find.text('CREATE PROTOCOL'));
    await t.pump();
    expect(find.text('No special characters allowed (alphanumeric only)'), findsNothing);
    expect(find.text('Password must be at least 8 characters long'), findsNothing);
  });

  testWidgets('no usable SIM: no way to type a number, a clear reason and a retry', (t) async {
    await t.pumpWidget(_app([const SimInfo(1, 'airtel', '')]));
    await _io(t);
    expect(find.textContaining('does not share its mobile number'), findsOneWidget);
    expect(find.text('Check the SIMs again'), findsOneWidget);
    expect(find.byType(TextFormField), findsOneWidget); // only the password
  });
}
