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

  // Converto il documento in un evento prima di passarlo alle schermate.
  factory Evento.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    if (data == null) {
      throw FormatException('Il documento evento "${doc.id}" non esiste.');
    }
    return Evento.fromMap(data, doc.id);
  }

  factory Evento.fromMap(Map<String, dynamic> data, String documentId) {
    final creatoreId = _leggiTesto(data['creatoreId']);
    if (documentId.trim().isEmpty || creatoreId.trim().isEmpty) {
      throw const FormatException('Evento o creatore senza identificativo.');
    }

    // Coordinate mancanti o errate non devono diventare una posizione inventata.
    final geo = data['coordinate'];
    if (geo is! GeoPoint ||
        !geo.latitude.isFinite ||
        !geo.longitude.isFinite ||
        geo.latitude < -90 ||
        geo.latitude > 90 ||
        geo.longitude < -180 ||
        geo.longitude > 180) {
      throw FormatException(
        'Coordinate non valide per l\'evento "$documentId".',
      );
    }

    return Evento(
      id: documentId,
      titolo: _leggiTesto(data['titolo']),
      orario: _leggiTesto(data['orario']),
      dataOra: _leggiDataOra(data['dataOra']),
      descrizione: _leggiTesto(data['descrizione']),
      luogo: _leggiTesto(data['luogo']),
      categoria: CategoriaSport.daCodice(_leggiTesto(data['categoria'])),
      coordinate: LatLng(geo.latitude, geo.longitude),
      livello: LivelloEvento.daCodice(_leggiTesto(data['livello'])),
      partecipantiMancanti: _leggiPartecipanti(data['partecipantiMancanti']),
      contatto: _leggiTesto(data['contatto']),
      creatoreId: creatoreId,
    );
  }

  static String _leggiTesto(Object? valore) {
    return valore is String ? valore : '';
  }

  static int _leggiPartecipanti(Object? valore) {
    final numero = switch (valore) {
      num numero => numero,
      String testo => num.tryParse(testo),
      _ => null,
    };

    // Leggo anche "3" e 3.0, ma mantengo il valore predefinito per dati non validi.
    if (numero == null || !numero.isFinite || numero < 0 || numero % 1 != 0) {
      return 1;
    }
    return numero.toInt();
  }

  static DateTime? _leggiDataOra(Object? valore) {
    return switch (valore) {
      Timestamp data => data.toDate(),
      DateTime data => data,
      String data => DateTime.tryParse(data),
      _ => null,
    };
  }

  // Senza una data strutturata l'evento non puo' essere mostrato come attivo.
  bool isAttivoA(DateTime riferimento) {
    return dataOra?.isAfter(riferimento) ?? false;
  }

  // In scrittura mantengo i tipi e i codici gia' usati dai documenti esistenti.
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
