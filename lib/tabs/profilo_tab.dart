import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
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
  bool _caricamentoFoto = false;

  // Funzione per cambiare la FOTO
  Future<void> _cambiaFoto() async {
    final ImagePicker picker = ImagePicker();
    // 1. Scegli la foto dalla galleria
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 50,
    );

    if (image != null && widget.user != null) {
      setState(() => _caricamentoFoto = true);
      try {
        // 2. Carica il file su Firebase Storage
        File file = File(image.path);
        String fileName = 'profili/${widget.user!.uid}.jpg';
        Reference ref = FirebaseStorage.instance.ref().child(fileName);

        await ref.putFile(file);

        // 3. Prendi il link pubblico e salvalo su Firestore
        String downloadUrl = await ref.getDownloadURL();
        await _userService.aggiornaFotoProfilo(widget.user!.uid, downloadUrl);

        if (mounted)
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text("Foto aggiornata!")));
      } catch (e) {
        print("Errore caricamento: $e");
      } finally {
        setState(() => _caricamentoFoto = false);
      }
    }
  }

  // Funzione per modificare la BIO
  void _mostraDialogBio(String bioAttuale) {
    final TextEditingController bioCtrl = TextEditingController(
      text: bioAttuale,
    );
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.secondaryColor,
        title: const Text(
          "Modifica Bio",
          style: TextStyle(color: Colors.white),
        ),
        content: TextField(
          controller: bioCtrl,
          maxLines: 3,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: "Racconta qualcosa di te...",
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Annulla"),
          ),
          ElevatedButton(
            onPressed: () async {
              await _userService.aggiornaBio(
                widget.user!.uid,
                bioCtrl.text.trim(),
              );
              if (mounted) Navigator.pop(context);
            },
            child: const Text("Salva"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.user == null)
      return const Center(child: Text("Utente non trovato"));

    return StreamBuilder<UtenteFirebase?>(
      stream: _userService.getProfiloStream(widget.user!.uid),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: AppTheme.primaryColor),
          );
        }

        final profilo = snapshot.data;
        final String username = profilo?.username ?? 'Giocatore';
        final String bio = profilo?.bio ?? 'Appassionato di sport!';

        return SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 30),
              // AVATAR CON CARICAMENTO
              Stack(
                alignment: Alignment.bottomRight,
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: AppTheme.primaryColor,
                      shape: BoxShape.circle,
                    ),
                    child: CircleAvatar(
                      radius: 70,
                      backgroundColor: AppTheme.secondaryColor,
                      backgroundImage: NetworkImage(profilo?.fotoProfilo ?? ''),
                      child: _caricamentoFoto
                          ? const CircularProgressIndicator(color: Colors.white)
                          : null,
                    ),
                  ),
                  CircleAvatar(
                    backgroundColor: AppTheme.primaryColor,
                    child: IconButton(
                      icon: const Icon(Icons.edit, color: Colors.white),
                      onPressed: _cambiaFoto,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                username,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Text(
                widget.user!.email!,
                style: const TextStyle(color: Colors.white54),
              ),

              const SizedBox(height: 25),

              // SEZIONE BIO ARRICCHITA
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: InkWell(
                  onTap: () => _mostraDialogBio(bio),
                  child: Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.format_quote,
                          color: AppTheme.primaryColor,
                        ),
                        Text(
                          bio,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 40),

              // STATISTICHE IN CARD
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _statCard(
                    profilo?.eventiCreati.toString() ?? '0',
                    "Creati",
                    Icons.emoji_events,
                  ),
                  _statCard(
                    profilo?.eventiPartecipati.toString() ?? '0',
                    "Partecipati",
                    Icons.groups,
                  ),
                ],
              ),

              const SizedBox(height: 50),

              // LOGOUT
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: widget.onLogout,
                    icon: const Icon(Icons.logout, color: Colors.redAccent),
                    label: const Text(
                      "ESCI DALL'ACCOUNT",
                      style: TextStyle(color: Colors.redAccent),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.redAccent),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        );
      },
    );
  }

  Widget _statCard(String valore, String etichetta, IconData icona) {
    return Container(
      width: 140,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.secondaryColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        children: [
          Icon(icona, color: AppTheme.primaryColor),
          const SizedBox(height: 10),
          Text(
            valore,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          Text(
            etichetta,
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
