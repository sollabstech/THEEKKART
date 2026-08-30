import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/controllers/session_controller.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/utils/ui_helpers.dart';
import '../../../core/utils/validators.dart';
import '../../../data/repositories/auth_repository.dart';

class ProfileSetupController extends GetxController {
  ProfileSetupController(this._session, this._auth);

  final SessionController _session;
  final AuthRepository _auth;

  final formKey = GlobalKey<FormState>();
  final nameCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  final emailCtrl = TextEditingController();

  final RxBool saving = false.obs;
  String? _photoUrl;
  bool _phoneLocked = false;

  bool get phoneLocked => _phoneLocked;
  bool get isEditing => (_session.user.value?.isComplete ?? false);

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments is Map ? Get.arguments as Map : const {};
    final existing = _session.user.value;

    nameCtrl.text = existing?.name ?? (args['name'] as String? ?? '');
    _photoUrl = existing?.photoUrl ?? args['photoUrl'] as String?;
    emailCtrl.text = existing?.email ?? (args['email'] as String? ?? '');

    final rawPhone = existing?.phone ?? (args['phone'] as String? ?? '');
    final localPhone = rawPhone
        .replaceAll(AppConstants.defaultCountryCode, '')
        .replaceAll(RegExp(r'\s+'), '');
    phoneCtrl.text = localPhone;
    _phoneLocked = localPhone.length == 10;
  }

  @override
  void onClose() {
    nameCtrl.dispose();
    phoneCtrl.dispose();
    emailCtrl.dispose();
    super.onClose();
  }

  String? validateName(String? v) => Validators.name(v);
  String? validatePhone(String? v) => Validators.mobile(v);
  String? validateEmail(String? v) => Validators.email(v);

  Future<void> save() async {
    if (!(formKey.currentState?.validate() ?? false)) return;
    FocusManager.instance.primaryFocus?.unfocus();
    saving.value = true;
    try {
      await _session.saveProfile(
        name: nameCtrl.text.trim(),
        phone:
            '${AppConstants.defaultCountryCode}${phoneCtrl.text.replaceAll(RegExp(r'\s+'), '')}',
        email: emailCtrl.text.trim().isEmpty ? null : emailCtrl.text.trim(),
        photoUrl: _photoUrl,
      );
      if (isEditing && Navigator.canPop(Get.context!)) {
        Get.back();
        UiHelpers.success('Profile updated');
      } else {
        Get.offAllNamed(AppRoutes.main);
      }
    } catch (_) {
      UiHelpers.error('Could not save your profile. Please try again.');
    } finally {
      saving.value = false;
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
    Get.offAllNamed(AppRoutes.login);
  }
}
