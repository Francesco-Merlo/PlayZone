import 'sport_category.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:latlong2/latlong.dart';

class Evento {
  final String id;
  final String titolo;
  final String orario;
  final String descrizione;
  final String luogo;
  final CategoriaSport categoria;
  final LatLng coordinate;
  // Campi per la relazione:
  final String livello;
  final int partecipantiMancanti;
  final String contatto;
  final String creatoreId;

  Evento({
    required this.id,
    required this.titolo,
    required this.orario,
    required this.descrizione,
    required this.luogo,
    required this.categoria,
    required this.coordinate,
    required this.livello,
    required this.partecipantiMancanti,
    required this.contatto,
    required this.creatoreId,
  });

  // 1. Trasforma i dati scaricati dal Database in un Oggetto Flutter
  factory Evento.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    GeoPoint geo =
        data['coordinate'] ??
        const GeoPoint(0, 0); // GeoPoint è come Firebase salva le coordinate
    return Evento(
      id: doc.id,
      titolo: data['titolo'] ?? '',
      orario: data['orario'] ?? '',
      descrizione: data['descrizione'] ?? '',
      luogo: data['luogo'] ?? '',
      categoria: CategoriaSport.daNome(data['categoria']?.toString()),
      coordinate: LatLng(geo.latitude, geo.longitude),
      livello: data['livello'] ?? 'Amatoriale',
      partecipantiMancanti: data['partecipantiMancanti'] ?? 1,
      contatto: data['contatto'] ?? '',
      creatoreId: data['creatoreId'] ?? '',
    );
  }

  // 2. Trasforma l'oggetto Flutter in dati da salvare sul Database
  Map<String, dynamic> toMap() {
    return {
      'titolo': titolo,
      'orario': orario,
      'descrizione': descrizione,
      'luogo': luogo,
      'categoria': categoria.nome,
      'coordinate': GeoPoint(coordinate.latitude, coordinate.longitude),
      'livello': livello,
      'partecipantiMancanti': partecipantiMancanti,
      'contatto': contatto,
      'creatoreId': creatoreId,
      'timestamp':
          FieldValue.serverTimestamp(), // Salva l'ora esatta di creazione
    };
  }
}
