import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'l10n/generated/app_localizations.dart';
import 'screens/auth_page.dart';
import 'screens/home_page.dart';
import 'theme/app_theme.dart';
import 'widgets/app_logo.dart';
import 'widgets/firebase_auth.dart';
import 'widgets/firebase_core.dart';

Future<void> main() async {
  // Aspetto l'inizializzazione di Firebase prima di avviare l'interfaccia.
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // ProviderScope permette di utilizzare Riverpod in tutta l'applicazione.
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  // Se il valore rimane null viene utilizzata la lingua del dispositivo.
  Locale? _selectedLocale;

  void _changeLocale(Locale locale) {
    setState(() {
      // Il rebuild di MaterialApp applica subito la lingua selezionata.
      _selectedLocale = locale;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      locale: _selectedLocale,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.gamingTheme,

      // Queste impostazioni vengono generate a partire dai file ARB.
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      localeResolutionCallback: (locale, supportedLocales) {
        if (locale != null) {
          for (final supportedLocale in supportedLocales) {
            if (supportedLocale.languageCode == locale.languageCode) {
              return supportedLocale;
            }
          }
        }

        // Uso l'italiano quando la lingua del dispositivo non è supportata.
        return const Locale('it');
      },

      home: AuthGate(onLocaleChanged: _changeLocale),
    );
  }
}

class AuthGate extends StatelessWidget {
  final ValueChanged<Locale> onLocaleChanged;

  const AuthGate({super.key, required this.onLocaleChanged});

  @override
  Widget build(BuildContext context) {
    // Lo stream aggiorna automaticamente la schermata quando cambia
    // lo stato di autenticazione dell'utente.
    return StreamBuilder<User?>(
      stream: Auth().authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: AppLogo(size: 100, animated: true)),
          );
        }

        if (snapshot.hasError) {
          return const Scaffold(
            body: Center(
              child: Text(
                'Errore durante il controllo dell’autenticazione.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.redAccent),
              ),
            ),
          );
        }

        if (snapshot.data != null) {
          return HomePage(onLocaleChanged: onLocaleChanged);
        }

        return AuthPage(onLocaleChanged: onLocaleChanged);
      },
    );
  }
}
