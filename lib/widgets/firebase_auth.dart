import 'package:firebase_auth/firebase_auth.dart';

class Auth {
  //istanza che si occupa della gestione dell'autentificazione
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  //prendiamo il nostro utente da firebaseAuth.currentUser
  User? get currenteUser => _firebaseAuth.currentUser;

  //prendiamo in modo costante i cambiamenti
  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  Future<void> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    await _firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<void> createUserWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    await _firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<void> signOut() async {
    await _firebaseAuth.signOut();
  }
} //Auth
