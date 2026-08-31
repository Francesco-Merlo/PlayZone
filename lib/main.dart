import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'l10n/generated/app_localizations.dart';
import 'l10n/localization_extensions.dart';
import 'providers/data_providers.dart';
import 'screens/auth_page.dart';
import 'screens/home_page.dart';
import 'theme/app_theme.dart';
import 'widgets/app_logo.dart';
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

// Sceglie tra login e home in base alla sessione attiva.
class AuthGate extends ConsumerWidget {
  final ValueChanged<Locale> onLocaleChanged;

  const AuthGate({super.key, required this.onLocaleChanged});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Il provider mantiene lo stesso ascolto anche quando cambia la lingua.
    return ref
        .watch(authStateProvider)
        .when(
          loading: () => const Scaffold(
            body: Center(child: AppLogo(size: 100, animated: true)),
          ),
          error: (error, stackTrace) => Scaffold(
            body: Center(
              child: Text(
                context.l10n.authGenericError,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.redAccent),
              ),
            ),
          ),
          data: (user) {
            if (user != null) {
              return HomePage(
                key: ValueKey(user.uid),
                user: user,
                onLocaleChanged: onLocaleChanged,
              );
            }

            return AuthPage(onLocaleChanged: onLocaleChanged);
          },
        );
  }
}
