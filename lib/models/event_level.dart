enum LivelloEvento {
  principiante('beginner'),
  amatoriale('amateur'),
  competitivo('competitive');

  const LivelloEvento(this.codice);

  // Anche il livello viene salvato con un valore indipendente dalla lingua.
  final String codice;

  static LivelloEvento daCodice(String? valore) {
    final codiceNormalizzato = valore?.trim().toLowerCase();

    for (final livello in values) {
      if (livello.codice == codiceNormalizzato) {
        return livello;
      }
    }

    // I vecchi documenti Firestore contengono ancora le etichette italiane.
    return switch (codiceNormalizzato) {
      'principiante' => LivelloEvento.principiante,
      'competitivo' => LivelloEvento.competitivo,
      _ => LivelloEvento.amatoriale,
    };
  }
}
