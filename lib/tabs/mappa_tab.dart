import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import '../services/event_service.dart';
import '../theme/app_theme.dart';

class MappaTab extends StatelessWidget {
  final Position? posizioneAttuale;
  final List<EventoFirebase> eventi;

  const MappaTab({
    super.key,
    required this.posizioneAttuale,
    required this.eventi,
  });

  // 1. Funzione magica per scegliere l'icona
  Icon _getIconaPerSport(String categoria) {
    switch (categoria) {
      case 'Calcio':
        return const Icon(Icons.sports_soccer, color: Colors.white, size: 24);
      case 'Tennis':
      case 'Padel':
        return const Icon(Icons.sports_tennis, color: Colors.white, size: 24);
      case 'Basket':
        return const Icon(
          Icons.sports_basketball,
          color: Colors.white,
          size: 24,
        );
      case 'Pallavolo':
        return const Icon(
          Icons.sports_volleyball,
          color: Colors.white,
          size: 24,
        );
      case 'Videogiochi':
        return const Icon(Icons.videogame_asset, color: Colors.white, size: 24);
      default:
        return const Icon(Icons.location_on, color: Colors.white, size: 24);
    }
  }

  // 2. Funzione per scegliere il colore di sfondo del marker
  Color _getColorePerSport(String categoria) {
    switch (categoria) {
      case 'Calcio':
        return Colors.green.shade600;
      case 'Basket':
        return Colors.orange.shade600;
      case 'Tennis':
      case 'Padel':
        return Colors.yellow.shade700;
      case 'Pallavolo':
        return Colors.blue.shade600;
      case 'Videogiochi':
        return Colors.deepPurple.shade500;
      default:
        return AppTheme.primaryColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Se non abbiamo il GPS, cadiamo a Roma di default
    final center = posizioneAttuale != null
        ? LatLng(posizioneAttuale!.latitude, posizioneAttuale!.longitude)
        : const LatLng(41.9028, 12.4964);

    return FlutterMap(
      options: MapOptions(
        initialCenter: center,
        initialZoom: 14.0, // Uno zoom bello vicino
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.example.playzone',
        ),
        MarkerLayer(
          markers: [
            // IL TUO MARKER (Pallino blu pulsante)
            if (posizioneAttuale != null)
              Marker(
                point: center,
                width: 60,
                height: 60,
                child: const Icon(
                  Icons.my_location,
                  color: Colors.blueAccent,
                  size: 35,
                ),
              ),

            // I MARKER DEGLI EVENTI (Colorati e con icona)
            ...eventi.map((evento) {
              return Marker(
                point: evento.coordinate,
                width: 45,
                height: 45,
                child: GestureDetector(
                  onTap: () {
                    // Cliccando sul marker esce un piccolo toast col nome dell'evento!
                    ScaffoldMessenger.of(context).hideCurrentSnackBar();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          evento.titolo,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        backgroundColor: _getColorePerSport(evento.categoria),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: _getColorePerSport(evento.categoria),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black45,
                          blurRadius: 4,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: _getIconaPerSport(evento.categoria),
                  ),
                ),
              );
            }).toList(),
          ],
        ),
      ],
    );
  }
}
