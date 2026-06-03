import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/sport_event.dart';

class EventService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Ascolta gli eventi in tempo reale! Se qualcuno crea un evento, appare subito sulla tua mappa.
  Stream<List<EventoFirebase>> getEventiInTempoReale() {
    return _db
        .collection('eventi')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => EventoFirebase.fromFirestore(doc))
              .toList(),
        );
  }

  // Carica un nuovo evento nel database
  Future<void> creaEvento(EventoFirebase evento) async {
    await _db.collection('eventi').add(evento.toMap());
  }

  // Elimina un evento dal database
  Future<void> eliminaEvento(String idEvento) async {
    await _db.collection('eventi').doc(idEvento).delete();
  }
}
