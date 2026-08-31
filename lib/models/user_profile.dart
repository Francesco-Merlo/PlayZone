// I dati del profilo restano separati dalla sessione di autenticazione.
class Utente {
  final String uid;
  final String email;
  final String username;
  final String fotoProfilo;
  final String bio;
  final int eventiCreati;
  final int eventiPartecipati;

  const Utente({
    required this.uid,
    required this.email,
    required this.username,
    required this.fotoProfilo,
    required this.bio,
    required this.eventiCreati,
    required this.eventiPartecipati,
  });

  factory Utente.fromMap(Map<String, dynamic> map, String documentId) {
    if (documentId.trim().isEmpty) {
      throw const FormatException(
        'Il profilo non ha un identificativo valido.',
      );
    }

    final username = _leggiTesto(map['username']);
    final suffisso = documentId.length > 5
        ? documentId.substring(0, 5)
        : documentId;

    // Un vecchio profilo resta leggibile anche senza bio, foto o contatori.
    return Utente(
      uid: documentId,
      email: _leggiTesto(map['email']),
      username: username.trim().isEmpty ? 'Giocatore_$suffisso' : username,
      fotoProfilo: _leggiTesto(map['fotoProfilo']),
      bio: _leggiTesto(map['bio']),
      eventiCreati: _leggiContatore(map['eventiCreati']),
      eventiPartecipati: _leggiContatore(map['eventiPartecipati']),
    );
  }

  static String _leggiTesto(Object? valore) {
    return valore is String ? valore : '';
  }

  static int _leggiContatore(Object? valore) {
    final numero = switch (valore) {
      num numero => numero,
      String testo => num.tryParse(testo),
      _ => null,
    };

    // I contatori mancanti o non validi partono da zero, senza arrotondamenti.
    if (numero == null || !numero.isFinite || numero < 0 || numero % 1 != 0) {
      return 0;
    }
    return numero.toInt();
  }

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'username': username,
      'fotoProfilo': fotoProfilo,
      'bio': bio,
      'eventiCreati': eventiCreati,
      'eventiPartecipati': eventiPartecipati,
    };
  }
}
