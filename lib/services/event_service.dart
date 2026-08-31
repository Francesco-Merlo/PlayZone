import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/sport_event.dart';

class EventService {
  EventService({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  // Un limite evita di scaricare l'intero archivio a ogni nuovo collegamento.
  // Quando gli eventi cresceranno, questo metodo potra' essere paginato.
  Stream<List<Evento>> getEventiInTempoReale({int limite = 200}) {
    return _db
        .collection('eventi')
        .orderBy('timestamp', descending: true)
        .limit(limite)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => Evento.fromFirestore(doc)).toList(),
        );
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
