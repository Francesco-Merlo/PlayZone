import 'package:flutter/material.dart';

import '../l10n/localization_extensions.dart';

// Inoltra la lingua scelta a MyApp, che la applica a tutta l'app.
class LanguageMenuButton extends StatelessWidget {
  final ValueChanged<Locale> onLocaleChanged;

  const LanguageMenuButton({super.key, required this.onLocaleChanged});

  PopupMenuItem<Locale> _buildItem({
    required Locale locale,
    required Locale selectedLocale,
    required String label,
  }) {
    final isSelected = selectedLocale.languageCode == locale.languageCode;

    return PopupMenuItem(
      value: locale,
      child: Row(
        children: [
          Icon(isSelected ? Icons.check : Icons.language, size: 18),
          const SizedBox(width: 12),
          Text(label),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final selectedLocale = Localizations.localeOf(context);

    return PopupMenuButton<Locale>(
      tooltip: l10n.languageTooltip,
      icon: const Icon(Icons.translate),
      onSelected: onLocaleChanged,
      itemBuilder: (context) => [
        _buildItem(
          locale: const Locale('it'),
          selectedLocale: selectedLocale,
          label: l10n.languageItalian,
        ),
        _buildItem(
          locale: const Locale('en'),
          selectedLocale: selectedLocale,
          label: l10n.languageEnglish,
        ),
        _buildItem(
          locale: const Locale('es'),
          selectedLocale: selectedLocale,
          label: l10n.languageSpanish,
        ),
        _buildItem(
          locale: const Locale('fr'),
          selectedLocale: selectedLocale,
          label: l10n.languageFrench,
        ),
        _buildItem(
          locale: const Locale('de'),
          selectedLocale: selectedLocale,
          label: l10n.languageGerman,
        ),
      ],
    );
  }
}
