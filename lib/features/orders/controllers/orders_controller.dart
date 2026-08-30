import 'dart:async';

import 'package:get/get.dart';

import '../../../core/controllers/session_controller.dart';
import '../../../core/routes/app_routes.dart';
import '../../../data/models/order_model.dart';
import '../../../data/repositories/order_repository.dart';
import '../../home/controllers/home_controller.dart';

enum OrderFilter { active, all }

class OrdersController extends GetxController {
  OrdersController(this._orders, this._session);

  final OrderRepository _orders;
  final SessionController _session;

  final Rx<ViewState> state = ViewState.loading.obs;
  final RxList<OrderModel> _all = <OrderModel>[].obs;
  final Rx<OrderFilter> filter = OrderFilter.active.obs;

  StreamSubscription<List<OrderModel>>? _sub;

  List<OrderModel> get orders {
    if (filter.value == OrderFilter.all) return _all;
    return _all.where((o) => !o.orderStatus.isTerminal).toList();
  }

  int get activeCount =>
      _all.where((o) => !o.orderStatus.isTerminal).length;

  @override
  void onInit() {
    super.onInit();
    _bind();
  }

  @override
  void onClose() {
    _sub?.cancel();
    super.onClose();
  }

  void _bind() {
    final uid = _session.uid;
    if (uid == null) {
      state.value = ViewState.error;
      return;
    }
    state.value = ViewState.loading;
    _sub?.cancel();
    _sub = _orders.watchOrders(uid).listen(
      (list) {
        _all.assignAll(list);
        state.value = ViewState.ready;
      },
      onError: (_) => state.value = ViewState.error,
    );
  }

  Future<void> refreshAll() async {
    final uid = _session.uid;
    if (uid == null) return;
    try {
      _all.assignAll(await _orders.getOrders(uid));
      state.value = ViewState.ready;
    } catch (_) {
      if (_all.isEmpty) state.value = ViewState.error;
    }
  }

  void setFilter(OrderFilter f) => filter.value = f;

  void open(OrderModel order) => Get.toNamed(
        AppRoutes.orderDetails,
        arguments: {'orderId': order.orderId, 'order': order},
      );
}
