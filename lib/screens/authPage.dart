import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/user_service.dart'; 

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool isLogin = true;
  String errorMessage = '';

  // 1. METODO PER IL LOGIN
  Future<void> signIn() async {
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
    } on FirebaseAuthException catch (e) {
      setState(() {
        errorMessage = e.message ?? 'Errore di accesso';
      });
    }
  }

  // 2. METODO PER LA REGISTRAZIONE
  Future<void> createUser() async {
    try {
      // 1. Crea l'account su Firebase Auth
      UserCredential userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
            email: _emailController.text.trim(),
            password: _passwordController.text.trim(),
          );

      // 2. Crea il profilo reale sul Database Firestore!
      if (userCredential.user != null) {
        await UserService().creaProfiloSeNonEsiste(
          userCredential.user!.uid,
          userCredential.user!.email!,
        );
      }
    } on FirebaseAuthException catch (e) {
      setState(() {
        errorMessage = e.message ?? 'Errore di registrazione';
      });
    }
  }

  // 3. IL NUOVO METODO SUBMIT (Collega il bottone alle due funzioni)
  Future<void> submit() async {
    // Controllo sicurezza: i campi non devono essere vuoti
    if (_emailController.text.trim().isEmpty ||
        _passwordController.text.trim().isEmpty) {
      setState(() {
        errorMessage = "Per favore, inserisci Email e Password.";
      });
      return; // Ferma l'esecuzione qui
    }

    // Se stiamo facendo il login chiama signIn, altrimenti createUser
    if (isLogin) {
      await signIn();
    } else {
      await createUser();
    }
  }

  @override
  Widget build(BuildContext context) {
    // Definiamo i colori a tema "PlayZone"
    final Color primaryColor = Colors.deepPurpleAccent;
    final Color secondaryColor = Colors.black87;

    return Scaffold(
      // Sfondo con gradiente scuro
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              secondaryColor,
              secondaryColor.withOpacity(0.8),
              primaryColor.withOpacity(0.3), // Un tocco di viola in fondo
            ],
          ),
        ),
        child: SingleChildScrollView(
          // Permette lo scrolling se la tastiera copre i campi
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              const SizedBox(height: 80), // Spazio dall'alto
              // LOGO / ICONA PLAYZONE
              Icon(
                Icons.sports_esports_outlined, // Icona a forma di controller
                size: 100,
                color: primaryColor,
              ),
              const SizedBox(height: 15),

              // TITOLO
              Text(
                'PlayZone',
                style: TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 2,
                  shadows: [
                    Shadow(color: primaryColor, blurRadius: 10), // Effetto neon
                  ],
                ),
              ),
              const SizedBox(height: 5),

              // SOTTOTITOLO (DINAMICO)
              Text(
                isLogin ? 'Accedi per giocare' : 'Crea il tuo account',
                style: const TextStyle(fontSize: 16, color: Colors.grey),
              ),
              const SizedBox(height: 50),

              // CAMPO EMAIL STILIZZATO
              Container(
                decoration: BoxDecoration(
                  color: Colors.white10,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: TextField(
                  controller: _emailController,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Email',
                    labelStyle: const TextStyle(color: Colors.grey),
                    prefixIcon: Icon(
                      Icons.email_outlined,
                      color: primaryColor,
                    ), // Icona a sinistra
                    border: InputBorder.none, // Togliamo il bordo di default
                    contentPadding: const EdgeInsets.all(16),
                  ),
                ),
              ),
              const SizedBox(height: 15),

              // CAMPO PASSWORD STILIZZATO
              Container(
                decoration: BoxDecoration(
                  color: Colors.white10,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: TextField(
                  controller: _passwordController,
                  obscureText: true,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Password',
                    labelStyle: const TextStyle(color: Colors.grey),
                    prefixIcon: Icon(Icons.lock_outlined, color: primaryColor),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.all(16),
                  ),
                ),
              ),

              // MESSAGGIO DI ERRORE (SE ESISTE)
              if (errorMessage.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 15),
                  child: Text(
                    errorMessage,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.redAccent,
                      fontSize: 14,
                    ),
                  ),
                ),
              const SizedBox(height: 30),

              // BOTTONE PRINCIPALE STILIZZATO
              Container(
                width: double.infinity,
                height: 55,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: primaryColor.withOpacity(0.5),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: Text(
                    isLogin ? 'ACCEDI' : 'REGISTRATI',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // TESTO PER CAMBIARE MODALITÀ
              TextButton(
                onPressed: () {
                  setState(() {
                    isLogin = !isLogin;
                    errorMessage =
                        ''; // Puliamo l'errore al cambio di schermata
                  });
                },
                child: Text(
                  isLogin
                      ? 'Non hai un account? Crea uno ora'
                      : 'Hai già un account? Accedi',
                  style: const TextStyle(color: Colors.grey),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
