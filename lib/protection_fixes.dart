import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'engine_consent.dart';
import 'native/pharos_native.dart';
import 'protection.dart';
import 'screens/settings_screen.dart';

/// Asks for a permission; if Android will not show the prompt again, sends the user to the app's settings page instead.
Future<void> askPermission(Permission p) async {
  final s = await p.request();
  if (s.isPermanentlyDenied) await openAppSettings();
}

/// Starts the listening service (needs the microphone permission; quietly does nothing without it).
Future<void> startListening() async {
  try {
    await PharosNative.start();
  } catch (e) {
    debugPrint('[PHAROS] service start failed: $e');
  }
}

/// The one-tap fix for a reason PHAROS is not protecting the user. Returns when the change has been made (the caller then re-reads the state).
Future<void> fixIssue(BuildContext context, Issue issue) async {
  switch (issue) {
    case Issue.mic:
      await askPermission(Permission.microphone);
      await startListening();
    case Issue.service:
      await startListening();
      await Future<void>.delayed(const Duration(milliseconds: 700)); // the service reports itself on a moment later
    case Issue.engineOff:
      if (await askEngineConsent(context)) await PharosNative.setConfig({'engineOn': true});
    case Issue.engineUnset:
      if (context.mounted) await Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()));
    case Issue.engineDown:
      break; // "check again": the caller re-reads the state, which tests the engine
    case Issue.notif:
      await askPermission(Permission.notification);
    case Issue.notPriv:
      break; // needs the privileged install, which cannot be done from inside the app
  }
}
