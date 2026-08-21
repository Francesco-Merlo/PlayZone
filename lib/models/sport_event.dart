import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:latlong2/latlong.dart';

import 'event_level.dart';
import 'sport_category.dart';

class Evento {
  final String id;
  final String titolo;
  final String orario;
  final DateTime? dataOra;
  final String descrizione;
  final String luogo;
  final CategoriaSport categoria;
  final LatLng coordinate;
  // Campi per la relazione:
  final LivelloEvento livello;
  final int partecipantiMancanti;
  final String contatto;
  final String creatoreId;

  Evento({
    required this.id,
    required this.titolo,
    required this.orario,
    required this.dataOra,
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
    final data = doc.data() as Map<String, dynamic>;
    final geo =
        data['coordinate'] ??
        const GeoPoint(0, 0); // GeoPoint è come Firebase salva le coordinate
    final dataOraFirebase = data['dataOra'];

    return Evento(
      id: doc.id,
      titolo: data['titolo'] ?? '',
      orario: data['orario'] ?? '',
      dataOra: dataOraFirebase is Timestamp ? dataOraFirebase.toDate() : null,
      descrizione: data['descrizione'] ?? '',
      luogo: data['luogo'] ?? '',
      categoria: CategoriaSport.daCodice(data['categoria']?.toString()),
      coordinate: LatLng(geo.latitude, geo.longitude),
      livello: LivelloEvento.daCodice(data['livello']?.toString()),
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
      if (dataOra != null) 'dataOra': Timestamp.fromDate(dataOra!),
      'descrizione': descrizione,
      'luogo': luogo,
      'categoria': categoria.codice,
      'coordinate': GeoPoint(coordinate.latitude, coordinate.longitude),
      'livello': livello.codice,
      'partecipantiMancanti': partecipantiMancanti,
      'contatto': contatto,
      'creatoreId': creatoreId,
      'timestamp':
          FieldValue.serverTimestamp(), // Salva l'ora esatta di creazione
    };
  }
}
