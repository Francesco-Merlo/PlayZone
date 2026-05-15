import 'package:cloud_firestore/cloud_firestore.dart';

class UtenteFirebase {
  final String uid;
  final String email;
  final String username;
  final String fotoProfilo;
  final String bio; // <-- NUOVO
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
    return UtenteFirebase(
      uid: documentId,
      email: map['email'] ?? '',
      username: map['username'] ?? 'Giocatore Misterioso',
      fotoProfilo:
          map['fotoProfilo'] ??
          'https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_960_720.png',
      bio: map['bio'] ?? 'Nessuna bio inserita.',
      eventiCreati: map['eventiCreati'] ?? 0,
      eventiPartecipati: map['eventiPartecipati'] ?? 0,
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
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> creaProfiloSeNonEsiste(String uid, String email) async {
    final docRef = _db.collection('utenti').doc(uid);
    final docSnap = await docRef.get();
    if (!docSnap.exists) {
      await docRef.set({
        'email': email,
        'username': 'Giocatore_${uid.substring(0, 5)}',
        'fotoProfilo':
            'https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_960_720.png',
        'bio': 'Appassionato di sport!',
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

  // --- NUOVE FUNZIONI ---
  Future<void> aggiornaFotoProfilo(String uid, String url) async {
    await _db.collection('utenti').doc(uid).update({'fotoProfilo': url});
  }

  Future<void> aggiornaBio(String uid, String nuovaBio) async {
    await _db.collection('utenti').doc(uid).update({'bio': nuovaBio});
  }
}
