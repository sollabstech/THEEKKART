import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/controllers/session_controller.dart';
import '../../../core/utils/ui_helpers.dart';
import '../../../core/utils/validators.dart';
import '../../../data/models/address_model.dart';
import '../../../data/repositories/address_repository.dart';
import '../../../data/services/location_service.dart';

class AddAddressController extends GetxController {
  AddAddressController(this._repo, this._session, this._location);

  final AddressRepository _repo;
  final SessionController _session;
  final LocationService _location;

  final formKey = GlobalKey<FormState>();
  final addressCtrl = TextEditingController();
  final landmarkCtrl = TextEditingController();
  final pincodeCtrl = TextEditingController();
  final receiverNameCtrl = TextEditingController();
  final receiverPhoneCtrl = TextEditingController();

  final Rx<AddressLabel> label = AddressLabel.home.obs;
  final RxBool makeDefault = false.obs;
  final RxBool saving = false.obs;
  final RxBool locating = false.obs;

  AddressModel? _editing;
  double? _lat;
  double? _lng;

  bool get isEditing => _editing != null;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments is Map ? Get.arguments as Map : const {};
    final existing = args['address'];
    if (existing is AddressModel) {
      _editing = existing;
      addressCtrl.text = existing.fullAddress;
      landmarkCtrl.text = existing.landmark ?? '';
      pincodeCtrl.text = existing.pincode;
      receiverNameCtrl.text = existing.receiverName ?? '';
      receiverPhoneCtrl.text = existing.receiverPhone ?? '';
      label.value = existing.label;
      makeDefault.value = existing.isDefault;
      _lat = existing.lat;
      _lng = existing.lng;
    } else {
      final user = _session.user.value;
      receiverNameCtrl.text = user?.name ?? '';
      receiverPhoneCtrl.text =
          (user?.phone ?? '').replaceAll(AppConstants.defaultCountryCode, '');
    }
  }

  @override
  void onClose() {
    addressCtrl.dispose();
    landmarkCtrl.dispose();
    pincodeCtrl.dispose();
    receiverNameCtrl.dispose();
    receiverPhoneCtrl.dispose();
    super.onClose();
  }

  String? validateAddress(String? v) => Validators.addressLine(v);
  String? validatePincode(String? v) => Validators.pincode(v);
  String? validateReceiverName(String? v) => Validators.name(v);
  String? validateReceiverPhone(String? v) => Validators.mobile(v);

  Future<void> useCurrentLocation() async {
    locating.value = true;
    try {
      final resolved = await _location.getCurrentAddress();
      addressCtrl.text = resolved.line;
      if ((resolved.landmark ?? '').isNotEmpty) {
        landmarkCtrl.text = resolved.landmark!;
      }
      if (resolved.pincode.isNotEmpty) pincodeCtrl.text = resolved.pincode;
      _lat = resolved.lat;
      _lng = resolved.lng;
      UiHelpers.success('Location added');
    } on LocationException catch (e) {
      UiHelpers.error(e.message);
    } catch (_) {
      UiHelpers.error('Couldn’t fetch your location.');
    } finally {
      locating.value = false;
    }
  }

  Future<void> save() async {
    if (!(formKey.currentState?.validate() ?? false)) return;
    final uid = _session.uid;
    if (uid == null) return;
    FocusManager.instance.primaryFocus?.unfocus();
    saving.value = true;
    try {
      final model = AddressModel(
        id: _editing?.id ?? '',
        label: label.value,
        fullAddress: addressCtrl.text.trim(),
        landmark: landmarkCtrl.text.trim().isEmpty
            ? null
            : landmarkCtrl.text.trim(),
        pincode: pincodeCtrl.text.trim(),
        receiverName: receiverNameCtrl.text.trim(),
        receiverPhone:
            '${AppConstants.defaultCountryCode}${receiverPhoneCtrl.text.replaceAll(RegExp(r'\s+'), '')}',
        lat: _lat,
        lng: _lng,
        isDefault: makeDefault.value,
        createdAt: _editing?.createdAt ?? DateTime.now(),
      );

      if (isEditing) {
        await _repo.updateAddress(uid, model);
        UiHelpers.success('Address updated');
      } else {
        await _repo.addAddress(uid, model);
        UiHelpers.success('Address saved');
      }
      Get.back(result: true);
    } catch (_) {
      UiHelpers.error('Could not save the address. Please try again.');
    } finally {
      saving.value = false;
    }
  }

  final phoneFormatters = [FilteringTextInputFormatter.digitsOnly];
}
