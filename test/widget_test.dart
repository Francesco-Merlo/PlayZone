import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:playzone/l10n/generated/app_localizations.dart';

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
}
