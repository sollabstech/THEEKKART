import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_button.dart';
import '../controllers/login_controller.dart';

class LoginView extends GetView<LoginController> {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.navy,
      body: Column(
        children: [
          _brandHeader(),
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: AppColors.background,
                borderRadius:
                    BorderRadius.vertical(top: Radius.circular(30)),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(AppStrings.welcomeTitle, style: AppTextStyles.h1)
                        .animate()
                        .fadeIn(duration: 400.ms)
                        .moveY(begin: 14, end: 0),
                    const SizedBox(height: 6),
                    Text(AppStrings.welcomeSubtitle,
                            style: AppTextStyles.bodySmall)
                        .animate()
                        .fadeIn(delay: 120.ms, duration: 400.ms),
                    const SizedBox(height: 28),
                    _phoneField()
                        .animate()
                        .fadeIn(delay: 220.ms, duration: 400.ms)
                        .moveY(begin: 16, end: 0),
                    const SizedBox(height: 18),
                    Obx(() => AppButton(
                          label: 'Continue',
                          isLoading: controller.sendingOtp.value,
                          onPressed: controller.canContinue
                              ? controller.continueWithPhone
                              : null,
                        )).animate().fadeIn(delay: 300.ms, duration: 400.ms),
                    const SizedBox(height: 22),
                    _orDivider().animate().fadeIn(delay: 360.ms),
                    const SizedBox(height: 22),
                    Obx(() => _GoogleButton(
                          loading: controller.googleLoading.value,
                          onTap: controller.continueWithGoogle,
                        )).animate().fadeIn(delay: 420.ms).moveY(
                          begin: 16,
                          end: 0,
                        ),
                    const SizedBox(height: 24),
                    Center(
                      child: Text.rich(
                        TextSpan(
                          text: 'By continuing you agree to our ',
                          style: AppTextStyles.caption,
                          children: [
                            TextSpan(
                              text: 'Terms',
                              style: AppTextStyles.caption
                                  .copyWith(color: AppColors.primary),
                            ),
                            const TextSpan(text: '  &  '),
                            TextSpan(
                              text: 'Privacy Policy',
                              style: AppTextStyles.caption
                                  .copyWith(color: AppColors.primary),
                            ),
                          ],
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _brandHeader() {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.asset(AppAssets.splashLogo, height: 84)
                .animate()
                .fadeIn(duration: 500.ms)
                .scale(begin: const Offset(0.85, 0.85)),
            const SizedBox(height: 14),
            Text(
              '“${AppConstants.tagline}”',
              style: AppTextStyles.bodySmall.copyWith(
                color: Colors.white.withValues(alpha: 0.7),
              ),
            ).animate().fadeIn(delay: 200.ms),
          ],
        ),
      ),
    );
  }

  Widget _phoneField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(AppStrings.enterMobile, style: AppTextStyles.bodyStrong),
        const SizedBox(height: 8),
        Obx(() {
          final hasError = controller.phoneError.value != null;
          return Container(
            decoration: BoxDecoration(
              color: AppColors.surfaceAlt,
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              border: Border.all(
                color: hasError ? AppColors.error : AppColors.border,
                width: hasError ? 1.4 : 1,
              ),
            ),
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
                  child: Row(
                    children: [
                      Text('🇮🇳', style: AppTextStyles.body),
                      const SizedBox(width: 6),
                      Text(AppConstants.defaultCountryCode,
                          style: AppTextStyles.bodyStrong),
                    ],
                  ),
                ),
                Container(width: 1, height: 26, color: AppColors.border),
                Expanded(
                  child: TextField(
                    controller: controller.phoneCtrl,
                    keyboardType: TextInputType.phone,
                    maxLength: 10,
                    onChanged: controller.onPhoneChanged,
                    onSubmitted: (_) => controller.continueWithPhone(),
                    style: AppTextStyles.body.copyWith(
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.2,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    decoration: const InputDecoration(
                      counterText: '',
                      hintText: '00000 00000',
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
        Obx(() => controller.phoneError.value == null
            ? const SizedBox(height: 4)
            : Padding(
                padding: const EdgeInsets.only(top: 6, left: 4),
                child: Text(
                  controller.phoneError.value!,
                  style: AppTextStyles.caption.copyWith(color: AppColors.error),
                ),
              )),
      ],
    );
  }

  Widget _orDivider() {
    return Row(
      children: [
        const Expanded(child: Divider()),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text('or', style: AppTextStyles.caption),
        ),
        const Expanded(child: Divider()),
      ],
    );
  }
}

class _GoogleButton extends StatelessWidget {
  const _GoogleButton({required this.loading, required this.onTap});
  final bool loading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: loading ? null : onTap,
      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
      child: Container(
        height: 54,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: AppColors.border, width: 1.4),
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        ),
        child: loading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2.4),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 22,
                    height: 22,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Text(
                      'G',
                      style: AppTextStyles.bodyStrong.copyWith(
                        color: const Color(0xFF4285F4),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(AppStrings.continueWithGoogle,
                      style: AppTextStyles.buttonSmall),
                ],
              ),
      ),
    );
  }
}
