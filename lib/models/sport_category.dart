import 'package:flutter/material.dart';

enum CategoriaSport {
  tutti('all', Icons.apps, Color(0xFF9E9E9E)),
  calcio('football', Icons.sports_soccer, Color(0xFF43A047)),
  tennis('tennis', Icons.sports_tennis, Color(0xFFFDD835)),
  padel('padel', Icons.sports_tennis, Color(0xFFFFC107)),
  basket('basketball', Icons.sports_basketball, Color(0xFFFB8C00)),
  pallavolo('volleyball', Icons.sports_volleyball, Color(0xFF1E88E5)),
  videogiochi('video_games', Icons.videogame_asset, Color(0xFF7E57C2)),
  altro('other', Icons.location_on, Color(0xFFFF5252));

  const CategoriaSport(this.codice, this.icona, this.colore);

  // Il codice rimane uguale in tutte le lingue ed e' quello salvato su Firebase.
  final String codice;
  final IconData icona;
  final Color colore;

  // "Tutti" serve per i filtri, non come categoria di un nuovo evento.
  static List<CategoriaSport> get selezionabili => values
      .where((categoria) => categoria != CategoriaSport.tutti)
      .toList(growable: false);

  static CategoriaSport daCodice(String? valore) {
    if (valore == null) {
      return CategoriaSport.altro;
    }

    final codiceNormalizzato = valore.trim().toLowerCase();

    for (final categoria in values) {
      if (categoria.codice == codiceNormalizzato) {
        return categoria;
      }
    }

    // Compatibilita' con gli eventi creati prima del multilingua.
    return switch (codiceNormalizzato) {
      'tutti' => CategoriaSport.tutti,
      'calcio' => CategoriaSport.calcio,
      'basket' => CategoriaSport.basket,
      'pallavolo' => CategoriaSport.pallavolo,
      'videogiochi' => CategoriaSport.videogiochi,
      'altro' => CategoriaSport.altro,
      _ => CategoriaSport.altro,
    };
  }
}
