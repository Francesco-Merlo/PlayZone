import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  StorageService({FirebaseStorage? storage})
    : _storage = storage ?? FirebaseStorage.instance;

  final FirebaseStorage _storage;

  Future<String> caricaFotoProfilo(
    String uid,
    Uint8List bytes, {
    String? contentType,
  }) async {
    // Riutilizzo lo stesso percorso per sostituire la foto precedente.
    final riferimento = _storage.ref().child('profili/$uid.jpg');

    // I byte funzionano anche sul Web; percorso e metadati restano nel servizio.
    await riferimento.putData(
      bytes,
      SettableMetadata(contentType: contentType ?? 'image/jpeg'),
    );
    return riferimento.getDownloadURL();
  }
}
