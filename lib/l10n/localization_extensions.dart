import 'package:flutter/material.dart';

import '../models/event_level.dart';
import '../models/sport_category.dart';
import '../models/sport_event.dart';
import 'generated/app_localizations.dart';

extension LocalizationContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

extension CategoriaSportLocalization on CategoriaSport {
  String etichetta(AppLocalizations l10n) {
    return switch (this) {
      CategoriaSport.tutti => l10n.sportAll,
      CategoriaSport.calcio => l10n.sportFootball,
      CategoriaSport.tennis => l10n.sportTennis,
      CategoriaSport.padel => l10n.sportPadel,
      CategoriaSport.basket => l10n.sportBasketball,
      CategoriaSport.pallavolo => l10n.sportVolleyball,
      CategoriaSport.videogiochi => l10n.sportVideoGames,
      CategoriaSport.altro => l10n.sportOther,
    };
  }
}

extension LivelloEventoLocalization on LivelloEvento {
  String etichetta(AppLocalizations l10n) {
    return switch (this) {
      LivelloEvento.principiante => l10n.levelBeginner,
      LivelloEvento.amatoriale => l10n.levelAmateur,
      LivelloEvento.competitivo => l10n.levelCompetitive,
    };
  }
}

// Adatto data e ora al fuso locale e alla lingua dell'app.
String formattaDataOra(BuildContext context, DateTime dataOra) {
  final materialL10n = MaterialLocalizations.of(context);
  final dataLocale = dataOra.toLocal();
  final data = materialL10n.formatMediumDate(dataLocale);
  final ora = materialL10n.formatTimeOfDay(TimeOfDay.fromDateTime(dataLocale));

  return '$data - $ora';
}

extension EventoLocalization on Evento {
  String orarioLocalizzato(BuildContext context) {
    // Gli eventi vecchi non hanno dataOra: in quel caso mostriamo il testo salvato.
    return dataOra == null ? orario : formattaDataOra(context, dataOra!);
  }
}
