import 'package:flutter/material.dart';
import 'l10n/app_localizations.dart';

/// Sending call audio off the phone needs an explicit yes every time it is switched on (Preferences, the checklist and the home banner all ask here).
Future<bool> askEngineConsent(BuildContext context) async {
  final t = AppLocalizations.of(context);
  return await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(t.consentTitle),
          content: Text(t.consentBody),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(t.cancel)),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(t.consentTurnOn)),
          ],
        ),
      ) ??
      false;
}
