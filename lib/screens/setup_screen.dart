import 'package:flutter/material.dart';
import '../tracking.dart';
import 'package:permission_handler/permission_handler.dart';
import '../engine_consent.dart';
import '../l10n/app_localizations.dart';
import '../native/pharos_native.dart';
import '../protection.dart';
import '../protection_fixes.dart';
import '../user_session.dart';
import '../widgets/language_picker.dart';
import 'contact_screen.dart';
import 'settings_screen.dart';

/// First-run checklist: every step PHAROS needs, whether it is done, and a one-tap fix. Also says in plain words what PHAROS does with a call.
class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> with WidgetsBindingObserver {
  Snapshot? _snap;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  Future<void> _refresh() async {
    try {
      final s = await Snapshot.read();
      if (mounted) setState(() => _snap = s);
    } catch (e) {
      debugPrint('[PHAROS] status check failed: $e');
    }
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    await action();
    await _refresh();
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _toggleEngine(bool on) => _run(() async {
        if (on && !await askEngineConsent(context)) return;
        await PharosNative.setConfig({'engineOn': on});
      });

  Future<void> _openPrefs() => _run(() async {
        await Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()));
      });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = _snap;
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text(t.setupTitle, style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: tracking(context, 2), color: Color(0xFF0F172A))),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t.setupWelcome(UserSession.name), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Color(0xFF0F172A))),
            const SizedBox(height: 8),
            Text(t.setupIntro, style: const TextStyle(fontSize: 14, height: 1.5, color: Color(0xFF475569))),
            const SizedBox(height: 14),
            if (s != null) ...[
              Row(children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(value: s.done / Snapshot.total, minHeight: 10, backgroundColor: const Color(0xFFE2E8F0)),
                  ),
                ),
                const SizedBox(width: 12),
                Text('${s.done}/${Snapshot.total}', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
              ]),
            ],
          ])),
          _card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t.setLanguage, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
            const SizedBox(height: 10),
            const LanguagePicker(),
          ])),
          _header(t.setupSteps),
          if (s == null)
            const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()))
          else ...[
            _step(Icons.mic, t.stepMic, t.stepMicSub, s.mic,
                fix: () => _run(() async {
                      await askPermission(Permission.microphone);
                      await startListening();
                    })),
            _step(Icons.notifications_active, t.stepNotif, t.stepNotifSub, s.notif, fix: () => _run(() => askPermission(Permission.notification))),
            _step(Icons.sim_card, t.stepPhone, t.stepPhoneSub, s.phone, fix: () => _run(() => askPermission(Permission.phone))),
            _step(Icons.battery_saver, t.stepBattery, t.stepBatterySub, s.battery, fix: () => _run(() => askPermission(Permission.ignoreBatteryOptimizations))),
            _step(Icons.admin_panel_settings, t.stepPriv, s.privileged ? t.stepPrivOk : t.stepPrivNo, s.privileged, info: !s.privileged),
            _engineStep(t, s),
            _card(Row(children: [
              _badge(Icons.cloud_upload, s.engineOn),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(t.stepSwitch, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                  const SizedBox(height: 2),
                  Text(t.stepSwitchSub, style: const TextStyle(fontSize: 13, color: Color(0xFF64748B))),
                ]),
              ),
              Switch(value: s.engineOn, onChanged: _busy ? null : _toggleEngine),
            ])),
            if (s.done == Snapshot.total) _allSet(t),
          ],
          _header(t.setupHowTitle),
          _card(Column(children: [
            _how(Icons.hearing, t.setupHow1),
            _how(Icons.lock_outline, t.setupHow2),
            _how(Icons.notifications_active_outlined, t.setupHow3),
            _how(Icons.thumbs_up_down_outlined, t.setupHow4),
          ])),
          Center(
            child: TextButton.icon(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ContactScreen())),
              icon: const Icon(Icons.sms_outlined),
              label: Text(t.setupHelp),
            ),
          ),
        ],
      ),
    );
  }

  Widget _engineStep(AppLocalizations t, Snapshot s) {
    final up = s.engineUp;
    final ok = s.engineSet && up == true;
    final sub = !s.engineSet ? t.stepEngineUnset : (up == null ? t.stepEngineTesting : s.engineMsg);
    return _step(
      Icons.dns,
      t.stepEngine,
      sub,
      ok,
      bad: s.engineSet && up == false,
      actions: [
        if (!ok) FilledButton.tonal(onPressed: _busy ? null : _openPrefs, child: Text(t.stepOpenPrefs)),
        if (s.engineSet) OutlinedButton(onPressed: _busy ? null : () => _run(() async {}), child: Text(t.stepTest)),
      ],
    );
  }

  Widget _allSet(AppLocalizations t) => Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.green.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.green),
        ),
        child: Row(children: [
          const Icon(Icons.verified_user, color: Colors.green),
          const SizedBox(width: 12),
          Expanded(child: Text(t.setupAllSet, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF14532D)))),
        ]),
      );

  Widget _how(IconData icon, String text) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, size: 22, color: const Color(0xFF2563EB)),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 14, height: 1.45, color: Color(0xFF334155)))),
        ]),
      );

  Widget _badge(IconData icon, bool ok, {bool info = false, bool bad = false}) {
    final color = ok ? Colors.green : (bad ? Colors.red : (info ? Colors.orange : Colors.grey));
    return CircleAvatar(
      radius: 20,
      backgroundColor: color.withValues(alpha: 0.12),
      child: Icon(ok ? Icons.check : icon, color: color),
    );
  }

  /// One checklist step. [fix] gives it the standard button; [actions] replaces that with custom ones.
  Widget _step(IconData icon, String title, String sub, bool ok,
      {VoidCallback? fix, bool info = false, bool bad = false, List<Widget>? actions}) {
    final t = AppLocalizations.of(context);
    final buttons = actions ?? [if (!ok && fix != null) FilledButton.tonal(onPressed: _busy ? null : fix, child: Text(t.stepFix))];
    return _card(Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _badge(icon, ok, info: info, bad: bad),
      const SizedBox(width: 14),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
          const SizedBox(height: 2),
          Text(sub, style: TextStyle(fontSize: 13, height: 1.4, color: bad ? Colors.red.shade700 : const Color(0xFF64748B))),
          if (buttons.isNotEmpty) ...[const SizedBox(height: 8), Wrap(spacing: 8, runSpacing: 6, children: buttons)],
        ]),
      ),
      if (ok) Padding(padding: const EdgeInsets.only(left: 8, top: 10), child: Text(t.stepDone, style: TextStyle(color: Colors.green.shade700, fontWeight: FontWeight.w700, fontSize: 12))),
    ]));
  }

  Widget _header(String text) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 8, 4, 10),
        child: Text(text, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
      );

  Widget _card(Widget child) => Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: child,
      );
}
