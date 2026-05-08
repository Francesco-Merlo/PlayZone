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
  int partecipanti;
  final String creatorEmail; // <-- NUOVO CAMPO

  EventoFirebase({
    this.id,
    required this.titolo,
    required this.orario,
    required this.descrizione,
    required this.luogo,
    required this.categoria,
    required this.coordinate,
    this.partecipanti = 1,
    required this.creatorEmail, // <-- NUOVO CAMPO
  });

  Map<String, dynamic> toMap() {
    return {
      'titolo': titolo,
      'orario': orario,
      'descrizione': descrizione,
      'luogo': luogo,
      'categoria': categoria,
      'latitudine': coordinate.latitude,
      'longitudine': coordinate.longitude,
      'partecipanti': partecipanti,
      'creatorEmail': creatorEmail, // <-- SALVIAMO L'EMAIL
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
      partecipanti: map['partecipanti'] ?? 1,
      creatorEmail: map['creatorEmail'] ?? 'Email sconosciuta', // <-- RECUPERIAMO L'EMAIL
    );
  }
}

class EventService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> salvaEvento(EventoFirebase evento) async {
    await _db.collection('eventi').add(evento.toMap());
  }

  Stream<List<EventoFirebase>> getEventiInTempoReale() {
    return _db.collection('eventi').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => EventoFirebase.fromMap(doc.data(), doc.id)).toList();
    });
  }
}