import 'package:flutter/material.dart';
import 'native/pharos_native.dart';

/// The language of the app, the alerts and the notifications (en | hi | pa). It is saved with the other preferences on the native side
/// (SharedPreferences), because the notifications are built there and read the same value.
class AppLang {
  static const names = {'en': 'English', 'hi': 'हिन्दी', 'pa': 'ਪੰਜਾਬੀ'};
  static final locale = ValueNotifier<Locale>(const Locale('en'));

  /// At start-up: the saved choice, else the phone's language if it is Hindi or Punjabi, else English (decided natively).
  static Future<void> load() async {
    try {
      final c = await PharosNative.setConfig({});
      locale.value = Locale((c['lang'] as String?) ?? 'en');
    } catch (_) {} // no native side (tests): stay English
  }

  static Future<void> set(String code) async {
    locale.value = Locale(code);
    try {
      await PharosNative.setConfig({'lang': code});
    } catch (_) {}
  }
}
