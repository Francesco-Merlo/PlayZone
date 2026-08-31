import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:playzone/main.dart';
import 'package:playzone/providers/app_provider.dart';
import 'package:playzone/providers/data_providers.dart';
import 'package:playzone/screens/auth_page.dart';
import 'package:playzone/screens/home_page.dart';

class _UtenteDiTest implements User {
  @override
  String get uid => 'utente-test';

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _AppNotifierSenzaGps extends AppNotifier {
  @override
  AppState build() => const AppState();
}

void main() {
  testWidgets('login e logout cambiano pagina senza accessi Firebase dalla UI', (
    tester,
  ) async {
    final sessione = StreamController<User?>();
    addTearDown(sessione.close);

    // Sostituisco solo gli ingressi: niente GPS, rete o account reali nel test.
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authStateProvider.overrideWith((ref) => sessione.stream),
          eventiProvider.overrideWith((ref) => Stream.value([])),
          appProvider.overrideWith(_AppNotifierSenzaGps.new),
        ],
        child: const MyApp(),
      ),
    );

    sessione.add(null);
    await tester.pump();
    await tester.pump();
    expect(find.byType(AuthPage), findsOneWidget);
    expect(find.byType(HomePage), findsNothing);

    sessione.add(_UtenteDiTest());
    await tester.pump();
    await tester.pump();
    expect(find.byType(AuthPage), findsNothing);
    expect(
      tester.widget<HomePage>(find.byType(HomePage)).user.uid,
      'utente-test',
    );

    sessione.add(null);
    await tester.pump();
    await tester.pump();
    expect(find.byType(HomePage), findsNothing);
    expect(find.byType(AuthPage), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
  });
}
