import 'package:flutter/widgets.dart';

/// Letter-spacing looks right on Latin capitals but pulls Hindi and Punjabi letters away from their vowel signs, so it is dropped outside English.
double tracking(BuildContext context, double v) => Localizations.localeOf(context).languageCode == 'en' ? v : 0;

/// The same for a person's name: spaced out only when it is written in Latin letters.
double nameTracking(String name, double v) => name.codeUnits.every((c) => c < 0x250) ? v : 0;
