import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../native/pharos_native.dart';
import 'capture_lab_screen.dart';

/// Developer tools: only reachable from the drawer on the developer's own number (lib/developer.dart). English only.
class DeveloperScreen extends StatefulWidget {
  const DeveloperScreen({super.key});

  @override
  State<DeveloperScreen> createState() => _DeveloperScreenState();
}

class _DeveloperScreenState extends State<DeveloperScreen> {
  Map<String, dynamic> st = {};
  final List<String> logs = [];
  StreamSubscription<Map<String, dynamic>>? _sub;

  @override
  void initState() {
    super.initState();
    _sub = PharosNative.events.listen((e) {
      if (!mounted) return;
      setState(() {
        if (e['type'] == 'log') {
          logs.add(e['msg'] as String);
          if (logs.length > 200) logs.removeAt(0);
        } else if (e['type'] == 'state') {
          st = {...st, ...e};
        }
      });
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
    if (!mounted) return;
    setState(() {
      st = s;
      logs
        ..clear()
        ..addAll((s['logs'] as List).cast<String>());
    });
  }

  Map<String, dynamic> get _cfg => Map<String, dynamic>.from((st['config'] as Map?) ?? {});
  bool get _recording => st['recording'] == true;

  Widget _card(String title, Widget child) => Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade200)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF0F172A))),
          const SizedBox(height: 10),
          child,
        ]),
      );

  Widget _row(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(width: 110, child: Text(k, style: const TextStyle(color: Color(0xFF64748B), fontSize: 13))),
          Expanded(child: SelectableText(v, style: const TextStyle(fontSize: 13, fontFamily: 'monospace', color: Color(0xFF0F172A)))),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final c = _cfg;
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('DEVELOPER TOOLS', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2, color: Color(0xFF0F172A), fontSize: 18)),
        centerTitle: true,
        actions: [IconButton(onPressed: _refresh, icon: const Icon(Icons.refresh), tooltip: 'Refresh')],
      ),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        _card(
          'App and phone',
          Column(children: [
            _row('device', '${st['device'] ?? '?'}'),
            _row('version', '${st['version'] ?? '?'}'),
            _row('privileged', '${st['privileged']}  (call-audio sources ${st['privileged'] == true ? 'allowed' : 'not allowed'})'),
            _row('service', '${st['service']}   call: ${st['call']}   recording: ${st['recording']}'),
            _row('audio mode', '${st['audioMode']}'),
            _row('source', '${st['source'] ?? ''}   chunks: ${st['chunks']}'),
            _row('chunk', '${c['chunkSec']} s + ${c['overlapSec']} s overlap, split: ${c['splitCall']}'),
            _row('engine', '${c['engineOn'] == true ? 'on' : 'off'}  ${c['engineUrl'] ?? ''}  token set: ${c['engineTokenSet']}'),
            _row('language', '${c['lang']}'),
            _row('scam tags', '${st['scamTags']}'),
          ]),
        ),
        _card(
          'Test notifications',
          Wrap(spacing: 8, runSpacing: 8, children: [
            OutlinedButton(onPressed: () => PharosNative.simulateAlert('warn'), child: const Text('Warning alert')),
            OutlinedButton(onPressed: () => PharosNative.simulateAlert('scam'), child: const Text('Scam alert')),
            OutlinedButton(onPressed: () => PharosNative.simulateSummary('scam'), child: const Text('Summary: scam')),
            OutlinedButton(onPressed: () => PharosNative.simulateSummary('safe'), child: const Text('Summary: safe')),
            OutlinedButton(onPressed: PharosNative.simulateDown, child: const Text('Engine unreachable')),
          ]),
        ),
        _card(
          'Capture',
          Column(children: [
            FilledButton(
              onPressed: () async {
                await (_recording ? PharosNative.forceStop() : PharosNative.forceStart());
                await Future<void>.delayed(const Duration(milliseconds: 500));
                _refresh();
              },
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(46), backgroundColor: _recording ? Colors.red : null),
              child: Text(_recording ? 'Stop test capture' : 'Start test capture (microphone)'),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Keep chunks on disk'),
              subtitle: const Text('Last 100 chunks as WAV under Android/data/com.example.pharos/files/chunks'),
              value: c['keepChunks'] == true,
              onChanged: (v) async {
                await PharosNative.setConfig({'keepChunks': v});
                _refresh();
              },
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.science, color: Color(0xFF2563EB)),
              title: const Text('Capture Lab'),
              subtitle: Text('Cellular: ${c['sourceCall']}   VoIP: ${c['sourceVoip']}'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CaptureLabScreen())),
            ),
          ]),
        ),
        _card(
          'Log (last ${logs.length} lines)',
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () => Clipboard.setData(ClipboardData(text: logs.join('\n'))),
                icon: const Icon(Icons.copy, size: 16),
                label: const Text('Copy'),
              ),
            ),
            SizedBox(
              height: 320,
              child: ListView.builder(
                reverse: true,
                itemCount: logs.length,
                itemBuilder: (_, i) {
                  final line = logs[logs.length - 1 - i];
                  final color = line.contains('[ERR]') ? Colors.redAccent : (line.contains('[WARN]') || line.contains('[VERDICT]') ? Colors.orange.shade800 : const Color(0xFF475569));
                  return SelectableText(line, style: TextStyle(color: color, fontSize: 11.5, fontFamily: 'monospace'));
                },
              ),
            ),
          ]),
        ),
      ]),
    );
  }
}
