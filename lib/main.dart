import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'l10n/generated/app_localizations.dart';
import 'screens/auth_page.dart';
import 'screens/home_page.dart';
import 'widgets/firebase_auth.dart';
import 'widgets/firebase_core.dart';

Future<void> main() async {
  // Firebase deve essere inizializzato prima di avviare l'interfaccia.
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // ProviderScope rende disponibili i provider Riverpod in tutta l'app.
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  // Se rimane null viene usata la lingua impostata sul dispositivo.
  Locale? _selectedLocale;

  void _changeLocale(Locale locale) {
    setState(() {
      // Il rebuild di MaterialApp applica subito la nuova lingua.
      _selectedLocale = locale;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      locale: _selectedLocale,

      // Delegati e lingue supportate vengono generati a partire dai file ARB.
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      localeResolutionCallback: (locale, supportedLocales) {
        // Provo a usare la lingua del dispositivo, se e' tra quelle disponibili.
        if (locale != null) {
          for (final supportedLocale in supportedLocales) {
            if (supportedLocale.languageCode == locale.languageCode) {
              return supportedLocale;
            }
          }
        }

        // Per dispositivi con una lingua non supportata parto dall'italiano.
        return const Locale('it');
      },
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: StreamBuilder(
        // La schermata iniziale cambia in base allo stato dell'autenticazione.
        stream: Auth().authStateChanges,
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            return HomePage(onLocaleChanged: _changeLocale);
          }

          return AuthPage(onLocaleChanged: _changeLocale);
        },
      ),
    );
  }
}
