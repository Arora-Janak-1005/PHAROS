import 'package:flutter/material.dart';
import '../tracking.dart';
import 'package:permission_handler/permission_handler.dart';
import '../developer.dart';
import '../engine_consent.dart';
import '../l10n/app_localizations.dart';
import '../native/pharos_native.dart';
import '../widgets/language_picker.dart';
import 'capture_lab_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> with WidgetsBindingObserver {
  bool micGranted = false;
  bool notificationGranted = false;
  bool privileged = false;
  Map<String, dynamic> cfg = {};
  final _url = TextEditingController();
  final _token = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _check();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _url.dispose();
    _token.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _check();
  }

  Future<void> _check() async {
    final mic = await Permission.microphone.isGranted;
    final notif = await Permission.notification.isGranted;
    final st = await PharosNative.status();
    if (!mounted) return;
    setState(() {
      micGranted = mic;
      notificationGranted = notif;
      privileged = st['privileged'] == true;
      cfg = Map<String, dynamic>.from(st['config'] as Map);
      if (_url.text.isEmpty) _url.text = (cfg['engineUrl'] as String?) ?? '';
    });
  }

  Future<void> _set(String key, Object value) async {
    final c = await PharosNative.setConfig({key: value});
    if (mounted) setState(() => cfg = c);
  }

  Future<void> _saveEngine({bool test = false}) async {
    final t = AppLocalizations.of(context);
    final c = await PharosNative.setConfig({'engineUrl': _url.text.trim(), if (_token.text.trim().isNotEmpty) 'engineToken': _token.text.trim()});
    if (!mounted) return;
    _token.clear();
    setState(() => cfg = c);
    final msg = test ? (await PharosNative.testEngine()).msg : t.setSaved;
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  /// Sending call audio off the phone needs an explicit yes every time it is switched on.
  Future<void> _toggleEngine(bool on) async {
    if (!on) return _set('engineOn', false);
    if (await askEngineConsent(context)) await _set('engineOn', true);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final chunkSec = (cfg['chunkSec'] as num?)?.toInt() ?? 3;
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text(t.setTitle, style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: tracking(context, 2), color: Color(0xFF0F172A))),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24.0),
        children: [
          _header(t.setLanguage),
          _card(Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const LanguagePicker(),
              const SizedBox(height: 8),
              Text(t.setLanguageHint, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
            ],
          )),
          _header(t.setPermHeader),
          Text(t.setPermHint, style: const TextStyle(fontSize: 14, color: Color(0xFF64748B))),
          const SizedBox(height: 16),
          _tile(t.setMic, Icons.mic, micGranted, onTap: openAppSettings),
          _tile(t.setNotif, Icons.notifications, notificationGranted, onTap: openAppSettings),
          _tile(t.setPriv, Icons.admin_panel_settings, privileged, sub: privileged ? t.setPrivOk : t.setPrivNo),
          const SizedBox(height: 16),
          _header(t.setCapture),
          const SizedBox(height: 8),
          _card(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t.setChunk, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                const SizedBox(height: 8),
                SegmentedButton<int>(
                  segments: const [
                    ButtonSegment(value: 3, label: Text('3 s')),
                    ButtonSegment(value: 5, label: Text('5 s')),
                    ButtonSegment(value: 10, label: Text('10 s')),
                  ],
                  selected: {chunkSec},
                  onSelectionChanged: (s) => _set('chunkSec', s.first),
                ),
                const SizedBox(height: 4),
                Text(t.setChunkHint, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
              ],
            ),
          ),
          _card(SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(t.setSplit, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(t.setSplitHint),
            value: cfg['splitCall'] != false,
            onChanged: (v) => _set('splitCall', v),
          )),
          _card(SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(t.setOverlap, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(t.setOverlapHint),
            value: ((cfg['overlapSec'] as num?) ?? 1) > 0,
            onChanged: (v) => _set('overlapSec', v ? 1 : 0),
          )),
          if (isDeveloper || cfg['keepChunks'] == true) // a developer tool, but never hide it while it is on
          _card(SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(t.setKeep, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(t.setKeepHint),
            value: cfg['keepChunks'] == true,
            onChanged: (v) => _set('keepChunks', v),
          )),
          _header(t.setEngine),
          _card(SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(t.setSend, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(t.setSendHint),
            value: cfg['engineOn'] == true,
            onChanged: _toggleEngine,
          )),
          _card(Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _url,
                style: _fieldText,
                keyboardType: TextInputType.url,
                autocorrect: false,
                decoration: InputDecoration(labelText: t.setAddress, hintText: 'http://192.168.1.5:8765'),
              ),
              TextField(
                controller: _token,
                style: _fieldText,
                obscureText: true,
                autocorrect: false,
                decoration: InputDecoration(labelText: t.setToken, hintText: cfg['engineTokenSet'] == true ? t.setTokenSaved : t.setTokenHint),
              ),
              const SizedBox(height: 12),
              Wrap(spacing: 12, runSpacing: 8, children: [
                FilledButton(onPressed: _saveEngine, child: Text(t.setSave)),
                OutlinedButton(onPressed: () => _saveEngine(test: true), child: Text(t.setSaveTest)),
              ]),
            ],
          )),
          if (isDeveloper)
          _card(ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.science, color: Color(0xFF2563EB)),
            title: Text(t.setCaptureLab, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(t.setCaptureLabSub('${cfg['sourceCall'] ?? '?'}', '${cfg['sourceVoip'] ?? '?'}')),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CaptureLabScreen())),
          )),
        ],
      ),
    );
  }

  // The app theme replaces the whole TextTheme, which left typed text in these fields without a colour (invisible on white).
  static const _fieldText = TextStyle(color: Color(0xFF0F172A));

  Widget _header(String t) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Text(t, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
      );

  Widget _card(Widget child) => Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: child,
      );

  Widget _tile(String title, IconData icon, bool ok, {VoidCallback? onTap, String? sub}) {
    final t = AppLocalizations.of(context);
    return _card(ListTile(
      contentPadding: EdgeInsets.zero,
      onTap: onTap,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: ok ? const Color(0xFF2563EB).withValues(alpha: 0.1) : Colors.grey.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: ok ? const Color(0xFF2563EB) : Colors.grey),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
      subtitle: Text(
        sub ?? (ok ? t.statusEnabled : t.statusDisabled),
        style: TextStyle(color: ok ? Colors.green.shade600 : Colors.red.shade400, fontWeight: FontWeight.w600),
      ),
    ));
  }
}
