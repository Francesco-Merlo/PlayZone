import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/sport_event.dart';
import '../theme/app_theme.dart';
import '../services/event_service.dart';

class DettaglioEventoBottomSheet extends StatelessWidget {
  final EventoFirebase evento;
  final User? user;
  final EventService eventService = EventService();

  DettaglioEventoBottomSheet({
    super.key,
    required this.evento,
    required this.user,
  });

  Future<void> _contattaOrganizzatore(BuildContext context, String email, String titoloEvento) async {
    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      path: email,
      query: 'subject=PlayZone: Info per evento "$titoloEvento"&body=Ciao, sono interessato!',
    );
    if (await canLaunchUrl(emailLaunchUri)) {
      await launchUrl(emailLaunchUri);
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Impossibile aprire l'app email.")),
        );
      }
    }
  }

  Widget _rigaInfo(IconData icona, String testo, {Color coloreTesto = Colors.white70}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icona, color: AppTheme.primaryColor, size: 20),
          const SizedBox(width: 12),
          Text(
            testo,
            style: TextStyle(
              color: coloreTesto,
              fontSize: 15,
              fontWeight: coloreTesto == Colors.redAccent ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (user == null) return const SizedBox.shrink();

    bool isCreatore = evento.creatorId == user!.uid;
    bool isPartecipante = evento.partecipantiId.contains(user!.uid);
    bool isCompleto = evento.isCompleto;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 50,
              height: 5,
              decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(10)),
            ),
          ),
          const SizedBox(height: 25),
          Text(evento.titolo, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 15),
          _rigaInfo(Icons.calendar_today, evento.orario),
          _rigaInfo(Icons.location_on, evento.luogo),
          _rigaInfo(Icons.category, evento.categoria),
          _rigaInfo(Icons.leaderboard, "Livello: ${evento.livello}"),
          _rigaInfo(
            Icons.people,
            "${evento.partecipanti} / ${evento.maxPartecipanti} Giocatori confermati",
            coloreTesto: isCompleto ? Colors.redAccent : Colors.white70,
          ),
          const Divider(color: Colors.white24, height: 40),
          const Text("DESCRIZIONE", style: TextStyle(color: Colors.grey, fontSize: 12, letterSpacing: 1.2)),
          const SizedBox(height: 8),
          Text(
            evento.descrizione.isEmpty ? "Nessuna descrizione." : evento.descrizione,
            style: const TextStyle(color: Colors.white, fontSize: 16, height: 1.4),
          ),
          const SizedBox(height: 30),
          if (isCreatore)
            Column(
              children: [
                Container(
                  width: double.infinity,
                  alignment: Alignment.center,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text("👑 Sei l'organizzatore di questo evento", style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(height: 15),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      bool conferma = await showDialog(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          backgroundColor: AppTheme.secondaryColor,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15), side: const BorderSide(color: Colors.redAccent)),
                          title: const Text("Elimina Evento", style: TextStyle(color: Colors.white)),
                          content: const Text("Sei sicuro di voler annullare questo evento?", style: TextStyle(color: Colors.white70)),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("Indietro", style: TextStyle(color: Colors.white54))),
                            ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent), onPressed: () => Navigator.pop(ctx, true), child: const Text("Si, Elimina", style: TextStyle(color: Colors.white))),
                          ],
                        ),
                      ) ?? false;

                      if (conferma) {
                        await eventService.eliminaEvento(evento.id!, user!.uid);
                        if (context.mounted) {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Evento eliminato!'), backgroundColor: Colors.redAccent));
                        }
                      }
                    },
                    icon: const Icon(Icons.delete_forever, color: Colors.white),
                    label: const Text("ELIMINA EVENTO", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, padding: const EdgeInsets.symmetric(vertical: 16)),
                  ),
                ),
              ],
            )
          else
            Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      if (isPartecipante) {
                        await eventService.abbandonaEvento(evento.id!, user!.uid);
                        if (context.mounted) Navigator.pop(context);
                      } else if (!isCompleto) {
                        await eventService.partecipaEvento(evento.id!, user!.uid);
                        if (context.mounted) Navigator.pop(context);
                      }
                    },
                    icon: Icon(isPartecipante ? Icons.remove_circle_outline : (isCompleto ? Icons.block : Icons.check_circle_outline), color: Colors.white),
                    label: Text(
                      isPartecipante ? "ABBANDONA EVENTO" : (isCompleto ? "EVENTO AL COMPLETO" : "PARTECIPA ALL'EVENTO"),
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isPartecipante ? Colors.redAccent : (isCompleto ? Colors.grey : Colors.green),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => _contattaOrganizzatore(context, evento.creatorEmail, evento.titolo),
                    icon: const Icon(Icons.email, color: Colors.white),
                    label: const Text("CONTATTA ORGANIZZATORE", style: TextStyle(color: Colors.white)),
                    style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.white24), padding: const EdgeInsets.symmetric(vertical: 16)),
                  ),
                ),
              ],
            )
        ],
      ),
    );
  }
}