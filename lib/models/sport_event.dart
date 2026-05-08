import 'package:cloud_firestore/cloud_firestore.dart';

class SportEvent {
  final String id;
  final String creatorId;
  final String sport;
  final String livello; // es. Principiante, Intermedio, Pro
  final int partecipantiMancanti;
  final String luogoNome;
  final GeoPoint posizione;
  final DateTime orario;
  final String contatto; // Telefono o Social

  SportEvent({
    required this.id,
    required this.creatorId,
    required this.sport,
    required this.livello,
    required this.partecipantiMancanti,
    required this.luogoNome,
    required this.posizione,
    required this.orario,
    required this.contatto,
  });

  // Converte un documento Firestore in un oggetto SportEvent
  factory SportEvent.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return SportEvent(
      id: doc.id,
      creatorId: data['creatorId'] ?? '',
      sport: data['sport'] ?? '',
      livello: data['livello'] ?? '',
      partecipantiMancanti: data['partecipantiMancanti'] ?? 0,
      luogoNome: data['luogoNome'] ?? '',
      posizione: data['posizione'] as GeoPoint,
      orario: (data['orario'] as Timestamp).toDate(),
      contatto: data['contatto'] ?? '',
    );
  }

  // Converte l'oggetto in JSON per salvarlo su Firestore
  Map<String, dynamic> toMap() {
    return {
      'creatorId': creatorId,
      'sport': sport,
      'livello': livello,
      'partecipantiMancanti': partecipantiMancanti,
      'luogoNome': luogoNome,
      'posizione': posizione,
      'orario': Timestamp.fromDate(orario),
      'contatto': contatto,
    };
  }
}
