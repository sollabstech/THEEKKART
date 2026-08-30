import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/controllers/session_controller.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/utils/ui_helpers.dart';
import '../../../data/models/address_model.dart';
import '../../../data/repositories/address_repository.dart';
import '../../../data/repositories/order_repository.dart';
import '../../cart/controllers/cart_controller.dart';

class CheckoutController extends GetxController {
  CheckoutController(this._session, this._addresses, this._cart);

  final SessionController _session;
  final AddressRepository _addresses;
  final CartController _cart;

  final Rxn<AddressModel> address = Rxn<AddressModel>();
  final RxBool loadingAddress = true.obs;
  final instructionsCtrl = TextEditingController();

  CartController get cart => _cart;
  String get phone => _session.user.value?.phone ?? '';
  double get subtotal => _cart.subtotal;
  double get deliveryCharge => _cart.deliveryCharge;
  double get total => _cart.total;

  @override
  void onInit() {
    super.onInit();
    _loadDefaultAddress();
  }

  @override
  void onClose() {
    instructionsCtrl.dispose();
    super.onClose();
  }

  Future<void> _loadDefaultAddress() async {
    loadingAddress.value = true;
    final uid = _session.uid;
    if (uid != null) {
      address.value = await _addresses.getDefault(uid);
    }
    loadingAddress.value = false;
  }

  Future<void> changeAddress() async {
    final result = await Get.toNamed(
      AppRoutes.addresses,
      arguments: {'selectMode': true},
    );
    if (result is AddressModel) {
      address.value = result;
    } else {
      // user may have added their first address; re-check the default
      await _loadDefaultAddress();
    }
  }

  void continueToPayment() {
    final addr = address.value;
    if (addr == null) {
      UiHelpers.error('Please add a delivery address to continue.');
      return;
    }
    final orderableItems =
        _cart.items.where((i) => i.inStock).toList();
    if (orderableItems.isEmpty) {
      UiHelpers.error('None of your items are currently available.');
      return;
    }

    final draft = OrderDraft(
      userId: _session.uid ?? '',
      customerName: _session.user.value?.name ?? addr.receiverName ?? '',
      customerPhone: phone.isNotEmpty
          ? phone
          : (addr.receiverPhone ?? ''),
      deliveryAddress: addr.fullAddress,
      landmark: addr.landmark,
      pincode: addr.pincode,
      deliveryInstructions: instructionsCtrl.text.trim().isEmpty
          ? null
          : instructionsCtrl.text.trim(),
      items: orderableItems,
      subtotal: orderableItems.fold(0.0, (s, i) => s + i.lineTotal),
      deliveryCharge: deliveryCharge,
    );

    Get.toNamed(AppRoutes.payment, arguments: {'draft': draft});
  }
}
