import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_marker_cluster/flutter_map_marker_cluster.dart'; // 📦 IMPORTANTE: Il nuovo pacchetto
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

  Icon _getIconaPerSport(String categoria) {
    switch (categoria) {
      case 'Calcio': return const Icon(Icons.sports_soccer, color: Colors.white, size: 24);
      case 'Tennis': return const Icon(Icons.sports_tennis, color : Colors.white, size: 24)
      case 'Padel': return const Icon(Icons.sports_tennis, color: Colors.white, size: 24);
      case 'Basket': return const Icon(Icons.sports_basketball, color: Colors.white, size: 24);
      case 'Pallavolo': return const Icon(Icons.sports_volleyball, color: Colors.white, size: 24);
      case 'Videogiochi': return const Icon(Icons.videogame_asset, color: Colors.white, size: 24);
      default: return const Icon(Icons.location_on, color: Colors.white, size: 24);
    }
  }

  Color _getColorePerSport(String categoria) {
    switch (categoria) {
      case 'Calcio': return Colors.green.shade600;
      case 'Basket': return Colors.orange.shade600;
      case 'Tennis': return Colors.yellow.shade700;
      case 'Padel': return Colors.yellowAccent.shade700;
      case 'Pallavolo': return Colors.blue.shade600;
      case 'Videogiochi': return Colors.deepPurple.shade500;
      default: return AppTheme.primaryColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Centro della mappa
    final center = posizioneAttuale != null
        ? LatLng(posizioneAttuale!.latitude, posizioneAttuale!.longitude)
        : const LatLng(41.9028, 12.4964);

    // 1. Prepariamo in anticipo la lista dei marker SOLO per gli eventi
    final List<Marker> eventMarkers = eventi.map((evento) {
      return Marker(
        point: evento.coordinate,
        width: 45,
        height: 45,
        child: GestureDetector(
          onTap: () {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(evento.titolo, style: const TextStyle(fontWeight: FontWeight.bold)),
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
              boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 4, offset: Offset(0, 3))],
            ),
            child: _getIconaPerSport(evento.categoria),
          ),
        ),
      );
    }).toList();

    return FlutterMap(
      options: MapOptions(
        initialCenter: center,
        initialZoom: 14.0,
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.example.playzone',
        ),

        // 2. LIVELLO MARKER NORMALE (Per la tua posizione: NON SI RAGGRUPPA MAI)
        if (posizioneAttuale != null)
          MarkerLayer(
            markers: [
              Marker(
                point: center,
                width: 60,
                height: 60,
                child: const Icon(Icons.my_location, color: Colors.blueAccent, size: 35),
              ),
            ],
          ),

        // 3. LIVELLO CLUSTER (Per gli eventi: SI RAGGRUPPANO!)
        MarkerClusterLayerWidget(
          options: MarkerClusterLayerOptions(
            maxClusterRadius: 45, // Distanza in cui i marker si attraggono
            size: const Size(45, 45), // Grandezza del cerchietto del cluster
            alignment: Alignment.center,
            maxZoom: 16, // Zoom massimo a cui si esplodono i cluster
            markers: eventMarkers,
            builder: (context, markers) {
              // Grafica del pallino che raggruppa
              return Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.primaryColor,
                  border: Border.all(color: Colors.white, width: 2.5),
                  boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 5, offset: Offset(0, 3))],
                ),
                child: Center(
                  child: Text(
                    markers.length.toString(), // Numero di eventi nel gruppo
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}