import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';

import '../../core/constants/app_constants.dart';

/// Uploads user-generated images (Ask THEEKKART photos, profile pictures) to
/// Firebase Storage. In mock mode it echoes a stable fake URL so the UI flow
/// works end-to-end without a bucket.
class StorageService {
  StorageService({FirebaseStorage? storage}) : _injected = storage;

  // Lazy so `FirebaseStorage.instance` is never touched on the mock backend.
  final FirebaseStorage? _injected;
  FirebaseStorage get _storage => _injected ?? FirebaseStorage.instance;

  Future<String> uploadFile({
    required File file,
    required String path,
    String contentType = 'image/jpeg',
  }) async {
    if (AppConstants.useMockBackend) {
      await Future<void>.delayed(const Duration(milliseconds: 700));
      return 'https://loremflickr.com/500/500/parcel?lock='
          '${file.path.hashCode.abs() % 1000}';
    }
    final ref = _storage.ref(path);
    final task = await ref.putFile(
      file,
      SettableMetadata(contentType: contentType),
    );
    return task.ref.getDownloadURL();
  }

  Future<void> delete(String storagePath) {
    if (AppConstants.useMockBackend) return Future.value();
    return _storage.ref(storagePath).delete();
  }

  String itemRequestPath(String uid, String requestId) =>
      'item_requests/$uid/$requestId.jpg';

  String profilePath(String uid) =>
      'users/$uid/profile_${DateTime.now().millisecondsSinceEpoch}.jpg';
}
