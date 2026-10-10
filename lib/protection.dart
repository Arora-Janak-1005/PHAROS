import 'package:permission_handler/permission_handler.dart';
import 'native/pharos_native.dart';

/// Why PHAROS may not be protecting the user, most important first.
enum Issue { mic, service, engineOff, engineUnset, engineDown, notif, notPriv }

enum Level { checking, ok, limited, bad }

/// What is true right now. The home banner and the setup checklist both read it, so they can never disagree.
class Snapshot {
  const Snapshot({
    this.mic = false,
    this.notif = false,
    this.phone = false,
    this.battery = false,
    this.service = false,
    this.privileged = false,
    this.engineOn = false,
    this.engineSet = false,
    this.engineUp,
    this.engineMsg = '',
    this.scamTags,
  });

  final bool mic, notif, phone, battery, service, privileged, engineOn, engineSet;

  /// Did the engine answer with the saved token? null = not known (nothing to test, or the test has not finished).
  final bool? engineUp;
  final String engineMsg;

  /// What the last scam verdict was about (comma-separated tags) for 30 minutes after it, else null: the home screen then offers "what to do now".
  final String? scamTags;

  static const total = 7; // the checklist steps

  /// Reasons the user is not fully protected. One fix at a time: without the microphone the service cannot run, so that is shown alone.
  List<Issue> get issues => [
        if (!mic) Issue.mic,
        if (mic && !service) Issue.service,
        if (!engineOn) Issue.engineOff,
        if (engineOn && !engineSet) Issue.engineUnset,
        if (engineOn && engineSet && engineUp == false) Issue.engineDown,
        if (!notif) Issue.notif,
        if (!privileged) Issue.notPriv,
      ];

  Level get level {
    final i = issues;
    if (i.any((x) => x != Issue.notif && x != Issue.notPriv)) return Level.bad;
    if (engineOn && engineSet && engineUp == null) return Level.checking; // everything else is fine, the engine has not answered yet
    return i.isEmpty ? Level.ok : Level.limited;
  }

  /// Checklist steps that are done.
  int get done => [mic, notif, phone, battery, privileged, engineSet && engineUp == true, engineOn].where((b) => b).length;

  /// Reads the real state from the phone. [probe] also asks the engine (a network call: up to a few seconds when it is unreachable).
  static Future<Snapshot> read({bool probe = true}) async {
    final st = await PharosNative.status();
    final cfg = Map<String, dynamic>.from(st['config'] as Map);
    final set = ((cfg['engineUrl'] as String?) ?? '').isNotEmpty && cfg['engineTokenSet'] == true;
    bool? up;
    var msg = '';
    if (probe && set) {
      final r = await PharosNative.testEngine();
      up = r.ok;
      msg = r.msg;
    }
    return Snapshot(
      mic: await Permission.microphone.isGranted,
      notif: await Permission.notification.isGranted,
      phone: await Permission.phone.isGranted,
      battery: await Permission.ignoreBatteryOptimizations.isGranted,
      service: st['service'] == true,
      privileged: st['privileged'] == true,
      engineOn: cfg['engineOn'] == true,
      engineSet: set,
      engineUp: up,
      engineMsg: msg,
      scamTags: st['scamTags'] as String?,
    );
  }
}
