import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:playzone/l10n/generated/app_localizations.dart';
import 'package:playzone/l10n/localization_extensions.dart';
import 'package:playzone/models/event_level.dart';
import 'package:playzone/models/sport_category.dart';
import 'package:playzone/providers/app_provider.dart';

void main() {
  testWidgets('carica le traduzioni italiane', (tester) async {
    // Creo una piccola MaterialApp per testare le traduzioni senza Firebase.
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('it'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) {
            final l10n = AppLocalizations.of(context);

            return Scaffold(
              appBar: AppBar(title: Text(l10n.appTitle)),
              body: Text(l10n.mapTab),
            );
          },
        ),
      ),
    );

    // Controllo due testi reali dell'interfaccia italiana.
    expect(find.text('PlayZone'), findsOneWidget);
    expect(find.text('Mappa'), findsOneWidget);
  });

  testWidgets('traduce anche categorie e plurali in inglese', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) {
            final l10n = context.l10n;

            return Column(
              children: [
                Text(l10n.mapTab),
                Text(CategoriaSport.calcio.etichetta(l10n)),
                Text(l10n.missingPlayers(2)),
              ],
            );
          },
        ),
      ),
    );

    expect(find.text('Map'), findsOneWidget);
    expect(find.text('Football'), findsOneWidget);
    expect(find.text('2 players needed'), findsOneWidget);
  });

  test('legge i vecchi valori italiani salvati su Firestore', () {
    // Questi alias evitano di dover modificare manualmente gli annunci esistenti.
    expect(CategoriaSport.daCodice('Calcio'), CategoriaSport.calcio);
    expect(CategoriaSport.daCodice('Pallavolo'), CategoriaSport.pallavolo);
    expect(LivelloEvento.daCodice('Principiante'), LivelloEvento.principiante);
    expect(LivelloEvento.daCodice('Competitivo'), LivelloEvento.competitivo);
  });

  test('copyWith modifica solo la parte richiesta dello stato', () {
    const statoIniziale = AppState(
      indiceSelezionato: 1,
      caricamentoPosizione: false,
      filtroCategoria: CategoriaSport.tennis,
    );

    final statoAggiornato = statoIniziale.copyWith(indiceSelezionato: 2);

    expect(statoAggiornato.indiceSelezionato, 2);
    expect(statoAggiornato.caricamentoPosizione, isFalse);
    expect(statoAggiornato.filtroCategoria, CategoriaSport.tennis);
  });
}
