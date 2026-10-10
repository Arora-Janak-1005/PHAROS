import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharos/l10n/app_localizations.dart';

/// A MaterialApp with the app's localization, in the given language (en | hi | pa).
Widget testApp(Widget home, {String lang = 'en'}) => MaterialApp(
      locale: Locale(lang),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    );

/// Answers the app's native method channel. Returns what was asked, in order, so a test can check the calls.
List<MethodCall> mockControl(Future<Object?> Function(MethodCall call) handler) {
  final calls = <MethodCall>[];
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('pharos/control'), (c) async {
    calls.add(c);
    return handler(c);
  });
  addTearDown(() => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('pharos/control'), null));
  return calls;
}
