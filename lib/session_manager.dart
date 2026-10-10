import 'package:flutter/foundation.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'account_store.dart';
import 'user_session.dart';

class SessionManager {
  static const Duration _sessionTimeout = Duration(minutes: 15);

  static Future<File> _getFile([String name = 'last_exit.txt']) async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/$name');
  }

  static Future<void> saveExitTime() async {
    try {
      final file = await _getFile();
      await file.writeAsString(DateTime.now().toIso8601String());
      debugPrint('[SESSION] Exit time saved successfully.');
    } catch (e) {
      debugPrint('[SESSION] Failed to save exit time: $e');
    }
  }

  /// Marks this account as the signed-in one. The number is remembered so that a restart inside the timeout shows the same person.
  static Future<void> signIn(String mobile, String name) async {
    UserSession.mobileNumber = mobile;
    UserSession.name = name;
    try {
      await (await _getFile('session_user.txt')).writeAsString(mobile);
    } catch (e) {
      debugPrint('[SESSION] Failed to save the signed-in user: $e');
    }
    await saveExitTime();
  }

  static Future<void> clear() async {
    UserSession.mobileNumber = '';
    UserSession.name = 'PHAROS AGENT';
    try {
      for (final n in ['last_exit.txt', 'session_user.txt']) {
        final file = await _getFile(n);
        if (await file.exists()) await file.delete();
      }
    } catch (e) {
      debugPrint('[SESSION] Failed to clear session: $e');
    }
  }

  /// True (and UserSession filled in) when the person was signed in less than the timeout ago and their account still exists.
  static Future<bool> restore() async {
    if (!await isSessionValid()) return false;
    try {
      final mobile = await (await _getFile('session_user.txt')).readAsString();
      final name = await AccountStore.nameOf(mobile);
      if (name == null) return false;
      UserSession.mobileNumber = mobile;
      UserSession.name = name;
      return true;
    } catch (e) {
      debugPrint('[SESSION] Could not restore the signed-in user: $e');
      return false;
    }
  }

  static Future<bool> isSessionValid() async {
    try {
      final file = await _getFile();
      if (!await file.exists()) {
        return false;
      }
      final dateStr = await file.readAsString();
      final lastExit = DateTime.parse(dateStr);
      final difference = DateTime.now().difference(lastExit);

      debugPrint('[SESSION] Last exit was ${difference.inMinutes} minutes ago.');
      return difference < _sessionTimeout;
    } catch (e) {
      debugPrint('[SESSION] Error reading session validity: $e');
      return false;
    }
  }
}
