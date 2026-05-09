import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:latlong2/latlong.dart';

class EventoFirebase {
  String? id;
  final String titolo;
  final String orario;
  final String descrizione;
  final String luogo;
  final String categoria;
  final LatLng coordinate;

  final String creatorEmail;
  final String creatorId; // Aggiunto per riconoscere "chi" lo crea
  final List<String> partecipantiId; //La lista degli iscritti

  EventoFirebase({
    this.id,
    required this.titolo,
    required this.orario,
    required this.descrizione,
    required this.luogo,
    required this.categoria,
    required this.coordinate,
    required this.creatorEmail,
    required this.creatorId,
    this.partecipantiId = const [], // Di base, lista vuota
  });

  // Getter che calcola automaticamente i partecipanti (Creatore + Iscritti)
  int get partecipanti => 1 + partecipantiId.length;

  Map<String, dynamic> toMap() {
    return {
      'titolo': titolo,
      'orario': orario,
      'descrizione': descrizione,
      'luogo': luogo,
      'categoria': categoria,
      'latitudine': coordinate.latitude,
      'longitudine': coordinate.longitude,
      'creatorEmail': creatorEmail,
      'creatorId': creatorId,
      'partecipantiId': partecipantiId,
    };
  }

  factory EventoFirebase.fromMap(Map<String, dynamic> map, String documentId) {
    return EventoFirebase(
      id: documentId,
      titolo: map['titolo'] ?? 'Senza Titolo',
      orario: map['orario'] ?? '',
      descrizione: map['descrizione'] ?? '',
      luogo: map['luogo'] ?? '',
      categoria: map['categoria'] ?? 'Altro',
      coordinate: LatLng(map['latitudine'] ?? 0.0, map['longitudine'] ?? 0.0),
      creatorEmail: map['creatorEmail'] ?? 'Sconosciuto',
      creatorId: map['creatorId'] ?? '',
      // Trasforma l'array di Firebase in una lista Dart
      partecipantiId: List<String>.from(map['partecipantiId'] ?? []),
    );
  }
}

class EventService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // 1. SALVA EVENTO E AGGIORNA STATISTICHE CREATORE
  Future<void> salvaEvento(EventoFirebase evento) async {
    WriteBatch batch = _db.batch(); // Inizia l'operazione multipla

    // a. Salva l'evento
    DocumentReference nuovoEventoRef = _db.collection('eventi').doc();
    batch.set(nuovoEventoRef, evento.toMap());

    // b. Aumenta la statistica "Eventi Creati" nel profilo di chi lo ha creato
    DocumentReference utenteRef = _db
        .collection('utenti')
        .doc(evento.creatorId);
    batch.update(utenteRef, {'eventiCreati': FieldValue.increment(1)});

    await batch.commit(); // Esegue tutto insieme
  }

  // 2. PARTECIPA A UN EVENTO
  Future<void> partecipaEvento(String eventoId, String userId) async {
    WriteBatch batch = _db.batch();
    DocumentReference eventoRef = _db.collection('eventi').doc(eventoId);
    DocumentReference utenteRef = _db.collection('utenti').doc(userId);

    // a. Aggiunge il tuo ID alla lista iscritti dell'evento
    batch.update(eventoRef, {
      'partecipantiId': FieldValue.arrayUnion([userId]),
    });

    // b. Aumenta la tua statistica "Eventi Partecipati"
    batch.update(utenteRef, {'eventiPartecipati': FieldValue.increment(1)});

    await batch.commit();
  }

  // 3. ABBANDONA UN EVENTO
  Future<void> abbandonaEvento(String eventoId, String userId) async {
    WriteBatch batch = _db.batch();
    DocumentReference eventoRef = _db.collection('eventi').doc(eventoId);
    DocumentReference utenteRef = _db.collection('utenti').doc(userId);

    // a. Rimuove il tuo ID dalla lista iscritti
    batch.update(eventoRef, {
      'partecipantiId': FieldValue.arrayRemove([userId]),
    });

    // b. Diminuisce la tua statistica
    batch.update(utenteRef, {'eventiPartecipati': FieldValue.increment(-1)});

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
