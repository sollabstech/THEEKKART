import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/controllers/session_controller.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/utils/ui_helpers.dart';
import '../../../data/repositories/auth_repository.dart';

class OtpController extends GetxController {
  OtpController(this._auth, this._session);

  final AuthRepository _auth;
  final SessionController _session;

  late final String phone;
  final codeCtrl = TextEditingController();

  final RxString code = ''.obs;
  final RxBool verifying = false.obs;
  final RxBool resending = false.obs;
  final RxnString error = RxnString();
  final RxInt secondsLeft = AppConstants.otpResendSeconds.obs;

  Timer? _timer;

  bool get canVerify => code.value.length == AppConstants.otpLength;
  bool get canResend => secondsLeft.value == 0 && !resending.value;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    phone = (args is Map && args['phone'] is String)
        ? args['phone'] as String
        : (_auth.pendingPhone ?? '');
    _startTimer();
  }

  @override
  void onClose() {
    _timer?.cancel();
    codeCtrl.dispose();
    super.onClose();
  }

  void _startTimer() {
    _timer?.cancel();
    secondsLeft.value = AppConstants.otpResendSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (secondsLeft.value == 0) {
        t.cancel();
      } else {
        secondsLeft.value--;
      }
    });
  }

  void onChanged(String value) {
    code.value = value;
    if (error.value != null) error.value = null;
  }

  void onCompleted(String value) {
    code.value = value;
    verify();
  }

  Future<void> verify() async {
    if (!canVerify || verifying.value) return;
    FocusManager.instance.primaryFocus?.unfocus();
    verifying.value = true;
    error.value = null;
    try {
      final user = await _auth.confirmOtp(code.value);
      await _session.onSignedIn(user);

      if (_session.hasProfile) {
        await Get.offAllNamed(AppRoutes.main);
      } else {
        await Get.offAllNamed(
          AppRoutes.profileSetup,
          arguments: {'phone': phone},
        );
      }
    } on AuthException catch (e) {
      error.value = e.message;
      codeCtrl.clear();
      code.value = '';
    } catch (_) {
      error.value = 'Verification failed. Please try again.';
    } finally {
      verifying.value = false;
    }
  }

  Future<void> resend() async {
    if (!canResend) return;
    resending.value = true;
    try {
      await _auth.sendOtp(phone, isResend: true);
      _startTimer();
      UiHelpers.info('A new code is on its way.');
    } on AuthException catch (e) {
      UiHelpers.error(e.message);
    } catch (_) {
      UiHelpers.error('Could not resend the code.');
    } finally {
      resending.value = false;
    }
  }
}
