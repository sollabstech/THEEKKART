import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/utils/ui_helpers.dart';
import '../../../data/models/order_model.dart';
import '../../../data/models/product_model.dart';
import '../../../data/repositories/catalog_repository.dart';
import '../../../data/repositories/order_repository.dart';
import '../../cart/controllers/cart_controller.dart';
import '../../home/controllers/home_controller.dart';

class OrderDetailsController extends GetxController {
  OrderDetailsController(this._orders, this._catalog, this._cart);

  final OrderRepository _orders;
  final CatalogRepository _catalog;
  final CartController _cart;

  final Rx<ViewState> state = ViewState.loading.obs;
  final Rxn<OrderModel> order = Rxn<OrderModel>();
  final RxBool reordering = false.obs;
  final RxBool cancelling = false.obs;

  late final String _orderId;
  StreamSubscription<OrderModel>? _sub;

  bool get canCancel {
    final s = order.value?.orderStatus;
    return s == OrderStatus.received || s == OrderStatus.confirmed;
  }

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments is Map ? Get.arguments as Map : const {};
    final passed = args['order'];
    if (passed is OrderModel) {
      order.value = passed;
      state.value = ViewState.ready;
    }
    _orderId = (args['orderId'] as String?) ??
        (passed is OrderModel ? passed.orderId : '');
    _bind();
  }

  @override
  void onClose() {
    _sub?.cancel();
    super.onClose();
  }

  void _bind() {
    if (_orderId.isEmpty) {
      state.value = ViewState.error;
      return;
    }
    _sub?.cancel();
    _sub = _orders.watchOrder(_orderId).listen(
      (o) {
        order.value = o;
        state.value = ViewState.ready;
      },
      onError: (_) {
        if (order.value == null) state.value = ViewState.error;
      },
    );
  }

  Future<void> reorder() async {
    final current = order.value;
    if (current == null || reordering.value) return;
    reordering.value = true;
    try {
      final products = <ProductModel>[];
      final unavailable = <String>[];
      for (final item in current.items) {
        final p = await _catalog.getProduct(item.productId);
        if (p == null || !p.inStock) {
          unavailable.add(item.name);
        } else {
          products.add(p);
        }
      }
      final failed = await _cart.addAll(products);
      final missing = {...unavailable, ...failed};

      if (missing.isNotEmpty && products.isEmpty) {
        UiHelpers.error('These items are currently unavailable.');
        return;
      }
      if (missing.isNotEmpty) {
        UiHelpers.info('Some items are currently unavailable.');
      } else {
        UiHelpers.success('Items added to your cart');
      }
      Get.toNamed(AppRoutes.cart);
    } finally {
      reordering.value = false;
    }
  }

  Future<void> cancelOrder() async {
    if (!canCancel || cancelling.value) return;
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Cancel this order?'),
        content: const Text(
            'You can cancel while the shop hasn’t started preparing it.'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Keep order'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: const Text('Cancel order'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    cancelling.value = true;
    try {
      await _orders.cancelOrder(_orderId);
      UiHelpers.success('Order cancelled');
    } catch (_) {
      UiHelpers.error('Could not cancel the order.');
    } finally {
      cancelling.value = false;
    }
  }
}
