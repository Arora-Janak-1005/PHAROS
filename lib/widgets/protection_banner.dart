import 'package:flutter/material.dart';
import '../tracking.dart';
import '../l10n/app_localizations.dart';
import '../protection.dart';

String issueText(AppLocalizations t, Issue i) => switch (i) {
      Issue.mic => t.issueMic,
      Issue.service => t.issueService,
      Issue.engineOff => t.issueEngineOff,
      Issue.engineUnset => t.issueEngineUnset,
      Issue.engineDown => t.issueEngineDown,
      Issue.notif => t.issueNotif,
      Issue.notPriv => t.issueNotPriv,
    };

/// The label of the one-tap fix, or null when the app cannot fix it by itself.
String? fixLabel(AppLocalizations t, Issue i) => switch (i) {
      Issue.mic => t.fixAllowMic,
      Issue.service => t.fixStart,
      Issue.engineOff => t.fixTurnOn,
      Issue.engineUnset => t.fixSetEngine,
      Issue.engineDown => t.fixRetry,
      Issue.notif => t.fixAllowNotif,
      Issue.notPriv => null,
    };

/// Home-screen status: whether calls are really being checked right now, and if not, why and what to tap.
class ProtectionBanner extends StatelessWidget {
  const ProtectionBanner({super.key, required this.snap, required this.busy, required this.onFix, required this.onDetails});

  final Snapshot? snap;
  final bool busy; // a fix or a re-check is running
  final void Function(Issue) onFix;
  final VoidCallback onDetails;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final level = snap?.level ?? Level.checking;
    final (color, icon, title) = switch (level) {
      Level.checking => (Colors.blueGrey, Icons.hourglass_top, t.protChecking),
      Level.ok => (Colors.green, Icons.verified_user, t.protOk),
      Level.limited => (Colors.orange, Icons.shield_outlined, t.protLimited),
      Level.bad => (Colors.red, Icons.gpp_bad, t.protBad),
    };
    final issues = snap?.issues ?? const <Issue>[];
    final first = issues.isEmpty ? null : issues.first;
    final sub = switch (level) {
      Level.checking => null,
      Level.ok => t.protOkSub,
      _ => first == null ? null : issueText(t, first),
    };
    final fix = first == null ? null : fixLabel(t, first);
    return Semantics(
      container: true,
      child: Material(
        color: color.withValues(alpha: 0.08),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: color, width: 1.5)),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onDetails,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  level == Level.checking
                      ? SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: color))
                      : Icon(icon, color: color, size: 26),
                  const SizedBox(width: 12),
                  Expanded(child: Text(title, style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 18, letterSpacing: tracking(context, 1)))),
                  Icon(Icons.chevron_right, color: color),
                ]),
                if (sub != null) ...[
                  const SizedBox(height: 8),
                  Text(sub, style: const TextStyle(fontSize: 13.5, height: 1.4, color: Color(0xFF334155))),
                ],
                if (fix != null && level != Level.ok) ...[
                  const SizedBox(height: 10),
                  FilledButton(
                    onPressed: busy ? null : () => onFix(first!),
                    style: FilledButton.styleFrom(backgroundColor: color),
                    child: busy
                        ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : Text(fix),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
