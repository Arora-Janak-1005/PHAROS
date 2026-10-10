import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'l10n/app_localizations.dart';

/// The native side describes what a scam call was about as comma-separated tags (otp, money, remote, threat, secret, authority, urgent, voice).
Set<String> parseTags(Object? s) => ((s as String?) ?? '').split(',').where((x) => x.isNotEmpty).toSet();

/// What to do after a scam call, most urgent first: the general step, then one line for each thing the caller did.
List<String> adviceLines(AppLocalizations t, Set<String> tags) => [
      t.adviceAlways,
      if (tags.contains('otp')) t.adviceOtp,
      if (tags.contains('money')) t.adviceMoney,
      if (tags.contains('remote')) t.adviceRemote,
      if (tags.contains('threat')) t.adviceThreat,
      if (tags.contains('secret')) t.adviceSecret,
      if (tags.contains('authority')) t.adviceAuthority,
      if (tags.contains('urgent')) t.adviceUrgent,
      if (tags.contains('voice')) t.adviceVoice,
    ];

/// "What to do now": advice for this call plus one tap to the 1930 cyber-fraud helpline (opens the dialer; the user presses call) and to cybercrime.gov.in.
Future<void> showAdviceSheet(BuildContext context, Set<String> tags) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _AdviceSheet(tags),
    );

class _AdviceSheet extends StatefulWidget {
  const _AdviceSheet(this.tags);
  final Set<String> tags;

  @override
  State<_AdviceSheet> createState() => _AdviceSheetState();
}

class _AdviceSheetState extends State<_AdviceSheet> {
  bool _failed = false;

  Future<void> _open(Uri uri) async {
    bool ok;
    try {
      ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      ok = false;
    }
    if (!ok && mounted) setState(() => _failed = true);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final lines = adviceLines(t, widget.tags);
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.88),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              const Icon(Icons.gpp_bad, color: Colors.red, size: 28),
              const SizedBox(width: 10),
              Expanded(child: Text(t.adviceTitle, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)))),
            ]),
            const SizedBox(height: 6),
            Text(t.adviceSub, style: const TextStyle(fontSize: 13, color: Color(0xFF64748B))),
            const SizedBox(height: 14),
            for (var i = 0; i < lines.length; i++)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  CircleAvatar(radius: 12, backgroundColor: Colors.red.withValues(alpha: 0.12), child: Text('${i + 1}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.red))),
                  const SizedBox(width: 12),
                  Expanded(child: Text(lines[i], style: const TextStyle(fontSize: 14.5, height: 1.45, color: Color(0xFF334155)))),
                ]),
              ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: () => _open(Uri(scheme: 'tel', path: '1930')),
              icon: const Icon(Icons.call),
              label: Text(t.adviceCall),
              style: FilledButton.styleFrom(backgroundColor: Colors.red, minimumSize: const Size.fromHeight(50)),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => _open(Uri.parse('https://cybercrime.gov.in')),
              icon: const Icon(Icons.open_in_new),
              label: Text(t.adviceReport),
              style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
            ),
            if (_failed) Padding(padding: const EdgeInsets.only(top: 10), child: Text(t.adviceFailed, style: TextStyle(color: Colors.red.shade700, fontSize: 13))),
            TextButton(onPressed: () => Navigator.pop(context), child: Text(t.adviceClose)),
          ]),
        ),
      ),
    );
  }
}
