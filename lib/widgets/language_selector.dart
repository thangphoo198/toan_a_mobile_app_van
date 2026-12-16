import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/language_provider.dart';

/// Native language names stay readable regardless of the current selection.
class LanguageSelector extends StatelessWidget {
  const LanguageSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final language = context.watch<LanguageProvider>();
    return SegmentedButton<String>(
      segments: const [
        ButtonSegment(value: 'vi', label: Text('🇻🇳 Tiếng Việt')),
        ButtonSegment(value: 'en', label: Text('🇬🇧 English')),
      ],
      selected: {language.code},
      onSelectionChanged: (selection) => language.setLanguage(selection.first),
      style: SegmentedButton.styleFrom(
        minimumSize: const Size(0, 44),
        visualDensity: VisualDensity.compact,
      ),
    );
  }
}
