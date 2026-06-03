import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/user_service.dart';
import '../theme/app_theme.dart';

class ProfiloTab extends StatefulWidget {
  final User? user;
  final VoidCallback onLogout;

  const ProfiloTab({super.key, required this.user, required this.onLogout});

  @override
  State<ProfiloTab> createState() => _ProfiloTabState();
}

class _ProfiloTabState extends State<ProfiloTab> {
  final UserService _userService = UserService();

  @override
  void initState() {
    super.initState();
    // Assicuriamoci che l'utente abbia un profilo nel database appena apre questa pagina
    if (widget.user != null) {
      _userService.creaProfiloSeNonEsiste(
        widget.user!.uid,
        widget.user!.email ?? '',
      );
    }
  }

  // --- Finestra di dialogo per modificare il profilo ---
  void _mostraDialogModificaProfilo(UtenteFirebase utenteCorrente) {
    final usernameCtrl = TextEditingController(text: utenteCorrente.username);
    final bioCtrl = TextEditingController(text: utenteCorrente.bio);
    bool isLoading = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) {
          return AlertDialog(
            backgroundColor: AppTheme.secondaryColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: const BorderSide(color: AppTheme.primaryColor, width: 1),
            ),
            title: const Text(
              'Modifica Profilo',
              style: TextStyle(color: Colors.white),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: usernameCtrl,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Nome Utente (Username)',
                    labelStyle: TextStyle(color: Colors.white70),
                  ),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: bioCtrl,
                  maxLines: 3,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Bio / Descrizione',
                    labelStyle: TextStyle(color: Colors.white70),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  'Annulla',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
              isLoading
                  ? const CircularProgressIndicator(
                      color: AppTheme.primaryColor,
                    )
                  : ElevatedButton(
                      onPressed: () async {
                        setStateDialog(() => isLoading = true);
                        // Aggiorna nel database!
                        await _userService.aggiornaUsername(
                          widget.user!.uid,
                          usernameCtrl.text,
                        );
                        await _userService.aggiornaBio(
                          widget.user!.uid,
                          bioCtrl.text,
                        );
                        if (mounted) Navigator.pop(context);
                      },
                      child: const Text('Salva'),
                    ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.user == null)
      return const Center(
        child: Text("Non autenticato", style: TextStyle(color: Colors.white)),
      );

    // Usiamo StreamBuilder per aggiornare il profilo in tempo reale se ci sono modifiche!
    return StreamBuilder<UtenteFirebase?>(
      stream: _userService.getProfiloStream(widget.user!.uid),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: AppTheme.primaryColor),
          );
        }

        final utente = snapshot.data;
        if (utente == null) {
          return const Center(
            child: Text(
              "Errore caricamento profilo",
              style: TextStyle(color: Colors.white),
            ),
          );
        }

        return SingleChildScrollView(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  // --- FOTO PROFILO ---
                  Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      CircleAvatar(
                        radius: 65,
                        backgroundColor: Colors.white10,
                        backgroundImage: NetworkImage(utente.fotoProfilo),
                      ),
                      // Tasto modifica profilo
                      GestureDetector(
                        onTap: () => _mostraDialogModificaProfilo(utente),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: const BoxDecoration(
                            color: AppTheme.primaryColor,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.edit,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // --- USERNAME ---
                  Text(
                    utente.username,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),

                  // --- EMAIL ---
                  Text(
                    utente.email,
                    style: const TextStyle(color: Colors.white54, fontSize: 16),
                  ),
                  const SizedBox(height: 20),

                  // --- BIO ---
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: Colors.white10),
                    ),
                    child: Text(
                      '\"${utente.bio}\"',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontStyle: FontStyle.italic,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),

                  // --- STATISTICHE ---
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _colonnaStatistica(
                        utente.eventiCreati.toString(),
                        "Eventi\nCreati",
                      ),
                      _colonnaStatistica(
                        utente.eventiPartecipati.toString(),
                        "Eventi\nPartecipati",
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),

                  // --- PULSANTE LOGOUT ---
                  ElevatedButton.icon(
                    onPressed: widget.onLogout,
                    icon: const Icon(Icons.logout),
                    label: const Text('Esci dall\'account'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 30,
                        vertical: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _colonnaStatistica(String numero, String testo) {
    return Column(
      children: [
        Text(
          numero,
          style: const TextStyle(
            color: AppTheme.primaryColor,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          testo,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.grey, fontSize: 14),
        ),
      ],
    );
  }
}
