import 'package:flutter/material.dart';
import '../advice.dart';
import '../l10n/app_localizations.dart';

/// Shown on the home screen for 30 minutes after a scam verdict: the way back to "what to do now" once the call is over.
class ScamFollowUp extends StatelessWidget {
  const ScamFollowUp({super.key, required this.tags, required this.onClose});

  final Set<String> tags;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 8, 4, 12),
      decoration: BoxDecoration(
        color: Colors.red.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.red, width: 1.5),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.warning_amber_rounded, color: Colors.red),
          const SizedBox(width: 10),
          Expanded(child: Text(t.adviceFollowUp, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF7F1D1D)))),
          IconButton(onPressed: onClose, icon: const Icon(Icons.close, size: 20), tooltip: t.adviceClose),
        ]),
        Padding(
          padding: const EdgeInsets.only(right: 10),
          child: FilledButton(
            onPressed: () => showAdviceSheet(context, tags),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: Text(t.adviceButton),
          ),
        ),
      ]),
    );
  }
}
