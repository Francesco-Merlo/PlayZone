import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/sport_event.dart';

class EventService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> salvaEvento(EventoFirebase evento) async {
    WriteBatch batch = _db.batch();
    DocumentReference nuovoEventoRef = _db.collection('eventi').doc();
    batch.set(nuovoEventoRef, evento.toMap());

    DocumentReference utenteRef = _db.collection('utenti').doc(evento.creatorId);
    batch.update(utenteRef, {'eventiCreati': FieldValue.increment(1)});
    await batch.commit();
  }

  Future<void> partecipaEvento(String eventoId, String userId) async {
    WriteBatch batch = _db.batch();
    DocumentReference eventoRef = _db.collection('eventi').doc(eventoId);
    DocumentReference utenteRef = _db.collection('utenti').doc(userId);

    batch.update(eventoRef, {
      'partecipantiId': FieldValue.arrayUnion([userId]),
    });
    batch.update(utenteRef, {'eventiPartecipati': FieldValue.increment(1)});
    await batch.commit();
  }

  Future<void> abbandonaEvento(String eventoId, String userId) async {
    WriteBatch batch = _db.batch();
    DocumentReference eventoRef = _db.collection('eventi').doc(eventoId);
    DocumentReference utenteRef = _db.collection('utenti').doc(userId);

    batch.update(eventoRef, {
      'partecipantiId': FieldValue.arrayRemove([userId]),
    });
    batch.update(utenteRef, {'eventiPartecipati': FieldValue.increment(-1)});
    await batch.commit();
  }

  Future<void> eliminaEvento(String eventoId, String userId) async {
    WriteBatch batch = _db.batch();
    DocumentReference eventoRef = _db.collection('eventi').doc(eventoId);
    DocumentReference utenteRef = _db.collection('utenti').doc(userId);

    // Elimina il documento dell'evento
    batch.delete(eventoRef);
    // Rimuove 1 dalla statistica degli eventi creati
    batch.update(utenteRef, {'eventiCreati': FieldValue.increment(-1)});

    await batch.commit();
  }

  Stream<List<EventoFirebase>> getEventiInTempoReale() {
    return _db.collection('eventi').snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => EventoFirebase.fromMap(doc.data(), doc.id))
          .toList();
    });
  }
}