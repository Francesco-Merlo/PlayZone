import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:share_plus/share_plus.dart';

import '../l10n/localization_extensions.dart';
import '../models/sport_event.dart';
import '../providers/app_provider.dart';
import '../providers/data_providers.dart';
import '../theme/app_theme.dart';

class DettaglioEventoBottomSheet extends ConsumerWidget {
  final Evento evento;
  final User? user;

  const DettaglioEventoBottomSheet({
    super.key,
    required this.evento,
    required this.user,
  });

  String _calcolaDistanza(BuildContext context, WidgetRef ref) {
    // Uso la posizione gia' gestita dal provider per calcolare la distanza.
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
      return context.l10n.distanceMeters(distanzaMetri.toInt());
    }

    final distanzaKm = (distanzaMetri / 1000).toStringAsFixed(1);
    return context.l10n.distanceKilometers(distanzaKm);
  }

  Future<void> _condividiEvento(BuildContext context) async {
    final l10n = context.l10n;
    final testoCondivisione = l10n.shareEventMessage(
      evento.titolo,
      evento.luogo,
      evento.orarioLocalizzato(context),
      l10n.missingPlayers(evento.partecipantiMancanti),
    );

    await SharePlus.instance.share(ShareParams(text: testoCondivisione));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final isCreatore = user != null && evento.creatoreId == user!.uid;
    final stringaDistanza = _calcolaDistanza(context, ref);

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
                tooltip: l10n.shareEventTooltip,
                icon: const Icon(
                  Icons.share,
                  color: Colors.blueAccent,
                  size: 28,
                ),
                onPressed: () => _condividiEvento(context),
              ),
            ],
          ),
          const Divider(color: Colors.white24, height: 30),
          _rigaDettaglio(Icons.access_time, evento.orarioLocalizzato(context)),
          const SizedBox(height: 10),
          _rigaDettaglio(Icons.place, '${evento.luogo}$stringaDistanza'),
          const SizedBox(height: 10),
          _rigaDettaglio(
            Icons.leaderboard,
            l10n.eventLevelValue(evento.livello.etichetta(l10n)),
          ),
          const SizedBox(height: 10),
          _rigaDettaglio(
            Icons.group_add,
            l10n.missingPlayers(evento.partecipantiMancanti),
            coloreIcona: Colors.amber,
          ),
          const SizedBox(height: 15),
          Text(
            l10n.descriptionLabel,
            style: const TextStyle(color: Colors.white54, fontSize: 14),
          ),
          const SizedBox(height: 5),
          Text(
            evento.descrizione.isEmpty
                ? l10n.noDescription
                : evento.descrizione,
            style: const TextStyle(color: Colors.white, fontSize: 16),
          ),
          const SizedBox(height: 30),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: isCreatore
                ? _buildPulsanteElimina(context, ref)
                : _buildPulsanteContatto(context),
          ),
        ],
      ),
    );
  }

  // L'autore deve confermare prima di eliminare l'annuncio.
  Widget _buildPulsanteElimina(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;

    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
      onPressed: () async {
        final conferma =
            await showDialog<bool>(
              context: context,
              builder: (dialogContext) {
                return AlertDialog(
                  backgroundColor: Colors.black87,
                  title: Text(
                    l10n.deleteAnnouncement,
                    style: const TextStyle(color: Colors.white),
                  ),
                  content: Text(
                    l10n.deleteEventConfirmation,
                    style: const TextStyle(color: Colors.white70),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () {
                        Navigator.pop(dialogContext, false);
                      },
                      child: Text(
                        l10n.cancelAction,
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent,
                      ),
                      onPressed: () {
                        Navigator.pop(dialogContext, true);
                      },
                      child: Text(
                        l10n.deleteAction,
                        style: const TextStyle(color: Colors.white),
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

        await ref.read(eventServiceProvider).eliminaEvento(evento.id);

        if (!context.mounted) {
          return;
        }

        final messenger = ScaffoldMessenger.of(context);
        Navigator.pop(context);
        messenger.showSnackBar(
          SnackBar(
            content: Text(l10n.eventDeleted),
            backgroundColor: Colors.redAccent,
          ),
        );
      },
      icon: const Icon(Icons.delete, color: Colors.white),
      label: Text(
        l10n.deleteEventButton,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 16,
        ),
      ),
    );
  }

  Widget _buildPulsanteContatto(BuildContext context) {
    final l10n = context.l10n;

    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
      onPressed: () {
        if (!evento.isAttivoA(DateTime.now())) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l10n.eventExpired),
              backgroundColor: Colors.orange,
            ),
          );
          return;
        }

        showDialog(
          context: context,
          builder: (dialogContext) {
            return AlertDialog(
              backgroundColor: Colors.black87,
              title: Text(
                l10n.contactOrganizer,
                style: const TextStyle(color: Colors.white),
              ),
              content: Text(
                l10n.writeToContact(evento.contatto),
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
                  child: Text(
                    l10n.closeAction,
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              ],
            );
          },
        );
      },
      icon: const Icon(Icons.message, color: Colors.white),
      label: Text(
        l10n.showContactButton,
        style: const TextStyle(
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
