import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/controllers/session_controller.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/utils/ui_helpers.dart';
import '../../../data/models/address_model.dart';
import '../../../data/repositories/address_repository.dart';
import '../../home/controllers/home_controller.dart';

class AddressController extends GetxController {
  AddressController(this._repo, this._session);

  final AddressRepository _repo;
  final SessionController _session;

  final Rx<ViewState> state = ViewState.loading.obs;
  final RxList<AddressModel> addresses = <AddressModel>[].obs;

  /// When true, the screen was opened to pick a delivery address; tapping a
  /// card returns it to the previous route.
  late final bool selectMode;

  String? get _uid => _session.uid;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments is Map ? Get.arguments as Map : const {};
    selectMode = args['selectMode'] == true;
    load();
  }

  Future<void> load() async {
    final uid = _uid;
    if (uid == null) {
      state.value = ViewState.error;
      return;
    }
    state.value = ViewState.loading;
    try {
      addresses.assignAll(await _repo.getAddresses(uid));
      state.value = ViewState.ready;
    } catch (_) {
      state.value = ViewState.error;
    }
  }

  Future<void> addNew() async {
    final result = await Get.toNamed(AppRoutes.addAddress);
    if (result == true) load();
  }

  Future<void> edit(AddressModel address) async {
    final result = await Get.toNamed(AppRoutes.addAddress,
        arguments: {'address': address});
    if (result == true) load();
  }

  Future<void> setDefault(AddressModel address) async {
    final uid = _uid;
    if (uid == null) return;
    await _repo.setDefault(uid, address.id);
    load();
  }

  Future<void> delete(AddressModel address) async {
    final uid = _uid;
    if (uid == null) return;
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Delete this address?'),
        content: Text(address.oneLine),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await _repo.deleteAddress(uid, address.id);
    UiHelpers.success('Address removed');
    load();
  }

  void select(AddressModel address) {
    if (selectMode) Get.back(result: address);
  }
}
