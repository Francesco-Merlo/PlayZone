import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_marker_cluster/flutter_map_marker_cluster.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../models/sport_event.dart';
import '../theme/app_theme.dart';

class MappaTab extends StatelessWidget {
  final Position? posizioneAttuale;
  final List<Evento> eventi;

  const MappaTab({
    super.key,
    required this.posizioneAttuale,
    required this.eventi,
  });

  Marker _buildEventMarker(BuildContext context, Evento evento) {
    final categoria = evento.categoria;

    return Marker(
      point: evento.coordinate,
      width: 48,
      height: 48,
      child: Tooltip(
        message: evento.titolo,
        child: Container(
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: categoria.colore.withValues(alpha: 0.35),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Material(
            color: categoria.colore,
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              // Mostro un riepilogo dell'evento senza lasciare la mappa.
              onTap: () {
                ScaffoldMessenger.of(context).hideCurrentSnackBar();

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Row(
                      children: [
                        Icon(categoria.icona, color: categoria.colore),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                evento.titolo,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                evento.luogo,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppTheme.mutedTextColor,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
              customBorder: const CircleBorder(),
              child: Icon(categoria.icona, color: Colors.white, size: 24),
            ),
          ),
        ),
      ),
    );
  }

  Marker _buildUserMarker(LatLng posizione) {
    return Marker(
      point: posizione,
      width: 54,
      height: 54,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: AppTheme.accentColor.withValues(alpha: 0.2),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2),
          boxShadow: [
            BoxShadow(
              color: AppTheme.accentColor.withValues(alpha: 0.35),
              blurRadius: 12,
            ),
          ],
        ),
        child: const DecoratedBox(
          decoration: BoxDecoration(
            color: AppTheme.accentColor,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.my_location_rounded,
            color: AppTheme.secondaryColor,
            size: 22,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Se la posizione non è disponibile uso Roma come punto iniziale.
    final center = posizioneAttuale != null
        ? LatLng(posizioneAttuale!.latitude, posizioneAttuale!.longitude)
        : const LatLng(41.9028, 12.4964);

    // Creo i marker una sola volta durante questo build.
    final eventMarkers = eventi
        .map((evento) {
          return _buildEventMarker(context, evento);
        })
        .toList(growable: false);

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: FlutterMap(
          options: MapOptions(initialCenter: center, initialZoom: 14),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.playzone',
            ),

            // Il marker dell'utente rimane separato dai gruppi degli eventi.
            if (posizioneAttuale != null)
              MarkerLayer(markers: [_buildUserMarker(center)]),

            // Raggruppo gli eventi vicini per non sovrapporre i segnaposto.
            MarkerClusterLayerWidget(
              options: MarkerClusterLayerOptions(
                maxClusterRadius: 45,
                size: const Size(48, 48),
                alignment: Alignment.center,
                maxZoom: 16,
                markers: eventMarkers,
                builder: (context, markers) {
                  return Container(
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2.5),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primaryColor.withValues(alpha: 0.35),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        markers.length.toString(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // Il conteggio segue gli eventi rimasti dopo i filtri.
            Positioned(
              top: 12,
              right: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceColor.withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.1),
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 8,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.sports_soccer_rounded,
                      color: AppTheme.primaryColor,
                      size: 18,
                    ),
                    const SizedBox(width: 7),
                    Text(
                      eventi.length.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
