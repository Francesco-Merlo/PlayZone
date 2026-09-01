import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/sport_event.dart';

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

  // Firestore assegna l'ID al nuovo annuncio.
  Future<void> creaEvento(Evento evento) async {
    await _db.collection('eventi').add(evento.toMap());
  }

  Future<void> eliminaEvento(String idEvento) async {
    await _db.collection('eventi').doc(idEvento).delete();
  }
}
