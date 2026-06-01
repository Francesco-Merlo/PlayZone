import 'package:flutter/material.dart';
import '../models/sport_event.dart';
import '../services/event_service.dart';
import '../theme/app_theme.dart';

class ListaEventiTab extends StatelessWidget {
  final List<EventoFirebase> eventi;
  final Function(EventoFirebase) onTapEvento;

  const ListaEventiTab({
    super.key,
    required this.eventi,
    required this.onTapEvento,
  });

  IconData _getIconaCategoria(String categoria) {
    switch (categoria) {
      case 'Videogiochi':
        return Icons.sports_esports;
      case 'Calcio':
        return Icons.sports_soccer;
      case 'Tennis':
        return Icons.sports_tennis;
      case 'Giochi da Tavolo':
        return Icons.casino;
      default:
        return Icons.location_on;
    }
  }

  Color _getColoreCategoria(String categoria) {
    switch (categoria) {
      case 'Videogiochi':
        return Colors.deepPurpleAccent;
      case 'Calcio':
        return Colors.greenAccent;
      case 'Tennis':
        return Colors.yellowAccent;
      case 'Giochi da Tavolo':
        return Colors.orangeAccent;
      default:
        return Colors.redAccent;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Se non ci sono eventi nel database, mostriamo un messaggio
    if (eventi.isEmpty) {
      return const Center(
        child: Text(
          "Nessun evento nelle vicinanze.\nSii il primo a crearne uno!",
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white70, fontSize: 16),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: eventi.length,
      itemBuilder: (context, index) {
        final e = eventi[index];
        return Card(
          color: Colors.white.withOpacity(0.05),
          margin: const EdgeInsets.only(bottom: 15),
          child: ListTile(
            leading: Icon(
              _getIconaCategoria(e.categoria),
              color: _getColoreCategoria(e.categoria),
            ),
            title: Text(
              e.titolo,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: Text(
              "${e.luogo} • ${e.orario}",
              style: const TextStyle(color: Colors.white54),
            ),
            trailing: const Icon(
              Icons.arrow_forward_ios,
              color: Colors.white24,
              size: 16,
            ),
            onTap: () =>
                onTapEvento(e), // Quando clicchi, apre il popup dei dettagli
          ),
        );
      },
    );
  }
}
