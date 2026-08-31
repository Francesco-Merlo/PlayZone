import 'dart:async';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:playzone/models/sport_event.dart';
import 'package:playzone/providers/data_providers.dart';
import 'package:playzone/services/event_service.dart';

class _EventServiceDiTest extends EventService {
  _EventServiceDiTest(this.stream) : super(firestore: FakeFirebaseFirestore());

  final Stream<List<Evento>> stream;
  int richieste = 0;

  @override
  Stream<List<Evento>> getEventiInTempoReale({int limite = 200}) {
    richieste++;
    return stream;
  }
}

void main() {
  test(
    'due consumer condividono lo stream e l ultimo chiude il listener',
    () async {
      var chiusure = 0;
      final stream = StreamController<List<Evento>>(onCancel: () => chiusure++);
      final service = _EventServiceDiTest(stream.stream);
      final container = ProviderContainer(
        overrides: [eventServiceProvider.overrideWithValue(service)],
      );
      addTearDown(container.dispose);
      addTearDown(stream.close);

      final primo = container.listen(eventiProvider, (previous, next) {});
      final secondo = container.listen(eventiProvider, (previous, next) {});
      stream.add([]);
      expect(await container.read(eventiProvider.future), isEmpty);
      expect(service.richieste, 1);

      primo.close();
      await container.pump();
      expect(chiusure, 0);

      secondo.close();
      await container.pump();
      expect(chiusure, 1);
    },
  );
}
