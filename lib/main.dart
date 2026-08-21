import 'package:flutter/material.dart';

import 'l10n/generated/app_localizations.dart';

void main() {
  runApp(const MyApp());
}

// Ho trasformato MyApp in StatefulWidget perché la lingua può cambiare mentre l'app è aperta.
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  Locale? _selectedLocale;

  void _changeLocale(Locale locale) {
    setState(() {
      // Salvo la lingua scelta dall'utente e aggiorno tutta l'app.
      _selectedLocale = locale;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // Se l'utente non sceglie nulla, Flutter usa automaticamente la lingua del dispositivo.
      locale: _selectedLocale,

      // Anche il titolo dell'app viene preso dalle traduzioni.
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,

      // Questi delegati permettono a Flutter di caricare le traduzioni dell'app.
      localizationsDelegates: AppLocalizations.localizationsDelegates,

      // Le lingue supportate vengono lette dai file app_it, app_en, app_es, app_fr e app_de.
      supportedLocales: AppLocalizations.supportedLocales,

      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),

      // Passo alla home la funzione che cambia lingua.
      home: MyHomePage(onLocaleChanged: _changeLocale),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({
    super.key,
    required this.onLocaleChanged,
  });

  // Questa funzione viene chiamata quando l'utente sceglie una lingua dal menu.
  final ValueChanged<Locale> onLocaleChanged;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _counter = 0;

  void _incrementCounter() {
    setState(() {
      // Incremento il contatore e aggiorno la schermata.
      _counter++;
    });
  }

  PopupMenuItem<Locale> _languageItem({
    required Locale locale,
    required Locale selectedLocale,
    required String label,
  }) {
    // Controllo se questa voce del menu corrisponde alla lingua attualmente selezionata.
    final isSelected = selectedLocale.languageCode == locale.languageCode;

    return PopupMenuItem(
      value: locale,
      child: Row(
        children: [
          // Mostro una spunta sulla lingua attiva, così l'utente capisce subito quale sta usando.
          Icon(
            isSelected ? Icons.check : Icons.language,
            size: 18,
          ),
          const SizedBox(width: 12),
          Text(label),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Recupero le traduzioni una volta sola per rendere il codice più pulito e leggibile.
    final l10n = AppLocalizations.of(context);

    // Leggo la lingua attuale per evidenziarla nel menu.
    final selectedLocale = Localizations.localeOf(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,

        // Il titolo non è più scritto fisso nel codice, ma arriva dal file di traduzione.
        title: Text(l10n.appTitle),

        actions: [
          PopupMenuButton<Locale>(
            tooltip: l10n.languageTooltip,
            icon: const Icon(Icons.translate),

            // Quando l'utente seleziona una voce, cambio lingua all'app.
            onSelected: widget.onLocaleChanged,

            itemBuilder: (context) => [
              _languageItem(
                locale: const Locale('it'),
                selectedLocale: selectedLocale,
                label: l10n.languageItalian,
              ),
              _languageItem(
                locale: const Locale('en'),
                selectedLocale: selectedLocale,
                label: l10n.languageEnglish,
              ),
              _languageItem(
                locale: const Locale('es'),
                selectedLocale: selectedLocale,
                label: l10n.languageSpanish,
              ),
              _languageItem(
                locale: const Locale('fr'),
                selectedLocale: selectedLocale,
                label: l10n.languageFrench,
              ),
              _languageItem(
                locale: const Locale('de'),
                selectedLocale: selectedLocale,
                label: l10n.languageGerman,
              ),
            ],
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Anche questo testo cambia in base alla lingua selezionata.
            Text(l10n.counterMessage),
            Text(
              '$_counter',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _incrementCounter,

        // Traduco anche il tooltip del pulsante.
        tooltip: l10n.incrementTooltip,
        child: const Icon(Icons.add),
      ),
    );
  }
} 
