// lib/services/storage_service.dart
import 'dart:typed_data';
import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  StorageService._();
  static final StorageService instance = StorageService._();

  final FirebaseStorage _storage = FirebaseStorage.instance;

  /// Upload profile photo bytes and return a public download URL
  Future<String> uploadProfilePhotoBytes({
    required String uid,
    required Uint8List data,
    String extension = 'jpg', // 'png' etc.
  }) async {
    final ts = DateTime.now().millisecondsSinceEpoch;
    final path = 'users/$uid/profile/$ts.$extension';
    final ref = _storage.ref().child(path);

    final meta = SettableMetadata(
      contentType: 'image/$extension',
      cacheControl: 'public,max-age=604800,immutable',
    );

    await ref.putData(data, meta);
    return await ref.getDownloadURL();
  }

  /// Optional: delete a previously uploaded file by URL
  Future<void> deleteByUrl(String url) async {
    try {
      await _storage.refFromURL(url).delete();
    } catch (_) {
      // ignore if already gone
    }
  }
}
