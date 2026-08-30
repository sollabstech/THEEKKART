import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../controllers/profile_setup_controller.dart';

class ProfileSetupView extends GetView<ProfileSetupController> {
  const ProfileSetupView({super.key});

  @override
  Widget build(BuildContext context) {
    final editing = controller.isEditing;
    return Scaffold(
      appBar: AppBar(
        title: Text(editing ? 'Edit profile' : 'Set up your profile'),
        leading: editing ? const BackButton() : const SizedBox.shrink(),
        actions: [
          if (!editing)
            TextButton(
              onPressed: controller.signOut,
              child: const Text('Sign out'),
            ),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: controller.formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!editing) ...[
                  Text('Almost there! 🎉', style: AppTextStyles.h1)
                      .animate()
                      .fadeIn()
                      .moveY(begin: 12, end: 0),
                  const SizedBox(height: 6),
                  Text(
                    'Tell us who you are so your deliveries reach the right hands.',
                    style: AppTextStyles.bodySmall,
                  ).animate().fadeIn(delay: 100.ms),
                  const SizedBox(height: 26),
                ],
                _avatar().animate().fadeIn(delay: 150.ms).scale(
                      begin: const Offset(0.85, 0.85),
                    ),
                const SizedBox(height: 26),
                AppTextField(
                  controller: controller.nameCtrl,
                  label: 'Full name',
                  hint: 'e.g. Aarav Sharma',
                  prefixIcon: Icons.person_outline_rounded,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  validator: controller.validateName,
                ).animate().fadeIn(delay: 200.ms).moveY(begin: 14, end: 0),
                const SizedBox(height: 16),
                AppTextField(
                  controller: controller.phoneCtrl,
                  label: 'Mobile number',
                  hint: '10-digit number',
                  prefixIcon: Icons.phone_outlined,
                  enabled: !controller.phoneLocked,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  maxLength: 10,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: controller.validatePhone,
                ).animate().fadeIn(delay: 260.ms).moveY(begin: 14, end: 0),
                const SizedBox(height: 16),
                AppTextField(
                  controller: controller.emailCtrl,
                  label: 'Email (optional)',
                  hint: 'you@example.com',
                  prefixIcon: Icons.mail_outline_rounded,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.done,
                  validator: controller.validateEmail,
                ).animate().fadeIn(delay: 320.ms).moveY(begin: 14, end: 0),
                const SizedBox(height: 30),
                Obx(() => AppButton(
                      label: editing ? 'Save changes' : 'Continue',
                      isLoading: controller.saving.value,
                      onPressed: controller.save,
                    )).animate().fadeIn(delay: 380.ms),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _avatar() {
    return Center(
      child: Container(
        width: 92,
        height: 92,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: AppColors.primaryGradient,
          boxShadow: AppColors.primaryGlow,
        ),
        child: const Icon(Icons.person_rounded, color: Colors.white, size: 44),
      ),
    );
  }
}
