import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../theme/app_theme.dart';
import '../services/user_service.dart';
import '../services/event_service.dart';
import '../models/sport_event.dart';
import '../widgets/dettaglio_evento.dart';

class ProfiloTab extends StatefulWidget {
  final User? user;
  final VoidCallback onLogout;

  const ProfiloTab({super.key, required this.user, required this.onLogout});

  @override
  State<ProfiloTab> createState() => _ProfiloTabState();
}

class _ProfiloTabState extends State<ProfiloTab> {
  final UserService _userService = UserService();
  final EventService _eventService = EventService();
  bool _caricamentoFoto = false;

  Future<void> _cambiaFoto() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 50,
    );

    if (image != null && widget.user != null) {
      setState(() => _caricamentoFoto = true);
      try {
        File file = File(image.path);
        String fileName = 'profili/${widget.user!.uid}.jpg';
        Reference ref = FirebaseStorage.instance.ref().child(fileName);
        await ref.putFile(file);

        String downloadUrl = await ref.getDownloadURL();
        await _userService.aggiornaFotoProfilo(widget.user!.uid, downloadUrl);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Foto aggiornata!"), backgroundColor: Colors.green));
        }
      } catch (e) {
        print("Errore caricamento: $e");
      } finally {
        setState(() => _caricamentoFoto = false);
      }
    }
  }

  void _mostraDialogUsername(String nomeAttuale) {
    final TextEditingController nomeCtrl = TextEditingController(text: nomeAttuale);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.secondaryColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15), side: const BorderSide(color: AppTheme.primaryColor)),
        title: const Text("Modifica Username", style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: nomeCtrl,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(hintText: "Scegli il tuo nome da giocatore..."),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Annulla", style: TextStyle(color: Colors.white54))),
          ElevatedButton(
            onPressed: () async {
              if (nomeCtrl.text.trim().isNotEmpty) {
                await _userService.aggiornaUsername(widget.user!.uid, nomeCtrl.text.trim());
              }
              if (mounted) Navigator.pop(context);
            },
            child: const Text("Salva"),
          ),
        ],
      ),
    );
  }

  void _mostraDialogBio(String bioAttuale) {
    final TextEditingController bioCtrl = TextEditingController(text: bioAttuale);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.secondaryColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15), side: const BorderSide(color: AppTheme.primaryColor)),
        title: const Text("Modifica Bio", style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: bioCtrl,
          maxLines: 3,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(hintText: "Racconta qualcosa di te..."),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Annulla", style: TextStyle(color: Colors.white54))),
          ElevatedButton(
            onPressed: () async {
              await _userService.aggiornaBio(widget.user!.uid, bioCtrl.text.trim());
              if (mounted) Navigator.pop(context);
            },
            child: const Text("Salva"),
          ),
        ],
      ),
    );
  }

  Widget _buildImeiEventi() {
    return StreamBuilder<List<EventoFirebase>>(
      stream: _eventService.getEventiInTempoReale(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: AppTheme.primaryColor));
        }

        final tuttiEventi = snapshot.data ?? [];

        // Filtra: solo eventi creati da me o a cui partecipo
        final mieiEventi = tuttiEventi.where((evento) =>
        evento.creatorId == widget.user!.uid ||
            evento.partecipantiId.contains(widget.user!.uid)
        ).toList();

        if (mieiEventi.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(20),
            child: Center(
              child: Text("Non sei iscritto a nessun evento al momento.",
                  style: TextStyle(color: Colors.white54, fontStyle: FontStyle.italic)),
            ),
          );
        }

        return ListView.builder(
          shrinkWrap: true, // Importante per farlo stare in una ScrollView
          physics: const NeverScrollableScrollPhysics(), // Disabilita lo scroll interno
          itemCount: mieiEventi.length,
          itemBuilder: (context, index) {
            final evento = mieiEventi[index];
            final bool isCreatore = evento.creatorId == widget.user!.uid;

            return Card(
              color: Colors.white.withOpacity(0.05),
              margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                  side: BorderSide(color: isCreatore ? AppTheme.primaryColor : Colors.transparent, width: 1)
              ),
              child: ListTile(onTap: () {
                showModalBottomSheet(
                  context: context,
                  backgroundColor: AppTheme.secondaryColor,
                  isScrollControlled: true,
                  shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
                  builder: (context) => DettaglioEventoBottomSheet(evento: evento, user: widget.user),
                );
              },
                leading: CircleAvatar(
                  backgroundColor: isCreatore ? AppTheme.primaryColor.withOpacity(0.2) : Colors.white10,
                  child: Icon(Icons.sports, color: isCreatore ? AppTheme.primaryColor : Colors.white70),
                ),
                title: Text(evento.titolo, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                subtitle: Text("${evento.orario}\n${evento.luogo}", style: const TextStyle(color: Colors.white70, fontSize: 12)),
                trailing: isCreatore
                    ? const Icon(Icons.star, color: Colors.amber, size: 24) // Stella se sei il creatore
                    : const Icon(Icons.check_circle, color: Colors.green, size: 24), // Spunta se sei partecipante
                isThreeLine: true,
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.user == null) return const Center(child: Text("Utente non trovato"));

    return StreamBuilder<UtenteFirebase?>(
      stream: _userService.getProfiloStream(widget.user!.uid),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: AppTheme.primaryColor));
        }

        final profilo = snapshot.data;
        final String username = profilo?.username ?? 'Giocatore';
        final String bio = profilo?.bio ?? 'Appassionato di sport!';

        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 30),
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
                      child: _caricamentoFoto ? const CircularProgressIndicator(color: Colors.white) : null,
                    ),
                  ),
                  CircleAvatar(
                    backgroundColor: AppTheme.primaryColor,
                    child: IconButton(icon: const Icon(Icons.camera_alt, color: Colors.white), onPressed: _cambiaFoto),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    username,
                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit, color: AppTheme.primaryColor, size: 20),
                    onPressed: () => _mostraDialogUsername(username),
                  )
                ],
              ),
              Text(widget.user!.email!, style: const TextStyle(color: Colors.white54)),
              const SizedBox(height: 25),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: InkWell(
                  onTap: () => _mostraDialogBio(bio),
                  borderRadius: BorderRadius.circular(15),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: Colors.white10),
                    ),
                    child: Column(
                      children: [
                        const Icon(Icons.format_quote, color: AppTheme.primaryColor),
                        Text(
                          bio,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white70, fontStyle: FontStyle.italic),
                        ),
                        const SizedBox(height: 5),
                        const Text("Tocca per modificare", style: TextStyle(color: Colors.white30, fontSize: 10)),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 40),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _statCard(profilo?.eventiCreati.toString() ?? '0', "Creati", Icons.emoji_events),
                  _statCard(profilo?.eventiPartecipati.toString() ?? '0', "Partecipati", Icons.groups),
                ],
              ),
              const SizedBox(height: 40),

              // --- TITOLO SEZIONE I MIEI EVENTI ---
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 24),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text("I MIEI EVENTI", style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                ),
              ),
              const SizedBox(height: 10),

              // --- LISTA DEGLI EVENTI ---
              _buildImeiEventi(),

              const SizedBox(height: 40),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: widget.onLogout,
                    icon: const Icon(Icons.logout, color: Colors.redAccent),
                    label: const Text("ESCI DALL'ACCOUNT", style: TextStyle(color: Colors.redAccent)),
                    style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.redAccent),
                        padding: const EdgeInsets.symmetric(vertical: 15)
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
        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 4))],
      ),
      child: Column(
        children: [
          Icon(icona, color: AppTheme.primaryColor, size: 28),
          const SizedBox(height: 10),
          Text(valore, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white)),
          Text(etichetta, style: const TextStyle(color: Colors.grey, fontSize: 13)),
        ],
      ),
    );
  }
}