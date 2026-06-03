import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/sport_event.dart';
import '../theme/app_theme.dart';

class DettaglioEventoBottomSheet extends StatelessWidget {
  final EventoFirebase evento;
  final User? user;

  const DettaglioEventoBottomSheet({
    super.key,
    required this.evento,
    required this.user,
  });

  @override
  Widget build(BuildContext context) {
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
            Icons.person_add,
            "Mancano: ${evento.partecipantiMancanti} persone",
          ),
          const SizedBox(height: 20),

          Text(
            "Descrizione:",
            style: TextStyle(color: Colors.grey[400], fontSize: 14),
          ),
          const SizedBox(height: 5),
          Text(
            evento.descrizione,
            style: const TextStyle(color: Colors.white70, fontSize: 16),
          ),
          const SizedBox(height: 25),

          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.chat),
              onPressed: () {
                Navigator.pop(context);
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    backgroundColor: Colors.black87,
                    title: const Text(
                      "Contatta l'organizzatore",
                      style: TextStyle(color: Colors.white),
                    ),
                    content: Text(
                      "Scrivi a:\n\n${evento.contatto}",
                      style: const TextStyle(
                        color: AppTheme.primaryColor,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text("Chiudi"),
                      ),
                    ],
                  ),
                );
              },
              label: const Text(
                'Mostra Contatto',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _rigaDettaglio(IconData icona, String testo) {
    return Row(
      children: [
        Icon(icona, color: AppTheme.primaryColor, size: 20),
        const SizedBox(width: 10),
        Text(testo, style: const TextStyle(color: Colors.white, fontSize: 16)),
      ],
    );
  }
}
