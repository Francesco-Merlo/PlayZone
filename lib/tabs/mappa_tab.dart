import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../theme/app_theme.dart';
import '../services/event_service.dart';

class MappaTab extends StatefulWidget {
  final Position? posizioneAttuale;
  final List<EventoFirebase> eventi; // Modificato qui

  const MappaTab({
    super.key,
    required this.posizioneAttuale,
    required this.eventi,
  });

  @override
  State<MappaTab> createState() => _MappaTabState();
}

class _MappaTabState extends State<MappaTab> {
  // EventoFirebase invece di Evento
  EventoFirebase? _eventoHovered;

  Color _getColoreCategoria(String categoria) {
    switch (categoria) {
      case 'Videogiochi':
        return Colors.purpleAccent;
      case 'Calcio':
        return Colors.greenAccent;
      case 'Tennis':
        return Colors.yellowAccent;
      case 'Giochi da Tavolo':
        return Colors.orangeAccent;
      default:
        return Colors.cyanAccent;
    }
  }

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
        return Icons.adjust;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.posizioneAttuale == null) {
      return const Center(
        child: CircularProgressIndicator(color: AppTheme.primaryColor),
      );
    }

    LatLng centroMappa = LatLng(
      widget.posizioneAttuale!.latitude,
      widget.posizioneAttuale!.longitude,
    );

    List<CircleMarker> cerchiNotifica = widget.eventi
        .where((e) => e.partecipanti == 1)
        .map((e) {
          return CircleMarker(
            point: e.coordinate,
            color: _getColoreCategoria(e.categoria).withOpacity(0.15),
            borderColor: _getColoreCategoria(e.categoria),
            borderStrokeWidth: 2,
            useRadiusInMeter: true,
            radius: 30000,
          );
        })
        .toList();

    List<Marker> markersDinamici = widget.eventi.map((evento) {
      bool isHovered = _eventoHovered == evento;
      Color coloreNeon = _getColoreCategoria(evento.categoria);

      return Marker(
        point: evento.coordinate,
        width: 180,
        height: 120,
        alignment: Alignment.topCenter,
        child: MouseRegion(
          onEnter: (_) => setState(() => _eventoHovered = evento),
          onExit: (_) => setState(() => _eventoHovered = null),
          child: GestureDetector(
            onTap: () =>
                setState(() => _eventoHovered = isHovered ? null : evento),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (isHovered) _costruisciNuvoletta(evento, coloreNeon),
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: coloreNeon.withOpacity(0.8),
                        blurRadius: 15,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Icon(
                    _getIconaCategoria(evento.categoria),
                    color: Colors.white,
                    size: 35,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }).toList();

    markersDinamici.add(
      Marker(
        point: centroMappa,
        width: 40,
        height: 40,
        child: const Icon(
          Icons.my_location,
          color: Colors.blueAccent,
          size: 30,
        ),
      ),
    );

    return FlutterMap(
      options: MapOptions(initialCenter: centroMappa, initialZoom: 11.0),
      children: [
        TileLayer(
          urlTemplate:
              'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png',
          userAgentPackageName: 'com.playzone.app',
        ),
        CircleLayer(circles: cerchiNotifica),
        MarkerLayer(markers: markersDinamici),
      ],
    );
  }

  // Modificato qui: EventoFirebase invece di Evento
  Widget _costruisciNuvoletta(EventoFirebase evento, Color coloreBordo) {
    return Container(
      margin: const EdgeInsets.only(bottom: 5),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppTheme.secondaryColor.withOpacity(0.9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: coloreBordo, width: 1.5),
        boxShadow: [
          BoxShadow(color: coloreBordo.withOpacity(0.3), blurRadius: 10),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            evento.titolo,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            "${evento.orario}\n${evento.partecipanti} Partecipanti",
            style: const TextStyle(color: Colors.white70, fontSize: 10),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
