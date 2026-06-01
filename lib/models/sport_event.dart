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
  final String creatorId;
  final List<String> partecipantiId;

  final String livello;
  final int maxPartecipanti;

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
    this.partecipantiId = const [],
    required this.livello,
    required this.maxPartecipanti,
  });

  int get partecipanti => 1 + partecipantiId.length;

  bool get isCompleto => partecipanti >= maxPartecipanti;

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
      'livello': livello,
      'maxPartecipanti': maxPartecipanti,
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
      partecipantiId: List<String>.from(map['partecipantiId'] ?? []),
      livello: map['livello'] ?? 'Amatoriale',
      maxPartecipanti: map['maxPartecipanti'] ?? 10,
    );
  }
}