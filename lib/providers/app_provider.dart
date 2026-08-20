import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../models/sport_category.dart';

class AppProvider extends ChangeNotifier {
  //Variabili di Stato
  int indiceSelezionato = 0;
  Position? posizioneAttuale;
  bool caricamentoPosizione = true;
  CategoriaSport filtroCategoria = CategoriaSport.tutti;

  // Quando il provider nasce, cerca subito il GPS
  AppProvider() {
    determinaPosizione();
  }

  //Funzioni per modificare lo stato: chiamano notifyListeners per aggiornare l'UI
  void cambiaIndice(int nuovoIndice) {
    indiceSelezionato = nuovoIndice;
    notifyListeners(); // <-- La vera magia: dice all'app "Ehi, ridisegnati!"
  }

  void cambiaFiltro(CategoriaSport nuovaCategoria) {
    filtroCategoria = nuovaCategoria;
    notifyListeners();
  }

  // Logica complessa spostata via dalla Home
  Future<void> determinaPosizione() async {
    try {
      bool servizioAbilitato = await Geolocator.isLocationServiceEnabled();
      if (!servizioAbilitato) throw Exception("GPS disattivato");

      LocationPermission permesso = await Geolocator.checkPermission();
      if (permesso == LocationPermission.denied) {
        permesso = await Geolocator.requestPermission();
        if (permesso == LocationPermission.denied)
          throw Exception("Permessi negati");
      }
      if (permesso == LocationPermission.deniedForever)
        throw Exception("Permessi negati");

      posizioneAttuale = await Geolocator.getCurrentPosition();
    } catch (e) {
      posizioneAttuale = Position(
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
    } finally {
      caricamentoPosizione = false;
      notifyListeners();
    }
  }
}
