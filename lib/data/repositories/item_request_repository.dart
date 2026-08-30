import 'dart:io';

import '../../core/constants/app_constants.dart';
import '../mock/mock_db.dart';
import '../mock/mock_delay.dart';
import '../models/item_request_model.dart';
import '../services/firestore_service.dart';
import '../services/storage_service.dart';

/// "Ask THEEKKART" – customer requests for unlisted products.
/// Firestore collection: `item_requests`.
class ItemRequestRepository {
  ItemRequestRepository({
    FirestoreService? firestore,
    StorageService? storage,
  })  : _fs = firestore ?? FirestoreService(),
        _storage = storage ?? StorageService();

  final FirestoreService _fs;
  final StorageService _storage;

  Future<ItemRequestModel> submit({
    required String userId,
    required String customerName,
    required String customerPhone,
    required String title,
    required String description,
    File? image,
  }) async {
    final now = DateTime.now();
    final id = AppConstants.useMockBackend
        ? 'req_${now.millisecondsSinceEpoch}'
        : _fs.newId(AppConstants.cItemRequests);

    String? imageUrl;
    if (image != null) {
      imageUrl = await _storage.uploadFile(
        file: image,
        path: _storage.itemRequestPath(userId, id),
      );
    }

    final request = ItemRequestModel(
      requestId: id,
      userId: userId,
      customerName: customerName,
      customerPhone: customerPhone,
      title: title,
      description: description,
      imageUrl: imageUrl,
      status: ItemRequestStatus.pending,
      createdAt: now,
    );

    if (AppConstants.useMockBackend) {
      await mockGap();
      MockDb.instance.addItemRequest(request);
      return request;
    }

    await _fs.setDoc('${AppConstants.cItemRequests}/$id', {
      ...request.toMap(),
      'createdAt': _fs.serverTime,
    });
    return request;
  }

  Future<List<ItemRequestModel>> myRequests(String userId) async {
    if (AppConstants.useMockBackend) {
      return mockDelay(
        MockDb.instance.itemRequests
            .where((r) => r.userId == userId)
            .toList(),
      );
    }
    final rows = await _fs.getList(
      AppConstants.cItemRequests,
      query: (q) => q
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true),
    );
    return rows.map((m) => ItemRequestModel.fromMap(m, id: m['id'])).toList();
  }
}
