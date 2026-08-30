import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/controllers/session_controller.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/utils/ui_helpers.dart';
import '../../../core/utils/validators.dart';
import '../../../data/repositories/auth_repository.dart';

class LoginController extends GetxController {
  LoginController(this._auth, this._session);

  final AuthRepository _auth;
  final SessionController _session;

  final phoneCtrl = TextEditingController();
  final RxString phone = ''.obs;
  final RxnString phoneError = RxnString();
  final RxBool sendingOtp = false.obs;
  final RxBool googleLoading = false.obs;

  bool get canContinue => Validators.mobile(phone.value) == null;

  @override
  void onClose() {
    phoneCtrl.dispose();
    super.onClose();
  }

  void onPhoneChanged(String value) {
    phone.value = value.trim();
    if (phoneError.value != null) phoneError.value = null;
  }

  Future<void> continueWithPhone() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final err = Validators.mobile(phone.value);
    if (err != null) {
      phoneError.value = err;
      return;
    }
    sendingOtp.value = true;
    try {
      final e164 = '${AppConstants.defaultCountryCode}${phone.value}';
      await _auth.sendOtp(e164);
      Get.toNamed(AppRoutes.otp, arguments: {'phone': e164});
    } on AuthException catch (e) {
      UiHelpers.error(e.message);
    } catch (_) {
      UiHelpers.error('Could not send the code. Check your connection.');
    } finally {
      sendingOtp.value = false;
    }
  }

  Future<void> continueWithGoogle() async {
    googleLoading.value = true;
    try {
      final user = await _auth.signInWithGoogle();
      await _session.onSignedIn(user);

      if (_session.hasProfile) {
        Get.offAllNamed(AppRoutes.main);
      } else {
        Get.offAllNamed(
          AppRoutes.profileSetup,
          arguments: {
            'name': user.name,
            'email': user.email,
            'phone': user.phone,
            'photoUrl': user.photoUrl,
          },
        );
      }
    } on AuthException catch (e) {
      UiHelpers.error(e.message);
    } catch (_) {
      UiHelpers.error('Google sign-in was cancelled or failed.');
    } finally {
      googleLoading.value = false;
    }
  }
}
