import 'dart:io';
import 'package:path_provider/path_provider.dart';

class SessionManager {
  static const Duration _sessionTimeout = Duration(minutes: 15);
  
  static Future<File> _getFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/last_exit.txt');
  }

  static Future<void> saveExitTime() async {
    try {
      final file = await _getFile();
      await file.writeAsString(DateTime.now().toIso8601String());
      print('[SESSION] Exit time saved successfully.');
    } catch (e) {
      print('[SESSION] Failed to save exit time: $e');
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
      
      print('[SESSION] Last exit was ${difference.inMinutes} minutes ago.');
      return difference < _sessionTimeout;
    } catch (e) {
      print('[SESSION] Error reading session validity: $e');
      return false;
    }
  }
}
