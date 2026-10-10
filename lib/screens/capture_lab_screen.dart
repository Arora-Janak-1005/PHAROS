import 'dart:async';
import 'package:flutter/material.dart';
import '../native/pharos_native.dart';

/// Measures which Android audio sources actually deliver call audio on THIS phone.
/// Start a call (cellular, then WhatsApp), press Run, keep the other side talking.
class CaptureLabScreen extends StatefulWidget {
  const CaptureLabScreen({super.key});

  @override
  State<CaptureLabScreen> createState() => _CaptureLabScreenState();
}

class _CaptureLabScreenState extends State<CaptureLabScreen> {
  final List<Map<String, dynamic>> results = [];
  Map<String, dynamic> st = {};
  Map<String, dynamic> cfg = {};
  bool running = false;
  StreamSubscription<Map<String, dynamic>>? _sub;

  @override
  void initState() {
    super.initState();
    _sub = PharosNative.events.listen((e) {
      if (!mounted) return;
      if (e['type'] == 'probe') {
        setState(() => results.add(Map<String, dynamic>.from(e['result'] as Map)));
      } else if (e['type'] == 'probe_done') {
        setState(() => running = false);
      }
    });
    _refresh();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  Future<void> _refresh() async {
    final s = await PharosNative.status();
    if (mounted) {
      setState(() {
        st = s;
        cfg = Map<String, dynamic>.from(s['config'] as Map);
      });
    }
  }

  Future<void> _run() async {
    await _refresh();
    setState(() {
      results.clear();
      running = true;
    });
    await PharosNative.runProbe();
  }

  Future<void> _use(String key, String source) async {
    // Choosing one specific source for cellular means "one mixed track", so turn splitting off.
    final c = await PharosNative.setConfig({key: source, if (key == 'sourceCall') 'splitCall': false});
    if (mounted) setState(() => cfg = c);
  }

  String _verdict(Map<String, dynamic> r) {
    if (r['ok'] != true) return 'UNAVAILABLE';
    return (r['peak'] as num) == 0 ? 'SILENT' : 'AUDIO';
  }

  Color _color(String v) => switch (v) {
        'AUDIO' => Colors.green.shade700,
        'SILENT' => Colors.orange.shade800,
        _ => Colors.red.shade400,
      };

  @override
  Widget build(BuildContext context) {
    final privileged = st['privileged'] == true;
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(title: const Text('CAPTURE LAB'), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Icon(privileged ? Icons.verified : Icons.lock_outline, color: privileged ? Colors.green : Colors.orange),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      privileged
                          ? 'Privileged: call-audio sources are allowed.'
                          : 'Not privileged: only mic-type sources can work. Install as a system app (tools/privapp.sh) to unlock call audio.',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ]),
                const SizedBox(height: 8),
                Text('${st['device'] ?? ''}   audio mode: ${st['audioMode'] ?? '?'}  (2 = cellular call, 3 = VoIP call)',
                    style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                const SizedBox(height: 12),
                const Text(
                  '1. Start a call and keep the other person talking.\n'
                  '2. Press RUN. Every source is recorded for 3 s (about 30 s total).\n'
                  '3. AUDIO = real signal, SILENT = the phone muted it, UNAVAILABLE = could not open.\n'
                  '4. Pick the best source per call type. Repeat for a WhatsApp call.',
                  style: TextStyle(fontSize: 13, height: 1.5),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: running ? null : _run,
            icon: running
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.science),
            label: Text(running ? 'PROBING...' : 'RUN PROBE'),
            style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 52)),
          ),
          const SizedBox(height: 16),
          for (final r in results) _row(r),
          if (results.isNotEmpty && !running)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                'Recordings: Android/data/com.example.pharos/files/probe  (adb pull to listen).',
                style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
              ),
            ),
        ],
      ),
    );
  }

  Widget _row(Map<String, dynamic> r) {
    final v = _verdict(r);
    final name = r['name'] as String;
    final usable = v != 'UNAVAILABLE';
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _color(v).withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(name, style: const TextStyle(fontWeight: FontWeight.bold))),
              Text(v, style: TextStyle(color: _color(v), fontWeight: FontWeight.bold, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            usable
                ? 'peak ${r['peak']}   rms ${(r['rmsDb'] as num).toStringAsFixed(1)} dBFS'
                : '${r['error']}',
            style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
          ),
          if (usable)
            Wrap(
              spacing: 8,
              children: [
                _pick('Use for cellular', 'sourceCall', name),
                _pick('Use for VoIP', 'sourceVoip', name),
              ],
            ),
        ],
      ),
    );
  }

  Widget _pick(String label, String key, String source) {
    final selected = cfg[key] == source;
    return TextButton.icon(
      onPressed: () => _use(key, source),
      icon: Icon(selected ? Icons.check_circle : Icons.circle_outlined, size: 16),
      label: Text(label, style: const TextStyle(fontSize: 12)),
    );
  }
}
