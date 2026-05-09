import 'package:cloud_firestore/cloud_firestore.dart';

//Dati Utente
class UtenteFirebase {
  final String uid;
  final String email;
  final String username;
  final String fotoProfilo;
  final int eventiCreati;
  final int eventiPartecipati;

  UtenteFirebase({
    required this.uid,
    required this.email,
    required this.username,
    required this.fotoProfilo,
    required this.eventiCreati,
    required this.eventiPartecipati,
  });

  factory UtenteFirebase.fromMap(Map<String, dynamic> map, String documentId) {
    return UtenteFirebase(
      uid: documentId,
      email: map['email'] ?? '',
      username: map['username'] ?? 'Giocatore Sconosciuto',
      fotoProfilo:
          map['fotoProfilo'] ??
          'https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_960_720.png',
      eventiCreati: map['eventiCreati'] ?? 0,
      eventiPartecipati: map['eventiPartecipati'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'username': username,
      'fotoProfilo': fotoProfilo,
      'eventiCreati': eventiCreati,
      'eventiPartecipati': eventiPartecipati,
    };
  }
}

// Database Utenti
class UserService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // 1. Crea il profilo nel database (viene chiamato solo al momento della registrazione)
  Future<void> creaProfiloSeNonEsiste(String uid, String email) async {
    final docRef = _db.collection('utenti').doc(uid);
    final docSnap = await docRef.get();

    // Se il documento non esiste, lo creiamo con valori di default
    if (!docSnap.exists) {
      await docRef.set({
        'email': email,
        'username': 'Giocatore_${uid.substring(0, 5)}', // Es: Giocatore_a1b2c
        'fotoProfilo':
            'https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_960_720.png',
        'eventiCreati': 0,
        'eventiPartecipati': 0,
      });
    }
  }

  // 2. Ascolta i dati dell'utente in tempo reale
  Stream<UtenteFirebase?> getProfiloStream(String uid) {
    return _db.collection('utenti').doc(uid).snapshots().map((snapshot) {
      if (!snapshot.exists || snapshot.data() == null) return null;
      return UtenteFirebase.fromMap(snapshot.data()!, snapshot.id);
    });
  }

  // 3. Modifica l'Username
  Future<void> aggiornaUsername(String uid, String nuovoUsername) async {
    await _db.collection('utenti').doc(uid).update({'username': nuovoUsername});
  }
}
