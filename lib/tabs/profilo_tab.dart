import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../theme/app_theme.dart';
import '../services/user_service.dart';

class ProfiloTab extends StatefulWidget {
  final User? user;
  final VoidCallback onLogout;

  const ProfiloTab({super.key, required this.user, required this.onLogout});

  @override
  State<ProfiloTab> createState() => _ProfiloTabState();
}

class _ProfiloTabState extends State<ProfiloTab> {
  final UserService _userService = UserService();

  // Funzione per mostrare il popup di modifica nome
  void _mostraDialogModificaNome(String nomeAttuale) {
    final TextEditingController nomeCtrl = TextEditingController(
      text: nomeAttuale,
    );

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppTheme.secondaryColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
            side: const BorderSide(color: AppTheme.primaryColor),
          ),
          title: const Text(
            "Modifica Username",
            style: TextStyle(color: Colors.white),
          ),
          content: TextField(
            controller: nomeCtrl,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(labelText: 'Nuovo Username'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                "Annulla",
                style: TextStyle(color: Colors.white54),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                if (nomeCtrl.text.trim().isNotEmpty && widget.user != null) {
                  await _userService.aggiornaUsername(
                    widget.user!.uid,
                    nomeCtrl.text.trim(),
                  );
                  if (context.mounted) Navigator.pop(context);
                }
              },
              child: const Text("Salva"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.user == null)
      return const Center(child: Text("Utente non loggato"));

    // Usiamo StreamBuilder per ascoltare i cambiamenti del profilo in tempo reale
    return StreamBuilder<UtenteFirebase?>(
      stream: _userService.getProfiloStream(widget.user!.uid),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: AppTheme.primaryColor),
          );
        }

        // Se l'utente non ha ancora il profilo su Firestore, mostriamo i dati vecchi di fallback
        final profilo = snapshot.data;
        final String email =
            profilo?.email ?? widget.user!.email ?? 'Nessuna email';
        final String username = profilo?.username ?? 'Giocatore_Sconosciuto';
        final int creati = profilo?.eventiCreati ?? 0;
        final int partecipati = profilo?.eventiPartecipati ?? 0;

        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    CircleAvatar(
                      radius: 65,
                      backgroundImage: NetworkImage(
                        profilo?.fotoProfilo ??
                            'https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_960_720.png',
                      ),
                      backgroundColor: Colors.transparent,
                    ),
                    // Futuro bottone per cambiare foto profilo
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: AppTheme.primaryColor,
                      child: IconButton(
                        icon: const Icon(
                          Icons.camera_alt,
                          size: 18,
                          color: Colors.white,
                        ),
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                "Funzione 'Cambia Foto' in arrivo!",
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Nome utente cliccabile per modificarlo
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      username,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.edit,
                        color: Colors.grey,
                        size: 20,
                      ),
                      onPressed: () => _mostraDialogModificaNome(username),
                    ),
                  ],
                ),

                // Mostriamo l'email sotto in piccolo
                Text(
                  email,
                  style: const TextStyle(color: Colors.white54, fontSize: 14),
                ),
                const SizedBox(height: 10),
                const Text(
                  '4.8/5 ⭐ Affidabilità',
                  style: TextStyle(color: Colors.amber),
                ),

                const SizedBox(height: 40),
                // Le vere statistiche
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _statWidget(creati.toString(), "Eventi\nCreati"),
                    _statWidget(partecipati.toString(), "Eventi\nPartecipati"),
                  ],
                ),

                const SizedBox(height: 50),
                ElevatedButton.icon(
                  onPressed: widget.onLogout,
                  icon: const Icon(Icons.logout),
                  label: const Text('Logout'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _statWidget(String n, String t) => Column(
    children: [
      Text(
        n,
        style: const TextStyle(
          color: AppTheme.primaryColor,
          fontSize: 26,
          fontWeight: FontWeight.bold,
        ),
      ),
      const SizedBox(height: 5),
      Text(
        t,
        textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.grey, fontSize: 12),
      ),
    ],
  );
}
