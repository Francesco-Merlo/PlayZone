import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:playzone/models/event_level.dart';
import 'package:playzone/models/sport_category.dart';
import 'package:playzone/models/sport_event.dart';
import 'package:playzone/models/user_profile.dart';

Map<String, dynamic> datiEvento() => {
  'creatoreId': 'utente-1',
  'coordinate': const GeoPoint(38.67, 16.01),
};

void main() {
  group('Lettura dei numeri', () {
    test('accetta interi, double interi e stringhe numeriche', () {
      for (final valore in [3, 3.0, '3', '3.0']) {
        final evento = Evento.fromMap({
          ...datiEvento(),
          'partecipantiMancanti': valore,
        }, 'evento-1');
        final utente = Utente.fromMap({
          'eventiCreati': valore,
          'eventiPartecipati': valore,
        }, 'utente-1');

        expect(evento.partecipantiMancanti, 3);
        expect(utente.eventiCreati, 3);
        expect(utente.eventiPartecipati, 3);
      }
    });

    test('mantiene lo zero senza sostituirlo con il valore predefinito', () {
      final evento = Evento.fromMap({
        ...datiEvento(),
        'partecipantiMancanti': 0,
      }, 'evento-1');
      final utente = Utente.fromMap({
        'eventiCreati': 0,
        'eventiPartecipati': 0,
      }, 'utente-1');

      expect(evento.partecipantiMancanti, 0);
      expect(utente.eventiCreati, 0);
      expect(utente.eventiPartecipati, 0);
    });

    test(
      'non arrotonda frazioni e non accetta numeri negativi o non finiti',
      () {
        for (final valore in [
          null,
          -1,
          2.5,
          '2.5',
          'testo',
          true,
          <String, dynamic>{},
          double.nan,
          double.infinity,
        ]) {
          final evento = Evento.fromMap({
            ...datiEvento(),
            'partecipantiMancanti': valore,
          }, 'evento-1');
          final utente = Utente.fromMap({
            'eventiCreati': valore,
            'eventiPartecipati': valore,
          }, 'utente-1');

          expect(evento.partecipantiMancanti, 1);
          expect(utente.eventiCreati, 0);
          expect(utente.eventiPartecipati, 0);
        }
      },
    );
  });

  group('Evento', () {
    test('considera attivi solo gli eventi con una data futura', () {
      final riferimento = DateTime.utc(2026, 9, 1, 12);
      final futuro = Evento.fromMap({
        ...datiEvento(),
        'dataOra': riferimento.add(const Duration(minutes: 1)),
      }, 'futuro');
      final passato = Evento.fromMap({
        ...datiEvento(),
        'dataOra': riferimento.subtract(const Duration(minutes: 1)),
      }, 'passato');
      final senzaData = Evento.fromMap(datiEvento(), 'senza-data');

      expect(futuro.isAttivoA(riferimento), isTrue);
      expect(passato.isAttivoA(riferimento), isFalse);
      expect(senzaData.isAttivoA(riferimento), isFalse);
    });

    test('legge un documento senza campi facoltativi', () {
      final evento = Evento.fromMap(datiEvento(), 'evento-1');

      expect(evento.id, 'evento-1');
      expect(evento.creatoreId, 'utente-1');
      expect(evento.titolo, isEmpty);
      expect(evento.dataOra, isNull);
      expect(evento.categoria, CategoriaSport.altro);
      expect(evento.livello, LivelloEvento.amatoriale);
      expect(evento.partecipantiMancanti, 1);
      expect(evento.postiTotali, 1);
      expect(evento.partecipantiIds, isEmpty);
      expect(evento.coordinate.latitude, 38.67);
    });

    test('ricostruisce i posti totali per gli eventi del vecchio formato', () {
      final evento = Evento.fromMap({
        ...datiEvento(),
        'partecipantiMancanti': 2,
        'partecipantiIds': ['mario', 'luigi', 'mario', '', 12],
      }, 'evento-1');

      expect(evento.partecipantiIds, ['mario', 'luigi']);
      expect(evento.postiTotali, 4);
      expect(evento.partecipa('mario'), isTrue);
      expect(evento.completo, isFalse);
    });

    test(
      'ignora nuovi campi e gestisce tipi inattesi nei campi facoltativi',
      () {
        final evento = Evento.fromMap({
          ...datiEvento(),
          'titolo': 42,
          'descrizione': [],
          'luogo': false,
          'contatto': {},
          'categoria': 7,
          'livello': true,
          'partecipantiMancanti': '4',
          'nuovoCampo': 'valore futuro',
        }, 'evento-1');

        expect(evento.titolo, isEmpty);
        expect(evento.descrizione, isEmpty);
        expect(evento.luogo, isEmpty);
        expect(evento.contatto, isEmpty);
        expect(evento.categoria, CategoriaSport.altro);
        expect(evento.livello, LivelloEvento.amatoriale);
        expect(evento.partecipantiMancanti, 4);
      },
    );

    test('mantiene le categorie e gli orari dei documenti precedenti', () {
      final evento = Evento.fromMap({
        ...datiEvento(),
        'categoria': 'Calcio',
        'livello': 'Principiante',
        'orario': '31/08/2026 - 18:00',
        'dataOra': 'non e una data',
      }, 'evento-1');

      expect(evento.categoria, CategoriaSport.calcio);
      expect(evento.livello, LivelloEvento.principiante);
      expect(evento.dataOra, isNull);
      expect(evento.orario, '31/08/2026 - 18:00');
    });

    test('legge Timestamp, DateTime e date ISO', () {
      final data = DateTime.utc(2026, 8, 31, 18);
      for (final valore in [
        Timestamp.fromDate(data),
        data,
        data.toIso8601String(),
      ]) {
        final evento = Evento.fromMap({
          ...datiEvento(),
          'dataOra': valore,
        }, 'evento-1');
        expect(evento.dataOra!.isAtSameMomentAs(data), isTrue);
      }
    });

    test('rifiuta coordinate mancanti o di tipo errato', () {
      for (final coordinate in [
        null,
        '38.67,16.01',
        {'lat': 38.67},
      ]) {
        expect(
          () => Evento.fromMap({
            ...datiEvento(),
            'coordinate': coordinate,
          }, 'evento-1'),
          throwsFormatException,
        );
      }
    });

    test('accetta (0, 0) solo se e davvero salvato nel documento', () {
      final evento = Evento.fromMap({
        ...datiEvento(),
        'coordinate': const GeoPoint(0, 0),
      }, 'evento-1');
      expect(evento.coordinate.latitude, 0);
      expect(evento.coordinate.longitude, 0);
    });

    test('rifiuta un creatore mancante o un identificativo vuoto', () {
      for (final creatore in [null, '', '  ', 12]) {
        expect(
          () => Evento.fromMap({
            ...datiEvento(),
            'creatoreId': creatore,
          }, 'evento-1'),
          throwsFormatException,
        );
      }
      expect(() => Evento.fromMap(datiEvento(), ' '), throwsFormatException);
    });

    test('mantiene i tipi Firestore e i codici stabili in scrittura', () {
      final evento = Evento.fromMap({
        ...datiEvento(),
        'titolo': 'Partita',
        'categoria': 'Calcio',
        'livello': 'Principiante',
        'partecipantiMancanti': 3.0,
        'dataOra': DateTime.utc(2026, 8, 31, 18),
      }, 'evento-1');
      final mappa = evento.toMap();
      final riletto = Evento.fromMap(mappa, evento.id);

      expect(mappa['categoria'], 'football');
      expect(mappa['livello'], 'beginner');
      expect(mappa['coordinate'], isA<GeoPoint>());
      expect(mappa['dataOra'], isA<Timestamp>());
      expect(mappa['partecipantiMancanti'], isA<int>());
      expect(mappa['postiTotali'], 3);
      expect(mappa['partecipantiIds'], isEmpty);
      expect(mappa['timestamp'], isA<FieldValue>());
      expect(riletto.titolo, evento.titolo);
      expect(riletto.creatoreId, evento.creatoreId);
      expect(riletto.dataOra!.isAtSameMomentAs(evento.dataOra!), isTrue);
    });
  });

  group('Profilo utente', () {
    test('i campi mancanti non impediscono di aprire un vecchio profilo', () {
      final profilo = Utente.fromMap({}, 'abc');

      expect(profilo.uid, 'abc');
      expect(profilo.username, 'Giocatore_abc');
      expect(profilo.email, isEmpty);
      expect(profilo.bio, isEmpty);
      expect(profilo.fotoProfilo, isEmpty);
      expect(profilo.eventiCreati, 0);
      expect(profilo.eventiPartecipati, 0);
    });

    test('usa il document ID e non un eventuale uid nel contenuto', () {
      final profilo = Utente.fromMap({
        'uid': 'altro-utente',
        'username': 'Mario',
      }, 'utente-1');
      expect(profilo.uid, 'utente-1');
      expect(profilo.username, 'Mario');
    });

    test('gestisce campi facoltativi malformati senza perdere gli altri', () {
      final profilo = Utente.fromMap({
        'email': false,
        'username': ' ',
        'bio': 42,
        'fotoProfilo': {},
        'eventiCreati': 4.0,
        'eventiPartecipati': '2',
      }, 'utente-1');

      expect(profilo.email, isEmpty);
      expect(profilo.username, 'Giocatore_utent');
      expect(profilo.bio, isEmpty);
      expect(profilo.fotoProfilo, isEmpty);
      expect(profilo.eventiCreati, 4);
      expect(profilo.eventiPartecipati, 2);
    });

    test('rifiuta un identificativo vuoto', () {
      expect(() => Utente.fromMap({}, ' '), throwsFormatException);
    });

    test('conserva i dati validi dopo la conversione in mappa', () {
      final mappa = {
        'email': 'mario@example.com',
        'username': 'Mario',
        'fotoProfilo': '',
        'bio': 'Tennis e calcio',
        'eventiCreati': 4,
        'eventiPartecipati': 2,
      };
      expect(Utente.fromMap(mappa, 'utente-1').toMap(), mappa);
    });
  });
}
