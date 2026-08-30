import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:pinput/pinput.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_button.dart';
import '../controllers/otp_controller.dart';

class OtpView extends GetView<OtpController> {
  const OtpView({super.key});

  @override
  Widget build(BuildContext context) {
    final defaultPin = PinTheme(
      width: 50,
      height: 56,
      textStyle: AppTextStyles.h2,
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(color: AppColors.border),
      ),
    );

    return Scaffold(
      appBar: AppBar(leading: const BackButton()),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _OtpIcon()
                  .animate()
                  .fadeIn(duration: 400.ms)
                  .scale(begin: const Offset(0.8, 0.8)),
              const SizedBox(height: 22),
              Text(AppStrings.otpTitle, style: AppTextStyles.h1)
                  .animate()
                  .fadeIn(delay: 100.ms)
                  .moveY(begin: 12, end: 0),
              const SizedBox(height: 6),
              Obx(() => Text(
                    AppStrings.otpSubtitle(Formatters.phone(controller.phone)),
                    style: AppTextStyles.bodySmall,
                  )),
              const SizedBox(height: 30),
              Center(
                child: Pinput(
                  length: AppConstants.otpLength,
                  controller: controller.codeCtrl,
                  autofocus: true,
                  defaultPinTheme: defaultPin,
                  focusedPinTheme: defaultPin.copyWith(
                    decoration: defaultPin.decoration!.copyWith(
                      border: Border.all(color: AppColors.primary, width: 1.8),
                    ),
                  ),
                  submittedPinTheme: defaultPin.copyWith(
                    decoration: defaultPin.decoration!.copyWith(
                      color: AppColors.primaryTint,
                      border: Border.all(color: AppColors.primary),
                    ),
                  ),
                  errorPinTheme: defaultPin.copyWith(
                    decoration: defaultPin.decoration!.copyWith(
                      border: Border.all(color: AppColors.error, width: 1.6),
                    ),
                  ),
                  onChanged: controller.onChanged,
                  onCompleted: controller.onCompleted,
                ),
              ).animate().fadeIn(delay: 200.ms).moveY(begin: 16, end: 0),
              const SizedBox(height: 14),
              Obx(() => AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: controller.error.value == null
                        ? const SizedBox(height: 20)
                        : Row(
                            key: const ValueKey('err'),
                            children: [
                              const Icon(Icons.error_outline_rounded,
                                  size: 15, color: AppColors.error),
                              const SizedBox(width: 6),
                              Text(
                                controller.error.value!,
                                style: AppTextStyles.caption
                                    .copyWith(color: AppColors.error),
                              ),
                            ],
                          ),
                  )),
              const SizedBox(height: 10),
              Obx(() => AppButton(
                    label: 'Verify & Continue',
                    isLoading: controller.verifying.value,
                    onPressed:
                        controller.canVerify ? controller.verify : null,
                  )),
              const SizedBox(height: 18),
              Center(
                child: Obx(() {
                  if (controller.canResend) {
                    return TextButton(
                      onPressed: controller.resend,
                      child: Text(
                        controller.resending.value
                            ? 'Sending…'
                            : 'Resend code',
                      ),
                    );
                  }
                  return Text(
                    'Resend code in 0:${controller.secondsLeft.value.toString().padLeft(2, '0')}',
                    style: AppTextStyles.caption,
                  );
                }),
              ),
              if (AppConstants.useMockBackend) ...[
                const SizedBox(height: 8),
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.infoBg,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Demo mode · use code ${AppConstants.mockOtpCode}',
                      style: AppTextStyles.caption
                          .copyWith(color: AppColors.info),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _OtpIcon extends StatelessWidget {
  const _OtpIcon();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        color: AppColors.primaryTint,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
      ),
      child: const Icon(Icons.sms_rounded, color: AppColors.primary, size: 30),
    );
  }
}
