import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:playzone/models/sport_event.dart';
import 'package:playzone/services/event_service.dart';
import 'package:playzone/services/user_service.dart';

void main() {
  late FakeFirebaseFirestore firestore;
  late EventService eventService;
  late UserService userService;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    eventService = EventService(firestore: firestore);
    userService = UserService(firestore: firestore);
  });

  Future<void> aggiungiEvento(String id, String uid, int ordine) {
    return firestore.collection('eventi').doc(id).set({
      'creatoreId': uid,
      'coordinate': const GeoPoint(38.67, 16.01),
      'timestamp': Timestamp.fromDate(DateTime.utc(2026, 8, 1, 0, ordine)),
      // La data della partita e' volutamente in ordine opposto alla pubblicazione.
      'dataOra': Timestamp.fromDate(DateTime.utc(2027, 1, 1, 0, -ordine)),
    });
  }

  group('Query degli eventi', () {
    test(
      'il profilo limita gli annunci dell utente e ordina quelli ricevuti',
      () async {
        for (var i = 0; i < 60; i++) {
          await aggiungiEvento(
            'evento-${i.toString().padLeft(2, '0')}',
            'mario',
            i,
          );
        }
        await aggiungiEvento('altro-utente', 'luigi', 100);

        final eventi = await eventService.getEventiCreatiDa('mario').first;
        expect(eventi, hasLength(50));
        expect(eventi.every((evento) => evento.creatoreId == 'mario'), isTrue);
        for (var i = 1; i < eventi.length; i++) {
          expect(eventi[i - 1].dataOra!.isBefore(eventi[i].dataOra!), isFalse);
        }
      },
    );

    test(
      'la home rispetta il limite e mostra prima gli eventi piu vicini',
      () async {
        await aggiungiEvento('vecchio', 'mario', 1);
        await aggiungiEvento('recente', 'luigi', 3);
        await aggiungiEvento('intermedio', 'mario', 2);

        final eventi = await eventService
            .getEventiInTempoReale(limite: 2)
            .first;
        expect(eventi.map((evento) => evento.id), ['recente', 'intermedio']);
      },
    );

    test('la home non restituisce eventi gia terminati', () async {
      await aggiungiEvento('terminato', 'mario', 1);
      await aggiungiEvento('futuro', 'luigi', 2);
      await firestore.collection('eventi').doc('terminato').update({
        'dataOra': Timestamp.fromDate(DateTime.utc(2026, 7, 1)),
      });

      final eventi = await eventService.getEventiInTempoReale().first;
      expect(eventi.map((evento) => evento.id), ['futuro']);
    });

    test('rimuove un evento quando scade mentre lo stream e aperto', () async {
      final adesso = DateTime.now();
      await firestore.collection('eventi').doc('breve').set({
        'creatoreId': 'mario',
        'coordinate': const GeoPoint(38.67, 16.01),
        'timestamp': Timestamp.fromDate(adesso),
        'dataOra': Timestamp.fromDate(
          adesso.add(const Duration(milliseconds: 800)),
        ),
      });

      final stream = StreamIterator(eventService.getEventiInTempoReale());
      addTearDown(stream.cancel);

      expect(await stream.moveNext(), isTrue);
      expect(stream.current.map((evento) => evento.id), ['breve']);
      expect(
        await stream.moveNext().timeout(const Duration(seconds: 3)),
        isTrue,
      );
      expect(stream.current, isEmpty);
    });

    test('il profilo include gli annunci senza dataOra o timestamp', () async {
      await aggiungiEvento('vecchio-formato', 'mario', 1);
      await firestore.collection('eventi').doc('vecchio-formato').update({
        'dataOra': FieldValue.delete(),
        'timestamp': FieldValue.delete(),
      });

      final eventi = await eventService.getEventiCreatiDa('mario').first;
      expect(eventi.single.id, 'vecchio-formato');
      expect(eventi.single.dataOra, isNull);
    });

    test('lo stream riflette nuovi annunci e cancellazioni', () async {
      await aggiungiEvento('primo', 'mario', 1);
      final stream = StreamIterator(eventService.getEventiCreatiDa('mario'));
      addTearDown(stream.cancel);

      expect(await stream.moveNext(), isTrue);
      expect(stream.current.map((evento) => evento.id), ['primo']);

      await aggiungiEvento('secondo', 'mario', 2);
      expect(await stream.moveNext(), isTrue);
      expect(stream.current.map((evento) => evento.id), ['primo', 'secondo']);

      await eventService.eliminaEvento('primo');
      expect(await stream.moveNext(), isTrue);
      expect(stream.current.map((evento) => evento.id), ['secondo']);
    });

    test(
      'un documento senza coordinate restituisce un errore esplicito',
      () async {
        await aggiungiEvento('incompleto', 'mario', 1);
        await firestore.collection('eventi').doc('incompleto').update({
          'coordinate': FieldValue.delete(),
        });

        await expectLater(
          eventService.getEventiCreatiDa('mario').first,
          throwsFormatException,
        );
      },
    );

    test('un documento evento inesistente non viene convertito', () async {
      final documento = await firestore
          .collection('eventi')
          .doc('assente')
          .get();
      expect(() => Evento.fromFirestore(documento), throwsFormatException);
    });
  });

  group('Partecipazione agli eventi', () {
    Future<void> creaEventoPartecipabile({
      String id = 'partita',
      int posti = 2,
      DateTime? dataOra,
    }) {
      return firestore.collection('eventi').doc(id).set({
        'creatoreId': 'organizzatore',
        'coordinate': const GeoPoint(38.67, 16.01),
        'dataOra': Timestamp.fromDate(
          dataOra ?? DateTime.now().add(const Duration(days: 1)),
        ),
        'partecipantiMancanti': posti,
        'postiTotali': posti,
        'partecipantiIds': <String>[],
      });
    }

    test('l ingresso riduce i posti ed evita iscrizioni duplicate', () async {
      await creaEventoPartecipabile();

      expect(
        await eventService.partecipaEvento('partita', 'mario'),
        EsitoPartecipazione.aggiunto,
      );
      expect(
        await eventService.partecipaEvento('partita', 'mario'),
        EsitoPartecipazione.giaPartecipante,
      );

      final evento = await eventService.getEvento('partita').first;
      expect(evento!.partecipantiMancanti, 1);
      expect(evento.partecipantiIds, ['mario']);
    });

    test('l ultimo posto non puo essere superato', () async {
      await creaEventoPartecipabile(posti: 1);

      expect(
        await eventService.partecipaEvento('partita', 'mario'),
        EsitoPartecipazione.aggiunto,
      );
      expect(
        await eventService.partecipaEvento('partita', 'luigi'),
        EsitoPartecipazione.eventoCompleto,
      );

      final evento = await eventService.getEvento('partita').first;
      expect(evento!.partecipantiMancanti, 0);
      expect(evento.partecipantiIds, ['mario']);
    });

    test('l uscita libera un posto senza superare il totale', () async {
      await creaEventoPartecipabile();
      await eventService.partecipaEvento('partita', 'mario');

      expect(
        await eventService.lasciaEvento('partita', 'mario'),
        EsitoPartecipazione.rimosso,
      );
      expect(
        await eventService.lasciaEvento('partita', 'mario'),
        EsitoPartecipazione.nonPartecipante,
      );

      final evento = await eventService.getEvento('partita').first;
      expect(evento!.partecipantiMancanti, 2);
      expect(evento.partecipantiIds, isEmpty);
    });

    test('non permette ingresso al creatore o in un evento scaduto', () async {
      await creaEventoPartecipabile();
      await creaEventoPartecipabile(
        id: 'scaduto',
        dataOra: DateTime.now().subtract(const Duration(minutes: 1)),
      );

      expect(
        await eventService.partecipaEvento('partita', 'organizzatore'),
        EsitoPartecipazione.creatoreEvento,
      );
      expect(
        await eventService.partecipaEvento('scaduto', 'mario'),
        EsitoPartecipazione.eventoScaduto,
      );
      expect(
        await eventService.partecipaEvento('assente', 'mario'),
        EsitoPartecipazione.eventoNonTrovato,
      );
    });

    test(
      'la query restituisce solo gli eventi a cui partecipa l utente',
      () async {
        await creaEventoPartecipabile(id: 'primo');
        await creaEventoPartecipabile(id: 'secondo');
        await eventService.partecipaEvento('primo', 'mario');
        await eventService.partecipaEvento('secondo', 'luigi');

        final eventi = await eventService.getEventiPartecipatiDa('mario').first;
        expect(eventi.map((evento) => evento.id), ['primo']);
      },
    );
  });

  group('Profili', () {
    test('un profilo assente restituisce null', () async {
      expect(await userService.getProfiloStream('mario').first, isNull);
    });

    test(
      'legge un vecchio profilo e modifica solo il campo richiesto',
      () async {
        await firestore.collection('utenti').doc('mario').set({
          'username': 'Mario',
        });
        final profilo = await userService.getProfiloStream('mario').first;
        expect(profilo!.bio, isEmpty);
        expect(profilo.eventiCreati, 0);

        await userService.aggiornaBio('mario', 'Tennis');
        final aggiornato = await userService.getProfiloStream('mario').first;
        expect(aggiornato!.username, 'Mario');
        expect(aggiornato.bio, 'Tennis');
      },
    );

    test(
      'il ripristino al login non sovrascrive un profilo esistente',
      () async {
        await firestore.collection('utenti').doc('mario').set({
          'username': 'Mario',
          'bio': 'Tennis',
        });
        await userService.creaProfiloSeNonEsiste('mario', 'mario@example.com');
        final documento = await firestore
            .collection('utenti')
            .doc('mario')
            .get();
        expect(documento.data(), {'username': 'Mario', 'bio': 'Tennis'});
      },
    );
  });
}
