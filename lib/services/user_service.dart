import 'package:cloud_firestore/cloud_firestore.dart';

class UtenteFirebase {
  final String uid;
  final String email;
  final String username;
  final String fotoProfilo;
  final String bio;
  final int eventiCreati;
  final int eventiPartecipati;

  UtenteFirebase({
    required this.uid,
    required this.email,
    required this.username,
    required this.fotoProfilo,
    required this.bio,
    required this.eventiCreati,
    required this.eventiPartecipati,
  });

  factory UtenteFirebase.fromMap(Map<String, dynamic> map, String documentId) {
    T leggiCampo<T>(String nome) {
      final valore = map[nome];

      if (valore is T) {
        return valore;
      }

      throw FormatException(
        'Il campo "$nome" manca oppure non è del tipo corretto.',
      );
    }

    return UtenteFirebase(
      uid: documentId,
      email: leggiCampo<String>('email'),
      username: leggiCampo<String>('username'),
      fotoProfilo: leggiCampo<String>('fotoProfilo'),
      bio: leggiCampo<String>('bio'),
      eventiCreati: leggiCampo<int>('eventiCreati'),
      eventiPartecipati: leggiCampo<int>('eventiPartecipati'),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'username': username,
      'fotoProfilo': fotoProfilo,
      'bio': bio,
      'eventiCreati': eventiCreati,
      'eventiPartecipati': eventiPartecipati,
    };
  }
}

class UserService {
  UserService({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  Future<void> creaProfiloSeNonEsiste(String uid, String email) async {
    final docRef = _db.collection('utenti').doc(uid);
    final docSnap = await docRef.get();
    if (!docSnap.exists) {
      await docRef.set({
        'email': email,
        'username': 'Giocatore_${uid.substring(0, 5)}',
        'fotoProfilo':
            'https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_960_720.png',
        // Il testo predefinito viene tradotto nell'interfaccia e non salvato.
        'bio': '',
        'eventiCreati': 0,
        'eventiPartecipati': 0,
      });
    }
  }

  Stream<UtenteFirebase?> getProfiloStream(String uid) {
    return _db.collection('utenti').doc(uid).snapshots().map((snapshot) {
      if (!snapshot.exists || snapshot.data() == null) return null;
      return UtenteFirebase.fromMap(snapshot.data()!, snapshot.id);
    });
  }

  Future<void> aggiornaUsername(String uid, String nuovoUsername) async {
    await _db.collection('utenti').doc(uid).update({'username': nuovoUsername});
  }

  Future<void> aggiornaFotoProfilo(String uid, String url) async {
    await _db.collection('utenti').doc(uid).update({'fotoProfilo': url});
  }

  Future<void> aggiornaBio(String uid, String nuovaBio) async {
    await _db.collection('utenti').doc(uid).update({'bio': nuovaBio});
  }
}
