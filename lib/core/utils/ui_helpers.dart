import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_theme.dart';

/// Small UI utilities: branded snackbars and bottom sheets.
class UiHelpers {
  UiHelpers._();

  static void success(String message, {String? title}) =>
      _snack(title ?? 'Done', message, AppColors.success, Icons.check_circle_rounded);

  static void error(String message, {String? title}) => _snack(
      title ?? 'Oops', message, AppColors.error, Icons.error_rounded);

  static void info(String message, {String? title}) => _snack(
      title ?? 'Heads up', message, AppColors.navy800, Icons.info_rounded);

  static void _snack(String title, String message, Color color, IconData icon) {
    if (Get.isSnackbarOpen) Get.closeAllSnackbars();
    Get.rawSnackbar(
      messageText: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title,
              style: AppTextStyles.bodyStrong.copyWith(color: Colors.white)),
          const SizedBox(height: 2),
          Text(message,
              style: AppTextStyles.bodySmall.copyWith(color: Colors.white70)),
        ],
      ),
      icon: Icon(icon, color: color),
      shouldIconPulse: false,
      backgroundColor: AppColors.navy,
      borderRadius: AppTheme.radiusMd,
      margin: const EdgeInsets.all(14),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      duration: const Duration(seconds: 3),
      animationDuration: const Duration(milliseconds: 350),
      snackPosition: SnackPosition.TOP,
      dismissDirection: DismissDirection.horizontal,
    );
  }

  /// Opens a rounded modal bottom sheet with consistent chrome.
  static Future<T?> sheet<T>(
    Widget child, {
    bool isScrollControlled = true,
    bool useSafeArea = true,
  }) {
    return Get.bottomSheet<T>(
      Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius:
              BorderRadius.vertical(top: Radius.circular(AppTheme.radiusXl)),
        ),
        child: SafeArea(top: false, child: child),
      ),
      isScrollControlled: isScrollControlled,
      ignoreSafeArea: !useSafeArea,
    );
  }
}
