import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/sport_event.dart';
import '../models/user_profile.dart';
import '../services/auth_service.dart';
import '../services/event_service.dart';
import '../services/storage_service.dart';
import '../services/user_service.dart';

// I servizi vengono creati una volta sola e possono essere sostituiti nei test.
final eventServiceProvider = Provider<EventService>((ref) => EventService());
final userServiceProvider = Provider<UserService>((ref) => UserService());
final authServiceProvider = Provider<AuthService>((ref) => AuthService());
final storageServiceProvider = Provider<StorageService>(
  (ref) => StorageService(),
);

// Condivido anche la sessione, cosi' login e home restano sincronizzati.
final authStateProvider = StreamProvider.autoDispose<User?>((ref) {
  return ref.watch(authServiceProvider).authStateChanges;
});

// La home condivide un unico listener Firestore anche quando cambia scheda o filtro.
// autoDispose lo chiude quando si esce dall'area autenticata.
final eventiProvider = StreamProvider.autoDispose<List<Evento>>((ref) {
  return ref.watch(eventServiceProvider).getEventiInTempoReale();
});

// Il dettaglio resta aggiornato mentre altri utenti occupano o liberano un posto.
final eventoProvider = StreamProvider.autoDispose.family<Evento?, String>((
  ref,
  idEvento,
) {
  return ref.watch(eventServiceProvider).getEvento(idEvento);
});

// I provider del profilo si chiudono quando la scheda non viene piu' osservata.
final profiloUtenteProvider = StreamProvider.autoDispose
    .family<Utente?, String>((ref, uid) {
      return ref.watch(userServiceProvider).getProfiloStream(uid);
    });

final eventiUtenteProvider = StreamProvider.autoDispose
    .family<List<Evento>, String>((ref, uid) {
      return ref.watch(eventServiceProvider).getEventiCreatiDa(uid);
    });

final eventiPartecipatiProvider = StreamProvider.autoDispose
    .family<List<Evento>, String>((ref, uid) {
      return ref.watch(eventServiceProvider).getEventiPartecipatiDa(uid);
    });
