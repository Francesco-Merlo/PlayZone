import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../models/sport_category.dart';

// Scheda aperta, filtro e posizione restano disponibili quando cambio schermata.
// Ogni modifica crea un nuovo stato, senza cambiare quello precedente.
class AppState {
  final int indiceSelezionato;
  final Position? posizioneAttuale;
  final bool caricamentoPosizione;
  final CategoriaSport filtroCategoria;

  const AppState({
    this.indiceSelezionato = 0,
    this.posizioneAttuale,
    this.caricamentoPosizione = true,
    this.filtroCategoria = CategoriaSport.tutti,
  });

  // Crea un nuovo stato modificando solo i valori passati.
  // Gli altri mantengono il valore che avevano in precedenza.
  AppState copyWith({
    int? indiceSelezionato,
    Position? posizioneAttuale,
    bool? caricamentoPosizione,
    CategoriaSport? filtroCategoria,
  }) {
    return AppState(
      indiceSelezionato: indiceSelezionato ?? this.indiceSelezionato,
      posizioneAttuale: posizioneAttuale ?? this.posizioneAttuale,
      caricamentoPosizione: caricamentoPosizione ?? this.caricamentoPosizione,
      filtroCategoria: filtroCategoria ?? this.filtroCategoria,
    );
  }
}

// Qui aggiorno lo stato; Riverpod avvisa le schermate che lo stanno usando.
class AppNotifier extends Notifier<AppState> {
  @override
  AppState build() {
    // Avviamo la ricerca della posizione dopo la creazione dello stato iniziale.
    Future.microtask(determinaPosizione);

    return const AppState();
  }

  void cambiaIndice(int nuovoIndice) {
    state = state.copyWith(indiceSelezionato: nuovoIndice);
  }

  void cambiaFiltro(CategoriaSport nuovaCategoria) {
    state = state.copyWith(filtroCategoria: nuovaCategoria);
  }

  Future<void> determinaPosizione() async {
    Position posizione;

    try {
      final servizioAbilitato = await Geolocator.isLocationServiceEnabled();

      if (!servizioAbilitato) {
        throw Exception('GPS disattivato');
      }

      var permesso = await Geolocator.checkPermission();

      if (permesso == LocationPermission.denied) {
        permesso = await Geolocator.requestPermission();
      }

      if (permesso == LocationPermission.denied ||
          permesso == LocationPermission.deniedForever) {
        throw Exception('Permessi di posizione negati');
      }

      posizione = await Geolocator.getCurrentPosition();
    } catch (_) {
      // Se il GPS non è disponibile usiamo Roma come posizione predefinita,
      // così l'app può continuare a funzionare e mostrare la mappa.
      posizione = Position(
        longitude: 12.4964,
        latitude: 41.9028,
        timestamp: DateTime.now(),
        accuracy: 0,
        altitude: 0,
        heading: 0,
        speed: 0,
        speedAccuracy: 0,
        altitudeAccuracy: 0,
        headingAccuracy: 0,
      );
    }

    state = state.copyWith(
      posizioneAttuale: posizione,
      caricamentoPosizione: false,
    );
  }
}

// Punto di accesso usato dalle schermate per leggere e aggiornare lo stato.
final appProvider = NotifierProvider<AppNotifier, AppState>(AppNotifier.new);
