import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';

/// One SIM in the phone and the number it reports (empty when the SIM and the carrier do not publish it).
class SimInfo {
  const SimInfo(this.slot, this.carrier, this.number);
  final int slot;
  final String carrier, number;

  /// The last 10 digits: the same key whether the carrier reports +91..., 91... or 0...
  String get key {
    final d = number.replaceAll(RegExp(r'\D'), '');
    return d.length > 10 ? d.substring(d.length - 10) : d;
  }
}

/// Why the SIM numbers could not be read. [code] is 'denied' | 'blocked' | 'other'; the screen words it in the user's language.
class SimError implements Exception {
  const SimError(this.code, [this.detail = '']);
  final String code, detail;
}

/// The result of "Save & test connection": [msg] is already in the user's language (it is written on the native side).
class EngineTest {
  const EngineTest(this.ok, this.msg);
  final bool ok;
  final String msg;
}

/// Thin bridge to the native capture service (android/.../PharosService.kt).
/// Events: state, level, chunk, log, verdict, engine, feedback, probe, probe_done (each a map with a 'type' key).
class PharosNative {
  static const _ctl = MethodChannel('pharos/control');
  static const _evt = EventChannel('pharos/events');

  static final Stream<Map<String, dynamic>> events =
      _evt.receiveBroadcastStream().map((e) => Map<String, dynamic>.from(e as Map));

  static Future<void> start() => _ctl.invokeMethod('startService');
  static Future<void> stop() => _ctl.invokeMethod('stopService');
  static Future<void> forceStart() => _ctl.invokeMethod('forceStart');
  static Future<void> forceStop() => _ctl.invokeMethod('forceStop');
  static Future<void> runProbe() => _ctl.invokeMethod('runProbe');

  static Future<void> simulateAlert(String level) =>
      _ctl.invokeMethod('simulateAlert', {'level': level, 'score': level == 'scam' ? 0.95 : 0.7});

  /// Developer tools: what the call summary and the "engine unreachable" notice look like.
  static Future<void> simulateSummary(String level) => _ctl.invokeMethod('simulateSummary', {'level': level});
  static Future<void> simulateDown() => _ctl.invokeMethod('simulateDown');

  /// The user's verdict on a call ('scam' or 'safe'); the engine adapts its alert thresholds from it.
  static Future<void> sendFeedback(String callId, String label) =>
      _ctl.invokeMethod('sendFeedback', {'callId': callId, 'label': label});

  /// Checks the saved engine address and token (Settings > Save & test connection, and the home status).
  static Future<EngineTest> testEngine() async {
    final m = Map<String, dynamic>.from(await _ctl.invokeMethod('testEngine') as Map);
    return EngineTest(m['ok'] == true, m['msg'] as String);
  }

  /// Opens the messaging app with [body] ready to send to [number]. False if no messaging app could be opened.
  static Future<bool> composeSms(String number, String body) async =>
      await _ctl.invokeMethod<bool>('composeSms', {'number': number, 'body': body}) ?? false;

  /// The SIMs in the phone right now. Asks for the Phone permission first; throws [SimError] if it is refused.
  static Future<List<SimInfo>> sims() async {
    final p = await Permission.phone.request();
    if (!p.isGranted) throw SimError(p.isPermanentlyDenied ? 'blocked' : 'denied');
    try {
      final l = await _ctl.invokeMethod<List>('sims') ?? [];
      return [for (final m in l) SimInfo(m['slot'] as int, m['carrier'] as String, m['number'] as String)];
    } on PlatformException catch (e) {
      throw SimError('other', e.message ?? '');
    }
  }

  static Future<Map<String, dynamic>> status() async =>
      Map<String, dynamic>.from(await _ctl.invokeMethod('status') as Map);

  /// Keys: chunkSec, overlapSec, sourceCall, sourceVoip, keepChunks, splitCall, engineOn, engineUrl, engineToken, lang. Returns the stored config.
  static Future<Map<String, dynamic>> setConfig(Map<String, Object> config) async =>
      Map<String, dynamic>.from(await _ctl.invokeMethod('setConfig', config) as Map);
}
