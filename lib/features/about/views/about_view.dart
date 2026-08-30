import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../controllers/about_controller.dart';

class AboutView extends GetView<AboutController> {
  const AboutView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('About')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
        children: [
          Center(
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.navy,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Image.asset(AppAssets.splashLogo, height: 96),
            ),
          ),
          const SizedBox(height: 20),
          Center(
            child: Text(AppConstants.appName,
                style: AppTextStyles.h1),
          ),
          const SizedBox(height: 4),
          Center(
            child: Text('“${AppConstants.tagline}”',
                style: AppTextStyles.bodySmall),
          ),
          const SizedBox(height: 8),
          Center(
            child: Obx(() => Text(controller.version.value,
                style: AppTextStyles.caption)),
          ),
          const SizedBox(height: 28),
          Text(
            'THEEKKART connects you with trusted local shops — grocery, food, '
            'medical, fruits & vegetables, dairy, bakery and more — and brings '
            'your order to your doorstep in a Kshan.',
            style: AppTextStyles.body.copyWith(color: AppColors.inkSecondary),
          ),
          const SizedBox(height: 20),
          _bullet('Shop from nearby stores you already trust'),
          _bullet('Track every order live, from received to delivered'),
          _bullet('Can’t find something? Ask THEEKKART and we’ll source it'),
          const SizedBox(height: 28),
          Text('© ${DateTime.now().year} THEEKKART. All rights reserved.',
              style: AppTextStyles.caption),
        ],
      ),
    );
  }

  Widget _bullet(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle_rounded,
              size: 18, color: AppColors.primary),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: AppTextStyles.bodySmall)),
        ],
      ),
    );
  }
}
