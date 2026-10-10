import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:path_provider/path_provider.dart';

/// The local accounts on this phone, one per SIM number. Nothing leaves the device and there is no server: a password is kept only as a salted,
/// iterated SHA-256 hash in the app's private storage, next to the person's name. The mobile number is the SIM's own (see PharosNative.sims).
class AccountStore {
  static Directory? dirOverride; // tests point this at a temp folder

  static Future<File> _file() async => File('${(dirOverride ?? await getApplicationDocumentsDirectory()).path}/accounts.json');

  static Future<Map<String, dynamic>> _all() async {
    final f = await _file();
    if (!await f.exists()) return {};
    try {
      return jsonDecode(await f.readAsString()) as Map<String, dynamic>;
    } on FormatException {
      return {}; // unreadable file: nothing to recover, a new sign-up starts it again
    }
  }

  static Future<void> _save(Map<String, dynamic> all) async {
    final f = await _file();
    final tmp = File('${f.path}.tmp');
    await tmp.writeAsString(jsonEncode(all));
    await tmp.rename(f.path); // write-then-rename: a crash half way must not lose the other accounts
  }

  static String _hash(String password, String salt) {
    List<int> h = utf8.encode('$salt:$password');
    for (var i = 0; i < 20000; i++) {
      h = sha256.convert([...h, ...utf8.encode(salt)]).bytes;
    }
    return base64.encode(h);
  }

  static Map<String, String> _entry(String name, String password) {
    final salt = base64.encode(List<int>.generate(16, (_) => Random.secure().nextInt(256)));
    return {'name': name, 'salt': salt, 'hash': _hash(password, salt)};
  }

  static Future<bool> exists(String mobile) async => (await _all()).containsKey(mobile);

  static Future<String?> nameOf(String mobile) async => ((await _all())[mobile] as Map?)?['name'] as String?;

  /// Sign up. False when this number already has an account.
  static Future<bool> create(String mobile, String name, String password) async {
    final all = await _all();
    if (all.containsKey(mobile)) return false;
    all[mobile] = _entry(name, password);
    await _save(all);
    return true;
  }

  /// Log in: the person's name when the password is right, otherwise null.
  static Future<String?> login(String mobile, String password) async {
    final a = (await _all())[mobile] as Map?;
    return a != null && a['hash'] == _hash(password, a['salt'] as String) ? a['name'] as String : null;
  }

  /// Changes the name shown on the welcome screen. False when this number has no account.
  static Future<bool> setName(String mobile, String name) async {
    final all = await _all();
    final a = all[mobile] as Map?;
    if (a == null) return false;
    all[mobile] = {...Map<String, dynamic>.from(a), 'name': name};
    await _save(all);
    return true;
  }

  /// Forgot password: sets a new one and keeps the name. The caller only offers numbers of SIMs that are in the phone right now.
  static Future<bool> setPassword(String mobile, String password) async {
    final all = await _all();
    final a = all[mobile] as Map?;
    if (a == null) return false;
    all[mobile] = _entry(a['name'] as String, password);
    await _save(all);
    return true;
  }
}
