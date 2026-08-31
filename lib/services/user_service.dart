import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_profile.dart';

class UserService {
  UserService({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  // Recupero anche le registrazioni incomplete, senza sovrascrivere un profilo esistente.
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

  // Lo stream permette al profilo di aggiornarsi dopo ogni modifica salvata.
  Stream<Utente?> getProfiloStream(String uid) {
    return _db.collection('utenti').doc(uid).snapshots().map((snapshot) {
      final dati = snapshot.data();
      if (dati == null) {
        return null;
      }
      return Utente.fromMap(dati, snapshot.id);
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
