import 'package:flutter/material.dart';

import '../l10n/localization_extensions.dart';
import '../models/sport_event.dart';

class ListaEventiTab extends StatelessWidget {
  final List<Evento> eventi;
  final Function(Evento) onTapEvento;

  const ListaEventiTab({
    super.key,
    required this.eventi,
    required this.onTapEvento,
  });

  @override
  Widget build(BuildContext context) {
    // Se non ci sono eventi nel database, mostriamo un messaggio
    if (eventi.isEmpty) {
      return Center(
        child: Text(
          context.l10n.nearbyEventsEmpty,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white70, fontSize: 16),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: eventi.length,
      itemBuilder: (context, index) {
        final e = eventi[index];
        final categoria = e.categoria;
        return Card(
          color: Colors.white.withValues(alpha: 0.05),
          margin: const EdgeInsets.only(bottom: 15),
          child: ListTile(
            leading: Icon(categoria.icona, color: categoria.colore),
            title: Text(
              e.titolo,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: Text(
              '${e.luogo} • ${e.orarioLocalizzato(context)}',
              style: const TextStyle(color: Colors.white54),
            ),
            trailing: const Icon(
              Icons.arrow_forward_ios,
              color: Colors.white24,
              size: 16,
            ),
            // Il dettaglio viene aperto dalla Home, che gestisce il bottom sheet.
            onTap: () => onTapEvento(e),
          ),
        );
      },
    );
  }
}
