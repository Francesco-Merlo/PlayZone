import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/sport_event.dart';
import '../theme/app_theme.dart';
import '../services/event_service.dart'; 

class DettaglioEventoBottomSheet extends StatelessWidget {
  final EventoFirebase evento;
  final User? user;
  final EventService _eventService = EventService(); // Inizializza il servizio

  DettaglioEventoBottomSheet({
    super.key,
    required this.evento,
    required this.user,
  });

  @override
  Widget build(BuildContext context) {
    // Controlla se l'utente attuale è il creatore dell'evento
    bool isCreatore = user != null && evento.creatoreId == user!.uid;

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            evento.titolo,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Divider(color: Colors.white24, height: 30),

          _rigaDettaglio(Icons.access_time, evento.orario),
          const SizedBox(height: 10),
          _rigaDettaglio(Icons.place, evento.luogo),
          const SizedBox(height: 10),
          _rigaDettaglio(Icons.leaderboard, "Livello: ${evento.livello}"),
          const SizedBox(height: 10),
          _rigaDettaglio(
            Icons.group_add,
            "Mancano: ${evento.partecipantiMancanti} giocatori",
            coloreIcona: Colors.amber,
          ),
          const SizedBox(height: 15),
          const Text("Descrizione:", style: TextStyle(color: Colors.white54, fontSize: 14)),
          const SizedBox(height: 5),
          Text(
            evento.descrizione.isEmpty ? "Nessuna descrizione." : evento.descrizione,
            style: const TextStyle(color: Colors.white, fontSize: 16),
          ),
          const SizedBox(height: 30),

          // SEZIONE BOTTONI: Diversa a seconda se sei il creatore o no
          SizedBox(
            width: double.infinity,
            height: 50,
            child: isCreatore
                ? ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
              onPressed: () async {
                // Finestra di conferma prima di eliminare
                bool conferma = await showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    backgroundColor: Colors.black87,
                    title: const Text("Elimina Annuncio", style: TextStyle(color: Colors.white)),
                    content: const Text("Sei sicuro di voler eliminare questo evento?", style: TextStyle(color: Colors.white70)),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("Annulla", style: TextStyle(color: Colors.grey))),
                      ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
                          onPressed: () => Navigator.pop(ctx, true),
                          child: const Text("Elimina", style: TextStyle(color: Colors.white))
                      ),
                    ],
                  ),
                ) ?? false;

                if (conferma) {
                  await _eventService.eliminaEvento(evento.id);
                  if (context.mounted) {
                    Navigator.pop(context); // Chiude il BottomSheet
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Evento eliminato"), backgroundColor: Colors.redAccent));
                  }
                }
              },
              icon: const Icon(Icons.delete, color: Colors.white),
              label: const Text('ELIMINA EVENTO', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
            )
                : ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    backgroundColor: Colors.black87,
                    title: const Text("Contatta l'organizzatore", style: TextStyle(color: Colors.white)),
                    content: Text(
                      "Scrivi a:\n\n${evento.contatto}",
                      style: const TextStyle(color: AppTheme.primaryColor, fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(context), child: const Text("Chiudi", style: TextStyle(color: Colors.white))),
                    ],
                  ),
                );
              },
              icon: const Icon(Icons.message, color: Colors.white),
              label: const Text('MOSTRA CONTATTO', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _rigaDettaglio(IconData icona, String testo, {Color? coloreIcona}) {
    return Row(
      children: [
        Icon(icona, color: coloreIcona ?? AppTheme.primaryColor, size: 20),
        const SizedBox(width: 10),
        Text(testo, style: const TextStyle(color: Colors.white, fontSize: 16)),
      ],
    );
  }
}