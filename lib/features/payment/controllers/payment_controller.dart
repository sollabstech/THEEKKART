import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/utils/ui_helpers.dart';
import '../../../data/models/order_model.dart';
import '../../../data/repositories/app_config_repository.dart';
import '../../../data/repositories/order_repository.dart';
import '../../cart/controllers/cart_controller.dart';

class PaymentController extends GetxController {
  PaymentController(this._orders, this._cart, this._config);

  final OrderRepository _orders;
  final CartController _cart;
  final AppConfigRepository _config;

  late final OrderDraft draft;
  final Rx<PaymentMethod> method = PaymentMethod.cod.obs;
  final upiRefCtrl = TextEditingController();
  final RxBool placing = false.obs;

  String get upiId => _config.value.upiId;
  String get upiPayeeName => _config.value.upiPayeeName;
  double get total => draft.total;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments is Map ? Get.arguments as Map : const {};
    draft = args['draft'] as OrderDraft;
  }

  @override
  void onClose() {
    upiRefCtrl.dispose();
    super.onClose();
  }

  void select(PaymentMethod m) => method.value = m;

  Future<void> copyUpiId() async {
    await Clipboard.setData(ClipboardData(text: upiId));
    UiHelpers.info('UPI ID copied');
  }

  Future<void> placeOrder() async {
    if (placing.value) return;
    FocusManager.instance.primaryFocus?.unfocus();

    draft.paymentMethod = method.value;
    if (method.value == PaymentMethod.upi) {
      final ref = upiRefCtrl.text.trim();
      draft.paymentReference = ref.isEmpty ? null : ref;
    }

    placing.value = true;
    try {
      final order = await _orders.placeOrder(draft);
      await _cart.clear();
      await Get.offAllNamed(AppRoutes.main);
      Get.toNamed(AppRoutes.orderSuccess, arguments: {'order': order});
    } catch (_) {
      UiHelpers.error('We couldn’t place your order. Please try again.');
    } finally {
      placing.value = false;
    }
  }
}
