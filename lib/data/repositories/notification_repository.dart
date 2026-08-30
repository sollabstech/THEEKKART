import 'dart:async';

import '../../core/constants/app_constants.dart';
import '../mock/mock_db.dart';
import '../models/notification_model.dart';
import '../services/firestore_service.dart';

/// In-app notification centre. Firestore path:
/// `users/{uid}/notifications/{id}` (written by Cloud Functions / Admin Panel
/// alongside the FCM push).
class NotificationRepository {
  NotificationRepository({FirestoreService? firestore})
      : _fs = firestore ?? FirestoreService();

  final FirestoreService _fs;

  String _path(String uid) =>
      '${AppConstants.cUsers}/$uid/${AppConstants.cNotifications}';

  Stream<List<NotificationModel>> watch(String uid) {
    if (AppConstants.useMockBackend) {
      return Stream<List<NotificationModel>>.multi((controller) {
        controller.add(_sortedMock());
        final sub = MockDb.instance.orderStream.listen((_) {
          controller.add(_sortedMock());
        });
        controller.onCancel = sub.cancel;
      });
    }
    return _fs
        .streamList(
          _path(uid),
          query: (q) => q.orderBy('createdAt', descending: true),
        )
        .map((rows) =>
            rows.map((m) => NotificationModel.fromMap(m, id: m['id'])).toList());
  }

  Future<List<NotificationModel>> getAll(String uid) async {
    if (AppConstants.useMockBackend) return _sortedMock();
    final rows = await _fs.getList(
      _path(uid),
      query: (q) => q.orderBy('createdAt', descending: true),
    );
    return rows.map((m) => NotificationModel.fromMap(m, id: m['id'])).toList();
  }

  int unreadCount(List<NotificationModel> items) =>
      items.where((n) => !n.isRead).length;

  Future<void> markRead(String uid, String id) async {
    if (AppConstants.useMockBackend) {
      final idx = MockDb.instance.notifications.indexWhere((n) => n.id == id);
      if (idx != -1) {
        MockDb.instance.notifications[idx] =
            MockDb.instance.notifications[idx].copyWith(isRead: true);
      }
      return;
    }
    await _fs.updateDoc('${_path(uid)}/$id', {'isRead': true});
  }

  Future<void> markAllRead(String uid) async {
    if (AppConstants.useMockBackend) {
      final updated = MockDb.instance.notifications
          .map((n) => n.copyWith(isRead: true))
          .toList();
      MockDb.instance.notifications
        ..clear()
        ..addAll(updated);
      return;
    }
    final rows = await _fs.getList(
      _path(uid),
      query: (q) => q.where('isRead', isEqualTo: false),
    );
    for (final r in rows) {
      await _fs.updateDoc('${_path(uid)}/${r['id']}', {'isRead': true});
    }
  }

  List<NotificationModel> _sortedMock() {
    final list = [...MockDb.instance.notifications]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }
}
