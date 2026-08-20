import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../models/sport_category.dart';

// Contiene tutti i dati globali utilizzati nelle schermate dell'app.
// I campi sono final perché con Riverpod lo stato non viene modificato
// direttamente: ogni cambiamento produce una nuova copia di AppState.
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

// Il Notifier contiene le operazioni che possono modificare AppState.
// Quando assegniamo un nuovo valore a "state", Riverpod aggiorna
// automaticamente i widget che stanno ascoltando appProvider.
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

// Questo è il punto di accesso allo stato dalle schermate:
// ref.watch(appProvider) ascolta i cambiamenti;
// ref.read(appProvider.notifier) richiama i metodi di AppNotifier.
final appProvider = NotifierProvider<AppNotifier, AppState>(AppNotifier.new);
