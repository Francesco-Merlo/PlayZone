import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:share_plus/share_plus.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';
import '../models/sport_event.dart';
import '../theme/app_theme.dart';
import '../services/event_service.dart';
import '../providers/app_provider.dart';

class DettaglioEventoBottomSheet extends StatelessWidget {
  final Evento evento;
  final User? user;
  final EventService _eventService = EventService();

  DettaglioEventoBottomSheet({
    super.key,
    required this.evento,
    required this.user,
  });

  @override
  Widget build(BuildContext context) {
    bool isCreatore = user != null && evento.creatoreId == user!.uid;

    // CALCOLO DELLA DISTANZA IN TEMPO REALE
    String stringaDistanza = "";
    try {
      // Leggiamo la tua posizione attuale dal Provider
      final posizioneAttuale = context.read<AppProvider>().posizioneAttuale;

      if (posizioneAttuale != null) {
        // Calcoliamo quanti metri ci sono tra te e il campetto
        double distanzaMetri = Geolocator.distanceBetween(
          posizioneAttuale.latitude,
          posizioneAttuale.longitude,
          evento.coordinate.latitude,
          evento.coordinate.longitude,
        );

        // Se è vicino lo scriviamo in Metri, sennò in Chilometri!
        if (distanzaMetri < 1000) {
          stringaDistanza = " (A ${distanzaMetri.toInt()} m da te)";
        } else {
          stringaDistanza =
              " (A ${(distanzaMetri / 1000).toStringAsFixed(1)} km da te)";
        }
      }
    } catch (e) {
      // Se c'è un problema temporaneo col GPS, ignora e lascia vuoto
    }
    // ----------------------------------------------------

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  evento.titolo,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(
                  Icons.share,
                  color: Colors.blueAccent,
                  size: 28,
                ),
                onPressed: () {
                  final String testoCondivisione =
                      "🔥 Ehi! C'è una partita su PlayZone:\n\n"
                      "🏆 ${evento.titolo}\n"
                      "📍 Dove: ${evento.luogo}\n"
                      "🕒 Quando: ${evento.orario}\n"
                      "👥 Mancano: ${evento.partecipantiMancanti} giocatori!\n\n"
                      "Apri PlayZone per unirti o contatta l'organizzatore!";

                  Share.share(testoCondivisione);
                },
              ),
            ],
          ),
          const Divider(color: Colors.white24, height: 30),

          _rigaDettaglio(Icons.access_time, evento.orario),
          const SizedBox(height: 10),

          // --- STAMPIAMO IL LUOGO + LA DISTANZA ESATTA! ---
          _rigaDettaglio(Icons.place, "${evento.luogo}$stringaDistanza"),

          const SizedBox(height: 10),
          _rigaDettaglio(Icons.leaderboard, "Livello: ${evento.livello}"),
          const SizedBox(height: 10),
          _rigaDettaglio(
            Icons.group_add,
            "Mancano: ${evento.partecipantiMancanti} giocatori",
            coloreIcona: Colors.amber,
          ),
          const SizedBox(height: 15),
          const Text(
            "Descrizione:",
            style: TextStyle(color: Colors.white54, fontSize: 14),
          ),
          const SizedBox(height: 5),
          Text(
            evento.descrizione.isEmpty
                ? "Nessuna descrizione."
                : evento.descrizione,
            style: const TextStyle(color: Colors.white, fontSize: 16),
          ),
          const SizedBox(height: 30),

          SizedBox(
            width: double.infinity,
            height: 50,
            child: isCreatore
                ? ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                    ),
                    onPressed: () async {
                      bool conferma =
                          await showDialog(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              backgroundColor: Colors.black87,
                              title: const Text(
                                "Elimina Annuncio",
                                style: TextStyle(color: Colors.white),
                              ),
                              content: const Text(
                                "Sei sicuro di voler eliminare questo evento?",
                                style: TextStyle(color: Colors.white70),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx, false),
                                  child: const Text(
                                    "Annulla",
                                    style: TextStyle(color: Colors.grey),
                                  ),
                                ),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.redAccent,
                                  ),
                                  onPressed: () => Navigator.pop(ctx, true),
                                  child: const Text(
                                    "Elimina",
                                    style: TextStyle(color: Colors.white),
                                  ),
                                ),
                              ],
                            ),
                          ) ??
                          false;

                      if (conferma) {
                        await _eventService.eliminaEvento(evento.id);
                        if (context.mounted) {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Evento eliminato"),
                              backgroundColor: Colors.redAccent,
                            ),
                          );
                        }
                      }
                    },
                    icon: const Icon(Icons.delete, color: Colors.white),
                    label: const Text(
                      'ELIMINA EVENTO',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  )
                : ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                    ),
                    onPressed: () {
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
                              child: const Text(
                                "Chiudi",
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                    icon: const Icon(Icons.message, color: Colors.white),
                    label: const Text(
                      'MOSTRA CONTATTO',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  // --- Funzione modificata per far andare a capo il testo lungo ---
  Widget _rigaDettaglio(IconData icona, String testo, {Color? coloreIcona}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment
          .start, // Allinea l'icona in alto se il testo va a capo
      children: [
        Icon(icona, color: coloreIcona ?? AppTheme.primaryColor, size: 20),
        const SizedBox(width: 10),
        Expanded(
          // L'Expanded fa in modo che il testo non esca dallo schermo!
          child: Text(
            testo,
            style: const TextStyle(color: Colors.white, fontSize: 16),
          ),
        ),
      ],
    );
  }
}
