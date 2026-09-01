import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/sport_event.dart';

enum EsitoPartecipazione {
  aggiunto,
  rimosso,
  giaPartecipante,
  nonPartecipante,
  eventoCompleto,
  eventoScaduto,
  eventoNonTrovato,
  creatoreEvento,
}

class EventService {
  EventService({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  // Firestore restituisce solo gli eventi futuri e li ordina dal piu' vicino.
  Stream<List<Evento>> getEventiInTempoReale({int limite = 200}) {
    final query = _db
        .collection('eventi')
        .where('dataOra', isGreaterThan: Timestamp.fromDate(DateTime.now()))
        .orderBy('dataOra')
        .limit(limite);

    late final StreamController<List<Evento>> controller;
    StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? subscription;
    Timer? scadenzaTimer;
    var ultimiEventi = <Evento>[];

    void pubblicaEventiAttivi() {
      if (controller.isClosed) {
        return;
      }

      final adesso = DateTime.now();
      final eventiAttivi = ultimiEventi
          .where((evento) => evento.isAttivoA(adesso))
          .toList(growable: false);
      controller.add(eventiAttivi);

      scadenzaTimer?.cancel();
      if (eventiAttivi.isEmpty) {
        return;
      }

      // Il timer aggiorna la UI anche quando Firestore non invia nuovi dati.
      final prossimaScadenza = eventiAttivi.first.dataOra!;
      final attesa = prossimaScadenza.difference(adesso);
      scadenzaTimer = Timer(
        attesa.isNegative ? Duration.zero : attesa,
        pubblicaEventiAttivi,
      );
    }

    controller = StreamController<List<Evento>>(
      onListen: () {
        subscription = query.snapshots().listen(
          (snapshot) {
            ultimiEventi = snapshot.docs
                .map((doc) => Evento.fromFirestore(doc))
                .toList(growable: false);
            pubblicaEventiAttivi();
          },
          onError: controller.addError,
          onDone: () {
            scadenzaTimer?.cancel();
            controller.close();
          },
        );
      },
      onCancel: () async {
        scadenzaTimer?.cancel();
        await subscription?.cancel();
      },
    );

    return controller.stream;
  }

  // Nel profilo richiedo solo gli annunci dell'utente, senza scaricare quelli degli altri.
  Stream<List<Evento>> getEventiCreatiDa(String uid, {int limite = 50}) {
    return _db
        .collection('eventi')
        .where('creatoreId', isEqualTo: uid)
        .limit(limite)
        .snapshots()
        .map((snapshot) {
          final eventi = snapshot.docs
              .map((doc) => Evento.fromFirestore(doc))
              .toList();

          // Per ora ordino sul dispositivo i risultati ricevuti, non l'intero archivio.
          final dataMinima = DateTime.fromMillisecondsSinceEpoch(0);
          eventi.sort((a, b) {
            final dataA = a.dataOra ?? dataMinima;
            final dataB = b.dataOra ?? dataMinima;
            return dataB.compareTo(dataA);
          });

          return eventi;
        });
  }

  Stream<Evento?> getEvento(String idEvento) {
    return _db.collection('eventi').doc(idEvento).snapshots().map((snapshot) {
      if (!snapshot.exists) {
        return null;
      }
      return Evento.fromFirestore(snapshot);
    });
  }

  Stream<List<Evento>> getEventiPartecipatiDa(String uid, {int limite = 50}) {
    return _db
        .collection('eventi')
        .where('partecipantiIds', arrayContains: uid)
        .limit(limite)
        .snapshots()
        .map((snapshot) {
          final eventi = snapshot.docs
              .map((doc) => Evento.fromFirestore(doc))
              .toList();
          final dataMinima = DateTime.fromMillisecondsSinceEpoch(0);
          eventi.sort((a, b) {
            return (b.dataOra ?? dataMinima).compareTo(a.dataOra ?? dataMinima);
          });
          return eventi;
        });
  }

  // Firestore assegna l'ID al nuovo annuncio.
  Future<void> creaEvento(Evento evento) async {
    await _db.collection('eventi').add(evento.toMap());
  }

  Future<void> eliminaEvento(String idEvento) async {
    await _db.collection('eventi').doc(idEvento).delete();
  }

  Future<EsitoPartecipazione> partecipaEvento(String idEvento, String uid) {
    return _aggiornaPartecipazione(idEvento, uid, partecipa: true);
  }

  Future<EsitoPartecipazione> lasciaEvento(String idEvento, String uid) {
    return _aggiornaPartecipazione(idEvento, uid, partecipa: false);
  }

  Future<EsitoPartecipazione> _aggiornaPartecipazione(
    String idEvento,
    String uid, {
    required bool partecipa,
  }) {
    final riferimento = _db.collection('eventi').doc(idEvento);

    // La transazione mantiene coerenti elenco e posti anche con piu' richieste insieme.
    return _db.runTransaction((transaction) async {
      final snapshot = await transaction.get(riferimento);
      if (!snapshot.exists) {
        return EsitoPartecipazione.eventoNonTrovato;
      }

      final evento = Evento.fromFirestore(snapshot);
      if (evento.creatoreId == uid) {
        return EsitoPartecipazione.creatoreEvento;
      }

      final giaPresente = evento.partecipa(uid);
      if (partecipa && giaPresente) {
        return EsitoPartecipazione.giaPartecipante;
      }
      if (!partecipa && !giaPresente) {
        return EsitoPartecipazione.nonPartecipante;
      }

      if (partecipa && !evento.isAttivoA(DateTime.now())) {
        return EsitoPartecipazione.eventoScaduto;
      }
      if (partecipa && evento.completo) {
        return EsitoPartecipazione.eventoCompleto;
      }

      final partecipanti = [...evento.partecipantiIds];
      if (partecipa) {
        partecipanti.add(uid);
      } else {
        partecipanti.remove(uid);
      }

      transaction.update(riferimento, {
        'partecipantiIds': partecipanti,
        'partecipantiMancanti': partecipa
            ? evento.partecipantiMancanti - 1
            : evento.partecipantiMancanti < evento.postiTotali
            ? evento.partecipantiMancanti + 1
            : evento.postiTotali,
        // Questo campo viene aggiunto anche agli eventi creati prima della modifica.
        'postiTotali': evento.postiTotali,
      });

      return partecipa
          ? EsitoPartecipazione.aggiunto
          : EsitoPartecipazione.rimosso;
    });
  }
}
