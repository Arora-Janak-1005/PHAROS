import 'dart:async';
import 'package:flutter/material.dart';
import '../tracking.dart';
import '../advice.dart';
import '../developer.dart';
import '../l10n/app_localizations.dart';
import '../native/pharos_native.dart';
import '../widgets/app_drawer.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final List<String> logs = [];
  final List<double> levels = List.filled(40, -120.0, growable: true);
  Map<String, dynamic> st = {};
  Map<String, dynamic>? verdict;
  bool feedbackSent = false;
  bool? engineOk; // null until the engine has answered (or failed) at least once
  String heard = '';
  int engineMs = 0;
  String lastChunk = '--';

  StreamSubscription<Map<String, dynamic>>? _sub;
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _sub = PharosNative.events.listen(_onEvent);
    _refresh();
  }

  @override
  void dispose() {
    _sub?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  /// Events only report changes, so ask for the current state when the screen opens (e.g. mid-call).
  Future<void> _refresh() async {
    try {
      final s = await PharosNative.status();
      if (!mounted) return;
      setState(() {
        st = s;
        if (logs.isEmpty) logs.addAll((s['logs'] as List).cast<String>());
      });
      _scrollToBottom();
    } catch (e) {
      if (mounted) setState(() => logs.add('[ERR] status failed: $e'));
    }
  }

  void _onEvent(Map<String, dynamic> e) {
    if (!mounted) return;
    setState(() {
      switch (e['type']) {
        case 'log':
          logs.add(e['msg'] as String);
          if (logs.length > 300) logs.removeAt(0);
        case 'state':
          // A new call is starting: the verdict, the engine card and the answer buttons all belonged to the previous call.
          final before = (st['call'] as String?) ?? 'none';
          final after = (e['call'] as String?) ?? before;
          if (before == 'none' && after != 'none') {
            verdict = null;
            feedbackSent = false;
            engineOk = null;
            heard = '';
          }
          st = {...st, ...e};
        case 'level':
          final db = (e['db'] as num).toDouble();
          levels
            ..add(db)
            ..removeAt(0);
          st = {...st, 'levelDb': db};
        case 'chunk':
          st = {...st, 'chunks': ((st['chunks'] as num?) ?? 0) + 1};
          lastChunk = '#${e['index']} ${e['channel']}  ${((e['durMs'] as num) / 1000).toStringAsFixed(1)} s  '
              '${(e['rmsDb'] as num).toStringAsFixed(0)} dB  ${e['source']}${e['final'] == true ? '  (final)' : ''}';
        case 'engine':
          engineOk = e['ok'] == true;
          if (engineOk == true) {
            heard = (e['text'] as String?) ?? '';
            engineMs = (e['rttMs'] as num?)?.toInt() ?? 0;
          }
        case 'verdict':
          verdict = e;
          feedbackSent = false;
        case 'feedback':
          // answered from a notification button
          if (verdict != null && verdict!['callId'] == e['callId']) feedbackSent = true;
      }
    });
    if (e['type'] == 'log') _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  bool get _recording => st['recording'] == true;
  String get _call => (st['call'] as String?) ?? 'none';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('PHAROS'), centerTitle: true),
      drawer: const AppDrawer(),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildStatus(),
            if (verdict != null) ...[const SizedBox(height: 12), _buildVerdict()],
            const SizedBox(height: 16),
            _buildMetrics(),
            if (engineOk != null) ...[const SizedBox(height: 12), _buildEngine()],
            const SizedBox(height: 16),
            _buildWaveform(),
            const SizedBox(height: 16),
            // the raw log and the test buttons are developer tools (lib/developer.dart)
            if (isDeveloper) ...[Expanded(child: _buildTerminal()), const SizedBox(height: 12), _buildControls()] else const Spacer(),
          ],
        ),
      ),
    );
  }

  BoxDecoration _card() => BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      );

  Widget _buildStatus() {
    final t = AppLocalizations.of(context);
    final callColor = switch (_call) {
      'none' => Colors.grey,
      'voip' => Colors.deepPurple,
      _ => Colors.redAccent,
    };
    final callText = switch (_call) {
      'none' => t.dashIdle,
      'cellular' => t.dashCellular,
      'voip' => t.dashVoip,
      'manual' => t.dashManual,
      _ => _call.toUpperCase(),
    };
    final capColor = _recording ? Theme.of(context).colorScheme.primary : Colors.grey;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _card(),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _chip(t.dashCall, callText, callColor),
          _chip(t.dashCapture, _recording ? t.dashRecording : t.dashSleeping, capColor),
          _chip(t.dashService, st['service'] == true ? t.dashOn : t.dashOff, st['service'] == true ? Colors.green : Colors.orange),
        ],
      ),
    );
  }

  Widget _chip(String label, String value, Color color) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: color),
          ),
          child: Text(value, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12)),
        ),
      ],
    );
  }

  Widget _buildVerdict() {
    final t = AppLocalizations.of(context);
    final level = verdict!['level'] as String;
    final color = switch (level) {
      'scam' => Colors.red,
      'warn' => Colors.orange,
      _ => Colors.green,
    };
    final title = switch (level) {
      'scam' => t.verdictScam,
      'warn' => t.verdictWarn,
      _ => t.verdictSafe,
    };
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color),
      ),
      child: Row(
        children: [
          Icon(level == 'safe' ? Icons.verified_user : Icons.warning_amber_rounded, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$title  ${(((verdict!['score'] as num) * 100)).round()}%',
                    style: TextStyle(color: color, fontWeight: FontWeight.bold, letterSpacing: tracking(context, 1.2))),
                Text(verdict!['reason'] as String, style: const TextStyle(fontSize: 13)),
                if (level == 'scam')
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: FilledButton.tonal(
                      onPressed: () => showAdviceSheet(context, parseTags(verdict!['tags'])),
                      style: FilledButton.styleFrom(foregroundColor: Colors.red.shade800),
                      child: Text(t.adviceButton),
                    ),
                  ),
                const SizedBox(height: 4),
                // Was the engine right? The answer tunes how sensitive it is for this user (needs the engine switched on).
                feedbackSent
                    ? Text(t.fbThanks, style: const TextStyle(fontSize: 12, color: Colors.grey))
                    : Wrap(
                        spacing: 8,
                        children: [
                          TextButton(onPressed: () => _feedback('scam'), child: Text(t.fbRealScam)),
                          TextButton(onPressed: () => _feedback('safe'), child: Text(t.fbFalseAlarm)),
                        ],
                      ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _feedback(String label) async {
    await PharosNative.sendFeedback(verdict!['callId'] as String, label);
    if (mounted) setState(() => feedbackSent = true);
  }

  /// Engine link status and the last thing it heard: shows the AI is listening and what it based its verdict on.
  Widget _buildEngine() {
    final t = AppLocalizations.of(context);
    final ok = engineOk == true;
    final color = ok ? Colors.green : Colors.red;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: _card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(Icons.circle, size: 10, color: color),
            const SizedBox(width: 8),
            Expanded(
              child: Text(ok ? t.engineOnline((engineMs / 1000).toStringAsFixed(1)) : t.engineUnreachable,
                  style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12)),
            ),
          ]),
          if (ok && heard.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(t.engineHeard(heard), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: Colors.black54)),
          ],
        ],
      ),
    );
  }

  Widget _buildMetrics() {
    final t = AppLocalizations.of(context);
    final src = (st['source'] as String?) ?? '';
    final db = (st['levelDb'] as num?)?.toDouble();
    return Row(
      children: [
        Expanded(
          child: _metric(t.metricSource, src.isEmpty ? '--' : src.contains('+') ? t.metricSplit : src.replaceFirst('VOICE_', 'V_'), Icons.mic),
        ),
        const SizedBox(width: 12),
        Expanded(child: _metric(t.metricChunks, '${st['chunks'] ?? 0}', Icons.layers)),
        const SizedBox(width: 12),
        Expanded(child: _metric(t.metricLevel, _recording && db != null ? '${db.round()} dB' : '--', Icons.graphic_eq)),
      ],
    );
  }

  Widget _metric(String title, String value, IconData icon) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: scheme.primary,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: scheme.primary.withValues(alpha: 0.3), blurRadius: 15, offset: const Offset(0, 8))],
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.cyanAccent, size: 24),
          const SizedBox(height: 8),
          Text(title, style: TextStyle(color: Colors.white70, fontSize: 10, letterSpacing: tracking(context, 1.5))),
          const SizedBox(height: 4),
          FittedBox(
            child: Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildWaveform() {
    return Container(
      height: 80,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: _card(),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: levels.map((db) {
          final normalized = ((db + 60) / 60).clamp(0.0, 1.0); // -60..0 dBFS, speech sits around -35..-15
          return AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: 4,
            height: 4.0 + normalized * 60.0,
            decoration: BoxDecoration(
              color: _recording ? Theme.of(context).colorScheme.secondary : Colors.grey.shade300,
              borderRadius: BorderRadius.circular(4),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTerminal() {
    final t = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: _card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.lastChunk(lastChunk),
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF0F172A))),
          const Divider(height: 12),
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              itemCount: logs.length,
              itemBuilder: (context, i) {
                final line = logs[i];
                final color = line.contains('[ERR]')
                    ? Colors.redAccent
                    : line.contains('[WARN]') || line.contains('[VERDICT]')
                        ? Colors.orange.shade800
                        : const Color(0xFF475569);
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2.0),
                  child: Text(line, style: TextStyle(color: color, fontSize: 12, fontFamily: 'monospace')),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControls() {
    final t = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        ElevatedButton(
          onPressed: () => _recording ? PharosNative.forceStop() : PharosNative.forceStart(),
          style: ElevatedButton.styleFrom(
            backgroundColor: _recording ? Colors.red.shade50 : scheme.secondary.withValues(alpha: 0.1),
            foregroundColor: _recording ? Colors.red : scheme.secondary,
            side: BorderSide(color: _recording ? Colors.red.shade200 : scheme.secondary.withValues(alpha: 0.3)),
            elevation: 0,
            minimumSize: const Size(double.infinity, 52),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
          child: Text(_recording ? t.captureStop : t.captureStart,
              textAlign: TextAlign.center, style: TextStyle(letterSpacing: tracking(context, 1.5), fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => PharosNative.simulateAlert('warn'),
                icon: const Icon(Icons.warning_amber_rounded, color: Colors.orange),
                label: Text(t.testWarning),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => PharosNative.simulateAlert('scam'),
                icon: const Icon(Icons.gpp_bad, color: Colors.red),
                label: Text(t.testScam),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
