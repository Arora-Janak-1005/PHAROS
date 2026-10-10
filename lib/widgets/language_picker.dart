import 'package:flutter/material.dart';
import '../language.dart';

/// English | हिन्दी | ਪੰਜਾਬੀ. Choosing one switches the whole app at once and is saved with the other preferences.
class LanguagePicker extends StatelessWidget {
  const LanguagePicker({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale>(
      valueListenable: AppLang.locale,
      builder: (_, locale, _) => SizedBox(
        width: double.infinity,
        child: SegmentedButton<String>(
          showSelectedIcon: false,
          segments: [for (final e in AppLang.names.entries) ButtonSegment(value: e.key, label: Text(e.value))],
          selected: {locale.languageCode},
          onSelectionChanged: (s) => AppLang.set(s.first),
        ),
      ),
    );
  }
}
