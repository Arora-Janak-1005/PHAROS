import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharos/account_store.dart';
import 'package:pharos/native/pharos_native.dart';
import 'package:pharos/screens/auth_screen.dart';
import 'test_app.dart';

void main() {
  testWidgets('sign-in rejects a short password; the mobile number is shown from the SIM, never typed', (tester) async {
    AccountStore.dirOverride = await tester.runAsync(() => Directory.systemTemp.createTemp('pharos_widget'));
    await tester.pumpWidget(testApp(AuthScreen(simLoader: () async => [const SimInfo(1, 'airtel', '+919000000001')])));
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
      await tester.pump();
    }
    // sign-up form (no account yet): name + password are the only text fields, the number is plain text
    expect(find.byType(TextFormField), findsNWidgets(2));
    expect(find.text('+919000000001'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'Asha Rao');
    await tester.enterText(find.byType(TextFormField).at(1), 'short');
    await tester.ensureVisible(find.text('CREATE PROTOCOL'));
    await tester.tap(find.text('CREATE PROTOCOL'));
    await tester.pump();
    expect(find.text('Password must be at least 8 characters long'), findsOneWidget);
  });
}
