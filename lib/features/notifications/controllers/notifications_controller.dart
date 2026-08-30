import 'dart:async';

import 'package:get/get.dart';

import '../../../core/controllers/session_controller.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/utils/view_state.dart';
import '../../../data/models/notification_model.dart';
import '../../../data/repositories/notification_repository.dart';

class NotificationsController extends GetxController {
  NotificationsController(this._repo, this._session);

  final NotificationRepository _repo;
  final SessionController _session;

  final Rx<ViewState> state = ViewState.loading.obs;
  final RxList<NotificationModel> items = <NotificationModel>[].obs;

  StreamSubscription<List<NotificationModel>>? _sub;

  int get unread => _repo.unreadCount(items);

  @override
  void onInit() {
    super.onInit();
    final uid = _session.uid;
    if (uid == null) {
      state.value = ViewState.error;
      return;
    }
    _sub = _repo.watch(uid).listen(
      (list) {
        items.assignAll(list);
        state.value = ViewState.ready;
      },
      onError: (_) => state.value = ViewState.error,
    );
  }

  @override
  void onClose() {
    _sub?.cancel();
    super.onClose();
  }

  Future<void> onTap(NotificationModel n) async {
    final uid = _session.uid;
    if (uid != null && !n.isRead) await _repo.markRead(uid, n.id);
    if (n.orderId != null) {
      Get.toNamed(AppRoutes.orderDetails, arguments: {'orderId': n.orderId});
    }
  }

  Future<void> markAllRead() async {
    final uid = _session.uid;
    if (uid == null) return;
    await _repo.markAllRead(uid);
    items.assignAll(await _repo.getAll(uid));
  }
}
