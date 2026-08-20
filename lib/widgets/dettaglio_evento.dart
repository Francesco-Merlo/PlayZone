import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:share_plus/share_plus.dart';

import '../models/sport_event.dart';
import '../providers/app_provider.dart';
import '../services/event_service.dart';
import '../theme/app_theme.dart';

class DettaglioEventoBottomSheet extends ConsumerWidget {
  final Evento evento;
  final User? user;
  final EventService _eventService = EventService();

  DettaglioEventoBottomSheet({
    super.key,
    required this.evento,
    required this.user,
  });

  String _calcolaDistanza(WidgetRef ref) {
    // La posizione viene letta da Riverpod quando si aprono i dettagli.
    final posizioneAttuale = ref.read(appProvider).posizioneAttuale;

    if (posizioneAttuale == null) {
      return '';
    }

    final distanzaMetri = Geolocator.distanceBetween(
      posizioneAttuale.latitude,
      posizioneAttuale.longitude,
      evento.coordinate.latitude,
      evento.coordinate.longitude,
    );

    if (distanzaMetri < 1000) {
      return ' (A ${distanzaMetri.toInt()} m da te)';
    }

    final distanzaKm = (distanzaMetri / 1000).toStringAsFixed(1);
    return ' (A $distanzaKm km da te)';
  }

  Future<void> _condividiEvento() async {
    final testoCondivisione =
        "🔥 Ehi! C'è una partita su PlayZone:\n\n"
        "🏆 ${evento.titolo}\n"
        "📍 Dove: ${evento.luogo}\n"
        "🕒 Quando: ${evento.orario}\n"
        "👥 Mancano: ${evento.partecipantiMancanti} giocatori!\n\n"
        "Apri PlayZone per unirti o contatta l'organizzatore!";

    await SharePlus.instance.share(ShareParams(text: testoCondivisione));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isCreatore = user != null && evento.creatoreId == user!.uid;

    final stringaDistanza = _calcolaDistanza(ref);

    return Padding(
      padding: const EdgeInsets.all(24),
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
                onPressed: _condividiEvento,
              ),
            ],
          ),
          const Divider(color: Colors.white24, height: 30),
          _rigaDettaglio(Icons.access_time, evento.orario),
          const SizedBox(height: 10),
          _rigaDettaglio(Icons.place, '${evento.luogo}$stringaDistanza'),
          const SizedBox(height: 10),
          _rigaDettaglio(Icons.leaderboard, 'Livello: ${evento.livello}'),
          const SizedBox(height: 10),
          _rigaDettaglio(
            Icons.group_add,
            'Mancano: ${evento.partecipantiMancanti} giocatori',
            coloreIcona: Colors.amber,
          ),
          const SizedBox(height: 15),
          const Text(
            'Descrizione:',
            style: TextStyle(color: Colors.white54, fontSize: 14),
          ),
          const SizedBox(height: 5),
          Text(
            evento.descrizione.isEmpty
                ? 'Nessuna descrizione.'
                : evento.descrizione,
            style: const TextStyle(color: Colors.white, fontSize: 16),
          ),
          const SizedBox(height: 30),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: isCreatore
                ? _buildPulsanteElimina(context)
                : _buildPulsanteContatto(context),
          ),
        ],
      ),
    );
  }

  Widget _buildPulsanteElimina(BuildContext context) {
    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
      onPressed: () async {
        final conferma =
            await showDialog<bool>(
              context: context,
              builder: (dialogContext) {
                return AlertDialog(
                  backgroundColor: Colors.black87,
                  title: const Text(
                    'Elimina Annuncio',
                    style: TextStyle(color: Colors.white),
                  ),
                  content: const Text(
                    'Sei sicuro di voler eliminare questo evento?',
                    style: TextStyle(color: Colors.white70),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () {
                        Navigator.pop(dialogContext, false);
                      },
                      child: const Text(
                        'Annulla',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent,
                      ),
                      onPressed: () {
                        Navigator.pop(dialogContext, true);
                      },
                      child: const Text(
                        'Elimina',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                );
              },
            ) ??
            false;

        if (!conferma) {
          return;
        }

        await _eventService.eliminaEvento(evento.id);

        if (!context.mounted) {
          return;
        }

        Navigator.pop(context);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Evento eliminato'),
            backgroundColor: Colors.redAccent,
          ),
        );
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
    );
  }

  Widget _buildPulsanteContatto(BuildContext context) {
    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
      onPressed: () {
        showDialog(
          context: context,
          builder: (dialogContext) {
            return AlertDialog(
              backgroundColor: Colors.black87,
              title: const Text(
                "Contatta l'organizzatore",
                style: TextStyle(color: Colors.white),
              ),
              content: Text(
                'Scrivi a:\n\n${evento.contatto}',
                style: const TextStyle(
                  color: AppTheme.primaryColor,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                  child: const Text(
                    'Chiudi',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            );
          },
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
    );
  }

  Widget _rigaDettaglio(IconData icona, String testo, {Color? coloreIcona}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icona, color: coloreIcona ?? AppTheme.primaryColor, size: 20),
        const SizedBox(width: 10),
        Expanded(
          // Expanded permette al testo lungo di andare a capo.
          child: Text(
            testo,
            style: const TextStyle(color: Colors.white, fontSize: 16),
          ),
        ),
      ],
    );
  }
}
