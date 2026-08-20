import 'package:flutter/material.dart';

enum CategoriaSport {
  tutti('Tutti', Icons.apps, Color(0xFF9E9E9E)),
  calcio('Calcio', Icons.sports_soccer, Color(0xFF43A047)),
  tennis('Tennis', Icons.sports_tennis, Color(0xFFFDD835)),
  padel('Padel', Icons.sports_tennis, Color(0xFFFFC107)),
  basket('Basket', Icons.sports_basketball, Color(0xFFFB8C00)),
  pallavolo('Pallavolo', Icons.sports_volleyball, Color(0xFF1E88E5)),
  videogiochi('Videogiochi', Icons.videogame_asset, Color(0xFF7E57C2)),
  altro('Altro', Icons.location_on, Color(0xFFFF5252));

  const CategoriaSport(this.nome, this.icona, this.colore);

  final String nome;
  final IconData icona;
  final Color colore;

  static List<CategoriaSport> get selezionabili => values
      .where((categoria) => categoria != CategoriaSport.tutti)
      .toList(growable: false);

  static CategoriaSport daNome(String? nome) {
    if (nome == null) {
      return CategoriaSport.altro;
    }

    final nomeNormalizzato = nome.trim().toLowerCase();

    for (final categoria in selezionabili) {
      if (categoria.nome.toLowerCase() == nomeNormalizzato) {
        return categoria;
      }
    }

    return CategoriaSport.altro;
  }
}
